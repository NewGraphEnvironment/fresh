# Code-check review, round 3 (#414)

## Checklist read

Honest account. The index was used to choose what to read; I did not read every heading.

- code-check.md: read by heading the `## Mechanisms` entries "One fact derived twice", "A proxy is not the property", "A guard that fails toward pass", "Verification that reads its own output" and the standalone "Documentation Staleness"; the other 10 Mechanisms entries and all other standalone rules were matched against the index only. Not read in full: the file's other ~90% by bytes.
- code-check-r.md: index only, plus the rules on testthat (`tolerance` relative, "Tests that silently do not run", testthat failure snapshots in `tests/`), matched against the diff by heading. 142 `###` headings: about 6 considered by name, the rest not read.
- code-check-shell.md, code-check-spatial.md, code-check-infra.md, code-check-python.md: not read (the diff has no shell, spatial, infrastructure or Python content; I did not open the two small files in full as the brief asked).
- Private-text check: searched the diff's added lines for the kinds home paths, host names, tunnels or ports, local env files and private repository names; found none. `link` and `knowledge` are both public repositories (`gh repo view`), so naming them and their file paths is allowed.

Probes run this round (none repeats rounds 1 or 2):

1. Whole-repo enumeration for the removed name (below).
2. Namespace-walking tests read for a dependency on the removed name or on its roxygen/`@noRd` shape.
3. link and knowledge `origin/main` re-fetched (link 8accc414 v0.120.0; knowledge 109999ac v0.23.6) and searched for by-name takers of fresh internals.
4. Lint compared per file, linter and line: `main` file contents against the branch's, six touched files.
5. `test-link_exports.R` run alone with `NOT_CRAN=true` against `load_all()`: 0 failing or erroring, 85 expectations, 0 skipped.

## Enumeration (a)

Set: every file tracked by git (`git ls-files`, 1271 files), searched case-insensitively for `near_river_specs` with `git grep -l -i -I`, then separately for the dotted form `\.frs_near_river_specs\b`. 100 files hit.

| group | files | verdict |
|---|---|---|
| `R/` | 3 (`frs_habitat_predicates.R`, `frs_habitat_classify.R`, `utils.R`) | the export and its one caller, `.frs_near_river_specs_frame()` (kept helper), and the repointed comment: all agree with the code |
| `tests/` | 3 (`test-link_exports.R`, `test-near_river_inherit.R`, `test-near_river_rules.R`) | no dotted name left; all three pass (the first run again by me) |
| `man/` | 24 | one is the export's own page; the other 23 are `\seealso` links to the export (the `@family habitat` list). None names the dotted internal; none changed in the diff; all still valid |
| `NAMESPACE`, `_pkgdown.yml` | 2 | `export(frs_near_river_specs)` and the reference-index entry; unchanged and correct |
| `NEWS.md`, `CLAUDE.md` | 2 | dotted name only in the sentences saying it is gone (NEWS 0.67.0 history entry for `.frs_habitat_models()` also names it as removed) |
| `planning/active/` | 5 | this branch's notes; dotted name only as the subject of the work |
| `planning/backlog.md` | 1 | historical text (moves 14 to 18 and this issue's own entry); not in the diff; the plan leaves it for the merge's bookkeeping |
| `planning/archive/` | 58 | history, 51 with the dotted name; not edited |
| `data-raw/logs/docker_rebuild_324/` | 2 | two CSV logs of old test titles; history |
| `.github/` (workflows and `link_tests.R`), `vignettes/`, `inst/`, `DESCRIPTION` (no `Collate`), `.Rbuildignore`, `data-raw/*.R`, `tests/testthat/link_internals.R` | 0 hits; `link_internals.R` does not exist | nothing reaches the name. `.github/scripts/link_tests.R` and `link-tests.yaml` carry no list of internals (the list-comparison step went with #387); `git grep` for `getFromNamespace`, `internal`, `:::` in `.github` is empty |

By-string and run-time reach: `git grep` for `getFromNamespace`, `asNamespace`, `getNamespace`, `ls(ns, all.names)` over tests, R, data-raw, vignettes, inst, `.github`:

- `data-raw/break_exits_85_link_reach.R` takes names from link's own source by pattern, none hardcoded; `data-raw/habitat_extent_link_322.R` names four other functions.
- Namespace walkers in tests (`helper-test_names.R:63`, `test-frs_working.R:40`, `test-habitat_partition_293.R:802, 882, 941, 964`, `test-link_exports.R:20`) read every function's body or formals. The removed internal had no `to` formal and no `working.` literal; the export now holds the loop, and it reaches neither `.frs_key_match()` nor `.frs_near_river_sql()` by name, so the call-graph test's `hits` set and its pinned count of 20 key-match calls do not move. The full suite already ran these (FAIL 0).
- No test mocks or `local_mocked_bindings()` the name.
- Other repositories (fetched this round): link `origin/main` takes by name only `.frs_state`, `.frs_range_pred`, `.frs_rule_to_sql`, `.frs_connected_waterbody` and calls `fresh::frs_near_river_specs()`; knowledge `origin/main` takes only `.frs_near_river_walk_sql` (`data-raw/walk_bank_check.R:88`) and `.frs_run_connectivity` (`scripts/0298-ch-rule-compare.R:215`). The CLAUDE.md sentence naming exactly those two holds at these SHAs, newer than the ones round 2 and findings.md record.
- mirai workers load the installed fresh whole; a worker never mixes an installed `frs_habitat_classify()` with source `frs_near_river_specs()`, so the repointed call cannot meet a package that lacks the export (an old install calls its own internal).

## (b) Planning notes

- Ticks vs landed work: Phases 1 to 4 and their sub-items match the diff (tests repointed, fold, caller, comment, CLAUDE.md, NEWS; `NAMESPACE` and `man/` show no diff in `git diff --stat`). Phase 5 ticks match findings.md. Unticked: code-check (this loop), the Validation block, archive, and the owed backlog tick; all correctly open.
- findings.md Phase 5 numbers: the lint statement reproduced (259 hits on `main`, 260 on the branch, the single difference an `object_usage_linter` hit in `R/frs_habitat_classify.R`; installed fresh is 0.61.2 and lacks both `frs_near_river_specs` and `frs_habitat_models`, as the note says). The `devtools::test()` counts, the two link-suite counts and the R CMD check result are one-time logs I did not rerun (the brief says the suite was run); they are stated as measurements with the date, not as claims about the code.
- The note says it did not check which database-needing link tests ran; the wording is as strong as the evidence: it ties the by-hand database check to the 12 skips matching on both sides and does not claim database coverage.
- Quantifiers: NEWS "nothing in a classification changes: `frs_habitat_classify()` passes it only "cw" and "mad"" holds (`pred_models` at `R/frs_habitat_classify.R:286-292` is built from those two only). CLAUDE.md "Two internals it still takes by name stay" holds at knowledge `origin/main` 109999ac. "Each export holding its code" holds for the two named.
- progress.md has no entry for Phases 1 to 5 (it still ends on "Next: the plan gate passed"); that is stale status, not a false claim, and `/planning-archive` writes the record. Not a defect.

## (c) Roxygen and body of `frs_near_river_specs()`

Read in full after the move. Each param, the return description (ordered by its columns, zero rows when no rule asks), "a rule with `near_river: false` adds none, and neither does a species not in `params`" and the two examples all describe what the code does. The body comment (the pair comes from `.frs_rule_near_river()`, `frs_near_river()` walks once per distinct pair) is true. `@family habitat` and `@export` sit on the function. Nothing in `models` conflicts with the code: `character(0)` is accepted by the check and yields the zero-row frame, and the docs do not say otherwise.

## (d) `test-link_exports.R` as a whole file

Header comment, first test's `want` list (three functions, arguments in order) and `formals(...)$models` check are accurate after the diff. No remaining test reaches the removed internal directly or through another test helper. The new literal test's comments are true ("pairs explicit, so they do not depend on the model", ordered by the pair, "no model at all resolves no pair"). The file passes alone.

## Findings

None.

## Clean

No issues found.
