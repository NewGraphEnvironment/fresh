# Backlog move 9: link guard (#354, #328, #329)

## Outcome

fresh now checks itself against link, its main production user, on every pull request. `tests/testthat/link_internals.R` lists the four internals link calls through `getFromNamespace()` with their formals, and `test-link_contract.R` pins those formals exactly, plus the return shapes link's call sites read and the arguments `.frs_run_connectivity()` forwards (#329). The `link-tests` workflow (`.github/workflows/link-tests.yaml`, driven by `.github/scripts/link_tests.R`) installs the PR's fresh and its base's fresh into separate libraries, runs link's suite against each from its own link checkout, and fails on a test that regresses, a run that did not run, a fresh loaded from the wrong library, a dirtied checkout, or link's list of internals disagreeing with fresh's (#328). Flaky regressions are re-run once against the PR. Exporting the internals, #329's second part, is filed as #365. What was learned: every check here compares two sides and assumes they differ only in the thing under test, and three of four code-check rounds found a place where one side moved, a stand-in was taken for the real side, or a side not in question was re-compared (`findings.md`, round 3's enumeration of the 20 comparisons). Also: link's `skip_if_no_db()` tries a hard-coded `localhost:5432` before its own connection settings, so a local dry run that must match CI sets `PGSSLMODE=require` against an SSL-less container, since `PG*` alone cannot turn it off.

## Measurement

- Contract test: 10 mutations of the four internals (renames, a reorder, an added formal, a dropped forwarded argument, three wrong return shapes) each turn at least one test red; 2 mutations of the callee `frs_habitat_connect()` likewise. Unmutated: 35 passing.
- `compare`: 20 fixture cases, each with the expected exit; each failure arm mutated away turns at least one case wrong.
- Local dry run: 1,724 link tests per side, 605 s each, 0 regressions against fresh `main`; a renamed `.frs_sql_num()` formal regresses two `test-lnk_preflight_fresh.R` tests and the internals check (exit 1).
- CI: run 47349037451 green (1,724 tests each side, 22.6 min job); run 47349041321 red on exactly the two expected tests and the internals check (23.9 min job). `timeout-minutes: 60` set from these.
- The first three CI pairs failed in dependency setup (pak takes one `deps::` ref per package; devtools 2.5.0 needs `remotes` for `install_deps()`); `compare` reported each as "neither run produced results", which is the fail-closed arm working.

## Evidence

GitHub Actions runs 47346113074 to 47349041321 of `link-tests` on the throwaway PRs #363 and #364 (closed, branches deleted).

## Owed

- Report that `link-tests` stays an ordinary check (gate answer 1: not yet).

Closed by: the pull request for branch 354-backlog-move-9-link-guard
