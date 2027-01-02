# When PostgreSQL leaves a new index out of a plan

**Verified:** 2027-01-02, on PostgreSQL 17.5 · **Issues:** #444 · **Produced by:** probes on made-up rows in a scratch database, `data-raw/near_river_stall_444.R` (`data-raw/logs/near_river_stall_444/rehearsal/`), and the catalog of one table whose walk had stalled in a province-wide build

## The rule

- `CREATE INDEX` looks at every row version. Where it meets one that was updated in place (HOT) and is dead but may still be needed by an open transaction, it marks the index `pg_index.indcheckxmin`.
- The planner leaves a marked index out until every transaction that has an id, and is older than the index, has ended. A session keeps the plan it made: when the older transaction ends a moment later, the running statement does not change.
- Only a transaction with an id counts there, so one that has written something. A session that only reads can cause the mark, by holding a snapshot, but cannot keep the index out. Writers in any database of the server count.
- A caller's own transaction counts too: updates, index and query inside one transaction leave the index out with nobody else there.
- Few rows are enough. Three updates in place out of 163,370 set the mark.
- Another session does not hold back the cleanup of a temp table, so a fixture in `pg_temp` does not reach this fault from a second connection.

## How to see it

An index is usable by the next statement when this is true:

```sql
SELECT i.indexrelid::regclass, NOT i.indcheckxmin
  OR age(i.xmin) > age(pg_snapshot_xmin(pg_current_snapshot())::xid) AS usable
FROM pg_index i WHERE i.indrelid = 'schema.table'::regclass;
```

Another session's view is in `pg_stat_activity`: `backend_xmin` is the oldest transaction still open when its snapshot was taken. An index that is marked, and whose `pg_index.xmin` is not older than that, was left out of the statement's plan. An index that is not marked was open to it, whatever the two numbers. `backend_xmin` below the session's own `backend_xid` is not enough: a session that takes its id after its snapshot shows that with no other writer there. PostgreSQL does not show a running statement's plan to another session, and a plan asked for later is made later, with the indexes back. The signs from outside are a statement that only computes, and the same statement quick from a second connection.

## What helps and what does not

With an older writer open throughout:

| | index used |
|---|---|
| nothing | no |
| `VACUUM (ANALYZE)` after the index, or before it | no |
| `REINDEX` | no |
| the writer ends, no cleanup | yes, in plans made from then on |
| the index is made before the updates | yes |
| the rows are copied to a new table and that is indexed | yes, in a caller's transaction too |

So: build an index before the updates, or on a fresh copy. A copy has costs of its own. It is small, so PostgreSQL gives its scans fewer parallel workers, or none; `WITH (parallel_workers = n)` asks for them. Workers cannot read a temp table at all.

## The near-river walk

A link build makes a group's streams table, updates it about ten times over, and indexes it seconds before `frs_near_river()` plans its walk. For each row of its join the walk looks up the row above on the same line. With both indexes that start at `blue_line_key` left out, each look-up reads the whole table.

**One stalled table, read in the catalog before it was dropped.** All ten indexes were marked. The walk was planned with transaction 8002038 still open; nine of the ten, and all four the walk uses, were made by later ones (8002047 to 8002065). Its quick plan makes that look-up 760,334 times.

**A made-up group of 15,985 segments,** each walk under a 20 s bound:

| open beside it, from before the updates | indexes marked | not usable | walk |
|---|---|---|---|
| nothing | 0 of 10 | 0 | 1.2 s |
| nothing, after `VACUUM (ANALYZE)` | 0 of 10 | 0 | 1.1 s |
| a session that only reads | 10 of 10 | 0 | 4.1 s |
| a writer | 10 of 10 | 10 | **stopped at 20 s** |
| a writer, after `VACUUM (ANALYZE)` | 10 of 10 | 10 | **stopped at 20 s** |
| a writer, walk on the copy | 0 of 4 | 0 | 1.2 s |
| the writer has ended, no further cleanup | 10 of 10 | 0 | 1.2 s |

All but the second and the sixth row had about 160,000 dead rows in the table, so dead rows do not explain the stall. They cost little in the first and the last. The walk beside an open reader took three times as long with the same dead rows and every index usable.

**The copy costs little where nothing is wrong.** The whole of `frs_near_river()`, two pairs, five runs of each in turn: median 2.33 s against 2.22 s, and the same rows both ways. Without `parallel_workers` the walk on the copy got no workers and took 1.85 s, against 0.98 s with three and 1.00 s on the streams table (medians of five).

**What this does not explain.** Some recorded stalls began while another session was only reading. Nothing recorded whether it held a transaction id. `options(fresh.near_river_plan = TRUE)` prints each walk's plan and its usable indexes, so that the next one can be read.
