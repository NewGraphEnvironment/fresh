# Progress — Backlog move 3: frs_habitat() job plumbing and the frs_db_query read path (#320)

## Session 2026-12-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `320-backlog-move-3-frs-habitat-job-plumbing` off origin/main
- Scaffolded PWF baseline from issue #320 with the drafted phases
- Next: parked 2026-12-02; paste the block under ## Phase 1, 2026-12-03

- Completed: #311 (`frs_fwapg_conn()` and the three `data-raw/` `FRESH_PG*` connects unset `PGHOSTADDR` / `PGSERVICE`), #310 (`fresh.schema_working` through `.frs_working()`, spec-carried names in both job bodies, `local_frs_test_schema()`, guard extension), #312 (`frs_habitat(conn_args =)`), CLAUDE.md.
- Tests: `test-frs_habitat*` 368 pass / 1 skip (the parallel case, which passed from a temporary-library install); the touched files green; lint per file adds only `object_usage_linter` rows from lintr reading the installed 0.57.1.
- Commits: 14082ebf, 51579288, 05833a33, and the docs/lint commit after them.
- Next: Phase 2 (#244, #21, #30, vignette).

## Phase 2, 2026-12-03

- Completed: #244 (`.frs_db_get()`, equality-tested), #21 (`params`), #30 (`drop_zm = TRUE`, fetchers forward it), vignette (bound bbox, live-checked on bcfishpass).
- Tests: network_features 304 pass (bcfishpass live file included); `test-frs_db_query.R` 40 pass. Lint: only installed-package `object_usage` rows and one pre-existing live-file lint whose line text moved.
- Commits: bf6b88e1, 25c15d27, 0cbdc495, and the lint commit after them.
- Next: Phase 3 (link check, NEWS).

## Phase 3 and validation, 2026-12-03

- Completed: link reach diff (15 changed functions reachable; link passes `to` explicitly, calls no reader whose geometry changed, the four `getFromNamespace()` internals keep their formals); link's suite against fresh main and this branch, each from its own temporary library: 1702 tests, 0 failed, 11 skipped, 7470 passed on both, every per-test status and pass count identical; NEWS.
- Validation: full suite (main 0 failed, 6 skipped; branch 0 failed after round 1's fix, 7 skipped, the extra one the designed `workers = 2` skip); `R CMD check --no-tests` 0 errors, warnings and notes on both; `/code-check branch` 3 rounds, ended clean (`review-verdict.md`).
- Commits: c794a883, 891d6c77, 7b30be0c, ee8108cb.
- The headless run stopped on its budget here; a second session (2026-12-02 local) ran `/planning-archive` and `/gh-pr-push`.

### Resume into a fresh session

### Resume

```
Continue fresh#320 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `320-backlog-move-3-frs-habitat-job-plumbing`,
parked 2026-12-02 by `/planning-init fresh#320 park review`, branched from origin/main at 59fa3af.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[320-backlog-move-3-frs-habitat-job-plumbing]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-320 320-backlog-move-3-frs-habitat-job-plumbing and cd there
git checkout 320-backlog-move-3-frs-habitat-job-plumbing   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- planning/active/task_plan.md planning/active/findings.md planning/backlog.md   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- planning/archive/2026-11-issue-318-watershed-group-keying/README.md R/utils.R R/frs_habitat.R R/frs_break.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- R/frs_feature_find.R R/frs_feature_index.R R/frs_barriers_minimal.R R/frs_db_conn.R R/frs_db_query.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- R/frs_network_features.R R/frs_stream_fetch.R R/frs_lake_fetch.R R/frs_wetland_fetch.R R/frs_habitat_overlay.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- tests/testthat/helper-db.R tests/testthat/helper-test_names.R tests/testthat/test-test_table_names.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- tests/testthat/setup-run_namespace.R tests/testthat/test-frs_fwapg_conn.R tests/testthat/test-frs_habitat_schema.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- tests/testthat/test-frs_db_conn.R tests/testthat/test-frs_db_query.R tests/testthat/test-frs_network_features-live.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- tests/testthat/test-frs_network_features-local.R tests/testthat/test-frs_network_features.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- tests/testthat/test-frs_habitat.R vignettes/subbasin-query.Rmd.orig vignettes/subbasin-query.Rmd   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- vignettes/figure/plot-subbasin-1.png data-raw/point_snap_tie_sweep.R data-raw/network_features_answer_pairs.R   # plan files that moved on main since the park
git diff --name-only 59fa3af28b1f37bd11f8b5d3ca4b2228cddbb90e origin/main -- data-raw/network_features_exists.R CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/320 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
