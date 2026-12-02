# FWA waterbody keys can span several polygons

**Verified:** 2026-12-02, local fwapg (`whse_basemapping`); first measured 2026-10-07 · **Issues:** #237, #250, #316 · **Produced by:** `data-raw/waterbody_key_polygons_check.R` -> `data-raw/logs/waterbody_key_polygons_316/summary.csv`; the NATR BT figure from a review probe recorded in `planning/archive/2026-10-issue-237-wetland-floor-rear/review-p3-round1.md`

`waterbody_key` is not unique in the FWA polygon tables. Any per-key area test has to decide what "the wetland's area" means.

| table | polygons | keys | keys with > 1 polygon | max polygons per key | keys straddling 1 ha | keys straddling 0.5 ha |
|---|---|---|---|---|---|---|
| `fwa_wetlands_poly` | 375,178 | 333,526 | 19,510 | 1,688 | 6,730 | 3,085 |
| `fwa_lakes_poly` | 386,025 | 386,014 | 9 | 3 | 2 | 2 |
| `fwa_manmade_waterbodies_poly` | 1,812 | 1,812 | 0 | 1 | 0 | 0 |

"Straddling" means the key has one polygon under the threshold and another at or over it. No polygon has a NULL key in any of the three tables. The 2026-12-02 re-measurement matched every 2026-10-07 key count for wetlands and lakes.

**How fresh tests area.** Of the `waterbody_type` codes a rule accepts (L, R, W), the two that carry an area floor read the tables `.frs_waterbody_tables()` names: W is wetlands, and L is lakes and manmade waterbodies (#250). The floor is read through `.frs_rule_ha_min()` in three places, and they apply it in two ways:

- `.frs_rule_to_sql()` in `R/utils.R` and the lake / wetland bucket predicates in `R/frs_habitat_predicates.R` compile it to `s.waterbody_key IN (SELECT waterbody_key FROM <poly> WHERE area_ha >= floor)`, one subquery per table. That admits a key when **any** of its polygons meets the floor, not the summed or largest area.
- The waterbody-connected spawning pass (`.frs_connected_waterbody()` in `R/frs_habitat.R`) passes it to its upstream cluster gate (Phase 2), which under the default `lake_adjacent: true` tests polygons, not keys: a spawning cluster upstream of a rearing waterbody counts only when a polygon within 2 m of it meets the floor itself. So on a straddling key, a cluster beside only the small polygon gets no credit there, although the rule admits the key. The pass's downstream trace from rearing waterbody outlets (Phases 1 and 3) starts from rearing segments by key and tests no polygon, and `lake_adjacent: false` drops the polygon test.

**What that means for an analysis.** A query that asks "is this segment in a wetland under the floor?" must use the complement of the rule's test: a key with no polygon `>= floor`, i.e. `NOT EXISTS`. Writing `area_ha < floor` instead flags straddling keys the rule admits. For #237's measurement (2026-10-07, not re-run here: it needs a habitat run), that overcounted residual small-wetland rearing by 139 of 899 segments (NATR BT).
