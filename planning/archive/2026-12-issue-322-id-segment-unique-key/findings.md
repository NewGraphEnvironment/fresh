# Findings — Backlog move 5: id_segment identity at assignment (#322)

## Issue context

**If we do it:** persisted habitat tables get a key that cannot collide. **If we never do:** orphaned rows keep another run's id_segment, and no constraint catches a duplicate.

This is move 5 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 5, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

### Batch 2: id_segment identity at assignment

**Why here:** Both need one key design for persisted habitat tables. #218's original unique index is unsafe: 81 of 275 derived ids collide inside one group, so the key has to include `linear_feature_id`.

**Touches:** `R/utils.R`, `R/frs_break.R`, `R/frs_network_segment.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`, `R/frs_near_river.R`, `research/id_segment_identity.md`, `data-raw/`, `CLAUDE.md`

**To decide at the gate:**

- The unique key for persisted habitat tables (stored data: the owner's call at the plan gate).
- A migration, or an orphan audit, for rows #300 describes.

| issue | title |
|---|---|
| #218 | Document and enforce that id_segment is unique only within a watershed group |
| #300 | An orphaned species' habitat rows survive custom-AOI runs, and keep an id_segment from the run that wrote them |

The issue's only comment is its claim. Neither member has a comment that asks for
anything beyond its body: #218's one comment is the 2026-09-26 measurement its body
already carries, and #300 has none.

## What the members ask, as read on 2026-12-03

- **#218**, two asks. (1) Roxygen that calls `id_segment` "unique" says unique
  within what, and names the real key. Mostly done by earlier releases; Phase 4
  lists every remaining sentence. (2) A unique index on the persisted habitat
  tables, on `(id_segment, watershed_group_code)` plus `species_code`, "wherever the
  tables are created: fresh, or link's persist init if link owns them".
- **#300**: a species' rows that no later custom-AOI run classifies are not removed
  by one, and keep the `id_segment` of the run that wrote them, so inside one parent
  segment they can name a different sub-segment. It says what closes it is making
  `id_segment` mean the same thing across runs, at both assignment sites. It lists
  two things not yet measured: how many such rows exist on a shared instance, and
  whether `frs_cluster(species = NULL)` and `frs_habitat_overlay()`'s species
  discovery pick them up.

## Exploration, 2026-12-03 (`origin/main` at 70ac0230, v0.59.0; read, not yet measured)

### The assignment sites

| site | where | value |
|---|---|---|
| base rows | `.frs_add_id_segment()`, `R/utils.R:715` | `linear_feature_id`, for every row with a NULL `id_segment` |
| rows made by breaking | `frs_break_apply()`, `R/frs_break.R:696-703` | `(SELECT max(<segment_id>) FROM <table>) + row_number() OVER (ORDER BY seg_id, downstream_route_measure)` |
| link's working streams table | link `main`, `R/lnk_pipeline_prepare.R` (prepare) and `.lnk_pipeline_break_reassign_id()` in `R/lnk_pipeline_break.R` (after each break round) | `row_number() OVER (ORDER BY blue_line_key, downstream_route_measure)`, 1..n within the table, with a unique index on `id_segment` |

`frs_network_segment()` calls the first two (`R/frs_network_segment.R:165` and
`:219`). link calls `fresh::frs_break_apply(segment_id = "id_segment",
measure_precision = 0L)` on its own table and renumbers afterwards, so the value
fresh inserts there lives only until link's next statement, but it must be a
unique integer while it lives: the unique index is in place during the insert.

The research note's sentence that `fresh.streams` was "written by an earlier
pipeline", since removed, is true of fresh's code and wrong about the table: link
writes it today. The same sentence is in `CLAUDE.md` and in `research/README.md`'s
row for the note.

### Who constrains what

- link's persist tables: `PRIMARY KEY (id_segment, watershed_group_code)`, from
  `.lnk_cols_clause()` with `pk <- c("id_segment", "watershed_group_code")` in
  `R/lnk_persist_init.R`. Its habitat tables there are per species
  (`streams_habitat_<sp>`), not fresh's long format.
- fresh's own tables: no unique index anywhere in `R/` (a grep for `UNIQUE` and
  `PRIMARY KEY` finds none). `.frs_habitat_target()` (`R/utils.R:118`) creates the
  long habitat table with nullable columns; `.frs_near_river_table()`
  (`R/frs_near_river.R:475`) creates `<to>_near_river` with a plain
  `(id_segment, watershed_group_code, measure, threshold, distance_max)` index;
  `.frs_persist_streams()` (`R/utils.R:1851`) creates `to_streams` with
  `CREATE TABLE IF NOT EXISTS ... AS SELECT * ... LIMIT 0`, which copies no
  constraint.

### What link reaches

`fresh::frs_habitat_classify()` with the default `wsg_code = NULL`, on
`<schema>.streams` into `<schema>.streams_habitat` (`R/lnk_pipeline_classify.R`),
then `frs_habitat_overlay()` with a bridge and `frs_order_child()`. Four internals
through `getFromNamespace()`: `.frs_run_connectivity`, `.frs_habitat_models`,
`.frs_near_river_specs`, `.frs_sql_num`. It drops `<schema>.streams_habitat` in its
prepare step and `<schema>.streams_habitat_near_river` just before classifying, so
in a full run both are created empty by fresh. It does not call `frs_habitat()`.

### Why a number cannot carry identity across runs

`frs_habitat()` builds its gradient classes from the species it is given
(`R/frs_habitat.R:507-519`), so a run for fewer species breaks the same parent at
fewer measures. Any id derived from an ordinal, within the table or within the
parent, then names a different stretch. The streams table holds each sub-segment's
position (`downstream_route_measure`, generated from the geometry by
`frs_col_generate()` as `ST_M(ST_PointN(geom, 1))`); the habitat and `near_river`
rows hold no measure of the segment.

### Installed packages

`check_pkg_stale.sh`, 2026-12-03: the installed link is 0.78.1 against 0.103.0
released. Phase 3 installs link's `main` into temporary libraries for the suite
comparison and leaves the shared library alone.

## Phase 0 measurements, 2026-12-04 (branch at 195b7cfc + Phase 0 scripts)

### The audit (`data-raw/habitat_key_audit_322.R`, logs `data-raw/logs/habitat_key_322/<db>_*`)

Three databases, run 2026-12-04 00:35-00:44 UTC: the fwapg the tests' `PG*`
names (`testfwapg`, 39 tables), the local Docker fwapg (`dockerfwapg`, 382 tables)
and the shared bcfishpass instance (`bcfishpass`, 11 tables).
432 tables of the three shapes in all.

- **Duplicate key groups: 0 everywhere**, under fresh's key and under #218's
  pair, on every table of every shape (summary files, `dup_groups_*`). No table
  fresh wrote holds a duplicate, so Phase 0's stop condition was not met.
- **NULL in a key column: 0 rows** on every table.
- **Unique indexes already present:** every link-numbered persisted `streams`
  table carries one (24 of 24 on testfwapg, 156 of 156 locally): link's primary
  key on `(id_segment, watershed_group_code)`. link's persisted
  `streams_near_river` tables without `linear_feature_id` carry a primary key on
  `(id_segment, watershed_group_code, measure, threshold, distance_max)`, which
  is exactly fresh's key for that shape (9 of 9, 18 of 18). No fresh-numbered
  table and no long-format habitat table carries any unique index (0 of 4 + 3
  streams, 0 of 136 habitat).
- **Leftover rows (Part 2): 0** in 236 name-paired tables (1 on bcfishpass, 9
  on testfwapg, 226 locally), every pair matching its streams table on the key at
  share 1.0, and 0 parents where a species' id set differs from the streams
  table's. A shared instance holds few pairs a leftover could be in, as the plan
  expected (link drops its working habitat table every run).
- **Finding 1 confirmed on tables (Part 3):** in all 180 non-empty
  link-persisted `streams` tables (24 + 156), `id_segment` equals
  `row_number() OVER (PARTITION BY watershed_group_code ORDER BY blue_line_key,
  downstream_route_measure)` on every row (0 out of order, every group starting
  at 1), `fresh.streams` (99 groups, 3,815,147 rows on testfwapg) among them.

### #300 reproduced (`data-raw/habitat_leftover_repro_322.R`, `repro_300.csv`)

Two `frs_habitat()` runs over the Richfield Creek subtree, two labels, one
shared `to_habitat`, `to_streams = NULL`; first CO + BT, then CO alone, on
testfwapg. Run 1 cut the AOI into 864 segments, run 2 into 464. Afterwards 464 CO
rows (run 2's) and 864 BT rows (run 1's, every one a leftover):

| leftover BT rows against run 2's streams table | rows |
|---|---|
| no segment with that id on that parent | 673 |
| a segment with that id, same start, different end (the misreading) | 67 |
| a segment with that id, different start | 0 |
| a segment with that id and both measures equal | 124 |

So 67 of 864 (8%) are read as habitat on a different stretch by any reader
keyed on the id or on the start; 673 (78%) read as nothing.

### #300's two unmeasured questions (one `pg_temp` fixture, 2026-12-04)

On the `helper-near_river.R` network: classify CO + BT, remove parent 15 from
the streams table, classify CO alone (custom AOI).

- `frs_cluster(species = NULL)` discovers BT, a species present only as an
  earlier run's rows, and processes it ("BT: 8 disconnected removed").
- `frs_habitat_overlay(species = NULL)` discovers BT from the whole `to` table
  and flips 8 BT rows. The rows on the parent that left the network (BT and CO,
  one each) are untouched: both readers act only on rows that join a current
  streams row. So a leftover is acted on exactly when its id still names a
  current segment, which is #300's misreading, not a separate defect. Not filed.

### The two write shapes the review could not settle

- **`overwrite = FALSE` a second time over the same ground:** on `main` it
  writes every row again (the Phase 1 test "a second append ... raises" fails
  there with the count doubled); on the branch it raises a duplicate-key error
  and the table is unchanged.
- **A whole-group write from a streams table with no `linear_feature_id` into a
  habitat target that has it** succeeds and writes NULL there in every row (9
  of 9). Filed as #353; not fixed here. The new index does not constrain those
  rows.

## Phase 2: the guards, each shown to fire (2026-12-04)

`dev/mutation_sweep.R` on the local Docker fwapg (over the tailnet one test run
took about 5 minutes with other jobs on that database; locally the whole sweep
took minutes). Results in `data-raw/logs/habitat_key_322/mutation_sweep_results*.csv`.

| site | caught by |
|---|---|
| habitat target ensures key | each table carries its key (6 tests red) |
| near_river table ensures key | each table carries its key |
| persist streams ensures key | each table carries its key |
| to_streams checked before classify | a to_streams holding duplicates is refused before classify (pipeline file) |
| lookup counts only unique (`indisunique`) | each table carries its key (the plain `near_river` index has the key's columns) |
| non-DBI connection returns | the mocked classify tests in test-frs_habitat_classify.R |
| existing unique index: no DDL | the owner-key test and the two-connection test |
| key column absent: no DDL | a target that has not gained the parent column yet (test added for it) |
| duplicates counted among non-NULL | the legacy target left to the NULL-key guard |
| duplicates refused | a target holding duplicate keys is refused |
| index name carries table hash | two tables whose names truncate alike |
| lost race reads again | two connections ensuring one table's key |
| species deduplicated | a repeated species code writes each row once |

13 of 13 caught, every baseline 0 red and 0 skipped. The mirai job body's copy
of the to_streams check is not sweepable (a daemon runs the installed package);
the two-worker test in test-frs_habitat_schema.R covers that body.

The red-first set was confirmed on the baseline commit in a worktree: every
red-set test fails there except the owner-key test, which `main` passes
trivially because it builds no index at all; the sweep's "existing unique index"
row is what makes that test bite.

## Phase 4: every sentence that called `id_segment` unique (2026-12-04)

A grep of `R/` and `man/` for "unique" beside `id_segment`, each with its verdict
under the plan's rule (unique within a group is true of a table link numbered,
false of a shared table fresh built):

| site | verdict | change |
|---|---|---|
| `frs_cluster()` `habitat` | "unique only within a group", then qualified by the lfid sentence | "at most unique within" |
| `frs_feature_index()` description and example | about `fresh.streams` (link-numbered): true, but reads as a property of every table | "at most unique within" |
| `frs_habitat_overlay()` direct and bridged modes | same | "at most unique within" |
| `frs_order_child()` | same | "at most unique within" |
| `frs_habitat_classify()` example | names the key `(id_segment, watershed_group_code, linear_feature_id)` | "at most unique WITHIN" |
| `frs_habitat()` `to_streams` (history of the pre-0.53.0 key) | same | "at most unique within" |
| `frs_network_segment()` "Assigns a unique `id_segment`" | **false**: unique within `to` only | says so, and how each kind of row is numbered |
| `frs_network_segment()` example | named the pair as the link back | names the parent too |
| `.frs_persist_delete_key()` (internal) | says which artifact each half is about | unchanged |
| `frs_break_apply()` `segment_id` | silent on uniqueness | gains: new rows take `max + row_number()`, unique within `table` only |

`pkgdown::check_pkgdown()`: no problems. `lintr`, compared per file, linter and
line against a worktree of `origin/main`: 1,822 lints there, 1,912 here; every
added lint is in a file or block this branch wrote, and all are
`indentation_linter` hanging-indent lints in the shape the package's existing
`sprintf()` SQL carries, or `object_usage_linter` on the new helpers' names,
which lintr resolves against the installed package (`code-check-r.md`). The two
`brace_linter` lints the new helper had are fixed.

## Phase 3: link is unchanged (2026-12-04)

- Function diff between fresh `main` and the branch, both installed: changed
  `.frs_habitat_target`, `.frs_near_river_table`, `.frs_persist_streams`,
  `frs_habitat`, `frs_habitat_classify`; added the three key helpers. link
  reaches the first, second and fifth through `frs_habitat_classify()`; its
  `fresh::frs_habitat` mentions are roxygen only. The four internals it takes
  through `getFromNamespace()` are identical, `.frs_run_connectivity`'s seven
  formals unchanged.
- The link-shaped test (ids 1..n, near_river rule, classify twice, overlay,
  order-child, connectivity) passes with the key in place.
- link `main` (0.104.0) suite against fresh `main` and the branch, each from its
  own temporary library: 1,723 tests each, 1,710 passed and 13 skipped each,
  0 differing tests.
- **Not run:** the cost script (`data-raw/habitat_key_cost_322.R`) — the
  session's budget ran short; owed. A full link pipeline per group — owed at
  link's next pin bump.

## Code-check (branch, 3 rounds)

Round 1: 3 fragile (integer64 audit counts, timed build, invariant scope),
fixed. Round 2: 2 fragile (a recreated table's index name skipped silently,
CLAUDE.md on link's working key), fixed, neither inside a round-1 fix. Round 3:
named the mechanism (a label trusted for the property it names), enumerated its
7 sites in the diff, and found it holding at all but one: a whole-group write
from a source without `linear_feature_id` writes NULL parents, which the key does
not constrain. That is #353, pre-existing and filed in Phase 0; the docs that
promised an append always raises now say NULL-keyed rows are not constrained.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Audit wrapper exited 1 although all three audits exited 0 | `tail -1 a b c` is invalid; each log carries its own `exit=` line, read those |
| A sweep run through `Rscript -e 'source(...)'` printed nothing and exited 0 | its main is gated on `sys.nframe() == 0`; run it as a script with `R_ENVIRON_USER=/dev/null` and shell `PG*` to aim it at another database |
| Sweep site "non-DBI connection returns" resolved in `.frs_add_id_segment` | the line occurs three times in `R/utils.R`; occurrence 3 |
| `share_match` warned "NAs produced by integer64 overflow" | RPostgres returns bigint as integer64; convert to double before dividing |
