# Code-check round 5: closing enumeration

## Checklist read

- code-check.md: "Documentation Staleness", "A fix lands in one of two callers that share a harness", "The probe is broken before the world is" and "A proxy is not the property" in full (prose); "A guard's scope, escape hatches, and remedies" in part. The other headings were not read.
- code-check-infra.md: not read. Nothing in this scope provisions or runs infrastructure.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index headings only. No heading bears on two comments, one message string and two planning lines.

Every heading in the index was read. HEAD's diff was read in full; the whole-branch diff was searched for comparison wording, not read through. Changed files were read in the checkout.

## Enumeration

Line numbers are at ac5c7c47.

### 1. Sentences HEAD changed

| where | claim | what decides it | verdict |
|---|---|---|---|
| data-raw/vignette_habitat_pipeline.R:128-129 | a gradient barrier is where the gradient over the next 100 m upstream is above 15 % | `frs_habitat_access()` passes `threshold =` to `frs_break_find()`; the SQL is `gradient > 0.15`, with a 100 m window | holds |
| data-raw/vignette_habitat_pipeline.R:139-140 | message: "gradient > 15% + barrier falls" | same call, line 142 on, with the falls as its one break source | holds |
| planning/active/findings.md:159 | side by side, three tile tests failed on `main` and two on the branch; one side at a time, all 24 pass | saved per-test results: main 1 in test-lnk_tiles_build.R and 2 in test-lnk_tiles_diff.R, branch 1 and 1; the later run has 24 tests, 0 failed, 0 skipped on each side. Neither file calls `skip_if_no_db()`, and both use the one schema named | holds |
| planning/active/progress.md:90 | eight work commits, then fixes e517c1df, ddcade12, 4610a520 and the round 4 one | `git log`: all are ancestors of HEAD and described rightly; the round 4 one is HEAD | holds |

### 2. Where a gradient-break comparison is stated

37 places: 28 for threshold mode (SQL `gradient > threshold`) and 9 for class mode (SQL `gradient >= lower AND gradient < next`, top class open). Each man/ copy counts as a place.

| mode | where | wording | places | verdict |
|---|---|---|---|---|
| threshold | R/frs_break.R:20-21; man/frs_break_find.Rd:34-35; man/frs_break.Rd:34-35 | "gradient exceeds this" | 3 | holds |
| threshold | R/frs_break.R:45-46; man/frs_break_find.Rd:66-67 | steep is "above `threshold`, or in any of `classes`" | 2 | holds |
| threshold | R/frs_break.R:68; man/frs_break_find.Rd:98 | "exceeds a threshold" | 2 | holds |
| threshold | R/frs_break.R:69; man/frs_break_find.Rd:99 | "gradient > 5%" | 2 | holds |
| threshold | R/frs_break.R:74-77; man/frs_break_find.Rd:104-107 | "exceed 5% gradient" | 2 | holds |
| threshold | R/frs_break.R:81-83; man/frs_break_find.Rd:111-113 | "gradient > 5%", "above threshold (break)" | 2 | holds |
| threshold | R/frs_break.R:90; man/frs_break_find.Rd:120 | "Attribute mode: break where gradient exceeds 5%" | 2 | holds |
| threshold | R/frs_break.R:142 | "boolean above/below" | 1 | holds |
| threshold | R/frs_break.R:651; man/frs_break_apply.Rd:52 | "split at gradient > 8%" | 2 | holds |
| threshold | R/frs_break.R:682; man/frs_break_apply.Rd:83 | "Break where gradient > 8%" | 2 | holds |
| threshold | R/frs_break.R:875-878; man/frs_break.Rd:76-79 | "Gradient breaks (> 8%)", "above (break here)" | 2 | holds |
| threshold | R/frs_break.R:906; man/frs_break.Rd:107 | "Break at gradient > 8%" | 2 | holds |
| threshold | vignettes/habitat-pipeline.Rmd:178-179 | "exceeds the species threshold (15% for coho)" | 1 | holds |
| threshold | data-raw/vignette_habitat_pipeline.R:128-129 | "above 15%" | 1 | holds |
| threshold | data-raw/vignette_habitat_pipeline.R:139-140 | "gradient > " | 1 | holds |
| threshold | tests/testthat/helper-break_exits_85.R:41 | "strictly above" | 1 | holds |
| class | R/frs_break.R:29-32; man/frs_break_find.Rd:47-50 | values are "lower gradient bounds" | 2 | holds |
| class | R/frs_break.R:158-159 | "Gradient class lower bounds" | 1 | holds |
| class | R/frs_break.R:291 | "each class spans from its value to the next class" | 1 | holds |
| class | R/frs_habitat.R:173-174; man/frs_habitat.Rd:209-210 | "steep at or above the lowest gradient the job breaks at" | 2 | holds: `frs_habitat()` uses class mode |
| class | tests/testthat/helper-break_exits_85.R:40 | "0 below the lowest bound" | 1 | holds |
| class | tests/testthat/test-frs_habitat.R:190-191 | "between 5.0% and 5.49%" | 1 | holds; it does not say which ends count |
| class | tests/testthat/test-frs_habitat.R:149-150 | "whether 10% is exceeded" | 1 | loose: exactly 10 % also breaks. Observation 1 |

Measured on SKGT: 19 sampled vertices are at exactly 0.15. The lowest gradient at a break is 0.1501 in threshold mode at 0.15 (3,850 breaks) and 0.15 in class mode at 0.15 (3,849 breaks). 8 positions are found only by the first and 7 only by the second.

Read and not counted, because they state no comparison for a break:

- CLAUDE.md's "Gradient breaks" entry, research/gradient_breaks.md, README.md's example, `frs_habitat_access()`'s roxygen and data-raw/pipeline_wsg.R name a threshold or "steep" without saying which side the threshold falls on.
- "can't pass 15%" in R/frs_network_segment.R:60 and its man page, and "coho cannot pass" in data-raw/vignette_habitat_pipeline.R:72, are about the fish.
- R/frs_habitat_classify.R:562, tests/testthat/test-frs_habitat_classify.R:79-80, data-raw/parameters_fresh.R:9-13 and research/bcfishpass_known_habitat.md:76 say which labels block a species, at or above its access gradient. `.frs_access_label_filter()` does that with `>=`.

### 3. HEAD~1..HEAD changes no executable statement but one message

| check | result |
|---|---|
| files changed | data-raw/vignette_habitat_pipeline.R, planning/active/findings.md, progress.md, review-round4.md; nothing in R/, man/, tests/, vignettes/ |
| the script parsed at both commits, comments dropped, expressions compared | 79 and 79 lines, one differs: the `message()` string, "gradient >= " to "gradient > " |

The confirmation holds. HEAD's added lines were searched for home paths, host names, addresses, email addresses and local env files: none found.

### Observations, older than this branch

1. tests/testthat/test-frs_habitat.R:149-150: the comment says "exceeded" of a 10 % class boundary, which class mode includes. The assertion beside it (`expect_gte`) does not depend on it.
2. R/frs_break.R:32 and man/frs_break_find.Rd:50: "When provided, `threshold` is ignored" is the reverse of the code when both are given. `.frs_break_find_attribute()` uses classes only when `threshold` is NULL, so `threshold = 0.15` with `classes` sends `gradient > 0.15` and no classes. The internal roxygen at line 144 has it right.

## Clean

No issues found.
