## Outcome

`frs_aggregate()` placed each point on every FWA segment whose `[downstream_route_measure, upstream_route_measure)` range held its measure. Consecutive segments on a blue line can overlap by up to 9.27 mm, so a point at or just above a segment's start matched the segment below it too, and each feature upstream or downstream joined once per matching segment. `ref` is now a `CROSS JOIN LATERAL` that takes one segment: the highest `downstream_route_measure`, then the lowest `linear_feature_id`. That is the tie rule of `frs_point_snap()` and fwapg, and the one link's `lnk_aggregate()` already used to work around the bug, so link's output cannot change. The fact about FWA (overlaps, gaps, and the rule a range join needs) is in `research/fwa_point_snap.md`, "A measure two segments hold".

What was learned:
- The doubling is common among points at segment starts. In ADMS that is 3,531 of 11,520, far more than the issue's crossing counts.
- A point at the start of an unmapped segment (no local code) used to borrow the walk of the mapped segment below it. It now returns no upstream row.
- Most review findings were prose stated wider than the set it was measured on. The help page said overlaps were sub-millimetre and listed the no-row cases as if complete. The planning notes said "every metric doubles" and "fwa_downstream() leaves out the point's own stream". Five `/code-check` rounds ended on an enumeration of every claim sentence the branch adds. No round found a code defect.

## Measurement

On the local docker fwapg, 2026-12-02:
- **Overlaps province-wide:** 1,563,719 pairs in 246 groups; 68,524 at 1 mm or more; the largest 9.27 mm. In ADMS + BULK, 14,123 pairs, all under 4.2 mm. Gaps: 68,222 boundaries at 1 mm or more, the largest 35.65 m.
- **The live test's fixture** (ADMS blue line 356172286, a 0.7 mm overlap): on main, upstream 4 features / 787.6 m against 2 / 393.8 m distinct, and downstream 974 / 400,716.1 m against 487 / 200,358.1 m.
- **Every ADMS segment start (11,520), upstream `COUNT(*)`, old SQL against new:**
  - Timings, interleaved A B B A on an idle server: 6.86 / 6.55 s old, 4.04 / 4.00 s new.
  - 3,531 results changed: 3,522 counts, 1,756 of them exact doubles, and 9 points with no row now (edge type 1100 for 7, 1350 for 2).
  - Joined rows went from 4,398,030 to 2,924,693, so 1,473,337 (33.5%) are gone.
- **link's suite:** link main f0b02ad7, run against fresh main and against this branch, each from its own temporary library. Both sides: 1,676 tests, 7,367 passes, 0 failed, 11 skipped, identical test by test.
- **fresh's suite:** 0 failed, 2,968 passed, 6 skipped.
- **Vignette:** the six cached Byman–Ailport points each lie in one segment, so the cached numbers stand.
- **The wrong turn:** the first downstream fixture found 0 features. Every segment on that blue line has wscode equal to localcode, so `fwa_downstream()` finds none of the line's own segments. The fixture now adds the group's ancestor-wscode segments.

## Evidence

No run logs were committed. The measurements came from SQL run in the session; the queries that produced the overlap and gap counts are quoted in `research/fwa_point_snap.md`, and the ADMS comparison's method is in `findings.md`.

Closed by: the pull request for branch 333-frs-aggregate-double-counts-a-point-that
