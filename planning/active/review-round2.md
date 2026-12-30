# Code check, round 2: Backlog sweep 2026-12-30 (#427)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: 4 of 142 headings, the first about 40 lines of each: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "A CTE used once can re-run for every outer row". 138 not read.
- `code-check-shell.md`: 4 of 79 headings, the first about 25 lines of each: "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A verification command can be shadowed by a shell function or alias", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". 75 not read.
- `code-check-spatial.md`: 4 of 103 headings: "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "FWA `upstream_route_measure` misses the next segment's start". 99 not read.
- `code-check.md`: 15 of 39 headings: the prose of all 14 under `## Mechanisms` (table rows skipped), and "Documentation Staleness". 24 not read.
- Index, diff and changed files read from file.

## Claims

Database rows were taken again on a local fwapg, read only, session temp tables aside. bcfishpass was read at its `main`, commit ff36d9f4. The guard #428 proposes was put into a scratch copy of the package and run there.

### Batch 29, `planning/backlog.md`

| claim | source | verdict |
|---|---|---|
| verified 2026-10-28; "not read, only probed"; "in a synthetic fixture rather than in production" | `research/fwa_upstream_predicate.md` | held |
| two sentences of the file are wrong | the file read whole against both bodies: no third one found | held |
| same two codes on two lines: FALSE in the 8-argument call, TRUE in the 4-argument form | run | held |
| 3,754 segments, 35 groups, 3,456 of edge type 1450, all but 3 off the main line | counted; no segment has the bare code `999`, so none is a placeholder | held |
| 10 m is `confluence_m`'s default | `R/frs_cluster.R:146` | held |
| the 7 groups, `999` left out | counted by code order on rows with a local code: the same 7 | held |
| the statement can count that river's spawning, only where its row has a local code | `frs_cluster()` run with and without the local code: kept, removed | held |
| several groups widen it | run: a cluster in one group is kept by spawning in another | held |
| `100` at 0 m kept; at 1,000 m or on `100.300000` removed | run, `upstream` and `both`, modelled and known spawning | held |
| `999.1` on both codes returns TRUE | run | held |
| the 4-, 10- and 11-argument forms, and what the 11-argument one does where the first segment's codes differ | the installed bodies | held |
| the 4-argument form accepts an equal local code; a missing one is NULL there and TRUE in the longer form | run | held |
| `CLAUDE.md`'s note and the `.frs_stream_guards()` comment hold for some forms and codes only | both `fwa_upstream` and `fwa_downstream` bodies | held |
| those are the only two copies of that statement | searched by claim and by token over `R/`, `man/`, `tests/`, `vignettes/`, `research/`, `data-raw/`, `README.md`, `NEWS.md`, `CLAUDE.md` | held |
| `frs_barriers_minimal()` passes `include_equivalents` and `tolerance` | `R/frs_barriers_minimal.R:125-132` | held |
| no `.bkt_seg()` fixture relied on the first sentence; none of its 144 calls puts a second blue line on the default code (the sentence reworded after the plan review) | parsed: 144 calls in 5 files, 108 on the default blue line and code, 3 more on the default blue line with another code, and no other blue line on the default code; the fixture writes both codes alike, and no later UPDATE moves a code or a line | held |
| other fixtures are built another way | `.nr_seg()` in `helper-near_river.R`, inline inserts | held |
| `data-raw/fwa_downstream_counts_399.R` reads only, saves the body, logs to its own folder | the script and its log folder | held |
| each "Done when" item can be met, and none contradicts another or #423's tasks | the research check flags by age alone (60 days), so a new date clears it; the new log folder is not ignored by git; `R/utils.R`'s block is `@noRd`, so no help page changes; `data-raw/` and `research/` are already in `.Rbuildignore` | held |
| Touches holds every file the work must edit | the searches above; no test pins the comment or the note | held |

### Batch 28's changed sentences, and #420

| claim | source | verdict |
|---|---|---|
| `data-raw/near_river_load.R` exists; the two new subfolders can be made | `nr_out_dir()` creates nested folders; not ignored by git | held |
| both scripts name their stamp alike, so one folder would lose one | `near_river_check.R` and `near_river_measure_check.R`: `<group>_stamp.txt` in each, from `NR259_OUT` and `NR262_OUT` | held |
| merged with PR #426 on 2026-12-29: helper, stop, output folders, count | the pull request; both scripts, the drop between the two walks included | held |
| link#687 says to keep the old load aside | its body: rename the table aside, the owner's decision | held |
| left: both checks on the new load, then #420's close | #420, "Where it stands" and the gate answer | held |
| batch 28 and #420 send a session one way | read together: no conflict | held |

### Verified paragraph, both Moves rows, Order row, singles list, older text

| claim | source | verdict |
|---|---|---|
| 15 open issues, #423 the one unplaced | 16 open now, #428 filed since; `unplaced` names #427 and #428 | held |
| move 13's, move 22's and the #265 single's waits are open | link#687 and fwapg#36 read here; move 13's fwapg issue not read again | held for two, not re-checked for move 13 |
| move 22 waits on link#687 alone | `issuewaits` prints it; `prwaits` prints nothing | held |
| move 23 open, lane A, free | `free`, `next`, `lanes` (`FREE` for all three pairs) | held |
| Order 29's reason | as batch 29 | held |
| tracks and singles | the issues' labels; the `## Singles` list is untouched | held |
| no older text is made false: the lanes paragraph, the tracks paragraph, the notes on how to use the file, batch 28's Order row | read | held |

### #428

| claim | source | verdict |
|---|---|---|
| the problem paragraph and the table | the statement, the bodies, and the runs above | held |
| the counts; 7 groups; `999` sorts above too | as batch 29 | held |
| in one stored build only LFRA had such spawning, for four species, and the ordinary check already finds spawning above all 19 | every species table of a stored default build, grayling, kokanee, rainbow and westslope cutthroat included: LFRA alone, 19 segments for each of the four, 19 of 19 found by the ordinary check | held |
| the step is part of the rule fresh follows for parity with bcfishpass | its habitat queries for bull trout, chinook, coho, steelhead and westslope cutthroat hold the same expression and the same 10 m; the ones for chum, pink and sockeye do not. Each of the five also limits the spawning to one watershed group | true for one group and those species: finding 1 |
| the guard reaches both directions in one edit | run through all four callers (`upstream` and `both`, modelled and known spawning): the first row becomes removed, the other rows and a true parent-stream case are unchanged | held |
| the statement is frozen in `test-sql_baseline_323.R` | with the guard that test fails on 5 of its records, and no test of `test-frs_cluster.R` or `test-frs_connectivity_wsg.R` does; `sql_baseline_85.rds` does not hold it | held |
| the task list covers what the guard changes | finding 2 | false |
| not covered: a side line whose code has several labels | `subpath(wscode, 0, -1)` | held |
| the filed text is the plan's | compared with the draft: the same | held |

### #423's added section, `findings.md` and the edit script

| claim | source | verdict |
|---|---|---|
| move 23, batch 29; the counts; #428 has the fix | the file, the runs above | held |
| none of the 144 calls puts two blue lines on one code | parsed over every code, and each fixture built from two helpers read | held |
| `findings.md`: the same expression in five of bcfishpass's queries, and the five species named | the queries | held |
| `findings.md`: 7 of 64 frozen strings hold the step | the fixture | held |
| `backlog_edits.py` makes the committed file and refuses a second run | run on `origin/main`'s copy: byte for byte; exit 1 | held |
| each open move ticks; the issue bodies agree with the file | `tick` on copies for moves 13, 22 and 23; `umbrellacheck` prints nothing for 22 and 23 | held |

No credential, host name or home path was found in the added text.

## Findings

- **[severity: fragile]** issue #428, "Proposed", first task (text at `planning/active/task_plan.md:89`) — The task asks for a decision between a guard and "keep the rule as it is" on the ground of parity with bcfishpass, and leaves out that the parity stops at one watershed group. All five bcfishpass queries that hold the step end `AND st.watershed_group_code = :'wsg'`, so a rearing cluster there can never be kept by spawning in another group. fresh's check has no such filter: run on temp tables, a cluster on `100` from 0 m in one group is kept by spawning on `900.100000` in another. `frs_cluster()`'s own examples pass a shared `fresh.streams`, where that case arises. #428 does say that a table of several groups widens the fault, but not that this part is fresh's own and not bcfishpass's. A session that keeps the rule "for parity" would keep behaviour bcfishpass does not have. The step also has no counterpart in bcfishpass's sockeye query, while `inst/extdata/parameters_fresh.csv` clusters sockeye. Say in the task that bcfishpass holds the step for the five species and only within one group.
  - **Rule:** none
- **[severity: fragile]** issue #428, "Proposed" (text at `planning/active/task_plan.md:90-93`) — The task list leaves out text that the guard makes false. `research/fwa_upstream_predicate.md` tells a fixture's author that the step "will validate clusters from unrelated rivers", and move 23 rewrites that same section to say which groups the step can reach another river in, naming #428 as the fix still to come. The comment at `tests/testthat/test-frs_connectivity_wsg.R:106-109` says the same of a one-label code, and the notes at `:404` and in `tests/testthat/test-frs_cluster.R` (above the `connect_extra` tests) rest on it. With the guard in, none of it holds, and nothing fails to say so: both test files stay green. A session that works the list as written ends with a research file that is wrong again on the point #423 is being done to correct. Add a task: correct that section of the research file, its row in `research/README.md` if it repeats it, and those test comments.
  - **Rule:** code-check.md "Documentation Staleness"

Neither finding is in `planning/backlog.md`, and neither changes a line of batch 28 or 29. The reworded sentence of batch 29 is not hit.
