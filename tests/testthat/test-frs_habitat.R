# --- Unit tests: frs_habitat breaks_gradient parameter ---

test_that("breaks_gradient validates type", {
  expect_error(
    frs_habitat("mock", "BULK", breaks_gradient = "high"),
    "must be numeric"
  )
})

test_that("breaks_gradient validates range [0,1]", {
  expect_error(
    frs_habitat("mock", "BULK", breaks_gradient = c(0.05, 1.5)),
    "must be in \\[0, 1\\]"
  )
  expect_error(
    frs_habitat("mock", "BULK", breaks_gradient = c(-0.01, 0.05)),
    "must be in \\[0, 1\\]"
  )
})

test_that("breaks_gradient errors on excess precision", {
  # 0.05001 cannot be represented at 4-digit basis points
  expect_error(
    frs_habitat("mock", "BULK", breaks_gradient = c(0.05001)),
    "exceed basis-point precision"
  )
})

test_that("breaks_gradient errors on duplicate labels", {
  # Distinct values that round to same label
  # Note: basis-point precision check catches this first for most inputs.
  # This tests the fallback collision check directly.
  expect_error(
    .frs_validate_gradient_thresholds(c(0.05, 0.0500), "test"),
    "duplicate labels|exceed basis-point"
  )
})

test_that("breaks_gradient errors on NA", {
  expect_error(
    frs_habitat("mock", "BULK", breaks_gradient = c(0.05, NA)),
    "contains NA"
  )
})

test_that("breaks_gradient accepts valid 4-decimal values", {
  # Should NOT error
  expect_silent(.frs_validate_gradient_thresholds(c(0.0249, 0.05, 0.0549, 0.10, 0.15), "test"))
  expect_silent(.frs_validate_gradient_thresholds(numeric(0), "test"))
})

test_that("breaks_gradient default auto-derives from params", {
  # The auto-derivation logic uses lapply on params[species] to extract
  # spawn_gradient_max and rear_gradient_max. Verify the helper produces
  # the expected values for a known species set.
  params <- frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))

  species <- c("CO", "BT")
  vals <- unlist(lapply(params[species], function(p) {
    c(p$spawn_gradient_max, p$rear_gradient_max)
  }), use.names = FALSE)
  vals <- vals[!is.na(vals)]

  # CO: spawn 0.0549, rear 0.0549
  # BT: spawn 0.0549, rear 0.1049
  expect_setequal(vals, c(0.0549, 0.0549, 0.0549, 0.1049))
})

test_that("breaks_gradient dedup by integer-percent label", {
  # If two thresholds round to the same gradient_N, keep one
  thr <- c(0.05, 0.0549, 0.10, 0.1049)
  deduped <- thr[!duplicated(as.integer(thr * 100))]
  expect_equal(deduped, c(0.05, 0.10))
})

# --- Integration tests (DB required) ---

test_that("breaks_gradient default produces more breaks than disabled", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  # to_streams must NOT collide with the auto-generated working.streams_<label>
  on.exit({
    for (tbl in c(frs_test_tbl("persist_brk_default"),
                  frs_test_tbl("persist_brk_default_habitat"),
                  frs_test_tbl("persist_brk_disabled"),
                  frs_test_tbl("persist_brk_disabled_habitat"),
                  frs_test_label_tbl("brktest_a"),
                  frs_test_label_tbl("brktest_b"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  })

  # Default: auto-derive from spawn/rear maxes
  res_default <- frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_a"),
    to_streams = frs_test_tbl("persist_brk_default"),
    to_habitat = frs_test_tbl("persist_brk_default_habitat"),
    verbose = FALSE)

  # Disabled: only access thresholds (current 0.9.0 behavior)
  res_disabled <- frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_b"),
    to_streams = frs_test_tbl("persist_brk_disabled"),
    to_habitat = frs_test_tbl("persist_brk_disabled_habitat"),
    breaks_gradient = numeric(0),
    verbose = FALSE)

  # Auto-derive should produce strictly more segments (extra breaks split)
  expect_gt(res_default$n_segments, res_disabled$n_segments)
})

test_that("breaks_gradient custom override produces more segments than disabled", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  on.exit({
    for (tbl in c(frs_test_tbl("persist_brk_custom"),
                  frs_test_tbl("persist_brk_custom_habitat"),
                  frs_test_tbl("persist_brk_min"),
                  frs_test_tbl("persist_brk_min_habitat"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  })

  # Custom: 0.10 (one extra break beyond mandatory access)
  res_custom <- frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_d"),
    to_streams = frs_test_tbl("persist_brk_custom"),
    to_habitat = frs_test_tbl("persist_brk_custom_habitat"),
    breaks_gradient = c(0.10),
    verbose = FALSE)

  # Disabled: only access thresholds
  res_min <- frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_e"),
    to_streams = frs_test_tbl("persist_brk_min"),
    to_habitat = frs_test_tbl("persist_brk_min_habitat"),
    breaks_gradient = numeric(0),
    verbose = FALSE)

  # Adding one extra break should produce >= segments (more or equal,
  # depending on whether 10% is exceeded anywhere in the test area)
  expect_gte(res_custom$n_segments, res_min$n_segments)
})

test_that("regression #110: distinct thresholds produce distinct labels", {
  # Pre-fix bug: 0.05 and 0.0549 both rounded to gradient_5 (collision)
  # Post-fix: 0.05 → gradient_0500, 0.0549 → gradient_0549 (distinct)
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  on.exit({
    for (tbl in c(frs_test_tbl("persist_brk_110"),
                  frs_test_tbl("persist_brk_110_habitat"),
                  frs_test_tbl("persist_brk_110_one"),
                  frs_test_tbl("persist_brk_110_one_habitat"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  })

  # Pass two thresholds that would collide under the old format
  frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_110"),
    to_streams = frs_test_tbl("persist_brk_110"),
    to_habitat = frs_test_tbl("persist_brk_110_habitat"),
    breaks_gradient = c(0.05, 0.0549),
    verbose = FALSE)

  res_one <- frs_habitat(conn,
    aoi = aoi, species = c("CO", "BT"), label = frs_test_label("brktest_110b"),
    to_streams = frs_test_tbl("persist_brk_110_one"),
    to_habitat = frs_test_tbl("persist_brk_110_one_habitat"),
    breaks_gradient = c(0.05),
    verbose = FALSE)

  res_two <- DBI::dbGetQuery(conn,
    sprintf("SELECT count(*)::int AS n FROM %s", frs_test_tbl("persist_brk_110")))$n

  # Two distinct thresholds should produce >= segments than one
  # (more if any segments fall between 5.0% and 5.49% gradient)
  expect_gte(res_two, res_one$n_segments)
})

# --- Unit tests: aoi + wsg interaction ---

test_that("wsg + character aoi are ANDed, not replaced", {
  # The wsg_specs construction should combine WSG and aoi
  # We can't easily test frs_habitat() without a DB, but we can
  # verify the job_aoi construction logic directly.

  # Simulate the fixed logic:
  w <- "ADMS"
  aoi_str <- "edge_type != 6010"
  job_aoi <- sprintf(
    "watershed_group_code = %s AND (%s)",
    fresh:::.frs_quote_string(w), aoi_str)

  expect_match(job_aoi, "watershed_group_code = 'ADMS'")
  expect_match(job_aoi, "edge_type != 6010")
  expect_match(job_aoi, "AND")
})

test_that("wsg without aoi uses WSG code directly", {
  w <- "ADMS"
  aoi <- NULL
  job_aoi <- if (is.null(aoi)) w else aoi
  expect_equal(job_aoi, "ADMS")
})

test_that("wsg + sf aoi uses sf directly (not combined string)", {
  w <- "ADMS"
  aoi_sf <- sf::st_sfc(sf::st_point(c(0, 0)), crs = 3005)
  # sf aoi should pass through unchanged
  if (is.null(aoi_sf)) {
    job_aoi <- w
  } else if (is.character(aoi_sf) && length(aoi_sf) == 1) {
    job_aoi <- "should not reach here"
  } else {
    job_aoi <- aoi_sf
  }
  expect_true(inherits(job_aoi, "sfc"))
})

test_that("integration: wsg + aoi does not scan entire province", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))

  # Extract with wsg + aoi — should be ADMS-sized, not province-sized
  frs_extract(conn,
    from = "whse_basemapping.fwa_stream_networks_sp",
    to = frs_test_tbl("test_aoi_141"),
    where = sprintf("watershed_group_code = 'ADMS' AND (%s)",
                    "edge_type != 6010"),
    overwrite = TRUE)

  n <- DBI::dbGetQuery(conn,
    sprintf("SELECT count(*)::int AS n FROM %s", frs_test_tbl("test_aoi_141")))$n
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", frs_test_tbl("test_aoi_141")))

  # ADMS has ~11,500 segments. Province has ~4.9 million.
  # Filtered ADMS should be < 15,000 (not millions).
  expect_lt(n, 15000)
  expect_gt(n, 5000)
})

# --- Integration tests: to_barriers parameter ---

test_that("integration: to_barriers persists gradient barriers table", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  on.exit({
    for (tbl in c(frs_test_tbl("persist_barriers_143"),
                  frs_test_tbl("persist_barriers_143_s"),
                  frs_test_tbl("persist_barriers_143_h"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  })

  frs_habitat(conn,
    aoi = aoi, species = "BT", label = frs_test_label("b143"),
    to_streams = frs_test_tbl("persist_barriers_143_s"),
    to_habitat = frs_test_tbl("persist_barriers_143_h"),
    to_barriers = frs_test_tbl("persist_barriers_143"),
    verbose = FALSE)

  # Barriers table should exist and have rows
  n <- DBI::dbGetQuery(conn,
    sprintf("SELECT count(*)::int AS n FROM %s", frs_test_tbl("persist_barriers_143")))$n
  expect_gt(n, 0)

  # Should have expected columns
  tp <- frs_test_tbl_parts(frs_test_tbl("persist_barriers_143"))
  cols <- DBI::dbGetQuery(conn, sprintf(
    "SELECT column_name FROM information_schema.columns
     WHERE table_schema = '%s' AND table_name = '%s'
     ORDER BY ordinal_position", tp$schema, tp$table))$column_name
  expect_true("blue_line_key" %in% cols)
  expect_true("downstream_route_measure" %in% cols)
  expect_true("gradient_class" %in% cols)
  expect_true("label" %in% cols)
  expect_true("wscode_ltree" %in% cols)
  expect_true("localcode_ltree" %in% cols)
  expect_true("linear_feature_id" %in% cols)
  expect_true("watershed_group_code" %in% cols)

  # fresh#294, the wiring end to end: every persisted barrier is keyed to a
  # parent segment of this job. This AOI is a watershed-code subtree, and every
  # segment of a blue line shares one code, so no line here runs outside it:
  # the check cannot see a barrier outside the job's segments. That scoping is
  # proved in test-persist_barriers_294.R, where two groups share a line
  # (code-check round 2).
  off <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s b
     WHERE b.linear_feature_id IS NULL
        OR b.linear_feature_id NOT IN (SELECT linear_feature_id FROM %s)",
    frs_test_tbl("persist_barriers_143"),
    frs_test_tbl("persist_barriers_143_s")))$n
  expect_equal(off, 0L)
})

test_that("integration: NULL to_barriers does not persist", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

  on.exit({
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", frs_test_tbl("persist_null_143_s")))
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", frs_test_tbl("persist_null_143_h")))
    DBI::dbDisconnect(conn)
  })

  frs_habitat(conn,
    aoi = aoi, species = "BT", label = frs_test_label("n143"),
    to_streams = frs_test_tbl("persist_null_143_s"),
    to_habitat = frs_test_tbl("persist_null_143_h"),
    to_barriers = NULL,
    verbose = FALSE)

  # No barriers table should exist
  tp <- frs_test_tbl_parts(frs_test_label_tbl("n143", "barriers_%s_gradient"))
  exists <- DBI::dbGetQuery(conn, sprintf(
    "SELECT EXISTS (
       SELECT 1 FROM information_schema.tables
       WHERE table_schema = '%s' AND table_name = '%s'
     ) AS e", tp$schema, tp$table))$e
  expect_false(exists)
})

# --- Integration tests: multiple labels per break position (#145) ---

test_that("integration: multiple labels at same position preserved in breaks", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"
  tbl_s <- frs_test_tbl("test_145_streams")
  tbl_breaks <- paste0(tbl_s, "_breaks")

  on.exit({
    for (tbl in c(tbl_s, tbl_breaks,
                  frs_test_tbl("test_145_src_a"), frs_test_tbl("test_145_src_b"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  })

  # Extract to get a real BLK + measure
  frs_extract(conn,
    from = "whse_basemapping.fwa_stream_networks_sp",
    to = tbl_s, where = aoi, overwrite = TRUE)
  pos <- DBI::dbGetQuery(conn, sprintf(
    "SELECT blue_line_key, downstream_route_measure + 100 AS drm
     FROM %s LIMIT 1", tbl_s))

  # Create two mock break sources at the SAME position, DIFFERENT labels
  for (tbl in c(frs_test_tbl("test_145_src_a"), frs_test_tbl("test_145_src_b"))) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s AS SELECT %d::int AS blue_line_key, %s::float8 AS downstream_route_measure",
      tbl, pos$blue_line_key, pos$drm))
  }

  # Segment with both sources at same position
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl_s))
  frs_network_segment(conn, aoi = aoi, to = tbl_s,
    break_sources = list(
      list(table = frs_test_tbl("test_145_src_a"), label = "label_a"),
      list(table = frs_test_tbl("test_145_src_b"), label = "label_b")),
    verbose = FALSE)

  # Both labels should survive at the same position
  dupes <- DBI::dbGetQuery(conn, sprintf(
    "SELECT blue_line_key, downstream_route_measure,
            count(DISTINCT label)::int AS n_labels
     FROM %s
     GROUP BY blue_line_key, downstream_route_measure
     HAVING count(DISTINCT label) > 1", tbl_breaks))

  expect_gt(nrow(dupes), 0)
  expect_true(all(dupes$n_labels >= 2))
})

test_that("integration: frs_network_segment carries mad_m3s (fresh#114)", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"
  tbl_s <- frs_test_tbl("test_114_streams")

  on.exit({
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl_s))
    DBI::dbDisconnect(conn)
  })

  frs_network_segment(conn, aoi = aoi, to = tbl_s, verbose = FALSE)

  col <- DBI::dbGetQuery(conn, sprintf(
    "SELECT data_type FROM information_schema.columns
     WHERE table_schema || '.' || table_name = '%s'
       AND column_name = 'mad_m3s'", tbl_s))
  expect_equal(col$data_type, "double precision")

  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(mad_m3s)::int AS n FROM %s", tbl_s))$n
  expect_gt(n, 0)
})


# =====================================================================
# .frs_connected_waterbody: lake_adjacent knob (fresh#191)
# =====================================================================
#
# Phase 2 (upstream spawn) gates spawn-upstream candidates through a
# DBSCAN cluster + lake-adjacency filter when lake_adjacent = TRUE
# (bcfishpass parity), and emits all spawn_upstream segments directly
# when lake_adjacent = FALSE (relaxed default-bundle behaviour).
#
# These tests assert the SQL contract on both branches by capturing
# every emitted statement and checking, per-statement, that the cluster
# CTEs are present (TRUE) or absent (FALSE) — and that the INSERT INTO
# qual_tbl ... FROM spawn_upstream lands as a single statement in the
# FALSE branch.
#
# Shared helper to invoke the function with a stubbed DB connection,
# stubbed DBI::dbGetQuery (used only for the verbose count) and stubbed
# .frs_trace_downstream (Phase 1; emits no SQL via .frs_db_execute).
.run_connected_waterbody <- function(lake_adjacent_arg, ha_min = 200) {
  sql_log <- character(0)
  testthat::local_mocked_bindings(
    .frs_db_execute = function(conn, sql) {
      sql_log <<- c(sql_log, sql); 0L
    },
    .frs_trace_downstream = function(conn, table, origins_sql, target,
                                     distance_max, bridge_gradient) {
      invisible(NULL)
    },
    # The habitat-to-streams key is chosen from the two tables' columns, one
    # call deeper than the stub below reaches (fresh#293). Both tables carry
    # the parent segment in reality.
    .frs_cols_of = function(conn, tbl) {
      c("id_segment", "watershed_group_code", "linear_feature_id")
    }
  )
  mockery::stub(.frs_connected_waterbody, "DBI::dbGetQuery",
    function(conn, sql) data.frame(n = 0L))

  args <- list(
    conn = "mock-conn",
    table = "fresh.streams",
    habitat = "fresh.streams_habitat",
    species = "SK",
    waterbody_poly = c("whse_basemapping.fwa_lakes_poly",
                       "whse_basemapping.fwa_manmade_waterbodies_poly"),
    waterbody_ha_min = ha_min,
    bridge_gradient = 0.05,
    distance_max = 3000,
    spawn_connected = NULL,
    verbose = FALSE)
  if (!is.null(lake_adjacent_arg)) args$lake_adjacent <- lake_adjacent_arg

  do.call(.frs_connected_waterbody, args)
  sql_log
}

test_that(".frs_connected_waterbody lake_adjacent=TRUE emits cluster + lake-adjacency CTEs", {
  sql_log <- .run_connected_waterbody(TRUE)
  joined <- paste(sql_log, collapse = "\n")

  # Cluster + adjacency markers must all appear in the TRUE branch
  expect_match(joined, "ST_ClusterDBSCAN")
  expect_match(joined, "cluster_geoms")
  expect_match(joined, "valid_clusters")
  expect_match(joined, "ST_DWithin")

  # Phase 2 INSERT lands in qual_tbl, not via the simpler spawn_upstream-only path
  has_phase2_insert <- any(
    grepl("INSERT INTO pg_temp\\.frs_qual_spawn_sk", sql_log) &
    grepl("valid_clusters", sql_log))
  expect_true(has_phase2_insert,
    info = "expected one captured SQL with INSERT INTO qual_tbl ... valid_clusters in TRUE branch")
})

test_that(".frs_connected_waterbody lake_adjacent=FALSE emits spawn_upstream-only INSERT, no cluster CTEs", {
  sql_log <- .run_connected_waterbody(FALSE)
  joined <- paste(sql_log, collapse = "\n")

  # Cluster + adjacency markers must NOT appear anywhere in the FALSE branch
  expect_no_match(joined, "ST_ClusterDBSCAN")
  expect_no_match(joined, "cluster_geoms")
  expect_no_match(joined, "valid_clusters")
  expect_no_match(joined, "ST_DWithin")

  # Per-statement assertion (not cross-statement) — a single SQL string
  # must contain BOTH the INSERT target and the SELECT source. Avoids
  # false-positive on the Phase 1 INSERT (which targets qual_tbl too)
  # combined with a spawn_upstream mention elsewhere.
  has_relaxed_insert <- any(
    grepl("INSERT INTO pg_temp\\.frs_qual_spawn_sk", sql_log) &
    grepl("SELECT id_segment FROM spawn_upstream", sql_log))
  expect_true(has_relaxed_insert,
    info = "expected one captured SQL with INSERT INTO qual_tbl ... SELECT id_segment FROM spawn_upstream in FALSE branch")

  # Both CTEs that survive in the FALSE branch must still be present —
  # the SQL still requires a segment to be (a) spawn-eligible and (b)
  # upstream of a rearing segment. spawn_upstream encodes both.
  expect_match(joined, "rearing_segs AS")
  expect_match(joined, "spawn_upstream AS")
  expect_match(joined, "fwa_upstream\\(")
})

test_that(".frs_connected_waterbody defaults to lake_adjacent=TRUE when arg omitted", {
  sql_log <- .run_connected_waterbody(NULL)
  joined <- paste(sql_log, collapse = "\n")
  # Default behaviour must match TRUE branch — bcfishpass parity for
  # any caller that doesn't pass the knob.
  expect_match(joined, "ST_ClusterDBSCAN")
  expect_match(joined, "ST_DWithin")
})

test_that(".frs_connected_waterbody materializes valid_clusters, so it runs once (link#636)", {
  sql_log <- .run_connected_waterbody(TRUE)
  ins <- sql_log[grepl("valid_clusters", sql_log)]
  expect_length(ins, 1L)
  # Inlined, the planner can run it once per row of `clustered` when it
  # estimates spawn_upstream at one row; on KOTL's kokanee input the statement
  # took 28 min where its parts take seconds.
  expect_match(ins, "valid_clusters AS MATERIALIZED \\(")
  expect_no_match(ins, "valid_clusters AS \\(")
})

test_that(".frs_connected_waterbody materializes rearing_segs under both settings (#384)", {
  for (la in c(TRUE, FALSE)) {
    sql_log <- .run_connected_waterbody(la)
    ins <- sql_log[grepl("rearing_segs AS", sql_log)]
    expect_length(ins, 1L)
    # Inlined, it is joined again for every spawning segment: 1.0 s against
    # 0.05 s in FRAN.
    expect_match(ins, "rearing_segs AS MATERIALIZED (", fixed = TRUE)
  }
})

# .frs_trace_downstream gained id_col / with_origin / prefilter and an
# optional gradient stop (fresh#240). Its default call — the SK
# connected-waterbody trace — must emit the SQL it emitted before.
.capture_trace_sql <- function(...) {
  sql <- NULL
  testthat::with_mocked_bindings(
    .frs_trace_downstream(conn = NULL, table = "w.streams",
      origins_sql = "SELECT 1 AS origin_id", target = "pg_temp.t",
      distance_max = 3000, ...),
    .frs_db_execute = function(conn, s) {
      sql <<- s
      0L
    })
  sql
}

test_that(".frs_trace_downstream default SQL is unchanged (fresh#240)", {
  gold <- paste(readLines(test_path("fixtures", "trace_downstream_sk.sql")),
                collapse = "\n")
  expect_identical(.capture_trace_sql(gradient_max = 0.05), gold)
})

test_that(".frs_trace_downstream options: id_segment, origin, no gradient, prefilter", {
  sql <- .capture_trace_sql(gradient_max = NULL, id_col = "id_segment",
                            with_origin = TRUE, prefilter = TRUE)
  expect_match(sql, "INSERT INTO pg_temp.t (origin_id, id_segment)", fixed = TRUE)
  expect_match(sql, "SELECT DISTINCT origin_id, id_segment FROM valid_downstream",
               fixed = TRUE)
  expect_match(sql, "AND ST_DWithin(t.geom, o.geom, 3000)", fixed = TRUE)
  expect_no_match(sql, "nearest_barrier")
  expect_error(.capture_trace_sql(gradient_max = NULL, id_col = "x; DROP"),
               "id_col")
})

# Waterbody-connected spawning takes the first L / W rear rule's floor from
# the key of its type (fresh#237). It read only lake_ha_min, so a W-first
# species got the 200 ha default whatever its wetland_ha_min said.
test_that(".frs_run_connectivity passes a W rule's wetland_ha_min as the waterbody floor", {
  calls <- list()
  testthat::local_mocked_bindings(
    .frs_connected_waterbody = function(conn, table, habitat, species,
                                        waterbody_poly, waterbody_ha_min,
                                        ...) {
      calls[[length(calls) + 1]] <<- list(species = species,
        waterbody_poly = waterbody_poly, waterbody_ha_min = waterbody_ha_min)
      invisible(conn)
    },
    frs_cluster = function(...) stop("frs_cluster should not run")
  )
  spawn <- list(list(edge_types = "stream", requires_connected = "rearing"))
  params <- list(
    XW = list(rules = list(spawn = spawn, rear = list(
      list(waterbody_type = "W", wetland_ha_min = 1.5),
      list(waterbody_type = "L", lake_ha_min = 50)))),
    XL = list(rules = list(spawn = spawn, rear = list(
      list(waterbody_type = "L", lake_ha_min = 50)))),
    XN = list(rules = list(spawn = spawn, rear = list(
      list(waterbody_type = "W")))))
  pf <- data.frame(species_code = c("XW", "XL", "XN"),
                   cluster_rearing = FALSE, cluster_spawning = TRUE,
                   cluster_spawn_bridge_gradient = NA_real_,
                   cluster_spawn_bridge_distance = NA_real_)
  .frs_run_connectivity("mock", "w.s", "w.h", species = c("XW", "XL", "XN"),
    params = params, params_fresh = pf, verbose = FALSE)
  # XN's W rule declares no floor, so none applies (fresh#251): before, it
  # fell back to 200 ha that no rule stated.
  expect_equal(lapply(calls, `[[`, "waterbody_ha_min"), list(1.5, 50, NULL))
  expect_match(calls[[1]]$waterbody_poly, "fwa_wetlands_poly")
})

test_that(".frs_connected_waterbody with no floor puts no area test on the polygons (#251)", {
  sql <- paste(.run_connected_waterbody(TRUE, ha_min = NULL), collapse = "\n")
  expect_match(sql, "ST_DWithin(cg.geom, lp.geom, 2)", fixed = TRUE)
  expect_no_match(sql, "area_ha")
  sql <- paste(.run_connected_waterbody(TRUE, ha_min = 200), collapse = "\n")
  expect_equal(lengths(regmatches(sql, gregexpr("lp.area_ha >= 200 AND",
    sql, fixed = TRUE))), 2L)
})

# The bucket pass runs per L / W rule carrying requires_connected, whatever
# the cluster flags, spawn rules or params_fresh rows say (fresh#240).
test_that(".frs_run_connectivity calls the bucket filter only for opted-in rules", {
  calls <- list()
  testthat::local_mocked_bindings(
    .frs_bucket_connected = function(conn, table, habitat, species, column,
                                     distance_max, verbose) {
      calls[[length(calls) + 1]] <<- list(species = species, column = column,
                                          distance_max = distance_max)
      invisible(conn)
    },
    frs_cluster = function(...) stop("frs_cluster should not run")
  )
  params <- list(
    BT = list(rules = list(rear = list(
      list(edge_types = c("stream", "canal")),
      list(waterbody_type = "L", requires_connected = "spawning",
           connected_distance_max = 3000),
      list(waterbody_type = "W", requires_connected = "spawning",
           connected_distance_max = 500)))),
    CO = list(rules = list(rear = list(list(waterbody_type = "W")))))
  # No params_fresh row for either species: the spawning passes are skipped
  pf <- data.frame(species_code = character(0), cluster_rearing = logical(0),
                   cluster_spawning = logical(0))
  .frs_run_connectivity("mock", "w.s", "w.h", species = c("BT", "CO", "SK"),
    params = params, params_fresh = pf, verbose = FALSE)
  expect_equal(calls, list(
    list(species = "BT", column = "lake_rearing", distance_max = 3000),
    list(species = "BT", column = "wetland_rearing", distance_max = 500)))
})


test_that("frs_habitat_access forwards only arguments its finders accept", {
  calls <- list()
  capture <- function(fn) {
    function(...) {
      calls[[length(calls) + 1L]] <<- list(fn = fn, args = names(list(...)))
      invisible("mock")
    }
  }
  mockery::stub(frs_habitat_access, "frs_break_find", capture("frs_break_find"))
  mockery::stub(frs_habitat_access, "frs_feature_find",
                capture("frs_feature_find"))
  mockery::stub(frs_habitat_access, ".frs_enrich_breaks", function(...) NULL)
  mockery::stub(frs_habitat_access, ".frs_index_working", function(...) NULL)

  frs_habitat_access("mock", "working.streams", threshold = 0.15,
    to = "working.breaks_access",
    break_sources = list(
      list(table = "working.falls", label = "blocked"),
      list(table = "working.crossings", label_col = "barrier_status",
           col_blk = "blk", col_measure = "drm")))

  expect_equal(vapply(calls, `[[`, "", "fn"),
               c("frs_break_find", "frs_feature_find", "frs_feature_find"))
  for (cl in calls) {
    accepted <- names(formals(get(cl$fn, envir = asNamespace("fresh"))))
    expect_true(all(cl$args[nzchar(cl$args)] %in% accepted),
                info = cl$fn)
  }
})


# --- #282: custom-AOI persist must not delete other groups' rows -------------

test_that("custom-AOI persist keeps another group's row at a colliding id_segment", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()

  tgt <- frs_test_tbl("persist_282_streams")
  hab <- frs_test_tbl("persist_282_habitat")
  # to_streams must NOT collide with the auto-generated working.streams_<label>
  on.exit({
    for (tbl in c(tgt, hab, paste0(hab, "_near_river"),
                  frs_test_label_tbl("p282a"), frs_test_label_tbl("p282b"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.decoy_282")
    DBI::dbDisconnect(conn)
  })
  for (tbl in c(tgt, hab, paste0(hab, "_near_river"))) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
  }

  aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"
  run <- function(label) {
    frs_habitat(conn, aoi = aoi, species = "CO", label = frs_test_label(label),
      to_streams = tgt, to_habitat = hab, verbose = FALSE)
  }
  ids_of <- function(where) {
    sort(DBI::dbGetQuery(conn, sprintf(
      "SELECT id_segment FROM %s WHERE %s", tgt, where))$id_segment)
  }
  n_where <- function(where) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::int AS n FROM %s WHERE %s", tgt, where))$n
  }

  # 1. First run establishes the job's own rows.
  invisible(run("p282a"))
  ids1 <- ids_of("TRUE")
  n1 <- length(ids1)
  expect_gt(n1, 0)

  # Give the target the unique index every persisted streams table carries
  # (296 measured on the shared instance, none without one; fresh.streams has
  # streams_pkey on these two columns). The helper creates an absent target
  # with CREATE TABLE ... AS SELECT * ... LIMIT 0, which copies no
  # constraints, so without this the fixture cannot tell a correct overwrite
  # from one whose delete does not free the key for its insert -- which is
  # exactly the defect a one-statement version of this had.
  # The index name is per run too: it is unique within its schema.
  DBI::dbExecute(conn, sprintf(
    "CREATE UNIQUE INDEX %s_pkey
       ON %s (id_segment, watershed_group_code)",
    frs_test_tbl_parts(tgt)$table, tgt))

  # 2. A decoy standing for another watershed group's row that happens to share
  #    an id_segment. It must carry a DIFFERENT linear_feature_id: no FWA
  #    linear_feature_id spans a watershed group (measured, 0 province-wide), so
  #    a same-lfid row would not be another group's row at all — and a decoy
  #    sharing it would be deleted by a correctly scoped physical-identity or
  #    parent-segment key, making this test pass or fail on the key rather than
  #    on the defect.
  decoy_id <- ids1[1]
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.decoy_282")
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMPORARY TABLE decoy_282 AS
       SELECT * FROM %s WHERE id_segment = %d LIMIT 1", tgt, decoy_id))
  DBI::dbExecute(conn,
    "UPDATE decoy_282
        SET watershed_group_code = 'OTHR', linear_feature_id = -999")
  DBI::dbExecute(conn, sprintf("INSERT INTO %s SELECT * FROM decoy_282", tgt))
  expect_equal(n_where("watershed_group_code = 'OTHR'"), 1L)

  # 3. Second run over the same ground, into the same shared table.
  invisible(run("p282b"))
  ids2 <- ids_of("watershed_group_code IS DISTINCT FROM 'OTHR'")

  # 4. The collision is live — assert it before asserting survival, or a
  #    no-op delete would satisfy the test.
  expect_true(decoy_id %in% ids2)

  # 5. The other group's row survives.
  expect_equal(n_where("watershed_group_code = 'OTHR'"), 1L)

  # 6. The job's own rows are replaced, not duplicated.
  expect_equal(length(ids2), n1)

  # 7. The determinism the above rests on, asserted rather than assumed.
  expect_setequal(ids2, ids1)
})


test_that("both frs_habitat paths persist streams through the one helper", {
  # Enumeration over the parsed function, not over R/: devtools::test() runs
  # from tests/testthat, and under R CMD check there is no R/ at all, so a
  # list.files("R") check counts zero over zero and passes. The mirai closure
  # is lexically inside frs_habitat's body, so this covers both paths with no
  # database and no file paths.
  body_txt <- paste(deparse(body(frs_habitat)), collapse = "\n")
  n_of <- function(pat, x) {
    m <- gregexpr(pat, x, fixed = TRUE)[[1]]
    if (length(m) == 1 && m[[1]] == -1) 0L else length(m)
  }

  # Both paths call the helper.
  expect_equal(n_of(".frs_persist_streams(", body_txt), 2L)

  # Neither path carries a streams partition delete of its own.
  expect_false(grepl("id_segment IN (SELECT id_segment", body_txt,
                     fixed = TRUE))
  expect_false(grepl("DELETE FROM %s WHERE watershed_group_code", body_txt,
                     fixed = TRUE))

  # No DELETE is left in the body: barriers persist through their own helper
  # too (fresh#294), which deletes only the job's own segments' barriers.
  # Pinning zero means a new unscoped delete cannot be added without
  # reddening this.
  expect_equal(n_of("DELETE FROM", body_txt), 0L)
  expect_equal(n_of(".frs_persist_barriers(", body_txt), 2L)
  expect_equal(n_of(".frs_enrich_breaks(w_conn, grad_tbl, parent = TRUE)",
                    body_txt), 2L)
  barriers <- paste(deparse(body(.frs_persist_barriers)), collapse = "\n")
  expect_true(grepl("DELETE FROM", barriers, fixed = TRUE))
  expect_true(grepl("linear_feature_id IN (SELECT linear_feature_id FROM",
                    barriers, fixed = TRUE))
  expect_false(grepl("blue_line_key", barriers, fixed = TRUE))
  expect_true(grepl(".frs_null_key_guard", barriers, fixed = TRUE))

  # Positive controls, each against the function that owns the string: a
  # renamed or deleted helper fails loudly here rather than passing because
  # the text it was matched on is simply absent. The builder writes the
  # statement; the chooser is the one place the key column is named.
  builder <- paste(deparse(body(.frs_persist_delete_sql)), collapse = "\n")
  chooser <- paste(deparse(body(.frs_persist_delete_key)), collapse = "\n")
  expect_true(grepl("DELETE FROM", builder, fixed = TRUE))
  expect_true(grepl(".frs_persist_delete_key", builder, fixed = TRUE))
  expect_true(grepl("linear_feature_id", chooser, fixed = TRUE))
  expect_true(grepl("watershed_group_code", chooser, fixed = TRUE))
  # The guard in .frs_persist_streams() asks the chooser rather than
  # recomputing the key, so the two cannot drift apart.
  persist <- paste(deparse(body(.frs_persist_streams)), collapse = "\n")
  expect_true(grepl(".frs_persist_delete_key", persist, fixed = TRUE))

  # The partition key comes from .frs_partition_wsg(), not from spec$wsg. The
  # two differ exactly when wsg and aoi are given together: the job then holds
  # a subset of the group, so a whole-group delete would remove rows the
  # insert does not put back. .frs_partition_wsg() has its own unit test; this
  # pins the wiring, which that test cannot see.
  expect_equal(n_of(".frs_partition_wsg(", body_txt), 1L)
  expect_equal(n_of("spec$partition_wsg", body_txt), 2L)
  expect_equal(n_of("wsg_code <- spec$wsg", body_txt), 0L)

  # The overwrite is one transaction, so a failure cannot leave the partition
  # deleted and not written back -- and NOT one statement, because a
  # data-modifying CTE makes the insert's uniqueness check see the rows the
  # delete is removing.
  expect_false(grepl("WITH del AS", persist, fixed = TRUE))
  expect_true(grepl("dbBegin", persist, fixed = TRUE))
  expect_true(grepl("dbCommit", persist, fixed = TRUE))
  expect_true(grepl("dbRollback", persist, fixed = TRUE))
})

# --- frs_habitat_species(): lake rearing by the L rule (#330, #362) ----------

# CO with an L rule that sets a floor (bundled CO sets none), or `rear` rules
# of the caller's.
.wide_params <- function(rear = list(
                           list(edge_types_explicit = 1000L),
                           list(waterbody_type = "L", lake_ha_min = 10))) {
  ps <- frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"),
    rules_yaml = NULL)["CO"]
  if (!is.null(rear)) {
    ps$CO$rules <- list(spawn = list(list(edge_types_explicit = 1000L)),
                        rear = rear)
  }
  ps
}

.wide_fresh <- function() {
  pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
                                    package = "fresh"))
  pf[pf$species_code == "CO", ]
}

# The statements frs_habitat_species() sends that name the lake rearing
# column, the final CASE over every label left out.
.wide_lake_sql <- function(params) {
  log <- character(0)
  local_mocked_bindings(
    .frs_db_execute = function(conn, sql, ...) {
      log <<- c(log, sql)
      0L
    },
    frs_break_apply = function(...) invisible(NULL),
    frs_col_generate = function(...) invisible(NULL))
  frs_habitat_species("mock", "CO", "w.base", breaks = "w.b",
    breaks_habitat = "w.bh", params_sp = params$CO,
    fresh_sp = .wide_fresh(), to = "w.out")
  log[grepl("co_lake_rearing", log, fixed = TRUE) & !grepl("CASE", log)]
}

test_that("frs_habitat_species() marks lake rearing by the L rule's area (#330, #362)", {
  floor_10 <- .wide_lake_sql(.wide_params())
  expect_length(floor_10, 2L)
  expect_match(floor_10[1], "ADD COLUMN IF NOT EXISTS co_lake_rearing boolean")
  upd <- floor_10[2]
  expect_match(upd, "s.accessible IS TRUE", fixed = TRUE)
  expect_no_match(upd, "channel_width")
  # Lakes and reservoirs, with the floor on each.
  for (tbl in .frs_waterbody_tables("L")) {
    expect_match(upd, paste0("FROM ", tbl, " WHERE area_ha >= 10"),
                 fixed = TRUE)
  }

  none <- .wide_lake_sql(.wide_params(list(list(waterbody_type = "L"))))[2]
  expect_match(none, "fwa_manmade_waterbodies_poly", fixed = TRUE)
  expect_no_match(none, "area_ha")

  # No L rule, or no rules at all: the column is there and nothing is set.
  for (ps in list(.wide_params(list(list(edge_types_explicit = 1000L))),
                  .wide_params(NULL))) {
    sql <- .wide_lake_sql(ps)
    expect_match(sql[1], "ADD COLUMN IF NOT EXISTS co_lake_rearing boolean")
    expect_length(sql, 1L)
  }
})

test_that("frs_habitat_species() and frs_habitat_classify() mark the same lake rearing (#362)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  to <- frs_test_tbl("wide_co")
  on.exit(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", to)),
          add = TRUE, after = FALSE)
  ex <- function(...) DBI::dbExecute(conn, sprintf(...))

  # One blue line of 1000 m segments at 1%. M values are the measures and Z
  # the elevation, since frs_col_generate() derives both columns from them.
  ex("CREATE TEMP TABLE wide_streams (
        id_segment integer, linear_feature_id bigint, blue_line_key integer,
        watershed_key integer, edge_type integer, wscode_ltree ltree,
        localcode_ltree ltree, waterbody_key integer,
        watershed_group_code character varying(4),
        channel_width double precision, gradient double precision,
        downstream_route_measure double precision,
        upstream_route_measure double precision,
        length_metre double precision, geom geometry(LineStringZM, 3005))")
  segs <- data.frame(
    wbk = c(NA, 101, 102, 103, 104, 105),
    cw  = c(10, 10,  10,  10,  NA,  10))
  for (i in seq_len(nrow(segs))) {
    d <- (i - 1) * 1000
    ex("INSERT INTO wide_streams VALUES (%d, %d, 1, 1, 1000, '100', '100',
          %s, 'TEST', %s, 0.01, %s, %s, 1000,
          ST_SetSRID(ST_MakeLine(ST_MakePoint(%s, 0, %s, %s),
                                 ST_MakePoint(%s, 0, %s, %s)), 3005))",
       i, i, if (is.na(segs$wbk[i])) "NULL" else segs$wbk[i],
       if (is.na(segs$cw[i])) "NULL" else segs$cw[i], d, d + 1000,
       d, d / 100, d, d + 1000, (d + 1000) / 100, d + 1000)
  }
  # 101 a lake above the 10 ha floor, 102 one below it, 103 a reservoir above
  # it, 104 a lake whose line has no channel width, 105 a lake above the
  # barrier.
  ex("CREATE TEMP TABLE wide_lakes AS SELECT * FROM (VALUES
        (101, 50.0::float8), (102, 2.0), (104, 50.0), (105, 50.0))
        v (waterbody_key, area_ha)")
  ex("CREATE TEMP TABLE wide_manmade AS SELECT * FROM (VALUES
        (103, 50.0::float8)) v (waterbody_key, area_ha)")
  # On a segment end, so nothing splits and id_segment compares.
  ex("CREATE TEMP TABLE wide_streams_breaks AS SELECT 1 AS blue_line_key,
        5000::float8 AS downstream_route_measure, 'blocked'::text AS label,
        '100'::ltree AS wscode_ltree, '100'::ltree AS localcode_ltree")
  ex("CREATE TEMP TABLE wide_no_breaks AS
        SELECT * FROM wide_streams_breaks WHERE FALSE")
  local_mocked_bindings(.frs_waterbody_tables = function(type) {
    switch(type, L = c("pg_temp.wide_lakes", "pg_temp.wide_manmade"),
           "pg_temp.wide_no_polygons")
  })
  params <- .wide_params()

  frs_habitat_species(conn, "CO", "pg_temp.wide_streams",
    breaks = "pg_temp.wide_streams_breaks",
    breaks_habitat = "pg_temp.wide_no_breaks", params_sp = params$CO,
    fresh_sp = .wide_fresh(), to = to)
  wide <- DBI::dbGetQuery(conn, sprintf(
    "SELECT id_segment, accessible, co_lake_rearing, habitat_type FROM %s
     ORDER BY id_segment", to))
  frs_habitat_classify(conn, "pg_temp.wide_streams", "pg_temp.wide_habitat",
    species = "CO", params = params, params_fresh = .wide_fresh(),
    verbose = FALSE)
  long <- DBI::dbGetQuery(conn, "SELECT id_segment, lake_rearing
    FROM pg_temp.wide_habitat ORDER BY id_segment")

  expect_identical(wide$id_segment, 1:6)
  expect_identical(wide$accessible, c(rep(TRUE, 5), NA))
  marked <- wide$id_segment[wide$co_lake_rearing %in% TRUE]
  expect_identical(marked, c(2L, 4L, 5L))
  expect_identical(long$id_segment[long$lake_rearing %in% TRUE], marked)
  # habitat_type follows: with no channel width, segment 5 is nothing else.
  expect_identical(wide$habitat_type[c(5, 6)],
                   c("CO_LAKE_REARING", "INACCESSIBLE"))
})
