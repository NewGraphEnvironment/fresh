# Task: Backlog sweep 2026-12-25 (#411)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 1 moves, 3 batches, 0 closures, 16/16 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner:

- **#407 and #409 join move 18, which no longer waits.** #407 edits files batch 21 already edits, and one run of link's suite and one package check cover both. #409 is one line of a compose file and its README, too small for a move of its own.
- **Move 18 gets a new umbrella.** It was #387 itself while that was its only issue; #387 becomes a member of batch 21, with its body unchanged.
- **#407's two questions stay for move 18's own plan gate:** whether `frs_habitat_partition()` goes too, and whether to warn for a release first. The sweep does not need them answered.
- **No closure, and no other change to an existing move's batches, gate, model or `waits on`.**
- **The Plan review ran before this baseline:** no blocker, 11 findings, all folded in (`review-plan.md`).

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 18, a new umbrella** (body in `umbrella_18.md`; lane A, waits on none open, model `sonnet` as before: well-specified removals and one config line, with tests in place).
  - **Batch 21, retire the internals link used to call: #387.** No gate, headless `likely`. Its wait is met: link's list of fresh internals is empty from v0.115.1.
  - **Batch 24, remove the older one-species habitat path: #407.** Gate: the two questions above. Only its two tests and two help examples call the function, and no other repo does. A recommended answer sits beside each question (remove both, in one release), so the gate is one short reply.
  - **Batch 25, the docker database on loopback: #409.** No gate, headless `likely`. The proposed port entry was rendered with `docker compose config` in all four settings. An address already in `FRESH_DB_PORT` makes compose refuse the new file, so the README and NEWS give the order: update the checkout, then set a bare port, then `up`. The reverse order opens the database.

### Ranked top three

1. **Move 18.** The only move free to start. #409 leads it: a default login on every network interface. One plan carries all three batches, so batches 21 and 25 wait on #407's two answers.
2. **#391, the gradient track's next member.** Its prerequisite, move 8, merged on 2026-12-23.
3. **Move 13 (#358), once fwapg's fix lands.** Until then every arm64 build misses lookup rows.

No failure has recurred since its issue was filed.

### The waits

- **Move 18** is opened: link v0.115.1 (2026-12-24) calls the exports and lists no fresh internal, and so does v0.116.0, the latest.
- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2026-12-25: the issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects`. It stays waiting.
- The #265 single waits on fwapg's choice of downstream walk, still open.

### What claimed branches already build

Nothing: no move is claimed, and no pull request is open.

### Lanes

`lanes` over the draft prints `FREE 13 18`: no clash and no `UNKNOWN`. The Lanes paragraph's sentences on merged moves are corrected or removed.

### Research issue

None. The check flags `research/fwa_downstream_walk.md` for age, because its oldest section date is 2026-10-21. #399 re-verified the file on 2026-12-24 and each section says which figures kept an older date and why, so there is nothing to file.

### Placed count

All 16 of the frozen set are placed:

- 5 in batches: #387; #407; #409; #335, #304.
- 1 move umbrella: #358.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #411, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the umbrella body will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty.
- [x] Step 5's re-list against the frozen set, applying each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as that step says.
- [x] Bring `main` in first if it has moved. Then, only where `git diff --quiet 587bdb13 HEAD -- planning/backlog.md` exits 0, apply the edits: `git apply --unidiff-zero planning/active/backlog_edits.patch`. Otherwise make the same edits by hand: a patch with no context lands by line number. `#9901` stands in for move 18's umbrella until Phase 2.
- [x] Coverage check with `SWEEP_ISSUE=411`.
- [x] Step 6: copy `umbrella_18.md` to `$GD/umbrella_18.md` after the go stamp, set `UMBRELLAS=1`, and scan it with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [x] File move 18's umbrella, titled "Backlog move 18: retire the link internals and the older habitat path, and bind the docker database to loopback", from the scanned body. Check that the member check reads #387 in batch 21, #407 in batch 24 and #409 in batch 25.
- [x] Replace every `#9901` in `planning/backlog.md` with its number, and check none is left.
- [x] The tick check on a copy (every open move), `lanes` (no clash, no `UNKNOWN`) and the model read.
- [x] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [x] Step 8's `prwaits` / `unwait` block (no row waits on a pull request today, so it should print nothing).
- [x] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 1 move, 3 batches, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`: `/gh-pr-push` does the push, after the review.
- [x] `/code-check` after the last edit to `planning/backlog.md`.
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #411` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [x] Coverage check: all 16 frozen issues placed (#411 exempt)
- [x] Public scan clean over `planning/backlog.md` and the umbrella body
- [x] Every open move ticks cleanly on a copy
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the member check proves the umbrella's batches can be read; the public scan proves the text names nothing private.
