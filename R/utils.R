# Internal helpers — not exported

#' Get a configurable column name from options
#'
#' Reads `options(fresh.<name>)` with a default for FWA naming.
#' This is the foundation for #44 (configurable column names for
#' spyda compatibility). Set options once per session:
#'
#' ```
#' options(fresh.wscode_col = "wscode",
#'         fresh.localcode_col = "localcode")
#' ```
#'
#' @param name Character. Option suffix (e.g. `"wscode_col"`).
#' @return Character scalar.
#' @noRd
.frs_opt <- function(name) {
  defaults <- list(
    tbl_network = "whse_basemapping.fwa_stream_networks_sp",
    wscode_col = "wscode_ltree",
    localcode_col = "localcode_ltree",
    blk_col = "blue_line_key",
    measure_ds_col = "downstream_route_measure",
    measure_us_col = "upstream_route_measure",
    segment_id_col = "linear_feature_id",
    schema_working = "working"
  )
  getOption(paste0("fresh.", name), default = defaults[[name]])
}

#' Schema-qualified name of a scratch table
#'
#' Scratch tables (the `to` defaults of the break, feature and barrier
#' writers, and the tables [frs_habitat()] builds for a job) live in the
#' schema `options(fresh.schema_working)` names, `"working"` by default
#' (fresh#310). The schema is pasted into SQL unquoted at every site, so it is
#' refused here unless it is a bare lower-case identifier.
#'
#' @param name Character. Table name within the schema.
#' @return Character. `"<schema>.<name>"`.
#' @noRd
.frs_working <- function(name) {
  schema <- .frs_opt("schema_working")
  ok <- is.character(schema) && length(schema) == 1L && !is.na(schema) &&
    nchar(schema) <= 63L && grepl("^[a-z_][a-z0-9_]*$", schema)
  if (!ok) {
    stop("options(fresh.schema_working) must be one bare lower-case ",
         "identifier (letters, digits, underscores; at most 63 bytes), not ",
         paste(deparse(schema), collapse = ""), call. = FALSE)
  }
  paste0(schema, ".", name)
}

#' SQL fragment restricting a habitat table to one working table's groups
#'
#' The connectivity passes read a `habitat` table that may hold several
#' watershed groups (one shared `to_habitat`) while acting on only the groups
#' in `table`. Their joins carry `watershed_group_code` (fresh#242); their
#' before/after counts are aggregates with no join to carry, so they take this
#' clause instead. Without it a per-job progress line reports the whole
#' table's numbers as if they were the job's.
#'
#' Appended to a `WHERE` that already has a condition, and written for an
#' unaliased `habitat`, which is how every count site spells it.
#'
#' @param table Character. Schema-qualified working streams table.
#' @return Character. ` AND watershed_group_code IN (SELECT ... )`.
#' @noRd
.frs_wsg_in <- function(table, key = "watershed_group_code") {
  # The inner column is qualified deliberately. Unqualified it resolves
  # outward to the habitat row when `table` has no such column, which makes
  # the subquery a correlated no-op: every row matches, the clause reads as
  # applied, and the count is the whole table's again with no error raised.
  #
  # `key` is the partition key the job's delete used. Once that delete stops
  # removing whole watershed groups (fresh#293), a group can hold another
  # job's rows, so counting by group over-reports what this job wrote --
  # which is the same defect the group scope was added to fix, one column
  # narrower.
  stopifnot(is.character(key), length(key) == 1,
            key %in% c("watershed_group_code", "linear_feature_id",
                       "id_segment"))
  sprintf(" AND %s IN (
         SELECT s.%s FROM %s s)", key, key, table)
}


#' Prepare a long-format habitat target and choose its partition key
#'
#' The pre-flight [frs_habitat_classify()] runs before anything is written:
#' create the target, give it `linear_feature_id` when the streams table has
#' one, choose the delete key through the one chooser, and refuse a target
#' holding rows that key can never address.
#'
#' The column is added **only when the source carries it**. A network that is
#' not the Freshwater Atlas has no `linear_feature_id` and
#' [frs_habitat_classify()] does not require one, so creating it
#' unconditionally would make [.frs_persist_delete_key()]'s one-sided-mismatch
#' error fire for every such network (fresh#293 review, B2).
#'
#' The two route measures follow the same rule: added when the source carries
#' the whole extent ([.frs_extent_cols()]), typed as the source's. A source
#' whose extents do not identify its segments, and a target that cannot hold
#' them, are refused before the target is created or altered.
#'
#' [.frs_persist_columns()] is deliberately not used: it aligns the target to
#' *all* of the source's columns, and a habitat table is a projection of the
#' streams table, so it would `ALTER` `geom` and `gradient` onto it.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. Schema-qualified working streams table.
#' @param to Character. Schema-qualified habitat target. Created if absent.
#' @param wsg_code Character or `NULL`. See [.frs_wsg_code_check()].
#' @param overwrite Logical. When `FALSE` no delete runs, so the NULL-key
#'   guard has nothing to refuse.
#' @return List with `key` (the delete key), `lfid` (whether both tables carry
#'   `linear_feature_id`), `extent` (whether the rows carry the measures too),
#'   and `cols_to` / `cols_from`, the column lists the key was
#'   chosen from. The caller builds its `DELETE` from those rather
#'   than reading the two tables again: the guard that ran here and the
#'   statement that runs later would otherwise rest on two separate reads,
#'   which is the drift [.frs_persist_delete_key()]'s roxygen warns about.
#' @noRd
.frs_habitat_target <- function(conn, table, to, wsg_code = NULL,
                                overwrite = TRUE) {
  .frs_validate_identifier(table, "streams table")
  .frs_validate_identifier(to, "output table")
  cols_from <- .frs_cols_of(conn, table)
  lfid <- "linear_feature_id" %in% cols_from
  extent <- .frs_extent_fit(conn, table, to, sprintf(
    "write to another table than %s", to))
  .frs_extent_required(conn, table)

  # The habitat flags classify writes. One vector for the CREATE and for
  # the migration below, so a flag added later reaches both (#222).
  cols_flags <- c("accessible", "spawning", "rearing", "lake_rearing",
                  "wetland_rearing")
  .frs_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s (
       id_segment integer,%s
       watershed_group_code character varying(4),
       species_code text,
       %s
     )", to, if (lfid) "\n       linear_feature_id bigint," else "",
    paste(cols_flags, "boolean", collapse = ",\n       ")))

  # A target made before a flag existed (wetland_rearing) would fail the
  # INSERT after the partition DELETE, rolled back but with an error that
  # names neither (#222). Add a missing flag as the CREATE would have, as
  # .frs_persist_columns() does for to_streams; its older rows read NULL,
  # "never classified". A flag of another type is refused here, before
  # anything is deleted.
  types_to <- .frs_col_types_of(conn, to)
  flag_types <- types_to$type[match(cols_flags, types_to$col)]
  bad <- !is.na(flag_types) & flag_types != "boolean"
  if (any(bad)) {
    stop(sprintf(
      "%s has habitat flag columns that are not boolean: %s. Drop or migrate %s and re-run.",
      to, paste0(cols_flags[bad], " (", flag_types[bad], ")", collapse = ", "),
      to), call. = FALSE)
  }
  for (col in cols_flags[is.na(flag_types)]) {
    .frs_db_execute(conn, sprintf(
      "ALTER TABLE %s ADD COLUMN IF NOT EXISTS %s boolean", to, col))
  }

  cols_to <- .frs_cols_of(conn, to)
  cols_added <- character()
  if (lfid && !("linear_feature_id" %in% cols_to)) {
    .frs_db_execute(conn, sprintf(
      "ALTER TABLE %s ADD COLUMN IF NOT EXISTS linear_feature_id bigint", to))
    cols_added <- "linear_feature_id"
    cols_to <- c(cols_to, "linear_feature_id")
    # At once, not at the end of the run: .frs_index_working() indexes `to`
    # only after the inserts, so the first migrated run's own delete would
    # otherwise key on an unindexed column. .frs_near_river_table() does the
    # same for its table. Autocommitted here, well before the overwrite's
    # transaction opens.
    to_name <- utils::tail(strsplit(to, ".", fixed = TRUE)[[1]], 1)
    .frs_db_execute(conn, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_lfid_idx ON %s (linear_feature_id)",
      to_name, to))
  }

  key <- .frs_persist_delete_key(to, table, wsg_code, cols_to, cols_from)
  if (overwrite) .frs_null_key_guard(conn, to, key, cols_added)
  # The unique keys (fresh#322): after the NULL-key guard, so a legacy target
  # sees that guard's message, and outside `if (overwrite)`, so an append is
  # held to it too. Autocommitted, before the overwrite's transaction opens.
  .frs_unique_key_ensure(conn, to, "species_code")

  # The measures last, so a target refused above is left without them, for the
  # call that is not refused to add and to count (.frs_extent_waiting()). Then
  # the key on the extent, which the call above could not build without them.
  extent_added <- extent && .frs_extent_add(conn, table, to)
  if (extent_added) .frs_unique_key_ensure(conn, to, "species_code")
  list(key = key, lfid = lfid && "linear_feature_id" %in% cols_to,
       extent = extent, cols_to = cols_to, cols_from = cols_from)
}


#' Quote a string value for safe SQL interpolation
#'
#' Escapes single quotes by doubling them (SQL standard) and wraps in single
#' quotes. Prevents SQL injection for string literals without needing a DB
#' connection.
#'
#' @param x Character scalar.
#' @return Character scalar, e.g. `"'O''Brien'"`.
#' @noRd
.frs_quote_string <- function(x) {
  paste0("'", gsub("'", "''", x, fixed = TRUE), "'")
}


#' Validate a SQL identifier (table or column name)
#'
#' Checks that the identifier matches a safe pattern: word characters, dots
#' (for schema-qualified names), and underscores. Stops with an informative
#' error if validation fails.
#'
#' @param x Character scalar.
#' @param label Character. Name used in error message (e.g. `"table"`).
#' @return `x` invisibly (called for side effect).
#' @noRd
.frs_validate_identifier <- function(x, label = "identifier") {
  if (identical(x, "*")) return(invisible(x))
  if (!grepl("^[A-Za-z_][A-Za-z0-9_.]*$", x)) {
    stop(sprintf("%s contains invalid characters: %s", label, x), call. = FALSE)
  }
  invisible(x)
}


#' Format a numeric value as a locale-safe SQL literal
#'
#' Uses `sprintf` which is not affected by `options(OutDec)`,
#' unlike `format()` or `formatC()`.
#'
#' Infinite values render as `'Infinity'::double precision` (or
#' `'-Infinity'`) — [frs_params()] fills a blank `*_max` threshold with
#' `Inf`, and a bare `Inf` would parse as a column name.
#'
#' @param x Numeric scalar.
#' @return Character string safe for SQL interpolation.
#' @noRd
.frs_sql_num <- function(x) {
  # yaml reads a mixed int/float sequence (`[0, 0.05]`) as a list
  x <- unlist(x)
  if (length(x) == 1L && is.infinite(x)) {
    return(if (x > 0) "'Infinity'::double precision" else
      "'-Infinity'::double precision")
  }
  sprintf("%.10g", x)
}


#' Write a Number as fresh Writes It into SQL
#'
#' The text fresh writes a rule's threshold or distance as, in the tables it
#' fills and in the predicates that read them. [frs_near_river()] stores its
#' `threshold` and `distance_max` through it, and a habitat rule finds its
#' rows by comparing with the same text. Code that selects or deletes those
#' rows by their numbers has to write them the same way, or a number with
#' more digits than fresh keeps matches nothing.
#'
#' The number is written with 10 significant digits and a decimal point,
#' whatever `options(OutDec)` says.
#'
#' Do not use it for a route measure. A measure is a position, and 10 digits
#' can name a point outside the segment it was read from.
#'
#' @param x A single number, or a list holding one. A missing value and a
#'   64-bit integer are refused.
#' @return Character. One SQL literal.
#'
#' @family database
#'
#' @export
#'
#' @examples
#' frs_sql_num(0.05)
#' frs_sql_num(Inf)
#'
#' # 10 significant digits, as a stored threshold is
#' frs_sql_num(15.0412345678912)
#'
#' # Select the rows frs_near_river() wrote for one pair: its measure and
#' # both numbers, since two measures can share the numbers
#' sprintf(paste("SELECT * FROM %s WHERE measure = 'discharge'",
#'   "AND threshold = %s AND distance_max = %s"),
#'   "fresh.streams_habitat_near_river",
#'   frs_sql_num(15.0412345678912), frs_sql_num(1000))
frs_sql_num <- function(x) {
  # [[1]], not unlist(): unlist() drops the integer64 class.
  if (is.list(x) && length(x) == 1L) x <- x[[1]]
  # integer64 passes is.numeric(), but sprintf() writes its bits.
  if (inherits(x, "integer64")) {
    stop("x must be a single numeric value, not a 64-bit integer",
         call. = FALSE)
  }
  .frs_check_scalar_num(x, "x")
  .frs_sql_num(x)
}


#' Format a gradient threshold as a `gradient_NNNN` label
#'
#' Generates the canonical 4-digit zero-padded basis-point label.
#' `0.05` becomes `"gradient_0500"`. `0.0549` becomes
#' `"gradient_0549"`.
#'
#' @param thr Numeric scalar in `[0, 1]`. Caller should validate
#'   first via [.frs_validate_gradient_thresholds()].
#' @return Character scalar.
#' @noRd
.frs_gradient_label <- function(thr) {
  sprintf("gradient_%04d", as.integer(round(thr * 10000)))
}


#' Validate a vector of gradient threshold values
#'
#' Errors if any value is:
#'   - not numeric or NA
#'   - outside `[0, 1]` (gradient is a fraction, not a percent)
#'   - cannot be represented exactly at basis-point precision
#'     (e.g. `0.05001` rounds to the same label as `0.05`)
#'   - duplicates another value's label after rounding
#'
#' Catches the silent failure mode where two distinct user-supplied
#' thresholds produce the same `gradient_NNNN` label and would
#' overwrite each other's barrier table.
#'
#' @param x Numeric vector of gradient thresholds (as fractions).
#' @param name Character. Argument name for error messages.
#' @return Invisible `x`. Errors on failure.
#' @noRd
.frs_validate_gradient_thresholds <- function(x, name = "thresholds") {
  if (!is.numeric(x)) {
    stop(sprintf("%s must be numeric", name), call. = FALSE)
  }
  if (length(x) == 0) {
    return(invisible(x))
  }
  if (any(is.na(x))) {
    stop(sprintf("%s contains NA values", name), call. = FALSE)
  }
  if (any(x < 0 | x > 1)) {
    bad <- x[x < 0 | x > 1]
    stop(sprintf(
      "%s values must be in [0, 1] (gradient as fraction, not percent). Got: %s",
      name, paste(bad, collapse = ", ")
    ), call. = FALSE)
  }

  # Precision check: must round-trip through 4-digit basis points
  rounded <- as.integer(round(x * 10000)) / 10000
  diffs <- abs(x - rounded)
  if (any(diffs > 1e-10)) {
    bad <- x[diffs > 1e-10]
    stop(sprintf(
      paste0(
        "%s values exceed basis-point precision (0.0001). ",
        "Each value must be representable as gradient_NNNN. Got: %s. ",
        "Round to 4 decimal places (e.g. 0.0549)."
      ),
      name, paste(bad, collapse = ", ")
    ), call. = FALSE)
  }

  # Label collision check: after rounding, no two values should map
  # to the same label. This is a defensive check — should be impossible
  # if precision check passed.
  labels_int <- as.integer(round(x * 10000))
  if (anyDuplicated(labels_int)) {
    dup_idx <- duplicated(labels_int) | duplicated(labels_int, fromLast = TRUE)
    bad <- unique(x[dup_idx])
    stop(sprintf(
      "%s values produce duplicate labels at basis-point precision: %s",
      name, paste(bad, collapse = ", ")
    ), call. = FALSE)
  }

  invisible(x)
}


#' Resolve waterbody type to FWA polygon table(s)
#'
#' Maps a single-character waterbody type code to the FWA polygon table(s)
#' that contain those features. `"L"` returns both natural lakes and
#' manmade waterbodies (reservoirs) — the FWA splits them by digitization
#' origin, not ecology.
#'
#' @param type Character. One of `"L"` (lakes + reservoirs), `"R"` (rivers),
#'   `"W"` (wetlands).
#' @return Character vector of schema-qualified table names.
#' @noRd
.frs_waterbody_tables <- function(type) {
  switch(type,
    "L" = c("whse_basemapping.fwa_lakes_poly",
            "whse_basemapping.fwa_manmade_waterbodies_poly"),
    "R" = "whse_basemapping.fwa_rivers_poly",
    "W" = "whse_basemapping.fwa_wetlands_poly",
    stop("Unknown waterbody_type: ", type))
}


#' Convert a single rule to a SQL AND predicate
#'
#' Translates one habitat rule (a list of predicates) into a
#' parenthesized SQL string joining the predicates with AND. When
#' `rule$thresholds` is `TRUE` (default) or unset, the species'
#' CSV-derived gradient/channel_width thresholds from `csv_thresholds`
#' are added to the AND chain. When `FALSE`, the rule stands alone
#' (the wetland-flow carve-out pattern).
#'
#' @param rule Named list with optional fields: `edge_types`,
#'   `edge_types_explicit`, `waterbody_type`, `lake_ha_min`,
#'   `wetland_ha_min`, `in_waterbody`, `thresholds`, `gradient`,
#'   `channel_width`, `mad`.
#'
#'   A `waterbody_type` rule's polygon area floor comes from the key of
#'   its type (see `.frs_rule_ha_min()`): `lake_ha_min` on `L`,
#'   `wetland_ha_min` on `W` (fresh#237).
#'
#'   `mad` is a `c(min, max)` mean annual discharge range (m3/s) that
#'   adds `s.mad_m3s BETWEEN min AND max`. It overrides an inherited
#'   `csv_thresholds$mad_m3s`, which is present only for watershed
#'   groups on the `mad` model (fresh#220). Segments with NULL `mad_m3s`
#'   (no discharge modelled) fail a `mad` rule.
#'
#'   `in_waterbody` is a logical that constrains the rule to segments
#'   inside or outside any waterbody polygon — `FALSE` adds
#'   `s.waterbody_key IS NULL` (the natural complement of the positive
#'   `waterbody_type` predicates; lets a stream-edge rule express "this
#'   classification only applies outside polygon footprints"); `TRUE`
#'   adds `s.waterbody_key IS NOT NULL`. Absent means no constraint
#'   (rule matches segments inside or outside polygons indifferently;
#'   pre-`in_waterbody` behaviour). Composes cleanly with
#'   `waterbody_type:` — the positive `waterbody_type` predicate already
#'   implies `IS NOT NULL`, so the two together are redundant rather
#'   than contradictory.
#'
#'   `near_river` is a mapping of `distance_max` (m) and one size key
#'   (`discharge_min`, `channel_width_min` or `stream_order_min`), or
#'   `FALSE`. The rule's effective pair (`.frs_rule_near_river()`: its
#'   own mapping, none on `FALSE`, else `csv_thresholds$near_river` when
#'   the rule inherits and has a size part, #263) relaxes the size test:
#'   the size parts (`channel_width`, `mad`, inherited or explicit)
#'   become `(<size> OR EXISTS (<near_river_table row of that measure,
#'   threshold and distance>))`. A rule with no size part gets the EXISTS
#'   alone only from its own mapping. The EXISTS reads only the key columns
#'   of `s`, never `s.mad_m3s` or `s.channel_width` (link's validator
#'   substitutes those two by pattern). Without a pair the size parts are appended last, cw before
#'   mad, joined with `" AND "`, exactly as before (#259).
#' @param csv_thresholds Named list with `gradient = c(min, max)`,
#'   `channel_width = c(min, max)` and/or `mad_m3s = c(min, max)`, and
#'   optionally `near_river`, the stage's inherited pair in stored form
#'   (`measure`, `threshold`, `distance_max`). Any may be NULL. [frs_habitat_predicates()] passes `channel_width` under
#'   the `cw` model and `mad_m3s` under the `mad` model; `mad_m3s =
#'   c(NA, NA)` marks a species without MAD thresholds and makes
#'   inheriting rules match nothing.
#' @param near_river_table Character or `NULL`. Schema-qualified table
#'   written by [frs_near_river()]. Required when the rule carries
#'   `near_river`.
#' @param near_river_lfid,near_river_extent Logical. Passed to
#'   [.frs_near_river_sql()]; see there for what each matches on.
#' @return Character. A parenthesized SQL predicate.
#'   Returns `"(TRUE)"` if the rule has no predicates and no
#'   thresholds to inherit (a wide-open rule).
#' @noRd
.frs_rule_to_sql <- function(rule, csv_thresholds = NULL,
                             near_river_table = NULL,
                             near_river_lfid = FALSE,
                             near_river_extent = FALSE) {
  parts <- character(0)

  # Use [[ ]] not $ to avoid partial matching: rule$edge_types
  # would match rule$edge_types_explicit because edge_types is a
  # prefix.
  inherit_thresholds <- .frs_rule_inherits(rule)

  if (!is.null(rule[["edge_types"]])) {
    et_categories <- rule[["edge_types"]]
    codes <- unlist(lapply(et_categories, function(et_category) {
      frs_edge_types(category = et_category)$edge_type
    }))
    if (length(codes) > 0) {
      parts <- c(parts, sprintf("s.edge_type IN (%s)",
        paste(codes, collapse = ", ")))
    }
  }

  if (!is.null(rule[["edge_types_explicit"]])) {
    codes <- as.integer(rule[["edge_types_explicit"]])
    parts <- c(parts, sprintf("s.edge_type IN (%s)",
      paste(codes, collapse = ", ")))
  }

  if (!is.null(rule[["in_waterbody"]])) {
    in_wb <- rule[["in_waterbody"]]
    if (!is.logical(in_wb) || length(in_wb) != 1L || is.na(in_wb)) {
      stop("rule[['in_waterbody']] must be a single TRUE or FALSE",
           call. = FALSE)
    }
    parts <- c(parts, if (in_wb) {
      "s.waterbody_key IS NOT NULL"
    } else {
      "s.waterbody_key IS NULL"
    })
  }

  if (!is.null(rule[["waterbody_type"]])) {
    wb_tables <- .frs_waterbody_tables(rule[["waterbody_type"]])
    ha_min <- .frs_rule_ha_min(rule)
    area_clause <- if (is.null(ha_min)) "" else
      sprintf(" WHERE area_ha >= %s", .frs_sql_num(ha_min))
    wb_sql <- paste(vapply(wb_tables, function(wt) {
      sprintf("SELECT waterbody_key FROM %s%s", wt, area_clause)
    }, character(1)), collapse = " UNION ALL ")
    parts <- c(parts, sprintf("s.waterbody_key IN (%s)", wb_sql))
  }

  # Gradient: rule-level override wins, then CSV inheritance fills gap.
  # A rule with gradient: [0, 9999] explicitly overrides the CSV value.
  # A rule without gradient inherits from CSV when thresholds: true.
  if (!is.null(rule[["gradient"]])) {
    g <- rule[["gradient"]]
    parts <- c(parts, sprintf(
      "s.gradient BETWEEN %s AND %s",
      .frs_sql_num(g[1]), .frs_sql_num(g[2])))
  } else if (inherit_thresholds && !is.null(csv_thresholds) &&
             !is.null(csv_thresholds$gradient)) {
    g <- csv_thresholds$gradient
    parts <- c(parts, sprintf(
      "s.gradient BETWEEN %s AND %s",
      .frs_sql_num(g[1]), .frs_sql_num(g[2])))
  }

  size_parts <- .frs_rule_size_parts(rule, csv_thresholds)

  # near_river relaxes the size test (#259): the rule's own mapping, or
  # the stage's pair from the thresholds CSV when the rule inherits and
  # has a size test (#263). Without one the size parts go last,
  # unchanged, so every existing rule compiles byte-identically.
  nr <- .frs_rule_near_river(rule, csv_thresholds, size_parts)
  if (is.null(nr)) {
    parts <- c(parts, size_parts)
  } else {
    near_sql <- .frs_near_river_sql(nr, near_river_table,
                                    lfid = near_river_lfid,
                                    extent = near_river_extent)
    parts <- c(parts, if (length(size_parts) == 0) near_sql else
      sprintf("(%s OR %s)", paste(size_parts, collapse = " AND "), near_sql))
  }

  if (length(parts) == 0) return("(TRUE)")
  paste0("(", paste(parts, collapse = " AND "), ")")
}


#' Does a rule inherit thresholds from the CSV?
#'
#' True unless the rule sets `thresholds: false` or is a lake or wetland
#' rule. Lake and wetland flow lines route through a polygon, so
#' gradient, channel width and discharge mean nothing on them; their
#' threshold is the polygon area floor (`lake_ha_min` /
#' `wetland_ha_min`). Rule-level explicit values still apply.
#'
#' @noRd
.frs_rule_inherits <- function(rule) {
  inherit <- is.null(rule[["thresholds"]]) || isTRUE(rule[["thresholds"]])
  wb_type <- rule[["waterbody_type"]]
  if (!is.null(wb_type) && wb_type %in% c("L", "W")) inherit <- FALSE
  inherit
}


#' A rule's size test, as SQL parts
#'
#' Channel width and then discharge, each the rule's own value or, when
#' the rule inherits, the CSV's. An inherited `mad_m3s = c(NA, NA)` (a
#' `mad` species with no MAD range) is `"FALSE"`.
#'
#' @return Character vector, empty when the rule has no size test.
#' @noRd
.frs_rule_size_parts <- function(rule, csv_thresholds = NULL) {
  size_parts <- character(0)
  inherit_thresholds <- .frs_rule_inherits(rule)
  # Channel width: same override-then-inherit pattern.
  if (!is.null(rule[["channel_width"]])) {
    cw <- rule[["channel_width"]]
    size_parts <- c(size_parts, sprintf(
      "s.channel_width BETWEEN %s AND %s",
      .frs_sql_num(cw[1]), .frs_sql_num(cw[2])))
  } else if (inherit_thresholds && !is.null(csv_thresholds) &&
             !is.null(csv_thresholds$channel_width)) {
    cw <- csv_thresholds$channel_width
    size_parts <- c(size_parts, sprintf(
      "s.channel_width BETWEEN %s AND %s",
      .frs_sql_num(cw[1]), .frs_sql_num(cw[2])))
  }

  # MAD: same override-then-inherit pattern. csv_thresholds only carries
  # mad_m3s under the per-WSG "mad" model (fresh#220). An NA range means
  # the species has no MAD thresholds: nothing qualifies (bcfishpass
  # parity — `mad > NULL` is never true).
  if (!is.null(rule[["mad"]])) {
    mad <- unlist(rule[["mad"]])
    size_parts <- c(size_parts, sprintf(
      "s.mad_m3s BETWEEN %s AND %s",
      .frs_sql_num(mad[1]), .frs_sql_num(mad[2])))
  } else if (inherit_thresholds && !is.null(csv_thresholds) &&
             !is.null(csv_thresholds$mad_m3s)) {
    mad <- csv_thresholds$mad_m3s
    size_parts <- c(size_parts, if (anyNA(mad)) "FALSE" else sprintf(
      "s.mad_m3s BETWEEN %s AND %s",
      .frs_sql_num(mad[1]), .frs_sql_num(mad[2])))
  }
  size_parts
}


#' A rule's effective near_river pair
#'
#' The rule's own mapping wins; `near_river: false` means none; otherwise
#' the stage's pair from the thresholds CSV (`csv_thresholds$near_river`,
#' already resolved for the size model), when the rule inherits
#' thresholds and has a size test (#263). A rule with no size test
#' inherits no pair: under `cw` that is a rule whose stage has no width
#' range, and a pair would make "near a river" its only size test,
#' tightening it. One function for the compiler and for the walk's pair
#' list (`.frs_near_river_specs()`), so the two cannot disagree.
#'
#' @param size_parts The rule's size parts (`.frs_rule_size_parts()`).
#' @return `NULL`, or a stored-form mapping (`measure`, `threshold`,
#'   `distance_max`).
#' @noRd
.frs_rule_near_river <- function(rule, csv_thresholds = NULL,
                                 size_parts = .frs_rule_size_parts(
                                   rule, csv_thresholds)) {
  nr <- rule[["near_river"]]
  if (isFALSE(nr)) return(NULL)
  if (!is.null(nr)) return(.frs_near_river_normalize(nr))
  inherited <- csv_thresholds[["near_river"]]
  if (is.null(inherited) || !.frs_rule_inherits(rule) ||
      length(size_parts) == 0) {
    return(NULL)
  }
  .frs_near_river_normalize(inherited)
}


#' SQL test for a rule's near_river condition
#'
#' An `EXISTS` against the table [frs_near_river()] writes: a row for
#' this segment from the walk of the rule's own `(measure, threshold,
#' distance_max)`, with `dist_m` within `distance_max`. Both numbers go
#' through `.frs_sql_num()`, the same formatter that writes them into
#' the table, so each equality compares one literal with itself.
#'
#' @param nr A near_river mapping, in rule-key or stored form
#'   (`.frs_near_river_normalize()`).
#' @param near_river_table Character or `NULL`.
#' @param lfid Logical. Whether the walk's table and the streams table both
#'   carry `linear_feature_id`, in which case the match keys on the parent
#'   segment too. A shared `near_river` table can hold another job's rows for
#'   other ground at a colliding `id_segment` once the delete stops removing
#'   whole groups, and without the parent a segment then passes `near_river`
#'   on a distance measured for a different segment (fresh#293). `FALSE`
#'   builds exactly the predicate fresh 0.53.0 built, so a caller that does
#'   not pass it is unaffected.
#' @param extent Logical. Whether both also carry the two route measures, in
#'   which case the match is on the extent instead of `id_segment`, as
#'   [.frs_key_match()]'s is.
#' @return Character SQL.
#' @noRd
.frs_near_river_sql <- function(nr, near_river_table, lfid = FALSE,
                                extent = FALSE) {
  nr <- .frs_near_river_normalize(nr)
  if (is.null(near_river_table)) {
    stop(paste0(
      "a rule carries near_river but near_river_table is NULL; ",
      "frs_habitat_classify() builds the table with frs_near_river() ",
      "and passes it"), call. = FALSE)
  }
  .frs_validate_identifier(near_river_table, "near_river_table")
  segment <- if (extent) {
    paste(sprintf("n.%s = s.%s", .frs_extent_cols(), .frs_extent_cols()),
          collapse = " AND ")
  } else {
    "n.id_segment = s.id_segment"
  }
  sprintf(paste0(
    "EXISTS (SELECT 1 FROM %s n WHERE %s ",
    "AND n.watershed_group_code = s.watershed_group_code ",
    "%sAND n.measure = %s AND n.threshold = %s AND n.distance_max = %s ",
    "AND n.dist_m <= %s)"),
    near_river_table, segment,
    if (lfid && !extent) {
      "AND n.linear_feature_id = s.linear_feature_id "
    } else {
      ""
    },
    .frs_quote_string(nr[["measure"]]),
    .frs_sql_num(nr[["threshold"]]),
    .frs_sql_num(nr[["distance_max"]]),
    .frs_sql_num(nr[["distance_max"]]))
}


#' Convert a list of rules to a SQL OR predicate
#'
#' Joins individual rule SQL predicates with OR and parenthesizes the
#' result. An empty rule list returns `"FALSE"` (no segments qualify).
#'
#' @param rules List of rule lists. Empty list → `"FALSE"`.
#' @param csv_thresholds Same as for [.frs_rule_to_sql()].
#' @param near_river_table Same as for [.frs_rule_to_sql()].
#' @param near_river_lfid,near_river_extent Same as for [.frs_rule_to_sql()].
#' @return Character. A parenthesized SQL predicate, or `"FALSE"`.
#' @noRd
.frs_rules_to_sql <- function(rules, csv_thresholds = NULL,
                              near_river_table = NULL,
                              near_river_lfid = FALSE,
                              near_river_extent = FALSE) {
  if (is.null(rules) || length(rules) == 0) {
    return("FALSE")
  }
  rule_sqls <- vapply(rules, .frs_rule_to_sql, character(1),
                      csv_thresholds = csv_thresholds,
                      near_river_table = near_river_table,
                      near_river_lfid = near_river_lfid,
                      near_river_extent = near_river_extent)
  paste0("(", paste(rule_sqls, collapse = " OR "), ")")
}


#' Polygon area floor of a waterbody-type rule
#'
#' Returns the area floor (ha) a `waterbody_type` rule declares, read
#' from the key of its type: `lake_ha_min` for `L`, `wetland_ha_min` for
#' `W`. The rules loader allows each key only on its type, so this is
#' the one place that pairs them (fresh#237). Every reader of the floor
#' (the main rule compiler, the lake / wetland bucket predicates, the
#' waterbody-connected spawning pass) goes through it.
#'
#' @param rule A single rule (named list), or `NULL`.
#' @return Numeric scalar, or `NULL` when the rule has no type with a
#'   floor (`R`, none), no floor under its type's key, or an `NA` floor.
#' @noRd
.frs_rule_ha_min <- function(rule) {
  keys <- c(L = "lake_ha_min", W = "wetland_ha_min")
  wt <- rule[["waterbody_type"]]
  if (!is.character(wt) || length(wt) != 1L || !wt %in% names(keys)) {
    return(NULL)
  }
  ha_min <- rule[[keys[[wt]]]]
  if (is.null(ha_min) || is.na(ha_min)) return(NULL)
  ha_min
}


#' Find a waterbody-type rule in a species' rear rules list
#'
#' Returns the first rear rule entry whose `waterbody_type` matches
#' `wb_code` (typically `"L"` for lakes or `"W"` for wetlands), or
#' `NULL` if the species has no such rule. Used by
#' [frs_habitat_classify()] to gate `lake_rearing` / `wetland_rearing`
#' flags on the rules-YAML declaration rather than classifying by
#' channel-width alone.
#'
#' @param rules The `rear:` rules list from a species' entry in the
#'   parsed rules YAML (e.g. `params_sp$rules$rear`).
#' @param wb_code Character. One of `"L"` (lake), `"W"` (wetland).
#' @return The matching rule (a named list) or `NULL` if none.
#' @noRd
.frs_find_waterbody_rule <- function(rules, wb_code) {
  if (is.null(rules) || length(rules) == 0) return(NULL)
  for (r in rules) {
    wt <- r[["waterbody_type"]]
    if (!is.null(wt) && identical(wt, wb_code)) return(r)
  }
  NULL
}


#' Add id_segment column to a working table
#'
#' Assigns a unique integer ID to every row. Uses `linear_feature_id`
#' as the starting value (so original FWA segments keep their ID),
#' then generates new IDs for any rows added later by
#' [frs_break_apply()].
#'
#' @param conn DBI connection.
#' @param table Schema-qualified table name.
#' @noRd
.frs_add_id_segment <- function(conn, table) {
  if (!inherits(conn, "DBIConnection")) return(invisible(NULL))
  .frs_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS id_segment integer", table))
  .frs_db_execute(conn, sprintf(
    "UPDATE %s SET id_segment = linear_feature_id
     WHERE id_segment IS NULL", table))
}


#' Add indexes to a working table based on available columns
#'
#' Checks which index-worthy columns exist and creates appropriate indexes.
#' Runs ANALYZE after indexing for up-to-date statistics.
#'
#' @param conn DBI connection.
#' @param table Schema-qualified table name.
#' @noRd
.frs_index_working <- function(conn, table) {
  .frs_validate_identifier(table, "table")

  # Skip indexing for non-DB connections (e.g. mock connections in tests)
  if (!inherits(conn, "DBIConnection")) return(invisible(NULL))

  # Get columns in this table
  parts <- strsplit(table, "\\.")[[1]]
  schema <- if (length(parts) == 2) parts[1] else "public"
  tbl <- parts[length(parts)]

  cols <- DBI::dbGetQuery(conn, sprintf(
    "SELECT column_name FROM information_schema.columns
     WHERE table_schema = %s AND table_name = %s",
    .frs_quote_string(schema), .frs_quote_string(tbl)
  ))$column_name

  # Build index statements based on available columns.
  # Uses IF NOT EXISTS so callers can index the same table multiple times

  # safely (e.g. frs_network_segment indexes, then frs_habitat_classify
  # re-indexes the same inputs).
  idx <- character(0)

  if ("blue_line_key" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_blk_idx ON %s (blue_line_key)",
      tbl, table))
  }
  if (all(c("blue_line_key", "downstream_route_measure") %in% cols)) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_blk_drm_idx ON %s (blue_line_key, downstream_route_measure)",
      tbl, table))
  }

  if ("wscode_ltree" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_wscode_gist_idx ON %s USING gist (wscode_ltree)",
      tbl, table))
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_wscode_btree_idx ON %s USING btree (wscode_ltree)",
      tbl, table))
  }
  if ("localcode_ltree" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_localcode_gist_idx ON %s USING gist (localcode_ltree)",
      tbl, table))
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_localcode_btree_idx ON %s USING btree (localcode_ltree)",
      tbl, table))
  }
  if ("linear_feature_id" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_lfid_idx ON %s (linear_feature_id)",
      tbl, table))
  }
  if ("watershed_group_code" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_wsg_idx ON %s (watershed_group_code)",
      tbl, table))
  }
  if ("label" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_label_idx ON %s (label)",
      tbl, table))
    if ("blue_line_key" %in% cols) {
      idx <- c(idx, sprintf(
        "CREATE INDEX IF NOT EXISTS %s_label_blk_idx ON %s (label, blue_line_key)",
        tbl, table))
    }
  }
  if ("id_segment" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_id_segment_idx ON %s (id_segment)",
      tbl, table))
  }
  if ("species_code" %in% cols) {
    idx <- c(idx, sprintf(
      "CREATE INDEX IF NOT EXISTS %s_species_code_idx ON %s (species_code)",
      tbl, table))
  }

  for (sql in idx) {
    .frs_db_execute(conn, sql)
  }

  .frs_db_execute(conn, sprintf("ANALYZE %s", table))
}


#' Build a SQL WHERE clause from common filter parameters
#'
#' @param watershed_group_code Character or NULL.
#' @param blue_line_key Integer or NULL.
#' @param bbox Numeric length-4 or NULL (xmin, ymin, xmax, ymax in EPSG:3005).
#'   Envelope overlap (`&&`), not intersection.
#' @param aoi AOI specification passed to `.frs_resolve_aoi()`, or NULL.
#' @param conn A DBI connection, passed to `.frs_resolve_aoi()`.
#' @param extra Character vector of additional SQL predicates.
#'
#' @return Character string starting with " WHERE ..." or empty string.
#' @noRd
.frs_build_where <- function(
    watershed_group_code = NULL,
    blue_line_key = NULL,
    bbox = NULL,
    extra = NULL,
    aoi = NULL,
    conn = NULL
) {
  clauses <- character(0)

  if (!is.null(watershed_group_code)) {
    clauses <- c(
      clauses,
      paste0("watershed_group_code = ", .frs_quote_string(watershed_group_code))
    )
  }

  if (!is.null(blue_line_key)) {
    clauses <- c(clauses, paste0("blue_line_key = ", as.integer(blue_line_key)))
  }

  if (!is.null(bbox)) {
    stopifnot(length(bbox) == 4)
    clauses <- c(
      clauses,
      sprintf(
        "geom && ST_MakeEnvelope(%s, %s, %s, %s, 3005)",
        bbox[1], bbox[2], bbox[3], bbox[4]
      )
    )
  }

  aoi_pred <- .frs_resolve_aoi(aoi, conn = conn)
  if (nzchar(aoi_pred)) {
    clauses <- c(clauses, aoi_pred)
  }

  if (!is.null(extra)) {
    clauses <- c(clauses, extra)
  }

  if (length(clauses) == 0) return("")

  paste0(" WHERE ", paste(clauses, collapse = " AND "))
}


#' Build a fetch SELECT list, optionally simplifying the geometry
#'
#' With `simplify_m`, the `geom_col` entry of `cols` becomes
#' `ST_SimplifyPreserveTopology(geom, simplify_m) AS geom`, wrapped in
#' `ST_Normalize()` when `normalize = TRUE`. `ST_Normalize()` puts rings,
#' parts and each ring's start vertex in a canonical order, so equal polygons
#' serialise equally. It also reverses a line whose first vertex sorts after
#' its last, so line layers pass `normalize = FALSE` to keep their digitized
#' direction. Both functions drop M (measured, PostGIS 3.5 / GEOS 3.9).
#'
#' @param cols Character vector of column names.
#' @param simplify_m Numeric tolerance in metres, or NULL for no simplifying.
#' @param normalize Logical. Wrap the simplified geometry in `ST_Normalize()`.
#' @param geom_col Character. Name of the geometry column in `cols`.
#' @return Character. Comma-separated SELECT list.
#' @noRd
.frs_geom_select <- function(cols, simplify_m = NULL, normalize = TRUE,
                             geom_col = "geom") {
  if (is.null(simplify_m)) return(paste(cols, collapse = ", "))
  .frs_validate_simplify_m(simplify_m)
  if (!geom_col %in% cols) {
    stop(sprintf("simplify_m needs the geometry column '%s' in cols",
                 geom_col), call. = FALSE)
  }
  expr <- sprintf("ST_SimplifyPreserveTopology(%s, %s)", geom_col,
                  .frs_sql_exact(simplify_m, "simplify_m"))
  if (normalize) expr <- sprintf("ST_Normalize(%s)", expr)
  cols[cols == geom_col] <- paste(expr, "AS", geom_col)
  paste(cols, collapse = ", ")
}


#' Format a number as SQL text that reads back as the same double
#'
#' `%.17g` round-trips any finite double, so the text sent is the value
#' given. `.frs_sql_num()` keeps 10 significant digits, which is fine for a
#' rule threshold but not for a value compared exactly against stored data:
#' an FWA measure such as 2415.57257727526 rounds to 2415.572577, below the
#' segment that starts there (fresh#286). `as.double()` first, so a
#' `bit64::integer64` is converted rather than formatted from its raw bits.
#'
#' @param x Numeric scalar, finite.
#' @param label Character. Name used in the error message.
#' @return Character string.
#' @noRd
.frs_sql_exact <- function(x, label = "value") {
  if (!is.numeric(x) || length(x) != 1 || !is.finite(as.double(x))) {
    stop(sprintf("%s must be a single finite number", label), call. = FALSE)
  }
  sprintf("%.17g", as.double(x))
}


#' Validate a simplification tolerance
#'
#' @param simplify_m Value to check: a single finite number greater than 0.
#' @return `simplify_m` invisibly.
#' @noRd
.frs_validate_simplify_m <- function(simplify_m) {
  if (!is.numeric(simplify_m) || length(simplify_m) != 1 ||
      !is.finite(simplify_m) || simplify_m <= 0) {
    stop("simplify_m must be a single positive number (metres) or NULL",
         call. = FALSE)
  }
  invisible(simplify_m)
}


#' Build an ORDER BY clause
#'
#' Fetch queries end on the table's unique key so rows come back in the same
#' order on every run; PostgreSQL fixes no order unless the query does.
#'
#' @param order_by Character vector of column names, or NULL for no clause.
#'   Several columns order a table whose key spans them (a segmented table
#'   repeats `linear_feature_id`).
#' @return Character string starting with " ORDER BY ..." or empty string.
#' @noRd
.frs_order_by <- function(order_by) {
  if (is.null(order_by)) return("")
  if (!is.character(order_by) || length(order_by) == 0 ||
      anyNA(order_by) || any(order_by == "*")) {
    stop("order_by must be column names or NULL", call. = FALSE)
  }
  for (col in order_by) .frs_validate_identifier(col, "order_by")
  paste0(" ORDER BY ", paste(order_by, collapse = ", "))
}


#' Stream filtering guards to exclude invalid FWA segments
#'
#' Returns SQL predicates that filter out placeholder streams (999 wscode)
#' and unmapped tributaries (NULL localcode). These are no-ops in network
#' traversal (fwa_upstream/fwa_downstream never return them) but matter
#' for direct table queries (frs_stream_fetch, frs_point_snap KNN).
#'
#' Subsurface flow (edge_type 1425 — underground conduits) and network
#' connectors (edge_type 1410 — wetland connectivity) are NOT filtered by
#' default because these are real network connectivity. Use
#' [.frs_snap_guards()] for snap-specific filtering that excludes
#' subsurface segments (1425 only by default).
#'
#' @param alias Character. Table alias prefix. Default `"s"`.
#' @param wscode_col Character. Watershed code column name. Default
#'   `"wscode_ltree"`.
#' @param localcode_col Character. Local code column name. Default
#'   `"localcode_ltree"`.
#' @return Character vector of SQL predicates.
#' @noRd
.frs_stream_guards <- function(alias = "s", wscode_col = "wscode_ltree",
                               localcode_col = "localcode_ltree") {
  prefix <- if (nzchar(alias)) paste0(alias, ".") else ""
  c(
    paste0(prefix, localcode_col, " IS NOT NULL"),
    paste0("NOT ", prefix, wscode_col, " <@ '999'")
  )
}


#' Snap-specific filtering guards
#'
#' Like [.frs_stream_guards()] but also excludes subsurface flow
#' (edge_type 1425 — underground conduits). Used by the KNN snap
#' path where snapping to a culvert is not useful.
#'
#' Note: edge_type 1410 (network connector) is NOT excluded — these are
#' real wetland connectivity (204K segments in wetlands). See
#' NewGraphEnvironment/bcfishpass#8 for discussion.
#'
#' @inheritParams .frs_stream_guards
#' @param exclude_edge_types Integer vector or `NULL`. Edge types to exclude
#'   from snap candidates. Default `1425` (subsurface flow). Set to `NULL`
#'   to snap to all edge types.
#' @return Character vector of SQL predicates.
#' @noRd
.frs_snap_guards <- function(alias = "s", wscode_col = "wscode_ltree",
                             localcode_col = "localcode_ltree",
                             exclude_edge_types = 1425L) {
  guards <- .frs_stream_guards(alias, wscode_col, localcode_col)

  if (!is.null(exclude_edge_types) && length(exclude_edge_types) > 0) {
    prefix <- if (nzchar(alias)) paste0(alias, ".") else ""
    codes <- paste(as.integer(exclude_edge_types), collapse = ", ")
    guards <- c(guards, paste0(prefix, "edge_type NOT IN (", codes, ")"))
  }

  guards
}


#' Check if table is the FWA base stream network table
#' @noRd
.is_fwa_stream_table <- function(table) {
  grepl("fwa_stream_networks_sp", tolower(table))
}


#' Check if a DB connection to fwapg is available
#'
#' Attempts to connect and run a trivial query. Returns `TRUE` on success,
#' `FALSE` on any failure. Used by integration tests to skip gracefully
#' when no tunnel/DB is available.
#'
#' @return Logical scalar.
#' @noRd
.frs_db_available <- function() {
  tryCatch({
    conn <- frs_db_conn()
    on.exit(DBI::dbDisconnect(conn))
    DBI::dbGetQuery(conn, "SELECT 1")
    TRUE
  }, error = function(e) FALSE)
}


#' Resolve an AOI specification to a SQL WHERE predicate
#'
#' Normalizes any AOI input into a SQL predicate string that can be appended
#' to a WHERE clause. Handles sf polygons, table+id lookups, character
#' shortcuts (via partition options), blk+measure watershed delineation,
#' and NULL (no filter).
#'
#' @param aoi AOI specification. One of:
#'   - `NULL` — no spatial filter
#'   - Character vector — shortcut for partition table lookup using
#'     `getOption("fresh.partition_table")` and
#'     `getOption("fresh.partition_col")`
#'   - `sf`/`sfc` polygon — spatial intersection
#'   - Named list with `table` and `id` (and optionally `id_col`) — lookup
#'     polygon from a pg table
#'   - Named list with `blk` and `measure` — delineate watershed via
#'     `fwa_watershedatmeasure()`
#' @param conn A [DBI::DBIConnection-class] object. Required for sf upload,
#'   table lookup, and blk+measure delineation. Not needed for character
#'   or NULL inputs.
#' @param geom_col Character. Name of the geometry column in the target
#'   table. Default `"geom"`.
#' @param alias Character. Table alias prefix for the predicate. Default
#'   `""` (no prefix).
#'
#' @return Character scalar. A SQL predicate (without leading WHERE/AND),
#'   or empty string `""` for NULL aoi.
#' @noRd
.frs_resolve_aoi <- function(aoi, conn = NULL, geom_col = "geom",
                             alias = "") {
  if (is.null(aoi)) return("")

  prefix <- if (nzchar(alias)) paste0(alias, ".") else ""

  # Character vector — partition table shortcut

  if (is.character(aoi)) {
    tbl <- getOption("fresh.partition_table",
                     "whse_basemapping.fwa_watershed_groups_poly")
    col <- getOption("fresh.partition_col", "watershed_group_code")
    .frs_validate_identifier(tbl, "partition table")
    .frs_validate_identifier(col, "partition column")
    quoted <- paste(vapply(aoi, .frs_quote_string, character(1)),
                    collapse = ", ")
    return(sprintf(
      "%s%s && (SELECT ST_Union(geom) FROM %s WHERE %s IN (%s))",
      prefix, geom_col, tbl, col, quoted
    ))
  }

  # sf/sfc polygon — spatial intersection
  if (inherits(aoi, c("sf", "sfc"))) {
    # Transform to BC Albers (3005) to match DB geometry
    aoi_3005 <- sf::st_transform(aoi, 3005)
    # digits = 15: st_as_text() otherwise rounds to getOption("digits"),
    # which at the default 7 puts BC Albers x on whole metres (fresh#286)
    wkt <- sf::st_as_text(sf::st_union(sf::st_geometry(aoi_3005)),
                          digits = 15)
    return(sprintf(
      "ST_Intersects(%s%s, ST_GeomFromText('%s', 3005))",
      prefix, geom_col, wkt
    ))
  }

  # Named list — table+id lookup or blk+measure delineation
  if (is.list(aoi)) {
    # blk + measure → watershed delineation
    if (!is.null(aoi$blk) && !is.null(aoi$measure)) {
      return(sprintf(
        "ST_Intersects(%s%s, (SELECT ST_Union(geom) FROM %s))",
        prefix, geom_col,
        .frs_watershedatmeasure_sql(aoi$blk, as.numeric(aoi$measure))
      ))
    }

    # table + id → polygon lookup
    if (!is.null(aoi$table) && !is.null(aoi$id)) {
      .frs_validate_identifier(aoi$table, "AOI table")
      id_col <- if (!is.null(aoi$id_col)) aoi$id_col else "id"
      .frs_validate_identifier(id_col, "AOI id column")
      id_val <- if (is.character(aoi$id)) {
        .frs_quote_string(aoi$id)
      } else {
        as.character(aoi$id)
      }
      return(sprintf(
        "ST_Intersects(%s%s, (SELECT ST_Union(geom) FROM %s WHERE %s = %s))",
        prefix, geom_col, aoi$table, id_col, id_val
      ))
    }

    stop("list aoi must have 'blk'+'measure' or 'table'+'id'", call. = FALSE)
  }

  stop(
    sprintf("aoi must be NULL, character, sf, or list. Got: %s", class(aoi)[1]),
    call. = FALSE
  )
}


#' Execute a DDL/DML statement (CREATE, UPDATE, INSERT, DROP, ALTER)
#'
#' Complement to [frs_db_query()] which only handles SELECT via
#' [sf::st_read()]. This wraps [DBI::dbExecute()] for write operations.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param sql Character. SQL statement to execute.
#' @return The number of rows affected (invisibly).
#' @noRd
.frs_db_execute <- function(conn, sql) {
  DBI::dbExecute(conn, sql)
}


#' Write a data frame to a uniquely named temporary table
#'
#' Temporary tables live for the session of `conn`, so each mirai worker
#' gets its own. They do not survive a pooler that hands each statement
#' a different backend (pgbouncer transaction pooling). The caller drops
#' the table when done.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param df A plain data frame (no geometry column).
#' @return Character. The temporary table name.
#' @noRd
.frs_db_write_temp <- function(conn, df) {
  # tempfile() draws its suffix without touching the R RNG
  name <- gsub("[^a-z0-9_]", "", basename(tempfile("frs_tmp_")))
  DBI::dbWriteTable(conn, name, df, temporary = TRUE)
  name
}


#' Get column names for a schema-qualified table
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. Schema-qualified table name.
#' @param exclude_generated Logical. If `TRUE`, exclude PostgreSQL
#'   `GENERATED ALWAYS` columns. Default `FALSE`.
#' @return Character vector of column names.
#' @noRd
.frs_table_columns <- function(conn, table, exclude_generated = FALSE) {
  tbl_parts <- strsplit(table, "\\.")[[1]]
  tbl_schema <- if (length(tbl_parts) == 2) tbl_parts[1] else "public"
  tbl_name <- tbl_parts[length(tbl_parts)]
  gen_filter <- if (exclude_generated) " AND is_generated = 'NEVER'" else ""
  sql <- sprintf(
    "SELECT column_name FROM information_schema.columns
     WHERE table_schema = '%s' AND table_name = '%s'%s
     ORDER BY ordinal_position",
    tbl_schema, tbl_name, gen_filter
  )
  DBI::dbGetQuery(conn, sql)$column_name
}


#' Align a persist target's columns with its source before INSERT
#'
#' Persisted tables (e.g. `to_streams` in [frs_habitat()]) are created once
#' with `CREATE TABLE IF NOT EXISTS ... AS SELECT * ... LIMIT 0` and then
#' appended to per run. When the source gains a column (e.g. `mad_m3s`,
#' fresh#114), a positional `INSERT ... SELECT *` into a target built by an
#' older run fails — after the partition DELETE has already run. This adds
#' any source columns the target lacks (same type) and reports the columns,
#' for use as an explicit `INSERT (cols) SELECT cols` list.
#' Errors if a column both tables share has a different type.
#'
#' A pasted string alone cannot answer the two questions
#' [.frs_persist_streams()] has to ask before it deletes anything: whether a
#' key column is present on each side, and whether it was one this call just
#' added (in which case the target's pre-existing rows hold NULL for it, and a
#' delete keyed on it matches none of them — fresh#282, same family as #225).
#' So the return is a list.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified persist target (must exist).
#' @param from Character. Schema-qualified source table.
#' @return List with `cols_sql` (the source column names, quoted and
#'   comma-joined, ready to splice into SQL), `cols_from`, `cols_to` (the
#'   target's columns *after* alignment) and `cols_added` (those this call
#'   added to the target), each an unquoted character vector.
#' @noRd
.frs_persist_columns <- function(conn, to, from) {
  .frs_validate_identifier(to, "persist target")
  .frs_validate_identifier(from, "persist source")
  col_types <- function(tbl) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT a.attname AS col,
              format_type(a.atttypid, a.atttypmod) AS type
       FROM pg_attribute a
       WHERE a.attrelid = %s::regclass
         AND a.attnum > 0 AND NOT a.attisdropped
       ORDER BY a.attnum", .frs_quote_string(tbl)))
  }
  cols_from <- col_types(from)
  types_to <- col_types(to)
  # A shared column with a different type would be silently cast by the
  # INSERT (e.g. double into text) — fail before any ALTER or DELETE.
  shared <- merge(cols_from, types_to, by = "col",
                  suffixes = c("_from", "_to"))
  bad <- shared[shared$type_from != shared$type_to, , drop = FALSE]
  if (nrow(bad) > 0) {
    stop(sprintf(
      "%s column type differs from %s: %s. Drop or migrate %s and re-run.",
      to, from,
      paste0(bad$col, " (", bad$type_to, " vs ", bad$type_from, ")",
             collapse = ", "),
      to), call. = FALSE)
  }
  cols_to <- types_to$col
  cols_missing <- cols_from[!cols_from$col %in% cols_to, , drop = FALSE]
  for (i in seq_len(nrow(cols_missing))) {
    .frs_db_execute(conn, sprintf(
      "ALTER TABLE %s ADD COLUMN IF NOT EXISTS %s %s",
      to, DBI::dbQuoteIdentifier(conn, cols_missing$col[i]),
      cols_missing$type[i]))
  }
  list(
    cols_sql = paste(DBI::dbQuoteIdentifier(conn, cols_from$col),
                     collapse = ", "),
    cols_from = cols_from$col,
    cols_to = union(cols_to, cols_missing$col),
    cols_added = cols_missing$col
  )
}


#' Does one table name denote the same relation as another
#'
#' [.frs_validate_identifier()] admits only `[A-Za-z_][A-Za-z0-9_.]*`, so a
#' name carries no quoting or whitespace and Postgres folds it to lower case,
#' which makes a case-insensitive string comparison exact for two
#' *schema-qualified* names.
#'
#' It is a pre-filter, not the whole test: an unqualified name resolves through
#' the connection's `search_path`, so `streams_bulk` and `working.streams_bulk`
#' can be one relation and compare unequal here. The exact test needs the
#' database, and [.frs_persist_streams()] makes it once both tables exist, by
#' comparing their `regclass`. This one runs in [.frs_persist_delete_sql()],
#' which is a pure string builder with no connection so that the delete-key
#' proof runs on CI.
#'
#' @param a,b Character. Schema-qualified table names.
#' @return Logical scalar.
#' @noRd
.frs_same_relation <- function(a, b) {
  identical(tolower(a), tolower(b))
}


#' Which watershed group a job owns outright
#'
#' [.frs_persist_delete_key()] keys a delete on `watershed_group_code` only
#' where the job holds every row of that group, because the delete removes the
#' whole group and the insert after it writes back what the job segmented.
#' `frs_habitat()` accepts `wsg` **and** `aoi` together, and then the job holds
#' a subset: a character `aoi` is ANDed into the group filter, and an `sf` or
#' list `aoi` replaces the group predicate altogether, so the working table can
#' even span groups. Both are subset jobs and key on the parent segment like
#' any other custom AOI.
#'
#' @param wsg Character scalar. The watershed group the job is for.
#' @param aoi The call's `aoi` argument, or `NULL`.
#' @return `wsg` when the job covers the whole group, otherwise `NULL`.
#' @noRd
.frs_partition_wsg <- function(wsg, aoi) {
  if (is.null(aoi)) wsg else NULL
}


#' Choose the partition-overwrite delete key for a persist target
#'
#' The single place the key is decided. [.frs_persist_delete_sql()] builds the
#' statement from what this returns and [.frs_persist_streams()] checks its
#' added-column guard against it, so the two cannot disagree about which column
#' the delete is keyed on.
#'
#' Three keys, by what the tables carry:
#'
#' * **Watershed group**, when `wsg_code` is given. Deleting the group and
#'   reinserting is a clean replace only where the job segmented the whole
#'   group, so the caller passes `wsg_code` for exactly that case:
#'   [.frs_partition_wsg()] is what decides it, and `frs_habitat()` passes
#'   `NULL` whenever an `aoi` narrows a watershed-group job to a subset of it.
#'   Refused where the target carries `linear_feature_id` and the source does
#'   not, since the job's rows would have no parent segment (fresh#353). An
#'   append to a habitat table asks here too.
#' * **Parent segment** (`linear_feature_id`), for a custom AOI. Every
#'   `.frs_resolve_aoi()` arm is a row predicate, so an AOI selects whole FWA
#'   segments and never truncates one at its boundary: a job holds all of the
#'   ground each segment it touches covers, subdivided by [frs_break_apply()]
#'   but not cut short. Deleting the target's rows for those segments is
#'   therefore a complete replace, and it clears sub-segments an earlier run
#'   broke at other measures as well. No `linear_feature_id` spans a watershed
#'   group (0, measured province-wide), so it can never reach another group's
#'   rows.
#' * **`id_segment`**, only when neither table carries `linear_feature_id` — a
#'   network that is not the Freshwater Atlas, where `id_segment` is the only
#'   identity there is.
#'
#' `id_segment` alone is **not** a fallback for an FWA table. It is unique only
#' within a watershed group on a persisted table (fresh#218), and on a table
#' built by current code a job's derived ids collide with real same-group
#' `linear_feature_id`s (81 of 275 on a measured 464-row AOI), so keying on it
#' deletes rows the job will not put back. That is fresh#282.
#'
#' @param to Character. Schema-qualified persist target.
#' @param from Character. Schema-qualified source table.
#' @param wsg_code Character or `NULL`. Watershed group being written.
#' @param cols_to,cols_from Character vectors of column names.
#' @return Character scalar: the column name to key the delete on.
#' @noRd
.frs_persist_delete_key <- function(to, from, wsg_code, cols_to, cols_from) {
  in_to <- "linear_feature_id" %in% cols_to
  in_from <- "linear_feature_id" %in% cols_from
  if (!is.null(wsg_code)) {
    # Both sides, as the linear_feature_id branch below does and for the same
    # reason: the delete reads the column on the target and the insert writes
    # it from the source, so one side carrying it is not enough. Not reachable
    # through frs_habitat() today, whose working table always has it; this is
    # the helper's contract, which has other callers ahead of it.
    lacking <- c(to, from)[!c("watershed_group_code" %in% cols_to,
                              "watershed_group_code" %in% cols_from)]
    if (length(lacking) > 0) {
      stop(sprintf(
        "%s has no watershed_group_code column, so a watershed-group job
         cannot scope its delete. Drop or migrate %s and re-run.",
        paste(lacking, collapse = " and "),
        paste(lacking, collapse = " and ")), call. = FALSE)
    }
    # One way only: the insert names the source's columns, so a parent segment
    # the target has and the source lacks would be written as NULL, by an
    # append as by an overwrite. The other way nothing the target holds is
    # lost: the habitat and streams writers add the column before they ask,
    # and the near_river writer refuses the pair in its own check.
    if (in_to && !in_from) {
      stop(sprintf(
        "%s has no linear_feature_id column and %s does, so the group's rows
         would be written with no parent segment. Write from a table that
         carries the column, or to another table than %s.", from, to, to),
        call. = FALSE)
    }
    return("watershed_group_code")
  }

  # One side only is a mismatch, not a reason to fall back: the fallback key is
  # the one fresh#282 showed to be wrong, so say so instead of silently using
  # it. CLAUDE.md names a workaround as the signal to build a function.
  if (in_to != in_from) {
    lacking <- if (in_to) from else to
    stop(sprintf(
      "%s carries linear_feature_id and %s does not, so a custom-AOI delete
       has no key both tables share. Drop or migrate %s and re-run.",
      if (in_to) to else from, lacking, lacking), call. = FALSE)
  }
  if (in_to) return("linear_feature_id")

  # Neither carries it — not an FWA network. id_segment is the only identity.
  if (!("id_segment" %in% cols_to && "id_segment" %in% cols_from)) {
    stop(sprintf(
      "neither %s nor %s carries linear_feature_id, and id_segment is missing
       from at least one of them, so there is no key to delete on.", to, from),
      call. = FALSE)
  }
  "id_segment"
}


#' Refuse a target holding rows the partition delete can never address
#'
#' A row whose key is NULL is matched by no partition delete, so it survives
#' every run while the job's own rows are replaced beside it. Same shape as
#' fresh#225. Ask the target for that condition directly, on every call: the
#' obvious predicate -- "this call added the key column" -- is a proxy for it,
#' and a one-shot one, because the `ALTER` has already run by the time we get
#' here. A re-run after the error would find the column present, nothing newly
#' added, and proceed to exactly the outcome the guard exists to prevent
#' (measured: run 1 errors, run 2 writes the duplicate and every later run
#' leaves it there).
#'
#' One function of its own because four writers need it --
#' [.frs_persist_streams()], [frs_habitat_classify()], [frs_near_river()]
#' (fresh#293) and [.frs_persist_barriers()] (fresh#294) -- and two readers of
#' one rule drifting is what fresh#237 was. For the first three, `key` is
#' passed in from [.frs_persist_delete_key()], the chooser the statement itself
#' was built from, so the guard cannot end up checking a different column than
#' the delete uses. Barriers have one key, `linear_feature_id`, always.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified target the delete runs against.
#' @param key Character scalar. The column the delete is keyed on.
#' @param cols_added Character vector of columns this call added to `to`;
#'   used only to word the message.
#' @param staged Logical. Offer the staged backfill (re-run every group with
#'   `wsg` and no `aoi`). Only a target a whole-group run deletes by group can
#'   be backfilled that way; a barriers table is keyed by `linear_feature_id`
#'   on every run, so following that advice would loop on this same refusal.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_null_key_guard <- function(conn, to, key, cols_added = character(),
                                staged = TRUE) {
  .frs_validate_identifier(to, "persist target")
  n_null <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s WHERE %s IS NULL",
    to, DBI::dbQuoteIdentifier(conn, key)))$n
  if (length(n_null) == 1 && !is.na(n_null) && n_null > 0) {
    why <- if (key %in% cols_added) {
      sprintf("%s was missing %s, which has just been added, so", to, key)
    } else {
      sprintf("%s holds rows with no %s, so", to, key)
    }
    # The staged-migration escape only works for a key a whole-group run does
    # not itself delete on. Where the NULL column IS watershed_group_code,
    # every wsg run meets this same guard, so offering that route would send
    # the reader in a circle.
    staged <- if (!isTRUE(staged) || identical(key, "watershed_group_code")) {
      ""
    } else {
      sprintf(" If %s is part-way through gaining the column, finish it --
         re-run every watershed group with wsg and no aoi, which backfills
         each group in turn.", to)
    }
    stop(sprintf(
      "%s %d row(s) hold NULL for it and the partition delete would match
       none of them -- they would survive this run and every later one. The
       check is over the whole of %s, not just this run's partition, because a
       row with no %s is one no run can ever address.%s Backfill %s in %s, or
       drop %s and re-run.",
      why, n_null, to, key, staged, key, to, to), call. = FALSE)
  }
  invisible(NULL)
}


#' The unique key fresh enforces on a table it writes
#'
#' One chooser for all three writers -- [.frs_habitat_target()],
#' `.frs_near_river_table()` and [.frs_persist_streams()] -- as
#' [.frs_persist_delete_key()] is one chooser for the delete key (fresh#322).
#' Three copies of one rule drifting is what the earlier keying defects were.
#'
#' The key is the parent segment and `id_segment`, plus the table's own extra
#' columns (`species_code` on a habitat table; `measure`, `threshold` and
#' `distance_max` on a `near_river` table). It rests on one property of the
#' writers: within one parent segment and one value of the extra columns,
#' every row of a table comes from one job, because a custom-AOI overwrite
#' deletes by `linear_feature_id` scoped to exactly those columns (the
#' species, or the `near_river` pairs, it writes) and a whole-group overwrite
#' deletes the group. Two jobs' rows can share a parent under different
#' species, so the extra columns are part of the key, not decoration. `(id_segment,
#' watershed_group_code)`, the pair fresh#218 proposed, is not that key on a
#' table that carries the parent: two jobs' rows can share a group, and one
#' job's derived `id_segment` can equal the other's base `linear_feature_id`
#' (research/id_segment_identity.md). A network with no `linear_feature_id`
#' has no parent to key on, and the pair is the identity there is.
#'
#' Pure, with no connection, so its proof runs on CI.
#'
#' @param cols Character vector. The table's column names.
#' @param extra Character vector. The table's extra key columns.
#' @return Character vector of key column names.
#' @noRd
.frs_unique_key_cols <- function(cols, extra = character()) {
  base <- if ("linear_feature_id" %in% cols) {
    c("linear_feature_id", "id_segment")
  } else {
    c("id_segment", "watershed_group_code")
  }
  c(base, extra)
}


#' Every unique key fresh enforces on a table it writes
#'
#' The key on the id, and where the table carries the extent, a key on that
#' (fresh#322). Neither stands in for the other. The id key refuses a second
#' append of one job's ground even where the ground was cut elsewhere between
#' the two; the extent key refuses one stretch of stream held twice under two
#' ids, which the id key admits, and is the index the matches on the extent
#' use.
#'
#' @inheritParams .frs_unique_key_cols
#' @return List of character vectors, the id key first.
#' @noRd
.frs_unique_keys <- function(cols, extra = character()) {
  keys <- list(.frs_unique_key_cols(cols, extra))
  if (all(.frs_extent_cols() %in% cols)) {
    keys <- c(keys, list(c(.frs_extent_cols(), extra)))
  }
  keys
}


#' Unique indexes and primary keys of a table, by their columns
#'
#' Read from `pg_index`, never by name: an index name is truncated at 63
#' bytes, so two tables can share one, and a table may carry its owner's key
#' under any name. Only an index that constrains every row counts: valid,
#' with no predicate and no expression column. A column an index only
#' `INCLUDE`s is not part of what it keeps unique, so it is left out.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Table name.
#' @return List of character vectors, one per unique index.
#' @noRd
.frs_unique_indexes <- function(conn, to) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT array_to_string(ARRAY(
       SELECT a.attname FROM unnest(i.indkey) WITH ORDINALITY k(attnum, ord)
       JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
       WHERE k.ord <= i.indnkeyatts
       ORDER BY k.ord), ',') AS cols
     FROM pg_index i
     WHERE i.indrelid = to_regclass(%s)
       AND (i.indisunique OR i.indisprimary) AND i.indisvalid
       AND i.indpred IS NULL AND i.indexprs IS NULL",
    .frs_quote_string(to)))
  strsplit(as.character(d$cols), ",", fixed = TRUE)
}


#' Ensure a table fresh writes carries its unique keys, refusing duplicates
#'
#' Called by each writer before its overwrite transaction opens, and by
#' [frs_habitat()]'s job bodies on an existing `to_streams` before they
#' classify, so a refusal comes before the job has rewritten anything
#' (fresh#322). In this order:
#'
#' 1. A connection that is not a `DBIConnection` (the mocks the unit tests
#'    use) has no table to look at: return.
#' 2. A unique index or primary key on the table whose columns are not one of
#'    its keys here ([.frs_unique_keys()]): return, with no DDL. Its owner
#'    made it -- link's persist tables carry a primary key on `(id_segment,
#'    watershed_group_code)` -- and a table constrained by its owner keeps
#'    that owner's key alone (#322, gate decision 3). One on the same columns
#'    as a key here is that key, whoever made it.
#' 3. Leave out each key the table already has, and each naming a column it
#'    lacks (one a later `ALTER` adds). A table keyed by an earlier release
#'    keeps that index and gains the other. Looked up rather than left to
#'    `CREATE INDEX IF NOT EXISTS`, which takes its SHARE lock before it
#'    looks, and that conflicts with another job's open write.
#' 4. For every key left, count duplicate groups among rows with no NULL key
#'    column, and refuse if there are any, before an index is built or
#'    anything is deleted. A count, not a failed `CREATE`, so a caller's open
#'    transaction is not aborted and the refusal arrives as itself. Rows with
#'    a NULL key column are left out: they are the staged backfill
#'    [.frs_null_key_guard()] describes, or rows from before the measures
#'    ([.frs_extent_add()]), and the index would not constrain them either.
#' 5. Create each index, under a name that carries a hash of the table's oid
#'    and qualified name and the key, so two long names truncated alike cannot
#'    collide, nor a table's two keys, nor a table recreated under the name of
#'    one renamed away (an index keeps its name through a rename). No `IF NOT
#'    EXISTS`: a clash then raises rather than skipping silently. If the
#'    create raises -- another connection built it first -- read `pg_index`
#'    again and accept that key if it is there; otherwise re-raise.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified table.
#' @param extra Character vector. The table's extra key columns; see
#'   [.frs_unique_key_cols()].
#' @param cols Character vector or `NULL`. Columns the key is chosen from
#'   beside `to`'s own. [frs_habitat()] passes the working table's, so a
#'   `to_streams` that has not yet gained `linear_feature_id` is not keyed on
#'   the pair: the key then names a column `to` lacks, and step 3 returns.
#' @return The keys, invisibly, or `stop()`.
#' @noRd
.frs_unique_key_ensure <- function(conn, to, extra = character(),
                                   cols = NULL) {
  if (!inherits(conn, "DBIConnection")) return(invisible(NULL))
  .frs_validate_identifier(to, "table")
  cols_to <- .frs_cols_of(conn, to)
  if (length(cols_to) == 0) return(invisible(NULL))
  keys <- .frs_unique_keys(unique(c(cols, cols_to)), extra)

  among <- function(key, set) any(vapply(set, setequal, logical(1), key))
  found <- .frs_unique_indexes(conn, to)
  if (!all(vapply(found, among, logical(1), keys))) return(invisible(keys))
  todo <- Filter(function(k) !among(k, found) && all(k %in% cols_to), keys)

  quoted <- lapply(todo, function(key) vapply(key, function(k) {
    as.character(DBI::dbQuoteIdentifier(conn, k))
  }, character(1)))
  for (key_q in quoted) .frs_unique_key_check(conn, to, key_q)

  for (i in seq_along(todo)) {
    key_sql <- paste(quoted[[i]], collapse = ", ")
    q <- DBI::dbGetQuery(conn, sprintf(
      "SELECT c.relname AS rel,
         md5(c.oid::text || '.' || n.nspname || '.' || c.relname || '.' || %s)
           AS h
       FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
       WHERE c.oid = to_regclass(%s)",
      .frs_quote_string(paste(todo[[i]], collapse = ",")),
      .frs_quote_string(to)))
    idx <- paste0(substr(q$rel, 1, 40), "_uk_", substr(q$h, 1, 12))
    tryCatch(
      .frs_db_execute(conn, sprintf(
        "CREATE UNIQUE INDEX %s ON %s (%s)",
        DBI::dbQuoteIdentifier(conn, idx), to, key_sql)),
      error = function(e) {
        now <- tryCatch(.frs_unique_indexes(conn, to),
                        error = function(e2) list())
        if (!among(todo[[i]], now)) stop(e)
      })
  }
  invisible(keys)
}


#' Refuse a table that holds one key twice
#'
#' Step 4 of [.frs_unique_key_ensure()].
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified table.
#' @param key_q Character vector. The key's columns, quoted as identifiers.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_unique_key_check <- function(conn, to, key_q) {
  key_sql <- paste(key_q, collapse = ", ")
  not_null <- paste(key_q, "IS NOT NULL", collapse = " AND ")
  list_sql <- sprintf(
    "SELECT %s, count(*) FROM %s WHERE %s GROUP BY %s HAVING count(*) > 1",
    key_sql, to, not_null, key_sql)
  n_dup <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::bigint AS n FROM (%s) d", list_sql))$n
  if (length(n_dup) == 1 && !is.na(n_dup) && n_dup > 0) {
    stop(sprintf(paste0(
      "%s holds %s group(s) of rows that share one key (%s), so no write can ",
      "keep it unique: the overwrite would leave them, or write beside them. ",
      "List them with:\n  %s\nThen delete the duplicates, or drop %s and ",
      "re-run."), to, format(n_dup, big.mark = ","), key_sql, list_sql, to),
      call. = FALSE)
  }
  invisible(NULL)
}


#' Refuse a whole-group delete key that is not the group the table holds
#'
#' A non-NULL `wsg_code` asserts that the job covers its watershed group in
#' full, because the delete then removes the group whole and the insert after
#' it writes back what the job segmented. Nothing else checks that assertion,
#' and getting it wrong is fresh#293 reintroduced through the parameter meant
#' to fix it -- so it is checked against the table itself, which
#' [.frs_persist_delete_key()] cannot do (it is a pure chooser with no
#' connection, so its proof runs on CI).
#'
#' An empty table resolves no groups and classifies nothing, so any code is
#' accepted there: the delete removes that group's rows, which is what a
#' caller asking for a whole-group replace of a group with no segments means.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. Schema-qualified working streams table.
#' @param wsg_code Character scalar or `NULL`.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_wsg_code_check <- function(conn, table, wsg_code) {
  if (is.null(wsg_code)) return(invisible(NULL))
  if (!is.character(wsg_code) || length(wsg_code) != 1L || is.na(wsg_code)) {
    stop("wsg_code must be one watershed group code, or NULL for a custom AOI",
         call. = FALSE)
  }
  have <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT watershed_group_code AS w FROM %s", table))$w
  if (anyNA(have)) {
    # Dropping the NA and comparing the rest would let the whole-group delete
    # run and then leave those rows for the NULL-key guard to abort on, with a
    # message about backfilling a column that is not the one at fault.
    stop(sprintf(paste0(
      "wsg_code is %s but %s holds rows with no watershed_group_code, which a ",
      "whole-group delete cannot address. Populate it, or pass ",
      "wsg_code = NULL."), sQuote(wsg_code), table), call. = FALSE)
  }
  if (length(have) == 0) return(invisible(NULL))
  if (!setequal(have, wsg_code)) {
    stop(sprintf(paste0(
      "wsg_code is %s but %s holds %s, so a whole-group delete would remove ",
      "rows this job does not put back. Pass wsg_code = NULL for a custom ",
      "AOI, or segment the whole group."),
      paste(sQuote(wsg_code), collapse = ", "), table,
      paste(sQuote(sort(have)), collapse = ", ")), call. = FALSE)
  }
  invisible(NULL)
}


#' Refuse a network whose watershed group is not populated
#'
#' Every read that matches a habitat or `near_river` row to its stream segment
#' equates `watershed_group_code`: the joins built by [.frs_key_match()], the
#' `near_river` `EXISTS` built by [.frs_near_river_sql()], and the species
#' lookup in [frs_cluster()]. In SQL `NULL = NULL` is not true, so a row with
#' no group is written and then no read can see it: a `near_river` rule never
#' passes, the connectivity passes neither clear nor rescue spawning, and
#' `frs_cluster(species = NULL)` finds no species and does nothing, all
#' without an error (fresh#308).
#'
#' Refused here, wherever the network has a NULL group, rather than letting
#' NULL act as a group in every join (`IS NOT DISTINCT FROM`), which the joins'
#' hash and index plans cannot use. The FWA's column is `NOT NULL`; a network
#' that is not the Freshwater Atlas and has no groups sets one constant value.
#' Before fresh#308 only a network carrying `linear_feature_id` was refused
#' (fresh#293); one keyed on `id_segment` alone was classified, and those rows
#' could be replaced (fresh#225) but never read.
#'
#' Called by every exported function that reads or writes habitat rows
#' against a streams table: [frs_habitat_classify()], [frs_near_river()],
#' [frs_cluster()], [frs_order_child()] and [frs_habitat_overlay()] with a
#' `bridge`. `test-habitat_partition_293.R` enumerates them.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. Schema-qualified streams table, carrying
#'   `watershed_group_code`.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_group_required <- function(conn, table) {
  .frs_validate_identifier(table, "streams table")
  # EXISTS, not count(*): frs_cluster() and frs_order_child() run on a whole
  # persisted streams table, and the connectivity passes call frs_cluster()
  # once per species.
  bad <- DBI::dbGetQuery(conn, sprintf(
    "SELECT EXISTS (SELECT 1 FROM %s WHERE watershed_group_code IS NULL)
       AS bad", table))$bad
  if (isTRUE(bad)) {
    stop(sprintf(paste0(
      "%s has rows with no watershed_group_code. Every read that matches a ",
      "habitat or near_river row to its segment equates the group, so such a ",
      "row would be written and then never read. Populate ",
      "watershed_group_code in %s; a network with no watershed groups can set ",
      "one constant value for every row. Habitat rows already written for ",
      "rows with no group cannot be read either: rebuild them once the group ",
      "is set."), table, table), call. = FALSE)
  }
  invisible(NULL)
}


#' The columns a relation has, or none when it does not exist
#'
#' `information_schema` lookups by literal name miss what Postgres resolves --
#' a mixed-case unquoted name folds to lower case, a temp table lives in a
#' `pg_temp_N` schema, and an unqualified name goes through `search_path`
#' (fresh#220). `to_regclass()` resolves the name exactly as the statements
#' that follow will, and returns NULL rather than raising when there is
#' nothing there.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param tbl Character. Table name, schema-qualified or not.
#' @return Character vector of column names; `character(0)` if `tbl` is absent.
#' @noRd
.frs_cols_of <- function(conn, tbl) {
  .frs_validate_identifier(tbl, "table")
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT a.attname AS col
     FROM pg_attribute a
     WHERE a.attrelid = to_regclass(%s)
       AND a.attnum > 0 AND NOT a.attisdropped
     ORDER BY a.attnum", .frs_quote_string(tbl)))
  as.character(d$col)
}


#' Column names and types of a table
#'
#' As `.frs_cols_of()`, with each column's `format_type()` (modifier
#' included). One helper so the flag-column check in
#' `.frs_habitat_target()` can be stood in by tests that mock the column
#' lookups.
#'
#' @param conn DBI connection.
#' @param tbl Character. Table name.
#' @return Data frame with `col` and `type`, in column order; zero rows when
#'   the table does not exist.
#' @noRd
.frs_col_types_of <- function(conn, tbl) {
  .frs_validate_identifier(tbl, "table")
  DBI::dbGetQuery(conn, sprintf(
    "SELECT a.attname AS col, format_type(a.atttypid, a.atttypmod) AS type
     FROM pg_attribute a
     WHERE a.attrelid = to_regclass(%s)
       AND a.attnum > 0 AND NOT a.attisdropped
     ORDER BY a.attnum", .frs_quote_string(tbl)))
}


#' Do both tables carry the parent segment
#'
#' The test behind every [.frs_key_match()] call: `linear_feature_id` is
#' usable only when both sides have it. The partition deletes choose their key
#' in [.frs_persist_delete_key()] from the two column lists by the same rule,
#' so it is not called there. One side only is the mismatch
#' [.frs_persist_delete_key()] refuses; neither side
#' is a network that is not the Freshwater Atlas, where `id_segment` is the
#' only identity there is.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param a,b Character. Two table names.
#' @return Logical scalar.
#' @noRd
.frs_lfid_pair <- function(conn, a, b) {
  "linear_feature_id" %in% .frs_cols_of(conn, a) &&
    "linear_feature_id" %in% .frs_cols_of(conn, b)
}


#' The columns that say which stretch of stream a row is
#'
#' The parent segment and both route measures, the measures last. Unique on a
#' streams table: 0 of 59.6 million rows shared one, and none held a NULL
#' (`research/id_segment_identity.md`).
#'
#' @return Character vector.
#' @noRd
.frs_extent_cols <- function() {
  c("linear_feature_id", "downstream_route_measure", "upstream_route_measure")
}


#' Do both tables carry the extent
#'
#' As [.frs_lfid_pair()] is for the parent: a match on the extent needs all
#' three columns on both sides, and anything less is matched on the id.
#'
#' @inheritParams .frs_lfid_pair
#' @return Logical scalar.
#' @noRd
.frs_extent_pair <- function(conn, a, b) {
  all(.frs_extent_cols() %in% .frs_cols_of(conn, a)) &&
    all(.frs_extent_cols() %in% .frs_cols_of(conn, b))
}


#' Whether rows written from a streams table will carry its extent
#'
#' Refuses a target the extent cannot be kept on, reading only columns, never
#' rows:
#'
#' - a target that carries the parent and a measure while `table` lacks part
#'   of the extent. Its rows would be written with NULL measures and then
#'   matched on the id beside rows matched on the extent.
#' - a target whose measure columns have another type than `table`'s. A
#'   measure stored in fewer digits equals no segment's.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. The working streams table.
#' @param to Character. The habitat or `near_river` table, which may not
#'   exist yet.
#' @param remedy Character. What to do about `to`, for the message.
#' @return `TRUE` when `table` carries the extent, or `stop()`.
#' @noRd
.frs_extent_fit <- function(conn, table, to, remedy) {
  cols <- .frs_extent_cols()
  measures <- cols[-1]
  lacks <- setdiff(cols, .frs_cols_of(conn, table))
  have <- .frs_cols_of(conn, to)
  on_to <- intersect(measures, have)
  if (length(lacks) > 0) {
    if (length(on_to) > 0 && cols[1] %in% have) {
      stop(sprintf(paste0(
        "%s carries %s and %s has no %s, so the rows it writes there could ",
        "not say which stretch of stream they describe. Add %s to %s, or %s."),
        to, paste(on_to, collapse = " and "), table,
        paste(lacks, collapse = " and "), paste(lacks, collapse = " and "),
        table, remedy), call. = FALSE)
    }
    return(FALSE)
  }
  if (length(on_to) > 0) {
    from <- .frs_col_types_of(conn, table)
    into <- .frs_col_types_of(conn, to)
    from <- from$type[match(on_to, from$col)]
    into <- into$type[match(on_to, into$col)]
    bad <- from != into
    if (any(bad)) {
      stop(sprintf(paste0(
        "%s stores %s where %s has %s, so a measure copied into it would not ",
        "equal the segment's. Change the column, or %s."), to,
        paste(on_to[bad], into[bad], collapse = ", "), table,
        paste(unique(from[bad]), collapse = ", "), remedy), call. = FALSE)
    }
  }
  TRUE
}


#' Refuse a streams table whose extents do not identify its segments
#'
#' A NULL measure matches nothing, and two segments with one extent would
#' each take the other's habitat rows. Nothing to check on a table that does
#' not carry the extent.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. The working streams table.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_extent_required <- function(conn, table) {
  cols <- .frs_extent_cols()
  if (!inherits(conn, "DBIConnection") ||
      !all(cols %in% .frs_cols_of(conn, table))) {
    return(invisible(NULL))
  }
  key <- paste(cols, collapse = ", ")
  is_null <- paste(cols[-1], "IS NULL", collapse = " OR ")
  bad <- DBI::dbGetQuery(conn, sprintf(
    "SELECT EXISTS (SELECT 1 FROM %s WHERE %s) AS is_null,
       EXISTS (SELECT 1 FROM %s GROUP BY %s HAVING count(*) > 1) AS twice",
    table, is_null, table, key))
  if (isTRUE(bad$is_null)) {
    stop(sprintf(paste0(
      "%s holds rows with NULL in %s, so no habitat row could be matched to ",
      "them. List them with:\n  SELECT * FROM %s WHERE %s"),
      table, paste(cols[-1], collapse = " or "), table, is_null),
      call. = FALSE)
  }
  if (isTRUE(bad$twice)) {
    stop(sprintf(paste0(
      "%s holds more than one row with the same %s, so a habitat row could ",
      "not say which it describes. List them with:\n  ",
      "SELECT %s, count(*) FROM %s GROUP BY %s HAVING count(*) > 1"),
      table, key, key, table, key), call. = FALSE)
  }
  invisible(NULL)
}


#' Give a habitat or `near_river` table the two measures, typed as the source's
#'
#' For a new table and for one an earlier release wrote alike. Rows already
#' there read NULL, which no match on the extent finds, until they are written
#' again.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. The working streams table, which carries both.
#' @param to Character. The table to add them to.
#' @return `TRUE` when a column was added, invisibly.
#' @noRd
.frs_extent_add <- function(conn, table, to) {
  types <- .frs_col_types_of(conn, table)
  new <- setdiff(.frs_extent_cols()[-1], .frs_cols_of(conn, to))
  if (length(new) > 0) {
    .frs_db_execute(conn, sprintf("ALTER TABLE %s %s", to,
      paste("ADD COLUMN IF NOT EXISTS", new, types$type[match(new, types$col)],
            collapse = ", ")))
  }
  invisible(length(new) > 0)
}


#' Say how many rows of an older habitat table wait to be classified again
#'
#' Run once, as the run that added the measures ends (fresh#322, gate
#' decision 5). Never stops a run: the rows are kept, and nothing reads them.
#'
#' A caller asks [.frs_extent_older()] before anything can add the measures and
#' registers this at once, because no later run will know to say it. There are
#' four ways it can end: the measures were never added, or no row waits, and it
#' says nothing; rows wait, and it says how many; the count itself fails (a
#' `statement_timeout`, a lost connection), and it says that, since silence
#' would read as none. A caller's aborted transaction is not said: it takes the
#' `ALTER` back with it. In a caller's transaction that is still good, the count
#' is taken under a savepoint, so that its failure does not abort the
#' transaction and undo the run at the caller's commit. A connection lost there
#' is said too, because RPostgres raises that once and then opens a new session,
#' on which the caller's commit succeeds with nothing to commit. Every query is
#' inside a `tryCatch()`: this runs from `on.exit()`, where an error would
#' replace the one being reported.
#'
#' The message has its own class, because one [frs_habitat()] run is many
#' [frs_habitat_classify()] calls: it drops theirs, each counted while later
#' jobs still had rows to rewrite, and counts once itself.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. The habitat table.
#' @return NULL invisibly.
#' @noRd
.frs_extent_waiting <- function(conn, to) {
  where <- paste(.frs_extent_cols()[-1], "IS NULL", collapse = " OR ")
  # Every statement below reports to this one handler, which keeps the first
  # failure. Until there is a savepoint two refusals are expected and kept
  # quiet: a savepoint outside a transaction, where a failed count undoes
  # nothing, and anything in an aborted one. A server that words them in
  # another language is quoted instead.
  failed <- NULL
  saved <- FALSE
  note <- function(value) function(e) {
    said <- conditionMessage(e)
    expected <- !saved && grepl("transaction (blocks|is aborted)", said)
    if (is.null(failed) && !expected) failed <<- trimws(said)
    value
  }
  saved <- tryCatch({
    DBI::dbExecute(conn, "SAVEPOINT frs_extent_waiting")
    TRUE
  }, error = note(FALSE))
  n <- tryCatch(
    # Still without the measures: naming a column that is not there would abort
    # a caller's open transaction.
    if (.frs_extent_older(conn, to)) 0 else DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::float8 AS n FROM %s WHERE %s", to, where))$n,
    error = note(0))
  if (saved) {
    tryCatch({
      if (!is.null(failed)) {
        DBI::dbExecute(conn, "ROLLBACK TO SAVEPOINT frs_extent_waiting")
      }
      DBI::dbExecute(conn, "RELEASE SAVEPOINT frs_extent_waiting")
    }, error = note(NULL))
  }
  if (n > 0 || !is.null(failed)) {
    how_many <- if (n > 0) {
      # A count can follow a lost connection, on the session opened next.
      sprintf("%s row(s) in it still hold none%s, and nothing",
              format(n, big.mark = ",", scientific = FALSE),
              if (is.null(failed)) "" else sprintf(paste0(
                " (the server also said: %s; a transaction open at the time ",
                "may be lost)"), failed))
    } else {
      sprintf(paste0("Rows in it may still hold none; they could not be ",
        "counted (%s). Count them with:\n  SELECT count(*) FROM %s WHERE %s\n",
        "Nothing"), failed, to, where)
    }
    said <- sprintf(paste0(
      "%s was written before habitat rows carried their segment's route ",
      "measures. %s in fresh matches such a row to a segment until its ground ",
      "and species are classified again.\n"), to, how_many)
    message(structure(class = c("frs_extent_waiting", "message", "condition"),
                      list(message = said, call = NULL)))
  }
  invisible(NULL)
}


#' Is this a habitat table from before rows carried the measures
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. The habitat table, which may not exist.
#' @return Logical scalar; `FALSE` for a table that does not exist.
#' @noRd
.frs_extent_older <- function(conn, to) {
  cols <- .frs_cols_of(conn, to)
  length(cols) > 0 && !all(.frs_extent_cols()[-1] %in% cols)
}


#' The join predicate matching a habitat-style row to its stream segment
#'
#' `(id_segment, watershed_group_code)` was a sound key on a shared habitat or
#' `near_river` table only because the partition delete removed whole
#' watershed groups: after a job ran, the table held no other job's rows for
#' that job's groups. Scoping the delete to the ground the job reinserts
#' (fresh#293) ends that, so one group can hold two jobs' rows with
#' independently derived ids -- and of one measured job's 275 derived ids, 81
#' equalled a real `linear_feature_id` **in its own group**
#' (`research/id_segment_identity.md`). The parent segment separates them,
#' because no `linear_feature_id` spans a watershed group.
#'
#' One builder for every such join, so a site cannot be left on the short key:
#' `test-habitat_partition_293.R` enumerates the functions and fails on any
#' that still spells one inline.
#'
#' @param hab,streams Character. The two table aliases in the statement.
#' Where both tables carry the two route measures as well, the match is on the
#' **extent**: the parent and both measures, in place of `id_segment`
#' (fresh#322, fresh#300). An id says which piece of a parent a row was
#' written for only until another run breaks that parent elsewhere; the
#' measures say it whatever run wrote the row. A row left from an earlier cut
#' then matches the segment it describes, if there still is one, and nothing
#' otherwise. Measures are compared exactly: a habitat row's are copied from
#' the segment's, so equal segments have equal bits.
#'
#' @param lfid Logical. Whether both tables carry `linear_feature_id`. A
#'   network that is not the Freshwater Atlas has only `id_segment`.
#' @param extent Logical. Whether both carry the whole extent
#'   ([.frs_extent_pair()]). No default: a site that left it out would match
#'   on the id with nothing to show for it.
#' @return Character scalar: a SQL conjunction, no leading or trailing `AND`.
#' @noRd
.frs_key_match <- function(hab, streams, lfid, extent) {
  stopifnot(is.logical(lfid), length(lfid) == 1, !is.na(lfid),
            is.logical(extent), length(extent) == 1, !is.na(extent),
            lfid || !extent)
  parts <- if (extent) {
    c(.frs_extent_cols(), "watershed_group_code")
  } else {
    c("id_segment", "watershed_group_code", if (lfid) "linear_feature_id")
  }
  paste(sprintf("%s.%s = %s.%s", hab, parts, streams, parts),
        collapse = "\n       AND ")
}


#' The range rule matching a segment to a source row's measure range
#'
#' One builder for the three rules `frs_habitat_overlay()` and the
#' known-habitat trigger of `frs_habitat_connect()` share (fresh#178,
#' fresh#189), so the two cannot drift:
#'
#' - `"contain"`: the segment lies inside the range, exact measures.
#' - `"contain_round"`: the same with both sides rounded to the metre, as
#'   bcfishpass's `load_habitat_known.sql` joins. The `::numeric` cast is part
#'   of the rule: `round()` on `double precision` rounds half to even, on
#'   `numeric` half away from zero, and bcfishpass casts.
#' - `"overlap"`: the segment ends more than 1 cm above the range's start and
#'   starts more than 1 cm below its end, so a neighbour that only touches a
#'   range end is not taken. Strict
#'   inequalities are not enough on the Freshwater Atlas: a segment's
#'   `upstream_route_measure` overshoots the next segment's
#'   `downstream_route_measure` at about half of all boundaries, by up to
#'   about 9 mm, so a range ending on a boundary would take the neighbour.
#'
#' @param mode Character. One of the three rules.
#' @param seg,src Character. Aliases of the segment and the source row.
#' @return Character scalar: a SQL conjunction, no leading or trailing `AND`.
#' @noRd
.frs_range_pred <- function(mode = c("contain", "contain_round", "overlap"),
                            seg = "s", src = "k") {
  mode <- match.arg(mode)
  d <- "downstream_route_measure"
  u <- "upstream_route_measure"
  switch(mode,
    # Spacing kept exactly as the overlay has always sent it.
    contain = sprintf("%s.%s >= %s.%s AND %s.%s   <= %s.%s",
                      seg, d, src, d, seg, u, src, u),
    contain_round = sprintf(paste0(
      "round(%s.%s::numeric) >= round(%s.%s::numeric)",
      " AND round(%s.%s::numeric) <= round(%s.%s::numeric)"),
      seg, d, src, d, seg, u, src, u),
    overlap = sprintf("%s.%s > %s.%s + 0.01 AND %s.%s < %s.%s - 0.01",
                      seg, u, src, d, seg, d, src, u))
}


#' SQL truthiness of an indicator column
#'
#' `lower(trim(<expr>::text)) IN ('true', 't', '1')`: one-argument `trim()`
#' strips spaces only, and a value counts only if its text form is one of
#' the three (so integer `1` and boolean TRUE count; numeric `1.0`, `-1`,
#' `-4` and NULL do not). Shared by `frs_habitat_overlay()` and the
#' known-habitat trigger.
#'
#' @param expr Character. A SQL expression, such as `"k.spawning"`.
#' @return Character scalar.
#' @noRd
.frs_truthy_sql <- function(expr) {
  sprintf("lower(trim(%s::text)) IN ('true', 't', '1')", expr)
}


#' Resolve a range-keyed known-habitat table onto segments
#'
#' Writes `to`, a session temp table with one row per bridge segment and
#' species that some `from` row for that species covers under `range_mode`,
#' on the same blue line, with a truthy indicator in `col`: the shape
#' `frs_cluster(connect_extra = )` reads (fresh#189). The rows are distinct,
#' so two source rows covering one segment give one row. `from` carries
#' `blue_line_key`, the two route measures and `species_code`; `bridge` the
#' first three, `id_segment` and `watershed_group_code`, and
#' `linear_feature_id` is carried when it has one.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param from,bridge Character. The known-habitat and segments tables.
#' @param species Character vector. Species codes to resolve.
#' @param col Character. The indicator column of `from`.
#' @param range_mode Character. See `.frs_range_pred()`.
#' @param to Character. A `pg_temp.` table name, dropped first.
#' @return `to`, invisibly.
#' @noRd
.frs_known_segments <- function(conn, from, bridge, species, col,
                                range_mode = "contain", to) {
  .frs_validate_identifier(from, "known table")
  .frs_validate_identifier(bridge, "bridge table")
  .frs_validate_identifier(col, "known column")
  .frs_validate_identifier(to, "known segments table")
  stopifnot(is.character(species), length(species) > 0,
            all(grepl("^[A-Za-z]+$", species)))
  # The rows written carry the bridge's group, and every match against them
  # equates it (fresh#308).
  .frs_group_required(conn, bridge)
  lfid <- "linear_feature_id" %in% .frs_cols_of(conn, bridge)
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s AS
     SELECT DISTINCT s.id_segment, s.watershed_group_code,%s k.species_code
     FROM %s s
     INNER JOIN %s k ON s.blue_line_key = k.blue_line_key
       AND %s
     WHERE k.species_code IN (%s)
       AND %s",
    to,
    if (lfid) " s.linear_feature_id," else "",
    bridge, from, .frs_range_pred(range_mode),
    paste(.frs_quote_string(species), collapse = ", "),
    .frs_truthy_sql(paste0("k.", col))))
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX ON %s (id_segment, watershed_group_code, species_code)", to))
  .frs_db_execute(conn, sprintf("ANALYZE %s", to))
  invisible(to)
}


#' Build the partition-overwrite DELETE for a persist target
#'
#' The statement for the key [.frs_persist_delete_key()] chose. Pure string
#' builder, so the one proof of this that runs on CI needs no database.
#'
#' @param to Character. Schema-qualified persist target.
#' @param from Character. Schema-qualified source table.
#' @param wsg_code Character or `NULL`. Watershed group being written.
#' @param cols_to,cols_from Character vectors of column names.
#' @param extra_subset Character or `NULL`. A further predicate to AND into a
#'   **subset** delete -- the long-format habitat table's `species_code`, so a
#'   job classifying one species stops removing another's rows (fresh#293).
#'   Deliberately dropped from the whole-group branch: a whole-group delete is
#'   a wholesale replace and the repair path for damage already done, and
#'   scoping it by species makes the staged backfill un-completable, because
#'   rows for a species no longer modelled would keep a NULL key for ever. The
#'   rule lives here rather than in each caller so the two cannot disagree.
#' @return Character scalar: one `DELETE` statement.
#' @noRd
.frs_persist_delete_sql <- function(to, from, wsg_code, cols_to, cols_from,
                                    extra_subset = NULL) {
  .frs_validate_identifier(to, "persist target")
  .frs_validate_identifier(from, "persist source")
  # DELETE ... WHERE col IN (SELECT col FROM <same table>) matches every row
  # against itself, so the target would empty and the INSERT then read from the
  # table it just emptied. The existing integration test carried this hazard as
  # a comment only.
  if (.frs_same_relation(to, from)) {
    stop(sprintf(
      "persist target and source are the same table (%s). Pass a to_streams
       that differs from the working table <schema>.streams_<label>.", to),
      call. = FALSE)
  }

  key <- .frs_persist_delete_key(to, from, wsg_code, cols_to, cols_from)
  if (identical(key, "watershed_group_code")) {
    return(sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      to, .frs_quote_string(wsg_code)))
  }
  sprintf("DELETE FROM %s WHERE %s IN (SELECT %s FROM %s)%s",
          to, key, key, from,
          if (is.null(extra_subset)) "" else {
            sprintf(" AND (%s)", extra_subset)
          })
}


#' Persist a working streams table into a shared target
#'
#' The `to_streams` half of [frs_habitat()], for both the sequential and the
#' mirai path — they ran two copies of this before fresh#282, and the copies
#' had already drifted (one quoted `wsg_code` through
#' [.frs_quote_string()], the other interpolated `'%s'` raw).
#'
#' Order is CREATE, then align columns, then DELETE, then INSERT, and it has to
#' stay that way: [.frs_persist_columns()] raises on a column whose type
#' differs between the tables, and an INSERT that failed *after* the partition
#' DELETE had already run is what its own roxygen records.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified persist target. Created if absent.
#' @param from Character. Schema-qualified working table to persist.
#' @param wsg_code Character or `NULL`. The watershed group being written, or
#'   `NULL` for a custom AOI.
#' @return NULL invisibly.
#' @noRd
.frs_persist_streams <- function(conn, to, from, wsg_code = NULL) {
  .frs_validate_identifier(to, "persist target")
  .frs_validate_identifier(from, "persist source")

  .frs_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s AS SELECT * FROM %s LIMIT 0", to, from))

  # The exact same-relation test, which the string compare in
  # .frs_persist_delete_sql() cannot make: an unqualified name resolves
  # through the connection's search_path, so two unequal strings can name one
  # table -- and a delete whose subselect reads the table it is deleting from
  # matches every row, emptying it, with the insert then reading what it just
  # emptied. Both exist by now, so regclass answers it.
  same <- DBI::dbGetQuery(conn, sprintf(
    "SELECT (%s::regclass = %s::regclass) AS same",
    .frs_quote_string(to), .frs_quote_string(from)))$same
  if (length(same) == 1 && !is.na(same) && same) {
    stop(sprintf(
      "persist target and source resolve to the same table (%s and %s). Pass
       a to_streams that differs from the working table
       <schema>.streams_<label>.", to, from), call. = FALSE)
  }

  cols <- .frs_persist_columns(conn, to, from)

  sql_delete <- .frs_persist_delete_sql(to, from, wsg_code,
                                        cols$cols_to, cols$cols_from)

  # A row whose key is NULL is matched by no partition delete, so it survives
  # every run while the job's own rows are replaced beside it. Same shape as
  # fresh#225. Ask the target for that condition directly, on every call: the
  # obvious predicate -- "this call added the key column" -- is a proxy for it,
  # and a one-shot one, because .frs_persist_columns() has already run the
  # ALTER by the time we get here. A re-run after the error would find the
  # column present, nothing newly added, and proceed to exactly the outcome the
  # guard exists to prevent (measured: run 1 errors, run 2 writes the duplicate
  # and every later run leaves it there). The key comes from the one chooser
  # the statement above was built from, so the guard cannot end up checking a
  # different column than the delete uses.
  key <- .frs_persist_delete_key(to, from, wsg_code, cols$cols_to, cols$cols_from)
  .frs_null_key_guard(conn, to, key, cols$cols_added)
  # The unique key (fresh#322), before the transaction below opens.
  .frs_unique_key_ensure(conn, to)

  # The delete and the insert are one unit of work: autocommitted separately,
  # anything that stops the pair between them -- a statement_timeout, a
  # cancelled query, a dropped connection -- leaves the partition deleted and
  # not written back, which is the loss this issue is about reached another way
  # (code-check-infra.md, "Two-statement DELETE/INSERT into a persist table is
  # not atomic"). So: one transaction, two statements.
  #
  # NOT one statement. A data-modifying CTE,
  # `WITH del AS (<delete>) INSERT ...`, shipped here first and is wrong: every
  # sub-statement runs under one command id, so the insert's uniqueness check
  # still sees the rows the same statement's delete is removing. On a target
  # with a unique index over the inserted columns, the second run of any
  # ground aborts with a duplicate-key violation, on the whole-group key as
  # well as the custom-AOI one. Measured both ways; the two-statement form
  # passes the same fixture. Every persisted streams table is such a target:
  # of 296 `streams` relations on the instance this was measured on, 0 carry
  # no unique index -- 198 unique on `(id_segment)` alone and 98 on
  # `(id_segment, watershed_group_code)`, `fresh.streams` among them.
  # Separate commands in a transaction see each other, which is the whole
  # point.
  #
  # dbBegin() refuses a nested transaction, and a caller who already has one
  # open has already made this pair atomic with respect to their commit, so
  # that one failure is not an error here. Only that one: treating every
  # failure as "already in a transaction" would silently fall back to the
  # autocommitted pair this block exists to replace, which is the same shape
  # as the one-shot guard above -- inferring a condition from a failure
  # instead of measuring it. Anything else raises.
  began <- tryCatch({
    DBI::dbBegin(conn)
    TRUE
  }, error = function(e) {
    if (grepl("nested transaction", conditionMessage(e), ignore.case = TRUE)) {
      return(FALSE)
    }
    stop(e)
  })
  committed <- FALSE
  if (began) {
    on.exit(if (!committed) try(DBI::dbRollback(conn), silent = TRUE),
            add = TRUE)
  }

  .frs_db_execute(conn, sql_delete)
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (%s) SELECT %s FROM %s",
    to, cols$cols_sql, cols$cols_sql, from))

  if (began) {
    DBI::dbCommit(conn)
    committed <- TRUE
  }
  invisible(NULL)
}


#' Persist a job's gradient barriers into a shared target
#'
#' The `to_barriers` half of [frs_habitat()], for both the sequential and the
#' mirai path. [frs_break_find()] reads every segment of each blue line in the
#' job's extract, so `from` holds barriers along whole lines, the neighbouring
#' watershed group's part included, at this job's gradient classes -- which
#' come from this job's species. The delete by `blue_line_key` this replaced
#' therefore let the last job on a line own every group's barriers on it
#' (fresh#294, `data-raw/barrier_span_294.R`). Here a job deletes and writes
#' only the barriers on its own segments, by the parent segment each barrier
#' falls on, the rule [.frs_persist_streams()] uses for `to_streams`, so a
#' custom AOI is scoped the same way.
#'
#' `from` must carry `linear_feature_id` (set by
#' `.frs_enrich_breaks(parent = TRUE)`). A barrier no segment contains has
#' none and is not written: no later delete could address it. A target written
#' before fresh#294 gains the column with NULL in its old rows and is refused
#' by [.frs_null_key_guard()] before anything is deleted.
#'
#' `from` also holds the job's exit breaks when it asked for them. An exit is a
#' split, not a barrier, and readers of `to` take every row as a barrier, so
#' none is written (fresh#85).
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param to Character. Schema-qualified persist target. Created if absent.
#' @param from Character. Schema-qualified barriers table of this job, with
#'   `label`.
#' @param streams Character. Schema-qualified working streams table of this
#'   job: the segments whose barriers this job owns.
#' @return NULL invisibly.
#' @noRd
.frs_persist_barriers <- function(conn, to, from, streams) {
  .frs_validate_identifier(to, "persist target")
  .frs_validate_identifier(from, "persist source")
  .frs_validate_identifier(streams, "job streams table")
  for (t in c(from, streams)) {
    if (!"linear_feature_id" %in% .frs_cols_of(conn, t)) {
      stop(sprintf(paste0(
        "%s has no linear_feature_id, so the barriers this job owns cannot ",
        "be told from another job's."), t), call. = FALSE)
    }
  }

  .frs_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s AS SELECT * FROM %s LIMIT 0", to, from))

  # Exact, as .frs_persist_streams() does it: two unequal strings can name one
  # table through search_path, and a delete whose subselect reads its own
  # table empties it.
  same <- DBI::dbGetQuery(conn, sprintf(
    "SELECT (%s::regclass = %s::regclass) AS same",
    .frs_quote_string(to), .frs_quote_string(from)))$same
  if (length(same) == 1 && !is.na(same) && same) {
    stop(sprintf(
      "persist target and source resolve to the same table (%s and %s). Pass
       a to_barriers that differs from the job's working barriers table.",
      to, from), call. = FALSE)
  }

  cols <- .frs_persist_columns(conn, to, from)
  .frs_null_key_guard(conn, to, "linear_feature_id", cols$cols_added,
                      staged = FALSE)

  owned <- sprintf("linear_feature_id IN (SELECT linear_feature_id FROM %s)",
                   streams)

  # One transaction, two statements, for the reasons .frs_persist_streams()
  # gives: a failure between them must not leave the job's segments with no
  # barriers, and a data-modifying CTE would trip a unique index.
  began <- tryCatch({
    DBI::dbBegin(conn)
    TRUE
  }, error = function(e) {
    if (grepl("nested transaction", conditionMessage(e), ignore.case = TRUE)) {
      return(FALSE)
    }
    stop(e)
  })
  committed <- FALSE
  if (began) {
    on.exit(if (!committed) try(DBI::dbRollback(conn), silent = TRUE),
            add = TRUE)
  }

  .frs_db_execute(conn, sprintf("DELETE FROM %s WHERE %s", to, owned))
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (%s) SELECT %s FROM %s WHERE %s
       AND label IS DISTINCT FROM 'gradient_exit'",
    to, cols$cols_sql, cols$cols_sql, from, owned))

  if (began) {
    DBI::dbCommit(conn)
    committed <- TRUE
  }
  invisible(NULL)
}


#' Refuse a flag that is not a single TRUE or FALSE
#'
#' @param x The argument's value.
#' @param name Character. The argument's name, for the message.
#' @return NULL invisibly, or `stop()`.
#' @noRd
.frs_flag_required <- function(x, name) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    stop(sprintf("%s must be TRUE or FALSE", name), call. = FALSE)
  }
  invisible(NULL)
}


#' Drop a test table from the working schema
#'
#' Convenience wrapper for integration test teardown.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param table Character. Schema-qualified table name (e.g.
#'   `"working.test_extract"`).
#' @return NULL invisibly.
#' @noRd
.frs_test_drop <- function(conn, table) {
  .frs_validate_identifier(table, "test table")
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", table))
  invisible(NULL)
}


#' Transform sf result to a target CRS
#'
#' @param x An `sf` object.
#' @param crs Target CRS (integer EPSG code, character proj4/WKT, or
#'   `sf::st_crs()` object). `NULL` returns `x` unchanged.
#' @return `x`, optionally transformed.
#' @noRd
.frs_transform <- function(x, crs = NULL) {
  if (is.null(crs)) return(x)
  sf::st_transform(x, crs)
}


#' Resolve the habitat size model (cw / mad) per watershed group
#'
#' Looks up each watershed group in a bcfishpass-style
#' `parameters_habitat_method.csv` table. Groups missing from the table
#' (or `NA`, e.g. custom-network rows) default to `"cw"` (fresh#220).
#'
#' @param wsg_codes Character. Watershed group codes to resolve.
#' @param params_method Data frame with `watershed_group_code` and
#'   `model` columns. `model` must be `"cw"` or `"mad"`.
#' @return Named character vector of models, names = `wsg_codes`.
#' @noRd
.frs_habitat_models <- function(wsg_codes, params_method) {
  if (!is.data.frame(params_method) ||
      !all(c("watershed_group_code", "model") %in% names(params_method))) {
    stop("params_method must be a data frame with columns ",
         "watershed_group_code and model", call. = FALSE)
  }
  pm_model <- as.character(params_method$model)
  bad <- setdiff(unique(pm_model), c("cw", "mad"))
  if (length(bad) > 0) {
    stop(sprintf('params_method model must be "cw" or "mad", got: %s',
                 paste(bad, collapse = ", ")), call. = FALSE)
  }
  pm_wsg <- as.character(params_method$watershed_group_code)
  dup <- unique(pm_wsg[duplicated(pm_wsg)])
  if (length(dup) > 0) {
    stop(sprintf("params_method has duplicate watershed_group_code: %s",
                 paste(dup, collapse = ", ")), call. = FALSE)
  }
  wsg_codes <- as.character(wsg_codes)
  # incomparables: an NA key in params_method must not claim NULL-group rows
  models <- pm_model[match(wsg_codes, pm_wsg, incomparables = NA)]
  models[is.na(models)] <- "cw"
  stats::setNames(models, wsg_codes)
}


#' Which Size Model Each Watershed Group Is Classified On
#'
#' Habitat rules test stream size by channel width (`"cw"`) or by mean annual
#' discharge (`"mad"`), and a table says which for each watershed group. This
#' is the lookup [frs_habitat_classify()] makes for its `params_method`, for
#' code that has to know the model without classifying.
#'
#' A group the table does not list is `"cw"`, and so is a missing group code.
#'
#' @param wsg_codes Character. Watershed group codes to look up.
#' @param params_method Data frame with columns `watershed_group_code` and
#'   `model`, one row per group, such as the bundled
#'   `parameters_habitat_method.csv`. A `model` other than `"cw"` or `"mad"`,
#'   or a group listed twice, is an error.
#' @return Character vector of `"cw"` and `"mad"`, one per element of
#'   `wsg_codes` and named by it.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' # The bundled table puts every group on channel width
#' method <- utils::read.csv(system.file("extdata",
#'   "parameters_habitat_method.csv", package = "fresh"))
#' frs_habitat_models(c("BULK", "MORR"), method)
#'
#' # Put the Bulkley on discharge; a group that is not listed stays on width
#' method <- data.frame(watershed_group_code = "BULK", model = "mad")
#' frs_habitat_models(c("BULK", "MORR"), method)
frs_habitat_models <- function(wsg_codes, params_method) {
  .frs_habitat_models(wsg_codes, params_method)
}


#' Combine per-model habitat predicates on watershed_group_code
#'
#' When every watershed group resolves to one model, returns that
#' model's predicates untouched (cw-only SQL is unchanged). When models
#' are mixed, each predicate becomes
#' `CASE WHEN s.watershed_group_code IN (<mad groups>) THEN (<mad>) ELSE
#' (<cw>) END`, so rows outside the listed groups (including NULL
#' `watershed_group_code`) use cw (fresh#220).
#'
#' @param preds_by_model Named list (`cw`, `mad`) of predicate lists from
#'   [frs_habitat_predicates()]. Entries for unused models may be NULL.
#' @param models Named character vector from [.frs_habitat_models()].
#' @return A predicate list with the same names as the inputs.
#' @noRd
.frs_preds_by_model <- function(preds_by_model, models) {
  wsg_mad <- names(models)[models == "mad"]
  if (length(wsg_mad) == 0) return(preds_by_model$cw)
  if (length(wsg_mad) == length(models)) return(preds_by_model$mad)
  in_sql <- paste(vapply(wsg_mad, .frs_quote_string, character(1)),
                  collapse = ", ")
  cw <- preds_by_model$cw
  mad <- preds_by_model$mad
  stats::setNames(lapply(names(cw), function(k) {
    sprintf(
      "CASE WHEN s.watershed_group_code IN (%s) THEN (%s) ELSE (%s) END",
      in_sql, mad[[k]], cw[[k]])
  }), names(cw))
}
