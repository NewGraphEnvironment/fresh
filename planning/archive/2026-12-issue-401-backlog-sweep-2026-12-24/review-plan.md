# Plan review: Backlog sweep 2026-12-24 (#401)

Blockers raised: 0
Owner forks: 0

One Plan agent, 2026-12-24, before the baseline, read-only. 14 findings: 13 folded into the patch, `umbrella_19.md` or `task_plan.md`, one declined. The claims about code and the database behind findings 1, 2, 4, 5, 6, 7 and 8 were checked again before folding; those checked held.

1. **Gap, folded.** Making the row-position fallback work would let a mistyped `col_feature_id` return row positions as ids. The fallback is now for the default only, and an absent column the caller named is refused.
2. **Acceptance, folded.** Batch 22's two "Done when" lists differed and missed cases: a view, an existing output surviving a refusal, a filter on `blue_line_key` (ambiguous once the lookup is joined, reproduced), a feature in a gap, the unchanged statement, NULL codes, one code column.
3. **Assumption, folded.** The unchanged statement holds for a table with the codes and the id column, not the codes alone.
4. **Gap, folded.** The 6 of 2,462 cannot get a kept query, because its reference walk is not in this repo. Four groups' answer-pair counts have none either, and are now named.
5. **Acceptance, folded.** The prefilter script refuses to run on a busy server and has no override, so "default forms run" could not be met beside "keep the old date". The capture is proved on one small group instead.
6. **Gap, folded.** The scripts write into their October and November logs by default. The new folder is named for both, and the new script takes two counts itself.
7. **Assumption, folded.** The two batches do not share a function: `frs_feature_index()` calls the 4-argument form. The reason for grouping is reworded.
8. **Assumption, folded.** `CLAUDE.md` rests on two numbers from the file, not one, and a test header quotes a third.
9. **Assumption, folded.** Two statements in the file are geometric, so they carry their image.
10. **Assumption, folded.** Some of the file was re-verified in November: "mostly unchecked since October".
11. **Gap, folded.** The lookup's source table is named, and its test uses real FWA rows.
12. **Ordering, folded.** Move 19 runs the corrected pair of examples itself, whichever move merges first.
13. **Assumption, declined.** The reviewer asked whose go starts the build, since #401 says the owner's. A sweep that closes nothing is passed by the coordinator's plan gate, and otherwise the owner's resume is the go. No phase starts before one of them.
14. **Gap, folded.** #402's new body is scanned before it is posted.

Checked and found true by the reviewer: the patch applies, parses, adds exactly the four reported pairs and leaves only #401 unplaced; the frozen set and the placed count; both waits; no caller outside fresh; the grouping, with no missed dependency; nothing private named.

## Files the plan names

planning/backlog.md
R/frs_feature_index.R
R/frs_feature_find.R
R/frs_habitat.R
R/frs_network_segment.R
R/frs_network_features.R
man/frs_feature_index.Rd
tests/testthat/test-frs_feature_index.R
tests/testthat/test-frs_network_features-local.R
dev/mutation_sweep_sites_feature_index.csv
research/fwa_downstream_walk.md
data-raw/network_features_prefilter.R
data-raw/network_features_exists.R
data-raw/near_river_check.R
CLAUDE.md
NEWS.md
