# Progress — The near-river walk sometimes runs until it is cancelled (#444)

## Session 2027-01-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `444-the-near-river-walk-sometimes-runs-until` off origin/main
- Scaffolded PWF baseline from issue #444 with the drafted phases
- Next: the plan gate passed; the build goes on in this session

### Resume

```
Continue fresh#444 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `444-the-near-river-walk-sometimes-runs-until`,
parked 2027-01-02 by `/planning-init fresh#444 park review`, branched from origin/main at d95dfbb.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[444-the-near-river-walk-sometimes-runs-until]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-444 444-the-near-river-walk-sometimes-runs-until and cd there
git checkout 444-the-near-river-walk-sometimes-runs-until   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d95dfbb2ef081ba46f42c856edb7b03b291e59b8 origin/main -- R/frs_near_river.R R/frs_habitat_classify.R R/frs_habitat.R R/frs_network_features.R R/utils.R   # plan files that moved on main since the park
git diff --name-only d95dfbb2ef081ba46f42c856edb7b03b291e59b8 origin/main -- tests/testthat/test-frs_near_river.R tests/testthat/test-habitat_partition_293.R tests/testthat/helper-near_river.R   # plan files that moved on main since the park
git diff --name-only d95dfbb2ef081ba46f42c856edb7b03b291e59b8 origin/main -- tests/testthat/helper-db.R tests/testthat/test-test_table_names.R dev/mutation_sweep_sites_habitat_293.csv   # plan files that moved on main since the park
git diff --name-only d95dfbb2ef081ba46f42c856edb7b03b291e59b8 origin/main -- data-raw/near_river_stall_444.R data-raw/logs/near_river_stall_444 research/index_usability.md research/README.md   # plan files that moved on main since the park
git diff --name-only d95dfbb2ef081ba46f42c856edb7b03b291e59b8 origin/main -- man/frs_near_river.Rd CLAUDE.md NEWS.md _pkgdown.yml   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-444.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/444 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-02 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #444 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:444-the-near-river-walk-sometimes-runs-until&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:444-the-near-river-walk-sometimes-runs-until&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:444-the-near-river-walk-sometimes-runs-until&state=open' --jq '.[0].number')" --jq .mergeable_state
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

built on 2027-01-02 by the plan session: PLAN-GATE pass 444-the-near-river-walk-sometimes-runs-until base=main sha=d95dfbb2ef081ba46f42c856edb7b03b291e59b8 n=444


### Phase 1, 2027-01-02

The copy, the plan option and their tests, on a scratch PostgreSQL 17.5 with PostGIS and fwapg's two traversal functions. On v0.69.0 the two tests with a writer (another session's, and the caller's own transaction) are red and the control with nobody else is green; on the branch all three are green. Four changes to the code each turn a named test red: walking the streams table itself, no index on the two columns, the rollback after the drop, a temp copy always. In the eight test files that run the walk or its rules the branch and v0.69.0 give the same answer, ten errors on each side from tests that need real FWA tables. The help was written here, with the code.

### While the database is in use, 2027-01-02

- `data-raw/near_river_stall_444.R` rehearsed in the scratch database on a made-up group of 15,985 segments (`data-raw/logs/near_river_stall_444/rehearsal/`). All seven cases came out as the plan expected: with a writer open the walk is stopped at the bound, before and after a `VACUUM`, and on the copy it takes 1.2 s.
- The rehearsal found that the copy slowed a healthy walk by half: being small it got no parallel workers. With `parallel_workers = 3` the whole call takes 2.33 s against v0.69.0's 2.22 s, same rows.
- Written: `research/index_usability.md`, the note in `CLAUDE.md`, the NEWS bullets. Filed: #445. Their boxes stay open where they wait for real rows.
- Phase 2 on real rows waits for a long build that is using the database.
