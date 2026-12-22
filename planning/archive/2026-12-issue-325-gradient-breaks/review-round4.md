# Code-check round 4: closing enumeration

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 headings under `## Mechanisms`, and "Documentation Staleness"; 24 other headings not read.
- code-check-r.md: "`on.exit()` at a script's top level never fires" and "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; 134 not read.
- code-check-spatial.md: "FWA main flow is not edge type 1000 alone"; 100 not read.
- code-check-shell.md: index only; 77 not read.

index, diff and changed files read from file

## Enumeration

35 rows. Line numbers are at 4610a520.

| where | claim | what decides it | verdict |
|---|---|---|---|
| CLAUDE.md:222 | the worker test probes a daemon for the newest function or argument the job body needs, and skips without it | both probes: a function in test-frs_habitat_schema.R, an argument in test-habitat_exits_85.R:155; it skipped under `load_all()` here | holds |
| R/frs_break.R:3, 24; man/frs_break_find.Rd:85, 40; man/frs_break.Rd:40 | a gradient at each sampled vertex, over the `distance` m above it | `vertex_grades` CTE, both builders | holds |
| R/frs_break.R:46; man/frs_break_find.Rd:67 | the exit is the first sampled vertex above the run that is not steep; steep is above `threshold`, or in any class | `exits` CTE in `.frs_break_exit_sql()` | holds |
| R/frs_break.R:135 | computes gradient at each sampled FWA vertex over a `distance` metre window | `.frs_break_find_attribute()` | holds |
| R/frs_break.R:165 | `exits` adds a row at the first sampled vertex above each run | `exits` CTE and its UNION ALL | holds |
| R/frs_break.R:279 | class mode grades each sampled vertex and groups consecutive ones of one class | `.frs_break_find_multiclass()` | holds |
| R/frs_break.R:416 | one exit per run, whatever classes it holds | `.frs_break_exit_sql()` | holds |
| R/frs_break.R:682; man/frs_break_apply.Rd:83 | break where gradient > 8 %, each sampled vertex over the 100 m above it | example call; threshold mode is `gradient > threshold` | holds |
| R/frs_habitat.R:174-175; man/frs_habitat.Rd:211 | default FALSE: gradient then splits the network only where a class begins | class mode writes each island's lowest measure and drops class 0 | holds |
| data-raw/break_exits_85.R:8 | `breaks` records segments, and segments under 5 m, before and after splitting | `segments_*` and `under_5m_*` columns of breaks_BULK.csv and breaks_SKGT.csv | holds |
| data-raw/break_exits_85.R:24 | each mode writes its CSVs to the log folder, whose README lists them | the script's `write.csv()` calls against the README's rows | holds |
| data-raw/break_exits_85.R:39-41 | the finalizer drops the run's tables at the end and on an error; `on.exit()` does nothing at top level; a killed run leaves them | ran the script's own block three ways: normal end left 0 tables, `stop()` left 0, SIGKILL left 2 (dropped after) | holds |
| data-raw/logs/break_exits_85/README.md:7 | breaks_<GROUP>.csv's columns; the Bulkley run shared the database with other tests for part of its time | CSV header; the Bulkley CSVs were written 09:27 and 09:33, link's database tests ran until 09:26 | holds |
| data-raw/pipeline_wsg.R:273, 295 | `frs_break_find` computes a gradient per (sampled) vertex, in the database | `vertex_grades` CTE | holds |
| data-raw/test_streamline.R:7 | 15 segments, 6.5 km, max gradient 21 % | queried blue line 360808793: 15 segments, 6,479 m, 0.214 | holds |
| data-raw/vignette_habitat_pipeline.R:128-129 | a gradient barrier is where the gradient over the next 100 m upstream is 15 % or more | `frs_habitat_access()` runs threshold mode, `gradient > threshold` | **wrong**, finding 1 |
| vignettes/habitat-pipeline.Rmd:178 | `frs_habitat_access()` finds where the gradient over the next 100 m upstream exceeds the threshold | same code | holds |
| tests/testthat/test-frs_break.R:652, 694 | gradient at each sampled vertex, over the 100 m upstream of it | `vertex_grades` CTE | holds |
| F1, F2 copies | no copy still says every vertex is graded, or names the wrong function, window or interval | grep over R/, man/, CLAUDE.md, research/, vignettes/, README.md, tests/, data-raw/; `devtools::document()` in a worktree changed no file | holds, except finding 1's sentence |
| F3 copies | no copy of the old comparison with bcfishpass | same grep | holds |
| F4 copies | no copy says the tables go however the script ends | same grep | holds |
| F5 copies | no copy of the old column or file-name descriptions | same grep | holds |
| F6, planning/active/findings.md:163 | 43 segments with a 15 % barrier within 1 m above the start, none at or below it, and an exit further up; one (360783547) has no other split between | re-queried in BULK: 43, 1, 360783547 | holds |
| F7 copies | no copy says the probe is for a function only | grep; test-frs_habitat_schema.R:61-62 agrees | holds |
| code did not move | R/, tests/ and data-raw/ scripts changed in comments only since ddcade12; R/ also since 10caecbf | `git diff`, comment lines removed: empty | holds |
| planning/active/progress.md, phase 1 entry: work | 1a to 1g; #257 closed and split into #391, #392, #393 on the gradient track | task_plan.md boxes; issue states and labels read from GitHub | holds |
| same: changes from the plan | whole-run time measured on Burton Creek, finder and splitter on Bulkley; link's reach lists two functions reached from a `data-raw/` script | time_BURTON.csv, breaks_BULK.csv, link_reach.txt; link's compare_adms.R:236, 268 | holds |
| same: commits | eight work commits, then e517c1df and ddcade12 | `git log`: all ten exist and are described rightly; 4610a520 holds the entry itself | holds |
| planning/active/findings.md, "The tests bite" | 49 tests, control 217 passed, 0 skipped; ten defects and the tests each fails | the eleven saved mutation results | holds |
| findings.md:156 on, reach | 144 and 146 functions; five changed, two new; only link's `data-raw/` calls `frs_habitat()` | link_reach.txt; grep of link | holds |
| findings.md, link's call | 12,698 and 17,110 rows, 0 differing | link_call_SKGT.csv | holds |
| findings.md, link's suite | 106 files, 1,795 tests, 0 failing, 0 differing, 10 skipped on both sides | link_suite.txt | holds |
| findings.md:159 | side by side, three tile tests failed on both sides; one side at a time, all 24 pass | saved per-test results: three failed on main, two on the branch; 24 of 24 on each alone | **wrong**, finding 2 |
| findings.md:164 | a four-species Bulkley run had not finished after about 6 minutes, in the connectivity step | no saved log decides it | not contradicted, not re-run |
| planning/active/task_plan.md:11 | the plan was not approved in the planning pane; the questions were answered as below | the sentence is now complete; the answers follow it | holds as written |

Tests, from a detached worktree at 4610a520: `frs_break$|baseline_85|habitat_exits|persist_barriers` gave 215 passed, 0 failed, 1 skipped (the parallel-worker test, which needs an installed build).

One read of the whole branch's code (R/, tests/, data-raw/) found no defect. Added lines were searched for home paths, host names, addresses, ports and local env files: none found.

## Findings

- **[severity: fragile]** data-raw/vignette_habitat_pipeline.R:128-129: the comment, reworded by round 3's fix, says a barrier is where the gradient is "15% or more". The script calls `frs_habitat_access(threshold = )`, whose SQL is `gradient > threshold`, so exactly 15 % is not a barrier. The vignette it feeds says "exceeds", which is right. Reproduced in BULK: 178 sampled vertices are at exactly 0.15, and 99 break positions found by class mode (`>=`) at 0.15 are not found by threshold mode. The vignette's own area has 3 such vertices and gives the same 274 breaks either way, so its bundle is unaffected. The message at line 139 of the same script ("gradient >= ") says the same wrong thing; it is older than this branch.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/active/findings.md:159: "run side by side, three of them failed on both sides" is wrong for the branch side. The saved results show three failing on main (one in test-lnk_tiles_build.R, two in test-lnk_tiles_diff.R) and two on the branch: "change tiles refuse two networks or two accesses (live)" passed there. The conclusion stands: all 24 pass on each side when run alone.
  - **Rule:** none
