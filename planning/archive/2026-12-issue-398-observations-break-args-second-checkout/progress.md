# Progress — Backlog move 17: fish observations, the break finder's arguments and a second checkout's database (#398)

## Session 2026-12-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `398-backlog-move-17-fish-observations-the-br` off origin/main
- Scaffolded PWF baseline from issue #398 with the drafted phases
- Next: parked 2026-12-23; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#398 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `398-backlog-move-17-fish-observations-the-br`,
parked 2026-12-24 by `/planning-init fresh#398 park review`, branched from origin/main at ac86f09.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[398-backlog-move-17-fish-observations-the-br]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-398 398-backlog-move-17-fish-observations-the-br and cd there
git checkout 398-backlog-move-17-fish-observations-the-br   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ac86f09c5fc5db9cf0bd9b1a056bff8e070fee48 origin/main -- R/frs_break.R R/frs_feature_find.R R/frs_feature_index.R R/frs_network.R man/frs_break_find.Rd man/frs_break.Rd   # plan files that moved on main since the park
git diff --name-only ac86f09c5fc5db9cf0bd9b1a056bff8e070fee48 origin/main -- man/frs_break_validate.Rd man/frs_feature_find.Rd man/frs_feature_index.Rd tests/testthat/test-frs_break.R   # plan files that moved on main since the park
git diff --name-only ac86f09c5fc5db9cf0bd9b1a056bff8e070fee48 origin/main -- tests/testthat/test-frs_network.R tests/testthat/test-sql_baseline_85.R data-raw/vignette_subbasin_query.R   # plan files that moved on main since the park
git diff --name-only ac86f09c5fc5db9cf0bd9b1a056bff8e070fee48 origin/main -- data-raw/vignette_shared.R vignettes/subbasin-query.Rmd inst/extdata/subbasin_data.rds inst/issues/design-habitat-models.md   # plan files that moved on main since the park
git diff --name-only ac86f09c5fc5db9cf0bd9b1a056bff8e070fee48 origin/main -- docker/README.md docker/docker-compose.yml docker/.gitignore CLAUDE.md NEWS.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-398.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in
planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/398 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-24 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-24 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #398 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:398-backlog-move-17-fish-observations-the-br&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-24

- Resumed from the park. Only `planning/backlog.md` had moved on `main`, and it changes no phase. Recorded the owner's two answers (ed8b0294)
- Phase 1 (#394): 060c476a
- Phase 2 (#390, examples and preset): 6f57963c
- Phase 4 (#389), built while the second database was closed: 96759c7c
- Phase 3 (#390, vignette and bundle): the commit "Subbasin vignette reads bcfishobs.observations"
- Phase 5: suites compared, `NEWS.md` written; next `/code-check branch`
- `/code-check branch`: five rounds, fixes in commits "Code-check round 3 fixes" to "round 5 fixes"; verdict recorded
- Merged `main` twice while building (0.64.0 and 0.64.1), `NEWS.md` the only conflict each time; both suites and `R CMD check` run again after the second
- Next: the pull request
