# Plan review for #420 (2026-12-28)

Blockers raised: 0
Owner forks: 1

Read by a Plan-type reviewer against the issue, its comments, the backlog batch and the two
scripts. It could not reach the database (password prompt), so every database claim below was
checked by reading code and by arithmetic on the recorded counts.

## Blocker

None. The guard fits before every write: the connection opens at `near_river_check.R:74` and the
first write is `DROP SCHEMA` at :80 (`near_river_measure_check.R`: :43 and :46). The only
`quit()` (:218) follows the drop and the disconnect.

## Gaps, each folded into task_plan.md

- Absent table versus `NR_OLD_LOAD`: the plan let an absent table pass with the older load, which
  would fail later at the `UPDATE`, after the `DROP SCHEMA`. Folded: an absent table always stops.
- The doubled `near` table feeds more than the stamp's two counts: the offsets join, the Coffin
  Creek line, the rows at or above q, and the starts pool (which shifts the seeded sample). The
  arithmetic holds: 2 x 2,118 = 4,236 and 22,523 + 2,118 = 24,641. Folded into Phase 2 and into the
  acceptance (a line-by-line match to October's stamp).
- The drop goes after the `near_1km` copy (:102) and before the 20 km walk (:104); `mismatch_1km`
  changes from comparing the 1 km walk with itself to a real comparison. Folded.
- How the helper finds the load table: derive its schema from the table read, with a
  `load_table` argument, so the made-up temp-table demonstrations carry their own. Folded.
- Quoted identifiers through `DBI::Id`; `to_regclass` and `pg_attribute` work on temp tables.
  Folded.
- NA handling (`built`, `wet_commit`, `recipe_id` can be NA) and the `subset` and `rows` of a
  partial load. Folded.
- Stamp style differs between the scripts: the helper returns a named vector. The load is read
  once, before the walks. Folded.
- A refused run must not create the output folder: guard first. Folded.
- `NR_OLD_LOAD` accepts `1` only. Folded.
- Phase 1's first bullet was already done from wet's source: re-scoped. Folded.

## Ordering, Assumptions, Scope

- Guard after the connection and the argument checks, before the output folder and the first
  write; helper before the scripts. Relative `source()` works from the repo root, which both
  scripts already need for `pkgload::load_all(".")`; `data-raw` is build-ignored.
- The reference-SQL branch reads nothing tied to the output folder, so the environment variable
  covers it; it is not exercised by the verification run.
- `data-raw/fwa_downstream_counts_399.R` reads the October `bulk_compare.csv` and a default-folder
  run of `BULK 3` would not overwrite it, but would overwrite the tracked stamp.
- No other reader of the table exists in the package, tests, vignettes or `data-raw/`.

## Owner forks

1. Whether the pull request closes #420 though the reload is another repository's task: written
   under `## Open decisions` in task_plan.md. (The review also asked where reruns are recorded;
   decided in the plan: verification writes to a scratch folder, and no new record is committed.)

## Files the plan names
data-raw/near_river_check.R
data-raw/near_river_measure_check.R
data-raw/near_river_load.R
data-raw/fwa_downstream_counts_399.R
data-raw/network_features_prefilter.R
data-raw/logs/near_river_259/bulk_compare.csv
data-raw/logs/near_river_259/bulk_stamp.txt
data-raw/logs/near_river_259/bulk_summary.csv
data-raw/logs/near_river_262/bulk_coverage.csv
data-raw/logs/near_river_262/bulk_equivalence.csv
data-raw/logs/near_river_262/bulk_found.csv
data-raw/logs/near_river_262/bulk_stamp.txt
planning/active/task_plan.md
planning/active/findings.md
planning/backlog.md
