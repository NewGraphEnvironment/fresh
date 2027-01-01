## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check-r.md: 22 headings read (evidence blocks skipped), 122 not. Read: `on.exit()` at a script's top level never fires; A `data-raw/` script must load the source tree; Regenerated binaries churn git; Tests that silently do not run (first part); A testthat helper file cannot call a function defined in `setup.R`; `$` on a list partial-matches; A database driver's value is not a base R type; RPostgres can commit nothing; A value compared as `::text`; `paste()` with a zero-length argument; Under `R CMD check`, tests run from a temp dir; `deparse(body(f))`; `expect_false(identical(x, y))`; `tempfile()` lives in the session tempdir; Postgres row order is never fixed; A CTE used once; An `information_schema` lookup; Rscript reads a script as it runs; `system2(stdout = TRUE)`; Forked `parallel::mclapply()` workers; `c(name = x)`; `ifelse()` with an all-NA test
- code-check-shell.md: 3 headings read (Paths; Parallel writers sharing one output file; Git plumbing calls, in part), 78 not
- code-check-spatial.md: 6 headings read (A point on a polygon edge; `parallel::mclapply()` over a remote raster; A Freshwater Atlas main stem's downstream end; FWA `upstream_route_measure`; FWA main flow; A relation between FWA watershed codes is not a place), 97 not
- code-check.md: the prose of all 14 mechanisms, and 6 more headings (Do not edit files a long test run is reading; Test the cold/create path; Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value; Process Visibility), 19 not
- index, diff and changed files read from file

## Mechanism

The findings of rounds 1 and 2 on texts are one shape: a sentence names a wider or a different set than the code, the log or the network covers, and a second copy keeps the old wording. The sentences round 2's fix wrote repeat it: "a river that runs into the sea" stands for "a coastal river", and five texts carry it.

## Enumeration

Every sentence or block the diff wrote or changed in the places the brief lists, one row per claim; a claim with a man copy has one row. "Scratch" is a run on the scratch server.

Total: 84 rows.

| # | place | claim | verdict | how checked |
|---|---|---|---|---|
| 1 | R/frs_cluster.R:48-51 (man :70-73) | the parent stream is tried only where the code has more than one label | true | code; mutants `> 2` and `> 0` fail the named tests |
| 2 | R/frs_cluster.R:51-53 (man :73-75) | a one-label code has no parent, so a cluster there is never kept by another river | true | scratch run, both directions: removed; the first call and the downstream trace cannot leave the river's codes |
| 3 | R/frs_cluster.R:53-55 (man :75-77) | a river that runs into the sea has two labels, and the first is coast | **false** (finding 1) | `wsg_outlet.csv`; user guide Table 5 |
| 4 | R/frs_cluster.R:55-56 (man :77-78) | there the check can still count another river of that coast | true | scratch: cluster on `920.388982`, spawning on `920.559826`, kept in both directions |
| 5 | R/frs_cluster.R:273-275 | `.frs_cluster_upstream()`: also the parent stream, where more than one label | true | code |
| 6 | R/frs_cluster.R:748-749 | parent tried only on more than one label | true | code |
| 7 | R/frs_cluster.R:749-751 | on one label the call is TRUE for any river whose code sorts above | true for a row with a local code that sorts above too; the research file says so | scratch: `900.1`/`900.1` TRUE, no local code NULL, local `050` FALSE |
| 8 | R/frs_cluster.R:751-752 | nothing on the cluster's own river is lost; never TRUE for a code under the cluster's | true | scratch: `100`/`100.4`, `100.5`/`100.5` and `100.5`/`900` all FALSE |
| 9 | R/frs_cluster.R:752-754 | a coastal river's first label is no stream, and there the step runs | true | as line 55 |
| 10 | R/frs_habitat.R:1075-1077 (man :116-118) | the upstream check reads spawning in every group, bcfishpass's reads one | true, but the same holds of the downstream check, which the text leaves out (finding 4) | bcfishpass at 7bafb952; scratch run with two groups |
| 11 | R/frs_habitat.R:1077-1080 (man :118-121) | parent stream only on more than one label; five bcfishpass queries on every code | true | the line is in bt, ch, co, st and wct at 7bafb952 and at the checkout's head, not in sk |
| 12 | man/frs_cluster.Rd, man/frs_habitat_connect.Rd | copies of the roxygen | same bytes | roxygenised a copy of HEAD and compared |
| 13 | research/fwa_upstream_predicate.md:3 | verified dates | true | `confluence.tsv` stamps |
| 14 | research/fwa_upstream_predicate.md:3 | the script writes every row and count below to `fwa_upstream_423/` | **false now** (finding 3) | the log has none of the new counts |
| 15 | research/fwa_upstream_predicate.md:3 | left out on a one-label code since the release after 0.68.1; still tried on a coastal river | true | code; DESCRIPTION is 0.68.1 |
| 16 | research/fwa_upstream_predicate.md:170-174 | when the step runs, the empty ltree, more than one label | true | code, scratch |
| 17 | research/fwa_upstream_predicate.md:174-176 | a river that runs into the sea has two labels | **false** (finding 1) | as above |
| 18 | research/fwa_upstream_predicate.md:178-193 | the SQL shown | same text as the function writes | compared by eye |
| 19 | research/fwa_upstream_predicate.md:195-198 | what the second call counts for a real parent | true | 4-argument rule in the same file; `100.3` against `100.5` TRUE |
| 20 | research/fwa_upstream_predicate.md:200-203 | on a river that runs into the sea the parent's code is a coast prefix | **false as worded** (finding 1); true of coastal rivers | user guide 2.5.1.2, Table 6 |
| 21 | research/fwa_upstream_predicate.md:203-204 | 37 groups with an outlet at 0 m on such a code | true | counted: 900 7, 910 12, 920 9, 930 7, 940 1, 950 1 |
| 22 | research/fwa_upstream_predicate.md:206-210 | without the line: another river or a placeholder, never the cluster's own | true | scratch |
| 23 | research/fwa_upstream_predicate.md:211-213 | the guard takes nothing on its own river; what the first call misses, the second missed | true | scratch, and round 1's two cases |
| 24 | research/fwa_upstream_predicate.md:215-225 | nine table rows, result column | true | walked to the 10 rows of `confluence.tsv` (the local-code row is in the log alone) |
| 25 | research/fwa_upstream_predicate.md:215-225 | nine table rows, "through 0.68.1" column | true | six rows in the log at 79b7144; the last three are TRUE with either statement |
| 26 | research/fwa_upstream_predicate.md:227-235 | "Real data has the case" and its counts | true | `counts.tsv` rows 1 to 9 |
| 27 | research/fwa_upstream_predicate.md:237-243 | LFRA: four clusters each for BT, CH, CO, ST; step and first call both TRUE; no flag differs; link 0.129.3 | true | both `reach` logs (4, 4, 0) and both `compare` logs (every `_differ` is 0); link checkout's DESCRIPTION |
| 28 | research/fwa_upstream_predicate.md:245-246 | one cluster on two rivers could lose a real connection | true | scratch: kept without the guard, removed with it |
| 29 | research/fwa_upstream_predicate.md:246-247 | six of the seven groups have no lines of two rivers within 1 m | true for a table of one group, which the query reads and the text does not say | `rivers.csv`; the join holds both lines to one group |
| 30 | research/fwa_upstream_predicate.md:247-248 | LSKE: a 29 m connector on `910.784071` meets a side stream | not in any committed log (finding 3) | `rivers.csv` has counts only |
| 31 | research/fwa_upstream_predicate.md:248-250 | it is the only segment of another river, so the only spawning the guard could cut off | follows from 2 rivers and a smallest of 1 | `rivers.csv`; the Skeena is not the river of 1 |
| 32 | research/fwa_upstream_predicate.md:252-254 | five bcfishpass queries, one group each; sockeye has no such step | true | bcfishpass SQL |
| 33 | research/fwa_upstream_predicate.md:256-257 | on a side line the step tries the river's parent | true | code: the side line carries the river's code |
| 34 | research/README.md:12 | one label reached another river; a coastal river still can | true | as above |
| 35 | research/bcfishpass_known_habitat.md:71 | fresh reads every group, bcfishpass one; the same on a table of one group | true of the upstream check; the downstream check is left out (finding 4) | as above |
| 36 | research/bcfishpass_known_habitat.md:71 | only on more than one label; the five queries on every code, `ch.sql:189` | true | line 189 at 7bafb952 |
| 37 | research/bcfishpass_known_habitat.md:71 | the two can differ only where another river in the table carries spawning | **false** (finding 5) | scratch: spawning on a `999` row |
| 38 | research/bcfishpass_known_habitat.md:77 | 10 m check, run by fresh only on more than one label | true | code |
| 39 | data-raw/parameters_fresh.R:24-26 | two parts are fresh's own: the one-label case, and spawning in every group | true, for both checks | bcfishpass ch.sql against `.frs_cluster_both()` |
| 40 | data-raw/fwa_upstream_checks_423.R:1 | re-derives every table and count the research file gives | **false now** (finding 3) | as line 3 of that file |
| 41 | data-raw/fwa_upstream_checks_423.R:7-10 | more than one label, which a river that runs into the sea has | **false** (finding 1) | as above |
| 42 | data-raw/fwa_upstream_checks_423.R:14-19 | where expected values come from; stops on a difference | true | code |
| 43 | data-raw/fwa_upstream_checks_423.R:278-292 | ten rows and their names | true | `confluence.tsv`: 10 rows, all ok |
| 44 | data-raw/sql_baseline_323.R:15-18 | recorded at 124bd17d, 7 places, identical() without the line | true | compared the two records: 1, 1, 1, 1, 3, and identical() is TRUE |
| 45 | data-raw/cluster_confluence_link_428.R:10-15 | one build, two copies, one process per fresh | true | code |
| 46 | data-raw/cluster_confluence_link_428.R:16-20 | `reach`: what each column counts; the last is the most the guard can remove | true | code; the clustering and lowest-segment order match `.frs_cluster_both()` |
| 47 | data-raw/cluster_confluence_link_428.R:20-23 | `compare`: what each column counts | true | code and the logs' columns |
| 48 | data-raw/cluster_confluence_link_428.R:24-26 | when it stops | true | code; it also stops when the two libraries hold one statement, or nothing was removed |
| 49 | data-raw/cluster_confluence_link_428.R:28-31 | seven groups, 1 m, only the lowest segment tested | true | `counts.tsv`; both lines are held to one group, which it does not say |
| 50 | data-raw/cluster_confluence_link_428.R:31-32 | two rivers are two first labels, so coastal rivers of one prefix read as one | true | code |
| 51 | data-raw/cluster_confluence_link_428.R:33-34 | pairs on one label show the search works | true | `rivers.csv`, `stopifnot()` |
| 52 | data-raw/cluster_confluence_link_428.R:34-35 | the smallest river's segments bound the spawning such a place could hold | **false** (finding 2) | scratch run, and `rivers.csv` LFRA |
| 53 | data-raw/cluster_confluence_link_428.R:37-41 | three schemas, dropped at the end; names no other; what a signal leaves | true of the script; link's setup also runs `CREATE SCHEMA IF NOT EXISTS fresh`, which does nothing where it exists | link's `lnk_pipeline_setup()`; not filed |
| 54 | data-raw/cluster_confluence_link_428.R:53-54 | the dots stop partial matching | true | code |
| 55 | data-raw/cluster_confluence_link_428.R:93, 184-185, 252, 276 | comments on the two arms, `reached`, and the removed rows | true | code |
| 56 | data-raw/logs/cluster_confluence_428/ (5 files) | the numbers | agree with the run's own console output | compared with the two saved run logs |
| 57 | tests/testthat/helper-sql_baseline_323.R:2-6 | recorded on code #323 had not edited, then again for #428's line | true | git history of the fixture |
| 58 | tests/testthat/test-sql_baseline_323.R:3-7 | recorded again for one added line | true | as above |
| 59 | tests/testthat/test-frs_cluster.R:95 | only on two labels or more | true | code |
| 60 | tests/testthat/test-frs_cluster.R:243-244 | minima at 1,000 m or more, except in the #428 test | true | read each fixture |
| 61 | tests/testthat/test-frs_cluster.R:403-412 | one-label mouth; the tributary shows the known row reaches the check | true | passes, and fails without the guard |
| 62 | tests/testthat/test-frs_connectivity_wsg.R:106-107 | minima at 1,000 m or more here; the step's tests are at the end | true | read each fixture of the section |
| 63 | tests/testthat/test-frs_connectivity_wsg.R:402-404 | one mainstem, 2,000 m, 500 m cap | true | read |
| 64 | tests/testthat/test-frs_connectivity_wsg.R:713-722 | what the step did; why each spawning row has its own line | true | code, mutants |
| 65 | tests/testthat/test-frs_connectivity_wsg.R:762-763 | only the parent step finds that spawning | true | the 1,000 m case is removed |
| 66 | planning/active/task_plan.md:3 | the problem | true | scratch |
| 67 | planning/active/task_plan.md:13 | the one function writes the check for both directions, both cluster kinds and known spawning | true | four callers |
| 68 | planning/active/task_plan.md:14 | loses nothing on its own river; the exception is a cluster on two rivers | true | as above |
| 69 | planning/active/task_plan.md:15 | a river that runs into the sea has a two-label code | **false** (finding 1) | as above |
| 70 | planning/active/task_plan.md:17-18 | shared input; counts what the guard could reach | true | code |
| 71 | planning/active/task_plan.md:27-37 | what the tests are and how they were proved | true | the four files and the mutants |
| 72 | planning/active/task_plan.md:42-44 | 7 places, by call | true | compared |
| 73 | planning/active/task_plan.md:48-54 | three expected values change; rows added | true (three rows were added, two planned) | log before and after |
| 74 | planning/active/task_plan.md:58-69 | how the link comparison works | true | script; the link issue exists (link#741) |
| 75 | planning/active/progress.md:104 | the four results of the mutants | true | repeated on copies: no guard, `> 2`, `> 0` |
| 76 | planning/active/progress.md:107-110 | 1, 1, 1, 1, 3, others 0, total 7, identical | true | compared |
| 77 | planning/active/progress.md:112-114 | texts changed and left | true as a list; "nine expected values" was so on that date | diff; grep of the same pattern |
| 78 | planning/active/progress.md:115 | what rounds 1 and 2 found; codes start with a stretch of coast | true | the two round files |
| 79 | planning/active/progress.md:117-118 | 66 tests, 193 expectations; 10 rows | true | saved suite results; the log |
| 80 | planning/active/progress.md:119 | four clusters, none alone; 772 and 753 flags; 8.8 and 8.2 minutes | true | 120+290+119+243, 106+306+49+292; saved run logs |
| 81 | planning/active/progress.md:120 | no pairs in six groups, 2 in LSKE | true; the connector's length and code are in no log (finding 3) | `rivers.csv` |
| 82 | planning/active/progress.md:121 | 1,040 tests, 4,026 expectations, none failing, 7 skip, 5 and 2 | true | saved suite results |
| 83 | planning/active/progress.md:103, 116 | when the database was busy and free | not checked | no source here; the log's 20:22 UTC stamp agrees |
| 84 | CLAUDE.md, NEWS.md (no heading above 0.68.1), vignettes, inst, README.md | other copies of a changed fact | none found | grep for subpath, confluence, parent stream, another river, label, differences |

## Findings

- **[severity: fragile]** R/frs_cluster.R:53-55 (man/frs_cluster.Rd:75-77), research/fwa_upstream_predicate.md:174-176 and :200-201, data-raw/fwa_upstream_checks_423.R:9-10, planning/active/task_plan.md:15 — "A river that runs into the sea has two labels, and the first is a stretch of coast" is false. The Fraser (`100`), Skeena (`400`) and Nass (`500`) run into the sea and have one label: `inst/extdata/wsg_outlet.csv` has the outlets of LFRA, LSKE and LNAR at 0 m on exactly those codes, and the user guide's Table 5 gives the Stikine and Taku one-label codes too. In the help the sentence follows the example "a code of one label, such as `100`", so it contradicts the line before it. A reader with a Fraser or Skeena table would take the coastal caveat, that another river can still keep a cluster, to apply to them, when those are the rivers the guard fixes. Name the set by its code: a coastal river, one in the Freshwater Atlas's 900 series with a two-label code. The sentences that already say "coastal river" (R/frs_cluster.R:752, research/README.md:12, the test comment) are right. These texts were changed once already, in round 2. The body of #438 has the same sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/cluster_confluence_link_428.R:34-35 (the column at :122-123) — `segments_smallest_river` does not bound "the spawning such a place could hold". What the guard can cut off is spawning on the other river, the one whose code sorts above, and that can be the larger one. Run on the scratch server: a cluster touching a one-segment river on `400` and a river on `910.784071`, its lowest segment on `400`, the spawning on the `910` river: kept without the guard, removed with it, and the smallest river's count says nothing of the spawning lost. In LFRA, with three rivers, the smallest says nothing of the other two. The log does not name which river is the smallest. In LSKE the count does hold, because the river of one segment is the one that sorts above. Count the segments per river, or those on the rivers that sort above, and name them in the log. This header was changed once already, in round 1, and the sentence is new since round 2.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** research/fwa_upstream_predicate.md:3 and data-raw/fwa_upstream_checks_423.R:1 — the research file still says the script "writes every row and count below" to `data-raw/logs/fwa_upstream_423/`, and the script still says it re-derives "every truth table and count" of the file. The diff added counts it does not write: the 37 outlets, the LFRA clusters and flags, and the pairs of two rivers within 1 m (the last two are in `data-raw/logs/cluster_confluence_428/`). The "through 0.68.1" column is not written either, since the log now holds the guarded answers. And "a 29 m connector on `910.784071` meets a side stream of the Skeena" (:247-248, also progress.md:120) is in no committed log or script: `rivers.csv` has counts only. Someone who reruns the script to confirm the file after a fwapg change would take these as confirmed when nothing read them. Name the second script and log in the header, limit the claim to what each writes, and have `rivers` write the pair it finds.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** R/frs_habitat.R:1075-1077 (man/frs_habitat_connect.Rd:116-118) and research/bcfishpass_known_habitat.md:71 — the watershed group difference is given as one of the upstream check, but it is the downstream check's too. bcfishpass's queries hold the downstream trace to one group (`load_habitat_linear_ch.sql:303`, with the comment "restrict downstream trace to within watershed group", and its four siblings); phase 3 of `.frs_cluster_both()` has no group filter on the traced rows. Run on the scratch server: a cluster in one group, the only spawning 1,000 m below it in another group of the same table: kept with `"both"`, removed with `"upstream"`, so the downstream check alone keeps it. A user comparing the two on a table of several groups is sent to the upstream check only. data-raw/parameters_fresh.R:25-26 says it for both. Both texts were changed once already, in round 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/bcfishpass_known_habitat.md:71 — "The two can differ only for a cluster at a mouth on a top-level river, where another river in the table carries spawning" is false. Spawning on a placeholder (`999`) row does it too: on the scratch server a cluster on `100` at 0 m with its only spawning on a `999` row is kept without the guard and removed with it, and research/fwa_upstream_predicate.md:222 has that row. It is the wider case by groups: that file counts 28 groups where only placeholder rows sort above, 14 of them with the local code the step needs, against 7 with another river. "The two" can also be read as fresh and bcfishpass, which the same paragraph says differ on a table of several groups. Say that the two rules for the parent stream differ where another river, or a placeholder row, carries spawning. This paragraph was changed once already, in round 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and not filed

- Executable lines: the guard, the two test files, the evidence script's rows and the comparison script were read line by line, and no fault was found in what they do. The tests of #428 pass on the scratch server. 6 tests error there on the branch (2 in test-frs_cluster.R, 4 in test-frs_connectivity_wsg.R), and the same 6 error on all three mutants.
- Mutants, each in its own copy: with the line removed or set to `> 0`, the two #428 tests on another river fail; set to `> 2`, the `100.300000` test fails; each also fails the statement test and the frozen record.
- After the merge fresh `main` holds the guard too, so the comparison script needs a library with 0.68.1. Given two guarded builds it stops and says so, after the link build.
- No database query was made outside the scratch server. The counts that need the stream network (`counts.tsv`, `rivers.csv`) were walked to their logs and not run again.
- Private text in the added lines: searched for home paths, host names and network addresses; none found.
