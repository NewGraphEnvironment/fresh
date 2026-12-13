# Code check, round 2 — Backlog sweep 2026-12-13 (#373)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: every H3 under `## Mechanisms` (14, prose read, table rows skipped); no standalone rule read (the diff is planning markdown only and uses none of their tools or shapes).
- code-check-r.md: 0 headings read (no R, roxygen, testthat or DBI in the diff); all not read.
- code-check-shell.md: 0 headings read (no shell, sed, git or `gh` code in the diff); all not read.
- code-check-spatial.md: 0 headings read (no spatial code in the diff); all not read.
- Index, diff and changed files read from file.

## What was checked (2026-12-13, `origin/main` at e72c8ca, v0.61.0, fetched before reading)

Aimed at what round 1 did not cover.

- **Umbrella #374 against batch 17, the Moves row and the Order row, sentence by sentence.** Title, the "if we do it / never do" pair, the move number, the `(#373)` pointer, the split paragraph, "Why here" ("the rules PR #348 brought", as the Order row), Touches (same seven paths, same drop-if-unedited clause), "Decided at the gate: nothing for the owner" (Order gate `—`), the 10 km choice (same two options as batch 17), the database note, accepted drift from moves 5, 8 and 10, the NEWS line left to `/gh-pr-merge`, and "Done when" (same end state, "now that PR #348 has merged"). The issue table names #372 only, matching "(1 issue)". No contradiction.
- **The new Verified line.** 747c7e7 is v0.60.1 and e72c8ca v0.61.0 (`DESCRIPTION` at each); PR #348 `mergedAt` 2026-12-13T02:56:12Z; 28 open before the umbrella (29 now, the 29th #374); `unplaced` at the park read #372 and the sweep's own #373, and the line names #372 as earlier passes did; link's open issues and PRs searched for `parameters_habitat_rules`, `rules.yaml`, "habitat rules", `lake_ha_min`, `requires_connected`: hits are #593, #598 and #201, none of which changes the default rules; link's `main` rules file equals fresh's below the `# Generated` lines today; NewGraphEnvironment/fwapg#36 (the #265 single) and fwapg#60 (the fallback predicate #304 names, move 13) both open; no open PR in fresh.
- **Batch 11's added sentence.** On `main`, coho's L rule has no `lake_ha_min` and carries `requires_connected: spawning`, `connected_distance_max: 10000.0`; every L rule but SK's and KO's gained the connection test, so the section's "nothing else" sentence is stale for every species, as the added sentence says. The 37.4 km walkthrough figure is the 2 ha area rule, which was the bundled rule before #348 and is now the walkthrough's own literal (`data-raw/vignette_habitat_pipeline.R`), so "describe the rules before it" holds. Batch 11's gate claim that SK and KO each carry two spawn rules with one `requires_connected` target still holds on the new file (rearing, 3000 on both).
- **Batch 17's claims.** The vignette qualifier sentence is in both vignettes; the 1050 / 1150 rule lost `thresholds: false`; the `@section Lake and wetland rearing` says an L / W rule without `area_only` leaves `rearing` unfiltered, and the compiler drops only `area_only` rules from the rear predicate (`R/frs_habitat_predicates.R`), so the L rule (now `thresholds: false`, edge types 1000 to 1475, no floor) can grow `rearing`; the W rule's floor removal does not reach the bundles, since it inherits the same thresholds as rear rule 1 on a subset of its edge types and the bundles read no `wetland_rearing` (review-plan's scope note holds). `vignette_habitat_run()` passes an AOI of `linear_feature_id`s; `.frs_bucket_connected()`'s roxygen says spawning outside `table` does not connect. `vignette_habitat_pipeline.R` calls only `vignette_points_load`, `vignette_rows_sort`, `vignette_falls_table`, `vignette_points_drop`. Every count in the two vignettes is an inline `r` value. `LAYERS_PG*` is read only by the subbasin script, only where the first database lacks a layer. The two `.rds` paths exist and are what the scripts write; each script saves only when `identical()` fails, so a rerun leaves git clean. The sync workflow's cron is `0 12 * * THU` and it opens a PR when none is open. Only moves 10 and 14 among open moves list `NEWS.md`.
- **findings.md "At the resume".** The four changed files are the four of review-plan's "Files the plan names" list that moved in `747c7e7..e72c8ca` (`R/frs_habitat.R` one roxygen example comment, the habitat-pipeline script's literal 2 ha floor, the two vignettes' qualifier); the corrections it lists are the ones the written file carries; `next` prints `/planning-init #322`, and #322 carries `in-flight`.
- **Parser.** `list`, `next`, `lanes` (move 15 `FREE` against 5, 8, 10, 12, 13, 14, no UNKNOWN), `prwaits` (empty), `unplaced` over the live open list (#373 only, named on its Verified line). On a scratch copy, `tick '#374'` ticked the row and batch 17's carry line and nothing else; ticking every other open move then gave `NONE: every move is ticked`.
- **Public-repo scan** of the added lines and review-round1.md: no host, port, tunnel, env file, private repo or client.

## Clean

No issues found.
