# Task: Fold .frs_near_river_specs() into its export once knowledge calls frs_near_river_specs() (#414)

`frs_near_river_specs()` checks its `models` and calls `.frs_near_river_specs()`, which holds the code. Move 18 of `planning/backlog.md` kept the internal because `knw_compare_rules()` in the knowledge package took it by name, with no pin on fresh. That package calls the export since v0.23.4. The goal: fresh has one function for the near-river pairs, `frs_near_river_specs()`, holding the code.

## Decided at the gate

- No owner gate in this pane: drafted for the coordinator's plan gate (2026-12-28). No open decision.
- Fold, not keep: the knowledge package calls the export since v0.23.4, and an org code search (2026-12-28, re-read in Phase 1) finds no taker of the internal on a default branch. link has not taken it since v0.115.1.
- The export keeps its check on `models` (`"cw"`, `"mad"`, or both). The one call in `R/frs_habitat_classify.R` passes `pred_models`, built only from `"cw"` and `"mad"`, so no classification changes.
- `.frs_near_river_specs_frame()` stays as the helper that builds the frame; `.frs_rule_near_river()` stays.
- `.frs_run_connectivity()` stays (`frs_habitat()` calls it); only `CLAUDE.md`'s sentence about it is set right.
- `models = character(0)` stays accepted (`all(logical(0))` is TRUE) and is pinned by a test as the zero-row frame: no behaviour changes in a fold. Review round: confirmed the one internal call always passes a non-empty subset of cw/mad, so no classification changes.
- `CLAUDE.md` names `.frs_near_river_walk_sql()` as taken by the knowledge package, as the backlog text for this move specifies.
- Beyond the issue's list: the help comment in `R/utils.R` (line 635) names the internal and is reworded.
- The NEWS entry is marked **Breaking**, names the knowledge package's v0.23.4 as the first version that calls the export, and names link v0.115.1 as the oldest link that runs on this fresh for any internal removed (older link releases already stop on fresh 0.67.0).

## Phase 1: Re-read the takers

- [x] Search the organisation's default branches for a taker of `.frs_near_river_specs` in code (not `planning/`, `research/` or logs): `gh api -X GET search/code -f q="org:NewGraphEnvironment .frs_near_river_specs"`. That index covers default branches only and is not complete, so also `git fetch` the local knowledge and link checkouts and `git grep -n near_river_specs origin/main` in each, never the working tree: the local checkouts were behind on 2026-12-28 (link 0.114.1, which still takes the internal; knowledge 0.20.1). Review round read origin/main then: link 0.120.0 and knowledge 0.23.6 call `fresh::frs_near_river_specs`, no taker. Record the SHAs and versions read in `findings.md`.
- [x] Confirm the knowledge package's `origin/main` `DESCRIPTION` is at v0.23.4 or later with its floor `fresh (>= 0.62.0)`, and `R/compare_rules.R` calls `fresh::frs_near_river_specs()`. If anything takes the internal, stop and write it under `## Open decisions`.

## Phase 2: Repoint the tests (green before and after the move)

Nothing is red in this phase: the export already delegates, so every test passes before Phase 3 and after it. Green on both sides is the evidence that the fold changes nothing.

- [x] In `tests/testthat/test-link_exports.R`, split the test "answers as the internal does". Drop the loop that compares with the internal, its title and its comment about the knowledge package taking the internal. Keep, as their own test, the default `models` equals `"cw"` and the model reaches the resolver (`model` measure reads width under cw, discharge under mad).
- [x] Replace the loop with literals from `lx_params()`: `"CH"` gives two rows, `"CO"` one, `c("CO", "CH")` the three rows ordered by measure (`channel_width` 15.0412345678912 / 1000, `discharge` 3 / 500, `stream_order` 5 / 500), the same under `"cw"`, `"mad"` and both; `NULL` species, an unknown species (`"ZZ"`) and no species (`character(0)`) each give the zero-row typed frame; `models = character(0)` gives the zero-row frame (the quirk pinned). Optionally one literal for duplicate models, `c("cw", "cw")`.
- [x] In `test-near_river_rules.R` and `test-near_river_inherit.R`, call `frs_near_river_specs()` where they call `.frs_near_river_specs()`, and reword the test titles that name the internal.
- [x] Run the three files after this phase (all pass) and again after Phase 3 (all still pass), each with `NOT_CRAN=true`.

## Phase 3: Fold

- [ ] Move the body of `.frs_near_river_specs()` into `frs_near_river_specs()` after its `models` check, and delete the internal and its roxygen block (`#' @noRd`). Keep the export's roxygen and its examples.
- [ ] `R/frs_habitat_classify.R` line 298: call `frs_near_river_specs()`.
- [ ] `R/utils.R` line 635: the help comment names `frs_near_river_specs()`.
- [ ] `git grep` for `\.frs_near_river_specs\b` outside `planning/archive`, `data-raw/logs` and `NEWS.md`: nothing left in `R/`, `tests/`, `data-raw/` scripts or `CLAUDE.md` bar history.
- [ ] `devtools::document()`; `NAMESPACE` and `man/` show zero diff, since usage and text are unchanged: any diff means something is wrong. The internal's roxygen was `@noRd`; keep its point that a `near_river: false` rule adds none and the pair comes from `.frs_rule_near_river()` as an inline comment in the body.

## Phase 4: Documents

- [ ] `CLAUDE.md`'s link paragraph: say `.frs_near_river_specs()` is gone and `frs_near_river_specs()` holds its code, `.frs_habitat_models()` gone, `.frs_sql_num()` kept for the reason it gives; set right what it says of `.frs_run_connectivity()` (the knowledge package asks for fresh 0.62.0 or later and only one script there, kept as it ran, takes it by name); name `.frs_near_river_walk_sql()`, which the knowledge package's `data-raw/walk_bank_check.R` takes and which has no export. Read the package's file to confirm each sentence before writing it.
- [ ] `NEWS.md`: it has no development heading (line 1 is `# fresh 0.67.0`, released), so add `# fresh (development version)` above it and put a **Breaking** entry as above there, never under 0.67.0. Leave `DESCRIPTION`'s version to the merge.
- [ ] `planning/backlog.md` is not edited here: the merge ticks batch 27, carried by move 21, with the issue.

## Phase 5: Verify

- [ ] `devtools::test()` (combined grep form) against the local fwapg where it is up; the near-river test files, `test-link_exports.R`, `test-frs_habitat_classify.R` at least, with `NOT_CRAN=true` on a single-file run.
- [ ] `lintr::lint_package()` on the touched files, compared with `main` per file; `pkgdown::check_pkgdown()`; `devtools::check()` passes.
- [ ] link's suite on `main` and on the branch, each from its own temporary library, compared test by test (method in `CLAUDE.md`), with link at v0.115.1 or later, ideally `origin/main`: an older link takes the internal and fails on the branch for a reason the fold does not create. The `link-tests` workflow runs on the PR. The specs function reads params only, but the changed call sits inside `frs_habitat_classify()`, a database function, so the by-hand run against a local fwapg is still owed; say so if the fwapg is down.
- [ ] `/code-check` once over the branch (three-round floor).

## Owed at the end (reported, done after merge)

- [ ] Mark batch 27 (carried by move 21) of `planning/backlog.md` done by hand if the merge's bookkeeping leaves it unticked.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] `.frs_near_river_specs()` is gone and `frs_near_river_specs()` holds its code; an org code search and a grep of `origin/main` in link and knowledge (SHAs recorded) find no taker of it on a default branch; `CLAUDE.md`'s link paragraph says so; the NEWS entry is marked **Breaking** and names v0.23.4; a test still calls the export with `NULL`, an unknown species and no species (`character(0)`); `R CMD check` passes; link's suite passes on the branch as on `main`.
