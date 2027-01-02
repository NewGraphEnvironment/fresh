# frs_near_river(): distance down to the nearest river (#259). Synthetic
# network in pg_temp (helper-near_river.R).

nr_run <- function(conn, q = 3, d = 1000, tbl = "pg_temp.nr_streams",
                   to = "pg_temp.nr_near", ...) {
  frs_near_river(conn, tbl, to, threshold = q, distance_max = d,
                 verbose = FALSE, ...)
}

test_that("bank distance leaves out the target polygon's connector", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  # The connector's own row (10) sits inside polygon 7: distance 0.
  expect_identical(.nr_dist(conn),
                   c(`10` = 0, `11` = 0, `12` = 400, `13` = 900,
                     `14` = 1900, `15` = 2900))
  # The river's own rows (5 m3/s) are not measured.
  n_river <- DBI::dbGetQuery(conn, "SELECT count(*)::int n FROM pg_temp.nr_near
                                    WHERE id_segment IN (1, 2, 3)")$n
  expect_identical(n_river, 0L)
})

test_that("distance_max caps at the bank distance, inclusive", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # Scale 0.01: the prefilter passes everything, so the network cap decides.
  .nr_fixture(conn, .nr_tributary(), scale = 0.01)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  # 950 m: t3 is 900 m from the bank but 1000 m from the centreline.
  # Each assertion names its own pair's distance. Since fresh#293 a call
  # replaces only the pairs it walks, so an earlier distance's rows are still
  # in the table and an unfiltered read would see them all.
  nr_run(conn, d = 950)
  expect_identical(names(.nr_dist(conn, d = 950)), c("10", "11", "12", "13"))
  nr_run(conn, d = 1900)
  expect_true("14" %in% names(.nr_dist(conn, d = 1900)))
  nr_run(conn, d = 1899.9)
  expect_false("14" %in% names(.nr_dist(conn, d = 1899.9)))
})

test_that("the bank subtraction holds with the straight-line prefilter live", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # At scale 1 the prefilter radius is distance_max + the longest
  # connector, which must still reach t3's target 1000 m away.
  .nr_fixture(conn, .nr_tributary(), scale = 1)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 950)
  expect_identical(.nr_dist(conn)[["13"]], 900)
})

test_that("a discharge above the river's finds nothing", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = 10, d = 5000)
  expect_length(.nr_dist(conn, q = 10), 0)
})

test_that("NULL discharge is never a target", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  segs <- .nr_tributary()
  segs$mad[segs$id == 2] <- NA
  .nr_fixture(conn, segs)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  # t1 now reaches row 1, past 1000 m of NULL river: 1000 m from the bank.
  expect_identical(.nr_dist(conn)[["11"]], 1000)
  # NULL-discharge rows are measured: row 2 reaches row 1 at 0, row 15
  # reaches row 14 (0.2 m3/s) at 0. Row 2 itself serves no one.
  nr_run(conn, q = 0.1, d = 5000)
  d01 <- .nr_dist(conn, q = 0.1)
  expect_identical(names(d01), c("2", "15"))
})

test_that("two discharges in one call measure each from its own origins", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = c(3, 0.1), d = c(1000, 500))
  expect_identical(.nr_dist(conn),
                   c(`10` = 0, `11` = 0, `12` = 400, `13` = 900))
  # At 0.1 only row 15 (NULL) is below the threshold; row 14 lies at 0.
  expect_identical(.nr_dist(conn, q = 0.1), c(`15` = 0))
})

test_that("one discharge at two distances is walked twice, each on its own", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = c(3, 3), d = c(500, 1000))
  expect_identical(.nr_dist(conn, d = 500), c(`10` = 0, `11` = 0, `12` = 400))
  expect_identical(.nr_dist(conn, d = 1000),
                   c(`10` = 0, `11` = 0, `12` = 400, `13` = 900))
})

test_that("a polygon passed through keeps its connector in the distance", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_passthrough())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = c(3, 0.5), d = c(5000, 5000))
  expect_identical(.nr_dist(conn)[["31"]], 550)
  expect_identical(.nr_dist(conn, q = 0.5)[["31"]], 0)
  # The small river's connector (20, 1 m3/s) is not a target at 0.5.
  expect_identical(.nr_dist(conn)[["21"]], 0)
})

test_that("a jump across a side-line connector into the polygon is the bank", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  local_mocked_bindings(.frs_near_river_polygons = function() "pg_temp.nr_polys")
  .nr_fixture(conn, .nr_sideline())
  # Polygon 7's bank runs along y = 100, where the tributary ends.
  .nr_polys(conn, list(list(wbk = 7, x0 = -10, y0 = -100, x1 = 2100, y1 = 100)))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  expect_equal(.nr_dist(conn), c(`41` = 0, `42` = 400), tolerance = 1e-9)
})

test_that("only the part of a jump inside the polygon is left out", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  local_mocked_bindings(.frs_near_river_polygons = function() "pg_temp.nr_polys")
  .nr_fixture(conn, .nr_sideline())
  # The bank is at y = 50: the tributary ends 50 m outside polygon 7 (on
  # a side channel the walk drops), so 50 m of the 100 m jump counts.
  .nr_polys(conn, list(list(wbk = 7, x0 = -10, y0 = -50, x1 = 2100, y1 = 50)))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  expect_equal(.nr_dist(conn), c(`41` = 50, `42` = 450), tolerance = 1e-9)
  # With no polygon for 7, the whole jump counts.
  DBI::dbExecute(conn, "DELETE FROM pg_temp.nr_polys")
  nr_run(conn, d = 5000)
  expect_equal(.nr_dist(conn), c(`41` = 100, `42` = 500), tolerance = 1e-9)
})

test_that("a tributary meeting its parent mid-row walks only the part below", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # Row 2 now carries 2 m3/s (not a target at 3). The tributary's mouth
  # sits 100 m off row 2's midpoint, so the walk jumps 100 m (polygon 7's
  # entry, left out) and walks 500 m of row 2 down to row 1.
  local_mocked_bindings(.frs_near_river_polygons = function() "pg_temp.nr_polys")
  segs <- .nr_sideline()
  segs$mad[segs$id == 2] <- 2
  .nr_fixture(conn, segs)
  .nr_polys(conn, list(list(wbk = 7, x0 = -10, y0 = -100, x1 = 2100, y1 = 100)))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  # Row 2 itself is now measured: row 1 lies right below it.
  expect_equal(.nr_dist(conn), c(`2` = 0, `41` = 500, `42` = 900),
               tolerance = 1e-9)
})

test_that("two entries into one polygon cannot make an answer depend on the call", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  local_mocked_bindings(.frs_near_river_polygons = function() "pg_temp.nr_polys")
  # The tributary jumps 100 m into polygon 7 onto row 2 (2 m3/s), and row
  # 2 jumps another 100 m onto row 1 (5 m3/s): 200 m of entries against a
  # 100 m allowance (the one side-line connector).
  segs <- .nr_sideline()
  segs$mad[segs$id == 2] <- 2
  segs$y[segs$id == 1] <- -100
  # Row 1 ends at x = 990, so the second jump is not exactly vertical:
  # GEOS 3.9.0 intersects an exactly vertical x = 1000 line with the box
  # as EMPTY (2026-10-21). GEOS 3.11 to 3.13 (arm64) return the line
  # (data-raw/logs/docker_rebuild_324/image_probe.txt); the slant stays so
  # the test passes on a database still on 3.9.0.
  segs$len[segs$id == 1] <- 990
  .nr_fixture(conn, segs)
  .nr_polys(conn, list(list(wbk = 7, x0 = -10, y0 = -150, x1 = 2100, y1 = 100)))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = 3, d = 550)
  alone <- .nr_dist(conn)
  nr_run(conn, q = c(3, 1), d = c(550, 9000))
  expect_identical(.nr_dist(conn), alone)
  # Tributary row 41: 100 + 500 + 100.5 m walked, 100 m left out, where
  # the two entries alone would leave out 200.
  nr_run(conn, q = 3, d = 5000)
  expect_equal(.nr_dist(conn)[["41"]], 100 + 500 + sqrt(100^2 + 10^2) - 100,
               tolerance = 1e-9)
})

test_that("a row the prefilter drops cuts the path behind it", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # The tributary's mouth (0, 0) jumps 1,100 m to river row 61, wholly
  # beyond a 1,000 m reach, which runs on into row 60 (5 m3/s), back
  # within 200 m of the mouth. Through row 61 the river is 1,100 m away.
  segs <- rbind(
    .nr_seg(60, 1, "100", "100.400", 0, 900, 1250L, NA, 5,
            geom = "LINESTRING(0 200, 0 1100)"),
    .nr_seg(61, 1, "100", "100.400", 900, 500, 1250L, NA, 5,
            geom = "LINESTRING(0 1100, 500 1100)"),
    .nr_seg(62, 2, "100.500", drm = 0, len = 100, mad = 0.2,
            geom = "LINESTRING(0 0, -100 0)"))
  .nr_fixture(conn, segs)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, q = 3, d = 1000)
  expect_length(.nr_dist(conn), 0)
  nr_run(conn, q = c(3, 1), d = c(1000, 9000))
  expect_length(.nr_dist(conn), 0)
  nr_run(conn, q = 3, d = 5000)
  expect_equal(.nr_dist(conn)[["62"]], 1100, tolerance = 1e-9)
})

test_that("a stretch outside the table counts at its straight length", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_offtable())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  expect_identical(.nr_dist(conn, d = 5000), c(`51` = 2000, `52` = 2500))
  # One discharge and distance gets one answer, whatever else is asked --
  # read at its own distance, since a call now replaces only its own pairs.
  nr_run(conn, q = c(3, 1), d = c(1000, 9000))
  expect_length(.nr_dist(conn, d = 1000), 0)
  nr_run(conn, q = 3, d = 1000)
  expect_length(.nr_dist(conn, d = 1000), 0)
})

test_that("bank = FALSE measures to the centreline", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.frs_near_river_walk")
  DBI::dbExecute(conn, .frs_near_river_walk_sql("pg_temp.nr_streams",
    "pg_temp.frs_near_river_walk", 3, 5000, conn_max = 100, entry_max = 0,
    bank = FALSE))
  d <- DBI::dbGetQuery(conn, "SELECT origin_id, dist_m
    FROM pg_temp.frs_near_river_walk WHERE threshold = 3
    ORDER BY origin_id")
  expect_identical(stats::setNames(d$dist_m, d$origin_id),
                   c(`10` = 0, `11` = 100, `12` = 500, `13` = 1000,
                     `14` = 2000, `15` = 3000))
})

test_that("on the origin's own line a row upstream is never on the path", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  segs <- .nr_tributary()
  # Row 15 (upstream of 13 and 14) carries a local code below theirs, so
  # FWA_Downstream()'s code branch calls it downstream of both.
  segs$lc[segs$id == 15] <- "100.499"
  .nr_fixture(conn, segs)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn, d = 5000)
  expect_identical(.nr_dist(conn)[c("13", "14")], c(`13` = 900, `14` = 1900))
})

test_that("only the ground the walk covers is replaced", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  nr_run(conn)

  # Three decoys, distinguished by the parent segment the delete keys on
  # (fresh#293). Before 0.54.0 the delete removed every group the streams
  # table mentioned, so the first two went and only the third survived --
  # which is the loss, since a custom AOI never puts them back.
  # as.character(), not %d or %.0f: a bigint comes back from the driver as an
  # integer64, whose underlying bits a numeric format reinterprets -- 1 became
  # 0 here, so the third decoy named ground the table does not hold and
  # survived for the wrong reason (code-check-r.md, "A database driver's value
  # is not a base R type").
  held <- as.character(DBI::dbGetQuery(conn,
    "SELECT min(linear_feature_id) AS l FROM pg_temp.nr_streams")$l)
  expect_match(held, "^[0-9]+$")
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO pg_temp.nr_near
       (id_segment, linear_feature_id, watershed_group_code, measure,
        threshold, distance_max, dist_m)
     VALUES (901, -999, 'TEST', 'discharge', 3, 1000, 1),
            (902, -998, 'OTHR', 'discharge', 3, 1000, 1),
            (903, %s, 'TEST', 'discharge', 3, 1000, 1)", held))
  nr_run(conn)

  kept <- DBI::dbGetQuery(conn,
    "SELECT id_segment FROM pg_temp.nr_near
      WHERE id_segment IN (901, 902, 903) ORDER BY 1")$id_segment
  # Same group, other ground: kept. Other group: kept. Ground this walk
  # holds: replaced, and the walk writes no row at that id_segment.
  expect_identical(as.integer(kept), c(901L, 902L))
  # The walk's own rows are replaced, not duplicated. Decoy 901 is in this
  # group at the same measure and distance, so it is counted too and is
  # excluded here rather than the count being loosened.
  walked <- .nr_dist(conn)
  expect_length(walked[!names(walked) %in% "901"], 4)
})

test_that("frs_near_river reports rows measured and rows with no local code", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  out <- capture.output(frs_near_river(conn, "pg_temp.nr_streams",
    "pg_temp.nr_near", threshold = 3, distance_max = 1000))
  expect_match(out[1], "4 segments within 1000 m; 0 with no local code did not walk")
  # A row with no local code cannot walk, and is counted.
  DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET localcode_ltree = NULL
                        WHERE id_segment = 13")
  out_nc <- capture.output(frs_near_river(conn, "pg_temp.nr_streams",
    "pg_temp.nr_near", threshold = 3, distance_max = 1000))
  expect_match(out_nc[1], "3 segments within 1000 m; 1 with no local code")
  expect_false("13" %in% names(.nr_dist(conn)))
  # Row 1 is the river's bottom row (local code = watershed code), which
  # FWA_Downstream() calls downstream of any deeper code whatever the
  # origin's local code: a row with no local code must still not walk.
  DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET localcode_ltree = '100'
                        WHERE id_segment = 1")
  nr_run(conn, d = 5000)
  expect_false("13" %in% names(.nr_dist(conn)))
})

test_that("frs_near_river validates its inputs", {
  expect_error(frs_near_river(NULL, "a.b", "a.c", 0, 10), "threshold")
  expect_error(frs_near_river(NULL, "a.b", "a.c", c(3, 3), c(1, 1)),
               "distinct")
  expect_error(frs_near_river(NULL, "a.b", "a.c", 3, c(1, 2)), "one per")
  expect_error(frs_near_river(NULL, "a.b", "a.c", 3, Inf), "distance_max")
  expect_error(frs_near_river(NULL, "a;b", "a.c", 3, 1), "invalid characters")
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  segs <- .nr_tributary()
  .nr_fixture(conn, segs)
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.nr_streams DROP COLUMN mad_m3s")
  expect_error(nr_run(conn), "no mad_m3s column.*frs_col_join")
})

test_that("width and order find the river the way discharge does (#262)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  segs <- .nr_tributary()
  river <- segs$blk == 1
  segs$cw <- ifelse(river, 30, 2)
  segs$so <- ifelse(river, 5L, 2L)
  .nr_fixture(conn, segs)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
    threshold = c(3, 20, 4), distance_max = rep(1000, 3),
    measure = c("discharge", "channel_width", "stream_order"),
    verbose = FALSE)
  by_q <- .nr_dist(conn)
  expect_identical(by_q, c(`10` = 0, `11` = 0, `12` = 400, `13` = 900))
  expect_identical(.nr_dist(conn, q = 20, measure = "channel_width"), by_q)
  expect_identical(.nr_dist(conn, q = 4, measure = "stream_order"), by_q)
  # Each measure reads only its own column: with no width on the river,
  # width finds nothing while discharge still does.
  DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET channel_width = NULL
                        WHERE blue_line_key = 1")
  frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
    threshold = c(3, 20), distance_max = c(1000, 1000),
    measure = c("discharge", "channel_width"), verbose = FALSE)
  expect_length(.nr_dist(conn, q = 20, measure = "channel_width"), 0)
  expect_identical(.nr_dist(conn), by_q)
  # An order at or above the threshold makes a row a target, not an origin.
  frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
    threshold = 2, distance_max = 1000, measure = "stream_order",
    verbose = FALSE)
  expect_length(.nr_dist(conn, q = 2, measure = "stream_order"), 0)
})

test_that("frs_near_river validates the measure and refuses a 0.41.0 table", {
  expect_error(frs_near_river(NULL, "a.b", "a.c", 3, 1, measure = "width"),
               "measure must be one of")
  expect_error(frs_near_river(NULL, "a.b", "a.c", c(3, 4), c(1, 1),
                              measure = c("discharge", "discharge", "x")),
               "measure must be one of")
  expect_error(frs_near_river(NULL, "a.b", "a.c", c(3, 3), c(1, 1),
                              measure = "discharge"), "distinct")
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  # Two measures at the same numbers are different pairs.
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  expect_no_error(frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
    c(3, 3), c(1000, 1000), measure = c("discharge", "stream_order"),
    verbose = FALSE))
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.nr_streams DROP COLUMN stream_order")
  expect_error(frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
    4, 1000, measure = "stream_order", verbose = FALSE),
    "no stream_order column.*column of each measure")
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_old")
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.nr_old (id_segment integer,
    watershed_group_code varchar(4), discharge_min double precision,
    distance_max double precision, dist_m double precision)")
  expect_error(frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_old",
    3, 1000, verbose = FALSE), "written by fresh 0.41.0")
})

# --- The table the walk reads (#444) ----------------------------------------
#
# A build updates its streams table, indexes it, and walks it at once. Where
# another transaction that has written something is open all along, PostgreSQL
# marks those indexes `indcheckxmin` and leaves them out of the walk's plan.
# These run on a `working.` table: another session does not hold back the
# cleanup of a temp table, so the fault cannot show on one.

# Run frs_near_river() with the walk's SQL builder wrapped, and return what
# the walk was given: the table it reads, and its plan, taken on the same
# connection with sequential scans discouraged, since a fixture this small
# would be read whole whatever its indexes.
nr_walk_seen <- function(conn, tbl, to, fail = FALSE, ...) {
  build <- .frs_near_river_walk_sql
  seen <- new.env()
  local_mocked_bindings(.frs_near_river_walk_sql = function(table, ...) {
    sql <- build(table, ...)
    seen$table <- table
    rel <- DBI::dbGetQuery(conn, sprintf(
      "SELECT relpersistence::text AS p, array_to_string(reloptions, ',') AS o,
         (SELECT count(*)::int FROM pg_statistic s WHERE s.starelid = c.oid) AS n
       FROM pg_class c WHERE c.oid = to_regclass('%s')", table))
    seen$temp <- rel$p
    seen$options <- rel$o
    seen$analyzed <- rel$n
    DBI::dbExecute(conn, "SET enable_seqscan = off")
    seen$plan <- DBI::dbGetQuery(conn, paste("EXPLAIN", sql))[[1]]
    DBI::dbExecute(conn, "RESET enable_seqscan")
    if (fail) "SELECT no_such_column" else sql
  })
  seen$error <- tryCatch({
    frs_near_river(conn, tbl, to, threshold = 3, distance_max = 1000,
                   verbose = FALSE, ...)
    NULL
  }, error = conditionMessage)
  seen
}

# The index condition of the check of the row above, which runs once per row
# of the join: what sits under the plan's Limit, and nothing else.
nr_row_above_cond <- function(plan) {
  indent <- function(x) nchar(sub("^( *).*$", "\\1", x))
  at <- grep("-> +Limit ", plan)
  stopifnot(length(at) == 1L)
  below <- plan[-seq_len(at)]
  n <- which(indent(below) <= indent(plan[at]))[1] - 1L
  grep("Index Cond:", if (is.na(n)) below else below[seq_len(n)], value = TRUE)
}

# The fixture as a build leaves it: updated in place, committed unless the
# caller holds a transaction, then indexed as frs_habitat_classify() does.
nr_build_streams <- function(conn, tbl) {
  for (i in 1:3) {
    DBI::dbExecute(conn, sprintf("UPDATE %s SET gradient = gradient + 0.001",
                                 tbl))
  }
  .frs_index_working(conn, tbl)
}

# Whether the index the row-above check needs is marked. The mark alone is not
# the fault, but without it the fixture has not reached it.
nr_marked <- function(conn, tbl) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT indcheckxmin AS m FROM pg_index
     WHERE indexrelid = to_regclass('%s_blk_drm_idx')", tbl))$m
}

both_columns <- "blue_line_key = .*downstream_route_measure > "

test_that("the walk uses its indexes while an older writer is open (#444)", {
  skip_if_no_conn()
  tbl <- frs_test_tbl("nr_writer")
  to <- frs_test_tbl("nr_writer_near")
  conn <- frs_db_conn()
  writer <- frs_db_conn()
  on.exit({
    DBI::dbDisconnect(writer)
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s, %s", tbl, to))
    DBI::dbDisconnect(conn)
  })
  .nr_fixture(conn, .nr_tributary(), tbl = tbl)
  # A transaction id, and nothing else: it locks no row and no table.
  DBI::dbBegin(writer)
  DBI::dbGetQuery(writer, "SELECT pg_current_xact_id()::text")
  nr_build_streams(conn, tbl)
  expect_true(nr_marked(conn, tbl))

  seen <- nr_walk_seen(conn, tbl, to)
  expect_null(seen$error)
  expect_match(nr_row_above_cond(seen$plan), both_columns, all = FALSE)
  # And the answer is the fixture's own.
  expect_identical(.nr_dist(conn, to = to),
                   c(`10` = 0, `11` = 0, `12` = 400, `13` = 900))
})

test_that("with nobody else writing the walk uses its indexes (#444 control)", {
  skip_if_no_conn()
  tbl <- frs_test_tbl("nr_alone")
  to <- frs_test_tbl("nr_alone_near")
  conn <- frs_db_conn()
  on.exit({
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s, %s", tbl, to))
    DBI::dbDisconnect(conn)
  })
  .nr_fixture(conn, .nr_tributary(), tbl = tbl)
  nr_build_streams(conn, tbl)
  seen <- nr_walk_seen(conn, tbl, to)
  expect_null(seen$error)
  expect_match(nr_row_above_cond(seen$plan), both_columns, all = FALSE)
})

test_that("the walk uses its indexes inside the caller's transaction (#444)", {
  skip_if_no_conn()
  tbl <- frs_test_tbl("nr_own")
  to <- frs_test_tbl("nr_own_near")
  conn <- frs_db_conn()
  on.exit({
    try(DBI::dbRollback(conn), silent = TRUE)
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s, %s", tbl, to))
    DBI::dbDisconnect(conn)
  })
  .nr_fixture(conn, .nr_tributary(), tbl = tbl)
  # Updates, indexes and walk in one transaction: its own id holds them back.
  DBI::dbBegin(conn)
  nr_build_streams(conn, tbl)
  expect_true(nr_marked(conn, tbl))
  seen <- nr_walk_seen(conn, tbl, to)
  expect_null(seen$error)
  expect_match(nr_row_above_cond(seen$plan), both_columns, all = FALSE)
  DBI::dbRollback(conn)
})

test_that("the copy the walk reads is gone afterwards, failed or not (#444)", {
  skip_if_no_conn()
  tbl <- frs_test_tbl("nr_copy")
  to <- frs_test_tbl("nr_copy_near")
  conn <- frs_db_conn()
  on.exit({
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s, %s", tbl, to))
    DBI::dbDisconnect(conn)
  })
  there <- function(x) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT to_regclass('%s') IS NOT NULL AS x", x))$x
  }
  .nr_fixture(conn, .nr_tributary(), tbl = tbl)
  done <- nr_walk_seen(conn, tbl, to)
  expect_null(done$error)
  # Beside the streams table, not temp: a temp table gets no parallel workers.
  expect_match(done$table, "^working\\.frs_nr_walk_[a-z0-9]+$")
  expect_identical(done$temp, "u")
  # A copy is too small for PostgreSQL to give it workers unasked.
  expect_identical(done$options, "parallel_workers=3")
  # Only ANALYZE writes column statistics; CREATE INDEX sets the row count.
  expect_gt(done$analyzed, 0L)
  expect_false(there(done$table))

  # The copy is made before the walk's transaction opens, so only its DROP
  # removes it, and that has to come after the rollback.
  failed <- nr_walk_seen(conn, tbl, to, fail = TRUE)
  expect_match(failed$error, "no_such_column")
  expect_false(identical(failed$table, done$table))
  expect_false(there(failed$table))

  # A temp streams table gets a temp copy, its name qualified or not.
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  for (src in c("pg_temp.nr_streams", "nr_streams")) {
    temp <- nr_walk_seen(conn, src, "pg_temp.nr_near")
    expect_null(temp$error)
    expect_match(temp$table, "^pg_temp\\.")
    expect_identical(temp$temp, "t")
    expect_false(there(temp$table))
  }
})

test_that("options(fresh.near_river_plan) prints the walk's own plan (#444)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr_near")
  # PostgreSQL's own notices reach R as messages too.
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  expect_no_message(nr_run(conn))
  plain <- .nr_dist(conn)
  withr::local_options(fresh.near_river_plan = TRUE)
  said <- testthat::capture_messages(
    frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.nr_near",
      threshold = c(3, 20), distance_max = c(1000, 500),
      measure = c("discharge", "channel_width"), verbose = FALSE))
  # One a pair, each with its heading, its indexes and its plan.
  expect_length(said, 2)
  expect_match(said[1], "^Near river walk plan, >= 3 m3/s within 1000 m, on pg_temp\\.frs_nr_walk_")
  expect_match(said[2], "channel width >= 20 m within 500 m", fixed = TRUE)
  # The four the walk's plan uses on a real group, each usable.
  for (on in c("btree (blue_line_key)\n",
               "btree (blue_line_key, downstream_route_measure)\n",
               "gist (wscode_ltree)\n", "gist (geom)\n")) {
    expect_match(said, paste0("index usable: ", on), fixed = TRUE, all = TRUE)
  }
  expect_match(said, "GroupAggregate", fixed = TRUE, all = TRUE)
  expect_match(said, "frs_nr_walk_[a-z0-9]+ t ", all = TRUE)
  expect_identical(.nr_dist(conn), plain)
})

test_that(".frs_near_river_plan_text names the indexes a plan cannot use", {
  idx <- data.frame(
    def = c("CREATE INDEX a ON s.t USING btree (blue_line_key)",
            "CREATE INDEX b ON s.t USING gist (geom)"),
    usable = c(TRUE, FALSE))
  out <- strsplit(.frs_near_river_plan_text("s.t", "order >= 4 within 10 m",
    idx, c("Seq Scan", "  Filter: x")), "\n", fixed = TRUE)[[1]]
  expect_identical(out, c(
    "Near river walk plan, order >= 4 within 10 m, on s.t",
    "  index usable: btree (blue_line_key)",
    "  index NOT USABLE YET: gist (geom)",
    "  Seq Scan", "    Filter: x"))
  # No index at all still prints the plan.
  expect_length(strsplit(.frs_near_river_plan_text("s.t", "x", idx[0, ],
    "Seq Scan"), "\n")[[1]], 2)
})
