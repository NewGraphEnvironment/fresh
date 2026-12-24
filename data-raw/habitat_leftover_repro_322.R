#!/usr/bin/env Rscript
# Reproduce fresh#300 on tables current code builds, and count what a
# leftover row's id_segment names afterwards.
#
#   Rscript data-raw/habitat_leftover_repro_322.R [out_dir] [label]
#
# Two frs_habitat() runs over the Richfield Creek subtree, each with its own
# label (so each keeps its own working streams table), into ONE shared
# to_habitat, with to_streams = NULL: the first for coho and bull trout, the
# second for coho alone. Their access thresholds differ in
# inst/extdata/parameters_fresh.csv, so the two runs cut the network at
# different gradient classes. The second run replaces coho's rows on its
# ground and leaves bull trout's, which then carry the first run's ids.
#
# Each leftover bull trout row is classed against the second run's streams
# table by (linear_feature_id, id_segment), with the measures of the segment
# it was written for taken from the first run's streams table:
#   no_match      no current segment has that id on that parent
#   start_only    a current segment has it, starting at the same measure but
#                 ending elsewhere -- the misreading fresh#300 is about: a
#                 reader keyed on the id, or on the start, takes it for a
#                 different stretch
#   other_start   a current segment has it, starting elsewhere
#   full          a current segment has it, with both measures equal
#
# Writes <out_dir>/repro_300.csv (committed: no schema names, only counts).
#
# Then it asks what each reader does with those rows, the way a caller meets
# them: frs_cluster(species = NULL), frs_habitat_overlay() with a bridge,
# frs_order_child() and frs_habitat_connect(), each against the second run's
# streams table, on its own copy of the habitat table set up so that the
# reader changes every bull trout row it matches to a segment. A changed row
# is therefore a matched row. The rows are classed by the segment each was
# written for (its measures in the first run's streams table):
#   same_extent   the second run holds that very segment, whatever its id
#   start_only    as above
#   gone          neither: no current segment is that stretch, and none has
#                 its id with the same start
# Writes <out_dir>/repro_300_readers_<label>.csv, label "before" (default) on
# the code before the extent match and "after" on the code with it.
#
# Its tables are dropped at the end.

suppressMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[[1]] else "data-raw/logs/habitat_key_322"
label <- if (length(args) >= 2) args[[2]] else "before"
stopifnot(label %in% c("before", "after"))
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

conn <- frs_db_conn()
withr::defer(DBI::dbDisconnect(conn), envir = globalenv())
invisible(DBI::dbExecute(conn, "SET statement_timeout = 1800000"))
invisible(DBI::dbExecute(conn, "SET lock_timeout = 60000"))

aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"
run_id <- paste0("r", format(Sys.time(), "%H%M%S"))
lab1 <- paste0(run_id, "_a")
lab2 <- paste0(run_id, "_b")
hab <- .frs_working(paste0("habitat_", run_id))
s1 <- .frs_working(paste0("streams_", lab1))
s2 <- .frs_working(paste0("streams_", lab2))
drop_all <- function() {
  t <- DBI::dbGetQuery(conn, sprintf(
    "SELECT n.nspname || '.' || c.relname AS t FROM pg_class c
     JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE c.relkind = 'r' AND n.nspname = %s AND c.relname LIKE %s",
    .frs_quote_string(sub("\\..*$", "", hab)),
    .frs_quote_string(paste0("%", run_id, "%"))))$t
  for (x in t) DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", x))
}
withr::defer(drop_all(), envir = globalenv())

r1 <- frs_habitat(conn, aoi = aoi, species = c("CO", "BT"), label = lab1,
                  to_streams = NULL, to_habitat = hab, verbose = FALSE)
r2 <- frs_habitat(conn, aoi = aoi, species = "CO", label = lab2,
                  to_streams = NULL, to_habitat = hab, verbose = FALSE)
cat("Segments: run 1", sum(r1$n_segments), " run 2", sum(r2$n_segments), "\n")
if (sum(r1$n_segments) == sum(r2$n_segments)) {
  stop("the two runs cut the AOI alike; this reproduction shows nothing")
}

res <- DBI::dbGetQuery(conn, sprintf(
  "SELECT
     count(*)::int AS n_bt_rows,
     count(*) FILTER (WHERE b.id_segment IS NULL)::int AS no_match,
     count(*) FILTER (WHERE b.id_segment IS NOT NULL
       AND b.downstream_route_measure = a.downstream_route_measure
       AND b.upstream_route_measure <> a.upstream_route_measure)::int AS start_only,
     count(*) FILTER (WHERE b.id_segment IS NOT NULL
       AND b.downstream_route_measure <> a.downstream_route_measure)::int AS other_start,
     count(*) FILTER (WHERE b.id_segment IS NOT NULL
       AND b.downstream_route_measure = a.downstream_route_measure
       AND b.upstream_route_measure = a.upstream_route_measure)::int AS full_match
   FROM %s h
   JOIN %s a ON a.linear_feature_id = h.linear_feature_id
     AND a.id_segment = h.id_segment
   LEFT JOIN %s b ON b.linear_feature_id = h.linear_feature_id
     AND b.id_segment = h.id_segment
   WHERE h.species_code = 'BT'", hab, s1, s2))
res$n_seg_run1 <- sum(r1$n_segments)
res$n_seg_run2 <- sum(r2$n_segments)
res$n_co_rows <- DBI::dbGetQuery(conn, sprintf(
  "SELECT count(*)::int AS n FROM %s WHERE species_code = 'CO'", hab))$n
print(res)
utils::write.csv(res, file.path(out_dir, "repro_300.csv"), row.names = FALSE)

# -- The premises of a match on the extent ------------------------------------
ext <- c("linear_feature_id", "downstream_route_measure",
         "upstream_route_measure")
for (s in c(s1, s2)) {
  p <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n, count(DISTINCT (%s))::int AS n_ext,
       count(*) FILTER (WHERE downstream_route_measure IS NULL
         OR upstream_route_measure IS NULL)::int AS n_null,
       min(pg_typeof(downstream_route_measure)::text) AS t_ds,
       min(pg_typeof(upstream_route_measure)::text) AS t_us FROM %s",
    paste(ext, collapse = ", "), s))
  print(p)
  stopifnot(p$n == p$n_ext, p$n_null == 0,
            p$t_ds == "double precision", p$t_us == "double precision")
}

# -- What each reader changes --------------------------------------------------
# The class of every leftover row, by the segment it was written for.
cls <- .frs_working(paste0("cls_", run_id))
invisible(DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %s AS
   SELECT a.linear_feature_id, a.id_segment,
     CASE WHEN EXISTS (SELECT 1 FROM %s b
            WHERE b.linear_feature_id = a.linear_feature_id
              AND b.downstream_route_measure = a.downstream_route_measure
              AND b.upstream_route_measure = a.upstream_route_measure)
          THEN 'same_extent'
          WHEN EXISTS (SELECT 1 FROM %s b
            WHERE b.linear_feature_id = a.linear_feature_id
              AND b.id_segment = a.id_segment
              AND b.downstream_route_measure = a.downstream_route_measure)
          THEN 'start_only' ELSE 'gone' END AS cls
   FROM %s a", cls, s2, s2, s1)))

# The streams table as each reader needs it to act on every segment: an
# order-1 direct child of a large river, for frs_order_child().
s2x <- .frs_working(paste0("s2x_", run_id))
invisible(DBI::dbExecute(conn, sprintf("CREATE TABLE %s AS SELECT * FROM %s",
                                       s2x, s2)))
for (col in setdiff(c("stream_order", "stream_order_parent"),
                    .frs_cols_of(conn, s2x))) {
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s ADD COLUMN %s integer", s2x, col))
}
invisible(DBI::dbExecute(conn, sprintf(
  "UPDATE %s SET stream_order = 1, stream_order_parent = 9", s2x)))
known <- .frs_working(paste0("known_", run_id))
invisible(DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %s AS SELECT blue_line_key, downstream_route_measure,
     upstream_route_measure, 'BT'::text AS species_code, TRUE AS spawning
   FROM %s", known, s2)))

params <- frs_params(csv = system.file("extdata",
  "parameters_habitat_thresholds.csv", package = "fresh"))
params_fresh <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
  package = "fresh"), stringsAsFactors = FALSE)
readers <- list(
  # Rearing everywhere and no spawning: every cluster is disconnected, so a
  # matched row loses its rearing.
  cluster = list(set = "spawning = FALSE, rearing = TRUE", col = "rearing",
    run = function(h) frs_cluster(conn, s2x, h, species = NULL,
                                  verbose = FALSE)),
  overlay = list(set = "spawning = FALSE, rearing = FALSE", col = "spawning",
    run = function(h) frs_habitat_overlay(conn, from = known, to = h,
      bridge = s2x, habitat_types = "spawning", verbose = FALSE)),
  order_child = list(set = "accessible = TRUE, rearing = FALSE",
    col = "rearing",
    run = function(h) frs_order_child(conn, s2x, h, species = "BT",
                                      verbose = FALSE)),
  connect = list(set = "spawning = FALSE, rearing = TRUE", col = "rearing",
    run = function(h) frs_habitat_connect(conn, s2x, h, species = "BT",
      params = params, params_fresh = params_fresh, verbose = FALSE)))
out <- lapply(names(readers), function(nm) {
  r <- readers[[nm]]
  h <- .frs_working(paste0("h_", nm, "_", run_id))
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s AS SELECT * FROM %s", h, hab))
  DBI::dbExecute(conn, sprintf("UPDATE %s SET %s", h, r$set))
  was <- DBI::dbGetQuery(conn, sprintf(
    "SELECT bool_and(%s) AS b FROM %s WHERE species_code = 'BT'", r$col, h))$b
  r$run(h)
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT c.cls, count(*)::int AS n_rows,
       count(*) FILTER (WHERE h.%s IS DISTINCT FROM %s)::int AS n_changed
     FROM %s h JOIN %s c USING (linear_feature_id, id_segment)
     WHERE h.species_code = 'BT' GROUP BY 1 ORDER BY 1", r$col,
    if (was) "TRUE" else "FALSE", h, cls))
  cbind(reader = nm, n)
})
out <- do.call(rbind, out)
print(out)
utils::write.csv(out, file.path(out_dir,
  sprintf("repro_300_readers_%s.csv", label)), row.names = FALSE)
