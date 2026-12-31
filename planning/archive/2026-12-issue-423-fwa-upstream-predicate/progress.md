# Progress — Re-verify research/fwa_upstream_predicate.md (#423)

## Session 2026-12-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `423-re-verify-research-fwa-upstream-predicat` off origin/main
- Scaffolded PWF baseline from issue #423 with the drafted phases
- Next: parked 2026-12-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#423 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `423-re-verify-research-fwa-upstream-predicat`,
parked 2026-12-31 by `/planning-init fresh#423 park review`, branched from origin/main at b4f32f6.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[423-re-verify-research-fwa-upstream-predicat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-423 423-re-verify-research-fwa-upstream-predicat and cd there
git checkout 423-re-verify-research-fwa-upstream-predicat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only b4f32f6108bda9eed1c9c85f9b04a3202f816d82 origin/main -- research/fwa_upstream_predicate.md research/README.md research/fwa_downstream_walk.md data-raw/fwa_upstream_checks_423.R   # plan files that moved on main since the park
git diff --name-only b4f32f6108bda9eed1c9c85f9b04a3202f816d82 origin/main -- data-raw/logs/fwa_upstream_423 data-raw/fwa_downstream_counts_399.R CLAUDE.md R/utils.R R/frs_cluster.R   # plan files that moved on main since the park
git diff --name-only b4f32f6108bda9eed1c9c85f9b04a3202f816d82 origin/main -- R/frs_barriers_minimal.R R/frs_habitat.R tests/testthat planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-423.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/423 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-31 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-31 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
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
hand. After /gh-pr-push, check the PR body says Closes #423 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:423-re-verify-research-fwa-upstream-predicat&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:423-re-verify-research-fwa-upstream-predicat&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:423-re-verify-research-fwa-upstream-predicat&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/fresh/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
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

## Session 2026-12-30, run to PR

- Resumed; only `CLAUDE.md` had moved on main (convention sync), merged in 56e33274
- Phase 1: script and logs (4d819329)
- Phases 2 and 3: no test relied on the sentence; research file rewritten from the logs
- Phase 4: `CLAUDE.md` and the `.frs_stream_guards()` comment (fecd5113)
- Validation: whole suite 66 files, 0 failed, 7 skipped (fwapg gates, bcfishpass), 4,010 passed;
  script rerun leaves logs unchanged bar the stamp; research check reads OK
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push`

## Session 2026-12-31 (UTC), code-check

- `/code-check branch`: rounds 1 to 4 fixed and committed (9e3d4ddc, c8d1e101, 2ee5ee01,
  dc00e0d3); round 5, an enumeration of the one premise change, is running
- Probe script copied into `planning/active/probe_423.R`
- Next: triage round 5, verdict (step 4b), `/planning-archive`, `/gh-pr-push`
- Rounds 5 and 6 done (80b3bd8c); round 6 clean; verdict written
