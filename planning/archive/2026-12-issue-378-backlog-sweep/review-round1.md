# Code-check round 1, #378 (backlog sweep 2026-12-14)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); no `## Rules that stand alone`, Security or Spreadsheets heading names a tool or shape this diff uses, so none read beyond the index.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "`gh` CLI" (for the resume block's `git diff` and the umbrella filed with `gh`); the other headings not read (about 110).
- code-check-r.md: no heading read; the diff holds no R code (about 150 not read).
- code-check-spatial.md: no heading read; the diff holds no spatial code (about 110 not read).
- index, diff and changed files read from file.

## Probes run

- `backlog_moves.sh list`, `lanes`, `next`, `unplaced` on `planning/backlog.md`: every Moves row parses (9 cells, 16 rows), every `## Order` row parses (9 cells, 18 rows); move 16 lists as `open | B | 15 | sonnet` with umbrella #379; `lanes` gives move 16 FREE against every open move (move 15 is ticked); `next` names #322 (move 5, first open); `unplaced` is empty.
- No `9016` or `#<umbrella>` stand-in left in `planning/backlog.md`.
- GitHub: #374 closed (completed); #372, #376, #378, #379 open; #379 titled "Backlog move 16: the subbasin-query bundle on the synced habitat rules", its members table holding #376 and #372, its "Decided at the gate" carrying the owner's answer with no connection detail. PR #377 merged 2026-12-15T02:40:37Z, closes #374 only, and edits neither `inst/extdata/subbasin_data.rds` nor `vignettes/subbasin-query.Rmd`, as the text says. #378's body holds "### Answered at the plan gate, 2026-12-15" with decision 1 = a.
- 30 open issues now (#374 closed, #379 added); the frozen set's 30 matches the "30 open issues" of the new `**Verified:**` line. Placed count in task_plan (16 batch members + 7 umbrellas + 2 singles + 4 tracks + #378) sums to 30, and the 16 are distinct.
- 6677dbd is PR #375's merge at DESCRIPTION 0.61.0, as the text says; origin/main has nothing the branch lacks.
- fwapg#36 and fwapg#60 (the waits for #265 and move 13) both open, as the line says.
- The columns the subbasin script reads from its second database (`transport_line_type_code`, `road_section_name`, `life_cycle_status_code`, `file_type_description`, `track_name`, `geom`) are present in a database holding the three layers, so "every column the script reads" holds; the parenthetical lists in task_plan.md and review-plan.md omit `road_section_name`, but no committed backlog or umbrella text carries that list.
- Private facts: `git grep` over `planning/active` and `planning/backlog.md` for hosts, ports, tunnels and local env files finds none. The resume block's local checkout path has precedent in tracked archives and names no host.
- Claims about #376's plan (10 lake-only segments, was 74; 0 of 3,262 rows differ; the "0.60.1" sentence at `vignettes/subbasin-query.Rmd:49`; the "Lake rearing" class) match #376's body and the tree.

## Clean

No issues found.
