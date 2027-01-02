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

test_that("frs_barriers_minimal reduces its copy on temp tables it drops", {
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

  sql <- paste(captured, collapse = "\n")
  expect_match(sql, "DROP TABLE IF EXISTS working.barriers_minimal")
  expect_match(sql, "CREATE TABLE working.barriers_minimal AS SELECT \\* FROM working.barriers_raw")
  expect_match(sql, "DELETE FROM working.barriers_minimal")
  expect_match(sql, "whse_basemapping.fwa_upstream")
  # on one line the answer counts only at a lower measure
  expect_match(sql, "b.downstream_route_measure < a.downstream_route_measure")
  # the source table is only ever read
  writes <- grep("^\\s*(DROP|DELETE|INSERT|UPDATE|ALTER|TRUNCATE)", captured, value = TRUE)
  expect_false(any(grepl("barriers_raw", writes)))
  made <- regmatches(sql, gregexpr("CREATE TEMP TABLE \\S+", sql))[[1]]
  dropped <- utils::tail(captured, 2)
  expect_setequal(sub("CREATE TEMP TABLE ", "", made),
                  sub("DROP TABLE IF EXISTS ", "", dropped))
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
    to   = "working.barriers_minimal",
    overwrite = FALSE)
  expect_false(any(grepl("DROP TABLE IF EXISTS working", captured)))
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

# -- lines whose codes fall going upstream (#435) ------------------------------

# One made-up barrier: id, line, measure, watershed code / local code.
.bm_row <- function(id, blk, drm, wscode, localcode) {
  data.frame(id = id, blk = blk, drm = drm, wscode = wscode, localcode = localcode)
}

# Reduce made-up barriers, with the rows written in the order given and in
# reverse, and hold each result to the rule: every barrier is kept, or has a
# kept one at or below it. On one line that is read by the measures alone (no
# more than `tolerance` above), since fwa_upstream() also answers from the codes
# there and would pass a wrong reduction; between two lines it is what
# fwa_upstream() answers. Returns the ids kept, which must not depend on order.
.bm_reduce_rows <- function(conn, rows, tolerance = 1) {
  raw <- frs_test_tbl("bm_codes_raw")
  min <- frs_test_tbl("bm_codes_min")
  on.exit({
    .frs_test_drop(conn, raw)
    .frs_test_drop(conn, min)
  })
  orders <- list(given = rows, reversed = rows[rev(seq_len(nrow(rows))), ])
  kept <- lapply(orders, function(x) {
    .setup_synthetic_barriers(conn, raw)
    localcode <- ifelse(is.na(x$localcode), "NULL", sprintf("'%s'::ltree", x$localcode))
    values <- sprintf("(%d, %d, %.17g, '%s'::ltree, %s)", as.integer(x$id),
                      as.integer(x$blk), x$drm, x$wscode, localcode)
    DBI::dbExecute(conn, sprintf("INSERT INTO %s VALUES %s", raw, paste(values, collapse = ", ")))
    frs_barriers_minimal(conn, from = raw, to = min, tolerance = tolerance)
    lost <- DBI::dbGetQuery(conn, sprintf(
      "SELECT r.id FROM %1$s r WHERE NOT EXISTS (
         SELECT 1 FROM %2$s k WHERE k.id = r.id
           OR (k.blue_line_key = r.blue_line_key
               AND k.downstream_route_measure <= r.downstream_route_measure + %3$s)
           OR (k.blue_line_key <> r.blue_line_key AND whse_basemapping.fwa_upstream(
                 k.blue_line_key, k.downstream_route_measure, k.wscode_ltree, k.localcode_ltree,
                 r.blue_line_key, r.downstream_route_measure, r.wscode_ltree, r.localcode_ltree,
                 false, %3$s)))
       ORDER BY r.id", raw, min, format(tolerance, scientific = FALSE)))$id
    expect_equal(lost, integer(0), label = "barriers with no kept one at or below them")
    DBI::dbGetQuery(conn, sprintf("SELECT id FROM %s ORDER BY id", min))$id
  })
  expect_identical(kept$given, kept$reversed)
  kept$given
}

# The local code falls going upstream: 100.3 below, 100.2 above.
.bm_falling_pair <- function() {
  rbind(.bm_row(1, 1, 100, "100", "100.3"), .bm_row(2, 1, 500, "100", "100.2"))
}

.bm_live_conn <- function(env = parent.frame()) {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  withr::defer(DBI::dbDisconnect(conn), envir = env)
  conn
}

test_that("two barriers on a line whose local code falls leave the lower one", {
  conn <- .bm_live_conn()
  expect_identical(.bm_reduce_rows(conn, .bm_falling_pair()), 1L)
})

test_that("a tributary barrier is not deleted by one that is itself deleted", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_falling_pair(), .bm_row(3, 2, 0, "100.3", "100.3"))
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 3L))
})

test_that("a ring across two lines keeps its first barrier and goes on", {
  conn <- .bm_live_conn()
  # 3 is above 2, 1 is above 3, and 2 is above 1 by its measure. Keeping 1
  # removes 2, which was the only one below 3
  rows <- rbind(.bm_falling_pair(), .bm_row(3, 2, 0, "100", "100.25"))
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 3L))
})

test_that("a local code sorting below its watershed code keeps the lower barrier", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_row(1, 1, 100, "100.5", "100.2"), .bm_row(2, 1, 500, "100.5", "100.2"))
  expect_identical(.bm_reduce_rows(conn, rows), 1L)
})

test_that("two lines that each count as upstream of the other keep one barrier", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_row(1, 1, 100, "100.5", "100.2"), .bm_row(2, 2, 100, "100.5", "100.2"))
  expect_identical(.bm_reduce_rows(conn, rows), 1L)
})

test_that("on codes that rise going upstream the lowest barrier of each path is kept", {
  conn <- .bm_live_conn()
  rows <- rbind(
    .bm_row(1, 1, 100, "100", "100.2"), .bm_row(2, 1, 500, "100", "100.4"),
    .bm_row(3, 1, 900, "100", "100.6"),
    .bm_row(4, 2, 50, "100.1", "100.1"), .bm_row(5, 2, 400, "100.1", "100.1"), # joins below 1
    .bm_row(6, 3, 50, "100.3", "100.3"),                                       # joins above 1
    .bm_row(7, 4, 0, "100", "100.5"),                                          # side channel
    .bm_row(8, 5, 10, "200", "200")                                            # another river
  )
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 4L, 8L))
})

test_that("two barriers at one position both stay, whatever their local codes", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_row(1, 1, 100, "100", "100.2"), .bm_row(2, 1, 100, "100", "100.3"))
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 2L))
})

test_that("a ring keeps every barrier at its first position", {
  conn <- .bm_live_conn()
  # 1 and 4 are at one position, as two gradient classes at one vertex are
  rows <- rbind(.bm_falling_pair(), .bm_row(3, 2, 0, "100", "100.25"),
                .bm_row(4, 1, 100, "100", "100.3"))
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 3L, 4L))
})

test_that("a ring is settled although another river's barrier was kept first", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_falling_pair(), .bm_row(3, 2, 0, "100", "100.25"),
                .bm_row(4, 3, 10, "200", "200"))
  expect_identical(.bm_reduce_rows(conn, rows), c(1L, 3L, 4L))
})

test_that("a barrier with no local code is kept or has a kept one below it", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_falling_pair(), .bm_row(3, 1, 300, "100", NA),
                .bm_row(4, 2, 50, "100.25", NA), .bm_row(5, 3, 10, "200", NA))
  kept <- .bm_reduce_rows(conn, rows)
  expect_true(all(c(1L, 5L) %in% kept))
})

test_that("the reduced table has the columns of its source and leaves no temp table", {
  conn <- .bm_live_conn()
  raw <- frs_test_tbl("bm_cols_raw")
  min <- frs_test_tbl("bm_cols_min")
  on.exit({
    .frs_test_drop(conn, raw)
    .frs_test_drop(conn, min)
  }, add = TRUE, after = FALSE)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s AS SELECT * FROM (VALUES
       (1, 1, 100::float8, '100'::ltree, '100.3'::ltree, 'fall'),
       (2, 1, 500::float8, '100'::ltree, '100.2'::ltree, 'steep'))
     v(id, blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree, label)", raw))
  temp_tables <- function() {
    DBI::dbGetQuery(conn, "SELECT relname FROM pg_class
      WHERE relnamespace = pg_my_temp_schema() AND relkind = 'r'")$relname
  }
  before <- temp_tables()
  frs_barriers_minimal(conn, from = raw, to = min)
  out <- DBI::dbReadTable(conn, DBI::SQL(min))
  expect_identical(names(out), names(DBI::dbReadTable(conn, DBI::SQL(raw))))
  expect_identical(out$label, "fall")
  expect_setequal(temp_tables(), before)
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

test_that("a tolerance too small to move the measure keeps rows at one position too", {
  conn <- .bm_live_conn()
  rows <- rbind(.bm_row(1, 1, 1e6, "100", "100"), .bm_row(2, 1, 1e6, "100", "100"),
                .bm_row(3, 1, 1e6 + 400, "100", "100"))
  expect_identical(.bm_reduce_rows(conn, rows, tolerance = 1e-12), c(1L, 2L))
})
