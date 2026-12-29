# Which load of wet's monthly discharge a near-river check reads (#420).
#
# Sourced by near_river_check.R and near_river_measure_check.R. wet's build of
# 2026-12-27 changed the annual flow on some segments and added the column
# `area_source`. A check therefore names the load it read, and stops on a table
# without that column unless the older load is asked for (NR_OLD_LOAD=1).
#
# `table` and `load_table` are "schema.table". Each part is quoted, so its case
# is kept.

nr_quoted <- function(conn, table) {
  part <- strsplit(table, ".", fixed = TRUE)[[1]]
  stopifnot(length(part) == 2L, all(nzchar(part)))
  as.character(DBI::dbQuoteIdentifier(conn,
    DBI::Id(schema = part[1], table = part[2])))
}

# One row, or none when the table is not there. pg_attribute by oid, so the
# answer is about the table Postgres resolves, a session temp table included.
nr_table_read <- function(conn, table) {
  DBI::dbGetQuery(conn,
    "SELECT n.nspname AS schema,
       obj_description(c.oid, 'pg_class') AS comment,
       EXISTS (SELECT 1 FROM pg_attribute a WHERE a.attrelid = c.oid
         AND a.attname = 'area_source' AND a.attnum > 0
         AND NOT a.attisdropped) AS area_source
     FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = to_regclass($1)", params = list(nr_quoted(conn, table)))
}

# Stops before a check writes anything: on a table that is not there, and on a
# load from before `area_source` unless `allow_old` is TRUE.
nr_load_guard <- function(conn, table, allow_old) {
  found <- nr_table_read(conn, table)
  if (nrow(found) == 0) {
    stop(table, " does not exist: load wet's monthly discharge first.",
         call. = FALSE)
  }
  if (!found$area_source && !isTRUE(allow_old)) {
    load <- nr_load_stamp(conn, table)
    stop(table, " has no area_source column: it holds a load from before ",
         "wet's build of 2026-12-27, whose annual flow is not that build's. ",
         "Set NR_OLD_LOAD=1 to run on it. A reload drops the table, so copy ",
         "its annual flow first if it is still needed. The load it holds:\n",
         paste0("  ", names(load), ": ", load, collapse = "\n"),
         call. = FALSE)
  }
  invisible(TRUE)
}

# The load as a named character vector, from wet's record of it (`wet_load`, one
# row per loaded part, beside the table unless `load_table` says otherwise). With
# no record for the monthly historical load, from the table's own comment.
nr_load_stamp <- function(conn, table, load_table = NULL) {
  found <- nr_table_read(conn, table)
  stopifnot(nrow(found) == 1L)
  if (is.null(load_table)) load_table <- paste0(found$schema, ".wet_load")
  out <- c(area_source = if (found$area_source) {
    "present"
  } else {
    "absent (a load from before wet's build of 2026-12-27)"
  })

  has_record <- DBI::dbGetQuery(conn, "SELECT to_regclass($1) IS NOT NULL AS x",
    params = list(nr_quoted(conn, load_table)))$x
  parts <- 0L
  if (has_record) {
    utc <- function(x) {
      sprintf(paste0("coalesce(to_char(%s AT TIME ZONE 'UTC', ",
                     "'YYYY-MM-DD\"T\"HH24:MI:SS\"Z\"'), 'not recorded')"), x)
    }
    record <- DBI::dbGetQuery(conn, paste0(
      "SELECT count(*)::int AS parts,
         to_char(sum(rows), 'FM999999999999999') AS rows,
         ", utc("min(built)"), " AS built_earliest,
         ", utc("max(built)"), " AS built_latest,
         string_agg(DISTINCT coalesce(wet_commit, 'not recorded'), ', ')
           AS wet_commit,
         string_agg(DISTINCT coalesce(recipe_id, 'not recorded'), ', ')
           AS recipe_id,
         ", utc("max(loaded_at)"), " AS loaded_at_latest,
         string_agg(DISTINCT coalesce(subset, 'none'), ' | ') AS subset
       FROM ", nr_quoted(conn, load_table), "
       WHERE dataset = 'discharge/fwa/v1/segment_monthly'
         AND scenario = 'historical'"))
    parts <- record$parts
  }

  if (parts > 0L) {
    fields <- c("built_earliest", "built_latest", "wet_commit", "recipe_id",
                "loaded_at_latest", "parts", "rows", "subset")
    out <- c(out, source = load_table,
             vapply(record[fields], as.character, character(1)))
  } else {
    comment <- if (is.na(found$comment)) {
      "not recorded (the table has no comment)"
    } else {
      gsub("[\r\n]+", " ", found$comment)
    }
    out <- c(out, source = paste("comment on", table), comment = comment)
    if (!is.na(found$comment) &&
          !grepl("scenario historical last loaded", comment, fixed = TRUE)) {
      out <- c(out, note = paste(
        "the comment names only the scenario loaded last, and it does not",
        "name historical, which the check reads"))
    }
  }
  out
}

# The folder a check writes to: the environment variable `var` when set, so a
# rerun can write beside the tracked record, else `default`.
nr_out_dir <- function(default, var) {
  out <- Sys.getenv(var)
  if (!nzchar(out)) out <- default
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  stopifnot(dir.exists(out))
  out
}
