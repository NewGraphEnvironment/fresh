# Plan review of the #361 backlog sweep (2026-12-04)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the findings, `planning/backlog.md`, `.frs_persist_delete_key()` and its callers, and the bodies of #353, #355 and #322. Each finding was probed in the tree before it was folded in.

1. Gap: batch 15's Touches line was missing `R/frs_habitat_classify.R` (the insert at line 513, which option 2 edits) and `man/frs_habitat_classify.Rd` (the `overwrite` paragraph, which option 1 extends). **Folded:** both added, plus `research/id_segment_identity.md`, whose invariant sentence option 2 changes. `lanes` was re-run: the only change is the existing `CLASH 5 10` line gaining the research file.
2. Assumption: the chooser has four callers, not two. **Confirmed:** `R/utils.R:1977` and `R/utils.R:2049` as well. The `to_streams` writer has the same hole. **Folded:** into the batch text and the gate (in the chooser, or in classify alone).
3. Assumption: the plan implied the `near_river` writer shares the defect. **Confirmed it does not:** `.frs_near_river_check_shape()` (`R/frs_near_river.R:449-467`) refuses a one-sided `linear_feature_id` for every job. **Folded:** the text now says the `near_river` writer refuses, and narrows #353's reach to classify runs with no `near_river` walk or with a `near_river` table that lacks the column too.
4. Assumption: the link argument was the wrong proof. **Confirmed:** link's `lnk_pipeline_classify.R:119` passes no `wsg_code`, so it never reaches the whole-group branch. **Folded:** that is now the stated reason, and the claim that batch 11's link run is needed for #353 is dropped.
5. Ordering: move 5's second PR rewrites the same insert and key. **Folded:** the batch text tells move 10's plan to re-measure #353 on `main` after that PR. Also folded: the move-placement reason is now stated as an extension of the header's split rule.
6. Gap: no step folded the review into the plan before the build. **Folded:** done here, before the baseline. The diff in `findings.md` was regenerated from the corrected draft.
7. Gap: #355's opening line and title would go stale. **Folded:** the report now shows the new title and the added clause, for the owner to read at the go.
8. Ordering: the tick check and `lanes` came after the public edit to #355. **Folded:** both moved into Phase 1, ahead of the body edit.
9. Gap: step 8's `prwaits` / `unwait` block was missing. **Folded:** added to Phase 3.
10. Acceptance: "none was left open in a ticked batch" was false, because #304 is also in ticked batch 7. **Folded:** reworded. The closed #218 still counted in batch 2's rows is noted and left alone.
11. Acceptance: the `**Verified:**` line said "moves 13 and #265". **Folded:** now "move 13 and the #265 single".

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/backlog.md
R/utils.R
R/frs_near_river.R
R/frs_habitat_classify.R
man/frs_habitat_classify.Rd
tests/testthat/test-utils.R
tests/testthat/test-habitat_key_322.R
NEWS.md
research/id_segment_identity.md
