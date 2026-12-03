# Code-check round 2 (fresh#320)

## Checklist read

- code-check-infra.md: in full (rule text; `<!-- evidence -->` blocks skipped).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; no other headings read.
- code-check-r.md: 3 headings read: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `function(...)` mock hides arguments the real callee no longer accepts", "`on.exit()` at a script's top level never fires". All others not read (index lines only).
- code-check-shell.md: 0 headings read (the diff has no shell code); all not read.
- code-check-spatial.md: 0 headings read (no index line names `st_zm`, `st_as_sfc` or a pq_geometry read); all not read.

Index, diff and changed files read from file.

## Round 1 fixes

- `data-raw/network_features_prefilter.R`: wrapped the same way as the other three; a repo-wide grep for `FRESH_PGHOST` finds no other connect (the fifth hit, `data-raw/logs/docker_rebuild_324/suite_run.R`, only sets env vars and is already on main).
- `test-frs_habitat_schema.R`: the third block's `on.exit(..., add = TRUE)` keeps `withr::local_options()`'s restore; the first two register their bare `on.exit()` before any withr handler (accepted pattern).
- `test-frs_fetch_sql.R`: matches the fetchers' formals (`limit`, `aoi`, `simplify_m`, `order_by`, `drop_zm`).

## What was checked and held

- NEWS reader list against the code: every `frs_db_query()` call site in `R/` is one of the listed functions or `frs_check_upstream()` (non-spatial); the only indirect callers are `frs_watershed_split()` (listed) and `frs_feature_find()` (drops the geometry). No R code reads Z or M from a `frs_db_query()` result (no `st_coordinates`/`st_zm`/`z_range` use outside `.frs_drop_zm()`), and nothing writes a fetched sf back to a table.
- No non-comment `working.` literal remains in `R/`.
- `frs_habitat()` job bodies: both set `fresh.schema_working` from the spec and take `streams_tbl` / `grad_tbl` from the spec; the specs are built before either path runs; `withr` is in Imports, so a daemon has it.
- Every existing `frs_db_query` mock in tests takes `...`, so the fetchers' new `drop_zm =` argument does not hit `unused argument`.
- `.frs_conn_params()`: `connect_timeout = NULL` in `conn_args` falls to the default/`PGCONNECT_TIMEOUT`, other `NULL` keys remove a default, values pass through `.frs_libpq_whole()`.
- Bound vs `st_read` path, probed on local fwapg with the branch's `R/frs_db_query.R` sourced into a scratch session (not load_all): zero rows (both `sf`, empty sfc), a column mixing NULL and real geometry (identical output), a 2-row stream read (`all.equal` TRUE, both EPSG 3005), `drop_zm = FALSE` keeps Z on the bound path. sf 1.1.2's `is_geometry_column.PqConnection` and blob retry confirm the roxygen's two stated limits.
- `local_frs_test_schema()`: run id is lower-cased in `helper-db.R`, so the identifier check holds; the drop is deferred on the caller's frame and runs after the option restore.

## Clean

No issues found.
