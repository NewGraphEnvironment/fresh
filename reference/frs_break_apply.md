# Apply Break Points to Split Stream Geometry

Split stream segments in a working table at break point locations using
`ST_LocateBetween()` (PostGIS linear referencing). This follows the
bcfishpass `break_streams()` pattern: shorten original segments and
insert new segments at the break measures.

## Usage

``` r
frs_break_apply(
  conn,
  table,
  breaks,
  segment_id = "linear_feature_id",
  measure_precision = 0L
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- table:

  Character. Working schema table to split (from
  [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)).

- breaks:

  Character. Table name containing break points with `blue_line_key` and
  `downstream_route_measure` columns (from
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)).

- segment_id:

  Character. Column name used as the segment identifier in `table`.
  Default `"linear_feature_id"` (FWA base table). Use
  `"segmented_stream_id"` for bcfishpass tables. The original row keeps
  its id and its start; each new row takes
  `max(segment_id) + row_number()` over `table`, so new ids are unique
  within `table` only, and can equal an id another table holds. Habitat
  rows classified before a break describe the segments as they were:
  fresh matches a habitat row to its segment on both route measures, so
  the rows of a segment this call splits match nothing until it is
  classified again.

- measure_precision:

  Integer. Decimal places break measures are rounded to before
  splitting; breaks that round to the same position collapse into one.
  Default `0` (whole metres, matching bcfishpass).

## Value

`conn` invisibly, for pipe chaining.

## Details

Break points within 1m of existing segment endpoints are skipped.

## See also

Other habitat:
[`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md),
[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md),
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
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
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
# --- Before vs after breaking (bundled data) ---
d <- readRDS(system.file("extdata", "byman_ailport.rds", package = "fresh"))
streams <- d$streams

# Visualize: segments that would be split at gradient > 8%
steep <- !is.na(streams$gradient) & streams$gradient > 0.08
streams$would_break <- ifelse(steep, "split here", "keep")
message(sum(steep), " of ", nrow(streams), " segments would be split")
#> 259 of 2167 segments would be split

plot(streams["would_break"],
     main = "Segments split by frs_break_apply()",
     pal = c("grey80", "red"), key.pos = 1)


if (FALSE) { # \dontrun{
# --- Live DB: copy-paste to see before/after ---
conn <- frs_db_conn()
aoi <- d$aoi

# 1. Extract FWA base streams to working schema
conn |> frs_extract(
  from = "whse_basemapping.fwa_stream_networks_sp",
  to = "working.demo_break",
  cols = c("linear_feature_id", "blue_line_key",
           "downstream_route_measure", "upstream_route_measure",
           "gradient", "geom"),
  aoi = aoi, overwrite = TRUE)

# 2. Plot BEFORE
before <- frs_db_query(conn,
  "SELECT gradient, geom FROM working.demo_break")
plot(before["gradient"], main = paste("Before:", nrow(before), "segments"))

# 3. Convert to generated columns — gradient auto-recomputes after break
conn |> frs_col_generate("working.demo_break")

# 4. Break where gradient > 8% (each sampled vertex, over the 100 m above it)
conn |> frs_break("working.demo_break",
  attribute = "gradient", threshold = 0.08)

# 5. Plot AFTER — more segments, gradient recomputed per sub-segment
after <- frs_db_query(conn,
  "SELECT gradient, geom FROM working.demo_break")
plot(after["gradient"],
  main = paste("After:", nrow(after), "segments (+",
               nrow(after) - nrow(before), "from breaks)"))

# Clean up
DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.demo_break")
DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.breaks")
DBI::dbDisconnect(conn)
} # }
```
