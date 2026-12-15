# Code-check round 2 for #378 (backlog sweep 2026-12-14)

## Checklist read

- code-check-infra.md: in full (lines over about 400 characters read truncated at that width; the substance of every rule read).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped), and "Documentation Staleness"; the remaining headings not read (the diff changes only `planning/` markdown, so none names a tool or shape it uses).
- code-check-r.md: no headings read (0 apply: no R code, roxygen, data-raw or test change in the diff).
- code-check-shell.md: no headings read (0 apply: no shell, sed or git command is added to anything that runs; the progress.md resume block is the standard `/planning-init` output, with the same shape in earlier archives).
- code-check-spatial.md: no headings read (0 apply).
- index, diff and changed files read from file.

## What was checked beyond round 1

- Batch 18's text, the new `**Verified:**` paragraph and the `## Order` row 18, one sentence at a time, against #376's body, #372's body, umbrella #379's body, PR #377's files and body, and `planning/archive/2026-12-issue-374-vignette-bundles/` (README, findings, task_plan).
- Holds: PR #377 touched neither `inst/extdata/subbasin_data.rds` nor `vignettes/subbasin-query.Rmd`; #374 closed at 2026-12-15T02:40:38Z (completed); `6677dbd` carries DESCRIPTION 0.61.0 (`v0.61.0-8-g6677dbd1`); NewGraphEnvironment/fwapg#36 is open; the 10 lake-only segments (74 in the old bundle) match the archive; the vignette sentence batch 18 quotes ("bundled up to version 0.60.1") is at `vignettes/subbasin-query.Rmd:48-49`; #379's body agrees with batch 18 on the gate decision, the members, Touches and Done when.
- Private facts: no host, port, tunnel, env file, database name or private repo in the diff. The `~/Projects/repo/fresh` and `../fresh-378` paths in progress.md's resume block have precedent in at least five earlier archives.

## Findings

- **[severity: fragile]** planning/backlog.md:319 (batch 18's text, "the 10 km spawning check loses nothing: 0 of 3,262 rows differ against a whole-group run") — the denominator is the wrong population. The measurement this restates (`planning/archive/2026-12-issue-374-vignette-bundles/findings.md`, "Phase 1 measurements", and its README's `## Measurement`) compared the area-limited and whole-group runs **per `linear_feature_id`** (metres of each flag per segment): its table row "`linear_feature_id`s differing ... 0" is over the area's 2,167 stream segments, and the README states it as "0 of 2,167 (`subbasin-query`) segments differ". 3,262 is the "classified rows (both runs)" row, which was used only to show both runs covered the same rows; nothing was compared at row grain. The conclusion (nothing is lost) stands, but the count sits on a population nobody measured. It matters because batch 18 tells the build to "add what move 15 measured here" to a published vignette, and the sibling `fwa-network-query` change (PR #377's body) stated its equivalent as "0 of 8,876 segments", so the build would carry a row count into one vignette and a segment count into the other for the same measurement. The number originates in #376's body ("0 of 3,262 rows differ on `accessible`, ..."), which the build also reads as its plan, so the correction belongs there as well as here ("0 of 2,167 segments").
  - **Rule:** code-check.md "One fact derived twice"
