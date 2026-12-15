# Review round 1 (branch 379-backlog-move-16-the-subbasin-query-bundl)

## Checklist read

- code-check-infra.md: not read; infrastructure only, nothing in this diff provisions or runs infrastructure.
- code-check-r.md: read by heading, the headings for R Markdown vignettes and knitr chunks, `stopifnot`/vectorised NA handling (`%in%`, `all()` on NA), `setequal`/`unique`/`anyDuplicated` on `integer64`, `ifelse` and `data.frame` recycling, readRDS bundles and `data-raw/` regeneration; the other headings (duckdb, arrow, terra, pagedown, curl, cli, etc.) were not read, since the diff uses none of those tools.
- code-check-shell.md: not read in full; the diff has no shell, git-plumbing or `gh` code (a few git/grep probes were run read-only for this review).
- code-check-spatial.md: read the headings touching `sf` reads and the sf `st_read` / geometry-column rules; terra, GDAL and QGIS headings not read (the diff does not use them).
- code-check.md: Mechanisms H3s read as prose ("A proxy is not the property", "Verification that reads its own output", "One fact derived twice", "A guard that fails toward pass", "Written data outlives the fix"); the standalone and security rules were not read, since the diff touches no workflow, credential or CI file.
- index, diff and changed files read from file.

## Verification done

Read the new and old bundles with R (old taken from `origin/main`), and the plotting chunk and the script's `habitat_type` derivation.

- Inline counts: 2,167 stream segments, 2,167 distinct `linear_feature_id` (no duplicates, none NA, set equal to the habitat table's). Streams with a habitat class: 499 (old bundle 496; findings say 496 -> 499, matches). Habitat rows with a class: 539. Lakes 89, wetlands 323, crossings 341, falls 4, fish observations 117 with 27 coho, road segments 178, forest service roads 19, railway 10. All agree with `planning/active/findings.md`.
- `stopifnot()` pins: each one passes on the new bundle (`both` = 110 rows, all `Rearing`; the 10 lake-only rows all `Lake rearing`). An NA in `habitat_type` for those rows would make `all()` NA and `stopifnot()` fail, so the pins do not pass on NA. `any(both)` stops the first pin passing on an empty set, and the old bundle (0 rows both) would fail it, so the pin does fire on a stale bundle. The lake-only pin would pass vacuously only if there were no lake-only rows; there are 10.
- Class exclusivity: no Spawning row carries `rearing` or `lake_rearing`, so "drawn as rearing" and the caption wording match the plotted `habitat_type` (spawning, then rearing, then lake rearing, as derived in `data-raw/vignette_subbasin_query.R`).
- 10 km rule: `parameters_habitat_rules.yaml` CO `rear` entries for waterbody types W and L carry `requires_connected: spawning` with `connected_distance_max: 10000.0`, so the prose is true to the bundled rules. The sibling `vignettes/fwa-network-query.Rmd` words it the same way.
- "The same habitat on every segment shown" is backed by the Phase 2 group-run comparison in `findings.md` (0 of 2,167 streams differ). It cannot be re-run here (needs databases); the bundle's own flags are internally consistent with it.
- Private facts: the diff, the bundle's strings and `planning/active/*.md` carry no host, port, tunnel, database name, user, credential or private-repo link. The planning files refer to "the layers database" and "the maintainer's local machine notes" generically, and name the `PG*`/`LAYERS_PG*` env var families and a user `.Renviron` only as package-level setup.

## Clean
No issues found.
