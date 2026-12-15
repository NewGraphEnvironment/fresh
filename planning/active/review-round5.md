# Review round 5: enumeration over the final tree (#379)

## Checklist read

- `index`: all 1,234 lines read (infra, R, shell, spatial and general indexes); no heading in the shell, spatial or infra indexes names anything this diff uses.
- `diff` and `changed` (the final vignette): read in full.
- `code-check.md`: "A guard's scope, escape hatches, and remedies" and "A proxy is not the property" read in full (with the quantifier and "enumerate every claim a diff makes" passages); other headings (mechanisms list) by index only, none beyond the two applicable.
- `code-check-r.md`: headings read by index (about 190, none read in full beyond what the diff touches: "A duplicate knitr chunk label fails the build", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`nzchar(NA)` is TRUE": none applies, the chunk labels are unique, no new top-level directory, the bundle is read through `system.file()`, no NA-blind non-empty test). The rest not read.
- `code-check-spatial.md`, `code-check-shell.md`, `code-check-infra.md`: headings read by index only; none applies (`st_length` on a projected `sfc_LINESTRING`, CRS 3005, is metres; no shell, infra or new spatial op in the diff).
- Source read for the claims: `R/frs_habitat.R` (`.frs_bucket_connected`), `data-raw/vignette_subbasin_query.R`, `data-raw/vignette_shared.R` (`vignette_habitat_run`), `inst/extdata/parameters_habitat_rules.yaml` (CO block), `inst/extdata/falls.csv`, `vignettes/fwa-network-query.Rmd`, `planning/active/findings.md`.
- Measurements: new bundle and old bundle (`git show origin/main:inst/extdata/subbasin_data.rds`) read with R, scratch output under the session scratchpad `r5/`; the vignette installed into a scratch library and rendered from a scratch copy: it knits with no error or warning, and the rendered paragraph, inline line and caption read as in the table below.

index, diff and changed files read from file.

## Enumeration

Set 1: every sentence, comment line, inline expression, `stopifnot()` and caption phrase the branch wrote or changed in `vignettes/subbasin-query.Rmd` (whole branch diff, final tree). 27 members.

| # | claim (line) | evidence | verdict |
|---|---|---|---|
| 1 | "classification with the habitat rules it bundles" (48), no version | bundle built by the script, which loads the source tree and passes no rules file (script header and `frs_habitat()` call); `git log -1 origin/main -- parameters_habitat_rules.yaml` is Phase 4's check, not re-run here | true as written |
| 2 | "barrier_ind = TRUE, the only falls the bundled table holds" (49, unchanged context) | `falls.csv`: 3,294 rows, all `TRUE` | true |
| 3 | "Lake rearing counts only where coho spawning lies within 10 km of the lake along the network" (55) | CO `L` rule: `requires_connected: spawning`, `connected_distance_max: 10000.0` | true (necessary condition) |
| 4 | "`frs_habitat()` reads that spawning only among the segments it classifies" (56) | `.frs_bucket_connected()` doc and body: spawning outside `table` does not connect, and every read is of `table` and the habitat table | true |
| 5 | "Here those are the stream segments between the two points" (57) | `vignette_habitat_run()` passes `linear_feature_id IN (<result$streams ids>)` as `aoi`; 2,167 streams | true |
| 6 | "a lake whose connecting spawning lay outside them would lose its lake rearing" (57-58) | same function: subtractive clear when no connection among `table` | true |
| 7 | "None does: classifying the whole Bulkley River watershed group instead gives the same habitat on every stream shown" (58-59) | `findings.md` Phase 2: 0 of 2,167 streams differ on rows, length and the four flags (max 0 m). Not reproducible at knit time (needs the database); recorded measurement | true on the record; not pinnable in the vignette |
| 8 | comment lines 112-113: "`result$habitat` has one row per piece, and a stream segment (`linear_feature_id`) can hold more than one" | 3,262 rows over 2,167 `linear_feature_id`s; 564 streams hold more than one row (max 11); rows are an inner join on `id_segment` | true |
| 9 | `stopifnot(!anyNA(lfid), setequal(hab lfids, streams lfids), anyDuplicated(streams lfids) == 0)` | all three hold now; each can fail (an NA, a differing set, a duplicate); `setequal` and `anyDuplicated` cannot pass on NA or on an empty set | pin can fail |
| 10 | `n_hab` = distinct `linear_feature_id` with a classed row | 499 (539 classed rows over 499 streams) | true |
| 11 | comment 125-126: "A piece both rearing and lake rearing is classed as rearing, so the lake rearing class holds only the lake pieces that fail the rearing rule" | script derives `habitat_type` with Spawning, then Rearing, then Lake rearing; the class has 10 rows and `lake_only` has 10, `identical()` TRUE | true by construction and by measurement |
| 12 | `stopifnot(any(both), all(habitat_type[both] == "Rearing"), any(lake_only), all(habitat_type[lake_only] == "Lake rearing"))` | both = 110, lake_only = 10, both nonempty; mutation (one `both` piece set to "Spawning" or NA) makes it fail; empty sets fail on `any()` | pin can fail. It checks lake_only inside the class, not the converse, which the script's derivation gives (see note after the table) |
| 13 | "`2167` stream segments" (inline) | `nrow(result$streams)` = 2,167, unique `linear_feature_id` | true |
| 14 | "`499` of them with coho habitat" | measured 499 | true |
| 15 | "89 lakes, 323 wetlands, 341 crossings, 4 barrier falls" | all measured equal | true |
| 16 | "27 coho observations (117 total fish observations)" | 27 of 117 (old bundle 8 of 102) | true |
| 17 | "178 road segments, 19 forest service road segments, 10 railway segments clipped to the subbasin" | highways + roads_other = 178; fsr 19; railway 10 | true |
| 18 | "`frs_habitat()` splits each stream segment at gradient and access breaks, into 3262 pieces here" (140-141) | 3,262 rows; only 564 of 2,167 streams hold more than one piece, 1,603 hold one | **FALSE as worded: "each stream segment" (see Findings 1)** |
| 19 | "gives each piece at most one class" (141) | `habitat_type` is one column; 2,723 of 3,262 pieces carry none; fixed in round 4 | true |
| 20 | "A piece that is both rearing and lake rearing is classed, and drawn, as rearing" (141-142) | both = 110, all "Rearing" (pinned); `co_habitat` is drawn on `habitat_type` | true |
| 21 | "the lake rearing class holds only the 10 pieces" | 10 | true |
| 22 | "(0.5 km of the 199.7 km of classed habitat)" | `km()` = 0.5 and 199.7 (CRS 3005, metres); findings.md 0.5 | true |
| 23 | "that do not also meet the rearing rule" | lake_only = lake flag and not rearing | true |
| 24 | "and is barely visible on the map" | 0.5 km of 199.7 km; judgement | true |
| 25 | comment line 151 "# Coho habitat as one class per piece" | 2,723 of 3,262 pieces have no class | **unit right, quantifier the same defect as round 4 (see Findings 2)** |
| 26 | caption: "lake rearing (green, only where a lake piece does not also meet the rearing rule)" | as 20-23; 0 pieces spawning and lake rearing without rearing | true |
| 27 | order of evaluation: `hab`, `n_hab`, `both`, `lake_only` and `km` are defined in the `data` chunk, before the inline lines and the plot chunk that use them; `st_length` needs sf, attached in the same chunk; the knit from a scratch install ran clean | rendered | true |

Note on 12: the prose claim "holds only" is "class is inside lake_only"; the pin checks "lake_only is inside class". The two sets are equal now (`identical()` TRUE) and equal by the script's derivation; a differently built bundle with another piece in the class would still print 10. Not a finding at this tree.

Set 2: copies of each changed fact elsewhere (README.md, `vignettes/`, `man/`, `NEWS.md`). 6 facts.

| fact | copies found | still true? |
|---|---|---|
| rules the bundle was classified on ("up to 0.60.1", "bundled up to", "0.60") | `NEWS.md` line 3 and line 9 only (README.md, man/ and the other vignettes have none; `grep -rn "0\.60\|bundled up to" vignettes/` finds nothing) | known, left to the merge step; confirmed these are the only two |
| habitat class sizes (74 lake rows, 193 rearing, 2,725 none, 37.4 km) | none outside `planning/active/findings.md`, `task_plan.md` (baseline readings, labelled as the old bundle) | true as labelled |
| fish observation set (102 total, 8 coho) | `NEWS.md` line 495 has "102 / 102" about an unrelated BULK PSCIS check; no other | unrelated, true |
| "piece" as the unit for habitat rows | `vignettes/fwa-network-query.Rmd` lines 110 and 113 ("pieces", "A piece that is both rearing and lake rearing is counted once, as rearing"); its line 109 "splits them at gradient and access breaks" has no "each". `man/frs_habitat.Rd` and `man/frs_habitat_classify.Rd` say "one row per segment x species" (the working table's rows, a different and long-standing wording). `data-raw/vignette_subbasin_query.R` line 178 says "Habitat as one class per segment for mapping" (script not edited on this branch) | the sibling vignette is true and consistent; the two man lines and the script comment are not part of this diff; the script comment keeps the old unit word and "one class" quantifier, noted only |
| the 10 km rule | `fwa-network-query.Rmd` line 71 ("Lake and wetland rearing count only where ... 10 km"), `habitat-pipeline.Rmd` lines 105, 229-231 (walkthrough's own area rule, says it differs); `NEWS.md` lines 3 and 8 | true, consistent with the CO rules (W and L both 10,000 m) |
| counts "2167 segments" | `R/frs_extract.R` line 43 and `man/frs_extract.Rd` line 64 ("2167 segments in this subbasin") | true (2,167 streams; unchanged by the rebuild) |

Sizes: set 1 has 27 members (2 false or unsafe wording, 25 true); set 2 has 6 facts, with the NEWS lines 3 and 9 the only stale copies of the rules fact, as known.

Private-fact scan of `planning/active/*.md` (committed): no host, port, tunnel, database name, user, credential or private-repo link in any file. `task_plan.md` lines 19 and 21 and `findings.md` lines 11 and 13 name the two databases only as the "first database" and "layers database" (and the local fwapg built from `docker/`, a public setup); `task_plan.md` line 19 says connection details live in the maintainer's local notes, without a value. `review-plan.md` line 30 and `review-round1.md` line 21 only say none is present. The bundle's string columns hold none of `localhost`, `password`, `@`, a port or a tailnet name.

## Findings

- **[severity: bug]** `vignettes/subbasin-query.Rmd:140-141` — "`frs_habitat()` splits each stream segment at gradient and access breaks, into N pieces here". The bundle holds 2,167 stream segments and 3,262 pieces, but only 564 streams hold more than one piece and 1,603 hold exactly one, so most segments are not split. "each" is a universal quantifier over the 2,167 and is false for 74% of them. The sibling vignette (`fwa-network-query.Rmd:109`) says "splits them at gradient and access breaks", with no "each". Same family as round 4's "gives every piece one class": a quantifier written without checking its population. A wording true for all members: "splits the stream segments that gradient or access breaks cross, into N pieces here" (or drop "each").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (the quantifier sweep: "universal quantifier" among the six ways a restatement names its population)

- **[severity: fragile]** `vignettes/subbasin-query.Rmd:151` — the comment "# Coho habitat as one class per piece" repeats round 4's defect in a copy the round-4 fix did not reach: 2,723 of 3,262 pieces carry no class. The prose at 141 was corrected to "at most one class"; the comment kept "one class per piece". It is a code comment, not shipped prose, and nothing reads it, so it cannot mislead a reader of the page; it can mislead the next editor. Fix: "# Coho habitat classes, at most one per piece". (The unedited script has the same wording with the old unit, `data-raw/vignette_subbasin_query.R:178`; the script is not on this branch's list, so noted only.)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (restatement of one fact in several places; sweep every copy)

## Triage (session)

- Bug, "splits each stream segment ... into 3262 pieces": real, and inside round 4's fix again (the same quantifier mechanism; 564 of 2,167 stream segments hold more than one piece). The sentence had been worded twice and found short twice, so it is cut back to the verified claims: "splits the stream segments at gradient and access breaks, which gives 3262 pieces here", with no "each" and no per-piece class count.
- Fragile, the comment "one class per piece": reworded to "class of each piece".
- Noted, one-directional lake pin: tightened to `identical(lake_only, hab$habitat_type %in% "Lake rearing")`, which holds both ways.
- The unedited script's own comment at data-raw/vignette_subbasin_query.R:178 keeps the old wording; the plan leaves the script untouched, so it stays.
