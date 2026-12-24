#!/usr/bin/env Rscript
# Audit the unique key fresh#322 enforces, and the leftover rows fresh#300
# describes, on every streams-, habitat- and near_river-shaped table one
# database holds.
#
#   Rscript data-raw/habitat_key_audit_322.R [out_dir] [db_label] [extent]
#
# With `extent` as the third argument only Part 4 runs.
#
# Connects through frs_db_conn() (set PG* first to aim it elsewhere), and
# writes into out_dir (default data-raw/logs/habitat_key_322/), each file
# prefixed with db_label (default "db") so two databases' runs sit side by
# side. **Only the files ending in _summary.csv, _pairs_summary.csv,
# _extent_summary.csv and _order.csv are committed.** The per-table files name every schema on the
# instance, and this is a public repository; the summaries carry every number
# the findings cite, and this script re-derives the detail on demand.
#
# Part 1, the candidate key (<label>_tables.csv, <label>_summary.csv): per
# table, duplicate groups under the key fresh enforces --
#   streams      (linear_feature_id, id_segment)
#   habitat      (linear_feature_id, id_segment, species_code)
#   near_river   (linear_feature_id, id_segment, measure, threshold, distance_max)
# with (id_segment, watershed_group_code) in place of the first two columns on
# a table with no linear_feature_id -- and under fresh#218's pair,
# (id_segment, watershed_group_code) plus the same extra columns. Counted among
# rows with no NULL key column, as a unique index would; the NULLs are counted
# beside it. Also which unique index or primary key the table already carries.
# Split by who numbered the table: a table where some row has
# id_segment = linear_feature_id was numbered by fresh (.frs_add_id_segment()
# gives a base row its parent's id); one where none has, by link (1..n per
# table). A table with no linear_feature_id cannot be told apart and is its
# own set.
#
# Part 2, leftover rows (<label>_pairs.csv, <label>_pairs_summary.csv): a
# habitat or near_river table paired with a streams table by name alone
# (<x> with <x>_habitat, <x>_habitat_near_river and <x>_near_river). Per pair, the share of
# rows that match a streams row on the key, so a wrong pairing shows as a share
# near zero rather than as leftovers; the rows that match none; and, for a
# habitat table, the parents where one species' set of id_segment values
# differs from the streams table's. A leftover row whose id happens to match a
# current streams row is invisible to this: it is counted as a match.
#
# Part 3 (<label>_order.csv): for each non-empty table named `streams` (link's
# persist shape, fresh.streams among them), whether id_segment follows (blue_line_key,
# downstream_route_measure) order within each group, as link's
# row_number() assigns it -- the correction research/id_segment_identity.md
# makes to "written by an earlier pipeline".
#
# Part 4 (<label>_extent.csv, <label>_extent_summary.csv): the premises of a
# match on the extent (linear_feature_id, downstream_route_measure,
# upstream_route_measure). Per streams-shaped table carrying the three
# columns: rows with a NULL in either measure, groups of rows sharing one
# extent, and whether both measures are double precision. A table with either
# defect cannot be classified into a table keyed on the extent. Beside it, the
# habitat- and near_river-shaped tables that hold rows and carry no unique
# index or primary key, or fresh's own alone: the older tables a run gives the
# two measure columns to.

suppressMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[[1]] else "data-raw/logs/habitat_key_322"
db_label <- if (length(args) >= 2) args[[2]] else "db"
if (!grepl("^[a-z0-9_]+$", db_label)) stop("db_label: lower case, digits, _")
extent_only <- length(args) >= 3 && identical(args[[3]], "extent")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
out <- function(name) file.path(out_dir, paste0(db_label, "_", name))

conn <- frs_db_conn()
# on.exit() at a script's top level never fires (code-check-r.md).
withr::defer(DBI::dbDisconnect(conn), envir = globalenv())
invisible(DBI::dbExecute(conn, "SET statement_timeout = 1800000"))
invisible(DBI::dbExecute(conn, "SET lock_timeout = 60000"))
cat("Database:", DBI::dbGetQuery(conn, "SELECT current_database() AS d")$d,
    " run at", format(Sys.time(), tz = "UTC", usetz = TRUE), "\n")

# -- Candidate tables, by the columns that identify each shape ---------------
cand <- DBI::dbGetQuery(conn, "
  WITH cols AS (
    SELECT n.nspname AS sch, c.relname AS tbl, c.oid AS oid, a.attname AS col
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_attribute a ON a.attrelid = c.oid
    WHERE c.relkind IN ('r', 'p')
      AND a.attnum > 0 AND NOT a.attisdropped
      AND n.nspname NOT LIKE 'pg\\_%' AND n.nspname <> 'information_schema'
  )
  SELECT sch, tbl, oid::bigint AS oid,
    bool_or(col = 'linear_feature_id') AS has_lfid,
    CASE
      WHEN bool_or(col = 'species_code') THEN 'habitat'
      WHEN bool_or(col = 'dist_m') THEN 'near_river'
      ELSE 'streams'
    END AS shape
  FROM cols
  GROUP BY sch, tbl, oid
  HAVING bool_or(col = 'id_segment')
     AND bool_or(col = 'watershed_group_code')
     AND (
       (bool_or(col = 'species_code') AND bool_or(col = 'accessible')
          AND bool_or(col = 'spawning') AND bool_or(col = 'rearing'))
       OR
       (bool_or(col = 'measure') AND bool_or(col = 'threshold')
          AND bool_or(col = 'distance_max') AND bool_or(col = 'dist_m'))
       OR
       (bool_or(col = 'blue_line_key')
          AND bool_or(col = 'downstream_route_measure')
          AND bool_or(col = 'wscode_ltree')
          AND NOT bool_or(col = 'species_code'))
     )
  ORDER BY sch, tbl")
cat("Candidate tables:", nrow(cand), "\n")
print(table(cand$shape))

extra_of <- function(shape) {
  switch(shape, streams = character(), habitat = "species_code",
         near_river = c("measure", "threshold", "distance_max"))
}
# Every count is fetched as double precision: RPostgres returns bigint as
# integer64, which ifelse() and rbind() turn into near-zero doubles that sum
# to 0 (code-check-r.md, "A database driver's value is not a base R type").
qid <- function(sch, tbl) {
  paste0(DBI::dbQuoteIdentifier(conn, sch), ".",
         DBI::dbQuoteIdentifier(conn, tbl))
}
dup_count <- function(q, key) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::double precision AS n_groups, coalesce(sum(n), 0)::double precision AS n_rows
     FROM (SELECT count(*) AS n FROM %s WHERE %s GROUP BY %s HAVING count(*) > 1) d",
    q, paste(key, "IS NOT NULL", collapse = " AND "),
    paste(key, collapse = ", ")))
}

# Unique indexes per candidate, by columns (never by name).
uidx <- DBI::dbGetQuery(conn, "
  SELECT i.indrelid::bigint AS oid, i.indisprimary AS pk,
    array_to_string(ARRAY(
      SELECT a.attname FROM unnest(i.indkey) WITH ORDINALITY k(attnum, ord)
      JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
      WHERE k.ord <= i.indnkeyatts
      ORDER BY k.ord), ',') AS cols
  FROM pg_index i
  WHERE i.indisunique AND i.indisvalid AND i.indpred IS NULL
    AND i.indexprs IS NULL")

# -- Part 4 ------------------------------------------------------------------
# First in the file because it stands alone: with `extent` nothing below runs.
cols_of <- function(sch, tbl) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT a.attname AS col, format_type(a.atttypid, NULL) AS type
     FROM pg_attribute a WHERE a.attrelid = to_regclass(%s)
       AND a.attnum > 0 AND NOT a.attisdropped",
    .frs_quote_string(as.character(qid(sch, tbl)))))
}
numbered_by <- function(q, has_lfid) {
  if (!has_lfid) return("no_lfid")
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::double precision AS n,
            bool_or(id_segment::bigint = linear_feature_id) AS f FROM %s", q))
  if (n$n == 0) "empty" else if (isTRUE(n$f)) "fresh" else "link"
}
ext_rows <- lapply(which(cand$shape == "streams"), function(i) {
  q <- qid(cand$sch[i], cand$tbl[i])
  cc <- cols_of(cand$sch[i], cand$tbl[i])
  need <- c("linear_feature_id", "downstream_route_measure",
            "upstream_route_measure")
  has <- all(need %in% cc$col)
  d <- data.frame(table = as.character(q), has_extent = has,
                  numbered_by = numbered_by(q, cand$has_lfid[i]),
                  n_rows = NA_real_, n_null = NA_real_, dup_groups = NA_real_,
                  dbl = NA)
  if (!has) return(d)
  r <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::double precision AS n_rows,
       count(*) FILTER (WHERE downstream_route_measure IS NULL
         OR upstream_route_measure IS NULL)::double precision AS n_null
     FROM %s", q))
  d$n_rows <- r$n_rows
  d$n_null <- r$n_null
  d$dup_groups <- dup_count(q, need)$n_groups
  d$dbl <- all(cc$type[match(need[-1], cc$col)] == "double precision")
  d
})
ext <- do.call(rbind, ext_rows)
utils::write.csv(ext, out("extent.csv"), row.names = FALSE)
old_rows <- lapply(which(cand$shape != "streams"), function(i) {
  q <- qid(cand$sch[i], cand$tbl[i])
  cc <- cols_of(cand$sch[i], cand$tbl[i])$col
  u <- uidx$cols[uidx$oid == cand$oid[i]]
  # fresh's own keys: the one on the id, and the one on the extent
  ours <- lapply(list(
    if (cand$has_lfid[i]) c("linear_feature_id", "id_segment") else
      c("id_segment", "watershed_group_code"),
    c("linear_feature_id", "downstream_route_measure",
      "upstream_route_measure")), c, extra_of(cand$shape[i]))
  owner <- !all(vapply(strsplit(u, ","), function(k) {
    any(vapply(ours, setequal, logical(1), k))
  }, logical(1)))
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::double precision AS n FROM %s", q))$n
  data.frame(shape = cand$shape[i], has_lfid = cand$has_lfid[i],
             has_measures = all(c("downstream_route_measure",
                                  "upstream_route_measure") %in% cc),
             owner_key = owner, n_rows = n)
})
old <- do.call(rbind, old_rows)
ext_sum <- rbind(
  do.call(rbind, lapply(split(ext, list(ext$has_extent, ext$numbered_by),
                              drop = TRUE), function(d) data.frame(
    shape = "streams", has_lfid = d$numbered_by[1] != "no_lfid",
    has_measures = d$has_extent[1], numbered_by = d$numbered_by[1],
    owner_key = NA, n_tables = nrow(d), n_rows = sum(d$n_rows),
    n_rows_null_measure = sum(d$n_null), dup_extent_groups = sum(d$dup_groups),
    n_tables_not_double = sum(!d$dbl)))),
  if (!is.null(old)) {
    old <- old[old$n_rows > 0, , drop = FALSE]
    do.call(rbind, lapply(split(old, list(old$shape, old$has_lfid,
      old$has_measures, old$owner_key), drop = TRUE), function(d) data.frame(
        shape = d$shape[1], has_lfid = d$has_lfid[1],
        has_measures = d$has_measures[1], numbered_by = NA,
        owner_key = d$owner_key[1], n_tables = nrow(d), n_rows = sum(d$n_rows),
        n_rows_null_measure = NA, dup_extent_groups = NA,
        n_tables_not_double = NA)))
  })
rownames(ext_sum) <- NULL
utils::write.csv(ext_sum, out("extent_summary.csv"), row.names = FALSE)
cat("\nPart 4, the extent key's premises, and the older tables:\n")
print(ext_sum)
if (extent_only) quit(save = "no")

# -- Part 1 ------------------------------------------------------------------
rows <- vector("list", nrow(cand))
for (i in seq_len(nrow(cand))) {
  q <- qid(cand$sch[i], cand$tbl[i])
  shape <- cand$shape[i]
  ex <- extra_of(shape)
  key_fresh <- if (cand$has_lfid[i]) {
    c("linear_feature_id", "id_segment", ex)
  } else {
    c("id_segment", "watershed_group_code", ex)
  }
  key_pair <- c("id_segment", "watershed_group_code", ex)
  res <- tryCatch({
    n <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::double precision AS n_rows,
              count(DISTINCT watershed_group_code)::int AS n_groups,
              count(*) FILTER (WHERE id_segment IS NULL)::double precision AS n_null_seg,
              count(*) FILTER (WHERE watershed_group_code IS NULL)::double precision AS n_null_wsg,
              %s AS n_null_lfid,
              %s AS fresh_numbered
       FROM %s", if (cand$has_lfid[i]) {
         "count(*) FILTER (WHERE linear_feature_id IS NULL)::double precision"
       } else "NULL::double precision",
       if (cand$has_lfid[i]) {
         "bool_or(id_segment::bigint = linear_feature_id)"
       } else "NULL::boolean", q))
    df <- dup_count(q, key_fresh)
    dp <- dup_count(q, key_pair)
    u <- uidx[uidx$oid == cand$oid[i], , drop = FALSE]
    has_exact <- any(vapply(strsplit(u$cols, ","), function(cc)
      length(cc) == length(key_fresh) && setequal(cc, key_fresh), logical(1)))
    data.frame(
      table = paste0(cand$sch[i], ".", cand$tbl[i]), shape = shape,
      has_lfid = cand$has_lfid[i],
      numbered_by = if (!cand$has_lfid[i]) "no_lfid" else
        if (isTRUE(n$fresh_numbered)) "fresh" else
        if (n$n_rows == 0) "empty" else "link",
      n_rows = n$n_rows, n_groups = n$n_groups,
      n_null_seg = n$n_null_seg, n_null_wsg = n$n_null_wsg,
      n_null_lfid = n$n_null_lfid,
      dup_groups_key = df$n_groups, dup_rows_key = df$n_rows,
      dup_groups_pair = dp$n_groups, dup_rows_pair = dp$n_rows,
      unique_idx = if (nrow(u) == 0) "none" else
        paste0(ifelse(u$pk, "pk(", "uq("), u$cols, ")", collapse = ";"),
      has_key_idx = has_exact,
      stringsAsFactors = FALSE)
  }, error = function(e) {
    cat("  SKIP ", q, ": ", conditionMessage(e), "\n", sep = "")
    NULL
  })
  rows[[i]] <- res
}
tables <- do.call(rbind, rows)
if (is.null(tables) || nrow(tables) == 0) {
  stop("no streams-, habitat- or near_river-shaped table could be read",
       call. = FALSE)
}
utils::write.csv(tables, out("tables.csv"), row.names = FALSE)

summ <- do.call(rbind, lapply(
  split(tables, list(tables$shape, tables$numbered_by), drop = TRUE),
  function(d) data.frame(
    shape = d$shape[[1]], numbered_by = d$numbered_by[[1]],
    n_tables = nrow(d), n_multi_group = sum(d$n_groups > 1),
    n_rows = sum(d$n_rows),
    n_rows_null_key_col = sum(d$n_null_seg + d$n_null_wsg +
                              ifelse(is.na(d$n_null_lfid), 0, d$n_null_lfid)),
    n_tables_dup_key = sum(d$dup_groups_key > 0),
    dup_groups_key = sum(d$dup_groups_key),
    n_tables_dup_pair = sum(d$dup_groups_pair > 0),
    dup_groups_pair = sum(d$dup_groups_pair),
    n_tables_any_unique = sum(d$unique_idx != "none"),
    n_tables_key_idx = sum(d$has_key_idx),
    stringsAsFactors = FALSE)))
rownames(summ) <- NULL
utils::write.csv(summ, out("summary.csv"), row.names = FALSE)
cat("\nPart 1, by shape and numbering:\n")
print(summ)

# -- Part 2 ------------------------------------------------------------------
streams <- tables[tables$shape == "streams", , drop = FALSE]
others <- tables[tables$shape != "streams", , drop = FALSE]
stem <- sub("_(habitat(_near_river)?|near_river)$", "", others$table)
pair_rows <- list()
for (j in seq_len(nrow(others))) {
  s <- streams[streams$table == stem[j], , drop = FALSE]
  if (nrow(s) != 1 || others$table[j] == stem[j]) next
  hp <- strsplit(others$table[j], ".", fixed = TRUE)[[1]]
  sp <- strsplit(s$table, ".", fixed = TRUE)[[1]]
  qh <- qid(hp[1], hp[2])
  qs <- qid(sp[1], sp[2])
  lfid <- others$has_lfid[j] && s$has_lfid
  on <- if (lfid) {
    "h.linear_feature_id = s.linear_feature_id AND h.id_segment = s.id_segment
     AND h.watershed_group_code = s.watershed_group_code"
  } else {
    "h.id_segment = s.id_segment AND h.watershed_group_code = s.watershed_group_code"
  }
  r <- tryCatch({
    m <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*)::double precision AS n_rows,
              count(*) FILTER (WHERE EXISTS (
                SELECT 1 FROM %s s WHERE %s))::double precision AS n_match
       FROM %s h", qs, on, qh))
    n_parent_diff <- if (others$shape[j] == "habitat" && lfid) {
      DBI::dbGetQuery(conn, sprintf(
        "WITH hs AS (
           SELECT linear_feature_id, watershed_group_code, species_code,
                  array_agg(DISTINCT id_segment ORDER BY id_segment) AS ids
           FROM %s WHERE linear_feature_id IS NOT NULL
           GROUP BY 1, 2, 3),
         ss AS (
           SELECT linear_feature_id, watershed_group_code,
                  array_agg(DISTINCT id_segment ORDER BY id_segment) AS ids
           FROM %s GROUP BY 1, 2)
         SELECT count(*)::double precision AS n
         FROM hs JOIN ss USING (linear_feature_id, watershed_group_code)
         WHERE hs.ids <> ss.ids", qh, qs))$n
    } else NA_real_
    data.frame(shape = others$shape[j], numbered_by = s$numbered_by,
               keyed_on_lfid = lfid, n_rows = m$n_rows, n_match = m$n_match,
               n_parent_species_diff = n_parent_diff,
               table = others$table[j], streams = s$table,
               stringsAsFactors = FALSE)
  }, error = function(e) {
    cat("  SKIP pair ", qh, ": ", conditionMessage(e), "\n", sep = "")
    NULL
  })
  pair_rows[[length(pair_rows) + 1]] <- r
}
pairs <- do.call(rbind, pair_rows)
if (!is.null(pairs) && nrow(pairs) > 0) {
    pairs$share_match <- ifelse(pairs$n_rows > 0, pairs$n_match / pairs$n_rows,
                              NA_real_)
  utils::write.csv(pairs, out("pairs.csv"), row.names = FALSE)
  ps <- do.call(rbind, lapply(
    split(pairs, list(pairs$shape, pairs$numbered_by), drop = TRUE),
    function(d) data.frame(
      shape = d$shape[[1]], numbered_by = d$numbered_by[[1]],
      n_pairs = nrow(d), n_rows = sum(d$n_rows),
      n_rows_no_match = sum(d$n_rows - d$n_match),
      n_pairs_with_leftovers = sum(d$n_rows > d$n_match),
      share_match_min = if (all(is.na(d$share_match))) NA_real_ else
        min(d$share_match, na.rm = TRUE),
      n_parent_species_diff = sum(d$n_parent_species_diff, na.rm = TRUE),
      stringsAsFactors = FALSE)))
  rownames(ps) <- NULL
  utils::write.csv(ps, out("pairs_summary.csv"), row.names = FALSE)
  cat("\nPart 2, leftover rows by shape:\n")
  print(ps)
} else {
  cat("\nPart 2: no pair found by name\n")
}

# -- Part 3 ------------------------------------------------------------------
persist <- streams[grepl("\\.streams$", streams$table) & streams$n_rows > 0, ,
                   drop = FALSE]
ord_rows <- lapply(seq_len(nrow(persist)), function(k) {
  p <- strsplit(persist$table[k], ".", fixed = TRUE)[[1]]
  q <- qid(p[1], p[2])
  DBI::dbGetQuery(conn, sprintf(
    "SELECT count(DISTINCT watershed_group_code)::int AS n_groups,
            count(*)::double precision AS n_rows,
            count(*) FILTER (WHERE id_segment <> rn)::double precision AS n_out_of_order,
            count(DISTINCT watershed_group_code) FILTER (
              WHERE min_seg = 1)::int AS n_groups_start_at_1
     FROM (SELECT watershed_group_code, id_segment,
             row_number() OVER (PARTITION BY watershed_group_code
               ORDER BY blue_line_key, downstream_route_measure) AS rn,
             min(id_segment) OVER (PARTITION BY watershed_group_code) AS min_seg
           FROM %s) x", q))
})
if (length(ord_rows) > 0) {
  ord <- do.call(rbind, ord_rows)
  ord$numbered_by <- persist$numbered_by
  utils::write.csv(ord, out("order.csv"), row.names = FALSE)
  cat("\nPart 3, persisted streams numbering:\n")
  print(ord)
}
cat("\nRead", nrow(tables), "tables;", if (is.null(pairs)) 0 else nrow(pairs),
    "pairs.\n")
