# Code-check round 3 for #378 (backlog sweep 2026-12-14)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped). No other heading names a tool or shape this diff uses (it changes only `planning/` markdown), so none read beyond the index.
- code-check-shell.md: no headings read (0 apply: nothing that runs is added; the progress.md resume block is standard `/planning-init` output).
- code-check-r.md: no headings read (0 apply: no R code).
- code-check-spatial.md: no headings read (0 apply).
- index, diff and changed files read from file.

## The mechanism, and where it reaches

Round 2's defect was a figure carried from one artifact (#376's body) into another (batch 18) without being re-derived from the artifact that produced it (move 15's archive, `planning/archive/2026-12-issue-374-vignette-bundles/`). Code-check.md files it under "One fact derived twice" (one name carrying two populations) and "Written data outlives the fix" (every copy of a changed figure must be found). Every number, date, version, count and quoted measurement in the new text was checked against its producer, not against the issue or plan text that repeats it:

| claim (where) | producer checked | verdict |
|---|---|---|
| 10 lake-only segments, was 74 (batch 18, #379, #376, findings.md) | archive findings.md table, rows "Lake rearing class" and "segments of the old bundles in the class"; the old bundle's `result$habitat` gives 74 Lake rearing rows | holds |
| 0 of the area's 2,167 segments differ against a whole-group run (batch 18, #376, findings.md: the round 2 fix) | archive table: 2,167 stream segments from `frs_network()`, 0 `linear_feature_id`s differing on four flags; README `## Measurement`; the bundle's `result$streams` has 2,167 rows and `result$habitat` 2,167 distinct `linear_feature_id` | holds; no copy of "3,262" is left in backlog.md, findings.md, #376 or #379 (it survives only in the dated review-round1/round2 records, which are history) |
| a segment both rearing and lake rearing is counted and drawn once, as rearing (batch 18, #379) | `data-raw/vignette_subbasin_query.R:180-181` (`rearing` wins the `ifelse`); merged `vignettes/fwa-network-query.Rmd:114` | holds |
| "bundled up to version 0.60.1" (batch 18) | `vignettes/subbasin-query.Rmd:48-49` | holds |
| the figure caption exists (batch 18) | `vignettes/subbasin-query.Rmd:118` (`fig.cap`, names lake rearing) | holds |
| `LAYERS_PG*` also needs the FWA stream network (batch 18) | script header lines 28-30 | holds |
| as batches 12 and 17 accepted it (batch 18) | batch 12 text ("which is accepted"); batch 17 text | holds |
| 6677dbd is v0.61.0 (Verified paragraph) | round 1, re-confirmed by `git log` | holds |
| PR #377 merged 2026-12-15, closing #374, leaving #372 open (Verified, #374 Closed line, batch 18, #379) | `gh`: merged 2026-12-15T02:40:37Z, closing refs [374]; #374 closed 02:40:38Z completed; #372 open | holds |
| PR #377 edited neither subbasin file | round 1 (PR files) | holds |
| owner's answer at the plan gate, 2026-12-15 | #378's body, "### Answered at the plan gate, 2026-12-15", decision 1 = a | holds |
| 30 open issues | `gh issue list --state open`: 30; frozen set 30 | holds |
| `unplaced`: #376 | `unplaced` over the open set now names only #378 (exempt) | holds |
| fwapg waits both still open | fwapg#36 and fwapg#60 open; #304's body names fwapg#60 | holds |
| link: none changing the default rules | the same search re-run: no open hit now | holds |
| Moves row 16 "(2 issues)", Order row 18 count 2, #379 members table | section members #376, #372; titles in #379's table match both issues' titles | holds |
| #379's body vs batch 18 (gate decision, Touches, Done when) | read side by side | agree |

Parser: `list`, `free`, `lanes` and `unplaced` accept every row (move 16 open, lane B, waits on 15, sonnet, FREE against every open move); `tick 379` on a scratch copy ticks move 16 and batch 18 only.

Private facts: no host, port, tunnel, env file, database name or private repo in the added lines or in #379's body.

Noted, not a finding: "segments" in batch 18 names two grains, the 10 lake-only (habitat rows, of 3,262) and the 2,167 (stream segments by `linear_feature_id`). Both match the archive's own wording and the vignette's vocabulary ("stream segments", "coho habitat segments"), and only the 2,167 comparison is to be printed, so nothing the build writes would mix them.

## Clean

No issues found.
