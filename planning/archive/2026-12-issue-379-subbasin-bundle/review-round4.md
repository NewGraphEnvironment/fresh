# Review round 4 (the round-3 fix, commit b46c8094)

## Checklist read
- index, diff and changed files read from file.
- code-check-r.md: by heading; read in full the sections on a duplicate knitr chunk label, `tolerance`/pins in testthat (n/a), `summarise()`/`mutate()` evaluation order, `paste()` zero-length, `nzchar(NA)`, and "Moving prose into a code chunk hides it from tools that scan the document"; the remaining headings (about 190) were not opened because the diff uses no tool or shape they name.
- code-check-spatial.md: by heading; read "`summarise()` on a grouped `sf`", "A shift measured on one grid...", and the terra/sf length and CRS entries relevant to `st_length`; the other headings (about 95) not opened (no terra, GDAL, QGIS, FWA geometry code in the diff).
- code-check-shell.md: index only; no shell code in the diff, no section opened.
- code-check.md: index plus the prose of the H3s under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "One fact derived twice", "A guard's scope, escape hatches, and remedies"); the stand-alone rules not opened.
- code-check-infra.md: not relevant (infrastructure only), not read.

## What was checked (all against the new bundle, read 2026-12-15)
- `result$habitat`: 3262 rows (pieces, one per `id_segment`), sf, EPSG 3005; 2167 streams; classes Spawning 270, Rearing 259, Lake rearing 10, NA 2723. `both` = 110, all "Rearing"; `lake_only` = 10, all "Lake rearing"; no row is spawning and lake rearing, so the `stopifnot()` pins hold and each can fail (`any()` guards against a vacuous `all()`; an NA in `habitat_type` makes `all()` NA, which `stopifnot()` refuses). Because "Lake rearing" implies lake and not rearing, and the pin makes every `lake_only` row "Lake rearing", the two sets are equal: "the lake rearing class holds only the 10 pieces" is pinned, not just computed.
- `km()`: `st_length` on 3005 geometries, metres, `/1000`: lake only 0.5 km, classed 199.7 km (0.543 + 80.043 + 119.143 by class), both 41.0 km. These agree with the per-metre totals in findings.md (lake rearing 41,547 m = 41.0 + 0.5). Unit is right.
- Chunk order: `library(sf)` is in the same `data` chunk, before `km()` is called; the inline `r` expressions follow the chunk and see `lake_only` and `km`.
- Spawning rows: the derivation in `data-raw/vignette_subbasin_query.R` (lines 178-181) gives Spawning first, then Rearing, then Lake rearing. "Classed, and drawn, as rearing" is true of the bundle (110 pieces; none is also spawning). The plot chunk draws `habitat_type`, so the map and the count use the same column.
- Rendered from a scratch install: "2167 stream segments, 499 of them with coho habitat ... 10 pieces (0.5 km of the 199.7 km of classed habitat)". The caption reads as in the Rmd. The "None does ... same habitat on every stream shown" sentence rests on the per-stream measurement in findings.md (0 of 2,167 streams differ in length or any flag); it is not re-measurable without a database and nothing in the diff contradicts it.

## Findings
- **[severity: bug]** vignettes/subbasin-query.Rmd:140-141 — "`frs_habitat()` splits each stream segment at gradient and access breaks and gives every piece one class" is false against the bundle: 2723 of the 3262 pieces have no class (`habitat_type` is NA; only 539 are Spawning, Rearing or Lake rearing). The `stopifnot()` pins cover only the collision case (rearing with lake rearing), not coverage, so nothing fails when the quantifier is wrong. It reads true to a reader because the next sentence only discusses the collision. Say "at most one class" (or "one class where it has habitat").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a quantifier, "every", checked against the population it names)
- **[severity: readability]** [readability] vignettes/subbasin-query.Rmd:124-125, 147 (and 150) — the unit the fix defined, "piece", is used only in the new paragraph (lines 140-144). The figure caption still says "only where a lake segment does not also meet the rearing rule", and the visible code comments (lines 124-125 "A segment both rearing and lake rearing ... lake segments that fail", line 150 "one class per segment") say "segment" for the same rows, while the prose at lines 57, 133 and 138 uses "segment" for FWA stream segments (2167) and road segments. So the caption, which is what a reader meets beside the map, still names the 3262-row unit "segment" after round 3 changed it to "piece". The total number of pieces (3262) is never given, so "10 pieces" is sized only by its kilometres. Use "piece" in the caption (and the comments the rendered page echoes) or state the piece count once where the term is introduced.
  - **Rule:** none

Mechanism shared by both: a word chosen to be exact ("every", "piece") was fixed in one paragraph and not checked against the other places it applies (the caption and comments) or against the full population (pieces with no class).

## Triage (session)

- Bug, "gives every piece one class": real, and inside the previous round's fix. 2,723 of 3,262 pieces have no class. Fixed: "gives each piece at most one class", with the piece total stated inline.
- Readability, the unit "piece" only in the new paragraph: fixed. The caption, the two code comments that named the rows, and the data-chunk comment now say piece; "stream segment" stays the FWA unit.
- Shared mechanism: a quantifier or unit word fixed in one place and not checked against the rest of its population. Enumerated for round 5: every claim the vignette diff wrote or changed (13), plus each copy elsewhere of a fact it changed.
