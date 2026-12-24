#' Index Upstream/Downstream Features for Stream Segments
#'
#' For each segment in a stream table, find which features from a
#' feature table are upstream or downstream on the network. Stores
#' results as feature ID arrays — enabling queries like "which
#' crossings are between this segment and the ocean?"
#'
#' Uses `fwa_upstream()` or `fwa_downstream()` for network-aware
#' traversal via ltree codes.
#'
#' The output is keyed on `id_segment` and `watershed_group_code`, one row
#' per segment of `segments`: `id_segment` is at most unique within a
#' watershed group, so a table holding several groups (a persisted
#' `fresh.streams`) repeats values across them, and a join back on
#' `id_segment` alone would cross them (fresh#218, fresh#277). Join on both.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param segments Character. Schema-qualified segmented streams table
#'   (from [frs_network_segment()]). Must carry `watershed_group_code`,
#'   which is carried through to `to`; a table without it is refused before
#'   anything is written.
#' @param features Character. Schema-qualified feature table
#'   (from [frs_feature_find()]), which is only read. When it carries neither
#'   `wscode_ltree` nor `localcode_ltree`, as [frs_feature_find()] writes it,
#'   each feature takes the codes of the stream segment it lies on. A feature
#'   that lies on no segment (one past the top of its line, say), or on one
#'   with no local code (many side channels), is matched on its own blue line
#'   only, and a message counts both. A table with one of the two columns is
#'   refused.
#' @param direction Character. `"downstream"` (features between segment
#'   and ocean) or `"upstream"` (features above segment). Default
#'   `"downstream"`.
#' @param col_segment_id Character. Segment ID column. Default
#'   `"id_segment"`.
#' @param col_feature_id Character. Feature ID column. Default
#'   `"feature_id"`. If you leave it out and the feature table has no
#'   `feature_id`, the row's position in the table stands in for it: its
#'   PostgreSQL `ctid` as text, such as `(0,1)`, which holds only until the
#'   table is next written to. A view has no such position, and a partitioned
#'   or inherited table can repeat one, so those are refused. A column you
#'   name and the table lacks is refused too.
#' @param to Character. Output table name. Default
#'   `<schema>.feature_index`, where the schema is `getOption("fresh.schema_working", "working")`.
#' @param label_filter Character or `NULL`. SQL predicate to filter
#'   features by label before indexing (e.g. `"label = 'blocked'"`).
#' @param overwrite Logical. Drop `to` before creating. Default `TRUE`.
#' @param verbose Logical. Print progress. Default `TRUE`.
#'
#' @return `conn` invisibly, for pipe chaining. `to` holds `id_segment`,
#'   `watershed_group_code` and `features_dnstr` (or `features_upstr`), an
#'   array of feature IDs ordered by route measure, `NULL` where a segment
#'   has none, indexed on `(id_segment, watershed_group_code)`.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # Which crossings are downstream of each segment?
#' frs_feature_index(conn,
#'   segments = "fresh.streams",
#'   features = "working.features_crossings",
#'   direction = "downstream",
#'   to = "working.crossings_dnstr")
#'
#' # Query: segments with confirmed barriers downstream. Join on both key
#' # columns: `id_segment` is at most unique within a watershed group, and
#' # `fresh.streams` holds many (fresh#218).
#' DBI::dbGetQuery(conn, "
#'   SELECT s.id_segment, s.watershed_group_code, i.features_dnstr
#'   FROM fresh.streams s
#'   JOIN working.crossings_dnstr i
#'     ON s.id_segment = i.id_segment
#'    AND s.watershed_group_code = i.watershed_group_code
#'   WHERE array_length(i.features_dnstr, 1) > 0
#'   LIMIT 10")
#'
#' # Fish observations upstream of each segment, from the table
#' # frs_feature_find() writes when it is given `col_id`
#' frs_feature_index(conn,
#'   segments = "fresh.streams",
#'   features = "working.features_fish_obs",
#'   direction = "upstream",
#'   col_feature_id = "feature_id",
#'   to = "working.fish_obs_upstr")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_feature_index <- function(conn, segments, features,
                               direction = "downstream",
                               col_segment_id = "id_segment",
                               col_feature_id = "feature_id",
                               to = .frs_working("feature_index"),
                               label_filter = NULL,
                               overwrite = TRUE,
                               verbose = TRUE) {
  .frs_validate_identifier(segments, "segments table")
  .frs_validate_identifier(features, "features table")
  .frs_validate_identifier(to, "output table")
  .frs_validate_identifier(col_segment_id, "segment ID column")
  .frs_validate_identifier(col_feature_id, "feature ID column")
  stopifnot(direction %in% c("downstream", "upstream"))
  named_fid <- !missing(col_feature_id)

  # `segments` must carry watershed_group_code (fresh#218): checked before
  # the DROP below, the way the SELECT will resolve the table, so a table
  # without it is named rather than failing inside the SQL after `to` is gone.
  cols <- names(DBI::dbGetQuery(conn, sprintf("SELECT * FROM %s LIMIT 0",
                                              segments)))
  if (!"watershed_group_code" %in% cols) {
    stop(sprintf(paste0("segments %s must carry watershed_group_code: ",
                        "id_segment is unique only within a watershed group"),
                 segments), call. = FALSE)
  }
  feat <- .frs_feature_index_check(conn, features, col_feature_id, named_fid)

  t0 <- proc.time()

  # Build feature filter
  feat_where <- ""
  if (!is.null(label_filter)) {
    feat_where <- sprintf(" WHERE %s", label_filter)
  }

  # The features as the join reads them: with no id column the row's ctid is
  # carried, and with no codes they are looked up (#402)
  cols_carry <- if (feat$has_id) "*" else "*, ctid"
  if (feat$has_codes) {
    feat_sql <- sprintf("SELECT %s FROM %s%s", cols_carry, features, feat_where)
  } else {
    feat_from <- .frs_feature_codes_from(features, feat_where, cols_carry)
    # The codes are written out once here (the cast, kept in place by the
    # OFFSET). Carried as they are, the longer ones (about one in six in BULK)
    # are pointers into the network table's TOAST storage, read again for every
    # segment and feature pair: 4 to 5 times slower on that group.
    feat_sql <- sprintf("SELECT b.*, l.wscode_ltree::text::ltree AS wscode_ltree,
              l.localcode_ltree::text::ltree AS localcode_ltree
       FROM %s
       OFFSET 0", feat_from)
    n <- .frs_db_get(conn, sprintf(
      "SELECT count(*)::int AS features,
              count(*) FILTER (WHERE l.linear_feature_id IS NULL)::int AS off,
              count(*) FILTER (WHERE l.linear_feature_id IS NOT NULL
                AND (l.wscode_ltree IS NULL OR l.localcode_ltree IS NULL))::int AS uncoded
       FROM %s", feat_from))
    if (n$off + n$uncoded > 0L) {
      message(sprintf(
        paste("%d of %d features are matched on their own blue line only:",
              "%d on no stream segment, %d on one with no local code"),
        n$off + n$uncoded, n$features, n$off, n$uncoded))
    }
  }

  if (overwrite) {
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  }

  # fwa_upstream(a, b) = TRUE means b is upstream of a
  # fwa_downstream(a, b) = TRUE means b is downstream of a
  #
  # For "downstream" direction: find features downstream of segment
  #   → fwa_downstream(segment_pos, feature_pos) = TRUE
  #   → feature is downstream of segment
  #
  # For "upstream" direction: find features upstream of segment
  #   → fwa_upstream(segment_pos, feature_pos) = TRUE
  #   → feature is upstream of segment

  fwa_func <- if (direction == "downstream") "fwa_downstream" else "fwa_upstream"
  col_suffix <- if (direction == "downstream") "dnstr" else "upstr"

  fid_expr <- if (feat$has_id) {
    sprintf("f.%s", col_feature_id)
  } else {
    "f.ctid::text"
  }

  sql <- sprintf(
    "CREATE TABLE %s AS
     SELECT
       s.%s AS id_segment,
       s.watershed_group_code,
       array_agg(%s ORDER BY f.downstream_route_measure) FILTER (
         WHERE %s IS NOT NULL
       ) AS features_%s
     FROM %s s
     LEFT JOIN (
       %s
     ) f ON (
       -- Same BLK: compare measures
       (f.blue_line_key = s.blue_line_key
        AND f.downstream_route_measure %s s.downstream_route_measure)
       OR
       -- Cross BLK: ltree traversal
       (f.blue_line_key != s.blue_line_key
        AND f.wscode_ltree IS NOT NULL
        AND s.wscode_ltree IS NOT NULL
        AND %s(
          s.wscode_ltree, s.localcode_ltree,
          f.wscode_ltree, f.localcode_ltree
        ))
     )
     GROUP BY s.%s, s.watershed_group_code",
    to,
    col_segment_id,
    fid_expr,
    fid_expr,
    col_suffix,
    segments,
    feat_sql,
    if (direction == "downstream") "<=" else ">=",
    fwa_func,
    col_segment_id
  )

  .frs_db_execute(conn, sql)
  .frs_index_working(conn, to)
  # The key the output is joined on, as one index: .frs_index_working()
  # indexes each column alone, and a pg_temp `to` (the tests' shape) gets
  # none from it, since its information_schema lookup names the schema.
  tbl <- utils::tail(strsplit(to, "\\.")[[1]], 1)
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX IF NOT EXISTS %s_segment_wsg_idx ON %s (id_segment, watershed_group_code)",
    tbl, to))

  if (verbose) {
    stats <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::int AS total,
              count(*) FILTER (WHERE features_%s IS NOT NULL)::int AS with_features
       FROM %s", col_suffix, to))
    elapsed <- round((proc.time() - t0)["elapsed"], 1)
    cat("  ", direction, ": ", stats$with_features, "/", stats$total,
        " segments have features (", elapsed, "s)\n", sep = "")
  }

  invisible(conn)
}


#' What a features table gives the index, or a refusal
#'
#' Reads the table's columns from an empty SELECT, so a column it lacks is
#' found without a failed query, which would abort a transaction the caller
#' has open. `col_feature_id` is folded to lower case, as unquoted SQL folds
#' it; the table's own names are not, so a quoted mixed-case column the SQL
#' could not reach counts as absent.
#'
#' @param conn DBI connection.
#' @param features Character. Features table.
#' @param col_feature_id Character. Feature ID column.
#' @param named Logical. Whether the caller named that column, rather than
#'   leaving it at its default.
#' @return List of two logicals, `has_id` and `has_codes`.
#' @noRd
.frs_feature_index_check <- function(conn, features, col_feature_id, named) {
  cols <- names(.frs_db_get(conn, sprintf("SELECT * FROM %s LIMIT 0", features)))

  has_id <- tolower(col_feature_id) %in% cols
  if (!has_id && named) {
    stop(sprintf("features %s has no column %s (col_feature_id)",
                 features, col_feature_id), call. = FALSE)
  }
  if (!has_id) {
    # A ctid names one row only in a table (or materialized view) read alone
    rel <- .frs_db_get(conn, sprintf(
      "SELECT c.relkind::text AS kind,
              EXISTS (SELECT 1 FROM pg_inherits i WHERE i.inhparent = c.oid)
                AS inherited
       FROM pg_class c WHERE c.oid = to_regclass(%s)",
      .frs_quote_string(features)))
    if (!rel$kind %in% c("r", "m") || rel$inherited) {
      stop(sprintf(paste0("features %s has no %s column and is not a plain ",
                          "table, so its rows have no position to stand in for ",
                          "one: name an ID column in col_feature_id"),
                   features, col_feature_id), call. = FALSE)
    }
  }

  codes <- c("wscode_ltree", "localcode_ltree")
  has <- codes %in% cols
  if (sum(has) == 1L) {
    stop(sprintf(paste0("features %s carries %s but not %s: give it both, or ",
                        "neither and they are looked up"),
                 features, codes[has], codes[!has]), call. = FALSE)
  }
  list(has_id = has_id, has_codes = all(has))
}


#' FROM clause joining features to the stream segment each lies on
#'
#' `b` is the features table, filtered, and `l` the FWA segment holding each
#' feature, NULL where none does. The rule is that of
#' `.frs_enrich_breaks(parent = TRUE)`: a segment runs from its own start to
#' the next segment's start on the same blue line, since
#' `upstream_route_measure` can stop millimetres short of it, and only the
#' last segment of a line ends at its `upstream_route_measure`. That function
#' alters the table it is given; this one only reads. The filter is applied to
#' the features alone, where a column both sides carry is not ambiguous.
#'
#' @param features Character. Features table.
#' @param where Character. `""` or a ` WHERE ...` clause on it.
#' @param cols Character. Select list taken from it.
#' @return SQL text.
#' @noRd
.frs_feature_codes_from <- function(features, where = "", cols = "*") {
  sprintf(
    "(SELECT %1$s FROM %2$s%3$s) b
       LEFT JOIN (
         SELECT linear_feature_id, blue_line_key, downstream_route_measure,
                wscode_ltree, localcode_ltree,
                coalesce(lead(downstream_route_measure) OVER (
                           PARTITION BY blue_line_key
                           ORDER BY downstream_route_measure),
                         upstream_route_measure) AS top_measure
         FROM %4$s
         WHERE blue_line_key IN (SELECT blue_line_key FROM %2$s%3$s)
       ) l ON l.blue_line_key = b.blue_line_key
          AND b.downstream_route_measure >= l.downstream_route_measure
          AND b.downstream_route_measure < l.top_measure",
    cols, features, where, .frs_opt("tbl_network"))
}
