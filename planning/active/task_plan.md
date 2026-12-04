# Task: Backlog move 9: link guard (#354)

**If we do it:** a fresh pull request that would break link fails its own checks, and a change to an internal link calls fails a fresh test. **If we never do:** every merge needs link's suite run by hand, and a change link cannot survive is found at link's next pin bump.

This is move 9 of `planning/backlog.md` (#338): one batch (Batch 10, link guard), members #329 and #328, one phase, one PR. The PR closes #354, #328 and #329 (the last once its second part is filed as its own issue).

## Decided at the gate

No plan gate in this pane: a coordinator-dispatched `park review` (2026-12-03), parked for the coordinator's plan gate. Every decision below is a mechanism the planning session decided (mechanism is a promoted class); the owner can overturn any of them at the resume. The Plan review's corrections are folded in and marked "(review)"; `review-plan.md` has each finding and its verdict.

- **#328, where the workflow lives: in this repo**, `.github/workflows/link-tests.yaml`, beside `R-CMD-check.yaml`, marked at its top as its own and saying why (the shared workflows repo's convention, review). One package pair needs it today. If a second pair asks, moving it to the shared workflows repo is a move of the file and its script, not a redesign.
- **#329, its second part (export the four internals, or give link exported equivalents): filed as its own issue** naming move 9, placed nowhere in `planning/backlog.md`, as the body's split rule says. Filing commits to nothing: whether to export is that issue's own gate. This move touches no `R/`, `NAMESPACE`, `man/` or `_pkgdown.yml`.
- **fresh takes no dependency on link.** The contract test pins the four internals statically. Drift is caught both ways inside the new workflow (review): link's own test "each declared internal's formals equal the installed fresh's" catches a fresh signature change, and `link_tests.R run` compares link's `.lnk_fresh_required_internal_formals()` with fresh's list after link loads, catching an internal link adds or drops. Reading link's list from fresh's own tests would need link in `Suggests`, a circular pin. So fresh's list lives in one place both read: `tests/testthat/link_internals.R`, a plain R file that the contract test and the script both `source()`. It is not a `helper-` file, so testthat does not load it on its own.
- **Formals are pinned exactly**, a trailing optional argument included, as link's own test does. link calls three of the four positionally, so order is load-bearing, and an exact pin makes any change a deliberate edit.
- **What counts as a regression.** A test, keyed by file, test name and occurrence, that has no failure or error against the base and has one against the PR; or one that is present against the base and absent against the PR. A failure is `failed > 0 | error`, since testthat counts an uncaught error under `error`, not `failed`. An error outside any `test_that()` comes back from ListReporter with test name `NA`; the script writes it as `<file-level>` so it keys like any other (review). The job fails when:
  - any test regresses;
  - the PR run produced no results, or no CSV (a crash, a kill, an R error before the first test), while the base run did;
  - neither run produced results (review): a link that cannot load tests nothing, and a check that is green on that fails toward pass;
  - link's list of internals differs from fresh's.
  Reported but not failed: tests failing against both (link's own); tests that ran against the base and skipped against the PR, or ran fewer expectations (review: link skips some tests when a fresh `extdata` file is missing, `test-dictionaries.R:135`). #328 asks to fail only on pass-to-fail, so a pass-to-skip is listed, not failed.
- **Flaky tests are re-run once before failing** (review: link has timing- and process-based tests). The files holding a regression run again against both libraries; a regression must hold in the re-run to fail the job.
- **The base side is the PR's base ref** (`github.base_ref`), not literally `main`, so a stacked PR compares against what it would merge into; `workflow_dispatch` falls back to `main` (review).
- **Each run gets its own link checkout and its own `R_USER_CACHE_DIR`** (review): link's suite under `devtools::test()` runs `data-raw/` tests that spawn processes in the source tree and read its `git status`, and link caches under `tools::R_user_dir()`. After each run the script asserts `git -C <link> status --porcelain` is empty. All checkouts get explicit sibling `path:` values; link's must keep `refs/remotes/origin/main` (its `test-lnk_vocabulary.R` reads it).
- **Each fresh is installed into its own library** (`R CMD INSTALL --library=<lib>`). After `setup-r-dependencies`, `remove.packages("fresh")` takes out the `v0.58.0` link's `Remotes:` pulled in, as #328's "except fresh" says, so loading the wrong library is an error rather than a silent old fresh (review). Each run asserts `find.package("fresh")` before the tests and `getNamespaceInfo("fresh", "path")` after them both resolve into its library, and prints the sha of the fresh checkout it installed (review: base and PR usually share a version, so the version proves nothing).
- **Dependency setup copies the shared workflows repo's runner** (review): `ubuntu-24.04`, `use-public-rspm: true` (binaries, so sf and duckdb do not compile), `GITHUB_PAT: ${{ github.token }}` (read-only on a fork PR) and `extra-packages: any::devtools, any::testthat, deps::../fresh-pr, deps::../fresh-base`, so neither fresh's own dependencies are missing and pak resolves no second ref for fresh.
- **No escape hatch for a deliberate coordinated break** (review raised it). The check is not a required status check, so a fresh PR that changes an internal on purpose, with link's matching PR waiting, merges red, and its body names link's PR. If the owner makes the check required (open decision 1), a label that turns the failure into a report comes with that change.
- **`pull_request`, not `pull_request_target`**, with `permissions: read-all`: no secret is needed, and fork code never runs with a write token.
- **No NEWS bullet and no version bump**: nothing installed changes. The `sync-link-rules` workflow shipped the same way.
- **Members**: #329 and #328 both read FREE on 2026-12-03.

## Open decisions

1. **Should `link-tests` become a required status check on `main`?** Without it, a red run warns but blocks no merge. With it, every PR (planning-only ones included) waits on two runs of link's suite, about 10 minutes each, and a deliberate coordinated break needs the label hatch above. The build ships it as an ordinary check either way; making it required is a repository setting, done after the merge. Recommended: not yet. Watch a few weeks of runs for flakiness first.
2. **Should `CLAUDE.md` say what the check does not cover?** The issue says `CLAUDE.md` needs no edit. But the workflow runs only link's tests that need no database: the hand check for #318 ran 1,492 tests against a local fwapg, and the runner has none. `CLAUDE.md` says "#328 automates the suite run", and `planning/backlog.md` has later moves treat move 9's workflow as the link check. So a fresh change on a database path could be taken as covered when it is not. Recommended: add one sentence to the link paragraph: the workflow covers link's tests that need no database, and a change on a database path still gets the hand run. This touches `CLAUDE.md`, beyond the issue's Touches line.

## Phase 1: Batch 10, link guard (#329, #328)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 354 354-backlog-move-9-link-guard --batch 10` (`T` from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers first: the issue body's last `### Answered at the plan gate` subsection, if any. Record each under "Decided at the gate", take it out of `## Open decisions` (the last one out takes the heading with it), and fold any change into the checkboxes below before building.

### #329: the contract test

- [ ] Write `tests/testthat/link_internals.R`: `frs_link_internals <- list(...)`, the four internals and their formals in order, each with a comment naming its link call site and how link passes the arguments:
  - `.frs_run_connectivity(conn, table, habitat, species, params, params_fresh, verbose)`: `lnk_pipeline_connect()`, `conn` positionally, the rest by name (review);
  - `.frs_habitat_models(wsg_codes, params_method)`: `.lnk_wsg_model()` in link's `R/lnk_config.R`, positionally;
  - `.frs_near_river_specs(params, species, models)`: `.lnk_near_river_pairs()` in link's `R/lnk_discharge.R`, positionally;
  - `.frs_sql_num(x)`: `.lnk_near_river_pair_sets()` in link's `R/lnk_persist_write.R`, positionally, through `vapply()`.
  A header says editing this list means link needs a matching change to its own list of internals, and the link-tests workflow will show it.
- [ ] Write `tests/testthat/test-link_contract.R`. It sources `link_internals.R` (`test_path()`). It asserts the list holds exactly these four names, and that `names(formals(<fn>))` is identical to each entry.
- [ ] Pin the return shapes a test can show without a database, each assertion labelled with its link call site:
  - `.frs_habitat_models()`: a character vector the length of its input, values in `cw` / `mad`, zero-length included. link unnames it, so names are not pinned (review).
  - `.frs_near_river_specs()`: called with `models = c("cw", "mad")` as link's persist path does (review). It returns a data frame with character `measure` and numeric `threshold` and `distance_max`, typed at zero rows too.
  - `.frs_sql_num()`: one string out for a scalar in; `Inf` and `-Inf` give the infinity literals. The literal is scalar only (`.frs_sql_num(c(1, Inf))` gives `"Inf"`, measured), and link calls it on scalars, so no vector assertion (review).
  - `.frs_run_connectivity()`: forwards each argument, `verbose` included, to `frs_habitat_connect()`, shown with `local_mocked_bindings()`. link ignores the return value, so only the forwarding is pinned (review).
- [ ] Mutation proof, in a scratch worktree. Each of these turns at least one assertion red:
  - rename one formal of each internal;
  - reorder `.frs_habitat_models()`'s two formals;
  - add a trailing optional formal to `.frs_sql_num()`;
  - drop `verbose = verbose` from `.frs_run_connectivity()` (review);
  - return numeric from `.frs_habitat_models()`;
  - drop a column from `.frs_near_river_specs()`;
  - return the bare `Inf` from `.frs_sql_num()`.
  Record the table in `findings.md`.
- [ ] `/code-check`, commit.

### #328: link's suite against every pull request

- [ ] Write `.github/scripts/link_tests.R` with two modes:
  - `run <link_dir> <lib> <fresh_dir> <out.csv>`: asserts `find.package("fresh")` is in `<lib>`, prints `<fresh_dir>`'s sha and fresh's version and path, runs `devtools::test(<link_dir>, reporter = "check", stop_on_failure = FALSE)`, takes `as.data.frame()` of its return value, and writes one row per test (file, test, occurrence, nb, failed, error, skipped), with an `NA` test name written as `<file-level>`. It then asserts that `getNamespaceInfo("fresh", "path")` is in `<lib>` and that `git -C <link_dir> status --porcelain` is empty. It sources `tests/testthat/link_internals.R` and compares it with `link:::.lnk_fresh_required_internal_formals()`, writing any difference to the CSV's sidecar. On an R error before results, it writes a "did not run" marker. It exits 0 whenever it has written results or the marker, so `compare` always runs (review). The non-silent reporter shows where a hang sits (review); `test_files_serial()` adds its own ListReporter, so the results still come back.
  - `compare <base.csv> <pr.csv>`: prints both totals. It lists failures against both, and pass-to-skip and fewer-expectation tests, as reports. It lists regressions under the rule above. It exits 1 on any condition the rule names, a missing CSV counting as "did not run". Before exiting 1 on regressions, it re-runs the files holding them once against both libraries (through `run` with `filter =`), and fails only on regressions that hold.
- [ ] Prove `compare` on fixture CSVs (in a scratch directory, not committed). Expected exit for each case:

  | case | exit |
  |---|---|
  | identical runs | 0 |
  | passes against the base, fails against the PR | 1 |
  | error-only failure (`failed = 0`, `error = TRUE`) | 1 |
  | fails against both | 0, listed |
  | present against the base, absent against the PR | 1 |
  | a `<file-level>` error row only against the PR | 1 |
  | runs against the base, skips against the PR | 0, listed |
  | the PR run did not run, or has no CSV | 1 |
  | neither run ran | 1 |
  | the lists of internals differ | 1 |

  Then mutate each arm away and show one case goes green. Record in `findings.md`.
- [ ] Local dry run of the script, with `CI=true` and no database reachable (so the counts match CI's; the local fwapg would otherwise run link's database tests, review):
  - link's suite against fresh `main` in two libraries: zero regressions. Its count sits near link's suite size: about 1,706 `test_that()` calls in link's tests; #328 counted 1,492 at an older link.
  - against a scratch fresh with `.frs_sql_num()`'s formal renamed: link's preflight tests regress, and the comparison names them.
  Time each run with `date -u`. The timings set `timeout-minutes` in the next step (review: dry run before the YAML).
- [ ] Write `.github/workflows/link-tests.yaml`. Settings:
  - a header marking it as this repo's own, and why;
  - triggers `on: pull_request` and `workflow_dispatch`;
  - `permissions: read-all`;
  - a `concurrency` group per ref, with `cancel-in-progress: true`;
  - `runs-on: ubuntu-24.04`, `timeout-minutes` set from the dry run, `defaults: run: shell: bash`;
  - `GITHUB_PAT: ${{ github.token }}`.

  Steps:
  - check out the PR's fresh, the base ref's fresh and link's default branch twice, each at an explicit sibling `path:`;
  - `r-lib/actions/setup-r` with `use-public-rspm: true`;
  - `setup-r-dependencies` with link's directory as `working-directory` and the `extra-packages` above;
  - `remove.packages("fresh")`, then `R CMD INSTALL --library` each fresh into its own library;
  - `link_tests.R run` twice, each with its own library on `R_LIBS`, its own link checkout and its own `R_USER_CACHE_DIR`;
  - `link_tests.R compare`, with `if: ${{ !cancelled() }}`.

  Print link's sha.
- [ ] `lintr::lint(".github/scripts/link_tests.R")` clean: `lint_package()` does not reach `.github/` (review). Then `/code-check`, commit.
- [ ] CI proof, after the push. This PR's own link-tests run is green, with both runs' totals and fresh shas in its log; that proves the plumbing. A throwaway draft PR off this branch renames `.frs_sql_num()`'s formal. It must go red, naming link's `test-lnk_preflight_fresh.R` tests and the internals-list check, which also proves the PR side loaded the PR's fresh. Close it and delete its branch. Record both run ids in `findings.md`.
- [ ] File #329's second part (export the four internals, or give link exported equivalents) as its own issue naming move 9, placed nowhere in `planning/backlog.md`. Edit #329's body to point at it.

## Owed at the end (reported, done after merge)

- [ ] Report open decision 1's answer: if the owner said yes, set `link-tests` as a required status check on `main` (a repository setting, done once the workflow is on `main`) and add the label hatch it needs. Otherwise report that it stays an ordinary check.

## Validation

- [ ] Tests pass (`devtools::test()`; the new file runs without a database)
- [ ] `lintr::lint_package()` adds no lint, compared per file and line against `main`, and `.github/scripts/link_tests.R` lints clean
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The contract test: the mutation table, each mutation red.
- The comparison: the fixture table and the per-arm mutation, each arm load-bearing.
- The workflow: one green run on this PR and one red run on a throwaway PR that breaks an internal link pins, both run ids recorded.
- link unaffected: this branch changes no file link reaches (`tests/`, `.github/`, `planning/`, and `CLAUDE.md` if open decision 2 says so), checked with `git diff --stat origin/main...HEAD` before the PR.
