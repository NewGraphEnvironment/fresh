# Findings — Backlog move 5: id_segment identity at assignment (#322)

## Issue context

**If we do it:** persisted habitat tables get a key that cannot collide. **If we never do:** orphaned rows keep another run's id_segment, and no constraint catches a duplicate.

This is move 5 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 5, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

### Batch 2: id_segment identity at assignment

**Why here:** Both need one key design for persisted habitat tables. #218's original unique index is unsafe: 81 of 275 derived ids collide inside one group, so the key has to include `linear_feature_id`.

**Touches:** `R/utils.R`, `R/frs_break.R`, `R/frs_network_segment.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`, `R/frs_near_river.R`, `research/id_segment_identity.md`, `data-raw/`, `CLAUDE.md`

**To decide at the gate:**

- The unique key for persisted habitat tables (stored data: the owner's call at the plan gate).
- A migration, or an orphan audit, for rows #300 describes.

| issue | title |
|---|---|
| #218 | Document and enforce that id_segment is unique only within a watershed group |
| #300 | An orphaned species' habitat rows survive custom-AOI runs, and keep an id_segment from the run that wrote them |

The issue's only comment is its claim. Neither member has a comment that asks for
anything beyond its body: #218's one comment is the 2026-09-26 measurement its body
already carries, and #300 has none.

## What the members ask, as read on 2026-12-03

- **#218**, two asks. (1) Roxygen that calls `id_segment` "unique" says unique
  within what, and names the real key. Mostly done by earlier releases; Phase 4
  lists every remaining sentence. (2) A unique index on the persisted habitat
  tables, on `(id_segment, watershed_group_code)` plus `species_code`, "wherever the
  tables are created: fresh, or link's persist init if link owns them".
- **#300**: a species' rows that no later custom-AOI run classifies are not removed
  by one, and keep the `id_segment` of the run that wrote them, so inside one parent
  segment they can name a different sub-segment. It says what closes it is making
  `id_segment` mean the same thing across runs, at both assignment sites. It lists
  two things not yet measured: how many such rows exist on a shared instance, and
  whether `frs_cluster(species = NULL)` and `frs_habitat_overlay()`'s species
  discovery pick them up.

## Exploration, 2026-12-03 (`origin/main` at 70ac0230, v0.59.0; read, not yet measured)

### The assignment sites

| site | where | value |
|---|---|---|
| base rows | `.frs_add_id_segment()`, `R/utils.R:715` | `linear_feature_id`, for every row with a NULL `id_segment` |
| rows made by breaking | `frs_break_apply()`, `R/frs_break.R:696-703` | `(SELECT max(<segment_id>) FROM <table>) + row_number() OVER (ORDER BY seg_id, downstream_route_measure)` |
| link's working streams table | link `main`, `R/lnk_pipeline_prepare.R` (prepare) and `.lnk_pipeline_break_reassign_id()` in `R/lnk_pipeline_break.R` (after each break round) | `row_number() OVER (ORDER BY blue_line_key, downstream_route_measure)`, 1..n within the table, with a unique index on `id_segment` |

`frs_network_segment()` calls the first two (`R/frs_network_segment.R:165` and
`:219`). link calls `fresh::frs_break_apply(segment_id = "id_segment",
measure_precision = 0L)` on its own table and renumbers afterwards, so the value
fresh inserts there lives only until link's next statement, but it must be a
unique integer while it lives: the unique index is in place during the insert.

The research note's sentence that `fresh.streams` was "written by an earlier
pipeline", since removed, is true of fresh's code and wrong about the table: link
writes it today. The same sentence is in `CLAUDE.md` and in `research/README.md`'s
row for the note.

### Who constrains what

- link's persist tables: `PRIMARY KEY (id_segment, watershed_group_code)`, from
  `.lnk_cols_clause()` with `pk <- c("id_segment", "watershed_group_code")` in
  `R/lnk_persist_init.R`. Its habitat tables there are per species
  (`streams_habitat_<sp>`), not fresh's long format.
- fresh's own tables: no unique index anywhere in `R/` (a grep for `UNIQUE` and
  `PRIMARY KEY` finds none). `.frs_habitat_target()` (`R/utils.R:118`) creates the
  long habitat table with nullable columns; `.frs_near_river_table()`
  (`R/frs_near_river.R:475`) creates `<to>_near_river` with a plain
  `(id_segment, watershed_group_code, measure, threshold, distance_max)` index;
  `.frs_persist_streams()` (`R/utils.R:1851`) creates `to_streams` with
  `CREATE TABLE IF NOT EXISTS ... AS SELECT * ... LIMIT 0`, which copies no
  constraint.

### What link reaches

`fresh::frs_habitat_classify()` with the default `wsg_code = NULL`, on
`<schema>.streams` into `<schema>.streams_habitat` (`R/lnk_pipeline_classify.R`),
then `frs_habitat_overlay()` with a bridge and `frs_order_child()`. Four internals
through `getFromNamespace()`: `.frs_run_connectivity`, `.frs_habitat_models`,
`.frs_near_river_specs`, `.frs_sql_num`. It drops `<schema>.streams_habitat` in its
prepare step and `<schema>.streams_habitat_near_river` just before classifying, so
in a full run both are created empty by fresh. It does not call `frs_habitat()`.

### Why a number cannot carry identity across runs

`frs_habitat()` builds its gradient classes from the species it is given
(`R/frs_habitat.R:507-519`), so a run for fewer species breaks the same parent at
fewer measures. Any id derived from an ordinal, within the table or within the
parent, then names a different stretch. The streams table holds each sub-segment's
position (`downstream_route_measure`, generated from the geometry by
`frs_col_generate()` as `ST_M(ST_PointN(geom, 1))`); the habitat and `near_river`
rows hold no measure of the segment.

### Installed packages

`check_pkg_stale.sh`, 2026-12-03: the installed link is 0.78.1 against 0.103.0
released. Phase 3 installs link's `main` into temporary libraries for the suite
comparison and leaves the shared library alone.

## Errors Encountered

| Error | Resolution |
|-------|------------|
