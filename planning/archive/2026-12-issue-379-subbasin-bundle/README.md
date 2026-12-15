## Outcome

Backlog move 16 (batch 18: #376, #372): the `subbasin-query` vignette's bundle, `inst/extdata/subbasin_data.rds`, was rebuilt with `data-raw/vignette_subbasin_query.R` (unedited) on the habitat rules fresh bundles now, and the vignette says so with no version qualifier. The database that holds the road, forest service road and railway layers also supplied the fish observations, because the local fwapg's observation view exists and holds no row. A second run of the script printed `unchanged`. The vignette gained the 10 km rule for lake rearing, the size of the lake rearing class, and one unit per count (streams, not rows). Code-check took six rounds: rounds 2, 4 and 5 found defects in the prose, and rounds 4 and 5 found them inside the previous round's fix (a quantifier like "every" or "each" in a new sentence, false for part of its population). The sentence was cut back to what was measured rather than reworded a third time, and an enumeration over the quantifier words in the branch's vignette text ended the loop. Lesson: a new prose sentence that says "each" or "every" about the habitat rows needs its population counted first (2,167 stream segments, 3,262 pieces, 539 with a class).

## Measurement

Old bundle (from git) against the rebuilt one, one row per piece unless a stream is named:

- Unchanged: streams 2,167, lakes 89, wetlands 323, crossings 341, falls 4, roads 146 and highways 32, forest service roads 19, railway 10. So no FWA release difference and the layers read the same.
- Habitat: the same 3,262 pieces over the same 2,167 streams. Lake rearing class 74 -> 10 pieces and 37.4 -> 0.5 km; Rearing 193 -> 259 pieces and 50.6 -> 80.0 km; Spawning 270 -> 270 and 119.1 km both; pieces with a class 537 -> 539 (496 -> 499 streams). Lake-only pieces 74 -> 10; pieces both rearing and lake rearing 0 -> 110. So the "Lake rearing" class stays in the map but is now barely visible, and the vignette says so.
- The 10 km spawning check: the whole Bulkley River watershed group classified with `frs_habitat(aoi = "BULK")` under another label and cut to the area's 2,167 streams. 0 of 2,167 streams differ on piece count, length, `accessible`, `spawning`, `rearing` or `lake_rearing` (largest difference 0 m; totals over the area, in metres: length 964,725, accessible 478,442, spawning 119,143, rearing 199,187, lake rearing 41,547 on both sides). The group run's working tables were dropped.
- Fish observations: 102 -> 117 rows, coho 8 -> 27. All 102 old `fish_observation_point_id`s are in the new set at the same blue line key and measure, but only 42 carry the same species and 37 the same date, so the id marks a location and the observation recorded there differs between the two bcfishobs builds; 15 locations are new. The vignette reads its counts from the bundle, so the prose follows; the older source is accepted output, as in batches 12 and 17.
- Tests on the local fwapg: FAIL 0, PASS 3260, SKIP 8 (nothing reads the bundle). `pkgdown::check_pkgdown()` clean. The diff touches only the bundle, the vignette and `planning/`, so link's outputs cannot move and no link run was needed.

## Evidence

`findings.md` (Phase 1 readings and Phase 2 measurements) holds the readings and where each fish observation group came from, named "first database" and "layers database" only. Review findings are `review-round1.md` to `review-round6.md` and the verdict `review-verdict.md`. The comparison and the whole-group classification were scratch scripts and are not committed; their numbers are above.

Closed by: the pull request for branch 379-backlog-move-16-the-subbasin-query-bundl
