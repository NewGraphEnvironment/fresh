# Plan review: Backlog sweep 2026-12-05 (#369)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan, `findings.md`, `planning/backlog.md`, the issues it places and the code it names, on 2026-12-05. It checked that the `## Backlog edits` diff applies (`git apply --check`), that the #355 edit changes only what it says it changes, that the open list equals the 30-issue frozen set, and that the placed count adds up. It agreed with both placements (#362 into batch 11, #365 as its own move) and with move 14's waits. Each finding below was probed before it was folded or declined.

The reviewer flagged finding 6 as a decision for the owner. It is not written under `## Open decisions`: it is about who files two issues in our own repos, which is inside the build's mandate, so it was decided as mechanism.

## Findings

1. **Ordering: `/code-check` after the commit.** Folded. Phase 3 now runs `/code-check branch` over `origin/main...HEAD`, as Validation already said, with fixes as follow-up commits.
2. **Gap: `review-plan.md` and `### Resume` missing.** Declined, as sequence: this file is written after the review, and step 10 appends the resume block before the baseline commit.
3. **Assumption: batch 16's Touches holds only if the exports are wrappers.** Folded. Probed: renaming `.frs_sql_num` would reach about eleven `R/` files. Batch 16 and the umbrella now say each export is a new function beside its internal, which keeps its name, formals and callers. `man/frs_sql_num.Rd` was added as a planned path.
4. **Assumption: `.github/scripts/link_tests.R` compares the list entry by entry.** Folded. Probed: lines 130-147 diff `frs_link_internals` against link's list. Batch 16 and the umbrella now say the exports' formals are pinned in their own test, never in that list.
5. **Gap: batch 11's Touches lacks `R/frs_habitat_predicates.R`.** Folded. Probed: `build_wb_pred()` is nested in `frs_habitat_predicates()` (line 293). Added to batch 11's Touches in the file and #355's body. `lanes` adds it only to the existing 10/14 pair.
6. **Scope: who files link's side and retires the internals.** Folded as mechanism. Move 14's build files link's issue, plus a fresh issue naming move 14 that retires the internals once link's floor is released, placed nowhere.
7. **Acceptance: no Done when for batch 16.** Folded into the file, the umbrella and the plan.
8. **Assumption: the 13.3 km / 37.4 km attribution.** Folded. Probed: move 11's archive findings call them the walkthrough's coho lake rearing before and after the area rule (lakes and reservoirs, at least 2 ha). The plan, batch 11 and #355's body now say the gap comes from #330's reservoirs and #362's rule together.
9. **Assumption: the date says 2026-12-05 and the environment says 2026-12-04.** Declined. `date -u` read 2026-12-05 when the set was frozen, and stored artifacts are dated in UTC. The build re-lists against `origin/main` at step 5.
10. **Gap (checked, OK): `#9001` placeholder.** Folded as a check. Phase 2 now proves the replacement with `grep -c 9001 planning/backlog.md` printing 0.

## Files the plan names

planning/backlog.md
planning/active/findings.md
R/frs_habitat.R
R/frs_habitat_predicates.R
R/utils.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
.github/scripts/link_tests.R
CLAUDE.md
NAMESPACE
_pkgdown.yml
