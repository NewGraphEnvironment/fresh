# Plan review: exported API for the internals link calls (#370)

Blockers raised: 0
Owner forks: 0

Run 2026-12-22 (UTC) by a read-only Plan agent on the drafted plan, before the baseline commit. Each finding was probed before it was folded.

| # | category | finding | verdict |
|---|---|---|---|
| 1 | Acceptance | Phase 2's closing grep could not match the two "four" phrases it was there to find: one wraps over two lines of the workflow, the other is a test title | Confirmed: the pattern has no hit for "four" on the unedited tree. Folded: three greps, and the title named in its checkbox |
| 2 | Gap | An `is.numeric()` guard lets a 64-bit integer through, and `unlist()` hides one inside a list; a factor and a date also format silently | Confirmed by running each. Folded: the two traps and the full list of test rows |
| 3 | Gap | link's issue omitted the `Remotes:` tag, which a link test requires to equal the floor, and the loss of the argument-order check when a function moves to link's exports list | Confirmed in link's `DESCRIPTION`, its preflight test and `.lnk_fresh_missing_formals()`, which uses `setdiff()`. Folded |
| 4 | Acceptance | "`test-link_contract.R` passes unchanged" holds at the exports commit, not at the PR head | Confirmed; the plan's order stands. Folded: the PR body quotes the clause with the SHA and what changed after it |
| 5 | Ordering | A detached worktree lacks uncommitted work, and dropping an `@export` tag changes nothing `getNamespaceExports()` reads | Confirmed from the tools' behaviour. Folded: commit first, mutate `NAMESPACE` |
| 6 | Ordering | The "untouched" check compared with `origin/main`, which another move may change | Holds. Folded: compare with the merge base |
| 7 | Assumption | `<origin>` in the member re-check is a shell redirection | Confirmed in the script's usage. Folded: `origin` |

Nothing declined. The reviewer also confirmed that no planned check refuses a value link passes today, that none of the three internals reaches the group-key readers `test-habitat_partition_293.R` polices, and that the internals line passes as `same` against a base that differs.

## Files the plan names

R/utils.R
R/frs_habitat_predicates.R
R/frs_habitat.R
NAMESPACE
_pkgdown.yml
man
tests/testthat/test-link_exports.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
tests/testthat/test-frs_habitat_connect.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/test-habitat_partition_293.R
.github/workflows/link-tests.yaml
.github/scripts/link_tests.R
CLAUDE.md
NEWS.md
inst/extdata/parameters_habitat_method.csv
inst/extdata/parameters_habitat_thresholds.csv
inst/extdata/parameters_habitat_rules.yaml
