# --- Unit tests (no DB) ---

test_that("frs_aggregate validates identifiers", {
  expect_error(
    frs_aggregate("mock", "DROP foo", "working.streams",
                  metrics = c(n = "COUNT(*)")),
    "invalid characters"
  )
})

test_that("frs_aggregate validates direction", {
  expect_error(
    frs_aggregate("mock", "working.pts", "working.streams",
                  metrics = c(n = "COUNT(*)"), direction = "sideways"),
    "direction"
  )
})

test_that("frs_aggregate builds correct upstream SQL", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_aggregate("mock", "working.crossings", "working.streams",
                metrics = c(length_m = "SUM(ST_Length(f.geom))",
                            count = "COUNT(*)"),
                to = "working.result")

  # DROP + CREATE TABLE AS
  expect_length(sql_log, 2)
  expect_match(sql_log[1], "DROP TABLE IF EXISTS working.result")
  expect_match(sql_log[2], "CREATE TABLE working.result")
  expect_match(sql_log[2], "fwa_upstream")
  expect_match(sql_log[2], "SUM.*ST_Length")
  expect_match(sql_log[2], "COUNT")
  expect_match(sql_log[2], "GROUP BY p.blue_line_key, p.downstream_route_measure")
  # Joins to FWA base table for ltree codes, one segment per point as `ref`
  expect_match(sql_log[2], "fwa_stream_networks_sp s")
  expect_match(sql_log[2], "\\) ref")
})

test_that("frs_aggregate builds downstream SQL", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_aggregate("mock", "working.pts", "working.streams",
                metrics = c(length_m = "SUM(ST_Length(f.geom))"),
                direction = "downstream",
                to = "working.result")

  expect_match(sql_log[2], "fwa_downstream")
})

test_that("frs_aggregate adds where filter", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_aggregate("mock", "working.pts", "working.streams",
                metrics = c(n = "COUNT(*)"),
                where = "f.accessible IS TRUE",
                to = "working.result")

  expect_match(sql_log[2], "f.accessible IS TRUE")
})

test_that("frs_aggregate returns conn when writing to table", {
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) 0L
  )

  result <- frs_aggregate("mock_conn", "working.pts", "working.streams",
                          metrics = c(n = "COUNT(*)"),
                          to = "working.result")
  expect_equal(result, "mock_conn")
})

test_that("frs_aggregate uses .frs_opt for feature column names", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  withr::local_options(fresh.wscode_col = "wscode",
                       fresh.localcode_col = "localcode")

  frs_aggregate("mock", "working.pts", "working.streams",
                metrics = c(n = "COUNT(*)"),
                to = "working.result")

  # Features table uses configured column names
  expect_match(sql_log[2], "f.wscode")
  expect_match(sql_log[2], "f.localcode")
  # Points resolve via FWA ref table (always wscode_ltree)
  expect_match(sql_log[2], "ref.wscode_ltree")
})

test_that("frs_aggregate resolves each point to one segment (#333)", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_aggregate("mock", "working.pts", "working.streams",
                metrics = c(n = "COUNT(*)"),
                to = "working.result")

  sql <- gsub("\\s+", " ", sql_log[2])
  # One row per point: the segment holding the measure with the highest
  # start, then the lowest id (frs_point_snap()'s and fwapg's tie-break)
  expect_match(sql, "CROSS JOIN LATERAL \\(", perl = TRUE)
  expect_match(sql,
    "ORDER BY s\\.downstream_route_measure DESC, s\\.linear_feature_id LIMIT 1 \\) ref")
  # the range match is the one the old join used, on the lateral's rows
  expect_match(sql, "s\\.blue_line_key = p\\.blue_line_key")
  expect_match(sql, "p\\.downstream_route_measure >= s\\.downstream_route_measure")
  expect_match(sql, "p\\.downstream_route_measure < s\\.upstream_route_measure")
  # every column of the segment stays reachable as ref.<col> from `where`
  expect_match(sql, "SELECT s\\.\\* FROM whse_basemapping\\.fwa_stream_networks_sp s")
})


# --- Integration tests (live DB) ---

.test_aoi <- function() {
  readRDS(system.file("extdata", "test_streamline.rds", package = "fresh"))
}

test_that("frs_aggregate returns data.frame with collect", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit({
    .frs_test_drop(conn, frs_test_tbl("test_agg_streams"))
    .frs_test_drop(conn, frs_test_tbl("test_agg_pts"))
    DBI::dbDisconnect(conn)
  })

  # Extract streams
  frs_extract(conn,
    from = "whse_basemapping.fwa_stream_networks_sp",
    to = frs_test_tbl("test_agg_streams"),
    aoi = .test_aoi(),
    overwrite = TRUE
  )

  # Create a single point table from the first segment
  DBI::dbExecute(conn,
    sprintf("CREATE TABLE %s AS
     SELECT blue_line_key, downstream_route_measure,
            wscode_ltree, localcode_ltree
     FROM %s
     ORDER BY downstream_route_measure
     LIMIT 1", frs_test_tbl("test_agg_pts"), frs_test_tbl("test_agg_streams")))

  # Aggregate upstream length
  result <- frs_aggregate(conn,
    points = frs_test_tbl("test_agg_pts"),
    features = frs_test_tbl("test_agg_streams"),
    metrics = c(length_m = "ROUND(SUM(ST_Length(f.geom))::numeric, 1)",
                n_segments = "COUNT(*)"),
    direction = "upstream")

  expect_s3_class(result, "data.frame")
  expect_true("length_m" %in% names(result))
  expect_true("n_segments" %in% names(result))
  expect_true("blue_line_key" %in% names(result))
  expect_true("downstream_route_measure" %in% names(result))
  expect_true(result$n_segments[1] > 0)
  expect_true(result$length_m[1] > 0)
})

test_that("a point where two FWA segments overlap is counted once (#333)", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  # A blue line where a segment (a) starts before the one below it (b)
  # ends: a point at a's start lies in both [downstream, upstream) ranges.
  o <- DBI::dbGetQuery(conn, "
    SELECT a.blue_line_key, a.linear_feature_id AS lfid_at,
           b.linear_feature_id AS lfid_below, a.downstream_route_measure AS m
      FROM whse_basemapping.fwa_stream_networks_sp a
      JOIN whse_basemapping.fwa_stream_networks_sp b
        ON b.blue_line_key = a.blue_line_key
       AND a.downstream_route_measure > b.downstream_route_measure + 2
       AND a.downstream_route_measure < b.upstream_route_measure
     WHERE a.watershed_group_code = 'ADMS' AND a.localcode_ltree IS NOT NULL
       AND b.localcode_ltree IS NOT NULL AND NOT a.wscode_ltree <@ '999'
     ORDER BY a.linear_feature_id, b.linear_feature_id LIMIT 1")
  skip_if(nrow(o) == 0L, "no overlapping segments in ADMS on this database")
  blk <- as.integer(o$blue_line_key)
  lfid_at <- format(o$lfid_at, scientific = FALSE)

  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.agg333_f")
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.agg333_p")
  # The point's blue line, for the upstream walk, and the group's segments
  # on the streams it drains to (an ancestor wscode), for the downstream
  # walk: on this line every segment's wscode equals its localcode, so
  # fwa_downstream() finds none of the line's own segments.
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMP TABLE agg333_f AS
     SELECT s.linear_feature_id, s.blue_line_key, s.downstream_route_measure,
            s.wscode_ltree, s.localcode_ltree, s.length_metre
       FROM whse_basemapping.fwa_stream_networks_sp s
       JOIN whse_basemapping.fwa_stream_networks_sp a
         ON a.linear_feature_id = %s
      WHERE s.blue_line_key = %d
         OR (s.watershed_group_code = 'ADMS'
             AND s.wscode_ltree @> a.wscode_ltree
             AND s.wscode_ltree != a.wscode_ltree)", lfid_at, blk))
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMP TABLE agg333_p AS
     SELECT 1 AS pt_id, %d AS blue_line_key,
            %s::double precision AS downstream_route_measure",
    blk, .frs_sql_exact(o$m)))
  # The fixture really has two segments holding the point
  n_hold <- DBI::dbGetQuery(conn, "
    SELECT count(*)::int AS n
      FROM pg_temp.agg333_p p
      JOIN whse_basemapping.fwa_stream_networks_sp s
        ON s.blue_line_key = p.blue_line_key
       AND p.downstream_route_measure >= s.downstream_route_measure
       AND p.downstream_route_measure < s.upstream_route_measure")$n
  expect_equal(n_hold, 2L)

  metrics <- c(n = "COUNT(*)",
               m = "SUM(f.length_metre::numeric)")
  # Each distinct feature once, walked from the point's own segment (a)
  want <- function(fn) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::int AS n, sum(f.length_metre::numeric) AS m
         FROM pg_temp.agg333_f f
         JOIN whse_basemapping.fwa_stream_networks_sp r
           ON r.linear_feature_id = %s
        WHERE %s(r.wscode_ltree, r.localcode_ltree,
                 f.wscode_ltree, f.localcode_ltree)", lfid_at, fn))
  }

  for (dir in c("upstream", "downstream")) {
    w <- want(paste0("fwa_", dir))
    expect_gt(w$n, 0L)
    got <- frs_aggregate(conn, "pg_temp.agg333_p", "pg_temp.agg333_f",
                         metrics = metrics, id_col = "pt_id",
                         direction = dir)
    expect_equal(nrow(got), 1L, info = dir)
    expect_equal(as.integer(got$n), w$n, info = dir)
    expect_equal(as.numeric(got$m), as.numeric(w$m), info = dir)
  }

  # link's form: `where` names the point's segment through ref, which is
  # still the whole FWA row, and agrees with the resolution
  got_ref <- frs_aggregate(conn, "pg_temp.agg333_p", "pg_temp.agg333_f",
                           metrics = metrics, id_col = "pt_id",
                           where = sprintf("ref.linear_feature_id = %s",
                                           lfid_at))
  w <- want("fwa_upstream")
  expect_equal(as.integer(got_ref$n), w$n)
  expect_equal(as.numeric(got_ref$m), as.numeric(w$m))

  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.agg333_f")
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.agg333_p")
})
