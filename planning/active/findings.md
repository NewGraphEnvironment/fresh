# Findings — The near-river walk sometimes runs until it is cancelled (#444)

## Issue context

The issue, with references to other repositories put in words.

`frs_near_river()` builds its walk with `CREATE TEMP TABLE pg_temp.frs_near_river_walk AS ...`. Sometimes that statement runs until a statement timeout cancels it, and the same group then finishes in minutes when it is built again. link keeps the record, with every case since October 2026.

The case measured most closely (2027-01-02, fresh 0.68.1, PostgreSQL 17.5, a group of 16,337 segments):

- The stuck statement ran for 30 minutes and was cancelled. Every sample showed it computing: no lock, no I/O wait, no other statement active.
- While it was stuck, the same `SELECT` on the same table finished in 10.8 s from a second connection, and in 14.7 s with no parallel worker.
- The working streams table had just taken 169,427 updates, 2,499 of them in place. The `ANALYZE` in `frs_near_river()` ran, the walk was planned 69 ms later, and autovacuum cleaned the table about a minute after that. Both quick runs were planned after the cleanup.

Likely cause in the issue, not shown: the plan chosen on a table full of dead rows, which the session then keeps until the end.

Proposed: (1) capture the walk's own `EXPLAIN` from its own session; (2) on a scratch group compare the walk planned before a `VACUUM` with the walk planned after one; (3) if that is the cause, `VACUUM (ANALYZE)` in place of `ANALYZE`, with a fallback inside a transaction; (4) if not, say so with the two plans and keep step 1. The output must not change, on at least one group with a large river. The measurements need a database with no other heavy work on it. Cancelling a stuck group and trying again is the driver's, and has an issue in link.

## 2027-01-02: another cause fits better, and the cleanup does not fix it

PostgreSQL's rule: `CREATE INDEX` on a table holding rows that were updated in place (HOT) and are dead but still visible to some older snapshot marks the index `indcheckxmin`. The planner then leaves that index out while the oldest running transaction id in its snapshot is not newer than the index. Only a transaction with an id counts there, so one that has written something; a plain read can set the mark but cannot keep the index out.

**In a link build the walk's indexes are all made in that window.** link creates the group's streams table with `CREATE TABLE AS`, updates it (joins, gradients, `id_segment` after every break round), and makes no index but the one on `id_segment`. `frs_habitat_classify()` then calls `.frs_index_working()`, and `frs_near_river()` adds the one on `geom`, just before the walk.

**What the saved record of that stall shows:**

- The stuck session's snapshot horizon was transaction 8002038 and its own id 8002074. So another transaction that had taken an id was still open when the walk was planned, and 36 ids were given out between them, about as many as the index builds and the near-river table's set-up take. Who held it is not recorded: the sampler began ten minutes later.
- It had used 1.28 GB, and the quick run's sort after the join used 1.19 GB. So it was past the join, in the two subqueries run once per row. One of them, the check of the row above (`above_dropped`), is an index scan on `blue_line_key, downstream_route_measure` in the quick plan, run 760,334 times.
- Without the index that is 760,334 reads of a 23,719 page table. In the scratch probe below, on a table of 18,000 pages, one such read took 12.7 ms, which makes hours.
- The second connection planned 22 minutes later, when the older writer had gone. The stuck session's own id does not count against the indexes: it is newer.

It fits part of the rest of the record: two builds side by side both stall (each holds an id through its walk), stalls come with other writing on the same database, and a build alone is quick. **It does not explain all of it.** Several stalls are recorded as starting while another session was reading, and a plain reader cannot keep an index out. Those sessions may have held an id, by making a temp table for instance, but nothing recorded ids. One case is recorded with no other query active; an open transaction that is idle would not show there. So the copy may not end every stall, which is the reason to keep the capture.

**Confirmed on the stuck table itself** (catalog read by the session that owns that run, the same day, before the table was dropped). All ten indexes of the table carried `indcheckxmin`. Against the walk's horizon of 8002038, only the one on `id_segment` was older (8002029) and could be used. The other nine were newer and were left out: `blue_line_key` 8002047, `blue_line_key, downstream_route_measure` 8002048, the codes 8002049 to 8002052, `linear_feature_id` 8002053, the group 8002054, `geom` 8002065. So none of the four indexes the quick plan uses was open to the stuck one.

**The writer is probable, not proven.** The run recomputes finished groups beside the build. One such recompute (HERR, 1.27 minutes by its own log) ended at 07:26:11 UTC, so it ran across the moment the walk was planned (07:25:56), and ended seconds later. So the older writer needs to be there for a moment only: the plan is then kept until the end.

**Not shown:** the stuck session's plan itself. Phase 2 makes the fault on purpose on real rows.

### Scratch probes (PostgreSQL 17.5, a throwaway container, made-up rows, autovacuum off)

16,000 rows updated five times, then `CREATE INDEX (blk, drm)`, `ANALYZE`, and the plan of `WHERE blk = 7 AND drm > 3 ORDER BY drm LIMIT 1`:

| case | `indcheckxmin` | plan |
|---|---|---|
| nobody else | false | index scan |
| another session holds a transaction id throughout | true | **sequential scan** |
| the same, then `VACUUM (ANALYZE)` | true | **sequential scan** |
| the same, then `REINDEX` | true | **sequential scan** |
| `VACUUM (ANALYZE)` before the index, writer open | true | **sequential scan** |
| the writer then ends, no cleanup | true | index scan |
| another session holds only a read snapshot | true | index scan |
| index made before the updates, writer open | false | index scan |
| no update in place (pages full), writer open | false | index scan |
| updates, index and plan in the caller's own transaction, nobody else | true | **sequential scan** |

Three updates in place out of 163,370 were enough to set the mark.

The check of the row above, 300 times over 16,337 rows of about 700 bytes updated ten times: 3,822 ms with the writer open, 2.9 ms once it had ended with no cleanup, 0.7 ms after a `VACUUM`. So dead rows alone cost little here.

A copy made with `CREATE TABLE AS` and then indexed, writer still open: `indcheckxmin` false and an index scan, for a temp and an `UNLOGGED` copy, each in autocommit and inside one transaction. `EXPLAIN CREATE TEMP TABLE ... AS` gives the plan from inside the session.

From SQL, an index is usable when `NOT indcheckxmin OR age(pg_index.xmin) > age(pg_snapshot_xmin(pg_current_snapshot())::xid)`. It read false with the writer open and true after.

### What the plan rests on in the code (v0.69.0)

- `R/frs_near_river.R`: index on `geom` and `ANALYZE` of the streams table, then the transaction, then one walk per pair. `.frs_near_river_walk_sql()` takes the table by name and reads it three times.
- `frs_network_features()` copies its segments to a session temp table with its own indexes and `ANALYZE` (#272): the pattern to follow.
- The saved plans of three groups use four indexes: `blue_line_key`, `blue_line_key, downstream_route_measure`, GiST on `wscode_ltree`, GiST on `geom`.
- The quick plan reads 17 million cached pages, and used 3 parallel workers for the join (10.8 s against 14.7 s without). A temp table gets no parallel workers.
