# Task: Backlog sweep 2026-12-28 (#422)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 1 moves, 1 batches, 0 closures, 15/15 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner:

- **#420 becomes a move of one issue, and is its own umbrella.** It shares no file and no check with move 21, the one other move that can start, so folding the two together would save nothing.
- **#420's first task, the reload, moves to NewGraphEnvironment/link#687, which already plans it.** The discharge table is one per database and link's runs read it, so no fresh move drops it. Until that reload, fresh's two checks stop on the older load unless it is asked for. #420 can therefore close before the table is reloaded.
- **Move 21 (#414) opens.** The issue it waited on closed on 2026-12-28.
- **One research issue is filed**, for `research/fwa_upstream_predicate.md`. No move holds it: the next pass places it.
- **No closure, and no change to move 13, its batch, or any track.**
- **The Plan review ran before this baseline:** no blocker, 10 findings, all folded in (`review-plan.md`).

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 21, #414** (lane A, now open, waits on nothing, model `sonnet` as before: one function folded into another, with tests in place).
  - **Batch 27, fold the near-river internal into its export.** No gate, headless `likely`. The knowledge package calls the export since v0.23.4, and nothing on its default branch or on link's takes the internal (searched 2026-12-28). The batch also corrects what `CLAUDE.md` says of a second internal that package used to take.
- **Move 22, #420** (new, lane B, waits on nothing, model `sonnet`: a small, well-specified change to two check scripts).
  - **Batch 28, the near-river checks name the discharge load they read.** No gate, headless `likely`. Both scripts say which build of the discharge table they read, stop on one from before the 2026-12-27 change unless asked, and can write to a folder of their own, so a rerun no longer replaces the October record.

### Ranked top three

1. **Move 21 (#414).** Free from today, and it ends an overlap two repos have worked around since move 14.
2. **#391, the gradient track's next member.** Its prerequisite, move 8, merged on 2026-12-23.
3. **Move 22 (#420).** Small, and needed before either check is run again.

No failure has recurred since its issue was filed.

### The waits

- **Move 21**: met. NewGraphEnvironment/knowledge#531 closed as completed on 2026-12-28, so the row opens.
- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2026-12-28: that issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects`. It stays waiting.
- The #265 single waits on fwapg's choice of downstream walk, still open. The #41 single waits on a repo that does not exist yet.

### What claimed branches already build

Nothing: no move is claimed, and no pull request is open.

### Lanes

`lanes` over the draft prints `FREE` for all three pairs of 13, 21 and 22: no clash and no `UNKNOWN`. No file is one that two open moves name. The Lanes paragraph gains the `data-raw/` checks under lane B. No track issue or single names a file move 21 or 22 edits.

### Research issue

The research check flags two files, both for age alone:

- **`research/fwa_upstream_predicate.md`** (verified 2026-10-28, 61 days ago): an issue is filed. One of its sentences was tested and is wrong, so this is more than a new date. Title and body:

  > **Re-verify research/fwa_upstream_predicate.md**
  >
  > **If we do it:** the file says what `FWA_Upstream()` does as installed today. **If we never do:** the next test fixture built from it can rest on a rule the function does not follow.
  >
  > The research-file check flags the file for age alone: 488 words, verified 2026-10-28. It also says the longer form was "not read, only probed".
  >
  > Read on 2026-12-28 against a local fwapg:
  >
  > - **One sentence is wrong.** "Across blue lines the 8-arg form falls back to the ltree rule above, equality included." Two segments on different blue lines with the same codes (`100` / `100` on both) return FALSE. The function leaves that case out on purpose, in a clause commented "exclude distributaries with equivalent codes and different blkeys".
  > - The rows of both tables in the file still hold, and so does the sentence on a tributary below its own mouth.
  > - The call with eight arguments reaches a 10-argument function, which only calls an 11-argument one. The rule is in the 11-argument body.
  >
  > - [ ] Read the 11-argument body, and say what it does where `localcode` and `wscode` differ, which the file does not cover for this form.
  > - [ ] Correct the sentence above, and check whether any test fixture relied on it.
  > - [ ] Check the third section against `.frs_cluster_up_pred()` in `R/frs_cluster.R`, which now holds the statement it quotes. Say whether a one-label code below the confluence distance can occur in real data.
  > - [ ] A new `**Verified:**` date, and the row in `research/README.md`.

- **`research/fwa_downstream_walk.md`**: none. #399 re-verified it on 2026-12-24, and the flag comes from its oldest section date, 2026-10-21, kept for timings that need an idle server.

### Issue bodies the build edits

No umbrella is filed. Three bodies change, each through `gh_issue_set_body`:

- **#414**: step 7's block writes its wait line from the file. By hand, `## Why it waits` and its paragraph become:

  > ## What it waited on
  >
  > `knw_compare_rules()` in NewGraphEnvironment/knowledge took `.frs_near_river_specs()` by name. It calls `fresh::frs_near_river_specs()` since v0.23.4 (NewGraphEnvironment/knowledge#531, closed 2026-12-28). Searched on 2026-12-28, nothing on the default branch of that package or of link takes the internal.
  >
  > Batch 27 of `planning/backlog.md` is the plan's source. It also corrects what `CLAUDE.md` says of `.frs_run_connectivity()`, which stays.

- **#420**: step 7's block finds nothing to write. By hand, this goes at its end:

  > ## Added by the backlog sweep of 2026-12-28
  >
  > This is move 22 of `planning/backlog.md`; batch 28 there is the plan's source.
  >
  > - `discharge.wet_load` can be absent, or hold no row for the monthly table: a local fwapg loaded from the build of 2026-10-24 has no such table. The build is then named from the monthly table's own comment.
  > - fresh does not drop or reload the table. It is one per database and link's runs read it, so the reload is NewGraphEnvironment/link#687's and the first task here moves there. Until it is done, both checks stop on a table with no `area_source` column, unless the older load is asked for.
  > - Both scripts write over their October logs, and `data-raw/fwa_downstream_counts_399.R` reads one of them. Each takes its output folder from an environment variable, so a rerun can write beside the record.

- **NewGraphEnvironment/link#687** gains one line at its end:

  > NewGraphEnvironment/fresh#420 leaves the reload to this issue: fresh's `data-raw/near_river_check.R` and `data-raw/near_river_measure_check.R` will stop on a table with no `area_source` column until it is done, unless the older load is asked for.

### Placed count

All 15 of the frozen set are placed:

- 1 in a new batch: #420.
- 1 in move 21's batch: #414.
- 2 in move 13's batch: #335, #304; and its umbrella, #358.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #422, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the issue bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` numbers to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty. The record stays in `findings.md`.
- [ ] Step 5's re-read with `SWEEP_ISSUE=422`, which makes the draft with `backlog_edits.py`. Apply each line it prints as that step says.
- [ ] Copy the draft over `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=422`.
- [ ] Write the four texts above (without the `> ` marks) to `$GD/umbrella_414.md`, `$GD/umbrella_420.md`, `$GD/umbrella_link687.md` and `$GD/umbrella_research.md`, after the go stamp, so step 6's scan reads them. Set `UMBRELLAS=4` and scan them with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [ ] No umbrella to file and no stand-in number to replace. Run the tick check on a copy (every open move), `lanes` (no clash, no `UNKNOWN`) and the model read.
- [ ] Step 7's body block with `MOVES="21 22"`. It stops first on #414's old wait line, which the file's own replaces, so put its key in `READ` and run it again. It says #420 agrees with the file. Then the three hand edits above.
- [ ] File the research issue, after a search for one already open. Do not place it in the file.
- [ ] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [ ] Step 8's `prwaits` / `unwait` block (no row waits on a pull request of this repo, so it should print nothing).
- [ ] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 1 move, 1 batch, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`.
- [ ] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads. After any fix to batch 27, batch 28 or their rows, run step 6's scan and step 7's body block again, and correct the hand-written texts where they repeat the changed fact.
- [ ] Step 8's re-read with `MODE=push` before each push.
- [ ] `/planning-archive`, then the push re-read over the archived `findings.md` (`FROZEN=`), then `/gh-pr-push`, the PR body carrying `Closes #422` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [ ] Coverage check: all 15 frozen issues placed (#422 exempt)
- [ ] Public scan clean over `planning/backlog.md` and the four texts
- [ ] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the public scan proves the text names nothing private.
