# Code-check round 1: fresh#323 (`git diff 17b17718...HEAD`, excluding man/ and planning/)

## Checklist read

- code-check-infra.md: Docker / Postgres in full. Cloud-Init, OpenTofu, DigitalOcean and Tailscale read by heading only; nothing in this diff touches them.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Under "Rules that stand alone": "Do not edit files a long test run is reading" and "Documentation Staleness". About 18 other standalone headings not read.
- code-check-r.md, 6 headings read: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Postgres row order is never fixed unless the query fixes it…", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `data-raw/` script must load the source tree, not the installed package", "testthat counts an uncaught error under `error`, not `failed`", and "A `function(...)` mock hides arguments the real callee no longer accepts". About 160 others not read.
- code-check-spatial.md, 1 heading read: "FWA `upstream_route_measure` misses the next segment's start". About 125 others not read.
- code-check-shell.md: none read. The diff has no shell.

Index, diff and changed files read from file.

## Coverage of the SQL baseline (`fixtures/sql_baseline_323.rds`)

How I checked the fixture: I re-recorded `sql_baseline_323_record()` in a detached worktree at 17b17718, which has unedited R/. All 8 records matched the fixture identically (overlay 12 statements, cluster x3 directions x lfid/nolfid, connectivity 34). Head matches too. To prove the guard fires, I cut the triple space out of `.frs_range_pred("contain")`. `overlay_bridged` then went FALSE.

| What the guarded code reads or branches on | In the fixture? | Probe of the uncovered path (base 17b17718 vs head, same recorder) |
|---|---|---|
| overlay bridged, defaults, lfid on both tables | yes | — |
| overlay bridge = NULL (direct join; reaches the new `range_mode` check and `.frs_truthy_sql()`) | **no** | identical: by = blk+drm and by = id_segment+wsg+lfid, 11 statements each |
| overlay bridged with lfid FALSE (`.frs_lfid_pair()` false, then the new range predicate) | **no** | identical (12 statements) |
| overlay `species` given / non-default `habitat_types` | no | not touched by the diff |
| frs_cluster upstream / downstream / both, lfid TRUE and FALSE | yes | — |
| frs_cluster `species = NULL` (DISTINCT species lookup) | no | not touched by the diff |
| `.frs_cluster_both` with no valid clusters (`valid_clause = ""`, the branch `p1_extra` is written next to) | **no**: the fake always answers cluster_id 1, 2 | identical (7 statements) |
| `.frs_run_connectivity`: rearing both and upstream, generic spawning cluster with distance filter, L bucket | yes | — |
| connectivity: rearing direction "downstream", lfid FALSE, `.frs_connected_waterbody()` path, W bucket | no | only the rearing `frs_cluster()` call changed in that loop, and its downstream/nolfid SQL is covered directly |
| `.frs_cols_of()` and `.frs_group_required()` | mocked, so their SQL is never recorded | a default call that newly called either would not show up. Today the new `.frs_cols_of()` calls sit only under `!is.null(connect_extra)` / `!is.null(known)` |
| return value / R-side behaviour | not compared (the guard is SQL-only) | `.frs_run_connectivity()` now returns `invisible(conn)` where it returned NULL. Neither fresh's two call sites nor link's `lnk_pipeline_connect()` reads it |

No default-reachable input is left with SQL that differs from base. link (origin/main 143ab167) calls `frs_habitat_overlay()` and `.frs_run_connectivity()` with named arguments, so the new formals inserted before `verbose` move no positional argument. link does not read fresh's bundled `parameters_fresh.csv`.

Live tests run against local fwapg in a scratch worktree: test-sql_baseline_323, test-habitat_partition_293, test-frs_habitat_connect, test-frs_cluster, test-frs_habitat_overlay, test-test_table_names, test-frs_params and test-frs_connectivity_wsg. Every one had 0 failed and 0 error; the only skips were the 2 bcfishpass-schema skips. `tools:::.check_packages_used_in_tests()` is empty. `data-raw/parameters_fresh.R` rebuilds the committed CSV byte-identically.

## Findings

- **[severity: bug]** R/utils.R:1704-1705 (`.frs_range_pred()`, `overlap` arm), as documented at R/frs_habitat_overlay.R:657-661 and R/utils.R:1687-1688. The overlap rule `s.upstream_route_measure > k.downstream_route_measure AND s.downstream_route_measure < k.upstream_route_measure` is meant to skip "a neighbour that only touches a range end". On Freshwater-Atlas-derived segments it does not. A segment's `upstream_route_measure` overshoots the next segment's `downstream_route_measure` at a large share of boundaries:
  - local `fresh.streams`: 1,359,101 of 3,872,742 boundaries, by up to 9.3 mm;
  - three raw FWA groups: 18,139 of 36,173, by up to 4.1 mm.

  The top piece of a broken segment keeps FWA's measure (`lead(meas_event, 1, meas_stream_us)` in R/frs_break.R), so the overshoot survives segmentation. Take a known range whose end sits on a segment boundary, as a range copied from FWA segment measures does. The segment below then satisfies `s.u > k.d` by millimetres and is taken. So is the segment above, wherever the range's own top overshoots. With `range_mode = "overlap"`, `frs_habitat_overlay()` flags those neighbours as habitat, and `frs_habitat_connect()` uses them as known-spawning triggers. The new test (test-frs_habitat_overlay.R, segment D at exactly `[200, 260]` against `[100, 200]`) uses whole-metre measures, so it cannot reach this. This only matters when someone opts in: the default `contain` arm is unchanged and link never passes `range_mode`.
  - **Rule:** code-check-spatial.md "FWA `upstream_route_measure` misses the next segment's start" ; code-check.md "A fixture that cannot reach the failure mode"

Nothing else found. The `connect_extra` SQL is correlated `EXISTS` at all five sites, so no rows multiply in phase 3's running sum. The extra key match goes through `.frs_key_match(..., lfid)`. The temp table is `ANALYZE`d and dropped on exit. Identifiers are validated. bcfishpass at 7f444f1b also reads known spawning without an access test in the upstream and downstream blocks, so that matches.
