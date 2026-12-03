# Code check, round 3 (fresh#323, `git diff 17b17718...HEAD` at 61a869e7, excluding `man/` and `planning/`)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Standalone rules not read (none applies past the mechanisms).
- code-check-spatial.md: 5 headings read ("FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence"); the rest not read (no terra, sf, GDAL or bcdata in the diff).
- code-check-r.md: 6 headings read ("A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "Postgres row order is never fixed unless the query fixes it, ...", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "A `data-raw/` script must load the source tree, not the installed package", "testthat counts an uncaught error under `error`, not `failed`", "Regenerated binaries churn git even when nothing changed"); the rest not read.
- code-check-shell.md: no headings read (the diff has no shell).

## Round 1's mechanism

The wrong assumption was that **two Freshwater Atlas measures naming one boundary are equal**: that a segment's `upstream_route_measure` is the next segment's `downstream_route_measure`, so a strict inequality separates "touches" from "overlaps". The fixtures could not show this because every measure in them was a whole metre, set as `drm + length_metre`. Measured again here on the local fwapg (`fwa_stream_networks_sp`, a `lead()` over each blue line): of 3,124,152 boundaries, `upstream_route_measure` lies past the next start at 1,563,719 (50%), by at most 9.27 mm; it falls short at 1,560,423, mostly by sub-millimetre noise (one gap is over 1 m). The 1 cm margin covers the largest overshoot.

Where else the mechanism could reach:

- **Code.** Every range comparison in the diff goes through the one builder, `.frs_range_pred()`: the bridged overlay and `.frs_known_segments()` both call it. `"contain"` is exact by design (accepted). `"contain_round"` matches bcfishpass's own join (`load_habitat_known.sql` at 7bafb952: `ROUND(x::numeric)` on both sides, confirmed). `.frs_cluster_up_pred()` writes the same `cm.downstream_route_measure < conf_m` text as before. The downstream EXISTS matches on `linear_feature_id`, not on measures. No other measure comparison was added.
- **Tests built on whole-metre or exact measures.** `.hc_fixture()` (`test-frs_habitat_connect.R`) and `.bkt_seg()` set `urm = drm + length_metre` exactly, and the `.frs_known_segments()` overlap case passes because of a 0.4 m offset, not millimetres. They test the shared builder, though, and that builder's millimetre case is pinned by overlay segment H. So no defect is hidden.
- **Prose.** Listed below. Each claim was checked against the code, bcfishpass at 7bafb952 and link's `origin/main` (143ab167, fetched 2026-12-03).

## Findings

- **[severity: fragile]** R/frs_habitat_overlay.R:134 (and its rendered man/frs_habitat_overlay.Rd:65): the `@param range_mode` line still describes `"overlap"` as "(any shared length)". That was the definition before round 1. Commit 61a869e7 updated the Range rules section, NEWS, and the roxygen in `.frs_range_pred()`, but missed this line. The code (`R/utils.R`, `overlap = "%s.%s > %s.%s + 0.01 AND %s.%s < %s.%s - 0.01"`) does not take a segment that shares 1 cm or less of a range end. A reader of the argument list, which is the part people read, is told it does. It is the round-1 defect's own restatement surviving the fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:8: "No existing call changes: `frs_habitat()` and every default send the same SQL as before" is false for this release. `frs_habitat()` reads the bundled `parameters_fresh.csv` when `params_fresh = NULL` (R/frs_habitat.R:309), and line 4 of the same NEWS section changes that file. Bull trout now runs `frs_cluster()` (extra statements), and the spawning floor is now 0, which changes the classify predicate. The SQL baseline (`helper-sql_baseline_323.R`) pins a hand-built `pf`, not the bundled file, so it cannot see this. The sentence holds only for the #189 arguments at their defaults with the same `params_fresh`, and as written it contradicts line 4's "This changes output".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:4: "A `frs_habitat()` or `frs_habitat_classify()` run on the bundled defaults gains low-gradient spawning, and bull trout rearing with no spawning connected to it is removed." The first clause holds for both functions, since `frs_habitat_classify()` reads `spawn_gradient_min` (R/frs_habitat_classify.R:196-228). The second does not hold for `frs_habitat_classify()`, which runs no clustering: `frs_cluster()` is reached only through `frs_habitat()` → `.frs_run_connectivity()` → `frs_habitat_connect()` (R/frs_habitat.R:566, 706). A `frs_habitat_classify()` caller's bull trout rearing is unchanged by the `cluster_*` change.
  - **Rule:** none

- **[severity: fragile]** R/frs_habitat.R:1269-1270 (roxygen of the newly exported `frs_habitat_connect()`): "spawning not connected to rearing loses `spawning` (when a spawn rule carries `requires_connected`)". The code also requires `params_fresh$cluster_spawning` to be TRUE (R/frs_habitat.R:1443, `if (has_rc && isTRUE(fp$cluster_spawning))`), and in the bundled CSV only KO and SK set it. So a CO, CH, ST or BT spawn rule with `requires_connected` filters nothing, while the exported page says it does. The other two conditions in that paragraph (`cluster_rearing` for rearing; `requires_connected: spawning` for the lake and wetland buckets) match the code.
  - **Rule:** none

## Checked, holds

- `.frs_range_pred()` roxygen: "overshoots ... at about half of all boundaries, by up to about 9 mm". Measured 50% and 9.27 mm (above). The overlay roxygen's "often lies a little past" agrees.
- NEWS:6 "any shared length of more than 1 cm": everything sharing more than 1 cm is taken. The converse misses only a sub-centimetre segment lying wholly inside a range (1 FWA segment of 3.1 M by measure; `frs_break` never makes one, since it splits only past 1 m).
- `round()` on `double precision` rounds half to even and on `numeric` half away from zero: pinned by overlay segment E, which passes.
- bcfishpass claims, read at 7bafb952: known spawning is read in the rearing-on-spawning and rearing-upstream-of-spawning blocks for BT, CH, CO, ST and WCT. The rearing-downstream-of-spawning block reads it for BT only (CH, CO, ST and WCT read `WHERE h.spawning IS TRUE`), and SK reads none. The rearing-on-spawning block has no access join. Known rows collapse by `min()` (values in `data/user_habitat_classification.csv`: 1, -1, -4, empty). CO writes known rearing (line 368). No spawning block tests a gradient floor. The access classes are GRADIENT_25 for BT/CT/DV/RB, GRADIENT_15 for CH/CM/CO/PK/SK and GRADIENT_20 for ST/WCT. BT clusters both ways at 10,000 m, a 5% grade and a 10 m confluence.
- link claims (origin/main 143ab167): `lnk_preflight_fresh.R` pins `.frs_run_connectivity`'s seven formals in order, and `lnk_pipeline_connect.R` calls it through `getFromNamespace()` with `params_fresh = loaded$parameters_fresh`. `lnk_pipeline_classify.R` passes its own `params_fresh` to `frs_habitat_classify()`. link never reads fresh's bundled `parameters_fresh.csv`. It calls `frs_habitat_overlay()` by name with no `range_mode`, and calls `frs_cluster()` nowhere.
- The vignette and `data-raw/vignette_habitat_pipeline.R`: the baseline classifies at 0 and the three scenarios set 0.25%, 0.5% and 0.75%, as the new sentences say. The vignette has no `.Rmd.orig` that could revert the edit.
- `data-raw/sql_baseline_323.R`: `git diff 17b17718 024767ea -- R/` is empty, and DESCRIPTION at 024767ea reads 0.58.0.
- `helper-sql_baseline_323.R`: phase 2 and phase 3 of "both" go through `DBI::dbGetQuery()` (R/frs_cluster.R:605, 678).
- `test-habitat_partition_293.R`, "five statements": the upstream, downstream, and both phases 1, 2 and 3.
- Live runs in a detached worktree at 61a869e7 against the local fwapg: test-frs_habitat_connect.R 19 passed, test-frs_habitat_overlay.R 76 passed, test-sql_baseline_323.R 12 passed, test-frs_params.R 252 passed with 2 skipped; 0 failed and 0 error in each. The worktree was removed, and the checkout's `git status` was unchanged.

index, diff and changed files read from file
