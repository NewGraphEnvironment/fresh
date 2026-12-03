# Plan review — Backlog move 6: bcfishpass parity in habitat classification (#323)

Blockers raised: 1
Owner forks: 2

Reviewed 2026-12-03 by a Plan agent, before the baseline, against the issue, its four members, the code the plan names, link at its `origin/main` and bcfishpass at `7bafb952`. Counts are of what the review raised, before anything was folded in. "Probed" means the planning session reproduced the claim; "taken as read" means it did not.

## Findings

| # | category | finding | verdict |
|---|---|---|---|
| 1 | Blocker | Known spawning is not a trigger in all three rearing blocks for every species: the downstream-of-spawning block reads it for BT alone. The locked `connect_extra` would over-credit CH, CO, ST and WCT. | Probed, true (line numbers in `findings.md`). Folded: `connect_extra_upstream`, `known_species`, `known_upstream`. The defaults are an owner fork, under `## Open decisions`. |
| 2 | Assumption | Running `data-raw/bcfishpass_params.R` overwrites the thresholds and method CSVs, which fresh has extended and link reads. | Probed for thresholds (24 columns against 12), true. Folded: the fresh table moves to `data-raw/parameters_fresh.R`; the old script is not run. |
| 3 | Assumption | The `"contain"` bullet misquotes line 331's spacing. | Folded: Phase 3 copies the lines and names the three spaces. |
| 4 | Assumption | link ships four bundles, not two; GR is a further difference. | Taken as read; recorded in `findings.md`. The conclusion is unchanged. |
| 5 | Gap | The third step of the "both" cluster needs the extra match on the streams row as an `EXISTS`; a join would inflate the running length sum. | Taken as read against lines 542-573. Folded into Phase 4's SQL rules, with `SELECT DISTINCT` and an index. |
| 6 | Gap | Sockeye (and KO, GR in link's defaults) would take the trigger; bcfishpass's sockeye reads none. | Probed (SK `cluster_rearing` TRUE in the bundled file). Folded: `known_species`. |
| 7 | Gap | Three more differences from bcfishpass: `min()` over overlapping known rows, no access test in the first rearing block, coho known rearing. | Coho probed, true; the other two taken as read. Declined as build work (no member issue asks); recorded in `findings.md` and in the export's roxygen. |
| 8 | Gap | `test-frs_cluster.R:165` mocks `.frs_cluster_both` with fixed formals. | Taken as read. Folded as an expected edit. |
| 9 | Gap | `test-habitat_partition_293.R:905` pins 19 `.frs_key_match()` calls and requires the `lfid` spelling. | Probed, true. Folded into Phase 4. |
| 10 | Acceptance | `contain_round` loses its cast or its source-side `round()` with every fixture still green. | Folded: two more cases in Phase 3. |
| 11 | Acceptance | The bridged overlay capture needs more mocks than named. | Folded into Phase 1. |
| 12 | Acceptance | The cluster capture misses the two statements sent through `DBI::dbGetQuery()`; "no statement names the extra table" cannot fail; the wrapper equality is true by construction; one kept cluster proves one site. | `dbGetQuery` probed (lines 536, 609), true. Folded: Phase 1's committed fixture and baseline test, one fixture per SQL site, the existing tests passing unedited. |
| 13 | Ordering | The overlay's identity proof goes stale when Phase 4 moves the truthiness clause. | Folded: baselines taken once in Phase 1; the extraction is Phase 3's first step. |
| 14 | Acceptance | Phase 6's "identical to `origin/main`" cannot be a test. | Folded: judged by Phase 1's baseline. |
| 15 | Gap | #189's error-path tests are missing. | Folded into Phase 4's tests. |
| 16 | Gap | #178's reported gap has no home once the PR closes it. | Folded: Phase 5 files a link issue; the PR says it closes #178 on the mechanism. |
| 17 | Acceptance | link's suite can match with its database tests skipped in both runs. | Folded into Phase 5. |
| 18 | Gap | `NEWS.md` has no development heading. | Probed, true. Folded into Phase 2. |
| 19 | Assumption | `all.equal()` hides a second wrong cell; `0.20` becomes `0.2`; the minimum reads back as integer. | Folded: cell-by-cell comparison, the two harmless changes named. |
| 20 | Scope | #258: build or close is the owner's; the evidence for close checks out. | Owner fork, under `## Open decisions`. |

Sound as written, per the review: the BT cluster values, the rounding rule and its cast, that `frs_habitat()` calls no overlay, link's call order, the pinned formals, the four-segment separation of the three range rules, Phase 6's line numbers.

## Files the plan names

CLAUDE.md
NAMESPACE
NEWS.md
README.md
_pkgdown.yml
R/frs_cluster.R
R/frs_habitat.R
R/frs_habitat_classify.R
R/frs_habitat_overlay.R
R/utils.R
data-raw/bcfishpass_params.R
data-raw/parameters_fresh.R
data-raw/pipeline_wsg.R
data-raw/predicates_fixture_0410.R
data-raw/sql_baseline_323.R
data-raw/vignette_habitat_pipeline.R
inst/extdata/parameters_fresh.csv
inst/extdata/parameters_habitat_method.csv
inst/extdata/parameters_habitat_thresholds.csv
man/frs_cluster.Rd
man/frs_habitat_classify.Rd
man/frs_habitat_connect.Rd
man/frs_habitat_overlay.Rd
planning/archive/2026-11-issue-318-watershed-group-keying/README.md
planning/backlog.md
tests/testthat/fixtures/sql_baseline_323.rds
tests/testthat/helper-synthetic.R
tests/testthat/test-frs_bucket_connected.R
tests/testthat/test-frs_cluster.R
tests/testthat/test-frs_habitat.R
tests/testthat/test-frs_habitat_classify.R
tests/testthat/test-frs_habitat_overlay.R
tests/testthat/test-frs_params.R
tests/testthat/test-habitat_partition_293.R
tests/testthat/test-sql_baseline_323.R
vignettes/habitat-pipeline.Rmd
