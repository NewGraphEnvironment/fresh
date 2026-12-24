# Findings — Backlog move 5: id_segment identity at assignment (#322), second pull request

## Issue context

**If we do it:** persisted habitat tables get a key that cannot collide. **If we never do:** orphaned rows keep another run's id_segment, and no constraint catches a duplicate.

This is move 5 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 5, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

## Batch 2: id_segment identity at assignment

**Why here:** Both need one key design for persisted habitat tables. #218's original unique index is unsafe: 81 of 275 derived ids collide inside one group, so the key has to include `linear_feature_id`.

**Touches:** `R/utils.R`, `R/frs_break.R`, `R/frs_network_segment.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`, `R/frs_near_river.R`, `research/id_segment_identity.md`, `data-raw/`, `CLAUDE.md`

**To decide at the gate:**

- The unique key for persisted habitat tables (stored data: the owner's call at the plan gate).
- A migration, or an orphan audit, for rows #300 describes.

| issue | title |
|---|---|
| #218 | Document and enforce that id_segment is unique only within a watershed group |
| #300 | An orphaned species' habitat rows survive custom-AOI runs, and keep an id_segment from the run that wrote them |

## Decisions

### Answered at the plan gate, 2026-12-03

- 1 The unique key fresh enforces on the tab: a
- 2 What happens to #300 after this pull req: b
- 3 A target that already carries a unique k: a
- 4 The move is named for assignment, and th: a

### Two pull requests (decision 2, (b))

1. **First:** the unique key on the three tables fresh writes, and the audit of the key and of #300's leftover rows. Closes #218.
2. **Second, in this move:** habitat and `near_river` rows carry both route measures, and every read and the unique key match on the extent `(linear_feature_id, downstream_route_measure, upstream_route_measure)`. Closes #300, and this issue.


### To fix with the second pull request: a creek name

`research/id_segment_identity.md`, `data-raw/habitat_leftover_repro_322.R`, `test-habitat_key_322_pipeline.R` and `test-frs_habitat_schema.R` call the subtree `100.190442.999098.995997.058910.432966` Richfield Creek. It is Burton Creek's, in the Adams River group (ADMS); Richfield Creek is `400.431358.773280`, in Bulkley. The code is the one the measurements used, so only the name is wrong. Found while building #325.


### Comments on the issue

- 2026-12-03: the claim comment for the first pull request's session. A report, nothing asked.
- 2026-12-04: a backlog pass narrowed this batch's `data-raw/` line in `planning/backlog.md`
  to the audit script, and said a different `data-raw/` path means the clash check runs
  again. Taken up in `task_plan.md`, "The issue's comment of 2026-12-04".

## Exploration, 2026-12-23 (`origin/main` at 46ab47b3, v0.63.0)

Read, not measured. Phase 1 of the plan measures what a build rests on.

### Where a habitat row is matched to a segment

- `.frs_key_match(hab, streams, lfid)` in `R/utils.R` builds every such join: `id_segment`,
  `watershed_group_code`, and `linear_feature_id` when `lfid` is TRUE. `.frs_lfid_pair()`
  decides `lfid` from the two tables' columns.
- 20 call sites, pinned by "no habitat key is built with the parent segment switched off"
  in `tests/testthat/test-habitat_partition_293.R`: `R/frs_cluster.R` (11),
  `R/frs_habitat.R` (7, the connectivity passes), `R/frs_habitat_overlay.R` (1, bridge
  mode), `R/frs_order_child.R` (1).
- Six inline `id_segment` joins, in four functions, are allowed by "no habitat-to-streams join is left spelled
  inline" in the same file: `frs_habitat_classify` (1, the accessibility table),
  `.frs_bucket_connected` (2, streams to a downstream trace), `.frs_connected_waterbody` (2,
  one of them `q.id_segment = h.id_segment`, justified as "`h` is already pinned to a row
  of `table` by the key"), `.frs_near_river_sql` (1).
- `frs_cluster()`'s `connect_extra` is an exported contract: `id_segment`,
  `watershed_group_code`, `species_code`, and `linear_feature_id` where carried.
  `.frs_known_segments()` builds one from the bridge inside a call.

### Where rows are written

- `frs_habitat_classify()` (`R/frs_habitat_classify.R`): the per-species `INSERT` selects
  `s.id_segment`, the parent when carried, the group, the species and the flags from the
  working streams table `s`. The target is created and migrated by `.frs_habitat_target()`
  (`R/utils.R`), which adds `linear_feature_id` only when the source carries it, then runs
  the NULL-key guard on the delete key and `.frs_unique_key_ensure()`.
- `frs_near_river()` (`R/frs_near_river.R`): the walk's `INSERT` already joins the streams
  table when the parent is carried. `.frs_near_river_check_shape()` refuses a table whose
  shape disagrees with the streams table's and says to drop it: the table is a cache a
  re-run rebuilds.
- `.frs_persist_streams()` (`R/utils.R`) writes `to_streams` as a copy of the working
  table, so it already holds both measures.
- The delete key does not change with this work: a custom area deletes by
  `linear_feature_id` scoped to the species or pairs it writes, a whole group by
  `watershed_group_code`. So a row with no measures is still removed when its ground and
  species are written again.

### The unique key as it stands

- `.frs_unique_key_cols()` returns `(linear_feature_id, id_segment)` plus the table's extra
  columns, or `(id_segment, watershed_group_code)` plus them without the parent.
- `.frs_unique_key_ensure()` returns with no DDL when the table has **any** unique index or
  primary key. So a table keyed by the first pull request would never gain a second key
  unless the ensure step can tell fresh's own index from an owner's.

### link (`main` at 750690a8, fresh pinned at v0.61.3)

- `lnk_pipeline_classify()` drops `<schema>.streams_habitat_near_river`, then calls
  `frs_habitat_classify(table = <schema>.streams, to = <schema>.streams_habitat, ...)`
  with `wsg_code` left at `NULL`, then `frs_habitat_overlay()` with a bridge and
  `frs_order_child()`. `lnk_pipeline_connect()` calls `frs_habitat_connect()`.
- `lnk_pipeline_run()` drops `streams` and `streams_habitat` at the start of a run, and
  `lnk_pipeline_prepare()` drops both again.
- `lnk_persist_write()` copies named columns out of `streams_habitat` and
  `streams_habitat_near_river` into tables `lnk_persist_init()` created, keyed on
  `(id_segment, watershed_group_code)`. Its own readers join on those two columns.
- `lnk_habitat_validate()` calls `frs_habitat_predicates(near_river_table = <its
  persisted table>, near_river_lfid = TRUE)`.
- No open issue or pull request in link names `streams_habitat` together with
  `id_segment` (searched 2026-12-23).

### What the first pull request measured (its archive README)

- #300 reproduced: of 864 leftover bull trout rows, 673 name no current segment, 67 a
  segment with the same start and another end, 124 match both measures.
- 432 tables on three databases: 0 duplicate key groups, 0 NULL key columns, 0 leftover
  rows in 236 name-paired tables.
- Not run then: `data-raw/habitat_key_cost_322.R`, and a full link pipeline per group.

### The creek

`100.190442.999098.995997.058910.432966` appears in 12 test and script files. Four call it
Richfield Creek (the issue lists them); `data-raw/break_exits_85.R` calls it `.burton`.
Other "Richfield" hits (`R/frs_aggregate.R`, `R/frs_classify.R`, `R/frs_habitat.R`) were
not checked against a code.

## Plan review, 2026-12-23

The review's findings and their verdicts are in `planning/active/review-plan.md`. What it
corrected in the notes above, each probed against the code:

- `.frs_opt()` does hold two column-name options, `measure_ds_col` and `measure_us_col`
  (`R/utils.R`), read by `frs_classify()`, `frs_aggregate()` and `frs_point_snap()`. The
  long-format habitat path names both columns literally.
- link's persisted `near_river` table carries `linear_feature_id` and a five-column
  primary key; it has no route measures.
- link's variants build script (`data-raw/habitat_variants_build.R` in link) takes an md5
  over every column of `streams_habitat` rows and stops when a re-classify does not
  reproduce a recorded base digest. Two more columns change it.
- `tests/testthat/helper-sql_baseline_323.R` stands in for `.frs_cols_of()` with three
  columns, so the SQL baseline runs the id arm only.
- `.frs_unique_key_ensure()` names its index from the table alone and its lost-race
  handler accepts any unique index, so a second key would be skipped silently.
- The three cluster write-backs match a habitat row to an intermediate that carries
  `h.id_segment` and the start measure only.
- Both packages set the measures of a working streams table from the geometry's end
  points (`frs_col_generate()`), before classify; link changes nothing between classify
  and persist.
- An open pull request changes `tests/testthat/helper-db.R`.

## Phase 1: measured, 2026-12-24 UTC (`R/` as on `origin/main` at 1b938350, v0.63.1)

What moved on `main` since the park: `tests/testthat/helper-db.R` changed only the fwapg
gate helpers, and `NEWS.md`, `CLAUDE.md`, `research/README.md` and `planning/backlog.md`
gained other work's text. Nothing a phase here edits in code moved; the plan stands.

### The premises hold (local fwapg, and a second fwapg the session reaches)

`data-raw/habitat_key_audit_322.R <out> <label> extent`; files `*_extent_summary.csv`.

| streams-shaped tables | tables | rows | NULL measure | repeated extents | not double precision |
|---|---|---|---|---|---|
| numbered by link | 177 | 59,579,161 | 0 | 0 | 0 |
| numbered by fresh | 3 | 22,059 | 0 | 0 | 0 |
| empty | 2 | 0 | | | |

So the refusal of a streams table with either defect stops no link run on what these
databases hold, and the stop condition is not met. The working tables of the two
reproduction runs (864 and 464 segments) hold too.

Tables decision 5 is about, those with rows and no key of an owner's: 127 habitat tables
(75 without the parent segment) and 75 `near_river` tables; 25 `near_river` tables carry an
owner's key. None holds route measures. The third database of the first pull request was
not read.

### The before-number for #300 (`repro_300_readers_before.csv`)

864 leftover bull trout rows, read against the second run's 464 segments. Each reader ran
on its own copy, set up so that it changes every row it matches.

| rows, by the segment each was written for | rows | changed by each of the four readers |
|---|---|---|
| same start, other end (`start_only`) | 67 | 67 |
| that very segment exists now (`same_extent`) | 287 | 124 |
| no current segment is that stretch (`gone`) | 510 | 0 |

The four are `frs_cluster(species = NULL)`, `frs_habitat_overlay()` with a bridge,
`frs_order_child()` and `frs_habitat_connect()`. All four misread all 67, so the live test
can be written against any of them. The 163 other `same_extent` rows describe a current
segment under another run's id and are read by nothing today; the first pull request
counted them among its 673 `no_match` rows.

### Finding 6, confirmed

One parent cut at 400 m, then a second append cut at 700 m, ids as fresh gives them: the id
key refuses the append, the extent key alone admits both rows (4 rows for one parent). Both
indexes together refuse it.

### The creek

`100.190442.999098.995997.058910.432966` is Burton Creek, ADMS, and `400.431358.773280` is
Richfield Creek, BULK, read from `whse_basemapping.fwa_stream_networks_sp`.

### The site table

Parsed from the namespace. Verdicts: (1) habitat to streams, takes the extent arm; (2)
habitat to an intermediate, which on the extent arm carries both measures and the streams
id; (3) stays on id, both sides from the working streams table in one call; (4) carried a
habitat row's id onward, now carries the streams row's.

| site | verdict |
|---|---|
| `.frs_cluster_upstream()` `h`-`s`, `h2`-`st` | 1 |
| `.frs_cluster_upstream()` write-back `h`-`c` | 2; the CTE selected `h.id_segment` (4) |
| `.frs_cluster_downstream()` `h`-`s`, `h2`-`s` | 1 |
| `.frs_cluster_downstream()` write-back `h`-`c` | 2; the CTE selected `h.id_segment` (4) |
| `.frs_cluster_both()` `h`-`s`, `h2`-`st` twice | 1 |
| `.frs_cluster_both()` write-back `h`-`c` | 2; the temp table selected `h.id_segment` (4) |
| `.frs_cluster_extra()` on `st` / `s` (4 callers) | 3: rows built from the streams table |
| `.frs_cluster_extra()` on `h` (phase 1 protection) | 4: matched to `c`'s streams id on the extent arm |
| `.frs_bucket_connected()` `h`-`s` | 1 |
| `.frs_bucket_connected()` two joins to the trace | 3 |
| `.frs_distance_filter()` `h`-`s`, `hr`-`r` | 1 |
| `.frs_connected_waterbody()` `h`-`s`, `hr`-`s2` twice, `hs`-`s3` | 1 |
| `.frs_connected_waterbody()` `c`-`su` | 3: two CTEs of streams ids |
| `.frs_connected_waterbody()` `q`-`h` | 4: `q` holds streams ids, so it is matched to `s` |
| `frs_habitat_overlay()` bridge `h`-`s` | 1 |
| `frs_habitat_overlay()` direct mode | refused as decision 6 says |
| `frs_order_child()` `h`-`s` | 1 |
| `.frs_near_river_sql()` `n`-`s` | 1, by its own `extent` argument |
| `frs_habitat_classify()` `s`-`a`, `frs_near_river()` `s`-`w` | 3 |
| `.frs_known_segments()` | 3: writes streams ids, joins on none |
| species discovery in `frs_cluster()` | scoped by parent, unchanged |
| species discovery in `frs_habitat_overlay()` | the whole table, unchanged |
| the `.frs_wsg_in()` counts | scoped by parent, unchanged |

20 `.frs_key_match()` calls: 19 take `extent`, one (`.frs_cluster_extra()`) a literal
`FALSE`.

### Notes carried into the next phases

- Two fwapg databases were reachable and idle on 2026-12-24. Both hold the ADMS, BULK,
  KISP, KOTL and MORR stream rows, so Phase 4's large group can be built on either.
- link's `main` was at b3b2dacd on 2026-12-24 (the plan read 750690a8), with fresh still
  pinned at v0.61.3. Phase 4 lists what it reaches from the newer commit.
- link's habitat joins (`lnk_compare_run()`, `lnk_compare_rollup()`) name their columns and
  join on `id_segment`, so two more columns on a habitat table reach none of them. Its
  validator calls `frs_habitat_predicates()` with `near_river_table` and `near_river_lfid`
  only, so `near_river_extent` must keep a default.
- `R/frs_cluster.R` on the extent arm: each intermediate selects `s.id_segment` in place of
  `h.id_segment` and adds `s.upstream_route_measure`; the phase 1 `connect_extra` protection
  in `.frs_cluster_both()` matches on the intermediate's alias, not on `h`.
- `.frs_connected_waterbody()`: the `q.id_segment = h.id_segment` test becomes
  `s.id_segment` on the extent arm.
- The fixtures `pg_temp.nr_streams` and `pg_temp.bkt_streams` carry no
  `upstream_route_measure`, so today's tests stay on the id arm. Phase 2's fixtures add it.

## Phases 2 and 3, as built (2026-12-24)

- The leftover fixture is generated, not hand-written: 40 segments, eight seeds, one habitat
  table holding rows for current segments, rows sharing a segment's id and start with another
  end, and rows at an extent no segment has. Every one of the 12 reader calls misread it on
  `origin/main` in at least 2 of the 8 seeds; on the branch none does. One test runs them all
  and names the reader and seed, and a second reads the statements each sends for a habitat
  alias's `id_segment`.
- The key helpers: `.frs_unique_key_cols()` keeps its return and `.frs_unique_keys()` lists the
  id key and the extent key, since tests pin the first.
- Two mechanism choices made while building: a target whose measure columns have another type
  than the source's is refused (a measure kept in fewer digits equals no segment's), and a
  target that carries the parent and either measure refuses a source lacking part of the
  extent, on the whole-group path too.
- The older-row message counts what still holds NULL once the run is over, so a run that
  rewrites every row says nothing. It is sent as the call ends even when the call fails, since
  only the run that adds the columns knows they are new.
- The frozen SQL of #323 caught one fault: with no parent column the cluster statements became
  zero-length (`paste0(NULL, NULL)` is `character(0)`). Fixed, and each reader is now run on a
  table with no parent.
- link's `main` at b3b2dacd differs from the 750690a8 the plan read in `DESCRIPTION` and one
  test file only, so the plan's link findings hold.
- After-number for #300, `repro_300_readers_after.csv`: each of the four readers changes 0 of
  the 67 same-start rows (67 before), 287 of 287 same-extent rows (124 before) and 0 of 510
  others (0 before).
- fresh's `CLAUDE.md` is 42 KB above the marker; design records there could move to
  `research/`. Not part of this branch.

## Phase 5: sentences on how a row meets its segment, each with a verdict (2026-12-24)

Rewritten: `frs_habitat_classify()` (`table`, `to`, `overwrite`, the view example),
`frs_near_river()` (`to`), `frs_habitat_predicates()` (`near_river_extent`),
`frs_habitat_overlay()` (both join modes, the bridged example), `frs_cluster()` (`habitat`,
`connect_extra`), `frs_order_child()` (the SQL shown, the paragraph on both tables),
`frs_habitat()` (`to_streams`' indexes, `to_habitat`), `frs_network_segment()` (the example's
comment), `frs_break_apply()` (`segment_id`: rows classified before a break match nothing).
Read and still true: `frs_feature_index()` and `frs_network_features()`, which join streams
tables, not habitat rows.

The creek: `100.190442.999098.995997.058910.432966` is Burton Creek (ADMS), corrected in the
four files. `frs_habitat()`'s custom-area example labelled the South Thompson River's code
`richfield`; now `south_thompson`. Left: `frs_classify()` and `frs_aggregate()`, whose blue line
360788426 is Richfield Creek (BULK).

## Phase 4 and 5: what was measured before the review's fixes (2026-12-24 UTC)

- **What link reaches** (`data-raw/break_exits_85_link_reach.R`): 24 entry points; 146 functions
  on main, 154 on the branch. Changed bodies: `.frs_bucket_connected`, `.frs_cluster_both`,
  `.frs_cluster_downstream`, `.frs_cluster_extra`, `.frs_cluster_upstream`,
  `.frs_connected_waterbody`, `.frs_distance_filter`, `.frs_habitat_target`, `.frs_key_match`,
  `.frs_near_river_check`, `.frs_near_river_check_shape`, `.frs_near_river_sql`,
  `.frs_near_river_table`, `.frs_rule_to_sql`, `.frs_rules_to_sql`, `.frs_unique_key_ensure`,
  `frs_habitat_classify`, `frs_habitat_overlay`, `frs_habitat_predicates`, `frs_near_river`,
  `frs_order_child`. Only on the branch: the eight new helpers. None only on main.
- link's `default` config passes no known spawning to `frs_habitat_connect()`; its `bcfishpass`
  config does, so that one is needed to reach the `connect_extra` statement.
- Whole-sequence seconds on a busy database, main / branch / branch / main: 202, 208.7, 258.4,
  215.4. Not a result: the runs shared the server with other work, and no rows were compared.
- An older `near_river` table gains the measure columns with no message: rows for other ground
  are read only by their own job's classify, which walks them again.
- A target carrying the parent and either measure is refused by a whole-group source without the
  parent. That covers part of #353; a target with the parent and no measures is still as #353 says.
- Two things that cost a retry. RPostgres raises a server NOTICE as an R message, so a live
  `expect_no_message()` needs `SET client_min_messages = warning` first. And
  `paste0(if (FALSE) "a", if (FALSE) "b")` is `character(0)`, which makes `sprintf()` return a
  zero-length statement: a SQL fragment built from optional `if` pieces needs `else ""` on each.
- **link's suite** (link `main` b3b2dacd, 106 files, local fwapg), fresh `main` ac86f09c against
  the branch at af42ad3e, before the review's fixes: 1,796 tests and 8,332 expectations on each
  side, 0 failing, 10 skipped, every row identical. The branch side is to be run again on the
  final code.
- **link's classify and connect on both builds, one input** (`data-raw/habitat_extent_link_322.R`,
  branch at cdc2d117). MORR under `default`: 202,076 habitat rows and 4,626 `near_river` rows, none
  unpaired and none different; a run resumed over the older tables gives the same rows, 0 without
  measures, no message. Seconds, run in the order main, branch, branch, main: 148.6, 136.1, 129.4,
  148.3 in all; classify 39.4, 41.0, 37.9, 35.0, inside main's own spread; connect 109.1, 94.9,
  91.3, 113.2. No step is slower than the spread.
- The first try at BULK under `bcfishpass` stopped on the `main` side: the config reads
  `barriers_subsurfaceflow`, which that stored run of link had not built. The script now has
  link's own step build it, in both copies.
- **Lint**, per file, linter and source line against `main`: 2,028 there, 2,246 here. What the
  branch adds is indentation and brace style, which the package carries already, and one
  `object_usage_linter` on a shared test helper that lintr does not see.
- BULK under `bcfishpass` (sockeye, and the known-spawning trigger passed): 300,013 habitat rows,
  none unpaired and none different; resumed over an older table, the same rows, 0 without
  measures, no message. Seconds, main, branch, branch, main: 75.6, 81.7, 82.9, 76.0 in all;
  classify 41.3, 47.2, 48.9, 43.0; connect 34.1, 34.2, 33.7, 32.7. **Classify is slower on the
  branch by more than the spread** (48.0 against 42.1, spread under 2). A first set of runs, with
  a lint run beside them, gave 45.0 against 41.3.
- **Where it goes.** Every statement of classify timed on BULK, each arm twice, in seconds: the
  matching `CREATE TABLE`s are 31.9 on main and 31.9 on the branch; the habitat inserts are 3.3 on
  main, 5.8 on the branch, 3.6 on the branch without the index on the extent. So it is that index,
  kept while 300,013 rows go in, and not the wider match. On a temp table of the same rows: 4.3
  with the id key alone, 7.2 with both, 6.5 with both and each insert sorted, 6.0 with the second
  built after the last insert.
- MORR with and without the index on the extent, branch only: connect 97.2 and 103.6 s with it,
  93.4 and 92.6 without, so the 15 s the branch gains there on `main` come from the match, not
  from the index. Classify 58.6 and 39.0 with it, 38.3 and 36.2 without; the 58.6 is an outlier.
- `data-raw/habitat_key_cost_322.R`, on a group of 59,262 segments and five species, 296,310 rows:
  classify 10.3 and 10.0 s with both keys, 8.2 and 6.2 with none. A second connection's look at the
  keys while another write is open: 0.009 s, no DDL. The one-time check and build of both keys on
  1,008,055 existing rows: 6.8 s.
- **Mutation sweeps, final**: 81 sites, every one caught, none skipped. The last nine, on
  `.frs_extent_waiting()`, ran on the tree at d0a68915.
- `EXPLAIN (ANALYZE, BUFFERS)` of the 300,013-row insert on a temp table: the scan is under 0.3 s in
  every arm; the insert is 3.4 and 4.2 s with the id key alone (1.13 million buffer hits) and 6.3
  and 6.2 s with the index on the extent as well (1.98 million).
- **link's suite on the final code** (fresh at 13911b3a): 1,796 tests, 0 failing, 10 skipped, the
  same as against `main`; internals the same. Of the functions link calls, only
  `frs_habitat_predicates()` has a changed argument list, one more at the end with a default. A
  side script of link's calls `.frs_rule_to_sql()` with one argument, which reads as before.
- **fresh's full suite on the final code**, four parts at once with nothing edited: 1,016 tests, 0
  failed, 0 errors, 10 skipped (4 in the fwapg gate and 1 migration trial, 2 that need
  `bcfishpass`, 1 in the exits file, and the 2 worker tests, which pass against an installed copy:
  5 tests, 0 skipped).
