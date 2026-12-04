## Checklist read

- /tmp/fresh356/ck/code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped).
- /tmp/fresh356/ck/index: read for heading names.
- Round 3 findings (planning/active/review-round3.md) and /tmp/fresh356/ck/round3_fix.diff; the four data-raw scripts' relevant parts, vignettes/subbasin-query.Rmd, fwa-network-query.Rmd, habitat-pipeline.Rmd (setup chunks, shown code), R/frs_network.R return doc, research/fwapg_channel_width.md and data-raw/logs/channel_width_317/summary.csv (parity rows: 11,337 / 11,334 / 3,445 / 10,649 / 11,334 equal, 0 differ); roxygen and man/frs_channel_width.Rd compared (identical text).
- Checked: each of the five round 3 fixes does what was asked; shown subbasin falls/fish_obs calls match the script's two calls (a single-table frs_network() returns the data frame, so `result$fish_obs <-` is right); fwa-network-query shown call matches `vignette_falls_table()`; `lake_ha_min` now defined in a shown block; every setup chunk now carries the `# data from` comment; CLAUDE.md and NEWS wording matches the script header.

index, diff and changed files read from file.

## Findings
- **[severity: fragile]** R/frs_channel_width.R:79-80 (and man/frs_channel_width.Rd:107-108) — "fresh's width then equals that formula's on every row" carries no scope. The log (summary.csv `fresh_equals_fwapg_formula` 11334, `fresh_differs_fwapg_formula` 0) measured the Bulkley group's 11,334 rows with inputs only; the sentence reads as a statement about every row of any group. Scope it to the Bulkley rows with inputs, as the next sentence does for the stored-width comparison.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
