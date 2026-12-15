# Task: Backlog move 16: the subbasin-query bundle on the synced habitat rules (#379)

**If we do it:** the `subbasin-query` vignette shows the coho habitat `frs_habitat()` gives on the rules fresh bundles now. **If we never do:** it keeps showing what the rules fresh bundled up to 0.60.1 gave, and says so.

This is move 16 of `planning/backlog.md` (#378), one batch (batch 18, members #376 and #372).

## Batch 18: the subbasin-query bundle on the synced habitat rules

**Why here:** the `subbasin-query` half of batch 17, split from move 15 because no database reachable when that build ran held the road, forest service road and railway layers `data-raw/vignette_subbasin_query.R` reads from its `LAYERS_PG*` database. A lookup on 2026-12-14 found a reachable database holding all three, with rows and every column the script reads, and the FWA stream network. One rerun of the script, checked by one re-knit.

**Touches:** `inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd`.

**Done when:** the bundle is rebuilt on the bundled rules, a second run of the script leaves git clean, the vignette knits, says its bundle is classified on the rules fresh bundles with no version qualifier, and its prose reads true against the bundle.

Members: #376 (the plan, below) and #372 (PR #377 rebuilt its `fwa-network-query` half and left it open for this piece, so this move's pull request closes it).

## Decided at the gate

- **The layers database** (the owner, at #378's plan gate, 2026-12-15): the database the 2026-12-14 lookup found supplies the three layers, as `LAYERS_PG*`. Its connection details are in the maintainer's local machine notes, not in this public repo; the build reads them there. Read again on 2026-12-15 while planning: it still holds the three layers, the fish observation view and the FWA stream network, each with rows, and its Bulkley group has the same 32,472 stream segments as the local fwapg built from `docker/`.
- **No script edit** (#376, measured by move 15): 10 segments in this area were lake-only when move 15 measured, so the "Lake rearing" class stays. Plan-time reading of the old bundle: 74 lake-only, 193 rearing, 270 spawning; the rebuild re-measures.
- **The first database is the local fwapg built from `docker/`** (`PG*`): it holds the Bulkley group and a working schema, and `frs_habitat()` writes there; it is also where the FWA tables, fwapg's functions, the channel width and discharge tables, the bc outline and the watershed groups are read. Read on 2026-12-15 (the Plan review's check): its bcfishobs view exists and holds **0 rows**, so the script's own rule (`layers_for()` takes the first database only when every table of a group exists and holds a row) sends the fish observations to `LAYERS_PG*` too, along with the three road and railway tables. The script prints nothing about which database a group came from, so Phase 1 repeats the check as a scratch probe and records it. A mechanism choice, decided here; it changes no stored data.
- **Output from before moves 5, 8 and 10 is accepted** (as batches 12 and 17 accepted it).
- **The NEWS line is left to `/gh-pr-merge`**, which also replaces the two NEWS sentences that say the `subbasin-query` vignette shows the rules up to 0.60.1 until its data are rebuilt.
- **The pull request closes #379, #376 and #372**, each as `Closes #N` outside any code span.

## Phase 1: Preconditions and the old bundle as a baseline

- [ ] Confirm `devtools::load_all()` works on this branch and the local fwapg built from `docker/` holds the Bulkley group and a working schema the user can create tables in; set `PG*` to it inside R (`Sys.setenv()`): a user `.Renviron` that sets `PG*` overrides the shell. With `Rscript --no-environ` instead, `LAYERS_PG*` must be exported in the shell, since `--no-environ` also drops the `.Renviron` copy of it
- [ ] Set `LAYERS_PG*` to the owner's chosen database from the local machine notes, and check it again just before the rerun: `whse_basemapping.transport_line`, `whse_forest_tenure.ften_road_section_lines_svw`, `whse_basemapping.gba_railway_tracks_sp` and the bcfishobs view each exist and hold a row, and the FWA stream network is there (the script's `has_layers()` refuses otherwise)
- [ ] A scratch probe (not in `data-raw/`) repeats `has_layers()` on the first database for the two groups (the three road and railway tables; the bcfishobs view) and records, in `findings.md`, which group each came from, by the words "first database" and "layers database" only; expected, from the plan-time read: both from the layers database
- [ ] Record `git log -1 origin/main -- inst/extdata/parameters_habitat_rules.yaml` in `findings.md` (b221f9d4 at plan time); Phase 4 reads it again, since the weekly rules-sync run (Thursdays, 12:00 UTC) can change what `main` carries before the merge
- [ ] Take the baseline from git, `git show HEAD:inst/extdata/subbasin_data.rds`, into the scratchpad; do not edit `data-raw/vignette_subbasin_query.R`

## Phase 2: Rebuild the bundle

Units: the bundle's `result$habitat` is one row per `id_segment`, so a stream (`linear_feature_id`) can carry more than one row (the baseline has 3,262 rows over 2,167 `linear_feature_id`s). Every count in `findings.md` and the vignette says which it counts.

- [ ] Run `Rscript data-raw/vignette_subbasin_query.R` with both sets of variables as above
- [ ] Compare the new bundle with the baseline element by element: stream, lake, wetland, crossing and fall counts and the `linear_feature_id` sets (an FWA release difference would show here); roads, forest service roads and railway counts; fish observations by `fish_observation_point_id` (the key), rows and species, since the source database may differ from the one the baseline came from; habitat classes (Spawning, Rearing, Lake rearing) in rows and in km; lake-only rows (`lake_rearing` and not `rearing`) and rows both rearing and lake rearing, against the baseline's 74 and 0
- [ ] Re-measure the 10 km spawning check on this area, as a scratch script that cleans up after itself: load the falls with `vignette_points_load(conn, "BULK")` and drop what it created afterwards; classify the whole Bulkley group with `frs_habitat(conn, aoi = "BULK", species = "CO", label = <a label other than vignette_subbasin_query, so the two runs share no table>, break_sources = vignette_falls_source())` (a four-letter `aoi` runs the group; `wsg =` would ignore `label` and write `working.streams_bulk`); cut its rows to the area's `linear_feature_id`s and compare with the new bundle's rows, in metres per flag, on `accessible`, `spawning`, `rearing` and `lake_rearing`; both sides must classify the same rows; drop the group run's working tables afterwards (`data-raw/bucket_connected_check.R` is the precedent for the cleanup). Expect 0 of 2,167 `linear_feature_id`s differ. A non-zero count is a measurement: the vignette says it instead of the sentence in Phase 3, and nothing is asked
- [ ] Commit `inst/extdata/subbasin_data.rds` with the checkbox flips, then run the script a second time: it prints `unchanged` (the script compares with the file on disk, so the commit comes first) and `git status` shows the bundle untouched; both databases must stay reachable and unchanged between the two runs

## Phase 3: The vignette

- [ ] In `vignettes/subbasin-query.Rmd` (the paragraph at "Coho habitat is fresh's classification"), replace "with the habitat rules it bundled up to version 0.60.1" with "with the habitat rules it bundles", with no version qualifier
- [ ] Add what Phase 2 measured about this area, in the vignette's words (no issue numbers), as the sibling `fwa-network-query` vignette says it (its paragraph from "Lake and wetland rearing count only where coho spawning lies within 10 km"): first the rule in one sentence (lake and wetland rearing count only where coho spawning lies within 10 km along the network, and `frs_habitat()` reads that spawning only among the segments it classifies, here those between the two points), then that classifying the whole Bulkley River watershed group instead gives the same habitat on every segment shown, then that a segment both rearing and lake rearing is counted and drawn once, as rearing
- [ ] Settle the unit in the inline line (`nrow(result$streams)` "stream segments", `sum(!is.na(result$habitat$habitat_type))` "coho habitat segments"): the second counts rows of `result$habitat`, not streams; relabel it or count distinct `linear_feature_id` so the two read in one unit
- [ ] Read every inline count and the figure caption against the new bundle (streams, habitat classes, lakes, wetlands, crossings, coho observations, falls, roads, forest service roads, railway); the "Lake rearing (green)" class is now only lake segments that fail the rearing rule (74 rows in the old bundle), so the caption or the paragraph says what it holds; where the prose quotes a number the bundle holds, a `stopifnot()` in the chunk that computes it keeps it true, and one pin covers the "counted and drawn once, as rearing" sentence
- [ ] `grep -rn "0\.60\|bundled up to" vignettes/` finds nothing
- [ ] Install the branch into a scratch library (`R CMD INSTALL --library=<lib> .`) and knit the vignette from it (tmap, gq, bookdown and sf installed), since an installed article reads the installed bundle; read the rendered page's counts against the bundle; the shipped text names no host, port or machine
- [ ] Commit the vignette with the checkbox flips

## Phase 4: Check, archive, PR

- [ ] `git diff origin/main...HEAD --stat` shows only `inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd` and `planning/`; no file under `R/`, `tests/`, `man/` or `data-raw/` changed, so link's outputs cannot move and the link run is not needed
- [ ] `devtools::test()` on a local fwapg (nothing reads the bundle, so FAIL 0 is the expectation) and `pkgdown::check_pkgdown()`
- [ ] `git log -1 origin/main -- inst/extdata/parameters_habitat_rules.yaml` again, just before the PR: if it differs from Phase 1's, the bundle is stale and the rebuild reruns
- [ ] `/code-check branch`, three rounds
- [ ] `/planning-archive` with a README whose `Measurement` and `Evidence` sections carry the comparison; `/gh-pr-push` with `Bump: patch` on its own line and `Closes #379`, `Closes #376` and `Closes #372` (no link to a private repo, which PR #377's body carried and `/gh-pr-merge` strips); `findings.md` and the README's `Evidence` name a database only as "first database" or "layers database", never a host, port, database name or user; NEWS.md lines 3 and 9 are for `/gh-pr-merge` to replace, and line 9 names #372, which closes here

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The plan's verification: the bundle is `frs_habitat()` output on the rules `main` carries, because the script loads the source tree and passes no rules file; a second run printing `unchanged` proves it reproduces; the vignette's every quoted number is read from the bundle or pinned by a `stopifnot()`; the diff names only the bundle, the vignette and `planning/`.
