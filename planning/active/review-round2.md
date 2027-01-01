## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose under every H3 of `## Mechanisms` (table rows skipped); "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the claim around it". 23 other headings not read.
- `code-check-r.md`: "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A testthat helper file cannot call a function defined in `setup.R` under `devtools::test()`"; "A `skip_if_not()` skips only its own `test_that()` block"; "A database driver's value is not a base R type — and it fails twice"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Postgres row order is never fixed unless the query fixes it"; "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL as bare words"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "A `function(...)` mock hides arguments the real callee no longer accepts". 133 headings not read.
- `code-check-shell.md`: "`gh` CLI"; "A failed `git fetch` leaves the comparison you make next reading stale refs"; "`gh api` prints an HTTP error's body on stdout"; "`a && b || c` runs `c` when any step before the `||` fails". 77 headings not read.
- `code-check-spatial.md`: none (no terra, sf, bcdata or GDAL call in the diff). 103 headings not read.

index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:28-29: "Identical rows are still both deleted at any tolerance above 0 where the local code sorts below the watershed code and is not under it." The condition is the wrong way round. For two identical rows with unequal codes, the 11-argument `fwa_upstream()` returns TRUE above 0 only through its tributary arm: `wscode > localcode AND NOT wscode <@ localcode`. So it is the watershed code that must not be under the local code. Counterexample to the sentence as written: local code `100`, watershed code `100.300000`. The local code sorts below and is not under the watershed code, yet both rows are kept, because the watershed code is under the local code. Read literally, "the local code is not under it" adds nothing, since a descendant never sorts below its ancestor. Suggested wording: "where the watershed code sorts above the local code and is not under it". The shorter form in planning/active/review-plan.md:17-18 (finding 5, "where the local code sorts below the watershed code") drops the condition altogether. The code is not affected.
  - **Rule:** none

- **[severity: fragile]** planning/active/task_plan.md:46-50: "point `PG*` at a closed port inside R ... before loading, so the live tests skip", given as the way to run the mocked tests while the shared database is held. This is true of `test-frs_barriers_minimal.R` alone, and not of a wider run. The `local_fwapg()` tests (test-frs_fwapg_conn.R, test-frs_fwapg_gate.R, test-frs_migration_trial.R, test-frs_network_features-local.R) connect through `FRESH_PG*`, whose defaults are the local fwapg, so they would connect to the database the paragraph says to leave alone. `bcfp_conn()` in test-frs_network_features-live.R also ignores `PG*`. Anyone who applies the recipe to `devtools::test()` while the database is held reaches it. Either limit the sentence to this one test file, or add `FRESH_PGPORT` to the `Sys.setenv()` call.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing found in the R code, the help text, the tests or the test helper.

## What was checked and held

- SQL: four `%s` and four arguments in order. With `""` the statement is the one on `origin/main`.
- `tolerance`: `NA` and `NaN` stop at the existing validation line with an error, so neither reaches `tolerance == 0`.
- Live tests, by reading the function bodies in fwapg's `db/schema.sql` (no database query): all five expected id sets follow, and only the second case passes on the old statement. Each restored fault listed under Phase 2 is caught by the test named for it.
- Live helper: the multi-row `INSERT` text, integer types and `sprintf` recycling are right; `on.exit` is registered before the setup and both drops are `IF EXISTS`.
- Help: the reworded sentences ("none of them removes another ... a barrier downstream of them still removes them") match the code. `1e6 + 1e-12 == 1e6` is TRUE.
- Run on `git archive` copies in the scratchpad, with the connections pointed at a closed port: `test-frs_barriers_minimal.R` 17 passed, 0 failed, 0 errors, 8 skipped; `test-test_table_names.R` 33 passed; `lintr` on the two changed files gives 10 lints on `origin/main` and 10 on the branch.
- Minor, not a finding: planning/active/findings.md:49 says 1e-13 "and below" would be absorbed at 1,000 m. 1e-13 itself is not (`1000 + 1e-13 == 1000` is FALSE); 5e-14 is.
- Not verified: the live tests (owed, as known), `pkgdown::check_pkgdown()`, and the edits to the two issue bodies.
- Private text: searched the added lines for home paths, host names, private repository names and account mentions; found nothing.
