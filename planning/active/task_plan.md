# Task: Backlog move 15: vignette bundles on the synced habitat rules (#374)

**If we do it:** the `fwa-network-query` and `subbasin-query` vignettes show the coho habitat `frs_habitat()` gives on the rules fresh bundles now. **If we never do:** both keep showing what the rules fresh bundled up to 0.60.1 gave.

This is move 15 of `planning/backlog.md` (#373), one batch (batch 17, member #372).

**Done when (as split, see "Scope change at the build"):** the `fwa-network-query` bundle is rebuilt on the rules `main` carries now that PR #348 has merged, a second run of its script leaves git clean, its vignette knits and says its bundle is classified on the rules fresh bundles, with no version qualifier, and the prose around each count reads true against the new bundle. The `subbasin-query` equivalent is [fresh#376](https://github.com/NewGraphEnvironment/fresh/issues/376).

## Context

Batch 17 of move 15 (member #372). PR #348 (v0.61.0) synced link's habitat rules into `inst/extdata/parameters_habitat_rules.yaml`: coho's lake and wetland rules lose their area floor and keep `lake_rearing` / `wetland_rearing` only where coho spawning lies within 10 km; the 1050 / 1150 rule takes the gradient and width thresholds. The `fwa-network-query` and `subbasin-query` bundles (`inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`) were built before, and each vignette carries a sentence saying its bundle used "the habitat rules fresh bundled up to version 0.60.1" (`vignettes/fwa-network-query.Rmd:63-64`, `vignettes/subbasin-query.Rmd:48-49`). A rerun of both data scripts from a checkout of `main` is the rebuild: both call `frs_habitat()` through `vignette_habitat_run()` (`data-raw/vignette_shared.R`) with no rules file of their own. Every count the vignettes print is an inline value read from the bundle.

## Decided at the gate

- **The 10 km spawning check reads only the job's own streams**, and `vignette_habitat_run()` limits the job to the area's segments (an `aoi` of `linear_feature_id IN (...)`). A lake whose connecting spawning lies outside the area therefore loses `lake_rearing`. Decision (mechanism, plan's own choice per the issue): keep the area-limited classification and **say it in each vignette's prose**, not classify a wider network. Why: the wider-network route changes the job `vignette_habitat_run()` documents (an AOI of exactly the area's segments, so `frs_habitat()` does not reach past the area along the mainstem), touches the shared helper that `vignette_habitat_pipeline.R` also sources, and adds a whole-group run to a rebuild for a map that draws only the area. Phase 1 measures how many lakes the limit affects, so the sentence is a measured statement, not a guess.
- The two scripts are edited only if Phase 1 finds the "Lake rearing" class empty (rank it ahead of `Rearing` in `habitat_type`); `data-raw/vignette_shared.R` only if a measurement needs it; a file the plan edits none of drops off the Touches list. The class ranking is decided here as mechanism and reported at the merge. `data-raw/vignette_habitat_pipeline.R` is not part of this (its walkthrough keeps its own 2 ha lake rule and says so).
- Output from before moves 5, 8 and 10 is accepted; the NEWS line is left to `/gh-pr-merge`, so no `NEWS.md` edit and no wait on moves 10 and 14.
- Nothing for the owner.

## Build preconditions (not forks)

- A local fwapg built from `docker/` is reachable through `frs_db_conn()`. It holds the FWA tables and `bcfishobs.fiss_fish_obsrvtn_events_vw`, and holds none of the road, forest service road or railway layers.
- `subbasin-query`'s script reads those layers from a second database named by the `LAYERS_PG*` variables (the script's header lists them). The build needs a database that holds all three layers plus the FWA stream network, named there before Phase 2; where none is reachable, the `subbasin-query` rebuild waits and the rest of the batch goes on.
- A user `.Renviron` that sets `PG*` overrides the shell: aim a run at the local database with `Sys.setenv()` inside R, or `Rscript --no-environ` (CLAUDE.md, "Testing on alternate hosts"). No script edit for this.

## Scope change at the build (2026-12-14)

No database holding the road, forest service road and railway layers was named, so the `subbasin-query` piece is split to its own issue, [fresh#376](https://github.com/NewGraphEnvironment/fresh/issues/376), as the batch text allows. This PR carries `fwa-network-query` only; `vignettes/subbasin-query.Rmd` is left as on `main` (its version sentence stays true until its bundle is rebuilt), and the prose drafted for it is in #376's plan. The PR closes #374; #372 stays open for #376.

## Phases

Review changes folded in (see `review-plan.md`): Phase 1's comparison is respecified, a lake-class check is added, the scripts are back on the Touches list conditionally, and the rebuild happens once, after the decision.

### Phase 1: Measure, before any rebuild

- [x] Before building: `source "$SOUL/skills/_shared/soul_shared.sh" && T=$(soul_published_tree "$SOUL" --offline-falls-back-to-head) && bash "$T/skills/_shared/members_check.sh" <origin> 374 <branch> --batch 17`; on any line but `FREE` or a non-zero exit, build nothing of this batch and write the line under `## Open decisions`
- [x] **What the lake class holds now.** Coho's L rule now spans edge types 1000-1475 with `thresholds: false` and no `area_only`, so lake lines feed `rearing` (`R/frs_habitat_predicates.R`), and both scripts rank `rearing` above `lake_rearing` in `habitat_type`. In the old bundles `lake_rearing` is TRUE only where `rearing` is FALSE (289 "Lake rearing" segments in `fwa_network_query.rds`, 74 in `subbasin_data.rds`). Tabulate `rearing` x `lake_rearing` on the area-limited run below and record it in `findings.md`
- [x] **What the 10 km limit costs.** For each area, classify coho twice with `frs_habitat()`, each run under `vignette_points_load(conn, "BULK")` / `vignette_points_drop()` so `working.falls` blocks access, with `species = "CO"`, `break_sources = vignette_falls_source()` and an explicit `label` of its own: area-limited as `vignette_habitat_run()` does, and whole-group with `aoi = "BULK"` (a four-letter `aoi` runs the group; `wsg =` would ignore `label` and write `working.streams_bulk`). Compare on `linear_feature_id` against the area's segments: `accessible`, `spawning`, `rearing`, `lake_rearing`. Record per vignette the lakes in the area and the lakes and segments that differ. `data-raw/bucket_connected_check.R` is the precedent. Drop every table the probe made
- [x] Decide from the two measurements, in `findings.md`: (a) if `lake_rearing` is now a subset of `rearing`, the "Lake rearing" class would vanish from both maps; the scripts then rank `Lake rearing` ahead of `Rearing` in `habitat_type`, so lake lines that pass the 10 km check draw green and unconnected lake lines stay `Rearing`, and the figure legends and captions keep their three classes; if some segments are lake-only, no script change; (b) the 10 km sentence states the measured count for each area (the `subbasin-query` area is cut at both ends, so expect a nonzero count there; `fwa-network-query` is exposed only near its outlet). The rule reads "connected by the network within 10 km", not only downstream

### Phase 2: Rebuild both bundles, once

- [x] (no edit: Phase 1 (a) found lake-only segments) Edit `data-raw/vignette_fwa_network_query.R` and `data-raw/vignette_subbasin_query.R` only as Phase 1's (a) says, and say in each script's header comment what the class means; no other script edit. `data-raw/vignette_shared.R` is edited only if the measurement needs it
- [x] (`fwa-network-query` done; `subbasin-query` is #376: no layers database was reachable) With the local fwapg reachable and the `LAYERS_PG*` database named (see the preconditions), aim `PG*` at the local database and run `Rscript data-raw/vignette_fwa_network_query.R`, then `Rscript data-raw/vignette_subbasin_query.R`; pass `LAYERS_PG*` through the shell or `Sys.setenv()`, since `--no-environ` drops a `.Renviron`'s copy
- [x] (`fwa-network-query` only: committed, second run printed `unchanged` with git clean; `subbasin-query` is #376) Commit the two bundles, then run each script again: it must print `unchanged` and leave `git status` clean (a clean tree after run 1 is not the test, since the bundle differs from `HEAD` until committed)
- [x] (`fwa-network-query` only, in `findings.md`, "Phase 2 / 3"; `subbasin-query` is #376) Record each bundle's summary numbers before and after (`d$summary`, habitat segments by class, lakes, wetlands) in `findings.md`

### Phase 3: Vignette prose

- [x] (`fwa-network-query.Rmd` only; `subbasin-query.Rmd` is #376 and is left as on `main`) `vignettes/fwa-network-query.Rmd` (lines 63-64) and `vignettes/subbasin-query.Rmd` (lines 48-49): drop "bundled up to version 0.60.1"; say the habitat is classified on the rules fresh bundles, with no version qualifier; add the 10 km sentence with its measured count
- [x] The shown `frs_habitat()` call in `fwa-network-query.Rmd` (lines 71-79) uses `label = "neexdzii"` where the script uses `vignette_fwa_network_query`: make the shown call match what the script runs, or leave it knowingly (it is a display of the call's shape; record the choice)
- [x] (`fwa-network-query.Rmd` only; the `subbasin-query` half is #376) Read the prose around each inline count (`fwa-network-query.Rmd:100-107`, `subbasin-query.Rmd:111-116`) and each figure caption and legend (`fwa-network-query.Rmd:110, 128, 139-143`; `subbasin-query.Rmd:118, 123-124, 186-197`) against the new bundle: a class with a zero count is not drawn or named; a rearing count that grew is not described as before
- [x] (`vignettes/fwa-network-query.Rmd` only: `grep` finds nothing there; `vignettes/subbasin-query.Rmd` keeps its sentence, true until #376 rebuilds its bundle) `grep -rn "0\.60\|bundled up to" vignettes/` finds nothing
- [x] (`fwa-network-query` only; the `subbasin-query` vignette is unchanged from `main`) Knit both vignettes with `rmarkdown::render()` after `pkgload::load_all()`, into `output_dir = tempdir()` so no HTML lands beside the Rmd; read the rendered figures
- [x] `devtools::document()` leaves `man/` unchanged and `pkgdown::check_pkgdown()` is clean

### Phase 4: Check and close

- [x] `devtools::test()` on the branch (piped to one grep): no file under `R/` changes
- [x] `lintr::lint_package()` over any edited script, per file, against `origin/main`
- [x] `/code-check` over the branch (three rounds, `review-round1.md` to `review-round3.md`, `review-verdict.md`)
- [x] No `R/` change, so link's outputs and runs cannot move (CLAUDE.md link rule): say so in the PR body
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #374` (not #372: #376 holds its second half), outside any code span. Merge is a separate instruction

## Verification

- A second run of the `fwa-network-query` data script prints `unchanged` once its new bundle is committed.
- The `fwa-network-query` vignette knits; its prose names no version; every printed count and every named class reads true against the bundle.
- The 10 km sentence carries what Phase 1 measured (zero differing lakes or segments, so it says none is lost).
- `git diff --stat origin/main...HEAD` shows no file under `R/`, `tests/` or `man/`.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

## Owed at the end (reported, done after merge)

- [ ] #372 stays open for #376; close it there (the PR body names `Closes #374` only)
