# Plan review for #428

Blockers raised: 0
Owner forks: 0

A fresh reader read the plan against the issue, the backlog's batch 31, the code and link's default branch (v0.129.3). Each finding was checked against the code, without the database, before it was folded in. The reviewer's reading of its own queries was not repeated.

1. Acceptance: the count of clusters the guard can reach missed known spawning on the `bcfishpass` bundle. **Folded** (phase 4). That bundle's known table held no bull trout rows, so the number may not move.
2. Gap: the `connect_extra` test was placed in a file that cannot see its helpers, and `.clb_run()` only runs `"both"`. **Folded** (phase 1).
3. Gap: spawning on the cluster's own blue line is found by the downstream trace on measure alone. **Folded** (phase 1): each spawning row has its own line.
4. Acceptance: the stop rule refused changes that follow correctly from a removed rearing cluster. **Folded** (phase 4).
5. Gap: `lnk_pipeline_prepare()` needs `conn_tunnel = conn`, or the crossings step stops. **Folded** (phase 4).
6. Assumption: "can lose no real connection" was not shown for a cluster that touches two rivers. **Folded**: the claim is narrowed, and phase 4 looks in the six groups not read.
7. Gap: where the owner's answer is found was not said. **Folded** (phase 1).
8. Gap: `progress.md` had no resume block. **Declined**: it is written when the plan is parked, after this review.
9. Scope: the open decision read for a builder. **Folded**: reworded. The choice and the recommendation are the same.
10. Gap: what link's suite runner needs. **Folded** (phase 4).
11. Small corrections (sockeye's spawning route, which species bcfishpass runs the step for, `fixed = TRUE`, one harmless statement outside the script's schemas). **Folded**.

Found sound: the guard's reach and its three changed answers, the seven frozen places, the phase 4 design, the versions, and option (b).

## Files the plan names

R/frs_cluster.R
R/frs_habitat.R
man/frs_cluster.Rd
man/frs_habitat_connect.Rd
tests/testthat/test-frs_cluster.R
tests/testthat/test-frs_connectivity_wsg.R
tests/testthat/test-frs_habitat_connect.R
tests/testthat/test-frs_bucket_connected.R
tests/testthat/helper-synthetic.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/helper-sql_baseline_323.R
tests/testthat/fixtures/sql_baseline_323.rds
data-raw/sql_baseline_323.R
data-raw/fwa_upstream_checks_423.R
data-raw/logs/fwa_upstream_423/confluence.tsv
data-raw/parameters_fresh.R
data-raw/habitat_extent_link_322.R
.github/scripts/link_tests.R
research/fwa_upstream_predicate.md
research/bcfishpass_known_habitat.md
research/README.md
planning/backlog.md
