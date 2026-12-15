# Review round 2 (branch 379-backlog-move-16-the-subbasin-query-bundl)

## Checklist read

- code-check-infra.md: not read; the diff touches no infrastructure.
- code-check-r.md: not read by heading beyond the index lines; none of the shapes the diff uses (knitr chunks, `stopifnot`, `unique`/`setequal` on `integer64`) needed more than round 1 had read. I ran the changed chunk's code against the new bundle to check the `integer64` set operations rather than reading the rules.
- code-check-shell.md: not read; the diff has no shell code.
- code-check-spatial.md: not read beyond the index; the only spatial work was a read-only `sf` intersection of the bundle's lines with its lakes.
- code-check.md: read the prose of three Mechanisms H3s in full ("A proxy is not the property", "One fact derived twice", "Written data outlives the fix") and the opening of "Verification that reads its own output". The other Mechanisms and the standalone rules were not read.
- index, diff and changed files read from file.

## Independent measurements (taken 2026-12-15 from `origin/main`'s old bundle and the branch's new one)

- Streams 2,167 rows, 2,167 distinct `linear_feature_id`, none duplicated; habitat 3,262 rows over the same 2,167 ids. Streams with a habitat class: 499 distinct ids (old 496), 539 rows (old 537). The inline "N stream segments, N of them with coho habitat" is in one unit (parent FWA segment) and true. The habitat table carries no `id_segment` column.
- Habitat rows by class, new: Spawning 270, Rearing 259, Lake rearing 10, none 2,723 (old 270 / 193 / 74 / 2,725). Flags: `lake_rearing` TRUE on 120 rows (110 of them also `rearing`, 10 not); no row is spawning and rearing or spawning and lake rearing. So the `stopifnot()` pins and the caption wording match the derivation in `data-raw/vignette_subbasin_query.R` (spawning, then rearing, then lake rearing).
- Lengths by drawn class (km): Spawning 119.14, Rearing 80.04, Lake rearing 0.54 (old 119.14 / 50.62 / 37.44). Total network 964.72 km, classed 199.73 km. The 110 both-flag rows are 41.0 km.
- Rules: coho `rear` rules for waterbody types W and L in `inst/extdata/parameters_habitat_rules.yaml` carry `requires_connected: spawning` with `connected_distance_max: 10000.0`; `R/frs_habitat.R` documents that the check reads only the classified table's spawning. `vignette_habitat_run()` classifies `linear_feature_id IN (the area's 2,167 ids)`, so "the segments between the two points" is accurate.
- Whole-group claim: `findings.md` records a scratch comparison (0 of 2,167 streams differ on row count, length, `accessible`, `spawning`, `rearing`, `lake_rearing`). No script for it is committed, and it cannot be re-run here (needs databases). It was measured per stream in metres per flag, not per classified segment, and `wetland_rearing` is not among the flags.
- Rest of the vignette read in full: no other prose number, adjective or statement about lake rearing, coho observations (now 27 of 117, was 8 of 102) or the fish observation source contradicts the new bundle. Falls 4 (all barriers), crossings 341, roads 178, forest service roads 19, railway 10 are unchanged and match the text.

## Findings

- **[severity: fragile]** vignettes/subbasin-query.Rmd:58-62 ("None does: classifying the whole Bulkley River watershed group instead gives the same habitat on every segment shown") — the sentence claims the same habitat on every classified segment (3,262 rows), but the only measurement behind it (`planning/active/findings.md`, "Phase 2 measurements") compared per stream (`linear_feature_id`, 2,167) in row count and metres per flag. Identical per-stream row counts and per-flag lengths make a per-segment difference all but impossible, and I found nothing that contradicts the claim, so this is an over-reach in unit, not a measured falsehood. The claim also has no committed producer and no guard in the vignette or script (the group run was a scratch script), so after the next rules-sync rebuild it is silently unverified while the other quoted numbers are pinned by `stopifnot()`. Wording it per stream ("on every stream shown"), or dating it to the rules it was measured on, would make the sentence match the measurement.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: readability]** vignettes/subbasin-query.Rmd:62-65 and the plot chunk — the paragraph says what the lake rearing class holds but not how little: 10 of 539 classed rows and 0.54 km of 199.7 km classed habitat (it was 37.4 km in the old bundle). A reader meeting a "Lake rearing (green)" legend entry on a map where it is barely visible is left to wonder whether the layer is broken. One clause giving the size (it can be an inline value read from the bundle) answers that.
  - **Rule:** none

- **[severity: readability]** vignettes/subbasin-query.Rmd:53-65 — "segment" names two units in one paragraph: "the segments between the two points" are FWA stream segments (2,167, the inline line's unit), while "every segment shown" and "a segment that is both rearing and lake rearing" are classified sub-segments (3,262 rows, the unit the data-chunk comment calls one row per `id_segment`, a column the bundle does not carry). The inline line settles the unit for its own counts but the paragraph above it does not, so a reader cannot tell which count "segment" refers to. Also "counted once, as rearing": the vignette prints no per-class count, so "assigned one class, rearing" is what the text means.
  - **Rule:** none

- **[severity: readability]** vignettes/subbasin-query.Rmd:53-65 — the paragraph opens with "Lake and wetland rearing", but nothing in this vignette shows wetland rearing (the bundle drops that flag and the map has no such class, and the whole-group comparison did not cover it). Its last two sentences, about how a segment is classed once and drawn once, answer a question the figure raises, yet sit several paragraphs before it, after the 10 km rule and ahead of the unrelated note on lakes straddling boundaries. Moving them beside the figure, or opening on the lake case alone, would put each answer next to its question.
  - **Rule:** none

## Triage (session)

- Fragile (per-stream vs per-segment): fixed. The sentence now says "on every stream shown", the unit the group comparison measured; the paragraph opens on lake rearing only, since the bundle carries no wetland flag.
- Readability, size of the lake rearing class: fixed. An inline line next to the figure gives the pieces and km, read from the bundle (`lake_only`, `km()` in the `data` chunk), with a `stopifnot()` that lake-only rows exist and are classed Lake rearing.
- Readability, two units for "segment": fixed. "Stream segments" is the FWA unit; the pieces `frs_habitat()` splits them into are called pieces.
- Readability, the classed-once sentences far from the figure: moved to follow the inline counts, before the figure.
