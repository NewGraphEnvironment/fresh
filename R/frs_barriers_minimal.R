#' Reduce Barriers to Downstream-Most Per Flow Path
#'
#' Given a point table on an FWA stream network, remove the points that a
#' point from the same table, downstream on the same flow path, makes redundant
#' for access blocking.
#'
#' Once the downstream-most barrier on a path is present, any barrier upstream
#' of it is redundant for access-blocking purposes.
#'
#' Every point of `from` is kept, or has a kept one at or below it. A point is
#' removed only where a point that is itself **kept** is downstream of it.
#' What is downstream is what `FWA_Upstream()` answers, and between two points on
#' one `blue_line_key` that counts only where the downstream one has the lower
#' measure.
#'
#' Points on different lines can count as upstream of one another in a ring.
#' Where every point left has another one left below it, the first position by
#' line, measure and codes is kept, with every point at it, and the pass goes on.
#' So a point more than strictly needed can stay. The result does not depend on the
#' order of the rows in `from`.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]). The
#'   call builds session temp tables, so the session must be able to create
#'   them, and every statement must reach the same backend (not pgbouncer's
#'   transaction pooling).
#' @param from Character. Source table (schema-qualified) with barrier
#'   points. Must contain `blue_line_key`, `downstream_route_measure`,
#'   `wscode_ltree`, and `localcode_ltree` columns. Enrich with ltree
#'   columns via [frs_col_join()] if needed.
#' @param to Character. Destination table for minimal barriers.
#'   Default `<schema>.barriers_minimal`, where the schema is `getOption("fresh.schema_working", "working")`.
#' @param tolerance Numeric. Tolerance in metres when comparing positions
#'   on the same reach. Default `1`, which matches bcfishpass convention. At
#'   `0`, two points on one line are compared however close they are. Points at
#'   one position (one `blue_line_key` and one `downstream_route_measure`) do not
#'   remove each other at any tolerance, whatever their codes. A kept point
#'   downstream of them still removes them.
#' @param overwrite Logical. If `TRUE` (default), drop `to` before
#'   creating.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family barriers
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # Typical pipeline: detect gradient barriers, give each the ltree codes of
#' # the segment holding its measure (the upper one where two do), then reduce
#' # for segmentation.
#' frs_break_find(conn,
#'   table     = "whse_basemapping.fwa_stream_networks_sp",
#'   to        = "working.barriers_raw",
#'   attribute = "gradient",
#'   classes   = c("15" = 0.15, "20" = 0.20, "25" = 0.25, "30" = 0.30))
#'
#' frs_col_join(conn, "working.barriers_raw",
#'   from = "(SELECT DISTINCT ON (b.blue_line_key, b.downstream_route_measure)
#'                   b.blue_line_key, b.downstream_route_measure,
#'                   s.wscode_ltree, s.localcode_ltree
#'            FROM working.barriers_raw b
#'            JOIN whse_basemapping.fwa_stream_networks_sp s
#'              ON s.blue_line_key = b.blue_line_key
#'             AND s.downstream_route_measure <= b.downstream_route_measure
#'             AND s.upstream_route_measure > b.downstream_route_measure
#'            ORDER BY b.blue_line_key, b.downstream_route_measure,
#'                     s.downstream_route_measure DESC, s.linear_feature_id)",
#'   cols = c("wscode_ltree", "localcode_ltree"),
#'   by   = c("blue_line_key", "downstream_route_measure"))
#'
#' n_before <- DBI::dbGetQuery(conn,
#'   "SELECT count(*) FROM working.barriers_raw")[[1]]
#'
#' frs_barriers_minimal(conn,
#'   from = "working.barriers_raw",
#'   to   = "working.barriers_minimal")
#'
#' n_after <- DBI::dbGetQuery(conn,
#'   "SELECT count(*) FROM working.barriers_minimal")[[1]]
#'
#' message("Reduced ", n_before, " -> ", n_after, " barriers (",
#'         round(100 * (1 - n_after / n_before)), "% removed)")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_barriers_minimal <- function(conn, from,
                                 to = .frs_working("barriers_minimal"),
                                 tolerance = 1,
                                 overwrite = TRUE) {
  .frs_validate_identifier(from, "source table")
  .frs_validate_identifier(to, "destination table")

  if (!is.numeric(tolerance) || length(tolerance) != 1L || tolerance < 0) {
    stop("tolerance must be a single non-negative numeric value",
         call. = FALSE)
  }

  required_cols <- c("blue_line_key", "downstream_route_measure",
                     "wscode_ltree", "localcode_ltree")

  if (inherits(conn, "DBIConnection")) {
    parts <- strsplit(from, "\\.", fixed = FALSE)[[1]]
    schema <- if (length(parts) == 2) parts[1] else "public"
    tbl <- parts[length(parts)]
    cols <- DBI::dbGetQuery(conn, sprintf(
      "SELECT column_name FROM information_schema.columns
       WHERE table_schema = %s AND table_name = %s",
      .frs_quote_string(schema), .frs_quote_string(tbl)
    ))$column_name
    missing <- setdiff(required_cols, cols)
    if (length(missing) > 0L) {
      stop(sprintf(
        paste0("Source table %s is missing required columns: %s. ",
               "Use frs_col_join() to add ltree columns from ",
               "fwa_stream_networks_sp."),
        from, paste(missing, collapse = ", ")
      ), call. = FALSE)
    }
  }

  if (overwrite) {
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  }

  .frs_db_execute(
    conn,
    sprintf("CREATE TABLE %s AS SELECT * FROM %s", to, from)
  )

  .frs_barriers_reduce(conn, to, tolerance)
  .frs_index_working(conn, to)

  invisible(conn)
}


#' Delete from a Barriers Table Every Row With a Kept One Downstream
#'
#' Works on session temp tables of the rows' keys: `left`, the rows not yet
#' settled, and `kept`. Each pass keeps the rows of `left` that have no other
#' row of `left` downstream, then drops from `left` what it kept and what now
#' has a kept row downstream. Where a pass finds no such row, every row left
#' has another below it (a ring), and the first position by line, measure and
#' codes is kept. It ends when that finds none either, so when `left` is empty,
#' and not when a pass drops nothing: a ring can stand beside rows that settle.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. The table to reduce, in place.
#' @param tolerance Numeric. See [frs_barriers_minimal()].
#' @return `NULL` invisibly.
#' @noRd
.frs_barriers_reduce <- function(conn, table, tolerance) {
  tmp <- paste0("pg_temp.", gsub("[^a-z0-9_]", "", basename(tempfile("frs_tmp_"))))
  tbl_left <- paste0(tmp, "_left")
  tbl_kept <- paste0(tmp, "_kept")
  # registered before the CREATEs, so a half-made pair is dropped too
  on.exit(for (tbl in c(tbl_left, tbl_kept)) {
    tryCatch(
      .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl)),
      error = function(e) NULL
    )
  }, add = TRUE)

  # `b` is downstream of `a`. whse_basemapping.fwa_upstream(b, a) is TRUE when
  # a is upstream of b. On one line it also answers from the codes alone, which
  # can contradict the measures, so there it counts only where b's measure is
  # the lower one. Use it under EXISTS or NOT EXISTS, never behind a bare NOT:
  # a missing watershed code can make it NULL.
  below <- sprintf("whse_basemapping.fwa_upstream(
          b.blue_line_key, b.downstream_route_measure,
          b.wscode_ltree, b.localcode_ltree,
          a.blue_line_key, a.downstream_route_measure,
          a.wscode_ltree, a.localcode_ltree,
          false, %s
        )
        AND (b.blue_line_key <> a.blue_line_key
             OR b.downstream_route_measure < a.downstream_route_measure)",
    format(tolerance, nsmall = 0, scientific = FALSE))

  # `row_id` finds the row in `table`, which nothing else writes meanwhile.
  # `pos` is the fixed order. Rows that tie on all four keys share one and are
  # settled together, so no choice rests on the order they were written in. A
  # row is never below itself or a tie: that takes a lower measure.
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s AS
     SELECT rank() OVER (ORDER BY blue_line_key, downstream_route_measure,
                                  wscode_ltree, localcode_ltree) AS pos,
            ctid AS row_id, blue_line_key, downstream_route_measure,
            wscode_ltree, localcode_ltree
     FROM %s", tbl_left, table))
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s AS SELECT * FROM %s WHERE false", tbl_kept, tbl_left))
  for (tbl in c(tbl_left, tbl_kept)) {
    .frs_db_execute(conn, sprintf("CREATE INDEX ON %s (blue_line_key)", tbl))
    .frs_db_execute(conn, sprintf("CREATE INDEX ON %s USING gist (wscode_ltree)", tbl))
  }

  sql_keep_free <- sprintf(
    "INSERT INTO %1$s
     SELECT a.* FROM %2$s a
     WHERE NOT EXISTS (
       SELECT 1 FROM %2$s b WHERE %3$s)",
    tbl_kept, tbl_left, below)
  sql_keep_first <- sprintf(
    "INSERT INTO %1$s SELECT * FROM %2$s WHERE pos = (SELECT min(pos) FROM %2$s)",
    tbl_kept, tbl_left)
  sql_settle <- sprintf(
    "DELETE FROM %1$s a
     WHERE EXISTS (SELECT 1 FROM %2$s b WHERE b.pos = a.pos)
        OR EXISTS (SELECT 1 FROM %2$s b WHERE %3$s)",
    tbl_left, tbl_kept, below)

  repeat {
    .frs_db_execute(conn, sprintf("ANALYZE %s", tbl_left))
    if (!isTRUE(.frs_db_execute(conn, sql_keep_free) > 0) &&
          !isTRUE(.frs_db_execute(conn, sql_keep_first) > 0)) break
    .frs_db_execute(conn, sprintf("ANALYZE %s", tbl_kept))
    .frs_db_execute(conn, sql_settle)
  }

  .frs_db_execute(conn, sprintf(
    "DELETE FROM %s t
     WHERE NOT EXISTS (SELECT 1 FROM %s k WHERE k.row_id = t.ctid)",
    table, tbl_kept))

  invisible(NULL)
}
