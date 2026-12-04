# Findings — Backlog move 9: link guard (#354)

## Issue context

**If we do it:** a fresh pull request that would break link fails its own checks, and a change to an internal link calls fails a fresh test. **If we never do:** every merge needs link's suite run by hand, and a change link cannot survive is found at link's next pin bump.

This is move 9 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 9, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

### Batch 10: Link guard

**Why here:** One oracle, link's own suite and its list of fresh internals. Together they automate the link check this repo's `CLAUDE.md` asks of every merge, which every later move would otherwise do by hand.

**Touches:** a new `tests/testthat/test-link_contract.R`, a new `.github/workflows/link-tests.yaml`

**To decide at the gate:**

- #328: the workflow lives in this repo, or in the shared workflows repo for other package pairs.
- #329: file its second part (export the four internals) as its own issue, or not. Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which this move does not touch.

link's list of internals, read 2026-12-03, names the same four as #329: `.frs_run_connectivity()`, `.frs_habitat_models()`, `.frs_near_river_specs()`, `.frs_sql_num()`. link's side of the pin has shipped. `CLAUDE.md` already names #328 and #329 as the automation, so it needs no edit here. Waits on nothing.

| issue | title |
|---|---|
| #329 | Pin the fresh internals link calls through getFromNamespace() in a contract test |
| #328 | Run link's tests against every fresh pull request |

## Exploration, 2026-12-03

- **link `main` at `3a0eadca`** (version 0.104.0) calls the four internals through `getFromNamespace()`: `R/lnk_pipeline_connect.R:101`, `R/lnk_config.R:410`, `R/lnk_discharge.R:412`, `R/lnk_persist_write.R:377`. Its `.lnk_fresh_required_internal_formals()` (`R/lnk_preflight_fresh.R`) lists exactly:
  - `.frs_run_connectivity`: conn, table, habitat, species, params, params_fresh, verbose
  - `.frs_habitat_models`: wsg_codes, params_method
  - `.frs_near_river_specs`: params, species, models
  - `.frs_sql_num`: x
- fresh `main` at `e3186ad7` (0.60.0) has those formals, in that order: `R/frs_habitat.R:1567`, `R/utils.R:2242`, `R/frs_habitat_predicates.R:389`, `R/utils.R:232`.
- link's `test-lnk_preflight_fresh.R` already asserts, exactly, that each listed internal's formals equal the installed fresh's, and a namespace walk asserts every `getFromNamespace()` call on fresh is a listed internal. So link's suite, run against a fresh PR, catches a changed signature by itself: the workflow is the cross-check that keeps fresh's static list and link's in step.
- link's `lnk_pipeline_connect()` ignores `.frs_run_connectivity()`'s return value (a bare call at line 102), so its shape matters only as "forwards and returns".
- link's database tests skip without one: `tests/testthat/setup.R`'s `skip_if_no_db()` skips on a failed connect, and `helper-fwapg.R` calls `skip_on_ci()`. A GitHub runner has no Postgres listening, so CI covers the mocked and unit tests, as #328 expects.
- link has 116 files under `tests/`. Its runtime dependencies from GitHub (`crate`, `gq`, `wet`, `fresh`) are all public repos, so the workflow needs no token.
- link's `Remotes:` pins `fresh@v0.58.0`, and `Imports:` floors `fresh (>= 0.58.0)`; fresh `main` is above the floor, so `load_all()` of link accepts either per-run fresh.
- fresh's existing tests of these internals (`test-utils.R`, `test-near_river_rules.R`, `test-frs_habitat.R`, `test-frs_bucket_connected.R`, `test-habitat_key_322.R`) test behaviour; none pins the formals or names link.
- `.Rbuildignore` already holds `^\.github$`, so a script under `.github/scripts/` does not ship.
- The `sync-link-rules` workflow shipped with no NEWS bullet: CI-only changes here carry none.

## Resume, 2026-12-04

- link `origin/main` moved to `b424bbdf` since the plan; its `.lnk_fresh_required_internal_formals()` still lists the same four internals with the same formals, and the four call sites are unchanged (`lnk_pipeline_connect()`, `.lnk_wsg_model()`, `.lnk_near_river_pairs()`, `.lnk_near_river_pair_sets()`).
- Members check (`members_check.sh --batch 10`): `FREE #329`, `FREE #328`.

## Contract test mutation proof (#329), 2026-12-04

Scratch worktree of the branch, each mutation applied alone to `R/`, `test-link_contract.R` run under `load_all()` in a fresh `callr` process, then reverted. Unmutated: FAIL 0, PASS 32. Count is tests with `failed > 0 | error`.

| mutation | failing tests |
|---|---|
| rename `.frs_run_connectivity()`'s `params_fresh` | 2 |
| rename `.frs_habitat_models()`'s `params_method` | 1 |
| rename `.frs_near_river_specs()`'s `models` | 1 |
| rename `.frs_sql_num()`'s `x` | 1 |
| reorder `.frs_habitat_models()`'s two formals | 2 |
| add a trailing optional formal to `.frs_sql_num()` | 1 |
| drop `verbose = verbose` from `.frs_run_connectivity()` | 1 |
| return numeric from `.frs_habitat_models()` | 1 |
| drop `distance_max` from `.frs_near_river_specs()` | 1 |
| return the bare `sprintf()` for `Inf` from `.frs_sql_num()` | 1 |

## `compare` fixture proof (#328), 2026-12-04

Fixture CSVs and meta files in a scratch directory (not committed), `link_tests.R compare base pr` per case, exit status read:

| case | expected | exit |
|---|---|---|
| identical runs | 0 | 0 |
| passes against the base, fails against the PR | 1 | 1 |
| error-only failure (`failed = 0`, `error = TRUE`) | 1 | 1 |
| fails against both | 0, listed | 0 |
| present against the base, absent against the PR | 1 | 1 |
| a `<file-level>` error row only against the PR | 1 | 1 |
| runs against the base, skips against the PR | 0, listed | 0 |
| the PR run did not run (no meta file) | 1 | 1 |
| the PR run has a meta file but no CSV | 1 | 1 |
| neither run ran | 1 | 1 |
| the lists of internals differ | 1 | 1 |
| the PR run loaded fresh from the wrong library | 1 | 1 |
| the PR run left link's checkout dirty | 1 | 1 |

Building the `<file-level>` fixture found a gap in the first draft: regressions were `intersect(passing against the base, failing against the PR)`, so a failure with no base row (a file-level error) passed. They are now every PR failure not failing against the base.

Each arm mutated away in a copy of the script, fixtures re-run:

| arm removed | cases that went wrong |
|---|---|
| `failing()` ignores `error` | error-only, `<file-level>` |
| no newly-failing arm | passes-then-fails, error-only, `<file-level>` |
| newly-failing needs a base row (the first draft) | `<file-level>` |
| no lost-test arm | present-then-absent |
| no PR-did-not-run arm | did not run, no CSV |
| no neither-ran arm | neither ran |
| no internals arm | internals differ |

## Local dry run (#328), 2026-12-04

- link `b424bbdf`, cloned twice from GitHub (each has `refs/remotes/origin/main`); fresh `main` (`e3186ad7`) and this branch (`712d297c`) each installed into its own library; `CI=true`, `R_ENVIRON_USER=/dev/null`, `PGHOST=127.0.0.1 PGPORT=1`.
- **First attempt reached the local fwapg.** link's `skip_if_no_db()` (`tests/testthat/setup.R`) tries a hard-coded `localhost:5432` with its own credentials before `lnk_db_conn()`, so `PG*` cannot turn it off. Stopped it and added `PGSSLMODE=require`: libpq reads it for a parameter the call leaves unset, and the local container has no SSL, so the connect fails as it would on a runner. Second attempt: no `NOTICE` lines in either log.
- Both runs at once on this Mac: 605 s each. 1,724 tests per side, 0 failing, 275 skipped, 6,330 expectations passed. `fresh_lib_before` and `fresh_lib_after` TRUE on both, link's checkouts clean on both. Internals: PR `same`, base `fresh has no list` (main has no `link_internals.R` yet). `compare`: exit 0, "No regression".
- One skip worth knowing: link's `test-pretest.R:576` skips with "no fresh checkout beside link", on both sides; it looks for a sibling directory named `fresh`.
- `timeout-minutes: 60`: two ~10-minute runs in sequence on a slower runner, plus dependency setup and a possible re-run.
- **Broken PR, same setup:** this branch with `.frs_sql_num(x)` renamed to `(value)` and its `link_internals.R` entry edited to match, reinstalled into the PR library. PR run 570 s. `compare` with the six directories: two regressions in link's `test-lnk_preflight_fresh.R` ("passes against the real required set", "each declared internal's formals equal the installed fresh's (#504)"); the re-run of that one file against both libraries (22 tests each, base green, PR 3 failing expectations) held both; the internals check reported `link only: .frs_sql_num(x); fresh only: .frs_sql_num(value)`. Exit 1.


## Code-check round 1, 2026-12-04

Five findings, all fixed (`review-round1.md`):

1. The forwarding mock takes `...`, so a reorder of `frs_habitat_connect()`'s first six formals passed. The test now pins them; reordering `known` before `params_fresh` turns it red (1 failing test, scratch worktree).
2. A base run with no results let the PR pass unchecked. It now counts every PR failure.
3. The internals check failed every PR once `main` and link disagree. It now fails only when the PR's result differs from the base's.
4. The second link checkout fetched link's `main` again, which could have moved. Both checkouts' `origin/main` now point at the pinned sha.
5. The base checkout took the base branch's tip at job start, so a re-run compared against a moved base. It is now the merge commit's first parent.

Fixtures re-run with three new cases (base did not run and the PR fails a test: 1; base did not run and the PR is clean: 0; the same internals difference on both sides: 0): all 16 as expected.

## Code-check round 2, 2026-12-04

Three findings, two inside round-1 fixes (`review-round2.md`), all fixed:

1. (inside fix 1) `verbose` reaches `frs_habitat_connect()` by name through the `...` mock, so renaming the callee's `verbose` passed. The test now checks every name the mock took against the real callee's formals. **My first version of that check read `formals(frs_habitat_connect)` inside `local_mocked_bindings()`, where the name is the mock, so it failed unmutated, and a "red" mutation run against it proved nothing.** The real formals are now read before mocking; unmutated it is green (FAIL 0, PASS 35), and both callee mutations (rename `verbose`; move `known` before `params_fresh`) and all ten from the first table fail at least one test.
2. (inside fix 3) The workflow's header still described the pre-fix internals rule. Rewritten.
3. The re-run compared both sides again, so a test that failed against the base when its file ran alone was dropped as flaky although the PR reproduced the failure. The re-run now runs against the PR only, and a regression is dropped only when its test passes there. `compare` takes the PR's three directories instead of six. Checked with a stand-in package (one test always passing, one failing under an env var): the failing one held and failed the job (exit 1), the other was listed as flaky; with both passing in the re-run, exit 0.

## Code-check round 3 and the enumeration that ended the loop, 2026-12-04

Round 3 (`review-round3.md`) named the mechanism: every check here compares two sides (base and PR, a run and its re-run, link's list and fresh's file, a mock and the real callee, prose and code) and assumes they differ only in the thing under test. Rounds 1 and 2 broke it by one side moving, by a stand-in taken for the real side, and by re-comparing a side that was not in question. Its one finding was inside the round-1 internals fix: the exemption for a difference shared with the base also exempted any state both sides shared, so a link that renamed its list function, or gave it a required argument, read the same on both sides and passed. Fixed: only a shared `differ` string is exempt, every other state fails, and an error from link's function is recorded as "could not be read". The table's one latent item, a test skipped in the re-run counting as passed, is fixed too.

Fixtures, 20 cases now, all as expected; four new: link has no list on both (1), the list unreadable on both (1), the PR drops `link_internals.R` (1), `NA` on both (1). Mutating the `startsWith(..., "differ")` guard to `TRUE` turns three of them wrong. Stand-in package: a test that skips in the re-run is held and fails the job (exit 1).

**Enumeration.** The set is every two-sided comparison and every statement of the failure rule in the diff, taken from the code (each comparison in `link_tests.R`, the workflow and `test-link_contract.R`) and from each file that states the rule. 20 places, each with what shows it sound:

| # | place | evidence |
|---|---|---|
| 1 | fresh's path vs its library, before the tests | fixture "wrong library"; dry run TRUE both sides |
| 2 | fresh's namespace path vs its library, after | same |
| 3 | link's checkout vs clean | fixture "dirty"; dry run clean both sides; link ignores testthat's `_problems/` (round 2, 3) |
| 4 | link's list vs the PR's `link_internals.R` | fixture "internals differ"; dry-run broken PR names `.frs_sql_num(x)` vs `(value)` |
| 5 | internals, PR state vs base state | fixtures 16 to 20; guard mutation |
| 6 | base failing keys vs PR failing keys | fixtures 2, 3, 6; arm mutations |
| 7 | base keys vs PR keys (lost tests) | fixture 5; arm mutation |
| 8 | which runs produced results | fixtures 8, 9, 10, 14, 15; arm mutations |
| 9 | first PR run vs its re-run | stand-in package: fails, passes, skips |
| 10 | reported-only lists (both failing, pass-to-skip, fewer expectations) | fixtures 4, 7 exit 0 |
| 11 | test key (file, test, occurrence) built on both sides | one function, `key_of()`, on both; `<file-level>` fixture |
| 12 | base fresh vs PR fresh selection | merge commit's first parent; shown by this PR's first CI run (below) |
| 13 | link's sha in both checkouts, and their `origin/main` | one pinned sha, `update-ref` on both, a failure exits |
| 14 | libraries: shared dependencies, one fresh each | `R_LIBS` is the only difference; check 1 and 2 |
| 15 | cache directory per checkout | per checkout; warm only for the re-run, and link caches only on database paths (round 3) |
| 16 | `link_internals.R` vs fresh's formals | 10 mutations, each red |
| 17 | `link_internals.R`'s names vs the four | its own test |
| 18 | the `...` mock vs `frs_habitat_connect()` | first six formals and every named argument against the real formals, read before mocking; 2 callee mutations red, baseline green |
| 19 | return shapes vs what link's call sites read | mutations 8 to 10 |
| 20 | the rule in prose: script header, workflow header, `CLAUDE.md`, `link_internals.R`'s comment, this plan's decisions | each re-read against the code after round 3 and rewritten where it lagged (both headers, the plan's failure list) |

## CI proof (#328), 2026-12-04

Two throwaway PRs off this branch, closed once recorded: #363 (`354-ci-green`, the branch as is) and #364 (`354-ci-red`, the branch with `.frs_sql_num(x)` renamed to `(value)` and its `link_internals.R` entry edited to match). Both runs at branch head `dcc5c84c`, link `b424bbdf`, base fresh `e3186ad7` (main):

| run | PR | job | result |
|---|---|---|---|
| 47349037451 | #363 green | 22.6 min | success. base 1724 tests, 0 failing, 279 skipped; PR 1724, 0, 279 (PR fresh at merge `936815ce`). fresh loaded from `lib-base` and `lib-pr` respectively, before and after. Internals: PR `same`, base `fresh has no list`. "No regression in link's suite." |
| 47349041321 | #364 red | 23.9 min | failure at `compare`. PR 1724 tests, 2 failing: `test-lnk_preflight_fresh.R` "lnk_preflight_fresh passes against the real required set" and "each declared internal's formals equal the installed fresh's (#504)"; the re-run of that file against the PR (22 tests, 3 failing expectations) held both. Internals: `differ; link only: .frs_sql_num(x); fresh only: .frs_sql_num(value)`. Exit 1 on both. |

The red run's PR side loading the renamed formal is what proves the PR library holds the PR's fresh. `timeout-minutes: 60` leaves room over the ~23-minute jobs. The three earlier pairs of runs failed in dependency setup (Errors Encountered, below), each reported as "neither run produced results" by `compare`, as designed.

## Validation, 2026-12-04

- `devtools::test()` with the database refused (`PGHOST=127.0.0.1`, `PGPORT=1`, set inside R): 966 tests, 0 failing, 249 skipped (database); `test-link_contract.R` ran all 6 tests, none skipped; `test-test_table_names.R` 17 passing.
- `lintr::lint_package()` on a worktree of `origin/main` and on the branch, counted per file, linter and source line: identical (1,617 rows each). `lintr::lint(".github/scripts/link_tests.R")`: no lints.
- `git diff --stat origin/main...HEAD`: `.github/`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `CLAUDE.md`, `planning/`. No file link reaches (`R/`, `NAMESPACE`, `inst/`) changes.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The fixture harness passed the PR's internals string only for four-element cases, so the first run of the new internals cases read all wrong | `length(cs) >= 4`; a harness result that contradicts the code is checked against the harness first |
| First CI runs (47346113074, 47346117147): `setup-r-dependencies` failed, `Could not solve package dependencies: deps::../fresh-pr: Conflicts with deps::../fresh-base`. `compare` then failed on "neither run produced results", as designed | pak takes one `deps::` ref per package: resolve from the PR's fresh only, then `devtools::install_deps("fresh-base", upgrade = "never")` for anything the base needs beyond it |
| Second CI runs (47348290952, 47348299379): `devtools::install_deps()` stopped, "The package \"remotes\" is required" (deprecated in devtools 2.5.0) | `any::remotes` in `extra-packages`, `remotes::install_deps()` |
| An assertion on `formals(frs_habitat_connect)` inside `local_mocked_bindings()` read the mock and failed unmutated | Read the real formals before mocking; check the unmutated baseline is green before any mutation run |
| link's tests reached the local fwapg despite `PGPORT=1` (hard-coded `localhost:5432`) | `PGSSLMODE=require`, which the SSL-less container refuses |
