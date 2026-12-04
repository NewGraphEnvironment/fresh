## Outcome

Backlog move 11, batch 12 (#345, #340, #346, #341, #342). The three vignettes now show fresh's own coho habitat rather than bcfishpass's model views: `fwa-network-query` and `subbasin-query` run `frs_habitat()` on their areas, and the `habitat-pipeline` walkthrough reads the bundled falls and crossings. Barrier falls from `inst/extdata/falls.csv` block access, labelled `blocked`; crossings are aggregation points, not barriers. The pre-knit `.Rmd.orig` sources and `vignettes/figure/` are gone. Each vignette knits live from an `.rds` bundle that a `data-raw/` script builds (helpers in `data-raw/vignette_shared.R`). The walkthrough's lake rearing uses the rules' lake and reservoir area floor. The vignettes cite the Freshwater Atlas watershed layers. The data scripts and `frs_db_conn()`'s example name no machine. `frs_channel_width()`'s parity paragraph states fwapg's area input as fwapg computes it. Learned: `frs_network()` returns feature tables in no fixed order, so a bundle stays stable across reruns only if every read is ordered; under the test suite's concurrent load, unordered reads changed order. Its falls preset expects bcfishpass's `falls_id`. A `docker/` fwapg holds neither the road layers nor (without `--bcfishobs`) fish observations, so `subbasin-query` takes those from a second connection, `LAYERS_PG*`. Follow-up filed: #362 (`frs_habitat_species()` lake rule). No `R/` function body changed, and `falls.csv` / `crossings.csv` are byte-identical (md5 in `findings.md`), so link is unaffected.

## Measurement

- `frs_habitat()` CO on the whole Neexdzii Kwa above the Wedzin Kwa confluence (8,876 FWA segments, 14,896 after breaks): 21.5 s on the local fwapg. That cleared 1(a)'s 30-minute bar, so the live classification stayed in the scripts.
- Byman-Ailport, fresh's `frs_habitat()` vs link's persisted `fresh.streams_habitat_co` (sanity, not shipped): accessible 478.4 vs 476.0 km, spawning 119.1 vs 123.1, rearing 169.8 vs 164.8, all within 3%; lake rearing 37.4 vs 0 (link's own rules).
- Walkthrough lake rearing 13.3 -> 37.4 km under the area rule; accessible (499.0 km), spawning and rearing unchanged.
- Bundles: `fwa_network_query.rds` 1.1 MB after 2D + 5 m simplification (2.0 MB unsimplified); `subbasin_data.rds` 2.46 -> 1.73 MB.
- Validation: tests 3,219 pass / 0 fail / 8 skip; `R CMD check` (no tests) 0 errors, 0 warnings, 1 environment note; `/code-check branch` 5 rounds, ended by enumeration (`review-verdict.md`).

Closed by: the pull request for branch 356-backlog-move-11-vignettes-on-fresh-s-own
