## Checklist read

- Diff `HEAD~2..HEAD -- vignettes/` (commits e6e5b97, bcc4de8), from the scratchpad copy r7.diff.
- `vignettes/fwa-network-query.Rmd.orig` lines 1-75 (opening paragraph, `data` chunk) and the matching lines of `vignettes/fwa-network-query.Rmd`; the two opening paragraphs compared with `diff` (identical).
- `vignettes/references.bib`: entries for `fresh`, `norris2024smnorrisfwapg`, `norris2024smnorrisbcfishpass`, `flnrord2021FreshwaterAtlas`, `flnrord2021FreshwaterAtlasa`, `flnrord2021FreshwaterAtlasc` (all present, lines 7, 55, 63, 79, 87, 95); `bibliography: references.bib` in both files' YAML.
- `formals()` after `pkgload::load_all()`: `frs_network` (conn, blue_line_key, downstream_route_measure, upstream_measure, upstream_blk, tables, direction, include_all, clip, to, overwrite); `frs_network_upstream` and `frs_network_downstream` (conn, blue_line_key, downstream_route_measure, table, cols, wscode_col, localcode_col, include_all).
- `R/frs_network.R`: roxygen `@param tables` (lines 24-26), spec normalisation (line 206, bare string becomes `list(table = x)`), `frs_network_one()` (lines 271-312) passing `spec$table` to `frs_network_direct()` / `frs_network_waterbody()` as `table`.
- `grep` of `R/` for fwapg SQL functions: `fwa_upstream()` (20), `fwa_downstream()` (21), `fwa_downstreamtrace()`, `fwa_watershedatmeasure()`, `fwa_indexpoint()`, `fwa_locatealong()`, `fwa_slopealonginterval()`.
- Round 6 findings file for the claim being replaced.
- index, diff and changed files read from file

## Clean

Each claim in the final paragraph checked against its producer:

- "wraps the network functions of fwapg": fresh's SQL calls `whse_basemapping.fwa_upstream()` / `fwa_downstream()` (traversal in `frs_network_upstream.R`, `frs_network_downstream.R`, `frs_network_prune.R`, `frs_network_features.R`) and `fwa_watershedatmeasure()`, `fwa_indexpoint()`, `fwa_locatealong()`, `fwa_downstreamtrace()`. Holds.
- "`frs_network()` and the upstream and downstream queries take the table to read as an argument": `frs_network_upstream()` / `frs_network_downstream()` have a `table` formal; `frs_network()` takes `tables`, a named list whose entries are a table name or a list carrying `table`, each read by `frs_network_one()` as `spec$table`. "Take the table to read as an argument" is a fair description of a list argument whose entries name the tables. Holds; the replaced "`table` and `cols`" wording that round 6 refuted is gone from both files.
- "the same calls work across FWA base tables and the model views that bcfishpass publishes, which this vignette queries": the `data` chunk's single `frs_network()` call reads `whse_basemapping.fwa_stream_networks_sp`, `fwa_lakes_poly`, `fwa_wetlands_poly` and `bcfishpass.streams_co_vw` in one call. Holds.
- Both files carry the same prose (byte-identical over the paragraph); all six citation keys resolve in `references.bib`; link and citation syntax is well formed (`[text](url) [@key]`, semicolon-separated multi-key bracket). The `.Rmd` diff is prose only.

No defects.
