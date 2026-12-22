# Findings — Backlog move 12: local database build checks (#357)

## Issue context

**If we do it:** `docker compose run --rm loader --bcfishobs` loads fish observations again, and the fwapg gate tests each behaviour on its own, so a database is reported current for exactly what it has. **If we never do:** stage 4 fails after stages 1-3, and the gated tests keep reading a half-current database as wholly stale.

This is move 12 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 12, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 13: Local database build checks

**Why here:** One scratch fwapg built from `docker/` with `--bcfishobs` verifies the loader and runs the gate under `FRESH_FWAPG_CURRENT=true`. The scratch build is a second instance set up exactly as `docker/README.md`'s "A second instance" does, with every variable that section exports (its own compose project and image among them). Without its own project, compose would recreate the existing database's container from the changed values, and without the image an older pin in `docker/.env` would build it on the old image.

**Touches:** `docker/load.sh`, `docker/README.md`, `tests/testthat/test-frs_fwapg_gate.R`, `tests/testthat/helper-db.R`, `tests/testthat/test-frs_migration_trial.R`, a new `data-raw/logs/bcfishobs_load_334/`, `CLAUDE.md`

**To decide at the gate:**

- #336: key each gated test on its own behaviour; point `CLAUDE.md`'s trial example at the rework's branch; or carry the rework onto the fwapg branch the loader builds (work in the fwapg fork).
- #334: call `process.sh` and stop it before the parquet dump and the S3 ACL call; or repeat its two load steps in fresh's loader, which cannot publish by accident.

In flight elsewhere: fwapg's follow-up for the `fwa_indexpoint()` rework is open (search `repo:NewGraphEnvironment/fwapg is:open indexpoint`). Waits on no move: it shares only `CLAUDE.md` with moves 5, 8, 10 and 14, and whichever merges second brings `main` in.

| issue | title |
|---|---|
| #334 | docker/load.sh --bcfishobs runs make all, and bcfishobs has no Makefile |
| #336 | fwapg gate: a newgraph-built fwapg has the watershed fix but not the head-case measure, and the gate treats them as one |

## What stage 4 has to do (read 2026-12-21, bcfishobs `main` at 217b650)

- `process.sh` runs, in order: `ogr2ogr` of the source parquet into `whse_fish.fiss_fish_obsrvtn_pnt_sp`; a duplicates report to a local CSV; `sql/process.sql`; the parquet dump to upstream's bucket; the ACL call. The first and third are the load.
- The source table must exist before `db/v0.2.0.sql`, whose view joins it. Upstream's README creates it with `bcdata bc2pg -e -c 1 whse_fish.fiss_fish_obsrvtn_pnt_sp`. The loader image has bcdata 0.16.0post1, which takes both options, and GDAL 3.12.1 with the Parquet driver, which opened the source file.
- Types matter: `observation_key` is a hash over the source columns as text, so a table whose types `ogr2ogr` inferred could give other keys.
- Sources answer: the parquet (13.5 MB, last modified 2026-12-15, 382,527 features), the waterbodies CSV (7 MB), the species CSV (192 rows, no repeated code, so v0.3.2's unique constraint holds).
- fwapg's `schema.sql` has `CREATE SCHEMA fwapg;` and five more without `IF NOT EXISTS`, so the loader cannot run stage 1 twice on one database.
- The live local database: `observations` 375,962 rows (A 181,420, B 21,890, C 31,726, D 122,440, E 18,486), source 378,971.

## The older bcfishobs relations are empty

`sql/process.sql` fills `bcfishobs.observations` only. On the live local database `fiss_fish_obsrvtn_events` and `fiss_fish_obsrvtn_events_vw` both hold 0 rows. `data-raw/vignette_subbasin_query.R` reads the view, and the examples of `frs_feature_find()` and `frs_break_validate()` name it.

## The fwapg gate: what is where (read 2026-12-21)

| | live local database | newgraph build | rework |
|---|---|---|---|
| `fwa_locatealong()` upper bound | open (`>`) | open (`>`) | closed (`>=`) |
| `fwa_watershedatmeasure()` mentions `exbc` | yes | no | not touched |
| `fwa_upstreambordercrossings()` clamps its fraction | no | no | yes |
| `fwa_indexpoint()` has `include_disconnected` | no | no | yes |

- **The rework is on fwapg branch `indexpoint-tiebreak` (a8d00b9).** The branch #336 names carries the same tie-break file as `newgraph` (equal md5). Both files are called `202610240132__indexpoint_tiebreak.sql`; only the rework's replaces `fwa_locatealong()`.
- **Either migration ends the watershed error, each its own way.** On the live database `fwa_upstreambordercrossings(359434058, 159)` raises `line_interpolate_point: 2nd arg isn't within [0,1]` when called directly, and `fwa_watershedatmeasure()` raises it through that call. `202610131654` removes the call. The rework keeps the call and clamps the slice fraction in `fwa_upstreambordercrossings()` to [0, 1]; the 2026-10 sweep ran the rework alone and the error was gone (`data-raw/logs/indexpoint_266/sweep.txt`, `sweep_changed.csv`). `newgraph`'s tie-break migration replaces `fwa_indexpoint()` alone, so #336 is wrong to credit it.
- `fwa_upstreambordercrossings()` itself is unchanged on `newgraph`, so the live error should still show there when it is called directly. fresh does not call it.

## A bare compose command here reaches the live database

`docker compose config` in this worktree's `docker/`, with nothing exported, gives project `docker`, container `fresh-db`, port 5432, the trixie image and this worktree's own empty data directory, and `docker compose ps` lists the live container. The `docker/.env` that pins the live database's image is gitignored, so a worktree has none.

## The earlier scratch build is gone

The #324 build's data directory was inside a worktree that has since been removed. The stopped `fresh-db-rebuild` container still points at it, so this move needs a full load.

## The source table bc2pg makes, against the live one (measured 2026-12-22)

`bcdata` 0.16.0.post1 makes `utm_zone`, `utm_easting` and `utm_northing` `numeric` (live: `integer`), adds `objectid`, and sets no primary key. `observation_key` hashes the three as text: computed both ways on the loaded source it is equal on all 382,527 rows, so the types change no key.

**The live keys and the new ones still differ, because the source's own text changed.** 306,027 of the live source's 378,947 distinct keys are in the new source. Of the 72,920 that are not, 71,302 are `Releases Database: release_id N` rows and 1,609 are `FDIS Database` rows: `source` carries the province's record numbers, and leaving `source` out of the key matches 343,601 of 345,211. So an `observation_key` is not stable across source refreshes, which bcfishobs's README calls persistent. Phase 2's comparison is on shared keys, with the rest accounted for by `source`. Logs: `data-raw/logs/bcfishobs_load_334/source_table.txt`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
