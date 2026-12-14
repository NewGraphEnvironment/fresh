# Plan review — Backlog sweep 2026-12-13 (#373)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan against #373, #372, PR #348 and its branch, the vignette data scripts, `R/frs_habitat.R`, the rules-sync workflow and the sweep and planning-init procedures, 2026-12-13. Each finding was probed before folding; all eight are folded.

## Findings and verdicts

- **A1, Assumption (high): the weekly rules sync wipes PR #348's hand commit and body.** Probed: `.github/workflows/sync-link-rules.yml` runs Thursdays at 12:00 UTC, rebuilds `rules-sync` from `main` plus link's file, force-pushes when the tree differs from the fetched branch, and rewrites the PR body from its template; `origin/rules-sync` is the bot's `b221f9d` plus the hand commit `253117a`. Confirmed. Folded: batch 17's "In flight elsewhere" names the reset and its date; the done-when is an end state (the vignettes say their bundles are on the rules fresh bundles, no version qualifier), not the removal of a sentence that may never reach `main`; the umbrella's "if we never do" no longer leans on that sentence.
- **A2, Assumption (medium): the 10 km spawning check reads only the job's streams.** Probed: the connectivity step's roxygen in `R/frs_habitat.R` ("neither does spawning outside `table`"); `vignette_habitat_run()` passes an AOI of the area's `linear_feature_id`s; coho's L and W rules on PR #348's branch carry `requires_connected: spawning`, 10,000 m. Confirmed. Folded: batch 17 names the choice for the move's plan (say it in the prose, or classify a wider network and keep the area's rows), and `data-raw/vignette_shared.R` joins its Touches with the drop-if-unchanged clause; `lanes` re-run: still `FREE` against every open move.
- **G1, Gap (low-medium): `NEWS.md` left implicit.** Folded as a decision: off the Touches line, the NEWS line left to `/gh-pr-merge`, said in batch 17 and the umbrella.
- **G2, Gap / Ordering (medium): move 15 can stay waiting on a merged PR.** Folded: Phase 6's PR body carries the `unwait` instruction for a merge after Phase 4, and the plan holds the umbrella's second paragraph for a merge before Phase 3.
- **A3, Assumption (low): step 5's `GO-MERGED` cannot fire for move 15 in the build.** Confirmed from the sweep skill's step 5 (it reads the draft only when it sits in the git dir and is newer than the frozen set). Folded: Phase 2 reads PR #348's `merged_at` directly; logged under Errors Encountered.
- **Acc1, Acceptance (low): the no-closures window was mislabelled.** Confirmed by `git log fd2eeab3..origin/main` (four commits, the 2026-12-11 pass among them). Relabelled in the plan and findings.
- **G3, Gap (low): PR #348 makes batch 11's #362 sentence stale.** Confirmed: batch 11 says `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's floor, and PR #348's coho L rule has no floor and a connectivity condition. Folded: one sentence appended to batch 11, shown in the report.
- **Acc2, Acceptance (low): umbrella body drifts from #370's shape.** Folded: "(#373)" after the backlog pointer, and the split sentence's tail.
- **Scope notes:** the rearing count can grow (coho's L rule feeds `rearing` with no floor), now in batch 17; the wetland changes do not reach these bundles (the job reads `lake_rearing` only), no change needed; `sonnet` kept, with the one choice named.

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
data-raw/vignette_shared.R
data-raw/vignette_fwa_network_query.R
data-raw/vignette_subbasin_query.R
data-raw/vignette_habitat_pipeline.R
vignettes/fwa-network-query.Rmd
vignettes/subbasin-query.Rmd
inst/extdata/fwa_network_query.rds
inst/extdata/subbasin_data.rds
R/frs_habitat.R
.github/workflows/sync-link-rules.yml
```
