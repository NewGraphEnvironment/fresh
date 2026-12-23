# Progress — Backlog sweep 2026-12-22 (#396)

## Session 2026-12-22

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `396-backlog-sweep-2026-12-22` off origin/main
- Scaffolded PWF baseline from issue #396 with the drafted phases
- Next: parked 2026-12-22; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#396 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `396-backlog-sweep-2026-12-22`,
parked 2026-12-22 by `/planning-init fresh#396 park review`, branched from origin/main at e7efe4a.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[396-backlog-sweep-2026-12-22]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-396 396-backlog-sweep-2026-12-22 and cd there
git checkout 396-backlog-sweep-2026-12-22   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- planning/backlog.md docker/README.md docker/docker-compose.yml R/frs_break.R R/frs_feature_find.R R/frs_feature_index.R   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- R/frs_network.R R/frs_habitat_classify.R R/frs_habitat_predicates.R R/utils.R tests/testthat/link_internals.R   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- tests/testthat/test-link_contract.R .github/scripts/link_tests.R .github/workflows/link-tests.yaml   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- data-raw/vignette_subbasin_query.R vignettes/subbasin-query.Rmd research/fwa_downstream_walk.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-396.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/396 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-22 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-22 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #396 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:396-backlog-sweep-2026-12-22&state=open' --jq '.[0].number')" --jq .mergeable_state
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


## Phases 1 to 3, 2026-12-23

- Resumed: no file the plan names had moved on `main`; the re-list matched the frozen set, 34 against 34. Move 12 had opened its pull request (#397) since the park; its `docker/README.md` agrees with batch 19; batch 20's sentence on "A second instance" was wrong and round 1 corrected it.
- Open decision 1 was answered (a) in #396's body, 2026-12-23.
- Applied the edits; coverage, tick, lanes and model checks pass, and the public scan is clean over the file and both bodies.
- Filed #398 (move 17's umbrella) and #399 (re-verify `research/fwa_downstream_walk.md`, left for the next sweep). Corrected one line of #390's body.
- Removed `in-flight` from #322 after finding no branch, pull request, worktree or listed session with its second piece.
- Next: `/code-check branch`, archive, pull request.

## Code-check, 2026-12-23

- Four rounds, five reviewers (round 3 was split in two). Rounds 1 to 4 found 3, 3, 3 and 1 wrong sentences, all fixed or cut; none changed a move, a batch or a wait. #389, #398 and #399 were corrected with the files.
- Ended on an enumeration (`review-verdict.md`).
- Next: archive, pull request.

## Move 14 merged, 2026-12-23

- PR #388 merged during the review. Merged `main` in (no conflict), recorded #365 and #370 as closed, and corrected the sentences that called the move open. Round 5 covers it: one overstated sentence in the README, fixed.
