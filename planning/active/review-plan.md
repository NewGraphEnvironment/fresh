# Plan review — Backlog sweep 2026-11-28 (#338)

Blockers raised: 0
Owner forks: 3

A `Plan` agent reviewed the parked plan on 2026-12-03, starting 21:44Z. It read the plan against #338, every member's body and comments, and the code at `origin/main` 70ac023. Each finding below was probed before being folded in. All 22 are folded in; none is declined.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Gap | batch 11 misses the man pages its docs options edit | confirmed (`man/frs_habitat_overlay.Rd:99`); added `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd` |
| 2 | Gap | batch 11 misses the SQL baseline that #351 option 2 re-freezes | confirmed; added `tests/testthat/fixtures/sql_baseline_323.rds` and `tests/testthat/helper-sql_baseline_323.R` |
| 3 | Gap | #349's `na.strings` option edits read sites outside batch 11, one in move 11's vignettes | confirmed (`R/frs_habitat_classify.R:197,202`, `R/frs_cluster.R:118`, `vignettes/habitat-pipeline.Rmd:74`); added both R files, and the option now leaves the vignette's `read.csv()` to move 11 |
| 4 | Gap | #329's export option edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml` | folded: the gate now files the export as its own issue if wanted, so the Touches stay true |
| 5 | Gap | batch 13 has no log directory, and misses `test-frs_migration_trial.R` | confirmed (`:304,308` key on `include_disconnected`); added both |
| 6 | Gap | batch 14 records a before/after with no `data-raw/` script | added a new `data-raw/fwapg_move_335.R` |
| 7 | Gap | the narrowed name for move 5 was verb-first, and the existing audit is `habitat_audit_293.R` | confirmed (`data-raw/habitat_audit_293.R`, `persist_audit_282.R`); now a new `data-raw/id_segment_audit_300.R` and `data-raw/habitat_audit_293.R`; a build step comments on #322 |
| 8 | Assumption | #330 was not found in #323's review and link does not call it | confirmed (#330's body: "Found by the plan review of #319"); prose corrected in the patch and umbrella |
| 9 | Ordering | the top-ranked move waited on move 5 for one `CLAUDE.md` sentence that is already true | confirmed (`CLAUDE.md:28`); `CLAUDE.md` dropped from batch 10; move 9 free in lane C; move 8's added wait removed |
| 10 | Ordering | move 12 waits on the heaviest open move for one example | owner fork; under Open decisions, default kept |
| 11 | Ordering | moves 12 and 13 share one `docker/` stack | folded: batch 13 says its scratch build sets its own `FRESH_DB_DATA`, `FRESH_DB_PORT` and container names |
| 12 | Ordering | move 11's re-knit predates moves 5, 8 and 10 | folded: batch 12 says so |
| 13 | Acceptance | "three read crossings or falls", "two vignette sources" | confirmed wrong; now "two read crossings or falls" and "three vignette files" |
| 14 | Acceptance | Order row 11's gate cell omits #349 | added |
| 15 | Acceptance | move 13's waiting condition named no checkable thing | now "merged to fwapg's `newgraph` branch" |
| 16 | Scope | move 13's "run now" option sits behind its own wait; #304's third ask unmentioned | owner fork; under Open decisions; #304's third ask addressed in batch 14 |
| 17 | Scope | `frs_db_conn()`'s published example passes the same one-machine port | confirmed (`R/frs_db_conn.R:89`); owner fork; folded into batch 12 by default and asked under Open decisions |
| 18 | Gap | move 11's If-we-do-it assumed #345's option 2 | made neutral |
| 19 | Ordering | the branch is never brought up to date with `main` | Phase 1 opens with `git merge origin/main` (a merge, not a rebase, to keep cited SHAs) and a patch re-check |
| 20 | Ordering | the patch went in before step 5's re-list; `/code-check` ran after the push | swapped; `/code-check` now runs on the staged file before step 8's commit |
| 21 | Acceptance | the expected `lanes` pairs were miscounted; closure comments go to a public repo | the phase names the four pairs; closure comments are scanned before posting |
| 22 | Acceptance | wrong `docker/load.sh` line range in findings | confirmed; now `135-152`, `make all` at 150 |

After folding in, `lanes` prints four `CLASH` pairs, each with a wait (5/8, 5/10, 5/12, 8/12), and `free` names moves 5, 9 and 11. `unplaced` over the frozen set prints only #338. The patch reproduces the draft and passes `git apply --check`. `public_leak_scan` is clean on the draft and these notes.

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/active/backlog_draft.patch
planning/backlog.md
.Rbuildignore
