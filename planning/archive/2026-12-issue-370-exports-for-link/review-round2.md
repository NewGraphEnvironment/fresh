# Review round 2: branch diff against e7efe4a9 (#370)

## Checklist read
- code-check-infra.md: in full.
- code-check-r.md, by heading, 19 read, 117 not: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks" (its last lines not read), "`lintr` also resolves against the installed package, not the source tree", "A database driver's value is not a base R type — and it fails twice", "A scalar helper called from `glue()` or `mutate()` recycles instead of erroring", "`expect_false(identical(x, y))` cannot fail when the two are different types", "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `function(...)` mock hides arguments the real callee no longer accepts".
- code-check.md, 16 of 39 read: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 23 not read.
- code-check-shell.md: none of 77 read; the only shell-side change is a workflow comment.
- code-check-spatial.md: none of 101 read; no spatial call in the diff.
- index, diff and changed files read from file

## Clean
No issues found.

## What was checked
- The five round 1 fixes, each against the code. `models`: `.frs_near_river_resolve()` and the size-test condition in `.frs_rule_near_river()` give both halves of the sentence. Infinite value: `.frs_build_ranges()` puts `Inf` at the top of a channel width range whose maximum is blank. `x`: a list of one is unwrapped, a longer one refused. Test header: `frs_habitat_models()` is only the call, the other two check first. CLAUDE.md: the utils.R line names the two exports in that file.
- Run in an archive copy of HEAD: the bundled rules give no pair for any species under either model; the chinook example gives one row (discharge, 3, 1000) and the predicate it implies; the bundled method table is all `cw`; a missing group code is `cw` even beside an `NA` key; `options(OutDec = ",")` changes nothing. The rows of the edge-input table in findings.md that I ran (all but the `bit64` type row, the `"ZZ"` / `NULL` species rows and the `NA` / `NULL` group rows) match.
- `test-link_exports.R`: 11 tests, `test-link_contract.R`: 5 tests; no failure, error or skip. Five mutants each turned the expected test red: list unwrapped with `unlist()`, `models` ignored, the type test on `models` dropped, 15 digits, result unnamed.
- link at origin/main c5acfc0f: the three call sites and the two tests that call the internals pass nothing the exports refuse; its preflight lists the same three internals, with the same formals.
- The contract test and its list are identical to the merge base at 1d968c4f. No internal's code changed. fresh#387 and link#654 exist and are linked from #365.
- Not run: the full suite, `R CMD check`, `pkgdown::check_pkgdown()`, any live-database test, the lint comparison. Their results in progress.md are taken as reported.
