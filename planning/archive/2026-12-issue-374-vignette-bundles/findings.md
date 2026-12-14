# Findings — Backlog move 15: vignette bundles on the synced habitat rules (#374)

## Issue context

Move 15 of `planning/backlog.md`; batch 17, member #372. See the issue body for the batch's Why, Touches, Decided-at-the-gate and Done-when.

## Exploration at the plan gate (2026-12-13)

- Both scripts call `frs_habitat()` through `vignette_habitat_run()` (`data-raw/vignette_shared.R`), an `aoi` of `linear_feature_id IN (<area's segments>)`, species CO, falls labelled `blocked`; no rules file, so the bundled rules are used.
- Prose to change: `vignettes/fwa-network-query.Rmd:63-64` and `vignettes/subbasin-query.Rmd:48-49` ("bundled up to version 0.60.1"). Inline counts: `fwa-network-query.Rmd:100-107`, `subbasin-query.Rmd:111-116`.
- Coho's rule file has two connected rules at `connected_distance_max: 10000.0` (a W and an L rule).
- A local fwapg built from `docker/` holds FWA, bcfishobs and the BULK segments, and none of the road, forest-service-road or railway layers. `LAYERS_PG*` is unset in the planning session; a database holding those layers is the owner's to name before the `subbasin-query` rebuild.
- A user `.Renviron` that sets `PG*` overrides the shell; use `Sys.setenv()` inside R or `Rscript --no-environ`.

## Plan review (2026-12-14)

Two blockers folded (see `review-plan.md`): `frs_habitat(wsg =)` ignores `label`, and coho's lake rule now feeds `rearing`, which the scripts rank above `lake_rearing`, so the "Lake rearing" class may empty. Neither is measured yet: Phase 1 does it.

## Phase 1 measurements (2026-12-14, local fwapg, `probe_phase1.R` in the session scratchpad)

Coho on the bundled rules, falls blocking access (`working.falls` loaded and dropped), each area run twice: area-limited as `vignette_habitat_run()` does (`aoi` of `linear_feature_id IN (...)`), and whole-group (`aoi = "BULK"`), each under its own `label`; compared on `linear_feature_id` (metres of each flag per segment), whole-group rows cut to the area's segments. Both runs classified the same 14,896 / 3,262 rows in the area, so no segment dropped out of the comparison. The wetland flag was not compared: it is not drawn on either map and the bundle does not keep it. The probe ran from the session scratchpad and is not committed; the method above is its record. All probe tables dropped.

| | fwa-network-query area | subbasin-query area |
|---|---|---|
| stream segments from `frs_network()` | 8,876 | 2,167 |
| classified rows (both runs) | 14,896 | 3,262 |
| `rearing` x `lake_rearing`: both TRUE | 421 | 110 |
| `lake_rearing` TRUE, `rearing` FALSE ("Lake rearing" class) | 59 | 10 |
| `lake_rearing` TRUE in all | 480 | 120 |
| segments of the old bundles in the class | 289 | 74 |
| waterbody keys with `lake_rearing` | 194 | 46 |
| `linear_feature_id`s differing, area-limited vs whole-group, on `accessible`, `spawning`, `rearing`, `lake_rearing` | 0 | 0 |
| `lake_rearing` metres, both runs | 129,281 | 41,547 |

Decisions from them:

- (a) `lake_rearing` is not a subset of `rearing`: 59 and 10 segments are lake-only, so the "Lake rearing" class survives on both maps and **no script change** is made. Most lake lines now draw as `Rearing` (they pass the rearing rule themselves); the class is the lake lines that do not.
- (b) The 10 km spawning check costs **nothing** in either area: no lake and no segment differs between the area-limited and the whole-group run, subbasin area included (cut at both ends). The vignette sentence states that, measured, not a caveat about a loss.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `frs_network(tables = list(streams = ...))` with a single table returns the sf itself, not a list | read it as the sf when `inherits(x, "sf")` |
