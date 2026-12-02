# Code-check round 3: branch 321-backlog-move-4-docs-naming-and-research vs origin/main (merge-base 749e141)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped). "Documentation Staleness" from its index line. The other headings under "Rules that stand alone", Security and Spreadsheets were not read in full (about 20); none applies to a docs and read-only-script diff beyond the public-repo scan below.
- code-check-r.md: read "`data.frame()` recycles a scalar against a zero-length column", "`paste()` with a zero-length argument returns length ONE, not zero", "A `data-raw/` script must load the source tree, not the installed package", "`on.exit()` at a script's top level never fires", "A database driver's value is not a base R type — and it fails twice", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`R CMD build` ships every top-level directory not in `.Rbuildignore`". About 150 headings not read in full.
- code-check-spatial.md: index lines only for the FWA rules ("FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"); about 125 headings not read.
- code-check-shell.md: no heading read in full; the diff has no shell code.
- index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2

Every earlier finding is one shape: a sentence was written from the nearest restatement of a fact (the issue's wording, #234's archive, the plan, the old research text, or the one arm of the code the author was looking at) and checked against that restatement, not against the producer that defines the population the sentence quantifies over. "Every segment" came from the issue, not from `frs_channel_width()`'s input guard; "about 10% for own area" from #234's text, not the new CSV; "same polygon" from the author's model, not from what `code_pairs_lut_area_varies` counts; "both readers" from the two predicate builders, not from every caller of `.frs_rule_ha_min()`. Round 2's own fix repeats it one level down: it describes the connected-spawning pass by its Phase 2 cluster gate alone (finding 1 below). The places this mechanism reaches are every sentence that states a count, a member list, or "every / all / both / each / only" over code, data or a third party's SQL. Each one this diff wrote or changed is listed under "Claims enumerated" with the source it was checked against.

## Findings

- **[severity: fragile]** research/fwa_waterbody_key_polygons.md:18: "The waterbody-connected spawning pass (`.frs_connected_waterbody()`) tests polygons, not keys … On a straddling key, a cluster beside the small polygon gets no credit although the rule admits the key." That describes one arm of the pass: Phase 2's cluster gate with `lake_adjacent = TRUE` (R/frs_habitat.R:1907-1939). The pass has three phases. Phase 1 (R/frs_habitat.R:1855-1874) credits spawning on the downstream trace from each rearing waterbody's outlet, with origins taken per `waterbody_key` of the rearing segments, which the key-level floor already admitted. It applies no polygon test. Phase 3 (R/frs_habitat.R:1966-2003) promotes segments on that same trace. With `lake_adjacent = FALSE` (R/frs_habitat.R:1940-1945), Phase 2 credits every spawn-upstream segment with no polygon test at all. So "tests polygons, not keys" is false of the pass, and "gets no credit" is false for a cluster that lies on the outlet trace or runs under `lake_adjacent: false`. This is round 2's fix, and it carries round 2's defect (describing the area-floor readers by a subset) into the description of one reader. Scope the sentence to "its upstream cluster gate (Phase 2, under the default `lake_adjacent: true`)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/fwa_waterbody_key_polygons.md:15 and data-raw/waterbody_key_polygons_check.R:6-7: both list the tables a `waterbody_type` rule reads as "W = wetlands, L = lakes and manmade waterbodies". The rule loader accepts `L`, `R` and `W` (R/frs_params.R:300), and `.frs_waterbody_tables("R")` is `whse_basemapping.fwa_rivers_poly` (R/utils.R:312). `.frs_rule_to_sql()` reads that table for an R rule (R/utils.R:423-431). So the script's header, "Covers the polygon tables a `waterbody_type` rule reads", is false: rivers polygons are not measured. The research sentence presents the same incomplete list as the whole set. The two floor-bearing types are what both texts mean, because `.frs_rule_ha_min()` returns NULL for R (R/utils.R:645-653). They should say that ("the tables of the two types that carry an area floor") rather than enumerate the types.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/fwapg_channel_width.md:40: "fresh's SQL … and fwapg's formula as `channel_width_modelled.sql` writes it give the same width on all 11,334 rows … So the 70% of stored values that are not exact come from inputs other than today's, not from the formula." The comparison it cites runs two copies of today's formula on today's inputs (`fresh_equals_fwapg_formula`, data-raw/channel_width_check.R:121, 132). It says fresh's SQL matches fwapg's current text. It cannot say why the stored values differ. A formula or aggregation at build time that differs from fwapg `main` today would leave this count at 11,334 too, and the file itself says the database records no fwapg commit (line 20). The measurement that did discriminate, "On fwapg's own inputs the formula is exact on every row" (2026-10-07, against `fwapg.channel_width_modelled`), was deleted by this branch. The plan said to keep that claim dated 2026-10-07 where the table is missing (task_plan.md, #317 bullet). So the "So …" now rests on a check that cannot tell input drift from a formula change. Restore the dated 2026-10-07 sentence as the basis, and present the fresh-vs-fwapg comparison as what it is: fresh reproduces fwapg's current formula.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/fwapg_channel_width.md:19: "`channel_width_modelled.sql` computes `fwapg.channel_width_modelled` for every `wscode_ltree` / `localcode_ltree` pair with a local code." fwapg's SQL (extras/channel_width/sql/channel_width_modelled.sql, read on fwapg's local `main`) adds two conditions:
  - It LEFT JOINs the lut and then INNER JOINs `fwa_watersheds_upstream_area`, so a pair needs at least one segment with a lut row.
  - It INNER JOINs `fwa_stream_networks_mean_annual_precip`, so a pair needs a precipitation row.

  The groups are also per `watershed_group_code`. A pair lacking either input gets no MODELLED row. This is the population the "Segments with no inputs" section of the same file is about. The sentence's point (the regression is not order-limited) holds; its "every" does not. Name the input requirement, or drop the quantifier.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** README.md:16: "**Run many watershed groups**, or any area of interest, with parallel workers." `frs_habitat()` documents `workers` as "Only used in WSG mode" (R/frs_habitat.R:149-150). In custom-AOI mode it builds exactly one job (R/frs_habitat.R:371-373), and `mirai_map()` over one job runs one worker. Parallelism is across jobs, i.e. across watershed groups, so an area of interest alone gets none. The natural reading of the sentence (parallel workers for either) contradicts the function's own docs. A minimal fix: "Run many watershed groups with parallel workers, or any area of interest."
  - **Rule:** none (readme.md, "Check each claim against the code path a run takes", governs; it is not in the code-check family)

- **[severity: fragile]** data-raw/channel_width_check.R:10: the parity section's header says "two ways of taking the area:" and then lists three (`own`, `mid`, `group`). Those are exactly the three rows of the research table the script produces. The comment's count is wrong against the code directly below it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/channel_width_check.R:227-229: `transform(exc, unit = "n")` and `long()` build a data frame from a scalar plus the columns of `exc`. The script takes any four-letter group as `[WSG]`. For a group with no placeholder or unmapped segments, `exc` has zero rows, and both calls fail with "arguments imply differing number of rows". I reproduced both errors on zero-row frames shaped like `exc`. The failure comes after every query has run (with a 30-minute statement timeout) and before `summary.csv` is written. I could not tell whether any group has zero such segments without a live query. On the committed `BULK` run there are 2,426. Return early with a zero-row frame when `nrow(exc) == 0`.
  - **Rule:** code-check-r.md "`data.frame()` recycles a scalar against a zero-length column"

## Claims enumerated (each checked against its producer)

Held:

- **DESCRIPTION / README opening and capability bullets:**
  - segmenting and gradient barriers: `frs_break_find()`;
  - classify by cw or mad per group: `params_method`, R/frs_habitat.R:144-148;
  - lake/wetland rearing by polygon area, with `requires_connected: spawning`;
  - channel width: the "Fill missing channel widths" bullet makes no "every" claim, and its stay-empty sentence matches R/frs_channel_width.R:8-9;
  - snap in one query;
  - aggregate and join;
  - fetch and delineate.
- **README primitives and wrappers:** every named function is in NAMESPACE; `wetland_rearing` is in `frs_habitat_classify()`'s INSERT (R/frs_habitat_classify.R:484).
- **README link section:**
  - `lnk_pipeline_break()` builds the remaining break-source tables and applies them;
  - `lnk_pipeline_run()` chains the phases for one watershed group (link `origin/main` f0b02ad7).
- **`_pkgdown.yml`:** all 50 exports are listed, and every listed topic has an Rd.
- **NEWS:**
  - "no function changes" (the R/ diff is one roxygen sentence);
  - the 0.53.0 and 0.54.0 cites of the old script names (NEWS.md:106 and :85);
  - "prints its usage and exits" (`stop()` before `devtools::load_all()`);
  - the vignettes cite the packages their chunks call: fresh, sf and gq in fwa-network-query; fresh, sf and knitr in habitat-pipeline; fresh, sf, gq and tmap in subbasin-query, whose `grid` is base. Every `[@key]` resolves, and there is no `@ref` left in any `.Rmd`.
- **R/frs_channel_width.R roxygen:** 94% = 10,649 / 11,334.
- **research/fwa_waterbody_key_polygons.md:**
  - every count in the table and the no-NULL-key sentence match the CSV;
  - "three places" matches R/utils.R:425, R/frs_habitat_predicates.R:295 and R/frs_habitat.R:1302, and the frs_params.R hits are comments;
  - "one subquery per table" matches the `UNION ALL` of per-table SELECTs.
- **research/fwapg_channel_width.md:**
  - the source total;
  - order 1: 1,139 + 17,118 = 18,257, and there are no `none` rows in orders 2-8;
  - 11,337 / 11,334;
  - all three parity rows, and 94%;
  - 70% = 1 − 3,445 / 11,334;
  - 366,377 / 4,907,441 = 7.5%;
  - 15,830 / 15,831;
  - the edge-type counts and km. In-waterbody rows are 2,203 of 2,426, so "mostly" holds.
  - the VCA crossings (189.5, 64.9, 15.5 and 5.2 ha; second crossing 0.038 to 0.52 ha);
  - the group-max CTE and coefficients in the script against fwapg's `channel_width_modelled.sql`. fwapg adds 1 inside its CTE, and the script adds it inside `ln()`, so the two are equivalent.
- **Vignettes:**
  - `frs_network(clip =)` exists and calls `frs_clip()`, and subbasin-query does not pass it, so "leaves them whole" holds;
  - `lnk_rules_build()` (round 2).
- **data-raw/pipeline_wsg.R comments** match the code.
- **Public-repo scan of added lines:** no port, host label, home path or env-file value.

index, diff and changed files read from file
