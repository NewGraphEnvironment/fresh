# A synthetic stream network in pg_temp, shared by the habitat-connectivity
# tests (fresh#240, fresh#242). testthat evaluates each test file in its own
# environment, so a fixture two files need lives here rather than in either.
#
# These tests need a connection with the fwapg functions (FWA_Upstream,
# FWA_Downstream) but no FWA rows: the predicates are pure, so a network made
# up out of whole cloth traverses correctly.

# Segment spec helper: one row per segment. Each is a `len` m segment on a
# straight line, its geometry running x = x0 + drm .. x0 + drm + len at y = `y`,
# so straight-line and network distance agree along one blue_line_key.
.bkt_seg <- function(id, drm, wbk = NA, spawn = FALSE, lake = FALSE,
                     wet = FALSE, blk = 1L, wscode = "100", y = 0,
                     len = 1000, x0 = 0, gradient = 0.01, rear = FALSE,
                     access = TRUE, cw = 10, edge = 1000L) {
  data.frame(id = id, drm = drm, wbk = wbk, spawn = spawn, lake = lake,
             wet = wet, blk = blk, wscode = wscode, y = y, len = len,
             x0 = x0, gradient = gradient, rear = rear, access = access,
             cw = cw, edge = edge)
}

# Empty pg_temp.bkt_streams + pg_temp.bkt_habitat. One DDL, so a fixture built
# from real FWA rows (test-frs_connectivity_wsg.R, where the trace reads the
# real network) has the same table shape as a spec-built one.
.bkt_tables_create <- function(conn) {
  for (t in c("pg_temp.bkt_streams", "pg_temp.bkt_habitat")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
  }
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE bkt_streams (
      id_segment integer, linear_feature_id bigint,
      blue_line_key integer, watershed_key integer,
      downstream_route_measure double precision,
      length_metre double precision, gradient double precision,
      wscode_ltree ltree, localcode_ltree ltree,
      waterbody_key integer, watershed_group_code text,
      channel_width double precision, edge_type integer,
      geom geometry(LineString, 3005))")
  # linear_feature_id as frs_habitat_classify() writes it since fresh#293:
  # the shared habitat table carries the parent segment whenever the streams
  # table does, and every match against it keys on the parent as well, so a
  # fixture without the column would exercise the id_segment path instead of
  # the one a real run takes.
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE bkt_habitat (
      id_segment integer, linear_feature_id bigint,
      watershed_group_code text, species_code text,
      accessible boolean, spawning boolean, rearing boolean,
      lake_rearing boolean, wetland_rearing boolean)")
  invisible(conn)
}

# Build pg_temp.bkt_streams + pg_temp.bkt_habitat from a segment spec.
# `scale` shrinks the geometry but not length_metre: at 0.01 every segment is
# within a few metres of every other, so a straight-line prefilter passes
# everything and only the network-distance cap can decide.
#
# Habitat rows are written for `species` and for every code in
# `species_other`. `spawning` and `rearing` are set only on `species`, so a
# test can assert a pass left another species' habitat alone; the bucket flags
# and `accessible` are set on both, which is what makes
# "wetland filter leaves lake_rearing and other species alone" able to fail.
# `wsg` names the group the rows belong to; .bkt_habitat_add() adds a second
# group's rows on top.
.bkt_fixture <- function(conn, segs, species = "BT", scale = 1,
                         species_other = "CO", wsg = "TEST") {
  .bkt_tables_create(conn)
  for (i in seq_len(nrow(segs))) {
    r <- segs[i, ]
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO pg_temp.bkt_streams VALUES (%d, %d, %d, %d, %s, %s, %s,
         '%s'::ltree, '%s'::ltree, %s, '%s', %s, %d,
         ST_SetSRID(ST_MakeLine(ST_MakePoint(%s, %s), ST_MakePoint(%s, %s)), 3005))",
      r$id, r$id, r$blk, r$blk, r$drm, r$len, r$gradient,
      r$wscode, r$wscode,
      if (is.na(r$wbk)) "NULL" else r$wbk, wsg, r$cw, r$edge,
      (r$x0 + r$drm) * scale, r$y * scale,
      (r$x0 + r$drm + r$len) * scale, r$y * scale))
    for (sp in unique(c(species, species_other))) {
      own <- sp == species
      DBI::dbExecute(conn, sprintf(
        "INSERT INTO pg_temp.bkt_habitat VALUES (%d, %d, '%s', '%s', %s,
           %s, %s, %s, %s)",
        r$id, r$id, wsg, sp, r$access,
        own && r$spawn, own && r$rear, r$lake, r$wet))
    }
  }
}

# Add habitat rows that reuse `id_segment` values the fixture's own group
# already uses. `segs` is a spec whose `id` values collide on purpose; nothing
# is added to bkt_streams, which is the point — the rows being decoyed live in
# some other job's working table, not this job's.
#
# Their `linear_feature_id` is negated, which serves both decoys this fixture
# has to be able to build. With `wsg = "OTHR"` (the default) it collides with
# nothing, because no linear_feature_id spans a watershed group (0, measured
# province-wide) and a decoy sharing one would not be another group's row at
# all — that is the group arm of every habitat join (fresh#242). With
# `wsg = "TEST"` the negation IS the decoy: this group, this id_segment,
# another parent segment, which is the row shape fresh#293 creates by scoping
# the delete, and the only one that can reach the parent arm.
.bkt_habitat_add <- function(conn, segs, species = "BT", wsg = "OTHR") {
  for (i in seq_len(nrow(segs))) {
    r <- segs[i, ]
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO pg_temp.bkt_habitat VALUES (%d, %d, '%s', '%s', %s, %s, %s,
         %s, %s)",
      r$id, -r$id, wsg, species, r$access, r$spawn, r$rear, r$lake, r$wet))
  }
}

# Drop linear_feature_id from the habitat fixture, after any decoys are in.
# The habitat joins then key on (id_segment, watershed_group_code), and the
# group is the ONLY thing keeping two groups' colliding ids apart -- the shape
# of a habitat table written before fresh 0.54.0, or by any writer that does
# not carry the parent. With the column present, every cross-group decoy above
# also differs in its parent segment, so no test on that shape can see the
# group arm of .frs_key_match() (fresh#293 review, round 5). The streams table
# keeps it: the connectivity trace walks on linear_feature_id, as it did
# before fresh#293.
.bkt_drop_habitat_lfid <- function(conn) {
  DBI::dbExecute(conn,
    "ALTER TABLE pg_temp.bkt_habitat DROP COLUMN linear_feature_id")
  invisible(conn)
}

# One species' flag column, named by id_segment, for one group.
.bkt_flags <- function(conn, column = "lake_rearing", species = "BT",
                       wsg = "TEST") {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT id_segment, %s AS flag FROM pg_temp.bkt_habitat
     WHERE species_code = '%s' AND watershed_group_code = '%s'
     ORDER BY id_segment", column, species, wsg))
  stats::setNames(d$flag, d$id_segment)
}

# A downstream cluster fixture on real FWA rows: frs_cluster(direction =
# "downstream") traces with whse_basemapping.fwa_downstreamtrace(), which reads
# the real network, so an invented one traces nothing. Used by
# test-frs_connectivity_wsg.R and test-frs_cluster.R.

# Two mainstem blue lines with a handful of segments each, neither of them an
# ltree ancestor of the other. That is the condition that matters: a downstream
# trace follows the wscode hierarchy, so it can only meet the other stream if
# that stream's wscode is an ancestor of this one's. Being siblings under one
# sub-basin is fine. The "stripped" assertions below are what would catch a
# pair that turned out to be related after all.
#
# `ORDER BY` on the group pick as well as the pair: an unordered `LIMIT 1` takes
# whatever row the scan reaches first, which moves with heap order, so a failure
# could not be re-run against the pair that produced it.
.cds_pick <- function(conn) {
  d <- DBI::dbGetQuery(conn, "
    WITH g AS (
      SELECT min(watershed_group_code) AS w
      FROM whse_basemapping.fwa_stream_networks_sp),
    cand AS (
      SELECT blue_line_key, wscode_ltree
      FROM whse_basemapping.fwa_stream_networks_sp, g
      WHERE watershed_group_code = g.w
        AND blue_line_key = watershed_key
        AND wscode_ltree IS NOT NULL AND localcode_ltree IS NOT NULL
        AND NOT wscode_ltree <@ '999'
      GROUP BY 1, 2
      HAVING count(*) BETWEEN 3 AND 8)
    SELECT g.w AS wsg, a.blue_line_key AS valid, b.blue_line_key AS invalid
    FROM cand a
    INNER JOIN cand b ON a.blue_line_key < b.blue_line_key
      AND NOT a.wscode_ltree <@ b.wscode_ltree
      AND NOT b.wscode_ltree <@ a.wscode_ltree
    CROSS JOIN g
    ORDER BY 2, 3
    LIMIT 1")
  if (nrow(d) == 0) return(NULL)
  list(wsg = d$wsg[1], valid = d$valid[1], invalid = d$invalid[1])
}

# Copy both streams into the working table, then flag habitat so that the
# `valid` stream carries label_connect on its lowest segment and label_cluster
# just above it, while every segment of the `invalid` stream above its lowest
# carries label_cluster and nothing carries label_connect.
#
# The insert repeats `.cds_pick()`'s own watershed-group and mainstem
# predicates. Without them a blue line crossing a group boundary would
# contribute segments the candidate query never counted, all labelled 'TEST' —
# one population defined twice with different predicates.
.cds_fixture <- function(conn, blks, species = "BT") {
  .bkt_tables_create(conn)
  DBI::dbExecute(conn, sprintf("
    INSERT INTO pg_temp.bkt_streams
    SELECT row_number() OVER (ORDER BY blue_line_key, downstream_route_measure),
           linear_feature_id, blue_line_key, watershed_key,
           downstream_route_measure, length_metre, gradient,
           wscode_ltree, localcode_ltree, waterbody_key, 'TEST',
           10, 1000, ST_Force2D(geom)
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE blue_line_key IN (%d, %d)
      AND watershed_group_code = '%s'
      AND blue_line_key = watershed_key",
    blks[["valid"]], blks[["invalid"]], blks[["wsg"]]))
  segs <- DBI::dbGetQuery(conn, "
    SELECT id_segment, blue_line_key FROM pg_temp.bkt_streams
    ORDER BY blue_line_key, downstream_route_measure")
  a <- segs$id_segment[segs$blue_line_key == blks[["valid"]]]
  b <- segs$id_segment[segs$blue_line_key == blks[["invalid"]]]
  flag <- function(ids, col) {
    if (length(ids) == 0) return(invisible(NULL))
    DBI::dbExecute(conn, sprintf(
      "UPDATE pg_temp.bkt_habitat SET %s = TRUE
       WHERE species_code = '%s' AND id_segment IN (%s)",
      col, species, paste(ids, collapse = ", ")))
  }
  # From the streams table, not a loop over ids: `id_segment` here is a
  # row_number() while `linear_feature_id` is the real FWA one, so a
  # hand-built pair gave the habitat row a parent that matches no segment, and
  # every match keyed on the parent then found nothing (fresh#293).
  DBI::dbExecute(conn, sprintf("
    INSERT INTO pg_temp.bkt_habitat
    SELECT id_segment, linear_feature_id, watershed_group_code, '%s',
           TRUE, FALSE, FALSE, FALSE, FALSE
    FROM pg_temp.bkt_streams", species))
  flag(a[1], "spawning")
  flag(a[2], "rearing")
  flag(b[-1], "rearing")
  list(a = a, b = b)
}
