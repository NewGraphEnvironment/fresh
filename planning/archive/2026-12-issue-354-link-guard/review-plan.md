# Plan review for #354 (backlog move 9: link guard), 2026-12-04

Blockers raised: 0
Owner forks: 2

A synchronous Plan-agent review of `task_plan.md` against #354, #329, #328 and the code in fresh and link `origin/main`. Each finding was read against the code before it was folded or declined. Probed directly: link's skip on a missing fresh `extdata` file (`test-dictionaries.R:135`), `.frs_sql_num(c(1, Inf))` returning `"1" "Inf"`, and link's test reading `origin/main` (`test-lnk_vocabulary.R:160`).

## Verified correct

The four internals' formals match fresh `R/` and link's list exactly, and so do their call sites. No other internal is reached from link's `R/` or `tests/` (two more are reached from link's `data-raw/`, off the run path). link's own R CMD check is green on a stock runner. No `expect_snapshot()` is used in link. `pull_request` with `read-all` is fork-safe.

## Findings and verdicts

| # | category | finding | verdict |
|---|---|---|---|
| 1 | Gap | how fresh's dependencies are installed; `local::` conflicts with link's `Remotes:` fresh pin | folded: `deps::` refs for both fresh checkouts |
| 2 | Gap | `setup-r` lacks `use-public-rspm` | folded, with the shared runner's `ubuntu-24.04` |
| 3 | Gap | no `GITHUB_PAT` for pak's GitHub installs | folded: `github.token` |
| 4 | Gap | a crashed run step skips `compare` | folded: `run` exits 0 after results or marker; `compare` under `!cancelled()`, missing CSV = did not run |
| 5 | Gap | both runs failing to start passes | folded: fails (the planning session decided; a check green on nothing fails toward pass) |
| 6 | Gap | pass-to-skip invisible | folded as a report, not a failure (#328 fails only on pass-to-fail) |
| 7 | Gap | a file-level error has test name `NA` | folded: written as `<file-level>`, fixture added |
| 8 | Gap | `ListReporter` prints nothing during a long run | folded: `reporter = "check"`, results from the return value |
| 9 | Gap | drift caught one way only | folded: shared `link_internals.R`, compared with link's list in `run` |
| 10 | Gap | no escape hatch for a deliberate break | declined for now: the check is not required, so such a PR merges red; a label comes with open decision 1 if yes |
| 11 | Gap | flaky link tests give false reds | folded: regressed files re-run once against both libraries |
| 12 | Gap | workflow not marked as this repo's own | folded: header comment |
| 13 | Gap | `.frs_sql_num()` shape under-specified | folded: scalar contract only (measured) |
| 14 | Gap | fresh 0.58.0 left behind the per-run libraries | folded: `remove.packages("fresh")` after setup |
| 15 | Gap | path check before the run only; version proves nothing | folded: namespace path after the run, checkout shas printed |
| 16 | Ordering | dry run should precede the YAML; it sets `timeout-minutes` | folded: reordered |
| 17 | Assumption | one link checkout shared by both runs | folded: two checkouts, own `R_USER_CACHE_DIR`, clean-tree assertion |
| 18 | Assumption | checkouts must be siblings; link needs `origin/main` | folded: explicit sibling paths (probed) |
| 19 | Assumption | env vars differ from link's own check | no change: same in both runs, shows as both-fail noise |
| 20 | Assumption | local dry run reaches the local fwapg | folded: `CI=true`, no database |
| 21 | Assumption | "counts near link's suite size" needs a number | folded: about 1,706 `test_that()` calls |
| 22 | Scope | pinning `.frs_habitat_models()` names and the connectivity return goes past what link reads | folded: both dropped |
| 23 | Scope | `.frs_run_connectivity` call is not all by name | folded: `conn` positional |
| 24 | Scope | persist path calls specs with both models | folded |
| 25 | Acceptance | no mutation for the forwarding assertion | folded |
| 26 | Acceptance | fixtures miss three cases | folded |
| 27 | Acceptance | `lint_package()` skips `.github/` | folded |
| 28 | Acceptance | which issues the PR closes | folded: #354, #328, #329 |
| 29 | Owner | required status check | open decision 1 |
| 30 | Owner | escape hatch | decided as mechanism (row 10) |
| 31 | Owner | pass-to-skip fails or reports | decided as mechanism: reports (row 6) |
| 32 | Owner | both-did-not-run fails | decided as mechanism: fails (row 5) |
| 33 | Owner | `CLAUDE.md` should say the check covers link's non-database tests only | open decision 2 (against the issue's "no edit") |
| 34 | Owner | base side is `main` or the base ref | decided as mechanism: base ref |

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/backlog.md
CLAUDE.md
.Rbuildignore
R/frs_habitat.R
R/utils.R
R/frs_habitat_predicates.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
tests/testthat/test-utils.R
tests/testthat/test-near_river_rules.R
.github/scripts/link_tests.R
.github/workflows/link-tests.yaml
.github/workflows/R-CMD-check.yaml
.github/workflows/sync-link-rules.yml
