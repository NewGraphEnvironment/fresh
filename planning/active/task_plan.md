# Task: Backlog move 19: the feature index on the finder's table, and the downstream walk's record re-verified (#403)

**If we do it:** `frs_feature_index()` works on the table `frs_feature_find()` writes, and on one with no id column, as its help says; and `research/fwa_downstream_walk.md` says what is true of the function and the database fresh uses now. **If we never do:** both calls stop with a database error about a missing column, and the next downstream walk is written from counts mostly unchecked since October.

Move 19 of `planning/backlog.md`: batch 22 (#402) in Phases 1 and 2, batch 23 (#399) in Phases 3 to 5. One pull request.

## Decided at the gate

Mechanism, from the issue body or settled while planning (2026-12-24), each with its reason:

- **The index looks the codes up; the finder does not write them** (the issue). The caller's table is only read.
- **The lookup is a subquery inside the one `CREATE TABLE` statement**, built by a new internal in `R/frs_feature_index.R`. It uses the rule `.frs_enrich_breaks(parent = TRUE)` has: a segment runs from its own start to the next segment's start on the same blue line, and the last one to its `upstream_route_measure`, top excluded. `.frs_enrich_breaks()` itself is not touched, because link's output rests on it; a test holds the two to the same answer.
- **The window (`lead()`) form, not one lookup per feature.** Both gave the same segment for all 3,717 Bulkley fish observations, in about 0.2 s each, and no blue line has two segments with one start (0 province-wide), so neither has a tie to break.
- **Columns are read once, from `SELECT * ... LIMIT 0`**, as the function already does for `segments`. The present probe learns that a column is absent from a failed query, which aborts a transaction the caller has open. `.frs_table_has_col_quick()` then has no caller and goes. The caller's argument is lower-cased, since the SQL is unquoted, and the table's own names are compared as they are: folding both would let a quoted `"Feature_ID"` past the refusal, and the `CREATE` would then fail with `to` already dropped (review 2).
- **"The caller named the column" is `!missing(col_feature_id)`**, so `col_feature_id = "feature_id"` written out on a table without it is refused as well.
- **Row position stays the row's `ctid` as text**, such as `(0,1)`, which is what the code meant to return. The help says so, and that it holds only until the table is rewritten. Only an ordinary table or a materialized view has one per row, so with no id column anything else is refused by name: a view, as the issue says, and a partitioned table, a foreign table or a table others inherit from, whose positions can repeat (review 4).
- **The count of unmatched features is a `message()`**, sent when it is above zero whatever `verbose` is, as `frs_feature_find()` does for the points it drops. A feature whose segment has a NULL local code did find a segment, so it is not counted.
- **Order inside the function:** every refusal, then the count, then the `DROP`, then the `CREATE`. A `label_filter` that does not parse then also fails before the `DROP` on the lookup path.
- **#399: a count of the FWA network, or of a table `frs_network_segment()` builds from it, that does not reproduce is corrected to what is measured, and the pull request says so.** One that cannot be derived again rests on the record it came from, by name, with its old date.
- **#399: `data-raw/near_river_check.R` is not run.** It writes over its October record.
- **#399: a number taken from link's `fresh_default` build is never corrected on its own** (review 1). That schema has been rebuilt since October: SALR held 11,392 segments and holds 10,615, LSKE 77,496 and 37,636, SETN 80,538 today where the file counts 180,313 reached. Such a count stays beside the timings it was taken with, dated, and named as that build. A rerun replaces a whole table, counts included.
- **Bump: patch.** Two documented calls that failed now work, and no working call changes.

The owner has nothing to decide.

## Phase 1: Batch 22, the feature index on the table the finder writes (#402)

- [x] Before building: the backlog's members re-check for batch 22, as /planning-init step 4 gives it
- [x] Freeze the statement first: from the unchanged code, capture the `CREATE TABLE` text for a table with codes and an id, in both directions and with and without `label_filter`, by wrapping `.frs_db_execute()` with a pass-through, since the function also reads the database, and put it in the test file as literals. The test passes on the unchanged code
- [x] Tests in `tests/testthat/test-frs_feature_index.R`, failing first, all on session temp tables; those that need real segments copy a small group's rows (SKGT, VICT or LKEL, each under 7,000) and skip without `whse_basemapping`:
  - [x] `frs_feature_find()` then `frs_feature_index()`, downstream and upstream, with a feature on another blue line that only the codes can match. The expected arrays come from an independent join in the test, not from the function
  - [x] a feature in a gap between two segments takes the lower one's codes and is not counted. Real gaps exist (27 over 1 mm in VICT, 46 in SKGT, 72 in LKEL); the test takes a gap whose two sides have different local codes (VICT 11, SKGT 36, LKEL 40) and asserts that they differ, since on the others the upper segment gives the same answer (review 3)
  - [x] a feature past the top of its line is counted in the message and matched on its own line only
  - [x] the lookup gives the segment codes `.frs_enrich_breaks(parent = TRUE)` gives a copy of the same features, the gap one included
  - [x] `label_filter = "blue_line_key = ..."` works with the lookup, and the count is of the filtered features
  - [x] a table with no id column returns arrays, with codes and without them
  - [x] refused by name, each with an existing `to` left in place: an absent column the caller named (the default name written out included), a view with no id column, a table with one of the two codes, a table others inherit from with no id column, and a table whose only id column is a quoted `"Feature_ID"`
  - [x] a refusal inside an open transaction leaves the transaction usable
  - [x] the features table has the same columns after the call as before
  - [x] rows whose codes are NULL in a table that has the columns still match on their own line only, with no lookup and no message
- [x] `R/frs_feature_index.R`: the column read, the refusals, the lookup, the count, the carried `ctid`; remove `.frs_table_has_col_quick()`
- [x] Help: `features` says the codes are looked up when both are absent, and what is refused; `col_feature_id` says what row position is; the return value says what the message counts. `devtools::document()`; only `man/frs_feature_index.Rd` changes
- [x] Run the two help examples in sequence, `frs_feature_find()` on `bcfishobs.observations` with `col_id = "observation_key"` and then `frs_feature_index()` on what it wrote, with `col_feature_id = "feature_id"`, on temp tables. If move 17 (#398) has not merged, correct the name in this file's example only; if it has, bring `main` in first. This file's example ships as it ran; the finder's half is move 17's to correct (review 8)

## Phase 2: Batch 22, prove each guard

- [x] Before building: the backlog's members re-check for batch 22, as /planning-init step 4 gives it
- [x] `dev/mutation_sweep_sites_feature_index.csv`: the five present sites still resolve; add one for each new guard: the lookup itself, the segment's top (`upstream_route_measure` in place of the next start), the filter before the join, the carried `ctid`, each refusal, the refusals before the `DROP`, and the count. A site in the new internal names that function in `within`
- [x] Run the sweep for this one test file: every site caught, none skipped. One sweep at a time on the database, as its header says
- [x] `NEWS.md`, under `# fresh (development version)`: one bullet

## Phase 3: Batch 23, the two scripts read the walk again (#399)

- [x] Before building: the backlog's members re-check for batch 23, as /planning-init step 4 gives it
- [x] `data-raw/network_features_prefilter.R`: the new form's capture replaces `.frs_db_get()`. The old form keeps `frs_db_query()`, which the v0.44.0 source reads through. The header says which form reads through which
- [x] Same file: `NF272_ALLOW_OTHERS=1` skips the refusal on a busy server, for a smoke run only, worded as the other script's override is
- [x] `data-raw/network_features_exists.R`: the capture replaces `.frs_db_get()`
- [x] Prove each capture on SALR, the smallest walk, writing to its own subfolder of `data-raw/logs/fwa_downstream_399/`: the prefilter script with `NF272_VIEWS=barriers_anthropogenic_unified`, where the old form finishes in about a second, and the other with `NF281_FORMS=ids,distinct_sql,exists,fn_ids,fn_exists` on one view. Every form of a walk gives one digest. These rows prove the capture and are not timings
- [x] The October logs are unchanged (`git diff --stat data-raw/logs/network_features_272 data-raw/logs/network_features_exists_281` prints nothing)

## Phase 4: Batch 23, a kept query for each count (#399)

- [x] Before building: the backlog's members re-check for batch 23, as /planning-init step 4 gives it
- [x] New `data-raw/fwa_downstream_counts_399.R`: connects through `FRESH_PG*` as its neighbours do, sets a statement timeout, takes section names as arguments so a part can be run alone, and writes one row per count to `data-raw/logs/fwa_downstream_399/counts_<section>.tsv`: section, name, the file's value, the measured value, PostgreSQL, PostGIS and GEOS versions, UTC time. It reads FWA and builds only its own scratch schema, named for the run and dropped on exit
- [x] Section `body`: the installed 11-argument body saved to the log folder, and one query for each claim about it: an origin with no local code joined to an ancestor's bottom row, a row on the origin's own line accepted though above it (17012154), a nested local code, `subltree()` past the end of a code. The 10-argument form fresh calls passes one measure twice to it, which the file should say
- [x] Section `province` (raw network, seconds): 2,013 nested main-flow rows and the 1 in BULK; 50,280 of 83,642 side channels; 0 blue lines with two wscodes
- [x] Section `bulk` (`frs_network_segment()` on BULK, no breaks): 2,426 rows with no local code, all side lines or `999.*`; 238 of 358 edge 1100; 574 of 1,624 edge 1450; every connector inside the polygon whose key it carries; the 17.8 km jump
- [x] The 17.8 km jump is between a tributary's last row and the first BULK row below it, not along one line (no main line in BULK misses more than 100 m between rows). If a query of that shape does not find it, the file names the October planning notes as its source and keeps its date
- [x] Section `pairs`: the answer pairs of CHWK, SAHD, UPET and UTRE by the rule `data-raw/network_features_answer_pairs.R` uses, sharing its fixture and not a copy of it. SKGT goes through the new section too, as its control: it must equal that script's own rerun, saved as `answer_pairs_skgt.tsv` in the new log folder (on record: 22 of 40,495, and 22 of 40,769 with equivalents) (review 7)
- [x] The province, bulk and pairs sections do not depend on each other: run them at once, on separate connections, only when the server is not busy (`pg_stat_activity`), else in turn
- [x] The 6 of 2,462 is read from `data-raw/logs/near_river_259/bulk_compare.csv` in the script: the six rows of class `entry` with a negative `centre_diff_m`, 24.4 to 67.1 m

## Phase 5: Batch 23, the research file (#399)

- [ ] Before building: the backlog's members re-check for batch 23, as /planning-init step 4 gives it
- [ ] Each section of `research/fwa_downstream_walk.md` opens with its own `**Verified:**` line: the date, the database image, and the script or record behind it. A section whose numbers have different dates gives its oldest first and then names what is newer (review 6). The header carries the oldest of all first
- [ ] "14 to 67 m" becomes 24 to 67 m. "Prefiltering a walk by straight-line distance" holds no count: read it against `R/frs_near_river.R` as it is now
- [ ] "Prefiltering the feature side": the SALR plan figures and the single-run timings beside them are named as resting on #272's archived planning notes, with their date
- [ ] Timings: check `pg_stat_activity` and the machine's load. Idle: rerun both scripts in full, the `fn_ids` and `fn_exists` of SETN included, into the new log folder, and replace each table whole, segment and pair counts and the sentences that quote them included, never mixing two builds (review 1). Busy: every timing keeps its date, and the section says why. Never retime with another session on the server. Where October's timings stay, the section says that `fresh_default` has been rebuilt since
- [ ] "Existence walks": say that `frs_network_features()` has read its results without sf since 2026-12-03, so the end-to-end times are of the earlier read, unless they were retaken
- [ ] `CLAUDE.md` changes only if the 1.1-15x ratio or the count of blue lines with two wscodes moved; the header of `tests/testthat/test-frs_network_features-local.R` only if the SKGT count moved
- [ ] `research/README.md`'s row for the file still describes it
- [ ] Run the research-file check: it reads the header's first date and flags one over 60 days old, so timings kept at 2026-10-28 flag it from 2026-12-28. Whether or not it flags on the day, the pull request names each section that still holds an old date, and why (review 5)
- [ ] A claim-by-evidence table in `findings.md`: every number the file gives, with the query, log or note behind it

## Phase 6: Checks and the pull request

- [ ] fresh's suite on the local fwapg, split by file into groups that run at once (each run has its own table names), failures and skips compared with `main`
- [ ] link's suite against fresh `main` and against this branch, each fresh in its own temporary library, compared test by test. Link calls neither function (read 2026-12-24), so no difference is expected
- [ ] `lintr` compared with `main` per file and linter; `pkgdown::check_pkgdown()`; `devtools::check()`
- [ ] `/code-check branch`, three rounds or more
- [ ] `git merge origin/main`, then `/planning-archive`, then `/gh-pr-push` with `Bump: patch`, `Closes #403`, `Closes #402` and `Closes #399`

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof of each change: #402 by tests that fail without each guard (the sweep) and by the frozen statement; #399 by one kept query or named record per number, and by one digest per walk across the forms of each script.
