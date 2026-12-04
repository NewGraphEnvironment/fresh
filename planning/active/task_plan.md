# Task: Backlog move 11: vignettes on fresh's own outputs (#356)

**If we do it:** the vignettes show the habitat, crossings and falls fresh produces, cite every layer they read, and can be rebuilt from the database the chosen option names, with scripts that say what they need in general terms. **If we never do:** two vignettes keep showing habitat fresh reads rather than produces, and the scripts and sources keep describing one machine's connection.

Move 11 of `planning/backlog.md`: batch 12, members #345, #340, #346, #341, #342. One phase per batch, one PR.

## Decided at the gate

Parked by `/planning-init 356 park review`, dispatched by the coordinator (2026-12-03). There was no plan gate in this pane, so the forks are under `## Open decisions` for the coordinator's plan gate. The Plan review ran before the baseline (`planning/active/review-plan.md`) and its corrections are folded in below. Mechanism, decided while planning:

- **`falls.csv` and `crossings.csv` are not regenerated.** link reads both (`lnk_pipeline_prepare()`, `lnk_pipeline_load()`). #340 edits only the scripts that produce them, and the CSVs stay byte-identical (`md5` before and after).
- **#340 covers the two producer scripts' connection code, not only their headers.** `data-raw/bcfishpass_crossings.R` and `data-raw/bcfishpass_falls.R` call `DBI::dbConnect(host = "localhost", port = 63333, ...)`, which #340's `PGPORT=` grep cannot see. Both move to `fresh::frs_db_conn()` (neither script loads fresh), with a header in `pipeline_wsg.R`'s form. They cannot be run against a `docker/` database, so they get a parse check only (`parse()`).
- **`frs_db_conn()`'s example drops the fixed port:** `R/frs_db_conn.R:89` becomes `frs_db_conn(host = "db.example.org", dbname = "bcfishpass")`.
- **#341: the walkthrough's lake step moves to `frs_habitat()`'s rule.** The vignette's `co_lake_rearing` uses channel width on lake-connected segments (`data-raw/vignette_habitat_pipeline.R:173-175`), so the sentence matches the vignette's code. `frs_habitat()`'s rule differs: CO lake rearing is lakes and reservoirs of at least `lake_ha_min = 2` ha, with no width, gradient or edge-type test (`frs_habitat_predicates.R:291-301`). The vignette says it shows what `frs_habitat()` does under the hood, so its lake step takes the area rule. Mechanism:
  - `frs_col_join()` a subquery, `(SELECT waterbody_key, max(area_ha) AS lake_ha FROM (SELECT waterbody_key, area_ha FROM whse_basemapping.fwa_lakes_poly UNION ALL SELECT waterbody_key, area_ha FROM whse_basemapping.fwa_manmade_waterbodies_poly) u GROUP BY waterbody_key)`, with no alias on the subquery. The `max()` is needed because `fwa_lakes_poly` repeats 11 `waterbody_key` values.
  - Then `frs_classify(label = "co_lake_rearing", ranges = list(lake_ha = c(lake_ha_min, 1e9)), where = "accessible IS TRUE")`.
  - The floor is read from the rules (`Filter(function(r) identical(r$waterbody_type, "L"), params_co$rules$rear)[[1]]$lake_ha_min`), with `stopifnot()` that it is one finite number.
- **`frs_habitat_species()` keeps the channel-width lake rule** (`R/frs_habitat.R:1252-1255`). No `R/` function body changes here, and link does not call it. The build files a follow-up issue naming move 11 that brings it in line with the rules, placed nowhere in `planning/backlog.md`.
- **`byman_ailport.rds` drops the elements nothing reads:** `co`, `roads`, `highways`, `fsr` and `railway` (`git grep -n -F -e 'd$co' -e 'd$roads' -e 'd$highways' -e 'd$fsr' -e 'd$railway' -- R tests` is empty; the `vignettes/` hits read `subbasin_data.rds`). `streams`, `aoi` and `lakes` stay, since examples read them (`R/frs_classify.R:48`, `R/frs_network.R:64-68`). So `example_byman_ailport.R` reads no road layer, and decision 2 concerns `subbasin-query` only.
- **A bundle is rewritten only where its content changed.** The script writes each output to a temp path and compares it with the committed file (`identical()` on the read objects). Only bundles that differ are copied over: for `byman_ailport_aoi.gpkg`, compare `st_read()` content, since its bytes churn. An element an example reads that loses a column it uses (`streams$gradient`, `stream_order`, `channel_width`, `subbasin$name_basin`) stops the build and is reported.
- **Falls and crossings rows for the area are loaded into the database with network position and geometry.** The CSVs carry blue line key, measure and attributes, but no ltree codes and no geometry, while `frs_network()` and the maps need both. One shared step loads the area's rows, then:
  - joins `whse_basemapping.fwa_stream_networks_sp` on `blue_line_key`, with the measure between the segment's downstream and upstream route measures;
  - adds `wscode_ltree`, `localcode_ltree` and `geom` (`ST_LocateAlong`, as `vignette_habitat_pipeline.R:137-144` does for breaks);
  - loads `aggregated_crossings_id` as text.
- **Table names readers can reproduce.** The vignette shows `working.falls`, which `docker/load.sh:96-105` creates from the same CSV. The script creates it only where `to_regclass('working.falls')` is NULL, and drops it in `finally` only if it created it, so a table someone else runs against is never dropped. Crossings work the same way (`working.crossings`). Cleanup goes in `tryCatch(finally =)`, because `on.exit()` never fires at a script's top level.
- **Falls block access only with a label.** A break source with no `label` writes `NULL` labels, and those block nothing (`frs_break.R:410-411`, `frs_habitat_classify.R:587`). Every falls spec is `list(table = "working.falls", where = "barrier_ind = TRUE", label = "blocked")`, in both the walkthrough and any `frs_habitat()` call. The build checks that the breaks table holds a `blocked` row wherever a fall lies in the area.
- **`frs_habitat()` call shape (option 1(a)):**
  - `frs_habitat(conn, aoi = "<WHERE>", species = "CO", label = "<snake_case>", break_sources = <falls spec>)`.
  - The AOI is a WHERE string, `linear_feature_id IN (...)`, built from the `frs_network()` streams result. An `sf` AOI takes every segment touching the polygon (`R/utils.R:1118-1122`): mainstem past Byman and Ailport, and Wedzin Kwa at the confluence. A `stopifnot()` checks that the habitat segments are a subset of the streams.
  - `frs_habitat()` leaves `working.streams_<label>` and `working.streams_<label>_habitat`. Its `cleanup` argument is unused in the AOI path, so the script drops both before the run and in `finally`.
  - Maps read `streams s JOIN habitat h ON s.id_segment = h.id_segment AND s.watershed_group_code = h.watershed_group_code AND s.linear_feature_id = h.linear_feature_id WHERE h.species_code = 'CO'`.
- **Version:** NEWS.md has no development heading (it opens at `# fresh 0.60.0`), so the build adds `# fresh (development version)` with one bullet. `Bump: patch` goes in the PR body.
- **The split, if it comes.** If 1(a) and 3(a) together exceed one reviewable PR (more than about 1,500 changed lines outside `inst/extdata/` binaries, or more than 25 files), this PR carries #345's data and prose under 3(b) (the `.Rbuildignore` line and the tarball check, so #342 still closes). The conversion is then filed as its own issue naming move 11, placed nowhere in `planning/backlog.md`.

### Answered at the plan gate, 2026-12-04 (#356's body, OWNER)

Answers: **1 (a)**, `frs_habitat()` run in the data-raw script, the vignette knits from its `.rds`; **2 (a)**, read the road layers from a database that holds them; **3 (a)**, the data-raw pattern. The options as they were put:

1. **#345: which habitat the vignettes show.** *Answered: (a).*
   - (a) *Recommended:* run fresh's classification (`frs_habitat()`, CO) on each vignette's area, with the falls in the bundled `falls.csv` as barriers. This rebuilds from a `docker/` database (plus decision 2) and shows fresh on its own. Three visible changes come with it:
     - **Crossings stay aggregation points, not barriers.** Habitat is intrinsic potential behind falls and gradient barriers. This departs from #345's wording ("`falls.csv` and `crossings.csv` as break sources"), as the vignettes' own crossings have never blocked.
     - **The maps lose the named non-barrier falls.** `falls.csv` holds only `barrier_ind = TRUE`, so the subbasin's four `FALSE` falls (Tacheck, Redtop, Findlay, Lower Findlay; 8 falls shown now) drop off.
     - **`fwa-network-query` classifies the whole Neexdzii Kwa above the Wedzin Kwa confluence.** Runtime is unmeasured. The build times it first, and a run over 30 minutes comes back to the owner.
   - (a′) The same, except `subbasin-query` maps the habitat-pipeline bundle's classified layer (same Byman-Ailport ground). Readers then see one CO answer for that subbasin, not two built under different rules (`frs_habitat()`'s rules versus the walkthrough's CSV ranges). Under (a), habitat-pipeline says its walkthrough numbers can differ from `frs_habitat()`'s.
   - (b) Read fresh's persisted outputs (`fresh.streams_habitat_co`, `fresh.streams_access`, `fresh.crossings_vw_bcfp`, the barrier tables). This shows production output, but a rebuild needs a database link has populated, which the local fwapg here is and a new `docker/` build is not.
   - Either way, bcfishpass stays the parity reference (#323) and no vignette reads a `bcfishpass.*` table.
2. **The road layers `subbasin-query` maps are not in a `docker/` database.** *Answered: (a).* Probed 2026-12-03: `whse_basemapping.transport_line`, `whse_forest_tenure.ften_road_section_lines_svw` and `whse_basemapping.gba_railway_tracks_sp` are all absent from the local fwapg. On the BC WFS, the FSR layer has `road_section_name`, `life_cycle_status_code` and `file_type_description`, and the railway layer has `track_name`, but `bcdc_describe_feature("WHSE_BASEMAPPING.TRANSPORT_LINE")` errors: the road layer with `transport_line_type_code` is not served there.
   - (a) *Recommended:* keep reading all three from a database that holds them. The script header names the three layers as needing one beyond `docker/`.
   - (b) FSR and railway from bcdata, and roads from the Digital Road Atlas catalogue record, with a new road-class mapping for the highway/road split (unverified whether that record is on the WFS with a usable class column).
   - (c) Drop roads, FSR and railway from the map.
3. **#342: the `.Rmd.orig` sources.** *Answered: (a).*
   - (a) *Recommended:* convert `fwa-network-query` and `subbasin-query` to the data-raw pattern `habitat-pipeline` uses: `data-raw/vignette_<name>.R` writes an `.rds`, and the vignette knits live from it. The `.Rmd.orig` files and `subbasin-query`'s in-vignette `saveRDS()` go away, `r-packages.md`'s Vignettes rule is met, and #345's "each vignette's `data-raw/` script" is literally true. Costs: two new scripts and a new `inst/extdata/fwa_network_query.rds` (sized first, geometry simplified if it is several MB); CLAUDE.md rewritten at lines 91, 110 and 415-422; `vignettes/figure/` and its `.Rbuildignore` line deleted; and live knits of both vignettes, which need gq and tmap at check and pkgdown time.
   - (b) Keep the pre-knit pattern and add `^vignettes/.*\.Rmd\.orig$` to `.Rbuildignore`. #345's second done-when is then met through the `.Rmd.orig` data chunks, and that reading is recorded on #345 before it closes.
   - (c) Ship them as they are, and record why on #342 (#345 as in (b)).

## Phase 1: Batch 12, vignettes on fresh's own outputs

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 356 356-backlog-move-11-vignettes-on-fresh-s-own --batch 12` (`T` from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop.
- [x] Read the owner's answers in #356's last `### Answered at the plan gate` subsection, move each from `## Open decisions` into "Decided at the gate", then ask what is still open before the step that needs it
- [x] Record `md5` of `inst/extdata/falls.csv` and `inst/extdata/crossings.csv` in `findings.md`

### 1a. #340: connection headers and code (no database needed)

- [x] `data-raw/bcfishpass_crossings.R`, `data-raw/bcfishpass_falls.R`: header in `pipeline_wsg.R`'s form, `fresh::frs_db_conn()` in place of the hardcoded `DBI::dbConnect()`, then `parse()` both
- [ ] `data-raw/example_byman_ailport.R`, `data-raw/vignette_habitat_pipeline.R`: header says which database the chosen options need (`docker/` fwapg; `--bcfishobs` where fish observations are read; decision 2's layers where read), with no host, port or tunnel
- [ ] The vignette source comments `# Needs the bcfishpass schema (shared tunnel DB)` (`vignettes/fwa-network-query.Rmd.orig:43`, `vignettes/subbasin-query.Rmd.orig:59`, knitted `vignettes/subbasin-query.Rmd:49`): restated, or gone with the conversion (decision 3)
- [x] `R/frs_db_conn.R:89` example without the fixed port; `devtools::document()` → `man/frs_db_conn.Rd`
- [ ] Done when, after `git add` of any new file: `git grep -n -i -e tunnel -e 'PGPORT=' -- 'data-raw/*.R' vignettes/` lists nothing but `FRESH_PGPORT` examples (#340's grep), and `git grep -n 63333 -- 'data-raw/*.R' vignettes/ R/` is empty (`tests/testthat/test-frs_db_conn.R:30`'s `PG_PORT_SHARE = "63333"` is a value under test and stays)

### 1b. #341: sentences that outrun the code

- [x] `R/frs_channel_width.R` "Matching fwapg" paragraph (lines 74-80): fwapg takes the max upstream area over the polygons `fwa_streams_watersheds_lut` assigns to a code pair's segments, per watershed group, and joining that group maximum reproduces it (Bulkley: 3,445 exact, 10,649 of 11,334 within 5%, the `group_*` rows of `data-raw/logs/channel_width_317/summary.csv`). No per-segment figure and no contrast. `devtools::document()` → `man/frs_channel_width.Rd`
- [ ] `data-raw/vignette_habitat_pipeline.R`: lake step to the area rule (mechanism above); comments at lines 159-163 restated
- [ ] `vignettes/habitat-pipeline.Rmd`: the habitat-classification paragraph (lines 178-181), the shown lake `frs_classify()` call (lines 196-198), and the whole "Lake rearing" subsection (lines 270-287) rewritten to the area rule. The hardcoded "bcfishpass 0 km" row and its caption are dropped unless bcfishpass's CO lake rearing on this subbasin is measured and its source named. Under 1(a), add a sentence that the walkthrough's numbers can differ from `frs_habitat()`'s
- [ ] Done when: `git grep -n "Lake rearing uses channel width" -- vignettes/` is empty; `git grep -n -i -e "channel width threshold" -e "recover" -- vignettes/habitat-pipeline.Rmd` returns no line about lakes; `grep -n -i -e "per-segment" -e "per segment" -e midpoint man/frs_channel_width.Rd` is empty; and the Rd names `fwa_streams_watersheds_lut` and the per-watershed-group maximum

### 1c. #345 (+ #342 if 3(a)): data scripts on fresh's own outputs

The database is the local `docker/` fwapg. Each script calls `frs_db_conn()`, which reads `PG*` only, so set all five with `Sys.setenv()` inside R (a user `~/.Renviron` may point elsewhere). Each script uses `devtools::load_all()`.

- [ ] The falls/crossings load step (mechanism above), shared by the scripts that need it, with a check that each loaded row found a segment
- [x] If 1(a): time `frs_habitat()` (CO, labelled falls) on the `fwa-network-query` area first, and record the time and the row count. Over 30 minutes goes to the owner with the number
- [ ] `data-raw/vignette_habitat_pipeline.R`: falls from `working.falls`, labelled `blocked`; crossings from `working.crossings` as aggregation points and the plotted layer; map falls from the same rows; lake step as in 1b
- [ ] `subbasin-query`: habitat per decision 1, crossings and falls from `working.crossings` / `working.falls` (as `frs_network()` tables, via the codes the load step adds), roads per decision 2. Under 3(a) this is a new `data-raw/vignette_subbasin_query.R` writing `inst/extdata/subbasin_data.rds`; otherwise it is the `.Rmd.orig` data chunk
- [ ] `fwa-network-query`: habitat per decision 1, mapped as spawning and rearing in `subbasin-query`'s colours (fresh's output has no `mapping_code`). Under 3(a), a new `data-raw/vignette_fwa_network_query.R` writes `inst/extdata/fwa_network_query.rds` (size it before committing)
- [ ] `data-raw/example_byman_ailport.R`: drop the `bcfishpass.streams_co_vw` read and the `co`, `roads`, `highways`, `fsr` and `railway` elements; keep `streams`, `aoi` and `lakes`; compare-before-write for every output
- [ ] If 1(a): compare CO accessible, spawning and rearing km on Byman-Ailport with the local `fresh.streams_habitat_co` (link-populated) as a sanity check, and record the result in `findings.md` (not shipped)
- [ ] Run every changed script; record which bundles changed and how in `findings.md`
- [ ] Done when, after `git add`: `git grep -n -E 'bcfishpass\.(streams_|crossings|falls)' -- vignettes/ 'data-raw/example_byman_ailport.R' 'data-raw/vignette_*.R'` is empty. Prose names bcfishpass's crossings and falls in words, not by table

### 1d. Vignettes: prose, captions, re-knit

- [ ] `fwa-network-query` and `subbasin-query` prose and captions say habitat, crossings and falls come from fresh's classification and its bundled inputs, with bcfishpass named as the source of `falls.csv` / `crossings.csv` and as the parity reference. Drop or verify the "order 4+" claim (`fwa-network-query.Rmd.orig:35`, `:79`; the knitted orders are 1-6)
- [ ] `habitat-pipeline` captions: `plot-access`'s "all known falls" (line 157) becomes the barrier falls; the `plot-habitat` legend matches; the shown `frs_habitat_access()` call names `working.falls` with `label = "blocked"` (lines 144-148), so the shown code is what the script runs
- [ ] Under 3(a): both vignettes load their `.rds` like `habitat-pipeline`, `.Rmd.orig` deleted, setup comment names the script. CLAUDE.md lines 91, 110 and 415-422 rewritten; `vignettes/figure/` and `^vignettes/figure$` in `.Rbuildignore` deleted
- [ ] Under 3(b): `^vignettes/.*\.Rmd\.orig$` in `.Rbuildignore`; re-knit both with `params$update_gis = TRUE` and copy figures (restore `plot-subbasin-1.png`)
- [ ] A `stopifnot()` for every number the prose quotes, in the chunk that computes it
- [ ] `R CMD INSTALL` the branch, then `pkgdown::build_articles()`; read each figure against the cartography self-review

### 1e. #346: cite the watershed layers

- [ ] `vignettes/references.bib`: Freshwater Atlas Watersheds (`fwa_watersheds_poly`), the basins layer (`fwa_basins_poly`, by its catalogue record), Assessment Watersheds and Watershed Groups, plus the BC boundary if a keymap keeps it. Look each up in Zotero first; for an entry written from the catalogue page, fetch the URL, read its title, and update the bib's "from Zotero" header to say so
- [ ] All three vignettes call `frs_watershed_at_measure()`, so each cites its three layers. `subbasin-query` also cites watershed groups
- [ ] Done when: each layer named in a vignette's or its data script's code, plus `frs_watershed_at_measure()`'s three, has a cited entry in that vignette. fwapg-derived tables are covered by the fwapg citation. Listed table by table in `findings.md`

### 1f. #342: the decision

- [ ] Decision 3 recorded in #342's body. Under (a) or (b), `R CMD build` then `tar tzf fresh_*.tar.gz | grep -c Rmd.orig` is 0
- [ ] File the `frs_habitat_species()` lake-rule follow-up issue (naming move 11, placed nowhere)

## Validation

- [ ] `devtools::test()` passes, and `devtools::check()` passes with the vignettes
- [ ] `lintr` per-file comparison against `origin/main` adds no lint
- [ ] `pkgdown::check_pkgdown()` clean
- [ ] CI R-CMD-check and pkgdown green on the PR (live knits need gq and tmap there)
- [ ] link: `git diff origin/main -- R/` changes only roxygen (`#'`) lines, and the `falls.csv` / `crossings.csv` md5s are unchanged. Then no function link reaches has changed, so link's suite is not run. Any non-roxygen `R/` change means running it against `main` and the branch, per CLAUDE.md
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion, then `/gh-pr-push`; the PR body closes #356, #345, #340, #346, #341 and #342

Verification: each "Done when" line above is run and its output pasted into `progress.md`.
