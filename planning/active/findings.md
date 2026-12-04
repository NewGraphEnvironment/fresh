# Findings — Backlog sweep 2026-11-28 (#338)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#41
#44
#65
#85
#105
#167
#199
#218
#246
#257
#265
#275
#288
#300
#304
#322
#325
#328
#329
#330
#334
#335
#336
#338
#340
#341
#342
#345
#346
#349
#351
#352

## How the pass was read (2026-12-03)

- `origin/main` at 70ac023 (v0.59.0). `planning/backlog.md` as #315's pass and moves 1-7 left it.
- `research_check.sh`: no file flagged. Open issues at the first listing: 33. At the frozen re-list: 32, because #258 closed at 21:37Z.
- Unplaced at the start (`backlog_moves.sh unplaced`): #352, #351, #349, #346, #345, #342, #341, #340, #338 (this sweep), #336, #335, #334, #330, #329, #328, #304, #258. #304 and #258 were named only in ticked batches 7 and 6.
- Each unplaced body and its comments were read in full. #304's one comment says it was reopened after PR #337 closed it by accident: that commit's body says the image "does not fix" it.
- Move 6's archive (`planning/archive/2026-12-issue-323-bcfishpass-parity/`) records the owner's decision 1: close #258, build nothing. The issue's closing comment says the same.

## Premises checked against `origin/main`

| issue | claim | verdict |
|---|---|---|
| #352 | the connectivity step takes the first `requires_connected` spawn rule and breaks | holds: `R/frs_habitat.R:1439-1452` |
| #351 | docs say "whitespace insensitive"; the test trims spaces only | holds: `R/frs_habitat_overlay.R:24`, `man/frs_habitat_overlay.Rd:99`, `NEWS.md:624`; `R/utils.R:1728` is `lower(trim(%s::text))` |
| #349 | the direction fallbacks test `is.na()` only | holds: `R/frs_habitat.R:1424`, `:1496` |
| #346 | the bib cites the stream network, lakes and wetlands only | holds: three Freshwater Atlas `@Misc` entries; `subbasin-query` reads `fwa_watershed_groups_poly`; `fwa-network-query` calls `frs_watershed_at_measure()` |
| #345 | vignettes read habitat, crossings and falls from `bcfishpass` | holds: both `.Rmd.orig` files, `habitat-pipeline.Rmd:148`, `data-raw/vignette_habitat_pipeline.R:123,230,240,286`, `data-raw/example_byman_ailport.R:41` |
| #342 | `.Rbuildignore` keeps the `.Rmd.orig` files | holds: no pattern for them; two tracked |
| #341 | the vignette sentence and the roxygen paragraph | holds: `vignettes/habitat-pipeline.Rmd:180`; `R/frs_channel_width.R:75-80` |
| #340 | tunnel and port in script headers | holds in the four scripts, both `.Rmd.orig` files, and also the knitted `vignettes/subbasin-query.Rmd:49`; `R/frs_db_conn.R:89`'s example passes the same port |
| #336 | one key, `include_disconnected`; `CLAUDE.md`'s trial example | holds: `tests/testthat/helper-db.R:76`, `test-frs_fwapg_gate.R:135`, `CLAUDE.md:251` |
| #334 | stage 4 runs `make all` | holds: stage 4 is `docker/load.sh:135-152`, `make all` at 150. The bcfishobs top level today has no Makefile |
| #330 | `frs_habitat_species()` reads lakes only | holds: `R/frs_habitat.R:1232` |
| #329 | no contract test | holds: no `test-link_contract.R`. link's four `getFromNamespace()` calls are unchanged, and its side of the pin has shipped |
| #328 | no link workflow | holds: `.github/workflows/` has R-CMD-check, pkgdown, sync-link-rules and update-citation-cff |
| #304 | the lut fix is fwapg's | holds: fwapg's issue for the fallback predicate is open |

## Other repos' open work on each batch's subject

- **Link guard:** link has no open issue or PR on `getFromNamespace`, and the shared workflows repo has none on running a downstream package's tests.
- **Connectivity and parameter reads:** link has an open issue opting its overlay call into fresh's `range_mode` (search `repo:NewGraphEnvironment/link is:open range_mode`). Nothing open on `requires_connected` or `cluster_direction`.
- **Local database build checks:** fwapg's follow-up issue for the `fwa_indexpoint()` rework is open (search `repo:NewGraphEnvironment/fwapg is:open indexpoint`).
- **Existing local fwapg move:** fwapg's lut fallback fix is open. A second, larger lut gap is open too, for segments with no lookup row (search `repo:NewGraphEnvironment/fwapg is:open fwa_streams_watersheds_lut`).

## Lanes on the draft

After the Plan review's corrections:

```
CLASH 5 8: R/frs_break.R, CLAUDE.md                                (existing)
CLASH 5 10: R/utils.R, R/frs_habitat_classify.R, R/frs_habitat_overlay.R, CLAUDE.md   new: 10 waits on 5
CLASH 5 12: CLAUDE.md                                               new: 12 waits on 5
CLASH 8 10: CLAUDE.md                                               new: 8 waits on 10
CLASH 8 12: CLAUDE.md                                               new: 12 waits on 8
CLASH 10 12: CLAUDE.md                                              new: 12 waits on 10
```

The 8/10 and 10/12 pairs came from code-check round 1 (2026-12-04): #330's reservoirs option makes `CLAUDE.md`'s sentence on #330 false, so move 10 edits `CLAUDE.md` too. Move 10 ranks above moves 8 and 12, so by the sweep's rule both wait on it; move 8's row gains `10`.

Every other pair is `FREE`. The first draft had six new pairs, while move 9 listed `CLAUDE.md` and move 5's Touches held all of `data-raw/`. `free` on the draft names move 5 (`/planning-init #322`, lane A), move 9 (stand-in #9001, lane C) and move 11 (stand-in #9003, lane B).

## Umbrella drafts

Five bodies, filed at step 7 through `--body-file`. Stand-in numbers in `planning/backlog.md` map: #9001 is move 9, #9002 move 10, #9003 move 11, #9004 move 12, #9005 move 13.

### Move 9

Title: `Backlog move 9: link guard`

```markdown
**If we do it:** a fresh pull request that would break link fails its own checks, and a change to an internal link calls fails a fresh test. **If we never do:** every merge needs link's suite run by hand, and a change link cannot survive is found at link's next pin bump.

This is move 9 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 9, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 10: Link guard

**Why here:** One oracle, link's own suite and its list of fresh internals. Together they automate the link check this repo's `CLAUDE.md` asks of every merge, which every later move would otherwise do by hand.

**Touches:** a new `tests/testthat/test-link_contract.R`, a new `.github/workflows/link-tests.yaml`

**To decide at the gate:**

- #328: the workflow lives in this repo, or in the shared workflows repo for other package pairs.
- #329: file its second part (export the four internals) as its own issue, or not. Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which this move does not touch.

link's list of internals, read 2026-12-03, names the same four as #329: `.frs_run_connectivity()`, `.frs_habitat_models()`, `.frs_near_river_specs()`, `.frs_sql_num()`. link's side of the pin has shipped. `CLAUDE.md` already names #328 and #329 as the automation, so it needs no edit here. Waits on nothing.

| issue | title |
|---|---|
| #329 | Pin the fresh internals link calls through getFromNamespace() in a contract test |
| #328 | Run link's tests against every fresh pull request |
```

### Move 10

Title: `Backlog move 10: connectivity step and parameter reads`

```markdown
**If we do it:** the connectivity step and the habitat readers take from their inputs what the docs say they take. **If we never do:** a blank cluster direction stops a run, a second connectivity rule is silently ignored, the wide and long outputs disagree on reservoirs, and the overlay's docs promise rows that do not count.

This is move 10 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 10, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 11: Connectivity step and parameter reads

**Why here:** #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline (`tests/testthat/fixtures/sql_baseline_323.rds`) cover #349 and #351 together. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`.

**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`

**To decide at the gate:**

- #352: one `requires_connected` target per species, with the loader refusing a second target or distance (SK and KO each carry two connected spawn rules with the same target and distance in the bundled `inst/extdata/parameters_habitat_rules.yaml`, which link also ships, so refusing a second rule outright would stop link runs); or a check per rule over the segments that rule classified.
- #351: correct the two sentences; or widen the test, which changes which rows count.
- #330: read reservoirs too, which also makes `CLAUDE.md`'s sentence on #330 false; or say the wide path is frozen.
- #349: treat `""` as missing at the two direction reads; or read the CSV with `na.strings` at every read site in `R/`, roxygen examples included (`R/frs_cluster.R` and `R/frs_habitat.R` read it in examples). The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing.

In flight elsewhere: link is opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`), and a wider #351 test would change rows under it. Waits on move 5 (`R/utils.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`) and on move 9, whose workflow is the link check. Moves 8 (#325) and 12 (#357) wait on this one, since all three edit `CLAUDE.md`.

| issue | title |
|---|---|
| #352 | Connectivity step: the first requires_connected spawn rule governs all of a species' spawning |
| #349 | A blank cluster_direction in parameters_fresh.csv reads as "", so the connectivity step's default never applies |
| #330 | frs_habitat_species() lake_rearing reads lakes only, while the long-format bucket reads reservoirs too |
| #351 | frs_habitat_overlay(): docs say indicators are whitespace insensitive; the test trims spaces only |
```

### Move 11

Title: `Backlog move 11: vignettes on fresh's own outputs`

```markdown
**If we do it:** the vignettes show the habitat, crossings and falls fresh produces, cite every layer they read, and can be rebuilt from the database the chosen option names, with scripts that say what they need in general terms. **If we never do:** two vignettes keep showing habitat fresh reads rather than produces, and the scripts and sources keep describing one machine's connection.

This is move 11 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 11, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 12: Vignettes on fresh's own outputs

**Why here:** One regeneration of the vignette data and one re-knit of every vignette verify all five, and #345's choice decides what #340's headers say. A re-knit that runs fresh's classification shows output from before moves 5, 8 and 10, which is accepted.

**Touches:** `vignettes/`, `data-raw/example_byman_ailport.R`, `data-raw/vignette_habitat_pipeline.R`, `data-raw/bcfishpass_crossings.R`, `data-raw/bcfishpass_falls.R`, `inst/extdata/byman_ailport.rds`, `inst/extdata/byman_ailport_aoi.gpkg`, `inst/extdata/byman_ailport_subbasins.rds`, `inst/extdata/byman_ailport_subbasins_no_aoi.rds`, `inst/extdata/byman_ailport_habitat.rds`, `inst/extdata/subbasin_data.rds`, `R/frs_channel_width.R`, `man/frs_channel_width.Rd`, `R/frs_db_conn.R`, `man/frs_db_conn.Rd`, `.Rbuildignore`

**To decide at the gate:**

- #345: read fresh's persisted outputs; or run fresh's classification on each vignette's area with the bundled `falls.csv` and `crossings.csv`, which rebuilds from `docker/` alone.
- #342: ship the `.Rmd.orig` sources, or exclude them.

#340's done-when grep covers the knitted `vignettes/subbasin-query.Rmd` too, which carries the same note (line 49). `frs_db_conn()`'s published example (`R/frs_db_conn.R:89`) passes the same port, outside that grep, and is folded in here. Waits on nothing.

| issue | title |
|---|---|
| #345 | Vignettes: show fresh's own habitat, crossings and falls |
| #340 | data-raw: four script headers describe one machine's database connection |
| #346 | Vignettes: cite the Freshwater Atlas watershed layers |
| #341 | Docs: lake-rearing vignette sentence and frs_channel_width() parity paragraph outrun the code |
| #342 | Pre-knit vignette sources (.Rmd.orig) ship in the package tarball |
```

### Move 12

Title: `Backlog move 12: local database build checks`

```markdown
**If we do it:** `docker compose run --rm loader --bcfishobs` loads fish observations again, and the fwapg gate tests each behaviour on its own, so a database is reported current for exactly what it has. **If we never do:** stage 4 fails after stages 1-3, and the gated tests keep reading a half-current database as wholly stale.

This is move 12 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 12, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 13: Local database build checks

**Why here:** One scratch fwapg built from `docker/` with `--bcfishobs` verifies the loader and runs the gate under `FRESH_FWAPG_CURRENT=true`. The scratch build is a second instance set up exactly as `docker/README.md`'s "A second instance" does, with every variable that section exports (its own compose project and image among them). Without its own project, compose would recreate the existing database's container from the changed values, and without the image an older pin in `docker/.env` would build it on the old image.

**Touches:** `docker/load.sh`, `docker/README.md`, `tests/testthat/test-frs_fwapg_gate.R`, `tests/testthat/helper-db.R`, `tests/testthat/test-frs_migration_trial.R`, a new `data-raw/logs/bcfishobs_load_334/`, `CLAUDE.md`

**To decide at the gate:**

- #336: key each gated test on its own behaviour; point `CLAUDE.md`'s trial example at the rework's branch; or carry the rework onto the fwapg branch the loader builds (work in the fwapg fork).
- #334: call `process.sh` and stop it before the parquet dump and the S3 ACL call; or repeat its two load steps in fresh's loader, which cannot publish by accident.

In flight elsewhere: fwapg's follow-up for the `fwa_indexpoint()` rework is open (search `repo:NewGraphEnvironment/fwapg is:open indexpoint`). Waits on moves 5, 8 and 10, which edit `CLAUDE.md`.

| issue | title |
|---|---|
| #334 | docker/load.sh --bcfishobs runs make all, and bcfishobs has no Makefile |
| #336 | fwapg gate: a newgraph-built fwapg has the watershed fix but not the head-case measure, and the gate treats them as one |
```

### Move 13

Title: `Backlog move 13: move an existing local fwapg, and rebuild the lut`

```markdown
**If we do it:** an existing local fwapg answers on the current image, with a lut that has the rows an arm64 build misses, and link's outputs are compared before and after over one window. **If we never do:** a database built before the image move stays on GEOS 3.9.0, and every arm64 build misses lut rows whose stream midpoint lies on a watershed edge.

This is move 13 of `planning/backlog.md` (#338). It is **waiting** on fwapg's fix to the lut's fallback predicate, the one #304 names, merged to fwapg's `newgraph` branch. Once it has, run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 13, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 14: Move an existing local fwapg, and rebuild the lut

**Why here:** #335's last step is #304's lut rebuild, so one before/after of link's outputs, over one window with link runs stopped, covers both.

**Touches:** a new `data-raw/fwapg_move_335.R`, a new `data-raw/logs/fwapg_move_335/`, `research/fwapg_channel_width.md` (its count of Bulkley segments with no lut input changes once the lut is rebuilt)

**To decide at the gate:**

- A change to the owner's machine and its database: the window, and stopping link runs for it.
- Whether to bring the database's fwapg functions current in the same window (its own before/after).
- Re-publishing the lut's per-group Parquet copy.

#304's third ask, listing the other derived tables built under GEOS 3.9.0, is read against its later measurement: the miss is the architecture, not the GEOS version, and only the lut uses a spatial predicate in fwapg's load.

In flight elsewhere: fwapg also has a larger lut gap open, for segments with no lookup row (search `repo:NewGraphEnvironment/fwapg is:open fwa_streams_watersheds_lut`), which the same rebuild would pick up if it lands first.

| issue | title |
|---|---|
| #335 | Move an existing local fwapg onto the trixie image (collation, extension, before/after) |
| #304 | fwa_streams_watersheds_lut misses streams whose midpoint is on a watershed edge, on arm64 builds |
```

## At the go (2026-12-04 UTC)

- `GO-NEW`: #353, filed after the report. Left for the next pass, unplaced.
- `GO-CLOSED`: none. `GO-MERGED`: none.
- Umbrellas filed: move 9 #354, move 10 #355, move 11 #356, move 12 #357, move 13 #358.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `diff -U1 --label` failed: the shell's `diff` is a wrapper over `git diff` | `/usr/bin/diff` |
| BSD `sed` has no `\b`, so replacing the stand-ins changed nothing and the checks ran on stand-ins | `perl -pi` with `(?!\d)` |
| The Plan review was asked to run synchronously and the harness backgrounded it | waited for its completion notification before committing |
