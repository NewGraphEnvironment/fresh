# Task: Backlog sweep 2026-12-30 (#427)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 1 moves, 1 batches, 0 closures, 15/15 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner:

- **#423 becomes a move of one issue, and is its own umbrella.** The two other open moves both wait on something outside this repo and take no fold that could start now; neither shares a file with #423.
- **The defect found while reading #423 is filed as its own issue, and not fixed in that move.** #423 is a document. The fix edits `R/frs_cluster.R`, which link's runs reach, so it needs link's suite before and after. No move holds it: the next pass places it.
- **Move 22's wait is written in the form the tools read** (`NewGraphEnvironment/link#687`, then one parenthetical), so the next sweep sees by itself when that issue closes. Batch 28 now says what merged with PR #426 and what is left.
- **The new issue asks a question before its fix:** the step it would change is part of the clustering rule fresh follows for parity with bcfishpass, so whether to leave that rule is decided when the issue is planned. This pass only files it.
- **No closure, and no change to move 13, its batch, or any track.**
- **The Plan review ran before this baseline:** no blocker, 11 findings, all folded in (`review-plan.md`).

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 23, #423** (new, lane A since it edits a line of `CLAUDE.md`, waits on nothing, model `sonnet`: a well-specified correction of one document, with a script that prints its numbers).
  - **Batch 29, the record of the upstream function re-verified.** No gate, headless `likely`. Two sentences of `research/fwa_upstream_predicate.md` are wrong: the one #423 names, and one that says a one-label watershed code near a mouth is met only in made-up data. It is met on 3,754 real segments in 35 watershed groups. A note in `CLAUDE.md` and a comment in `R/utils.R` say a third thing that does not hold for every form of the function, and are corrected with it.
- **Move 22, #420** (still waiting; its row and batch 28 reworded as above, nothing added to its scope).

### Ranked top three

1. **#391, the gradient track's next member.** Its prerequisite, move 8, merged on 2026-12-23.
2. **Move 23 (#423).** Free now, and small.
3. **Move 22 (#420)**, once link's reload is done: one run of two scripts, then the issue closes.

No failure has recurred since its issue was filed.

### The waits

- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2026-12-29: that issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects` (line 45). It stays waiting.
- **Move 22** waits on NewGraphEnvironment/link#687, noted since 2026-12-29. Read the same day: open.
- The #265 single waits on fwapg's choice of downstream walk, still open. The #41 single waits on a repo that does not exist yet.

### What claimed branches already build

Nothing: no move is claimed, and no pull request is open.

### Lanes

`lanes` over the draft prints `FREE` for all three pairs of 13, 22 and 23: no clash and no `UNKNOWN`. No file is one that two open moves name. No track issue or single names a file move 23 edits.

### Research files

The research check flags two files, both for age alone:

- **`research/fwa_upstream_predicate.md`** (verified 2026-10-28): #423, placed in move 23.
- **`research/fwa_downstream_walk.md`**: no issue. #399 re-verified it on 2026-12-24, and the flag comes from its oldest date, 2026-10-21, kept on figures that were not taken again.

### Issue the build files

One, after a search for one already open. The pass does not place it. Title and body:

> **frs_cluster() can count spawning on another river as upstream, at a mouth on a one-label watershed code**
>
> **If we do it:** a rearing cluster is kept only for spawning it connects to. **If we never do:** a cluster at the mouth of a line on a top-level river can be kept by spawning on another river in the same table. No stored flag was seen to rest on it.
>
> ## Problem
>
> When a cluster starts within `confluence_m` (10 m) of its line's mouth, the upstream check also tries the parent stream, `subpath(cm.wscode_ltree, 0, -1)` (`.frs_cluster_up_pred()` in `R/frs_cluster.R`). A code of one label, such as `100`, has no parent: `subpath()` returns the empty code, and every code lies under it. `FWA_Upstream()` then returns TRUE for any segment that has a local code, on any river whose code sorts above.
>
> Run on 2026-12-29 on made-up session temp tables, with `direction` as `"upstream"` and as `"both"`:
>
> | rearing cluster | only spawning | rearing |
> |---|---|---|
> | on `100`, from 0 m | on `900.100000` | kept (wrong) |
> | on `100`, from 1,000 m | on `900.100000` | removed |
> | on `100.300000`, from 0 m | on `900.100000` | removed |
>
> ## How far it reaches
>
> - 3,754 stream segments have a one-label code and start within 10 m of a mouth. 3,456 are connectors (edge type 1450).
> - In a table of one watershed group, 7 groups hold such a segment and a second river whose code sorts above: BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE. The check has no group filter, so a table of several groups widens this. The `999` placeholder codes sort above too.
> - In one stored build of link's default run, only LFRA had spawning on such a river, for bull trout, chinook, coho and steelhead. The ordinary check, `FWA_Upstream()` from the segment itself, already finds spawning above all 19 rearing segments at a mouth there, so none rests on this step.
>
> ## Proposed
>
> - [ ] Decide first: this step is part of the clustering rule fresh follows for parity with bcfishpass. Its queries for bull trout, chinook, coho, steelhead and westslope cutthroat hold it, each reading spawning in one watershed group only; its sockeye query does not hold it. fresh's check has no group filter, and `parameters_fresh.csv` clusters sockeye too. Guard it in fresh, or keep the rule as it is and say so in the help and in `research/fwa_upstream_predicate.md`, which will name this issue as the place it is decided.
> - [ ] If guarded: try the parent stream only where the cluster's code has more than one label (`nlevel(cm.wscode_ltree) > 1`). One edit in `.frs_cluster_up_pred()` reaches both directions; the downstream check is another statement.
> - [ ] A test for the first row of the table, in both directions.
> - [ ] The statement is one frozen in `test-sql_baseline_323.R`; say why it changes.
> - [ ] If guarded: correct each text that describes the unguarded step, or that says fresh runs this check as bcfishpass does. No test fails to name them, so search when the guard is written: `git grep -nE 'subpath|confluence|load_habitat_linear|[Tt]hree differences'`. On 2026-12-30 these were among them: the help of `frs_cluster()` and of `frs_habitat_connect()`; `research/fwa_upstream_predicate.md` and `research/bcfishpass_known_habitat.md`; the header of `data-raw/parameters_fresh.R`; comments in `test-frs_connectivity_wsg.R` and `test-frs_cluster.R`.
> - [ ] link's suite before and after, and one LFRA run compared: `frs_habitat_connect()`, which link calls, runs this check.
>
> Not covered: on a side line whose code has several labels, the step tries the river's parent and not the line the side line joins.
>
> Found by the backlog sweep #427 while reading #423, which corrects the research file.

### Issue bodies the build edits

- **#423**: step 7's block finds nothing to write, since a one-issue move is its own umbrella. By hand, this goes at its end, with the new issue's number in place of `<new>`:

  > ## Added by the backlog sweep of 2026-12-30
  >
  > This is move 23 of `planning/backlog.md`; batch 29 there is the plan's source.
  >
  > - The third task's question is answered: a one-label code within 10 m of a mouth does occur in real data, on 3,754 segments in 35 watershed groups (2026-12-29). The file's sentence that it is met "in a synthetic fixture rather than in production" is wrong too.
  > - In 7 of those groups the confluence step of `frs_cluster()` can reach another river. #<new> is where fresh decides whether to guard it; this issue corrects the file only.
  > - None of the 144 `.bkt_seg()` calls in the tests puts two blue lines on one code. Fixtures built another way are still to be read.

- **#420**: step 7's block adds the start line's wait, `**Waits on:** NewGraphEnvironment/link#687` with its parenthetical, from the file. No hand edit: the body already says what is left.

### Placed count

All 15 of the frozen set are placed:

- 1 in a new batch: #423.
- 1 in move 22's batch: #420.
- 2 in move 13's batch: #335, #304; and its umbrella, #358.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #427, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the issue bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` numbers to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty. The record stays in `findings.md`.
- [x] Step 5's re-read with `SWEEP_ISSUE=427`, which makes the draft with `backlog_edits.py`. Apply each line it prints as that step says.
- [x] Copy the draft over `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=427`.
- [x] Write the two texts above (without the `> ` marks) to `$GD/umbrella_423.md` and `$GD/umbrella_cluster.md`, after the go stamp, so step 6's scan reads them. Set `UMBRELLAS=2` and scan them with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [x] No umbrella to file and no stand-in number to replace. Run the tick check on a copy (every open move), `lanes` (no clash, no `UNKNOWN`) and the model read.
- [x] File the cluster issue, after a search for one already open. Do not place it in the file.
- [x] Step 7's body block with `MOVES="22 23"`. It adds the wait line to #420 and should lose no text there (`umbrellacheck` over the draft names only `waits`), and says #423 agrees. Then the hand edit to #423, with the new issue's number, through `gh_issue_set_body`.
- [x] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [x] Step 8's `prwaits` / `unwait` block (no row waits on a pull request of this repo, so it should print nothing).
- [x] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 1 move, 1 batch, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`.
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads. After any fix to batch 28, batch 29 or their rows, run step 6's scan and step 7's body block again, and correct the two hand-written texts where they repeat the changed fact.
- [x] Step 8's re-read with `MODE=push` before each push.
- [x] `/planning-archive`, then the push re-read over the archived `findings.md` (`FROZEN=`), then `/gh-pr-push`, the PR body carrying `Closes #427` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [x] Coverage check: all 15 frozen issues placed (#427 exempt)
- [x] Public scan clean over `planning/backlog.md` and the two texts
- [x] Every open move ticks cleanly on a copy
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the public scan proves the text names nothing private.
