# Plan review: Backlog sweep 2026-12-27 (#417)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan, the edit script, the draft of `planning/backlog.md` and the member issues before the baseline commit. 8 findings, each probed before it was folded in; none declined.

1. **Gap: the far end of move 21's wait was not written.** NewGraphEnvironment/knowledge#531 names only #387, which is closed. Confirmed in its body. Folded: Phase 2 adds one line there.
2. **Gap: the text #415 gains was never scanned.** Step 6 reads `planning/backlog.md` and the drafts in the git dir alone. Confirmed in the step's block. Folded: the text goes to a draft file there, with `UMBRELLAS=1`.
3. **Assumption: the batch and #415's text disagreed on the scratch schema,** and nothing in `R/` creates one. Confirmed: no `CREATE SCHEMA` under `R/`. Folded: always a scratch schema, created first.
4. **Assumption: three sentences in batch 26 were false as worded** (what the QGIS section repeats, which schemas the README may name, what the check changes). Confirmed at `docker/README.md` lines 46 and 62 and in `frs_habitat()`. Reworded.
5. **Acceptance: batch 26 could pass with the fix wrong.** A break source with no label blocks nothing and the run still finishes. Folded: the segment above a fall must read not accessible.
6. **Acceptance: `bcfishobs` stood in an unconditional list,** though only the optional stage creates it. Folded, with `whse_fish`.
7. **Gap: `NEWS.md` is not on batch 26's Touches line.** Folded as the reviewer's second option: the batch says the merge writes that line, as batches 17 and 18 did.
8. **Gap: the re-read record was in this worktree alone.** Folded: it is under `## Frozen set` in `findings.md`.

Clean: batch 27's files and "Done when", every count and live state, coverage, the build order for moves that are their own umbrella, privacy, and no hidden owner decision. The reviewer did not run the tick check; the planning session did, and each open move ticks cleanly on a copy.

## Files the plan names

planning/backlog.md
docker/README.md
docker/load.sh
inst/extdata/falls.csv
R/frs_habitat.R
R/frs_habitat_predicates.R
R/frs_habitat_classify.R
R/utils.R
tests/testthat/test-near_river_rules.R
tests/testthat/test-near_river_inherit.R
tests/testthat/test-link_exports.R
CLAUDE.md
NEWS.md
