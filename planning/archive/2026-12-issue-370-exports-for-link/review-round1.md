# Review round 1: branch diff against e7efe4a9 (#370)

## Checklist read
- code-check-infra.md: in full.
- code-check-r.md, by heading, 17 read: "A `pkg::` call in a test passes...", "`sprintf("%g", x)` writes `Inf` and `NA`...", "`expect_gt()` and friends...", "A `function(...)` mock hides arguments...", "A `skip_if_not()` skips only...", "Verify a float-formatting fix...", "Under `R CMD check`, tests run from a temp dir...", "`$` on a list partial-matches...", "R's `yaml` returns a mixed int/float sequence...", "Tests that silently do not run", "`match()` treats NA...", "Inserting a helper between a roxygen block...", "`lintr` also resolves...", "`sort()` and `order()` collate...", "`deparse(body(f))` excludes...", "A database driver's value...", "A scalar helper called from `glue()`...". The other headings in the file were not read.
- code-check.md: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), plus "Documentation Staleness" and "An assertion that matches an interpolated value...". The other stand-alone, Security and Spreadsheet headings were not read.
- code-check-shell.md: none read; the diff's only shell-side change is a workflow comment.
- code-check-spatial.md: none read; no spatial call in the diff.
- index, diff and changed files read from file

## Findings

No code defect found. All five are false or incomplete sentences; 1 and 2 are in the published docs of the new exports and matter most.

- **[severity: fragile]** R/frs_habitat_predicates.R, `@param models` of `frs_near_river_specs()` (and man/frs_near_river_specs.Rd): "It matters for a pair measured by `model`" is incomplete, and reads as saying other pairs do not depend on `models`. An inherited pair with a fixed measure depends on it too. A stage with no channel width range has no size test under `cw`, so its rules inherit no pair; under `mad` the missing range compiles to `FALSE`, which counts as a size test, so they do.
  Measured through `frs_params()` with CH's rear width range blanked and `rear_river_measure = "discharge"`, 3 m3/s, 1000 m: `models = "cw"` gives 0 rows, `"mad"` gives 1 row (discharge, 3, 1000). The bundled CSV has species with no rear width range (CM, PK), so the state is reachable. A caller who trusts the sentence, sees no `model` measure and keeps the default `"cw"` for a `mad` group misses a pair. link passes its models explicitly and is not affected.
  Fix: say it also decides whether a rule has a size test, and so whether it inherits a pair.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/utils.R, `@param x` of `frs_sql_num()` (and man/frs_sql_num.Rd): "or a list of one, as a YAML sequence that mixes whole and decimal numbers is read" is false. A sequence that mixes the two has at least two elements, so it is read as a list of two or more, which this function refuses: `frs_sql_num(list(0, 0.05))` gives "x must be a single numeric value". A sequence of one, `[0.05]`, is read as a plain number. The list of one arises when a caller takes one element of such a list with `[` (`g[1]`), as fresh's predicates do.
  Fix: "or a list of one, as `[` returns from a YAML sequence that mixes whole and decimal numbers".
  - **Rule:** code-check-r.md "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"

- **[severity: fragile]** R/utils.R, details of `frs_sql_num()` (and man/frs_sql_num.Rd): "An infinite value, which `frs_params()` puts in a blank `*_max` threshold" is too wide. `.frs_build_ranges()` does this only for `*_channel_width_max` and `*_mad_max`, and only where the matching `*_min` is set. A blank `*_gradient_max` stays `NA` and leaves no gradient range (measured with CO's `spawn_gradient_max` blanked), and a blank `*_river_distance_max` means no pair. The internal's older comment has the same wording; the branch now publishes it.
  Fix: "a blank channel width or discharge maximum".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-link_exports.R:3: "Each export checks its arguments and calls the internal of the same name" is false for `frs_habitat_models()`, whose body is only the call; the checks are the internal's. This matters to the planned retirement of the internals, where a reader could take the export's own checks as already there.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:86, Architecture list: "utils.R — internal helpers" is stale. The file had no `@export` before this branch and now holds two, `frs_habitat_models()` and `frs_sql_num()`. The branch edits other lines of this file but not this one.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and sound
- link at origin/main c5acfc0f: all three call sites pass only what the exports accept. `.lnk_wsg_model()` passes a data frame read as character; `.lnk_near_river_pairs()` passes `unique(models)`, and every caller in link's R/ gives `cw` / `mad`; `.lnk_near_river_pair_sets()` passes one plain double at a time through `vapply(..., "")`, already normalised by `as.numeric()`.
- The three internals are unchanged in the diff; at 1d968c4f the contract test and its list are identical to the merge base.
- In an archive copy of HEAD: test-link_exports.R 11 tests and test-link_contract.R 5 tests, no failure, error or skip; the moved forwarding test passes without a database.
- Four mutants of my own each turned the intended test red: export line removed, `models` check disabled, 64-bit check disabled, scalar check removed. I did not re-run the other rows of the 17-row table in findings.md.
- True as written: 10 digits under `OutDec = ","`; the bundled rules give 0 pairs for every species under both models; the bundled method table is all `cw`; a missing group code is `cw` even when the table has an `NA` key; both numbers of a pair are stored and compared through `.frs_sql_num()`; `frs_habitat()` calls `.frs_run_connectivity()` with those seven arguments at both sites.
- `bit64` and `withr` are declared in DESCRIPTION; `.check_packages_used_in_tests()` prints nothing.
- Not run: the full suite, `R CMD check`, and any live-database test.
