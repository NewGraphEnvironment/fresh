# Review round 4: branch diff against e7efe4a9 (#370)

## Checklist read
- code-check-infra.md: in full.
- code-check-r.md, by heading, 20 read, 116 not: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "`expect_gt()` and friends take no `info` argument", "A `function(...)` mock hides arguments the real callee no longer accepts", "A `skip_if_not()` skips only its own `test_that()` block", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector", "Tests that silently do not run", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`lintr` also resolves against the installed package, not the source tree", "Base name shadowing in formal args", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included", "A database driver's value is not a base R type — and it fails twice", "Cross-function consistency for label/string normalization", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`data.frame()` recycles a scalar against a zero-length column".
- code-check.md, by heading, 16 read, 23 not: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it".
- code-check-shell.md: none of 77 read; the only shell-side change is a workflow comment.
- code-check-spatial.md: none of 101 read; no spatial call in the diff.
- index and diff read from file (the diff file is byte-identical to `git diff e7efe4a9 HEAD`; for part of the index the headings only). The files in `changed` were read in the repo, as the diff and the source, not from that file.

## Findings

- **[severity: fragile]** R/utils.R:253-255 (and man/frs_sql_num.Rd:26-28) — "An infinite value, such as the top of a channel width range whose maximum is blank in the thresholds CSV, is written `'Infinity'::double precision`" is false for negative infinity, which the function accepts and writes as `'-Infinity'::double precision`. Measured: `frs_sql_num(-Inf)` gives `'-Infinity'::double precision`, and the branch's own test pins it. The internal's older comment names both.
  Impact is small: the code is right, and nothing in fresh or link passes `-Inf`. It is a sentence worded from the one case in view, the mechanism round 3 named, and it is inside the sentence round 1 changed (where an infinite value comes from).
  Fix: "Infinity, such as the top of a ... , is written `'Infinity'::double precision`, and negative infinity `'-Infinity'::double precision`", then re-document.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found.

## Round 3's fixes
- The example's `WHERE` now names all three parts of the pair, as `.frs_near_river_sql()` and `.frs_near_river_pairs_in()` do. Run: `... WHERE measure = 'discharge' AND threshold = 15.04123457 AND distance_max = 1000`. "Two measures can share the numbers": `('discharge', 5, 1000), ('stream_order', 5, 1000)` are two pairs. True. The `.Rd` text matches the roxygen by reading.
- CLAUDE.md, frs_habitat_predicates.R line: the file holds the predicates and `frs_near_river_specs()`. True.
- test-link_exports.R header, cut back: the exports' bodies end in the internal's call, and link passes nothing they refuse. True.

## Sentence count
The branch wrote or changed 87 sentences outside `planning/`, counting roxygen once (not again in `man/`), and counting code comments, error messages and new or reworded test titles. **87 have a verdict: 86 true, 1 false (above). 0 have no verdict.** Sentences in `planning/` are not in the count; see the end.

Round 3's table was not complete against the diff. These had no row, and are checked here:

| sentence | checked against | verdict |
|---|---|---|
| R/frs_habitat.R: a known-habitat trigger goes through the export | formals of `frs_habitat_connect()` and `.frs_run_connectivity()` | true |
| `frs_near_river_specs()`: `frs_habitat_models()` says which model a group is on | its body | true |
| its error: models must be "cw", "mad" or both | the check | true (an empty `models` also passes, which the message does not say) |
| `frs_sql_num()` return: one SQL literal; its 64-bit error message | run; the check | true |
| the three titles, and "watershed group codes to look up", "species codes", "from `frs_params()`" | the bodies | true |
| link_internals.R: an entry leaves the list when link calls the export and drops it from its own | link's list; `internals_text()` compares the two | true |
| test-link_exports.R: never add the pins to the list, which the script compares entry by entry | `.github/scripts/link_tests.R` | true |
| test-link_exports.R: no database | no connection in the file | true |
| test-link_exports.R: 10 digits are what a stored threshold is compared with | `.frs_near_river_sql()` | true |
| test-link_exports.R: a `model` measure reads width under cw, discharge under mad | `.frs_near_river_resolve()` | true |
| test-link_exports.R: the pair fresh stores and the pair a caller names must be the same text | `.frs_near_river_values()`, `.frs_near_river_sql()` | true |
| test-link_exports.R: the 11 test titles | their bodies | true ("a model it would read as cw" also covers `NULL`, which the internal answers with no rows) |
| test-frs_habitat_connect.R: read before mocking; every name the mock took must be one the callee accepts; the two titles | the test's body | true |

Rows re-verified from the code, not from the table:

| sentence | evidence | verdict |
|---|---|---|
| the text fresh writes a rule's threshold or distance as | size, gradient, area floor and near_river predicates, the connectivity distances | true |
| `frs_near_river()` stores both numbers through it | `.frs_near_river_values()` and the walk's `INSERT` | true |
| a decimal point whatever `OutDec` says | run with `","` | true |
| a rule's own pair counts | rear drops `area_only` rules, but the loader refuses `near_river` on lake and wetland rules and `area_only` on any other, so no loaded rule holds both | true |
| `near_river: false` and an absent species add none | `.frs_rule_near_river()` | true |
| whether a rule inherits a pair can depend on the model | `.frs_stage_inherit()` gives `c(NA, NA)` under mad, which counts as a size test | true |
| the bundled rules ask for no pair; the chinook example | 0 rows for every species, both models; one row (discharge, 3, 1000) | true |
| the bundled method table is all channel width | 187 rows, all `cw` | true |
| an unlisted group and a missing code are `cw` | run | true |
| the lookup classify makes for its `params_method` | R/frs_habitat_classify.R:252 | true |
| `frs_habitat()` calls the internal with these seven arguments | lines 583 and 730 | true |
| the three link call sites, positional | link origin/main c5acfc0f: `R/lnk_config.R:428`, `R/lnk_discharge.R:506`, `R/lnk_persist_write.R:377` | true |
| NEWS: no existing function changes | the diff's R/ hunks | true |
| CLAUDE.md: three internals pinned, each with an export pinned in its own test | the two test files, NAMESPACE | true |

The remaining sentences keep round 3's verdicts; none was reworded since, and I read each against the diff.

`planning/` spot checks, all matching: findings.md's link call sites and test lines, link's other fresh internals (`.frs_range_pred`, `.frs_state`, and `.frs_rule_to_sql` in one `data-raw/` script), 11 tests and 17 mutants by count, 64 test files.

## Not run
- A probe that also re-documented an archive copy of HEAD and ran the three changed test files there was refused by the permission check, so neither was done this round. The read-only probes ran on the source tree with `load_all()` and wrote nothing. Regenerating `man/` after the fix would settle that `man/` matches the roxygen.
- The full suite, `R CMD check`, `pkgdown::check_pkgdown()`, any live-database test, the mutation table.
