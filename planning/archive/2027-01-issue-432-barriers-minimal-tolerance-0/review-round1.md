## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose under every H3 of `## Mechanisms` (table rows skipped); "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 22 other headings not read.
- `code-check-r.md`: "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "A database driver's value is not a base R type"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Postgres row order is never fixed unless the query fixes it"; "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL as bare words"; "Verify a float-formatting fix in its consumer"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "A `function(...)` mock hides arguments the real callee no longer accepts". 133 headings not read.
- `code-check-shell.md`: "`gh` CLI"; "A failed `git fetch` leaves the comparison you make next reading stale refs"; "A `git push` can land and still report failure"; "`gh api` prints an HTTP error's body on stdout". 77 headings not read.
- `code-check-spatial.md`: none (no terra, sf, bcdata or GDAL call in the diff). 103 headings not read.

index, diff and changed files read from file.

## Findings

- **[severity: fragile]** R/frs_barriers_minimal.R:28-30 (and man/frs_barriers_minimal.Rd, the same sentence): "At `0`, rows at one position ... are not compared with each other, so all of them are kept, whatever their codes." The second half is not true of the code. The clause only stops rows at one position from removing **each other**. A row at another position can still remove them, on the same line lower down or from a downstream line. The branch's own live test "tolerance 0 removes two rows at one position above another row" expects exactly that: two rows at 1000 m above one at 600 m, and both are removed. With differing codes, such a third row can also remove one of the pair and not the other. A caller reading the help would expect those barriers in `to`. Suggested wording: "so none of them removes another, whatever their codes; a barrier downstream of them still removes them". The same over-broad "so all are kept / all of them stay" is in planning/active/task_plan.md (the decision at tolerance 0 and the Phase 2 `@param` step) and planning/active/findings.md (the proposed task and the sweep bullet); there it is a design note and matters less.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else found.

## What was checked and held

- SQL: four `%s` and four arguments in the right order (`to`, `to`, `same_position`, tolerance); no literal `%` in the template or the clause. Above 0 the statement is the one on `origin/main`.
- NULL semantics: `(...) IS NOT TRUE` is true when the key or measure comparison is unknown, so such a row is compared as before.
- Live tests: the expected ids of all five cases follow from the 10/11-argument `fwa_upstream()` bodies in fwapg's `db/schema.sql` (read by hand; no database query). The "today" and tolerance 1 columns of the table in findings.md also follow, as does "the second case is the one that passes today".
- Help, tiny tolerance: `1e6 + 1e-12 == 1e6` is TRUE in R.
- Mocked tests: run on a `git archive` copy in the scratchpad with the connection pointed at a closed port: 17 passed, 0 failed, 0 errors, 8 skipped, as progress.md says.
- Not verified: the live tests (owed, as known), and progress.md's `lintr` counts and `check_pkgdown()` result.
- Private text: searched the added lines for home paths, host names, private repository names and account mentions; found nothing.
