#' Overlay flags from one table onto another
#'
#' OR-in boolean flags from a source table (`from`) onto an existing
#' classified table (`to`), purely additively (`FALSE → TRUE` only,
#' never reversed). Surfaced for the bcfishpass / link blend of
#' rule-based classification (`frs_habitat_classify()`) with
#' manually-curated knowns (`user_habitat_classification.csv`), but
#' the mechanism is generic: any boolean-flagged source over any
#' boolean-flagged target.
#'
#' ## Source-table shape
#'
#' One row per (segment × species). Each row has:
#'
#' - the join keys named in `by` (default `c("blue_line_key",
#'   "downstream_route_measure")`)
#' - a column carrying the species code (named in `species_col`,
#'   default `"species_code"`)
#' - one column per habitat type (named in `habitat_types`, default
#'   `c("spawning", "rearing", "lake_rearing", "wetland_rearing")`)
#'
#' An indicator column can be integer, text or boolean. A value counts when
#' its text form, in any case and with spaces around it trimmed, is `true`,
#' `t` or `1`: integer `1`, boolean `TRUE`, `' T '`. Nothing else does, `NULL`
#' and negative values included. Only spaces are trimmed, so text padded with
#' a tab or a line break does not count, and neither does a `numeric` `1.0`,
#' whose text form is `1.0`.
#'
#' Sources in other shapes — bcfishpass's pre-2026-04-26 long format
#' (`habitat_type` rows + `habitat_ind` indicator), or the
#' per-species-suffixed wide layout (`spawning_sk`, `rearing_sk`) —
#' transform first via a SQL view or `data-raw/` script, then call
#' overlay. Shape-translation lives with the consumer.
#'
#' ## Two join modes (`bridge`)
#'
#' - **Direct (`bridge = NULL`)** — the `to` table has the join keys
#'   directly. SQL does `to.<by> = from.<by>` (point match). A `by`
#'   holding `id_segment` must also hold `watershed_group_code` when `to`
#'   carries it, `linear_feature_id` when both `to` and `from` carry it,
#'   and `downstream_route_measure` and `upstream_route_measure` when both
#'   carry those: `id_segment` is at most unique within a watershed group,
#'   so the short key would update every group holding the same id, and a row
#'   kept from an earlier cut of a stream can hold the id of another
#'   stretch. Such a call is refused. The default point join needs none of
#'   them.
#' - **Bridged (`bridge = "<segments_table>"`)** — the `to` table is
#'   keyed by `(id_segment, watershed_group_code)` (e.g.
#'   `fresh.streams_habitat`) and lacks the geographic keys in `by`. The
#'   bridge table provides the link, with `id_segment`,
#'   `watershed_group_code` and the range columns. SQL does a 3-way join:
#'
#'   ```
#'   to.id_segment = bridge.id_segment
#'   AND to.watershed_group_code = bridge.watershed_group_code
#'   AND to.linear_feature_id = bridge.linear_feature_id   -- when both carry it
#'   -- when both also carry the two route measures, in place of id_segment:
#'   --   to.downstream_route_measure = bridge.downstream_route_measure
#'   --   AND to.upstream_route_measure = bridge.upstream_route_measure
#'   AND bridge.<by[1]> = from.<by[1]>
#'   AND <the range rule, range_mode>
#'   ```
#'
#'   A range rule, not a point match — covers the case where one
#'   `from` row's `[drm, urm]` range maps to multiple bridge segments
#'   (e.g. when other break sources fall inside the range). The join
#'   matches `watershed_group_code` as well as `id_segment`, because
#'   `id_segment` is at most unique within a watershed group: a `to` table
#'   holding several groups (as `fresh.streams_habitat` does) has other
#'   groups' rows at the same `id_segment`, and they are left alone. It also
#'   matches `linear_feature_id` where both tables carry it: since fresh#293
#'   scoped the partition delete to the ground a job reinserts, one group can
#'   hold **two jobs'** rows with independently derived `id_segment` values,
#'   and the parent segment is what separates those. Where `to` and `bridge`
#'   both carry `downstream_route_measure` and `upstream_route_measure` as
#'   well, as tables [frs_habitat_classify()] writes do, the match is on the
#'   parent segment and both measures instead of `id_segment`, so a row left
#'   from an earlier cut of the stream is not updated for another stretch.
#'
#' ## Range rules (`range_mode`, bridged only)
#'
#' - **`"contain"`** (default) — the segment lies inside the `from`
#'   range, exact measures: `bridge.downstream_route_measure >=
#'   from.downstream_route_measure AND bridge.upstream_route_measure <=
#'   from.upstream_route_measure`. Unchanged from earlier releases.
#' - **`"contain_round"`** — the same with both sides rounded to the metre
#'   (cast to `numeric`, so a half metre rounds up), which is how bcfishpass
#'   joins its known habitat to its streams. It fits a network broken at the
#'   range ends, where an end that sits a fraction of a metre off the
#'   segment's own end would otherwise fail exact containment.
#' - **`"overlap"`** — the segment and the range share some length: the
#'   segment ends more than 1 cm above the range's start and starts more than
#'   1 cm below its end, so a neighbour that only touches a range end is not
#'   taken, even where its measure overshoots that end by the few
#'   millimetres Freshwater Atlas measures can (a segment's
#'   `upstream_route_measure` often lies a little past the next segment's
#'   `downstream_route_measure`). It fits a network that is not broken at
#'   the range ends. It
#'   credits the whole segment for any part inside the range, so a long
#'   segment overhangs the range.
#'
#' The rules are not nested: a sub-metre segment just past a range end, such
#' as `[200.1, 200.4]` against `[100, 200]`, is taken by `"contain_round"`
#' and not by `"overlap"`.
#'
#' Future bridges aren't required to be `fresh.streams` — any table
#' providing `id_segment` + the join-key columns + range columns
#' works. Use cases include lake / wetland centerline segments or
#' cottonwood-polygon segmentations pinned to a hydrology network.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param from Character. Schema-qualified source table providing
#'   the flags to overlay. Must follow the canonical shape — see
#'   "Source-table shape" above.
#' @param to Character. Schema-qualified destination table to UPDATE
#'   in place. Must have boolean columns named in `habitat_types`
#'   plus a `species_code` column. Either has the join keys (`by`)
#'   directly, or `id_segment` and `watershed_group_code` (use `bridge`
#'   to resolve).
#' @param bridge Character or `NULL`. Optional schema-qualified
#'   segments table providing `id_segment` + `watershed_group_code` +
#'   the join keys in `by` + `downstream_route_measure` +
#'   `upstream_route_measure`. When provided, switches to a 3-way
#'   range join on both keys (the rule is `range_mode`), and `to` must
#'   carry `watershed_group_code` too. Default `NULL` (direct point-match
#'   join — `to` must have the join keys).
#'   **Note:** the range column names are currently hardcoded to FWA
#'   convention (`downstream_route_measure` / `upstream_route_measure`).
#'   `from` and `bridge` must both use these names; non-FWA segment
#'   schemas would need a follow-up parameterisation.
#' @param species Character vector. Species codes to ingest. `NULL`
#'   (default) processes every species code present in `to`.
#' @param habitat_types Character vector. Habitat-type columns to OR
#'   in. Defaults to the four standard ones: `c("spawning",
#'   "rearing", "lake_rearing", "wetland_rearing")`. Each must be
#'   present in both `to` (as a boolean column) and `from` (as a
#'   per-row indicator column).
#' @param by Character vector. Columns used to match `from` to either
#'   `to` (when `bridge = NULL`) or to `bridge` (when bridge supplied).
#'   Default `c("blue_line_key", "downstream_route_measure")`. In direct
#'   mode a `by` with `id_segment` must name the other keys `to` carries
#'   (see Two join modes).
#' @param species_col Character. Name of the column in `from` carrying
#'   the species code per row. Default `"species_code"`.
#' @param range_mode Character. How a bridge segment is matched to a
#'   `from` row's measure range: `"contain"` (default, exact containment),
#'   `"contain_round"` (containment with both sides rounded to the metre, as
#'   bcfishpass joins) or `"overlap"` (the segment ends more than 1 cm above
#'   the range's start and starts more than 1 cm below its end). See "Range
#'   rules".
#'   Applies only with `bridge`; any other value without one is an error.
#' @param verbose Logical. Print per-species per-habitat summary.
#'   Default `TRUE`.
#'
#' @return `conn` invisibly (for piping).
#'
#' @family habitat
#' @export
#'
#' @examples
#' \dontrun{
#' # Direct join (target has the keys):
#' frs_habitat_overlay(conn,
#'   from = "ws.user_habitat_classification",
#'   to   = "ws.streams_habitat_keyed")
#'
#' # Bridged join (target is fresh.streams_habitat, which has no blue line):
#' frs_habitat_overlay(conn,
#'   from   = "ws.user_habitat_classification",
#'   to     = "fresh.streams_habitat",
#'   bridge = "fresh.streams")
#'
#' # Source uses a non-canonical shape (e.g. legacy long format):
#' # transform first via a SQL view, then overlay against the view.
#' DBI::dbExecute(conn, "
#'   CREATE OR REPLACE VIEW ws.uhc_canonical AS
#'   SELECT blue_line_key, downstream_route_measure,
#'          upstream_route_measure, species_code,
#'          MAX(CASE WHEN habitat_type = 'spawning'
#'                   THEN habitat_ind::text END) AS spawning,
#'          MAX(CASE WHEN habitat_type = 'rearing'
#'                   THEN habitat_ind::text END) AS rearing
#'   FROM ws.user_habitat_classification_long
#'   GROUP BY 1,2,3,4")
#' frs_habitat_overlay(conn,
#'   from   = "ws.uhc_canonical",
#'   to     = "fresh.streams_habitat",
#'   bridge = "fresh.streams")
#' }
frs_habitat_overlay <- function(conn, from, to,
                                bridge = NULL,
                                species = NULL,
                                habitat_types = c("spawning", "rearing",
                                                  "lake_rearing", "wetland_rearing"),
                                by = c("blue_line_key", "downstream_route_measure"),
                                species_col = "species_code",
                                range_mode = c("contain", "contain_round",
                                               "overlap"),
                                verbose = TRUE) {

  # --- Argument validation ---
  stopifnot(
    inherits(conn, "DBIConnection"),
    is.character(from), length(from) == 1L, nchar(from) > 0,
    is.character(to),   length(to)   == 1L, nchar(to)   > 0,
    is.character(habitat_types), length(habitat_types) > 0,
    is.character(by), length(by) > 0,
    is.character(species_col), length(species_col) == 1L, nchar(species_col) > 0
  )
  range_mode <- match.arg(range_mode)
  if (is.null(bridge) && range_mode != "contain") {
    stop(sprintf(paste0(
      "range_mode = \"%s\" needs `bridge`: a direct join matches `by` ",
      "exactly and has no range to apply it to."), range_mode), call. = FALSE)
  }
  if (!is.null(bridge)) {
    stopifnot(is.character(bridge), length(bridge) == 1L, nchar(bridge) > 0)
    .frs_validate_identifier(bridge, "bridge")
  }
  .frs_validate_identifier(from, "from")
  .frs_validate_identifier(to,   "to")
  .frs_validate_identifier(species_col, "species_col")
  for (b in by) .frs_validate_identifier(b, "by column")
  for (h in habitat_types) .frs_validate_identifier(h, "habitat_types entry")
  if (!is.null(species)) {
    stopifnot(is.character(species), length(species) > 0)
    bad <- !grepl("^[A-Za-z]+$", species)
    if (any(bad)) {
      stop(sprintf("species code(s) must be alphabetic only: %s",
                   paste(species[bad], collapse = ", ")), call. = FALSE)
    }
  }

  # Column names as the UPDATE will resolve the table (case folding,
  # search_path, temp tables): an information_schema lookup by the literal
  # schema and table name misses a pg_temp table and a mixed-case name. A
  # table that does not resolve has no columns; any other error (a dropped
  # connection, a permission denial) is still raised as itself.
  cols_of <- function(tbl) {
    tryCatch(
      names(DBI::dbGetQuery(conn, sprintf("SELECT * FROM %s LIMIT 0", tbl))),
      error = function(e) {
        if (grepl("does not exist", conditionMessage(e))) return(character(0))
        stop(e)
      })
  }

  # --- Validate target columns ---
  to_parts <- strsplit(to, "\\.", fixed = FALSE)[[1]]
  if (length(to_parts) != 2L) {
    stop("`to` must be schema-qualified (e.g. '<schema>.<table>')",
         call. = FALSE)
  }
  to_cols <- cols_of(to)
  missing_hab <- setdiff(habitat_types, to_cols)
  if (length(missing_hab) > 0) {
    stop(sprintf(
      "habitat_types not found as columns in %s: %s",
      to, paste(missing_hab, collapse = ", ")), call. = FALSE)
  }

  # --- Discover species set ---
  if (is.null(species)) {
    species <- DBI::dbGetQuery(conn, sprintf(
      "SELECT DISTINCT species_code FROM %s ORDER BY species_code",
      to))$species_code
    if (length(species) == 0) {
      if (verbose) cat("frs_habitat_overlay: target table is empty, nothing to do.\n")
      return(invisible(conn))
    }
  }

  # --- Validate source columns ---
  from_parts <- strsplit(from, "\\.", fixed = FALSE)[[1]]
  if (length(from_parts) != 2L) {
    stop("`from` must be schema-qualified (e.g. '<schema>.<table>')",
         call. = FALSE)
  }
  from_cols <- cols_of(from)
  if (length(from_cols) == 0) {
    stop(sprintf("from table %s not found or has no columns", from),
         call. = FALSE)
  }
  required <- c(by, species_col, habitat_types)
  missing_required <- setdiff(required, from_cols)
  if (length(missing_required) > 0) {
    stop(sprintf(
      "`from` table %s missing required columns: %s",
      from, paste(missing_required, collapse = ", ")), call. = FALSE)
  }

  # --- Direct mode on id_segment: name every key `to` carries (fresh#277) ---
  # id_segment is unique only within a watershed group, and since fresh#293
  # one group can hold two jobs' rows with the same derived id, which the
  # parent segment separates. So a direct join on id_segment must also name
  # watershed_group_code when `to` carries it, and linear_feature_id when
  # both tables do -- the keys the bridged form adds itself. A point join
  # (blue_line_key + measure) is unique across groups already, and a network
  # with only id_segment has no other key to name.
  if (is.null(bridge) && "id_segment" %in% by) {
    if ("watershed_group_code" %in% to_cols &&
        !"watershed_group_code" %in% by) {
      if (!"watershed_group_code" %in% from_cols) {
        stop(sprintf(paste0(
          "`to` table %s carries watershed_group_code, so a join on ",
          "id_segment must match it too, but `from` table %s has no ",
          "watershed_group_code: id_segment is unique only within a ",
          "watershed group. Add the column to %s, or join on ",
          "blue_line_key and downstream_route_measure."), to, from, from),
          call. = FALSE)
      }
      stop(sprintf(paste0(
        "`by` joins on id_segment but leaves out watershed_group_code, which ",
        "`to` table %s carries: id_segment is unique only within a watershed ",
        "group, so the update would reach every group holding the same id. ",
        "Add \"watershed_group_code\" to `by`."), to), call. = FALSE)
    }
    if ("linear_feature_id" %in% to_cols &&
        "linear_feature_id" %in% from_cols &&
        !"linear_feature_id" %in% by) {
      stop(sprintf(paste0(
        "`by` joins on id_segment but leaves out linear_feature_id, which ",
        "both %s and %s carry: one watershed group can hold two jobs' rows ",
        "with the same id_segment, and the parent segment separates them. ",
        "Add \"linear_feature_id\" to `by`."), to, from), call. = FALSE)
    }
    measures <- .frs_extent_cols()[-1]
    if (all(measures %in% to_cols) && all(measures %in% from_cols) &&
        !all(measures %in% by)) {
      stop(sprintf(paste0(
        "`by` joins on id_segment but leaves out %s, and both %s and %s carry ",
        "downstream_route_measure and upstream_route_measure: a row kept from ",
        "an earlier cut of a stream can hold the id of another stretch, and ",
        "the measures tell them apart. Add both to `by`."),
        paste(setdiff(measures, by), collapse = " and "), to, from),
        call. = FALSE)
    }
  }

  # --- Validate bridge if provided ---
  if (!is.null(bridge)) {
    bridge_parts <- strsplit(bridge, "\\.", fixed = FALSE)[[1]]
    if (length(bridge_parts) != 2L) {
      stop("`bridge` must be schema-qualified (e.g. 'fresh.streams')",
           call. = FALSE)
    }
    bridge_cols <- cols_of(bridge)
    required_bridge <- c("id_segment", "watershed_group_code", by,
                          "downstream_route_measure", "upstream_route_measure")
    missing_bridge <- setdiff(required_bridge, bridge_cols)
    if (length(missing_bridge) > 0) {
      stop(sprintf(
        "bridge table %s missing required columns: %s",
        bridge, paste(missing_bridge, collapse = ", ")), call. = FALSE)
    }
    # id_segment is unique only within a watershed group (fresh#218), so the
    # bridged join matches the group too, and `to` has to carry it.
    if (!"watershed_group_code" %in% to_cols) {
      stop(sprintf(paste0(
        "`to` table %s must carry watershed_group_code when `bridge` is set: ",
        "id_segment is unique only within a watershed group"), to),
        call. = FALSE)
    }
    # And populated on the bridge: the join equates it, so a bridge segment
    # with none would match no habitat row (fresh#308).
    .frs_group_required(conn, bridge)
  }

  # --- Build join clause once ---
  if (is.null(bridge)) {
    from_clause <- sprintf("FROM %s AS k", from)
    join_pred   <- paste(sprintf("h.%s = k.%s", by, by), collapse = " AND ")
  } else {
    # 3-way: to.(id_segment, watershed_group_code) = bridge's + bridge ranges
    # contain from. Range columns are handled by the >= / <= predicates
    # below; strip them from the equality `by` clause so we don't
    # double-constrain.
    range_cols <- c("downstream_route_measure", "upstream_route_measure")
    by_eq <- setdiff(by, range_cols)
    if (length(by_eq) == 0) {
      stop("`by` must include at least one non-range column when `bridge` is set",
           call. = FALSE)
    }
    from_clause <- sprintf("FROM %s AS s, %s AS k", bridge, from)
    bk_pred <- paste(sprintf("s.%s = k.%s", by_eq, by_eq), collapse = " AND ")
    # `to` is shared and, since fresh#293 narrowed the partition delete, one
    # watershed group can hold two jobs' rows at a colliding id_segment, so
    # the bridge match adds the parent segment where both tables carry it.
    # Direct mode's key is the caller's `by`, held to the same keys above
    # (fresh#277).
    extent <- .frs_extent_pair(conn, to, bridge)
    join_pred <- paste0(
      .frs_key_match("h", "s", .frs_lfid_pair(conn, to, bridge), extent),
      " AND ", bk_pred,
      " AND ", .frs_range_pred(range_mode))
  }

  # --- OR in flags per (habitat_type, species) ---
  total_updates <- 0L
  for (sp in species) {
    for (hab in habitat_types) {
      sql <- sprintf(
        "UPDATE %s AS h
         SET %s = TRUE
         %s
         WHERE %s
           AND h.species_code = %s
           AND k.%s = %s
           AND %s
           AND (h.%s IS NULL OR h.%s = FALSE)",
        to, hab, from_clause, join_pred,
        .frs_quote_string(sp),
        species_col, .frs_quote_string(sp),
        .frs_truthy_sql(paste0("k.", hab)),
        hab, hab)

      n <- .frs_db_execute(conn, sql)
      total_updates <- total_updates + n
      if (verbose) {
        cat(sprintf("  %s/%s: %d segments flipped from FALSE/NULL -> TRUE\n",
                    sp, hab, n))
      }
    }
  }

  if (verbose) {
    cat(sprintf("frs_habitat_overlay: %d total updates across %d species, %d habitat types\n",
                total_updates, length(species), length(habitat_types)))
  }
  invisible(conn)
}
