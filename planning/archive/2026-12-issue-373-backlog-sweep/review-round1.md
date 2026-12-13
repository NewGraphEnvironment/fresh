# Code check, round 1 — Backlog sweep 2026-12-13 (#373)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: every H3 under `## Mechanisms` (14, prose read, table rows skipped); of the standalone rules, "Documentation Staleness" read by heading; the rest not read (the diff is planning markdown only and uses none of their tools or shapes).
- code-check-r.md: 0 headings read (no R, roxygen, testthat or DBI in the diff); all not read.
- code-check-shell.md: 0 headings read (no shell, sed, git or `gh` code in the diff); all not read.
- code-check-spatial.md: 0 headings read (no spatial code in the diff); all not read.
- Index, diff and changed files read from file.

## What was checked (2026-12-13, `origin/main` at e72c8ca, v0.61.0)

- PR #348: `gh pr view` reads MERGED at 2026-12-13T02:56:12Z, merge commit c6f8da3; v0.61.0 is 2a90467 on `main`. Every "merged" statement in `planning/backlog.md` holds.
- Rules YAML at `origin/main`: coho's W rule lost `wetland_ha_min: 0.5`, its L rule lost `lake_ha_min: 2.0`, and both carry `requires_connected: spawning`, `connected_distance_max: 10000.0`; the 1050 / 1150 rear rule lost `thresholds: false`, so it inherits the CSV's gradient and size thresholds (`R/frs_habitat_predicates.R`). Batch 17's and batch 11's sentences on the rules hold.
- `R/frs_habitat.R` at `origin/main`: `.frs_bucket_connected()`'s roxygen says spawning outside `table` does not connect, and the `@section Lake and wetland rearing` says an L / W rule without `area_only` still feeds `rearing` unchanged; the "job's own streams" and "rearing count can grow" statements hold.
- `data-raw/vignette_shared.R`: `vignette_habitat_run()` passes an AOI of the area's `linear_feature_id`s and calls `frs_habitat()` with no rules file; both scripts `devtools::load_all()` and source it. `data-raw/vignette_habitat_pipeline.R` calls only `vignette_points_load`, `vignette_rows_sort`, `vignette_falls_table` and `vignette_points_drop`, none of which the rebuild changes.
- Vignettes: the "up to version 0.60.1" sentence is in both `fwa-network-query.Rmd` and `subbasin-query.Rmd`; outside code chunks, neither prints a number that is not an inline `r` value (the only literal digits are the version). `habitat-pipeline.Rmd` states its own 2 ha rule and that `frs_habitat()`'s bundled coho rule has no area floor.
- `.github/workflows/sync-link-rules.yml`: cron `0 12 * * THU`, as batch 17 says.
- Verified line: 747c7e7 is v0.60.1, e72c8ca is v0.61.0, 28 open issues frozen (29 open now, the extra one the umbrella #374).
- Parser (`backlog_moves.sh`): `list` reads move 15 `open`, lane B, waits on —, model sonnet; `next` prints `/planning-init #322`; `free` lists #322 and #374; `lanes` prints `FREE` for move 15 against 5, 8, 10, 12, 13 and 14 and no UNKNOWN (every Touches path resolves); `prwaits` prints nothing (no row still waits on a PR); `unplaced` over the live open list prints #373 only (the sweep's own issue, named on its Verified line, closed by this branch's PR), and a control number (#999) prints as unplaced, so the empty-for-the-rest result is real. `tick 374` on a copy ticked the row and batch 17's carry line cleanly. The `## Order` row has the table's 7 cells.
- Umbrella #374 is open; its body is the merged variant the plan held, and matches batch 17.
- Public-repo scan of the added lines: no host, port, tunnel, env file, private repo or client; the only URLs are this repo's PR #348. The resume block's home-relative checkout path has precedent in 12 archived `progress.md` files on `main` and names no host.
- `planning/active/findings.md`, "At the resume", records the merge corrections the written file carries; its statement of which named files moved since the park (four) matches `git diff --stat 747c7e7 e72c8ca`.

## Clean

No issues found.
