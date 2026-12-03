#' Query FWA PostgreSQL Database
#'
#' Executes a SQL query on an open connection. Spatial columns are returned as
#' sf geometry.
#'
#' With `params = NULL` the query goes through [sf::st_read()], as it always
#' has. Given a list, the query is sent with its values bound server-side
#' ([DBI::dbGetQuery()] with `params`): write `$1`, `$2`, ... in the SQL and
#' pass the values in that order. A bound value is data, never SQL, so a value
#' holding a quote cannot change the query, and no number has to be formatted
#' into the text. Binding is by position: RPostgres refuses named parameters,
#' so names in `params` are dropped. Geometry columns of a bound query become
#' `sfc` the way [sf::st_read()] converts them, with the CRS taken from the
#' geometry's SRID. Two limits of the bound path: an SRID the local PROJ does
#' not know gives an `NA` CRS, where [sf::st_read()] looks it up in the
#' database's `spatial_ref_sys`; and `blob` columns are not tried as geometry.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param query Character. SQL query string.
#' @param params `NULL` or a list of values bound to the query's `$1`, `$2`,
#'   ... placeholders, by position. `NULL` (default) or an empty list runs
#'   `query` as written.
#' @param drop_zm Logical. Drop Z and M from every geometry column of the
#'   result. Default `TRUE`, so readers return 2D geometry; pass `FALSE` to
#'   keep the elevation (Z) and route measure (M) the Freshwater Atlas stores.
#'
#' @return An `sf` data frame (if the query returns geometry) or a plain
#'   data frame.
#'
#' @family database
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#' frs_db_query(conn, "SELECT * FROM whse_basemapping.fwa_lakes_poly LIMIT 5")
#'
#' # Values bound by position, not pasted into the SQL
#' frs_db_query(conn,
#'   "SELECT * FROM whse_basemapping.fwa_lakes_poly
#'     WHERE watershed_group_code = $1 AND area_ha > $2",
#'   params = list("BULK", 100))
#'
#' # Keep Z (elevation) and M (route measure)
#' frs_db_query(conn,
#'   "SELECT * FROM whse_basemapping.fwa_stream_networks_sp LIMIT 5",
#'   drop_zm = FALSE)
#' DBI::dbDisconnect(conn)
#' }
frs_db_query <- function(conn, query, params = NULL, drop_zm = TRUE) {
  if (!is.null(params) && !is.list(params)) {
    stop("`params` must be NULL or a list of values bound to $1, $2, ...",
         call. = FALSE)
  }
  if (!is.logical(drop_zm) || length(drop_zm) != 1L || is.na(drop_zm)) {
    stop("`drop_zm` must be TRUE or FALSE", call. = FALSE)
  }
  res <- if (length(params) == 0L) {
    sf::st_read(conn, query = query)
  } else {
    .frs_db_query_bound(conn, query, unname(params))
  }
  if (drop_zm) res <- .frs_drop_zm(res)
  res
}


#' Run a bound query and convert its geometry as sf::st_read() does
#'
#' [sf::st_read()] cannot bind parameters (its `...` goes to [sf::st_sf()]),
#' so the bound path takes its steps with exported functions: columns of class
#' `pq_geometry` become `sfc` through [sf::st_as_sfc()] (left as they are if
#' that fails), and the result is an `sf` only when one became `sfc`.
#'
#' @noRd
.frs_db_query_bound <- function(conn, query, params) {
  tbl <- DBI::dbGetQuery(conn, query, params = params)
  is_geom <- vapply(tbl, inherits, logical(1), "pq_geometry")
  tbl[is_geom] <- lapply(tbl[is_geom], function(x) {
    tryCatch({
      g <- sf::st_as_sfc(x)
      attr(g, "srid") <- NULL
      g
    }, error = function(e) x)
  })
  if (any(vapply(tbl, inherits, logical(1), "sfc"))) sf::st_sf(tbl) else tbl
}


#' Drop Z and M from every geometry column
#'
#' [sf::st_zm()] on an `sf` touches only the active geometry, so each `sfc`
#' column is dropped separately. A column with neither Z nor M is left as it
#' is.
#'
#' @noRd
.frs_drop_zm <- function(x) {
  if (!is.data.frame(x)) return(x)
  for (nm in names(x)) {
    col <- x[[nm]]
    if (!inherits(col, "sfc")) next
    if (is.null(attr(col, "z_range")) && is.null(attr(col, "m_range"))) next
    x[[nm]] <- sf::st_zm(col)
  }
  x
}

#' Run a query that returns no geometry
#'
#' [DBI::dbGetQuery()], for internal reads whose result is never spatial.
#' [frs_db_query()] goes through [sf::st_read()], which warns on every call
#' with no geometry column (fresh#244). A named internal rather than a bare
#' `DBI::dbGetQuery()` so tests can mock or spy on the read.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param sql Character. SQL query string.
#' @return A data frame.
#' @noRd
.frs_db_get <- function(conn, sql) {
  DBI::dbGetQuery(conn, sql)
}
