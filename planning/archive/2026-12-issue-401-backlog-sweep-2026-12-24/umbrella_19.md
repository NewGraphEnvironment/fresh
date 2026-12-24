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
