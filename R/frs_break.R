#' Find Gradient Break Locations on a Stream Network
#'
#' Compute a gradient at each sampled vertex (see `blk_filter`), over the
#' `distance` metres upstream of it, and group consecutive steep vertices into
#' islands. Produces a break point at the downstream end of each island, where
#' a fish moving upstream meets it, suitable for [frs_break_apply()]. With
#' `exits = TRUE` it also marks where the stream is gentle again upstream of
#' the steep water.
#'
#' For locating point features on the network (crossings, falls,
#' observations), use [frs_feature_find()] instead.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Working schema table to find breaks on
#'   (from [frs_extract()]).
#' @param to Character. Destination table for break points.
#'   Default `<schema>.breaks`, where the schema is `getOption("fresh.schema_working", "working")`.
#' @param attribute Character. Column name for threshold-based breaks.
#'   Currently only `"gradient"` is supported.
#' @param threshold Numeric. Threshold value — sustained sections where
#'   gradient exceeds this produce a break point at their downstream end.
#' @param interval Integer. Not used (kept for compatibility). Default `100`.
#' @param distance Integer. Upstream window in metres for gradient
#'   computation at each sampled vertex. Default `100`.
#' @param min_length Integer. Minimum island length in metres to keep.
#'   Default `0` (keep all islands — a 30m waterfall at 20% gradient is
#'   a real barrier). Set to `100` to restore pre-0.12.2 behavior where
#'   short steep sections were filtered out.
#' @param classes Named numeric vector or `NULL`. Gradient class lower
#'   bounds for multi-class detection (matching bcfishpass v0.5.0).
#'   Names are class labels (used in `gradient_class` column), values
#'   are lower gradient bounds. All classes are detected in one pass.
#'   Give either `classes` or `threshold`: giving both is an error.
#'   Example: `c("5" = 0.05, "7" = 0.07, "15" = 0.15, "25" = 0.25)`.
#' @param blk_filter Logical. If `TRUE` (default), only sample main
#'   flow lines (`blue_line_key = watershed_key`). Matches bcfishpass.
#'   `FALSE` samples side channels too. Either way, only vertices on FWA edge
#'   types 1000, 1050, 1100, 1150, 1250, 1350, 1410, 2000 and 2300 are sampled.
#' @param overwrite Logical. If `TRUE`, drop `to` before creating.
#'   Default `TRUE`.
#' @param exits Logical. If `TRUE`, also write a break at the upstream end of
#'   each steep run, so the gentle water above it is not left in one segment
#'   with it. Default `FALSE`, which matches bcfishpass: it records none.
#'
#'   A run is a stretch of consecutive vertices that are all steep: above
#'   `threshold`, or in any of `classes`. Its exit is the first sampled vertex
#'   upstream of it that is not. A run holding several classes has one exit, because a
#'   change of class within it is already a break. A run that reaches the last
#'   vertex measured on its stream has none, and neither does a run none of
#'   whose islands meets `min_length`.
#'
#'   An exit row has `label = "gradient_exit"` and, with `classes`,
#'   `gradient_class = 0`. **An exit is a place to split the stream, not a
#'   barrier.** [frs_habitat_classify()] reads the label and never blocks on
#'   one, but [frs_classify()] (`breaks = `), [frs_break_validate()] and
#'   [frs_barriers_minimal()] treat every row they are given as a barrier:
#'   filter exits out (`label <> 'gradient_exit'`) before passing them the
#'   table.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' # --- Where breaks occur (bundled data) ---
#' # Break points are locations where a stream attribute exceeds a threshold.
#' # Here: segments with gradient > 5% (potential barriers to fish passage).
#'
#' d <- readRDS(system.file("extdata", "byman_ailport.rds", package = "fresh"))
#' streams <- d$streams
#'
#' # Which segments exceed 5% gradient?
#' is_steep <- streams$gradient > 0.05
#' message(sum(is_steep, na.rm = TRUE), " of ", nrow(streams),
#'         " segments exceed 5% gradient")
#'
#' # Plot: steep segments (red) are where breaks would be placed
#' plot(sf::st_geometry(streams), col = "grey80",
#'      main = "Break locations: gradient > 5%")
#' plot(sf::st_geometry(streams[which(is_steep), ]), col = "red", add = TRUE)
#' legend("topright", legend = c("below threshold", "above threshold (break)"),
#'        col = c("grey80", "red"), lwd = 2, cex = 0.8)
#'
#' \dontrun{
#' # --- Live DB usage ---
#' conn <- frs_db_conn()
#'
#' # Attribute mode: break where gradient exceeds 5%
#' conn |>
#'   frs_extract("bcfishpass.streams_vw", "working.streams", aoi = "BULK") |>
#'   frs_break_find("working.streams", attribute = "gradient", threshold = 0.05)
#'
#' # Break where the stream is gentle again above each steep run as well
#' conn |>
#'   frs_break_find("working.streams", attribute = "gradient",
#'                  threshold = 0.05, exits = TRUE)
#'
#' DBI::dbDisconnect(conn)
#' }
frs_break_find <- function(conn, table, to = .frs_working("breaks"),
                           attribute = NULL, threshold = NULL,
                           interval = 100L, distance = 100L,
                           min_length = 0L,
                           classes = NULL,
                           blk_filter = TRUE,
                           overwrite = TRUE,
                           exits = FALSE) {
  .frs_validate_identifier(table, "source table")
  .frs_validate_identifier(to, "destination table")

  if (is.null(attribute)) {
    stop("attribute is required", call. = FALSE)
  }
  if (is.null(threshold) && is.null(classes)) {
    stop("threshold or classes is required", call. = FALSE)
  }
  if (!is.null(threshold) && !is.null(classes)) {
    stop("give threshold or classes, not both", call. = FALSE)
  }
  .frs_flag_required(exits, "exits")

  if (overwrite) {
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  }

  .frs_break_find_attribute(conn, table, to, attribute, threshold,
                             interval, distance, min_length,
                             classes, blk_filter, exits)

  invisible(conn)
}


#' Find gradient breaks using multi-class island detection
#'
#' Computes gradient at each sampled FWA vertex over a `distance` metre
#' upstream window, assigns each vertex to a gradient class, and
#' groups consecutive same-class vertices into islands. Places one
#' barrier at the entry (downstream end) of each class island.
#'
#' Adapted from bcfishpass `gradient_barriers_load.sql`. Class-based
#' detection catches transitions WITHIN a steep section (e.g. where
#' gradient jumps from 15% to 25%), which boolean above/below misses.
#'
#' `threshold` selects boolean detection instead (legacy single-threshold
#' mode). [frs_break_find()] refuses a call that gives both.
#'
#' @param conn DBI connection.
#' @param table Working streams table (for BLK list).
#' @param to Output breaks table name. Default `<schema>.breaks`,
#'   where the schema is `getOption("fresh.schema_working", "working")`.
#' @param attribute Column name (currently only "gradient" supported).
#' @param threshold Numeric or NULL. Single threshold for boolean
#'   mode (legacy). NULL uses multi-class mode via `classes`.
#' @param interval Not used (kept for API compatibility).
#' @param distance Integer. Upstream window in metres for gradient
#'   computation. Default 100.
#' @param min_length Integer. Minimum island length to keep. Default 0.
#' @param classes Named numeric vector or NULL. Gradient class lower
#'   bounds. Names are the class labels (used in `gradient_class` column).
#'   Default bcfishpass v0.5.0 classes. NULL falls back to
#'   single-threshold mode.
#' @param blk_filter Logical. If TRUE, only sample main flow lines
#'   (`blue_line_key = watershed_key`). Default TRUE (matches
#'   bcfishpass). FALSE samples side channels too.
#' @param exits Logical. If TRUE, add a row at the first sampled vertex above each
#'   steep run (see [frs_break_find()]). FALSE leaves the statement as it was.
#' @noRd
.frs_break_find_attribute <- function(conn, table, to, attribute, threshold,
                                      interval, distance, min_length,
                                      classes = NULL, blk_filter = TRUE,
                                      exits = FALSE) {
  .frs_validate_identifier(attribute, "attribute column")
  stopifnot(is.numeric(distance), length(distance) == 1)
  stopifnot(is.numeric(min_length), length(min_length) == 1)

  dist <- as.integer(distance)
  min_len <- as.integer(min_length)

  # Multi-class mode: build CASE statement from classes vector
  if (!is.null(classes) && is.null(threshold)) {
    .frs_break_find_multiclass(conn, table, to, dist, min_len,
                               classes, blk_filter, exits)
    return(invisible(NULL))
  }

  # Legacy single-threshold mode
  stopifnot(is.numeric(threshold), length(threshold) == 1)
  exit_sql <- .frs_break_exit_sql(exits, from = "flagged", steep = "above",
                                  min_len = min_len)

  blk_where <- if (isTRUE(blk_filter)) {
    "AND s.blue_line_key = s.watershed_key"
  } else {
    ""
  }

  sql <- sprintf(
    "CREATE TABLE %s AS
     WITH working_blks AS (
       SELECT DISTINCT blue_line_key FROM %s
     ),

     vertex_grades AS (
       SELECT
         sv.blue_line_key,
         ROUND(sv.downstream_route_measure::numeric, 2) AS downstream_route_measure,
         ROUND(((ST_Z((ST_Dump(ST_LocateAlong(
           s2.geom, sv.downstream_route_measure + %d
         ))).geom) - sv.elevation) / %d)::numeric, 4) AS gradient
       FROM (
         SELECT
           s.blue_line_key,
           ((ST_LineLocatePoint(s.geom,
             ST_PointN(s.geom, generate_series(1, ST_NPoints(s.geom) - 1)))
             * s.length_metre) + s.downstream_route_measure
           ) AS downstream_route_measure,
           ST_Z(ST_PointN(s.geom, generate_series(1, ST_NPoints(s.geom) - 1))) AS elevation
         FROM whse_basemapping.fwa_stream_networks_sp s
         WHERE s.blue_line_key IN (SELECT blue_line_key FROM working_blks)
           AND s.edge_type IN (1000,1050,1100,1150,1250,1350,1410,2000,2300)
           %s
       ) sv
       INNER JOIN whse_basemapping.fwa_stream_networks_sp s2
         ON sv.blue_line_key = s2.blue_line_key
         AND sv.downstream_route_measure + %d >= s2.downstream_route_measure
         AND sv.downstream_route_measure + %d < s2.upstream_route_measure
       WHERE s2.edge_type != 6010
     ),

     flagged AS (
       SELECT blue_line_key, downstream_route_measure,
         CASE WHEN gradient > %s THEN TRUE ELSE FALSE END AS above
       FROM vertex_grades
     ),

     islands AS (
       SELECT
         blue_line_key,
         min(downstream_route_measure) AS downstream_route_measure,
         max(downstream_route_measure) - min(downstream_route_measure) AS island_length
       FROM (
         SELECT blue_line_key, downstream_route_measure, above,
           count(step OR NULL) OVER (
             PARTITION BY blue_line_key
             ORDER BY downstream_route_measure
           ) AS grp
         FROM (
           SELECT blue_line_key, downstream_route_measure, above,
             lag(above) OVER (
               PARTITION BY blue_line_key
               ORDER BY downstream_route_measure
             ) IS DISTINCT FROM above AS step
           FROM flagged
         ) sub1
         WHERE above
       ) sub2
       GROUP BY blue_line_key, grp
     )%s

     SELECT DISTINCT
       blue_line_key,
       downstream_route_measure,
       'gradient' AS label,
       'attribute' AS source
     FROM islands
     WHERE island_length >= %d%s",
    to, table,
    dist, dist, blk_where, dist, dist,
    .frs_sql_num(threshold),
    exit_sql$cte, min_len, exit_sql$rows
  )
  .frs_db_execute(conn, sql)
}


#' Multi-class gradient barrier detection
#'
#' One-pass class-based approach matching bcfishpass v0.5.0. Tags
#' each sampled vertex with a gradient class, groups consecutive same-class
#' vertices into islands, places one barrier at each class transition.
#'
#' @noRd
.frs_break_find_multiclass <- function(conn, table, to, dist, min_len,
                                       classes, blk_filter, exits = FALSE) {
  exit_sql <- .frs_break_exit_sql(exits, from = "gradeclass",
                                  steep = "grade_class != 0",
                                  min_len = min_len,
                                  col_class = "0 AS gradient_class,\n       ")
  # Build CASE statement from classes vector
  # classes is named numeric: c("5" = 0.05, "7" = 0.07, ...)
  # Sort ascending, each class spans from its value to the next class
  cls <- sort(classes)
  cls_names <- names(cls)
  cls_vals <- unname(cls)
  n <- length(cls)

  case_parts <- character(0)
  for (i in seq_len(n)) {
    if (i < n) {
      case_parts <- c(case_parts, sprintf(
        "WHEN gradient >= %s AND gradient < %s THEN %s",
        .frs_sql_num(cls_vals[i]),
        .frs_sql_num(cls_vals[i + 1]),
        cls_names[i]))
    } else {
      # Last (highest) class: open-ended
      case_parts <- c(case_parts, sprintf(
        "WHEN gradient >= %s THEN %s",
        .frs_sql_num(cls_vals[i]),
        cls_names[i]))
    }
  }

  case_sql <- paste("CASE", paste(case_parts, collapse = " "),
                    "ELSE 0 END")

  blk_where <- if (isTRUE(blk_filter)) {
    "AND s.blue_line_key = s.watershed_key"
  } else {
    ""
  }

  sql <- sprintf(
    "CREATE TABLE %s AS
     WITH working_blks AS (
       SELECT DISTINCT blue_line_key FROM %s
     ),

     vertex_grades AS (
       SELECT
         sv.blue_line_key,
         ROUND(sv.downstream_route_measure::numeric, 2) AS downstream_route_measure,
         ROUND(((ST_Z((ST_Dump(ST_LocateAlong(
           s2.geom, sv.downstream_route_measure + %d
         ))).geom) - sv.elevation) / %d)::numeric, 4) AS gradient
       FROM (
         SELECT
           s.blue_line_key,
           ((ST_LineLocatePoint(s.geom,
             ST_PointN(s.geom, generate_series(1, ST_NPoints(s.geom) - 1)))
             * s.length_metre) + s.downstream_route_measure
           ) AS downstream_route_measure,
           ST_Z(ST_PointN(s.geom, generate_series(1, ST_NPoints(s.geom) - 1))) AS elevation
         FROM whse_basemapping.fwa_stream_networks_sp s
         WHERE s.blue_line_key IN (SELECT blue_line_key FROM working_blks)
           AND s.edge_type IN (1000,1050,1100,1150,1250,1350,1410,2000,2300)
           %s
       ) sv
       INNER JOIN whse_basemapping.fwa_stream_networks_sp s2
         ON sv.blue_line_key = s2.blue_line_key
         AND sv.downstream_route_measure + %d >= s2.downstream_route_measure
         AND sv.downstream_route_measure + %d < s2.upstream_route_measure
       WHERE s2.edge_type != 6010
     ),

     gradeclass AS (
       SELECT
         blue_line_key,
         downstream_route_measure,
         %s AS grade_class
       FROM vertex_grades
     ),

     islands AS (
       SELECT
         blue_line_key,
         min(downstream_route_measure) AS downstream_route_measure,
         grade_class AS gradient_class,
         max(downstream_route_measure) - min(downstream_route_measure) AS island_length
       FROM (
         SELECT blue_line_key, downstream_route_measure, grade_class,
           count(step OR NULL) OVER (
             PARTITION BY blue_line_key
             ORDER BY downstream_route_measure
           ) AS grp
         FROM (
           SELECT blue_line_key, downstream_route_measure, grade_class,
             lag(grade_class, 1, grade_class) OVER (
               PARTITION BY blue_line_key
               ORDER BY downstream_route_measure
             ) <> grade_class AS step
           FROM gradeclass
         ) sub1
         WHERE grade_class != 0
       ) sub2
       GROUP BY blue_line_key, grade_class, grp
     )%s

     SELECT
       i.blue_line_key,
       i.downstream_route_measure,
       max(i.gradient_class) AS gradient_class,
       'gradient' AS label,
       'attribute' AS source
     FROM islands i
     WHERE i.island_length >= %d
     GROUP BY i.blue_line_key, i.downstream_route_measure%s",
    to, table,
    dist, dist, blk_where, dist, dist,
    case_sql,
    exit_sql$cte, min_len, exit_sql$rows
  )

  .frs_db_execute(conn, sql)
}


#' SQL that adds exit breaks to a gradient-break statement
#'
#' Two pieces for the finders to join into their own statement: common table
#' expressions that follow `islands`, and rows for the final select. Both are
#' empty strings when `exits` is FALSE, so a default call sends the statement
#' it always has (fresh#85).
#'
#' An exit belongs to a run, a maximal stretch of steep vertices, whatever
#' classes it holds: the first sampled vertex above the run that is not steep. The run
#' keeps its exit when any island inside it meets `min_len`, so the test for an
#' exit is one such island between the vertex and the gentle one below it.
#' Vertices are grouped by measure first, steep if any vertex there is, because
#' two vertices at one rounded measure have no fixed order; it also means an
#' exit never shares a position with an entry.
#'
#' @param exits Logical.
#' @param from Character. The finder's table of classed vertices.
#' @param steep Character. SQL predicate, over `from`, for a steep vertex.
#' @param min_len Integer. The finder's minimum island length.
#' @param col_class Character. SQL for the exit's class column with its
#'   trailing separator, or `""` where the finder writes none.
#' @return List of two strings, `cte` and `rows`.
#' @noRd
.frs_break_exit_sql <- function(exits, from, steep, min_len, col_class = "") {
  if (!exits) return(list(cte = "", rows = ""))
  list(
    cte = sprintf(",

     exits AS (
       SELECT v.blue_line_key, v.downstream_route_measure
       FROM (
         SELECT blue_line_key, downstream_route_measure, steep,
           max(downstream_route_measure) FILTER (WHERE NOT steep) OVER (
             PARTITION BY blue_line_key ORDER BY downstream_route_measure
             ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
           ) AS gentle_below
         FROM (
           SELECT blue_line_key, downstream_route_measure,
             bool_or(%s) AS steep
           FROM %s
           GROUP BY blue_line_key, downstream_route_measure
         ) sub3
       ) v
       WHERE NOT v.steep
         AND EXISTS (
           SELECT 1 FROM islands i
           WHERE i.blue_line_key = v.blue_line_key
             AND i.downstream_route_measure < v.downstream_route_measure
             AND (v.gentle_below IS NULL
                  OR i.downstream_route_measure > v.gentle_below)
             AND i.island_length >= %d
         )
     )", steep, from, min_len),
    rows = sprintf("
     UNION ALL
     SELECT
       blue_line_key,
       downstream_route_measure,
       %s'gradient_exit' AS label,
       'attribute' AS source
     FROM exits", col_class))
}




#' Build SQL label expression from label spec
#'
#' @param label Static label string, or NULL.
#' @param label_col Column name to read label from, or NULL.
#' @param label_map Named character vector mapping column values to labels,
#'   or NULL (pass-through).
#' @return SQL expression string for the label column.
#' @noRd
.frs_label_expr <- function(label = NULL, label_col = NULL,
                            label_map = NULL) {
  if (!is.null(label_col)) {
    .frs_validate_identifier(label_col, "label_col")
    if (!is.null(label_map)) {
      # CASE expression mapping values
      whens <- vapply(names(label_map), function(val) {
        # Compared and returned as text: an integer or boolean label_col
        # would make the CASE that type and reject the mapped labels.
        # boolean::text is 'true' / 'false'; R prints TRUE, psql prints t,
        # so those keys match a boolean in any case
        canon <- c(t = "true", true = "true", f = "false", false = "false")
        key <- tolower(val)
        cond <- if (key %in% names(canon)) {
          sprintf("lower(%s::text) IN (%s, %s)", label_col,
                  .frs_quote_string(key), .frs_quote_string(canon[[key]]))
        } else {
          sprintf("%s::text = %s", label_col, .frs_quote_string(val))
        }
        sprintf("WHEN %s THEN %s", cond, .frs_quote_string(label_map[[val]]))
      }, character(1))
      sprintf("CASE %s ELSE %s::text END AS label",
              paste(whens, collapse = " "),
              label_col)
    } else {
      # Pass-through: use column values as-is
      sprintf("%s::text AS label", label_col)
    }
  } else if (!is.null(label)) {
    sprintf("%s AS label", .frs_quote_string(label))
  } else {
    "NULL::text AS label"
  }
}


#' Validate Breaks Against Upstream Evidence
#'
#' Filter break points by checking for upstream evidence. For each break,
#' counts rows in `evidence_table` that are upstream on the same
#' `blue_line_key`. Breaks with count >= `count_threshold` are removed.
#'
#' This is generic — the evidence table can contain any point features
#' with `blue_line_key` and `downstream_route_measure` columns (fish
#' observations, water quality stations, SAR sightings, etc.). Use `where`
#' to filter the evidence to relevant records.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param breaks Character. Table name containing break points with
#'   `blue_line_key` and `downstream_route_measure` columns.
#' @param evidence_table Character. Schema-qualified table with evidence
#'   features. Must have `blue_line_key` and `downstream_route_measure`
#'   columns.
#' @param where Character or `NULL`. SQL predicate to filter the evidence
#'   table (without leading AND/WHERE). Column references use alias `e`.
#'   Examples: `"e.species_code IN ('CO','CH')"`,
#'   `"e.observation_date >= '1990-01-01'"`.
#' @param count_threshold Integer. Minimum upstream evidence count to
#'   remove a break. Default `1` (any evidence removes the break).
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
#' # Remove gradient breaks where coho or chinook were observed upstream
#' conn |>
#'   frs_break_validate("working.breaks",
#'     evidence_table = "bcfishobs.observations",
#'     where = "e.species_code IN ('CO', 'CH')")
#'
#' # Remove breaks with 5+ recent observations of any species upstream
#' conn |>
#'   frs_break_validate("working.breaks",
#'     evidence_table = "bcfishobs.observations",
#'     where = "e.observation_date >= '1990-01-01'",
#'     count_threshold = 5)
#'
#' # Generic: validate against any point evidence table
#' conn |>
#'   frs_break_validate("working.breaks",
#'     evidence_table = "working.water_quality_sites",
#'     where = "e.conductivity > 100")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_break_validate <- function(conn, breaks, evidence_table,
                               where = NULL, count_threshold = 1L) {
  .frs_validate_identifier(breaks, "breaks table")
  .frs_validate_identifier(evidence_table, "evidence table")
  stopifnot(is.numeric(count_threshold), length(count_threshold) == 1)

  # Build evidence filter
  evidence_where <- if (!is.null(where)) {
    paste(" AND", where)
  } else {
    ""
  }

  # Delete breaks that have upstream evidence
  # Join breaks to FWA stream network to get wscode/localcode,
  # then count upstream observations
  sql <- sprintf(
    "DELETE FROM %s b
     WHERE b.downstream_route_measure IN (
       SELECT b2.downstream_route_measure
       FROM %s b2
       JOIN whse_basemapping.fwa_stream_networks_sp s
         ON b2.blue_line_key = s.blue_line_key
         AND b2.downstream_route_measure >= s.downstream_route_measure
         AND b2.downstream_route_measure < s.upstream_route_measure
       WHERE (
         SELECT count(*)
         FROM %s e
         WHERE e.blue_line_key = s.blue_line_key
           AND e.downstream_route_measure > b2.downstream_route_measure%s
       ) >= %d
       AND b.blue_line_key = b2.blue_line_key
     )",
    breaks, breaks, evidence_table, evidence_where,
    as.integer(count_threshold)
  )
  .frs_db_execute(conn, sql)

  invisible(conn)
}


#' Apply Break Points to Split Stream Geometry
#'
#' Split stream segments in a working table at break point locations using
#' `ST_LocateBetween()` (PostGIS linear referencing). This follows the
#' bcfishpass `break_streams()` pattern: shorten original segments and insert
#' new segments at the break measures.
#'
#' Break points within 1m of existing segment endpoints are skipped.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Working schema table to split
#'   (from [frs_extract()]).
#' @param breaks Character. Table name containing break points with
#'   `blue_line_key` and `downstream_route_measure` columns
#'   (from [frs_break_find()]).
#' @param segment_id Character. Column name used as the segment identifier
#'   in `table`. Default `"linear_feature_id"` (FWA base table). Use
#'   `"segmented_stream_id"` for bcfishpass tables. The original row keeps
#'   its id and its start; each new row takes `max(segment_id) +
#'   row_number()` over `table`, so new ids are unique within `table` only,
#'   and can equal an id another table holds. Habitat rows classified before
#'   a break describe the segments as they were: fresh matches a habitat row
#'   to its segment on both route measures, so the rows of a segment this
#'   call splits match nothing until it is classified again.
#' @param measure_precision Integer. Decimal places break measures are
#'   rounded to before splitting; breaks that round to the same position
#'   collapse into one. Default `0` (whole metres, matching bcfishpass).
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' # --- Before vs after breaking (bundled data) ---
#' d <- readRDS(system.file("extdata", "byman_ailport.rds", package = "fresh"))
#' streams <- d$streams
#'
#' # Visualize: segments that would be split at gradient > 8%
#' steep <- !is.na(streams$gradient) & streams$gradient > 0.08
#' streams$would_break <- ifelse(steep, "split here", "keep")
#' message(sum(steep), " of ", nrow(streams), " segments would be split")
#'
#' plot(streams["would_break"],
#'      main = "Segments split by frs_break_apply()",
#'      pal = c("grey80", "red"), key.pos = 1)
#'
#' \dontrun{
#' # --- Live DB: copy-paste to see before/after ---
#' conn <- frs_db_conn()
#' aoi <- d$aoi
#'
#' # 1. Extract FWA base streams to working schema
#' conn |> frs_extract(
#'   from = "whse_basemapping.fwa_stream_networks_sp",
#'   to = "working.demo_break",
#'   cols = c("linear_feature_id", "blue_line_key",
#'            "downstream_route_measure", "upstream_route_measure",
#'            "gradient", "geom"),
#'   aoi = aoi, overwrite = TRUE)
#'
#' # 2. Plot BEFORE
#' before <- frs_db_query(conn,
#'   "SELECT gradient, geom FROM working.demo_break")
#' plot(before["gradient"], main = paste("Before:", nrow(before), "segments"))
#'
#' # 3. Convert to generated columns — gradient auto-recomputes after break
#' conn |> frs_col_generate("working.demo_break")
#'
#' # 4. Break where gradient > 8% (each sampled vertex, over the 100 m above it)
#' conn |> frs_break("working.demo_break",
#'   attribute = "gradient", threshold = 0.08)
#'
#' # 5. Plot AFTER — more segments, gradient recomputed per sub-segment
#' after <- frs_db_query(conn,
#'   "SELECT gradient, geom FROM working.demo_break")
#' plot(after["gradient"],
#'   main = paste("After:", nrow(after), "segments (+",
#'                nrow(after) - nrow(before), "from breaks)"))
#'
#' # Clean up
#' DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.demo_break")
#' DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.breaks")
#' DBI::dbDisconnect(conn)
#' }
frs_break_apply <- function(conn, table, breaks,
                            segment_id = "linear_feature_id",
                            measure_precision = 0L) {
  .frs_validate_identifier(table, "stream table")
  .frs_validate_identifier(breaks, "breaks table")
  .frs_validate_identifier(segment_id, "segment_id column")
  stopifnot(is.numeric(measure_precision), length(measure_precision) == 1)

  mp <- as.integer(measure_precision)

  # Step 1: Create temp table with new segments from break points
  # Following bcfishpass break_streams() pattern:
  # - Join breaks to streams where measure falls within segment (>1m from ends)
  # - Use lead() to pair up new segment boundaries
  # - Cut geometry with ST_LocateBetween
  sid <- segment_id
  sql_temp <- sprintf(
    "CREATE TEMPORARY TABLE temp_broken_streams AS
     WITH breakpoints AS (
       SELECT DISTINCT
         blue_line_key,
         round(downstream_route_measure::numeric, %d) AS downstream_route_measure
       FROM %s
     ),
     to_break AS (
       SELECT
         s.%s AS seg_id,
         s.downstream_route_measure AS meas_stream_ds,
         s.upstream_route_measure AS meas_stream_us,
         b.downstream_route_measure AS meas_event
       FROM %s s
       INNER JOIN breakpoints b
         ON s.blue_line_key = b.blue_line_key
         AND (b.downstream_route_measure - s.downstream_route_measure) > 1
         AND (s.upstream_route_measure - b.downstream_route_measure) > 1
     ),
     new_measures AS (
       SELECT
         seg_id,
         meas_event AS downstream_route_measure,
         lead(meas_event, 1, meas_stream_us) OVER (
           PARTITION BY seg_id ORDER BY meas_event
         ) AS upstream_route_measure
       FROM to_break
     )
     SELECT
       n.seg_id,
       n.downstream_route_measure,
       n.upstream_route_measure,
       (ST_Dump(ST_LocateBetween(
         s.geom, n.downstream_route_measure, n.upstream_route_measure
       ))).geom AS geom
     FROM new_measures n
     INNER JOIN %s s ON n.seg_id = s.%s",
    mp, breaks, sid, table, table, sid
  )
  .frs_db_execute(conn, sql_temp)

  # Step 2: Shorten original segments to the first break point
  sql_shorten <- sprintf(
    "WITH min_segs AS (
       SELECT DISTINCT ON (seg_id)
         seg_id,
         downstream_route_measure
       FROM temp_broken_streams
       ORDER BY seg_id, downstream_route_measure ASC
     ),
     shortened AS (
       SELECT
         m.seg_id,
         (ST_Dump(ST_LocateBetween(
           s.geom, s.downstream_route_measure, m.downstream_route_measure
         ))).geom AS geom
       FROM min_segs m
       INNER JOIN %s s ON m.seg_id = s.%s
     )
     UPDATE %s a
     SET geom = b.geom
     FROM shortened b
     WHERE b.seg_id = a.%s",
    table, sid, table, sid
  )
  .frs_db_execute(conn, sql_shorten)

  # Step 3: Insert new segments with attributes carried from parent
  # Discover columns dynamically — carry everything except segment_id,
  # measures, and geom (those come from the split, not the parent)
  # Get writable columns only (excludes GENERATED ALWAYS columns)
  cols_writable <- .frs_table_columns(conn, table, exclude_generated = TRUE)

  # Split columns: segment_id, measures, and geom come from the split
  cols_split_all <- c(sid, "downstream_route_measure",
                      "upstream_route_measure", "geom")
  cols_split <- intersect(cols_split_all, cols_writable)

  # Carry columns: everything writable that isn't a split column
  # This preserves linear_feature_id (FWA provenance) from parent
  cols_carry <- setdiff(cols_writable, cols_split_all)

  # Build INSERT column list and SELECT expressions
  cols_insert_parts <- character(0)
  select_parts <- character(0)

  # segment_id — new unique ID from max + row_number
  if (sid %in% cols_split) {
    cols_insert_parts <- c(cols_insert_parts, sid)
    select_parts <- c(select_parts, sprintf(
      "(SELECT max(%s) FROM %s) + row_number() OVER (
         ORDER BY t.seg_id, t.downstream_route_measure
       )", sid, table))
  }

  # Carried columns from parent (includes linear_feature_id for provenance)
  if (length(cols_carry) > 0) {
    cols_insert_parts <- c(cols_insert_parts, cols_carry)
    select_parts <- c(select_parts, paste0("s.", cols_carry))
  }

  # Measures and geom from temp table (only if writable)
  for (col in c("downstream_route_measure", "upstream_route_measure", "geom")) {
    if (col %in% cols_split) {
      cols_insert_parts <- c(cols_insert_parts, col)
      select_parts <- c(select_parts, paste0("t.", col))
    }
  }

  sql_insert <- sprintf(
    "INSERT INTO %s (%s)
     SELECT %s
     FROM temp_broken_streams t
     INNER JOIN %s s ON t.seg_id = s.%s",
    table, paste(cols_insert_parts, collapse = ", "),
    paste(select_parts, collapse = ",\n       "),
    table, sid
  )
  .frs_db_execute(conn, sql_insert)

  # Cleanup temp table
  .frs_db_execute(conn, "DROP TABLE IF EXISTS temp_broken_streams")

  invisible(conn)
}


#' Break Stream Network at an Attribute Threshold
#'
#' Convenience wrapper that calls [frs_break_find()], optionally
#' [frs_break_validate()], then [frs_break_apply()] in sequence. To break at
#' point features instead, locate them with [frs_feature_find()] and pass
#' that table to [frs_break_apply()].
#'
#' @inheritParams frs_break_find
#' @param evidence_table Character or `NULL`. If provided, validate breaks
#'   against upstream evidence before applying. Passed to
#'   [frs_break_validate()].
#' @param where Character or `NULL`. SQL predicate to filter evidence
#'   (e.g. `"e.species_code IN ('CO','CH')"`). Passed to
#'   [frs_break_validate()].
#' @param count_threshold Integer. Minimum upstream evidence count to
#'   remove a break. Default `1`.
#' @param segment_id Character. Column name used as segment identifier.
#'   Passed to [frs_break_apply()]. Default `"linear_feature_id"`.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' # --- Concept: what frs_break does (bundled data) ---
#' d <- readRDS(system.file("extdata", "byman_ailport.rds", package = "fresh"))
#' streams <- d$streams
#'
#' # Steep segments are where breaks get placed
#' steep <- !is.na(streams$gradient) & streams$gradient > 0.08
#' plot(sf::st_geometry(streams), col = "grey80",
#'      main = "Gradient breaks (> 8%)")
#' plot(sf::st_geometry(streams[steep, ]), col = "red", add = TRUE)
#' legend("topright",
#'        legend = c("below threshold", "above (break here)"),
#'        col = c("grey80", "red"), lwd = 2, cex = 0.8)
#'
#' \dontrun{
#' # --- Live DB: copy-paste to see before/after ---
#' conn <- frs_db_conn()
#' aoi <- d$aoi  # Byman-Ailport sf polygon from bundled data
#'
#' # 1. Extract FWA base streams (unsegmented) to working schema
#' conn |> frs_extract(
#'   from = "whse_basemapping.fwa_stream_networks_sp",
#'   to = "working.demo_streams",
#'   cols = c("linear_feature_id", "blue_line_key",
#'            "downstream_route_measure", "upstream_route_measure",
#'            "gradient", "geom"),
#'   aoi = aoi,
#'   overwrite = TRUE
#' )
#'
#' # 2. Plot BEFORE — original segments
#' before <- frs_db_query(conn,
#'   "SELECT gradient, geom FROM working.demo_streams")
#' n_before <- nrow(before)
#' plot(before["gradient"], main = paste("Before:", n_before, "segments"))
#'
#' # 3. Convert to generated columns — gradient auto-recomputes after break
#' conn |> frs_col_generate("working.demo_streams")
#'
#' # 4. Break at gradient > 8%
#' conn |> frs_break("working.demo_streams",
#'   attribute = "gradient", threshold = 0.08)
#'
#' # 5. Plot AFTER — more segments, gradient recomputed per sub-segment
#' after <- frs_db_query(conn,
#'   "SELECT gradient, geom FROM working.demo_streams")
#' n_after <- nrow(after)
#' plot(after["gradient"],
#'      main = paste("After:", n_after, "segments (+",
#'                   n_after - n_before, "from breaks)"))
#'
#' # Clean up
#' DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.demo_streams")
#' DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.breaks")
#' DBI::dbDisconnect(conn)
#' }
frs_break <- function(conn, table, to = .frs_working("breaks"),
                      attribute = NULL, threshold = NULL,
                      interval = 100L, distance = 100L,
                      overwrite = TRUE,
                      evidence_table = NULL, where = NULL,
                      count_threshold = 1L,
                      segment_id = "linear_feature_id") {
  # Step 1: Find breaks
  frs_break_find(conn, table, to = to,
                 attribute = attribute, threshold = threshold,
                 interval = interval, distance = distance,
                 overwrite = overwrite)

  # Step 2: Validate (optional)
  if (!is.null(evidence_table)) {
    frs_break_validate(conn, breaks = to,
                       evidence_table = evidence_table,
                       where = where,
                       count_threshold = count_threshold)
  }

  # Step 3: Apply
  frs_break_apply(conn, table, breaks = to, segment_id = segment_id)

  invisible(conn)
}
