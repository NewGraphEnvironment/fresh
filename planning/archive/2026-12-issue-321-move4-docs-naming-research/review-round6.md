# Code check round 6: HEAD e6e5b97 (fwa-network-query opening sentence)

## Checklist read

- The commit diff (`r6.diff`, the same as `git show HEAD`), both changed files:
  `vignettes/fwa-network-query.Rmd.orig` lines 1-80 and the matching hunk of
  `vignettes/fwa-network-query.Rmd`, plus the pre-commit sentence (`HEAD~1`).
- `vignettes/references.bib`: checked each citation key in the new sentence.
- `R/`: grepped for the fwapg SQL functions fresh calls (`fwa_upstream`, `fwa_downstream`,
  `fwa_watershedatmeasure`, `fwa_indexpoint`, `fwa_locatealong`, `fwa_downstreamtrace`,
  `fwa_slopealonginterval`) and read the call sites in `frs_network.R`,
  `frs_network_upstream.R`, `frs_network_downstream.R`, `frs_network_prune.R` and
  `frs_watershed_at_measure.R`.
- Exported functions' formals, enumerated with `pkgload::load_all()`: all 50 function exports
  in `NAMESPACE`, checked for `table` and `cols` arguments.
- The repo for other copies of "wraps ... bcfishpass" (none outside `planning/`).
- The check index: rule headings.

index, diff and changed files read from file

## Findings

- **[severity: bug]** vignettes/fwa-network-query.Rmd.orig:23-24 and vignettes/fwa-network-query.Rmd:15-16 — "All functions accept `table` and `cols` parameters" is false. Of fresh's 50 exported functions, 9 take both `table` and `cols`, 22 take `table` and 10 take `cols` (formals, measured on this tree). It does not hold even for the three functions this vignette calls: `frs_db_conn()` and `frs_watershed_at_measure()` take neither, and `frs_network()` takes `tables`, a list whose elements may carry `table` and `cols` (as the `co` element in the `data` chunk does). The sentence was carried over from the old text, but this commit rewrote it, and round 4's claim table checked only the wraps, FWA-table, sf and gq claims, not this one. Suggested fix: scope it to what is true, for example "The network query functions take the table and its columns as arguments (`frs_network()` per table in `tables`), so the same interface works across ...", or drop the quantifier.
  **Rule:** none

Other claims hold:

- "wraps the network functions of fwapg": `fwa_upstream()` (frs_network.R:634, frs_network_upstream.R:88, frs_network_prune.R:134), `fwa_downstream()` (frs_network_downstream.R:77) and `fwa_watershedatmeasure()` (frs_watershed_at_measure.R:188) are called in fresh's SQL, along with `fwa_indexpoint`, `fwa_locatealong`, `fwa_downstreamtrace` and `fwa_slopealonginterval`.
- "the model views that bcfishpass publishes, which this vignette queries": the `data` chunk queries `bcfishpass.streams_co_vw` (.orig:56).
- Both files carry the same edit: the +/- lines of the two hunks are byte-identical.
- All six citation keys (`fresh`, `norris2024smnorrisfwapg`, `norris2024smnorrisbcfishpass`, `flnrord2021FreshwaterAtlasa`, `flnrord2021FreshwaterAtlas`, `flnrord2021FreshwaterAtlasc`) exist once each in `vignettes/references.bib`, and both files declare `bibliography: references.bib`.
- Markdown: both links are `[text](url)` with balanced brackets, each followed by a separate `[@key]` citation; the bracketed citation group is unchanged. Nothing is broken.
