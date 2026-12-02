# Plan review for #320 (backlog move 3), 2026-12-02

Blockers raised: 1
Owner forks: 1

A Plan agent reviewed `task_plan.md` against #320, #310, #312, #311, #21, #30, #244, the code, and link at origin/main 4000bdfc. Each finding was probed before it was folded in, and all 19 were folded. Verdicts:

1. **Blocker, confirmed and folded.** A `workers = 2` live test would run the installed fresh, not the branch: the mirai job body calls `library(fresh)`. Probed: installed 0.57.1, `DESCRIPTION` 0.57.3. The parallel case now skips unless a daemon has the branch's code, and its evidence comes from `devtools::check()` or an installed temporary library.
2. **Gap, confirmed and folded.** #244 would bypass the existing mocks: `frs_db_query` is mocked 14 times in `test-frs_network_features.R` and 3 times in `-local.R` (probed by count). The reads now go through an internal `.frs_db_get()`, and the mocks are retargeted to it.
3. **Acceptance, folded.** The equality test as first written could not rerun the SQL after the temp table was dropped, and `-live.R` needs the tunnel. It now runs in `-local.R` through a wrapper on `.frs_db_get`, sorted by segment id, covering all three modes.
4. **Gap, confirmed and folded.** A scan of `R/` for `working.` passes vacuously under R CMD check, and the two error examples in `R/frs_habitat_overlay.R` (probed at 198) would trip it. The test now scans the namespace by deparse with positive controls, and the overlay messages are reworded.
5. **Gap, confirmed and folded.** RPostgres refuses named `params` (`dbBind_PqResult`, probed). `frs_db_query()` `unname()`s them, binding is by position, and the vignette uses `unname(bb[...])`.
6. **Gap, folded.** The bound path takes `st_read()`'s own steps (`pq_geometry` columns, then `sf::st_as_sfc()`, then `st_sf()`), and its documented limits are an unknown SRID and `blob` columns.
7. **Acceptance, folded.** Both queries in the #21 equality test carry `ORDER BY ... LIMIT`.
8. **Gap, confirmed and folded.** For #312:
   - `PGCONNECT_TIMEOUT` overwrote the merged value (probed at R/frs_db_conn.R:259-260).
   - An unnamed element binds to `connect_timeout`.
   - The identity keys must be refused.
   - Errors must name `frs_habitat()`.
   - `conn_args` goes last.
9. **Gap, folded.** `local_frs_test_schema()` now spells out:
   - a `frs_<run id>` name;
   - plain `CREATE SCHEMA`, and a skip without the CREATE privilege;
   - a drop only of what it created, on its own connection;
   - the sweep and leftover query extended to schemas.
10. **Acceptance, folded.** The planned absence check in `working` was dropped: it is racy and would trip the guard. The test now asserts that the tables exist in the run schema, with `to_streams` and `to_habitat` both `NULL`.
11. **Gap, folded.** The AOI is the Richfield ltree, with its group confirmed by query, species CO, on the subset path. Pure wsg mode is ruled out.
12. **Assumption, folded.** Setting the option in the worker is only a safeguard, since every call in both job bodies passes `to`. The plan keeps the local names `streams_tbl` and `grad_tbl`, which a test pins. A parallel-path defect that predates this work is filed, not fixed inline.
13. **Scope, owner fork.** The same `FRESH_PG*` connect without the fix exists in `data-raw/point_snap_tie_sweep.R` (probed at 116-125), which runs a migration trial. It is written as open decision 3, recommending a fix in this PR.
14. **Gap, folded.** The #311 test:
    - probes `127.0.0.1` explicitly;
    - asserts a host-resolution error;
    - disconnects a connection that is wrongly made.
15. **Gap, folded.** The member re-check now spells out its `T=` and expects lines that start `FREE #`.
16. **Ordering, folded.** The guard regex, the new defaults, the schema helper and the wsg exemption land in one commit. The reviewer is right that the guard's existing test makes a missed change loud, not silent, and the decision text was corrected.
17. **Assumption, folded.** The `.frs_working()` default appears in usage. This is harmless to R CMD check and to link's preflight. The two pieces of stale `working.` prose are added to the edits.
18. **Gap, folded.** `drop_zm` applies to every `sfc` column, on both paths.
19. **Gap, folded.** Phase 3's reach list gains `.frs_run_connectivity()` and `.frs_opt()`. The owed pretest names link's "any" row.

## Files the plan names

```
planning/active/task_plan.md
planning/active/findings.md
planning/backlog.md
planning/archive/2026-11-issue-318-watershed-group-keying/README.md
R/utils.R
R/frs_habitat.R
R/frs_break.R
R/frs_feature_find.R
R/frs_feature_index.R
R/frs_barriers_minimal.R
R/frs_db_conn.R
R/frs_db_query.R
R/frs_network_features.R
R/frs_stream_fetch.R
R/frs_lake_fetch.R
R/frs_wetland_fetch.R
R/frs_habitat_overlay.R
tests/testthat/helper-db.R
tests/testthat/helper-test_names.R
tests/testthat/test-test_table_names.R
tests/testthat/setup-run_namespace.R
tests/testthat/test-frs_fwapg_conn.R
tests/testthat/test-frs_habitat_schema.R
tests/testthat/test-frs_db_conn.R
tests/testthat/test-frs_db_query.R
tests/testthat/test-frs_network_features-live.R
tests/testthat/test-frs_network_features-local.R
tests/testthat/test-frs_network_features.R
tests/testthat/test-frs_habitat.R
vignettes/subbasin-query.Rmd.orig
vignettes/subbasin-query.Rmd
vignettes/figure/plot-subbasin-1.png
data-raw/point_snap_tie_sweep.R
data-raw/network_features_answer_pairs.R
data-raw/network_features_exists.R
CLAUDE.md
NEWS.md
```
