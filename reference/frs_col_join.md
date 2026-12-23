# Join Columns from a Lookup Table onto a Working Table

Add columns from any lookup table to a working table via SQL
`UPDATE ... SET ... FROM`. This is the generic enrichment step in the
habitat pipeline — join channel width for intrinsic potential, upstream
area and precipitation for a bankfull width regression
([`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md)),
or any custom model output.

## Usage

``` r
frs_col_join(conn, table, from, cols, by = "linear_feature_id")
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- table:

  Character. Schema-qualified working table to enrich.

- from:

  Character. Source table (or subquery wrapped in parentheses)
  containing the columns to join.

- cols:

  Character vector. Column names to add from the source table. New
  columns take the source's types, for a table and a subquery alike
  (read from the result of `SELECT <cols> FROM <from> LIMIT 0`, so
  without a length or precision modifier: `character varying`,
  `numeric`, `geometry`; `char(n)` and `bit(n)` become
  `character varying` and `bit varying`). A column already on `table`
  keeps its type.

- by:

  Character vector. Join key(s). Unnamed elements match the same column
  in both tables. Named elements map working table column (name) to
  source column (value): `c(linear_feature_id = "lid")`. Default
  `"linear_feature_id"`.

## Value

`conn` invisibly, for pipe chaining.

## Details

Pipeable between
[`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
and
[`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md):

    conn |>
      frs_extract(...) |>
      frs_col_join("working.streams",
        from = "fwa_stream_networks_channel_width",
        cols = c("channel_width", "channel_width_source"),
        by = "linear_feature_id") |>
      frs_col_generate("working.streams")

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
if (FALSE) { # \dontrun{
conn <- frs_db_conn()

# Channel width — direct join by linear_feature_id
conn |>
  frs_col_join("working.streams",
    from = "fwa_stream_networks_channel_width",
    cols = c("channel_width", "channel_width_source"),
    by = "linear_feature_id")

# MAD (mean annual discharge) — same pattern
conn |>
  frs_col_join("working.streams",
    from = "fwa_stream_networks_discharge",
    cols = "mad_m3s",
    by = "linear_feature_id")

# Upstream area — two-hop join via subquery
conn |>
  frs_col_join("working.streams",
    from = "(SELECT l.linear_feature_id, ua.upstream_area_ha
             FROM fwa_streams_watersheds_lut l
             JOIN fwa_watersheds_upstream_area ua
               ON l.watershed_feature_id = ua.watershed_feature_id)",
    cols = "upstream_area_ha",
    by = "linear_feature_id")

# MAP (mean annual precipitation) — composite key
conn |>
  frs_col_join("working.streams",
    from = "fwa_stream_networks_mean_annual_precip",
    cols = "map_upstream",
    by = c("wscode_ltree", "localcode_ltree"))

DBI::dbDisconnect(conn)
} # }
```
