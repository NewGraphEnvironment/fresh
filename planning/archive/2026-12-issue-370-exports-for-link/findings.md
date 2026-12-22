# Findings: an exported API for the internals link calls (#370)

## What link does with each one

Read 2026-12-21 at link's `origin/main` (c5acfc0f, link 0.114.1, floor `fresh (>= 0.61.3)`).

| internal | link call site | how it is called |
|---|---|---|
| `.frs_habitat_models` | `.lnk_wsg_model()`, `R/lnk_config.R:428` | positionally; the result is unnamed |
| `.frs_near_river_specs` | `.lnk_near_river_pairs()`, `R/lnk_discharge.R:506` | positionally, `unique(models)`, species already limited to `names(params)` |
| `.frs_sql_num` | `.lnk_near_river_pair_sets()`, `R/lnk_persist_write.R:377` | `vapply(x, f, "")` over `threshold` and `distance_max` |

`.lnk_near_river_pair_sets()` builds the delete that clears a build's near_river rows. Its own comment says it uses fresh's formatter so that each comparison is a literal against itself. That is why a copy in link is the worse option: `15.0412345678912` is stored as `15.04123457`, and a formatter keeping more digits would match no row.

link's tests also call two of them (`test-lnk_persist_write.R:428`, `test-lnk_rules_build.R:1494`), and `test-lnk_preflight_fresh.R` expects exactly three internals and at least one `getFromNamespace()` call.

Outside this move: link's tests read two more fresh internals (`.frs_range_pred`, `.frs_state`), and one `data-raw/` script reads `.frs_rule_to_sql`. None is on link's run path or in either list.

## Edge inputs, measured on `main` at e7efe4a9

| call | result |
|---|---|
| `.frs_sql_num(c(1, Inf))` | `"1" "Inf"`: `Inf` is a bare word in SQL |
| `.frs_sql_num(NA_real_)`, `(NaN)` | `"NA"`, `"NaN"` |
| `.frs_sql_num("a")`, `("3")` | error from `sprintf()`, naming no argument |
| `.frs_sql_num(TRUE)` | `"1"` |
| `.frs_sql_num(numeric(0))`, `(NULL)` | `character(0)` |
| `.frs_sql_num(bit64::as.integer64(5))` | `"2.470328229e-323"` |
| `.frs_sql_num(factor(3))`, `(as.Date("2020-01-01"))` | `"1"`, `"18262"` |
| `is.numeric(bit64::as.integer64(5))`; `unlist(list(<that>))` | `TRUE`; the class is lost, `2.470328e-323` |
| `.frs_near_river_specs(params, sp, "foo")` | no error; an unknown model is read as `cw` |
| `.frs_near_river_specs(params, "ZZ")`, `species = NULL`, `models = character(0)` | zero rows, right columns |
| `.frs_near_river_specs()` on the bundled CSV and rules | zero rows: they hold no pair |
| `.frs_habitat_models(NA, m)` | `"cw"`, named `NA` |
| `.frs_habitat_models(NULL, m)` | `named character(0)` |

## The two lists of internals

`internals_text()` from `.github/scripts/link_tests.R`, run on fresh's `link_internals.R` and link's three entries:

- today: fresh only `.frs_run_connectivity(conn, table, habitat, species, params, params_fresh, verbose)`;
- with that entry dropped: the same;
- on two empty lists: `character(0)`, no error, so the comparison survives link emptying its list.

link's preflight does not survive it: `.lnk_fresh_required_internal()` is `names()` of the list, `names(list())` is `NULL`, and `stopifnot(is.character(required_internal))` then stops. link's issue carries this.

## The export pins fire

Each mutant was made in its own copy of the exports commit (`git archive 1d968c4f`, so nothing uncommitted could be missed) and `test-link_exports.R` run on it. Unmutated: 11 tests, green. All 17 mutants red:

| mutant | what turned red |
|---|---|
| rename a formal; delete an `export()` line (three mutants); `models` defaults to `"mad"` | the export and argument test |
| swap the arguments of `frs_habitat_models()`; of `frs_near_river_specs()` | the same, and each function's result tests |
| unname the result of `frs_habitat_models()` | its result test |
| ignore `models`; ignore `species` | "answers as the internal does" |
| write 15 digits instead of 10 | the number test and the near_river predicate test |
| drop the `models` check; drop only its type test | the refusal test |
| drop the 64-bit check; unwrap a list with `unlist()` | the 64-bit test |
| drop the scalar check | "refuses what has no literal" |
| stop accepting a one-element list | the number test |

## Tests that walk fresh's namespace

`test-habitat_partition_293.R` requires an exported function that reaches `.frs_key_match()` or `.frs_near_river_sql()` to reach `.frs_group_required()`. None of the three internals reaches either, by reading; the build's full test run confirms it.

## Installed packages

The build needs no other first-party package updated. The installed fresh is one release behind `main`, but the tests load this branch's source, and `link-tests` installs its own copies.

## Issue context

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

## Errors Encountered

| Error | Resolution |
|---|---|
| The first two mutation runs shifted every argument: macOS `xargs -0` drops an empty argument | Drive the script from Python with a list of arguments |
