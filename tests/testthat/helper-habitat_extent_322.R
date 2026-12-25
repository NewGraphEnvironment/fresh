# A generated network in pg_temp for the extent match (fresh#322, fresh#300):
# one habitat table holding a second species' rows from an earlier cut of the
# same parent segments beside rows that describe the current segments, and
# every reader of such a table. Used by test-habitat_extent_322.R.
#
# Needs a connection with the fwapg functions but no FWA rows.

e322_measures <- c("downstream_route_measure", "upstream_route_measure")

# The network as a data frame: a main stem of 16 segments and four
# tributaries of six, 500 m each, cut from parents of one to three segments.
# Ids are as fresh gives them: a parent's first piece has the parent's own id
# and the others are derived. One single-piece parent's id equals another
# parent's derived id.
e322_network <- function(seed) {
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion",
           sample.kind = "Rejection")
  line <- function(blk, n, ws, lc, x0, y0, up) {
    i <- seq_len(n) - 1
    data.frame(blk = blk, drm = i * 500, ws = ws, lc = lc(i),
               x1 = if (up) x0 else x0 + i * 500,
               y1 = if (up) y0 + i * 500 else y0,
               x2 = if (up) x0 else x0 + (i + 1) * 500,
               y2 = if (up) y0 + (i + 1) * 500 else y0,
               so = if (up) 1L else 6L, sop = if (up) 6L else 6L)
  }
  d <- line(1L, 16, "100", function(i) sprintf("100.%06d", (i + 1) * 10000),
            0, 0, FALSE)
  for (k in 1:4) {
    ws <- sprintf("100.%06d", k * 30000 + 5000)
    d <- rbind(d, line(k + 1L, 6, ws,
      function(i) sprintf("%s.%06d", ws, (i + 1) * 10000),
      k * 1500, 0, TRUE))
  }
  d$k <- seq_len(nrow(d))
  parent <- integer(0)
  for (b in unique(d$blk)) {
    n <- sum(d$blk == b)
    cuts <- integer(0)
    while (length(cuts) < n) {
      cuts <- c(cuts, rep(length(unique(c(parent, cuts))) + 1L,
                          sample(1:3, 1)))
    }
    parent <- c(parent, cuts[seq_len(n)] + if (length(parent)) 100L * b else 0L)
  }
  d$lfid <- match(parent, sample(unique(parent)))
  first <- !duplicated(d$lfid)
  d$id <- ifelse(first, d$lfid, 1000L + cumsum(!first))
  # A base row whose id is another parent's derived id.
  single <- which(d$lfid %in% names(which(table(d$lfid) == 1)))
  derived <- which(!first)
  d$lfid[single[1]] <- d$id[single[1]] <- d$id[derived[1]]
  d$wbk <- NA_integer_
  d$wbk[d$blk == 1 & d$drm %in% c(2000, 2500)] <- 7L
  d$wbk[d$blk == 3 & d$drm >= 1500] <- 8L
  d$gradient <- ifelse(stats::runif(nrow(d)) < 0.08, 0.09, 0.01)
  d
}

# The rows of the species whose rows an earlier job may have written.
# `normal` rows describe a current segment; `start` rows share a segment's
# parent, id and start and end elsewhere; `gone` rows have an extent no
# current segment has, at an id a current segment holds. Ids are shuffled
# within half of the parents, so a normal row's id can be another current
# segment's.
e322_rows <- function(d) {
  n <- nrow(d)
  kind <- sample(c("normal", "start", "gone"), n, TRUE, c(0.6, 0.25, 0.15))
  id <- d$id
  for (p in unique(d$lfid)) {
    w <- which(d$lfid == p)
    if (length(w) > 1 && stats::runif(1) < 0.5) id[w] <- id[w][c(2:length(w), 1)]
  }
  # A `start` row keeps its segment's own id: swap it back.
  for (i in which(kind == "start")) {
    j <- which(d$lfid == d$lfid[i] & id == d$id[i])
    id[j] <- id[i]
    id[i] <- d$id[i]
  }
  p <- function(x) stats::runif(n) < x
  data.frame(k = d$k, kind = kind, id = id, accessible = p(0.85),
             spawning = p(0.25), rearing = p(0.45),
             lake_rearing = p(0.6) & !is.na(d$wbk),
             wetland_rearing = FALSE)
}

# Write pg_temp.e322_streams, e322_habitat, e322_known and e322_poly, and
# e322_pristine, the habitat table e322_reset() goes back to.
# `all_normal = TRUE` is one run's own table, with nothing left over.
e322_build <- function(conn, seed, all_normal = FALSE) {
  d <- e322_network(seed)
  h <- e322_rows(d)
  if (all_normal) {
    h$kind <- "normal"
    h$id <- d$id
  }
  known <- data.frame(k = sample(d$k, 5))
  other <- data.frame(k = d$k, kind = "normal", id = d$id, accessible = TRUE,
                      spawning = TRUE, rearing = TRUE, lake_rearing = FALSE,
                      wetland_rearing = FALSE)
  h <- rbind(cbind(h, sp = "BT"), cbind(other, sp = "CO"))
  h$row <- paste(h$sp, h$k)
  for (t in c("streams", "pristine", "known", "poly", "d", "h", "kn")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.e322_%s", t))
  }
  DBI::dbWriteTable(conn, "e322_d", d, temporary = TRUE)
  DBI::dbWriteTable(conn, "e322_h", h, temporary = TRUE)
  DBI::dbWriteTable(conn, "e322_kn", known, temporary = TRUE)
  # Measures that no 15-digit decimal holds: equality has to be exact.
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE e322_streams AS
    SELECT k::int AS k, id::int AS id_segment, lfid::bigint AS linear_feature_id,
      blk::int AS blue_line_key, blk::int AS watershed_key,
      drm + 1.0::float8 / 3 AS downstream_route_measure,
      drm + 500 + 1.0::float8 / 3 AS upstream_route_measure,
      500::float8 AS length_metre, gradient::float8 AS gradient,
      ws::ltree AS wscode_ltree, lc::ltree AS localcode_ltree,
      wbk::int AS waterbody_key, 'TEST'::varchar(4) AS watershed_group_code,
      10::float8 AS channel_width, 1000 AS edge_type,
      so::int AS stream_order, sop::int AS stream_order_parent,
      ST_SetSRID(ST_MakeLine(ST_MakePoint(x1, y1), ST_MakePoint(x2, y2)),
                 3005)::geometry(LineString, 3005) AS geom
    FROM e322_d")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE e322_pristine AS
    SELECT h.row AS row, h.kind AS kind, h.id::int AS id_segment,
      s.linear_feature_id,
      s.downstream_route_measure
        + CASE WHEN h.kind = 'gone' THEN 7.5 ELSE 0 END
        AS downstream_route_measure,
      s.upstream_route_measure
        + CASE WHEN h.kind = 'normal' THEN 0 ELSE 41.25 END
        AS upstream_route_measure,
      s.watershed_group_code, h.sp::text AS species_code, h.accessible,
      h.spawning, h.rearing, h.lake_rearing, h.wetland_rearing
    FROM e322_h h JOIN e322_streams s ON s.k = h.k")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE e322_known AS
    SELECT s.blue_line_key, s.downstream_route_measure,
      s.upstream_route_measure, 'BT'::text AS species_code, TRUE AS spawning
    FROM e322_streams s JOIN e322_kn n ON n.k = s.k")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE e322_poly AS
    SELECT waterbody_key, 500::float8 AS area_ha,
      ST_Buffer(ST_Collect(geom), 20) AS geom
    FROM e322_streams WHERE waterbody_key IS NOT NULL GROUP BY 1")
  invisible(NULL)
}

# Put the habitat table back as e322_build() left it. `leftovers = FALSE`
# takes the start and gone rows out: the same network with nothing left over.
# `measures = FALSE` drops the two columns, a table fresh wrote before it
# carried them.
e322_reset <- function(conn, leftovers = TRUE, measures = TRUE) {
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.e322_habitat")
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMP TABLE e322_habitat AS SELECT * FROM e322_pristine%s",
    if (leftovers) "" else " WHERE kind = 'normal'"))
  if (!measures) {
    DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_habitat
      DROP COLUMN downstream_route_measure, DROP COLUMN upstream_route_measure")
  }
  invisible(NULL)
}

# Every function that reads or changes a habitat table through the streams
# table, called as its own callers call it. frs_cluster(direction =
# "downstream") is not here: its trace reads the real network.
e322_readers <- function() {
  st <- "pg_temp.e322_streams"
  hb <- "pg_temp.e322_habitat"
  extra <- function(conn) .frs_known_segments(conn, "pg_temp.e322_known", st,
    species = "BT", col = "spawning", to = "pg_temp.e322_extra")
  cl <- function(...) frs_cluster(st, habitat = hb, verbose = FALSE, ...)
  wb <- function(conn, ...) .frs_connected_waterbody(conn, st, hb,
    species = "BT", waterbody_poly = "pg_temp.e322_poly",
    distance_max = 1500, verbose = FALSE, ...)
  pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
    package = "fresh"), stringsAsFactors = FALSE)
  pr <- list(BT = list(rules = list(rear = list(list(
    waterbody_type = "L", requires_connected = "spawning",
    connected_distance_max = 1000)))))
  list(
    cluster_upstream = function(conn) cl(conn = conn, species = "BT",
      direction = "upstream"),
    cluster_upstream_extra = function(conn) cl(conn = conn, species = "BT",
      direction = "upstream", connect_extra = extra(conn)),
    cluster_both = function(conn) cl(conn = conn, species = "BT",
      direction = "both", bridge_distance = 1500),
    cluster_both_extra = function(conn) cl(conn = conn, species = "BT",
      direction = "both", bridge_distance = 1500,
      connect_extra = extra(conn)),
    distance_filter = function(conn) .frs_distance_filter(conn, st, hb,
      "spawning", "rearing", "BT", max_distance = 400, verbose = FALSE),
    bucket_connected = function(conn) .frs_bucket_connected(conn, st, hb,
      species = "BT", column = "lake_rearing", distance_max = 700,
      verbose = FALSE),
    connected_waterbody = function(conn) wb(conn),
    connected_waterbody_open = function(conn) wb(conn, lake_adjacent = FALSE,
      spawn_connected = list(gradient_max = 0.05)),
    connect = function(conn) frs_habitat_connect(conn, st, hb, "BT", pr, pf,
      verbose = FALSE),
    connect_known = function(conn) frs_habitat_connect(conn, st, hb, "BT",
      pr, pf, known = "pg_temp.e322_known", verbose = FALSE),
    overlay = function(conn) frs_habitat_overlay(conn,
      from = "pg_temp.e322_known", to = hb, bridge = st, species = "BT",
      habitat_types = "spawning", verbose = FALSE),
    order_child = function(conn) frs_order_child(conn, st, hb, "BT",
      verbose = FALSE))
}

# Every habitat row's flags, as text, named by the row they belong to.
e322_flags <- function(conn) {
  d <- DBI::dbGetQuery(conn, "
    SELECT row, kind, concat(accessible::int, spawning::int, rearing::int,
      lake_rearing::int, wetland_rearing::int) AS f
    FROM pg_temp.e322_habitat ORDER BY species_code, split_part(row, ' ', 2)::int")
  stats::setNames(d$f, paste(d$row, d$kind))
}
