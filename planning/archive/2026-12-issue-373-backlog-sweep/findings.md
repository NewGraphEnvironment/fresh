# Findings — Backlog sweep 2026-12-13 (#373)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Measurements (2026-12-13, against `origin/main` at 747c7e7, v0.60.1)

- Visibility: public. `research_check.sh`: no file flagged.
- Open issues: 28. `backlog_moves.sh unplaced`: #372 and #373 (this sweep).
- Merged to `main` since the 2026-12-05 pass's merge (`fd2eeab`): the 2026-12-11 pass (`4c2591c`), a README re-render and two CLAUDE.md syncs, none of which changes an open issue's premise (CLAUDE.md gained convention text, README one ecosystem row).
- #372's premise: PR #348 (`rules-sync`, opened by the rules-sync workflow) is **open**, not merged; its branch carries the qualifier "fresh bundled up to version 0.60.1" in `vignettes/fwa-network-query.Rmd` and `vignettes/subbasin-query.Rmd`. `main` has neither the new rules nor the qualifier. The two bundles were last written by #345's move (2026-12-04, `52b39a0`, `9a3ddaa`, `e17a341`).
- PR #348's branch is two commits: the workflow's sync (`b221f9d`, 2026-12-10) and a hand commit (`253117a`, 2026-12-13T02:28Z) holding the habitat-pipeline fix, the two vignette sentences and the test updates. `.github/workflows/sync-link-rules.yml` runs Thursdays at 12:00 UTC (next: 2026-12-17, 5:00 AM Vancouver time); while the rules differ it rebuilds `rules-sync` from `main` plus link's file, force-pushes it when the tree differs from the fetched branch, and rewrites the PR body from its template. So the hand commit and the PR body's hand edits go at that run unless PR #348 merges first.
- #372's scripts: `data-raw/vignette_fwa_network_query.R` and `data-raw/vignette_subbasin_query.R` load the source tree and call `frs_habitat()` through `data-raw/vignette_shared.R` (line 189) with no rules file, so they classify on the bundled rules (`R/frs_habitat.R` falls back to `system.file("extdata", "parameters_habitat_rules.yaml")`). Neither vignette nor either script carries a `stopifnot`; every count the two vignettes print is an inline `r` value from the bundle.
- On PR #348's rules, coho's L and W rules carry `requires_connected: spawning` and `connected_distance_max: 10000`. The connectivity step reads spawning only inside the job's table (its roxygen in `R/frs_habitat.R`: "neither does spawning outside `table`"), and `vignette_habitat_run()` passes an AOI of the area's `linear_feature_id`s, so a lake whose connecting spawning lies outside the area loses `lake_rearing`.
- Other repos: link has no open issue or PR naming `parameters_habitat_rules` or changing the coho lake rules (`rules.yaml` matches one link issue about a network bundle, not the rules' content). The fwapg check move 13 waits on and the one the #265 single waits on are both still open.
- Claims: #322 (move 5) is in flight; no other move is claimed. Open PRs: #348 only.
- `backlog_moves.sh lanes` over the draft: move 15 `FREE` against 5, 8, 10, 12, 13 and 14; no `LANES-NEW` line. `prwaits` over the draft reads move 15 waiting on `https://github.com/NewGraphEnvironment/fresh/pull/348`, and `unwait` opens exactly that form. `unplaced` over the draft with the frozen set: #373 only.
- Plan review (2026-12-13): no blocker; eight findings, every one folded (`review-plan.md`).

## Frozen set

#41
#65
#85
#167
#257
#265
#275
#288
#300
#304
#322
#325
#330
#334
#335
#336
#349
#351
#352
#353
#355
#357
#358
#362
#365
#370
#372
#373

## Draft additions

Exactly what step 5 adds to or changes in `planning/backlog.md`, each at the place named; `#9015` is a stand-in for the umbrella step 7 files.

After the `**Verified:** 2026-12-11` paragraph, a blank line and:

```markdown
**Verified:** 2026-12-13 against 28 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #372) and its comments, its premise checked against `origin/main` at 747c7e7 (v0.60.1) and against the open PR #348's branch and the workflow that writes it; link's open issues and pull requests searched for further changes to the habitat rules (none); the fwapg checks move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state; a Plan review of the report, folded in · the sweep's own issue, #373
```

After the Moves row for move 14:

```markdown
| - [ ] 15 | #9015 | 17: vignette bundles on the synced habitat rules (1 issue) | **waiting** on PR #348 | B | — | sonnet |
```

After the `## Order` row 16:

```markdown
| 17 | #9015 | vignette bundles on the synced habitat rules: #372 | 1 | — | likely | one rerun of the two vignette data scripts on the rules PR #348 brings, checked by one re-knit |
```

Appended to the end of batch 11's paragraph (after "...and this move ranks above both."), one space before it:

```markdown
In flight here: the open PR #348 brings link's rules, under which coho's L rule has no area floor and keeps `lake_rearing` only where coho spawning lies within 10 km (read on its branch 2026-12-13); once it merges, this section's sentence on what `frs_habitat()`'s lake rearing is, and its 13.3 km and 37.4 km figures, describe the rules before it, so the plan reads #330 and #362 against the merged rules.
```

Before `## Singles`, followed by a blank line:

````markdown
### 17. Vignette bundles on the synced habitat rules

- [ ] Carried by move 15, #9015

**Touches:** `data-raw/vignette_shared.R`, `data-raw/vignette_fwa_network_query.R`, `data-raw/vignette_subbasin_query.R`, `inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`, `vignettes/fwa-network-query.Rmd`, `vignettes/subbasin-query.Rmd`

#372: the `fwa-network-query` and `subbasin-query` bundles were built on the habitat rules fresh bundled up to 0.60.1. PR #348 brings link's rules into `inst/extdata/parameters_habitat_rules.yaml` (coho's lake and wetland rules lose their area floor and keep their `lake_rearing` or `wetland_rearing` flag only where coho spawning lies within 10 km; the 1050 / 1150 rule takes the gradient and width thresholds) and adds a sentence to each vignette saying its bundle predates them. PR #348 is still open (read 2026-12-13), so this move waits on it and opens when it merges. Both scripts load the source tree and call `frs_habitat()` through `data-raw/vignette_shared.R` with no rules file of their own, so a rerun from a checkout of `main` after the merge is the rebuild. One choice is the plan's: the 10 km spawning check reads only the job's own streams (the connectivity step's documentation in `R/frs_habitat.R`), and `vignette_habitat_run()` limits the job to the area's segments, so a lake whose connecting spawning lies outside the area loses `lake_rearing`; the plan either says so in each vignette's prose or classifies a wider network and keeps the area's rows. The plan drops `data-raw/vignette_shared.R` and the two scripts from this line if it edits none of them; `data-raw/vignette_habitat_pipeline.R` sources that file but calls none of the functions the rebuild would change. Every count the two vignettes print is an inline value read from its bundle, so the re-check is the prose around those values (coho's L rule still feeds `rearing` with no floor, so the rearing count can grow) and the sentence about the rules. `subbasin-query`'s script reads the road layers and fish observations from a second database named by `LAYERS_PG*` where the first lacks them, so the build needs both databases reachable. `habitat-pipeline` is not part of this: its walkthrough keeps its own 2 ha lake rule, and PR #348 says so in its text. The NEWS line is left to `/gh-pr-merge`, which writes it, so this batch lists no `NEWS.md` and does not wait on moves 10 and 14, which do. A rebuild shows output from before moves 5, 8 and 10, which may each move these numbers again; that is accepted, as batch 12 accepted it. In flight elsewhere: while fresh's rules differ from link's, the rules-sync workflow resets PR #348's branch to `main` plus link's file and rewrites its body at each weekly run (Thursdays, 12:00 UTC), so PR #348's own fix commit (the habitat-pipeline fix and the two vignette sentences) is lost if the PR is not merged before the next run; a change to link's rules before the merge also changes what this move rebuilds on. link has no open issue or pull request changing the rules today (searched `repo:NewGraphEnvironment/link is:open parameters_habitat_rules` and `rules.yaml`). Done when: both bundles are rebuilt on the rules `main` carries once PR #348 has merged, a second run of each script leaves git clean, both vignettes knit and say their bundles are classified on the rules fresh bundles, with no version qualifier, and the prose around each count reads true against the new bundle.
````

## At the resume (2026-12-13)

- PR #348 merged at 2026-12-13T02:56Z (v0.61.0), after the park. `origin/main` since the park (747c7e7..e72c8ca) changed four of the files the plan names: `R/frs_habitat.R` (one roxygen example comment), `data-raw/vignette_habitat_pipeline.R` (its own 2 ha lake floor), and the two vignettes (the "up to version 0.60.1" qualifier). None of them is a file this pass edits; coho's L and W rules on `main` carry `requires_connected: spawning` and `connected_distance_max: 10000`, and the connectivity documentation still says spawning outside `table` does not connect, so batch 17's premise and its plan choice stand.
- Corrected for the merge, in the written file: batch 17's paragraph and the batch 11 sentence say PR #348 merged instead of open, the rules-sync reset of the hand commit is dropped from "In flight elsewhere" (the commit merged), the Order row says "brought", and the `**Verified:**` line names `origin/main` at e72c8ca. The umbrella takes the merged variant of its second paragraph, as the plan held. The Moves row was written `**waiting** on PR #348` and opened by step 8's `unwait` (`open: PR #348 merged`).
- Step 5 re-list: 28 open against 28 frozen, no `GO-CLOSED`, no `GO-NEW`. Coverage: all 28 placed but #373. Scan: clean. Umbrella filed as #374. Tick check clean on a copy; `lanes`: move 15 `FREE` against 5, 8, 10, 12, 13 and 14; model check clean. `next` after the pass: `/planning-init #322` (move 5, claimed).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `/backlog-sweep` step 5's `GO-MERGED` reads the draft only when it sits in the git dir and is newer than the frozen set, so a build that writes the file from `## Draft additions` never prints it for move 15 | Phase 2 reads PR #348's `merged_at` directly |
