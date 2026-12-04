# Progress — Backlog move 11: vignettes on fresh's own outputs (#356)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `356-backlog-move-11-vignettes-on-fresh-s-own` off origin/main
- Scaffolded PWF baseline from issue #356 with the drafted phases
- Next: parked 2026-12-03; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#356 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `356-backlog-move-11-vignettes-on-fresh-s-own`,
parked 2026-12-04 by `/planning-init fresh#356 park review`, branched from origin/main at e3186ad.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[356-backlog-move-11-vignettes-on-fresh-s-own]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-356 356-backlog-move-11-vignettes-on-fresh-s-own and cd there
git checkout 356-backlog-move-11-vignettes-on-fresh-s-own   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- .Rbuildignore CLAUDE.md NEWS.md R/frs_channel_width.R R/frs_db_conn.R R/frs_habitat.R R/frs_habitat_predicates.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- R/frs_break.R R/frs_habitat_classify.R R/utils.R R/frs_network.R R/frs_classify.R R/frs_watershed_split.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- man/frs_channel_width.Rd man/frs_db_conn.Rd data-raw/bcfishpass_crossings.R data-raw/bcfishpass_falls.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- data-raw/example_byman_ailport.R data-raw/vignette_habitat_pipeline.R data-raw/vignette_subbasin_query.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- data-raw/vignette_fwa_network_query.R data-raw/pipeline_wsg.R data-raw/logs/channel_width_317/summary.csv docker/load.sh   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- inst/extdata/falls.csv inst/extdata/crossings.csv inst/extdata/parameters_habitat_rules.yaml inst/extdata/byman_ailport.rds   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- inst/extdata/byman_ailport_aoi.gpkg inst/extdata/byman_ailport_subbasins.rds   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- inst/extdata/byman_ailport_subbasins_no_aoi.rds inst/extdata/byman_ailport_habitat.rds inst/extdata/subbasin_data.rds   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- inst/extdata/fwa_network_query.rds research/fwapg_channel_width.md tests/testthat/test-frs_db_conn.R   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- vignettes/fwa-network-query.Rmd vignettes/fwa-network-query.Rmd.orig vignettes/subbasin-query.Rmd   # plan files that moved on main since the park
git diff --name-only e3186ad7f64586b60c3a9c597667301c65debd5c origin/main -- vignettes/subbasin-query.Rmd.orig vignettes/habitat-pipeline.Rmd vignettes/references.bib vignettes/figure/   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/356 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-04 or later (UTC) holds my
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

## Phase 1, 2026-12-04

- Gate answers 1 (a), 2 (a), 3 (a) read from #356 (OWNER); members check all `FREE`; main had not moved since the park.
- Completed 1a-1f: producer scripts on `frs_db_conn()` (2bb5fbba); `frs_channel_width()` parity paragraph (e10bb17f); vignettes on fresh's own habitat, crossings and falls, data-raw pattern, citations, NEWS (52b39a02); lint and ordering fixes (e07d6e00, 9a3ddaaf); code-check rounds 1-5 (e17a3413, c1ad265a, 8def5447). Follow-up filed: #362 (`frs_habitat_species()` lake rule). #342's body records decision 3.
- Done-when output, 2026-12-04:
  - 1a: `git grep -n -i -e tunnel -e 'PGPORT=' -- 'data-raw/*.R' vignettes/` lists only `data-raw/network_features_answer_pairs.R:19` (`FRESH_PGPORT`); `git grep -n 63333 -- 'data-raw/*.R' vignettes/ R/` empty.
  - 1b: `git grep -n "Lake rearing uses channel width" -- vignettes/` empty; "channel width threshold" / "recover" in habitat-pipeline.Rmd: none; the Rd has no "per-segment", "per segment" or "midpoint", and names `fwa_streams_watersheds_lut` and the per-watershed-group maximum.
  - 1c: `git grep -n -E 'bcfishpass\.(streams_|crossings|falls)' -- vignettes/ data-raw/example_byman_ailport.R 'data-raw/vignette_*.R'` empty.
  - 1e: layer-by-citation list in `findings.md`.
  - 1f: `tar tzf fresh_0.60.0.tar.gz | grep -c Rmd.orig` is 0.
- Validation: `devtools::test()` against the local fwapg: 3,219 passed, 0 failed, 0 errors, 8 skips (bcfishpass schema absent, no migration trial, mirai daemons). `devtools::check(--no-tests)`: 0 errors, 0 warnings, 1 note (future file timestamps); vignettes rebuilt and examples ran. `pkgdown::check_pkgdown()`: no problems. lintr: new lints are hanging-indent continuations in the package's prevailing style; new semicolons and long lines fixed. link: `R/` changes roxygen only; `falls.csv` / `crossings.csv` md5s unchanged, so link's suite was not run. Every data script reruns "unchanged".
- `/code-check branch`: 5 rounds, ended by enumeration (round 3 found drift inside round 1's fixed block; the 8 shown code blocks all match their scripts). Verdict at 8def5447.
- Next: archive, PR.
