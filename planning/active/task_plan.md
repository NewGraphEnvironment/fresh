# Task: Backlog sweep 2026-12-20 (#385)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 0 moves, 0 batches, 0 closures, 29/29 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism:

- **#384 joins move 10 (#355), batch 11.** It edits `.frs_connected_waterbody()` in `R/frs_habitat.R`, the arm #352 in that batch may change, and the batch already lists the files. No open move fits better, so there is no new move.
- **#382 is a single, not a batch member.** PR #383 is open with passing checks, carries its fix and closes it. Should the PR merge before the build, step 5's re-list says `GO-CLOSED` and the line goes to `## Closed and transferred` instead.
- **Three rows stop waiting on moves they only share files with** (8, 12 and 14). `/backlog-sweep` step 3 carries the owner's rule of 2026-12-14 and 2026-12-15: a shared file is a clash, not a wait. This file's rows were written before it. Each move's body was read for a real dependency; none was found.
- **Move 10 still waits on move 5**, for a real one: batch 15 re-measures the key and insert move 5's second pull request rewrites, and #384 times the habitat joins it changes.
- **The Plan review ran before this baseline**: no blocker, and its corrections are folded in (`review-plan.md`).
- **Three umbrella bodies are edited** (#355, #357, #370) so they agree with the file. No umbrella is filed.

## The report

### Proposed closures

None. Nothing in the frozen set is done, superseded or of no consequence by a measurement taken this pass.

### The moves and their batches

No new move and no new batch. One fold, one single:

- **#384 into move 10 (#355), batch 11** (lane A, waits on moves 5 and 9, model `opus`, unchanged). The upstream spawning test inlines `rearing_segs` into a correlated `EXISTS`.
  - **The premise holds:** in all seven captured plans it runs once per spawning segment: 713 to 1,408 runs, 0.8 to 1.2 ms each, 0.7 to 1.7 s in all.
  - **The fix it offers is untimed:** each run finds the stream segments below it through the streams table's indexes, which `AS MATERIALIZED` gives up, but both texts stop at the first match, so either could be faster. The build times both, and the present text stays unless the new one wins on the largest input and loses on none beyond noise. So #384 may close with no code change (the review's condition, made checkable).
  - **It is wider than its title:** both settings of `lake_adjacent` share the text, so a change also reaches sockeye under link's `default` bundle.
  - **The evidence script needs adapting:** link's `equivalence.R` swaps the `valid_clusters` keyword only, on SQL captured before PR #383, so the batch plans its own script and log folder here.
- **#382, single:** in flight in PR #383, which closes it. link waits on the fresh release that carries it.

Move 13 still waits on fwapg's fix to the lut's fallback predicate, and the #265 single on fwapg's decision on the default downstream walk; both are still open there.

### Ranked top three

1. **Move 5 (#322), its second pull request.** Move 10 waits on it, and it closes the keying family's last open member (#300). **Its claim looks stranded:** the `in-flight` label dates from 2026-12-03 and names the branch PR #360 merged on 2026-12-04; origin no longer has that branch, no open pull request carries the second piece, and no worktree on this Mac holds it. While the label stays, no session starts the move. This pass does not release another session's claim; the command is `gh api -X DELETE repos/NewGraphEnvironment/fresh/issues/322/labels/in-flight`.
2. **Move 12 (#357), local database build checks.** Free once this merges. `docker/load.sh --bcfishobs` fails at stage 4 today.
3. **Move 8 (#325), gradient breaks.** Free once this merges; its gate holds an owner's choice on parity.

### Lanes

`lanes` over the draft names the same pairs as the current file, with no `UNKNOWN`. Two pairs print a longer file list (moves 5 and 10, moves 5 and 14), because the review found move 5's Touches line short. What changes is `waits on`:

| move | waited on | waits on now | why |
|---|---|---|---|
| 8 (#325) | 1, 3, 5, 10 | 1, 3 (both merged) | shared `R/frs_break.R` and `CLAUDE.md` with move 5, `CLAUDE.md` with move 10; move 5's second piece changes neither assignment site |
| 12 (#357) | 5, 8, 10 | none | shared `CLAUDE.md` only |
| 14 (#370) | 5, 8, 10, 12 | none | shared files; its exports sit beside internals whose names and formals a test pins |

So `backlog_moves.sh free` goes from move 5 alone to moves 5, 8, 12 and 14. They can run at once, and whichever merges second brings `main` in. No Touches line is narrowed. Three grow:

- Batch 11: a new script and a new log folder, for #384.
- Batch 2 (move 5): `R/frs_habitat.R`, `R/frs_cluster.R` and `R/frs_order_child.R`, which call the key match its second pull request changes (from the review). #322's body is left as it is while its claim stands; that plan derives the list again.
- Batch 16 (move 14): a new test file for the exports' formals, which its own text asks for (from the review).

### Research issues

None: `research_check.sh` flagged no file.

### Umbrella edits

No umbrella is filed. Three bodies change, each whole in this folder; titles stay:

- **#355** (`umbrella_355.md`): #384's row in batch 11's table, a sentence under "Why here", a "Not a gate" line on timing it, two new Touches paths, and the waits sentence.
- **#357** (`umbrella_357.md`): the waits sentence.
- **#370** (`umbrella_370.md`): the waits sentence, and the new test file on its Touches line.

### Placed count

All 29 of the frozen set are placed:

- 15 in batches: #300; #85, #257; #352, #349, #330, #362, #351, #384; #353; #334, #336; #335, #304; #365.
- 3 singles: #265, #41, #382.
- 4 on tracks: speed carries #65, #167 and #275; package boundaries carries #288.
- 6 move umbrellas: #322, #325, #355, #357, #358, #370.
- This sweep's own issue: #385, on the `**Verified:**` line.

None closed or transferred, and none was left open by a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5, 6, and step 7's file checks)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty.
- [ ] Step 5: the re-list against the frozen set, applying each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as that step says. If PR #383 has merged, #382 goes to `## Closed and transferred` and not `## Singles`.
- [ ] Apply the edits: `git apply --unidiff-zero planning/active/backlog_edits.patch`. If `planning/backlog.md` has moved since 56b8f9b7, make the same edits by hand.
- [ ] Re-read move 5's state (its claim, branches and pull requests) and drop nothing from the file for it. Pass the coverage check with `SWEEP_ISSUE=385`.
- [ ] Step 7's file checks: the tick check on a copy, `lanes` (the same pairs as before; longer lists for 5-10 and 5-14 only; no `UNKNOWN`), and the model read.
- [ ] Step 6: re-read #355, #357 and #370 and confirm none changed since this plan, copy `umbrella_355.md`, `umbrella_357.md` and `umbrella_370.md` to `$GD` after the go stamp, set `UMBRELLAS=3`, and scan them with `planning/backlog.md`.

## Phase 2: The umbrellas (`/backlog-sweep` step 7)

- [ ] Edit the three bodies to the scanned drafts (`gh issue edit <N> --body-file`), and check that `members_check.sh --list` on #355's new body lists `#384	11`.
- [ ] No umbrella to file and no closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [ ] Step 8's `prwaits` / `unwait` block (no row waits on a pull request today, so it should print nothing).
- [ ] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 0 moves, 0 batches, 0 closures"). Run step 8's `git add` and `git commit` lines only: `/gh-pr-push` does the push, after the review.
- [ ] `/code-check` after the last edit to `planning/backlog.md`.
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #385` outside any code span (there are no agreed closures to add). The final report names move 5's claim if it is still held.

## Validation

- [ ] Coverage check: all 29 frozen issues placed (#385 exempt)
- [ ] Public scan clean over `planning/backlog.md` and the three umbrella drafts
- [ ] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The coverage check proves placement.
- `lanes`, `free` and the tick check prove the file still parses, names no new pair, and frees moves 8, 12 and 14.
- `members_check.sh --list` proves #355's body lists #384 under batch 11.
- The public scan proves the public text names nothing private.
