# Progress — Backlog move 18: retire the link internals and the older habitat path, and bind the docker database to loopback (#412)

## Session 2026-12-25

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `412-backlog-move-18-retire-the-link-internal` off origin/main
- Scaffolded PWF baseline from issue #412 with the drafted phases

### Resume

```
Continue fresh#412 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `412-backlog-move-18-retire-the-link-internal`,
parked 2026-12-26 by `/planning-init fresh#412 park review`, branched from origin/main at 8d41069.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[412-backlog-move-18-retire-the-link-internal]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-412 412-backlog-move-18-retire-the-link-internal and cd there
git checkout 412-backlog-move-18-retire-the-link-internal   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- .github/scripts/link_tests.R .github/workflows/link-tests.yaml CLAUDE.md DESCRIPTION NAMESPACE NEWS.md README.md   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- _pkgdown.yml R/utils.R R/frs_habitat.R R/frs_habitat_classify.R R/frs_habitat_predicates.R man   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- tests/testthat/link_internals.R tests/testthat/test-link_contract.R tests/testthat/test-link_exports.R   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- tests/testthat/test-utils.R tests/testthat/test-frs_habitat.R tests/testthat/test-frs_habitat_connect.R   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- tests/testthat/test-frs_habitat_predicates.R tests/testthat/helper-test_names.R data-raw/rear_wetland_floor_check.R   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- data-raw/break_exits_85_link_reach.R vignettes/habitat-pipeline.Rmd docker/docker-compose.yml docker/README.md   # plan files that moved on main since the park
git diff --name-only 8d41069facd46e23390b55ef51fcf2abed316f3d origin/main -- docker/.gitignore   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-412.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/412 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-26 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-26 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #412 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:412-backlog-move-18-retire-the-link-internal&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:412-backlog-move-18-retire-the-link-internal&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:412-backlog-move-18-retire-the-link-internal&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-26

- Recorded the plan-gate answers; no plan file had moved on main since the park
- Phase 1 (#387): `.frs_habitat_models()` folded into the export; list and contract test removed; list comparison removed from the link-tests script and workflow; `.frs_near_river_specs()` kept (knowledge still takes it, read 2026-12-26), follow-up #414
- Touched test files pass against the local fwapg (no failures, errors or skips)
- Phase 2 (#407): the live lake test now drives `frs_habitat_classify()` alone; breaking `.frs_waterbody_pred()` to read only the first polygon table drops the reservoir's segment (got 2, 5 for 2, 4, 5), restored. `frs_habitat_species()`, `frs_habitat_partition()` and `.frs_thr_label()` removed; habitat, predicate and table-name tests pass
- Phase 3 (#409): port published on 127.0.0.1 by default (`FRESH_DB_BIND`), header, README and NEWS; renders in findings

### Phase 4, in progress (2026-12-26)

- Reach check: of 25 entry points, only `frs_habitat_classify` and `frs_habitat_models` changed, and only `.frs_habitat_models` is on main alone.
- `pkgdown::check_pkgdown()` clean; lints 2347 on main, 2325 on the branch (the one new-by-text line is a continuation in the rewritten lake test).
- `/code-check branch`: rounds 1 to 3 fixed (46b4f771, f9137653, 0aef5534, header reflow 85a36f46). Round 4 (`review-round4.md`) has one finding **not yet fixed**: a `ports:` entry in a compose override on the same host port is added beside the loopback one and the container then fails to start, so the README sentence about it and upgrade step 3 are wrong.
- fresh's suite on main: 1041 tests, 1 failed, 0 errors, 7 skipped; the branch side and link's suite on both are still running.
- Still to do: round 4 fix, link compare and its doctored-regression test, fresh suite compare, `R CMD check`, further review rounds, verdict, archive, PR.
- Code-check round 5, an enumeration of every sentence the diff wrote or changed with each copy of a changed fact (76), found 7 failures; fixed in ae9d5383. Round 6 checks that commit.
- fresh's suite, test by test: branch 1035 tests, 0 failed, 7 skipped; main 1041 tests, 1 failed, 7 skipped. The failure is `test-frs_habitat_schema.R` "a run of several jobs counts the rows left without measures once", which passed on both sides when the file was rerun alone. Only on main: the removed tests and the old names of renamed ones (9); only on the branch: the new names (3).
- `R CMD check` at e6a3f8f5 (later commits change prose and one roxygen sentence): 0 errors, 0 warnings, 0 notes; 4014 expectations passed, 7 tests skipped; vignettes rebuilt, `habitat-pipeline` (uses `frs_habitat_access()`) among them.
- link's suite (link v0.117.0, 4fd701f1), test by test with `link_tests.R compare`: 1834 tests, 0 failing, 10 skipped against fresh main (8d41069f) and against the branch (eeb608fb; since then only comments changed under `R/` and `tests/`). No regression, no test lost, none newly skipped.
- `compare` on a copy of main's results exits 0; on a doctored copy (one test failing, one removed) it exits 1 and names both.
- Dependencies in the shared library at the time: crate 0.26.0 (latest tag v0.27.0), gq 0.25.1 (v0.25.2), wet 0.15.0. Every floor link declares was met; nothing was installed into the shared library.
- The review verdict is `review-verdict.md` (enumeration, 6 rounds). PR body content is in the plan's last Phase 4 item and the lines above; written at `/gh-pr-push`.

