# Findings — Backlog sweep 2027-01-01 (#434)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read (2027-01-01, `origin/main` at 4102bbc9, v0.68.1)

Every query below was a read, or ran on session temp tables, on a local fwapg (PostgreSQL 17.5, PostGIS 3.5.2). `probe_434.R` beside this file runs the #432, #428 and default-tolerance probes again.

- **Two issues were unplaced: #428 and #432.** Neither has a comment. `git log` shows no commit to `R/frs_cluster.R` or `R/frs_barriers_minimal.R` since either was filed.
- **#432, the function's `DELETE` on made-up rows** (code `100` / `100`, one blue line). The ids left, by form of the statement:

  | rows | tolerance | today | one stays | all stay |
  |---|---|---|---|---|
  | 1, 2 at 100 m | 1 or 0.001 | 1, 2 | 1, 2 | 1, 2 |
  | 1, 2 at 100 m | 0 | none | 1 | 1, 2 |
  | 1, 2, 3 at 100 m | 0 | none | 1 | 1, 2, 3 |
  | 1, 2 at 100 m, 3 at 500 m | 0 | none | 1 | 1, 2 |
  | 1, 2 at 100 m, 3 at 50 m | 0 | 3 | 3 | 3 |
  | 1, 2 at 100 m, local codes `100.2` and `100.3` | 1 | 1 | 1 | 1, 2 |
  | the same | 0 | none | 1 | 1, 2 |

  "All stay" adds `AND NOT (same blue line AND same measure)`. The sixth row is why it goes in at 0 only. Two wrong forms were run at 0 as well: one that compares the measure and not the line also keeps a tributary barrier at the same measure, and one that also asks for equal codes deletes both rows of the last case. Refusing 0, the other form #432 names, was not run.
- **A tolerance of 1e-12 at 1,000,000 m** answers TRUE for a position against itself, and 0.001 answers FALSE.
- **link calls `frs_barriers_minimal()` once,** with `from` and `to` alone (`R/lnk_pipeline_prepare.R`, link's `origin/main` at 9557e8be). An org code search found no other caller outside fresh.
- **#428, the statement `.frs_cluster_up_pred()` writes,** as it is and with `nlevel(cm.wscode_ltree) > 1` added, on the seven rows of `data-raw/fwa_upstream_checks_423.R`'s `confluence` section: three change (the other river and the placeholder from TRUE to FALSE, the row with no local code from NULL to FALSE), four do not. Spawning on `100.5` stays TRUE from a cluster on `100` (its own tributary) and from one on `100.3` at its mouth (a tributary of the river it joins).
- **Barriers also delete each other at the default 1 m** (found by the Plan review, reproduced 2027-01-01). Where a row's two codes differ, `FWA_Upstream()` also answers from the codes alone: "same watershed code, larger local code" counts a lower barrier as upstream of a higher one wherever the local code falls going upstream, and the tributary test counts any two positions so where the local code sorts below the watershed code. 3,681 pairs of neighbouring segments on 1,695 lines are so; 3,329 of them, on 1,528 lines in 184 groups, hold only local codes that are the watershed code or under it. The parked plan gave the tributary test as the cause and 569 rows on 210 lines in 107 groups (local code not under the watershed code) as the reach: only 172 of those rows answer TRUE both ways on their own codes, and the other 397, every stored ATNA and ELKR row among them, do not (review round 1). Made-up pairs at 100 and 500 m: `100.5` / `100.2` twice, both go; `100` / `100.3` below `100` / `100.2`, both go. Lines with ordinary codes in stored link runs: TATR steelhead, line `360827040`, 0 of 16 kept; MMUS grayling, line `359442812`, 0 of 13; with the measure deciding on one line, each keeps its lowest. That was the line alone: with the barriers under it, tributaries still lose theirs, to a barrier that is itself deleted (review round 2). Barriers with no kept one at or below, on each line and under its code, as it is / the measure deciding / that and only a kept barrier removing another: (one line read by the measures alone, the function asked between lines only; the counts are the same where it is asked on one line too, but that reading would pass a wrong fix, review round 4) TATR 51 / 11 / 0 of 60, MMUS 35 / 3 / 0 of 38, ATNA 807 / 764 / 0 of 808, ELKR 9 / 0 / 0 of 40, and the last form keeps 4, 3, 22 and 5 rows. Across two lines barriers can also delete each other in a ring, where the last form can place none of them (review round 3): the falling pair with `100` / `100.25` on a side channel, or `100.5` / `100.2` on each of two lines. Keeping one and going on leaves every row kept or above a kept one. 293 falling pairs on 197 lines in 95 groups have the codes for a ring; the four stored sets have none. Two tables of stored link runs, the function's `DELETE` on the rows of one river system, as it is and with the measure deciding on one line:

  | table | rows | odd codes | kept, as is | none kept at or below, as is | kept, measure decides | none kept at or below, measure decides |
  |---|---:|---:|---:|---:|---:|---:|
  | ATNA, chinook, under `910.275583.999439.282241` | 808 | 4 | 1 | 807 on 73 lines | 2 | 764 on 72 lines |
  | ELKR, westslope cutthroat, under `300.625474.584724.668704` and the rivers above it in the code | 40 | 3 | 4 | 9 on 1 line | 5 | 0 |

  The stored reduced table for ATNA holds 1 row there too. The review compared 327 of 460 stored pairs and found such losses in 23 tables of 7 schemas; that wider count was not repeated. No effect on access was traced.
- **link's text on the step:** its dictionary of fresh's parameters says of `cluster_confluence_m` that the check "also considers the parent stream". Its tests of the preparation step replace `frs_barriers_minimal()` with a stand-in; a live test in `test-lnk_pipeline_load.R` (a run with no crossings step) runs it for real, checks nothing in the reduced table, and skips without a database.
- **The count behind #428 repeats:** 3,754 segments in 35 groups, 1,427 with a local code.
- **`tests/testthat/fixtures/sql_baseline_323.rds`** holds 64 statements, 7 of them with the `subpath()` step.
- **The waits are unmet:** the two fwapg issues and NewGraphEnvironment/link#687 are open, and line 45 of the lookup table's load script on fwapg's `newgraph` still tests with `ST_Intersects`. No open issue or pull request in link is about clustering or the barrier reduction. fwapg has open issues that name `fwa_upstream`, neither on tolerance or the confluence step (search `repo:NewGraphEnvironment/fwapg is:open fwa_upstream`). One of them, NewGraphEnvironment/fwapg#3, is a cause of #435 met on one segment: a local code that falls going upstream.
- **`research/fwa_fetch_determinism.md`:** the Bulkley counts, the unique indexes, the fetchers' use of `ST_Normalize()`, `digits = 15` and the default image were read and hold. Nothing else in it was taken again.
- **`lanes` over the draft:** `FREE` for 13-22, 13-24, 13-25, 22-24, 22-25 and 24-25. Moves 24 and 25 each tick cleanly on a copy. `backlog_edits.py` refuses its second run.

## Frozen set

#41
#65
#167
#265
#275
#288
#304
#335
#358
#391
#392
#393
#420
#428
#432
#434

frozen: 2027-01-01T04:14:42Z 4102bbc9c661359638723fb2a9b901b17c005575
since: 2027-01-01T04:14:42Z 4102bbc9c661359638723fb2a9b901b17c005575
state: MOVE-STATE: move 13 (#358) unclaimed
state: MOVE-STATE: move 22 (#420) unclaimed
state: MOVE-STATE: move 24 (#432) unclaimed
state: MOVE-STATE: move 25 (#428) unclaimed
