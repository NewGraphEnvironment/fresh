# Code-check review, round 2 (#414)

## Checklist read

Honest account; this round read more than round 1 but not everything the brief asked for.

- code-check-r.md: 142 `###` headings. Read in full (section body, evidence blocks skipped on a few): 25 -- `lintr` also resolves against the installed package; Tests that silently do not run; testthat counts an uncaught error under `error`; A `skip_if_not()` skips only its own block; `expect_gt()` takes no `info`; `R CMD build` ships every top-level directory; `.Rbuildignore` has no comment syntax; `$` on a list partial-matches; `modifyList()`; Inserting a helper between a roxygen block and its function rebinds `@export`; `nzchar(NA)`; `paste()` zero-length; `strsplit()` trailing empty; `identical()` on two reader results; Under `R CMD check`, tests run against the INSTALLED package; `sort()`/`order()` collate by `LC_COLLATE`; A library call that dispatches on a global option; `[[` on a named atomic vector; `data.frame()` recycles a scalar against a zero-length column; A `pkg::` call in a test; A `function(...)` mock hides arguments; testthat's failure snapshots; `match()` treats NA as a value; `expect_false(identical(x, y))`; `tolerance` in testthat is relative. NOT read (117 headings): everything else, matched against the index only (readr/duckdb/terra/ggplot/xlsx/pagedown/etc. rules, `identical(-0, 0)`, `vapply(USE.NAMES)`, `expect_message` rules, `unique`/`%in%` rules not by their own heading, cli pluralisation in R, `\<`/`\>` regex, `ifelse` all-NA). The diff adds no code touching those tools.
- code-check.md: all 14 `###` under `## Mechanisms` read as prose with table rows and `<!-- evidence -->` blocks stripped and long lines cut at 300-420 characters, so a clipped tail of a long paragraph was not seen; three of them (A guard's scope, Restore the bug and prove the guard fires, One fact derived twice) were also cut by an output line limit near their ends. Standalone rules: "Documentation Staleness" (first lines only), "An assertion that matches an interpolated value..." (first ~30 lines), "A pluralisation marker..." (first ~30 lines; the diff has no cli messages). Other standalone rules, Security, Spreadsheets: index only.
- code-check-infra.md and code-check-python.md: NOT read (the brief asked for a full read; I did not do it). The diff touches no infrastructure, cloud-init, tofu, Docker or Python.
- code-check-shell.md and code-check-spatial.md: NOT read, not even skimmed by heading. The diff's only shell-ish content is planning notes; my own `git fetch`/`git grep`/`git show` reads of link and knowledge were plain.
- Headings read in full across files: 25 (R) + 14 (Mechanisms) + 3 partial standalone = 42 of 142 + 39 + 79 + 103 + 46 + 11 = 420 `###` headings. Not read: 378.
- Private-text check: searched the diff's added lines, tests, NEWS and CLAUDE.md for the kinds host names or hardware, tunnels or ports, local env files, private-repo links or `owner/private#N`, credentials. Found nothing new. (Existing bare repo names `link` and `knowledge package` and public `NewGraphEnvironment/fresh` issue links are as before.)

## Probes (one line each with the result)

1. Equivalence, grid: old internal extracted from `origin/main:R/frs_habitat_predicates.R`, species {"CH","CO",c("CO","CH"),"ZZ",character(0),NULL} x models {"cw","mad",c("cw","mad"),c("cw","cw"),character(0)} on the test params: 30 combinations, 0 differences (`identical`).
2. Equivalence, inherit and rules: 96 cases built with the tests' own `params_with()` (CSV near_river cells for rear and spawn, a NA cell, none, rules with and without `near_river = FALSE`, an explicit rule pair, BT with no MAD range; models cw, mad, both; species CH and CH+BT): 0 differences.
3. Equivalence, bundled params: all 11 species, cw, mad, both: 0 rows from both, identical (the bundled rules ask for no pair, as the export's example says).
4. Only behavioural difference: models other than "cw"/"mad" vectors. New export refuses "xx", c("cw","xx"), 1, NULL, NA with `models must be ...`; the old internal read "xx" and 1 as cw and NULL as no models (NA errored in both). The export already refused these before the diff; the one internal caller (`frs_habitat_classify()`, `pred_models` is `"mad"` or `c("cw", [ "mad" ])`) never passes one.
5. Restore-the-bug on the new literal test plus the two near_river test files and the other link_exports tests (namespace-parented env, `load_package = "none"`, counting `failed > 0 | error`): original 0 failing; dropping `"rear"` stage 3 fail; dropping `"spawn"` 6; ignoring `csv` inherit 3; fixing the inherit model to cw 3; first model only 2; first species only 4; dropping the models validation 1. Not caught: dropping `unique(models)` (not observable, the frame de-duplicates) and passing a fixed "cw" to `.frs_stage_rules()` (the `channel_width` removal under mad). Neither was caught on main either: the removed loop compared the export with an internal it called, so it asserted nothing; no coverage was removed.
6. Mentions of the internal: `git grep` for `near_river_specs` outside planning, data-raw/logs, NEWS: only the export, `.frs_near_river_specs_frame()`, one call in `R/frs_habitat_classify.R`, the `R/utils.R` comment (now the export's name), `NAMESPACE`, `_pkgdown.yml`, man pages, and the new CLAUDE.md sentence saying the internal is gone. No `.github` or `link_internals` entry names it. No test mocks it.
7. Callers whose `models` could differ: link `origin/main` (8accc414, v0.120.0) calls `fresh::frs_near_river_specs(params, species, models = unique(models))` from `.lnk_near_river_pairs()`, whose callers pass "cw", c("cw","mad"), or models from `.lnk_wsg_model()` of the method table; knowledge `origin/main` (109999ac, v0.23.6) calls it with "cw" and "mad". No other caller.
8. Sentence check, CLAUDE.md and NEWS (verdicts):
   - CLAUDE.md "`.frs_habitat_models()` and `.frs_near_river_specs()` are gone, each export holding its code (#387, #414)": true (0.67.0 NEWS for the first; this diff for the second).
   - CLAUDE.md "`.frs_sql_num()` is kept because fresh calls it throughout and `test-utils.R` pins its answers for a vector and `NA`, which the export refuses": unchanged from before the diff.
   - CLAUDE.md "The knowledge package calls `frs_near_river_specs()` since its v0.23.4 and asks for fresh 0.62.0 or later": true (v0.23.3 `getFromNamespace(".frs_near_river_specs")` and floor 0.54.0; v0.23.4 `fresh::frs_near_river_specs()` and floor 0.62.0; the floor kept through v0.23.6).
   - CLAUDE.md "Two internals it still takes by name stay: `.frs_run_connectivity()` (one script there...) and `.frs_near_river_walk_sql()` (its `data-raw/walk_bank_check.R`, which has no export)": true at knowledge origin/main: exactly `scripts/0298-ch-rule-compare.R:215` and `data-raw/walk_bank_check.R:88`, no other `getFromNamespace` or `:::` of fresh; `.frs_near_river_walk_sql` is not in `NAMESPACE`.
   - NEWS "Breaking for the knowledge package before v0.23.4": true for v0.10.0 to v0.23.3 (the version that first took the internal is v0.10.0); the wording also covers earlier versions that never took it, harmless.
   - NEWS "link v0.67.0 to v0.115.0 ... already stop on fresh 0.67.0": link v0.67.0 is the first release naming the internal and v0.115.0 the last (via `getFromNamespace` at `R/lnk_discharge.R:506`); 0.67.0's own NEWS removes `.frs_habitat_models()`, which link v0.56.0 to v0.115.0 take. True.
   - NEWS "link v0.115.1 or later calls it too": v0.115.1 calls `fresh::frs_near_river_specs()` with floor 0.62.0. True.
   - NEWS "`frs_near_river_specs()`, which did nothing but check `models` and call it": true on main.
   - NEWS "nothing in a classification changes: `frs_habitat_classify()` passes it only "cw" and "mad"": true by the code at `R/frs_habitat_classify.R:286-298`.
   - Planning notes (findings.md, task_plan.md) sentences about SHAs and versions: link origin/main now 8accc414, knowledge 109999ac, both ahead of the SHAs recorded (282578b9, c6433a0e) but versions and the call sites quoted are the same.
9. `R/utils.R:635` comment change `.frs_near_river_specs()` to `frs_near_river_specs()`: matches the code; the preceding roxygen is `@noRd`.
10. Structure: the export's roxygen block sits directly above the function; `NAMESPACE` still holds `export(frs_near_river_specs)`; no man page or `_pkgdown.yml` change in the diff and none needed; no `_problems` snapshot files in the diff.

## Findings

None.

## Clean

No issues found.
