# Task: Backlog move 5: id_segment identity at assignment (#322), second pull request

**If we do it:** persisted habitat tables get a key that cannot collide. **If we never do:** orphaned rows keep another run's id_segment, and no constraint catches a duplicate.

Move 5 of `planning/backlog.md`, one batch (batch 2). The first pull request (#360,
merged 2026-12-04, archived in `planning/archive/2026-12-issue-322-id-segment-unique-key/`)
enforced a unique key on the three tables fresh writes and measured #300. This plan is the
move's second pull request, as the owner decided on 2026-12-03:

> habitat and `near_river` rows carry both route measures, and every read and the unique
> key match on the extent `(linear_feature_id, downstream_route_measure,
> upstream_route_measure)`. Closes #300, and this issue.

It also carries the issue body's small fix: four files name the test subtree after the
wrong creek.

The plan review ran before this baseline (`planning/active/review-plan.md`): 1 blocker
and 25 other findings, each probed against the code. Each phase says what it changed.

## What exploration found (2026-12-23, `origin/main` at 46ab47b3, v0.63.0)

Each is a reading of code, confirmed or corrected by the plan review's own reading.
Phase 1 measures the ones a build rests on before anything in `R/` changes.

1. **A habitat row's `id_segment` is what goes stale, and it travels.** Every match of a
   habitat row to a stream segment is built by `.frs_key_match()` (`R/utils.R`), on
   `id_segment`, `watershed_group_code` and, where both tables carry it,
   `linear_feature_id`. There are 20 call sites
   (`tests/testthat/test-habitat_partition_293.R` pins the count): 11 in
   `R/frs_cluster.R`, 7 in `R/frs_habitat.R`, 1 in `R/frs_habitat_overlay.R` and 1 in
   `R/frs_order_child.R`. The same test allows six more joins spelled inline, in four
   functions. The sites are of three kinds, and a mechanical swap of the builder gets two
   of them wrong:
   - a habitat row matched to a streams row (`h` to `s`): takes the extent;
   - a habitat row matched to an intermediate, a CTE or temp table built earlier in the
     statement (`h` to `c` in the three cluster write-backs, and
     `.frs_cluster_extra(connect_extra, "h", ...)`, whose statement has no streams
     alias). Those intermediates carry `h.id_segment` and only the start measure today.
     On the extent arm the intermediate has to carry both measures and the **streams**
     row's id, or the write-back reaches a different leftover row that happens to hold
     that id (plan review);
   - a statement that takes a habitat row's `id_segment` onward and joins on it again
     (`.frs_connected_waterbody()`'s `q.id_segment = h.id_segment`, justified today as
     "`h` is already pinned to a row of `table` by the key"). Once a row is matched on
     its extent, that id can be another run's.
2. **Not every table can be matched on extent, so the id match stays as the second arm.**
   link persists habitat and `near_river` rows into tables it creates itself, from its
   own column lists, under its own primary keys; neither holds both route measures (link
   `main` at 750690a8, `R/lnk_persist_write.R`, `R/lnk_persist_init.R`). A network that
   is not the Freshwater Atlas has no `linear_feature_id`. Both keep today's match,
   chosen as `linear_feature_id` is chosen now: by what both tables carry.
3. **link's package code reads fresh's working tables by named columns, and drops them
   every run.** Its persist step selects named columns from `<schema>.streams_habitat`
   and `<schema>.streams_habitat_near_river`, so two more columns on either are not seen.
   It drops `streams_habitat` at the start of a run and again when it prepares a group,
   and `streams_habitat_near_river` just before it classifies. It calls
   `frs_habitat_classify()` with `wsg_code` unset, then `frs_habitat_overlay()` with a
   bridge, `frs_order_child()` and `frs_habitat_connect()` on those tables, so with this
   change every one of those reads takes the extent arm on link's working tables. The
   result must not move: on tables from one run, a row's extent and its id name the same
   segment (the plan review traced it: both packages set the measures from the
   geometry's end points before classify, and link changes nothing between classify and
   persist). One link script outside its package code does read whole rows: its
   variants build compares a digest of every column of `streams_habitat` with one
   recorded from a base run, so a base built under an older fresh is rebuilt, as its own
   header records for release 0.54.0 (plan review; under "Owed at the end").
4. **link also asks fresh for `near_river` predicate text against its own persisted
   table.** `frs_habitat_predicates(near_river_table =, near_river_lfid = TRUE)` builds
   an `EXISTS` on `id_segment`, the group and the parent (`.frs_near_river_sql()`). That
   function has no connection and cannot look at the table, and link's table has no
   route measures, so the text it returns for link's call must not change, and a new
   argument must never be required.
5. **Inside fresh, no reader meets a leftover `near_river` row.** A walk deletes and
   rewrites exactly the pairs it walks on its own ground, and the predicates of one
   classify call read only those pairs. The owner's decision names `near_river` rows all
   the same, so they carry the measures and the key; the read changes only where the
   table carries them.
6. **Where the extent key and the id key differ in what they refuse.** On a table fresh
   numbered, a second `overwrite = FALSE` append over ground the table already holds,
   cut at other measures, repeats the parent's first row under the id key
   (`id_segment = linear_feature_id` both times) and is refused. Under the extent key
   alone it is admitted: same start, another end. On a table link numbered the id key
   gives no such guarantee.
7. **`.frs_unique_key_ensure()` assumes one key per table in three places** (plan
   review, the blocker): it returns when the table has **any** unique index; it names
   its index from the table alone, so a second `CREATE UNIQUE INDEX` raises "already
   exists"; and its lost-race handler accepts any unique index it finds afterwards, so
   that error would be swallowed and the extent index never built, on new tables too.
8. **The SQL baseline pins the id arm.** `tests/testthat/helper-sql_baseline_323.R`
   stands in for the column lookup with three columns, so
   `tests/testthat/test-sql_baseline_323.R` only ever runs the id arm, and it pins text
   such as `h.id_segment,` in the cluster statements. Every statement change therefore
   sits behind the extent flag and leaves the id arm byte-identical; the baseline gives
   no cover of the extent arm (plan review).
9. **The creek.** The subtree `100.190442.999098.995997.058910.432966` is called
   Richfield Creek in `research/id_segment_identity.md`,
   `data-raw/habitat_leftover_repro_322.R`, `tests/testthat/test-habitat_key_322_pipeline.R`
   and `tests/testthat/test-frs_habitat_schema.R` (comments, and the names `richfield`,
   `richfield_aoi`, `richfield_wsg()`), and in #300's body. `data-raw/break_exits_85.R`
   already calls the same code `.burton`. The code stays; the name changes.

## Decided at the gate

### Answered by the owner at the plan gate, 2026-12-03 (issue #322 body)

Decisions 1 to 4 of this move. They stand, and this plan builds on them:

1. The unique key fresh enforces: the parent segment plus `id_segment`. Shipped in #360.
   The option the owner chose said: "If the extent key of decision 2 follows later, every
   table gets a second index then." So **each table fresh keys carries both indexes**,
   the older one and the one on the extent, on new tables and on existing ones. The
   draft of this plan asked that again; the plan review pointed to the recorded answer.
   It is reopened only if Phase 4's timings show the second index costs a link run more
   than the spread between runs, and then as an open decision with the numbers.
2. #300 after the first pull request: build the extent key next, in this move, as a
   second pull request. **This plan.**
3. A target that already carries a unique key fresh did not create is left alone.
4. Both assignment sites keep their values. `.frs_add_id_segment()` and
   `frs_break_apply()` do not change here either.

### Members

- **#218 is closed** (by #360, 2026-12-04), so it is left out of this plan, and the
  member re-check skips it. #300 is the one open member.

### The issue's comment of 2026-12-04

A backlog pass narrowed this batch's `data-raw/` line to the audit script and said a
different `data-raw/` path means the clash check runs again. This plan edits three
`data-raw/` scripts, all this move's own from the first pull request:
`data-raw/habitat_leftover_repro_322.R`, `data-raw/habitat_key_cost_322.R` and
`data-raw/habitat_key_audit_322.R`. Checked on 2026-12-23: no open pull request changes
any of them or any file under `R/`; the `Touches` lines of the open moves 10, 12 and 13
in `planning/backlog.md` name none of the three, and neither do the two moves the open
backlog pass adds. Move 10 shares `R/` files and waits on this move.

### Mechanism choices

No plan gate ran in this pane: the plan was drafted for the coordinator's plan gate.
These are mechanism choices made by the planning session on 2026-12-23, each with its
reason. The choices that are the owner's are under `## Open decisions`.

- **The extent arm is chosen from the tables, like the parent arm.** A new
  `.frs_extent_pair(conn, a, b)` beside `.frs_lfid_pair()`: TRUE only when both tables
  carry `linear_feature_id`, `downstream_route_measure` and `upstream_route_measure`.
  With it the match is the parent, both measures and the group, and `id_segment` is not
  part of it. Every other pairing keeps the match it has today, text unchanged
  (finding 8).
- **`.frs_key_match()` gains `extent` with no default**, as `lfid` has none: a default
  would make an omitted argument the id arm silently, which is the failure the
  enumeration test exists to catch (plan review). A site that stays on the id arm passes
  a literal `FALSE` and is named, with its reason, in that test.
- **`watershed_group_code` stays in the extent match.** No parent spans a group, so it is
  redundant on the Freshwater Atlas; it keeps the NULL-group refusal's reasoning true of
  both arms and lets a group-leading index serve both.
- **An intermediate carries both measures and the streams row's `id_segment`**
  (finding 1). A table built inside a call from the working streams table alone (the
  accessibility tables, the walk tables, the known-segments table) is still matched to
  the streams table by id: both sides are one run's.
- **`connect_extra` keeps its columns.** It is an exported contract of `frs_cluster()`
  (`id_segment`, `watershed_group_code`, `species_code`, and the parent where carried),
  and its rows are built from the streams table of the same call. It is matched to a
  streams alias or to an intermediate's streams id, never to a habitat row's id.
- **`frs_habitat_predicates()` gains `near_river_extent = FALSE`**, passed down to
  `.frs_near_river_sql()`. It is type-checked and never required, unlike
  `near_river_lfid`, which stops when a table is given without it: link's validator
  passes no such argument (plan review). `frs_habitat_classify()` resolves it itself,
  `.frs_extent_pair(conn, near_tbl, table)` after the walk; `frs_near_river()` returns
  the connection, so it cannot be asked.
- **A streams table the extent arm cannot use is refused before anything is written**,
  when the target carries or will carry the measures: a row with a NULL in either
  measure, or two rows with one extent. This follows the owner's answer for the same
  shape in move 1, where a row with no watershed group was written and then never read:
  refuse, do not read (`.frs_group_required()`). Without it a NULL-measure row is
  written and never matched, and a duplicate extent fails classify's `INSERT` on the new
  index with a bare database error. Phase 1 counts both on every streams table the
  session reaches; any on a table link numbered stops the phase (plan review).
- **A streams table without the measures writing into a target that has them is
  refused**, as the one-sided `linear_feature_id` mismatch is in
  `.frs_persist_delete_key()`, on the whole-group path as well. Written, its rows would
  hold NULL measures and no later read would match them, which is #353's shape for the
  new columns (plan review).
- **An older `near_river` table is migrated, not refused.** It gains the two columns;
  the walk that adds them rewrites its own pairs on its own ground, and rows for other
  ground keep NULL measures until their ground is walked, which every classify does
  before it reads them (finding 5). Decision 5 is about habitat tables only.
- **The columns keep the Freshwater Atlas names and take the streams table's types.**
  `.frs_opt()` has `measure_ds_col` and `measure_us_col`, read by `frs_classify()`,
  `frs_aggregate()` and `frs_point_snap()`; the long-format habitat path names both
  columns literally in every statement it sends (the draft said no option existed; the
  plan review corrected it). Reading them through the options is a change to that whole
  path and is not made here. A network without the three columns is unchanged.
- **Equality on the measures is exact.** They are copied `double precision` to
  `double precision` from the streams row a habitat row was classified from. Phase 1
  measures it on two runs' tables instead of assuming it.
- **The count of older rows is reported with `message()`, only when it is above zero.**
  Not a warning: link calls with `verbose = FALSE`, its working table is new every run,
  so it sees nothing, and nothing in a test-by-test comparison moves.
- **`to_barriers` and the two assignment sites do not change.**
- **The move's scripts are extended, not replaced**: the reproduction, the audit and the
  cost script, logs in `data-raw/logs/habitat_key_322/`, aggregate files only.
- **link's suite is compared on both sides**, by the `link-tests` workflow for the tests
  that need no database and by hand against a local fwapg for the rest, each side from
  its own temporary library (the method is in
  `planning/archive/2026-11-issue-318-watershed-group-keying/README.md`).

### How the open decisions are numbered and answered

The two decisions under the next heading are numbered 5 and 6, continuing the move's
own: decisions 1 to 4 were answered on 2026-12-03 and are recorded above. An answer to 5
or 6 is one written into the issue body in a `### Answered at the plan gate` subsection
dated 2026-12-23 or later. The subsection dated 2026-12-03 answers 1 to 4 and nothing
here. Decision 6 came from the plan review.

## Open decisions

5. **A habitat table written before this release has no route measures on its rows. What happens to those rows once a new run writes to that table?** The run adds the two columns; the older rows hold nothing in them. Under every option a table no new run writes to is read by id, as today, and your own SQL joining on `id_segment` is unaffected. Filling the older rows' measures from a streams table by id is not offered: it would write the misreading into the row.
   - (a) Recommended: the older rows stay in the table and are matched to no segment until a run classifies their ground and species again, or their whole group. So one run over a small area into a shared older table leaves every older row for all other ground unread by the cluster, connectivity, order-child and bridged overlay steps, with no error, until each area is run again; the run that adds the columns prints how many rows that is. No run is refused and nothing is deleted. It can be undone: dropping the two columns returns the table to the match by id.
   - (b) the way release 0.54.0 added the parent segment: a whole-group run rewrites its group, and a run over a custom area is refused, with the count and the remedy, while any row in the table has no measures. Older rows of groups not yet re-run are unread in the meantime, as in (a). A link run resumed on a working table an older fresh wrote is refused too, until that table is dropped. Nothing is deleted, and dropping the two columns undoes it.
   - (c) the older rows keep being read by id until none are left, and the table switches to the new match by itself after that. No run is refused and every row stays readable, but one species nobody classifies again keeps the whole table on the old match, so #300 stays open for older tables until a whole-group run or a drop. Nothing is deleted.
   If not answered: the build follows (a).
6. **`frs_habitat_overlay()` without a bridge joins your own table to the habitat table on the columns you name in `by`. When both tables carry the route measures and `by` joins on `id_segment` without them, refuse the call or leave it?** The same question was yours for the parent segment in move 1, and the answer then was to refuse.
   - (a) Recommended: refuse, as for the parent segment. Such a call stops with a message naming the two columns to add to `by`, where today it runs; no table is changed by the refusal, and a caller whose table has no measures is not affected. Every read fresh makes then matches on the extent, as decided on 2026-12-03.
   - (b) leave it and say so in the documentation. The call keeps running, and in this one mode a leftover row can still be updated as a different stretch than the one it describes. A row updated that way stays so until its ground is classified again.
   If not answered: the build refuses, as (a).

## Phase 1: Measure

Nothing in `R/` changes in this phase. Every number goes into `findings.md` with its date
and the kind of database it came from (a local fwapg built by `docker/`, or another the
session reaches). A number that disproves a finding above stops the phase and goes under
`## Open decisions`.

What the plan review changed: the site table gained its fourth verdict; the before
timings moved to Phase 4, where both arms run interleaved in one session; the NULL and
duplicate counts became a stop condition.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] Read the owner's answers to decisions 5 and 6: the issue body's last `### Answered at the plan gate` subsection, **only if it is dated 2026-12-23 or later**. Record them under "Decided at the gate" and take each answered one out of `## Open decisions` (the last one out takes the heading with it). An unanswered one follows its `If not answered:` line, and the pull request body says so.
- [ ] The site table. Parse the namespace, do not grep (`CLAUDE.md`, "Numbers in SQL text": a grep missed 14 sites once). List all 20 `.frs_key_match()` calls, the six inline `id_segment` joins the enumeration test allows, `.frs_near_river_sql()`, `.frs_known_segments()`, `.frs_cluster_extra()` and each of its callers, species discovery in `frs_cluster()` and `frs_habitat_overlay()`, the `.frs_wsg_in()` counts, and every statement that selects a habitat alias's `id_segment` or joins on one. Give each one of four verdicts in `findings.md`: (1) habitat row to streams row, takes the extent arm; (2) habitat row to an intermediate, the intermediate carries both measures and the streams id; (3) stays on id, both sides built from the working streams table in one call; (4) carried a habitat row's id onward, now carries the streams row's. Phases 2 and 3 work from this table.
- [ ] The premises, on a working streams table `frs_habitat()` builds over the test subtree and on one shaped as link builds them (ids 1..n, a unique index on `id_segment`): 0 rows with a NULL in either measure; 0 duplicate `(linear_feature_id, downstream_route_measure, upstream_route_measure)`; both measures `double precision`. Extend `data-raw/habitat_key_audit_322.R` to count the same two things on every streams-shaped table the connection reaches, split as its summary already splits them by who numbered the table, and to count the habitat tables that have rows and no unique key of an owner's (the tables decision 5 is about). Counts by shape, no schema names. **Any NULL measure or duplicate extent on a table link numbered stops the phase**: the refusal under "Mechanism choices" would then stop a link run, and that goes under `## Open decisions` with the counts.
- [ ] Exact equality: in `data-raw/habitat_leftover_repro_322.R`'s two runs, every habitat row of the second run joins exactly one row of its own streams table on the extent with `=`, and the 124 leftover rows the first pull request counted as matching both measures still do.
- [ ] The before-number for #300, on `origin/main`'s code: extend `data-raw/habitat_leftover_repro_322.R` to record what each reader does with the leftover bull trout rows against the second run's streams table: how many of the 67 same-start rows `frs_cluster(species = NULL)`, `frs_habitat_overlay()` with a bridge (its `from` built so that it would set a flag on those segments), `frs_order_child()` and `frs_habitat_connect()` read or change. Written to `repro_300_readers.csv`. A reader that changes none of the 67 here cannot make Phase 2's live test fail; note which, so that test is written against the readers that do.
- [ ] Finding 6: on a `pg_temp` fixture numbered as fresh numbers, a second `overwrite = FALSE` append of one parent cut at another measure is refused under the id key; record how many rows the extent key alone would admit.

## Phase 2: Tests first

New file `tests/testthat/test-habitat_extent_322.R`. Fixtures are `pg_temp` tables
(`tests/testthat/helper-synthetic.R`) wherever no real Freshwater Atlas rows are needed; a
live test uses `frs_test_tbl()` and `frs_test_label()` names. A catalog lookup on a temp
table filters on `pg_my_temp_schema()`.

What the plan review changed: six acceptance checks that could pass on today's code or
compare the code with itself were rewritten; the tests for the refusals under "Mechanism
choices" were added; the two-worker test moved to the red list.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] First, before any test is written: freeze as literals in the new test file the text `frs_habitat_predicates()` returns on `origin/main` for link's call (`near_river_table` given, `near_river_lfid = TRUE`, each stage, both models). A check written after Phase 3 would compare the code with itself.

Red before Phase 3:

- [ ] Pure, no database: `.frs_key_match(extent = TRUE)` equates the parent, both measures and the group and not `id_segment`, and with `extent = FALSE` returns today's text for both values of `lfid`; calling it without `extent` is an error; `.frs_unique_key_cols()` returns the extent key for each of the three tables when the columns are there; `.frs_near_river_sql()` in its extent form.
- [ ] After a first write, a habitat target and a `near_river` table carry both measures, equal with `=` to the streams row each row was written from. On a network with no `linear_feature_id`, and on a streams table without `upstream_route_measure` writing a **new** target, neither table gains a column.
- [ ] Each of the three tables carries **both** unique indexes after its first write, the one on the id and the one on the extent, found in `pg_index` by columns with `indisunique`, never by name. A table that already carries the first pull request's index gains the second on its next write and keeps the first. Two connections ensuring the keys on one table: the second issues no DDL; a lost race on the second index is accepted only when **that** index is there afterwards.
- [ ] A table that carries another unique index or primary key (link's persisted shape) gains neither index.
- [ ] A table holding two rows with one extent **and different `id_segment` values** is refused before anything is deleted, and the message names the extent columns (the first pull request's fixture copies a whole row, which the id key already refuses today). The same through `frs_habitat()`'s pre-classify check on an existing `to_streams`: refused before the job classifies, the shared habitat table unchanged. Once on a plain connection and once inside a caller's `dbBegin()`, where the refusal must arrive as itself.
- [ ] The streams-table refusals: a working streams table with a NULL in either measure, and one with two rows of one extent, are each refused by `frs_habitat_classify()` before the habitat target, the `near_river` table or any index is touched; a streams table without the measures writing into a target that has them is refused on the custom-area path and on the whole-group path.
- [ ] The leftover fixture, one current streams table and habitat rows for a second species written from an earlier cut of the same parents. It holds three kinds of row: same parent, same id and same start with another end; same extent with a **different** id, where that id is also held by another current segment of the parent; an extent no current segment has. For each reader in turn (every `frs_cluster()` direction, with and without `connect_extra`; each connectivity pass `frs_habitat_connect()` runs, `known` given and not, `.frs_connected_waterbody()` and `.frs_bucket_connected()` among them; `frs_habitat_overlay()` with a bridge; `frs_order_child()`; the `near_river` predicate inside `frs_habitat_classify()`): the first and third kind are neither read nor changed, and the second is read and changed exactly as the current species' row on that segment would be. One test per site of Phase 1's table, so a site left on the id arm, or a write-back matched on a stale id, fails by name.
- [ ] The live form, beside the fixture in `tests/testthat/test-habitat_key_322_pipeline.R`: two `frs_habitat()` runs into one shared `to_habitat`, coho and bull trout then coho alone; the readers Phase 1's `repro_300_readers.csv` shows changing same-start, other-end bull trout rows leave every one of them as it was.
- [ ] Older tables, as decision 5 settles: the fixture is a habitat target with rows and no measure columns. Under (a): a custom-area run and a whole-group run both complete; the rows they do not rewrite hold NULL measures and are matched by no reader; `message()` carries their count, and no message is sent when the count is zero; a link-shaped second classify over the same table (same species, `wsg_code` unset) completes and leaves no row without measures. An older `near_river` table gains the columns and is not refused.
- [ ] Direct-mode `frs_habitat_overlay()`, as decision 6 settles. Under (a): a `by` on `id_segment` that leaves out the measures is refused when both tables carry them, with the message naming both columns, and runs as today when `from` carries neither.
- [ ] The enumeration tests in `tests/testthat/test-habitat_partition_293.R`: every `.frs_key_match()` call passes `extent`, taken from `.frs_extent_pair()` or the symbol set from it, or a literal `FALSE` at a site the test names with its reason; the call count is pinned again; each inline `id_segment` join still allowed has a justification that is true under the extent arm (the one in `.frs_connected_waterbody()` is not, as written today).
- [ ] A two-worker test in `tests/testthat/test-frs_habitat_schema.R` (two watershed groups, one shared `to_habitat`, inside `local_frs_test_schema()`): both groups' rows carry measures and the table carries both indexes. It runs the installed package, so it probes a daemon for `.frs_extent_pair` and skips without it.

Green before and after:

- [ ] Equivalence on one run's tables, for the id arm: for every reader in the list above, the habitat flags on a habitat table with no measure columns are what they are on `origin/main`. After Phase 3 the same test also runs each reader on a copy that carries the measures and compares the two row by row. The fixture includes a segment broken into three, and a base row whose id equals another parent's derived id in the same group.
- [ ] `tests/testthat/test-sql_baseline_323.R` passes with its fixture untouched: the id arm's SQL is byte-identical (finding 8). The fixture is not regenerated.
- [ ] `frs_cluster()` and `frs_order_child()` on a streams table and a habitat table with an owner's primary key and no measure columns (link's persisted shape) give the flags they give on `origin/main`.
- [ ] `frs_habitat_predicates()` called as link calls it returns the frozen literals; `tests/testthat/test-link_exports.R` and `tests/testthat/test-link_contract.R` pass unchanged.
- [ ] The first pull request's tests, `tests/testthat/test-habitat_key_322.R` and `tests/testthat/test-habitat_key_322_pipeline.R`, pass; an expectation that a table carries exactly one unique index is the only kind that moves.

## Phase 3: Carry the measures and match on them

What the plan review changed: the ensure step's three one-key assumptions are named
(the blocker); the two refusals; where classify gets `near_river_extent`; that every
statement change sits behind the flag.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] `R/utils.R`: `.frs_extent_pair()`; `.frs_key_match(hab, streams, lfid, extent)`.
- [ ] `R/utils.R`, the keys (finding 7). `.frs_unique_key_cols()` returns the keys a table should carry, the id key and, where the columns are there, the extent key. `.frs_unique_key_ensure()` works key by key: the index name carries the key as well as the table's hash; the early return and the lost-race re-read both test "**this** key is among the table's unique indexes", never "some unique index exists"; a table that carries a unique index or primary key that is neither of fresh's two keys is left alone, as decision 3 of 2026-12-03 says. The duplicate count before each build and the refusal stay, once per key, and every read of `pg_index` still comes before any DDL, so a caller's open transaction is not aborted by a failed `CREATE`.
- [ ] `R/utils.R`, `.frs_habitat_target()`: the `CREATE` and the migration add both measure columns when the streams table carries the three extent columns, typed as the source's; the two refusals under "Mechanism choices" run here, before the `CREATE`, the `ALTER` and the indexes; older rows as decision 5 settles; it returns `extent` beside `lfid`. `.frs_persist_streams()` and both `frs_habitat()` job bodies ensure both keys on `to_streams`.
- [ ] `R/frs_habitat_classify.R`: the `INSERT` writes both measures from `s`; `near_river_extent` is resolved after the walk and passed to the predicates; roxygen for the output columns, for `table` (measures set and extents distinct) and for `overwrite` (what a leftover row is now).
- [ ] `R/frs_near_river.R`: `.frs_near_river_check_shape()`, `.frs_near_river_table()` and the walk's `INSERT` carry the measures (the insert already joins the streams table when the parent is carried); an older table is migrated as "Mechanism choices" says.
- [ ] `R/utils.R` and `R/frs_habitat_predicates.R`: `.frs_near_river_sql(extent =)`, threaded through `.frs_rule_to_sql()` and its callers from `frs_habitat_predicates(near_river_extent = FALSE)`: type-checked when given, never required.
- [ ] The readers, site by site from Phase 1's table: `R/frs_cluster.R`, the connectivity passes in `R/frs_habitat.R`, `R/frs_habitat_overlay.R` (bridge mode, and direct mode as decision 6 settles), `R/frs_order_child.R`. Each resolves `extent` once beside `lfid` and passes it. **Every change to a statement's text sits behind `extent`**, so the id arm sends what it sends today (finding 8): an intermediate gains its measure and streams-id columns only on the extent arm. Species discovery and the progress counts keep their scope by parent.
- [ ] `devtools::document()`; `pkgdown::check_pkgdown()` (no export is added; one gains an argument).
- [ ] Prove each guard fires with `dev/mutation_sweep.R` and new site lists `dev/mutation_sweep_sites_habitat_extent_322.csv` (one per test file that reaches a site, as the first pull request did): the extent arm at each reader site, each intermediate's carried columns, each writer's two columns, the test in `.frs_extent_pair()`, each ensure call and its this-key test, both refusals, the default of `near_river_extent`. Every site is caught by a test, or the gap is closed. The table goes in `findings.md`.
- [ ] `/code-check` left to the branch review in Phase 6.

## Phase 4: link is unchanged

The owner's standing requirement: a fresh change must not change link's outputs or stop a
link run.

What the plan review changed: the comparison's input is named; `near_river` rows are
compared on their own key; the timings run both arms interleaved here and reach the
lake-adjacent statement.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] List every fresh function link reaches: its exported calls (`lnk_preflight_fresh()` lists them), the internals it takes through `getFromNamespace()` (`tests/testthat/link_internals.R`), and what those call. Diff each against `origin/main` and name the ones that changed. No formal is removed or reordered; `frs_habitat_predicates()` gains one at the end with a default.
- [ ] Same input, two codes. The input is a copy of one watershed group's working tables as link leaves them before it classifies (`streams`, its breaks table, `barrier_overrides`, the known-habitat table), taken from a link working schema where the session reaches one; otherwise built with fresh: a group segmented by `frs_network_segment()`, renumbered 1..n in `(blue_line_key, downstream_route_measure)` order with a unique index on `id_segment`, its breaks table beside it, and `barrier_overrides` and a known-habitat table sampled from its own rows. The findings say which it was. On two copies of it, run link's sequence with link's arguments as `lnk_pipeline_classify()` and `lnk_pipeline_connect()` pass them (`known` included, the one path to the `connect_extra` statement), once from a worktree of `origin/main` and once from the branch, each loaded from its own tree. Every habitat flag identical row by row on `(id_segment, species_code)`, and every `near_river` distance on `(id_segment, measure, threshold, distance_max)`, or the difference explained. One large group, not only the test subtree.
- [ ] A run resumed at its classify step on tables an older fresh wrote (the habitat table present, with rows and no measure columns): completes under decision 5 (a), with every row carrying measures afterwards and no message.
- [ ] The timings, in this one session, on that input and on a second group with sockeye or kokanee and a large lake, so the lake-adjacent spawning statement runs (the one release 0.61.3 sped up; two more equality columns lower its row estimate): each step of link's sequence from the two trees, run A B B A, `pg_stat_activity` idle first. Extend `data-raw/habitat_key_cost_322.R`, which the first pull request committed and never ran, and write `cost.csv`. A step slower on the branch by more than the spread between its two runs is reported in the pull request body with its plan (`EXPLAIN (ANALYZE, BUFFERS)`); one that an index on the extent does not bring back goes under `## Open decisions` and the phase stops there, and so does a second index that costs more than the spread (decision 1 above).
- [ ] link's test suite against fresh `main` and against this branch, each from its own temporary library holding link's `main`, compared test by test. Every status and pass count identical, or the difference explained.
- [ ] Not run, and said so in the pull request: a full link pipeline per watershed group, which needs link's provincial persist schema.

## Phase 5: Say what is true

What the plan review changed: #300's body carries the creek's wrong name too; the issue
bodies say what the pull request does, not that it shipped, and #322's answered
subsections stay; the notes say what species discovery and the progress counts still do.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] The after-number for #300: `data-raw/habitat_leftover_repro_322.R` again on the branch. The same-start, other-end rows are read and changed by no reader; the rows matching both measures are read as their segment. Both runs' counts stay in `data-raw/logs/habitat_key_322/`.
- [ ] `research/id_segment_identity.md`: the extent match and where it applies; both keys; what an older table's rows do (decision 5); the before and after counts; that the misreading is closed on tables carrying the measures and which tables do not; that `frs_cluster(species = NULL)` still discovers a species present only as leftover rows and acts on the ones whose extent is a current segment's, and that the progress counts include rows no read matches; the header and each section touched re-dated. `research/README.md`'s row changes with it.
- [ ] `CLAUDE.md`, above the convention marker: "Generated column names" (the shared-table bullet, the unique-index bullet), Key Patterns' `.frs_key_match()` line, and "Output table structure"'s `{to_habitat}` columns.
- [ ] Every sentence in `R/` and `man/` that says how a habitat or `near_river` row is matched to its segment, listed with a verdict: `R/frs_habitat_classify.R`, `R/frs_near_river.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat.R`, `R/frs_cluster.R`, `R/frs_order_child.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, and any other a parse of the roxygen finds. `frs_break_apply()`'s says that habitat rows classified before a break no longer match the segments it cut. `devtools::document()`.
- [ ] The creek (finding 9): confirm the name of `100.190442.999098.995997.058910.432966` with one query of the Freshwater Atlas (`gnis_name`, and the watershed group), then correct the four files the issue lists, comments and the `richfield*` names in `tests/testthat/test-frs_habitat_schema.R` included, and #300's body. List every other "Richfield" in `R/`, `tests/`, `data-raw/` and `research/` beside the code it sits with, and leave the ones on the real Richfield Creek. Then take the "To fix with the second pull request" section out of #322's body.
- [ ] `NEWS.md`: one bullet under the development heading: what habitat and `near_river` rows now carry, what a read matches on and where it still matches on the id, the second unique index, what is now refused (a streams table with a NULL measure or a repeated extent, a one-sided table pair, and direct overlay as decision 6 settles), what happens to an older table's rows, and that a leftover row can no longer be read as another stretch. No version change; `Bump: minor` goes in the pull request body.
- [ ] Issue bodies, edited and not appended: #300 gains the before and after counts and says the extent match is in this move's second pull request; #322's body keeps every `### Answered at the plan gate` subsection. Neither says "shipped": the merge reconciles them.
- [ ] `lintr::lint_package()` compared per file against a worktree of `origin/main`.

## Phase 6: Review, archive, pull request

What the plan review changed: `origin/main` is merged before the final test run, since
an open pull request changes `tests/testthat/helper-db.R`.

- [ ] Before building: the backlog's members re-check for batch 2, as /planning-init step 4 gives it, skipping 218
- [ ] `git fetch` and read what landed on `main` while the branch was built; merge `origin/main`, never rebase.
- [ ] `devtools::test()` on the committed, merged tree, nothing edited while it runs; `NOT_CRAN=true` on any single-file re-run.
- [ ] The two-worker test against an installed copy: `R CMD INSTALL --library=<lib> .`, then `testthat::test_file()` with `load_package = "installed"`, and the record says PASS, not SKIP.
- [ ] `/code-check branch`, three rounds at least, ending on a list of every claim the branch writes with its evidence.
- [ ] `/planning-archive`, the README carrying `## Measurement` and `## Evidence` (`data-raw/logs/habitat_key_322/*`).
- [ ] `/gh-pr-push`: the body closes #300 and the umbrella #322, says which of decisions 5 and 6 were answered and which followed their default, and carries `Bump: minor`.

## Owed at the end (reported, done after merge)

- [ ] link's own pre-run check at its next fresh pin bump, which is where a full pipeline per watershed group runs against this release.
- [ ] link's variants build script compares a digest of whole `streams_habitat` rows with one recorded from a base run, so a base built under an older fresh has to be rebuilt once link pins this release; tell link when the pin moves.
- [ ] The audit's new counts on any database the build session could not reach.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **A leftover row is no longer read as another stretch:** Phase 2's leftover fixture, one test per reader site, and the reproduction's before and after counts (Phases 1 and 5).
- **Every site moved, and none was left carrying a stale id:** Phase 1's parsed site table with its four verdicts, the enumeration tests, and Phase 3's mutation sweep.
- **Rows carry the right measures:** Phase 2's writer tests and Phase 1's exact-equality count.
- **Both keys are built, and a second key is never silently skipped:** Phase 2's index tests, by columns, on new tables and on ones the first pull request keyed.
- **link is unchanged:** Phase 4's function diff, the same-input comparison from two trees, the resumed-run check, the persisted-shape and frozen-predicate tests of Phase 2, the interleaved timings, and link's suite compared test by test.
- **Older tables behave as decided:** Phase 2's older-table tests, written for the answer to decision 5.
- **The record is true:** Phase 5's claim list, and the creek's name read from the Freshwater Atlas.
