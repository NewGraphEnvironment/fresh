# Findings — Fold .frs_near_river_specs() into its export (#414)

## Issue context

Split from move 18 of `planning/backlog.md` (#412, batch 21, #387), which folded `.frs_habitat_models()` and kept this one. It waited on the knowledge package calling `frs_near_river_specs()`: it does since v0.23.4 (closed 2026-12-28). Searched 2026-12-28: nothing on the default branch of that package or of link takes the internal.

What to change (issue body):
- Re-read the takers on their default branches, knowledge and link.
- Move the body of `.frs_near_river_specs()` into `frs_near_river_specs()`. The export refuses a model other than `"cw"` or `"mad"`, which the internal reads as `"cw"`; the one call in `frs_habitat_classify()` passes resolved models.
- Update the calls in `R/frs_habitat_classify.R` and the tests that name the internal (`test-near_river_rules.R`, `test-near_river_inherit.R`); in `test-link_exports.R` drop the comparison of the export with the internal. The checks after it in the same test stay, and a test still calls the export with `NULL`, an unknown species and none.
- The link paragraph in `CLAUDE.md`, and `NEWS.md`.

## Exploration (2026-12-28)

- Code: `.frs_near_river_specs` is defined at `R/frs_habitat_predicates.R:417`; the export at :477 checks `models` then delegates. One caller in `R/` (`R/frs_habitat_classify.R:298`, `pred_models` is only `"cw"` and/or `"mad"`). A help comment at `R/utils.R:635`.
- Tests naming the internal: `test-near_river_inherit.R` (lines 203-273), `test-near_river_rules.R` (320-338), and `test-link_exports.R` (the comparison loop at ~67-76). The loop's grid is species `"CH"`, `"CO"`, both, `"ZZ"`, `character(0)`, `NULL` against models `"cw"`, `"mad"`, both, `character(0)`. The export accepts `character(0)` models (`all(logical(0))` is TRUE) and refuses `NULL`, so the surviving test must hold literals for the species cases.
- Org code search for `.frs_near_river_specs`: non-fresh hits are planning archives, backlogs and a link log under `data-raw/logs`, no code.

## Phase 1: takers re-read (2026-12-28, origin/main after `git fetch`)

- link origin/main 282578b9 (v0.120.0, floor `fresh (>= 0.62.0)`): `R/lnk_discharge.R:506` calls `fresh::frs_near_river_specs()`; no `getFromNamespace` of the internal. Other hits are tests of the export and a historical log under `data-raw/logs/`.
- knowledge origin/main c6433a0e (v0.23.6, floor `fresh (>= 0.62.0)`): `R/compare_rules.R:711` calls `fresh::frs_near_river_specs()`; its own helper is named `.knw_near_river_specs`, not fresh's internal.
- Org code search (default branches): no non-fresh hit outside `planning/` and `data-raw/logs/`.

## Phase 5: verification (2026-12-28, UTC)

- `devtools::test()` against the local fwapg: FAIL 0, WARN 0, SKIP 10, PASS 3999 (skips: no `bcfishpass` schema, fwapg migration gates not set).
- Lint, six touched files, `main` against the branch by file, linter and source line: equal after one fix in `test-link_exports.R`. One added `object_usage_linter` hit on the call in `R/frs_habitat_classify.R`: lintr resolves against the older installed fresh (0.61.2), which has no export of that name, as it already does for `frs_habitat_models` two lines above; not a real lint.
- `pkgdown::check_pkgdown()`: no problems. `NAMESPACE` and `man/`: zero diff after `devtools::document()`.
- `devtools::check(document = FALSE, args = "--no-manual")`: 0 errors, 0 warnings, 0 notes.
- link's suite (link origin/main 282578b9, v0.120.0) against fresh `main` (69afe8eb) and the branch (546fff31), each from its own library: 1894 tests each, 0 failing, 12 skipped each, no regression by `link_tests.R compare`. The run is link's own suite on this machine, whose environment sets no database for it beyond what the shell has; I did not check which of its database-needing tests ran and which skipped, so the by-hand database check the plan owes rests on the 12 skips being identical on both sides.
