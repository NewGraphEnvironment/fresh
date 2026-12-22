# Task: Backlog sweep 2026-12-22 (#396)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 2 moves, 3 batches, 0 closures, 34/34 placed

## Open decisions

1. **Move 5 (#322) is marked as being worked on, and nobody seems to be working on it: free it?** It is the unfinished half of the work that stops saved habitat rows from keeping numbers left by an earlier run. It is the only move that could start today, and move 10 waits for it. The mark dates from 2026-12-03; the first half merged on 2026-12-04, and no session, branch or open pull request seen on 2026-12-22 has the second half. The last sweep reported the same.
   - (a) Recommended: free it. Move 5 can then be started like any other, and its plan still comes to you if it has a question. This removes one label on #322; no code or data changes, and the label can be put back.
   - (b) leave it. Moves 5 and 10 wait until someone frees it or picks the work up by hand. Until then no new move here can start unless one now under way merges.
   If not answered: the mark stays, as (b), and the final report says so again.

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism:

- **#390, #394 and #389 make one new move, 17.** Moves 8, 12 and 14 share files with them and are already in review or being built, move 5 and move 10 are the habitat core, and move 13 waits on fwapg. #390 was split from move 12, so it cannot join that one.
- **#387 is a move of its own, 18, with itself as the umbrella.** It waits on a release of link, so folding it into another move would hold that move up. It was split from move 14, so it cannot join that one. A second issue listing one member would add nothing.
- **#391, #392 and #393 go on the gradient track.** They carry its label and its umbrella already lists them.
- **Move 17 waits on move 12, and move 18 on move 14,** each for merged code or what it loads. Every other shared file is a clash, not a wait.
- **#390's body gets one correction.** It says `frs_default_cols()` has no entry for `observations`; it has one, and the table holds all ten columns it names.
- **The Plan review ran before this baseline:** no blocker, 13 findings, all confirmed and folded in (`review-plan.md`).

## The report

### Proposed closures

None. #257 is already closed (split into #391, #392 and #393 on 2026-12-22) and is recorded under Closed and transferred.

### The moves and their batches

- **Move 17, a new umbrella** (body in `umbrella_17.md`; lane A, waits on 12, model `opus`: a vignette rebuild over two databases, and a design choice on `docker/`).
  - **Batch 19, fish observations and the break finder's arguments: #390, #394.** No gate. Both edit `R/frs_break.R`'s help and its test file. On a local fwapg the old view holds 0 rows and `bcfishobs.observations` 375,962. `frs_network()` already accepts that table's column names, so no function gains an argument for #390; one example also changes its id column. No call in fresh or in link's `R/` or `data-raw/` gives `threshold` and `classes` together, so refusing both cannot change a link run.
  - **Batch 20, a second checkout's `docker compose`: #389.** Gate: say so in the README, or also derive the names from the checkout. The second needs a wrapper script or a generated settings file and renames existing containers, and six scripts in link's `data-raw/` name the present one, four of them in commands they run or defaults they set, one link test pins it, and scripts in other repos use it.
- **Move 18, umbrella #387** (lane A, waits on 14 and on a link release, model `sonnet`: removals with tests in place).
  - **Batch 21, retire the internals link used to call: #387.** No gate.

No existing batch, gate or model changes.

### Ranked top three

1. **Move 5 (#322), its second pull request.** It closes the keying family's last open member (#300), and move 10 waits on it. Held by the mark in the open decision above.
2. **Move 10 (#355), after move 5.** Two of its members are defects that stop a run or write rows with no parent segment (#349, #353).
3. **Move 17 (new), after move 12.** #389 is the one with something to lose: a bare `docker compose down` in a worktree removes the running database's container (its data stays).

Already under way, so not ranked: move 8 (PR #395) and move 14 (PR #388) are open with passing checks, and move 12 is being built. Still waiting on fwapg, both open there: move 13 and the #265 single.

### Lanes

`lanes` over the draft adds these pairs and no `UNKNOWN`:

| pair | shared | mark |
|---|---|---|
| 12, 17 | `docker/README.md`, `CLAUDE.md` | ordered, 17 waits on 12 |
| 14, 18 | the two internals' files, their tests, `CLAUDE.md` | ordered, 18 waits on 14 |
| 5, 17 and 8, 17 | `R/frs_break.R`, `CLAUDE.md` | unordered |
| 5, 18 and 10, 18 | habitat files and `R/utils.R`, `CLAUDE.md`; 10, 18 also `tests/testthat/test-utils.R` | unordered |
| 8, 18 · 10, 17 · 12, 18 · 14, 17 · 17, 18 | `CLAUDE.md` | unordered |

In no unordered pair does one move need the other's code, so neither waits: whichever merges second brings `main` in. The branches of moves 8, 12 and 14 also edit files their batches do not list: move 12 `docker/docker-compose.yml`, move 8 `R/utils.R`, `man/frs_break_find.Rd` and `tests/testthat/test-frs_break.R`, and move 14 three of batch 19's `man/` files. That changes no wait. No existing row's `waits on` changes and no Touches line is narrowed.

### Research issue

One, body in `research_issue.md`: **Re-verify research/fwa_downstream_walk.md**. `research_check.sh` flags its age (first verified 2026-10-21). No open or closed issue asks for this. The next sweep places it.

### Placed count

All 34 of the frozen set are placed:

- 18 in batches: #300; #85; #352, #349, #330, #362, #351, #384; #353; #334, #336; #335, #304; #365; #390, #394; #389; #387.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- 6 move umbrellas: #322, #325, #355, #357, #358, #370.
- This sweep's own issue: #396, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty.
- [ ] Step 5's re-list against the frozen set, applying each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as that step says. If move 8, 14 or 12 has merged, `main`'s file already has the tick: bring `main` in first, and record the issues it closed (#85 and #325; #365 and #370; #334, #336 and #357) under Closed and transferred as that step says. Then correct each sentence that calls the move open, and leave the `waits on` cells alone, since a ticked move frees them:
  - the Lanes paragraph under the Moves table ("Three moves wait on an open one", and what moves 17 and 18 wait on)
  - section 19's "If move 8 has merged" and "Waits on move 12"
  - section 21's "a new `tests/testthat/test-link_exports.R`" (drop "a new") and "(new until it merges)"
  - the gradient bullet's "it starts after move 8 merges"
  - `umbrella_17.md`'s "Waits on" paragraph
- [ ] Apply the edits: `git apply --unidiff-zero planning/active/backlog_edits.patch`. If `planning/backlog.md` has moved since e7efe4a9, make the same edits by hand. `#9901` stands in for move 17's umbrella until Phase 2.
- [ ] Coverage check with `SWEEP_ISSUE=396`.
- [ ] Step 6: copy `umbrella_17.md` and `research_issue.md` to `$GD/umbrella_17.md` and `$GD/umbrella_research.md` after the go stamp, set `UMBRELLAS=2`, and scan both with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [ ] File move 17's umbrella, titled "Backlog move 17: fish observations, the break finder's arguments and a second checkout's database", from the scanned body. Check that `members_check.sh --list` reads #390 and #394 in batch 19 and #389 in batch 20.
- [ ] Replace every `#9901` in `planning/backlog.md` with its number, and check none is left.
- [ ] File the research issue, titled "Re-verify research/fwa_downstream_walk.md", from the scanned body. It is placed nowhere in the file.
- [ ] Correct #390's body through `gh issue edit 390 --body-file`, changing nothing else: replace "which matches `obsrvtn_events` and has no entry for `observations`, and its test" with "whose `obsrvtn_events` entry is stale, and its test (the entry below it already matches `observations`, and the table has all ten columns it names)".
- [ ] The tick check on a copy (every open move), `lanes` (the pairs above, no `UNKNOWN`) and the model read.
- [ ] Only if the owner chose (a) in the open decision: confirm again that no branch on origin, open pull request or worktree carries move 5's second piece, then `gh api -X DELETE repos/NewGraphEnvironment/fresh/issues/322/labels/in-flight`.
- [ ] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [ ] Step 8's `prwaits` / `unwait` block (no row waits on a pull request today, so it should print nothing).
- [ ] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 2 moves, 3 batches, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`: `/gh-pr-push` does the push, after the review.
- [ ] `/code-check` after the last edit to `planning/backlog.md`.
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #396` outside any code span (there are no agreed closures to add).

## Validation

- [ ] Coverage check: all 34 frozen issues placed (#396 exempt)
- [ ] Public scan clean over `planning/backlog.md`, the umbrella body and the research issue body
- [ ] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes`, `free` and the tick check prove the file still parses and frees no move that waits; `members_check.sh --list` proves the umbrella's batches can be read; the public scan proves the text names nothing private.
