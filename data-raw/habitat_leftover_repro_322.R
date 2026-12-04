#!/usr/bin/env Rscript
# Reproduce fresh#300 on tables current code builds, and count what a
# leftover row's id_segment names afterwards.
#
#   Rscript data-raw/habitat_leftover_repro_322.R [out_dir]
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
# Its tables are dropped at the end.

suppressMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[[1]] else "data-raw/logs/habitat_key_322"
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
