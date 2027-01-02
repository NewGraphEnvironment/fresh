# Plan review of #435, 2027-01-01

Blockers raised: 2
Owner forks: 0

One `Plan` reviewer, from code only, before the baseline. Each finding was checked in the code before it was folded in. Neither blocker needs a decision from the owner: both are about how the loss is measured and told.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | The first draft looked for accessible segments with a barrier inside. Stored access comes from `fwa_downstream()`, which on a falling line counts a barrier above a segment as below it, so the lines of the issue read blocked and would not be seen | Held: read in the function body and in link's gate. Phase 1 now measures the barriers that come back, whatever access reads |
| 2 | Blocker | There, access is understated below the barrier, not overstated above it, and this fix does not open it | Held, same lines. The report splits the two, and the walk's defect becomes an issue of its own |
| 3 | Gap | "Lost but not seen means cut by another source" is false for barriers above the lowest | Held. Replaced by the barriers that come back, tested against the break rule |
| 4 | Gap | "Accessible" was not defined, and two columns answer it | Held. `access_<sp>` is named |
| 5 | Gap | The access views are made in a working schema that is dropped | Held: read in link's run function. The view's SQL is used |
| 6 | Gap | "TATR or MMUS" and a deadline with no outcome were left to the builder | Folded: TATR, and stop and report |
| 7 | Ordering | The wait for the database in Phase 2 stood in Phase 3 | Folded: first box of Phase 2 |
| 8 | Acceptance | No test catches a loop that ends when nothing was dropped | Held. The ending rule is written out, with a test of a ring beside a free barrier |
| 9 | Acceptance | A build without the measure rule passes the issue's five tests when a ring keeps its lowest row | Held: the sweep's fifth review says so. The findings line that said otherwise is corrected, and a named test must catch it |
| 10 | Acceptance | `frs_break_apply()` rounds the measure first, then asks for more than 1 m from both ends | Held: read in `frs_break_apply()`. Part B uses that rule |
| 11 | Acceptance | A new results schema has no barriers for the groups downstream, so its km would not match Phase 1 | Held: link's one-group script says the groups downstream must be stored first. The schemas are seeded |
| 12 | Assumption | The reduction and the access walk ask two functions, which can part on odd codes | Folded: such cases are logged |
| 13 | Assumption | link's raw table holds the group's own falls only | Held: read in link's statement. Part A filters falls |

The reviewer also confirmed that every barrier kept today is still kept, that the loop ends if it runs until no row is left, that every row ends kept or above a kept one, and that a missing code is safe under `EXISTS`. A test row with no local code was added on its advice. It found nothing beyond the issue's scope.

## Files the plan names

R/frs_barriers_minimal.R
R/frs_break.R
R/frs_habitat_classify.R
R/frs_network_features.R
R/utils.R
man/frs_barriers_minimal.Rd
tests/testthat/test-frs_barriers_minimal.R
tests/testthat/helper-db.R
research/fwa_upstream_predicate.md
research/fwa_downstream_walk.md
research/README.md
data-raw/barriers_minimal_435.R
data-raw/logs/barriers_minimal_435
data-raw/logs/fwa_downstream_399/fwa_downstream_body.sql
planning/archive/2027-01-issue-434-backlog-sweep/probe_434.R
CLAUDE.md
