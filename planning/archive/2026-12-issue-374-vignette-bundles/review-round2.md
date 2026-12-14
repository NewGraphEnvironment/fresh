## Checklist read

- code-check-infra.md: not read in full (no infrastructure in this diff); index only.
- code-check-r.md: headings read for the vignette-bundle shapes (bundle churn, vignette data bundles, inline R, `table()` on a factor); the rest not read.
- code-check-shell.md: index only (no shell in the diff).
- code-check-spatial.md: index only (no spatial code changed).
- code-check.md: Mechanisms prose read ("One fact derived twice", "A guard's scope, escape hatches, and remedies", "Verification that reads its own output", "Written data outlives the fix"); other headings not read.

## Verified (read-only, old bundle taken from origin/main into a scratch directory)

- Bundle: same 7 element names (aoi, streams, habitat, lakes, wetlands, falls, summary) and identical column names and classes in every element; row counts equal except `habitat` (2495 -> 2539); `summary` identical (8876 / 14896 / 2021.9 km / 21 falls); stream `linear_feature_id` sets identical.
- habitat_type counts: before 289 / 1022 / 1184, after 59 / 1296 / 1184 (Lake rearing / Rearing / Spawning), matching the task statement; 289+1022+1184 = 2495 and 59+1296+1184 = 2539 reconcile with the row counts. findings.md figures (8,876 segments; 14,896 classified; 421 + 59 = 480 lake_rearing; 289 old lake-only) agree with the bundle and with each other. The old subbasin bundle does hold 74 Lake rearing segments and 2,167 streams, as findings.md says; 110 + 10 = 120 also reconciles.
- No absolute path, user name, host or address string in the decompressed bundle bytes; no extra attributes on any element.
- The shown `frs_habitat()` call differs from the script only by label (a display of the call's shape); the vignette's other statements (caption, legend with three classes, `n_type` levels, falls blocking and crossings not barriers) are consistent with the bundle and the script.
- No `R/`, `tests/`, `man/`, `data-raw/` change in the diff.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:67 and :68 (Phase 3 boxes 1 and 3, and the knit box) — three Phase 3 boxes are ticked `[x]` as covering `vignettes/subbasin-query.Rmd` (drop the version sentence and add the 10 km sentence; read the prose around its inline counts and captions; "Knit both vignettes"), but the same file's "Scope change at the build" section and progress.md say that vignette was reverted to `main` and not knit, and the diff shows it unchanged (it still says "up to version 0.60.1"). The ticked boxes record work that did not land, so the plan contradicts itself and the Validation line "PWF checkboxes match landed work" cannot honestly be ticked. Annotate those boxes as fwa-network-query only (moved to fresh#376) before archiving.
  - **Rule:** none
- **[severity: fragile]** planning/active/task_plan.md:44 — the Phase 2 box reads "subbasin-query waits on Open decision 1", but the "## Open decisions" heading was deleted in the last commit (progress.md's resume block still refers to it generically), so the reference points at nothing; the wait is now fresh#376. The next two Phase 2 boxes (commit bundles then second run prints `unchanged`; record before/after summary numbers) are unticked although progress.md says the commit and clean second run happened, and findings.md carries no before/after table of the bundle's habitat classes (it has only the old 289 / 74 lake-only counts), so the plan's "Record each bundle's summary numbers before and after" is not satisfied as written. Tick with a note, or add the before/after counts (289 / 1022 / 1184 to 59 / 1296 / 1184) to findings.md.
  - **Rule:** none
- **[severity: fragile]** planning/active/task_plan.md:3 and the "Done when" line — "both bundles are rebuilt ... both vignettes knit" is still the stated goal while the PR carries one bundle; the later "Scope change" section corrects it, but the Done-when and Verification lines were not edited, so a reader of the top of the file reads a goal the PR does not meet. (The PR body should say it closes #374 with #372/#376 remaining; not a published-text error.)
  - **Rule:** code-check.md "One fact derived twice"

No finding on the published vignette, the bundle, or findings.md numbers.

index, diff and changed files read from file
