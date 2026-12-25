# connected_waterbody_384: the connected-waterbody spawning statement, two texts

Written by `data-raw/connected_waterbody_384.R` on 2026-12-25, against a local fwapg (PostgreSQL 17), fresh 0.64.1 plus #355's branch, with the bundled rules and gradient breaks only.

| file | what it holds |
|---|---|
| `groups.csv` | segments in lakes and reservoirs of at least 200 ha, per group where sockeye are present: the shortlist |
| `inputs_<group>.csv` | segments, and the rearing and spawning rows that enter the statement |
| `indexes_<group>.csv` | the indexes of the streams and habitat tables it reads |
| `times_<group>_<species>.csv` | every run: text, `lake_adjacent`, seconds, segments kept, other active sessions, load |
| `plan_fran_ko_*.txt` | `EXPLAIN (ANALYZE, BUFFERS)` of each text on the largest input |
| `bucket_bulk_bt.csv` | every statement of the lake and wetland bucket step for BT on Bulkley, 127,396 segments |
| `bucket_bulk_bt_repeat.csv` | its key inserts again, two runs on a second build |
| `plan_bucket_slowest.txt` | the plan of the slowest insert into its key table |

`present` is the text fresh sent before #384 (`rearing_segs` inlined), `materialized` the one it sends since. Median seconds of four runs each, after one discarded:

| group | species | rearing rows | spawning rows | gate on: present | gate on: materialized | gate off: present | gate off: materialized |
|---|---|---|---|---|---|---|---|
| FRAN | KO | 1286 | 2598 | 2.11 | 1.12 | 1.03 | 0.05 |
| FRAN | SK | 1286 | 2598 | 2.06 | 1.10 | 1.01 | 0.05 |
| BABL | KO | 986 | 1174 | 4.44 | 4.29 | 0.34 | 0.02 |
| BABL | SK | 986 | 1174 | 4.47 | 4.13 | 0.31 | 0.02 |
| SETN | KO | 951 | 2492 | 2.43 | 0.25 | 2.38 | 0.17 |
| SETN | SK | 949 | 2492 | 2.52 | 0.25 | 2.44 | 0.18 |
| KUMR | KO | 879 | 1327 | 0.25 | 0.15 | 0.24 | 0.13 |
| KUMR | SK | 879 | 1327 | 0.24 | 0.14 | 0.24 | 0.13 |
| CHWK | KO | 146 | 601 | 0.28 | 0.02 | 0.27 | 0.02 |
| CHWK | SK | 146 | 601 | 0.36 | 0.03 | 0.35 | 0.03 |

"Gate" is `lake_adjacent`. Both texts kept the same segments in every run, compared in the script.

One or two other sessions were querying the database during most runs (`others_before`), which is why the two texts alternate; the largest spread within a text was 0.8 s, for BABL with `lake_adjacent` on.

## The bucket step's key inserts

#355 noted 75 to 85 s in the insert that lists the waterbodies a bucket's segments touch, on this same 127,396-segment input with four runs side by side. With one run, and at most one other session active, that insert takes 0.06 to 0.11 s for wetland rearing and at most 3.0 s for lake rearing (`bucket_bulk_bt.csv`; 7.0 s for the slowest under `EXPLAIN (ANALYZE)`, which times every row), so the slow case did not reproduce and its cause is not known. The slowest one's plan joins on an estimate of one row where there are 8,736, and rejects 94 million pairs to do it. That plan is not a stable one: on a second build of the same input the slowest lake insert took 2.5 s in one run and 0.04 s in the next (`bucket_bulk_bt_repeat.csv`).
