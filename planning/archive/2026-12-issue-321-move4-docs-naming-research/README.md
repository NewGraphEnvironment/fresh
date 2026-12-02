## Outcome

Backlog move 4 (#321) brought fresh's front door and two research files back in line with the code, with no function changes. The README and DESCRIPTION open with what fresh does and why it matters for conservation and restoration planning, drop a removed function and a stale roadmap, and point at link's current site (#303, #255); `_pkgdown.yml` indexes all 50 exports. The three vignettes cite their software and data from one `references.bib`, and their `\@ref()` cross-references are prose the website renders (#11). Two audit scripts were renamed noun-first (#299) and `data-raw/pipeline_wsg.R` requires a watershed group (#227). The waterbody-key and channel-width research files were re-measured by two committed scripts (#316, #317), which corrected several of their own figures. The branch review took five rounds; what kept recurring was a quantified sentence (a count, a list, "every" or "both") written from an earlier restatement rather than from the code or data that defines it, including inside the review's own fixes. It ended by enumerating every added prose and comment line against its producer, and three sentences that failed twice were cut rather than reworded.

## Measurement

Local fwapg, 2026-12-02; the research files carry the full tables: `research/fwa_waterbody_key_polygons.md`, `research/fwapg_channel_width.md`.

- Waterbody keys: wetlands 375,178 polygons on 333,526 keys, 19,510 keys with more than one polygon, 6,730 straddling 1 ha; lakes 9 multi-polygon keys; manmade none. Wetland and lake key counts matched the 2026-10-07 figures, and a manmade row was added (#250).
- Channel width, Bulkley group (`BULK`): 11,337 stored MODELLED rows; with fwapg's group-max area 3,445 exact and 10,649 (94%) within 5%; fresh's SQL equals fwapg's current formula on all 11,334 rows with inputs. Province-wide 366,377 of 4,907,441 segments (7.5%) have no inputs.
- Wrong turns kept: #234's per-segment "141 exact / 1,164 within 5%" did not reproduce under either definition measured (lut 3,445 / 10,648; midpoint polygon 3,239 / 10,025). The plan assumed #324 had rebuilt the live database; it had built a second instance. #234's "exact on fwapg's own inputs" turned out to be a formula-against-formula check, so why 70% of stored values are not exact remains unmeasured, and the research file now says so.

## Evidence

`data-raw/logs/channel_width_317/*`, `data-raw/logs/waterbody_key_polygons_316/*`, produced by `data-raw/channel_width_check.R` and `data-raw/waterbody_key_polygons_check.R`. The review rounds and their enumerations: `review-round*.md`, `review-verdict.md` in this directory.

## Owed

- GitHub About text (`gh repo edit --description`) set to match the merged README opening and DESCRIPTION

Closed by: the pull request for branch 321-backlog-move-4-docs-naming-and-research
