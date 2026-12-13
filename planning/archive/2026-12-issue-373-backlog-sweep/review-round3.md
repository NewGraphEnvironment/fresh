## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, `|` rows and `<!-- evidence -->` blocks skipped), plus "Documentation Staleness"; the other headings under "Rules that stand alone", Security and Spreadsheets/PDFs not read (none names a tool or shape this diff uses: it changes only Markdown under `planning/`).
- code-check-shell.md: "`gh` CLI" read; the other headings not read (no shell, sed, awk or git code in the diff).
- code-check-r.md: no heading read; the diff has no R code, roxygen, test or `data-raw/` change.
- code-check-spatial.md: no heading read; nothing spatial in the diff.
- index, diff and changed files read from file.

## Mechanism

A plan drafted while PR #348 was open reads three kinds of thing from that moment, and any of them can survive a rewording that only flips "open" to "merged":

1. **Content read from the PR's branch and written as `main`'s.** The rules YAML, the vignette sentences, the roxygen were read on `rules-sync`, which the sync workflow force-pushes weekly, so the merged content can differ from what was read.
2. **State and time bound to the pre-merge moment.** Versions (0.60.1 against 0.61.0), SHAs, dates, open-issue counts, the state of other waits (fwapg, link), the rules-sync workflow's behaviour ("updates PR #348" against "opens a new PR").
3. **Gates and dependencies that only existed while it was open.** A Moves state of `**waiting**` on the PR, a gate cell or umbrella "Decided at the gate" line naming the merge, a Done-when that waits on it, and the old batch 11 claims that the merge itself made stale but the appended sentence might not name.

## Every place it reaches, with a verdict against `origin/main` (e72c8ca, fetched this round)

| place | claim | verdict |
|---|---|---|
| Verified line | 28 open issues | holds: 28 open created before #374 (05:19Z); 29 now, the 29th being #374 itself |
| Verified line | `unplaced` gave #372 | holds; `unplaced` now prints nothing |
| Verified line | 747c7e7 is v0.60.1, e72c8ca is v0.61.0 | holds (DESCRIPTION at each) |
| Verified line | PR #348 merged 2026-12-13T02:56Z | holds (`mergedAt` 02:56:12Z, merge c6f8da3c) |
| Verified line | link has no open issue/PR changing the rules | holds: `parameters_habitat_rules`, `connected_distance_max`, `lake_ha_min` return nothing; `rules.yaml` returns link#598, a new minimal-network bundle's discharge keys, not the `default` bundle the sync copies |
| Verified line | move 13's fwapg wait and #265's wait still open | holds: fwapg#60 (named by #304) OPEN, fwapg#36 OPEN |
| Moves row 15 | state `open: PR #348 merged`, lane B, waits —, sonnet | holds; `list` reads it `open`, `next`/`lanes` treat it as free (FREE with 5, 8, 10, 12, 13, 14); `tick '#374'` on a scratch copy ticks the row and the batch 17 carry line and nothing else |
| Order row 17 | gate —, headless `likely`, why-here | parses (`likely` is a value the parser's own fixture uses); umbrella says "nothing for the owner", consistent |
| batch 11 append | pure append | holds: the new line is the old line plus one sentence, byte for byte |
| batch 11 append | coho's L rule has no area floor, keeps `lake_rearing` only where coho spawning lies within 10 km | holds: CO rear L rule has no `lake_ha_min`, `requires_connected: spawning`, `connected_distance_max: 10000.0` |
| batch 11 append | the section's lake-rearing sentence and the 13.3 / 37.4 km figures describe the rules before #348 | holds: "nothing else" is now false (connectivity), and 37.4 km was the 2 ha rule the YAML carried then; no other batch 11 claim was moved by #348 (SK and KO spawn rules unchanged, the habitat vignette still reads `parameters_fresh.csv` for `access_gradient_max` alone) |
| batch 17 | #348 brought link's rules into the YAML; lake and wetland lose their floor; 1050 / 1150 takes thresholds | holds: old CO had `lake_ha_min: 2.0`, `wetland_ha_min: 0.5`, `thresholds: false` on 1050/1150; main has none of the three |
| batch 17 | #348 added a "bundled up to 0.60.1" sentence to each vignette | holds: fwa-network-query.Rmd and subbasin-query.Rmd, both in #348's merge diff |
| batch 17 | both scripts call `frs_habitat()` through `vignette_shared.R` with no rules file | holds: `vignette_habitat_run()` passes no `params`; called at fwa_network_query.R:49, subbasin_query.R:114 |
| batch 17 | the spawning check reads only the job's streams; the job is limited to the area's segments | holds: `.frs_bucket_connected(conn, table, habitat, ...)` on the job's table; the AOI is `linear_feature_id IN (...)` |
| batch 17 | `vignette_habitat_pipeline.R` calls none of the rebuild's functions | holds: it calls `vignette_points_load`, `vignette_rows_sort`, `vignette_falls_table`, `vignette_points_drop` only |
| batch 17 | every printed count is an inline value from the bundle | holds: no hard-coded count in either vignette's prose |
| batch 17 | the rules-sync workflow opens a new PR at its Thursday 12:00 UTC run | holds: `cron: '0 12 * * THU'`; with #348 merged the next difference opens a new PR, so the post-merge wording is the right one |
| batch 17 | `habitat-pipeline` keeps its own 2 ha rule and says so | holds: Rmd sets `lake_ha_min <- 2` and its Habitat classification text states the YAML's rule differs |
| batch 17 Touches | the two bundles' paths | holds: both exist on main |
| umbrella #374 body | filed after the merge (05:19Z), Done-when "now that PR #348 has merged", no gate for the owner | holds; no leftover "open" or "waiting" wording |
| all added text | private references | none: the only home-relative path is progress.md's resume block (accepted) |

One observation, not a finding: batch 17's "(coho's L rule still feeds `rearing` with no floor, so the rearing count can grow)" names only one direction; the W rule's lost floor also grows it, and the 1050 / 1150 rule's new thresholds can shrink it. The sentence says "can", and the Done-when requires the prose around every count to be re-checked against the new bundle, so the plan cannot rely on it to skip a check.

## Clean
No issues found.
