# Plan review: Backlog move 11, vignettes on fresh's own outputs (#356)

Blockers raised: 2
Owner forks: 5

Plan agent, run synchronously 2026-12-04 05:31-05:40 UTC, against the plan, #356 and its five members, the code it names, and link at e22a42ca. Each finding was probed before it was folded in or declined.

## Findings and verdicts

1. **Blocker: a falls break source with no `label` blocks nothing.** Confirmed (`R/frs_break.R:410-411` writes `NULL::text`; `R/frs_habitat_classify.R:587` returns FALSE for NA). Folded: every falls spec carries `label = "blocked"`, with a check for a `blocked` row.
2. **Blocker: `falls.csv` / `crossings.csv` have no ltree codes or geometry.** Confirmed from the CSV headers. Folded: one load step adds codes and `geom` by blue line key and measure, with `aggregated_crossings_id` as text.
3. **Gap: `frs_classify()` cannot express the area-only lake rule as written.** Confirmed (needs `ranges`; no area column). Folded: `frs_col_join()` a deduplicated lakes + manmade `max(area_ha)` subquery, then a range on it; the floor is read from the rules.
4. **Gap: the whole "Lake rearing" subsection needs rewriting.** Confirmed (`habitat-pipeline.Rmd:270-287`, line numbers 178-181). Folded into 1b, with a wider done-when; the unsourced bcfishpass 0 km row is dropped unless measured.
5. **Assumption: `frs_habitat_species()` ships the old lake rule.** Confirmed (`R/frs_habitat.R:1252-1255`). Folded: recorded as kept, with a follow-up issue in 1f.
6. **Gap: `frs_habitat()` leaves working tables and needs a join to map.** Confirmed (`cleanup` appears once in lines 290-812, the signature). Folded: the call shape, drops before and after, and the three-key join.
7. **Assumption: an `sf` AOI takes more segments than network subtraction.** Confirmed (`R/utils.R:1118-1122`, `ST_Intersects`). Folded: the AOI is a WHERE string of the streams' `linear_feature_id`s, with a subset check and a sanity comparison against `fresh.streams_habitat_co`.
8. **Gap: the maps lose four named non-barrier falls.** Not re-counted here, but `falls.csv` holding only `barrier_ind = TRUE` is confirmed (`bcfishpass_falls.R:27`). Folded into decision 1 and the 1d captions. *Owner fork.*
9. **Gap: the shown code must match the script.** Accepted. Folded: `working.falls` / `working.crossings`, created only if absent and dropped only if this script created them.
10. **Acceptance: the `\b` grep cites nothing.** Confirmed (`git grep -E '\$co\b'` returns 0 lines). Folded: `-F 'd$co'`.
11. **Acceptance: the channel-width figures were the per-segment ones.** Confirmed from `summary.csv` (`own_near` 10648/11333, `group_near` 10649/11334). Folded: group figures only, plus a mechanical done-when.
12. **Acceptance: #345's second done-when under 3(b)/(c).** Accepted. Folded into decision 3. *Owner fork.*
13. **Acceptance: the greps skip untracked files; prose naming the table trips the grep; "order 4+" is already false.** Accepted. Folded into 1a, 1c and 1d.
14. **Assumption: bcdata may not serve the road layer.** Probed: `bcdc_describe_feature("WHSE_BASEMAPPING.TRANSPORT_LINE")` errors, while FSR and railway describe with the columns the scripts use. Folded: decision 2's recommendation changes to keeping the DB read. *Owner fork.*
15. **Scope: decision 2 does not apply to `example_byman_ailport.R`.** Partly wrong: `d$lakes` *is* read (`R/frs_network.R:64-68`), so `lakes` stays. `co`, `roads`, `highways`, `fsr` and `railway` have no reader and are dropped. Folded.
16. **Scope: regenerating the subbasin bundles meets no done-when.** Accepted. Folded: compare-before-write, and stop if an example's column is lost.
17. **Scope: the split fallback left #342 open.** Accepted. Folded: the fallback carries 3(b), with a size criterion.
18. **Ordering: runtime measured late, no threshold.** Partly accepted. A park builds nothing, so the timing stays the first build step, with a 30-minute threshold back to the owner. The review's alternative (`subbasin-query` maps the walkthrough's bundle) is added as option (a′). *Owner fork.*
19. **Assumption: crossings as non-barriers departs from #345's wording.** Accepted. Written into decision 1(a). *Owner fork.*
20. **Gap: CLAUDE.md lines, figures, CI, the producer scripts, `FRESH_PG*`, NEWS heading, bib header.** Each confirmed or accepted (NEWS opens at `# fresh 0.60.0`). Folded into 1a, 1c, 1d, 1e, Decided and Validation.
21. **Scope: the #346 done-when was unbounded under 1(a).** Accepted. Folded: layers named in code plus `frs_watershed_at_measure()`'s three.
22. **No change to link's outputs.** Agrees with the plan's link check. No change.

## Files the plan names

.Rbuildignore
CLAUDE.md
NEWS.md
R/frs_channel_width.R
R/frs_db_conn.R
R/frs_habitat.R
R/frs_habitat_predicates.R
R/frs_break.R
R/frs_habitat_classify.R
R/utils.R
R/frs_network.R
R/frs_classify.R
R/frs_watershed_split.R
man/frs_channel_width.Rd
man/frs_db_conn.Rd
data-raw/bcfishpass_crossings.R
data-raw/bcfishpass_falls.R
data-raw/example_byman_ailport.R
data-raw/vignette_habitat_pipeline.R
data-raw/vignette_subbasin_query.R
data-raw/vignette_fwa_network_query.R
data-raw/pipeline_wsg.R
data-raw/logs/channel_width_317/summary.csv
docker/load.sh
inst/extdata/falls.csv
inst/extdata/crossings.csv
inst/extdata/parameters_habitat_rules.yaml
inst/extdata/byman_ailport.rds
inst/extdata/byman_ailport_aoi.gpkg
inst/extdata/byman_ailport_subbasins.rds
inst/extdata/byman_ailport_subbasins_no_aoi.rds
inst/extdata/byman_ailport_habitat.rds
inst/extdata/subbasin_data.rds
inst/extdata/fwa_network_query.rds
research/fwapg_channel_width.md
tests/testthat/test-frs_db_conn.R
vignettes/fwa-network-query.Rmd
vignettes/fwa-network-query.Rmd.orig
vignettes/subbasin-query.Rmd
vignettes/subbasin-query.Rmd.orig
vignettes/habitat-pipeline.Rmd
vignettes/references.bib
vignettes/figure/
