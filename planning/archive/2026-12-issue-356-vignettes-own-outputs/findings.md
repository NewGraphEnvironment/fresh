# Findings — Backlog move 11: vignettes on fresh's own outputs (#356)

## Issue context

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

## Exploration, 2026-12-03

- Members: all five `FREE` at planning (`members_check.sh`), no comments on any.
- **link reads `inst/extdata/falls.csv` and `crossings.csv`** (`lnk_pipeline_prepare.R:184`, `lnk_pipeline_load.R:100`, plus data-raw scripts). Neither CSV may change.
- **Local fwapg (docker `fresh-db`, `localhost:5432/fwapg`) holds** `fwa_watersheds_poly`, `fwa_basins_poly`, `fwa_assessment_watersheds_poly`, `fwa_watershed_groups_poly`, `fwa_bcboundary`, `fwa_stream_networks_channel_width`, `bcfishobs.fiss_fish_obsrvtn_events_vw`, and link-populated `fresh.streams_habitat_co`, `fresh.streams_access`, `fresh.crossings_vw_bcfp`, `fresh.barriers_*`. **It lacks** `whse_basemapping.transport_line`, `whse_forest_tenure.ften_road_section_lines_svw` and `whse_basemapping.gba_railway_tracks_sp`, which `subbasin-query` and `example_byman_ailport.R` read; and it has no `working.falls` / `working.crossings` (`docker/load.sh` stage 3 creates them on a fresh load).
- `fwa-network-query.Rmd` (knitted) is older than its `.Rmd.orig`: it lacks the tunnel comment at `.Rmd.orig:43`. It has no cached `.rds`: every number in it came from a live knit.
- `subbasin-query.Rmd.orig` writes `inst/extdata/subbasin_data.rds` from inside the vignette (`update_gis = TRUE`), not from `data-raw/`, against CLAUDE.md's data-generation rule.
- `byman_ailport.rds`'s `co` element (`bcfishpass.streams_co_vw`) has no reader in `R/`, `tests/` or `vignettes/`. R examples read `d$streams` (`frs_classify`, `frs_break`, `frs_col_generate`, `frs_extract`, `frs_network`, `frs_watershed_split`).
- **#341's lake sentence:** the walkthrough's `co_lake_rearing` is channel width on lake-connected segments (`data-raw/vignette_habitat_pipeline.R:173-175`), so the sentence matches the vignette's code. It is `frs_habitat()`'s rule (CO: lake polygons >= `lake_ha_min` 2.0 ha, `parameters_habitat_rules.yaml`) that differs. The fix moves the walkthrough to the area rule.
- `git grep 63333`: `R/frs_db_conn.R:89`, both `bcfishpass_*.R` scripts (header and `port = 63333` in code), two `data-raw` headers, and `tests/testthat/test-frs_db_conn.R:30` (a fixture value, kept).
- `references.bib` has FWA streams, lakes, wetlands, the road, FSR and railway layers, and fish observations; no watershed, basin, assessment-watershed, watershed-group or BC-boundary entry.

## Resume, 2026-12-04

- Gate answers read from #356's body (OWNER): 1 (a), 2 (a), 3 (a). Members check: all five `FREE`.
- **CSV md5s before the build:** `falls.csv` `b0daba7858bfe6100e4264f4472d34fc`, `crossings.csv` `aad059b4cc153136ae992b30051967ab`.
- **Where the layers are** (`to_regclass` and row counts, 2026-12-04): the local docker fwapg (`localhost:5432/fwapg`) has the FWA tables, channel width, fwapg functions and an empty `working` schema, but **no** `working.falls` / `working.crossings`, none of the three road layers, and an **empty** `bcfishobs.fiss_fish_obsrvtn_events_vw` (0 rows; docker's `--bcfishobs` stage was never run here). A second fwapg on the tailnet is the same (railway only, 0 observations). The tunnelled bcfishpass database holds all three road layers and 2,584 BULK observations. So decision 2(a)'s "a database that holds them" is a second connection, `LAYERS_PG*`, which also supplies fish observations.
- **Timing (1(a)'s gate):** `frs_habitat()` CO with labelled falls on the whole Neexdzii Kwa above the Wedzin Kwa confluence: 8,876 FWA segments, 14,896 after breaks, **21.5 s** (well under the 30-minute bar). Load step: 37 BULK falls and 5,568 BULK crossings, every row placed on a segment, 4.6 s.

## Build, 2026-12-04

- **Sanity check (not shipped):** `frs_habitat()` CO on Byman-Ailport vs link's persisted `fresh.streams_habitat_co` joined to `fresh.streams` on `(id_segment, watershed_group_code)`, same `linear_feature_id`s, local fwapg: accessible 478.4 vs 476.0 km, spawning 119.1 vs 123.1, rearing 169.8 vs 164.8, lake rearing 37.4 vs 0. The first three agree within 3%; link's lake rearing is 0 under the rules link builds, not fresh's bundled YAML.
- **Walkthrough (`byman_ailport_habitat.rds`):** total 964.7 km, accessible 499.0, spawning 139.9, rearing 173.8 unchanged; lake rearing 13.3 -> 37.4 km under the area rule (lakes and reservoirs >= 2 ha). Falls mapped 8 -> 4: the four non-barrier named falls (Tacheck, Redtop, Findlay, Lower Findlay) are not in `falls.csv`. Crossings 5, same ids.
- **`subbasin_data.rds`:** `co` (bcfishpass view, 1,286 rows) replaced by `habitat` (fresh, 3,262 pieces, 537 classed); crossings now present (341; the old bundle had none); falls 8 -> 4 barrier falls; fish observations 161 -> 102 (bcfishobs on the database read now); roads 152 -> 146 (that database's road layer moved). 2.46 -> 1.76 MB.
- **`fwa_network_query.rds`** (new): 8,876 segments, 2,495 habitat pieces, 363 lakes, 1,293 wetlands, 21 barrier falls; geometry 2D and simplified to 5 m: 2.01 -> 1.21 MB.
- **`byman_ailport.rds`:** `co`, `roads`, `highways`, `fsr`, `railway` dropped; `streams` now ordered by `linear_feature_id`, `channel_width` numeric (was character before #239's type fix), geometry XY (`frs_db_query()` drops Z/M by default). `aoi`, `lakes`, the AOI gpkg and both subbasin bundles differ by geometry at the 1e-4 to 1e-8 relative level: they are now built from the docker fwapg, not the database the old bundle came from.
- **Determinism:** `frs_network()` returns feature tables (crossings, fish observations) in no fixed order, so the scripts sort them (`vignette_rows_sort()`); every script reruns "unchanged".
- **#346, layers each vignette reads, and their citation:** streams, lakes, wetlands (`flnrord2021*`), watersheds (`geobc2022FreshwaterAtlas`, Zotero), assessment watersheds and watershed groups (`geobc2011*`, from the catalogue records), all three vignettes, since `frs_watershed_at_measure()` reads them; manmade waterbodies (`geobc2011FreshwaterAtlasManmade`) in habitat-pipeline's lake step; roads, FSR, railway, fish observations in subbasin-query (existing entries); falls and crossings via bcfishpass. `fwa_basins_poly`, `fwa_bcboundary`, `fwa_waterbodies` and the channel width table are tables fwapg builds (`fwapg/docs/02_tables_views.md`), covered by the fwapg citation: the plan's "basins by its catalogue record" was wrong.
- `frs_network()`'s column preset for a table named like `falls` lists bcfishpass's `falls_id`, which `falls.csv` lacks; the scripts name columns (`vignette_falls_table()`) rather than change `R/`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `column s.falls_id does not exist` from `frs_network()` on the located falls | Named columns in the table spec |
| Second run rewrote `subbasin_data.rds` | Sorted crossings and fish observations on all attributes |
| GeoPackage compare always differed | Write the new content to a temp file and compare the two read-backs |
| tmap `missing value where TRUE/FALSE needed` in a symbol legend | A fill colour for the crossing key instead of `NA` |
