# The near-river checks name the discharge load they read (#420)

## Outcome

`data-raw/near_river_check.R` and `data-raw/near_river_measure_check.R` now name the load of
wet's monthly discharge they read, from `discharge.wet_load` or else the table's comment, and
stop on a table with no `area_source` column before writing anything, unless `NR_OLD_LOAD=1`.
Both are served by one helper, `data-raw/near_river_load.R`. Each writes to `NR259_OUT` /
`NR262_OUT` when set, so a rerun leaves the October records alone, and `near_river_check.R`
counts each segment once again. No package function changed and nothing was reloaded. The issue
stays open until the reload and a first rerun on the new load.

What review added: a segment count taken from the issue (20,497) was true of one build step and
had been written into a message shown for a load of any age. wet records 20,186 of those segments
changed. The message now gives no count and says a reload drops the table.

## Measurement

On a local database holding the older load (built 2026-10-24), 2026-12-29 UTC:

- `near_river_check.R BULK 3`: 2,118 segments within 1 km and 22,523 within 20 km, 0 mismatches
  between the two walks. Apart from version, date, walk times and the load lines, the stamp
  matches October's line for line; the reference-walk lines were not produced (no reference file).
- `near_river_measure_check.R BULK`: coverage and equivalence identical to October's, `found`
  different in walk seconds only.
- 20 km walk 311.9 s against October's 72.9 s, with another query running on the database. Not
  looked into. The walk's SQL is not changed by this work.
- Not run: either script on a reloaded table. The load stamp alone was read, read-only, from a
  database holding the 2026-12-27 build: 43 parts, 102,790,688 rows.

## Owed

- The reload of the discharge table, and the copy of its annual flow made before it, are
  done by link's own task. Until then both checks stop unless the older load is asked for. Say
  where that stands in the PR body.

Closed by: the pull request for branch 420-reload-wet-s-published-flow-before-the-n
(it relates to #420 and does not close it)
