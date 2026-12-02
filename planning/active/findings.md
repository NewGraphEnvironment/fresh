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

Every overlap is float noise under 4.2 mm. A point placed exactly at a segment's start is the one that matches two segments.
Group totals (all overlap sizes): ADMS 3,693, BABL 8,974, BULK 10,430, LKEL 738, MORR 8,354.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Downstream half of the live test found 0 features | `fwa_downstream()` leaves out the point's own stream; the fixture now adds the group's ancestor-wscode segments |

## The overlap reproduced (Phase 1, local fwapg, 2026-12-02)

Fixture: ADMS blue line 356172286. Segment 700243221 starts at 343.867921 m, and 700243248 below it ends at 343.868631 m, so they overlap by 0.7 mm. A point at 700243221's start sits in both segments.
- Upstream on main: COUNT 4 and 787.6 m, against 2 and 393.8 m of distinct features.
- Downstream on main: 974 and 400,716.1 m, against 487 and 200,358.1 m.
- Every segment on this line has the same wscode and localcode, and `fwa_downstream()` leaves out the point's own stream. So the downstream half of the fixture also needs the group's ancestor-wscode segments.
- link's form (`where = "ref.linear_feature_id = <a>"`) already passes on main. That restriction is link's workaround.
