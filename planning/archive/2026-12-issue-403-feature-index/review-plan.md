# Plan review — #403

Blockers raised: 0
Owner forks: 0

One review, by an agent that read the plan, the issues and the code afresh, before the baseline (2026-12-24). Each finding was probed again before it was folded in.

| # | category | finding | verdict |
|---|---|---|---|
| 1 | Gap | `fresh_default` has been rebuilt since October, so its counts and timings cannot be repeated, and "correct what does not reproduce" would mix two builds | Confirmed (SALR 10,615 against 11,392; LSKE 37,636 against 77,496). Folded: a decision, and two items in Phase 5 |
| 2 | Assumption | folding the table's column names to lower case lets a quoted `"Feature_ID"` past the refusal, and `to` is dropped before the failure | Confirmed. Folded: only the argument is folded, with a test |
| 3 | Acceptance | the gap test can pass on the wrong segment where both sides share a local code | Confirmed (VICT 16 of 27, SKGT 10 of 46, LKEL 32 of 72). Folded: the test takes a gap whose sides differ |
| 4 | Assumption | a table others inherit from is an ordinary table whose row positions repeat | Confirmed. Folded: refused, with a test |
| 5 | Acceptance | the research-file check passes on the day and flags days later | Confirmed from the check's rule. Folded: the pull request names the old dates either way. Its script path is left out of the notes |
| 6 | Gap | a section can hold two dates, and the plan did not say which leads | Folded: the oldest leads |
| 7 | Acceptance | the answer-pair section has no control, and the SKGT rerun no destination | Confirmed (SKGT is fixed in that script's query). Folded: SKGT is the control, and the file is named |
| 8 | Assumption | "the example that ships is the one that ran" is not true of the finder's example while move 17 is open | Confirmed. Folded: limited to this file's example |
| 9 | Scope | timing one call is in neither issue, and the server is shared | Folded: dropped |

Checked and found sound: `!missing()`, the carried `ctid`, the window lookup, the order of refusals, count, `DROP` and `CREATE`, the message, the frozen statement, the removal of the column probe, the moved capture, and 24 to 67 m. Not checked by the review: the BULK and province-wide counts, the 17.8 km jump, the UTRE pairs.

## Files the plan names

```
R/frs_feature_index.R
R/frs_feature_find.R
R/frs_habitat.R
R/frs_near_river.R
R/frs_network_features.R
R/frs_db_query.R
man/frs_feature_index.Rd
tests/testthat/test-frs_feature_index.R
tests/testthat/test-frs_network_features-local.R
dev/mutation_sweep.R
dev/mutation_sweep_sites_feature_index.csv
data-raw/network_features_prefilter.R
data-raw/network_features_exists.R
data-raw/network_features_answer_pairs.R
data-raw/near_river_check.R
data-raw/logs/near_river_259/bulk_compare.csv
research/fwa_downstream_walk.md
research/README.md
CLAUDE.md
NEWS.md
```
