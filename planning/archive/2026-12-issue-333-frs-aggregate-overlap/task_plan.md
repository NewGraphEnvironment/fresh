# Task: frs_aggregate() double-counts a point that sits where two FWA segments overlap (#333)

**If we do it:** `frs_aggregate()` counts each point's upstream features once wherever FWA segments overlap. **If we never do:** a point where one segment starts before the previous one ends gets every feature upstream of it summed twice, silently. In ADMS and BULK that is 2 of 9,192 crossings; province-wide, 225 modelled crossings.


## Context

`frs_aggregate()` (`R/frs_aggregate.R:158-180`) finds each point's segment with a plain range join to `whse_basemapping.fwa_stream_networks_sp ref`. When a segment starts before the previous one ends, a point at or just above that start matches two `ref` rows. Each feature then joins once per matching segment, so a SUM or COUNT(*) metric counts both segments' walks: exactly double where the two share their codes.

What exploration found:
- **Every overlap is under 1 cm.** ADMS and BULK together have 14,123 pairs: 13,313 are between 1 µm and 1 mm, 766 between 1 and 4.1 mm, and 44 are below 1 µm. Province-wide (found in code-check round 1) there are 1,563,719 pairs across 246 groups, 68,524 at 1 mm or more, the largest 9.27 mm. A point from a segment's start up to the end of the segment below it is the one that hits it.
- **link already works around it.** `lnk_aggregate()` (link `R/lnk_aggregate.R` ~185-245 on origin/main) resolves each point with `LEFT JOIN LATERAL ... ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1`, then passes `where = "ref.linear_feature_id = p.ref_lfid AND ..."`. That rule is the same as `frs_point_snap()`'s tie-break and fwapg's. If fresh uses the same rule, the single `ref` row fresh picks is the one link already names, so link's `where` still holds and link's output does not change.
- `where` is pasted into the ON clause of the feature join, so a caller's `where` can name `ref` columns. link names `ref.linear_feature_id`, `ref.wscode_ltree` and `ref.localcode_ltree`. The fix has to keep `ref` exposing the full table's columns.
- The `(blue_line_key, downstream_route_measure)` btree index exists, so the per-point LATERAL is an index probe.
- In fresh, only `data-raw/vignette_habitat_pipeline.R` calls `frs_aggregate()`, at crossings from bcfishpass, and its result is cached for the vignette.

## Decided at the gate

- **Option 1 from the issue: resolve `ref` inside `frs_aggregate()`.** A mechanism choice, decided in the plan (Claude, 2026-12-02) and approved by the owner at the gate. It fixes every caller, and link can later drop its workaround. Option 2 would leave every other caller silently wrong.
- **The LATERAL selects `s.*`, not a column list,** so any `ref.<col>` a caller's `where` already uses keeps working.
- **Tie-break: highest `downstream_route_measure`, then lowest `linear_feature_id`.** This is the rule `frs_point_snap()`, fwapg and link already use.

## Phase 1: Tests first
- [x] Unit test: the SQL resolves `ref` through `LATERAL`, with `ORDER BY ... downstream_route_measure DESC, ... linear_feature_id` and `LIMIT 1`. The existing assertions (`fwa_stream_networks_sp ref`, `ref.wscode_ltree`, GROUP BY) keep passing. (Corrected in Phase 2: the `fwa_stream_networks_sp ref` assertion now matches `fwa_stream_networks_sp s` and `) ref`.)
- [x] Live test (`skip_if_not(.frs_db_available())`):
  - Find a pair on the DB where segment `a`'s start lies inside segment `b`'s `[downstream, upstream)` range on the same blue line (not 999, localcode not NULL). `skip_if` none is found.
  - Copy that blue line's segments into a `pg_temp` features table, and put one point at `a.downstream_route_measure` in a `pg_temp` points table. `pg_temp` keeps the run-namespace guard satisfied.
  - Assert `COUNT(*)` and `SUM(length_metre)` equal the distinct features from `fwa_upstream(a's codes, f's codes)`, each counted once.
  - Repeat with `direction = "downstream"`.
  - Repeat with link's form, `where = "ref.linear_feature_id = <a>"`, to show `ref`'s columns are still exposed and the result is the same.
- [x] Run the new tests against the current code and confirm they fail (doubled sums) before the fix.

## Phase 2: Fix
- [x] `R/frs_aggregate.R`: replace the `JOIN ... ref ON` range join with `CROSS JOIN LATERAL (SELECT s.* FROM whse_basemapping.fwa_stream_networks_sp s WHERE s.<blk> = p.<blk> AND p.<mds> >= s.downstream_route_measure AND p.<mds> < s.upstream_route_measure ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1) ref`. The candidate set is the same as before, so every point that matched a segment still matches one; the change only picks one row. (Corrected in code-check round 3: a point whose picked segment has a NULL local code can lose the upstream row it borrowed from the segment below, 9 of ADMS's segment starts; see findings.md.)
- [x] Roxygen: add `@details` saying how a point resolves to one segment and why. In `@param where`, say that `ref` (the point's resolved segment) can be referenced alongside `f`. Then `devtools::document()`.
- [x] Phase 1 tests pass.

## Phase 3: link, vignette, cost
- [x] Run link's whole suite against fresh `main` and against this branch, each from its own temporary library, and compare test by test (#318's archive method). `test-lnk_aggregate.R`'s overlap test must pass on both.
- [x] Check whether any point the vignette caches (`data-raw/vignette_habitat_pipeline.R`, Byman crossings plus the subbasin total) sits inside an overlap on the local fwapg. If none does, the cached numbers stand. If one does, regenerate through the script.
- [x] Cost: `EXPLAIN ANALYZE` the old and new SQL over every segment-start point of one group (ADMS) with a `COUNT(*)` metric, run on an idle server and interleaved A B B A. Record the timings and the count difference in `findings.md`.
- [x] File a link issue: drop the `ref_lfid` restriction in `lnk_aggregate()` once link's fresh pin reaches the release that carries this fix.
- [x] NEWS bullet: this repo has no development heading, and the release commit writes the entry, so the bullet goes in the PR body beside `Bump: patch` (plan correction).

## Phase 4: Wrap
- [x] `lintr::lint_package()`, compared per file against main. Then the full `devtools::test()` against the local fwapg, with all five `PG*` vars set by `Sys.setenv()` inside R, since a user `.Renviron` overrides the shell.
- [x] `/code-check branch`.
- [x] `/planning-archive`, then `/gh-pr-push`.

## Validation
- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:
- The live overlap test fails on main, with doubled sums, and passes on the branch. That is the bug restored and the guard shown to fire.
- link's suite results are identical on main and the branch.
- The vignette's cached points are checked against overlaps.
- The query cost is measured before and after.

