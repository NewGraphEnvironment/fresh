# Code-check round 5 (enumeration): the lines rounds 3 and 4 added

## Checklist read

- Rounds 3 and 4 findings (`planning/active/review-round3.md`, `review-round4.md`), and the 22-line population `claims_fix.txt` (built from `git diff -U0 704de6c..HEAD`), with `git diff -U2 704de6c..HEAD` for context.
- code-check.md, Mechanisms: "Zero-length, empty, and unset are three different things" (full text), plus the index lines of "A proxy is not the property", "Verification that reads its own output" and "A guard's scope, escape hatches, and remedies".
- Producers read:
  - `data-raw/channel_width_check.R` in full (header, the `grp` / `r` / `mid` / `lut_pairs` / `exc` queries, the write block).
  - `data-raw/logs/channel_width_317/summary.csv` and `.txt`.
  - fwapg `extras/channel_width/sql/channel_width_modelled.sql`, fetched from `smnorris/fwapg` `main`.
  - `data-raw/waterbody_key_polygons_check.R` and `data-raw/logs/waterbody_key_polygons_316/summary.csv`.
  - In R/utils.R: `.frs_waterbody_tables()`, `.frs_rule_ha_min()` and every caller of it.
  - In R/frs_params.R: the L/R/W check, and the floor-on-the-wrong-type check.
  - In R/frs_habitat.R: the rear-rule loop at 1290-1320, and `.frs_connected_waterbody()` Phases 1, 2 (both arms) and 3. Separately, the `workers` / AOI job building at 149-150, 326-373 and 572-579.
  - `planning/archive/2026-10-issue-237-wetland-floor-rear/review-p3-round1.md`:1-8.
  - The title of #250.
  - `vignettes/references.bib` (every entry title).
  - `vignettes/habitat-pipeline.Rmd`: 25-45, and the `aoi` plots at 122, 160, 230, 312.
  - `data-raw/vignette_habitat_pipeline.R`: every table and `frs_` call it reaches.
  - The `frs_watershed_at_measure` / FWA citations in the other two vignettes.
- Read-only probes:
  - Local fwapg (BULK): every MODELLED row lacking its own area, its group area or its precipitation, and the distribution of `n_area` over code pairs.
  - The tables `fwa_watershedatmeasure()` reads (`pg_get_functiondef`).
  - Under Rscript: the exit status of `stop()` and of `quit(status = 1)`, `transform()` on a zero-row frame, and `rbind()` with a `NULL` argument.
- index, diff and changed files read from file.

## Enumeration

| line ref | claim | producer | verdict |
|---|---|---|---|
| README.md:16 | many groups with parallel workers; an AOI as one job | `frs_habitat()`: `workers` "Only used in WSG mode" (149-150); custom AOI builds one spec (372); `mirai_map` over specs (579) | holds |
| channel_width_check.R:10 | three ways of taking the area | lines 11-14 list own, mid and group; the CSV has the three rows | holds |
| channel_width_check.R:169 | counts code pairs whose MODELLED segments have more than one distinct lut area | `lut_pairs`: `count(DISTINCT ua.upstream_area_ha)`, `FILTER (WHERE n_area > 1)` | holds |
| channel_width_check.R:170 | `count(DISTINCT)` ignores NULL, so a segment with no lut area is not counted | SQL semantics; the LEFT JOINs leave the area NULL | holds |
| channel_width_check.R:171 | such a segment "still differs from the group max (which has one)" | `grp` (INNER JOIN `fwa_watersheds_upstream_area`, over all of the pair's segments); DB probe | **FALSE** (finding 1) |
| channel_width_check.R:218 | a group with no placeholder or unmapped segments gives zero rows | `excluded` = 999 code or NULL local code; the `exc` WHERE and GROUP BY | holds |
| channel_width_check.R:219 | `transform()` cannot label zero rows; it then adds nothing to the summary | `transform(<0-row>, unit = "n")` gives a try-error; `rbind(df, NULL, df)` drops the NULL | holds |
| pipeline_wsg.R:31 | `stop()` and `quit(status = 1)` both exit 1 under Rscript; `stop()` leaves a sourcing session running | Rscript exit codes: 1 and 1 | holds |
| waterbody_key_polygons_check.R:6 | covers the tables of the two codes that carry an area floor | `.frs_rule_ha_min()` keys only L and W; script line 29 reads the W and L tables | holds |
| waterbody_key_polygons_check.R:7 | W = wetlands; L = lakes and manmade waterbodies | `.frs_waterbody_tables()`; the CSV has three rows (wetlands, lakes, manmade) | holds |
| waterbody_key_polygons_check.R:8 | R takes no floor, so it is not measured | `.frs_rule_ha_min()` returns NULL for R; `frs_params.R:254` rejects a floor on the wrong type | holds |
| fwa_waterbody_key_polygons.md:3 | provenance: the script and its CSV; NATR BT from a review probe recorded in review-p3-round1.md | that file, line 6: "NATR BT: 139 of 899" | holds |
| fwa_waterbody_key_polygons.md:15 | the rule accepts L, R and W; the floored two read `.frs_waterbody_tables()`; #250; three readers, two ways | `frs_params.R:298`; `utils.R`; callers utils:425, predicates:295, habitat:1302; #250 is the reservoirs issue | holds |
| fwa_waterbody_key_polygons.md:18 | floor reaches only the Phase 2 gate; under `lake_adjacent: true` a polygon within 2 m must meet it; Phases 1 and 3 start by key and test no polygon; `false` drops the test | `area_clause` is used only at frs_habitat.R:1917-1918; origins `DISTINCT ON (waterbody_key)` over rearing rows (1858-1866); Phase 3 uses `lfid_tbl` (1967-2003); the `else` arm (1942-1946) | holds |
| fwapg_channel_width.md:19 | every pair, any order, that has a local code, a lut upstream area and a precipitation row; both inputs are inner joins | fwapg SQL: `WHERE s.localcode_ltree IS NOT NULL`; INNER JOIN `fwa_watersheds_upstream_area`; INNER JOIN `..._mean_annual_precip`; no order filter | holds |
| fwapg_channel_width.md:27 | A = `max(coalesce(area, 0)) + 1` over the lut's polygons for the pair's segments, per watershed group | fwapg `streams` CTE: lut → `ua`, `GROUP BY wscode, localcode, watershed_group_code` | holds |
| fwapg_channel_width.md:38 | one distinct area in all but 1 of 8,529 pairs (NULL not counted); both inputs give 3,445 exact | CSV `code_pairs_lut_area_varies` = 1 (only `n_area > 1`); DB: `n_area` is 0 for 3 pairs, 1 for 8,525 and 2 for 1; CSV `own_exact` = `group_exact` = 3,445 | **FALSE** for the "all but 1" half (finding 2); the 3,445 half holds |
| fwapg_channel_width.md:40 | fresh's SQL equals fwapg's formula on `main` on all 11,334 rows; fresh reproduces the current formula | CSV `fresh_equals_fwapg_formula` 11,334, differs 0; script `est_group` against the fwapg SQL (the +1 is inside `ln()` instead of the CTE: equivalent) | holds |
| fwapg_channel_width.md:41 | why 70% are not exact is unmeasured; drift or a build-time formula would both produce it; the build's SQL and inputs are unavailable | 1 − 3,445 / 11,337 = 69.6%; line 20 (no fwapg commit recorded, no `channel_width_modelled` table) | holds |
| habitat-pipeline.Rmd:35 | the database was built by fwapg from the FWA streams, lakes … | the data script's tables (see :36-37) | part of finding 3 |
| habitat-pipeline.Rmd:36 | … and wetlands [streams; lakes; wetlands] | bib: Atlasa = Stream Network, Atlas = Lakes, Atlasc = Wetlands (keys resolve); `data-raw/vignette_habitat_pipeline.R:76` also builds the AOI with `frs_watershed_at_measure()` → `fwa_watershedatmeasure()`, which reads `fwa_watersheds_poly`, `fwa_basins_poly`, `fwa_assessment_watersheds_poly` and others | **FALSE** as a list of the FWA data the vignette uses (finding 3) |
| habitat-pipeline.Rmd:37 | citation keys continued; "R orchestrates SQL" | same | covered by finding 3 |

Total: 22 of 22 lines, one row each.
- Holds: 17.
- FALSE: 5 lines in 3 findings: channel_width_check.R:171; fwapg_channel_width.md:38 (only its "all but 1" half); habitat-pipeline.Rmd:35-37.
- Rows with no claim: none.

**Task 3, the cut claim.** `git grep -n -i -e drift -e snapshot -e "own inputs" -- research/ R/ README.md NEWS.md vignettes/ 'data-raw/*.R'` returns 20 hits. 19 are unrelated:
- code drift (`NEWS.md`:110 and 545; `R/frs_habitat_classify.R`:216; `R/frs_network_features.R`:325; `R/utils.R`:92, 1402 and 1703; `data-raw/network_features_answer_pairs.R`:13);
- the drift package (`NEWS.md`:662; `README.md`:120 and 132; `vignettes/habitat-pipeline.Rmd`:344);
- fish drifting downstream (`R/frs_cluster.R`:92);
- a DB snapshot or drift guard (`data-raw/point_snap_tie_sweep.R`:167, 171, 198, 202 and 203; `data-raw/vignette_habitat_pipeline.R`:97; `research/id_segment_identity.md`:173).

The 20th hit is `research/fwapg_channel_width.md:41`, which names input drift as one of two unmeasured possibilities, not as the explanation. No copy of "drift / snapshot explains the stored-width gap" or "exact on fwapg's own inputs" survives outside `planning/`.

## Findings

- **[severity: fragile]** data-raw/channel_width_check.R:171: "a segment with no lut area of its own … still differs from the group max (which has one)." In BULK, four MODELLED segments have no lut area. Only one of them, `linear_feature_id` 17093617, sits in a pair that has a group max (231,163 ha). The other three are 17094384, 17046403 and 17046241. Each is the only MODELLED segment of its code pair, and `area_group` is NULL in all three, because `grp` INNER JOINs `fwa_watersheds_upstream_area` and no segment of those pairs has a lut area. Those three pairs are the `n_area = 0` pairs. Their own area and their group area are both NULL, so they do not differ. That is also why the CSV reads `group_rows_with_inputs` 11,334 and `modelled_rows` 11,337. The comment states a pair's NULL case as if it were a segment's: one axis over from round 4's finding 2. A correct form: "a segment with no lut area of its own is not counted here; where another segment of its pair has one, its own area differs from the group max".
  - **Rule:** Zero-length, empty, and unset are three different things

- **[severity: fragile]** research/fwapg_channel_width.md:38: "the MODELLED segments of a code pair have one distinct upstream area in all but 1 of 8,529 pairs (a segment with no lut area is not counted)." The producer, `code_pairs_lut_area_varies` = 1, counts only `n_area > 1`, and the sentence reads its complement as `n_area = 1`. On the same database the distribution is:
  - 8,525 pairs with one area;
  - 3 pairs with none;
  - 1 pair with two.

  So "one distinct area" holds in all but 4 of 8,529. The parenthetical, which is the accepted NULL-handling fix, makes the three zero pairs more visible, not less: once their only segment is not counted, they have no area at all. This is the same reading of a `> 1` count as `= 1` that line 171 of the script makes. A correct form: "more than one distinct upstream area in only 1 of 8,529 pairs (a segment with no lut area is not counted; 3 pairs have none)". The CSV does not record the zero-pair count, so the script would need to emit `n_area = 0` for the file to cite it from its producer.
  - **Rule:** Zero-length, empty, and unset are three different things

- **[severity: fragile]** vignettes/habitat-pipeline.Rmd:35-37: "a PostgreSQL database built by fwapg from the BC Freshwater Atlas streams, lakes and wetlands [streams; lakes; wetlands]." The list was taken from round 4's finding 4, which named the lakes and wetlands polygons at `vignette_habitat_pipeline.R:175, 200-216`, and not from the vignette's data script as a whole. That script's AOI comes from `frs_watershed_at_measure()` (line 76; the vignette shows the call at Rmd:83-88). It calls fwapg's `fwa_watershedatmeasure()`, which reads `fwa_watersheds_poly`, `fwa_basins_poly`, `fwa_assessment_watersheds_poly`, `fwa_watershed_groups_poly` and others. That AOI is drawn on every map (Rmd:122, 160, 230, 312). So the vignette uses the Freshwater Atlas watersheds data and cites nothing for it, and the sentence presents three layers as the database's FWA sources. The same gap leaves `NEWS.md:6` ("the vignettes cite … the Freshwater Atlas layers") false for all three vignettes, not only this one:
  - fwa-network-query.Rmd:42 and subbasin-query.Rmd:56 also call `frs_watershed_at_measure()`;
  - subbasin-query.Rmd:121-123 also reads `fwa_watershed_groups_poly`;
  - `vignettes/references.bib` has no Freshwater Atlas watersheds entry.

  Either add the FWA Watersheds entry (and cite it in all three vignettes) or reword the sentence so that it does not read as a complete list ("built by fwapg from the BC Freshwater Atlas, including its streams, lakes and wetlands").
  - **Rule:** none (writing.md, "Name, link and cite the software": "data to its publisher". It is not in the code-check family.)

## Closing enumeration (session, after round 5's fixes)

Round 5's three findings hit sentences already reworded once (the lut-area count, twice; the vignette data-citation claim, twice), so each was cut back to what its producer says rather than reworded again. The lines those cuts changed, each against its producer:

| line | claim | producer | verdict |
|---|---|---|---|
| NEWS.md:6 | vignettes cite fwapg, bcfishpass, FWA layers, fish observation and road data, R packages | `grep -l "@<key>" vignettes/*.Rmd`: each key cited in at least one vignette | holds |
| data-raw/channel_width_check.R:169-170 | counts code pairs with more than one distinct lut area; `count(DISTINCT)` ignores NULL | the query below it (`n_area > 1`), SQL semantics | holds |
| vignettes/habitat-pipeline.Rmd:35-37 | fwapg builds the database from the BC Freshwater Atlas, three layer keys cited | fwapg loads FWA; no completeness claim | holds |
| research/fwapg_channel_width.md (old :38) | removed | none | no claim |

Nothing in the four lines sits above its source. With round 4's enumeration of all 321 added prose and comment lines and round 5's of the 22 fix lines, the candidate set is closed.
