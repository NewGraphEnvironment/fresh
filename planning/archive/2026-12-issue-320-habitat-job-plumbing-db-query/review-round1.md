# Code-check round 1: fresh#320 branch (base 59fa3af2)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (all 14), table rows skipped; of "Rules that stand alone", "Do not edit files a long test run is reading" and "Documentation Staleness" by index line only. Security and Spreadsheets/PDF not read (nothing in the diff touches them).
- `code-check-r.md`, read by heading (13): "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "A database driver's value is not a base R type — and it fails twice"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "Postgres row order is never fixed unless the query fixes it..."; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one". The remaining headings (about 120) were not read: their index lines name tools or shapes the diff does not use.
- `code-check-spatial.md`, read by heading (3): "sf: name validation must account for the geometry column"; "`st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings"; "A GDAL failure partway through `sf::st_read()` returns the rows read so far, with only a warning". About 100 not read: the diff uses no terra, GDAL CLI, bcdata or raster code.
- `code-check-shell.md`: no headings read (0 of about 90). The diff has no shell, sed, git or `gh` code.

Probes (run outside the fresh tree, against the local fwapg on 127.0.0.1, with `--no-environ`):
- testthat 3.3.2 / withr 3.0.3: inside `test_that()`, `withr::local_options(zz = NULL)` followed by a bare `on.exit(...)` leaves the option unrestored after the block (`options(zz = "orig")` before, `NULL` after).
- RPostgres 1.4.10: a double bound with `params =` survives to `%.17g` (`1031234.1234567892` in, the same out through `ST_MakeEnvelope`), so the vignette's bound bbox loses nothing.
- sf 1.1.2: `st_as_sfc()` of a bound `pq_geometry` with a NULL row gives `GEOMETRYCOLLECTION EMPTY`, as `st_read()` does; a zero-row bound result converts to a zero-row `sfc` with NA CRS, as `st_read()` gives. Neither is a finding.
- link `origin/main` (fetched): calls `frs_point_snap()` with `to` only, and no other reader `drop_zm` changes; it calls no function whose `to` default moved.

## Findings

- **[severity: fragile]** `data-raw/network_features_prefilter.R:55` — the #311 fix missed this script. It connects through `FRESH_PGHOST`/`FRESH_PG*` with a bare `DBI::dbConnect()` and no `withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), ...)`, so a `PGHOSTADDR` or `PGSERVICE` in the environment still routes it to whatever address those name. The branch wraps the other three `FRESH_PG*` data-raw connects (`network_features_answer_pairs.R`, `network_features_exists.R`, `point_snap_tie_sweep.R`) and then states the fix as covering all of them: `NEWS.md:12` ("the `data-raw/` scripts that use the `FRESH_PG*` variables ignore `PGHOSTADDR` and `PGSERVICE`") and `CLAUDE.md:234` ("the `data-raw/` scripts that connect through `FRESH_PG*` do the same"). Both claims are false for this script. Impact is bounded (it writes only `pg_temp` tables and timings), but its measurements could come from a different server than the one named, and the NEWS line ships a wrong statement. Wrap the connect the same way, or narrow both sentences to the three scripts.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-frs_habitat_schema.R:90-92` — `withr::local_options(fresh.schema_working = NULL)` is followed by a bare `on.exit({...})` with no `add = TRUE`. Inside a `test_that()` block, that `on.exit()` replaces the handler withr registered on the same frame, so the option is never restored when the block ends (probed above on testthat 3.3.2 / withr 3.0.3). With the option unset beforehand, the usual case, nothing changes. If the session had `fresh.schema_working` set, for example a developer pointing scratch tables elsewhere as the new docs describe, the option is silently cleared for every later test file, and their scratch writers fall back to `working`. The other two blocks in the file call `on.exit()` before any withr helper, so they are not affected. Use `on.exit(..., add = TRUE)` or `withr::defer(...)`.
  - **Rule:** code-check-r.md "`on.exit()` at a script's top level never fires"

Nothing else found. Checked and clean:
- `.frs_conn_params()`: `connect_timeout = NULL` passed through `do.call()` matches the old no-argument call. Unnamed elements are refused before `do.call()`, and a short key cannot partially match `connect_timeout` because that formal is always supplied by name.
- Both `frs_habitat()` job bodies take their table names from the spec, which the parent builds through `.frs_working()`. withr is in `Imports`.
- `.frs_working()` defaults are evaluated in the namespace, so `fresh::frs_break_find()` and its siblings resolve them without fresh attached.
- `.frs_drop_zm()` and the bound path keep `sf` and `sfc` classes.
- `.frs_db_get()` replaces every `frs_db_query()` call in `frs_network_features()`, and no `frs_db_query()` call is left there.

index, diff and changed files read from file
