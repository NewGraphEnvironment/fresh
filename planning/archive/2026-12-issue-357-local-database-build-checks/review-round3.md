# Code check, round 3 (#357)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (tables skipped), and 9 more, long ones cut short: "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials". The rest of its headings not read past the index.
- `code-check-shell.md`: 21 headings, long ones cut short: bash 3.2 traps, Quoting, Paths, `mktemp`, BSD against GNU, GNU `stat`/`date`, `&` over `&&`, git plumbing, psql, second EXIT trap, `local`, `grep -c`, failed `git fetch`, `curl -o`, failed `cd`, apostrophe in a comment, `a && b || c`, SIGPIPE, `for x in $(cmd …)`, EXIT against RETURN, Python CLI log and `wait`. The rest not read past the index.
- `code-check-r.md`: 19 headings, long ones cut short: tests that silently do not run, `error` against `failed`, `skip_if_not()`, driver values, `::text`, `identical()` on reader results, `sort()`/`order()`, `match()` and NA, `expect_false(identical())`, Postgres row order, float formatting, Rscript reading as it runs, `expect_gt()` and `info`, top-level `on.exit()`, `tolerance`, `R CMD build` directories, `ifelse()`, `information_schema`, `expect_message()`. The rest not read past the index.
- `code-check-spatial.md`: 6 headings: ogr2ogr column order, GDAL's partial read, bcdata's empty result, bcdata's all-missing column, GDAL's cached failed open, FWA `upstream_route_measure`. The rest not read past the index.
- index, diff and changed files read from file

## What each token covers

| Token | Computed from | What the guarded code reads | Not covered, and whether it matters |
|---|---|---|---|
| watershed (`frs_fwapg_watershed_current()`) | `exbc` absent from `fwa_watershedatmeasure()`, or the clamp present in `fwa_upstreambordercrossings()` | `fwa_watershedatmeasure()`, which also calls `fwa_slicewatershedatpoint()` | **`fwa_slicewatershedatpoint()`: matters, finding 1.** It raises the same error, is unclamped on `newgraph`, and only the rework clamps it. |
| head case (`frs_fwapg_head_current()`) | the open-top comparison absent from `fwa_locatealong()` | `frs_point_locate()` calls that function alone | Nothing that matters. A broken function worded another way runs the test and fails it. |
| "the schema is whole" (`HAS_SCHEMA`) | `bcfishobs.observations` exists, and `uq_species_code` on `whse_fish.species_cd` | also `whse_fish.wdic_waterbodies`, the columns of `observations`, any schema file newer than v0.3.2 | `wdic_waterbodies` dropped alone: stops at its truncate, loudly, before anything is changed. A newer schema file is not applied to an existing schema; `process.sql` then fails inside its own transaction if it needs it. Not findings. |
| the source table exists (`HAS_SOURCE`) | its name | its columns and types | A wrong shape fails loudly. Key equality across the two shapes is recorded in `source_table.txt`. |
| `require_rows` | a count above 0 | a whole table | A short load. The comment claims only the empty case. |

## Mechanism behind the earlier findings

One route to an outcome is observed, and the token or the sentence is then written for the outcome itself, as if that were the only route. `uq_species_code` was one of the things a whole schema needs; "same distance" was one of the things a tie shows; "newer" was one of the states a failed run leaves; the unordered pick was true of some match types.

Places it reaches in this diff:

| Place | Routes to the outcome | Verdict |
|---|---|---|
| watershed key, and each sentence saying a migration "ends" the error | two callees raise it, one was looked at | **finding 1** |
| head key | one function, one comparison | sound |
| `HAS_SCHEMA`, `HAS_PART`, the message | table above | sound; every miss is loud |
| the two printed DROPs | after both, none of `HAS_PART`'s three arms holds | sound by reading; the record that it was run is **finding 3** |
| "newer, or empty" in `docker/README.md` | truncate, then a copy that loads nothing; the source load commits in batches, so partly loaded is possible too | see "Read and not raised" |
| compare.R "tie, line" | what the unordered pick feeds: waterbody key, codes, measure, and not the lookup | **finding 2** |
| compare.R "input" in `compare_rerun.txt` | run 1's input columns were filled from run 2, so 0 is by construction | disclosed in that file's header |
| the migration-trial test's skip | both keys current | sound for the two named migrations; a trial that changes nothing fails, as its comment says |

## Findings

- **[severity: fragile]** tests/testthat/helper-db.R:90-101 (and CLAUDE.md:261; tests/testthat/test-frs_fwapg_gate.R:1-15 and 111; planning/active/findings.md:52) — On a `newgraph` build `fwa_watershedatmeasure()` still raises `line_interpolate_point: 2nd arg isn't within [0,1]`, while the key reports the fix present. `drop_exbc` removes one of two routes to the error. The other is `fwa_slicewatershedatpoint()`, which `fwa_watershedatmeasure()` calls in its `cut` step: its fraction, `ROUND((meas - downstream_route_measure) / length_metre, 5)`, is unclamped there. The rework clamps that function too, which the diff never mentions.
  - Measured on the scratch build, read-only: 400 sampled stream tops, each sent at its segment's own `upstream_route_measure`, chosen where that measure runs past `length_metre`. 26 raised the error, all 26 inside `fwa_slicewatershedatpoint()`. Through fresh itself, with `frs_fwapg_watershed_current()` returning TRUE, `frs_watershed_at_measure()` raises it at 355995099 / 617.995870748357, 359008581 / 53.59204243873515, 360238943 / 428.4865526855768 and 356371237 / 468.7576561052412. The sample was picked to reach the case, so 26 of 400 is not a rate.
  - Why it matters: `FRESH_FWAPG_CURRENT=true` certifies "`fwa_watershedatmeasure()` has its fix" and the test passes, because it asks one position (359434058 at 159). These four sentences are false as written: "`fwa_watershedatmeasure()` does not raise", "`drop_exbc` ends it", "Either ends the error", "The error comes from `fwa_upstreambordercrossings()`". The two fixes are also not equal: the rework covers both routes, `drop_exbc` one.
  - Either narrow the claims to the route through `fwa_upstreambordercrossings()` and name the other, or have the key also require the clamp in `fwa_slicewatershedatpoint()`, after which a `newgraph` build is not current for this fix and `gate_states.txt` changes. `research/fwa_point_snap.md`'s bullet is scoped to the one position ("the error above") and holds. #336's body carries the same claim.
  - Hits a place changed in an earlier round (the CLAUDE.md and helper-db.R sentence on which fix can be present alone). That sentence is still true; the ones around it are not.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/compare.R:17-20 — "the one it keeps decides the line's waterbody key and watershed code link" is half false. `process.sql` joins the kept segment back to `candidates` on observation, blue line and equal distance, so every exactly tied segment gets its own row with its own `linear_feature_id`, and that id is what the A and C lookups on the watershed code join. The kept segment supplies the waterbody key, the two FWA codes and the measure, not the lookup link. The committed table agrees: of 313 stream rows (A to C) placed differently, none changed match type and none changed distance, while the 1,547 lake and wetland rows that changed line all did change distance. `findings.md` names only the waterbody key, which is right.
  - Hits a place changed in an earlier round (compare.R's classes, rewritten since round 2).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/refusals.txt:12-13 — "the two DROPs it printed are the two below, and the loader then ran" has no run behind it in the record. `instance.sh` logs every compose call, and `first_instance.tsv` shows the refusal over the v0.2.0 schema at 15:49:12, then `down` at 15:50:11. The next loader run, at 15:51:16, is the full load on a new, empty data directory. So the log holds no run of the loader after the DROPs. If it was run some other way, say how; otherwise the remedy the loader prints is checked by reading only, and the sentence should say that.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A wrapper's exit is not the work"

## Numbers checked against their source

- `compare.txt` and `compare_rerun.txt`: totals, percentages and class counts agree with each other and with `placed_differently.csv` (2,438 rows; 69 tie, 2,369 tie on a line; 1,547 farther by more than 1 m; at most 1,479 m). `compare_rerun.txt` cannot be recomputed from a committed file.
- `findings.md`: 375,965 matches in both runs is the sum of the five inserts in `full.log` and in `again.log`; 375,959 and 375,963 stored. 359500676 at 900: the upper segment starts at 900.0000085, and `fwa_locatealong()` returns no row on the scratch build. Release ids 13 to 83,289 in the new source, and 74,495 release observations in the build. 306,027 of 378,947 and 299,498 of 375,962 match the logs. The live source table's own release range was not queried.
- `progress.md`, Phases 2 to 4: 3 h 15 min, 14 min and 56 s match the stamps; one container id and start time over 26 lines.
- `gate_states.txt`: eight states. The sources in the catalogs of both databases agree with "neither fix" and "the watershed fix only" as the keys define them; finding 1 is about that definition. The per-state csv files are not committed, and no state was re-run.
- `suites.txt`: 966, 967 and 965 agree with one test replaced by two. Not re-run.
- `source_table.txt`: the note's figures match `compare.txt`.
- `docker/README.md`, the paragraph on running again: 0.6% is 2,386 of 375,958, and six is 1 + 5. 823 of the 2,386 stayed on the same blue line. The three relations it calls empty hold 0 rows.
- `NEWS.md`: each sentence agrees with `load.sh` and the tests.

## Read and not raised

- `docker/README.md`, "newer, or empty": ogr2ogr commits in batches by default, so a source load cut off midway may also leave the table partly filled. Not measured, so not a finding.
- The trial recipe in `CLAUDE.md`: both files exist on the branches it names, and `newgraph`'s file of the same name replaces `fwa_indexpoint()` alone.
- The upstream load files are unchanged between the commit the plan read and the one the stamps record.
- Private text in the diff's added lines: home-directory paths, host names, tailnet addresses, access keys, machine sizes. None found.
- Not run: `load.sh`, `run.sh`, `instance.sh`, the test suite, any migration trial.
