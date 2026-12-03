test_that("frs_db_query returns sf from spatial query", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  result <- frs_db_query(conn,
    "SELECT * FROM whse_basemapping.fwa_lakes_poly LIMIT 3"
  )
  expect_s3_class(result, "sf")
  expect_true(nrow(result) > 0)
})

# -- params (#21) ---------------------------------------------------------------

test_that("frs_db_query() refuses params that are not a list", {
  expect_error(frs_db_query("mock", "SELECT $1", params = "ADMS"),
               "params")
  expect_error(frs_db_query("mock", "SELECT $1", params = c(a = 1)),
               "params")
})

test_that("frs_db_query() refuses a drop_zm that is not TRUE or FALSE", {
  expect_error(frs_db_query("mock", "SELECT 1", drop_zm = NA), "drop_zm")
  expect_error(frs_db_query("mock", "SELECT 1", drop_zm = "yes"), "drop_zm")
})

# The literal and the bound query, each ordered and limited so that two
# executions return the same rows in the same order.
q_streams <- function(where) {
  paste("SELECT linear_feature_id, blue_line_key, watershed_group_code, geom",
        "FROM whse_basemapping.fwa_stream_networks_sp WHERE", where,
        "ORDER BY linear_feature_id LIMIT 5")
}

test_that("bound params return what the literal query returns (geometry)", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  for (zm in c(TRUE, FALSE)) {
    lit <- frs_db_query(conn, q_streams("watershed_group_code = 'ADMS'"),
                        drop_zm = zm)
    expect_no_warning(
      bound <- frs_db_query(conn, q_streams("watershed_group_code = $1"),
                            params = list("ADMS"), drop_zm = zm)
    )
    expect_s3_class(bound, "sf")
    expect_identical(nrow(bound), 5L)
    expect_identical(bound, lit, info = paste("drop_zm =", zm))
  }
})

test_that("bound params return what the literal query returns (no geometry)", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  sql <- function(where) {
    paste("SELECT linear_feature_id, blue_line_key",
          "FROM whse_basemapping.fwa_stream_networks_sp WHERE", where,
          "ORDER BY linear_feature_id LIMIT 5")
  }
  # The literal form goes through sf::st_read(), which warns when a result
  # has no geometry column; the bound form does not.
  sql_lit <- sql("watershed_group_code = 'ADMS' AND blue_line_key > 0")
  sql_bound <- sql("watershed_group_code = $1 AND blue_line_key > $2")
  lit <- suppressWarnings(frs_db_query(conn, sql_lit))
  expect_no_warning(
    bound <- frs_db_query(conn, sql_bound, params = list("ADMS", 0L))
  )
  expect_false(inherits(bound, "sf"))
  expect_identical(nrow(bound), 5L)
  expect_identical(bound, lit)
})

test_that("params bind by position, and a value is never SQL", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  # Names are dropped: RPostgres refuses named parameters
  r <- frs_db_query(conn, "SELECT $1::text AS a, $2::int AS b",
                    params = list(b = "x", a = 2L))
  expect_identical(r$a, "x")
  expect_identical(r$b, 2L)

  # A quote in a value is data, not syntax
  evil <- "ADMS' OR '1'='1"
  sql_n <- paste("SELECT count(*)::int AS n",
                 "FROM whse_basemapping.fwa_stream_networks_sp",
                 "WHERE watershed_group_code = $1")
  r <- frs_db_query(conn, sql_n, params = list(evil))
  expect_identical(r$n, 0L)
  r <- frs_db_query(conn, "SELECT $1::text AS v", params = list(evil))
  expect_identical(r$v, evil)
})

test_that("an empty params list is the literal path", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  sql <- q_streams("watershed_group_code = 'ADMS'")
  expect_identical(frs_db_query(conn, sql, params = list()),
                   frs_db_query(conn, sql))
})

# -- drop_zm (#30) --------------------------------------------------------------

geom_dims <- function(x) class(sf::st_geometry(x)[[1]])[1]

test_that("drop_zm drops Z and M by default and keeps them on FALSE", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  sql <- q_streams("watershed_group_code = 'ADMS'")

  # The source really carries Z and M, or the test proves nothing
  keep <- frs_db_query(conn, sql, drop_zm = FALSE)
  expect_identical(geom_dims(keep), "XYZM")
  expect_identical(geom_dims(frs_db_query(conn, sql)), "XY")
  expect_identical(geom_dims(frs_db_query(conn, sql, drop_zm = TRUE)), "XY")
  # Bound path too
  bound <- frs_db_query(conn, q_streams("watershed_group_code = $1"),
                        params = list("ADMS"))
  expect_identical(geom_dims(bound), "XY")
  # Same rows and XY coordinates either way
  expect_identical(sf::st_coordinates(frs_db_query(conn, sql))[, c("X", "Y")],
                   sf::st_coordinates(sf::st_zm(keep))[, c("X", "Y")])
})

test_that("drop_zm reaches every geometry column, not only the active one", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  sql <- paste("SELECT linear_feature_id, geom, ST_StartPoint(geom) AS start",
               "FROM whse_basemapping.fwa_stream_networks_sp",
               "WHERE watershed_group_code = 'ADMS'",
               "ORDER BY linear_feature_id LIMIT 3")
  r <- frs_db_query(conn, sql)
  expect_identical(class(r$geom[[1]])[1], "XY")
  expect_identical(class(r$start[[1]])[1], "XY")
  r <- frs_db_query(conn, sql, drop_zm = FALSE)
  expect_identical(class(r$start[[1]])[1], "XYZM")
})

test_that("drop_zm leaves a result with no geometry unchanged", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  sql <- "SELECT 1::int AS a, 'x'::text AS b"
  expect_identical(suppressWarnings(frs_db_query(conn, sql)),
                   suppressWarnings(frs_db_query(conn, sql, drop_zm = FALSE)))
})

test_that("the fetchers forward drop_zm", {
  for (f in c("frs_stream_fetch", "frs_lake_fetch", "frs_wetland_fetch")) {
    fm <- formals(get(f, envir = asNamespace("fresh")))
    expect_true("drop_zm" %in% names(fm), info = f)
    expect_true(isTRUE(fm$drop_zm), info = f)
  }
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  s <- frs_stream_fetch(conn, watershed_group_code = "ADMS", limit = 2)
  expect_identical(geom_dims(s), "XY")
  s <- frs_stream_fetch(conn, watershed_group_code = "ADMS", limit = 2,
                        drop_zm = FALSE)
  expect_identical(geom_dims(s), "XYZM")
})
