# Probe for #423 Phase 2: at each call of a function that writes the measure
# form of FWA_Upstream(), compare it with the 4-argument form on the tables the
# call reads, pairs on different blue lines.
#
# Kept as the record of the run planning files cite; it is not maintained. Run it
# from the repo root against the docker/ fwapg. It runs the whole test suite.
Sys.setenv(PGHOST = "localhost", PGPORT = "5432", PGDATABASE = "fwapg",
           PGUSER = "postgres", PGPASSWORD = "postgres")
Sys.setenv(NOT_CRAN = "true")
devtools::load_all(".", quiet = TRUE)
ns <- asNamespace("fresh")
out <- tempfile("probe_423_", fileext = ".tsv")
message("probe log: ", out)
cat("", file = out)
.cap <- function(conn, ta, tb, caller, wa = "wscode_ltree", la = "localcode_ltree",
                 wb = wa, lb = la) {
  if (!inherits(conn, "DBIConnection")) return(invisible())
  where <- "?"
  for (i in rev(seq_len(sys.nframe()))) {
    s <- attr(sys.call(i), "srcref")
    f <- if (!is.null(s)) attr(s, "srcfile")$filename else NULL
    if (!is.null(f) && grepl("(test|helper)-", f)) {
      where <- paste0(basename(f), ":", s[1]); break
    }
  }
  msg <- tryCatch({
    n <- DBI::dbGetQuery(conn, sprintf(
      "SELECT (SELECT count(*) FROM %s)::int a, (SELECT count(*) FROM %s)::int b", ta, tb))
    if (max(n$a, n$b) > 1500) {
      sprintf("skipped\t%d x %d rows", n$a, n$b)
    } else {
      d <- DBI::dbGetQuery(conn, sprintf(
        "SELECT x8, x4, bl IS NULL AS second_nocode, al IS NULL AS first_nocode,
                aw = bw AND al = bl AS same_codes, count(*)::int AS n
         FROM (SELECT a.%3$s AS aw, a.%4$s AS al, b.%5$s AS bw, b.%6$s AS bl,
                coalesce(whse_basemapping.fwa_upstream(a.blue_line_key, a.downstream_route_measure, a.%3$s, a.%4$s,
                  b.blue_line_key, b.downstream_route_measure, b.%5$s, b.%6$s), false) x8,
                coalesce(whse_basemapping.fwa_upstream(a.%3$s, a.%4$s, b.%5$s, b.%6$s), false) x4
           FROM %1$s a, %2$s b WHERE a.blue_line_key <> b.blue_line_key) p
         GROUP BY 1, 2, 3, 4, 5", ta, tb, wa, la, wb, lb))
      k <- d[d$x8 != d$x4, ]
      kinds <- sprintf("8=%s 4=%s second_nocode=%s first_nocode=%s same_codes=%s n=%d",
                       k$x8, k$x4, k$second_nocode, k$first_nocode, k$same_codes, k$n)
      sprintf("cross=%d differ=%d\t%s", sum(d$n), sum(k$n), paste(kinds, collapse = "; "))
    }
  }, error = function(e) paste0("error\t", gsub("[\n\t]", " ", conditionMessage(e))))
  cat(sprintf("%s\t%s\t%s\n", caller, where, msg), file = out, append = TRUE)
}
for (fn in c(".frs_cluster_upstream", ".frs_cluster_both")) {
  suppressMessages(trace(fn, tracer = bquote((.(.cap))(conn, table, table, .(fn))),
                         where = ns, print = FALSE))
}
suppressMessages(trace("frs_barriers_minimal",
  tracer = bquote((.(.cap))(conn, from, from, "frs_barriers_minimal")),
  where = ns, print = FALSE))
suppressMessages(trace("frs_network_features",
  tracer = bquote(if (!missing(direction) && identical(direction, "upstream"))
    (.(.cap))(conn, segments, features, "frs_network_features",
              segments_wscode_col, segments_localcode_col,
              features_wscode_col, features_localcode_col)),
  where = ns, print = FALSE))
r <- as.data.frame(testthat::test_dir("tests/testthat", package = "fresh",
                                      load_package = "none", reporter = "summary",
                                      stop_on_failure = FALSE))
cat("\nFILES", length(unique(r$file)), "failed", sum(r$failed > 0 | r$error),
    "skipped", sum(r$skipped), "passed", sum(r$passed), "\n")
print(r[r$failed > 0 | r$error, c("file", "test")])
cat("\nSKIPPED\n"); print(r[r$skipped, c("file", "test")], right = FALSE)
