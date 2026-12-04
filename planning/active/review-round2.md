# Code-check round 2: link guard (#328, #329)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of the 30 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs", none read beyond the index line.
- code-check-r.md, read in full: "`on.exit()` at a script's top level never fires"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "pak Behavior"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`normalizePath()` renames through a symlink and returns a missing path as it was"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "testthat's failure snapshots land in `tests/` and ride in on `git add -A`". That is 16 headings read; the rest were not.
- code-check-shell.md, read in full: "Git plumbing calls whose default answers a different question"; "A failed `git fetch` leaves the comparison you make next reading stale refs"; "A fetch can fail and still deliver the commit, so when you need an object, test the object"; "An Actions `run:` step with no `shell:` has no `pipefail`". That is 4 headings read; the rest were not.
- code-check-spatial.md: no heading applies (no spatial code in the diff). None read.

## What the verdict is computed from, against what it claims

The claim (CLAUDE.md, workflow header): this fresh PR does not change link's outputs or stop a link run.

| verdict input | covers | does not cover |
|---|---|---|
| link's default-branch suite, runner without a DB, base fresh vs PR fresh, compared pass to fail and present to absent, with a per-file re-run | every link test that needs no DB and asserts on a fresh call | DB paths and output values (accepted); link's production pin (accepted); pass to skip (accepted); tests already failing against the base (accepted) |
| internals string: link's `.lnk_fresh_required_internal_formals()` vs the PR's `link_internals.R`, failing only when it differs from the base's string | a PR that edits `link_internals.R` out of step with link | the installed formals. link's own exact test (`test-lnk_preflight_fresh.R`) covers those, and so does fresh's contract test in the separate R-CMD-check workflow |
| `test-link_contract.R`, which runs in R-CMD-check and not in this workflow | the four internals' formals, the return shapes, and `.frs_run_connectivity`'s forwarding | see finding 1: the name of the callee formal that is forwarded by name |
| meta: library before and after, link checkout clean | a run that loaded the wrong fresh, or a dirty checkout | (none) |

Ways the guard can pass while link is broken, beyond the accepted ones:
1. Finding 1: a rename of `frs_habitat_connect(verbose)`. Probed.
2. Finding 2: a regression that holds on the PR side in the re-run is dropped when the base also fails that test when run alone.
3. If link renames or removes `.lnk_fresh_required_internal_formals`, both sides read "link has no list", identical, so the internals check goes quiet. Not filed: link's own suite still compares the installed formals exactly.

Ways it can fail while nothing is wrong:
- None new found. I checked:
  - setup-r-dependencies's `.github/pkg.lock` in `link-base`: the action unlinks it after install.
  - testthat's `_problems/` on a failing base: link gitignores it.
  - the re-run filter's `test-` prefix stripping: every link test file is `test-*.R`.
  - detached vs branch HEAD in the two link checkouts: `.lnk_read_git_head` handles both, and the vocabulary test reads only `origin/main`, which both now have.
- Not ruled out: a link test whose name or result depends on checkout shape (shallow, detached `link-pr` vs branch `link-base`). The local dry run used different checkouts, so it cannot show this. The first GitHub run will.

## Findings

- **[severity: bug]** tests/testthat/test-link_contract.R:66-84 (round-1 fix 1). The new pin covers `names(formals(frs_habitat_connect))[1:6]`, the positional ones. The seventh argument `.frs_run_connectivity` forwards goes by name (`verbose = verbose`), and the `...` mock accepts any name, so the callee's `verbose` formal is pinned by nothing.
  - **Probed** in a detached worktree: renamed `frs_habitat_connect(verbose = TRUE)` to `quiet = FALSE`. All 6 blocks of `test-link_contract.R` passed (0 failed, 0 error). A real `.frs_run_connectivity(..., verbose = FALSE)` then errors with `unused argument (verbose = verbose)`, which is what link's `lnk_pipeline_connect()` would hit.
  - link's suite cannot catch it on the runner: a code search of link finds no non-DB test that calls `.frs_run_connectivity`.
  - The only remaining signal is an R CMD check codetools NOTE.
  - Fix: assert `"verbose" %in% names(formals(frs_habitat_connect))`. More generally, assert that every named argument the mock records is a formal of the real callee, as the rule prescribes.
  - **Rule:** code-check-r.md "A `function(...)` mock hides arguments the real callee no longer accepts" ; code-check.md "A fixture that cannot reach the failure mode"
  - **Inside a round-1 fix?** yes (fix 1)

- **[severity: fragile]** .github/scripts/link_tests.R:251-262 (the re-run's `held` logic). `held` keeps only regressions that `regressions(b2, p2)` reports again, and a key failing on both sides of the re-run is excluded from `reg2`. A test with these three results is filed under "Did not hold in the re-run (flaky)" and the job passes:
  - passes against the base in the full run;
  - fails against the PR in the full run;
  - fails on both sides in the per-file re-run, because it depends on an earlier file's state.

  The PR side reproduced the failure; it was the base side that changed. This differs from the accepted case, in which the regression itself does not show in the re-run. If the accepted decision is meant to cover it, say so in the header comment. Otherwise, before calling a failure flaky, require it to pass in `p2` (a key that fails in `p2` and passes in `b`). The probe was reading the code path; I did not run it.
  - **Rule:** code-check.md "A guard that fails toward pass"
  - **Inside a round-1 fix?** no

- **[severity: fragile]** .github/workflows/link-tests.yaml:10-14 (header comment, left stale by round-1 fix 3). It says the job fails "when link's list of fresh internals differs from tests/testthat/link_internals.R". Since fix 3 it fails only when the PR's result is not "same" and also differs from the base's. A PR that leaves an existing mismatch in place passes, so the comment is wrong in the pass direction. `link_tests.R`'s header was updated; this one was not. It is documentation only, and is reported because it states the guard's verdict.
  - **Rule:** code-check.md "A guard that fails toward pass" (a comment stating a property is an unexecuted claim) ; code-check.md "A fix lands in one of two callers that share a harness"
  - **Inside a round-1 fix?** yes (fix 3)

Round-1 fixes 2, 4 and 5 were checked and no defect was found:
- Fix 2: zero-row base frame. Every PR failure counts, and a re-run whose base side also fails keeps the first result.
- Fix 4: `update-ref` points both checkouts' `origin/main` at the sha both hold, and `|| exit 1` runs under `-eo pipefail`.
- Fix 5: `fetch-depth: 2` makes `HEAD^1` resolvable on the merge commit, and the dispatch path uses `main`.

index, diff and changed files read from file
