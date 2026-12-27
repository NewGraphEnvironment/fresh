# Task: docker README example calls frs_habitat() with a falls argument it does not have (#415)

`docker/README.md`, "Connect from R", ends with `frs_habitat(conn, "ADMS", falls = "working.falls")`. `frs_habitat()` has no `falls` argument, so the call stops with an unused-argument error; `break_sources` replaced it (#70). The same file lists schemas that a loaded database should show, and three of them are created by nothing the loader runs, so a correct build looks incomplete.

Move 20 of `planning/backlog.md`, batch 26. A one-issue move. One file changes: `docker/README.md`.

## Decided at the gate

No plan gate ran in this pane, so these were decided while the plan was drafted (2026-12-27), from the issue body and batch 26.

- The example passes the falls as `break_sources = list(list(table = "working.falls", label = "blocked"))`. No `where`: every bundled fall has `barrier_ind` true.
- The example gains `library(fresh)` and a `DBI::dbDisconnect()`. Without the first, a pasted block stops at `frs_habitat()`.
- The README says where the results land when no output table is named (`working.streams_adms` and `working.streams_adms_habitat`) and that a second run for the same group replaces them.
- Schema lists name only what the loader's sources create. From fwapg, only those both `smnorris/fwapg` and the fork we build from create (so `pcic` is left out). `bcfishobs` and `whse_fish` are marked as there only once fish observations are loaded.
- `docker/load.sh` is not changed: its closing message prints a connection and no `frs_habitat()` call.
- The check run installs the branch into a scratch library, put first on `.libPaths()`, so `library(fresh)` is tested and the user library is not touched (changed by the Plan review). The installed `fresh` is older (0.61.2), and upgrading it by itself would stop the installed `link` 0.78.1, which takes a `fresh` internal that 0.67.0 removed. The scratch library is removed afterwards.
- `working.crossings`, which the loader also fills and the README does not mention, is left out: it is not in the issue. The PR body names it (Plan review).
- The NEWS line and the version are left to the merge. The PR body says `Bump: patch`.

## Phase 1: the "Connect from R" example

- [ ] Reproduce the failure: the block as it stands, on the local database, stops with `unused argument (falls = "working.falls")`
- [ ] Rewrite the block and add the sentence on where the results land
- [ ] Set up on the local database: note the table names in `working`; `CREATE SCHEMA` a distinctively named scratch schema without `IF NOT EXISTS`, and drop it later only if that succeeded; fill a `falls` table in it from `inst/extdata/falls.csv` with the loader's `CREATE TABLE`
- [ ] Run the block extracted from the README file, under `Rscript --no-environ` with `PGHOSTADDR` and `PGSERVICE` unset, and `options(fresh.schema_working = )` naming the scratch schema. The one change is the falls table's schema, and the substitution must match exactly once. Evaluate it one expression at a time and assert the `frs_habitat()` value: 1 row, `label` `adms`, `n_segments` above 0 (Plan review)
- [ ] Run it a second time: the same streams and habitat row counts, and no duplicate `(id_segment, species_code)`
- [ ] Falls block access, for `BT` on the first segment with `downstream_route_measure` at or above the fall (blue line 356242028 at 1707 m, or 356333292 at 2115 m): not accessible, and the segment just below the fall accessible. Then run with the label left out: that segment reads accessible. A missing row fails the check (Plan review)
- [ ] List the tables left in the scratch schema and name in the README any a reader would meet
- [ ] Drop the scratch schema and the scratch library, and confirm that `working` holds the tables it held before

## Phase 2: the schema lists

- [ ] "Restart after stop": name only schemas the loader's sources create, with `bcfishobs` and `whse_fish` marked as needing the fish observations. Say that `working` is made after the data load, so a list without it means the loader did not get that far (Plan review)
- [ ] "Connect from QGIS": not the same list, since QGIS shows spatial tables (Plan review). Name `whse_basemapping.fwa_*`; `bcfishobs.observations` and `whse_fish` once fish observations are loaded; and `working.streams_adms` after the example. No `bcfishpass_ref`
- [ ] Check by a set difference, schema names in the two sections less schemas the sources create, which must be empty; run it first on the README as it stands, where it must report `bcfishpass_ref`, `cabd` and `fresh`. Sources at their current refs: fwapg's `db/schema.sql`, migrations and load scripts on both upstream and the fork; `docker/load.sh`; bcfishobs's `db/`. Its output goes in `progress.md`
- [ ] Re-read the whole README for another statement that names a removed schema or argument
- [ ] If the "Connect from R" block changed after Phase 1's run, run it again

## For the PR body

- The example was run on a local database built by an older loader, and the schema names were checked from the sources, not on a fresh load.
- `working.crossings` is loaded and not mentioned in the README; left as it is.

## Validation

- [ ] No `docker compose` command run against any database
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The package's tests are not rerun for this: `docker/` is in `.Rbuildignore` and no test reads the README. The proof is the run of the committed block (Phase 1) and the source read of the schema names (Phase 2).
