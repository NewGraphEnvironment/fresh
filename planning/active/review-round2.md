# Code check, round 2 (fresh#323, `17b17718...61a869e7`)

## Checklist read

- code-check-infra.md: `## Docker / Postgres` read in full (every H3). The Cloud-Init, OpenTofu, DigitalOcean and Tailscale sections were skimmed by heading only. None of them applies: the diff touches no provisioning code.
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start" (read in full), plus the FWA index lines (main flow, lookup area, watershed codes). I did not read the remaining roughly 110 headings: they cover terra, sf, GDAL, bcdata and others the diff does not use.
- code-check-r.md: read by index line for the shapes the diff uses: `match.arg`, `sprintf` into SQL, testthat mocking (`with_mocked_bindings`), `vapply`/`isTRUE`, "Postgres row order is never fixed unless the query fixes it", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". I did not read the others (about 150 headings) beyond the index.
- code-check-shell.md: none. The diff contains no shell.
- code-check.md, `## Mechanisms`: prose read in full for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "A fix lands in one of two callers that share a harness". The remaining eight H3s were read by their opening paragraphs, starting with "Restore the bug and prove the guard fires". Under `## Rules that stand alone`, only the index lines.

## Round-1 fix (overlap margin)

Checked and holds:

- **One builder, both sites.** `.frs_range_pred()` (R/utils.R:1697) is the only place the overlap predicate is written. `frs_habitat_overlay()` (R/frs_habitat_overlay.R:367) and `.frs_known_segments()` (R/utils.R:1772) both call it, and a grep of `R/` finds no other range comparison of this kind.
- **The margin is wider than the overshoot.** The spatial rule records a provincial maximum attribute overshoot of 9.3 mm. fresh's segmented streams take `downstream_route_measure` and `upstream_route_measure` from the geometry's M values (`frs_col_generate()`), so I also measured those on the local fwapg for five watershed groups (70,368 boundaries). Geometry end M against the next segment's start M ranged from -5.1 mm to +5.2 mm, with none at 1 cm or more. The geometry M values agree with the attributes to about 1e-12. Broken segments end at the exact break measure. So a 1 cm margin on each side clears both cases: the neighbour below, whose top overshoots, and the neighbour above, whose start falls below the range end.
- **What it drops.** It drops only a segment that shares 1 cm or less with the range, or a whole segment shorter than about 2 cm at a range end. Both are negligible. One narrow behaviour change: a zero-length source range (`drm = urm`) within 1 cm of a segment boundary now matches no segment, where the strict form took the segment below. A range-keyed known table does not carry points, and the docs define overlap as shared length, so this is not a finding.
- **The test catches a revert.** Restoring the strict predicate in a scratch worktree turned `test-frs_habitat_overlay.R` red (1 failure, segment H). The upper-side margin has no fixture that separates it from strict. The code is correct there, so this is noted, not reported.

## Other comparisons exposed to the overshoot

- **`"contain"`** is exact, and so is still exposed. A known range whose end was copied from the next segment's `downstream_route_measure` fails `s.u <= k.u` by up to about 9 mm on the segment it ends on. This is the existing default semantics, kept on purpose; the overlay default is accepted. `frs_habitat_connect()` and `.frs_known_segments()` default to the same rule, and `"contain_round"` is the documented remedy (the export's example uses it). Not a finding.
- **`"contain_round"`** flips only when a measure sits within 9 mm below a .5. bcfishpass rounds the same measures the same way, so this matches bcfishpass and is not a defect.
- The cluster SQL (`.frs_cluster_up_pred()` and phase 3) adds no new measure comparison. Default text is unchanged, and the SQL baseline confirms it.

## Whole diff

These pass: the five `connect_extra` sites in `frs_cluster` (an EXISTS everywhere, never a join, so phase 3's length sum cannot double-count), the lfid coupling between `.frs_known_segments()` and `frs_cluster()`'s column check, `pg_temp` handling through `.frs_cols_of()` / `to_regclass`, the formals `.frs_run_connectivity()` keeps, identifier and species validation, and the `parameters_fresh.csv` rebuild. link has its own `parameters_fresh` (link `R/` reads only fresh's thresholds, method, crossings and falls CSVs), so #219 does not reach link's outputs.

Ran in a scratch worktree against local fwapg (NOT_CRAN=true): test-frs_habitat_overlay (76 pass), test-frs_habitat_connect (19), test-frs_cluster (69), test-sql_baseline_323 (12), test-test_table_names (33), test-habitat_partition_293 (106), test-frs_connectivity_wsg (53) and test-frs_params (252, 2 skips). No failures or errors. The worktree was removed and the checkout was not touched.

## Clean
No issues found.

index, diff and changed files read from file
