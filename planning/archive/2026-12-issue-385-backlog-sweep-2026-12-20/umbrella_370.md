**If we do it:** link calls fresh through exported, documented functions, and the three internals it now reaches with `getFromNamespace()` gain a stated contract. **If we never do:** link keeps depending on functions fresh does not document, guarded by a contract test and a workflow rather than by the API.

This is move 14 of `planning/backlog.md` (#369). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 14, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 16: An exported API for the internals link calls

**Why here:** #365 is the second part of #329, split from move 9 (#354), which pinned the internals link reached through `getFromNamespace()` with `tests/testthat/link_internals.R`, `test-link_contract.R` and the `link-tests` workflow. Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which move 9 did not touch. Link reaches three fresh internals through `getFromNamespace()`: `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), and `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`); its three call sites in `R/` were read at link's `origin/main` on 2026-12-20. It reached a fourth, `.frs_run_connectivity()` (`R/frs_habitat.R`), until link PR #599 (merged 2026-12-11) moved it to the exported `frs_habitat_connect()`. `tests/testthat/link_internals.R` still lists that fourth, so the two lists differ today: the `link-tests` run on PR #383 reports it as "fresh only". #365's body, `CLAUDE.md`'s note on `.frs_run_connectivity()`'s seven formals, the first test in `tests/testthat/test-link_contract.R` (which expects the four names) and the first in `tests/testthat/test-frs_habitat_connect.R` (which says link pins that internal's formals) still name it as one link calls. Each export is a new function beside its internal: the internal keeps its name, its formals and its callers in `R/`, so the contract test and the workflow keep passing through the change, and no other `R/` file moves. The exports' formals are pinned in a test of their own, never added to `frs_link_internals`, which `.github/scripts/link_tests.R` compares entry by entry with link's list.

**Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `NAMESPACE`, `_pkgdown.yml`, `man/frs_habitat_connect.Rd`, a new `man/frs_habitat_models.Rd`, a new `man/frs_near_river_specs.Rd`, a new `man/frs_sql_num.Rd`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, a new `tests/testthat/test-link_exports.R`, `NEWS.md`, `CLAUDE.md` (the `man/` names follow the exports the gate names)

**To decide at the gate:**

- Which of the three become exports as they are, which get an `frs_` equivalent (and its name), and which link copies instead. `.frs_sql_num()` is a SQL formatting helper link may be better served copying.
- Not a gate, done in the build: file link's side as its own issue in link (its list of required internals, `.lnk_fresh_required_internal_formals()`, drops each one as it moves to an export, with a `fresh (>=)` floor at the release that exports it), and a fresh issue naming move 14 to retire the internals once that floor is released, placed nowhere in `planning/backlog.md`.

**Done when:** each of the three is exported, has an exported `frs_` equivalent, or is named for link to copy; `test-link_contract.R` passes unchanged; the link issue and the retirement issue are filed and linked from #365.

No link open issue or pull request names this work (searched `repo:NewGraphEnvironment/link is:open getFromNamespace` and `fresh internals`). Waits on no move: it shares files with moves 5 (#322), 8 (#325), 10 (#355) and 12 (#357), and whichever merges second brings `main` in. It needs none of their code, since each export sits beside an internal whose name and formals are pinned. Nothing here is a defect, so it ranks below each.

| issue | title |
|---|---|
| #365 | Export the fresh internals link calls, or give link exported equivalents |


