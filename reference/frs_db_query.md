# Query FWA PostgreSQL Database

Executes a SQL query on an open connection. Spatial columns are returned
as sf geometry.

## Usage

``` r
frs_db_query(conn, query, params = NULL, drop_zm = TRUE)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- query:

  Character. SQL query string.

- params:

  `NULL` or a list of values bound to the query's `$1`, `$2`, ...
  placeholders, by position. `NULL` (default) or an empty list runs
  `query` as written.

- drop_zm:

  Logical. Drop Z and M from every geometry column of the result.
  Default `TRUE`, so readers return 2D geometry; pass `FALSE` to keep
  the elevation (Z) and route measure (M) the Freshwater Atlas stores.

## Value

An `sf` data frame (if the query returns geometry) or a plain data
frame.

## Details

With `params = NULL` the query goes through
[`sf::st_read()`](https://r-spatial.github.io/sf/reference/st_read.html),
as it always has. Given a list, the query is sent with its values bound
server-side
([`DBI::dbGetQuery()`](https://dbi.r-dbi.org/reference/dbGetQuery.html)
with `params`): write `$1`, `$2`, ... in the SQL and pass the values in
that order. A bound value is data, never SQL, so a value holding a quote
cannot change the query, and no number has to be formatted into the
text. Binding is by position: RPostgres refuses named parameters, so
names in `params` are dropped. Geometry columns of a bound query become
`sfc` the way
[`sf::st_read()`](https://r-spatial.github.io/sf/reference/st_read.html)
converts them, with the CRS taken from the geometry's SRID. Two limits
of the bound path: an SRID the local PROJ does not know gives an `NA`
CRS, where
[`sf::st_read()`](https://r-spatial.github.io/sf/reference/st_read.html)
looks it up in the database's `spatial_ref_sys`; and `blob` columns are
not tried as geometry.

## See also

Other database:
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md),
[`frs_migration_trial()`](https://newgraphenvironment.github.io/fresh/reference/frs_migration_trial.md),
[`frs_sql_num()`](https://newgraphenvironment.github.io/fresh/reference/frs_sql_num.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- frs_db_conn()
frs_db_query(conn, "SELECT * FROM whse_basemapping.fwa_lakes_poly LIMIT 5")

# Values bound by position, not pasted into the SQL
frs_db_query(conn,
  "SELECT * FROM whse_basemapping.fwa_lakes_poly
    WHERE watershed_group_code = $1 AND area_ha > $2",
  params = list("BULK", 100))

# Keep Z (elevation) and M (route measure)
frs_db_query(conn,
  "SELECT * FROM whse_basemapping.fwa_stream_networks_sp LIMIT 5",
  drop_zm = FALSE)
DBI::dbDisconnect(conn)
} # }
```
