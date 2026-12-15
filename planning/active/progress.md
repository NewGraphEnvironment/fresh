# Progress — Backlog move 16: the subbasin-query bundle on the synced habitat rules (#379)

## Session 2026-12-15

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `379-backlog-move-16-the-subbasin-query-bundl` off origin/main
- Scaffolded PWF baseline from issue #379 with the drafted phases
- Next: parked 2026-12-15; paste the block under ## Phase 1-3, 2026-12-15 (resumed)

- Completed: preconditions and baseline (findings.md); bundle rebuilt and committed, second run `unchanged`; 10 km check against the whole Bulkley group: 0 of 2,167 streams differ; vignette text, pins and caption updated, knitted from a scratch install with counts read against the bundle
- Commits: 38f21fa0 (bundle), 99731891 (vignette)

## Phase 4, 2026-12-15

- Completed: `devtools::test()` on the local fwapg, FAIL 0 / PASS 3260 / SKIP 8; `pkgdown::check_pkgdown()` clean; the rules file still last changed at b221f9d4 on `origin/main`; `git diff origin/main...HEAD --stat` names only the bundle, the vignette and `planning/`; `/code-check branch`, six rounds (rounds 2, 4 and 5 found defects in the prose, rounds 4 and 5 inside the previous round's fix; ended by enumeration), verdict written
- Commits: b46c8094, 52366a0f, 92e5b37f (review fixes)
- Next: archive and PR

### Resume into a fresh session

### Resume

```
Continue fresh#379 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `379-backlog-move-16-the-subbasin-query-bundl`,
parked 2026-12-15 by `/planning-init fresh#379 park review`, branched from origin/main at 8199492.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[379-backlog-move-16-the-subbasin-query-bundl]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-379 379-backlog-move-16-the-subbasin-query-bundl and cd there
git checkout 379-backlog-move-16-the-subbasin-query-bundl   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 81994925240512b66e7be2fc1e7fb0fa13970820 origin/main -- inst/extdata/subbasin_data.rds vignettes/subbasin-query.Rmd data-raw/vignette_subbasin_query.R data-raw/vignette_shared.R   # plan files that moved on main since the park
git diff --name-only 81994925240512b66e7be2fc1e7fb0fa13970820 origin/main -- data-raw/bucket_connected_check.R inst/extdata/parameters_habitat_rules.yaml inst/extdata/falls.csv   # plan files that moved on main since the park
git diff --name-only 81994925240512b66e7be2fc1e7fb0fa13970820 origin/main -- inst/extdata/crossings.csv NEWS.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/379 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-15 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-15 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #379 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
