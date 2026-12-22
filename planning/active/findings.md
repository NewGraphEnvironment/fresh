# Findings — Backlog move 8: gradient breaks (#325)

## Issue context

**If we do it:** breaks also catch the drop below the lowest gradient threshold. **If we never do:** a segment that leaves a steep class stays merged with the gentle stretch below it.

This is move 8 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 8, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

## Batch 8: Gradient breaks

**Why here:** Both extend the vertex walk in `frs_break.R`.

**Touches:** `R/frs_break.R`, `CLAUDE.md`, `_pkgdown.yml`, `DESCRIPTION`

**To decide at the gate:**

- #85: exit breaks at the drop below the lowest threshold, which diverge from bcfishpass.
- #257: whether it belongs to the gradient track rather than to fresh, and whether to split it in three.

| issue | title |
|---|---|
| #85 | frs_break_find: capture both edges of gradient threshold crossings |
| #257 | Fixed-window, mouth-reach and lidar gradients per segment |

The issue has one comment, the dispatch claim; it asks for nothing. #85 and #257 have no comments (read 2026-12-22).

## What the code does today (read at e7efe4a9, 2026-12-22)

- `R/frs_break.R` holds two finders with the same `vertex_grades` CTE, copied: `.frs_break_find_attribute()` (threshold mode, a boolean above/below) and `.frs_break_find_multiclass()` (class mode). Each takes every vertex of the working table's blue lines from `whse_basemapping.fwa_stream_networks_sp`, finds the elevation `distance` metres upstream on the same blue line, and divides the rise by `distance`. A vertex whose window runs past the top of its blue line gets no row.
- Route measures rise upstream, so an island's `min(downstream_route_measure)` is its **downstream** end. That is the only position either finder records.
- Class mode: `lag(grade_class) <> grade_class` starts a new island at every class change, and rows of class 0 are filtered after the lag. So a change between two steep classes already has a break, in either direction. The one transition with none is a class to class 0.
- Threshold mode: one break at the downstream end of each run of vertices above the threshold; nothing at the run's upstream end. This is #85's own example.
- `interval` is documented "Not used"; the walk samples every vertex. #85's question about a 500 m interval does not arise.
- The final select of class mode takes `max(gradient_class)` per blue line and measure, because two vertices can round to one measure.
- The vertex list skips edge types outside its list (a lake's flow lines, for one), so consecutive rows in a blue line's window order can be far apart. Entries already behave this way; exits inherit it. An exit's position is the first sampled vertex after the island, which across such a gap is the first vertex on the far side.

## Who reads the output

- `frs_habitat()` (`R/frs_habitat.R`), in two copies of the job body (sequential `.run_job()` and the mirai body): calls `frs_break_find(classes = )`, writes `label = 'gradient_' || lpad(gradient_class::text, 4, '0')`, passes the table to `frs_network_segment()` as a break source and, when `to_barriers` is given, persists it through `.frs_persist_barriers()`.
- `.frs_access_label_filter()` (`R/frs_habitat_classify.R`) decides which labels block a species: a label in `label_block`, `gradient_NNNN` (four digits, read as N / 10000) or `gradient_N` (one to three digits, read as N / 100) at or above the species' access gradient. Any other label does not block. So `gradient_exit` never blocks; `gradient_0000` would block a species whose access gradient is 0.
- `frs_network_segment()` keeps different labels at one position and drops exact duplicates.
- `frs_habitat_access()` calls threshold mode and every row it writes is a barrier. The older per-species functions call threshold mode twice more for **habitat** breaks at `spawn_gradient_max` (once through `frs_break_find()`, once through `frs_break()`), applied and never read for access: that is #85's own example. None of these gets `exits`; `frs_habitat()` is the pipeline that does. (The review corrected the first draft, which called every row of those paths a barrier.)
- `frs_break()` forwards `attribute`, `threshold`, `interval`, `distance` and `overwrite` only, and runs `frs_break_validate()` when given evidence.
- Three readers treat every row of a breaks table as a barrier, by position, with no label test (found by the review, each read at the branch point): `frs_classify(breaks = )` (`R/frs_classify.R`, the two `NOT EXISTS` against the breaks table), `frs_break_validate()` (`R/frs_break.R`, a delete by position, so evidence between an entry and its exit removes the entry and leaves the exit), and `frs_barriers_minimal()` (`R/frs_barriers_minimal.R`, keeps the downstream-most row per flow path).
- `tests/testthat/test-frs_habitat.R` pins zero `DELETE FROM` in `frs_habitat()`'s body and two calls each of `.frs_persist_barriers(` and `.frs_enrich_breaks(w_conn, grad_tbl, parent = TRUE)`. The barrier insert is in `.frs_persist_barriers()` (`R/utils.R`).
- `frs_habitat()` always drops the working `_breaks` table and the gradient table when a job ends, so labels written there are not observable afterwards. The lowest access gradient in `inst/extdata/parameters_fresh.csv` is 0.15, so a label `gradient_0000` would block no bundled species: a behavioural test cannot see an unrestricted label update.

## What an exit does to access (derived by the review, checked in the code, not yet measured)

Three sites together: `frs_network_segment()` rounds break measures to `measure_precision` (whole metres by default); `frs_break_apply()` cuts only where a break is more than 1 m from both ends of a segment; the access query in `frs_habitat_classify()` blocks a segment when a blocking break on its blue line has a measure at or below the segment's own start. So a blocking break up to 1 m above a segment's start is not cut, and that segment reads accessible today, steep water included. An exit cut further up the same segment makes a piece that starts above the blocking break, which reads blocked. Access can only shrink, only on such segments, and only with exits on. How often is for the build's measurement.

## The repo's SQL baseline precedent

`tests/testthat/helper-sql_baseline_323.R` records every statement a fixed set of calls sends through a fake DBI connection (not a mock of `.frs_db_execute()`, which misses statements sent another way); `data-raw/sql_baseline_323.R` ran it on unedited code as that work's first commit and wrote `tests/testthat/fixtures/sql_baseline_323.rds`; `tests/testthat/test-sql_baseline_323.R` re-records and compares. It records no `frs_break_find()` call, so the break finders' default SQL is not pinned today.

## Vignette bundles

Two of the three vignette data scripts classify with `frs_habitat()` (`data-raw/vignette_fwa_network_query.R` and `data-raw/vignette_subbasin_query.R`, through `vignette_habitat_run()` in `data-raw/vignette_shared.R`). `data-raw/vignette_habitat_pipeline.R` uses the primitives and does not call it. So a changed `frs_habitat()` default makes two bundles stale, not three.

## How a sweep treats a track's issues

`planning/backlog.md` names track issues on its "Tracks are separate efforts, not moves" line, and the sweep skill's template writes that line per track. An issue listed on a track's umbrella is recorded there by the next sweep instead of being placed in a move.
- link (read at its `origin/main`, c5acfc0f, fetched 2026-12-22): `.lnk_pipeline_prep_gradient()` calls `fresh::frs_break_find(conn, <schema>.streams_blk, attribute = "gradient", classes = classes, to = <schema>.gradient_barriers_raw)` and later filters and labels on `gradient_class`. `frs_break_find` and `frs_break_apply` are in link's required-exports list. link pins fresh at v0.61.3. A class-0 row in the default output would reach link's `gradient_barriers_raw`; that is why the default must not change.

## bcfishpass

Read in a local clone of bcfishpass at 7f444f1b (its HEAD, dated 2026-07-06; not fetched for this read), `model/01_access/gradient_barriers/sql/gradient_barriers_load.sql`: gradient at every vertex over 100 m upstream, eight classes from 5 to 30, islands by class with class 0 filtered, `min(downstream_route_measure)` per island. It records nothing where a line returns to class 0. fresh's class mode is this query with configurable classes.

## The gradient track and #257

- The gradient track's umbrella (the open issue labelled `track:gradient` and `umbrella` in the knowledge repo, read 2026-12-22) lists two steps "to file when reached" that wait on #257 merged: fixed-window and mouth-reach gradients as a tuning dimension, and a lidar pilot that needs #257's lidar sampling and coverage flag. Its text adds two requirements: a window near a confluence must stay on its own stream, and a window gradient is read by position, not by segment, so it transfers between networks.
- fresh has labels `track:speed` and `track:package-boundaries` and no `track:gradient` (read 2026-12-22).
- fresh's runtime dependencies are DBI, RPostgres and sf; nothing in it reads a raster. #288 (package boundaries) says of a DEM step that it "keeps rasters out of fresh": the work either lives in flooded, which exports a DEM fetch, or fresh takes the DEM as an argument. The lidar piece of #257 meets the same boundary.
- The existing walk already keeps a window on its own stream: the upstream point is joined on the same `blue_line_key`.

## Draft issues split from #257

File from these under decision 2. Each names #257 and move 8 (#325) as where it came from. #257 will be closed under options (a) and (b), so each draft carries what it needs from #257's body; where a draft describes a reference in words (another repo's issue, a STAC collection), copy the reference itself from #257's body when filing. Every draft takes #257's Consumers paragraph whole (the habitat-threshold tuning that compares these gradients with field-measured site gradients and scores each on held-out watershed groups) and its Related line (#85, and the link issue on channel-class breaks against gradient thresholds). What a draft adds that #257 does not say is marked as the planner's.

### Draft 1: Window gradients per segment

**If we do it:** a habitat rule can read gradient over a fixed length (50, 100, 250, 500 m), as a mean and as a maximum, instead of only the average over a segment whose length depends on where the network was cut. **If we never do:** every gradient threshold stays tied to segment length, and the gradient track's window comparison cannot run.

Problem: every rule reads one gradient per segment, rise over run across the segment. `frs_break_find()` already computes a gradient at every vertex over a 100 m upstream window, and throws it away after finding breaks.

Proposed, from #257: for each segment, the mean and maximum gradient over fixed upstream windows of configurable length, reusing `frs_break`'s vertex walk, written as columns rather than breaks. From the planner: the vertex-grade SQL the two break finders duplicate is factored into one builder that all three use, with the finders' statements pinned unchanged by the baseline move 8 froze; a window stays on its own blue line, as the walk does now. From the gradient track's umbrella, not #257: a window is read by position, so a form that returns the window gradient at a given position (`blue_line_key`, measure) is worth raising at the gate.

To decide at its plan gate: what a segment gets where a window runs past the top of its stream (no value, or a shortened window); and, the planner's question, whether "written as columns" holds once there are four window lengths and two statistics, or a long table keyed by segment and window serves better (a stored shape).

Phases: tests against an R-side oracle over real vertex gradients; the builder and the function; link unchanged (the finders' baseline still passes); docs, example on bundled data, reference index.

Split from #257 by move 8 (#325). The gradient track's window step waits on this.

### Draft 2: Mouth-reach gradient per stream

**If we do it:** each tributary carries the gradient of its first X m above its confluence with a larger stream, the stretch fish enter from the larger river. **If we never do:** a habitat or access rule that needs that gradient has nothing to read.

Proposed, from #257: for each stream, the gradient over the first X m above its confluence with a larger one (X configurable), carried on the stream's segments.

To decide at its plan gate: what "larger" means (stream order of the receiving stream, or a threshold on it); and where the mouth is, since a Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the bank, so the first metres of a tributary's line can lie inside the receiving river.

Phases: measure how far tributary lines run inside receiving waterbodies on one group; tests; the function; docs.

Split from #257 by move 8 (#325). It needs two elevations per stream, not the window builder, so it does not wait on Draft 1. The gradient track's mouth-reach scoring waits on this.

### Draft 3: Lidar gradient per segment

**If we do it:** where LidarBC has flown, a segment's gradient can come from a bare-earth DEM instead of the 1:20,000 atlas elevations, with a flag for where coverage ends. **If we never do:** the gradient track's lidar pilot has no sampled elevations to compare.

Proposed, from #257: sample a bare-earth DEM along each segment, reading the tiles from the LidarBC DEM STAC collection #257 names, and take a segment's elevations from them; take the lowest elevation in a small buffer at each sample point, not the value under the line, because atlas lines are offset from the channel; flag samples on road fills at crossings, which read as false steps unless the DEM is hydro-conditioned; carry a coverage flag, because LidarBC coverage is partial. Where a DEM's ground fails (dense canopy, water), the point clouds in the point-cloud STAC collection #257 names are the fallback; this issue does not cover that.

To decide at its plan gate, the planner's question: which package reads the rasters. fresh reads none today and its dependencies are DBI, RPostgres and sf; a DEM fetch is exported by flooded. One shape that keeps rasters out of fresh: the sampling lives where DEM reads live and writes a table of positions with an elevation and a coverage flag, and fresh computes gradients from that table.

Split from #257 by move 8 (#325). The gradient track's lidar pilot waits on this; its order against the other two is the track's.

## Live-test lines (data-raw/break_exits_85_lines.R, local docker fwapg, 2026-12-22)

BULK main flow: 10,008 lines, 837,864 sampled vertices, 1 line with two vertices at one rounded measure (left out). Link's four classes; for each property the line with the fewest sampled vertices, then the lowest key.

| property | lines with it | chosen | vertices |
|---|---|---|---|
| a run reaches the last sampled vertex | 5,297 | 360510143 | 1 |
| two adjacent islands of different class | 5,837 | 360653677 | 3 |
| a single-vertex island | 4,882 | 360510143 | 1 |
| the exit lies past a stretch not sampled (over 50 m) | 1 | 360859397 | 11 |
| one island, then gentle water | 323 | 360826757 | 5 |
| at `min_length = 100`, a run with an island kept and one dropped | 1,553 | 360847313 | 12 |
| at `min_length = 100`, a run with no island kept | 2,820 | 360530685 | 2 |

## Errors Encountered

| Error | Resolution |
|-------|------------|

## The tests bite (2026-12-22)

Each defect was put back in its own detached worktree at 10caecbf and the filter `frs_break$|baseline_85|habitat_exits|persist_barriers` run there (49 tests; the control passed 217 expectations with 0 failures and 0 skips). Every defect fails at least one test.

| defect | tests that fail |
|---|---|
| exit SQL removed | "exits adds a statement piece only when asked for"; "exits land where an independent grouping..."; "each kind of steep run gets the exit its rule says"; "exits split segments, are not barriers, and only ever narrow access" |
| an exit at every gentle vertex above an island | "exits land where..."; "each kind of steep run..." |
| exit label written as `gradient` | the same four as "exit SQL removed" |
| `min_length` ignored for exits | "exits land where..."; "each kind of steep run..." |
| `frs_break_find()` default TRUE | "exits adds a statement piece..."; "exits land where..."; "default break calls send the SQL frozen before #85" |
| `frs_habitat()` default TRUE | "breaks_gradient_exits must be a single TRUE or FALSE"; "exits split segments..." |
| label update unrestricted, sequential body | "both frs_habitat() paths pass exits on..."; "exits split segments..." |
| label update unrestricted, mirai body | "both frs_habitat() paths pass exits on..." |
| `exits` not passed in the mirai body (installed build) | "both frs_habitat() paths..."; "a parallel run with exits gives the sequential run's segments" |
| exits written to `to_barriers` | "exits split segments..."; "an exit break in the source is not written as a barrier" |

## link is unchanged (2026-12-22, link `origin/main` c5acfc0f)

- **Reach** (`data-raw/logs/break_exits_85/link_reach.txt`): 144 fresh functions reachable on main, 146 on the branch. Changed: `frs_break_find()`, its two builders, `frs_habitat()` and `.frs_persist_barriers()`. New: `.frs_break_exit_sql()` and `.frs_flag_required()`. `frs_habitat()` and what only it calls are in the list because link's `data-raw/compare_adms.R` calls it; no file in link's `R/` does.
- **link's call, both installs** (`link_call_SKGT.csv`): 12,698 rows with link's four classes and 17,110 with its ten-class ladder, 0 rows differing either way.
- **link's suite, both installs** (`link_suite.txt`): 106 files, 1,795 tests, 0 failing and 0 differing in status or expectation count; 10 skipped on both sides.
- link's live tests write fixed `working.*` and `working_bulk.*` names, so its database tests run against one install at a time. That includes the tile tests, which do not call `skip_if_no_db()` but build one fixed schema (`zz_lnk_tiles_test`): run side by side, three of them failed on `main` and two on the branch; one side at a time, all 24 pass.

## Seen while measuring (2026-12-22)

- In Bulkley, at classes 0.0549 / 0.1049 / 0.15 / 0.25, 43 main-flow segments have a barrier of 15 % or steeper within 1 m above their start, none at or below it, and an exit further up. Only one (blue line 360783547) has no other split between the two, so only there does an exit change access.
- `frs_habitat()` over the whole Bulkley group with four species and exits off had not finished after about 6 minutes; it was in the connectivity step, on the insert into `pg_temp.frs_bkt_keys_bt_lake_rearing`. This is existing behaviour, not this branch's. The measurement runs one species per job at every species' gradients, so the jobs split alike and run side by side.
