# Code-check review, round 1 (branch 356-backlog-move-11-vignettes-on-fresh-s-own, HEAD 9a3ddaaf)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). 25 other headings not read.
- code-check-r.md: 10 headings read: "Postgres row order is never fixed unless the query fixes it, ..."; "`identical()` on two reader results tests the reader, not the file"; "A `data-raw/` script must load the source tree, not the installed package"; "`on.exit()` at a script's top level never fires"; "`sort()` and `order()` collate by `LC_COLLATE`, ..."; "Regenerated binaries churn git even when nothing changed"; "`tryCatch()` nests its handlers, ..."; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "`stats::aggregate()` has three separate silent behaviours, ..."; "A database driver's value is not a base R type — and it fails twice". 126 not read.
- code-check-spatial.md: 4 headings read: "FWA `upstream_route_measure` misses the next segment's start"; "sf: `st_intersection()` / `st_difference()` return a GEOMETRYCOLLECTION ..."; "A GeoPackage is a SQLite database, and that leaks in three ways"; "FWA lookup area follows watershed codes, so side channels get the river's". 97 not read.
- code-check-shell.md: 0 headings read (the diff has no shell code). 77 not read.

Index, diff and changed files read from file.

What was run: the three vignettes rendered from a detached worktree at HEAD (`/tmp/review-r1`, `pkgload::load_all()` + `rmarkdown::render()`). All three knit with no error, and every `stopifnot()` in them passed. The bundles were read with `readRDS()`. No database was touched.

## Findings

- **[severity: bug]** vignettes/subbasin-query.Rmd:78 — The code the vignette shows as the query that built its data passes `falls = "working.vignette_falls"` as a bare table name. A bare name makes `frs_network()` take its column preset, and any name containing "falls" gets `falls_id` first (`R/frs_network.R:595-598`). `working.vignette_falls` has no `falls_id` (`data-raw/vignette_shared.R` builds it from `falls.csv`'s six columns plus codes and geom), so a reader who runs the shown call gets `column s.falls_id does not exist`. The script does not run that call. It uses `vignette_falls_table()`, whose comment (`data-raw/vignette_shared.R`, "Named columns, since frs_network()'s preset for a falls table lists bcfishpass's falls_id") records exactly this defect. The fix went into the script and the vignette's copy of the same call kept the defect. The `crossings = "working.vignette_crossings"` entry beside it is fine: every crossings preset column exists in the located table.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** data-raw/vignette_shared.R:25-112 (with the callers at data-raw/vignette_habitat_pipeline.R:37, vignette_subbasin_query.R:90, vignette_fwa_network_query.R:34) — `vignette_points_load()` gives the caller its list of created tables only by returning it. When it stops partway, the caller's `created` is still `character(0)`, so `finally` drops nothing. Two ways it can stop partway: its own placement check (line 100, the "every row must find a segment" guard), or a failed `CREATE`/`dbAppendTable`. What gets left behind: `working.falls` and/or `working.crossings`, if this call created them from the CSV at line 72, plus `working.vignette_falls` / `working.vignette_crossings`. That breaks the header's promise ("drops only what this call created"), and it cannot recover on a rerun. Once `working.falls` exists, `to_regclass()` reports it present, the script treats it as someone else's table, and never reloads it from `inst/extdata/falls.csv` or drops it again. A later regeneration of `falls.csv` (`data-raw/bcfishpass_falls.R`) would then be ignored silently by every vignette build on that database. Fix: register each table in the caller's scope as it is created (for example, have the function take and update an environment), or wrap the function's body in its own `tryCatch()` that drops what it created and then re-raises.
  - **Rule:** none

- **[severity: fragile]** data-raw/vignette_subbasin_query.R:122-149 and data-raw/vignette_habitat_pipeline.R:292 — Some bundled reads have no fixed order, despite the branch's claim (CLAUDE.md:421, "sorts feature tables ... so a rerun on the same database leaves git clean"; commit 9a3ddaaf "Order every read the vignette data scripts bundle"):
  - `roads`, `fsr`, `railway` and `bc` in `subbasin_data.rds` come from `frs_db_query()` with no `ORDER BY`, and are not passed through `vignette_rows_sort()`. That is 146 + 32 road rows, 19 FSR rows, 10 railway rows and 28,001 BC boundary rows in the current bundle.
  - `agg` in `byman_ailport_habitat.rds` is `frs_aggregate()`'s `GROUP BY` output, and that SQL has no `ORDER BY` (`R/frs_aggregate.R:175-193`).

  The order of these rows is whatever the plan reaches first. For the large provincial `transport_line` and `fwa_bcboundary` scans, `synchronize_seqscans` alone can reorder them. So a rerun can rewrite `subbasin_data.rds` (`identical()` is order-sensitive) with no change in content. `agg` also sets the row order of the vignette's crossings table (`vignettes/habitat-pipeline.Rmd:373-380`, printed in bundle order). Fix: add `ORDER BY` to the three road queries and the `bc` query (or pass them through `vignette_rows_sort()`), and sort `agg` by `id` before saving.
  - **Rule:** code-check-r.md "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"

## Checked and found sound (no finding)

- `byman_ailport.rds` drops `co`/`roads`/`highways`/`fsr`/`railway`. The package examples (R/frs_network.R, frs_break.R, frs_classify.R, frs_col_generate.R, frs_extract.R, frs_watershed_split.R) read only `aoi`, `streams` and `lakes`, and `tests/` reads none of the dropped elements.
- `falls.csv` holds only `barrier_ind = TRUE` (3,294 rows), so calling every bundled fall a "barrier fall" is accurate.
- The created `working.falls` / `working.crossings` schema matches `docker/load.sh:96-127` column for column.
- The walkthrough's lake step takes the max area per key over lakes plus manmade waterbodies, then `BETWEEN lake_ha_min AND 1e9`. That admits the same keys as `frs_habitat_predicates()`'s lake rule (any polygon with `area_ha >= 2`, over both tables, no edge-type or width test, `R/frs_habitat_predicates.R:293-308`).
- `lake_ha_min` reads back as double `2`, so `identical(lake_ha_min, 2)` in the vignette's params-check holds (the YAML writes `2.0`).
- The segment placement (`<= upstream_route_measure + 0.001`, highest start, then lowest id) follows the spatial checklist's FWA measure-overlap rule.
- The `integer64` `linear_feature_id` and `pq_ltree` columns in the bundles were there on main too (not introduced here).
- The added lines contain no private host, port or tunnel reference.
