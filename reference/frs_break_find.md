# Find Gradient Break Locations on a Stream Network

Compute a gradient at each sampled vertex (see `blk_filter`), over the
`distance` metres upstream of it, and group consecutive steep vertices
into islands. Produces a break point at the downstream end of each
island, where a fish moving upstream meets it, suitable for
[`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md).
With `exits = TRUE` it also marks where the stream is gentle again
upstream of the steep water.

## Usage

``` r
frs_break_find(
  conn,
  table,
  to = .frs_working("breaks"),
  attribute = NULL,
  threshold = NULL,
  interval = 100L,
  distance = 100L,
  min_length = 0L,
  classes = NULL,
  blk_filter = TRUE,
  overwrite = TRUE,
  exits = FALSE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- table:

  Character. Working schema table to find breaks on (from
  [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)).

- to:

  Character. Destination table for break points. Default
  `<schema>.breaks`, where the schema is
  `getOption("fresh.schema_working", "working")`.

- attribute:

  Character. Column name for threshold-based breaks. Currently only
  `"gradient"` is supported.

- threshold:

  Numeric. Threshold value — sustained sections where gradient exceeds
  this produce a break point at their downstream end.

- interval:

  Integer. Not used (kept for compatibility). Default `100`.

- distance:

  Integer. Upstream window in metres for gradient computation at each
  sampled vertex. Default `100`.

- min_length:

  Integer. Minimum island length in metres to keep. Default `0` (keep
  all islands — a 30m waterfall at 20% gradient is a real barrier). Set
  to `100` to restore pre-0.12.2 behavior where short steep sections
  were filtered out.

- classes:

  Named numeric vector or `NULL`. Gradient class lower bounds for
  multi-class detection (matching bcfishpass v0.5.0). Names are class
  labels (used in `gradient_class` column), values are lower gradient
  bounds. All classes are detected in one pass. Give either `classes` or
  `threshold`: giving both is an error. Example:
  `c("5" = 0.05, "7" = 0.07, "15" = 0.15, "25" = 0.25)`.

- blk_filter:

  Logical. If `TRUE` (default), only sample main flow lines
  (`blue_line_key = watershed_key`). Matches bcfishpass. `FALSE` samples
  side channels too. Either way, only vertices on FWA edge types 1000,
  1050, 1100, 1150, 1250, 1350, 1410, 2000 and 2300 are sampled.

- overwrite:

  Logical. If `TRUE`, drop `to` before creating. Default `TRUE`.

- exits:

  Logical. If `TRUE`, also write a break at the upstream end of each
  steep run, so the gentle water above it is not left in one segment
  with it. Default `FALSE`, which matches bcfishpass: it records none.

  A run is a stretch of consecutive vertices that are all steep: above
  `threshold`, or in any of `classes`. Its exit is the first sampled
  vertex upstream of it that is not. A run holding several classes has
  one exit, because a change of class within it is already a break. A
  run that reaches the last vertex measured on its stream has none, and
  neither does a run none of whose islands meets `min_length`.

  An exit row has `label = "gradient_exit"` and, with `classes`,
  `gradient_class = 0`. **An exit is a place to split the stream, not a
  barrier.**
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  reads the label and never blocks on one, but
  [`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
  (`breaks = `),
  [`frs_break_validate()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_validate.md)
  and
  [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  treat every row they are given as a barrier: filter exits out
  (`label <> 'gradient_exit'`) before passing them the table.

## Value

`conn` invisibly, for pipe chaining.

## Details

For locating point features on the network (crossings, falls,
observations), use
[`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
instead.

## See also

Other habitat:
[`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md),
[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md),
[`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md),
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
# --- Where breaks occur (bundled data) ---
# Break points are locations where a stream attribute exceeds a threshold.
# Here: segments with gradient > 5% (potential barriers to fish passage).

d <- readRDS(system.file("extdata", "byman_ailport.rds", package = "fresh"))
streams <- d$streams

# Which segments exceed 5% gradient?
is_steep <- streams$gradient > 0.05
message(sum(is_steep, na.rm = TRUE), " of ", nrow(streams),
        " segments exceed 5% gradient")
#> 546 of 2167 segments exceed 5% gradient

# Plot: steep segments (red) are where breaks would be placed
plot(sf::st_geometry(streams), col = "grey80",
     main = "Break locations: gradient > 5%")
plot(sf::st_geometry(streams[which(is_steep), ]), col = "red", add = TRUE)
legend("topright", legend = c("below threshold", "above threshold (break)"),
       col = c("grey80", "red"), lwd = 2, cex = 0.8)


if (FALSE) { # \dontrun{
# --- Live DB usage ---
conn <- frs_db_conn()

# Attribute mode: break where gradient exceeds 5%
conn |>
  frs_extract("bcfishpass.streams_vw", "working.streams", aoi = "BULK") |>
  frs_break_find("working.streams", attribute = "gradient", threshold = 0.05)

# Break where the stream is gentle again above each steep run as well
conn |>
  frs_break_find("working.streams", attribute = "gradient",
                 threshold = 0.05, exits = TRUE)

DBI::dbDisconnect(conn)
} # }
```
