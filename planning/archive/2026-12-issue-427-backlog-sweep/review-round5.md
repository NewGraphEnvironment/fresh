# Code check, round 5: Backlog sweep 2026-12-30 (#427)

An enumeration of hard facts. "Value printed" is what this round's own command printed, on 2026-12-30 UTC (the database at 06:45Z). Nothing is marked held from another round's file or from the plan's notes.

## Checklist read

- `code-check-infra.md`: in full, long lines cut at 600 to 700 characters; the rule on a killed `docker exec` client was read in part.
- `code-check-python.md`: in full.
- `code-check-r.md`: 0 of 142 headings; the diff holds no R. 142 not read.
- `code-check-shell.md`: 1 of 79 headings: "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`". 78 not read.
- `code-check-spatial.md`: 2 of 103 headings: "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place". 101 not read.
- `code-check.md`: 16 of 39 headings: the prose of the 14 under `## Mechanisms` (table rows skipped, long lines cut at 600 to 900 characters, the middle of "A wrapper's exit is not the work" not seen), "Documentation Staleness", and the opening of "An assertion that matches an interpolated value cannot see the claim around it". 23 not read.
- The index was read by heading, not in full. The diff was read from the branch and is byte for byte the copy given; the changed files were read in the checkout.

One departure from the rules: `git fetch` was run once, before they had been read. `origin/main` was cc35d9ee before and after.

## Facts

BL is `planning/backlog.md`, BE `backlog_edits.py`, RM the archive's `README.md`, FI `findings.md`, PR `progress.md`, TP `task_plan.md`. Rows that name several places were compared there, and the places agree unless the row says otherwise.

### Versions, commits, dates

| fact as stated | where | command, in short | value printed | verdict |
|---|---|---|---|---|
| cc35d9ee is v0.68.0 | BL, BE, FI, PR | `git show cc35d9ee:DESCRIPTION` | `Version: 0.68.0` | held |
| it was written v0.67.0, and rounds 1 and 4 marked it held | PR | `git grep`; round 1 line 58; round 4 row BL-2 | "checked at cc35d9ee, v0.67.0 / held"; "the version is `DESCRIPTION` at that commit / held" | held |
| the paragraph before it: 1ccc8947 is v0.67.0 | BL (not this branch's) | `git show 1ccc8947:DESCRIPTION` | `Version: 0.67.0` | held |
| main has not moved since cc35d9ee | PR | `git rev-parse origin/main` | cc35d9eebe1e6a478ddb7c5f6770b9c78a7b511a | held |
| the full SHA in the frozen set | FI | the same | the same 40 characters | held |
| the frozen set's two times, 03:40:08Z and 03:49:57Z | FI | none | a stamp kept nowhere else | not printed |
| round 1 is commit 3f025cbf | PR | `git log` | "Code-check round 1: clean (#427)" | held |
| the version was corrected after the archive | PR | `git log` | 8a6800ac archive, then 9201c97d correction | held |
| research file verified 2026-10-28 | BL, TP | its line 3 | `**Verified:** 2026-10-28` | held |
| downstream file: re-verified 2026-12-24, oldest date 2026-10-21 | TP | its line 3 | "2026-10-21 to 2026-12-24" | held |
| the research check flags two files, for age alone | TP | the research-file check | `fwa_downstream_walk.md` FLAG age, `fwa_upstream_predicate.md` FLAG age, no other | held |
| wet's build published 2026-12-27 | BL | its public manifest | `built 2026-12-27T06:10:50Z` | held |
| the local load is of 2026-10-24 | BL | the table's comment | `built 2026-10-24T12:23:01Z` | held |
| October record | BL | both stamp files | 2026-10-21 | held |

### Issues and pull requests

| fact as stated | where | command, in short | value printed | verdict |
|---|---|---|---|---|
| 15 open issues at the read; the 15 of the frozen set | BL, RM, FI, PR, TP | open list, with creation times | 16 open; less #428 (created 06:15:55Z) the 15 listed, number for number | held |
| #423 was the one not placed | BL, RM, FI | `unplaced` on the file at cc35d9ee | #423, and #427, the sweep itself | held |
| all 15 placed now | RM, PR, TP | `unplaced` on the new file | #427 only, which is on the Verified line | held |
| placed count 1+1+2+1+2+7+1 | TP | sum; labels of the seven | 15; speed #65 #167 #275, package boundaries #288, gradient #391 #392 #393 | held |
| tracks keep those seven | BL, TP | the same labels | the same | held |
| PR #426 merged 2026-12-29 | BL, RM, TP, #420 | the PR | merged 2026-12-29T16:47:59Z | held |
| what it merged: helper, stop, output folders, count | BL | the merge's file list; both scripts | `near_river_load.R` new; `nr_load_guard()`, `nr_out_dir()`, `DROP TABLE` between the walks | held |
| link#687 open, a reload of the discharge table | BL, RM, FI, TP, #420's wait line | the issue | open, "Reload wet's published flow ..." | held |
| link#687 says to keep the old load aside first | BL | its body | "keep it whole. Before the reload, rename it aside" | held |
| the reload is link's, and fresh's first task moves there | BL | link#687's last paragraph; #420's body | both say so | held |
| the two fwapg issues open | BL, FI, TP | open list of fwapg | #60 and #36, both listed | held |
| line 45 of the load script still tests `ST_Intersects` | FI, TP | the raw file on `newgraph` | line 45: `ON ST_Intersects(ST_LineInterpolatePoint(s.geom, .5), w.geom)` | held |
| fwapg has one issue on a malformed local code, found by the search given | FI | that search | #3, and #52, which is on `FWA_WatershedAtMeasure()` | held |
| no open item in fwapg or link is about the rule or the confluence step | FI | titles, by two searches (`fwa_upstream`, `confluence`) | fwapg #3, #52, #59, #49, #8; none on it; none in link | held for titles |
| move 13 waits since 2026-12-03 | TP | the file at 52bae2c2 (2026-12-03) | the row, `**waiting**` | held |
| move 22 waits since 2026-12-29 | TP | `git log` | cc35d9ee, 2026-12-29, "Move 22 waits on the discharge reload" | held |
| move 8 merged 2026-12-23 | TP | `git log` | PR #395 merged 2026-12-23 | held |
| #399 re-verified the downstream file | TP | the issue | "Re-verify research/fwa_downstream_walk.md", closed | held |
| #428 is the mouth case, filed, unplaced | RM, PR | the issue | open, that title, created 2026-12-30T06:15:55Z | held |
| filed after a search for one already open | PR, TP | none | an act of the build session | not printed |
| no pull request open; no move claimed | TP, FI, PR | open list | no PR in it; `in-flight` on #427 alone | held |
| #41's repo does not exist yet | TP | none | not looked up | not printed |
| the plan's copies of #428 and #423's section are the live text | TP | line compare | equal, 32 lines; equal | held |
| #420 and #423 agree with their moves | TP | `umbrellacheck` 22 and 23 | no line, rc 0 | held |

### Counts on the stream network and the function

| fact as stated | where | command, in short | value printed | verdict |
|---|---|---|---|---|
| 3,754 segments in 35 groups, one label, below 10 m | BL, RM, FI, PR, TP, #423, #428 | count on `fwa_stream_networks_sp` | 3754, 35 (highest start 9.98 m; the same at `<= 10`) | held |
| 3,456 of edge type 1450 | BL, RM, FI, PR, TP, #428 | by edge type | 3456 | held |
| 256 / 32 / 6 / 3 / 1 of 1100 / 1350 / 1475 / 1250 / 1300 | FI | the same | the same five | held |
| 3 on the river's main line | BL, RM, PR | `blue_line_key = watershed_key` | 3 | held |
| 1,427 with a local code | FI | the same table | 1427 | held |
| the 7 groups | BL, RM, FI, PR, TP, #423, #428 | groups with a local-coded river above, `999` out | BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE | held |
| the rivers above, by group | FI | the same | 960; 970; 300; 960; 500; 900 and 970; 910 | held |
| arities 4, 10 and 11; the 10 only calls the 11, first measure twice | BL, FI | `pg_get_functiondef` | as stated | held |
| `include_equivalents` and `tolerance`, 0.001 m | BL | the 11-argument signature | `DEFAULT false`, `DEFAULT 0.001` | held |
| the quoted "exclude distributaries ..." comment | FI | the body | word for word | held |
| two lines, `100` / `100` on both | BL, FI | the 8- and 4-argument calls | FALSE, TRUE | held |
| from `100` / `100.2`: to itself on another line; `100` / `100.3`; `100.3` / `100.3`; `100.2` / `100.2` | FI, BL | the 8-argument call | FALSE; TRUE; TRUE; FALSE (first is TRUE in the 4-argument form) | held |
| `100.3` with no local code | BL, FI | both calls | TRUE; NULL | held |
| one line: equal, and 0.0005 m above | FI, BL | the 8-argument call | FALSE, FALSE; 0.0011 m above TRUE | held |
| `''` / `100` to `200`, `999.1`, no local code, `100.3` | FI, BL, #428 | the 4-argument call | TRUE; TRUE; NULL; FALSE | held |
| the three `frs_cluster()` cases, in both directions | BL, FI, TP, #428 | run on session temp tables | from 0 m TRUE; from 1,000 m FALSE; `100.300000` FALSE; the same in `both` | held |
| one stored default build: 19 rearing segments in LFRA for BT, CH, CO, ST | RM, FI, TP, #428 | habitat and streams tables of `fresh_default` | 19 of 19 for each; no other group has any | held |
| at least 233 spawning segments above each | RM, FI | the 8-argument call, minimum over the 19 | BT 448, CH 233, CO 462, ST 234 | held |
| SK, PK and CM have no such rearing segment | FI | the same | 0 rows each | held |

### Code, files and tests

| fact as stated | where | command, in short | value printed | verdict |
|---|---|---|---|---|
| 144 `.bkt_seg()` calls | BL, FI, PR, TP, #423 | parse of `tests/testthat/` | 144 | held |
| none puts two blue lines on one code | BL, FI, TP, #423 | matched arguments, by test block | none; every line but 1 has a code of its own | held |
| default blue line and code | BL, FI | the function | `blk = 1L`, `wscode = "100"` | held |
| `confluence_m` default 10 | BL, #428, TP | `R/frs_cluster.R:146` | `confluence_m = 10` | held |
| the step's text and its function | #428, TP, BL | `R/frs_cluster.R:746-762` | `subpath(cm.wscode_ltree, 0, -1)` in `.frs_cluster_up_pred()`, no group named | held |
| one edit reaches both directions | #428 | callers | lines 305, 357, 547, 626 | held |
| 7 of the 64 frozen strings hold the step | FI | `sql_baseline_323.rds` | 64 strings, 7 | held |
| the five bcfishpass queries, 10 m, one group; sockeye none | FI, TP, #428 | the eight raw files on its `main` | `_bt` 178, `_ch` 189, `_co` 192, `_st` 187, `_wct` 189, each `< 10`, each then `st.watershed_group_code = :'wsg'`; none in `_sk`, `_cm`, `_pk` | held |
| `parameters_fresh.csv` clusters sockeye | #428 | the csv | SK `cluster_rearing` TRUE | held |
| link calls `frs_habitat_connect()` | #428, TP, BL | grep of link's default branch | `R/lnk_pipeline_connect.R:128` | held |
| the search in #428's fifth task finds each text it names | #428, TP | that search | all seven files in its output | held |
| the two quoted passages of the research file | BL, #423, TP | its lines 3 and 75-76 | "not read, only probed"; "in a synthetic fixture / rather than in production" | held |
| `CLAUDE.md`'s note and the comment on `.frs_stream_guards()` | BL, FI, TP | `CLAUDE.md:335`, `R/utils.R:1058-1061` | both say never returned | held |
| `frs_barriers_minimal()` passes both arguments | BL | its DELETE | `false, %s` with `tolerance` | held |
| `fwa_downstream_counts_399.R` reads only, logs to its own folder | BL | its header | "session temp tables only"; `data-raw/logs/fwa_downstream_399/` | held |
| every existing path on the two Touches lines; new ones absent | BL | `ls` | as stated | held |
| 20,186 of 20,497 | BL | wet's published-flow record; its comparison report | "20,186 of the 20,497 segments"; 20,497 | held against wet's record, not counted again |
| October's 2,118 and 22,523 | BL | the 2026-10-21 stamp | "within 1 km 2118, within 20 km 22523" | held |
| 4,236 and 24,641 on 2026-12-28 | BL | none: the run writes a schema | 2 x 2,118 and 22,523 + 2,118 give both | not printed; the sums agree |
| whole-group delete then, one pair since #293 | BL | `R/frs_near_river.R` at b616b44 and now | `DELETE ... WHERE watershed_group_code IN`; scoped to the call's pairs | held |
| `NF272_OUT`; the October file the 399 script reads; both stamps named `<group>_stamp.txt`; BULK 3 with no reference ends after its stamp | BL | the four scripts | as stated | held |
| `wet_load` holds a row per dataset and scenario; the comment only the last scenario | BL | `wet_db_load()`'s help | as stated | held |
| no `wet_load` and no `area_source` on the local database | BL | catalog read | NULL; 0 columns | held |
| the lanes; the ticks; the script's result; its second run | FI, PR, RM, TP | the tools, on copies | `FREE` 13 22, 13 23, 22 23; three `TICKED`; byte for byte `planning/backlog.md`; `REFUSE`, rc 1 | held |

### What is said of the review

| fact as stated | where | command, in short | value printed | verdict |
|---|---|---|---|---|
| plan review: 11 findings, no blocker | TP | `review-plan.md` | 11 numbered, "Blockers raised: 0" | held |
| one sentence of batch 29 narrowed before the commit | PR | the script at 489ca1f1 against fb27ca67 | "No test fixture relied ..." became "No fixture built with ..." | held |
| round 1 clean; rounds 2 and 3 two each, all in #428; round 4 clean | RM, PR | the four files | Clean; 2; 2; Clean | held |
| one of round 3's was inside round 2's fix | RM, PR | round 3's first finding | the fifth task, which 923182d3 wrote | held |
| 106 sentences and 25 places | RM, PR, `review-verdict.md` | round 4 | 56 + 40 + 10; 25 numbered | held |
| no round found a fault in `planning/backlog.md` | RM, PR | the four files; `git diff 7942b2e7 HEAD` | true of what the rounds wrote, but the file had one, corrected in 9201c97d | true as worded; RM leaves the fault out, finding 1 |
| "The review was four rounds, the last an enumeration" | RM, `review-verdict.md` (`rounds: 4`) | PR line 107; this file | a fifth round | false, finding 1 |
| "a fifth round read every version, commit, date and number again from its source" | PR | the "not printed" rows above | not every one | false, finding 2 |

## Findings

- **[severity: fragile]** `planning/archive/2026-12-issue-427-backlog-sweep/README.md:5` — "The review was four rounds, the last an enumeration" and "No round found a fault in `planning/backlog.md`" were written before the version was found wrong. There is now a fifth round, `progress.md:107` says so, and the file did hold a false sentence that two rounds marked held. The README is the record a later session reads first, and it says the opposite of what this review taught: a reader takes four rounds and an enumeration as having cleared the file. Say five rounds, that the version was wrong in the pass's paragraph and passed rounds 1 and 4, and why (a source was named and its value was not printed). `review-verdict.md` in the same folder still reads `rounds: 4` and `reviewed: 7942b2e7`, a commit before the correction to `planning/backlog.md`; it is to be written again by its own block, not by hand.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `planning/archive/2026-12-issue-427-backlog-sweep/progress.md:107` — it says a fifth round "read every version, commit, date and number again from its source". It was written before the round ran, and it is not so for four: the two times in the frozen set, and the pair 4,236 and 24,641, whose run writes a schema. 20,186 was read in wet's record and not counted. This is the same shape as the version: a check recorded before its result. Say that each was read again but for those this file marks "not printed".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No fact in `planning/backlog.md`, #428, #423's added section or #420's wait line was found false. The added text was searched for home and scratch paths, host names, tunnel addresses, credentials and mail addresses: none found.
