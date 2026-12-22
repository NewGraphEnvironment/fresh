# Review round 3: branch diff against e7efe4a9 (#370)

## Checklist read
- code-check-infra.md: in full.
- code-check-r.md, by heading, 18 read, 118 not: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "`expect_gt()` and friends take no `info` argument", "A `function(...)` mock hides arguments the real callee no longer accepts", "A `skip_if_not()` skips only its own `test_that()` block", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector", "Tests that silently do not run", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`lintr` also resolves against the installed package, not the source tree", "Base name shadowing in formal args", "A database driver's value is not a base R type — and it fails twice", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Cross-function consistency for label/string normalization", "`data.frame()` recycles a scalar against a zero-length column".
- code-check.md, by heading, 16 read, 23 not: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it".
- code-check-shell.md: none of its headings read; the only shell-side change is a workflow comment.
- code-check-spatial.md: none of its headings read; no spatial call in the diff.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/utils.R:275-278 (and man/frs_sql_num.Rd:40-43) — the `frs_sql_num()` example is captioned "Select the rows frs_near_river() wrote for one pair", but its `WHERE` names only `threshold` and `distance_max`. A pair also has a `measure`: `frs_near_river()` calls it the "(measure, threshold, distance_max) pair" (its distinctness check, R/frs_near_river.R:329), the table's unique key holds `measure`, and both fresh's predicate and its delete compare it. So the statement also returns every other measure's rows with the same two numbers.
  Measured: rules asking for discharge 5 within 1000 m and stream order 5 within 1000 m give two pairs, and the example's `WHERE` for (5, 1000) returns both rows (the two spec rows loaded into SQLite; not run on a real near_river table).
  Why it matters: the paragraph above the example says the function is for code that "selects or deletes those rows". Copied into a `DELETE`, this `WHERE` removes another rule's distances, and that rule's segments then fail `near_river` with no error. link is not affected: its delete compares all three.
  Fix: add `measure = 'discharge'` to the example's `WHERE`, then re-document.
  Written in 1d968c4f. It is not one of the five sentences round 1 changed, and rounds 1 and 2 did not report it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism behind round 1's findings

Each sentence was written from the one case its author had in view (the `model` measure, a YAML list, a blank `*_max`, the export that does check, a file with no export yet) and worded as the rule. The code's set is wider or narrower than that case. The check is therefore: what set does the code act on, and does the sentence name exactly that set? The finding above is the same shape: a pair described by its two numbers, because the function formats numbers.

## Every sentence it reaches

R/ roxygen rows cover the matching `man/` text.

| sentence (abridged) | checked against | verdict |
|---|---|---|
| **R/utils.R, `frs_sql_num()`** | | |
| the text fresh writes a rule's threshold or distance as, in the tables and predicates | `.frs_near_river_values()`, `.frs_near_river_sql()`, the size, gradient and floor predicates | true |
| `frs_near_river()` stores both numbers through it; a rule compares with the same text | same | true |
| a number with more digits than fresh keeps matches nothing | 15.0412345678912 is written 15.04123457 | true |
| 10 significant digits, a decimal point whatever `OutDec` says | run with `OutDec = ","` | true |
| infinite value, such as a channel width range with a blank maximum (round 1 fix) | `.frs_build_ranges()`; CH spawn maximum blanked gives `4 Inf` | true |
| 10 digits can name a point outside the segment | `.frs_sql_exact()`'s note, research/fwa_fetch_determinism.md | true |
| a single number, or a list holding one; missing and 64-bit refused (round 1 fix) | run; a list inside a list is refused | true |
| example: select the rows written for one pair | two measures with the same numbers | **false, finding** |
| comments: `unlist()` drops integer64; integer64 passes `is.numeric()` | table in findings.md, the 64-bit test | true |
| **R/utils.R, `frs_habitat_models()`** | | |
| the lookup `frs_habitat_classify()` makes for its `params_method` | R/frs_habitat_classify.R:252 | true |
| an unlisted group is `cw`, and so is a missing code | run | true |
| another model, or a group listed twice, is an error; one element per code, named by it | the internal's body; the export's tests | true |
| the bundled table puts every group on channel width | 187 rows, all `cw` | true |
| **R/frs_habitat_predicates.R, `frs_near_river_specs()`** | | |
| a pair is a river size by one of three measures, and a distance | `.frs_near_river_specs_frame()` | true |
| collected as classify does before calling `frs_near_river()` once for all | R/frs_habitat_classify.R:280 and the one call after it | true |
| own and inherited pairs count; `near_river: false` and an absent species add none | `.frs_rule_near_river()`; `params[[sp]]` is NULL | true |
| `models`: a `model` pair differs, and inheriting can depend on the model (round 1 fix) | `.frs_near_river_resolve()`; the size-test condition | true |
| return: columns, order, no rows when none | `.frs_near_river_specs_frame()` | true |
| the bundled rules ask for no pair; the chinook example | 0 pairs for all species, both models; one row (discharge, 3, 1000) on a stream rule | true |
| comment: the resolver reads any model but "mad" as cw | `.frs_stage_rules()`, `.frs_stage_inherit()` | true |
| **R/frs_habitat.R** | | |
| `frs_habitat()` calls `.frs_run_connectivity()` with these seven arguments | lines 583 and 730 | true |
| **tests** | | |
| link_internals.R: each has an export of the same name without the dot | NAMESPACE | true |
| link_internals.R: the three call sites, positional | link origin/main c5acfc0f | true |
| test-link_contract.R: "the three link names" | link's required list | true |
| test-link_exports.R header: each returns what the internal does | the three bodies; the `identical()` tests | true |
| header: two check their arguments first (round 1 fix) | `frs_sql_num()` checks its only argument; `frs_near_river_specs()` checks `models`, not `params` or `species` | loose, not reported: `frs_near_river_specs(NULL, "CH")` gives zero rows, as the internal does |
| test-link_exports.R: link calls by position; link's call shape | link's call sites | true |
| test-link_exports.R: a YAML sequence mixing whole and decimal numbers arrives as a list | the yaml rule; the lines under it test one element of such a list | true |
| test-frs_habitat_connect.R: the internal takes no known-habitat argument, those are the export's | both sets of formals | true |
| test-frs_habitat_connect.R: `frs_habitat()` ignores the return value; the first six go by position | lines 583 and 730; the internal's body | true |
| **NEWS.md** | | |
| three new exports; what each is for; no existing function changes | NAMESPACE; no internal's code in the diff | true |
| code selecting or deleting by the numbers matches them | as `frs_sql_num()` above; it names the numbers, not a pair | true |
| **CLAUDE.md** | | |
| the contract test pins three internals; each has an export, pinned in its own test | the two test files | true |
| utils.R exports two functions (round 1 fix) | two `@export` tags in the file | true |
| `frs_habitat()` calls the step through `.frs_run_connectivity()` | as above | true |
| `frs_sql_num()` is the exported form | the function's body | true |
| **_pkgdown.yml, .github** | | |
| the three index entries and their sections | section descriptions | no claim made false |
| link-tests.yaml: link calls fresh internals | link's call sites | true |
| **Unchanged copies of a changed fact** | | |
| R/, tests/, research/, README, vignettes, .github: that link calls four internals, or pins `.frs_run_connectivity()` | searched for the count, the name and "link takes / pins / calls" | none left |
| planning/backlog.md, move 9: link reaches four internals | carries its read date, 2026-12-03 | true as dated |
| CLAUDE.md: frs_habitat_predicates.R holds "SQL predicates for one species' habitat rules" | the file now also exports a function for a set of species | short, not false; not reported |
| `.frs_sql_num()`'s own comment on blank `*_max` | accepted in the brief | not reported |

## Checked and sound
- Code: no defect found. link's three call sites pass nothing the exports refuse.
- In an archive copy of HEAD: test-link_exports.R 11 tests, test-link_contract.R 5 tests, no failure or error. Re-documenting that copy left no file changed, so `man/` and NAMESPACE match the roxygen.
- The contract test and its list are identical to the merge base at 1d968c4f.
- Not run: the full suite, `R CMD check`, `pkgdown::check_pkgdown()`, any live-database test, the mutation table. The counts in planning/active/progress.md and findings.md were not re-measured.
