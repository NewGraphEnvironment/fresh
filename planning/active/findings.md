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
