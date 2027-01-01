# Plan review of #434 (backlog sweep 2027-01-01), 2027-01-01

Blockers raised: 0
Owner forks: 0

Two `Plan` reviewers read the plan at once, one the code and data claims of batches 30 and 31, the other everything else: placement, counts, the texts to be published, the build phases and the edit script. Each finding was checked against its source before it was folded in or declined.

## Code and data (10 findings)

| finding | verdict |
|---|---|
| Gap: barriers at different positions also delete each other at the default tolerance, where a line's local code is not under its watershed code | Reproduced, though the cause and the reach given here were too narrow (`review-round1.md`): a made-up pair, 1 of 808 kept in a stored ATNA table, 4 of 40 in an ELKR one. Filed as its own issue; batch 30 says it does not cover it. Letting the measure decide on one line was tried here and is not enough in ATNA, which the issue says (nor in TATR or MMUS: `review-round2.md`) |
| Gap: link's own description of the step goes stale if it is guarded | Held (one dictionary row and its README). Batch 31 files an issue in link |
| Gap: the LFRA comparison names no bundle | Folded: `default` and `bcfishpass` |
| Acceptance: batch 30's tests would pass two wrong fixes | Both run, both pass the old wording. Two cases added |
| Acceptance: the LFRA run has no pass condition | Folded |
| Assumption: `100.5` is not a tributary of `100.3` | Held; reworded in batch 31 and the findings |
| Assumption: the gate says the guard keeps a cluster only for spawning it connects to | Held as too strong; reworded |
| Assumption: not every form of fix was run | Held; the paragraph says which were |
| Scope: `tests/testthat/helper-sql_baseline_323.R` missing from batch 31's files | Held; added |
| Scope: what a tiny tolerance does was left open | Settled: the help says it acts as 0 |

## The rest (11 findings)

| finding | verdict |
|---|---|
| F1 Gap: the research issue's image probe can redo one table only | Held; the task is now three |
| F2 Gap: two of its sentences are wrong | Held; corrected |
| F3 Gap: the re-verified file can be flagged again, and the other flagged file needs only its dates reordered | In part. The issue says the flag stays while October figures do. The reorder is declined: it silences a check that is telling the truth |
| F4 Gap: #428's text and batch 31 each name the other as the plan's source | Held; the issue's body is |
| F5 Gap: #432's first task contradicts what is settled | Held; the task is rewritten in the same edit |
| F6 Gap: the order with #265 and #167 misses files | Held; added |
| F7 Assumption: those texts take #428's gate as answered | Held; reworded |
| F8 Assumption: "any tolerance above 0 keeps its text" closes a question batch 30 leaves open | Settled the other way: batch 30 no longer leaves it open |
| F9 Assumption: not every form of fix was run | As above |
| F10 Ordering: a text corrected during review has no scan | Held; the phase says how |
| F11 Acceptance: a phrase does not match #428's table | Held; reworded |

## Files the plan names

planning/backlog.md
R/frs_barriers_minimal.R
man/frs_barriers_minimal.Rd
tests/testthat/test-frs_barriers_minimal.R
R/frs_cluster.R
R/frs_habitat.R
man/frs_cluster.Rd
man/frs_habitat_connect.Rd
tests/testthat/test-frs_cluster.R
tests/testthat/test-frs_connectivity_wsg.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/helper-sql_baseline_323.R
tests/testthat/fixtures/sql_baseline_323.rds
data-raw/sql_baseline_323.R
data-raw/parameters_fresh.R
data-raw/fwa_upstream_checks_423.R
data-raw/logs/fwa_upstream_423/confluence.tsv
data-raw/docker_image_probe.sh
research/fwa_upstream_predicate.md
research/bcfishpass_known_habitat.md
research/fwa_fetch_determinism.md
research/fwa_downstream_walk.md
research/README.md
