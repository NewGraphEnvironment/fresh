# Task: The near-river walk sometimes runs until it is cancelled: test a table cleanup before it, and keep its plan (#444)

**If we do it:** the near-river walk stops running for half an hour or more on a watershed group that normally takes seconds to minutes, and a provincial build stops losing groups to it. **If we never do:** every long run goes on risking a group per run, and each loss has to be found, rebuilt alone and recomputed afterwards.

`frs_near_river()` builds its walk with `CREATE TEMP TABLE pg_temp.frs_near_river_walk AS ...`. Sometimes that statement runs until a statement timeout cancels it, and the same group then finishes in minutes when it is built again.

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism:

- **The likely cause is an index PostgreSQL will not use yet, not the dead rows themselves.** An index built on a table whose recent updates were made in place, while an older transaction could still see the old rows, is marked `indcheckxmin`. Until every writing transaction older than the index has ended, a new plan leaves it out. In a link build every index the walk needs is made by `frs_habitat_classify()` and `frs_near_river()` after the last update, seconds before the walk. Left out, the walk's check of the row above reads the whole table once per row of the join. A second connection, planning after the older writer has gone, uses the indexes: that is the stuck statement and the quick one on the same table. Confirmed on the stuck table of 2027-01-02 from the catalog: nine of its ten indexes, the four the walk needs among them, were newer than an older writer still open when the walk was planned. `findings.md` has the probes and how each fact of the issue fits.
- **`VACUUM (ANALYZE)` is not the fix.** In a scratch database it changed nothing while the older writer was open, before the index or after it, and nor did `REINDEX`. Once the writer ended, the plan was right with no cleanup at all. Phase 2 repeats this on real rows, because the issue asks for that comparison.
- **The fix is to walk a fresh copy.** `frs_near_river()` copies the columns the walk reads into a table of its own, indexes it and analyzes it, then walks that. A new table has no updated rows, so its indexes are usable at once whoever else is writing, inside a caller's transaction too (probed both ways). It also has no dead rows and current statistics, so it covers the issue's first suspect as well. `frs_network_features()` already walks a copy (#272). No wait, no retry and no fallback path is needed.
- **The copy is an `UNLOGGED` table beside the streams table, or a temp table where the streams table is itself temp.** (Changed by the Plan review: the first draft timed both kinds and preferred temp.) Parallel workers cannot read a temp table, and the one comparison on record is 10.8 s with workers against 14.7 s without. The rehearsal of Phase 2 on a made-up network showed a second cause of the same loss: a copy has no dead rows, so it is small, and PostgreSQL gives workers by size. It is made with `parallel_workers = 3`, what the planner gave the streams table there and in the saved plans. `UNLOGGED` needs no new right: the call already builds an index on the streams table, which takes ownership and the right to create in its schema. A session that is killed can leave its copy behind; the help says so.
- **Its name is made the way `.frs_db_write_temp()` makes one,** random and short, in the streams table's schema, with unnamed indexes. A name built from the table's own could be cut at 63 bytes to the table's own name, and the drop would then take the streams table.
- **The plan capture is an option, off by default:** `options(fresh.near_river_plan = TRUE)`. The output goes through `message()`, so a run log that keeps stderr keeps it. It gives the plan and which indexes of the walked table were usable, and nothing of other sessions: naming the writer is for link's sampler. It stays whatever the cause proves to be, because some recorded stalls began while another session was only reading, which this cause does not explain (`findings.md`).
- **The index and the `ANALYZE` on the streams table stay.** Later steps of a build plan on them, and a fix for the walk should not move those plans.
- **The other steps with the same exposure are not fixed here.** `frs_habitat_classify()`'s access joins and the lake and wetland rearing trace also plan on indexes made just before. They get an issue of their own.

## Phase 1: The copy and the capture, on a scratch database

Nothing in this phase reads the shared fwapg database. The scratch one is a small PostgreSQL with PostGIS, `ltree`, fwapg's `FWA_Downstream()`, a `working` schema, and the four polygon tables the walk names (`whse_basemapping.fwa_rivers_poly`, `fwa_lakes_poly`, `fwa_manmade_waterbodies_poly`, `fwa_wetlands_poly`), empty, with `waterbody_key` and `geom`. `PGHOST` and `PGPORT` are set inside R to it, so no test can reach another. Only files whose tests use made-up rows run here; the whole suite is Phase 2's.

- [x] Failing test first, in `test-frs_near_river.R`. The made-up network in a `frs_test_tbl()` table, not `pg_temp`, since other sessions do not hold back the cleanup of a temp table. A second connection opens a transaction, takes a transaction id and stays open, touching nothing. The first connection updates in place, commits, calls `.frs_index_working()` as `frs_habitat_classify()` does, then `frs_near_river()`. (Changed by the review: a direct call makes only the index on `geom`, so without that step the test would be red for want of an index, writer or not.)
- [x] How the test sees the plan: `.frs_near_river_walk_sql()` is mocked with a wrapper that builds the SQL with the original, records the table's name, runs `EXPLAIN` of it on the same connection with `enable_seqscan` off, and returns the SQL unchanged
- [x] What it asserts: the streams table's index on `blue_line_key, downstream_route_measure` is marked `indcheckxmin` (the fixture reached the fault); and in the check of the row above, and there only, the scan has an index condition on both columns. Red on today's code. "No sequential scan" is not enough: the index on `blue_line_key` alone would pass it
- [x] The control, the same test with no second connection, is green on today's code. A third, with the update, the indexes and the walk in one transaction of the caller's and nobody else, is red today
- [x] The recorded copy is gone after a call that succeeds and after one whose walk fails. (In `test-frs_near_river.R` with the others: the failing-walk test of `test-habitat_partition_293.R` walks a temp table, whose copy the session would drop anyway.) The run's own sweep would not find it, since its name carries no run id. A temp streams table gets a temp copy
- [x] `R/frs_near_river.R`: an internal that makes the copy, the four indexes every saved plan uses (`blue_line_key`; `blue_line_key, downstream_route_measure`; GiST on `wscode_ltree`; GiST on `geom`) and `ANALYZE`. Whether the source is temp is read from `pg_class.relpersistence` through `to_regclass()`, not from its name. One helper returns the walk's columns, for the copy and for `.frs_near_river_check()`
- [x] The copy is made before the transaction opens, and its drop is registered, in a `try()`, before it is made. The rollback has to run before that drop, or the drop fails quietly in an aborted transaction and the copy stays: keep `after = FALSE`, and correct the comment that calls that order redundant. The lines that `dev/mutation_sweep_sites_habitat_293.csv` quotes stay as they are
- [x] Pass the copy to `.frs_near_river_walk_sql()` in place of `table`. Its signature does not change: another package takes it by name. The connector lengths, the delete, the insert's join for the parent segment and the message's count keep reading `table`
- [x] The capture, when the option is on, after the walk table's drop and just before each walk, in the walk's own transaction: the snapshot horizon and which indexes of the walked table are usable, then `EXPLAIN` of the same `CREATE TEMP TABLE` statement. Off prints nothing; on prints a plan that names the copy
- [x] Existing near-river tests pass unchanged
- [x] Show the tests can fail: walk `table` in place of the copy; leave out the index on `blue_line_key, downstream_route_measure`; register the rollback after the drop. Each turns a named test red

## Phase 2: The measurements, on a quiet fwapg

- [ ] Before any connection: confirm that no long build is using the database. If one is, wait, with a check in the background; the option's help can be written meanwhile, and nothing that states the cause as shown
- [ ] Quiet means no other client session, in any database of the server, with a `backend_xid` or a `backend_xmin`, and no prepared transaction. "No statement running" is not enough: an idle open transaction is the very thing under test. Checked before each timed walk and logged beside it
- [ ] `data-raw/near_river_stall_444.R`, writing to `data-raw/logs/near_river_stall_444/`, in a scratch schema it drops: the streams of one group of about 16,000 segments (STUL), updated about ten times over, autovacuum off for that table, indexed as `frs_habitat_classify()` does. It runs `main`'s walk and the branch's, and says which
- [ ] The cause, by plan and time, each walk under a 3 minute bound. Beside each: which indexes are marked, which are usable, and the number of dead rows. Three tables, each updated afresh:
  - nobody else: (a) as it is; (b) after `VACUUM (ANALYZE)`, the issue's own comparison
  - a second session holding only a read snapshot from before the updates: (c) dead rows kept, indexes marked but usable. This is what parts dead rows from unusable indexes
  - a second session holding a transaction id from before the updates, all the way through: (d) as it is; (e) after `VACUUM (ANALYZE)`; (f) on the copy; then the writer ends, and (g) with no cleanup. In that order: a writer opened after the indexes would not hide them
- [ ] Read the result by this table, whichever way it falls. Expected: a, b, c, f and g finish in seconds, d and e hit the bound. If d is quick or g is slow, the cause is not shown. If e is quick, a cleanup would do, as the issue first said. If c is slow, dead rows are a cause of their own. In each of those cases say so in the issue with the plans, keep the capture, and keep the copy only if f is quick where d is not
- [ ] Healthy times, nobody else, `main` against the branch with the making of the copy included, for STUL, one middle group and one of the largest (QUES or LNTH): one run to warm up, thrown away, then five of each in turn from the same table. Medians and the spread. If the branch is more than 10% slower on any, read the two plans and fix it before going on
- [ ] The same rows: `main` against the branch on a group with a large river (BULK) and on STUL, with the pairs of link's `default` rules, the width pair among them, and discharge at 3 m3/s: for each pair, rows above zero, equal counts, and `EXCEPT` both ways on every column, distances compared exactly. A difference is looked for first where two rows of one line share a measure
- [ ] `devtools::test()`, split by file over a few processes, against the local fwapg

## Phase 3: What is now known, and the help

- [ ] `research/index_usability.md`: when PostgreSQL leaves a new index out of a plan, how to see it (`indcheckxmin`, the snapshot horizon, which counts writers in every database of the server), what does and does not help, the scratch probes and Phase 2's table; a row in `research/README.md`
- [x] `frs_near_river()`'s help: the walk reads a copy of the columns it needs, so the call needs room for it, and a killed session can leave it; and the option that prints the plan, which reaches a direct call and `frs_habitat_classify()` but not a parallel worker of `frs_habitat()`. `devtools::document()`
- [x] A note under "Technical notes" in `CLAUDE.md`, three or four lines: build an index before the updates or on a fresh copy
- [ ] `NEWS.md` bullet under a development heading, described by behaviour, claiming no more than Phase 2 showed. `lintr::lint_package()` against `main`, `pkgdown::check_pkgdown()`

## Phase 4: link, and what this leaves

- [ ] The database is quiet by Phase 2's rule before each block here
- [ ] link's suite against fresh `main` and the branch, each from its own temporary library, one side at a time, compared test by test
- [ ] One group built by link at its released version, with its `default` bundle (the `bcfishpass` one walks nothing), against each fresh, in schemas of their own: streams, habitat and near-river tables of equal size and equal both ways, the near-river table not empty
- [x] Search this repo's open issues, then file one for the other steps that plan on indexes made just before (`frs_habitat_classify()`'s access joins, `.frs_bucket_connected()`), with the scratch probe as its repro. It weighs fixing it once at the source: index before the updates, or copy the table once for all of classify (#445)
- [x] File in link, after a search: turn the option on in its runs, and have its stall sampler record each session's transaction id and horizon from the first sample, so that an older writer is named. (link's stall record already lists the next steps for its sampler, so both went there instead of a new issue)
- [ ] #444's body: the cause as measured. link's stall record gets the same, in its body, with the stalls this cause does not explain
- [ ] `/code-check branch`, then `/planning-archive` and the pull request, `Bump: patch`

## Owed at the end (reported, done after merge)

- [ ] At the next province-wide build with this version: count the walks that reach the statement bound, and read the saved plan of any that does. Fewer are expected, and none from this cause; a stall that began beside a session only reading may still come

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the cause by the seven cases of Phase 2, each with its plan; the fix by case f and by the test that is red without the copy; the unchanged output by the two-way `EXCEPT` and by link's suite and one link build; the cost by the alternating times.
