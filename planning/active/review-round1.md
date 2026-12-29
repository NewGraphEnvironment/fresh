# Code-check review, round 1 (#414)

## Checklist read

- code-check.md: read by heading, the `### Documentation Staleness`, `### One fact derived twice` and `### A fix lands in one of two callers that share a harness` sections in full; the other Mechanisms prose and the remaining headings (not read: about 90% of the file by bytes) were taken from the index.
- code-check-r.md: read by index only; the one heading that touches the diff (`sort()` and `order()` collate by `LC_COLLATE`) was checked against the code (ASCII lower-case measure names, unchanged code); the rest (not read in full: all 328 KB) was matched against the index.
- code-check-shell.md, code-check-spatial.md: index only, nothing in the diff uses their tools.
- code-check-infra.md, code-check-python.md: not read in full; the diff touches no infrastructure or Python.

## Checks made

1. Folded body vs old internal: the diff moves the loop verbatim (same `for sp`, `unique(models)`, `.frs_stage_rules`, `.frs_stage_inherit`, `.frs_rule_near_river`, `.frs_near_river_specs_frame`); only the export's models check precedes it. `character(0)` models pass the check (`all()` of an empty vector is TRUE) and give the zero-row frame; `NULL` and unknown species loop harmlessly. The one caller, `frs_habitat_classify()`, passes `pred_models`, which is built only from `"cw"` and `"mad"`, so the added check never fires there.
2. New literal test: the `ch`, `co` and `both` frames agree with the sorted pairs (`channel_width`, `discharge`, `stream_order`). Dropping the `order()` in `.frs_near_river_specs_frame` fails it (CH lists discharge first); dropping its `unique()` fails the `c("cw", "mad")` pass, since explicit pairs repeat per model. The `c("cw", "cw")` case does not discriminate on its own (the frame de-duplicates) and is harmless.
3. Prose: NEWS.md and CLAUDE.md claims checked against the knowledge repo (v0.23.3 takes `.frs_near_river_specs`, v0.23.4 calls `fresh::frs_near_river_specs()`; `DESCRIPTION` floor `fresh (>= 0.62.0)`; `scripts/0298-ch-rule-compare.R` takes `.frs_run_connectivity`; `data-raw/walk_bank_check.R` takes `.frs_near_river_walk_sql`, which has no export in fresh) and the link repo (v0.67.0 to v0.115.0 take `.frs_near_river_specs`; origin/main calls the export with `params`, `species`, `models` in `R/lnk_discharge.R`; v0.115.1 takes none in `R/`). "Already stop on fresh 0.67.0" holds because 0.67.0's own NEWS removes `.frs_habitat_models()`, which those link releases take.
4. Remaining references: `git grep` for `.frs_near_river_specs` outside `planning/archive`, `data-raw/logs` and NEWS history finds only the new CLAUDE.md sentence saying it is gone and `planning/` notes. `R/utils.R` roxygen is repointed to the export. No man page, vignette or `research/` file names the internal. NAMESPACE and the export's Rd are unchanged and still agree.

## Findings

## Clean

No issues found.

index, diff and changed files read from file
