# Findings — Backlog move 3: frs_habitat() job plumbing and the frs_db_query read path (#320)

## Issue context

**If we do it:** scratch tables follow the caller's schema, workers carry connection options, and queries can take bound parameters. **If we never do:** wsg-mode live tests stay untestable under per-run table names, and every query keeps building SQL by string.

This is move 3 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 3, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

## Batch 4: frs_habitat() job plumbing

**Why here:** All three change how `frs_habitat()` sets up a job: where scratch tables live, and what a worker's connection carries. #310 also unblocks live wsg-mode tests under the per-run table names #279 added.

**Touches:** `R/frs_habitat.R`, `R/frs_break.R`, `R/frs_feature_find.R`, `R/frs_feature_index.R`, `R/frs_barriers_minimal.R`, `R/frs_db_conn.R`, `R/utils.R`, `tests/testthat/helper-db.R`, `CLAUDE.md`

**To decide at the gate:**

- #310: an `options()` setting, or a `schema_working` argument.
- #312: whether to add `conn_args` at all, since no caller needs it yet.
- #311: which of its three fixes.

| issue | title |
|---|---|
| #310 | Scratch tables hardcode the working schema: frs_habitat() internals and seven to defaults |
| #312 | frs_habitat() workers cannot carry a caller's connect_timeout or libpq options |
| #311 | frs_fwapg_conn() can be redirected by PGHOSTADDR or a service file's hostaddr |

## Batch 5: frs_db_query read path

**Why here:** One function, `frs_db_query()`, and the reads that go through it.

**Touches:** `R/frs_db_query.R`, `R/frs_network_features.R`, `R/frs_stream_fetch.R`, `R/frs_lake_fetch.R`, `R/frs_wetland_fetch.R`, `vignettes/subbasin-query.Rmd.orig`, `vignettes/subbasin-query.Rmd`, `_pkgdown.yml`

**To decide at the gate:**

- `drop_zm = TRUE` as the default: a breaking change for link and gradient users.

| issue | title |
|---|---|
| #21 | Add parameterized query support to frs_db_query |
| #30 | Default to dropping Z/M coordinates from query results |
| #244 | frs_network_features() warns 'Could not find a simple features geometry column' on every call |



## Exploration, 2026-12-02

- Hardcoded `working.` outside roxygen and comments: `R/frs_habitat.R` lines 450, 488, 611, 640 (the two job bodies each name `streams_<label>` and `barriers_<label>_gradient`), 841, 877, 895, 920-924 (`frs_habitat_partition()`), 989 (`frs_habitat_access()` default), 1154 (`frs_habitat_species(to = NULL)`); `to` defaults in `R/frs_break.R:75` and `:817`, `R/frs_feature_find.R:75`, `R/frs_feature_index.R:85`, `R/frs_barriers_minimal.R:69`. Error texts naming `working.streams_<label>` in `R/utils.R` around 1681, 1737, 1866.
- `frs_habitat()` has two job bodies, `.run_job()` (sequential, ~397) and an inline copy passed to `mirai::mirai_map()` (~579). A change to one that misses the other is the failure to guard against.
- The test-name guard (`tests/testthat/helper-test_names.R`, `.frs_test_default_to()`) finds `to` defaults by deparsing them and matching `working\.`: a default rewritten as a call would drop out of it silently.
- `sf::st_read()` on an RPostgres connection runs `DBI::dbGetQuery(dsn, query)` (the `PostgreSQLConnection` branch is RPostgreSQL's class), then looks for geometry columns; with none it warns and returns a data frame. Its `...` goes to `st_sf()`, so it cannot bind parameters.
- link (origin/main 4000bdfc) reaches `frs_db_query()` only through `frs_network_features(result =)` (no geometry) and calls `frs_break_find()` and `frs_barriers_minimal()` with an explicit `to`; it calls `frs_point_snap(to =)`, which writes a table. It does not call `frs_habitat()`, the fetchers or `frs_network()`.
- No function in `R/` reads Z or M from an R result (no `st_coordinates`, `st_m_range`, `st_zm` outside one roxygen example). flooded calls `sf::st_zm()` on fetched streams itself.
- withr is in Imports; mirai is in Suggests.
- The subbasin-query vignette's data chunk is `eval = params$update_gis`, so the pre-knitted `.Rmd` shows the queries without running them.

## Phase 1, 2026-12-03

- The Richfield ltree `100.190442.999098.995997.058910.432966` is in **ADMS**, not BULK (local fwapg, `fresh-db`); the schema test reads the group by query.
- The `workers = 2` case skips under `devtools::test()`: the installed fresh is 0.57.1 and a daemon loads it. Run from an `R CMD INSTALL` into `/tmp/fresh320/lib` with `testthat::test_file(load_package = "installed")`, all three schema tests passed (3 + 3 + 1 expectations), parallel included, and left no `frs_` schema or run-named table.
- Mutation: hardcoding `working.streams_` back into the mirai body makes the namespace scan fail naming `frs_habitat`.

## Phase 2, 2026-12-03

- #244: on main's reads the new equality test errors and fails (warnings, no comparisons recorded); on the branch all three modes are `identical()` to `frs_db_query()`'s result. The bcfishpass live file ran (share connection reachable) and passed under `expect_no_warning()`.
- #21 / #30: bound and literal queries `identical()` with and without geometry and at both `drop_zm`; `fwa_stream_networks_sp` geometry is XYZM, lakes are 2D.
- Vignette: the local fwapg holds none of the three road/rail tables; the `.Renviron` database holds only the railway. On the bcfishpass instance (`PG_*_SHARE`) with the cached AOI's bbox, literal vs bound: roads 402 / 402, FSR 28 / 28, railway 13 / 13, each `identical()` (`/tmp/fresh320/vignette_bbox_check.R`, not committed: a one-off probe). The pre-knit (`update_gis = FALSE`) also restored one comment line `.Rmd.orig` already carried.

## Validation, 2026-12-03

- Full suite, local fwapg: main (59fa3af2) 902 tests, 0 failed, 6 skipped, 2968 passed; branch (c794a883) 925 tests, 6 failed, 7 skipped, 3059 passed. The six failures were one test pinning the fetchers' trailing formals (`test-frs_fetch_sql.R`), updated for `drop_zm` after `limit`; the one extra skip is the designed `workers = 2` case.
- Code-check round 1 found `data-raw/network_features_prefilter.R` also connecting through `FRESH_PG*` unwrapped, and a bare `on.exit()` after `withr::local_options()` in `test-frs_habitat_schema.R`; both fixed.

## Errors Encountered

| Error | Resolution |
|-------|------------|
