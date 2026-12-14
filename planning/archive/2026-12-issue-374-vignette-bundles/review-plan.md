# Plan review for #374 (Plan agent, 2026-12-14)

Blockers raised: 2
Owner forks: 0

Each finding was probed against the files before it was folded or declined.

- **Blocker, folded: Phase 1's comparison was mis-specified.** With `wsg` set, `frs_habitat()` writes `job_label <- tolower(w)` and ignores `label` (`R/frs_habitat.R:344-356`), so a `wsg = "BULK"` probe would write `working.streams_bulk`. Probed: confirmed. Phase 1 now uses a four-letter `aoi` (`R/frs_habitat.R:489-496`), `species = "CO"`, an explicit `label`, the falls load and drop, and compares `accessible`, `spawning`, `rearing`, `lake_rearing` on `linear_feature_id`.
- **Blocker, folded: the "Lake rearing" class may vanish.** Coho's L rule now spans edge types 1000-1475 with `thresholds: false` and no `area_only`, so lake lines feed `rearing`, and both scripts rank `rearing` above `lake_rearing` in `habitat_type`. Probed: confirmed in `inst/extdata/parameters_habitat_rules.yaml` and `data-raw/vignette_subbasin_query.R:179-181`. Phase 1 tabulates the overlap; Phase 2 ranks `Lake rearing` ahead of `Rearing` when the class would otherwise be empty; the scripts return to the Touches list conditionally.
- **Ordering, folded:** the second-run-clean check needs the new bundles committed first; the lake-class decision comes before the single rebuild.
- **Gap, folded:** the shown `frs_habitat()` call's label differs from the script's; the captions, legends and `n_type` code are read against the new bundle; the `subbasin-query` area is cut at both ends, so its count is expected nonzero; the rule is "connected by the network within 10 km".
- **Acceptance, folded:** a grep for `0.60` and `bundled up to` in `vignettes/`; a class with a zero count is not drawn or named.
- **Build commands, folded:** `soul_published_tree` needs `soul_shared.sh` sourced; `--no-environ` drops `LAYERS_PG*` set in a `.Renviron`; render into a temp `output_dir`.
- **Held:** the area-limited decision stands; the connectivity step reads only the job's own streams (`.frs_bucket_connected`, `R/frs_habitat.R`); no `NEWS.md` edit; `habitat-pipeline`'s 2 ha rule stays out of scope.

## Files the plan names

planning/backlog.md
data-raw/vignette_shared.R
data-raw/vignette_fwa_network_query.R
data-raw/vignette_subbasin_query.R
data-raw/bucket_connected_check.R
inst/extdata/fwa_network_query.rds
inst/extdata/subbasin_data.rds
inst/extdata/parameters_habitat_rules.yaml
vignettes/fwa-network-query.Rmd
vignettes/subbasin-query.Rmd
R/frs_habitat.R
R/frs_habitat_predicates.R
tests/testthat/test-frs_params.R
DESCRIPTION
