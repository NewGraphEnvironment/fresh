## Outcome

Rebuilt the `fwa-network-query` vignette bundle on the habitat rules fresh bundles (the rules PR #348 synced) and removed the "up to version 0.60.1" sentence from that vignette. Phase 1 measured two things before the rebuild: coho's lake rule now also feeds `rearing`, so the "Lake rearing" class shrank (59 segments, was 289) but did not vanish, and no script change was needed; and the 10 km connected-spawning check, which reads spawning only among the job's own segments, costs nothing in either vignette area. The vignette now says that, and that a piece both rearing and lake rearing is counted once, as rearing. The `subbasin-query` half could not be built: its script reads road, forest service road and railway layers from a second database and none reachable held all three, so it was split to fresh#376, and `vignettes/subbasin-query.Rmd` is left as on `main` (its sentence stays true until its bundle is rebuilt). No file under `R/`, `tests/` or `man/` changed, so link's outputs cannot move.

## Measurement

Coho, falls blocking access, each area classified area-limited (as `vignette_habitat_run()` does) and over the whole Bulkley group, compared on `linear_feature_id` in metres per flag: 0 of 8,876 (`fwa-network-query`) and 0 of 2,167 (`subbasin-query`) segments differ on `accessible`, `spawning`, `rearing` or `lake_rearing`, so the 10 km limit loses nothing, subbasin area (cut at both ends) included. Lake-only segments (`lake_rearing` and not `rearing`): 59 and 10, against 289 and 74 in the old bundles. That turned the plan's open question (does the "Lake rearing" class vanish?) into a number, and the answer fixed the decision to change no script. `fwa-network-query` bundle: Spawning 1,184 (unchanged), Rearing 1,022 to 1,296, Lake rearing 289 to 59, accessible 2,021.9 km unchanged. `devtools::test()` on a local fwapg: FAIL 0, SKIP 8, PASS 3260. Wrong turns kept in `findings.md`: `frs_network()` with one table returns the sf, not a list.

## Owed

- #372 stays open for #376; close it there (the PR body names `Closes #374` only)

Closed by: the pull request for branch 374-backlog-move-15-vignette-bundles-on-the
