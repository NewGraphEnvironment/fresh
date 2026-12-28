## Outcome

Backlog sweep of 2026-12-28, run as planned work. All 15 open issues of its frozen set are placed; one had no place before it. Move 21 (#414, the near-river internal folded into its export) opened, since NewGraphEnvironment/knowledge#531 closed. Move 22 (#420, the near-river checks name the discharge load they read) is new and free to start. No issue was closed, and move 13 and the #265 single were read and still wait. The bodies of #414, #420 and NewGraphEnvironment/link#687 say the same as the file. #423, a re-read of `research/fwa_upstream_predicate.md`, was filed and is left for the next pass to place.

The review was three rounds, the second and third clean. The first found two faults in batch 28. `data-raw/near_river_check.R` has counted its 1 km rows twice since #293, and the batch was written from reading the script and its October record, without running it. Two of its "Done when" clauses could not both hold once the discharge table is reloaded. Before a batch asks for a script's stamp to be compared with an old record, run the script on today's functions.

`backlog_edits.py`, run on the file as it stood at 1ccc8947, gives this pass's `planning/backlog.md`.

## Measurement

Run on 2026-12-28 at v0.67.0, on copies of `near_river_check.R` in session temp tables, on the discharge load built on 2026-10-24. The table counts segments in the stamp:

| group, 3 m3/s | within 1 km, script as it is | within 1 km, one walk's rows | within 20 km, script as it is | within 20 km, one walk's rows |
|---|---:|---:|---:|---:|
| BULK | 4,236 | 2,118 | 24,641 | 22,523 |
| ADMS | 3,674 | 1,837 | 11,417 | 9,580 |

BULK's one-walk counts equal the October record's. For ADMS the one-walk counts are the stamp's own, with the table dropped between the walks. Batch 28 now asks for that drop. `near_river_measure_check.R` writes each walk to its own table, and its counts equal October's.

Closed by: the pull request for branch 422-backlog-sweep-2026-12-28
