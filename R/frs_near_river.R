#' Distance from Each Segment Down to the Nearest River
#'
#' For every segment of a segmented streams table that is smaller than a
#' threshold, walks the network downstream and records the distance to
#' the nearest segment at least that size. Size is one of three measures:
#' mean annual discharge (`mad_m3s`), modelled channel width
#' (`channel_width`) or stream order (`stream_order`). A habitat rule's
#' `near_river` condition reads the result, so a small stream close to a
#' large river can pass a rule whose size test it fails (see
#' [frs_habitat_predicates()]). [frs_habitat_classify()] calls this
#' itself when a rule asks; call it directly to inspect the distances.
#'
#' The walk follows main flow (`blue_line_key = watershed_key`), as the
#' other downstream traces in fresh do, so a side channel starts on the
#' main stem below it.
#'
#' **Where the distance starts and ends.**
#' - It starts at the segment's **downstream end**, so a long segment
#'   whose lower end is within the distance passes whole.
#' - It ends at the bank of the river, not at its centreline. Where a
#'   tributary meets a river drawn as a polygon, its line crosses the
#'   polygon as a connector (FWA edge types 1400 and 1450) to the
#'   centreline. A connector belongs to the tributary, so it is never a
#'   target, and the connector inside the target's polygon (same
#'   `waterbody_key`) is left out of the distance. FWA draws some
#'   connectors as side lines, which the walk does not follow;
#'   the walk then jumps from the tributary's mouth to the centreline, and
#'   that jump is left out too. A connector inside a polygon the walk only
#'   passes through, because that river is too small, stays in the
#'   distance.
#' - Any other jump between consecutive rows of the path is counted at
#'   its straight length: a side channel the walk does not follow, or a
#'   stretch of river outside `table` that the path leaves and re-enters.
#' - Where a tributary joins its parent follows FWA's local codes, as in
#'   every downstream trace in fresh. Where a code places the confluence
#'   away from where the lines meet, the distance can differ from a
#'   walk that enters at the nearest point, either way: longer by a
#'   counted jump, or shorter by the stretch between the two points.
#'
#' **Which segments are measured.** Only segments whose own value of the
#' measure is NULL or below `threshold` get a row: a river large enough
#' to be a target passes or fails on its own size test, never on its
#' distance to itself. A segment with a NULL value is never a target.
#'
#' **The three measures differ in what they see.** fwapg's discharge is
#' missing on some main stems (none of BULK's 1,118 river-polygon rows
#' carries one), while channel width is modelled on every river-polygon
#' row and missing mostly on first-order streams, which are origins, not
#' targets. Most lake flow lines carry no width but do carry an order, so
#' under width a lake's line is rarely a river and under order it is.
#' Stream order is topological: an order-5 stream in a dry basin can
#' carry less water than an order-4 one in a wet basin.
#'
#' **Limits.**
#' - The walk sees only `table`. A working table holds one watershed
#'   group, so a river beyond the group's outlet is not found.
#' - To stay fast, the walk joins only rows within `distance_max` (plus
#'   the longest connector run) in a straight line, and cuts the path
#'   where a row it skipped was directly above the next row on that
#'   row's line. A path that jumps out of that reach and comes back in a
#'   way that test cannot see (the skipped run ends a line, or the row
#'   above is out of step with its local code) can read short. It needs
#'   a jump between path rows; none occurs on BULK at 3 m3/s within 1 or
#'   20 km.
#' - A segment with no local watershed code (`localcode_ltree` NULL),
#'   which is most side channels (edge types 1100, 1150, 1350), has no
#'   place in `FWA_Downstream()`'s ordering. It never walks, so it gets
#'   no row and never passes on `near_river`. Their count is reported
#'   when `verbose`.
#'
#' **The walk reads a copy.** Each call copies the columns it needs from
#' `table` into a table of its own in the same schema (`frs_nr_walk_` and a
#' random ending), indexes it, and drops it at the end. PostgreSQL cannot use
#' an index it has just built on a table that was being updated while another
#' transaction was writing, and a walk planned then can run for hours; the
#' indexes of a new table are usable at once. The copy is `UNLOGGED`, or temp
#' when `table` is temp. A session that is killed can leave it behind, and it
#' is safe to drop.
#'
#' **When a walk runs too long.** PostgreSQL does not show a running
#' statement's plan to another session, so
#' `options(fresh.near_river_plan = TRUE)` has each walk print its plan with
#' `message()` just before it runs, with the indexes that plan could use. It
#' applies to calls in this R session, [frs_habitat_classify()] included, and
#' not to the parallel workers of [frs_habitat()].
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Schema-qualified segmented streams table with
#'   `id_segment`, `watershed_group_code`, `blue_line_key`,
#'   `watershed_key`, `downstream_route_measure`, `wscode_ltree`,
#'   `localcode_ltree`, `edge_type`, `waterbody_key`, `length_metre`,
#'   `geom`, and the column of each measure asked for: `mad_m3s`,
#'   `channel_width` or `stream_order`.
#' @param to Character. Schema-qualified output table, created if it does
#'   not exist, with columns `id_segment`, `watershed_group_code`,
#'   `measure`, `threshold`, `distance_max` and `dist_m`, plus
#'   `linear_feature_id` when `table` carries it, and the segment's
#'   `downstream_route_measure` and `upstream_route_measure` when `table`
#'   carries those as well. A `near_river`
#'   rule reads only rows of its own exact measure, threshold and
#'   distance, so build the table with the pairs the rules carry
#'   ([frs_habitat_classify()] does): a walk at a longer distance does
#'   not serve a rule with a shorter one. **Rows for the ground this walk
#'   covers are replaced on every call; rows for other ground are kept** --
#'   including other ground in the same watershed group, which is what makes
#'   the table safe to share with a custom-AOI job (fresh#293). Before 0.54.0
#'   every group `table` mentioned was deleted whole, so a custom AOI removed
#'   rows it never put back. A table written by fresh 0.41.0 (with a
#'   `discharge_min` column and no `measure`), or one whose
#'   `linear_feature_id` disagrees with `table`'s, stops the call; drop it and
#'   re-run, which rebuilds it from `table`. So does one that carries the
#'   route measures when `table` does not. A table from an earlier release,
#'   without them, gains them, and its rows for other ground hold NULL there
#'   until that ground is walked again. A `table` that carries the measures
#'   with a NULL in one, or with two segments of one parent at the same
#'   measures, is refused before anything is written.
#' @param threshold Numeric vector. River sizes to find, each finite and
#'   above zero, in the measure's unit: m3/s for `"discharge"`, m for
#'   `"channel_width"`, an order for `"stream_order"`.
#' @param distance_max Numeric vector, one per `threshold`. Farthest
#'   distance (m) to record for that pair. Each pair is walked on its own,
#'   so a pair's distances never depend on the other pairs in the call;
#'   pairs must be distinct.
#' @param measure Character, length 1 or one per `threshold`:
#'   `"discharge"` (default), `"channel_width"` or `"stream_order"`.
#' @param wsg_code Character or `NULL`. The watershed group this call covers
#'   **in its entirety**, which makes the replace a whole-group one. `NULL`
#'   (default) is the safe case and the one a custom AOI needs: only the
#'   ground `table` holds is replaced. Pass a code only where the job
#'   segmented the whole group -- [frs_habitat()] does, via
#'   `.frs_partition_wsg()` -- and the call refuses a code that is not the one
#'   group `table` holds, because a whole-group delete on a subset is the
#'   defect this parameter exists to avoid. Note what a whole-group replace
#'   means here: it removes **every** `(measure, threshold, distance_max)`
#'   the group holds, not only the pairs this call walks, so a direct caller
#'   accumulating two measures in one table (as the examples above do) should
#'   leave `wsg_code` at `NULL`.
#' @param verbose Logical. Print rows written, segments with no local
#'   code, and timing. Default `TRUE`.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # Segments within 1 km of a river carrying 3 m3/s, BULK working table
#' frs_near_river(conn, "working_bulk.streams", "working_bulk.near_river",
#'   threshold = 3, distance_max = 1000)
#'
#' # The same, finding the river by a modelled channel width of 20 m
#' frs_near_river(conn, "working_bulk.streams", "working_bulk.near_river",
#'   threshold = 20, distance_max = 1000, measure = "channel_width")
#'
#' DBI::dbGetQuery(conn, "
#'   SELECT measure, threshold, count(*) AS n, round(avg(dist_m)) AS mean_m
#'   FROM working_bulk.near_river GROUP BY 1, 2")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_near_river <- function(conn, table, to, threshold, distance_max,
                           measure = "discharge", wsg_code = NULL,
                           verbose = TRUE) {
  measure <- .frs_near_river_check(conn, table, to, threshold, distance_max,
                                   measure, wsg_code)

  t0 <- proc.time()
  walk_tbl <- "pg_temp.frs_near_river_walk"
  # try(): this DROP runs on the way out of a failure as well as a success, and
  # on the failure path the transaction below may be aborted, where any
  # statement raises 25P02 -- which would become the error the caller sees in
  # place of the one that actually failed. Wrapping it covers that whichever
  # transaction is open, including the one a CALLER opened, where this is the
  # only handler registered (fresh#293 review, round 4).
  walk_drop <- sprintf("DROP TABLE IF EXISTS %s", walk_tbl)
  on.exit(try(.frs_db_execute(conn, walk_drop), silent = TRUE), add = TRUE)

  # Not for the walk, which reads the copy made below: later steps of a build
  # plan on this index and these statistics (see .frs_bucket_connected()).
  tbl_name <- utils::tail(strsplit(table, ".", fixed = TRUE)[[1]], 1)
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX IF NOT EXISTS %s_geom_gist_idx ON %s USING gist (geom)",
    tbl_name, table))
  .frs_db_execute(conn, sprintf("ANALYZE %s", table))

  # The longest connector runs a path can subtract, on its own lines (main
  # flow) and as a jump across a side-line connector, so the cap and the
  # prefilter reach every target whose bank distance is within range.
  lens <- DBI::dbGetQuery(conn, sprintf(
    "SELECT coalesce(max(l) FILTER (WHERE main), 0)::double precision AS on_path,
       coalesce(max(l) FILTER (WHERE NOT main), 0)::double precision AS side
     FROM (SELECT blue_line_key = watershed_key AS main,
             sum(length_metre) AS l FROM %s
           WHERE edge_type IN (1400, 1450) AND waterbody_key IS NOT NULL
           GROUP BY waterbody_key, blue_line_key, watershed_key) x", table))
  conn_max <- lens$on_path + lens$side

  # The walk reads a fresh copy, whose indexes PostgreSQL can use at once. The
  # ones on `table` may not be usable yet: see .frs_near_river_copy(). The drop
  # is registered before the copy is made, so a copy half made goes too. It is
  # wrapped in try() for the walk table's reason, above.
  copy <- .frs_near_river_copy_name(conn, table)
  on.exit(try(.frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s",
                                            copy$name)),
              silent = TRUE), add = TRUE)
  .frs_near_river_copy(conn, table, copy, measure)

  shape <- .frs_near_river_table(conn, table, to)
  lfid <- shape$lfid
  cols_seg <- c(if (lfid) "linear_feature_id",
                if (shape$extent) .frs_extent_cols()[-1])
  # Only the ground this walk will write back. Deleting every group the table
  # mentions removes rows for ground outside the job, which a custom AOI never
  # puts back (fresh#293); the group delete is right only where the job holds
  # the whole group, which is what a non-NULL wsg_code asserts.
  cols_to <- .frs_cols_of(conn, to)
  cols_from <- .frs_cols_of(conn, table)
  # Scoped to the pairs this call walks, as the habitat delete is scoped to
  # the species it classifies: a call for one rule's pair must not remove the
  # rows another rule's pair wrote for the same ground, because it writes none
  # back and the predicate reading them then matches nothing (fresh#293).
  # One transaction, as .frs_persist_streams() and frs_habitat_classify() are:
  # autocommitted separately, a failure in walk i leaves pairs i..n deleted and
  # not written back, and this walk is the pipeline's most timeout-prone
  # statement (code-check-infra.md, "Two-statement DELETE/INSERT into a persist
  # table is not atomic"). The CREATE and the indexes stay outside, above.
  # dbBegin() refuses a nested transaction, and a caller who already holds one
  # has made the pair atomic with respect to their own commit.
  began <- FALSE
  if (inherits(conn, "DBIConnection")) {
    began <- tryCatch({
      DBI::dbBegin(conn)
      TRUE
    }, error = function(e) {
      if (grepl("nested transaction", conditionMessage(e), ignore.case = TRUE)) {
        FALSE
      } else {
        stop(e)
      }
    })
  }
  if (began) {
    committed <- FALSE
    # after = FALSE, so this runs BEFORE the two DROPs registered above. The
    # copy of the streams table was made before this transaction opened, so
    # only its DROP removes it, and in an aborted transaction that DROP fails
    # quietly inside its try() and the copy is left behind (fresh#444). Rolling
    # back first ends the transaction, so both DROPs run.
    #
    # It is the `try()` on each DROP, not this order, that keeps the error the
    # caller's: where the CALLER owns the transaction no rollback of ours is
    # registered, and a DROP's own 25P02 would otherwise replace the error that
    # actually failed (fresh#293 review, rounds 3 and 4). There the copy was
    # made inside the caller's transaction, and their rollback removes it.
    on.exit(if (!committed) try(DBI::dbRollback(conn), silent = TRUE),
            add = TRUE, after = FALSE)
  }
  .frs_db_execute(conn, .frs_persist_delete_sql(
    to, table, wsg_code, cols_to, cols_from,
    extra_subset = .frs_near_river_pairs_in(measure, threshold, distance_max)))
  # One walk per (measure, threshold, distance_max), so each answer is a
  # function of its own numbers: the cap and prefilter come from the pair
  # alone, never from another rule's distance.
  for (i in seq_along(threshold)) {
    q <- threshold[i]
    d <- distance_max[i]
    col <- .frs_near_river_cols()[[measure[i]]]
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", walk_tbl))
    walk_sql <- .frs_near_river_walk_sql(
      copy$name, walk_tbl, q, d, conn_max, entry_max = lens$side, col = col)
    if (isTRUE(.frs_opt("near_river_plan"))) {
      message(.frs_near_river_plan(conn, copy$name, walk_sql, sprintf(
        "%s within %s m", .frs_near_river_label(measure[i], q), d)))
    }
    .frs_db_execute(conn, walk_sql)
    # The parent segment and the measures come from the streams table rather
    # than through the walk: `origin_id` is an id_segment, unique within the working table, so
    # the join is exact on it alone and `.frs_near_river_walk_sql()` keeps the
    # signature its other callers use positionally. Not also on
    # `watershed_group_code`: id_segment alone is exact within one working
    # table, and a NULL group is refused before the walk (fresh#308).
    .frs_db_execute(conn, sprintf(
      "INSERT INTO %s (id_segment, watershed_group_code%s, measure, threshold,
         distance_max, dist_m)
       SELECT w.origin_id, w.watershed_group_code%s, %s, w.threshold,
         %s::double precision, w.dist_m
       FROM %s w%s", to,
      paste0(", ", cols_seg, recycle0 = TRUE, collapse = ""),
      paste0(", s.", cols_seg, recycle0 = TRUE, collapse = ""),
      .frs_quote_string(measure[i]), .frs_sql_num(d), walk_tbl,
      if (lfid) sprintf("
       JOIN %s s ON s.id_segment = w.origin_id", table) else ""))
    if (verbose) {
      stats <- DBI::dbGetQuery(conn, sprintf(
        "SELECT count(*)::int AS near,
           (SELECT count(*) FROM %s o WHERE o.localcode_ltree IS NULL
              AND (o.%s IS NULL OR o.%s < %s))::int AS nocode
         FROM %s", table, col, col, .frs_sql_num(q), walk_tbl))
      cat("  Near river ", .frs_near_river_label(measure[i], q), ": ",
          stats$near, " segments within ", d, " m; ", stats$nocode,
          " with no local code did not walk\n", sep = "")
    }
  }
  if (began) {
    DBI::dbCommit(conn)
    committed <- TRUE
  }

  if (verbose) {
    cat("  Near river walk: ",
        round((proc.time() - t0)["elapsed"], 1), "s\n", sep = "")
  }

  invisible(conn)
}


#' Every check frs_near_river() makes before it writes, writing nothing
#'
#' Identifiers, the numbers, the measure, distinct pairs, the columns each
#' measure and the walk read, and the output table's shape. A function of
#' its own so [frs_habitat_classify()] runs the same checks before its
#' first write: a stop inside the walk would come after classify had
#' deleted the group's habitat rows (fresh#263 review).
#'
#' @return `measure`, recycled to one per `threshold`.
#' @noRd
.frs_near_river_check <- function(conn, table, to, threshold, distance_max,
                                  measure = "discharge", wsg_code = NULL) {
  .frs_validate_identifier(table, "streams table")
  .frs_validate_identifier(to, "output table")
  ok_num <- function(x) {
    is.numeric(x) && length(x) > 0 && all(is.finite(x)) && all(x > 0)
  }
  if (!ok_num(threshold)) {
    stop("threshold must be finite numbers above zero", call. = FALSE)
  }
  if (!ok_num(distance_max) || length(distance_max) != length(threshold)) {
    stop(paste0("distance_max must be finite numbers above zero, one per ",
                "threshold"), call. = FALSE)
  }
  if (!is.character(measure) || anyNA(measure) ||
      !length(measure) %in% c(1L, length(threshold)) ||
      !all(measure %in% names(.frs_near_river_cols()))) {
    stop(sprintf(paste0("measure must be one of %s, length 1 or one per ",
                        "threshold"),
                 paste0('"', names(.frs_near_river_cols()), '"',
                        collapse = ", ")), call. = FALSE)
  }
  measure <- rep_len(measure, length(threshold))
  if (anyDuplicated(data.frame(measure, threshold, distance_max))) {
    stop("each (measure, threshold, distance_max) pair must be distinct",
         call. = FALSE)
  }
  size_cols <- unname(.frs_near_river_cols()[unique(measure)])
  cols_need <- .frs_near_river_walk_cols(measure)
  cols_have <- names(DBI::dbGetQuery(conn,
    sprintf("SELECT * FROM %s LIMIT 0", table)))
  missing <- setdiff(cols_need, cols_have)
  if (length(missing) > 0) {
    stop(sprintf("%s has no %s column%s (frs_near_river() needs %s)",
                 table, paste(missing, collapse = ", "),
                 if (length(missing) > 1) "s" else "",
                 if (any(missing %in% size_cols))
                   paste0("the column of each measure; mad_m3s is joined ",
                          "by frs_network_segment() or frs_col_join()")
                 else "the columns frs_network_segment() writes"),
         call. = FALSE)
  }
  # The walk compares each size column with a number; a column joined as
  # `text` (frs_col_join() did that to a subquery's columns before #239)
  # would be refused by Postgres mid-walk.
  frame <- DBI::dbGetQuery(conn, sprintf("SELECT %s FROM %s LIMIT 0",
                                         paste(size_cols, collapse = ", "),
                                         table))
  not_num <- size_cols[!vapply(frame[size_cols], is.numeric, logical(1))]
  if (length(not_num) > 0) {
    stop(sprintf(paste0("%s: %s must be numeric, got %s (a column joined ",
                        "as text must be cast)"), table,
                 paste(not_num, collapse = ", "),
                 paste(vapply(frame[not_num], function(x) class(x)[1],
                              character(1)), collapse = ", ")),
         call. = FALSE)
  }
  .frs_wsg_code_check(conn, table, wsg_code)
  .frs_group_required(conn, table)
  .frs_near_river_check_shape(conn, table, to)
  .frs_extent_required(conn, table)
  # Before the delete, not after it: a guard that raises once the partition
  # has been removed has already lost the rows it exists to protect, and the
  # walk never writes them back (fresh#293 review, round 1). The target may
  # not exist yet, in which case there is nothing to refuse.
  if (length(.frs_cols_of(conn, to)) > 0) {
    .frs_null_key_guard(conn, to, .frs_persist_delete_key(
      to, table, wsg_code, .frs_cols_of(conn, to),
      .frs_cols_of(conn, table)))
  }
  measure
}


#' The pairs a near_river call walks, as a SQL predicate
#'
#' Scopes the partition delete to this call's own `(measure, threshold,
#' distance_max)` triples. Both numbers go through [.frs_sql_num()], the
#' formatter that writes them into the table and the one the predicate
#' compares against, so each equality compares one literal with itself.
#'
#' @param measure,threshold,distance_max The call's vectors, `measure`
#'   already recycled to one per threshold.
#' No pairs returns `"FALSE"`, not `NULL`: [.frs_persist_delete_sql()] reads a
#' `NULL` `extra_subset` as "do not narrow", so the degenerate input would
#' *widen* the delete to every pair on the job's ground while the loop writes
#' none back -- this issue's loss, produced by the helper added to prevent it.
#' `.frs_near_river_check()`'s `ok_num()` already refuses an empty `threshold`
#' two frames up, so this is not reachable today; the fail-open was in this
#' function's own contract, and [frs_habitat_classify()] met the same R idiom
#' and chose to skip the delete, so the two coupled stores would otherwise
#' have had opposite degenerate-input policies (fresh#293 review, round 2).
#'
#' @return Character SQL; `"FALSE"` when there are no pairs.
#' @noRd
.frs_near_river_pairs_in <- function(measure, threshold, distance_max) {
  if (length(threshold) == 0) return("FALSE")
  rows <- sprintf("(%s, %s, %s)",
                  vapply(measure, .frs_quote_string, character(1)),
                  vapply(threshold, .frs_sql_num, character(1)),
                  vapply(distance_max, .frs_sql_num, character(1)))
  sprintf("(measure, threshold, distance_max) IN (%s)",
          paste(rows, collapse = ", "))
}


#' Column each near_river measure reads
#'
#' @return Named character vector, measure = column on the streams table.
#' @noRd
.frs_near_river_cols <- function() {
  c(discharge = "mad_m3s", channel_width = "channel_width",
    stream_order = "stream_order")
}


#' Columns of the streams table the walk reads
#'
#' What [.frs_near_river_check()] asks of the streams table and what
#' [.frs_near_river_copy()] copies, so the two cannot differ.
#'
#' @param measure The call's measures.
#' @return Character vector.
#' @noRd
.frs_near_river_walk_cols <- function(measure) {
  c("id_segment", "watershed_group_code", "blue_line_key", "watershed_key",
    "downstream_route_measure", "wscode_ltree", "localcode_ltree",
    "edge_type", "waterbody_key", "length_metre",
    unname(.frs_near_river_cols()[unique(measure)]), "geom")
}


#' Name and kind of the copy the walk reads
#'
#' Beside the streams table, in its schema, where the call already creates an
#' index and so may create a table. Temp where the streams table is temp, read
#' from the catalog: an unqualified name can resolve to a temp table too.
#'
#' The name is random and never built from the streams table's own: PostgreSQL
#' cuts a name at 63 bytes, and a long table name with a suffix could be cut
#' back to the table's own name, which the drop would then remove.
#' `tempfile()` draws it without touching R's random seed.
#'
#' @return List: `name`, schema-qualified, and `kind`, `"TEMP"` or `"UNLOGGED"`.
#' @noRd
.frs_near_river_copy_name <- function(conn, table) {
  src <- DBI::dbGetQuery(conn, sprintf(
    "SELECT c.relpersistence::text AS kind, quote_ident(n.nspname) AS schema
     FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = to_regclass(%s)", .frs_quote_string(table)))
  temp <- identical(src$kind, "t")
  name <- gsub("[^a-z0-9_]", "", tolower(basename(tempfile("frs_nr_walk_"))))
  list(name = paste0(if (temp) "pg_temp" else src$schema, ".", name),
       kind = if (temp) "TEMP" else "UNLOGGED")
}


#' Copy what the walk reads into a table of its own, indexed
#'
#' A build updates its streams table many times and indexes it just before the
#' walk. PostgreSQL marks an index built over rows that were updated in place
#' and that an open transaction may still need (`pg_index.indcheckxmin`), and
#' leaves it out of every plan until each writing transaction older than the
#' index has ended. A walk planned in that window checks the row above each row
#' of its join by reading the whole table, and keeps that plan to the end: it
#' ran until it was cancelled where it normally takes seconds (fresh#444).
#' `VACUUM` does not clear the mark.
#'
#' A new table has no updated rows, so its indexes are usable at once, in a
#' caller's transaction too. Not temp unless the streams table is: parallel
#' workers cannot read a temp table. Without the updates the copy is also a
#' fraction of the streams table's size, and PostgreSQL gives workers by size:
#' none, where the same walk on the streams table had three and took half the
#' time. `parallel_workers` asks for those three. The server's own limits still
#' apply, and a small walk still runs without them.
#'
#' The indexes are the four the walk's plan uses. They carry no name, so
#' PostgreSQL picks one that is free.
#'
#' @param copy A [.frs_near_river_copy_name()].
#' @noRd
.frs_near_river_copy <- function(conn, table, copy, measure) {
  .frs_db_execute(conn, sprintf("CREATE %s TABLE %s%s AS SELECT %s FROM %s",
    copy$kind, copy$name,
    if (copy$kind == "TEMP") "" else " WITH (parallel_workers = 3)",
    paste(.frs_near_river_walk_cols(measure), collapse = ", "), table))
  for (on in c("(blue_line_key)", "(blue_line_key, downstream_route_measure)",
               "USING gist (wscode_ltree)", "USING gist (geom)")) {
    .frs_db_execute(conn, sprintf("CREATE INDEX ON %s %s", copy$name, on))
  }
  .frs_db_execute(conn, sprintf("ANALYZE %s", copy$name))
  invisible(copy)
}


#' The plan a walk is about to run with, as text
#'
#' For `options(fresh.near_river_plan = TRUE)`. PostgreSQL does not show a
#' running statement's plan to another session, so a walk that runs too long
#' can be explained only by a plan taken here, by the session that runs it,
#' just before. Beside it, which of the table's indexes that plan could use.
#' The snapshot horizon only moves forward, so one usable here is usable in the
#' walk that follows; one that is not may have become so.
#'
#' @param table The table the walk reads.
#' @param walk_sql The walk's `CREATE TEMP TABLE ... AS`, whose target must not
#'   exist yet: `EXPLAIN` refuses it otherwise.
#' @param label Character. The pair, for the heading.
#' @return Character scalar.
#' @noRd
.frs_near_river_plan <- function(conn, table, walk_sql, label) {
  idx <- DBI::dbGetQuery(conn, sprintf(
    "SELECT pg_get_indexdef(i.indexrelid) AS def,
       (NOT i.indcheckxmin OR age(i.xmin) >
          age(pg_snapshot_xmin(pg_current_snapshot())::xid)) AS usable
     FROM pg_index i WHERE i.indrelid = to_regclass(%s)
     ORDER BY i.indexrelid", .frs_quote_string(table)))
  plan <- DBI::dbGetQuery(conn, paste("EXPLAIN", walk_sql))[[1]]
  .frs_near_river_plan_text(table, label, idx, plan)
}


#' @noRd
.frs_near_river_plan_text <- function(table, label, idx, plan) {
  paste(c(
    sprintf("Near river walk plan, %s, on %s", label, table),
    sprintf("  index %s: %s", ifelse(idx$usable, "usable", "NOT USABLE YET"),
            sub("^.* USING ", "", idx$def)),
    paste0("  ", plan)), collapse = "\n")
}


#' A near_river measure and threshold, for messages
#'
#' @noRd
.frs_near_river_label <- function(measure, threshold) {
  switch(measure,
    discharge = sprintf(">= %s m3/s", threshold),
    channel_width = sprintf("channel width >= %s m", threshold),
    stream_order = sprintf("order >= %s", threshold))
}


#' Stop if a near_river output table cannot hold what this walk writes
#'
#' Two shapes it refuses, and the remedy is the same for both because the
#' table is a cache a re-run rebuilds from the streams table: fresh 0.41.0's,
#' which measured discharge only, and one whose `linear_feature_id` disagrees
#' with the streams table's. A table carrying the column while the streams
#' table does not, or the reverse, has no key both sides share, and falling
#' back to `id_segment` is the key fresh#282 measured wrong (fresh#293).
#' [.frs_extent_fit()] refuses the same mismatch in the route measures, except
#' that a table without them, written by an earlier release, is given them.
#'
#' Writes nothing, so [frs_habitat_classify()] can run it before its first
#' write. `to_regclass()` resolves `to` the way the later statements will.
#'
#' @return List: `lfid`, whether the walk should carry `linear_feature_id`,
#'   and `extent`, whether it should carry the route measures too.
#' @noRd
.frs_near_river_check_shape <- function(conn, table, to) {
  .frs_validate_identifier(to, "output table")
  lfid <- "linear_feature_id" %in% .frs_cols_of(conn, table)
  have <- .frs_cols_of(conn, to)
  remedy <- sprintf(
    "drop %s and re-run (it is rebuilt from the streams table)", to)
  if (length(have) == 0) {
    return(invisible(list(lfid = lfid, extent = .frs_extent_fit(
      conn, table, to, remedy))))
  }
  if (!all(c("measure", "threshold") %in% have)) {
    stop(sprintf(paste0(
      "%s has no measure / threshold columns: it was written by fresh ",
      "0.41.0, which measured discharge only. Drop it and re-run (the ",
      "table is rebuilt from the streams table)."), to), call. = FALSE)
  }
  if (lfid != ("linear_feature_id" %in% have)) {
    lacking <- if (lfid) to else table
    stop(sprintf(paste0(
      "%s carries linear_feature_id and %s does not, so a custom-AOI delete ",
      "on %s has no key both tables share. Drop %s and re-run (the table is ",
      "rebuilt from the streams table)."),
      if (lfid) table else to, lacking, to, to), call. = FALSE)
  }
  invisible(list(lfid = lfid,
                 extent = .frs_extent_fit(conn, table, to, remedy)))
}


#' Create the near_river output table, refusing a shape it cannot write
#'
#' @return [.frs_near_river_check_shape()]'s, invisibly.
#' @noRd
.frs_near_river_table <- function(conn, table, to) {
  shape <- .frs_near_river_check_shape(conn, table, to)
  lfid <- shape$lfid
  .frs_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s (
       id_segment integer,%s
       watershed_group_code character varying(4),
       measure text,
       threshold double precision,
       distance_max double precision,
       dist_m double precision)", to,
    if (lfid) "\n       linear_feature_id bigint," else ""))
  to_name <- utils::tail(strsplit(to, ".", fixed = TRUE)[[1]], 1)
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX IF NOT EXISTS %s_seg_idx ON %s
       (id_segment, watershed_group_code, measure, threshold, distance_max)",
    to_name, to))
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX IF NOT EXISTS %s_wsg_idx ON %s (watershed_group_code)",
    to_name, to))
  # The delete keys on it, and on a first migrated run no index exists yet.
  # .frs_near_river_table() builds its own indexes and never calls
  # .frs_index_working(), so this one has to be here.
  if (lfid) {
    .frs_db_execute(conn, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_lfid_idx ON %s (linear_feature_id)",
      to_name, to))
  }
  if (shape$extent) .frs_extent_add(conn, table, to)
  # The unique keys (fresh#322). The plain index above has the same columns
  # on a network with no linear_feature_id; only a unique one counts.
  .frs_unique_key_ensure(conn, to, c("measure", "threshold", "distance_max"))
  invisible(shape)
}


#' VALUES rows of (threshold, distance_max) as double precision
#'
#' Both numbers go through `.frs_sql_num()`, the formatter the
#' `near_river` predicate uses, so the stored `threshold` and the
#' predicate's literal are the same text.
#'
#' @noRd
.frs_near_river_values <- function(threshold, distance_max) {
  paste(sprintf("(%s::double precision, %s::double precision)",
                vapply(threshold, .frs_sql_num, character(1)),
                vapply(distance_max, .frs_sql_num, character(1))),
        collapse = ", ")
}


#' SQL that builds the near-river walk table
#'
#' One walk per `(threshold, distance_max)` pair (scalars) on one size
#' column `col` (`.frs_near_river_cols()`): origins are the rows whose
#' `col` is NULL or below `threshold`, joined to every main-flow row
#' downstream within `distance_max + conn_max` (straight line, then along
#' the path). Path order is `wscode_ltree DESC, downstream_route_measure
#' DESC, id_segment DESC`, with explicit row frames.
#'
#' `path_m` is the distance from the origin's downstream end to the point
#' where the walk enters the row: the lengths walked on the rows before
#' it plus every **jump** on the way. The walk enters each row at the
#' point nearest the previous row's downstream end (the origin's, for the
#' first row); a jump is the straight distance to that point, and only
#' the part of a row below it is walked. On a contiguous path every jump
#' is zero and every row is walked whole; where a tributary meets its
#' parent part-way along a row, only the part below the confluence
#' counts. A jump is a stretch
#' the table does not hold: a side-line connector (FWA draws some
#' connectors as side lines, which the main-flow filter drops),
#' a side channel, or the river beyond the group's boundary. Counting
#' it keeps a path that leaves the table and re-enters from reading
#' short.
#'
#' On the origin's own blue line the measure decides: a row there is on
#' the path only below the origin. `FWA_Downstream()` also accepts a row
#' by its local code alone, and a few FWA lines carry local codes out of
#' step with their measures, which would put a row upstream of the origin
#' on its path.
#'
#' `connector_m` is what the bank rule subtracts for a row in a polygon:
#' the connector rows (1400, 1450) on the path inside the row's own
#' polygon, plus, for each jump that lands on a row of that polygon, the
#' part of the jump line inside the polygon (where it crosses the bank),
#' at most `entry_max`, the longest side-line connector run on the table.
#' A jump from a side-line connector's top lies wholly inside; one from a
#' tributary that ends on a side channel crosses dry land first, and
#' that part stays in the distance. The total is capped at `conn_max`,
#' the allowance the cap and prefilter carry, so the cap never drops a
#' row whose bank distance is within `distance_max`. Polygons come from
#' `.frs_near_river_polygons()`. Bank distance `path_m - connector_m` is
#' clamped at zero against floating-point residue.
#'
#' With `bank = FALSE` nothing is subtracted (centreline distance), and
#' with `jumps = FALSE` as well, jumps are not counted; both exist for
#' the check script's comparison with an independent walk.
#'
#' The prefilter drops rows wholly beyond `cap`; on a contiguous path
#' every row after one is beyond `cap` too. A jump can carry the path
#' from a dropped row back within `cap`, so the path is cut at the first
#' row whose neighbour directly above it on its own line is on the path
#' and was dropped. Two shapes that test cannot see can still read
#' short (see [frs_near_river()], Limits); the answer for a pair is
#' still a function of that pair alone, because each pair is walked on
#' its own.
#'
#' The table holds one row per origin that found a river within range
#' (`threshold`, `dist_m` = the smallest bank distance to a
#' non-connector row whose `col` is at or above the threshold, for an
#' origin below it).
#'
#' @noRd
.frs_near_river_walk_sql <- function(table, walk_tbl, threshold,
                                     distance_max, conn_max, entry_max,
                                     bank = TRUE, jumps = TRUE,
                                     col = "mad_m3s") {
  # One pair per walk: the cap and prefilter come from distance_max, so
  # two pairs in one walk would make one answer depend on the other, and
  # the output (grouped by discharge) would merge them.
  stopifnot(length(threshold) == 1L, length(distance_max) == 1L,
            col %in% .frs_near_river_cols())
  # Not counting jumps while subtracting entry jumps would go negative.
  stopifnot(jumps || !bank)
  cap <- .frs_sql_num(max(distance_max) + conn_max)
  ord_bare <- "wscode_ltree DESC, downstream_route_measure DESC, id_segment DESC"
  ord <- "t.wscode_ltree DESC, t.downstream_route_measure DESC, t.id_segment DESC"
  frame <- " ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW"
  conn_sql <- if (bank) {
    # least(): the cap and prefilter allow conn_max of subtraction, so the
    # SQL enforces that bound (a path can enter one polygon more than once).
    sprintf(paste0(
      "CASE WHEN waterbody_key IS NULL THEN 0 ELSE least(%s, SUM(",
      "CASE WHEN edge_type IN (1400, 1450) THEN below_m ELSE 0 END",
      " + entry_in_m) OVER (",
      "PARTITION BY origin_id, waterbody_key ORDER BY %s%s)) END"),
      .frs_sql_num(conn_max), ord_bare, frame)
  } else {
    "0"
  }
  # The part of a jump inside the landing row's polygon: the walk reaches
  # the bank where the jump line crosses into it. Capped at entry_max so
  # the cap and prefilter (max(distance_max) + conn_max) stay sufficient.
  entry_sql <- if (bank) {
    sprintf(paste0(
      "CASE WHEN ST_Distance(prev_pt, geom) > 0.001 AND waterbody_key IS NOT NULL THEN ",
      "least(%s, coalesce((SELECT sum(ST_Length(ST_Intersection(",
      "ST_MakeLine(ST_Force2D(downstream.prev_pt), ST_Force2D(ST_ClosestPoint(",
      "downstream.geom, downstream.prev_pt))), ",
      "p.geom))) FROM %s p WHERE p.waterbody_key = downstream.waterbody_key), 0)) ",
      "ELSE 0 END"), .frs_sql_num(entry_max), .frs_near_river_polygons())
  } else {
    "0"
  }
  sprintf(
    "CREATE TEMP TABLE %s AS
     WITH origins AS (
       SELECT id_segment, watershed_group_code,
         %s::double precision AS val, blue_line_key,
         downstream_route_measure, wscode_ltree, localcode_ltree, geom
       FROM %s
       WHERE (%s IS NULL OR %s < %s)
         -- FWA_Downstream() would still join a row with no local code to
         -- the bottom row of every ancestor line (its wscode = localcode
         -- branch never reads the origin's local code), skipping the
         -- network between; such a row has no place to start from.
         AND localcode_ltree IS NOT NULL
     ),
     downstream AS (
       SELECT o.id_segment AS origin_id, o.watershed_group_code,
         o.val AS origin_val, t.id_segment, t.edge_type,
         t.%s::double precision AS val,
         t.length_metre, t.waterbody_key, t.wscode_ltree,
         t.downstream_route_measure, t.geom,
         coalesce(LAG(ST_StartPoint(t.geom)) OVER (PARTITION BY o.id_segment
           ORDER BY %s), ST_StartPoint(o.geom)) AS prev_pt,
         -- The row directly above this one on its own line. If it is on
         -- the path but the prefilter dropped it, the walk cannot reach
         -- this row without it: the path is cut here.
         EXISTS (
           SELECT 1 FROM (
             SELECT r.blue_line_key, r.downstream_route_measure,
               r.wscode_ltree, r.localcode_ltree, r.geom
             FROM %s r
             WHERE r.blue_line_key = t.blue_line_key
               AND r.downstream_route_measure > t.downstream_route_measure
             ORDER BY r.downstream_route_measure LIMIT 1) r
           WHERE (r.blue_line_key <> o.blue_line_key
                  OR r.downstream_route_measure < o.downstream_route_measure)
             AND NOT ST_DWithin(r.geom, o.geom, %s)
             AND FWA_Downstream(
               o.blue_line_key, o.downstream_route_measure,
               o.wscode_ltree, o.localcode_ltree,
               r.blue_line_key, r.downstream_route_measure,
               r.wscode_ltree, r.localcode_ltree)) AS above_dropped
       FROM origins o
       INNER JOIN %s t ON FWA_Downstream(
         o.blue_line_key, o.downstream_route_measure,
         o.wscode_ltree, o.localcode_ltree,
         t.blue_line_key, t.downstream_route_measure,
         t.wscode_ltree, t.localcode_ltree)
       WHERE t.blue_line_key = t.watershed_key
         AND (t.blue_line_key <> o.blue_line_key
              OR t.downstream_route_measure < o.downstream_route_measure)
         AND ST_DWithin(t.geom, o.geom, %s)
     ),
     entered AS (
       SELECT origin_id, watershed_group_code, origin_val, id_segment,
         edge_type, val, length_metre, waterbody_key, wscode_ltree,
         downstream_route_measure,
         ST_Distance(prev_pt, geom) AS jump_m,
         length_metre * ST_LineLocatePoint(ST_Force2D(geom),
           ST_Force2D(prev_pt)) AS below_m,
         %s AS entry_in_m, above_dropped
       FROM downstream
     ),
     walked AS (
       SELECT origin_id, watershed_group_code, origin_val, edge_type,
         val, below_m,
         SUM(below_m + %s) OVER w - below_m AS path_m,
         %s AS connector_m,
         bool_or(above_dropped) OVER w AS cut
       FROM entered
       WINDOW w AS (PARTITION BY origin_id ORDER BY %s%s)
     ),
     capped AS (
       SELECT * FROM walked WHERE path_m <= %s AND NOT cut
     )
     SELECT c.origin_id, c.watershed_group_code, q.threshold,
       greatest(min(c.path_m - c.connector_m), 0) AS dist_m
     FROM capped c
     INNER JOIN (VALUES %s) AS q(threshold, distance_max)
       ON c.val >= q.threshold
      AND c.edge_type NOT IN (1400, 1450)
      AND (c.origin_val IS NULL OR c.origin_val < q.threshold)
      AND c.path_m - c.connector_m <= q.distance_max
     GROUP BY c.origin_id, c.watershed_group_code, q.threshold",
    walk_tbl, col, table, col, col, .frs_sql_num(threshold), col, ord,
    table, cap, table, cap,
    entry_sql, if (jumps) "jump_m" else "0", conn_sql, ord_bare, frame, cap,
    .frs_near_river_values(threshold, distance_max))
}


#' Waterbody polygons the bank rule measures against
#'
#' A SQL subquery of `waterbody_key, geom` over FWA's river, lake,
#' reservoir and wetland polygons. A function so tests can point the walk
#' at a fixture.
#'
#' @noRd
.frs_near_river_polygons <- function() {
  paste0("(",
    paste(sprintf("SELECT waterbody_key, geom FROM whse_basemapping.%s",
                  c("fwa_rivers_poly", "fwa_lakes_poly",
                    "fwa_manmade_waterbodies_poly", "fwa_wetlands_poly")),
          collapse = " UNION ALL "), ")")
}
