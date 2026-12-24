test_that("frs_network with no tables returns streams directly", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  result <- frs_network("mock", 360873822, 166030)

  expect_match(sql_sent, "fwa_stream_networks_sp")
  expect_match(sql_sent, "fwa_upstream")
  expect_s3_class(result, "data.frame")
})

test_that("frs_network returns named list for multiple tables", {
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) data.frame())

  result <- frs_network("mock", 360873822, 166030, tables = list(
    streams = "whse_basemapping.fwa_stream_networks_sp",
    lakes = "whse_basemapping.fwa_lakes_poly"
  ))

  expect_type(result, "list")
  expect_named(result, c("streams", "lakes"))
})

test_that("frs_network detects waterbody bridge for lakes", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    lakes = "whse_basemapping.fwa_lakes_poly"
  ))

  expect_match(sql_sent, "wbkeys_network")
  expect_match(sql_sent, "waterbody_key IS NOT NULL")
  expect_match(sql_sent, "fwa_lakes_poly")
})

test_that("frs_network detects waterbody bridge for wetlands", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    wetlands = "whse_basemapping.fwa_wetlands_poly"
  ))

  expect_match(sql_sent, "wbkeys_network")
  expect_match(sql_sent, "fwa_wetlands_poly")
})

test_that("frs_network uses direct query for crossings", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    crossings = "bcfishpass.crossings"
  ))

  expect_match(sql_sent, "fwa_upstream")
  expect_match(sql_sent, "bcfishpass.crossings")
  expect_no_match(sql_sent, "wbkeys_network")
})

test_that("frs_network passes direction downstream", {
  sqls <- list()
  call_n <- 0
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    call_n <<- call_n + 1
    sqls[[call_n]] <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030,
    tables = list(
      streams = "whse_basemapping.fwa_stream_networks_sp",
      lakes = "whse_basemapping.fwa_lakes_poly"
    ),
    direction = "downstream"
  )

  expect_match(sqls[[1]], "fwa_downstream")
  expect_match(sqls[[2]], "fwa_downstream")
})

test_that("frs_network passes custom cols and wscode_col", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    co = list(
      table = "bcfishpass.streams_co_vw",
      cols = c("blue_line_key", "mapping_code", "geom"),
      wscode_col = "wscode",
      localcode_col = "localcode"
    )
  ))

  expect_match(sql_sent, "streams_co_vw")
  expect_match(sql_sent, "s.blue_line_key, s.mapping_code, s.geom")
  # Ref uses standard ltree cols, main query uses custom
  expect_match(sql_sent, "wscode_ltree AS wscode")
  expect_match(sql_sent, "s\\.wscode, s\\.localcode")
})

test_that("frs_network passes extra_where", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    co = list(
      table = "bcfishpass.streams_co_vw",
      wscode_col = "wscode",
      localcode_col = "localcode",
      extra_where = "(s.rearing > 0 OR s.spawning > 0)"
    )
  ))

  expect_match(sql_sent, "rearing > 0 OR s.spawning > 0")
})

test_that("frs_default_cols returns sensible defaults", {
  expect_true("geom" %in% frs_default_cols("whse_basemapping.fwa_stream_networks_sp"))
  expect_true("area_ha" %in% frs_default_cols("whse_basemapping.fwa_lakes_poly"))
  expect_true("barrier_status" %in% frs_default_cols("bcfishpass.crossings"))
  expect_true("species_code" %in% frs_default_cols("bcfishpass.observations_vw"))
  expect_true(all(c("species_code", "geom") %in%
                    frs_default_cols("bcfishobs.observations")))
  expect_true("falls_name" %in% frs_default_cols("bcfishpass.falls_vw"))
  expect_equal(frs_default_cols("some.unknown_table"), "*")
})

test_that("frs_network rejects NULL blue_line_key", {
  expect_error(frs_network("mock", NULL, 166030), "single numeric")
})

test_that("frs_network rejects NA blue_line_key", {
  expect_error(frs_network("mock", NA, 166030), "single numeric")
})

test_that("frs_network rejects character blue_line_key", {
  expect_error(frs_network("mock", "abc", 166030), "single numeric")
})

test_that("frs_network rejects NA downstream_route_measure", {
  expect_error(frs_network("mock", 360873822, NA), "single numeric")
})

test_that("frs_network rejects vector measure", {
  expect_error(frs_network("mock", 360873822, c(100, 200)), "single numeric")
})

test_that("frs_network rejects NA upstream_measure", {
  expect_error(frs_network("mock", 360873822, 166030, upstream_measure = NA), "single numeric")
})

test_that("frs_network rejects character upstream_blk", {
  expect_error(
    frs_network("mock", 360873822, 166030, upstream_measure = 200000, upstream_blk = "bad"),
    "single numeric"
  )
})

test_that("frs_network rejects invalid direction", {
  expect_error(frs_network("mock", 360873822, 166030, direction = "sideways"), "arg")
})

test_that("upstream_measure with downstream direction errors", {
  expect_error(
    frs_network("mock", 360873822, 166030, upstream_measure = 200000, direction = "downstream"),
    "upstream_measure"
  )
})

test_that("upstream_measure <= downstream_route_measure errors on same BLK", {
  expect_error(
    frs_network("mock", 360873822, 200000, upstream_measure = 100000),
    "greater"
  )
})

test_that("upstream_blk skips measure check for different BLK", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    if (grepl("is_upstream", sql)) return(data.frame(is_upstream = TRUE))
    sql_sent <<- sql
    data.frame()
  })

  # upstream_measure < downstream_route_measure but on different BLK — should NOT error
  frs_network("mock", 360873822, 208877, upstream_measure = 838,
    upstream_blk = 360886221, tables = list(
      streams = "whse_basemapping.fwa_stream_networks_sp"
    ))

  # ref_up should use the upstream BLK
  expect_match(sql_sent, "360886221")
  expect_match(sql_sent, "838")
})

test_that("upstream_blk uses different BLK in ref_up for direct table", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    if (grepl("is_upstream", sql)) return(data.frame(is_upstream = TRUE))
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 165115, upstream_measure = 838,
    upstream_blk = 360886221, tables = list(
      crossings = "bcfishpass.crossings"
    ))

  # ref_down uses downstream BLK
  expect_match(sql_sent, "ref_down")
  # ref_up uses upstream BLK
  expect_match(sql_sent, "360886221")
  expect_match(sql_sent, "NOT EXISTS")
})

test_that("upstream_blk on different network errors", {
  call_count <- 0
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    call_count <<- call_count + 1
    if (grepl("fwa_upstream", sql)) {
      # Validation query — not upstream
      data.frame(is_upstream = FALSE)
    } else {
      data.frame()
    }
  })

  expect_error(
    frs_network("mock", 360873822, 208877, upstream_measure = 79244,
      upstream_blk = 356570562, tables = list(
        streams = "whse_basemapping.fwa_stream_networks_sp"
      )),
    "not upstream"
  )
})

test_that("upstream_blk on same network passes validation", {
  call_count <- 0
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    call_count <<- call_count + 1
    if (grepl("fwa_upstream\\(", sql) && grepl("is_upstream", sql)) {
      data.frame(is_upstream = TRUE)
    } else {
      data.frame()
    }
  })

  result <- frs_network("mock", 360873822, 165115, upstream_measure = 838,
    upstream_blk = 360886221, tables = list(
      streams = "whse_basemapping.fwa_stream_networks_sp"
    ))

  # Should have called: 1 validation + 1 data query = 2
  expect_equal(call_count, 2)
})

test_that("upstream_blk uses different BLK in ref_up for waterbody table", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    if (grepl("is_upstream", sql)) return(data.frame(is_upstream = TRUE))
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 165115, upstream_measure = 838,
    upstream_blk = 360886221, tables = list(
      lakes = "whse_basemapping.fwa_lakes_poly"
    ))

  expect_match(sql_sent, "360886221")
  expect_match(sql_sent, "wbkeys_network")
  expect_match(sql_sent, "NOT EXISTS")
})

test_that("upstream_measure generates between SQL for direct table", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 208877, upstream_measure = 233564, tables = list(
    streams = "whse_basemapping.fwa_stream_networks_sp"
  ))

  expect_match(sql_sent, "ref_down")
  expect_match(sql_sent, "ref_up")
  expect_match(sql_sent, "NOT EXISTS")
  expect_match(sql_sent, "208877")
  expect_match(sql_sent, "233564")
})

test_that("upstream_measure generates between SQL for waterbody table", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 208877, upstream_measure = 233564, tables = list(
    lakes = "whse_basemapping.fwa_lakes_poly"
  ))

  expect_match(sql_sent, "ref_down")
  expect_match(sql_sent, "ref_up")
  expect_match(sql_sent, "NOT EXISTS")
  expect_match(sql_sent, "wbkeys_network")
})

test_that("upstream_measure NULL preserves single-ref SQL", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030)

  expect_match(sql_sent, "WITH ref AS")
  expect_no_match(sql_sent, "ref_down")
  expect_no_match(sql_sent, "NOT EXISTS")
})

test_that("upstream_blk without upstream_measure is ignored", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  # upstream_blk provided but upstream_measure is NULL — no subtraction
  frs_network("mock", 360873822, 166030, upstream_blk = 360886221)
  expect_match(sql_sent, "WITH ref AS")
  expect_no_match(sql_sent, "ref_down")
})

test_that("frs_network equal measures on same BLK errors", {
  expect_error(
    frs_network("mock", 360873822, 208877, upstream_measure = 208877),
    "greater"
  )
})

test_that("frs_network same BLK passed as upstream_blk still checks measures", {
  # Explicitly passing upstream_blk = same as blue_line_key should still enforce measure check
  expect_error(
    frs_network("mock", 360873822, 200000, upstream_measure = 100000,
      upstream_blk = 360873822),
    "greater"
  )
})

test_that("frs_network upstream_blk with downstream direction errors", {
  expect_error(
    frs_network("mock", 360873822, 166030, upstream_measure = 838,
      upstream_blk = 360886221, direction = "downstream"),
    "upstream_measure"
  )
})

test_that("frs_check_upstream errors on empty result", {
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    if (grepl("is_upstream", sql)) {
      # Empty result — BLK not found in stream network
      data.frame(is_upstream = logical(0))
    } else {
      data.frame()
    }
  })

  expect_error(
    frs_network("mock", 360873822, 208877, upstream_measure = 838,
      upstream_blk = 999999999, tables = list(
        streams = "whse_basemapping.fwa_stream_networks_sp"
      )),
    "not upstream"
  )
})

test_that("upstream_measure with custom wscode_col", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 208877, upstream_measure = 233564, tables = list(
    obs = list(
      table = "bcfishpass.observations_vw",
      wscode_col = "wscode",
      localcode_col = "localcode"
    )
  ))

  expect_match(sql_sent, "ref_up")
  # Ref always comes from streams with standard ltree cols
  expect_match(sql_sent, "wscode_ltree AS wscode")
  expect_match(sql_sent, "localcode_ltree AS localcode")
  # But the main query uses the custom col names
  expect_match(sql_sent, "s\\.wscode, s\\.localcode")
})

# -- stream guard tests -------------------------------------------------------

test_that("frs_network includes guards for FWA streams by default", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030)

  expect_match(sql_sent, "localcode_ltree IS NOT NULL")
  expect_match(sql_sent, "wscode_ltree <@ '999'")
})

test_that("frs_network skips guards with include_all = TRUE", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, include_all = TRUE)

  expect_no_match(sql_sent, "edge_type NOT IN")
  expect_no_match(sql_sent, "wscode_ltree <@ '999'")
})

test_that("frs_network includes guards in waterbody CTE", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    lakes = "whse_basemapping.fwa_lakes_poly"
  ))

  expect_match(sql_sent, "localcode_ltree IS NOT NULL")
})

test_that("frs_network skips guards for non-FWA tables", {
  sql_sent <- NULL
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
    sql_sent <<- sql
    data.frame()
  })

  frs_network("mock", 360873822, 166030, tables = list(
    streams = list(
      table = "bcfishpass.streams_co_vw",
      wscode_col = "wscode",
      localcode_col = "localcode"
    )
  ))

  expect_no_match(sql_sent, "edge_type NOT IN")
})

# -- clip parameter -----------------------------------------------------------

test_that("frs_network clip param clips results", {
  mock_sf <- sf::st_sf(
    id = 1:2,
    geom = sf::st_sfc(
      sf::st_polygon(list(rbind(c(0, 0), c(5, 0), c(5, 5), c(0, 5), c(0, 0)))),
      sf::st_polygon(list(rbind(c(50, 50), c(51, 50), c(51, 51), c(50, 51), c(50, 50)))),
      crs = 4326
    )
  )
  local_mocked_bindings(frs_db_query = function(conn, sql, ...) mock_sf)

  aoi <- sf::st_sf(
    geom = sf::st_sfc(
      sf::st_polygon(list(rbind(c(0, 0), c(3, 0), c(3, 3), c(0, 3), c(0, 0)))),
      crs = 4326
    )
  )

  result <- frs_network("mock", 360873822, 166030, clip = aoi)
  # Only first polygon intersects, and it should be clipped smaller
  expect_true(nrow(result) == 1L)
})


# --- to= parameter tests ---

test_that("frs_network to= generates CREATE TABLE AS", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  result <- frs_network("mock", 360873822, 166030,
                        to = "working.test_streams")

  # DROP IF EXISTS + CREATE TABLE AS
  expect_length(sql_log, 2)
  expect_match(sql_log[1], "DROP TABLE IF EXISTS working.test_streams")
  expect_match(sql_log[2], "CREATE TABLE working.test_streams AS")
  expect_match(sql_log[2], "fwa_upstream")
  expect_equal(result, "mock")
})

test_that("frs_network to= with multi-table creates suffixed tables", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  result <- frs_network("mock", 360873822, 166030,
    to = "working.byman",
    tables = list(
      streams = "whse_basemapping.fwa_stream_networks_sp",
      lakes = "whse_basemapping.fwa_lakes_poly"
    ))

  # 2 DROP + 2 CREATE
  expect_length(sql_log, 4)
  expect_match(sql_log[1], "DROP TABLE IF EXISTS working.byman_streams")
  expect_match(sql_log[2], "DROP TABLE IF EXISTS working.byman_lakes")
  expect_match(sql_log[3], "CREATE TABLE working.byman_streams AS")
  expect_match(sql_log[4], "CREATE TABLE working.byman_lakes AS")
  expect_equal(result, "mock")
})

test_that("frs_network to= returns conn invisibly", {
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) 0L
  )

  result <- frs_network("mock_conn", 360873822, 166030,
                        to = "working.test")
  expect_equal(result, "mock_conn")
})

test_that("frs_network to= with overwrite=FALSE skips DROP", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_network("mock", 360873822, 166030,
              to = "working.test", overwrite = FALSE)

  # Only CREATE, no DROP
  expect_length(sql_log, 1)
  expect_match(sql_log[1], "CREATE TABLE")
  expect_false(any(grepl("DROP", sql_log)))
})

test_that("frs_network errors when both clip and to provided", {
  expect_error(
    frs_network("mock", 360873822, 166030,
                clip = sf::st_sfc(sf::st_point(c(0, 0))),
                to = "working.test"),
    "clip and to cannot both be provided"
  )
})

test_that("frs_network to= with upstream_measure uses network subtraction", {
  sql_log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    }
  )

  frs_network("mock", 360873822, 166030,
              upstream_measure = 200000,
              to = "working.test")

  create_sql <- sql_log[length(sql_log)]
  expect_match(create_sql, "CREATE TABLE working.test AS")
  expect_match(create_sql, "NOT EXISTS")
  expect_match(create_sql, "ref_up")
})


# --- Integration test for to= ---

test_that("frs_network to= writes table and matches sf return", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit({
    .frs_test_drop(conn, frs_test_tbl("test_network_to"))
    DBI::dbDisconnect(conn)
  })

  blk <- 360873822
  drm <- 208877

  # Get sf result (current behavior)
  sf_result <- frs_network(conn, blk, drm)

  # Write to table
  frs_network(conn, blk, drm, to = frs_test_tbl("test_network_to"))

  # Read back and compare
  db_result <- frs_db_query(conn, sprintf("SELECT * FROM %s", frs_test_tbl("test_network_to")))

  expect_equal(nrow(sf_result), nrow(db_result))
  expect_true("linear_feature_id" %in% names(db_result))
})

test_that("frs_network sends every measure at full precision", {
  # %s keeps 15 significant digits, which can pick the segment before the
  # one a measure starts (#274). Both values need all 17. Each table kind
  # takes its own SQL builder, and upstream_blk adds the upstream check.
  m <- 1234567.8912345678
  um <- 2345678.9123456789
  exact <- c(.frs_sql_exact(m), .frs_sql_exact(um))
  expect_identical(exact[1], "1234567.8912345679")
  for (tbl in list(streams = "whse_basemapping.fwa_stream_networks_sp",
                   crossings = "bcfishpass.crossings",
                   lakes = "whse_basemapping.fwa_lakes_poly")) {
    for (up in list(NULL, um)) {
      sqls <- character(0)
      local_mocked_bindings(frs_db_query = function(conn, sql, ...) {
        sqls <<- c(sqls, sql)
        if (grepl("is_upstream", sql)) data.frame(is_upstream = TRUE) else
          data.frame()
      })
      frs_network("mock", 360873822, m, upstream_measure = up,
        upstream_blk = if (is.null(up)) NULL else 360886221,
        tables = list(t = tbl))
      picks <- sql_measure_picks(sqls)
      expect_identical(picks, if (is.null(up)) exact[1] else
        rep(exact, length.out = length(picks)))
      expect_gt(length(picks), 0)
    }
  }
})
