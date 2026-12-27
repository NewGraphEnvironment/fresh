# Task: Backlog sweep 2026-12-27 (#417)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 2 moves, 2 batches, 0 closures, 15/15 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner:

- **#415 and #414 each become a move of one issue, and each issue is its own umbrella.** #415 can start today. #414 waits on another repo, and in one move it would hold #415 back. No umbrella issue is filed.
- **#414 joins no move it was split from.** It came out of move 18, which is merged.
- **#415 takes in a second error in the same README**, found while checking the first: three of the schemas it tells a reader to look for are created by nothing the loader runs. The build adds it to #415's body.
- **No closure, and no change to move 13, its batch, or any track.**
- **The Plan review ran before this baseline:** no blocker, 8 findings, all folded in (`review-plan.md`).

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 20, #415** (lane B, waits on nothing, model `sonnet`: a well-specified documentation edit).
  - **Batch 26, the docker README against the database the loader builds.** No gate, headless `likely`. The "Connect from R" example stops with `unused argument (falls = "working.falls")`; the corrected call passes the falls as a break source. The list of schemas a loaded database shows is corrected too. The example is run on a local database, in a scratch schema, before it is committed, and the check fails if the falls do not block.
- **Move 21, #414** (lane A, `**waiting** on NewGraphEnvironment/knowledge#531`, model `sonnet`: one function folded into another, with tests in place).
  - **Batch 27, fold the near-river internal into its export.** No gate, headless `likely`. The knowledge package's `main` still takes the internal by name, so removing it now would stop `knw_compare_rules()`.

### Ranked top three

1. **Move 20 (#415).** The only move free to start, and a small one: a new user of the docker database meets both errors.
2. **#391, the gradient track's next member.** Its prerequisite, move 8, merged on 2026-12-23.
3. **Move 13 (#358), once fwapg's fix lands.** Until then every arm64 build misses lookup rows.

No failure has recurred since its issue was filed.

### The waits

- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2026-12-27: that issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects`. It stays waiting.
- **Move 21** waits on NewGraphEnvironment/knowledge#531, filed 2026-12-25: open, with no pull request.
- The #265 single waits on fwapg's choice of downstream walk, still open. The #41 single waits on a repo that does not exist yet.

### What claimed branches already build

Nothing: no move is claimed, and no pull request is open.

### Lanes

`lanes` over the draft prints `FREE` for all three pairs of 13, 20 and 21: no clash and no `UNKNOWN`. The Lanes paragraph's sentences on moves that have merged are removed. No track issue or single names a file either new move edits.

### Research issue

None. The check flags `research/fwa_downstream_walk.md` for age, because its oldest section date is 2026-10-21. #399 re-verified the file on 2026-12-24, and each section says which figures kept an older date and why.

### Issue bodies the build edits

No umbrella is filed. Three bodies change:

- **#414** gains the line that says what it waits on, written from the file by step 7's block.
- **NewGraphEnvironment/knowledge#531** names only #387, which is closed. It gains one line at its end: "NewGraphEnvironment/fresh#414 waits on this issue: it folds the internal into the export, and starts once this is closed."
- **#415** gains this, under its last paragraph:

  > ## Added by the backlog sweep of 2026-12-27
  >
  > This is move 20 of `planning/backlog.md`; batch 26 there is the plan's source.
  >
  > - The same file lists the schemas a loaded database should show. `bcfishpass_ref`, `cabd` and `fresh` are created by nothing the loader runs, so a correct build looks incomplete. Name only schemas the loader's sources create, in "Restart after stop" and in "Connect from QGIS".
  > - `docker/load.sh`'s closing message was read: it prints a connection and no `frs_habitat()` call, so it needs no change.
  > - `bcfishobs` and `whse_fish` are there only once the fish observations are loaded, so mark them so.
  > - Run the example in a scratch schema, always, on a local database: create the schema, fill a `falls` table in it from `inst/extdata/falls.csv`, name it in `options(fresh.schema_working = )`, and drop it at the end. A run in `working` replaces any `working.streams_adms` already there, and a database can lack `working.falls`.

### Placed count

All 15 of the frozen set are placed:

- 2 in new batches: #415, #414.
- 2 in move 13's batch: #335, #304; and its umbrella, #358.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #417, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the issue bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` numbers to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty. The record stays in `findings.md`.
- [ ] Step 5's re-read with `SWEEP_ISSUE=417`, which makes the draft with `backlog_edits.py`. Apply each line it prints as that step says.
- [ ] Copy the draft over `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=417`.
- [ ] Write the text #415 gains (below "Issue bodies the build edits", without the `> ` marks) to `$GD/umbrella_415.md`, after the go stamp, so step 6's scan reads it. Set `UMBRELLAS=1` and scan it with `planning/backlog.md`. Nothing is filed from that file: Phase 2 appends it to #415.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [ ] No umbrella to file and no stand-in number to replace. Run the tick check on a copy (every open move), `lanes` (no clash, no `UNKNOWN`) and the model read.
- [ ] Step 7's body block with `MOVES="20 21"`, which writes #414's wait line. Then append the scanned text to #415's body, and the one line to NewGraphEnvironment/knowledge#531's, through `gh_issue_set_body`.
- [ ] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [ ] Step 8's `prwaits` / `unwait` block (no row waits on a pull request of this repo, so it should print nothing).
- [ ] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 2 moves, 2 batches, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`.
- [ ] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads.
- [ ] Step 8's re-read with `MODE=push` before each push.
- [ ] `/planning-archive`, then the push re-read over the archived `findings.md` (`FROZEN=`), then `/gh-pr-push`, the PR body carrying `Closes #417` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [ ] Coverage check: all 15 frozen issues placed (#417 exempt)
- [ ] Public scan clean over `planning/backlog.md` and the text added to #415
- [ ] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the public scan proves the text names nothing private.
