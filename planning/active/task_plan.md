# Task: Reload wet's published flow before the near-river checks run again (#420)

Both near-river live checks read each segment's mean annual flow from
`discharge.fwa_v1_segment_monthly`. wet changed that flow on 20,497 segments in its build of
2026-12-27, and added an `area_source` column. Neither check says which build it read, so a
rerun cannot be traced to the load, and a table loaded before the change has no such column.
Package functions read none of this: the change is two scripts under `data-raw/` and one new
helper they share, so no link run is touched.

## Decided at the gate

No gate in this pane: the plan was drafted from the issue, its comments and the backlog's
batch for it (move 22, batch 28), and is parked for a plan gate at the resume. Mechanism
choices below are made in the plan, not asked.

- The reload is not done here. The table is one per database and link's runs read it, so the
  reload belongs to link's own task, which also copies the old annual flow aside first (the
  issue's first comment). The issue's first proposed task moves there; this branch builds the
  second (name the load) and the guard that makes the first one necessary.
- One helper in a new file, `data-raw/near_river_load.R`, sourced by both scripts. Two scripts
  need the same guard; a copy in each is the drift the package's own conventions warn against.
- The older load is asked for by the environment variable `NR_OLD_LOAD=1`; without it a table
  with no `area_source` column stops the script before it touches its scratch schema.
- Each script takes its output folder from an environment variable, as
  `data-raw/network_features_prefilter.R` does with `NF272_OUT`: `NR259_OUT` for
  `near_river_check.R`, `NR262_OUT` for `near_river_measure_check.R`. Defaults are unchanged, so
  a plain run still writes the folders it always did. The October record that
  `data-raw/fwa_downstream_counts_399.R` reads stays untouched by any rerun that sets the variable.
- `near_river_check.R` drops its walk table between the 1 km and 20 km walks, so its stamp
  counts each segment once (since the #293 partition change `frs_near_river()` keeps the rows of
  other threshold and distance pairs).
- No function of the package changes. The NEWS line is left to the merge.
- Review changes folded in (Plan review, 2026-12-28; no blockers): an absent table always
  stops, whatever `NR_OLD_LOAD` says; `NR_OLD_LOAD=1` is the only value that asks for the older
  load (any other, `0` included, does not); the load is read once, right after the guard and
  before the walks, so a reload during a long run cannot make the stamp name another load; the
  guard runs after the connection and before the output folder is made and before the first
  `DROP SCHEMA`, so a refused run leaves neither a folder nor a schema change.
- Where reruns write: this branch commits no new record. Verification runs write to a scratch
  folder through `NR259_OUT` / `NR262_OUT`. The record on the reloaded table is made after the
  reload, in the work that does it, so the tracked October folders stay as they are.

## Phase 1: the helper (`data-raw/near_river_load.R`)

- [ ] Confirm wet's load record on a database that has a real load if one can be reached (the
  columns were read from wet's published source, 0.15.0, in `findings.md`); the columns are `dataset`, `scenario`, `key` (one row per loaded part), `md5`, `rows`, `subset`,
  `manifest`, `built`, `wet_commit`, `recipe_id`, `loaded_at`; the monthly dataset is
  `discharge/fwa/v1/segment_monthly`. Write what was read into `findings.md`.
- [ ] `nr_load_guard(conn, table, allow_old)`: resolves the table through `to_regclass()` and
  reads its columns from `pg_attribute` (`attnum > 0`, not dropped; not an `information_schema`
  match on the typed name), so a session temp table works. The name is built with
  `DBI::dbQuoteIdentifier(conn, DBI::Id(schema =, table =))`, so a mixed-case name in a demonstration
  resolves. An absent table always stops. A table with no `area_source` column stops with a
  message naming the load, unless `allow_old` is true; then it returns the answer and the stamp
  says the older load is in use. `allow_old` is `Sys.getenv("NR_OLD_LOAD") == "1"`.
- [ ] `nr_load_stamp(conn, table, load_table)`: returns a named character vector (each script
  formats it in its own stamp style: prose lines in `near_river_check.R`, `key: value` in
  `near_river_measure_check.R`), read once and carried to the stamp. `load_table` defaults to
  `wet_load` in the schema `to_regclass(table)` lives in (a temp table's own `pg_temp_N`), so a
  demonstration can carry its own load table. From the load table's
  rows for the monthly dataset and the `historical` scenario: part count, the distinct
  `wet_commit`, the earliest and latest `built`, the latest `loaded_at`, the distinct `subset` values (a subset load is a partial table) and the
  total `rows`. A missing `built`, `wet_commit` or `recipe_id` reads "not recorded", never `NA`.
  With no `wet_load`
  table, or no such rows (a load of the daily dataset beside an older monthly table creates the
  table with no monthly row), the table's own comment, quoted whole. The comment names only the
  scenario loaded last, so the stamp says when that is not `historical`.
- [ ] `nr_out_dir(default, var)`: the environment variable's folder when set, else the default;
  creates it.
- [ ] Shown on made-up session temp tables, each with its own `wet_load`-shaped table where
  needed: the build read from a load table; the comment fallback with no load table; the
  fallback with a load table holding only daily rows; the stop on a table without the column;
  the pass on one that has it; the stop on an absent table.

## Phase 2: `data-raw/near_river_check.R`

- [ ] Source the helper; run the guard before the first `DROP SCHEMA`, so a refusal leaves the
  database as it was.
- [ ] Add the load's lines to the stamp, and the `NR_OLD_LOAD` state.
- [ ] Output folder from `NR259_OUT`, made after the guard.
- [ ] Drop the walk table after the `near_1km` copy and before the 20 km walk, with a comment
  saying why. The same doubled table fed the 1 km versus 20 km mismatch check, the bank-offset
  join, the Coffin Creek line, the count of rows at or above q and the starts pool, so all of
  them change. The mismatch check goes from comparing the 1 km walk with itself to a real
  comparison; say so in the comment. Update the header's usage and output lines.

## Phase 3: `data-raw/near_river_measure_check.R`

- [ ] Same guard before its `DROP SCHEMA`, load lines in the stamp beside `wet_rows`, output
  folder from `NR262_OUT`. Its walks already write to separate tables and are left alone.

## Phase 4: run both against the local database

- [ ] Against the table with no `area_source`, each script stops before it touches its scratch
  schema and the message names the load (check the schema list is unchanged).
- [ ] With `NR_OLD_LOAD=1` and the output variable set: `near_river_check.R BULK 3` (no
  reference file, so it ends after its stamp) and `near_river_measure_check.R BULK` each finish
  into a folder of their own; each stamp names the load and says it is the older one; the first
  reads 2,118 segments within 1 km and 22,523 within 20 km, as October's does.
- [ ] Where the local table has been reloaded by then, both scripts run on the new load without
  asking for the older one, each into its own folder, and the first's `within_1km` equals
  the row count of `near_1km` and its `within_20km` the row count of `near` after the 20 km walk.
- [ ] With the older load, the new stamp matches October's `bulk_stamp.txt` line for line apart
  from date, version, walk times and the added load lines: `segments 32472, with mad 30011, at or
  above q 1087`, `bank offsets: 16051 of 22501`, the Coffin Creek line (33 segments, 33
  measured) and `rows for segments at or above q: 0`.
- [ ] The refusal is proved by listing schemas before and after, with a leftover
  `near_river_check` schema present to show it survives, and by a non-zero exit status.
- [ ] The branch that reads the reference SQL file (an external file) is parse-checked only,
  unless the owner's reference file is at hand; say which in the report.
- [ ] `git status` shows the tracked files under `data-raw/logs/near_river_259/` and
  `data-raw/logs/near_river_262/` unchanged.

## Open decisions

1. **Should the pull request close #420, though its reload is link's task?** This branch names the load and refuses a table from before the change; it does not reload anything, so the checks still stop until link's reload is done.
   - (a) Recommended: the pull request says it relates to #420, and #420 stays open until the reload and a first rerun on the new load are done. Nothing in live data changes either way.
   - (b) the pull request closes #420, and the reload is tracked in link's own issue only. #420 closes with its first task not done here; reopening it later is possible.
   If not answered: the build writes "relates to #420", as (a).

## Owed at the end (reported, done after merge)

- [ ] The reload of the discharge table, and the copy of its annual flow made before it, are
  done by link's own task. Until then both checks stop unless the older load is asked for. Say
  where that stands in the PR body.

## Validation

- [ ] Tests pass (no package test changes; the suite is untouched by `data-raw/` edits)
- [ ] `/code-check` clean (once over the branch, `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] Both scripts parse (`Rscript -e 'parse("data-raw/...")'`) and the Phase 4 runs above hold.
