# Task: Backlog sweep 2026-12-04 (#361)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4). The owner's yes to it is the go; a no closes this issue with the owner's words as its comment.

Sweep: 0 moves, 1 batches, 0 closures, 37/37 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate puts this report to the owner. These were decided while planning, as mechanism:

- **#353 joins move 10 (#355) as a new batch 15, not move 5.** Its body says it was found while move 5 was built and not fixed there. The backlog header sends an issue split from a move to some other move. This sweep reads that rule as covering an issue found during a move and named after it too: that is an extension of the rule, and it guards against the same thing, move 5's merge ticking the issue while it is undone. Move 10 already waits on move 5 and already edits `R/utils.R` (the chooser) and `R/frs_habitat_classify.R` (the insert). #353 gets its own batch, not a fifth member of batch 11, because batch 11 is about what the connectivity step and the readers take from their inputs, and #353 is a writer's delete key: its own phase in move 10's plan.
- **No new move.** One issue fits an open move by its files, and the header adds a move only when none fits.
- **Move 10's model stays `opus`**: the row exists, and #353 is multi-file code with a design choice, which is the rubric's `opus` clause.
- **#355's body gains a `## Batch 15: whole-group persist key` section**, which `members_check.sh` reads (probed: it lists `#353	15`). Its opening line gains #353's consequence, and its title names both batches, as the Moves row now does. The edit is public text, so step 6's scan reads it: it is drafted as `$GD/umbrella_355.md` and `UMBRELLAS=1` counts it, though step 7 edits that issue rather than filing a new one.
- **The Plan review ran before this baseline**, and its corrections are folded in (`review-plan.md`).

## The report

### Proposed closures

None. Nothing in the frozen set is done, superseded or of no consequence by a measurement taken this pass. The two singles still waiting on the owner's word stay as they are: #105 (keep, or close on the owner's word) and #246 (close, or build option 2).

### The moves and their batches

No new move. One fold:

- **Move 10 (#355), lane A, waits on moves 5 and 9, model `opus`:** batch 11 (connectivity step and parameter reads: #352, #349, #330, #351, unchanged) and the new **batch 15, whole-group persist key: #353**.
  - **The defect:** a whole-group `frs_habitat_classify()` from a streams table with no `linear_feature_id`, writing into a habitat target that has the column, writes every row with a NULL parent. `.frs_persist_delete_key()` (`R/utils.R:1371`) returns `watershed_group_code` for a whole-group job before it compares the two tables' `linear_feature_id`, so the insert (`R/frs_habitat_classify.R:513`) leaves the column out. Two consequences: a later custom-AOI run into that target is refused by the NULL-key guard, and the unique key move 5 adds does not constrain a row holding a NULL.
  - **Who else calls the chooser:** it has four callers: the habitat target, the `near_river` guard, the delete statement and `to_streams`' persist. The `to_streams` writer has the same hole, though `frs_habitat()`'s working table always carries the column. The `near_river` writer already refuses a one-sided `linear_feature_id` for every job, so a classify meets #353 only with no `near_river` walk, or with a `near_river` table that lacks the column too.
  - **Why move 10 and not move 5:** move 5's second PR moves the key and the insert to the segment's extent, editing the same lines, so move 10's plan re-measures #353 on `main` after that PR merges.
  - **Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`.
  - **Gate:** refuse, as the custom-AOI branch does, either in the chooser (every writer) or in classify alone. Or take the insert's column list from the target and refuse only when the source cannot supply a column the target has. That second option changes `research/id_segment_identity.md`'s sentence that one table carrying the column while the other does not is an error.
  - **link:** link calls `frs_habitat_classify()` with no `wsg_code` (`lnk_pipeline_classify.R:119` at link's `origin/main`), so it never reaches the whole-group branch and neither option changes a link run. link has no open issue or PR on this path.
  - **headless:** `—`, since the batch has a gate.

Every other move is unchanged. Move 13 still waits on fwapg's fix to the lut's fallback predicate, which is still open there. The #265 single still waits on fwapg's open decision on the default downstream walk.

### Ranked top three

1. **Move 5 (#322), its second PR** (in flight: claimed, first PR merged as PR #360). Moves 8, 10 and 12 wait on it, and #353 shows the keying family recurring once more. Under the recurrence rule that ranks the move carrying the key first.
2. **Move 9 (#354), the link guard.** It waits on nothing, runs in its own lane (C), and automates the link check every later merge here would otherwise repeat by hand.
3. **Move 11 (#356), vignettes on fresh's own outputs.** It waits on nothing and runs in its own lane (B) beside lane A.

### Lanes

`lanes` over the draft prints one `LANES-NEW` line, `CLASH 5 10`: its file list gains `research/id_segment_identity.md`. Moves 5 and 10 already clash and move 10 already waits on move 5, so the pair is not new and no row's `waits on` changes. No older Touches line is narrowed.

### Research issues

None: `research_check.sh` flagged no file.

### Umbrella #355: the edit

New title: `Backlog move 10: connectivity step, parameter reads and the whole-group persist key`.

The opening line's **If we never do** clause gains, at its end: `, and a whole-group classify from a table without linear_feature_id writes rows with no parent segment`.

A section after its batch 11 section; nothing else in the body changes:

```markdown
## Batch 15: Whole-group persist key

**Why here:** #353, found while move 5 was built and named there, so it joins a move other than move 5. A whole-group classify from a streams table with no `linear_feature_id` into a habitat target that has the column writes NULL parents, because `.frs_persist_delete_key()` returns `watershed_group_code` before it compares the two tables. The chooser also serves the `to_streams` writer, which has the same hole; the `near_river` writer already refuses. Move 5's second PR rewrites the same insert and key first, so the plan re-measures #353 on `main` after it merges. link calls classify with no `wsg_code`, so neither option changes a link run.

**Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`

**To decide at the gate:**

- Refuse a whole-group job whose two tables disagree on `linear_feature_id`, in the chooser (every writer) or in classify alone; or take the insert's columns from the target and refuse only a column the source cannot supply.

| issue | title |
|---|---|
| #353 | A whole-group classify from a table without linear_feature_id writes NULL parents into a target that has the column |
```

### Placed count

All 37 of the frozen set are placed:

- 19 in batches: #300; #85, #257; #329, #328; #352, #349, #330, #351; #345, #340, #346, #341, #342; #334, #336; #335, #304; #353.
- 5 singles: #105, #246, #265, #44, #41.
- 5 on tracks: speed carries #65, #167, #199 and #275; package boundaries carries #288.
- 7 move umbrellas: #322, #325, #354, #355, #356, #357, #358.
- This sweep's own issue: #361, on the `**Verified:**` line.

None was closed or transferred, and every open issue is placed by an open batch. #304 is also named in ticked batch 7, but open batch 14 is what places it.

Two notes that need no change: batch 2's Order row and move 5's row still count the closed #218, which PR #360 closed. They are left for move 5's merge to tick.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5, 6, and step 7's file checks)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty.
- [x] Step 5: the re-list against the frozen set, applying each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as that step says. Then apply `findings.md`'s `## Backlog edits` diff to `planning/backlog.md` (the new `**Verified:**` line, move 10's row, Order row 15, the `### 15.` section), and pass the coverage check with `SWEEP_ISSUE=361`.
- [x] Step 7's file checks, run here because no umbrella number is new: the tick check on a copy, `lanes` (expect only the `CLASH 5 10` line named above), and the model read. Fix the file before anything public changes.
- [x] Step 6: draft #355's new body (its current body with the edit above) to `$GD/umbrella_355.md` after the go stamp, and set `UMBRELLAS=1`. Then the scan over `planning/backlog.md` and that draft.

## Phase 2: The umbrella (`/backlog-sweep` step 7)

- [x] Edit #355's title and body to the scanned draft (`gh issue edit 355 --title … --body-file`), and check that `members_check.sh --list` on the new body lists `#353	15`.
- [x] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [x] Step 8's `prwaits` / `unwait` block (no row waits on a PR today, so it should print nothing).
- [x] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 0 moves, 1 batch, 0 closures").
- [ ] `/code-check` after the last edit to `planning/backlog.md`.
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #361` outside any code span (there are no agreed closures to add).

## Validation

- [x] Coverage check: all 37 frozen issues placed (#361 exempt)
- [x] Public scan clean over `planning/backlog.md` and `umbrella_355.md`
- [x] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The coverage check proves placement.
- `lanes` and the tick check prove the file still parses and that no new pair clashes.
- `members_check.sh --list` proves #355's body lists #353 under batch 15.
- The public scan proves the public text names nothing private.
