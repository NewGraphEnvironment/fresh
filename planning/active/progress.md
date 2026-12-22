# Progress — Backlog move 12: local database build checks (#357)

## Session 2026-12-21

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `357-backlog-move-12-local-database-build-che` off origin/main
- Scaffolded PWF baseline from issue #357 with the drafted phases
- Next: parked 2026-12-21; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#357 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `357-backlog-move-12-local-database-build-che`,
parked 2026-12-22 by `/planning-init fresh#357 park review`, branched from origin/main at e7efe4a.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[357-backlog-move-12-local-database-build-che]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-357 357-backlog-move-12-local-database-build-che and cd there
git checkout 357-backlog-move-12-local-database-build-che   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- docker/load.sh docker/README.md docker/docker-compose.yml tests/testthat/helper-db.R tests/testthat/helper-test_names.R   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- tests/testthat/test-frs_fwapg_gate.R tests/testthat/test-frs_migration_trial.R tests/testthat/test-test_table_names.R   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- CLAUDE.md NEWS.md research/fwa_point_snap.md data-raw/logs/docker_rebuild_324/run.sh   # plan files that moved on main since the park
git diff --name-only e7efe4a9b39805010635b53b5ea7ce77d647096c origin/main -- data-raw/logs/docker_rebuild_324/second.yml data-raw/vignette_subbasin_query.R vignettes/subbasin-query.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-357.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/357 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #357 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:357-backlog-move-12-local-database-build-che&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 1, 2026-12-22
- Resumed; nothing in the plan's files had moved on main. Members FREE.
- `docker/load.sh`: argument check, `--bcfishobs-only`, stage 4 repeats upstream's two load steps. The three input tables are checked for rows before `process.sql`, which empties `observations`, and `observations` after it.
- Smoke test (56 s) reached the end and stopped on 0 observations, as planned; three refusals behave. Logs in `data-raw/logs/bcfishobs_load_334/`.
- Next: Phase 2, the full load, with Phase 3 beside it.

## Phase 2, 2026-12-22
- Full load `--bcfishobs` on an empty directory: 3 h 15 min (15:50 to 19:06 UTC), exit 0, 375,959 observations. Stage 4 again: 14 min, exit 0, 375,963.
- `compare.R` against live and against the first run: every observation placed differently is a tie in bcfishobs's own matching. `first_instance.tsv` holds one container id and start time throughout.
- Commits: c01d0021, 103462dc, and the one that carries this entry.

## Phase 3, 2026-12-22
- Two gate keys, `local_fwapg_current()`, the migration-trial test. Suite on the live database against main: 965 shared tests, none differ.
- Commits: 13fadaf2, bff98f07.

## Phase 4, 2026-12-22
- Eight gate states as planned (`gate_states.txt`); the live functions are unchanged after the trials.
- Suites (`suites.txt`): on the scratch build one shared test differs, the watershed test, which main skips and the branch runs and passes. 0 failed or errored anywhere.
- Next: `/code-check` round 3, #336's body, tear-down, archive, PR.

## Code-check round 3, 2026-12-22
- Three findings, all real. The watershed key covers one of two sources of the error: claims narrowed, key kept, since #336's option 1 pins the one position. `second_source.txt`: the other source still raises on the newgraph build, and the rework ends it at the four positions tried.
- A recorded remedy had not been run; it has now (`after_drops.log`).

## Phase 5, 2026-12-22
- #334 and #336 corrected and ticked; #390 filed for the unfilled view, NewGraphEnvironment/bcfishobs#3 for the ties.
- Round 4 enumerated 190 claims and guards: 5 false sentences, corrected, no fault in code.
- Scratch instance, its data, image and the worktrees removed. `fresh-db-rebuild`, from an earlier move, left as it was.
- Phase 4's member check ran after its runs rather than before them: both FREE.
