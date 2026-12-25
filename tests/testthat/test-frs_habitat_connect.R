# frs_habitat_connect(): the connectivity step frs_habitat() runs after
# classify, exported so link can call it with a known-habitat table whose
# known spawning reaches the rearing cluster as a trigger (fresh#189).

# frs_habitat() runs the step through this internal, which takes no
# known-habitat argument: those are the export's alone.
test_that(".frs_run_connectivity keeps the formals frs_habitat() passes", {
  expect_identical(names(formals(.frs_run_connectivity)),
    c("conn", "table", "habitat", "species", "params", "params_fresh",
      "verbose"))
})

test_that(".frs_run_connectivity forwards every argument to frs_habitat_connect", {
  # frs_habitat() ignores the return value, so only the forwarding is pinned.
  # The first six go by position, so the callee's first six formals are pinned
  # too: the mock below takes `...` and cannot see them.
  # Read before mocking: inside local_mocked_bindings() the name is the mock.
  real <- names(formals(frs_habitat_connect))
  expect_identical(real[1:6],
                   c("conn", "table", "habitat", "species", "params",
                     "params_fresh"))
  seen <- NULL
  local_mocked_bindings(frs_habitat_connect = function(...) {
    seen <<- list(...)
    invisible(NULL)
  })
  .frs_run_connectivity("conn", table = "s.streams",
                        habitat = "s.streams_habitat", species = "CO",
                        params = list(p = 1), params_fresh = list(f = 2),
                        verbose = FALSE)
  expect_identical(unname(seen[1:6]),
                   list("conn", "s.streams", "s.streams_habitat", "CO",
                        list(p = 1), list(f = 2)))
  expect_identical(seen$verbose, FALSE)
  # Every name the mock took must be one the real callee accepts.
  passed <- setdiff(names(seen), "")
  expect_identical(passed, "verbose")
  expect_true(all(passed %in% real))
})

test_that("known_species and known_upstream must be alphabetic codes", {
  pf <- data.frame(species_code = "BT", cluster_rearing = TRUE)
  expect_error(frs_habitat_connect("mock", "w.s", "w.h", "BT", list(), pf,
    known = "w.k", known_species = "B T"), "known_species")
  expect_error(frs_habitat_connect("mock", "w.s", "w.h", "BT", list(), pf,
    known = "w.k", known_upstream = "BT;"), "known_upstream")
})

# A blank cell in a character column of parameters_fresh.csv reads as "", not
# NA, wherever another row fills the column (#349). Runs the step with
# frs_cluster() recording what each of its two calls is given.
.hc_directions <- function(pf) {
  # Read before mocking, so the mock can take no argument the real one lacks.
  real <- names(formals(frs_cluster))
  got <- list()
  local_mocked_bindings(frs_cluster = function(...) {
    a <- list(...)
    stopifnot(all(setdiff(names(a), "") %in% real))
    got[[a$label_cluster]] <<- a$direction
  })
  params <- list(XX = list(rules = list(
    spawn = list(list(requires_connected = "rearing")),
    rear = list(list(edge_types = "stream")))))
  frs_habitat_connect("mock", "w.s", "w.h", "XX", params, pf, verbose = FALSE)
  got
}

test_that("a blank cluster direction takes its default (#349)", {
  pf <- data.frame(species_code = "XX", cluster_rearing = TRUE,
    cluster_direction = NA_character_, cluster_bridge_gradient = NA_real_,
    cluster_bridge_distance = NA_real_, cluster_confluence_m = NA_real_,
    cluster_spawning = TRUE, cluster_spawn_direction = NA_character_,
    cluster_spawn_bridge_gradient = NA_real_,
    cluster_spawn_bridge_distance = NA_real_,
    cluster_spawn_confluence_m = NA_real_)
  default <- list(rearing = "upstream", spawning = "both")
  for (v in list(NA_character_, "", "  ", NA)) {
    pf$cluster_direction <- v
    pf$cluster_spawn_direction <- v
    expect_identical(.hc_directions(pf), default, info = format(v))
  }
  # One setting's blank does not reach the other's.
  pf$cluster_direction <- "downstream"
  expect_identical(.hc_directions(pf),
                   list(rearing = "downstream", spawning = "both"))
  pf$cluster_direction <- ""
  pf$cluster_spawn_direction <- "downstream"
  expect_identical(.hc_directions(pf),
                   list(rearing = "upstream", spawning = "downstream"))
})

test_that("a direction left blank in parameters_fresh.csv takes its default (#349)", {
  pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
                                    package = "fresh"))
  row <- pf[pf$species_code == "SK", ]
  other <- row
  row$species_code <- "XX"
  row$cluster_direction <- row$cluster_spawn_direction <- NA
  csv <- tempfile(fileext = ".csv")
  on.exit(unlink(csv))
  # The other row keeps both columns character, as in the bundled file.
  utils::write.csv(rbind(row, other), csv, row.names = FALSE, na = "")
  read <- utils::read.csv(csv)
  expect_identical(read$cluster_direction, c("", "both"))
  expect_identical(.hc_directions(read),
                   list(rearing = "upstream", spawning = "both"))
})

# A synthetic network with upstream_route_measure, which the bridge needs and
# the shared fixture does not carry.
.hc_fixture <- function(conn, segs) {
  .bkt_fixture(conn, segs)
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.bkt_streams
                        ADD COLUMN upstream_route_measure double precision")
  DBI::dbExecute(conn, "UPDATE pg_temp.bkt_streams
                        SET upstream_route_measure =
                          downstream_route_measure + length_metre")
}

# A known-habitat table: one row per (blk, drm, urm, species, indicator).
.hc_known <- function(conn, rows, name = "hc_known") {
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.%s", name))
  DBI::dbExecute(conn, sprintf("CREATE TEMP TABLE %s (
    blue_line_key integer, downstream_route_measure double precision,
    upstream_route_measure double precision, species_code text,
    spawning text)", name))
  for (r in rows) {
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO pg_temp.%s VALUES (%d, %s, %s, '%s', %s)", name,
      as.integer(r[[1]]), r[[2]], r[[3]], r[[4]],
      if (is.na(r[[5]])) "NULL" else sprintf("'%s'", r[[5]])))
  }
  paste0("pg_temp.", name)
}

test_that(".frs_known_segments resolves truthy known rows onto segments", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .hc_fixture(conn, rbind(.bkt_seg(1, 0), .bkt_seg(2, 1000),
                          .bkt_seg(3, 2000)))
  k <- .hc_known(conn, list(
    list(1, 999.6, 2000.4, "BT", "1"),     # rounds to [1000, 2000]
    list(1, 1000, 2000, "BT", "t"),        # covers segment 2 again
    list(1, 2000, 3000, "BT", "-1"),       # negative: not a trigger
    list(1, 0, 1000, "BT", "-4"),
    list(1, 0, 1000, "BT", NA),
    list(1, 0, 1000, "CO", "true")))       # another species
  resolve <- function(mode, species = "BT") {
    .frs_known_segments(conn, from = k, bridge = "pg_temp.bkt_streams",
      species = species, col = "spawning", range_mode = mode,
      to = "pg_temp.hc_out")
    DBI::dbGetQuery(conn, "SELECT id_segment, watershed_group_code,
        linear_feature_id, species_code
      FROM pg_temp.hc_out ORDER BY species_code, id_segment")
  }
  got <- resolve("contain")
  expect_identical(got$id_segment, 2L)     # one row, though two rows cover it
  expect_identical(as.integer(got$linear_feature_id), 2L)
  expect_identical(resolve("contain_round")$id_segment, 2L)
  expect_identical(resolve("overlap")$id_segment, c(1L, 2L, 3L))
  both <- resolve("contain", species = c("BT", "CO"))
  expect_identical(paste(both$species_code, both$id_segment),
                   c("BT 2", "CO 1"))
})

# BT rearing cluster {2} below segment 1, which is known spawning and not
# modelled spawning. Nothing modelled is spawning, so the cluster survives
# only on the trigger.
.hc_params <- function() {
  list(BT = list(rules = list(rear = list(list(edge_types = "stream")))),
       CO = list(rules = list(rear = list(list(edge_types = "stream")))))
}
.hc_pf <- function() {
  data.frame(species_code = c("BT", "CO"), cluster_rearing = TRUE,
             cluster_direction = "both", cluster_bridge_gradient = 0.05,
             cluster_bridge_distance = 10000, cluster_confluence_m = 10,
             cluster_spawning = FALSE, stringsAsFactors = FALSE)
}

test_that("frs_habitat_connect: known spawning keeps rearing and is never written (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  run <- function(known = TRUE, ...) {
    .hc_fixture(conn, rbind(.bkt_seg(1, 2000), .bkt_seg(2, 1000, rear = TRUE)))
    k <- if (known) .hc_known(conn, list(list(1, 2000, 3000, "BT", "1"))) else
      NULL
    frs_habitat_connect(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
      species = "BT", params = .hc_params(), params_fresh = .hc_pf(),
      known = k, verbose = FALSE, ...)
    list(rear = .bkt_flags(conn, "rearing")[["2"]],
         spawn = .bkt_flags(conn, "spawning"))
  }
  expect_false(run(known = FALSE)$rear)
  got <- run()
  expect_true(got$rear)
  expect_false(any(got$spawn))
  # A species outside known_species takes no trigger; a species outside
  # known_upstream loses a cluster whose known spawning is upstream only.
  expect_false(run(known_species = "CO")$rear)
  expect_false(run(known_upstream = "CO")$rear)
  expect_true(run(known_upstream = "BT")$rear)
  # The temp table does not outlive the call.
  expect_false(DBI::dbGetQuery(conn,
    "SELECT to_regclass('pg_temp.frs_known_trigger') IS NOT NULL AS x")$x)
})

test_that("frs_habitat_connect: a bad known table is refused, an empty one does nothing (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .hc_fixture(conn, rbind(.bkt_seg(1, 2000), .bkt_seg(2, 1000, rear = TRUE)))
  call <- function(k, ...) {
    frs_habitat_connect(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
      species = "BT", params = .hc_params(), params_fresh = .hc_pf(),
      known = k, verbose = FALSE, ...)
  }
  expect_error(call("pg_temp.hc_absent"), "not found")
  k <- .hc_known(conn, list(list(1, 2000, 3000, "BT", "1")))
  expect_error(call(k, known_col = "rearing"), "rearing")
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.hc_norange")
  DBI::dbExecute(conn, "CREATE TEMP TABLE hc_norange AS
    SELECT blue_line_key, downstream_route_measure, species_code, spawning
    FROM pg_temp.hc_known")
  expect_error(call("pg_temp.hc_norange"), "upstream_route_measure")
  # Empty: the same result as no known table at all.
  call(.hc_known(conn, list(), name = "hc_empty"))
  expect_false(.bkt_flags(conn, "rearing")[["2"]])
})

# known_upstream's reach depends on the species' cluster_direction: left out
# of it, a species clustered "upstream" takes no trigger (fresh#189,
# code-check round 4).
test_that("frs_habitat_connect: a species outside known_upstream, by cluster_direction (#189)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  run <- function(direction, known_upstream = "CO") {
    # Rearing cluster {2} at 1000-2000 m, the known reach segment 1 above it.
    .hc_fixture(conn, rbind(.bkt_seg(2, 1000, rear = TRUE), .bkt_seg(1, 2000)))
    k <- .hc_known(conn, list(list(1, 2000, 3000, "BT", "1")))
    pf <- .hc_pf()
    pf$cluster_direction <- direction
    frs_habitat_connect(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
      species = "BT", params = .hc_params(), params_fresh = pf, known = k,
      known_upstream = known_upstream, verbose = FALSE)
    .bkt_flags(conn, "rearing")[["2"]]
  }
  # "upstream": the trigger above the cluster counts only through
  # known_upstream.
  expect_false(run("upstream"))
  expect_true(run("upstream", known_upstream = "BT"))
  # "downstream" traces the real FWA network (fwa_downstreamtrace), which
  # this invented one is not: that the downstream check takes the trigger
  # whatever connect_extra_upstream says is pinned on real rows in
  # test-frs_cluster.R ("connect_extra: downstream check takes known spawning
  # downstream").
})

# The lake-adjacent gate of .frs_connected_waterbody() (link#636): spawning
# upstream of rearing is kept when its cluster (segments chained through gaps
# of 1 m or less) lies within 2 m of a waterbody polygon at or above the floor, and
# every member of a kept cluster is kept, touching the lake or not.
#
# Rearing on segment 1 (x 0 to 1000); spawning on 2 and 3 (x 1000 to 3000),
# one cluster whose far end is 1 m from lake A (300 ha); spawning on 4 (x 5000
# to 6000), 0 m from lake B (100 ha, under the 200 ha floor) and 5 m from
# lake C (300 ha). All on wscode 100, so every segment is upstream of rearing.
.cwb_lakes <- function(conn) {
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.cwb_lakes")
  DBI::dbExecute(conn, "CREATE TEMP TABLE cwb_lakes (
    name text, area_ha double precision, geom geometry(Polygon, 3005))")
  DBI::dbExecute(conn, "INSERT INTO pg_temp.cwb_lakes VALUES
    ('A', 300, ST_MakeEnvelope(3001, -100, 3500, 100, 3005)),
    ('B', 100, ST_MakeEnvelope(6000, -100, 6400, 100, 3005)),
    ('C', 300, ST_MakeEnvelope(5000, 5, 6000, 300, 3005))")
  "pg_temp.cwb_lakes"
}

.cwb_lake_run <- function(conn, lake_adjacent) {
  .hc_fixture(conn, rbind(
    .bkt_seg(1, 0, wbk = 11, rear = TRUE),
    .bkt_seg(2, 1000, spawn = TRUE),
    .bkt_seg(3, 2000, spawn = TRUE),
    .bkt_seg(4, 5000, spawn = TRUE)))
  .frs_connected_waterbody(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
    species = "BT", waterbody_poly = .cwb_lakes(conn),
    waterbody_ha_min = 200, bridge_gradient = 0.05, distance_max = 3000,
    spawn_connected = NULL, lake_adjacent = lake_adjacent, verbose = FALSE)
  .bkt_flags(conn, "spawning")
}

test_that("the lake gate keeps a cluster within 2 m of a qualifying lake, every member", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  got <- .cwb_lake_run(conn, lake_adjacent = TRUE)
  expect_identical(unname(got[c("2", "3", "4")]), c(TRUE, TRUE, FALSE))
})

test_that("without the lake gate every spawning segment upstream of rearing is kept", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  got <- .cwb_lake_run(conn, lake_adjacent = FALSE)
  expect_identical(unname(got[c("2", "3", "4")]), c(TRUE, TRUE, TRUE))
})
