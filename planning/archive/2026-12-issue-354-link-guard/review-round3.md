# Code-check round 3: link guard (#328, #329)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Not read: the 25 H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs".
- code-check-r.md, 12 headings read: "`on.exit()` at a script's top level never fires"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "testthat's failure snapshots land in `tests/` and ride in on `git add -A`". 124 not read.
- code-check-shell.md, 3 headings read: "Git plumbing calls whose default answers a different question"; "A fetch can fail and still deliver the commit, so when you need an object, test the object"; "An Actions `run:` step with no `shell:` has no `pipefail`". 74 not read.
- code-check-spatial.md: no heading applies (no spatial code in the diff). 0 read.

## Mechanism

Both candidates are confirmed, and they share one root. Every check in this diff is a
**differential**: base against PR, first PR run against the re-run, link's list against
fresh's file. Each one rests on an unwritten premise: the two sides differ **only in the
thing under test**. The earlier rounds' bugs are breaches of that premise:

- one side moved: the base tip, link's `origin/main`, link's second fetch;
- one side was a stand-in for the thing it names: a `...` mock standing for the callee, the
  PR side alone standing for "this PR's difference", the prose header;
- the re-run compared both sides again when only one side was in question.

The R1 internals fix opened the other side of the premise. Cancelling everything the two
sides share removes link-side drift, but it also removes **an instrument that fails the
same way on both sides**. That is the mirror of mechanism (a). The checklist's "treat
unreadable as a third state" applies to it (code-check.md, "A guard that fails toward
pass").

| place it reaches | sound now? | why |
|---|---|---|
| fresh base vs PR: base pinned to the merge commit's `HEAD^1`, which a re-run keeps (same `GITHUB_SHA`) | yes | `fetch-depth: 2` holds the parent; a dispatch compares against main by design |
| link source: one sha, two checkouts, `origin/main` pointed at that sha in both | yes | an empty sha fails `update-ref ... \|\| exit 1` loudly |
| link checkout state: `link-base` is on branch `main`, `link-pr` is detached | yes | no link test reads the branch name (grepped `abbrev-ref`, `symbolic-ref`); `.lnk_pkg_git_state()` and `origin/main` reads give the same sha either way |
| dependency library: shared, so both runs see one set of dependency versions | yes | it holds the non-fresh packages fixed; fresh is removed, and `in_lib` asserts each run's fresh before and after |
| `setup-r-dependencies` runs in `link-base` only | yes | it unlinks its `.github/pkg.lock` after the install (action.yaml at v2), so `link-base` stays clean |
| environment: `NOT_CRAN`, `GITHUB_PAT` and `CI` are job-level, only `R_LIBS` differs | yes | the re-run child gets `R_LIBS` through `env =` and the rest by inheritance |
| cache dir: one per checkout, both cold for the two whole-suite runs | yes for base vs PR; the **re-run** finds `link-pr-cache` warm | link writes to `R_user_dir("link","cache")` only on database paths, which skip on the runner; latent only |
| re-run filter: file stems compared with testthat's `context_name()` | yes | every link test file is named `test-*`; an unexpected character stops `compare` with status 1 |
| re-run verdict: a test that is "not failing" is read as "passes" | mostly | a regression whose re-run **skips** is dropped as flaky. link's only variable skips are `skip_on_ci()` (constant on a runner) and one `skip_if_offline()`, so this is latent |
| dirty check on each side | yes, toward abort | link gitignores `_problems/`; a link test that dirtied its own checkout would fail every fresh PR (the R1 shape, loud rather than silent). None does today (grepped writes under `test_path`, `system.file` and `inst/`) |
| internals: link's list vs the PR's `link_internals.R`, exempted when the base side reads the same | **no** | see finding 1: any non-`differ` state both sides share cancels |
| `.frs_run_connectivity` mock (R1/R2 fix) | yes | the first six of the real formals are read before the mock is installed; the forwarded values are compared positionally; the only named argument is pinned to exactly `verbose`, and that name is checked against the real callee |
| prose: the script header, the workflow header, CLAUDE.md, the `link_internals.R` comment | yes | each matches the code, apart from the internals exemption, which only finding 1 changes |

## Findings

- **[severity: fragile]** .github/scripts/link_tests.R:231-232 (and 121-140): the internals check passes whenever the PR's and the base's `meta$internals` strings are identical, whatever the state. Both sides read **the same link** with **the same script**. So a link-side change that breaks the check shows up identically on both sides, and the check stops checking without saying so:
  - link renames `.lnk_fresh_required_internal_formals()`: both sides read `"link has no list"`;
  - link gives that function a required argument: `link_fn()` errors after `meta$ran <- "yes"`, `on.exit` writes `internals: NA`, and both sides read `"NA"`;
  - the same happens for any other error in that block.
  Probed with synthetic meta files, both sides `link has no list`, then both `NA`: each time `compare` printed "No regression in link's suite." and exited 0. Before the R1 fix, a PR side that was not `"same"` failed the job, so both cases would have been caught. Fix: exempt only a shared **difference** and fail every other non-`"same"` state, e.g. `!identical(pr, "same") && !(startsWith(pr, "differ") && identical(pr, base))`. Alternatively, wrap the internals block in its own `tryCatch` so an error there writes a value that cannot match, rather than `NA`.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside a previous round's fix?** yes (R1: "the internals check failed every PR once main and link disagreed", fixed by comparing against the base side)

No other real issue found. The places marked latent in the table above are noted, not
reported.

index, diff and changed files read from file
