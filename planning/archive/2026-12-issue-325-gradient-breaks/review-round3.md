# Code check, round 3, enumeration (#325, branch at ddcade12 against e7efe4a9)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: all 14 H3 under `## Mechanisms`, plus "Documentation Staleness"; 20 H3 not read.
- `code-check-r.md`: "`on.exit()` at a script's top level never fires"; the other 135 not read (one of them, "A `data-raw/` script must load the source tree, not the installed package", by heading only).
- `code-check-spatial.md`: "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", and "A name is not a key: `GNIS_NAME` matches features all over BC" (in part); the other 97 not read.
- `code-check-shell.md`: none of its 77 read.

index, diff and changed files read from file

## Enumeration

212 sentences or claims checked in the lines this branch added outside `planning/`: 202 hold, 10 wrong. A sentence with two facts has two rows; a table row is one; headings, code and pure usage lines have none. `man/*.Rd` agrees with the roxygen, so a wrong roxygen row is wrong in its page too.

| file:line | claim | what decides it | verdict |
|---|---|---|---|
| CLAUDE.md:222 | a worker test probes a daemon for the newest function the job body needs | `test-habitat_exits_85.R:150` probes an argument (`breaks_gradient_exits` in `formals()`); only the two in `test-frs_habitat_schema.R` probe a function | **wrong** (F7) |
| CLAUDE.md:222 | an older install fails on an unknown argument | job body passes `exits =`; main's `frs_break_find()` has no such formal | holds |
| CLAUDE.md:327 | gradient at each sampled vertex over the 100 m upstream; one class = island | `vertex_grades` and `islands` in R/frs_break.R | holds |
| CLAUDE.md:327 | break = lowest measure, the downstream end a fish meets first | `min(downstream_route_measure)`; measures rise upstream | holds |
| CLAUDE.md:327 | bcfishpass's rule, and the default | ran its query and fresh's with its eight classes: 0 of its breaks missing from fresh's, BULK and SKGT | holds |
| CLAUDE.md:328 | `exits = TRUE` also writes the first sampled vertex above a run | `.frs_break_exit_sql()`; line 360859397 | holds |
| CLAUDE.md:328 | a run may hold several islands; a class change is already a break | `lag() <> grade_class`; test on line 360653677 | holds |
| CLAUDE.md:328 | a run reaching the last sampled vertex has no exit | exit needs a class 0 vertex above; line 360510143 | holds |
| CLAUDE.md:329 | label `gradient_exit`, class 0 | exit SQL, `col_class` | holds |
| CLAUDE.md:329 | `frs_habitat_classify()` never blocks on it | label filter run on the four labels at 0.15 and 0.25: not listed (it is only if a caller names it in `label_block`) | holds |
| CLAUDE.md:329 | `.frs_persist_barriers()` never writes it | `label IS DISTINCT FROM 'gradient_exit'`, R/utils.R | holds |
| CLAUDE.md:329 | `frs_classify()`, `frs_break_validate()`, `frs_barriers_minimal()` read every row as a barrier | no label test in any of the three | holds |
| CLAUDE.md:330 | an exit can take access away, never add it; no split within 1 m of an end | a piece's start is never below its parent's; 0 pieces gained in all four habitat CSVs | holds |
| CLAUDE.md:331 | `frs_break_find()` and `frs_break()` defaults frozen because link reads the finder's output | test and fixture; link's `.lnk_pipeline_prep_gradient()` | holds |
| CLAUDE.md:331 | label update and `to_barriers` insert skip exits in every run, dropping nothing when off | both statements; no other source of the label | holds |
| CLAUDE.md:331 | counts are in research/gradient_breaks.md | file | holds |
| CLAUDE.md:403 | default reporter words a failure differently in a shell and under an agent | ran both: `── Failure` against `FAILURE:` | holds |
| CLAUDE.md:404 | `reporter = "check"` with the grep shows the detail | ran: `── Failure`, `── Error` | holds |
| R/frs_break.R:3 | gradient at each sampled vertex, over `distance` upstream, islands | SQL | holds |
| R/frs_break.R:5 | a break at each island's downstream end | SQL | holds |
| R/frs_break.R:6 | `exits` marks where the stream is gentle again upstream | exit SQL | holds |
| R/frs_break.R:21 | threshold: gradients that exceed it, break at the downstream end | threshold mode uses `>` | holds |
| R/frs_break.R:37 | `FALSE` samples side channels too | `blk_where` is empty when FALSE | holds |
| R/frs_break.R:37 | only the nine edge types are sampled either way | `edge_type IN (...)` is unconditional, same nine | holds |
| R/frs_break.R:41 | `exits` writes a break at the upstream end of each steep run | exit SQL | holds |
| R/frs_break.R:43 | default FALSE matches bcfishpass, which records none | its query drops class 0 | holds |
| R/frs_break.R:45 | a run is consecutive steep vertices, above `threshold` or in any class | `steep` predicates | holds |
| R/frs_break.R:46 | its exit is the first vertex upstream of it that is not steep | the first *sampled* one; a lake's vertices are gentle, nearer, and skipped | **wrong** (F1) |
| R/frs_break.R:47 | several classes, one exit | oracle and test | holds |
| R/frs_break.R:48 | none when the run reaches the last measured vertex, or no island meets `min_length` | exit SQL; lines 360510143, 360530685 | holds |
| R/frs_break.R:52 | exit row's label and class | exit SQL | holds |
| R/frs_break.R:53 | a place to split, not a barrier; the classifier never blocks on one | as CLAUDE.md:329 | holds |
| R/frs_break.R:55 | three readers treat every row as a barrier; filter first | as CLAUDE.md:329 | holds |
| R/frs_break.R:95 | example: break above each steep run as well | signature and `exits = TRUE` | holds |
| R/frs_break.R:138 | one barrier at the entry (downstream end) of each class island | SQL | holds |
| R/frs_break.R:164 | FALSE samples side channels too | `blk_where` | holds |
| R/frs_break.R:165 | a row at the first vertex above each run | as line 46 | **wrong** (F1) |
| R/frs_break.R:166 | FALSE leaves the statement as it was | frozen baseline passes | holds |
| R/frs_break.R:410 | two pieces: CTEs after `islands`, rows for the final select | both callers' `sprintf()` | holds |
| R/frs_break.R:411 | empty when FALSE, so the default statement is unchanged | code; baseline test | holds |
| R/frs_break.R:415 | an exit belongs to a run: first vertex above it that is not steep | `from` holds only sampled vertices, so right for this helper's input | holds |
| R/frs_break.R:416 | exit kept when any island meets `min_len`; test is one such island between | SQL; lines 360847313, 360530685 | holds |
| R/frs_break.R:419 | grouped by measure, steep if any there is; no exit shares a position with an entry | `GROUP BY` with `bool_or`; live test | holds |
| R/frs_break.R:423 | the five `@param` descriptions | both callers' arguments | holds |
| R/frs_break.R:429 | returns strings `cte` and `rows` | code | holds |
| R/frs_break.R:682 | "each vertex, over the 100 m above it" | only the sampled ones | **wrong** (F1) |
| R/frs_habitat.R:170 | also split where gentle again, so that water is classified on its own gradient | `exits` passed; gradient recomputed after the split | holds |
| R/frs_habitat.R:173 | steep = at or above the lowest gradient the job breaks at | class mode is `>=` on the lowest class | holds |
| R/frs_habitat.R:174 | default: segments break only where a gradient class begins, as bcfishpass's do | `break_sources` also split; bcfishpass breaks at its models' minimal barriers, observations, habitat endpoints and crossings | **wrong** (F3) |
| R/frs_habitat.R:177 | never blocks, never in `to_barriers` | as CLAUDE.md:329 | holds |
| R/frs_habitat.R:178 | so the run holds splits that table does not name | follows | holds |
| R/frs_habitat.R:179 | can change access in one case, the 1 m case | live test: every lost piece has an uncut barrier within 1 m | holds |
| R/frs_habitat.R:284 | example: split where steep water ends as well | argument and call | holds |
| R/frs_habitat.R:551 | adds a `gradient_NNNN` label from the class | UPDATE | holds |
| R/frs_habitat.R:551 | an exit keeps its label; `gradient_0000` would read as a 0 % barrier | filter parses it as 0 | holds |
| R/frs_habitat.R:1019 | access breaks come from the finder without exits; every row is a barrier | call has no `exits`; the function's own classifier use | holds |
| R/utils.R:2129 | `from` also holds exits when asked for | job body passes the same table | holds |
| R/utils.R:2129 | readers of `to` take every row as a barrier, so none is written | INSERT filter; link's override builder has no label test | holds |
| R/utils.R:2135 | `from` must carry `label` | INSERT names `label` | holds |
| R/utils.R:2208 | refuses anything but one TRUE or FALSE; returns NULL invisibly | code | holds |
| data-raw/break_exits_85.R:1 | counts, segments and habitat with the two arguments off and on | modes | holds |
| data-raw/break_exits_85.R:3 | the research note quotes these CSVs | every figure recomputed | holds |
| data-raw/break_exits_85.R:6 | link's four classes and its ten-class ladder | link's default classes and its ten-class configuration | holds |
| data-raw/break_exits_85.R:7 | records entries, exits, uncut exits, segments | columns | holds |
| data-raw/break_exits_85.R:8 | "new segments under 5 m" | `short()` counts every one; 103 of BULK's 32,472 are under 5 m before any split | **wrong** (F5) |
| data-raw/break_exits_85.R:9 | time off, on, on, off | loop order | holds |
| data-raw/break_exits_85.R:10 | checks against the oracle but for tied lines | `keep`, `tied` | holds |
| data-raw/break_exits_85.R:12 | `link`: two installed builds, compared both ways | code | holds |
| data-raw/break_exits_85.R:14 | `habitat`: one species at all four's gradients, so runs split alike | `all_breaks()`; segment counts equal in the four CSVs | holds |
| data-raw/break_exits_85.R:18 | `time`: Burton Creek's subtree, ADMS, off, on, on, off, twice | code; database: subtree is all ADMS and named Burton Creek | holds |
| data-raw/break_exits_85.R:21 | `slope`: length-weighted mean gradient | query | holds |
| data-raw/break_exits_85.R:24 | each writes `<mode>_<...>.csv` | `breaks` also writes `run_lengths_<GROUP>.csv`; `slope` writes `mean_gradient.csv`; `link` writes `link_call_<GROUP>.csv` | **wrong** (F5) |
| data-raw/break_exits_85.R:24 | connects with `frs_db_conn()` | code | holds |
| data-raw/break_exits_85.R:38 | drops this run's tables however the script ends | a killed run and one that stops in a failed transaction leave them; both reproduced | **wrong** (F4) |
| data-raw/break_exits_85.R:38 | `on.exit()` does nothing at top level; the finalizer runs when an error halts Rscript | ran: after `stop()`, no table left | holds |
| data-raw/break_exits_85.R:77 | `frs_break_apply()` lists columns by schema name, and a temp table's is `pg_temp_<n>` | `.frs_table_columns()` on a `pg_temp` table returned none | holds |
| data-raw/break_exits_85.R:112 | oracle over every line with no tie | code | holds |
| data-raw/break_exits_85.R:119 | a split is at a whole metre, over 1 m from both ends | `frs_break_apply()`; cut count equals the change in segments, four rows | holds |
| data-raw/break_exits_85.R:158 | a run is missed when no vertex in it is steep over 500 m | query | holds |
| data-raw/break_exits_85.R:160 | length from first vertex to exit; a run at the top is left out | query | holds |
| data-raw/break_exits_85.R:163 | no measure reaches 1e7 m | longest route is far shorter | holds |
| data-raw/break_exits_85.R:168 | entries and exits alternate by run | exit rule | holds |
| data-raw/break_exits_85.R:221 | every gradient the four species' job would break at | access, spawning and rearing maxima, as the job derives them | holds |
| data-raw/break_exits_85.R:289 | one pair first, against a cold cache | code | holds |
| data-raw/break_exits_85_lines.R:1 | lines chosen by property for the live tests | reran; same seven keys as the tests | holds |
| data-raw/break_exits_85_lines.R:3 | BULK main flow, link's four classes | code | holds |
| data-raw/break_exits_85_lines.R:3 | fewest sampled vertices, then lowest key | reran | holds |
| data-raw/break_exits_85_lines.R:6 | run from the root against fwapg | reran so | holds |
| data-raw/break_exits_85_lines.R:22 | stretches of a line the walk does not sample | query | holds |
| data-raw/break_exits_85_link_reach.R:1 | functions link can reach whose body or formals changed | code | holds |
| data-raw/break_exits_85_link_reach.R:2 | exported calls, `getFromNamespace()` internals, then everything those call | code | holds |
| data-raw/break_exits_85_link_reach.R:5 | usage | argument order | holds |
| data-raw/break_exits_85_link_reach.R:18 | one R process per library | code | holds |
| data-raw/logs/break_exits_85/README.md:3 | `R/` as at 10caecbf | `git diff 10caecbf HEAD -- R`: comment lines only | holds |
| data-raw/logs/break_exits_85/README.md:3 | local fwapg, 2026-12-22; read by the research note | logs, note | holds |
| data-raw/logs/break_exits_85/README.md:7 | what `breaks_<GROUP>.csv` holds | columns | holds |
| data-raw/logs/break_exits_85/README.md:7 | checked against the oracle but for one Bulkley line | `lines_tied` 1; rerun gave 1 | holds |
| data-raw/logs/break_exits_85/README.md:8 | `run_lengths`: runs that end, missed by 500 m | columns | holds |
| data-raw/logs/break_exits_85/README.md:9 | `habitat`: four species side by side, no elapsed time | no time column | holds |
| data-raw/logs/break_exits_85/README.md:10 | `time_BURTON.csv` | file: eight rows, four each way | holds |
| data-raw/logs/break_exits_85/README.md:11 | `mean_gradient.csv` | file: BULK 0.149, SKGT 0.429 | holds |
| data-raw/logs/break_exits_85/README.md:12 | `link_call_SKGT.csv`: rows that differ each way | 0 and 0 | holds |
| data-raw/logs/break_exits_85/README.md:13 | `link_reach.txt` | file: five changed, two new | holds |
| data-raw/logs/break_exits_85/README.md:14 | `link_suite.txt` from `link_tests.R run`, test by test | script has `run` and `compare`; file | holds |
| data-raw/logs/break_exits_85/README.md:15 | `tests.txt`: own suite, worker tests from an installed build | file | holds |
| data-raw/sql_baseline_85.R:1 | freezes SQL before any edit under R/ | fixture's commit 22074338 precedes the first R/ commit | holds |
| data-raw/sql_baseline_85.R:6 | script and test share the helper | both source it | holds |
| data-raw/sql_baseline_85.R:8 | the list of recorded calls | helper: six records, as listed | holds |
| data-raw/sql_baseline_85.R:12 | run from the root on the commit to freeze | code | holds |
| data-raw/sql_baseline_85.R:14 | R/ at e7efe4a9, fresh 0.61.3 | DESCRIPTION at that commit | holds |
| research/README.md:16 | what the note covers | note's sections | holds |
| research/gradient_breaks.md:3 | date, issues, producer | issues exist; #257 closed, #391 to #393 open | holds |
| research/gradient_breaks.md:5 | default records where an island starts; `exits` where it is gentle again | code | holds |
| research/gradient_breaks.md:9 | elevation difference over `distance` | SQL | holds |
| research/gradient_breaks.md:9 | nothing sampled at a fixed interval; `interval` unused | no use in either builder | holds |
| research/gradient_breaks.md:9 | a vertex with less than `distance` above has no gradient | SKGT 19,048 of 167,787 and BULK 58,133 of 895,998; five and one more have none for another reason | holds |
| research/gradient_breaks.md:11 | break is the lowest measure, where a fish meets it | SQL | holds |
| research/gradient_breaks.md:13 | exit is the first sampled vertex, maybe past an unmeasured stretch | line 360859397 | holds |
| research/gradient_breaks.md:13 | run, islands, and no exit at the top | as CLAUDE.md:328 | holds |
| research/gradient_breaks.md:17 | bcfishpass uses no interval: each vertex, same lines and edge types, 100 m | its SQL at 7f444f1b | holds |
| research/gradient_breaks.md:17 | fresh's class mode is that query with configurable classes | ran both with its eight classes on BULK (117,488 breaks) and SKGT (18,572): none missing from fresh's | holds |
| research/gradient_breaks.md:19 | lowest measure, eight classes 5 to 30 %, class 0 dropped | its SQL | holds |
| research/gradient_breaks.md:19 | that is why `exits` is off by default | consistent with the owner's recorded answer (nothing anyone runs changes) | holds |
| research/gradient_breaks.md:21 | route measure is the sum of lengths below | guide 2.4.1 | holds |
| research/gradient_breaks.md:21 | a line through a lake or double-line river is a construction line | guide 2.2.4 | holds |
| research/gradient_breaks.md:21 | `z` is "the refined elevation" | guide, attribute table | holds |
| research/gradient_breaks.md:21 | artificial waterfalls at lake banks and confluences | guide, obstacle list | holds |
| research/gradient_breaks.md:21 | `GRADIENT` "has yet to be determined" | guide, `GRADIENT` attribute: "How the gradient is defined has yet to be determined" | holds |
| research/gradient_breaks.md:21 | no statement of vertex spacing or elevation accuracy | searched: no vertex, vertices, spacing; accuracy only for construction lines' position | holds |
| research/gradient_breaks.md:23 | 500 m window; length from first vertex to exit | script | holds |
| research/gradient_breaks.md:27 | table row: BULK, 4 classes | `run_lengths_BULK.csv`, recomputed | holds |
| research/gradient_breaks.md:28 | table row: BULK, 10 classes | same | holds |
| research/gradient_breaks.md:29 | table row: SKGT, 4 classes | `run_lengths_SKGT.csv` | holds |
| research/gradient_breaks.md:30 | table row: SKGT, 10 classes | same | holds |
| research/gradient_breaks.md:32 | a run near the top can count as missed | a vertex within 500 m of the top has no 500 m value | holds |
| research/gradient_breaks.md:32 | one Bulkley line with a tie is left out | `lines_tied` | holds |
| research/gradient_breaks.md:34 | far less than the doubling #85 feared | #85: "roughly doubles break points"; exits are 2.6 to 13.8 % of entries | holds |
| research/gradient_breaks.md:34 | because one exit a run, none at the top | exit rule | holds |
| research/gradient_breaks.md:38 | table row: BULK, 4 classes | `breaks_BULK.csv`, recomputed | holds |
| research/gradient_breaks.md:39 | table row: BULK, 10 classes | same | holds |
| research/gradient_breaks.md:40 | table row: SKGT, 4 classes | `breaks_SKGT.csv` | holds |
| research/gradient_breaks.md:41 | table row: SKGT, 10 classes | same | holds |
| research/gradient_breaks.md:43 | splits nothing within 1 m of an end; one of the 255 is outside the group | 254 and 1 in the CSV | holds |
| research/gradient_breaks.md:43 | SKGT 0.43 against 0.15 | `mean_gradient.csv` | holds |
| research/gradient_breaks.md:45 | finder 8.2 and 5.3 s; 9.8 and 5.9 s | 8.18, 5.25, 9.75, 5.90 | holds |
| research/gradient_breaks.md:45 | other tests were running for part of that | no log records it; not contradicted by any | holds |
| research/gradient_breaks.md:45 | Burton run 5.2 s and 5.0 s, four each | 5.24 and 5.02 | holds |
| research/gradient_breaks.md:49 | 127,396 and 134,907 segments, +5.9 % | four habitat CSVs agree | holds |
| research/gradient_breaks.md:53 | table row: BT | `habitat_BULK_BT.csv` | holds |
| research/gradient_breaks.md:54 | table row: CH | `habitat_BULK_CH.csv` | holds |
| research/gradient_breaks.md:55 | table row: CO | `habitat_BULK_CO.csv` | holds |
| research/gradient_breaks.md:56 | table row: ST | `habitat_BULK_ST.csv` | holds |
| research/gradient_breaks.md:58 | one 17.2 m piece lost for CH, CO, ST; none for BT; none gained | CSVs | holds |
| research/gradient_breaks.md:58 | the loss is the 1 m rule | line 360783547: barrier 19 m, segment start 18.96 m | holds |
| research/gradient_breaks.md:58 | an exit is never a barrier | as CLAUDE.md:329 | holds |
| research/gradient_breaks.md:60 | #85 expected habitat to rise | #85: good habitat stays attached to the steep section | holds |
| research/gradient_breaks.md:60 | an average can pass a limit; apart, the steep piece can fail | segment gradient is recomputed per piece | holds |
| research/gradient_breaks.md:60 | steelhead rearing on Burton 16.50 to 16.55 km | `habitat_BURTON_ST.csv`: 16.496, 16.546 | holds |
| research/gradient_breaks.md:60 | net loss for all four in Bulkley | spawning and rearing fall in all four | holds |
| research/gradient_breaks.md:60 | the split of the loss was not measured | no such log | holds |
| research/gradient_breaks.md:62 | lake and wetland rearing unchanged | CSVs | holds |
| tests/testthat/helper-break_exits_85.R:1 | oracle used by the live tests and the script | both source it | holds |
| tests/testthat/helper-break_exits_85.R:4 | shares the walk, checks the grouping independently | code | holds |
| tests/testthat/helper-break_exits_85.R:9 | every sampled vertex; `lines` a SELECT or keys | code | holds |
| tests/testthat/helper-break_exits_85.R:40 | class 0 below the lowest bound; threshold mode strictly above | code | holds |
| tests/testthat/helper-break_exits_85.R:48 | one row per island, one per run that ends; ties refused | code | holds |
| tests/testthat/helper-break_exits_85.R:66 | a run starts at an island with nothing steep below | code | holds |
| tests/testthat/helper-sql_baseline_85.R:1 | records the calls' SQL from before `exits`; test compares | script, test | holds |
| tests/testthat/helper-sql_baseline_85.R:5 | link calls with `classes` and reads rows as barriers | link at c5acfc0f | holds |
| tests/testthat/helper-sql_baseline_85.R:8 | the shared connection catches every DBI call | methods for `dbGetQuery` and `dbExecute`; any other statement call errors, so none passes unseen | holds |
| tests/testthat/helper-sql_baseline_85.R:9 | `...` goes to each finder call | code | holds |
| tests/testthat/helper-sql_baseline_85.R:24 | link's four default classes | link's `.lnk_resolve_classes()` default | holds |
| tests/testthat/helper-sql_baseline_85.R:28 | link's call exactly | link's prepare step: `attribute`, `classes`, `to` | holds |
| tests/testthat/helper-sql_baseline_85.R:47 | the wrapper takes no `exits` | `formals(frs_break)` | holds |
| tests/testthat/test-frs_break.R:597 | only class mode has a class column | both SQLs | holds |
| tests/testthat/test-frs_break.R:600 | the wrapper's statements cannot have moved | baseline | holds |
| tests/testthat/test-frs_break.R:604 | checked before any SQL | guard is first | holds |
| tests/testthat/test-frs_break.R:622 | validate would delete an entry and leave its exit | delete by position | holds |
| tests/testthat/test-frs_break.R:652 | "Gradient at every vertex" | only the sampled ones | **wrong** (F1) |
| tests/testthat/test-frs_break.R:694 | "Gradient at every vertex", threshold 2 % | same | **wrong** (F1) |
| tests/testthat/test-frs_break.R:723 | lines from the chooser script, none with a tie | reran | holds |
| tests/testthat/test-frs_break.R:735 | finder's rows in the oracle's shape | code | holds |
| tests/testthat/test-frs_break.R:786 | rows that are not exits are the default output | assertion passes | holds |
| tests/testthat/test-frs_break.R:793 | exits exist, no more than entries, no shared position | assertions pass | holds |
| tests/testthat/test-frs_break.R:808 | run at the last sampled vertex: no exit | passes | holds |
| tests/testthat/test-frs_break.R:812 | no exit between two classes | passes | holds |
| tests/testthat/test-frs_break.R:817 | one island, one exit upstream | passes | holds |
| tests/testthat/test-frs_break.R:823 | across a gap, the first vertex on the far side | passes | holds |
| tests/testthat/test-frs_break.R:830 | `min_length` keeps the exit while any island is kept | passes | holds |
| tests/testthat/test-frs_db_conn.R:260 | `conn_args`, then the exits flag, are last | `formals(frs_habitat)` | holds |
| tests/testthat/test-frs_habitat_schema.R:61 | probe the newest function; an older install refuses the argument | code | holds |
| tests/testthat/test-habitat_exits_85.R:1 | splits, never barriers, access changes only by the 1 m case | assertions pass | holds |
| tests/testthat/test-habitat_exits_85.R:3 | the finder's own exits are tested elsewhere | file | holds |
| tests/testthat/test-habitat_exits_85.R:6 | second segment starts at 18.96 m, barrier at 19 m, exit at 164 m, no split between | database: 18.957, 19, 164, 0 between | holds |
| tests/testthat/test-habitat_exits_85.R:8 | the one Bulkley stream where these classes give that shape | database, with the test's three classes: 76 segments with a barrier so close and an exit above, one with none between | holds |
| tests/testthat/test-habitat_exits_85.R:14 | access gradients 0.25 and 0.15 plus one habitat break | `parameters_fresh.csv`; 0.0549 | holds |
| tests/testthat/test-habitat_exits_85.R:39 | neither slip shows in an output | working tables dropped; lowest access gradient 0.15; worker loads the installed package | holds |
| tests/testthat/test-habitat_exits_85.R:50 | the value reaches both bodies | assertion | holds |
| tests/testthat/test-habitat_exits_85.R:79 | default is off | `formals()` | holds |
| tests/testthat/test-habitat_exits_85.R:83 | no exit persisted, no barrier moved | assertions pass | holds |
| tests/testthat/test-habitat_exits_85.R:88 | more segments, each new boundary at an exit | assertions pass | holds |
| tests/testthat/test-habitat_exits_85.R:106 | each piece matched to the segment it was cut from | join and count | holds |
| tests/testthat/test-habitat_exits_85.R:130 | coho blocked at 15 %, bull trout only from 25 % | parameters | holds |
| tests/testthat/test-habitat_exits_85.R:136 | cuts at whole metres | `measure_precision` default | holds |
| tests/testthat/test-habitat_exits_85.R:144 | daemon runs the installed fresh; recipe in the schema test | recipe is there, lines 50 to 57 | holds |
| tests/testthat/test-persist_barriers_294.R:133 | an exit as the finder writes it | label, class 0 | holds |
| tests/testthat/test-persist_barriers_294.R:134 | readers take every row as a barrier | as R/utils.R:2129 | holds |
| tests/testthat/test-persist_barriers_294.R:141 | also into a target that does not exist | passes | holds |
| tests/testthat/test-sql_baseline_85.R:1 | a default call sends exactly what unedited code sent | passes | holds |
| tests/testthat/test-sql_baseline_85.R:3 | frozen before any function changed | commit order | holds |
| tests/testthat/test-sql_baseline_85.R:16 | DROP and CREATE for a find; the wrapper adds four | record: CREATE TEMP, UPDATE, INSERT, DROP | holds |
| tests/testthat/test-sql_baseline_85.R:23 | changed options are in the text | assertions pass | holds |

### Planning files

| where | claim | what decides it | verdict |
|---|---|---|---|
| `planning/active/task_plan.md`, Validation | tests pass, new live tests ran, worker test included | `tests.txt`; reran the filter here: 215 pass, 0 fail, worker test skipped as accepted | holds |
| same | `/code-check` clean, boxes match, archive | still open, and correctly unticked | holds |
| same | baseline equals the branch for six calls | six records, test passes | holds |
| same | oracle agrees in both modes; each defect fails a test | live tests; defect table in findings.md (not repeated) | holds |
| same | no ground gains access; each loss is above an uncut barrier | 0 gained in the CSVs; assertion | holds |
| same | only the finder and its two builders differ in what link's package code reaches | `link_reach.txt`; no call to `frs_habitat()` in link's R/ | holds |
| same | each number in the research note is in a committed CSV | every measured figure found | holds |
| `planning/active/task_plan.md:11` | the paragraph on the two forks | ends mid-sentence at "are under" and a lone backtick | see Observations |
| `planning/active/findings.md:120` | 10,008 lines, 837,864 vertices, one tie, and the property table | reran the chooser: all equal | holds |
| `planning/active/findings.md:139` | 49 tests, 217 expectations | 215 here plus the worker test's two | holds |
| `planning/active/findings.md:156` | 144 and 146 reachable; five changed, two new | `link_reach.txt` | holds |
| `planning/active/findings.md:157` | 12,698 and 17,110 rows, 0 differing | `link_call_SKGT.csv` | holds |
| `planning/active/findings.md:158` | 106 files, 1,795 tests, 10 skipped | `link_suite.txt` | holds |
| `planning/active/findings.md:163` | 43 segments with a steep barrier within 1 m above the start and an exit further up | 76 meet that; 43 are the ones with no such barrier already below | **wrong** (F6) |
| `planning/active/findings.md:163` | only one has no other split between | database: one, 360783547 | holds |
| `planning/active/progress.md` | commits named | all exist | holds |

### Older copies of a changed fact

Searched the whole repo for the old descriptions (every vertex, a 100 m interval, `fwa_slopealonginterval()`, the entry of a steep section).

| where | says | verdict |
|---|---|---|
| vignettes/habitat-pipeline.Rmd:178 | "samples slope at 100m intervals" | **wrong** (F2) |
| data-raw/vignette_habitat_pipeline.R:128 | sampled over 100m intervals using `fwa_slopealonginterval()` | **wrong** (F2) |
| data-raw/pipeline_wsg.R:273, :295; data-raw/test_streamline.R:7 | `frs_break_find()` calls `fwa_slopealonginterval()` | **wrong** (F2) |
| R/frs_break.R:135, :279 | a gradient at, or a class for, every vertex | **wrong** (F1) |
| NEWS.md:818, :996 | the same, of past releases | history, leave |
| README.md, `_pkgdown.yml`, the other two vignettes, research/ | nothing that conflicts | holds |

## The exit finalizer

- **It cannot take another run's table.** The pattern needs `x85_`, this process's id and an underscore, at the start of the name or after an underscore. With decoys named for a longer id and for a longer prefix, both stayed. It looks only at ordinary tables in `working`. Two hosts whose processes share an id on one shared database would already collide on the table names.
- **It cannot fire early.** Run by `Rscript`, `environment()` is the global environment, which is never collected. Five forced collections mid-run left all three tables.
- **It works after a normal end and after `stop()`.** It does not after a kill or inside a failed transaction (F4).

## Findings

- **[severity: fragile]** vignettes/habitat-pipeline.Rmd:178 (F2) — the public vignette says `frs_habitat_access()` "samples slope at 100m intervals". This branch corrected that same statement on the function's own help page and in `research/gradient_breaks.md` ("Nothing is sampled at a fixed interval"), and the vignette links to that help page, so the two now contradict each other. The function takes a gradient at the sampled vertices, each over the 100 m upstream. Four `data-raw/` comments keep the old account too, naming a function `frs_break_find()` does not call: vignette_habitat_pipeline.R:128, pipeline_wsg.R:273 and :295, test_streamline.R:7.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** R/frs_break.R:46, :682 (man/frs_break_find.Rd:67, man/frs_break_apply.Rd:83) (F1) — rounds 1 and 2 corrected "every vertex" to "sampled vertex" in some places, and these copies were left. The `exits` entry says a run's exit "is the first vertex upstream of it that is not" steep. On blue line 360859397 the first such vertices are on a stretch the walk does not sample, and the exit lands past them. `CLAUDE.md` and the research note say "first sampled vertex". The other copies are internal: R/frs_break.R:135, :165 and :279, tests/testthat/test-frs_break.R:652 and :694.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** R/frs_habitat.R:174 (man/frs_habitat.Rd) (F3) — "Default `FALSE`: segments then break only where a gradient class begins, as bcfishpass's do" is wrong in both halves. `frs_habitat()` also splits at every `break_sources` row. bcfishpass breaks its streams at observations, at each model's barriers after the non-minimal ones are removed, at habitat endpoints and at crossings (`model/01_access/01_model_access_natural.sh`, 7f444f1b), so not at each class start. What matches bcfishpass is the finder's rule, that gradient breaks are written only at an island's downstream end.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** data-raw/break_exits_85.R:38 (F4) — hits the round 2 fix. "Drop this run's tables however the script ends" is not so for two endings. Using the script's own finalizer block: a run stopped with SIGTERM left its tables, and so did one that hit `stop()` inside a failed transaction, where the finalizer's first query fails with "current transaction is aborted". The second needs a transaction left open on `conn`; the script opens none itself, so by reading the kill is the likely case. The comment should name what it covers.
  - **Rule:** code-check-r.md "`on.exit()` at a script's top level never fires"

- **[severity: fragile]** data-raw/break_exits_85.R:8, :24 (F5) — hits a header rounds 1 and 2 changed. "New segments under 5 m" is a count of all segments under 5 m: BULK has 103 before any split, and they are inside the 578 and 667. "Each writes `<mode>_<...>.csv`" is wrong for `slope`, which writes `mean_gradient.csv`, and leaves out `run_lengths_<GROUP>.csv`, which `breaks` also writes. The log README has both right.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/active/findings.md:163 (F6) — "43 main-flow segments have a barrier of 15 % or steeper within 1 m above their start and an exit further up". 76 do, at the classes it names. 43 is the number that also have no such barrier at or below their start, so that read accessible without exits. The condition is missing. The sentence after it, that only one has no other split between, holds.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** CLAUDE.md:222 (F7) — hits the round 1 and 2 rewording. "Such a test probes a daemon for the newest function the job body needs" is true of the two tests in `test-frs_habitat_schema.R`. The one this branch added, `test-habitat_exits_85.R:150`, probes for an argument of `frs_habitat()`. "Function or argument" would cover all three.
  - **Rule:** code-check.md "Documentation Staleness"

No bug was found in the code. F1 to F7 are all sentences.

## Observations, not findings

- planning/active/task_plan.md:11 ends mid-sentence. No fact is wrong, but the pointer it was giving is lost.
- research/gradient_breaks.md:45 says other tests were running during part of the timing. No log records it.
- Private text: searched the branch's added lines, planning included, for host names, ports, tunnels, local env files, home paths and private repository names. Home-relative paths remain in the committed planning/active/progress.md; the uncommitted edit to that file changes them.
