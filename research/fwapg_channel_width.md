# fwapg channel width: where the NULLs come from and how MODELLED is computed

**Verified:** 2026-12-02 on the local fwapg, Bulkley group (`BULK`) where a group is named; the arm64 lut and fwapg#60 statements 2026-11-26; first measured 2026-10-07 · **Issues:** fresh#234 (#29, #28), #304, #317, #324 · **Produced by:** `data-raw/channel_width_check.R` -> `data-raw/logs/channel_width_317/summary.csv`; `data-raw/logs/docker_rebuild_324/postconditions.txt` and `planning/archive/2026-11-issue-324-docker-image-loader-rebuild/findings.md` for the arm64 lut counts.

## Why first-order streams have no width

`whse_basemapping.fwa_stream_networks_channel_width` sources, province-wide:

| source | rows |
|---|---|
| FIELD_MEASURMENT | 75,736 |
| FWA_RIVERS_POLY | 185,172 |
| MODELLED | 1,937,793 |
| NULL | 2,708,728 |
| total | 4,907,429 |

In the Bulkley group, order 1 has 18,257 segments and only 1,139 widths (measured or mapped); orders 2-8 all have one.

- The regression is not order-limited: `extras/channel_width/sql/channel_width_modelled.sql` computes `fwapg.channel_width_modelled` for every `wscode_ltree` / `localcode_ltree` pair, whatever its order, that has a local code, an upstream area through the lut and a precipitation row (both inputs are inner joins).
- The NULLs come from one filter, `WHERE s.stream_order > 1`, in the `cwmodel` CTE of `extras/channel_width/sql/channel_width.sql`. Read on fwapg's `main`, upstream and in NewGraphEnvironment's fork, 2026-12-02; the local database records no fwapg commit, so the build's own copy was not read, and it holds no `fwapg.channel_width_modelled` table.

## How MODELLED is computed

`round(exp(0.30713 + 0.4577882 * (ln(A) + ln(coalesce(P, 0) + 1) - ln(100) - ln(1000))), 2)` (Thorley & Irvine 2021b).

- `P` is `map_upstream` (mm).
- `A` is `max(coalesce(upstream_area_ha, 0)) + 1` over all of the code pair's watershed polygons.
- So the value is constant per code pair, and every segment on a reach gets the width at its downstream end.

Parity of the same formula against stored MODELLED: the Bulkley has 11,337 MODELLED rows, 11,334 of them with both group-max inputs today.

| area input | rows with inputs | exact (±0.01 m) | within 5% |
|---|---|---|---|
| each segment's own watershed poly, through the lut | 11,333 | 3,445 | 10,648 |
| the watershed poly under each segment's midpoint | 11,022 | 3,239 | 10,025 |
| largest area per code pair (fwapg's way) | 11,334 | 3,445 | 10,649 (94%) |

- Through the lut, every MODELLED segment of a code pair has the same upstream area in all but 1 of 8,529 pairs, so the segment's own area and the group's largest are the same input.
- #234 recorded 141 exact and 1,164 within 5% for "each segment's own watershed poly" (2026-10-07) without the query. Neither definition above reproduces that.
- fresh's SQL (`.frs_channel_width_sql()`, poisson2021) gives the same width as fwapg's formula, as `channel_width_modelled.sql` writes it on fwapg's `main`, on all 11,334 rows from the same group-max inputs: fresh reproduces fwapg's current formula. That cannot say why stored values differ, since the build's own copy was not read.
- #234 (2026-10-07) found the formula exact on every row of `fwapg.channel_width_modelled`, fwapg's own inputs, on a database that had that table; this one does not, so it was not re-run. On that measurement, the 70% of stored values that are not exact come from inputs, not the formula: drift between the snapshot that built the table and the current one.
- `frs_channel_width()` documents the group-max `frs_col_join()` recipe for parity.

## Segments with no inputs

FWA placeholder (`999…` wscode) and unmapped (NULL localcode) segments get no upstream area. That is 366,377 of 4,907,441 segments (7.5%; re-measured 2026-12-02).

- `fwapg/load/fwa_streams_watersheds_lut.sql` excludes them on purpose; its spatial-midpoint fallback runs only for real-network segments.
- In the Bulkley group, 15,830 of the 15,831 real-network order-1 segments have both inputs (re-measured 2026-12-02). The one without (`linear_feature_id` 17060680) has its midpoint on a watershed edge, where the fallback's `ST_Intersects` answers false on a database built on arm64 (re-measured 2026-11-24 and 2026-11-26, #304, #324). On amd64 the same test answered true for three other edge midpoints of this shape (#304's probe); this one was not probed there. Province-wide an arm64 build leaves 2,840 real-network streams with no lut row (`data-raw/logs/docker_rebuild_324/postconditions.txt`); NewGraphEnvironment/fwapg#60's `ST_DWithin(..., 0)` recovered 2,835 of them on the arm64 build (one measurement); on amd64 it answers true on the three points probed, where `ST_Intersects` already does.
- In the Bulkley group they are mostly construction lines inside waterbodies: 1,511 placeholder inferred connections (edge type 1400, 149 km), 486 unmapped connections (1450, 17 km) and 177 unmapped double-line-river secondary flow lines (1350, 29 km). Outside waterbodies there are 219 unmapped secondary-flow side channels (1100, 75 km).
- Deriving an area for them is half reachable: fresh#246.

## VCA (Hall 2007) vs Thorley & Irvine

`hall2007` (`0.196 * (A/100)^0.280 * (P/10)^0.355`, km² and cm/yr) runs below poisson2021 except on small catchments. The crossover depends on precipitation: about 189 ha at 12 mm, 65 ha at 100 mm, 16 ha at 1,000 mm and 5 ha at 4,000 mm. There is a second crossing on tiny catchments, from 0.04 ha at 12 mm to 0.5 ha at 4,000 mm.
