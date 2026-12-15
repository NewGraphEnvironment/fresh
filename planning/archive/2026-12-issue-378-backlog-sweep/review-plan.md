# Plan review for #378 (backlog sweep 2026-12-14)

Blockers raised: 0
Owner forks: 1

Plan agent, run synchronously on 2026-12-14 against the plan, the draft of `planning/backlog.md`, the move 16 umbrella draft, issues #376, #374, #372 and PR #377. Each finding probed before folding.

## Findings and verdicts

1. **Acceptance:** batch 18's Touches line (`inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd`) matches what #376 and #372 would edit; the script writes only its bundle. Kept.
2. **Assumption:** "no script edit" rested on a lookup that checked the tables exist, not rows or columns. Probed: the database holds rows in all three and every column the script reads (`transport_line_type_code`, `life_cycle_status_code`, `file_type_description`, `track_name`). Folded: the file and umbrella say so, and the build re-checks the four tables before the rerun.
3. **Acceptance:** naming #372 in batches 17 and 18 is sound; PR #377 says "Relates to #372", so the members re-check reads it free. Kept.
4. **Owner fork:** move 15's plan left naming the second database to the owner, since it supplies a public bundle's layers; the plan had presented it as decided. Folded: `## Open decisions` item 1, batch 18's gate cell, and the umbrella's "Decided at the gate".
5. **Gap:** headless `likely` doubtful: a build elsewhere cannot find the database from public text. Folded: headless `—`, since the gate cell now names the decision.
6. **Gap:** the new `**Verified:**` line omitted the fwapg waits. Probed: both still open. Folded into the line; the link search now reads "none changing the default rules".
7. **Gap:** #322 still carries a claim naming a branch on neither origin nor this checkout. Probed: claim live, branch absent. Folded into the ranking as a thing to settle before starting move 5.
8. **Acceptance (wording):** placed count reworded to 16 batch members and 7 move umbrellas.
9. **Gap:** the draft's stand-in umbrella number `9016` passes `backlog_moves.sh`. Folded: a grep for it after step 7.
10. **Ordering:** if PR #377 merges after this branch is cut, the Moves table conflicts. Folded: a `git merge origin/main` step keeping `main`'s tick, before step 8.
11. **Scope:** move 16's wait on move 15 is on paper only (PR #377 edits neither file). Folded: the report says so.

## Files the plan names

planning/backlog.md
inst/extdata/subbasin_data.rds
vignettes/subbasin-query.Rmd
data-raw/vignette_subbasin_query.R
