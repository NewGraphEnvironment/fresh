# -- input validation (mocked) -----------------------------------------------

test_that("frs_barriers_minimal rejects invalid identifiers", {
  expect_error(
    frs_barriers_minimal("mock", from = "bad;name"),
    "source table"
  )
  expect_error(
    frs_barriers_minimal("mock", from = "working.barriers", to = "bad;name"),
    "destination table"
  )
})

test_that("frs_barriers_minimal rejects invalid tolerance", {
  expect_error(
    frs_barriers_minimal("mock", from = "working.barriers", tolerance = -1),
    "tolerance must be a single non-negative numeric"
  )
  expect_error(
    frs_barriers_minimal("mock", from = "working.barriers", tolerance = c(1, 2)),
    "tolerance must be a single non-negative numeric"
  )
  expect_error(
    frs_barriers_minimal("mock", from = "working.barriers", tolerance = "one"),
    "tolerance must be a single non-negative numeric"
  )
})

test_that("frs_barriers_minimal generates SQL with fwa_upstream self-join", {
  captured <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql, ...) {
      captured <<- c(captured, sql)
      invisible(NULL)
    }
  )
  # mock connection is NOT a DBIConnection, so schema-column check is skipped
  frs_barriers_minimal("mock-conn",
    from = "working.barriers_raw",
    to   = "working.barriers_minimal")

  delete_sql <- paste(captured, collapse = "\n")
  expect_match(delete_sql, "DROP TABLE IF EXISTS working.barriers_minimal")
  expect_match(delete_sql, "CREATE TABLE working.barriers_minimal AS SELECT \\* FROM working.barriers_raw")
  expect_match(delete_sql, "DELETE FROM working.barriers_minimal")
  expect_match(delete_sql, "whse_basemapping.fwa_upstream")
  expect_match(delete_sql, "b.ctid <> a.ctid")
})

test_that("frs_barriers_minimal passes tolerance into SQL", {
  captured <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql, ...) {
      captured <<- c(captured, sql)
      invisible(NULL)
    }
  )
  frs_barriers_minimal("mock-conn",
    from = "working.barriers_raw",
    tolerance = 5)
  expect_match(paste(captured, collapse = "\n"), "false, 5\\s*\\)")

  captured <- character(0)
  frs_barriers_minimal("mock-conn",
    from = "working.barriers_raw",
    tolerance = 0.001)
  expect_match(paste(captured, collapse = "\n"), "false, 0.001\\s*\\)")
})

test_that("frs_barriers_minimal skips drop when overwrite is FALSE", {
  captured <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql, ...) {
      captured <<- c(captured, sql)
      invisible(NULL)
    }
  )
  frs_barriers_minimal("mock-conn",
    from = "working.barriers_raw",
    overwrite = FALSE)
  expect_false(any(grepl("DROP TABLE", captured)))
})

# The whole DELETE statement, with `clause` where the position test goes (#432)
.delete_statement <- function(tolerance, clause = "") {
  paste0("
    DELETE FROM mock.barriers_minimal a
    WHERE EXISTS (
      SELECT 1 FROM mock.barriers_minimal b
      WHERE b.ctid <> a.ctid", clause, "
        AND whse_basemapping.fwa_upstream(
          b.blue_line_key, b.downstream_route_measure,
          b.wscode_ltree, b.localcode_ltree,
          a.blue_line_key, a.downstream_route_measure,
          a.wscode_ltree, a.localcode_ltree,
          false, ", tolerance, "
        )
    )")
}

.captured_delete <- function(tolerance) {
  captured <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql, ...) {
      captured <<- c(captured, sql)
      invisible(NULL)
    }
  )
  frs_barriers_minimal(
    "mock-conn",
    from = "mock.barriers_raw",
    to = "mock.barriers_minimal",
    tolerance = tolerance
  )
  grep("DELETE FROM", captured, value = TRUE)
}

test_that("frs_barriers_minimal's statement above a tolerance of 0 is unchanged (#432)", {
  expect_identical(.captured_delete(1), .delete_statement("1"))
  expect_identical(.captured_delete(5), .delete_statement("5"))
  expect_identical(.captured_delete(0.001), .delete_statement("0.001"))
})

test_that("frs_barriers_minimal does not compare rows at one position at tolerance 0 (#432)", {
  clause <- paste0(
    "\n        AND (b.blue_line_key = a.blue_line_key",
    "\n             AND b.downstream_route_measure = a.downstream_route_measure)",
    " IS NOT TRUE"
  )
  expect_identical(.captured_delete(0), .delete_statement("0", clause))
})

# -- live DB tests -----------------------------------------------------------

# Helper: create a synthetic barriers table with real ltree values pulled
# from fwa_stream_networks_sp. Writes to the `working` schema (assumed to
# exist with table-create permission — consistent with other fresh live
# DB tests).
.setup_synthetic_barriers <- function(conn, table) {
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", table))
  DBI::dbExecute(conn, sprintf("
    CREATE TABLE %s (
      id integer,
      blue_line_key integer,
      downstream_route_measure double precision,
      wscode_ltree ltree,
      localcode_ltree ltree
    )", table))
  invisible(NULL)
}

.insert_synthetic_barrier <- function(conn, table, id, blk, drm) {
  DBI::dbExecute(conn, sprintf("
    INSERT INTO %s (id, blue_line_key, downstream_route_measure,
                    wscode_ltree, localcode_ltree)
    SELECT %d, %d, %f, wscode_ltree, localcode_ltree
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE blue_line_key = %d
    ORDER BY abs(downstream_route_measure - %f)
    LIMIT 1",
    table, id, blk, drm, blk, drm))
  invisible(NULL)
}

test_that("frs_barriers_minimal reduces two points on same reach to the downstream-most", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit({
    .frs_test_drop(conn, frs_test_tbl("test_bm_raw"))
    .frs_test_drop(conn, frs_test_tbl("test_bm_min"))
    DBI::dbDisconnect(conn)
  })

  # Find any BLK with a long reach — topology needed for upstream/downstream logic
  blk_sample <- DBI::dbGetQuery(conn, "
    SELECT blue_line_key,
           min(downstream_route_measure) AS drm_min,
           max(downstream_route_measure) AS drm_max
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'BULK'
      AND edge_type = 1000
    GROUP BY blue_line_key
    HAVING max(downstream_route_measure) - min(downstream_route_measure) > 5000
    ORDER BY blue_line_key
    LIMIT 1")
  skip_if(nrow(blk_sample) == 0, "no suitable BLK found for test")

  blk <- blk_sample$blue_line_key
  drm_down <- blk_sample$drm_min + 500
  drm_up   <- blk_sample$drm_min + 4500

  .setup_synthetic_barriers(conn, frs_test_tbl("test_bm_raw"))
  .insert_synthetic_barrier(conn, frs_test_tbl("test_bm_raw"), 1L, blk, drm_down)
  .insert_synthetic_barrier(conn, frs_test_tbl("test_bm_raw"), 2L, blk, drm_up)

  frs_barriers_minimal(conn,
    from = frs_test_tbl("test_bm_raw"),
    to   = frs_test_tbl("test_bm_min"))

  result <- DBI::dbGetQuery(conn, sprintf("
    SELECT id, downstream_route_measure
    FROM %s
    ORDER BY id", frs_test_tbl("test_bm_min")))

  expect_equal(nrow(result), 1L)
  expect_equal(result$id, 1L)  # the downstream-most one
})

test_that("frs_barriers_minimal keeps points on different blue_line_keys", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit({
    .frs_test_drop(conn, frs_test_tbl("test_bm_raw"))
    .frs_test_drop(conn, frs_test_tbl("test_bm_min"))
    DBI::dbDisconnect(conn)
  })

  # Two unrelated BLKs in different watersheds
  blks <- DBI::dbGetQuery(conn, "
    SELECT DISTINCT ON (watershed_group_code) blue_line_key,
           min(downstream_route_measure) AS drm_min
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code IN ('ADMS', 'BULK')
      AND edge_type = 1000
    GROUP BY watershed_group_code, blue_line_key
    ORDER BY watershed_group_code, blue_line_key
    LIMIT 2")
  skip_if(nrow(blks) < 2, "not enough BLKs across watersheds")

  .setup_synthetic_barriers(conn, frs_test_tbl("test_bm_raw"))
  .insert_synthetic_barrier(conn, frs_test_tbl("test_bm_raw"),
    1L, blks$blue_line_key[1], blks$drm_min[1] + 100)
  .insert_synthetic_barrier(conn, frs_test_tbl("test_bm_raw"),
    2L, blks$blue_line_key[2], blks$drm_min[2] + 100)

  frs_barriers_minimal(conn,
    from = frs_test_tbl("test_bm_raw"),
    to   = frs_test_tbl("test_bm_min"))

  result <- DBI::dbGetQuery(conn,
    sprintf("SELECT count(*) AS n FROM %s", frs_test_tbl("test_bm_min")))
  expect_equal(result$n, 2L)
})

test_that("frs_barriers_minimal errors on source table missing ltree columns", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit({
    .frs_test_drop(conn, frs_test_tbl("test_bm_nocols"))
    DBI::dbDisconnect(conn)
  })

  DBI::dbExecute(conn, sprintf("
    CREATE TABLE %s (
      blue_line_key integer,
      downstream_route_measure double precision
    )", frs_test_tbl("test_bm_nocols")))

  expect_error(
    frs_barriers_minimal(conn, from = frs_test_tbl("test_bm_nocols"),
                         to = frs_test_tbl("test_bm_nocols_min")),
    "missing required columns.*wscode_ltree.*localcode_ltree"
  )
})

# -- tolerance 0: rows at one position (#432) --------------------------------

# Reduce literal rows at tolerance 0 and return the ids kept, numbered in the
# order given. The codes are literals, so no FWA rows are read.
.kept_at_0 <- function(blk, drm, wscode = "100", localcode = "100") {
  conn <- frs_db_conn()
  raw <- frs_test_tbl("test_bm0_raw")
  out <- frs_test_tbl("test_bm0_min")
  on.exit({
    .frs_test_drop(conn, raw)
    .frs_test_drop(conn, out)
    DBI::dbDisconnect(conn)
  })
  .setup_synthetic_barriers(conn, raw)
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s VALUES %s",
    raw,
    paste(sprintf("(%d, %d, %d, '%s', '%s')",
                  seq_along(blk), blk, drm, wscode, localcode),
          collapse = ", ")
  ))
  frs_barriers_minimal(conn, from = raw, to = out, tolerance = 0)
  DBI::dbGetQuery(conn, sprintf("SELECT id FROM %s ORDER BY id", out))$id
}

test_that("tolerance 0 keeps two rows at one position, not one above them", {
  skip_if_not(.frs_db_available(), "DB not available")
  expect_identical(
    .kept_at_0(blk = c(1L, 1L, 1L), drm = c(1000L, 1000L, 1400L)),
    c(1L, 2L)
  )
})

test_that("tolerance 0 removes two rows at one position above another row", {
  skip_if_not(.frs_db_available(), "DB not available")
  expect_identical(
    .kept_at_0(blk = c(1L, 1L, 1L), drm = c(1000L, 1000L, 600L)),
    3L
  )
})

test_that("tolerance 0 compares the same measure on two blue lines", {
  skip_if_not(.frs_db_available(), "DB not available")
  expect_identical(
    .kept_at_0(blk = c(1L, 1L, 2L), drm = c(1000L, 1000L, 1000L),
               wscode = c("100", "100", "100.300000"),
               localcode = c("100", "100", "100.300000")),
    c(1L, 2L)
  )
})

test_that("tolerance 0 keeps two rows at one position with different local codes", {
  skip_if_not(.frs_db_available(), "DB not available")
  expect_identical(
    .kept_at_0(blk = c(1L, 1L), drm = c(1000L, 1000L),
               localcode = c("100.200000", "100.300000")),
    c(1L, 2L)
  )
})

test_that("tolerance 0 keeps three identical rows", {
  skip_if_not(.frs_db_available(), "DB not available")
  expect_identical(
    .kept_at_0(blk = c(1L, 1L, 1L), drm = c(1000L, 1000L, 1000L)),
    c(1L, 2L, 3L)
  )
})
