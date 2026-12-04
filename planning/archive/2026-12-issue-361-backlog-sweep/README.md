## Outcome

The 2026-12-04 backlog sweep, built from its parked plan after the owner's go. One issue was unplaced: #353, a whole-group `frs_habitat_classify()` from a streams table with no `linear_feature_id` that writes NULL parents into a target that has the column. It joins move 10 (#355) as batch 15, "whole-group persist key", rather than move 5, which it was found during. `planning/backlog.md` gained a `**Verified:**` paragraph, move 10's widened row, Order row 15 and the `### 15.` section; #355 was retitled and gained a Batch 15 section. No new move and no closures. All 37 issues of the frozen set are placed (#361 exempt as the sweep's own issue). Two issues filed after the set was frozen, #362 and #365, are left for the next pass. The next move is still #322, move 5's second PR.

## Measurement

- Coverage: 37 of 37 frozen issues placed; `unplaced` prints only the exempt #361.
- Every open move ticks cleanly on a copy; `lanes` changed only the existing `CLASH 5 10`, which gained `research/id_segment_identity.md`.
- #353's premise, re-read on `origin/main` at e3186ad: `.frs_persist_delete_key()` returns `watershed_group_code` before the `linear_feature_id` comparison; it has four callers; the `near_river` writer already refuses a one-sided column; link reaches no whole-group branch.
- `/code-check branch`: three rounds; round 2 found one false quantifier in the plan's placed count (a sentence already reworded once at the Plan review), cut rather than reworded again; round 3 enumerated all 80 quantified or counted sentences and found each true. Verdict: `review-verdict.md`.

Closed by: the pull request for branch 361-backlog-sweep-2026-12-04
