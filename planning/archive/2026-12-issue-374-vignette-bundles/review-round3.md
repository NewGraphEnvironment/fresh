## Checklist read

- code-check-infra.md: not read in full (no infrastructure, cloud-init, tofu, Docker or Tailscale content in this diff); skipped, 0 headings read.
- code-check-r.md: by heading, 1 read ("Regenerated binaries churn git even when nothing changed"); the rest not read (about 190 headings).
- code-check-shell.md: not read (no shell in the diff).
- code-check-spatial.md: not read by heading (the diff changes one `.rds` and prose; I read the bundle's CRS and simplification behaviour directly instead).
- code-check.md: 3 headings read ("Verification that reads its own output", "A proxy is not the property", "A guard's scope, escape hatches, and remedies"); the other Mechanisms H3s were not read in full.
- Index, diff and changed files read from file (the index was not read line by line).

## Findings

## Clean
No issues found.

Notes on the four areas asked about (evidence, not findings):

1. Reproducibility of the bundle. `data-raw/vignette_fwa_network_query.R` sorts every `frs_network()` table with `vignette_rows_sort()`, reads the habitat rows `ORDER BY linear_feature_id, id_segment`, and the broken-piece ids come from `row_number() OVER (ORDER BY seg_id, downstream_route_measure)` (`R/frs_break.R:699-705`), so row order is fixed by the database. Floating point comes only from the database geometry and `st_simplify()`. "Prints unchanged" is a same-machine claim: `identical(readRDS(path_out), d)` also compares the CRS WKT text and the GEOS simplification, both set by the local GEOS/GDAL/PROJ versions (this machine links GEOS 3.13.0, GDAL 3.8.5, PROJ 9.5.1). A rebuild on a machine with other library versions could print "Saved" for equal content. That is how the unchanged script already behaved on `main`, and no published statement relies on it, so I do not report it. I confirmed the new bundle matches the findings: 8,876 streams, 59 "Lake rearing" pieces (old bundle 289), 14,896 classified pieces and 2021.9 km accessible, the same as the old bundle's summary.

2. The Phase-1 method in findings.md. The method as written can detect a difference: each run has its own label (so separate `working.streams_<label>` tables), whole-group rows are cut to the area's segments, and lake-only counts (59) and old-bundle counts (289) tie back to the bundle files, so the probe did reproduce the bundle. `lake_rearing` metres are nonzero in both runs (129,281), so "0 differ" is not an empty-versus-empty match. Two limits I could not verify without a database, neither shown to be wrong: (a) the probe script lives only in the session scratchpad, so the comparison is not re-runnable from the repo; (b) findings.md does not say that the two runs' `linear_feature_id` sets were checked equal before the per-segment comparison (an inner join would hide a segment missing from the whole-group run, for example one outside the BULK group). The equal "classified rows (both runs)" count of 14,896 points to equal coverage.

3. Vignette diff. The inline R and the new prose have no unescaped characters or broken chunks. `n_type[["Lake rearing"]]` still exists, and `habitat_type` is spawning, then rearing, then lake rearing, so "counted once, as rearing" is true for a piece that is rearing and lake rearing and not spawning.

4. Wetlands. Per `R/frs_habitat.R:16-30` and the rules YAML, the 10 km connection test filters only the `lake_rearing` and `wetland_rearing` bucket flags, and not `rearing`. The bundle keeps only `accessible`, `spawning`, `rearing` and `lake_rearing` (`hab` selects no `wetland_rearing`; `habitat_type` has no wetland class), and the figure draws wetland polygons but no wetland rearing class. So "classifying the whole Bulkley River watershed group gives the same habitat on every segment shown" stands for what is shown, and the unmeasured `wetland_rearing` flag is not drawn. The sentence "Lake and wetland rearing count only where coho spawning lies within 10 km" describes those flags correctly. Lake lines that pass the rearing rule themselves (421 of the 480 `lake_rearing` segments in findings) draw as Rearing without that test, which the added "counted once, as rearing" sentence says.
