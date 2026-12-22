# Plan review: Backlog sweep 2026-12-22 (#396)

Blockers raised: 0
Owner forks: 0

One Plan agent, 2026-12-22, before the baseline. 13 findings. The claims about code, link's scripts and the branches were checked again in the tree before folding; all held.

1. **Assumption, folded.** `umbrella_17.md` said `docker compose down` can remove a database. The data directory is a bind mount, so it removes the container and the data stays. Reworded, with the "If we do it" half.
2. **Assumption, folded.** Six scripts in link's `data-raw/` name the container, not four; four use it in a command or a default, and a link test pins it. The code search had missed two. Corrected in all four places.
3. **Gap, folded.** Batch 21's Touches lacked three test files and `data-raw/rear_wetland_floor_check.R`, which call the two internals that may fold. Added; pair 10, 18 also shares `tests/testthat/test-utils.R`.
4. **Gap, folded.** Batch 19 dropped #390's id column. `observation_key` is the table's primary key (read on a local fwapg). `R/frs_feature_index.R` and its help page added to Touches, with the note on the row order the unstable id would give the bundle.
5. **Gap, folded.** A compose file cannot compute a name from its path, so the derive option needs a wrapper or a generated settings file. Added to the gate and Touches. From knowledge of Compose, not run.
6. **Gap, folded.** The open decision did not say that move 5 is the only move that could start today, or what it does. Reworded for the owner.
7. **Gap, folded.** Phase 1 now covers move 12 merging, and names each sentence to correct.
8. **Gap, folded.** The exact text of #390's correction is given.
9. **Gap, folded.** Phase 3 keeps step 8's scratch cleanup.
10. **Assumption, folded.** Move 17's wait on move 12 rests on the loader alone; the shared `CLAUDE.md` sentence is no reason to wait.
11. **Gap, folded.** The layers database is the one the owner chose for move 16 (#379).
12. **Acceptance, folded.** Batch 19's "Done when" now says the vignette states what changed on the map.
13. **Scope, folded.** One sentence under the lanes table on files the open branches edit beyond their batches; the #244 date is now UTC.

Nothing found on: placement, the zero closures (the bodies of issues already placed were not re-read), the counts, the ranking, and private names in the text (by pattern; the scan is Phase 1's).

## Files the plan names

```
planning/backlog.md
docker/README.md
docker/docker-compose.yml
R/frs_break.R
R/frs_feature_find.R
R/frs_feature_index.R
R/frs_network.R
R/frs_habitat_classify.R
R/frs_habitat_predicates.R
R/utils.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
.github/scripts/link_tests.R
.github/workflows/link-tests.yaml
data-raw/vignette_subbasin_query.R
vignettes/subbasin-query.Rmd
research/fwa_downstream_walk.md
```
