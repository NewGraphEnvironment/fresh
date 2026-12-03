## Checklist read

- code-check.md: Mechanisms H3 prose (index lines; "A fix lands in one of two callers that share a harness", "A guard's scope, escape hatches, and remedies", "Zero-length, empty, and unset are three different things") as applied to this diff.
- code-check-r.md: headings matching the diff: "`on.exit()` at a script's top level never fires", "A `function(...)` mock hides arguments the real callee no longer accepts", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A database driver's value is not a base R type".
- code-check-infra.md: Docker / Postgres section ("`env -u` before `Rscript` does not unset what `~/.Renviron` sets").
- code-check-shell.md, code-check-spatial.md: no heading matched beyond the index lines.
- index, diff and changed files read from file.

## Mechanism shared by the round-1 findings

Both were one fix applied to an enumerated set by hand, where a member was missed: the #311 PGHOSTADDR/PGSERVICE unset was applied per connect site (the fourth data-raw FRESH_PG* script was missed), and the withr-restore-plus-on.exit pattern was applied per test block (one bare `on.exit()` replaced the restore).

## Where that mechanism reaches, checked

- FRESH_PG* connect sites: `tests/testthat/helper-db.R` `frs_fwapg_conn()` and the four `data-raw/network_features_*.R` / `point_snap_tie_sweep.R` scripts are all wrapped in `withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), ...)`. `data-raw/logs/docker_rebuild_324/suite_run.R` only sets FRESH_PG* for a suite run and connects through the helper; `setup-run_namespace.R` and `test-frs_network_features-local.R` connect through the helpers. No unwrapped site.
- withr option/env plus on.exit in one frame: `test-frs_habitat_schema.R` (the first two blocks register a bare `on.exit()` before `local_frs_test_schema()`, which is the accepted order; the third uses `add = TRUE` after `local_options`), `local_frs_test_schema()` (`add = TRUE`, defers LIFO: option restore, then schema drop), `frs_habitat()` `.run_job` and the mirai job body (bare `on.exit()` at 432/610 precedes `withr::local_options` at 441/616, accepted order). No later bare `on.exit()` follows a withr registration.
- Changed signatures: every `frs_db_query` mock in tests takes `...`, so the fetchers' `drop_zm = drop_zm` binds; `.frs_db_get` mocks take `(conn, sql)` or `(conn, sql, ...)`, matching `.frs_db_get(conn, sql)`; `.frs_conn_params(conn, password, conn_args)` has one caller. `frs_db_query`'s bound path keeps the CRS (probed: EWKB SRID 3005 comes back as EPSG 3005). link's one reach into the readers that now drop Z/M, `frs_point_snap()`, passes `to`, which writes a table and is unaffected.

## Clean
No issues found.
