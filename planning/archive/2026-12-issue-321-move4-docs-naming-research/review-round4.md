## Checklist read

code-check.md `## Mechanisms` prose (all fourteen H3s), with "Verification that reads its own output", "A proxy is not the property", "Zero-length, empty, and unset are three different things" and "Written data outlives the fix" read closely for this branch's claims; the code-check-r.md entries on top-level `on.exit()`, `quit()`/`stop()` and testthat edition. Producers read: `R/utils.R` (`.frs_waterbody_tables()`, `.frs_rule_to_sql()`, `.frs_rule_ha_min()`), `R/frs_habitat_predicates.R`, `R/frs_habitat.R` (`.frs_connected_waterbody()` and its caller), `R/frs_habitat_classify.R`, `R/frs_params.R`, `R/frs_channel_width.R`, `R/frs_network.R`, `NAMESPACE`, `_pkgdown.yml`, `inst/extdata/edge_types.csv`, both committed summary CSVs and their `.txt` stamps, both new `data-raw/` scripts, the rename diffs (`git diff -M 749e141...HEAD` with old and new paths named: the only changes are usage/output-path lines), `data-raw/pipeline_wsg.R`, `data-raw/rear_wetland_floor_check.R` and `data-raw/logs/rear_wetland_floor_237/`, `vignettes/references.bib` and the three vignettes plus `data-raw/vignette_habitat_pipeline.R`, the #234 and #237 archives, fwapg's `channel_width_modelled.sql`, `channel_width.sql` and `load/fwa_streams_watersheds_lut.sql` on upstream `main` (fork's copies checked for the two lines cited), link's `NAMESPACE`, four link roxygen headers and the Parsnip vignette, the six link URLs (HTTP 200), and fresh issue titles for every number the changed text cites. Three read-only queries on the local fwapg checked the parity and code-pair claims. Index, diff and changed files read from file.

## Enumeration

All 321 lines of `claims_prose.txt`, plus copies elsewhere.

| line ref | claim | producer checked | verdict |
|---|---|---|---|
| DESCRIPTION:11-16 (6) | places data on the network, walks it, intrinsic potential; needs fwapg | exports; README:5 | holds (README tagline says the same) |
| NEWS.md:1 | heading | — | no claim |
| NEWS.md:3 | fixes 7 issues; no function changes | `gh issue view` each; diff of R/ (one roxygen sentence) | holds |
| NEWS.md:5 | README lists 4 shipped features, roadmap dropped, index grouped | README diff, `_pkgdown.yml` (index = NAMESPACE, 51/51) | holds |
| NEWS.md:6 | vignettes cite the software and data they use; prose cross-refs | bib keys (15/15 present), vignette code, `\@ref` grep (0) | **FALSE for habitat-pipeline** (finding 4) |
| NEWS.md:7 | pipeline_wsg needs a group, prints usage, exits | `data-raw/pipeline_wsg.R:33-40` | holds |
| NEWS.md:8 | two renames; cited in 0.53.0 / 0.54.0 | NEWS headings (lines 98, 76) vs citations at 106, 85 | holds |
| NEWS.md:9 | two research files re-measured by two scripts | scripts' outputs, research headers | holds |
| R/frs_channel_width.R:80 | group-max join puts 94% within 5% | CSV group_near 10,649 / 11,334 = 94.0% (of 11,337: 93.9%) | holds |
| README.md:5 | tagline | DESCRIPTION | holds |
| README.md:7 | "What it does:" | — | no claim |
| README.md:9 | segment at breaks; gradient barriers from network | `frs_break_find`, `frs_network_segment` | holds |
| README.md:10 | per species; cw or MAD, model per group; reach/spawn/rear | `.frs_habitat_models(wsg_codes, ...)`, `frs_habitat.R:145-146` | holds |
| README.md:11 | lake/wetland rearing by area, can require connected spawning | `.frs_bucket_connected`, `requires_connected` | holds |
| README.md:12 | fill NULL widths incl. order 1; placeholder/unmapped stay empty unless `value` | `frs_channel_width()` roxygen + guard | holds |
| README.md:13 | bulk snap in one query; match two datasets | `frs_point_snap`, `frs_point_match` | holds |
| README.md:14 | aggregate; join cw / MAD / precip | `frs_aggregate`, `frs_col_join` | holds |
| README.md:15 | fetch streams/lakes/wetlands; watershed above a point | `frs_*_fetch`, `frs_watershed_at_measure` | holds |
| README.md:16 | many groups in parallel, or an AOI as one job | `frs_habitat()` | holds |
| README.md:92 | generic primitive list | NAMESPACE (all exported; internal `frs_trace_downstream` removed) | holds |
| README.md:94 | 8 wrappers; 5 output booleans per species | NAMESPACE; `frs_habitat_classify.R:484` | holds |
| README.md:100,102,103,105 | link URLs and functions; `barrier_overrides` arg; `lnk_pipeline_run` one group; Parsnip worked example | link NAMESPACE, roxygen, vignette; HTTP 200 x6; `frs_habitat_classify.R:177` | holds |
| channel_width_check.R:1-27 (24 lines) | what each section measures | script body lines 64-244; fwapg `channel_width_modelled.sql`, lut SQL | holds |
| channel_width_check.R:29-32 | usage, defaults, outputs | lines 36-41, 266-273 | holds |
| channel_width_check.R:44 | top-level on.exit does not fire; disconnect at end | line 264 | holds |
| channel_width_check.R:64,70,80,189,223,246 (6) | section rules | — | no claim |
| channel_width_check.R:136-137 | midpoint polygon, lowest id on tie | lines 147-153 | holds |
| channel_width_check.R:169-170 | where no pair varies, own and group max "cannot differ" | DB query; `count(DISTINCT)` ignores NULL | **FALSE** (finding 2) |
| channel_width_check.R:217-218 | zero-row group adds nothing | line 219 | holds |
| channel_width_check.R:229 | every crossing: log grid scan, refine | lines 230-238 | holds |
| habitat_audit_293.R:6 | usage line (the only changed line) | file name | holds |
| habitat_audit_293.R (other 66) | unchanged by the rename (99% similar) | rename diff | out of scope, unchanged |
| persist_audit_282.R:6, 8 | usage line, default output path | line 47 | holds |
| persist_audit_282.R (other 46) | unchanged by the rename (97% similar; third changed line is code, 47) | rename diff | out of scope, unchanged |
| pipeline_wsg.R:7-8 | usage | lines 33-41 | holds |
| pipeline_wsg.R:21-23 | needs bcfishpass schema; PG* vars | header lines 3-4 (`bcfishpass.streams_vw`) | holds |
| pipeline_wsg.R:28-29 | checked before package loads | lines 30-44 | holds |
| pipeline_wsg.R:31-32 | "under Rscript both exit 1" | R `quit()` default `status = 0` | **FALSE as written** (finding 5) |
| waterbody_key_polygons_check.R:1-10 (10) | what it measures; W/L tables; R takes no floor | lines 29-53; `.frs_waterbody_tables`, `.frs_rule_ha_min` (R returns NULL) | holds |
| waterbody_key_polygons_check.R:12-16 (5) | usage, outputs | lines 20-23, 63-69 | holds |
| waterbody_key_polygons_check.R:26 | on.exit note | line 61 | holds |
| research/README.md:7-8 | index rows | research files | holds |
| fwa_waterbody_key_polygons.md:3 | provenance incl. "NATR BT figure from #237's `rear_wetland_floor_check.R`" | that script's only commit and its committed logs | **FALSE** (finding 3) |
| fwa_waterbody_key_polygons.md:7 | table header | — | no claim |
| fwa_waterbody_key_polygons.md:9-11 | 3 rows of counts | `waterbody_key_polygons_316/summary.csv` | holds (every cell) |
| fwa_waterbody_key_polygons.md:13 | straddling definition; no NULL key; re-measurement matches 2026-10-07 key counts | CSV null_key 0 x3; old table in diff | holds |
| fwa_waterbody_key_polygons.md:15 | codes L/R/W; floor on W/L; three readers, two ways | `frs_params.R:300`; grep of `.frs_rule_ha_min` callers (utils.R:425, predicates:295, habitat:1302) | holds |
| fwa_waterbody_key_polygons.md:17 | compiled `IN (...)` form, any polygon | utils.R:423-431, predicates:293-302 (one SELECT per table, UNION ALL) | holds |
| fwa_waterbody_key_polygons.md:18 | Phase 2 gate under `lake_adjacent: true`, 2 m, floor per polygon; Phases 1/3 by key | frs_habitat.R:1830-1831, 1912-1917, 1854, 1967 | holds |
| fwa_waterbody_key_polygons.md:20 | complement test; 139 of 899 NATR BT, 2026-10-07 | #237 review-p3-round1.md:6 | holds as a dated figure (provenance: finding 3) |
| fwapg_channel_width.md:3 | header provenance | both files exist; script produces the 12-02 numbers | holds |
| fwapg_channel_width.md:15 | total 4,907,429 | CSV sources total | holds |
| fwapg_channel_width.md:19 | every pair with localcode, lut area, precip; inner joins | fwapg `channel_width_modelled.sql` | holds |
| fwapg_channel_width.md:20 | `stream_order > 1` in `cwmodel`; read on both mains; no table locally | fwapg and fork `channel_width.sql:37`; `to_regclass` NULL | holds |
| fwapg_channel_width.md:30 | 11,337 rows, 11,334 with group-max inputs | CSV | holds |
| fwapg_channel_width.md:32 | table header | — | no claim |
| fwapg_channel_width.md:34-36 | 3 rows x 3 counts, 94% | CSV own/mid/group | holds (every cell) |
| fwapg_channel_width.md:38 | all but 1 of 8,529 pairs (accepted); "so ... the same input" | DB: lfid 17093617 | inference FALSE for 1 row (finding 2) |
| fwapg_channel_width.md:39 | #234's 141 / 1,164 recorded without query; neither definition reproduces | #234 findings.md:110; CSV 3,445 / 3,239 | holds |
| fwapg_channel_width.md:40 | fresh SQL = fwapg formula on 11,334 rows | CSV fresh_equals 11,334, differs 0 | holds |
| fwapg_channel_width.md:41 | #234 found formula exact on every row of `fwapg.channel_width_modelled`, a DB with that table; so 70% is input drift | #234 review-round3.md rows 4, 20; findings.md:112 | **FALSE** (finding 1) |
| fwapg_channel_width.md:46 | 366,377 of 4,907,441, 7.5% | CSV no_inputs | holds |
| fwapg_channel_width.md:49 | 15,830 of 15,831 (12-02); rest dated 11-24/26 | CSV; dated sources | holds |
| fwapg_channel_width.md:50 | 1,511/149, 486/17, 177/29 in; 219/75 out; construction lines | CSV no_inputs; edge_types.csv | holds (2,174 of 2,426 are the three construction types) |
| fwapg_channel_width.md:55 | crossovers 189/65/16/5 ha; second 0.04 to 0.5 ha | CSV vca | holds |
| fwapg_channel_width.md:27 (unchanged, under the new Verified 2026-12-02 header) | A is max "over all of the code pair's watershed polygons" | fwapg SQL + lut SQL; DB query | **FALSE** (finding 6, copy elsewhere) |
| id_segment_identity.md:11 | habitat_audit_293.R for sibling-table shapes | file exists | holds |
| fwa-network-query.Rmd:4,111 and .orig:4,115 (4) | bibliography, References heading | — | no claim |
| fwa-network-query.Rmd:13-21, 27-28 and .orig:21-29, 35-36 (18) | wraps fwapg/bcfishpass; FWA base tables (3 layers); sf; gq styles | bib; queried tables (streams, lakes, wetlands, bcfishpass.streams_co_vw); `gq::` calls | holds |
| habitat-pipeline.Rmd:4, 346 (2) | bibliography, References | — | no claim |
| habitat-pipeline.Rmd:25-30 (6) | rules YAML; `lnk_rules_build()` from a dimensions CSV; Parsnip article runs it end to end | link roxygen; Parsnip vignette (`lnk_pipeline_run`) | holds |
| habitat-pipeline.Rmd:34-39 (6) | fresh on fwapg DB from the FWA (stream network only); sf; tables by knitr | `vignette_habitat_pipeline.R:200-216` reads `fwa_lakes_poly`, `fwa_wetlands_poly` | partly FALSE (finding 4) |
| habitat-pipeline.Rmd:60 | bcfishpass thresholds citation | bib | holds |
| habitat-pipeline.Rmd:207-208, 274-275, 293, 322 (6) | table then map; table; four maps; table | chunk order (tab-summary, plot-habitat; tab-lake-gap; 2x2 plot-scenarios; tab-aggregate) | holds |
| subbasin-query.Rmd:4, 311 and .orig:4, 310 (4) | bibliography, References | — | no claim |
| subbasin-query.Rmd:22-39 and .orig:33-50 (26) | sources per layer; roads/FSR/rail citations; tmap, sf, gq; `clip =` | .orig SQL (`transport_line`, `ften_road_section_lines_svw`, `gba_railway_tracks_sp`, bcfishpass/bcfishobs views); `frs_network(clip =)` | holds |

Total accounted for: 321 of 321 (DESCRIPTION 6, NEWS 7, R 1, README 16, channel_width_check 44, habitat_audit_293 67, persist_audit_282 48, pipeline_wsg 9, waterbody_key_polygons_check 15, research/README 2, fwa_waterbody_key_polygons 10, fwapg_channel_width 18, id_segment_identity 1, fwa-network-query 11 + 11, habitat-pipeline 21, subbasin-query 17 + 17), plus one copy elsewhere (fwapg_channel_width.md:27 and its roxygen twin R/frs_channel_width.R:76-77).

## Findings

- **[severity: bug]** research/fwapg_channel_width.md:41 says #234 (2026-10-07) "found the formula exact on every row of `fwapg.channel_width_modelled`, fwapg's own inputs, on a database that had that table", and from that attributes the 70% non-exact to input drift. #234's own record says otherwise. `planning/archive/2026-10-issue-234-channel-width-every-segment/review-round3.md` row 4 reads "fresh SQL vs fwapg's own formula on current inputs: 0 differences over 11,337 BULK MODELLED rows", and row 20 reads "fwapg's own formula on current inputs equals fresh on all 11,337 BULK rows, and differs from the stored table by up to 0.52 m". 11,337 is the count of BULK `MODELLED` segment rows in `fwa_stream_networks_channel_width`. The table `fwapg.channel_width_modelled` has one row per code pair and group (8,529 pairs in BULK), and nothing in the archive says it existed on that database. So #234 ran the same formula-against-formula check on current inputs that line 40 already says "cannot say why stored values differ". `findings.md:112`'s drift conclusion was inferred from that check. Line 41 attributes to #234 a discriminating measurement it never made, and the "drift" explanation of the 70% is still unmeasured.
  - **Rule:** code-check.md, "Verification that reads its own output" (fresh's formula against fwapg's formula on the same inputs cannot disagree, then or now).

- **[severity: fragile]** data-raw/channel_width_check.R:169-170 says "where none do, 'own polygon via the lut' and 'group max' cannot differ". `count(DISTINCT ua.upstream_area_ha)` (line 176) ignores a NULL area, so a pair with one MODELLED segment that has no lut area and others that do gets `n_area = 1` and is not counted as varying, yet that segment's own area (NULL) differs from the group max. The committed CSV shows it: own_rows_with_inputs is 11,333 and group_rows_with_inputs is 11,334. Probe on the same database: `linear_feature_id` 17093617 sits in a pair with `n_area = 1`, 4 MODELLED segments and 3 lut areas, with own NULL and a group area present. Two of the 11,337 rows have own differing from group: this one, and one in the single varying pair. research/fwapg_channel_width.md:38 draws the same inference ("so the segment's own area and the group's largest are the same input"). The accepted 1-of-8,529 count stands; the "cannot differ" / "same input" conclusion drawn from it does not.
  - **Rule:** code-check.md, "Zero-length, empty, and unset are three different things".

- **[severity: bug]** research/fwa_waterbody_key_polygons.md:3 names the producer of the NATR BT figure (line 20, "139 of 899") as "#237's `data-raw/rear_wetland_floor_check.R`". The script has one commit (463dff46), and that commit already has the complement test (`NOT EXISTS`, lines 97-108). Its committed output, `data-raw/logs/rear_wetland_floor_237/natr_bt.csv`, gives `small_wetland_new_n = 596`: it produces neither 139 nor 899. Both numbers come from a reviewer's probe against an uncommitted pre-fix version, recorded in `planning/archive/2026-10-issue-237-wetland-floor-rear/review-p3-round1.md:6`. So the "Produced by" pointer names a script that cannot reproduce the figure. Cite the review file instead.
  - **Rule:** code-check.md, "Written data outlives the fix".

- **[severity: fragile]** NEWS.md:6 says "The vignettes cite the software and data they use (… the Freshwater Atlas layers …)". vignettes/habitat-pipeline.Rmd:35-36 cites only the stream network layer (`@flnrord2021FreshwaterAtlasa`) for "the BC Freshwater Atlas". The vignette also classifies lake rearing on, and draws, polygons that `data-raw/vignette_habitat_pipeline.R:175, 200-216` reads from `fwa_lakes_poly` and `fwa_wetlands_poly`, so those two layers are used but not cited there. The other two vignettes cite all three layers.
  - **Rule:** none.

- **[severity: fragile]** data-raw/pipeline_wsg.R:31 says "stop(), not quit(): under Rscript both exit 1". A bare `quit()` exits with `status = 0`, so only `quit(status = 1)` exits 1. A reader taking the comment's spelling gets a silent success, which is the failure #227 was about.
  - **Rule:** none.

- **[severity: fragile]** research/fwapg_channel_width.md:27 (unchanged, but now under the file's "Verified: 2026-12-02" header), with its twin at R/frs_channel_width.R:76-77 / man/frs_channel_width.Rd:105: A is the max "over all of the code pair's watershed polygons". fwapg's `channel_width_modelled.sql` takes the max over the polygons the lut assigns to the pair's *segments*, grouped also by `watershed_group_code`. The lut gives one polygon per segment: the closest centroid among polygons with the same codes, or else any polygon under the midpoint (`load/fwa_streams_watersheds_lut.sql`). The branch's own script states this correctly (channel_width_check.R:13, "the largest area over the code pair's segments"). Measured in BULK, the two definitions differ on 155 of 20,058 code pairs, and in none of them is the all-polygons max the larger.
  - **Rule:** code-check.md, "A proxy is not the property".
