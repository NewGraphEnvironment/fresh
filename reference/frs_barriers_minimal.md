# Reduce Barriers to Downstream-Most Per Flow Path

Given a point table on an FWA stream network, remove the points that a
point from the same table, downstream on the same flow path, makes
redundant for access blocking.

## Usage

``` r
frs_barriers_minimal(
  conn,
  from,
  to = .frs_working("barriers_minimal"),
  tolerance = 1,
  overwrite = TRUE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).
  The call builds session temp tables, so the session must be able to
  create them, and every statement must reach the same backend (not
  pgbouncer's transaction pooling).

- from:

  Character. Source table (schema-qualified) with barrier points. Must
  contain `blue_line_key`, `downstream_route_measure`, `wscode_ltree`,
  and `localcode_ltree` columns. Enrich with ltree columns via
  [`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md)
  if needed.

- to:

  Character. Destination table for minimal barriers. Default
  `<schema>.barriers_minimal`, where the schema is
  `getOption("fresh.schema_working", "working")`.

- tolerance:

  Numeric. Tolerance in metres when comparing positions on the same
  reach. Default `1`, which matches bcfishpass convention. At `0`, two
  points on one line are compared however close they are. Two points
  with the same `blue_line_key` and the same `downstream_route_measure`
  do not remove each other at any tolerance, whatever their codes.

- overwrite:

  Logical. If `TRUE` (default), drop `to` before creating.

## Value

`conn` invisibly, for pipe chaining.

## Details

Once the downstream-most barrier on a path is present, any barrier
upstream of it is redundant for access-blocking purposes.

Every point of `from` is kept, or has a kept one at or below it. A point
is removed only where a point that is itself **kept** is downstream of
it. What is downstream is what `FWA_Upstream()` answers, and between two
points on one `blue_line_key` that counts only where the downstream one
has the lower measure.

Points on different lines can count as upstream of one another in a
ring. Where every point left has another one left below it, the first
position by line, measure and codes is kept, with every point at it, and
the pass goes on. So a point more than strictly needed can stay. The
result does not depend on the order of the rows in `from`.

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- frs_db_conn()

# Typical pipeline: detect gradient barriers, give each the ltree codes of
# the segment holding its measure (the upper one where two do), then reduce
# for segmentation.
frs_break_find(conn,
  table     = "whse_basemapping.fwa_stream_networks_sp",
  to        = "working.barriers_raw",
  attribute = "gradient",
  classes   = c("15" = 0.15, "20" = 0.20, "25" = 0.25, "30" = 0.30))

frs_col_join(conn, "working.barriers_raw",
  from = "(SELECT DISTINCT ON (b.blue_line_key, b.downstream_route_measure)
                  b.blue_line_key, b.downstream_route_measure,
                  s.wscode_ltree, s.localcode_ltree
           FROM working.barriers_raw b
           JOIN whse_basemapping.fwa_stream_networks_sp s
             ON s.blue_line_key = b.blue_line_key
            AND s.downstream_route_measure <= b.downstream_route_measure
            AND s.upstream_route_measure > b.downstream_route_measure
           ORDER BY b.blue_line_key, b.downstream_route_measure,
                    s.downstream_route_measure DESC, s.linear_feature_id)",
  cols = c("wscode_ltree", "localcode_ltree"),
  by   = c("blue_line_key", "downstream_route_measure"))

n_before <- DBI::dbGetQuery(conn,
  "SELECT count(*) FROM working.barriers_raw")[[1]]

frs_barriers_minimal(conn,
  from = "working.barriers_raw",
  to   = "working.barriers_minimal")

n_after <- DBI::dbGetQuery(conn,
  "SELECT count(*) FROM working.barriers_minimal")[[1]]

message("Reduced ", n_before, " -> ", n_after, " barriers (",
        round(100 * (1 - n_after / n_before)), "% removed)")

DBI::dbDisconnect(conn)
} # }
```
