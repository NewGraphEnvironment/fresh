# Findings — Backlog move 16: the subbasin-query bundle on the synced habitat rules (#379)

## Issue context

Move 16 of `planning/backlog.md` (#378), batch 18: members #376 (rebuild the `subbasin-query` bundle) and #372 (closes with this piece). The body's plan and "Decided at the gate" are copied into `task_plan.md`.

## Plan-time readings (2026-12-15)

- The committed bundle `inst/extdata/subbasin_data.rds`: streams 2167, lakes 89, wetlands 323, crossings 341, falls 4, fish observations 102, habitat rows 3262 (Lake rearing 74, Rearing 193, Spawning 270, none 2725); roads 146, highways 32, forest service roads 19, railway 10.
- Nothing reads the bundle but the vignette (`grep`): no test, no other script.
- The local fwapg's bcfishobs view exists and holds 0 rows (probed 2026-12-15), so the fish observations come from the layers database. The baseline bundle's habitat has 3,262 rows over 2,167 `linear_feature_id`s; rows and streams are different units.
- Rules file last changed on `main` at b221f9d4.
- The layers database the owner chose holds the three layers, the bcfishobs view and the FWA stream network with rows; its Bulkley group has 32,472 stream segments, as the local fwapg does.
- `NEWS.md` lines 3 and 9 say the vignette shows the rules up to 0.60.1 until rebuilt; `/gh-pr-merge` writes the NEWS line and replaces them.

## Errors Encountered

| Error | Resolution |
|-------|------------|
