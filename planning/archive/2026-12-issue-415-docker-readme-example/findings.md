# Findings — docker README example calls frs_habitat() with a falls argument it does not have (#415)

## Issue context

`docker/README.md`, "Connect from R", ends with

```r
frs_habitat(conn, "ADMS", falls = "working.falls")
```

`frs_habitat()` has no `falls` argument, so the call stops with an unused-argument error. `break_sources` replaced it (#70).

What to change: pass the loaded falls as a break source, for example `break_sources = list(list(table = "working.falls", label = "blocked"))`, and run the example against a database the loader filled before committing it. Check the closing message of `docker/load.sh`, which prints a connect example too.

Found while working on #412, not changed there.

### Added by the backlog sweep of 2026-12-27

This is move 20 of `planning/backlog.md`; batch 26 there is the plan's source.

- The same file lists the schemas a loaded database should show. `bcfishpass_ref`, `cabd` and `fresh` are created by nothing the loader runs, so a correct build looks incomplete. Name only schemas the loader's sources create, in "Restart after stop" and in "Connect from QGIS".
- `docker/load.sh`'s closing message was read: it prints a connection and no `frs_habitat()` call, so it needs no change.
- `bcfishobs` and `whse_fish` are there only once the fish observations are loaded, so mark them so.
- Run the example in a scratch schema, always, on a local database: create the schema, fill a `falls` table in it from `inst/extdata/falls.csv`, name it in `options(fresh.schema_working = )`, and drop it at the end. A run in `working` replaces any `working.streams_adms` already there, and a database can lack `working.falls`.

## Exploration (2026-12-27)

- `frs_habitat()` (`R/frs_habitat.R`) has `break_sources` and no `falls`. The only `falls =` call on it in tracked files is the README's.
- With `to_streams = NULL`, cleanup does not drop `<schema>.streams_<label>`: the drop is inside `if (!is.null(to_streams))`. The habitat table is `<streams>_habitat`. `label` in WSG mode is the lower-case group.
- The working schema is `getOption("fresh.schema_working", "working")`, resolved by `.frs_working()` and carried in each job spec.
- Schemas created by fwapg's `db/schema.sql`, read with `git grep` on upstream `main`: `fwapg`, `hydrosheds`, `postgisftw`, `psf`, `usgs`, `whse_basemapping`. The fork's `newgraph` branch adds `pcic` (`load/pcic_schema.sql`). No migration creates a schema.
- `docker/load.sh` creates `working` (stage 3) and `whse_fish` (stage 4); bcfishobs's `db/` creates `bcfishobs`.
- The local database has no `working.falls`, so the README's call cannot run there as written even with the argument fixed. `bcfishpass.parameters_habitat_thresholds` is not needed: `frs_habitat()` loads the bundled CSVs when `params = NULL`.
- ADMS has 7 bundled falls, all `barrier_ind` true. `BT` blocks at 25 % gradient, `CH`, `CO` and `SK` at 15 %.
