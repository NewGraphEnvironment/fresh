# Review round 2: the sentences round 1 added or changed, and batches 27 and 28 read alone (#422)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped, lines longer than 900 characters cut there). 25 of 39 headings not read.
- `code-check-r.md`: A `data-raw/` script must load the source tree; `on.exit()` at a script's top level; An `information_schema` lookup; Postgres row order; A database driver's value; A value compared as `::text`; Tests that silently do not run (the opening of each). 132 of 139 not read.
- `code-check-shell.md`: `gh` CLI; `gh api` prints an HTTP error's body (the opening of each). 76 of 78 not read.
- `code-check-spatial.md`: none of its 103 read; the diff uses none of the tools it names.
- Limits: of the index, the headings; of `planning/backlog.md`, the top, the Moves table and batches 24 to 28 to the end, not the sections of batches 1 to 23.
- index, diff and changed files read from file

## Clean

No issues found.

## What was checked

### The passage on the double count (batch 28, #420)

| claim | verdict | evidence |
|---|---|---|
| the script walks twice into one table, at 1 km and then at 20 km | held | `data-raw/near_river_check.R:95-104` |
| the whole group was replaced when the October record was made | held | `R/frs_near_river.R` at b616b44, the commit the October stamp names: the delete is by `watershed_group_code` alone |
| since #293 only the pair of the call is replaced, so the 1 km rows stay | held | `R/frs_near_river.R`, the `extra_subset` of the delete, and `.frs_near_river_pairs_in()` |
| 4,236 and 24,641 against 2,118 and 22,523 | held | the October stamp, line 6; 24,641 is 22,523 + 2,118. Round 1's run is the source of the first two, and was not repeated on BULK |
| dropping the table between the walks works with every later statement | held, run | below |
| `near_river_measure_check.R` writes each walk to its own table | held | lines 70 and 101 |

A copy of the script, run to its stamp for `ADMS 3` at v0.67.0 on a local fwapg, in session temp tables with its own output folder, once with the drop and once without. Both runs included the two centreline walks round 1 left out, and both finished.

| stamp line | with the drop | without it | printed by the two walks |
|---|---:|---:|---:|
| within 1 km | 1,837 | 3,674 | 1,837 |
| within 20 km | 9,580 | 11,417 | 9,580 |
| bank offsets, found by both | 6,058 of 9,449 | 7,058 of 11,286 | |
| the two walks disagree within 1 km | 0 | 0 | |

- The drop has to come after the script copies the first walk to `near_1km`, which is the statement right after that walk. "Between the two walks" allows that, and a drop placed before the copy stops the script at once.
- The second walk makes its table and indexes again. No later statement needs the 1 km rows in `near`.
- "The first's two counts equal the rows its two walks print" can be met, and it catches the fault. The stamp counts `dist_m <= 1000` over the 20 km walk's rows, which equals the 1 km walk's count where the two walks agree. They agreed on ADMS here, and on BULK in the October record. The script checks that agreement on a line of its own.

### "Done when" of batch 28

- On the older load, and with the older load asked for: every clause can be met. The BULK run was not timed to its end here; on ADMS every statement before the stamp ran.
- After a reload: the stop is shown on a temp table and both scripts run on the new load, each into its own folder. The tracked logs then stay as they are, so round 1's second finding is fixed.
- `discharge.wet_load` holds `built` and `wet_commit` by dataset, scenario and part (wet v0.17.1, `R/wet_db_load.R`), so a load gives several rows with one build. The table comment names the scenario loaded last and the build, as the batch says.
- The Touches line is complete: no other tracked script reads the table, and `data-raw/` is left out of the built package.

### Batch 27

- Searched again on the default branches: no code in knowledge (0.23.5) or link takes `.frs_near_river_specs()`. In knowledge, one frozen script takes `.frs_run_connectivity()`; `data-raw/walk_bank_check.R` takes `.frs_near_river_walk_sql()`.
- Every tracked R and test file that names the internal is on the Touches line. The other hits are old logs and NEWS.
- #414's line on `test-link_exports.R` agrees with the batch, and with the test as it stands (lines 67 to 95).

### The file as its tools read it

- `backlog_edits.py`, run on a copy of main's file, gives the branch's file byte for byte.
- The backlog tool's read commands give #414 as the next move, both 21 and 22 as free, and `FREE` for all three pairs. #414 and #420 agree with the file. Both moves tick their row and their section on a copy.
- 16 issues are open: the 15 of the frozen set, and #423, which this pass filed and leaves for the next one. The Verified paragraph's count, its wait checks (fwapg's two issues are both open) and the tracks line hold.

Searched the diff's added lines for home and temporary paths, addresses, host names and connection details: none found.
