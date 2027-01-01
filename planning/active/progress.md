# Progress — Backlog sweep 2027-01-01 (#434)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `434-backlog-sweep-2027-01-01` off origin/main
- Scaffolded PWF baseline from issue #434 with the drafted phases
- Plan review run in two halves before the baseline: no blocker, 21 findings (`review-plan.md`)

### Resume

```
Continue fresh#434 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `434-backlog-sweep-2027-01-01`,
parked 2027-01-01 by `/planning-init fresh#434 park review`, branched from origin/main at 4102bbc.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[434-backlog-sweep-2027-01-01]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-434 434-backlog-sweep-2027-01-01 and cd there
git checkout 434-backlog-sweep-2027-01-01   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- planning/backlog.md R/frs_barriers_minimal.R man/frs_barriers_minimal.Rd tests/testthat/test-frs_barriers_minimal.R   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- R/frs_cluster.R R/frs_habitat.R man/frs_cluster.Rd man/frs_habitat_connect.Rd tests/testthat/test-frs_cluster.R   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- tests/testthat/test-frs_connectivity_wsg.R tests/testthat/test-sql_baseline_323.R tests/testthat/helper-sql_baseline_323.R   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- tests/testthat/fixtures/sql_baseline_323.rds data-raw/sql_baseline_323.R data-raw/parameters_fresh.R   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- data-raw/fwa_upstream_checks_423.R data-raw/logs/fwa_upstream_423/confluence.tsv data-raw/docker_image_probe.sh   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- research/fwa_upstream_predicate.md research/bcfishpass_known_habitat.md research/fwa_fetch_determinism.md   # plan files that moved on main since the park
git diff --name-only 4102bbc9c661359638723fb2a9b901b17c005575 origin/main -- research/fwa_downstream_walk.md research/README.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-434.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/434 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-01 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #434 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:434-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:434-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:434-backlog-sweep-2027-01-01&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Build, 2027-01-01

- Resumed by the owner. Nothing the plan names moved on main since the park, and the go's re-read found no issue closed, filed, edited or claimed. Both waits still hold: line 45 of the lookup table's load script tests with `ST_Intersects`, and NewGraphEnvironment/link#687 is open.
- `planning/backlog.md` written from `backlog_edits.py`, the same bytes as the parked draft. Coverage 16 of 16, scan clean, every open move ticks on a copy, all six pairs `FREE`.
- Filed #435 (barriers that delete each other at the default tolerance) and #436 (re-verify `research/fwa_fetch_determinism.md`). Neither is placed: the next pass does that.
- Edited the bodies of #432, #428, #265 and #167 as the plan gives them, with #435 in #432's.
- `/code-check branch`: five rounds, six reviewers (round 3 was split in two), ended by enumeration. Rounds 2, 3 and 4 each found a fault in the last rewrite of #435; round 5 found none. Commits 1f86650a, a70cfd52, 0cd9b7a6, f5cc020c.
  - #435 was rewritten, title included: barriers delete each other on lines with ordinary codes too, the remedy is three steps and not one, and its requirement is stated as what must hold. Its text differs from the one the parked plan showed.
  - One test case in batch 30 and #432, and one sentence in batch 31 and #428, now name the codes that were run.
- Round 5 finished without the database, which another job needed; its findings file says which checks that covers.
