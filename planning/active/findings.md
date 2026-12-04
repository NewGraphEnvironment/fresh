# Findings — Backlog sweep 2026-12-04 (#361)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Measurements (2026-12-04, origin/main at e3186ad, v0.60.0)

- Open issues: 37, the same set on the first list and on the re-list at step 4.
- `backlog_moves.sh unplaced`: #353, plus this sweep's own issue #361.
- `research_check.sh`: no file flagged.
- #353's premise: `.frs_persist_delete_key()` at `R/utils.R:1371` returns `watershed_group_code` for a non-NULL `wsg_code` before the `linear_feature_id` comparison at lines 1390-1401. Confirmed in the tree. Its callers are `R/utils.R:176` (habitat target), `R/frs_near_river.R:373` (near_river guard), `R/utils.R:1977` (delete statement) and `R/utils.R:2049` (`to_streams` persist). `.frs_near_river_check_shape()` (`R/frs_near_river.R:449-467`) already refuses a one-sided `linear_feature_id` for every job.
- Move 5 (#322) is two PRs. The first merged (PR #360, which closed #218). The second is outstanding and carries #300, and #322's claim is still held.
- link at `origin/main`: `lnk_pipeline_classify.R:119` calls `fresh::frs_habitat_classify()` with no `wsg_code`, so it never reaches the whole-group branch; and link's prepared streams carry `linear_feature_id` (`lnk_pipeline_prepare.R`). link has no open issue or PR on `linear_feature_id` and the classify writer beyond its column-name work, which waits on #44.
- fwapg: the lut fallback-predicate issue move 13 waits on is still open, and so is the downstream-walk decision #265 waits on.
- `members_check.sh --list` reads a `## Batch 15: ...` section's table as `#353	15` (probed).
- `lanes` over the draft: one `LANES-NEW` line, `CLASH 5 10`, whose file list gains `research/id_segment_identity.md`. Moves 5 and 10 already clash, and move 10 already waits on move 5, so this is no new pair and changes no `waits on`.

## Frozen set

#41
#44
#65
#85
#105
#167
#199
#246
#257
#265
#275
#288
#300
#304
#322
#325
#328
#329
#330
#334
#335
#336
#340
#341
#342
#345
#346
#349
#351
#352
#353
#354
#355
#356
#357
#358
#361

## Backlog edits

The draft the build writes, as a unified diff against `planning/backlog.md` at e3186ad:

```diff
@@ -4,6 +4,8 @@
 
 **Verified:** 2026-12-03 against 32 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`) and its comments, each premise checked against `origin/main` at 70ac023 (v0.59.0); link's `getFromNamespace()` calls into fresh read at link's `origin/main`; the fwapg and link issues the bodies name, read for state · the sweep's own issue, #338
 
+**Verified:** 2026-12-04 against 37 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #353) and its comments, its premise checked against `origin/main` at e3186ad (v0.60.0); link's `frs_habitat_classify()` call and its streams table read at link's `origin/main`; the fwapg issues move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in · the sweep's own issue, #361
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
 A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for a blocker outside this file (the owner, another repo, a PR, a count).
 When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance: the next `/backlog-sweep` reads the issue as unplaced, and folds it into a move other than the one it was split from.
@@ -22,7 +24,7 @@ When the plan finds that a batch, or one of its members, is more than one PR's w
 | - [x] 7 | #324 | 7: docker image and loader rebuild (5 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/337 | D | — | opus |
 | - [ ] 8 | #325 | 8: gradient breaks (2 issues) | open | A | 1, 3, 5, 10 | fable then opus |
 | - [ ] 9 | #354 | 10: link guard (2 issues) | open | C | — | opus |
-| - [ ] 10 | #355 | 11: connectivity step and parameter reads (4 issues) | open | A | 5, 9 | opus |
+| - [ ] 10 | #355 | 11, 15: connectivity step and parameter reads, whole-group persist key (5 issues) | open | A | 5, 9 | opus |
 | - [ ] 11 | #356 | 12: vignettes on fresh's own outputs (5 issues) | open | B | — | opus |
 | - [ ] 12 | #357 | 13: local database build checks (2 issues) | open | A | 5, 8, 10 | opus |
 | - [ ] 13 | #358 | 14: move an existing local fwapg, and rebuild the lut (2 issues) | **waiting** on fwapg's fix to the lut's fallback predicate, the one #304 names, merged to fwapg's `newgraph` branch | D | — | opus |
@@ -49,6 +51,7 @@ Tracks are separate efforts, not moves, each worked across several repos from it
 | 12 | #356 | vignettes on fresh's own outputs: #345, #340, #346, #341, #342 | 5 | #345 persisted outputs or a fresh run with the bundled CSVs; #342 ship the `.Rmd.orig` sources or not | — | one regeneration and re-knit of every vignette |
 | 13 | #357 | local database build checks: #334, #336 | 2 | #336's option (re-key, point the trial example elsewhere, or carry the fwapg rework); #334 call `process.sh` or repeat its load steps | — | one scratch fwapg built from `docker/` verifies both |
 | 14 | #358 | move an existing local fwapg, and rebuild the lut: #335, #304 | 2 | a change to the owner's machine; whether to bring fwapg functions current (its own before/after of link's outputs); re-publish the lut's Parquet copy | — | one before/after of link's outputs over one maintenance window |
+| 15 | #355 | whole-group persist key: #353 | 1 | refuse a whole-group job whose two tables disagree on `linear_feature_id` (in the chooser, for every writer, or in classify alone), or take the insert's columns from the target and refuse only a column the source cannot supply | — | move 5's second PR rewrites the same insert and key first, and this move waits on it |
 
 ### 1. Watershed-group keying fixes
 
@@ -162,6 +165,14 @@ Four defects in what the connectivity step and the habitat readers take from the
 
 #335: an existing local fwapg is still on the old image (GEOS 3.9.0), so moving it means a collation rebuild, a PostGIS extension update and a before/after of link's outputs. #304: a database built on arm64 misses lut rows whose stream midpoint lies on a watershed edge (2,835 in 239 groups); the fix is the lut's fallback predicate in fwapg, open there, after which the lut is rebuilt and its per-group Parquet copy re-published. #304's third ask, listing the other derived tables built under GEOS 3.9.0, is read against its own later measurement, which puts the miss in the architecture rather than the GEOS version: only the lut uses a spatial predicate in fwapg's load. #335's last step is the same rebuild, so the move waits for the fwapg fix and pays for one before/after of link's outputs, over one window with link runs stopped. Gate: a change to the owner's machine and its database; whether to bring the database's fwapg functions current in the same window; re-publishing the Parquet copy. In flight elsewhere: fwapg has a second, larger lut gap open (segments with no lookup row at all; search `repo:NewGraphEnvironment/fwapg is:open fwa_streams_watersheds_lut`), which the same rebuild would pick up if it lands first.
 
+### 15. Whole-group persist key
+
+- [ ] Carried by move 10, #355
+
+**Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`
+
+#353: a whole-group `frs_habitat_classify()` from a streams table with no `linear_feature_id` into a habitat target that has the column writes every row with a NULL parent. `.frs_persist_delete_key()` returns `watershed_group_code` for a whole-group job before it compares the two tables' `linear_feature_id`, so the one-sided refusal a custom-AOI job meets never runs, and the insert leaves the column out (read on `origin/main` at e3186ad). A later custom-AOI run into that target is refused by the NULL-key guard, and the unique key move 5 adds does not constrain a row holding a NULL. The chooser has four callers: the habitat target, the `near_river` guard, the delete statement and `to_streams`' persist. The `to_streams` writer has the same hole (it adds a source's missing columns to the target, never the reverse), though `frs_habitat()`'s working table always carries the column. The `near_river` writer already refuses a one-sided `linear_feature_id` for every job, so a classify meets #353 only with no `near_river` walk, or with a `near_river` table that lacks the column too. Found while move 5 was built and named there, so it joins a move other than move 5. Move 5's second PR moves the key and the insert to the segment's extent and edits the same lines, so this batch re-measures #353 on `main` after that PR merges. link calls `frs_habitat_classify()` with no `wsg_code`, so it never reaches the whole-group branch and neither option changes a link run. Gate: refuse, as the custom-AOI branch does, in the chooser (every writer) or in classify alone; or take the insert's column list from the target and refuse only when the source cannot supply a column the target has, which changes `research/id_segment_identity.md`'s sentence that one table carrying the column while the other does not is an error.
+
 ## Singles
 
 - #105: feature-code categories; nothing consumes them today. Keep, or close on the owner's word.
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
