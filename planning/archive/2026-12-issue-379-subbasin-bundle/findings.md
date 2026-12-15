# Findings — Backlog move 16: the subbasin-query bundle on the synced habitat rules (#379)

## Issue context

Move 16 of `planning/backlog.md` (#378), batch 18: members #376 (rebuild the `subbasin-query` bundle) and #372 (closes with this piece). The body's plan and "Decided at the gate" are copied into `task_plan.md`.

## Plan-time readings (2026-12-15)

- The committed bundle `inst/extdata/subbasin_data.rds`: streams 2167, lakes 89, wetlands 323, crossings 341, falls 4, fish observations 102, habitat rows 3262 (Lake rearing 74, Rearing 193, Spawning 270, none 2725); roads 146, highways 32, forest service roads 19, railway 10.
- Nothing reads the bundle but the vignette (`grep`): no test, no other script.
- The local fwapg's bcfishobs view exists and holds 0 rows (probed 2026-12-15), so the fish observations come from the layers database. The baseline bundle's habitat has 3,262 rows over 2,167 `linear_feature_id`s; rows and streams are different units.
- Rules file last changed on `main` at b221f9d4.
- The layers database the owner chose holds the three layers, the bcfishobs view and the FWA stream network with rows; its Bulkley group has 32,472 stream segments, as the local fwapg does.
- `NEWS.md` lines 3 and 9 say the vignette shows the rules up to 0.60.1 until rebuilt; `/gh-pr-merge` writes the NEWS line and replaces them.

## Phase 1 readings (2026-12-15)

- Both databases reachable; the first database holds the Bulkley group (32,472 stream segments) and a working schema; the layers database holds the same 32,472.
- Scratch probe of `has_layers()` on the first database: the three road and railway tables are absent there, and the bcfishobs view holds no row. So both groups come from the layers database; the layers database holds all four tables with rows.
- `git log -1 origin/main -- inst/extdata/parameters_habitat_rules.yaml`: b221f9d4 (2026-12-10), as at plan time. Phase 4 reads it again.
- Baseline taken from `git show HEAD:inst/extdata/subbasin_data.rds`; the script is not edited.

## Phase 2 measurements (2026-12-15)

Rebuild: `Rscript --no-environ data-raw/vignette_subbasin_query.R`, both databases set, first database for FWA, falls and habitat, layers database for roads, forest service roads, railway and fish observations.

Against the baseline (`git show HEAD:inst/extdata/subbasin_data.rds`), element by element:

- Identical: streams 2,167, lakes 89, wetlands 323, crossings 341, falls 4, the AOI, roads (146 other, 32 highways), forest service roads 19, railway 10, the BC outline and watershed groups. So no FWA release difference, and the three road and railway layers read the same.
- Fish observations: 102 -> 117 rows. All 102 old `fish_observation_point_id`s are in the new set, at the same blue line key and measure each; only 42 carry the same species and 37 the same date, so the id is a location, and the observation recorded there differs between the two sources (a different bcfishobs build). 15 locations are new. Coho observations: 8 -> 27. The vignette reads its counts from the bundle, so the prose follows; the accepted-output rule covers the older source.
- Habitat: same 3,262 rows over the same 2,167 `linear_feature_id`s. Rows by class: Lake rearing 74 -> 10, Rearing 193 -> 259, Spawning 270 -> 270, none 2,725 -> 2,723. Lake-only rows (`lake_rearing` and not `rearing`) 74 -> 10; rows both rearing and lake rearing 0 -> 110.
- The 10 km spawning check (the whole Bulkley group classified with `frs_habitat(aoi = "BULK")` under another label, cut to the area's 2,167 `linear_feature_id`s, compared in metres per flag): 0 of 2,167 streams differ on row count, length, `accessible`, `spawning`, `rearing` or `lake_rearing` (max difference 0 m). Totals over the area (m): length 964,725; accessible 478,442; spawning 119,143; rearing 199,187; lake rearing 41,547 on both sides. Class lengths in km (one class per row, spawning first): Lake rearing 37.4 -> 0.5, Rearing 50.6 -> 80.0, Spawning 119.1 -> 119.1; rows with a habitat class 537 -> 539 (496 -> 499 `linear_feature_id`s). The group run's working tables were dropped; none left behind.

## Errors Encountered

| Error | Resolution |
|-------|------------|
