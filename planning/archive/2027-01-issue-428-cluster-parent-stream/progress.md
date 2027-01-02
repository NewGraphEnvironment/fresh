# Progress — frs_cluster() can count spawning on another river as upstream, at a mouth on a one-label watershed code (#428)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `428-frs-cluster-can-count-spawning-on-anothe` off origin/main
- Scaffolded PWF baseline from issue #428 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#428 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `428-frs-cluster-can-count-spawning-on-anothe`,
parked 2027-01-01 by `/planning-init fresh#428 park review`, branched from origin/main at 79b7144.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[428-frs-cluster-can-count-spawning-on-anothe]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-428 428-frs-cluster-can-count-spawning-on-anothe and cd there
git checkout 428-frs-cluster-can-count-spawning-on-anothe   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- R/frs_cluster.R R/frs_habitat.R man/frs_cluster.Rd man/frs_habitat_connect.Rd tests/testthat/test-frs_cluster.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- tests/testthat/test-frs_connectivity_wsg.R tests/testthat/test-frs_habitat_connect.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- tests/testthat/test-frs_bucket_connected.R tests/testthat/helper-synthetic.R tests/testthat/test-sql_baseline_323.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- tests/testthat/helper-sql_baseline_323.R tests/testthat/fixtures/sql_baseline_323.rds data-raw/sql_baseline_323.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- data-raw/fwa_upstream_checks_423.R data-raw/logs/fwa_upstream_423/confluence.tsv data-raw/parameters_fresh.R   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- data-raw/habitat_extent_link_322.R .github/scripts/link_tests.R research/fwa_upstream_predicate.md   # plan files that moved on main since the park
git diff --name-only 79b7144192741a20d10cd9ac22dc1020f545088e origin/main -- research/bcfishpass_known_habitat.md research/README.md planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-428.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/428 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #428 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:428-frs-cluster-can-count-spawning-on-anothe&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:428-frs-cluster-can-count-spawning-on-anothe&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:428-frs-cluster-can-count-spawning-on-anothe&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2027-01-01, build

- Resumed: nothing had moved on main since the park. The owner's answer is (a); recorded in `task_plan.md`.
- The province-wide build of link's `default` bundle still held the local fwapg (18:43 UTC). Until it is done, the tests on made-up rows run in a scratch container of this session's own, which holds `FWA_Upstream()` and `FWA_Downstream()` as `data-raw/logs/fwa_upstream_423/` saved them and no stream rows. Tests that read real rows error there, on the branch as on `main`.
- **Phase 1** (124bd17d). On the unguarded statement the two marked tests fail, in both directions, and so does the test of the statement's text. With the guard all pass. Changed to `> 2`, the `100.300000` test fails; to `> 0`, the two marked tests fail again.
- **Phase 2.** `sql_baseline_323.rds` recorded again. Compared with the old record:

  ```
  cluster_upstream_lfid 1, cluster_both_lfid 1, cluster_upstream_nolfid 1, cluster_both_nolfid 1, run_connectivity 3, others 0: total 7
  identical with the line removed: TRUE
  ```
- **Phase 3.** The search `git grep -nE 'subpath|confluence|load_habitat_linear|[Tt]hree differences'` was run again outside `planning/archive`.
  - Changed: the help of `frs_cluster()` and `frs_habitat_connect()`, two internal notes in `R/frs_cluster.R`, `research/fwa_upstream_predicate.md`, `research/bcfishpass_known_habitat.md` (two places), `research/README.md`, the headers of `data-raw/parameters_fresh.R`, `data-raw/fwa_upstream_checks_423.R` and `data-raw/sql_baseline_323.R`, and comments in `test-frs_cluster.R`, `test-frs_connectivity_wsg.R` (two), `test-sql_baseline_323.R` and its helper.
  - Left, because they stay true: the `confluence_m` arguments and the `cluster_*confluence_m` columns; the comment above the clustering of `.frs_cluster_both()` (#186: a cluster's lowest segment); released NEWS entries; `frs_order_child()`, `frs_near_river()` and `frs_network_features()`, which speak of other steps.
  - The `confluence` section gives its nine expected values on the scratch container. Its log is written from the local fwapg, once that is free.
- **Review rounds 1 and 2** (62844e05, 676562f7). Round 1: the comparison script stopped at its first query, one of its columns repeated a total, and two explanations were partly wrong. Round 2: the guard does not reach a code of two labels or more whose parent code no stream carries, as on the coast; filed as #438, and the texts say so.
- **The local database was free from 20:20 UTC**, in an order the link issue that tracks the builds gives: fresh's own tests and one-group builds at once, link's suite after #432's.
- **Phase 1, the four test files on the local fwapg:** 66 tests, 193 expectations, none failing, none skipped.
- **Phase 3:** `confluence.tsv` written from the local fwapg, 10 rows, none differing.
- **Phase 4, LFRA:** on both bundles no row in one copy alone and no flag changed. At a mouth on a one-label code: 4 clusters each for BT, CH, CO and ST, none for SK (and KO on `default`). The parent step answers TRUE for all of them today and none rests on it alone. The step takes away 772 `rearing` flags on `default` and 753 on `bcfishpass` with either fresh, so the copies compared are ones it worked on. The builds took 8.8 and 8.2 minutes.
- **Phase 4, two rivers within 1 m:** none in BARR, CHWK, FRCN, INKR, KISP and LFRA; 2 pairs in LSKE, at one place: a connector on `910.784071`, the group's only segment of that river, meets a side stream of the Skeena.
- **Phase 5, the full suite on the local fwapg:** 1,040 tests, 4,026 expectations, none failing. 7 skip: 5 need fwapg fixes this database lacks, or a trial of them, and 2 need the `bcfishpass` schema.
- **Review rounds 3 and 4** (50d713a8 and the commit that carries this line). Round 3 enumerated 84 claims and round 4 the 50 that round 3's fixes changed. The sentence on which rivers the guard misses was wrong three times; it now says what the code does, and #438 holds the count.
- **Phase 5:** `R CMD check` on the local fwapg, at 3c71a1dd: status OK, no test failing, the same 7 skipped. Only roxygen text in `R/` has changed since. `lintr` per file against `main` adds 7 notes, all in the two test files and all of kinds they already carry (indentation, helpers it cannot see). `pkgdown::check_pkgdown()` finds no problem.
- **Review round 5** enumerated the 41 claims round 4's fixes changed. Two were false, one here and one in the research file, and both were cut.
- **Phase 4, link's suite** on the local fwapg, link `2788cad4`, fresh `main` (79b71441) then the branch (eacb132f), each side split by file over five processes: 2,011 tests, 11,208 expectations, 11 skipped on both, no regression. Four tests of `test-recompute_parity.R` failed on both sides, which link#732 records for a busy machine; that file run alone passes on both (368 expectations).
- **Phase 4, link's texts:** link#741, to be taken when link moves its fresh pin.
