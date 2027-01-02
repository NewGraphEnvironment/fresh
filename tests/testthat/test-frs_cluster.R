# --- Unit tests: frs_cluster ---

test_that("direction validates", {
  expect_error(
    frs_cluster("mock", "t", "h", direction = "sideways"),
    "direction"
  )
})

test_that("label_cluster must be character scalar", {
  expect_error(
    frs_cluster("mock", "t", "h", label_cluster = 123),
    "invalid characters"
  )
  expect_error(
    frs_cluster("mock", "t", "h", label_cluster = c("a", "b")),
    "length"
  )
})

test_that("label_connect must be character scalar", {
  expect_error(
    frs_cluster("mock", "t", "h", label_connect = TRUE),
    "is.character"
  )
})

test_that("bridge_gradient must be numeric scalar", {
  expect_error(
    frs_cluster("mock", "t", "h", bridge_gradient = "high"),
    "is.numeric"
  )
})

test_that("bridge_distance must be numeric scalar", {
  expect_error(
    frs_cluster("mock", "t", "h", bridge_distance = "far"),
    "is.numeric"
  )
})

test_that("confluence_m must be numeric scalar", {
  expect_error(
    frs_cluster("mock", "t", "h", confluence_m = "ten"),
    "is.numeric"
  )
})

test_that("identifier validation catches bad names", {
  expect_error(
    frs_cluster("mock", "t; DROP TABLE", "h"),
    "invalid characters"
  )
  expect_error(
    frs_cluster("mock", "t", "h", label_cluster = "col; --"),
    "invalid characters"
  )
})

# --- Unit tests: upstream SQL pattern ---

test_that("upstream SQL includes FWA_Upstream and confluence check", {
  sql_log <- character(0)
  local_mocked_bindings(
    # The NULL-group guard queries the table (fresh#308); its own tests are in
    # test-habitat_partition_293.R.
    .frs_group_required = function(conn, table) invisible(NULL),
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    },
    # The habitat-to-streams key is chosen from the two tables' columns, one
    # call deeper than the stub above reaches, so the column lookup is mocked
    # too. Both tables carry the parent segment in reality, which is the case
    # worth asserting the SQL for (fresh#293).
    .frs_cols_of = function(conn, tbl) {
      c("id_segment", "watershed_group_code", "linear_feature_id")
    }
  )

  mockery::stub(frs_cluster, "DBI::dbGetQuery", function(conn, sql) {
    if (grepl("DISTINCT h.species_code", sql, fixed = TRUE)) {
      return(data.frame(species_code = "CO", stringsAsFactors = FALSE))
    }
    data.frame(n = 10L)
  })

  frs_cluster("mock", "fresh.streams", "fresh.habitat",
    species = "CO", direction = "upstream", verbose = FALSE)

  expect_length(sql_log, 1)
  expect_match(sql_log[1], "ST_ClusterDBSCAN")
  expect_match(sql_log[1], "FWA_Upstream")
  expect_match(sql_log[1], "subpath")
  # The parent stream is tried only on a code of two labels or more (fresh#428).
  expect_match(sql_log[1], "AND nlevel(cm.wscode_ltree) > 1", fixed = TRUE)
  expect_match(sql_log[1], "cluster_minimums")
  expect_match(sql_log[1], "SET rearing = FALSE")
  # Every habitat match carries the parent segment, and the cluster rows carry
  # it so the write-back can pin on it too (fresh#293).
  expect_match(sql_log[1], "h.linear_feature_id = s.linear_feature_id",
               fixed = TRUE)
  expect_match(sql_log[1], "h.linear_feature_id = c.linear_feature_id",
               fixed = TRUE)
})

# --- Unit tests: downstream SQL pattern ---

test_that("downstream SQL includes fwa_downstreamtrace and gradient bridge", {
  sql_log <- character(0)
  local_mocked_bindings(
    # The NULL-group guard queries the table (fresh#308); its own tests are in
    # test-habitat_partition_293.R.
    .frs_group_required = function(conn, table) invisible(NULL),
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    },
    # The habitat-to-streams key is chosen from the two tables' columns, one
    # call deeper than the stub above reaches, so the column lookup is mocked
    # too. Both tables carry the parent segment in reality, which is the case
    # worth asserting the SQL for (fresh#293).
    .frs_cols_of = function(conn, tbl) {
      c("id_segment", "watershed_group_code", "linear_feature_id")
    }
  )

  mockery::stub(frs_cluster, "DBI::dbGetQuery", function(conn, sql) {
    if (grepl("DISTINCT h.species_code", sql, fixed = TRUE)) {
      return(data.frame(species_code = "CO", stringsAsFactors = FALSE))
    }
    data.frame(n = 10L)
  })

  frs_cluster("mock", "fresh.streams", "fresh.habitat",
    species = "CO", direction = "downstream", verbose = FALSE)

  expect_length(sql_log, 1)
  expect_match(sql_log[1], "ST_ClusterDBSCAN")
  expect_match(sql_log[1], "fwa_downstreamtrace")
  expect_match(sql_log[1], "watershed_key")
  expect_match(sql_log[1], "nearest_connect")
  expect_match(sql_log[1], "nearest_barrier")
  expect_match(sql_log[1], "0.05")
  expect_match(sql_log[1], "10000")
  expect_match(sql_log[1], "h.linear_feature_id = s.linear_feature_id",
               fixed = TRUE)
  expect_match(sql_log[1], "h.linear_feature_id = c.linear_feature_id",
               fixed = TRUE)
})

# --- Unit tests: both direction uses temp tables ---

test_that("both direction creates temp table and evaluates independently", {
  sql_log <- character(0)
  local_mocked_bindings(
    # The NULL-group guard queries the table (fresh#308); its own tests are in
    # test-habitat_partition_293.R.
    .frs_group_required = function(conn, table) invisible(NULL),
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql)
      0L
    },
    .frs_cols_of = function(conn, tbl) {
      c("id_segment", "watershed_group_code", "linear_feature_id")
    },
    .frs_cluster_both = function(conn, table, habitat, label_cluster,
                                 label_connect, species, confluence_m,
                                 bridge_gradient, bridge_distance,
                                 connect_extra = NULL,
                                 connect_extra_upstream = TRUE) {
      # Just verify it's called with the right species
      sql_log <<- c(sql_log, paste("BOTH:", species))
    }
  )

  mockery::stub(frs_cluster, "DBI::dbGetQuery", function(conn, sql) {
    data.frame(n = 10L)
  })

  frs_cluster("mock", "fresh.streams", "fresh.habitat",
    species = "CO", direction = "both", verbose = FALSE)

  expect_true(any(grepl("BOTH: CO", sql_log)))
})

# --- Integration tests (DB required) ---

test_that("frs_cluster upstream removes disconnected rearing", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  tbl_streams <- frs_test_tbl("test_cluster_streams")
  tbl_habitat <- frs_test_tbl("test_cluster_habitat")
  on.exit({
    .frs_test_drop(conn, tbl_habitat)
    .frs_test_drop(conn, tbl_streams)
    .frs_test_drop(conn, paste0(tbl_streams, "_breaks"))
    DBI::dbDisconnect(conn)
  })

  # ADMS sub-basin: 188 segments, small enough for fast test
  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  # Segment network with gradient barriers
  frs_network_segment(conn, aoi = aoi, to = tbl_streams,
    break_sources = list(
      list(table = "whse_basemapping.fwa_obstructions_sp",
           where = "obstruction_type = 'Falls'",
           label = "blocked",
           col_measure = "route_measure")
    ), verbose = FALSE)

  # Classify CO habitat

  frs_habitat_classify(conn,
    table = tbl_streams, to = tbl_habitat,
    species = "CO", gate = FALSE, verbose = FALSE)

  # Count rearing before cluster analysis
  n_before <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*) FILTER (WHERE rearing)::int AS n FROM %s
     WHERE species_code = 'CO'", tbl_habitat))$n

  # Run upstream cluster check
  frs_cluster(conn, table = tbl_streams, habitat = tbl_habitat,
    label_cluster = "rearing", label_connect = "spawning",
    species = "CO", direction = "upstream", verbose = FALSE)

  n_after <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*) FILTER (WHERE rearing)::int AS n FROM %s
     WHERE species_code = 'CO'", tbl_habitat))$n

  # Cluster analysis should remove some or keep all — never add
  expect_true(n_after <= n_before)
})

# --- connect_extra: segments that count as label_connect (fresh#189) ---
#
# Known spawning reaches the rearing cluster as a trigger only: the extra rows
# count as `spawning` for the cluster checks and are never written into it.
# One fixture per SQL site that reads label_connect, because one kept cluster
# proves one site. Cluster minima sit at drm >= 1000, out of reach of the
# parent-stream step, except in the test of that step (#428).

# pg_temp.ce_x from the streams rows `ids`, for `species`, plus any extra rows
# given as a data frame (id_segment, watershed_group_code, linear_feature_id,
# species_code).
.ce_extra <- function(conn, ids, species = "BT", extra = NULL) {
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.ce_x")
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMP TABLE ce_x AS
     SELECT id_segment, watershed_group_code, linear_feature_id,
            '%s'::text AS species_code
     FROM pg_temp.bkt_streams WHERE id_segment IN (%s)",
    species, if (length(ids)) paste(ids, collapse = ", ") else "NULL"))
  if (!is.null(extra)) {
    for (i in seq_len(nrow(extra))) {
      DBI::dbExecute(conn, sprintf(
        "INSERT INTO pg_temp.ce_x VALUES (%d, '%s', %d, '%s')",
        extra$id_segment[i], extra$watershed_group_code[i],
        extra$linear_feature_id[i], extra$species_code[i]))
    }
  }
  "pg_temp.ce_x"
}

.ce_spawning <- function(conn) {
  DBI::dbGetQuery(conn, "
    SELECT id_segment, watershed_group_code, species_code, spawning
    FROM pg_temp.bkt_habitat
    ORDER BY id_segment, watershed_group_code, species_code")
}

.ce_cluster <- function(conn, direction, extra = NULL, upstream = TRUE,
                        bridge_gradient = 0.05) {
  frs_cluster(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
    label_cluster = "rearing", label_connect = "spawning", species = "BT",
    direction = direction, bridge_gradient = bridge_gradient,
    bridge_distance = 10000, confluence_m = 10,
    connect_extra = extra, connect_extra_upstream = upstream,
    verbose = FALSE)
}

test_that("connect_extra: upstream check takes known spawning upstream (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # Segment 1 (2000 m) is known spawning, not modelled; the cluster {2} sits
  # below it. Nothing modelled is spawning anywhere.
  segs <- rbind(.bkt_seg(1, 2000), .bkt_seg(2, 1000, rear = TRUE))
  run <- function(ids = 1, upstream = TRUE, extra = NULL, use = TRUE) {
    .bkt_fixture(conn, segs)
    x <- if (use) .ce_extra(conn, ids, extra = extra) else NULL
    before <- .ce_spawning(conn)
    .ce_cluster(conn, "upstream", extra = x, upstream = upstream)
    expect_identical(.ce_spawning(conn), before)
    .bkt_flags(conn, "rearing")[["2"]]
  }
  expect_false(run(use = FALSE))
  expect_true(run())
  expect_false(run(upstream = FALSE))
  # Another species' known row, and another group's row at the same
  # id_segment and parent segment, are not this cluster's trigger.
  expect_false(run(ids = integer(0), extra = data.frame(
    id_segment = 1L, watershed_group_code = "TEST", linear_feature_id = 1L,
    species_code = "CO")))
  expect_false(run(ids = integer(0), extra = data.frame(
    id_segment = 1L, watershed_group_code = "OTHR", linear_feature_id = 1L,
    species_code = "BT")))
})

test_that("connect_extra: downstream check takes known spawning downstream (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  blks <- .cds_pick(conn)
  skip_if(is.null(blks), "no two suitable mainstem blue lines in this database")
  run <- function(use, upstream = TRUE) {
    ids <- .cds_fixture(conn, blks)
    # The valid stream's lowest segment is known spawning, not modelled.
    DBI::dbExecute(conn, "UPDATE pg_temp.bkt_habitat SET spawning = FALSE")
    x <- if (use) .ce_extra(conn, ids$a[1]) else NULL
    before <- .ce_spawning(conn)
    frs_cluster(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
      label_cluster = "rearing", label_connect = "spawning", species = "BT",
      direction = "downstream", bridge_gradient = 1, bridge_distance = 1e6,
      connect_extra = x, connect_extra_upstream = upstream, verbose = FALSE)
    expect_identical(.ce_spawning(conn), before)
    own <- .bkt_flags(conn, "rearing")
    expect_false(own[[as.character(ids$b[2])]])
    own[[as.character(ids$a[2])]]
  }
  expect_false(run(FALSE))
  expect_true(run(TRUE))
  # The upstream switch does not touch the downstream check.
  expect_true(run(TRUE, upstream = FALSE))
})

test_that("connect_extra: both, known spawning upstream only (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  segs <- rbind(.bkt_seg(1, 2000), .bkt_seg(2, 1000, rear = TRUE))
  run <- function(use, upstream = TRUE) {
    .bkt_fixture(conn, segs)
    x <- if (use) .ce_extra(conn, 1) else NULL
    before <- .ce_spawning(conn)
    .ce_cluster(conn, "both", extra = x, upstream = upstream)
    expect_identical(.ce_spawning(conn), before)
    .bkt_flags(conn, "rearing")[["2"]]
  }
  expect_false(run(FALSE))
  expect_true(run(TRUE))
  expect_false(run(TRUE, upstream = FALSE))
})

test_that("connect_extra: both, known spawning downstream only, and a steep segment between (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  run <- function(use, steep = FALSE, upstream = TRUE) {
    segs <- rbind(.bkt_seg(1, 0), .bkt_seg(3, 1000,
                  gradient = if (steep) 0.06 else 0.01),
                  .bkt_seg(2, 2000, rear = TRUE))
    .bkt_fixture(conn, segs)
    x <- if (use) .ce_extra(conn, 1) else NULL
    before <- .ce_spawning(conn)
    .ce_cluster(conn, "both", extra = x, upstream = upstream)
    expect_identical(.ce_spawning(conn), before)
    .bkt_flags(conn, "rearing")[["2"]]
  }
  expect_false(run(FALSE))
  expect_true(run(TRUE))
  # The downstream half takes the trigger whatever the upstream switch says.
  expect_true(run(TRUE, upstream = FALSE))
  expect_false(run(TRUE, steep = TRUE))
})

test_that("connect_extra: both keeps a rearing segment that is itself known spawning (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # Segment 5 is rearing and on known spawning, alone on its river: no cluster
  # check validates it, so only phase 1's protection can keep it.
  segs <- .bkt_seg(5, 1000, rear = TRUE, blk = 4L, wscode = "400")
  run <- function(use) {
    .bkt_fixture(conn, segs)
    x <- if (use) .ce_extra(conn, 5) else NULL
    before <- .ce_spawning(conn)
    .ce_cluster(conn, "both", extra = x)
    expect_identical(.ce_spawning(conn), before)
    .bkt_flags(conn, "rearing")[["5"]]
  }
  expect_false(run(FALSE))
  expect_true(run(TRUE))
})

test_that("connect_extra: known spawning on another river keeps no cluster at a mouth (#428)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # The cluster {2} starts at the mouth of a river with a one-label code, which
  # has no parent stream to look up. Segment 1 is the only known spawning.
  run <- function(direction, ws_known) {
    .bkt_fixture(conn, rbind(
      .bkt_seg(1, 0, blk = 2L, wscode = ws_known, y = 5000),
      .bkt_seg(2, 0, rear = TRUE)))
    .ce_cluster(conn, direction, extra = .ce_extra(conn, 1))
    .bkt_flags(conn, "rearing")[["2"]]
  }
  for (direction in c("upstream", "both")) {
    expect_false(run(direction, "900.100000"), label = direction)
    # Its own tributary still counts, so the known row does reach the check.
    expect_true(run(direction, "100.500000"), label = direction)
  }
})

test_that("connect_extra must carry the keys the habitat match uses (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .bkt_fixture(conn, rbind(.bkt_seg(1, 2000), .bkt_seg(2, 1000, rear = TRUE)))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.ce_bad")
  DBI::dbExecute(conn, "CREATE TEMP TABLE ce_bad AS
    SELECT id_segment, watershed_group_code, 'BT'::text AS species_code
    FROM pg_temp.bkt_streams")
  expect_error(.ce_cluster(conn, "upstream", extra = "pg_temp.ce_bad"),
               "linear_feature_id")
  expect_error(.ce_cluster(conn, "upstream", extra = "pg_temp.ce_absent"),
               "connect_extra")
  expect_error(.ce_cluster(conn, "upstream", extra = "pg_temp.ce_bad",
                           upstream = NA), "connect_extra_upstream")
})
