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

## Errors Encountered

| Error | Resolution |
|-------|------------|
