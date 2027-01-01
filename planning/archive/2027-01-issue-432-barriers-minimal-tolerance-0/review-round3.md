## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose under every H3 of `## Mechanisms` (table rows skipped); "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the claim around it". 23 other headings not read.
- `code-check-r.md` (the longer ones cut after their first few thousand characters): "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A database driver's value is not a base R type — and it fails twice"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "Postgres row order is never fixed unless the query fixes it"; "Verify a float-formatting fix in its consumer"; "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL as bare words"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `skip_if_not()` skips only its own `test_that()` block"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's". 133 headings not read.
- `code-check-shell.md` (same cut): "A failed `git fetch` leaves the comparison you make next reading stale refs"; "`gh api` prints an HTTP error's body on stdout"; "`a && b || c` runs `c` when any step before the `||` fails"; "A `git push` can land and still report failure". 77 headings not read.
- `code-check-spatial.md`: none (no terra, sf, bcdata or GDAL call in the diff). 103 headings not read.

index, diff and changed files read from file.

## Clean

No issues found.

## Mechanism behind the earlier findings

Each earlier sentence restated a behaviour from the case in hand instead of from everything that decides it:

- The help stated what happens to a row (it is kept) from one predicate that only says which pairs are compared. A row's fate depends on every other row.
- The plan put a two-code condition into words from the example in mind instead of transcribing the function's tributary arm (`wscode > localcode AND NOT wscode <@ localcode`).
- The recipe stated what is true of this issue's test file as true of any run, when each test file chooses its own connection.

The shared assumption: the well-behaved pair (one position, codes `100`/`100`, nothing else on the line, this one test file) stands for the whole population.

## Every place it reaches

Holds against the clause or the function body:

- Help and `.Rd`: "none of them removes another, whatever their codes" (earlier hit 1, as reworded); "A barrier downstream of them still removes them"; the tiny-tolerance sentence (`1e6 + 1e-12 == 1e6`, and the function's only use of `tolerance` with `include_equivalents` false is the same-line sum).
- `R/frs_barriers_minimal.R` comment above `same_position`.
- All test names and test comments, including "no FWA rows are read". The five live expectations and "the second case is the one that passes today" follow from the 10 and 11 argument bodies.
- `task_plan.md`: the NULL sentence; the identical-rows condition (earlier hit 2, as reworded); the run recipe (earlier hit 3, as reworded); the list of restored faults against the test named for each.
- `findings.md`: every row of the measured table; the 1e-12 and 5e-14 sentence (earlier hit 4); the clause-at-every-tolerance and measure-only sentences.
- `review-plan.md` item 5: the bold headline gives the short condition and the next sentence completes it.
- `progress.md`: mocked counts (17 passed, 8 skipped, re-run here; table-name guard 33 passed); the order line is in both issue bodies.
- Commit messages: the statement above 0 keeps its text; the clause test fails until the fix.

Wider than the case it was written from, but none changes behaviour or misleads a caller (records and shorthand, not findings):

- `task_plan.md` "Keyed on the measure alone it would keep a tributary barrier above a mainstem one": true at the same measure, which is the test case.
- `task_plan.md` intro "Access above them is no longer blocked" and commit 01e08825 "nothing blocked access above them": true when no barrier lies lower.
- `findings.md` "so all of them stay" (two places) and "under which ... both are kept": quoted issue and backlog text. The decisions in `task_plan.md` carry the narrower statement.
- The run recipe assumes `PGSERVICE` is unset, since a service file's port wins over `PGPORT`. It is unset in R on this machine.

Not checked: the live tests (owed), #435's planned loop, what link's tests read, `lintr` and `check_pkgdown()` (round 2 ran `lintr`; no code has changed since round 1's fix).

Private text: read the added lines for home paths, host names, ports of our services, private repository names and account mentions; found nothing.
