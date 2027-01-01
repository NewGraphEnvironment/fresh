# bcfishpass known habitat: how it joins, and where it enters the rearing model

**Verified:** 2026-12-03 (bcfishpass source read at `smnorris/bcfishpass` commit `7bafb952`, 2026-11-26) · **Issues:** fresh#178, fresh#189, fresh#219, fresh#323 · **Produced by:** the source files named below; the range-rule counts by the query at the end, run read-only against a bcfishpass database; the measure overshoot by a window query over `whse_basemapping.fwa_stream_networks_sp`

## How known habitat is joined to streams

`model/02_habitat_linear/sql/load_habitat_known.sql` joins `user_habitat_classification` rows to `bcfishpass.streams` by **containment with both sides rounded to the metre**, cast to `numeric`, on streams already segmented at the range ends:

```sql
ON s.blue_line_key = h.blue_line_key
AND ROUND(s.downstream_route_measure::numeric) >= ROUND(h.downstream_route_measure::numeric)
AND ROUND(s.upstream_route_measure::numeric) <= ROUND(h.upstream_route_measure::numeric)
```

Not range overlap. The cast matters: `round()` on `double precision` rounds half to even, on `numeric` half away from zero. Where rows covering one segment disagree, the table collapses them with `min()`, so a segment under both a `1` row and a `-1` or `-4` row is not known habitat.

fresh's `frs_habitat_overlay(range_mode = "contain_round")` is this rule; `"contain"` (the default) is exact containment; `"overlap"` is for a network not broken at the range ends.

### The three rules on bcfishpass's own network

Against the 15,696 rows of `bcfishpass.user_habitat_classification` (distinct ranges) on `bcfishpass.streams`:

| rule | segments | km |
|---|---:|---:|
| containment rounded to the metre (bcfishpass's) | 71,589 | 15,242.4 |
| exact containment | 70,858 | 14,985.8 |
| rounded but not exact | 731 | 256.6 |
| strict overlap, not contained after rounding | 933 | 284.4 |
| touching a range end only (closed overlap, not strict) | 7,824 | 2,208.7 |

The rounded rule's 71,589 equals the row count of `bcfishpass.streams_habitat_known`, the table it builds, so the query reproduces bcfishpass's own count. The overlap rows are the strict form with no margin; fresh's `"overlap"` adds a 1 cm margin (below), and these two counts were not re-measured with it.

```sql
WITH k AS (
  SELECT DISTINCT blue_line_key, downstream_route_measure AS kd, upstream_route_measure AS ku
  FROM bcfishpass.user_habitat_classification
), j AS (
  SELECT s.segmented_stream_id, s.length_metre,
    bool_or(s.downstream_route_measure >= k.kd AND s.upstream_route_measure <= k.ku) AS contain_exact,
    bool_or(round(s.downstream_route_measure::numeric) >= round(k.kd::numeric)
            AND round(s.upstream_route_measure::numeric) <= round(k.ku::numeric)) AS contain_round,
    bool_or(s.upstream_route_measure > k.kd AND s.downstream_route_measure < k.ku) AS overlap_open
  FROM bcfishpass.streams s JOIN k ON s.blue_line_key = k.blue_line_key
  WHERE s.upstream_route_measure >= k.kd AND s.downstream_route_measure <= k.ku
  GROUP BY 1, 2
)
SELECT count(*) FILTER (WHERE contain_round), count(*) FILTER (WHERE contain_exact),
       count(*) FILTER (WHERE overlap_open AND NOT contain_round),
       count(*) FILTER (WHERE NOT overlap_open AND NOT contain_round)
FROM j;
```

## Why an overlap rule needs a margin on Freshwater Atlas measures

A segment's `upstream_route_measure` overshoots the next segment's `downstream_route_measure` at about half of all boundaries, by millimetres: ADMS, 3,692 of 7,313 boundaries, at most 4.1 mm; across fresh's segmented streams and the raw FWA, 50% of 3,124,152 boundaries, at most 9.27 mm (fresh#323 code review). So a strict `s.u > k.d AND s.d < k.u` takes the neighbour below a range that starts on a boundary. fresh's `"overlap"` requires the segment to end more than 1 cm above the range's start and start more than 1 cm below its end. The same overshoot is behind `code-check-spatial.md`'s "FWA `upstream_route_measure` misses the next segment's start".

## Where known spawning enters the rearing model

In `model/02_habitat_linear/sql/load_habitat_linear_<sp>.sql`, known spawning is read as `(h.spawning IS TRUE or coalesce(hk.spawning_<sp>, 0) = 1)` from `bcfishpass.streams_habitat_known`. It is a **trigger** for rearing, never written into `habitat_linear_<sp>.spawning`, and not in every block for every species:

| block | BT | CH | CO | ST | WCT |
|---|---|---|---|---|---|
| rearing on spawning streams | read (`_bt.sql:87`) | read (`:86`) | read (`:86`) | read (`:86`) | read (`:86`) |
| rearing downstream of spawning | read (`:181`) | modelled only (`:191`) | modelled only (`:194`) | modelled only (`:189`) | modelled only (`:191`) |
| rearing upstream of spawning | read (`:278`) | read (`:293`) | read (`:297`) | read (`:291`) | read (`:293`) |

`load_habitat_linear_sk.sql` reads no known habitat. In `frs_cluster()`'s terms the middle row is the upstream check (spawning upstream of the rearing cluster). `frs_habitat_connect(known_species = c("BT", "CH", "CO", "ST", "WCT"), known_upstream = "BT", range_mode = "contain_round")` sets those lists for species clustered in both directions.

Three differences no fresh argument removes: the `min()` collapse above (fresh counts any truthy row); bcfishpass's rearing-on-spawning block has no access test (in fresh an inaccessible segment has no `rearing` to keep); and `load_habitat_linear_co.sql:367-386` writes coho's known rearing into `habitat_linear_co`, which fresh does not.

The upstream check also differs, whatever spawning it reads. fresh reads spawning in every watershed group its streams table holds, where the bcfishpass queries read one (`st.watershed_group_code = :'wsg'`); on a table of one group that is the same spawning. And for a cluster within 10 m of a mouth the check also tries the parent stream. fresh does so only where the watershed code has a parent, that is more than one label (since the release after 0.68.1, #428); the BT, CH, CO, ST and WCT queries do so on every code (`load_habitat_linear_ch.sql:189` and its siblings). The two can differ only for a cluster at a mouth on a top-level river, where another river in the table carries spawning (`fwa_upstream_predicate.md`).

## What the rest of bcfishpass's habitat SQL sets

- **No spawning gradient floor**, any species: every spawning block tests only `s.gradient <= t.spawn_gradient_max`.
- **No rearing gradient floor**: the rearing blocks test only `s.gradient <= t.rear_gradient_max`.
- **Bull trout rearing is clustered** like CH, CO, ST and WCT (downstream cluster with a 10 m confluence check, which fresh runs only where the watershed code has more than one label, #428; upstream trace capped at 10,000 m with no grade of 5% or more between). CM and PK have no rearing blocks; SK's are lake-based.
- **Access gradients** live in `model/01_access/sql/model_access_<sp>.sql` as barrier classes: BT, CT, DV, RB at `GRADIENT_25` and up; CH, CM, CO, PK, SK at `GRADIENT_15` and up; ST, WCT at `GRADIENT_20` and up.

`data-raw/parameters_fresh.R` cites these per column for the bundled `parameters_fresh.csv`.
