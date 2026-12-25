# Progress — Backlog move 19: the feature index on the finder's table, and the downstream walk's record re-verified (#403)

## Session 2026-12-24

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `403-backlog-move-19-the-feature-index-on-the` off origin/main
- Scaffolded PWF baseline from issue #403 with the drafted phases
- Plan review folded in (nine findings, no blocker)
- Next: the plan gate passed; the build goes on in this session

### Resume

```
Continue fresh#403 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `403-backlog-move-19-the-feature-index-on-the`,
parked 2026-12-24 by `/planning-init fresh#403 park review`, branched from origin/main at 6328438.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[403-backlog-move-19-the-feature-index-on-the]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-403 403-backlog-move-19-the-feature-index-on-the and cd there
git checkout 403-backlog-move-19-the-feature-index-on-the   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 63284382126454da193cc9733b859c1e04887df7 origin/main -- R/frs_feature_index.R R/frs_feature_find.R R/frs_habitat.R R/frs_near_river.R R/frs_network_features.R R/frs_db_query.R   # plan files that moved on main since the park
git diff --name-only 63284382126454da193cc9733b859c1e04887df7 origin/main -- man/frs_feature_index.Rd tests/testthat/test-frs_feature_index.R tests/testthat/test-frs_network_features-local.R   # plan files that moved on main since the park
git diff --name-only 63284382126454da193cc9733b859c1e04887df7 origin/main -- dev/mutation_sweep.R dev/mutation_sweep_sites_feature_index.csv data-raw/network_features_prefilter.R   # plan files that moved on main since the park
git diff --name-only 63284382126454da193cc9733b859c1e04887df7 origin/main -- data-raw/network_features_exists.R data-raw/network_features_answer_pairs.R data-raw/near_river_check.R   # plan files that moved on main since the park
git diff --name-only 63284382126454da193cc9733b859c1e04887df7 origin/main -- data-raw/logs/near_river_259/bulk_compare.csv research/fwa_downstream_walk.md research/README.md CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-403.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/403 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #403 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:403-backlog-move-19-the-feature-index-on-the&state=open' --jq '.[0].number')" --jq .mergeable_state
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

built on 2026-12-24 by the plan session: PLAN-GATE pass 403-backlog-move-19-the-feature-index-on-the base=main sha=63284382126454da193cc9733b859c1e04887df7 n=403

## Phase 1, 2026-12-24

- The statement text was frozen from the unchanged code first; every new test then failed on that code, the frozen one passed
- `frs_feature_index()` looks the codes up, carries the row position, and refuses by name before the `DROP`. The checks are in `.frs_feature_index_check()`, the lookup in `.frs_feature_codes_from()`
- The two help examples ran in sequence on VICT: 4,174 observations found, 521 of 2,147 segments have one upstream. Move 17 had not merged, so only this file's example changed

## Phase 3, 2026-12-24 (beside Phase 2's sweep)

- Both scripts capture `.frs_db_get()`; the prefilter script's old form still captures `frs_db_query()`
- SALR, one view each: the prefilter script's four runs give one digest, the other's ten runs over five forms give one. The server was busy (`others_active` above 0), so the seconds in these two logs are not timings

## Phase 2, 2026-12-24

- Mutation sweep of `test-frs_feature_index.R`: 20 sites (5 old, 15 new), every one caught, none skipped, both baselines clean

## Phase 4, 2026-12-24

- `data-raw/fwa_downstream_counts_399.R` is written and every section has run; its `counts_*.tsv` files, `fwa_downstream_body.sql` and `answer_pairs_skgt.tsv` are in `data-raw/logs/fwa_downstream_399/`
- Every count reproduces but one. SKGT, the control, equals the older script's rerun (22 of 40,495); CHWK 0 of 124,530, SAHD 0 of 81,393, UPET 0 of 68,248, UTRE 1,001,493 of 1,050,859
- **The 17.8 km jump does not reproduce.** The longest jump from a main-flow line with a local code to its first row below is 1.2 km (17012253 to 17012154), and no main line misses more than 100 m between rows. The figure was recorded in commit 7320a212, before ac298967 stopped rows with no local code from starting a walk, and such an origin skips the network between. The probe of those origins supports it (`findings.md`): with a local code no jump passes 1.8 km, without one they reach 124 km
- The server was busy all session (load 70 to 165), so no timing was retaken: every timing keeps its October date
- To run tests against the local database, set `PG*` inside R before connecting: a user `.Renviron` can name another one

## Phase 5, 2026-12-24

- `research/fwa_downstream_walk.md`: each section carries its date and source. 14 m became 24 m, and the 17.8 km jump is named as not found again. Every other count held
- Timings keep October's dates: the server was busy. The research check reads the header's 2026-10-28 and flags the file from 2026-12-28

## Phase 6, 2026-12-24

- fresh's suite on the local fwapg, in four parts beside `main`'s four: 999 tests against 991, no failure on either side, the same 7 skips and one file that skips whole. The only differences are the 8 new tests
- `devtools::check()` without tests: 0 errors, 0 warnings, 0 notes. `pkgdown::check_pkgdown()` finds no problem. The new lints in package files are all hanging indents, a kind `main` already carries
- `/code-check branch` round 1: 3 findings, all fixed. The looked-up codes were pointers into TOAST storage, read again for each pair, so a group-sized run was about 5 times slower; written out once, BULK takes 1.1 to 1.4 times what a table carrying the codes takes, and no array differs in either direction. The research file now names which overload it describes and dates the October sample
- link's suite with the branch's fresh and with `main`'s, each in its own library: 1,822 tests on each side, 1,809 passed and 13 skipped, no difference in any test. The branch's fresh was the one before round 1's fix, which touches only `frs_feature_index()`; link does not call it
- State at this point: round 1 committed (0feaacd). The second sweep catches all 22 sites. Round 2 is running. Still to do: rounds 2 and 3 or more, fresh's suite and the package check once more on the final code, `/code-check` step 4b's verdict, the merge of `origin/main` if it moved, `/planning-archive`, `/gh-pr-push`
- Round 2: 6 findings, all fixed, four of them inside round 1's fixes or the sentences beside them. The one that matters: a feature on a segment with no local code is also matched on its own line only, and the message now counts it. The other five are claims in the research file and a comment. The exists script's two missing default and array forms were run and agree (seven of eight forms)
- On the code after round 2: fresh's suite against the local fwapg, 1,001 tests on the branch and 991 on `main`, no failure on either side, 7 skips each, the ten new tests the only difference; the package check (tests left out, run above) 0 errors, 0 warnings, 0 notes; pkgdown's check clean; the mutation sweep catches all 23 sites
- Round 3, an enumeration of every claim the branch wrote or changed: 120 claims, 113 true, 5 false, 2 unsupported, no fault in the code. The seven sit in five findings, all in comments and the research file, and four of the five hit text an earlier round had changed. Each was cut back to what its source shows rather than reworded: which codes are pointers, which argument the 10-argument form doubles, connector rows with no waterbody key, which image GEOS 3.9.0 is, and what a rerun of the counts script verifies
- Round 4, over round 3's fixes and every other copy of the facts they state: 34 claims, 26 true, 7 false, 1 true but for a number; 3 findings, no fault in the code. All three are a number measured on one set and written over a wider one: a third of connectors (true of edge type 1450 alone, and in `frs_near_river()`'s help since before this branch), a count of 3,229 the script does not derive, and 4 to 5 times slower (1.7 to 2.3 times on a table `frs_network_segment()` writes). Each number was taken out or tied to its own set, in every copy. That closes the enumeration: 154 claims listed over rounds 3 and 4, and each false or unsupported one cut
- Review verdict recorded at 5a5db9c; `origin/main` had not moved, so there was nothing to merge. New lints on the branch are hanging indents and names lintr cannot resolve in the counts script, both kinds `main` has. Archived; the pull request follows
