# Plan review: Backlog sweep 2026-12-28 (#422)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan, the edit script, the draft of `planning/backlog.md`, the member issues and the code before the baseline commit. 10 findings, each checked against the code or the live issue before it was folded in; none declined.

1. **Gap: the fallback missed a load table with no monthly row.** wet's loader writes one row per part and dataset, so a daily load creates the table with nothing on the monthly one. Folded: the comment is used there too, and a test covers it.
2. **Acceptance: `near_river_check.R` was never run to its stamp,** so the batch could pass with that script wrong. It ends after the stamp when given no reference file. Folded: both scripts are run.
3. **Assumption: the check needs a table that link's reload may replace first.** Folded: batch 28 says what proves the stop in that case.
4. **Scope: "met by a guard" overstated #420's first task,** which asks for a reload. Folded: the task moves to NewGraphEnvironment/link#687, the plan says #420 can close before the reload, and that issue gains a line.
5. **Gap: `CLAUDE.md`'s corrected paragraph would still miss a third internal** the knowledge package takes, `.frs_near_river_walk_sql()`. Folded into batch 27.
6. **Ordering: step 7's block writes nothing to #420,** where the plan said it adds a wait line. Confirmed: the check prints nothing for move 22. Reworded.
7. **Ordering: a review fix in Phase 3 would leave the issue bodies behind.** Folded: the scan and the body block run again after one.
8. **Gap: "a rerun cannot be told from the October one" was false,** since both stamps carry a date and a commit. Reworded.
9. **Gap: a search for open issues finds nothing once link's closes.** Folded: the issue is named.
10. **Acceptance: batch 27's "Done when" left out the NEWS entry and the only test of empty and unknown species,** and batch 28 did not say the guard runs before the script drops its scratch schema. All three folded.

Two sentences in `findings.md` were wider than what was searched, and were narrowed.

Clean: both Touches lines, every count and live state, the placement count, moves 21 and 22 running at once, privacy, and no hidden owner decision. The reviewer did not run link's suite, `R CMD check`, either near-river script, the leak scan or the tick on a copy; the planning session ran the last two.

## Files the plan names

planning/backlog.md
data-raw/near_river_check.R
data-raw/near_river_measure_check.R
data-raw/network_features_prefilter.R
data-raw/fwa_downstream_counts_399.R
R/frs_habitat_predicates.R
R/frs_habitat_classify.R
R/frs_habitat.R
R/frs_cluster.R
R/utils.R
tests/testthat/test-near_river_rules.R
tests/testthat/test-near_river_inherit.R
tests/testthat/test-link_exports.R
research/fwa_upstream_predicate.md
research/fwa_downstream_walk.md
research/README.md
CLAUDE.md
NEWS.md
