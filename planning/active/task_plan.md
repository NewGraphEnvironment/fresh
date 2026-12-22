# Task: Backlog move 12: local database build checks (#357)

`docker compose run --rm loader --bcfishobs` loads fish observations again, and the fwapg gate tests each behaviour on its own, so a database is reported current for exactly what it has. Members: #334 (the loader's stage 4) and #336 (the gate). One batch, 13, one PR.

`T` in the re-check lines is soul's published tree, set in the same shell: `SOUL=~/Projects/repo/soul; source "$SOUL/skills/_shared/soul_shared.sh"; T=$(soul_published_tree "$SOUL" --offline-falls-back-to-head)`. On a non-zero exit, or any line but `FREE`, build nothing of the batch: write the line under an open-decisions heading and stop.

**Never run a bare `docker compose` in this worktree.** Without the second instance's exports it addresses project `docker`, container `fresh-db`, the live database, on the wrong image and an empty data directory: `down` would remove the live container and `run` could recreate it. Every compose call goes through `data-raw/logs/bcfishobs_load_334/instance.sh` (Phase 1). *(Review, finding 1.)*

## Decided at the gate

Decided by the planning session, 2026-12-21, as mechanism. No fork here stores data, posts upstream or changes what a pipeline outputs.

- **#334: repeat upstream's two load steps in `docker/load.sh`; never call `process.sh`.** The two steps are one `ogr2ogr` and one `psql -f sql/process.sql`. Cutting `process.sh` short depends on its text staying put, and what follows the cut publishes upstream's file. `load_supporting_data.sh` publishes nothing, so it is called as it is.
- **#334: a `--bcfishobs-only` flag runs stage 4 alone.** `docker/README.md`'s quick start runs the loader, then the loader again with `--bcfishobs`. The second run stops at stage 1, because `schema.sql` has a bare `CREATE SCHEMA`. The flag makes that sequence work, and lets stage 4 be tested without a load of about 2 h 40 min. On a database that already has observations it replaces them, and the README says so.
- **#336: option 1, key each gated test on its own behaviour.** The keys read the installed function's source, not the behaviour the test asserts, so a test can still fail on a database that claims the fix. A newgraph build passes the watershed test and fails the head-case test under `FRESH_FWAPG_CURRENT=true`, which is true of it.
- **#336: the `CLAUDE.md` trial example is corrected as well (half of option 2),** since the documented command does not give the head case. Option 3, carrying the rework onto `newgraph`, is declined: fwapg is sending that rework upstream one fix at a time and picks each up after it merges.
- **#336: `include_disconnected` leaves the gate.** No R code in fresh calls `fwa_indexpoint()`, so the argument says nothing fresh depends on. `FRESH_FWAPG_CURRENT=true` then certifies the two behaviours fresh uses and no longer the whole rework.
- **Two statements in #336 are wrong, and Phase 5 corrects its body** (`findings.md`): the rework is on fwapg branch `indexpoint-tiebreak` (a8d00b9), not the branch it names; and on `newgraph` the watershed error ended with `202610131654__watershedatmeasure_drop_exbc.sql`, not with `newgraph`'s tie-break file. The rework also ends it, by itself, another way. *(Review, finding 2: the draft said only the first migration does.)*
- **Split off as its own issue:** fresh's vignette script and examples read `bcfishobs.fiss_fish_obsrvtn_events_vw`, which bcfishobs no longer fills (Phase 5).

## Phase 1: Stage 4 of the loader (#334)

- [x] Before building: bash "$T/skills/_shared/members_check.sh" origin 357 357-backlog-move-12-local-database-build-che --batch 13
- [x] `data-raw/logs/bcfishobs_load_334/instance.sh`, written first: the one owner of the second instance. It sets every variable `docker/README.md`'s "A second instance" exports, by absolute path (project `fresh-357`, container `fresh-db-357`, port 5433, `./postgres-data-357`, the trixie image, `COMPOSE_FILE` naming `docker_rebuild_324/second.yml` so two databases do not each ask for 32 GB of shared memory, `FWAPG_DIR`, `BCFISHOBS_DIR`), with modes `up`, `load [flag]` and `down`. It refuses to run if `docker compose config` names `fresh-db` or port 5432. Record `docker inspect fresh-db` id and start time before the first call and after the last: they must be equal
- [x] A detached fwapg worktree at 7e4327b (`origin/newgraph` on 2026-12-21; the local checkout is far behind). If a newer tip is used, first check that its `db/schema.sql` and `db/migrations/` still leave `fwa_locatealong()`'s upper bound open, or Phase 4's expected head-case failure no longer holds
- [x] `docker/load.sh`, arguments: accept nothing, `--bcfishobs` or `--bcfishobs-only`; refuse anything else (a typo now skips stage 4 silently)
- [x] `docker/load.sh`, before stage 1: when stage 4 is asked for, check that the mounted checkout has `db/v*.sql`, `load_supporting_data.sh` and `sql/process.sql`, so a missing one stops at once and not after stages 1-3. The fwapg checkout checks apply only when stages 1-3 run
- [x] `docker/load.sh`, stage 4, in this order, in place of `make all`:
  - `CREATE SCHEMA IF NOT EXISTS whse_fish`; if `whse_fish.fiss_fish_obsrvtn_pnt_sp` is absent, create it empty with `bcdata bc2pg -e -c 1`, upstream's documented step (the v0.2.0 view needs it)
  - the schema is complete when the constraint `uq_species_code` exists, which the last file (v0.3.2) adds: then keep it. If it is absent and neither a `bcfishobs` table nor `whse_fish.wdic_waterbodies` exists, apply `db/v*.sql` in `sort -V` order. If it is absent and one of them exists, an earlier run stopped partway: stop, and say what to drop. Drop nothing automatically *(review, finding 3: keying on `observations` accepts a half-applied schema)*
  - `load_supporting_data.sh`
  - the `ogr2ogr` load of the source parquet, with `process.sh`'s options, then `psql -f sql/process.sql`
  - print the row counts of the source table, `species_cd`, `wdic_waterbodies` and `bcfishobs.observations`, and exit 1 if any is 0 (`load_supporting_data.sh` uses `curl -s`, so a 404 body can load as no rows with exit 0)
- [x] Nothing in stage 4 names `/vsis3/`, `aws` or `process.sh`; prove it with a grep of the code lines
- [x] Smoke test: `instance.sh up`, then `docker exec -i fresh-db-357 psql -U postgres -d fwapg -v ON_ERROR_STOP=1 < <fwapg worktree>/db/schema.sql`, then `instance.sh load --bcfishobs-only`. It must get through every step and stop at the zero-row check on `observations`
- [x] On that instance, compare `whse_fish.fiss_fish_obsrvtn_pnt_sp` as `bc2pg` made it with the live table: column names, types, primary key, geometry type. A difference in a column the `observation_key` hash reads changes the keys: settle it before the long load
- [x] Also run, through `instance.sh`: a mistyped flag; `BCFISHOBS_DIR` at an empty directory; and `--bcfishobs-only` over a schema stopped after v0.2.0. The first two stop before stage 1, the third says what to drop. Then `instance.sh down` and remove its data directory
- [x] `docker/README.md` (quick start, "What's loaded" row 4) and the usage comments in `docker/docker-compose.yml` and `load.sh`: the flag, what stage 4 loads, and that `bcfishobs.observations` is the table to read (the `fiss_fish_obsrvtn_*` relations are created and stay empty). Say that a rerun empties and reloads the source, the two lookups and `observations` in whichever database it reaches, the first instance by default, and that a failure partway leaves the old observations beside new inputs until it is rerun

## Phase 2: The scratch build (#334, #336)

- [x] Before building: bash "$T/skills/_shared/members_check.sh" origin 357 357-backlog-move-12-local-database-build-che --batch 13
- [x] `data-raw/logs/bcfishobs_load_334/run.sh`, adapted from `docker_rebuild_324/run.sh` (disk watchdog kept, UTC stamps, exit status written last), calling `instance.sh` for every compose command. It refuses a data directory that already exists for the full load only, so the `--bcfishobs-only` runs can use it; the stamp records the fresh, fwapg and bcfishobs commits
- [x] Check 5433 is free and at least 100 GB of disk is; commit; then run the loader once with `--bcfishobs` on an empty data directory, in the background. Last time stages 1-3 took 2 h 42 min and about 60 GB. While it runs, edit nothing under `docker/`, `inst/extdata/` or `data-raw/logs/bcfishobs_load_334/`, and merge nothing into the branch: bash reads `load.sh` and `run.sh` as it goes. Phase 3 needs none of them
- [x] (not needed: it passed in one run) If stage 4 fails after stages 1-3, fix it and rerun with `--bcfishobs-only`; keep both logs and say in the record that the pass came from two runs
- [x] `compare.sh` against the live database, read-only on that side: row counts of the four tables; `observations` by match type; and, for the observation keys on both, the share with the same blue line and measure. The source has grown (382,527 rows in the parquet, 378,971 on live), so counts will differ: account for the difference by keys only on one side, not by a tolerance. List every shared key placed differently and class it as a distance tie or not: `process.sql` breaks ties in no fixed order and the two databases run different GEOS versions, so ties are expected. Any that is not a tie is explained before the PR
- [x] Run `--bcfishobs-only` a second time on the loaded instance: same counts, no error

## Phase 3: Key each gated test on its own behaviour (#336)

- [x] Before building: bash "$T/skills/_shared/members_check.sh" origin 357 357-backlog-move-12-local-database-build-che --batch 13
- [x] `tests/testthat/helper-db.R`: replace `frs_indexpoint_current()` with two keys read from `pg_proc.prosrc` in `whse_basemapping`; an absent function is never current:
  - head case: `fwa_locatealong()` no longer has the half-open test on the rounded upstream measure (`round(... upstream_route_measure ..., 4) > round(... v_measure ..., 4)`), matched whatever its whitespace. The old text's absence is the key, so a later upstream fix worded another way still counts
  - watershed: `fwa_watershedatmeasure()` does not mention `exbc` (so it no longer calls `fwa_upstreambordercrossings()`), **or** `fwa_upstreambordercrossings()` keeps its slice fraction in [0, 1] (`LEAST(GREATEST(` in its source, whatever the case or whitespace), which is how the rework ends the error
- [x] `local_fwapg_indexpoint()` becomes a helper that takes the key and the name of what is missing, for the skip message; update its two callers and the names in `helper-test_names.R` and `test-test_table_names.R`
- [x] `test-frs_fwapg_gate.R`: each behaviour test uses its own key; the watershed test's red side asks the watershed key of the plain connection; the `FRESH_FWAPG_CURRENT` test becomes two, one per behaviour, still on their own direct connection; the comments say that either migration ends the error, and how, and that `newgraph`'s tie-break file is not the rework
- [x] `test-frs_migration_trial.R`, "the real fwapg migrations pass the screen": it asserts `include_disconnected`, so it fails on any trial without the rework. Assert instead that the `whse_basemapping` function definitions change inside the trial and are identical after it. Skip only when the database already has both behaviours; otherwise a trial that changes nothing fails
- [x] `CLAUDE.md`, the pending-migration section: which migration gives which behaviour; an example that writes the rework's file out of fwapg's `indexpoint-tiebreak` branch with `git show` (it has the same filename as newgraph's, so a path into a checkout names the wrong one); and what `FRESH_FWAPG_CURRENT=true` reports on a newgraph build
- [x] `research/fwa_point_snap.md`: it says every change belongs to the tie-break migration and that `drop_exbc` moves nothing on fresh's paths. The sweep never ran `drop_exbc` alone; correct it from Phase 4's result, with its date

## Phase 4: Prove the gate on both databases (#336)

- [x] Before building: bash "$T/skills/_shared/members_check.sh" origin 357 357-backlog-move-12-local-database-build-che --batch 13
- [x] Run the gate and trial test files in each state below, count skips apart from passes, and commit the result table to `data-raw/logs/bcfishobs_load_334/`. A trial on the live database locks the functions it replaces for its length, so read `pg_stat_activity` first and run it only when nothing else is connected

  Live database (neither fix):
  - plain: head skips, watershed skips, each naming what is missing
  - `FRESH_FWAPG_CURRENT=true`: both behaviour tests and both gate tests fail
  - trial of `drop_exbc` alone: watershed passes with its red side, head skips
  - trial of the rework alone: both pass
  - trial of `drop_exbc` and the rework: both pass

  Scratch build (watershed fix only):
  - plain: watershed passes, head skips
  - `FRESH_FWAPG_CURRENT=true`: watershed and its gate test pass, head and its gate test **fail**
  - trial of the rework: both pass

  "The real fwapg migrations" test skips in the four states with no trial files and passes in the four trials.
- [x] Full suite against the live database and the scratch build, compared test by test with `origin/main`; `lintr` on the changed files

## Phase 5: Record and hand over

- [x] `NEWS.md` bullet under the development heading; no version change; `Bump: patch` in the PR body
- [x] `CLAUDE.md`, vignette section: it says a `docker/` database holds the fish observations the subbasin script reads when loaded with `--bcfishobs`; the view that script reads stays empty there
- [x] File the split issue, naming move 12 and placed nowhere in `planning/backlog.md`: `data-raw/vignette_subbasin_query.R` (and its header, which says the loader adds them), `vignettes/subbasin-query.Rmd`, `frs_default_cols()` and the examples of `frs_feature_find()` and `frs_break_validate()` name the unfilled view; `bcfishobs.observations` holds the data under other column names
- [x] Correct #336's body (the branch, and which migration ended the watershed error) and tick what landed in #334 and #336
- [x] `instance.sh down`, then remove its data directory and the fwapg worktree, all made by this move. Leave the stopped `fresh-db-rebuild` container, which an earlier move made: report it to the owner
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push`

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

**#334** is proved by one `--bcfishobs` run on an empty data directory ending in non-zero counts, and by the comparison with the live database. **#336** is proved by the eight runs in Phase 4, whose expected failures are part of the result. **link:** no file under `R/` changes, so nothing link calls does; `git diff --stat origin/main...HEAD -- R/ inst/` must be empty, and the `link-tests` workflow runs on the pull request.
