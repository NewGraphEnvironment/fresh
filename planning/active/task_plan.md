# Task: Backlog move 14: an exported API for the internals link calls (#370)

**If we do it:** link calls fresh through exported, documented functions, and the three internals it now reaches with `getFromNamespace()` gain a stated contract. **If we never do:** link keeps depending on functions fresh does not document, guarded by a contract test and a workflow rather than by the API.

One batch (batch 16, member #365), one PR.

## Decided at the gate

Drafted 2026-12-21 for the coordinator's plan gate; no one approved it in this pane. Each item below is a choice of mechanism, decided here with its reason. Nothing needs the owner, so there is no open-decisions section.

1. **All three become exports; link copies none.** Each keeps its name less the leading dot, its formals and their order, so link's change is one line per call site:

   | internal | export | file | docs family | `_pkgdown.yml` section |
   |---|---|---|---|---|
   | `.frs_habitat_models(wsg_codes, params_method)` | `frs_habitat_models()` | `R/utils.R` | habitat | Fish habitat |
   | `.frs_near_river_specs(params, species, models = "cw")` | `frs_near_river_specs()` | `R/frs_habitat_predicates.R` | habitat | Fish habitat |
   | `.frs_sql_num(x)` | `frs_sql_num()` | `R/utils.R` | database | Connect and query |

2. **`.frs_sql_num()` is exported, not copied into link**, although the issue leans the other way. link's delete finds a near_river pair by comparing it with the number fresh stored, and fresh stores it through this formatter (10 significant digits). A copy that drifted would leave old rows behind with no error. The export's contract says exactly that: the text fresh writes and compares a threshold or distance with.
3. **Each export is a thin function beside its internal**, which keeps its name, formals and callers. The export checks its arguments, then calls the internal, so there is one implementation. The checks refuse only input the internal answers wrongly or with an unclear error (measured, `findings.md`), never input link passes.
4. **The stale fourth name, `.frs_run_connectivity`, leaves `link_internals.R` in this PR, in its own commit after the exports.** link moved to the exported `frs_habitat_connect()` on 2026-12-11, so fresh's list disagrees with link's today, and dropping the name makes the two the same (measured, `findings.md`). The issue's "`test-link_contract.R` passes unchanged" is met at the exports commit, where the file is byte-identical to the branch point's; the later commit changes only what concerns the fourth name, and the PR body says so with that commit's SHA (review). The internal itself stays: `frs_habitat()` calls it twice.
5. **No comment on #365 or #370 asks for anything** (#365 has none; #370's is the claim).

## Phase 1: Batch 16, the three exports

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" origin 370 370-backlog-move-14-an-exported-api-for-the --batch 16` (T from `soul_published_tree`). Anything but `FREE`, or a non-zero exit: build nothing of this batch, write the line under an open-decisions heading, and stop
- [x] Write `tests/testthat/test-link_exports.R` first and watch it fail. For each export: it is in `getNamespaceExports("fresh")`; its formals, in order, and `models`' default; its result is `identical()` to the internal's over a table of inputs. Then the shapes link reads (one unnamed-able string per group; a data frame of `measure`, `threshold`, `distance_max` with types, zero rows included; one string per scalar, through `vapply(..., "")`), and each refusal below. No database. The header says these pins are never added to `frs_link_internals`, which the `link-tests` script compares entry by entry with link's list
- [x] `frs_habitat_models()` in `R/utils.R`. Document that a group missing from the table, or `NA`, is `"cw"`, that the result is named by `wsg_codes`, and the errors it raises (a model other than cw / mad, a repeated group, missing columns). The internal already checks its input, so the export adds none
- [x] `frs_near_river_specs()` in `R/frs_habitat_predicates.R`. Refuse a `models` value outside `cw` / `mad`: the internal reads any other value as `cw`, silently. Allow an empty `species` or `models` (zero rows), as the internal does. Document that a species absent from `params` adds no pair
- [x] `frs_sql_num()` in `R/utils.R`. Refuse anything but one numeric value that is not missing: `NA` and `NaN` come out as the bare words `NA` and `NaN`, a vector holding `Inf` as `Inf`, a 64-bit integer as a wrong number, a factor or a date as its code. Accept a length-one list holding a number, as the internal does for YAML. Two traps (review): `is.numeric()` is `TRUE` for a 64-bit integer, so test `inherits(x, "integer64")` as well; and `unlist()` drops that class, so unwrap the list with `x[[1]]` before the checks. Test rows, refused: `integer64`, `list(integer64)`, `list(1, 2)`, `c(1, Inf)`, `numeric(0)`, `NULL`, `NA`, `NaN`, `TRUE`, `"3"`, a factor, a Date; accepted: `Inf`, `-Inf`, `2L`, `list(0.05)`, `list(Inf)` Document the 10 digits, and that a route measure is a position and must not go through it
- [x] Roxygen for each: `@return`, `@family`, a runnable `@examples` with no database, on the bundled CSVs. The bundled rules hold no near_river pair, so that example builds a small `params` list with one and shows its row. Examples must not depend on `:::`
- [x] Add the three to `_pkgdown.yml` in the sections above; `devtools::document()`. The new `@family` members also rewrite the "see also" list in the other habitat and database `.Rd` files: generated, commit them, and check with `git diff --stat man/` that nothing else moved
- [x] Commit the exports, then prove the contract test untouched at that commit, against the branch point rather than a `main` that may move (review): `git diff --exit-code "$(git merge-base origin/main HEAD)" HEAD -- tests/testthat/test-link_contract.R tests/testthat/link_internals.R`, and the file passes. Record the SHA for the PR body
- [x] Prove the pins fire: in a throwaway copy made at the exports commit (`git worktree add --detach`; uncommitted work would be absent from it), rename a formal, reorder two, delete an `export()` line from `NAMESPACE` (deleting the `@export` tag alone changes nothing the test reads), change `models`' default, make an export return something other than its internal's value, and remove each refusal. Each turns `test-link_exports.R` red; record the table in `findings.md` and remove the worktree

## Phase 2: Batch 16, the stale fourth name and the docs

- [x] Before building: the Phase 1 member re-check again
- [x] Remove `.frs_run_connectivity` from `tests/testthat/link_internals.R`. In `test-link_contract.R`, make the first test expect three names, its title included ("the four link names"), and move the forwarding test (`.frs_run_connectivity forwards every argument`) to `tests/testthat/test-frs_habitat_connect.R`, unchanged but for its comments: it still guards what `frs_habitat()` relies on. The other four tests in the file do not change: check it in the diff
- [x] In `test-frs_habitat_connect.R`, reword the first test's title and comment: the seven formals are what `frs_habitat()`'s two calls use, not what link pins
- [x] `R/frs_habitat.R`: the comment on `.frs_run_connectivity()` says link takes it through `getFromNamespace()`. Reword; no code change
- [x] `.github/workflows/link-tests.yaml`: its header says link "calls four fresh internals". Drop the count; comment only
- [x] `CLAUDE.md`: the `frs_habitat()` bullet ("whose seven formals link pins"); the link paragraph (three internals, each now with an export beside it, pinned in `test-link_exports.R`); the "Numbers in SQL text" note (`frs_sql_num()` is the exported form)
- [x] `NEWS.md`: one bullet under a development heading naming the three exports and what each is for, no version change. Older NEWS entries stay as written
- [x] Read every hit of three greps; each must be true (review: one pattern missed the workflow's phrase, which wraps over two lines, and the test's title):
  - `grep -rnE "\bfour\b" .github tests/testthat/test-link_contract.R tests/testthat/link_internals.R CLAUDE.md`
  - `grep -rnE "link (takes|pins)|getFromNamespace" R tests CLAUDE.md .github`
  - `grep -rn "frs_run_connectivity" R tests CLAUDE.md .github`

## Phase 3: Batch 16, proof against link, and the two issues

- [ ] Full `devtools::test()`, `lintr` compared per file and linter with `main`, `pkgdown::check_pkgdown()`, and `devtools::check()` (it runs the examples and finds an undocumented argument)
- [ ] `test-sql_baseline_323.R` passes: no internal changed, so no SQL text moves
- [ ] The `link-tests` run on the PR: no regression, and its internals line reads `same` for the PR. The base still reads `differ`, which is the fourth name. No query changes here, so link's database tests need no run by hand
- [ ] File link's issue. It carries: the three call sites in `R/` and the two tests that call the internals; the `fresh (>=)` floor and the `Remotes:` tag moved together to the release with the exports (a link test requires them equal; review); the two exports that take several arguments called by name, with their formals added to link's required-formals list, because link's check on exports tests that an argument exists and not its order (review); each export joining link's list of required exports as it leaves the internals list; and the trap found here: once that list is empty, `names(list())` is `NULL`, and link's preflight stops on `is.character(NULL)`, which would refuse every run. Its tests that expect three internals and at least one call site change too
- [ ] File the fresh retirement issue, naming move 14, placed nowhere in `planning/backlog.md`: once link's floor is at that release and its list is empty, decide whether each internal folds into its export, and remove `link_internals.R`, `test-link_contract.R` and the script's list comparison
- [ ] Link both from #365, and correct #365's body where it says link calls four internals
- [ ] PR body: `Bump: minor` (new exports), `Fixes #365`, `Fixes #370`; and the "passes unchanged" clause quoted, with the exports commit's SHA and what the later commit changed in the file. Merge with a merge commit, as this repo does, so that SHA survives

## Owed at the end (reported, done after merge)

- [ ] Write the released version into link's issue (its `fresh (>=)` floor and `Remotes:` tag) and into the retirement issue, once the release exists

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the exports by `test-link_exports.R` and its mutation table; "nothing link uses moved" by the byte-identical contract test at the exports commit, the SQL baseline test and the `link-tests` run; the stale name by that run's internals line reading `same`; the docs by `R CMD check` and `check_pkgdown()`.
