## Outcome

Backlog move 3, two batches in one PR. Batch 4, `frs_habitat()` job plumbing: scratch tables follow `options(fresh.schema_working)` (default `"working"`) through a validating `.frs_working()`, and `frs_habitat()` resolves the schema once and carries it and the job's table names in each job spec, because an option does not reach a mirai daemon (#310); `frs_habitat(conn_args =)` passes libpq options to the workers (#312); `frs_fwapg_conn()` and the four `data-raw/` scripts that connect through `FRESH_PG*` unset `PGHOSTADDR` and `PGSERVICE` for the connect (#311). Live tests of a wsg-mode `frs_habitat()` now run in a per-run schema (`local_frs_test_schema()`), and the test-name guard knows both the new `to` defaults and that exemption. Batch 5, the `frs_db_query()` read path: `params` binds values by position (#21), `drop_zm = TRUE` returns 2D geometry from every reader built on it, a breaking change the owner chose at the plan gate (#30), and `frs_network_features()` reads through `.frs_db_get()` so it no longer warns, its results `identical()` to the old path in all three modes (#244). The subbasin-query vignette binds its bbox. What was learned: the `workers = 2` case can be tested only from an installed branch, since a daemon loads the installed fresh; a test pinning the fetchers' trailing formals was the only thing the `drop_zm` default broke in fresh's suite; and code-check round 1 found a fourth `FRESH_PG*` script the plan had not listed.

## Measurement

- **fresh's suite, local fwapg:** main (59fa3af2) 902 tests, 0 failed, 6 skipped, 2,968 passed; branch 925 tests, 0 failed after the formals test was updated, 7 skipped (the extra one is the designed `workers = 2` skip). The parallel schema test passed from a temporary-library install (3 + 3 + 1 expectations) and left no `frs_` schema or run-named table.
- **link's suite** (link main), against fresh main and this branch, each from its own temporary library: 1,702 tests, 0 failed, 11 skipped, 7,470 passed on both, every per-test status and pass count identical.
- **link reach:** 15 changed functions are reachable from link; link passes `to` explicitly, calls no reader whose geometry changed, and the four internals it takes through `getFromNamespace()` keep their formals.
- **#244:** on main's reads the equality test fails (warnings, no comparisons recorded); on the branch all three modes are `identical()` to `frs_db_query()`'s result.
- **Vignette:** on a bcfishpass instance, literal vs bound bbox queries returned roads 402 / 402, forest service roads 28 / 28, railway 13 / 13, each `identical()`.
- **`R CMD check --no-tests`:** 0 errors, warnings and notes on main and the branch.
- **The wrong turn:** the Richfield ltree the schema test first assumed in BULK is in ADMS; the test now reads the group by query.

## Owed

- link's full `pretest_run.sh` when link moves its fresh pin past this release: link's `data-raw/pretest_inputs.csv` marks `utils.R` and `frs_db_query.R` as "any" (mark the pin bump's issue in link, not here).

Closed by: the pull request for branch 320-backlog-move-3-frs-habitat-job-plumbing
