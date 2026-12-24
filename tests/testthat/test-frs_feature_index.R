# =====================================================================
# frs_feature_index — per-segment arrays of features up/downstream
# =====================================================================
#
# The output is keyed on (id_segment, watershed_group_code): id_segment is
# unique only within a watershed group (fresh#218), so a segments table
# holding several groups, as a persisted fresh.streams does, repeats values
# across them (fresh#277 part 3). The fixture is a pg_temp network with two
# groups sharing id_segment 2 on different blue lines, built out of whole
# cloth: fwa_downstream()/fwa_upstream() are pure, so no FWA rows are
# needed, only fwapg's functions.

# Two groups, one shared id_segment. Features sit on each group's own blue
# line, so the same-blk arm of the join decides every match and the cross-blk
# ltree arm is never true (the codes are unrelated).
.fi_fixture <- function(conn) {
  for (t in c("fi_streams", "fi_features", "fi_dnstr", "fi_upstr")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.%s", t))
  }
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_streams AS SELECT * FROM (VALUES
      (2, 100, 50::double precision, '100'::ltree, '100'::ltree, 'TEST'::text),
      (2, 200, 50, '200', '200', 'OTHR'),
      (3, 200, 0, '200', '200', 'OTHR')
    ) v(id_segment, blue_line_key, downstream_route_measure,
        wscode_ltree, localcode_ltree, watershed_group_code)")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_features AS SELECT * FROM (VALUES
      (10, 100, 10::double precision, '100'::ltree, '100'::ltree),
      (20, 200, 10, '200', '200'),
      (21, 200, 30, '200', '200')
    ) v(feature_id, blue_line_key, downstream_route_measure,
        wscode_ltree, localcode_ltree)")
  invisible(conn)
}

# One row per output row: group, segment, features as "a,b" (NA for none)
.fi_read <- function(conn, to, col) {
  DBI::dbGetQuery(conn, sprintf("
    SELECT watershed_group_code AS wsg, id_segment,
           array_to_string(%s, ',') AS f
    FROM %s ORDER BY 1, 2", col, to))
}

test_that("frs_feature_index keys its output on id_segment and watershed_group_code", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)

  frs_feature_index(conn, "pg_temp.fi_streams", "pg_temp.fi_features",
                    direction = "downstream", to = "pg_temp.fi_dnstr",
                    verbose = FALSE)
  cols <- names(DBI::dbGetQuery(conn, "SELECT * FROM pg_temp.fi_dnstr LIMIT 0"))
  expect_setequal(cols, c("id_segment", "watershed_group_code", "features_dnstr"))

  # TEST's segment 2 sees only its own blue line's feature; OTHR's segment 2,
  # the same id_segment, sees its two; OTHR's segment 3 at the mouth sees none.
  # Grouped on id_segment alone the two 2s collapse into one row of {10,20,21}.
  got <- .fi_read(conn, "pg_temp.fi_dnstr", "features_dnstr")
  expect_equal(got$wsg, c("OTHR", "OTHR", "TEST"))
  expect_equal(got$id_segment, c(2L, 3L, 2L))
  expect_equal(got$f, c("20,21", NA, "10"))

  # The same split upstream: only OTHR's mouth segment has features above it
  frs_feature_index(conn, "pg_temp.fi_streams", "pg_temp.fi_features",
                    direction = "upstream", to = "pg_temp.fi_upstr",
                    verbose = FALSE)
  got <- .fi_read(conn, "pg_temp.fi_upstr", "features_upstr")
  expect_equal(got$wsg, c("OTHR", "OTHR", "TEST"))
  expect_equal(got$id_segment, c(2L, 3L, 2L))
  expect_equal(got$f, c(NA, "20,21", NA))
})

test_that("frs_feature_index indexes the output on both key columns", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)

  frs_feature_index(conn, "pg_temp.fi_streams", "pg_temp.fi_features",
                    to = "pg_temp.fi_dnstr", verbose = FALSE)
  # This session's temp schema only: pg_indexes lists every session's temp
  # tables, so a bare tablename filter also sees another run's fi_dnstr (#279).
  defs <- DBI::dbGetQuery(conn,
    "SELECT indexdef FROM pg_indexes WHERE tablename = 'fi_dnstr'
        AND schemaname = pg_my_temp_schema()::regnamespace::text")$indexdef
  expect_gt(length(defs), 0)
  expect_match(defs, "\\(id_segment, watershed_group_code\\)", all = FALSE)
})

test_that("frs_feature_index names a segments table lacking watershed_group_code", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.fi_streams_nowsg")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_streams_nowsg AS
    SELECT id_segment, blue_line_key, downstream_route_measure,
           wscode_ltree, localcode_ltree
    FROM pg_temp.fi_streams")
  # An existing output table must survive the refusal: the check comes
  # before the DROP that `overwrite = TRUE` would otherwise run first
  DBI::dbExecute(conn, "CREATE TEMP TABLE fi_dnstr AS SELECT 1 AS kept")

  expect_error(
    frs_feature_index(conn, "pg_temp.fi_streams_nowsg", "pg_temp.fi_features",
                      to = "pg_temp.fi_dnstr", verbose = FALSE),
    "segments pg_temp.fi_streams_nowsg must carry watershed_group_code")
  expect_equal(DBI::dbGetQuery(conn, "SELECT kept FROM pg_temp.fi_dnstr")$kept, 1L)
})

# ---------------------------------------------------------------------
# The statement for a table that carries the codes and an id (#402)
# ---------------------------------------------------------------------

# Frozen from fresh 0.63.1, before the lookup was added: the two directions
# differ in the array's name, the measure comparison and the function, and a
# label filter follows the features table.
.fi_frozen <- "CREATE TABLE pg_temp.fi_out AS
     SELECT
       s.id_segment AS id_segment,
       s.watershed_group_code,
       array_agg(f.feature_id ORDER BY f.downstream_route_measure) FILTER (
         WHERE f.feature_id IS NOT NULL
       ) AS features_%1$s
     FROM pg_temp.fi_streams s
     LEFT JOIN (
       SELECT * FROM pg_temp.fi_features%2$s
     ) f ON (
       -- Same BLK: compare measures
       (f.blue_line_key = s.blue_line_key
        AND f.downstream_route_measure %3$s s.downstream_route_measure)
       OR
       -- Cross BLK: ltree traversal
       (f.blue_line_key != s.blue_line_key
        AND f.wscode_ltree IS NOT NULL
        AND s.wscode_ltree IS NOT NULL
        AND %4$s(
          s.wscode_ltree, s.localcode_ltree,
          f.wscode_ltree, f.localcode_ltree
        ))
     )
     GROUP BY s.id_segment, s.watershed_group_code"

test_that("frs_feature_index sends the same statement for a table with codes and an id", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)
  sent <- function(...) {
    log <- character()
    testthat::with_mocked_bindings(
      frs_feature_index(conn, "pg_temp.fi_streams", "pg_temp.fi_features",
                        to = "pg_temp.fi_out", verbose = FALSE, ...),
      .frs_db_execute = function(conn, sql) {
        log <<- c(log, sql)
        DBI::dbExecute(conn, sql)
      },
      .package = "fresh"
    )
    log[startsWith(log, "CREATE TABLE")]
  }
  dn <- c("dnstr", "<=", "fwa_downstream")
  up <- c("upstr", ">=", "fwa_upstream")
  frozen <- function(d, where = "") sprintf(.fi_frozen, d[1], where, d[2], d[3])
  expect_identical(sent(), frozen(dn))
  expect_identical(sent(direction = "upstream"), frozen(up))
  expect_identical(sent(label_filter = "feature_id > 10"),
                   frozen(dn, " WHERE feature_id > 10"))
  expect_identical(sent(direction = "upstream", label_filter = "feature_id > 10"),
                   frozen(up, " WHERE feature_id > 10"))
})

# ---------------------------------------------------------------------
# The table frs_feature_find() writes: no watershed codes (#402)
# ---------------------------------------------------------------------

# Real FWA rows, since the codes are looked up in the FWA network: the whole
# of VICT (the smallest group) as segments, and points on it as the caller
# would have them, with no codes. pg_temp.fi_truth keeps, for each point, the
# codes of the segment it was made on, so what a test expects never comes
# from the lookup. Points:
#   m<id>  mid-way along every 10th segment that has a local code
#   gap    between a segment's upstream_route_measure and the next segment's
#          start on the line, where a tributary joins between the two: the
#          lower segment holds it, and the upper one's codes would lose it
#          from the tributary's answer
#   past   10 m above the top of a line that others join: no segment holds it
.fi_real <- function(conn) {
  for (t in c("fi_net", "fi_truth", "fi_points", "fi_found", "fi_out")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.%s", t))
  }
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_net AS
    SELECT linear_feature_id AS id_segment, linear_feature_id, blue_line_key,
           downstream_route_measure, upstream_route_measure,
           wscode_ltree, localcode_ltree, watershed_group_code
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'VICT'")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_truth AS
    SELECT 'm' || linear_feature_id AS pid, linear_feature_id, blue_line_key,
           (downstream_route_measure + upstream_route_measure) / 2 AS measure,
           wscode_ltree, localcode_ltree
    FROM fi_net
    WHERE linear_feature_id % 10 = 0 AND localcode_ltree IS NOT NULL")
  DBI::dbExecute(conn, "
    INSERT INTO fi_truth
    SELECT 'gap', linear_feature_id, blue_line_key,
           (upstream_route_measure + next_start) / 2,
           wscode_ltree, localcode_ltree
    FROM (SELECT *, lead(downstream_route_measure) OVER w AS next_start,
                 lead(localcode_ltree) OVER w AS next_code
          FROM fi_net
          WINDOW w AS (PARTITION BY blue_line_key
                       ORDER BY downstream_route_measure)) x
    WHERE next_start - upstream_route_measure BETWEEN 0.001 AND 1
      AND EXISTS (
        SELECT 1 FROM fi_net s WHERE s.blue_line_key <> x.blue_line_key
          AND whse_basemapping.fwa_downstream(
                s.wscode_ltree, s.localcode_ltree, x.wscode_ltree, x.localcode_ltree)
          AND NOT whse_basemapping.fwa_downstream(
                s.wscode_ltree, s.localcode_ltree, x.wscode_ltree, x.next_code))
    ORDER BY linear_feature_id LIMIT 1")
  DBI::dbExecute(conn, "
    INSERT INTO fi_truth
    SELECT 'past', NULL, blue_line_key, max(upstream_route_measure) + 10,
           NULL, NULL
    FROM fi_net WHERE localcode_ltree IS NOT NULL
    GROUP BY blue_line_key HAVING count(*) > 5
    ORDER BY blue_line_key LIMIT 1")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_points AS
    SELECT pid, blue_line_key, measure AS downstream_route_measure
    FROM fi_truth")
  invisible(conn)
}

# The answer by a join written here, on the codes each point was made with
.fi_expected <- function(conn, direction, where = "true") {
  down <- direction == "downstream"
  DBI::dbGetQuery(conn, sprintf("
    SELECT s.id_segment::text AS id, t.pid,
           t.blue_line_key <> s.blue_line_key AS other_line
    FROM fi_net s JOIN fi_truth t ON
      CASE WHEN t.blue_line_key = s.blue_line_key
           THEN t.measure %s s.downstream_route_measure
           ELSE coalesce(whse_basemapping.%s(s.wscode_ltree, s.localcode_ltree,
                                             t.wscode_ltree, t.localcode_ltree),
                         false) END
    WHERE %s ORDER BY 1, 2",
    if (down) "<=" else ">=", if (down) "fwa_downstream" else "fwa_upstream",
    where))
}

# The output as the same pairs, one row each
.fi_pairs <- function(conn, direction, to = "pg_temp.fi_out") {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT id_segment::text AS id, unnest(features_%s)::text AS pid
     FROM %s ORDER BY 1, 2",
    if (direction == "downstream") "dnstr" else "upstr", to))
}

test_that("frs_feature_index works on the table frs_feature_find writes", {
  skip_if_no_conn()
  skip_if_no_schema("whse_basemapping")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  made <- DBI::dbGetQuery(conn, "SELECT pid FROM fi_truth")$pid
  expect_true(all(c("gap", "past") %in% made))

  frs_feature_find(conn, "pg_temp.fi_net", points_table = "pg_temp.fi_points",
                   col_id = "pid", label = "x", to = "pg_temp.fi_found")
  cols_before <- names(DBI::dbGetQuery(conn, "SELECT * FROM fi_found LIMIT 0"))
  expect_false("wscode_ltree" %in% cols_before)

  for (d in c("downstream", "upstream")) {
    # Only 'past' lies on no segment: 'gap' is held by the lower one
    expect_message(
      frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_found",
                        direction = d, to = "pg_temp.fi_out", verbose = FALSE),
      sprintf("^1 of %d features .* 1 on no stream segment, 0 on one with", length(made)))
    want <- .fi_expected(conn, d)
    got <- .fi_pairs(conn, d)
    expect_identical(got, want[c("id", "pid")])
    # The codes decide some of it, for the gap point too
    expect_gt(sum(want$other_line), 0)
    if (d == "downstream") {
      expect_gt(sum(want$other_line & want$pid == "gap"), 0)
    } else {
      expect_gt(sum(want$pid == "past"), 0)
      expect_false(any(want$other_line[want$pid == "past"]))
    }
  }

  # The caller's table is only read
  expect_identical(
    names(DBI::dbGetQuery(conn, "SELECT * FROM fi_found LIMIT 0")), cols_before)
})

test_that("the code lookup agrees with .frs_enrich_breaks(parent = TRUE)", {
  skip_if_no_conn()
  skip_if_no_schema("whse_basemapping")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  got <- DBI::dbGetQuery(conn, sprintf(
    "SELECT b.pid, l.linear_feature_id::text AS seg, l.wscode_ltree::text AS ws,
            l.localcode_ltree::text AS lc
     FROM %s ORDER BY 1", .frs_feature_codes_from("pg_temp.fi_points")))
  DBI::dbExecute(conn, "CREATE TEMP TABLE fi_enriched AS SELECT * FROM fi_points")
  .frs_enrich_breaks(conn, "pg_temp.fi_enriched", parent = TRUE)
  want <- DBI::dbGetQuery(conn, "
    SELECT pid, linear_feature_id::text AS seg, wscode_ltree::text AS ws,
           localcode_ltree::text AS lc
    FROM fi_enriched ORDER BY 1")
  expect_gt(nrow(want), 100)
  expect_identical(got, want)
})

test_that("a label filter is applied before the codes are looked up", {
  skip_if_no_conn()
  skip_if_no_schema("whse_basemapping")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  blk <- DBI::dbGetQuery(conn, "
    SELECT blue_line_key FROM fi_truth WHERE pid = 'past'")$blue_line_key
  where <- sprintf("blue_line_key = %d", blk)
  n <- DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM fi_points WHERE",
                                   where))$n
  expect_message(
    frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_points",
                      direction = "upstream", col_feature_id = "pid",
                      label_filter = where, to = "pg_temp.fi_out",
                      verbose = FALSE),
    sprintf("^1 of %d features .* 1 on no stream segment, 0 on one with", n))
  expect_identical(.fi_pairs(conn, "upstream"),
                   .fi_expected(conn, "upstream", paste0("t.", where))[c("id", "pid")])

  # With every feature on a segment there is nothing to say
  expect_no_message(
    frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_points",
                      col_feature_id = "pid", label_filter = "pid <> 'past'",
                      to = "pg_temp.fi_out", verbose = FALSE),
    message = "own blue line only")
})

test_that("rows whose codes are NULL match on their own line only, with no lookup", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_nullcodes AS
    SELECT *, NULL::ltree AS wscode_ltree, NULL::ltree AS localcode_ltree
    FROM fi_points")
  expect_no_message(
    frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_nullcodes",
                      direction = "upstream", col_feature_id = "pid",
                      to = "pg_temp.fi_out", verbose = FALSE),
    message = "own blue line only")
  want <- .fi_expected(conn, "upstream", "t.blue_line_key = s.blue_line_key")
  expect_gt(nrow(want), 0)
  expect_identical(.fi_pairs(conn, "upstream"), want[c("id", "pid")])
})

# ---------------------------------------------------------------------
# No id column: row position (#402)
# ---------------------------------------------------------------------

test_that("a features table with no id column is indexed by row position", {
  skip_if_no_conn()
  skip_if_no_schema("whse_basemapping")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  by_pid <- function(tbl) {
    DBI::dbGetQuery(conn, sprintf("
      SELECT o.id, p.pid
      FROM (SELECT id_segment::text AS id, unnest(features_dnstr) AS pos
            FROM fi_out) o JOIN %s p ON p.ctid::text = o.pos ORDER BY 1, 2", tbl))
  }
  want <- .fi_expected(conn, "downstream")[c("id", "pid")]

  # Without codes, then with them
  suppressMessages(
    frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_points",
                      to = "pg_temp.fi_out", verbose = FALSE))
  expect_identical(by_pid("fi_points"), want)
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_coded AS
    SELECT pid, blue_line_key, measure AS downstream_route_measure,
           wscode_ltree, localcode_ltree FROM fi_truth")
  frs_feature_index(conn, "pg_temp.fi_net", "pg_temp.fi_coded",
                    to = "pg_temp.fi_out", verbose = FALSE)
  expect_identical(by_pid("fi_coded"), want)
})

# ---------------------------------------------------------------------
# Refusals (#402): each names the table, and comes before the DROP
# ---------------------------------------------------------------------

test_that("frs_feature_index refuses a features table it cannot read, before the DROP", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_noid AS
    SELECT blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree
    FROM fi_features")
  DBI::dbExecute(conn, "CREATE TEMP VIEW fi_noid_vw AS SELECT * FROM fi_noid")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_onecode AS
    SELECT feature_id, blue_line_key, downstream_route_measure, wscode_ltree
    FROM fi_features")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_quoted AS
    SELECT feature_id AS \"Feature_ID\", blue_line_key,
           downstream_route_measure, wscode_ltree, localcode_ltree
    FROM fi_features")
  DBI::dbExecute(conn, "CREATE TEMP TABLE fi_parent (LIKE fi_noid)")
  DBI::dbExecute(conn, "CREATE TEMP TABLE fi_child () INHERITS (fi_parent)")
  DBI::dbExecute(conn, "CREATE TEMP TABLE fi_dnstr AS SELECT 1 AS kept")

  refused <- function(features, pattern, ...) {
    expect_error(
      frs_feature_index(conn, "pg_temp.fi_streams", features,
                        to = "pg_temp.fi_dnstr", verbose = FALSE, ...),
      pattern)
    # The query answering at all shows the transaction is still usable
    expect_identical(
      DBI::dbGetQuery(conn, "SELECT kept FROM pg_temp.fi_dnstr")$kept, 1L)
  }
  DBI::dbBegin(conn)
  refused("pg_temp.fi_noid", "pg_temp.fi_noid has no column station_id",
          col_feature_id = "station_id")
  # The default's own name, written out, is a column the caller named
  refused("pg_temp.fi_noid", "pg_temp.fi_noid has no column feature_id",
          col_feature_id = "feature_id")
  refused("pg_temp.fi_quoted", "pg_temp.fi_quoted has no column Feature_ID",
          col_feature_id = "Feature_ID")
  refused("pg_temp.fi_noid_vw", "pg_temp.fi_noid_vw has no feature_id column and")
  refused("pg_temp.fi_parent", "pg_temp.fi_parent has no feature_id column and")
  refused("pg_temp.fi_onecode",
          "pg_temp.fi_onecode carries wscode_ltree but not localcode_ltree")
  DBI::dbRollback(conn)
})

test_that("the id column is matched the way unquoted SQL resolves it", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_fixture(conn)
  frs_feature_index(conn, "pg_temp.fi_streams", "pg_temp.fi_features",
                    col_feature_id = "FEATURE_ID", to = "pg_temp.fi_dnstr",
                    verbose = FALSE)
  got <- .fi_read(conn, "pg_temp.fi_dnstr", "features_dnstr")
  expect_equal(got$f, c("20,21", NA, "10"))
})

test_that("a feature on a segment with no local code is counted, and kept to its line", {
  skip_if_no_conn()
  skip_if_no_schema("whse_basemapping")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  # A BULK side channel with no local code, and the lines sharing its wscode
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_side AS
    SELECT blue_line_key, wscode_ltree,
           (downstream_route_measure + upstream_route_measure) / 2
             AS downstream_route_measure
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'BULK' AND edge_type = 1100
      AND localcode_ltree IS NULL AND wscode_ltree IS NOT NULL
    ORDER BY linear_feature_id LIMIT 1")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE fi_side_net AS
    SELECT linear_feature_id AS id_segment, n.*
    FROM whse_basemapping.fwa_stream_networks_sp n
    WHERE wscode_ltree = (SELECT wscode_ltree FROM fi_side)
      AND watershed_group_code = 'BULK'")
  DBI::dbExecute(conn, "
    INSERT INTO fi_points SELECT 'side', blue_line_key, downstream_route_measure
    FROM fi_side")
  expect_message(
    frs_feature_index(conn, "pg_temp.fi_side_net", "pg_temp.fi_points",
                      direction = "upstream", col_feature_id = "pid",
                      label_filter = "pid IN ('side', 'past', 'gap')",
                      to = "pg_temp.fi_out", verbose = FALSE),
    "^2 of 3 features .* 1 on no stream segment, 1 on one with no local code")
  lines <- DBI::dbGetQuery(conn, "
    SELECT count(DISTINCT s.blue_line_key)::int AS all_lines,
           count(DISTINCT s.blue_line_key) FILTER (
             WHERE 'side' = ANY (o.features_upstr))::int AS matched,
           bool_and(s.blue_line_key = (SELECT blue_line_key FROM fi_side)) FILTER (
             WHERE 'side' = ANY (o.features_upstr)) AS own
    FROM fi_side_net s JOIN fi_out o USING (id_segment)")
  expect_gt(lines$all_lines, 1L)
  expect_identical(lines$matched, 1L)
  expect_true(lines$own)
})

test_that("looked-up codes are written out once, not carried as pointers", {
  # A long code carried as it is from the network table is read from TOAST
  # storage again for every segment and feature pair, 4 to 5 times slower on
  # BULK. The answer is the same either way, so only the statement can show it
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .fi_real(conn)
  log <- character()
  testthat::with_mocked_bindings(
    suppressMessages(frs_feature_index(
      conn, "pg_temp.fi_net", "pg_temp.fi_points", col_feature_id = "pid",
      to = "pg_temp.fi_out", verbose = FALSE)),
    .frs_db_execute = function(conn, sql) {
      log <<- c(log, sql)
      DBI::dbExecute(conn, sql)
    },
    .package = "fresh"
  )
  sql <- log[startsWith(log, "CREATE TABLE")]
  expect_length(sql, 1L)
  expect_match(sql, "l.wscode_ltree::text::ltree", fixed = TRUE)
  expect_match(sql, "l.localcode_ltree::text::ltree", fixed = TRUE)
  expect_match(sql, "OFFSET 0\\s*\\) f ON")
})
