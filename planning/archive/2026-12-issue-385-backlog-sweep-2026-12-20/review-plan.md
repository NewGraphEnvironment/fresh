# Plan review: backlog sweep (#385)

Blockers raised: 0
Owner forks: 0

A Plan agent read the report, the patch and the three umbrella drafts against the issues, PR #383 and the code, 2026-12-20. Each finding was reproduced before it was folded or declined.

1. **Gap: batch 16's Touches leaves out the test file its own text asks for.** Confirmed. Folded: a new `tests/testthat/test-link_exports.R`, in the file and in #370's draft.
2. **Gap: move 5's Touches is short for its second pull request.** Confirmed: `R/frs_habitat.R`, `R/frs_cluster.R` and `R/frs_order_child.R` call `.frs_key_match()`, and PR #360 edited all three. Folded: the three files join batch 2's line. No pair or wait changes.
3. **Assumption: the index argument on #384 was one-sided.** Confirmed in the plans: the indexes find the stream segments below, a third index serves the same-line arm, and the habitat scan stops early. Folded: the text no longer leans to either outcome.
4. **Assumption: seven plans were captured, not three.** Confirmed, and all seven agree. Folded, with the table in `findings.md`.
5. **Acceptance: #384's done-when could not be checked.** Confirmed. Folded: the group is the one with the most rearing segments, and the present text stays unless the new one wins there and loses nowhere beyond noise.
6. **Ordering: nothing in `planning/active/` was committed.** True when read: the review ran before the baseline on purpose. The park commits and pushes it.
7. **Ordering: step 8's commit block also pushes and clears scratch.** Confirmed. Folded into Phase 3.
8. **Gap: #355's draft named moves 8 and 12 and not 14.** Confirmed. Folded.

**Declined: putting move 5's claim to the owner as an open decision.** This pass writes the same file whatever the answer, so it is not a decision the build needs. The report names the claim, the evidence and the command. The review agrees "looks stranded" is the right strength: the other Mac was not checked, and the label may have been kept on purpose for the second pull request.

**Found clean:** the placement of #382 and #384, the 29 placed and their counts, no real dependency behind the waits dropped from moves 8, 12 and 14, move 10's wait on move 5, the claims about the code, no issue ready to close. For #85, #257, #288, #336, #352, #65, #335 and #365 the bodies were read but each ask was not probed.

## Files the plan names

planning/backlog.md
R/frs_habitat.R
R/utils.R
R/frs_cluster.R
R/frs_order_child.R
tests/testthat/test-frs_habitat.R
tests/testthat/test-frs_habitat_connect.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
docker/load.sh
