# Choose the blue lines #85's live tests run over, by property, so each rule
# about exits has a line that can break it (tests/testthat/test-frs_break.R).
# Bulkley (BULK) main-flow lines, link's four classes. For each property, the
# line with the fewest sampled vertices, then the lowest blue_line_key.
#
# Run from the repo root against a database that holds fwapg:
#   Rscript data-raw/break_exits_85_lines.R
pkgload::load_all(".", quiet = TRUE)
source("tests/testthat/helper-break_exits_85.R")
conn <- frs_db_conn()

v <- b85_vertices(conn, "SELECT blue_line_key
  FROM whse_basemapping.fwa_stream_networks_sp
  WHERE watershed_group_code = 'BULK'")
tied <- unique(v$blue_line_key[duplicated(v[c("blue_line_key", "m")])])
cat("lines", length(unique(v$blue_line_key)), "vertices", nrow(v),
    "lines with two vertices at one measure", length(tied), "\n")
v <- v[!v$blue_line_key %in% tied, ]
classes <- c("1500" = 0.15, "2000" = 0.20, "2500" = 0.25, "3000" = 0.30)
v$cls <- b85_class(v$g, classes)

# Stretches of a line the walk does not sample
gaps <- DBI::dbGetQuery(conn, "SELECT blue_line_key,
    downstream_route_measure AS lo, upstream_route_measure AS hi
  FROM whse_basemapping.fwa_stream_networks_sp
  WHERE watershed_group_code = 'BULK' AND blue_line_key = watershed_key
    AND edge_type NOT IN (1000,1050,1100,1150,1250,1350,1410,2000,2300)
    AND upstream_route_measure - downstream_route_measure > 50")

props <- lapply(split(v, v$blue_line_key), function(d) {
  steep <- d$cls != 0
  if (!any(steep)) return(NULL)
  n <- nrow(d)
  isl <- rle(d$cls)
  last <- cumsum(isl$lengths)
  first <- last - isl$lengths + 1L
  k <- which(isl$values != 0)
  len <- round(d$m[last[k]] - d$m[first[k]], 2)
  run <- cumsum(c(TRUE, diff(k) > 1L))
  kept <- split(len >= 100, run)
  ends <- vapply(split(last[k], run), max, integer(1)) < n
  top <- which(steep & c(!steep[-1], FALSE))
  g <- gaps[gaps$blue_line_key == d$blue_line_key[1], ]
  over_gap <- any(vapply(top, function(i) {
    any(g$lo >= d$m[i] & g$hi <= d$m[i + 1L] + 0.01)
  }, logical(1)))
  data.frame(
    blue_line_key = d$blue_line_key[1], n = n,
    run_to_top = steep[n],
    adjacent_islands = any(isl$values[-1] != 0 &
                             isl$values[-length(isl$values)] != 0),
    single_vertex = any(isl$lengths[k] == 1L),
    exit_over_gap = over_gap,
    plain = length(k) == 1L && ends[1] && isl$lengths[k] > 1L,
    run_part_kept = any(vapply(kept, function(x) any(x) && !all(x),
                               logical(1)) & ends),
    run_none_kept = any(vapply(kept, function(x) !any(x), logical(1)) & ends))
})
props <- do.call(rbind, props)
for (p in setdiff(names(props), c("blue_line_key", "n"))) {
  d <- props[props[[p]], ]
  d <- d[order(d$n, d$blue_line_key), ]
  cat(sprintf("%-17s %5d lines; fewest vertices: %d (%d vertices)\n",
              p, nrow(d), d$blue_line_key[1], d$n[1]))
}
DBI::dbDisconnect(conn)
