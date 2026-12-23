# An R-side oracle for frs_break_find()'s entries and exits (#85), used by the
# live tests in test-frs_break.R and by data-raw/break_exits_85.R.
#
# The vertex walk (which vertices, and the gradient over the window upstream of
# each) is the finder's own query shape, shared on purpose: what the oracle
# checks independently is everything after it, the grouping of vertices into
# islands and runs and which measure each one records.

# Every sampled vertex on the blue lines of `lines`, with its gradient. `lines`
# is a SELECT giving blue_line_key, or a vector of keys.
b85_vertices <- function(conn, lines, distance = 100L) {
  if (!is.character(lines)) {
    lines <- sprintf("SELECT unnest(ARRAY[%s])",
                     paste(sprintf("%d", as.integer(lines)), collapse = ", "))
  }
  DBI::dbGetQuery(conn, sprintf(
    "SELECT sv.blue_line_key,
            round(sv.m::numeric, 2)::float8 AS m,
            round(((ST_Z((ST_Dump(ST_LocateAlong(s2.geom, sv.m + %1$d))).geom)
                    - sv.z) / %1$d)::numeric, 4)::float8 AS g
     FROM (
       SELECT s.blue_line_key,
              ST_LineLocatePoint(s.geom, ST_PointN(s.geom, i)) * s.length_metre
                + s.downstream_route_measure AS m,
              ST_Z(ST_PointN(s.geom, i)) AS z
       FROM whse_basemapping.fwa_stream_networks_sp s,
            generate_series(1, ST_NPoints(s.geom) - 1) AS i
       WHERE s.blue_line_key IN (%2$s)
         AND s.blue_line_key = s.watershed_key
         AND s.edge_type IN (1000,1050,1100,1150,1250,1350,1410,2000,2300)
     ) sv
     JOIN whse_basemapping.fwa_stream_networks_sp s2
       ON s2.blue_line_key = sv.blue_line_key
      AND sv.m + %1$d >= s2.downstream_route_measure
      AND sv.m + %1$d < s2.upstream_route_measure
     WHERE s2.edge_type != 6010
     ORDER BY 1, 2", as.integer(distance), lines))
}

# The class of each gradient: 0 below the lowest bound, else the class's name
# as a number. `threshold` mode is one class, 1, strictly above.
b85_class <- function(g, classes = NULL, threshold = NULL) {
  if (!is.null(threshold)) return(as.numeric(g > threshold))
  classes <- sort(classes)
  c(0, as.numeric(names(classes)))[findInterval(g, classes) + 1L]
}

# One row per island (its entry) and one per run that ends (its exit).
# `cls` 0 is not steep. A run is a maximal stretch of steep vertices, and an
# island a maximal stretch of one class within it. Refuses two vertices at one
# measure: their order would be arbitrary.
b85_oracle <- function(v, cls, min_length = 0) {
  stopifnot(!anyDuplicated(v[c("blue_line_key", "m")]), nrow(v) == length(cls))
  one <- function(ix) {
    ix <- ix[order(v$m[ix])]
    m <- v$m[ix]
    k <- cls[ix]
    n <- length(m)
    r <- rle(k)
    last <- cumsum(r$lengths)
    first <- last - r$lengths + 1L
    isl <- which(r$values != 0)
    if (!length(isl)) return(NULL)
    len <- round(m[last[isl]] - m[first[isl]], 2)
    kept <- len >= min_length
    # A run starts at an island with nothing steep below it
    run <- cumsum(c(TRUE, diff(isl) > 1L))
    top <- vapply(split(last[isl], run), max, integer(1))
    run_kept <- vapply(split(kept, run), any, logical(1))
    out <- top[run_kept & top < n] + 1L
    rbind(
      data.frame(kind = rep("entry", sum(kept)), m = m[first[isl]][kept],
                 cls = r$values[isl][kept]),
      data.frame(kind = rep("exit", length(out)), m = m[out],
                 cls = rep(0, length(out)))
    ) |>
      transform(blue_line_key = rep(v$blue_line_key[ix[1]],
                                    sum(kept) + length(out)))
  }
  res <- do.call(rbind, lapply(split(seq_len(nrow(v)), v$blue_line_key), one))
  res <- res[order(res$blue_line_key, res$m), c("blue_line_key", "m", "cls", "kind")]
  rownames(res) <- NULL
  res
}
