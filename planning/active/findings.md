# Findings: Backlog sweep 2026-12-24 (#401)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

#41
#65
#167
#265
#275
#288
#300
#304
#322
#330
#335
#349
#351
#352
#353
#355
#358
#362
#384
#387
#389
#390
#391
#392
#393
#394
#398
#399
#401
#402

## Measured while planning, 2026-12-24

- `origin/main` was at ac86f09c (v0.63.1). `backlog_moves.sh unplaced` named #399, #401 and #402.
- #402, on a local fwapg with session temp tables: joining a features table that has the finder's columns stops with `column f.wscode_ltree does not exist`.
- The same query's other path, for a features table with no id column, stops with `column f.ctid does not exist`: `f` is `(SELECT * FROM <features>)`, and a subquery does not carry `ctid`. No test reaches it: the fixture has a `feature_id`.
- Of 4,332 rows of `bcfishobs.observations` in ADMS and BULK, 0 fall outside every segment under the default lookup rule (`measure >= downstream_route_measure AND measure < upstream_route_measure`).
- Code search over the org: `frs_feature_index` and `frs_feature_find` appear outside fresh only in logs, notes and planning files. link's own reach table marks both files as not reached.
- #399: `data-raw/network_features_prefilter.R` (lines 100 and 139) and `data-raw/network_features_exists.R` (line 130) replace `frs_db_query()`; `frs_network_features()` reads through `.frs_db_get()` at three sites.
- `data-raw/logs/near_river_259/bulk_compare.csv`: 2,462 rows; six have `centre_diff_m` below -1 m, from -24.4 to -67.1.
- link at its `origin/main` (0.114.2) still calls `getFromNamespace()` for `.frs_habitat_models`, `.frs_near_river_specs` and `.frs_sql_num`.
- fwapg's `load/fwa_streams_watersheds_lut.sql` on `newgraph` still uses `ST_Intersects` in the fallback.
- Under the other lookup rule (a segment ends where the next one on its line starts), 0 of the same 4,332 fall outside a segment as well.
- A features filter that names `blue_line_key`, applied after another table with that column is joined, stops with `column reference "blue_line_key" is ambiguous`.
- `fwa_downstream()` is installed with 4, 10 and 11 arguments. `frs_feature_index()` calls the 4-argument one, which reads codes alone; the research file is about the 11-argument body.
