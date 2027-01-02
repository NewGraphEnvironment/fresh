# Rehearsal on a made-up network, 2027-01-02

`data-raw/near_river_stall_444.R` on a scratch PostgreSQL 17.5 with PostGIS and fwapg's `FWA_Downstream()` and `FWA_Upstream()`, with no FWA data in it. `network.sql` makes the group `SYNT`: a river of 1,000 segments and 999 tributaries of 15, 15,985 in all, each 100 m. The database was set to `random_page_cost = 1.1`, `work_mem = 256MB`, `max_parallel_workers_per_gather = 8` and `effective_cache_size = 96GB`, so that it plans as the `docker/` one does, in 1 GB of memory.

| file | what |
|---|---|
| `cause_synt.csv` | the seven cases, each walk under a 20 s bound |
| `plan_synt_d.txt` | the plan with a writer open: no index usable, a sequential scan per look-up |
| `plan_synt_f.txt` | the plan on the copy, the same writer still open |
| `workers_synt.csv` | the walk statement alone on the streams table, the copy, and a copy without `parallel_workers`, five runs each in turn |
| `times.csv`, `same_rows.csv` | v0.69.0 and the branch, five runs each in turn, and the rows they wrote compared |
