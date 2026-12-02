# Code check, round 2: `git diff origin/main...HEAD` (#333)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows and evidence blocks skipped. That is all fourteen: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" and "One fact derived twice". The stand-alone rules, Security and Spreadsheets/PDF were read from the index only.
- code-check-r.md: 6 headings read: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A database driver's value is not a base R type — and it fails twice", "`expect_gt()` and friends take no `info` argument", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block" and "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". The other headings were not read; they name tools this diff does not use.
- code-check-spatial.md: 4 headings read: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's" and "A relation between FWA watershed codes is not a place". The others were not read.
- code-check-shell.md: no heading read. The diff holds no shell code.

## What was checked, with results

All on the local fwapg, 2026-12-02.

- **Round 1's fix, the overlap size.** Province-wide, with the pair predicate in findings.md: 1,563,719 pairs in 246 groups, 68,524 at 1 mm or more, 0 at 1 cm or more, the largest 9.266 mm. "Up to about a centimetre" in `@details` and the `.Rd`, "under 1 cm" in task_plan.md and the province-wide figures in task_plan.md and findings.md all match. The ADMS + BULK bins (17, 27, 13,313, 766; largest 4.107 mm) and the per-group totals (ADMS 3,693, BABL 8,974, BULK 10,430, LKEL 738, MORR 8,354) match too.
- **link's call.** link `main` is still f0b02ad7. `lnk_aggregate()` resolves `ref_lfid` with the same LATERAL: same table, the same `>=` / `<` range, the same `ORDER BY` and `LIMIT 1`. `ref` is `s.*`. So link's `where` names the row fresh now picks, and its output cannot change.
- **The ADMS cost and effect numbers, re-derived.** Old and new SQL over all 11,520 ADMS segment starts, `COUNT(*)` upstream: 4,398,030 against 2,924,693 joined rows; 3,522 counts differ among points present in both, 1,756 of them exactly double; 9 points lose their row and none gain one. The 1,463,092 "extra" rows are the total drop less the lost points' 10,245 rows. All of this matches findings.md except the edge types (finding 2).
- **The vignette points.** Each of the six cached `$agg` points lies in exactly one segment.
- **The tests.** `test-frs_aggregate.R` ran with `NOT_CRAN=true` against the local fwapg: 41 expectations, 0 failed, 0 errors, 0 skipped. No `info =` goes to `expect_gt()`. Both new ORDER BYs end on `linear_feature_id`, which is unique.

## Findings

- **[severity: fragile]** R/frs_aggregate.R:40-42 (and man/frs_aggregate.Rd:70-72): the last sentence of the new `@details` gets wrong which points return no row, in three ways.
  - **"whose segment has no local code ... returns no row" is false for `direction = "downstream"`.** `fwa_downstream(a_ws, a_loc, b_ws, b_loc)` has a second arm, `b_ws = b_loc AND a_ws != b_ws`, that never reads `a_loc`. With a NULL local code the first arm is NULL, so the result is TRUE for the bottom segment of each ancestor watershed code. Measured through `frs_aggregate()` itself, from a point 1 cm above the start of ADMS segment 700243343 (edge type 1100, NULL `localcode_ltree`) with ADMS segments as features: `"upstream"` returns 0 rows and `"downstream"` returns 1 row with `n = 2`. findings.md's "yields no row" was measured upstream only, so it is right as written there. The help page states the claim for both directions.
  - **"(an unmapped side channel)" names the best-known member of the set, not the set.** Province-wide, the segments with a NULL `localcode_ltree` are mostly construction lines: 170,659 of edge type 1400 (other flow / inferred connection) and 71,535 of edge type 1450 (connection), against 50,280 of 1100 and 33,064 of 1350.
  - **"no segment holds (past the top of its blue line)" leaves out gaps.** FWA's float noise leaves gaps between consecutive segments as often as it leaves overlaps. Taking each segment's start against the highest `upstream_route_measure` below it on its blue line: 68,222 boundaries have a gap of 1 mm or more, and one gap is 35.65 m (an LMUS blue line, edge type 1450). A point in a gap matches no segment and returns no row. That includes a point placed at a segment's own `upstream_route_measure`. This is pre-existing behaviour, since the candidate set is unchanged, but the new text gives "past the top" as the only cause.
  - Suggested fix: scope the local-code clause to upstream, describe the set by its definition ("a segment with no local code"), and name gaps as well as the top of the line. The SQL is right.
  - **Rule:** code-check-spatial.md "FWA `upstream_route_measure` misses the next segment's start" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:87: "edge types 1100, 1350, 1450" for the 9 points that now return no row. Re-derived by the same old-against-new comparison over ADMS segment starts, the 9 segments are edge type 1100 (7) and 1350 (2). None is 1450. The archive README is built from this file, so the wrong list would become the permanent record.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/progress.md:16: "The test file's 24 assertions pass". The file holds 41 expectations, and all of them pass (above). 24 is the count in the blocks that existed before this branch: 41 less the new unit test's 6 and the live overlap test's 11. So the Phase 2 record, as written, leaves out the tests the phase was meant to prove.
  - **Rule:** code-check.md "One fact derived twice"

No bug found in the SQL change, in the tests, or in round 1's fixes to the overlap size. No private fact found in the diff.

index, diff and changed files read from file
