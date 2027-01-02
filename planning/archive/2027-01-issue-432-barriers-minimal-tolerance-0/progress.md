# Progress — frs_barriers_minimal(tolerance = 0) deletes both of two barriers at one position (#432)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `432-frs-barriers-minimal-tolerance-0-deletes` off origin/main
- Scaffolded PWF baseline from issue #432 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#432 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `432-frs-barriers-minimal-tolerance-0-deletes`,
parked 2027-01-01 by `/planning-init fresh#432 park review`, branched from origin/main at 79b7144.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[432-frs-barriers-minimal-tolerance-0-deletes]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-432 432-frs-barriers-minimal-tolerance-0-deletes and cd there
git checkout 432-frs-barriers-minimal-tolerance-0-deletes   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- R/frs_barriers_minimal.R man/frs_barriers_minimal.Rd tests/testthat/test-frs_barriers_minimal.R tests/testthat/helper-db.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- tests/testthat/setup-run_namespace.R tests/testthat/test-test_table_names.R planning/backlog.md   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- .github/scripts/link_tests.R .github/workflows/link-tests.yaml   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-432.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/432 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #432 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:432-frs-barriers-minimal-tolerance-0-deletes&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:432-frs-barriers-minimal-tolerance-0-deletes&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:432-frs-barriers-minimal-tolerance-0-deletes&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 1: tests, and the tie to #435

- Nothing had moved on `origin/main` since the park, so the plan stands.
- #432 and #435 bodies each carry the order line under "Decisions".
- Mocked tests: the statement above 0 passes on today's code at 1, 5 and 0.001; the clause at
  0 fails on it, as it should.
- Live tests written. Seeing them fail on today's code waits on the database.

## Phase 2: the fix

- The clause is in, built only at `tolerance == 0`; help updated and documented. Mocked tests
  pass (FAIL 0, 17 pass, 8 live skipped with the connection pointed at a closed port).
- No `NEWS.md` line and no version change, as planned.
- The live run and the restored faults wait on the database.

## Phase 3: checks that need no database

- `lintr` on the two changed files: 10 lints on `origin/main`, 10 on the branch, the same
  ones. `pkgdown::check_pkgdown()` passes.
- The table-name guard flagged the fixed `working.` names in the new mocked helpers; they now
  name a `mock.` schema. The guard passes.
- Still owed, all on the database: the live tests seen to fail and then pass, the restored
  faults, link's suite and fresh's whole suite.

## `/code-check branch`

- Three rounds: 1 finding (the help said rows at one position are all kept), 2 findings (two
  planning sentences), then clean. No finding sat inside an earlier round's fix.
- The verdict file is written after the database checks, in case they change code.

## 2027-01-01: waiting on the database

Branch at `1e387f2f`. Everything that needs no database is done.

- At 20:04 UTC the consumer's province-wide `default` run had left its build stage and its
  verification was still running; [link#502](https://github.com/NewGraphEnvironment/link/issues/502)
  had not yet said it passed. Start the database steps only on that word.
- Then, in order: live tests seen to fail on the old statement and pass on the fix, each listed
  fault restored; link's suite, base against branch; fresh's whole suite.
- link's comparison uses `.github/scripts/link_tests.R` `run` and `compare`. Each link checkout
  needs `refs/remotes/origin/main` pointed at the same link commit
  (`git update-ref refs/remotes/origin/main <sha>`), and each fresh its own scratch library.
- After that: the review verdict (`/code-check` step 4b, 3 rounds, clean), the check for the
  #435 fix on `origin/main`, `/planning-archive`, `/gh-pr-push`.

## 2027-01-01: live tests, on the local fwapg

link#502's `default` run finished and passed its checks (its comment of 20:19 UTC), and freed
the database. The suites read the province schemas only, and write under per-run names.

The issue's test file, 15 blocks and 26 expectations, each variant in its own copy:

| variant | blocks failing |
|---|---|
| the fix | 0, none skipped |
| no clause (`origin/main`) | 5: the pinned clause and the live cases at one position; the 600 m case passes |
| clause at every tolerance | 1: the pinned statement above 0 |
| `blue_line_key` dropped | 2: the pinned clause, the tributary case |
| the two codes added | 2: the pinned clause, the two-local-codes case |
| `NOT (...)` for `(...) IS NOT TRUE` | 1: the pinned clause |

## 2027-01-01: both suites, and the check for the #435 fix

- link's suite at `2788cad4` with `link_tests.R` `run` and `compare`, fresh `79b7144` against
  `1e387f2f`, one side at a time: 2,011 tests, none failing and 11 skipped on both sides; no
  regression. The commits since `1e387f2f` change `planning/` only.
- fresh's whole suite on the local fwapg: `main` 1,036 tests and the branch 1,043, none
  failing or erroring, the same 7 skipped on both. The 7 extra tests are the issue's own.
- At 21:38 UTC `origin/main` was still `79b7144`, so the #435 fix has not landed and this
  branch goes ahead as planned. It is on its own branch and replaces the `DELETE`; whoever
  merges it drops the clause and the test pinning the old statement, and keeps the live tests
  and the help sentence.
