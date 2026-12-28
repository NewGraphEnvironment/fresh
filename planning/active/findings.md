# Findings — Backlog sweep 2026-12-28 (#422)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read (2026-12-28, `origin/main` at 1ccc8947, v0.67.0)

- **One issue was unplaced: #420.** Its premise holds. `data-raw/near_river_check.R` (line 86) and `data-raw/near_river_measure_check.R` (lines 52 and 130) are the only scripts that read `discharge.fwa_v1_segment_monthly`; two archived probe files under `planning/` name it too. Neither names the build in its stamp.
- **#420's second task cannot be done as written on every database.** It names `discharge.wet_load`. On a local fwapg the discharge table was loaded from the build of 2026-10-24, has no `area_source` column, and has no `discharge.wet_load` beside it. The build is in the table's comment. The load table is shared by every dataset in its schema, so it can also exist with no monthly row.
- **Both scripts write to fixed folders** (`data-raw/logs/near_river_259/`, `near_river_262/`). `data-raw/fwa_downstream_counts_399.R` line 280 reads `near_river_259/bulk_compare.csv` as the October record.
- **The reload is not fresh's.** link has an open issue on it, which says when it happens, how much to load back, and to copy the old annual flow aside first.
- **#414's wait is met.** NewGraphEnvironment/knowledge#531 closed as completed on 2026-12-28. On that package's default branch (v0.23.5) `R/compare_rules.R` calls `fresh::frs_near_river_specs()`, with a floor of fresh 0.62.0. A `git grep` of its and link's default branches finds no taker of `.frs_near_river_specs()`. An org code search shows no other repo naming it outside planning notes and one old log. A third internal, `.frs_near_river_walk_sql()`, is taken by that package's `data-raw/walk_bank_check.R` and has no export.
- **`.frs_run_connectivity()`** is still taken by name in one place there, `scripts/0298-ch-rule-compare.R`, which is kept as it ran. `CLAUDE.md`'s link paragraph says the package takes it and pins no fresh version, so the paragraph is stale for both internals.
- **The two fwapg checks are unmet:** both issues are open, and line 45 of the lookup table's load script on `newgraph` still tests with `ST_Intersects`.
- **`research/fwa_upstream_predicate.md`:** the rows of both its tables were run again and hold. Its sentence "Across blue lines the 8-arg form falls back to the ltree rule above, equality included" does not: the same codes on two blue lines return FALSE, and the installed 11-argument body excludes the case by name.
- **`lanes` over the draft:** `FREE 13 21`, `FREE 13 22`, `FREE 21 22`. Each open move ticks cleanly on a copy. `backlog_edits.py` refuses its second run.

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
#414
#420
#422

frozen: 2026-12-28T18:37:47Z 1ccc8947f74df0da02d66044bb19ce60fcb8c87b
since: 2026-12-28T18:44:33Z 1ccc8947f74df0da02d66044bb19ce60fcb8c87b
state: MOVE-STATE: move 13 (#358) unclaimed
state: MOVE-STATE: move 21 (#414) unclaimed
state: MOVE-STATE: move 22 (#420) unclaimed
