# Findings — Backlog sweep 2026-12-30 (#427)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read (2026-12-29, `origin/main` at cc35d9ee, v0.67.0)

Every query below was a read, or ran on session temp tables, on a local fwapg.

- **One issue was unplaced: #423.** Its premise holds. The 8-argument call with the same two codes on two blue lines returns FALSE; the 11-argument body excludes the case by name ("exclude distributaries with equivalent codes and different blkeys"). The 10-argument form only calls the 11-argument one, passing the first measure twice.
- **The 11-argument body where the first segment's two codes differ:** the same blue line at or above the measure plus the tolerance; or a tributary whose watershed code is above the local code and not under it; or the same watershed code with a larger local code. From `100` / `100.2`: `100` / `100.2` on another line is FALSE (TRUE in the 4-argument form, which uses `>=`), `100` / `100.3` TRUE, `100.3` / `100.3` TRUE, `100.2` / `100.2` FALSE. On one line an equal measure is FALSE, and so is one 0.0005 m above. `100.3` with no local code is TRUE in the longer form and NULL in the 4-argument one, so `CLAUDE.md`'s note and the comment on `.frs_stream_guards()` that unmapped segments are never returned do not hold for every form.
- **The file's third section is wrong on real data.** 3,754 segments in 35 groups have a one-label watershed code and start below 10 m: 3,456 of edge type 1450, 256 of 1100, 32 of 1350, 6 of 1475, 3 of 1250, 1 of 1300. 1,427 of them carry a local code. Groups that also hold rows with a local code on a river sorting above, `999` left out: BARR (960), CHWK (970), FRCN (300), INKR (960), KISP (500), LFRA (900 and 970), LSKE (910).
- **`fwa_upstream('', '100', x, x)`** is TRUE for `200`, and for the placeholder `999.1` where it has a local code; NULL with no local code; FALSE for `100.3`.
- **`frs_cluster()` on made-up tables** (both directions): a rearing cluster on `100` from 0 m with its only spawning on `900.100000` is kept; from 1,000 m, or on `100.300000` from 0 m, it is removed.
- **Reach in one stored build of link's default run:** rearing segments with a one-label code below 10 m in the 7 groups were read for BT, CH, CO, ST, SK, PK and CM. Only LFRA has spawning on a river sorting above (19 segments for each of BT, CH, CO and ST), and for each of the 19 the ordinary 8-argument check already finds at least 233 spawning segments upstream, so the parent-stream step decides none of them. SK, PK and CM have no such rearing segment.
- **No `.bkt_seg()` fixture relied on #423's sentence:** 144 calls parsed, none with a blue line of its own on the default watershed code.
- **The `subpath()` step is part of a rule fresh follows for parity:** the same expression, with the same 10 m, is in five of bcfishpass's habitat queries (bull trout, chinook, coho, steelhead, westslope cutthroat). Each of the five also reads spawning in one watershed group only, and its sockeye query has no such step (read 2026-12-30, from review round 2).
- **`test-sql_baseline_323.R`** freezes statements that hold the `subpath()` step (7 of its 64 strings).
- **The waits are unmet:** the two fwapg issues and NewGraphEnvironment/link#687 are open, and line 45 of the lookup table's load script on fwapg's `newgraph` still tests with `ST_Intersects`. No open issue or pull request in fwapg or link is about `fwa_upstream`'s rule or the confluence step; fwapg has one on a malformed local code that misleads the function on a single segment (search `repo:NewGraphEnvironment/fwapg is:open fwa_upstream`).
- **`lanes` over the draft:** `FREE 13 22`, `FREE 13 23`, `FREE 22 23`. Each open move ticks cleanly on a copy. `backlog_edits.py` refuses its second run.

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
#423
#427

frozen: 2026-12-30T03:40:08Z cc35d9eebe1e6a478ddb7c5f6770b9c78a7b511a
since: 2026-12-30T03:49:57Z cc35d9eebe1e6a478ddb7c5f6770b9c78a7b511a
state: MOVE-STATE: move 13 (#358) unclaimed
state: MOVE-STATE: move 22 (#420) unclaimed
state: MOVE-STATE: move 23 (#423) unclaimed
