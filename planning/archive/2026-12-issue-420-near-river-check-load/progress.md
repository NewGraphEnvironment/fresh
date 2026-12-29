# Progress — Reload wet's published flow before the near-river checks run again (#420)

## Session 2026-12-28

- Explored and drafted the phases; no plan gate in this pane: parked for a plan gate at the resume
- Created branch `420-reload-wet-s-published-flow-before-the-n` off origin/main
- Scaffolded PWF baseline from issue #420 with the drafted phases
- Next: parked 2026-12-28; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#420 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `420-reload-wet-s-published-flow-before-the-n`,
parked 2026-12-28 by `/planning-init fresh#420 park review`, branched from origin/main at 69afe8e.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[420-reload-wet-s-published-flow-before-the-n]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-420 420-reload-wet-s-published-flow-before-the-n and cd there
git checkout 420-reload-wet-s-published-flow-before-the-n   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- data-raw/near_river_check.R data-raw/near_river_measure_check.R data-raw/near_river_load.R   # plan files that moved on main since the park
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- data-raw/fwa_downstream_counts_399.R data-raw/network_features_prefilter.R data-raw/logs/near_river_259/bulk_compare.csv   # plan files that moved on main since the park
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- data-raw/logs/near_river_259/bulk_stamp.txt data-raw/logs/near_river_259/bulk_summary.csv   # plan files that moved on main since the park
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- data-raw/logs/near_river_262/bulk_coverage.csv data-raw/logs/near_river_262/bulk_equivalence.csv   # plan files that moved on main since the park
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- data-raw/logs/near_river_262/bulk_found.csv data-raw/logs/near_river_262/bulk_stamp.txt planning/active/task_plan.md   # plan files that moved on main since the park
git diff --name-only 69afe8ebce73848437150e8aa17d1a5512cec116 origin/main -- planning/active/findings.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-420.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/420 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-28 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-28 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #420 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:420-reload-wet-s-published-flow-before-the-n&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:420-reload-wet-s-published-flow-before-the-n&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:420-reload-wet-s-published-flow-before-the-n&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Build, 2026-12-29 (UTC)

- Resumed and merged `origin/main`; of the plan's files only `planning/backlog.md` had moved
  (another move's tick), so the plan stood. Decision 1 recorded as (a) from the issue body.
- Phase 1, c2aff892: `data-raw/near_river_load.R`, shown on made-up temp tables and, read-only,
  against a real load record.
- Phase 2, bee259d7: `near_river_check.R`. Phase 3, f7b5c94e: `near_river_measure_check.R`, with
  Phase 4's ticks and results.
- Phase 4: both scripts run on the older load into scratch folders; the item for a reloaded local
  table was not run.
- `/code-check branch`: rounds 1 and 2 clean; round 3 one finding (e35b4843); round 4 two
  (0cb308f7); round 5 reads every claim the branch wrote.
- Round 5 (enumeration of 79 claims) found two, fixed in a85d95ad; verdict recorded. Package
  tests run with no database: 2,625 passed, 0 failed, 292 skipped.
