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
