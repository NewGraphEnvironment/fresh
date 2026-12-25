# Classify Habitat for Multiple Species

Fish-habitat convenience wrapper. Classifies segments in a segmented
stream network for one or more species into a fixed output schema of
`accessible / spawning / rearing / lake_rearing / wetland_rearing`
booleans keyed by `species_code`. Produces long-format output: one row
per segment x species.

## Usage

``` r
frs_habitat_classify(
  conn,
  table,
  to,
  species,
  params = NULL,
  params_fresh = NULL,
  params_method = NULL,
  gate = TRUE,
  label_block = "blocked",
  barrier_overrides = NULL,
  wsg_code = NULL,
  overwrite = TRUE,
  verbose = TRUE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- table:

  Character. Schema-qualified segmented streams table (from
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)).
  `id_segment` must be unique within it: the habitat rows are keyed on
  it, and a repeated id would write two rows with one key. Where it
  carries `linear_feature_id`, `downstream_route_measure` and
  `upstream_route_measure`, both measures must be set on every row and
  no two rows may share all three, since later reads match a habitat row
  to its segment on them; a table that breaks either is refused before
  anything is written.

- to:

  Character. Schema-qualified output table for habitat classifications
  (e.g. `"fresh.streams_habitat"`). One row per segment and species:
  `id_segment`, `watershed_group_code`, `species_code` and the five
  flags, plus `linear_feature_id` and the segment's
  `downstream_route_measure` and `upstream_route_measure` when `table`
  carries them. A `to` that has the measures refuses a `table` that does
  not, and one that has `linear_feature_id` refuses a `table` without
  it, since the rows would have no parent segment. One written by an
  earlier release, without them, gains them: rows this call does not
  replace keep their flags, hold NULL measures, and are matched to no
  segment until their ground and species are classified again. The call
  that adds the columns gives their count in a message, or says that it
  could not take it.

- species:

  Character vector. Species codes to classify (e.g. `c("CO", "BT")`). A
  code given twice is classified once.

- params:

  Named list from
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md).
  Default reads from bundled CSV.

- params_fresh:

  Data frame from `parameters_fresh.csv`. Default reads from bundled
  CSV.

- params_method:

  Data frame with columns `watershed_group_code` and `model` (`"cw"` or
  `"mad"`), as in bcfishpass `parameters_habitat_method.csv`. Picks the
  habitat size model per watershed group: channel width (`cw`) or mean
  annual discharge (`mad`, which needs a `mad_m3s` column on `table`, as
  joined by
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)).
  Watershed groups missing from it use `cw`. A table spanning groups on
  both models is classified per row on `watershed_group_code`. Default
  reads the bundled CSV (all `cw`). See
  [`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
  for how `mad` differs. Discharge coverage is incomplete: segments with
  NULL `mad_m3s` fail size thresholds in a `mad` group.

- gate:

  Logical. If `TRUE` (default), breaks restrict classification —
  segments upstream of a blocking break are marked inaccessible. If
  `FALSE`, all segments are classified regardless of breaks (raw habitat
  potential).

- label_block:

  Character vector. Labels that always block access. Default
  `"blocked"`. Gradient labels (`gradient_NNNN`, the canonical 4-digit
  basis-point format like `gradient_1500` for 15%, or the legacy
  `gradient_N` like `gradient_15`) are always threshold-aware regardless
  of this parameter. Set to `c("blocked", "potential")` for conservative
  analysis.

- barrier_overrides:

  Character or `NULL`. Schema-qualified table of per-species barrier
  overrides (a "skip list") with columns `blue_line_key`,
  `downstream_route_measure`, `species_code`. Prepared by
  `link::lnk_barrier_overrides()` or equivalent. When provided and
  `gate = TRUE`, any blocking break whose position + species matches a
  row in this table is ignored during access gating — observations or
  habitat confirmations upstream have overridden the barrier for that
  species. Default `NULL` (no overrides; every blocking break restricts
  access).

- wsg_code:

  Character or `NULL`. The watershed group this call covers **in its
  entirety**. `NULL` (default) is the safe case and the one a custom AOI
  needs: only the ground `table` holds is replaced, so rows another job
  wrote for other ground in the same group survive. Pass a code only
  where the job segmented the whole group –
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  does, via `.frs_partition_wsg()` – and the call refuses a code that is
  not the one group `table` holds. Before 0.54.0 every group `table`
  mentioned was deleted whole, so a custom-AOI job removed rows it never
  put back (fresh#293).

- overwrite:

  Logical. If `TRUE`, replace this job's rows in the output table.
  Default `TRUE`. What "this job's rows" means depends on `wsg_code`:
  with `NULL` it is the ground `table` holds **and only the species this
  call classifies**, so a run for one species leaves another's rows
  alone; with a group code it is that whole watershed group, every
  species included, because a whole-group run is a wholesale replace and
  the repair path for a group whose rows an earlier release removed. The
  `<to>_near_river` table (below) is rebuilt for the same ground
  whatever `overwrite` says.

  Two limits. A target written before 0.54.0 carries no
  `linear_feature_id`; the column is added, and the call then refuses
  while any row still holds NULL for it, because such a row is one no
  partition delete can address. Re-running each watershed group with
  `wsg_code` set backfills them one group at a time. And a species' rows
  that no later custom-AOI run classifies are not removed by one. They
  describe the segments of the run that wrote them: fresh reads such a
  row where a segment of `table` still has its parent and both measures,
  and leaves it alone otherwise. Its `id_segment` is from the older
  numbering, so a query of your own should join on `linear_feature_id`
  and both measures too.

  `to` and `<to>_near_river` carry a unique index on
  `(linear_feature_id, id_segment)` plus `species_code` (or, on
  `<to>_near_river`, `measure`, `threshold` and `distance_max`), or on
  `(id_segment, watershed_group_code)` plus the same columns where
  `table` has no `linear_feature_id`. Where the rows carry the measures
  there is a second, on
  `(linear_feature_id, downstream_route_measure, upstream_route_measure)`
  plus the same columns. They are built on the first write to a table
  that has no unique index on other columns. So `overwrite = FALSE` over
  ground the table already holds raises a duplicate-key error and writes
  nothing (a row with NULL in a key column is not constrained), and a
  table that already holds duplicate keys is refused, with the query
  that lists them, before anything is deleted.

- verbose:

  Logical. Print progress. Default `TRUE`.

## Value

`conn` invisibly, for pipe chaining.

## Details

For non-fish domains — thermal refugia, riparian connectivity,
sediment-transport models, any classification that doesn't fit the fixed
output schema above — compose
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
directly on your own output table.
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
is pipeable, takes any `label` column name, and has no assumptions about
what's being modelled.

Requires a segmented streams table (from
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md))
with `id_segment`, gradient, channel width, and ltree columns, plus a
breaks table (`{streams_table}_breaks`) for accessibility checks.

When a spawn or rear rule of any of `species` has a `near_river` pair
(its own mapping, or one it inherits from the thresholds CSV; see
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)),
classify first runs
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
on `table` into `<to>_near_river`, one walk for every distinct
`(measure, threshold, distance_max)` the rules ask for under the size
models applied, and each rule reads its own pair's rows. Each pair needs
its measure's column on `table` (`mad_m3s`, `channel_width` or
`stream_order`) under either model; once a classified species has a
pair, that check runs for every group, `cw` included. Species with no
`params_fresh` row are not classified and walk nothing. The table is
kept after classify, so a caller can re-test the predicates against it,
and its walk sees only `table`: a river beyond the group's outlet is not
found.

## See also

Other habitat:
[`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md),
[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md),
[`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md),
[`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md),
[`frs_break_validate()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_validate.md),
[`frs_categorize()`](https://newgraphenvironment.github.io/fresh/reference/frs_categorize.md),
[`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md),
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md),
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
[`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md),
[`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md),
[`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md),
[`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md),
[`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md),
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md),
[`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
[`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md),
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- frs_db_conn()

# Assumes fresh.streams built by frs_network_segment() with
# gradient barriers labeled "gradient_1500", "gradient_2000",
# "gradient_2500" (15%, 20%, 25% — see frs_network_segment()).

# Classify CO, BT, ST — each gets species-specific accessibility.
# CO (15% access) is blocked by gradient_1500, gradient_2000,
# gradient_2500. BT (25% access) is only blocked by gradient_2500.
# Result: BT has ~2x the accessible habitat of CO on the same network.
frs_habitat_classify(conn,
  table = "fresh.streams",
  to = "fresh.streams_habitat",
  species = c("CO", "BT", "ST"))

# Query results — one table, all species, no geometry. Group by the
# watershed group too: the table accumulates one job per group, so a
# total over the whole table is not one job's result.
DBI::dbGetQuery(conn, "
  SELECT watershed_group_code, species_code,
         count(*) FILTER (WHERE accessible) as accessible,
         count(*) FILTER (WHERE spawning) as spawning,
         count(*) FILTER (WHERE rearing) as rearing
  FROM fresh.streams_habitat
  GROUP BY watershed_group_code, species_code")

# One group at a time, into the same shared table. `wsg_code` says the job
# covers that group in full, so the overwrite is the whole group — cheaper
# per group than the parent-segment overwrite a custom AOI needs, and the
# repair for a group an earlier release emptied.
frs_habitat_classify(conn,
  table = "working.streams_bulk",
  to = "fresh.streams_habitat",
  species = "CO",
  wsg_code = "BULK")

# Join geometry back for mapping, on the parent segment and both route
# measures: the stretch of stream each row was written for. `id_segment` is
# at most unique WITHIN a watershed group, so joining on it alone
# multiplies rows by the number of groups sharing a value, and a species'
# rows from an earlier run can hold the id of another stretch (fresh#218,
# fresh#300).
DBI::dbExecute(conn, "
  CREATE OR REPLACE VIEW fresh.streams_co_vw AS
  SELECT s.*, h.accessible, h.spawning, h.rearing, h.lake_rearing, h.wetland_rearing
  FROM fresh.streams s
  JOIN fresh.streams_habitat h
    ON s.linear_feature_id = h.linear_feature_id
   AND s.downstream_route_measure = h.downstream_route_measure
   AND s.upstream_route_measure = h.upstream_route_measure
  WHERE h.species_code = 'CO'")

# Re-running is safe — existing rows for these species are replaced.
# Run more WSGs later and both tables accumulate.

DBI::dbDisconnect(conn)
} # }
```
