# Where a gradient break sits, and what exit breaks change

**Verified:** 2026-12-22, local fwapg (`docker/`) · **Issues:** #85, #325 (#257 split into #391, #392, #393) · **Produced by:** `data-raw/break_exits_85.R` -> `data-raw/logs/break_exits_85/`

`frs_break_find()` finds steep water on a stream so the network can be split there. By default it records where each steep island starts. With `exits = TRUE` it also records where the stream is gentle again above it.

## What is sampled

A gradient is taken at each vertex of a line's segments of FWA edge type 1000, 1050, 1100, 1150, 1250, 1350, 1410, 2000 or 2300: the elevation `distance` metres upstream (100 by default) less the elevation at the vertex, over that distance. Nothing is sampled at a fixed interval; the `interval` argument is not used. A vertex with less than `distance` metres of stream above it has no gradient and is not used, nor has any vertex on a segment of another edge type.

Consecutive vertices of one class form an island, and the break is the island's lowest measure, its downstream end. That is where a fish moving upstream meets it.

An exit is the first sampled vertex above a steep **run** that is not steep, so it can lie above a stretch that was not measured. A run is a maximal stretch of steep vertices and may hold several islands: a change of class inside it is already a break. A run that reaches the last sampled vertex of its line has no exit.

## #85's questions

**What interval does bcfishpass use?** None. Its `gradient_barriers_load.sql` (read at bcfishpass commit 7f444f1b) takes a gradient at each vertex of the same edge types, over the 100 m upstream, as fresh does; fresh's class mode is that query with configurable classes.

**Does bcfishpass record both edges?** No. It keeps the lowest measure of each island of its eight classes (5 to 30 %) and drops class 0, so nothing marks the return to gentle water. That is why `exits` is off by default.

**What does the FWA User Guide say about segments and elevations?** (GeoBC 2010, read from the text store `CLAUDE.md` describes.) A segment's downstream route measure is the sum of the lengths of the segments below it on its route, and a line through a lake or a double-line river is a construction line. Its `z` is "the refined elevation", which can differ from the raw one: the guide describes artificial waterfalls, steep drops present only in the refined elevation, at lake banks and at confluences. It says of the `GRADIENT` attribute that how it is defined "has yet to be determined". A search of the store found no statement of vertex spacing or of elevation accuracy.

**How many short steep sections would a 500 m interval miss?** Measured as a 500 m window in place of the 100 m one: the runs with an exit in which no vertex is steep over 500 m. Length is from a run's first vertex to its exit.

| group | classes | runs with an exit | shorter than 500 m | missed by a 500 m window | median length (m) |
|---|---|---|---|---|---|
| BULK | link's 4 (15 to 30 %) | 7,701 | 6,756 | 3,264 (42 %) | 141.8 |
| BULK | link's 10 (2.49 to 25 %) | 6,910 | 5,070 | 1,958 (28 %) | 221.4 |
| SKGT | 4 | 866 | 707 | 210 (24 %) | 155.5 |
| SKGT | 10 | 438 | 319 | 106 (24 %) | 197.7 |

A run within 500 m of the top of its line can count as missed because the longer window has no value there. One Bulkley line with two vertices at one measure is left out.

**Is the growth in segments acceptable?** Exits add far less than the doubling #85 feared, because a run has one exit however many islands it holds, and a run that reaches the top of its line has none.

| group | classes | entries | exits | exits that split nothing | FWA segments | split at entries | split at entries and exits | pieces under 5 m, before -> after |
|---|---|---|---|---|---|---|---|---|
| BULK | 4 | 55,985 | 7,701 | 90 | 32,472 | 83,299 | 90,910 (+9.1 %) | 578 -> 667 |
| BULK | 10 | 144,657 | 6,919 | 255 | 32,472 | 165,466 | 172,130 (+4.0 %) | 1,146 -> 1,225 |
| SKGT | 4 | 12,698 | 866 | 32 | 6,935 | 16,973 | 17,807 (+4.9 %) | 186 -> 208 |
| SKGT | 10 | 17,110 | 438 | 51 | 6,935 | 20,463 | 20,850 (+1.9 %) | 288 -> 306 |

An exit splits nothing when it falls within 1 m of a segment's end, where `frs_break_apply()` does not cut (one of the 255 instead lies on a part of its line outside the group). SKGT is the steeper group: its length-weighted mean gradient is 0.43 against Bulkley's 0.15.

In Bulkley the finder took 8.2 s with exits and 5.3 s without at 4 classes (9.8 s and 5.9 s at 10), with other tests running on the database for part of that. On an idle one, a whole `frs_habitat()` run on Burton Creek's subtree (Adams River watershed group) averaged 5.2 s with exits and 5.0 s without, four runs each.

## What exits do to modelled habitat

`frs_habitat()` over Bulkley, one species per run, each run split at the gradients of all four species: 127,396 segments without exits, 134,907 with (+5.9 %).

| species | accessible km, off -> on | spawning km, off -> on | rearing km, off -> on |
|---|---|---|---|
| BT | 8,916.8 -> 8,916.8 | 2,011.7 -> 1,988.0 (-1.2 %) | 3,284.6 -> 3,271.1 (-0.4 %) |
| CH | 5,943.2 -> 5,943.2 | 1,347.1 -> 1,340.0 (-0.5 %) | 2,076.3 -> 2,007.6 (-3.3 %) |
| CO | 5,943.2 -> 5,943.2 | 1,893.3 -> 1,871.2 (-1.2 %) | 2,561.5 -> 2,529.0 (-1.3 %) |
| ST | 7,567.1 -> 7,567.1 | 1,381.9 -> 1,374.5 (-0.5 %) | 2,537.6 -> 2,464.4 (-2.9 %) |

**Access barely moves.** One 17.2 m piece lost access for CH, CO and ST, none for BT, and no piece gained it. The loss is the 1 m rule: a barrier within 1 m of a segment's start splits nothing and so blocks nothing on that segment, until an exit further up leaves a piece above it. An exit is never itself a barrier.

**Habitat falls, where #85 expected it to rise.** Without an exit, a segment can hold a steep run and the gentle water above it, and its average gradient can pass a habitat limit. With the exit the two are read apart, so the steep piece can fail. Gentle water can be gained the same way: steelhead rearing on Burton Creek's subtree rose from 16.50 to 16.55 km. The net was a loss for all four species in Bulkley. The split of that loss between this effect and the connectivity rules was not measured.

Lake and wetland rearing did not change for any species.
