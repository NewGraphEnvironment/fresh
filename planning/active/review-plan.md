# Plan review of #444, 2027-01-02

Blockers raised: 0
Owner forks: 0

One fresh reviewer, reading only, no database. It found the cause argued soundly and the copy a real fix, and that several tests and cases would pass or fail for the wrong reason as first written. 19 findings: 18 folded into `task_plan.md` or `findings.md`, 1 declined.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Acceptance | The first test is red for want of any index on `blue_line_key`: a direct call makes only the one on `geom` | Folded. Checked in `R/frs_near_river.R`: true. The test calls `.frs_index_working()` first, and has a control |
| 2 | Acceptance | "No sequential scan" passes without the two-column index | Folded: an index condition on both columns, in that check only |
| 3 | Gap | How the test sees the plan; who updates | Folded: a wrapper mock, and the first connection updates. A second connection that updated and stayed open would block the index build |
| 4 | Gap | The scratch database lacks the polygon tables | Folded |
| 5 | Ordering | The copy case came after the writer had ended, and would pass without testing the copy | Folded: one writer held throughout, the copy before it ends |
| 6 | Gap | Nothing parts dead rows from unusable indexes, and the issue's no-writer `VACUUM` comparison was missing | Folded: a case with a read snapshot only, and the `VACUUM` case; each outcome has a reading |
| 7 | Acceptance | "No statement running" misses an idle open transaction | Folded: no other `backend_xid`, `backend_xmin` or prepared transaction |
| 8 | Gap | The order of rollback and drop now matters | Folded, with a test and a mutation |
| 9 | Gap | A name built from the table's could be cut to the table's own, and the drop take the streams table | Folded: a random name, temp read from the catalog |
| 10 | Scope | The contest of temp and `UNLOGGED` is nearly decided | Folded: `UNLOGGED`, temp for a temp source |
| 11 | Acceptance | Two timings an arm cannot carry a 10% rule | Folded: a warm-up, five an arm, medians and spread |
| 12 | Assumption | The record does not fit in full: some stalls began beside a reader | Folded into `findings.md`, the capture's reason and the owed item. Read again in link's stall record: true |
| 13 | Gap | The capture reported on the source, not the table walked | Folded |
| 14 | Scope | Listing other writers is more than asked | Folded: left to link's sampler |
| 15 | Acceptance | The equality checks could pass on little | Folded: rows above zero for each pair, equal counts, the `default` bundle |
| 16 | Gap | The connector-length query also reads the streams table | Folded: it stays on `table` |
| 17 | Scope | Two column lists and a test that they agree | Folded: one helper |
| 18 | Ordering | The fix is built before the cause is measured on real rows | Folded as a limit: nothing states the cause as shown until Phase 2. The order stays, since the database is in use and Phase 2 can withdraw the copy |
| 19 | Gap | The heading "Decided at the gate" over a plan with no gate | Declined: it is the heading every plan of this repo uses, and the line under it says who decided |

## Files the plan names

```
R/frs_near_river.R
R/frs_habitat_classify.R
R/frs_habitat.R
R/frs_network_features.R
R/utils.R
tests/testthat/test-frs_near_river.R
tests/testthat/test-habitat_partition_293.R
tests/testthat/helper-near_river.R
tests/testthat/helper-db.R
tests/testthat/test-test_table_names.R
dev/mutation_sweep_sites_habitat_293.csv
data-raw/near_river_stall_444.R
data-raw/logs/near_river_stall_444
research/index_usability.md
research/README.md
man/frs_near_river.Rd
CLAUDE.md
NEWS.md
_pkgdown.yml
```
