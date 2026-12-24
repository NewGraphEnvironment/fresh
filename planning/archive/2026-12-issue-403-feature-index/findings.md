# Findings — Backlog move 19: the feature index on the finder's table, and the downstream walk's record re-verified (#403)

## Read while planning, 2026-12-24

Code at `origin/main` 63284382 (v0.63.1). Database: a local fwapg, PostgreSQL 17.5, PostGIS 3.5.2, GEOS 3.9.0. Another session was running statements on it, so nothing here is a timing to quote.

**#402**

- Both failures reproduce as plain SQL on temp tables: `column f.wscode_ltree does not exist` and `column f.ctid does not exist`. A subquery that selects `*, ctid AS pos` works. `ctid` of a view is an error.
- A predicate naming `blue_line_key` is ambiguous once the lookup is joined, so the filter has to sit inside, on the features alone.
- Two forms of the lookup, on the 3,717 Bulkley rows of `bcfishobs.observations`: the `lead()` window `.frs_enrich_breaks(parent = TRUE)` uses, and one indexed lookup per feature. Same segment for every row, none unmatched, about 0.2 s each.
- Blue lines with two segments at one `downstream_route_measure`: 0 province-wide.
- Gaps over 1 mm between a segment's `upstream_route_measure` and the next start: VICT 27, SKGT 46, LKEL 72; the largest is 3.1 mm. Enough for a test on a small group.
- `.frs_table_has_col_quick()` has one caller, `frs_feature_index()`. It learns that a column is absent from a failed query, which aborts an open transaction.
- link's `R/` and `tests/` name neither function.
- Move 17 (#398) will change the follow-on example's `col_feature_id` in the same help page. On this date its branch holds only its plan.

**#399**

- Reproduced with one query each: 50,280 of 83,642 edge 1100 rows with no local code; BULK 238 of 358; BULK 574 of 1,624 edge 1450 on side lines; 2,013 main-flow rows with `nlevel(localcode) > nlevel(wscode) + 1`, 1 in BULK; 0 blue lines with two wscodes.
- The installed `FWA_Downstream()` body reads as the file describes. The 10-argument form fresh calls passes `downstream_route_measure_a` as both of the 11-argument form's measures.
- "14 to 67 m": the six `entry` rows of the kept comparison with a negative `centre_diff_m` are 24.4 (three) and 67.1 (three). A 14.2 exists in the bank column (`diff_m`), for a segment that is not one of the six.
- The 17.8 km stretch: no main line in BULK misses more than 100 m between consecutive rows, so it is a jump from a tributary to its parent. The largest jump among the 2,462 kept starts is 1,556 m, so the kept comparison does not hold it.
- `v0.44.0` resolves, and its `frs_network_features()` reads through `frs_db_query()`.

- `fresh_default.streams` today against the October record: SALR 10,615 (11,392), LKEL 3,315 (7,448), CHWK 8,609 (14,347), LSKE 37,636 (77,496); about 5.5 M rows (11.3 M). SETN holds 80,538.

**From the plan review's probes, run again here**

- Gaps whose two sides differ in local code: VICT 11 of 27, SKGT 36 of 46, LKEL 40 of 72.
- `SELECT Feature_ID` on a table with a quoted `"Feature_ID"` fails: `column "feature_id" does not exist`.
- A table with an inheriting child has relkind `r` and returns `(0,1)` twice.

## Issue context

**If we do it:** `frs_feature_index()` works on the table `frs_feature_find()` writes, and on one with no id column, as its help says; and `research/fwa_downstream_walk.md` says what is true of the function and the database fresh uses now. **If we never do:** both calls stop with a database error about a missing column, and the next downstream walk is written from counts mostly unchecked since October.

This is move 19 of `planning/backlog.md` (#401). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 19, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

Waits on no move. It shares `R/frs_feature_index.R` and its help page with move 17 (#398), and `CLAUDE.md` or `NEWS.md` with moves 5 (#322), 10 (#355), 17 and 18 (#387); a shared file is no wait, and whichever merges second brings `main` in.

## Batch 22: The feature index on the table the finder writes

**Why here:** one function. #402 was found while move 17 was planned, so it joins another move.

**Touches:** `R/frs_feature_index.R`, `man/frs_feature_index.Rd`, `tests/testthat/test-frs_feature_index.R`, `dev/mutation_sweep_sites_feature_index.csv`, `NEWS.md`

**To decide at the gate:** nothing for the owner. Settled as mechanism:

- `frs_feature_index()` looks the watershed codes up when the features table lacks them, and leaves the caller's table as it found it. Writing them in `frs_feature_find()` would add two columns to a table `frs_network_segment()` and `frs_habitat_access()` also build and read.
- The lookup reads `whse_basemapping.fwa_stream_networks_sp`, so its test uses real FWA rows; the present fixture's blue lines are invented. It takes a segment's top from the next segment's start on the same blue line, not from `upstream_route_measure`, which can stop millimetres short of it, and says how many features found no segment. `.frs_enrich_breaks(parent = TRUE)` has that rule, but it alters the table it is given.
- The label filter is applied before the lookup is joined. After it, a filter naming `blue_line_key` is ambiguous.
- With no id column the help promises row position, and the query fails: it reads `f.ctid` through a subquery that does not carry it. The subquery carries it, but only when the caller leaves `col_feature_id` at its default. A column the caller names and the table lacks is refused, since it would otherwise return row positions in place of ids.
- A view with no id column is refused by name, and so is a table with only one of the two codes. Every refusal comes before the `DROP`.
- A features table that carries the codes and the id column gets the statement it gets today. Rows whose codes are NULL still match on their own line only.

No repo calls either function outside fresh, and link's modelling path does not reach them.

**Done when:** a test runs `frs_feature_find()` and then `frs_feature_index()` in both directions, with a feature on another blue line that only the codes can match, and fails without the lookup; a feature in a gap between two segments gets the codes of the lower one and is not counted; a feature no segment holds, such as one past the top of its line, is counted in the message and matched on its own line only; a filter on `blue_line_key` works with the lookup; a table with no id column returns arrays; an absent column the caller named, a view with no id column and a table with one code are each refused by name, with an existing `to` left in place; the features table has the columns it had before the call; the statement for a table with codes and an id is the same text as before. The two help examples are run in sequence with the corrected names, whether or not move 17 has merged.

| issue | title |
|---|---|
| #402 | frs_feature_index() fails on the table frs_feature_find() writes: no watershed codes |

## Batch 23: The downstream walk's record re-verified

**Why here:** no open move touches the file, and both batches are checked on the same local fwapg.

**Touches:** `research/fwa_downstream_walk.md`, `data-raw/network_features_prefilter.R`, `data-raw/network_features_exists.R`, a new `data-raw/fwa_downstream_counts_399.R`, a new `data-raw/logs/fwa_downstream_399/`, `CLAUDE.md` (only if the ratio it quotes or the count of blue lines with two wscodes moves), `tests/testthat/test-frs_network_features-local.R` (its header, only if the SKGT pair count moves)

**To decide at the gate:** nothing for the owner. #399's checklist is the scope. Settled in the build:

- Both scripts capture the walk's SQL by replacing `frs_db_query()`, which `frs_network_features()` no longer reads through. Move the capture first, for the new form only: the old form runs the v0.44.0 source, which still does.
- A count with no kept query gets one in the new script: the Bulkley and province-wide counts, and the answer pairs of CHWK, SAHD, UPET and UTRE. The script takes the 2,426 and the 238 itself, because `data-raw/near_river_check.R` writes over its October record.
- The plan figures for SALR under "Prefiltering the feature side" (77,961 rows estimated, about 314 returned, 14.8 M removed) and the single-run timings beside them are in no script or log: they rest on #272's archived planning notes, are named as that, and keep their date.
- The 6 of 2,462 cannot have a query: its reference walk is not kept in this repo. It rests on the kept log, keeps its date, and is corrected from it.
- Both `network_features` scripts append to their old logs by default; set `NF272_OUT` and `NF281_OUT` each to its own subfolder of the new folder, since both write a `walks.tsv`, with different columns.
- A timing is re-taken only on an idle server, checked in `pg_stat_activity`; otherwise it keeps its old date, which is a valid outcome.
- Each number says which database image it was taken on. Move 13 (#358) is not waited on: moving the image changes no count of codes. The two geometric statements (the connectors inside their polygons, the 17.8 km gap) carry their image.

**Done when:** every section has its own `**Verified:**` date, the oldest first in the header; each count has a kept query or is named as resting on the kept log or the archived notes; each script's new capture is proved by a run of one small group in which the forms agree (the prefilter script gains the same override for a busy server the other has), and the full default run is made only when the timings are retaken; the research-file check no longer flags the file, or the section still holding an old date is named with its reason.

| issue | title |
|---|---|
| #399 | Re-verify research/fwa_downstream_walk.md |


## Build findings, 2026-12-24

### The feature index (#402)

- The test file went from 6 failures on unchanged code to none with the lookup; the frozen statement passes on both
- `expect_no_message()` also catches PostgreSQL's NOTICEs from `DROP TABLE IF EXISTS`, so a test for silence names the message text
- A test of a gap between two segments needs a gap where a tributary joins. Two sides with different local codes are not enough: then no other line's answer depends on which side is taken
- Not filed, outside #402: `frs_feature_index()` with `to` equal to `features` or `segments` and `overwrite = TRUE` drops its own input. `frs_feature_find()` guards against that and the index does not

### The downstream walk's record (#399)

- The six sampled walks shorter than the reference are 24.4 m short (three) and 67.1 m short (three). The "14" in "14 to 67 m" is a value from the bank column of another row. The archived notes keep what they said
- The 17.8 km jump, on a BULK table with no breaks. From the bottom row of each line, the straight distance to the first row the walk returns on another line is at most 1.2 km for main lines and 1.8 km for side lines, where the row has a local code. Rows with no local code jump up to 124 km, and one (17021746, edge 1100, no local code) jumps 17.7 km. No line has a gap over 50 m between its rows. So the figure most likely came from an origin with no local code, which `frs_near_river()` stopped walking from two commits after the figure was written. The October notes do not name the segment, so this is likely and not shown

### Claim by evidence, `research/fwa_downstream_walk.md`

"Counts" is `data-raw/logs/fwa_downstream_399/counts_<section>.tsv`, taken 2026-12-24. "October" is a figure kept at its date.

| claim | evidence |
|---|---|
| an origin with no local code takes every ancestor's bottom row | counts, `body`: 2 of 2 on made-up codes |
| 17012154 at 4,595 m taken from 2,760 m | counts, `body` |
| nested local code taken as downstream; 1 in BULK, 2,013 in the province | counts, `body` and `province` |
| 6 of 2,462 shorter, by 24 to 67 m | counts, `record` (read from the October CSV) |
| `subltree()` truncates | counts, `body` |
| 2,426 rows with no local code, all side lines or `999.*` | counts, `bulk` |
| 238 of 358, and 50,280 of 83,642, edge 1100 | counts, `bulk` and `province` |
| 574 of 1,624 edge 1450; connectors inside their polygon | counts, `bulk`: 0 of 3,227 over 1 m outside |
| jumps of 1.2, 124 and 17.7 km | counts, `bulk` |
| the old 17.8 km jump | October planning notes of #259, no segment named; not found again |
| no blue line with two wscodes | counts, `province` |
| 0 in CHWK, SAHD, UPET; 22 of 40,495; 1.00 M of 1.05 M | counts, `pairs`; `answer_pairs_skgt.tsv` agrees |
| 77,961 and 314 rows; 14.8 M rows removed; 8 s, 7.6 s, 2.9 s | October planning notes of #272 |
| the timing table; 0.07-0.15 s and 0.7 s | October, `data-raw/logs/network_features_272/walks.tsv` |
| 1.1 to 15 times; 1.00 to 1.24 times; 41 s, 50 s; 180,313 | October, `data-raw/logs/network_features_exists_281/` |
| 4,829,028 pairs, 37.9 of 45.3 s, 538,912 kB | October, plans in the same folder |
| `fresh_default` rebuilt since October | SALR, anthropogenic view: 5,611 segments now, 6,183 then, old and new forms agreeing each time |
| GEOS | 2026-11-24, `data-raw/logs/docker_rebuild_324/` |

The 1.1 to 15 times ratio and the count of blue lines did not move, so `CLAUDE.md` is unchanged; nor did SKGT's pairs, so the test's header is too.
