## Checklist read

Read the prose of the H3s under `## Mechanisms` in code-check.md: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output" in full; the remaining ten mechanism H3s ("A guard's scope, escape hatches, and remedies" through "One fact derived twice") by heading and first sentence only (10 not read in full). Table rows skipped. Index read from file.

## Scope

`git show 427ae3eb -- R/ NEWS.md`; the roxygen block of `frs_habitat_connect()` (R/frs_habitat.R:1264-1364) and its body (1365-1538); `frs_cluster()` and its three internals (R/frs_cluster.R); `.frs_known_segments()`, `.frs_range_pred()`, `.frs_truthy_sql()` (R/utils.R); `.frs_connected_waterbody()` (R/frs_habitat.R:2015); NEWS #189; man/frs_habitat_connect.Rd (regenerated, matches the source). Read only; no tests run.

## Findings

- **[severity: bug]** R/frs_habitat.R:1283-1284 (man/frs_habitat_connect.Rd:88) — "The trigger reaches the rearing cluster alone; the spawning and bucket checks read modelled habitat." The known table is passed only to the rearing `frs_cluster()` call (1437), but the spawning check runs after it in the same loop iteration and reads `rearing` as the rearing cluster left it: the generic arm calls `frs_cluster(label_connect = rc_target)` (1504), and the waterbody arm, `.frs_connected_waterbody()`, reads `hr.rearing IS TRUE` in both phases (R/frs_habitat.R, its `rearing_segs` CTEs) and can also set `spawning = TRUE` in its additive step. So a rearing cluster kept only by known spawning can then keep spawning, or add it, that would otherwise be cleared, and the bucket pass reads that final `spawning`. With `known` given, `spawning` (and through it the lake/wetland buckets) changes for any species that takes the trigger and has a spawn rule with `requires_connected` plus `cluster_spawning = TRUE`. That holds for the bundled parameters: SK has `cluster_rearing = TRUE`, `cluster_spawning = TRUE` and spawn rules with `requires_connected: rearing` (waterbody arm, L), and the default `known_species = NULL` gives it the trigger. The sentence is true only when no triggered species has a spawning check (as in the second example, whose `known_species` excludes SK, and as in the test fixture, which sets `cluster_spawning = FALSE` for every species), and it does not say so. A reader takes it to mean `known` cannot change `spawning`, the opposite of what happens for sockeye under the defaults. Either name the condition (the spawning check reads the rearing the trigger kept, for a species with `cluster_spawning` and `requires_connected: rearing`) or cut the second half of the sentence.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" (every connect fixture has `cluster_spawning = FALSE`, the axis the claim depends on)

## Round 5's three items

1. `@param known_upstream`: "(the default when `cluster_direction` is empty)" is gone from R/frs_habitat.R and man/frs_habitat_connect.Rd. No other copy in R/, NEWS.md, CLAUDE.md or the vignettes.
2. The recipe paragraph: the "reproduces" / "as the bundled parameters cluster every species" claim is gone; it now names the second example's settings and "Three differences no argument removes". No copy remains (grep for "reproduce" and "cluster every species" over R/, NEWS.md, CLAUDE.md, vignettes, the two Rd files finds only unrelated older uses).
3. NEWS #189: the reproduction claim and its qualifier are gone; it states which species and check bcfishpass reads known spawning in.

## Other sentences walked, holding

- Description, rearing clause (needs `cluster_rearing` and rules): holds (1421, 1427). Spawning clause (`requires_connected` and `cluster_spawning`): holds (1450). Bucket clause: holds (1523-1535, no `params_fresh` row needed).
- Indicator values (`1`, `t`, `true` count; `-1`, `-4`, empty do not): holds (`.frs_truthy_sql`).
- `range_mode` matching, as in the overlay: holds (`.frs_range_pred` shared).
- bcfishpass block mapping: rearing-downstream-of-spawning = spawning upstream of the cluster = the upstream check: holds against `extra_up` / `p2_extra`.
- "any `1` triggers here": holds (DISTINCT over rows filtered by truthiness). "an inaccessible segment has no `rearing` to keep": holds (the cluster never sets `rearing` TRUE). "this function does not" write coho known rearing: holds, whatever `known_col` names.
- `@param known` columns and "An empty table changes nothing": holds (validation 1391-1404; an empty temp table makes every added EXISTS false and `AND NOT EXISTS` true).
- `@param known_species` NULL = every species in `species` with `cluster_rearing`: holds (1405-1408).
- `@param known_upstream`: "both" gives downstream check plus protection (`p3`, `p1_extra` on `has_extra` alone), "downstream" gives the downstream check (`connect_extra` unconditional), "upstream" gives nothing (`extra_up` NULL): holds. `NA` is mapped to "upstream" at 1428 and so takes nothing, consistent with the "upstream" case; `""` errors in `frs_cluster()`'s `stopifnot` (accepted, fresh#349).
- lfid arm: `.frs_known_segments()` carries `linear_feature_id` when the streams table has it, `frs_cluster()` requires it of the extra table only when both tables carry it: consistent with `@param connect_extra`.
- `@return` invisible conn: holds (accepted).
