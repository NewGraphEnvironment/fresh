# Findings — frs_aggregate() double-counts a point that sits where two FWA segments overlap (#333)

## Issue context

**If we do it:** `frs_aggregate()` counts each point's upstream features once wherever FWA segments overlap. **If we never do:** a point where one segment starts before the previous one ends gets every feature upstream of it summed twice, silently. In ADMS and BULK that is 2 of 9,192 crossings; province-wide, 225 modelled crossings.

## What happens

`frs_aggregate()` (v0.56.0, unchanged since v0.55.1) finds each point's segment with

```sql
JOIN whse_basemapping.fwa_stream_networks_sp ref
  ON ref.blue_line_key = p.<blk>
 AND p.<measure> >= ref.downstream_route_measure
 AND p.<measure> <  ref.upstream_route_measure
```

then joins features with `fwa_upstream(ref.wscode, ref.localcode, f.wscode, f.localcode)` and groups by the point's id. FWA segments can overlap: a segment's `downstream_route_measure` is sometimes below the previous segment's `upstream_route_measure`. A point at such a start matches **two** `ref` rows, so each upstream feature joins twice, and every sum in `metrics` doubles.

Measured in link#478's code review: with every segment of a scratch copy marked as spawning, modelled crossing `1000100373` (ADMS) summed 0.2753 km against 0.1376 km of distinct upstream segments, exactly double; `1000103592` 3.120 against 1.852 km.

## How link works around it

link (`lnk_aggregate()`, link#478) resolves each point to one segment first, the one holding the measure with the highest start (then the lowest id), and passes `ref.linear_feature_id = p.ref_lfid AND ...` in `where`. A test in link (`test-lnk_aggregate.R`, "a crossing where two FWA segments overlap is counted once") finds an overlap in ADMS and fails without that restriction.

## Options

1. Resolve `ref` inside `frs_aggregate()` with a `LATERAL ... ORDER BY downstream_route_measure DESC, linear_feature_id LIMIT 1`, the same rule `frs_point_snap()` and fwapg's tie-break use on one stream.
2. Leave it and document the overlap, so callers restrict `ref` through `where` as link does.

Option 1 would let link drop its workaround.

## FWA overlap magnitudes (local fwapg, 2026-12-02)

Pairs on one blue line where segment a's start lies inside segment b's `[downstream, upstream)` range, ADMS + BULK:

| overlap (m) | pairs |
|---|---|
| < 1e-9 | 17 |
| 1e-9 to 1e-6 | 27 |
| 1e-6 to 1e-3 | 13,313 |
| 1e-3 to 4.1e-3 | 766 |

In these two groups every overlap is float noise under 4.2 mm. Province-wide (code-check round 1, same predicate): 1,563,719 pairs across 246 groups, 68,524 of them at 1 mm or more, the largest 9.27 mm, none at 1 cm. A point from a segment's start up to the end of the segment below it matches both.
Group totals (all overlap sizes): ADMS 3,693, BABL 8,974, BULK 10,430, LKEL 738, MORR 8,354.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Downstream half of the live test found 0 features | On the fixture's line every segment's wscode equals its localcode, so `fwa_downstream()` finds none of the line's own segments; the fixture now adds the group's ancestor-wscode segments |

## The overlap reproduced (Phase 1, local fwapg, 2026-12-02)

Fixture: ADMS blue line 356172286. Segment 700243221 starts at 343.867921 m, and 700243248 below it ends at 343.868631 m, so they overlap by 0.7 mm. A point at 700243221's start sits in both segments.
- Upstream on main: COUNT 4 and 787.6 m, against 2 and 393.8 m of distinct features.
- Downstream on main: 974 and 400,716.1 m, against 487 and 200,358.1 m.
- Every segment on this line has wscode equal to localcode, so `fwa_downstream()` finds none of the line's own segments (on a stream with tributaries it would find those below the point). So the downstream half of the fixture also needs the group's ancestor-wscode segments.
- link's form (`where = "ref.linear_feature_id = <a>"`) already passes on main. That restriction is link's workaround.

## link's suite, main against the branch (Phase 3, 2026-12-02)

link `origin/main` f0b02ad7 was run with fresh installed from main (749e141) into one temporary library and from the branch (ad9a009) into another, against the local Docker fwapg (`testthat::test_local`, about 16 min per side).
- Both sides: 1,676 tests, 7,367 passes, 0 failed, 0 errors, 11 skipped. Every test's counts are identical between the two.
- `test-lnk_aggregate.R`'s "a crossing where two FWA segments overlap is counted once (#478)" passes on both. link names the point's segment through `where` with the same rule fresh now uses, so its output cannot change.
- Not run here: a full link pipeline per group, which needs link's provincial persist schema. link's `data-raw/pretest_run.sh` is the gate when link moves its fresh pin.
- Filed link#564 to drop the `ref_lfid` restriction once the pin reaches this release.

## Vignette (Phase 3)

All six points cached in `inst/extdata/byman_ailport_habitat.rds` (`$agg`: five Byman crossings and the subbasin total) lie inside exactly one segment on the local fwapg. The cached numbers stand, and no regeneration is needed.

## Cost and effect, every ADMS segment start (Phase 3, local fwapg, idle server)

`data-raw` is not involved: the measurement was a psql script in the session scratchpad. Points: the start of each of ADMS's 11,520 segments. Features: the same 11,520 segments in a temp table with GiST and btree on `wscode_ltree`. Metric: `COUNT(*)` upstream. Runs interleaved A B B A:

| SQL | run 1 | run 2 |
|---|---|---|
| old range join | 6.86 s | 6.55 s |
| new LATERAL | 4.04 s | 4.00 s |

The new SQL is about 40% faster.

What changes:
- 3,522 of 11,520 segment starts had a different count. In 1,756 the old count was exactly double. In the rest, the overlapping segment's codes differ, and the old count summed both walks.
- 1,463,092 of the old query's 4,398,030 joined rows (33%) were extra.
- 9 points returned a row before and return none now. Each sits at the start of a segment with a NULL `localcode` (unmapped; edge type 1100 for 7 of them, 1350 for 2), and float overlap also put it in the mapped segment below, whose walk it used to borrow. It now resolves to its own segment, whose upstream walk finds nothing with a NULL local code, as it already did for any other point on such a segment. (A downstream walk from such a segment can still find rows, through `fwa_downstream()`'s arm that does not read the local code.) link resolves these the same way.
- Every segment start now resolves to its own segment (0 exceptions).

So among points at segment starts the miscount is common (3,522 of ADMS's 11,520). The issue's counts are of crossings, a different population.
