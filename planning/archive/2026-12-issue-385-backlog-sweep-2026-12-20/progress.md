# Progress — Backlog sweep 2026-12-20 (#385)

## Session 2026-12-20

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `385-backlog-sweep-2026-12-20` off origin/main
- Scaffolded PWF baseline from issue #385 with the drafted phases
- Next: parked 2026-12-20; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#385 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `385-backlog-sweep-2026-12-20`,
parked 2026-12-20 by `/planning-init fresh#385 park review`, branched from origin/main at 56b8f9b.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[385-backlog-sweep-2026-12-20]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-385 385-backlog-sweep-2026-12-20 and cd there
git checkout 385-backlog-sweep-2026-12-20   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 56b8f9b79b2c3b55dc1b024a30923e627307c787 origin/main -- planning/backlog.md R/frs_habitat.R R/utils.R R/frs_cluster.R R/frs_order_child.R tests/testthat/test-frs_habitat.R   # plan files that moved on main since the park
git diff --name-only 56b8f9b79b2c3b55dc1b024a30923e627307c787 origin/main -- tests/testthat/test-frs_habitat_connect.R tests/testthat/link_internals.R tests/testthat/test-link_contract.R   # plan files that moved on main since the park
git diff --name-only 56b8f9b79b2c3b55dc1b024a30923e627307c787 origin/main -- docker/load.sh   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-385.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/385 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-20 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-20 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #385 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:385-backlog-sweep-2026-12-20&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/fresh/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phases 1 to 3 (build), 2026-12-20

- Resumed in the `fresh-385` worktree; merged origin/main (v0.61.3, PR #383) with no conflict. The plan files that moved on main (`R/frs_habitat.R` and its two test files) are PR #383's, which the plan anticipated.
- Step 5's re-list: `GO-CLOSED: #382` (PR #383 merged 2026-12-20T15:39Z), nothing new, no `GO-MERGED`. #382 moved from `## Singles` to `## Closed and transferred`, and the `**Verified:**` line names the merge.
- `backlog_edits.patch` applied cleanly. Coverage: all 29 frozen issues placed (#385 exempt). Tick check clean on a copy. `lanes`: the same pairs as main, longer lists for 5-10 and 5-14 only. `free`: moves 5, 8, 12, 14. Model read: every open move in the rubric.
- Move 5: still `in-flight`, no branch on origin, no open PR, no worktree on this Mac holds it. Nothing dropped from the file for it.
- #355, #357, #370 last edited 2026-12-13, 2026-12-04, 2026-12-05: unchanged since the plan. Drafts scanned clean with `planning/backlog.md`, then filed; each live body equals its draft; `members_check.sh --list` on #355 lists `#384	11`.
- `prwaits`: nothing.
- `/code-check branch` round 1: two findings. Fixed: the stale "link has open `range_mode` work" sentence in batch 11 and #355's body (link#573 closed as completed 2026-12-11; link's overlay call passes `range_mode`), rewritten in both and #355 re-edited. Declined, as the plan decided: #322's body is not given batch 2's three new Touches files while its claim stands.
- Round 2: one finding, inside round 1's fix: the rewritten sentence claimed a wider #351 test changes the rows a link run gets because of `range_mode`, which is unmeasured and does not follow (`range_mode` picks the range match; #351's indicator test runs in every mode). Second finding against one sentence, so it is cut from batch 11 and #355's body, not reworded; the gate's before/after of link's suite already covers #351.
- Round 3: the enumeration round. 88 sentences across every line the branch added to `planning/backlog.md` and the three umbrella bodies' changes against their pre-pass revisions: 66 true, 1 false, 21 stating no fact. The false one: batch 16 and #370 said link reaches four fresh internals; it reaches three since link PR #599 (2026-12-11) moved `.frs_run_connectivity()` to `frs_habitat_connect()`, and fresh's `link_internals.R` still lists the fourth (the link-tests run on PR #383 reports it "fresh only"). Corrected in batch 16, its Order row and #370's body; whether that entry leaves `link_internals.R` is added to the gate, for the move's plan. Mechanism named: carried sentences in rewritten paragraphs and republished bodies were taken as measured.
- Round 4: one finding, inside round 3's fix: the gate item it added (whether `.frs_run_connectivity()` leaves `link_internals.R`) contradicted the Done-when ("`test-link_contract.R` passes unchanged"), since that test hardcodes the four names. Cut, not reworded: the sweep states the fact and the move's plan decides. The stale-places sentence now also names the first tests of `test-link_contract.R` and `test-frs_habitat_connect.R`. Round 4's enumeration of 8dc60607: 33 sentences, 28 true, 2 false (that one Done-when, twice), 3 no fact; nothing else changed since round 3's 88.
- Round 5: clean, with an enumeration of batch 16, its Order row and #370 (46 sentences: 33 true, 13 no fact). The loop ended on enumeration after 5 rounds; rounds 2 and 4 each found a defect inside the previous fix. Verdict in `review-verdict.md`.
