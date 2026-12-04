# Progress — Backlog sweep 2026-12-04 (#361)

## Session 2026-12-04

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `361-backlog-sweep-2026-12-04` off origin/main
- Scaffolded PWF baseline from issue #361 with the drafted phases
- Next: parked 2026-12-04; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#361 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `361-backlog-sweep-2026-12-04`,
parked 2026-12-04 by `/planning-init fresh#361 park review`, branched from origin/main at e3186ad.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[361-backlog-sweep-2026-12-04]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-361 361-backlog-sweep-2026-12-04 and cd there
git checkout 361-backlog-sweep-2026-12-04   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- planning/active/task_plan.md planning/active/findings.md planning/active/progress.md planning/backlog.md R/utils.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- R/frs_near_river.R R/frs_habitat_classify.R man/frs_habitat_classify.Rd tests/testthat/test-utils.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- tests/testthat/test-habitat_key_322.R NEWS.md research/id_segment_identity.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/361 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-04 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-04

- Resumed: nothing moved on `origin/main` since the park (e3186ad), so the plan stood; #361 holds no gate answers and the plan no open decisions.
- Step 0: `NewGraphEnvironment/fresh` is public. Frozen set (37) written from `findings.md`.
- Step 5 re-list: no `GO-CLOSED`, no `GO-MERGED`; two `GO-NEW`, left for the next pass: #362 (`frs_habitat_species()` lake_rearing with no area floor) and #365 (export the internals link calls).
- Applied `findings.md`'s backlog diff cleanly. Coverage: all 37 placed (#361 exempt). Tick check: every open move ticks on a copy. `lanes`: the one `LANES-NEW` is `CLASH 5 10` gaining `research/id_segment_identity.md`, as reported. Model read: every open move names a rubric word.
- Step 6: drafted #355's body (`umbrella_355.md`, `UMBRELLAS=1`); the scan over it and `planning/backlog.md` is clean. One wording change from the report: the opening's list now reads "..., the overlay's docs promise rows that do not count, and a whole-group classify ..." (the existing "and" moved to the new last item).
- Commits: this one

## Phase 2, 2026-12-04

- #355 retitled "Backlog move 10: connectivity step, parameter reads and the whole-group persist key" and its body replaced by the scanned draft; `members_check.sh --list` on the live body prints `#353	15` beside batch 11's four.
- No closure to comment.

## Phase 3, 2026-12-04

- `prwaits`: no row waits on a PR, so nothing to open. Backlog pass committed as 1f62de07; pass scratch removed from the git dir.
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push`.

## Code-check (branch), 2026-12-04

| Round | Findings | Fixed | Accepted | Inside previous fix? |
|-------|----------|-------|----------|----------------------|
| 1 | 0 | 0 | 0 | — |
| 2 | 1 | 1 | 0 | no |
| 3 | 0 | 0 | 0 | no |

- Round 2's one finding: task_plan.md's placed count said "every open issue is placed by an open batch", false for singles, tracks and umbrellas. That sentence had been reworded once already at the pre-baseline Plan review (review-plan.md item 10), not in a code-check round, so the clause was cut rather than reworded (78ed511f).
- Round 3 enumerated every quantified or counted sentence the branch wrote (80 rows, review-round3.md) and found each true; it noted four imprecise ones that no reader would act on.
- Ended: clean at round 3. Verdict in review-verdict.md.
