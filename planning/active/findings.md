# Findings — Reload wet's published flow before the near-river checks run again (#420)

## Issue context

On 53,833 main-flow segments (1.2 %) the Freshwater Atlas gives the segment a watershed polygon
on its own line but measured further down the river, and the water balance's flow was the one at
that polygon's outlet. Since the build uploaded on 2026-12-27 it is the flow at the segment: the
polygon's depth of runoff over the segment's own upstream area, by month and by day.

- The default flow (`pick`) changes only where the balance is the default: 20,497 segments, by a
  median of -14.3 % on mean annual flow, over 5 % on 14,503, and at least halved on 2,946.
- No `pick` moved, and no `pcic_routed` row changed.
- `runoff_mm` and `coverage` are as they were. A new column, `area_source`, reads
  `mainflow_tree` on the adjusted rows and `polygon` on every other.

A table loaded from an earlier build has no `area_source` column, so wet's loader refuses to
load this one into it: the table (and the daily one where loaded) is dropped, then loaded again.

`data-raw/near_river_check.R` and `data-raw/near_river_measure_check.R` read the annual pick
(`month = 0 and pick`). No function of the package reads the table itself.

Proposed: drop and reload the table before either check is run again; note in their output which
build was loaded (`discharge.wet_load` names it).

Comment, 2026-12-28: before dropping the monthly table, copy its annual pick (`scenario =
'historical' and month = 0 and pick`, about 4.5 M rows) to a side table that names the load in
the table's comment. It is one table per database, and link's own task counts the old flow
against the new one; wet replaces its published parts in place, so the old flow is gone after
the drop.

Backlog sweep, 2026-12-28 (move 22, batch 28):

- `discharge.wet_load` can be absent, or hold no row for the monthly table: a local fwapg loaded
  from the build of 2026-10-24 has no such table. The build is then named from the monthly
  table's own comment.
- fresh does not drop or reload the table; the reload is link's task, and until it is done both
  checks stop on a table with no `area_source` column unless the older load is asked for.
- Both scripts write over their October logs, and `data-raw/fwa_downstream_counts_399.R` reads
  one of them. Each takes its output folder from an environment variable, so a rerun can write
  beside the record.
- `near_river_check.R` counts some rows twice since the partition change: it walks into one
  table at 1 km and then at 20 km, and `frs_near_river()` now leaves the first walk's rows
  there. On the older load its stamp read 4,236 segments within 1 km and 24,641 within 20 km on
  2026-12-28, where October's reads 2,118 and 22,523.

## Read while planning (2026-12-28)

- wet is a public repository. Its installed copy (0.15.0 on this machine) records each load in
  `<schema>.wet_load`, one row per loaded part: `dataset`, `scenario`, `key`, `md5`, `rows`,
  `subset`, `manifest`, `built`, `wet_commit`, `recipe_id`, `loaded_at`; primary key
  `(dataset, scenario, key)`. A reload of a dataset and scenario deletes that pair's rows first.
  The monthly dataset's name is `discharge/fwa/v1/segment_monthly`. The helper therefore
  aggregates the parts (count, distinct commits, built range, latest load), not one row.
- The same loader also writes `COMMENT ON TABLE` with the scenario it loaded last, which is why
  the comment fallback names only that scenario.
- The installed wet may predate the build that adds `area_source`; the helper reads the table's
  own columns and does not depend on the wet version.
- Both scripts' `stopifnot`/stamp lines are at the end; the guard must run before the first
  `DROP SCHEMA IF EXISTS`, which is before any other write.

## Read at the build (2026-12-28)

- On a database loaded from the build of 2026-12-27, read-only: `discharge.wet_load` has the
  columns of wet 0.15.0 (`rows` double precision; `built` and `loaded_at` timestamptz; `subset`,
  `manifest`, `built`, `wet_commit` and `recipe_id` nullable). The monthly `historical` load is
  43 parts, 102,790,688 rows, one `wet_commit` (79ce4296), one `built` (2026-12-27T06:10:50Z),
  one `recipe_id`, `subset` NULL (a whole load), loaded 2026-12-27T08:31:07Z. `nr_load_guard()`
  passes there and `nr_load_stamp()` names those values.
- The local database holds the older load: no `area_source`, no `wet_load`, and the table comment
  names the build of 2026-10-24T12:23:01Z (wet b4bbc50).
- Made-up session temp tables (local database, session time zone America/Vancouver) gave: two
  monthly `historical` parts counted with the `ssp` and daily rows ignored; "not recorded" for NA
  `built`, `wet_commit` and `recipe_id`; the comment when there is no load table or it holds daily
  rows only; a note for a comment naming another scenario; "not recorded" with neither; the
  default `wet_load` found in the temp table's own schema; a stop on a table without the column
  (also one that had it dropped) unless asked, and on an absent table, schema or wrong-case name
  whatever was asked; times in UTC.

## Verification runs (2026-12-29 UTC, local database, older load)

- Refusal: without `NR_OLD_LOAD`, both scripts exit 1 and name the load (`NR_OLD_LOAD=0` too, run
  on the first). A marker table planted in each scratch schema survived, the schema list was
  unchanged, and neither output folder was made.
- `NR_OLD_LOAD=1 near_river_check.R BULK 3`: exit 0. Against October's `bulk_stamp.txt` only the
  version, date, walk times and the added load lines differ, plus the reference-walk lines, which
  need the reference SQL file (not passed; that branch is parse-checked only). 2,118 within 1 km,
  22,523 within 20 km, 0 mismatches between the two walks. The run used the label
  `older_load_asked`, renamed to `older_allowed` afterwards.
- `NR_OLD_LOAD=1 near_river_measure_check.R BULK`: exit 0. `coverage` and `equivalence` identical
  to October's files; `found` differs in `walk_s` only.
- The 20 km walk took 311.9 s (October's stamp: 72.9 s) and the 1 km walk 9.7 s (16.3 s).
  Another query was running on the database during the run. The cause was not looked into.
- The tracked files under `data-raw/logs/near_river_259/` and `near_river_262/` are unchanged.

## Code-check round 3 (2026-12-29 UTC)

- The 20,497 segments is the count of adjusted segments whose default is the balance. wet's
  `research/discharge_publish.md` records that the 2026-12-27 build changed the default annual
  flow on 20,186 of them against the build before it, and an older load (the 2026-10-24 one
  included) differs on more. The helper's message and header therefore give no count.
