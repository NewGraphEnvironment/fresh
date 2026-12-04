# Helpers shared by the vignette data scripts
#
# Sourced by data-raw/vignette_habitat_pipeline.R,
# data-raw/vignette_subbasin_query.R and data-raw/vignette_fwa_network_query.R
# after devtools::load_all(). Defines functions only; connects to nothing.
#
# The falls and crossings come from the bundled inst/extdata/falls.csv and
# inst/extdata/crossings.csv (produced by data-raw/bcfishpass_falls.R and
# data-raw/bcfishpass_crossings.R). Nothing here writes to either CSV.

# Load the bundled falls and crossings into the working schema
#
# working.falls and working.crossings take the shape docker/load.sh gives
# them (stage 3), so a database built from docker/ already has both. Each is
# created from its CSV only where it is absent, and vignette_points_drop()
# drops only what this call created: a table someone else runs against is
# never dropped.
#
# The CSVs carry a blue line key and a measure but no watershed codes and no
# geometry, which frs_network() and the maps need. So the rows in `wsg` are
# also copied to working.vignette_falls and working.vignette_crossings with
# wscode_ltree, localcode_ltree and a point geometry, each taken from the
# stream segment its measure falls on: the segment that starts at or below
# the measure, highest start first. Every row must find a segment.
vignette_points_load <- function(conn, wsg) {
  stopifnot(is.character(wsg), length(wsg) >= 1, !anyNA(wsg))
  DBI::dbExecute(conn, "CREATE SCHEMA IF NOT EXISTS working")

  specs <- list(
    falls = list(
      csv = "falls.csv",
      types = c(blue_line_key = "integer",
                downstream_route_measure = "double precision",
                watershed_group_code = "character varying(4)",
                falls_name = "text", height_m = "double precision",
                barrier_ind = "boolean"),
      classes = c(blue_line_key = "integer",
                  downstream_route_measure = "numeric",
                  watershed_group_code = "character",
                  falls_name = "character", height_m = "numeric",
                  barrier_ind = "logical")),
    crossings = list(
      csv = "crossings.csv",
      types = c(aggregated_crossings_id = "text", crossing_source = "text",
                barrier_status = "text", crossing_type_code = "text",
                pscis_status = "text", blue_line_key = "integer",
                downstream_route_measure = "double precision",
                watershed_group_code = "character varying(4)",
                gnis_stream_name = "text", stream_order = "integer"),
      classes = c(aggregated_crossings_id = "character",
                  crossing_source = "character", barrier_status = "character",
                  crossing_type_code = "character", pscis_status = "character",
                  blue_line_key = "integer",
                  downstream_route_measure = "numeric",
                  watershed_group_code = "character",
                  gnis_stream_name = "character", stream_order = "integer"))
  )

  # Tables are recorded as they are created, so a failure partway drops
  # them: a working.falls left behind would read as someone else's table on
  # the next run and never be reloaded
  created <- character(0)
  wsg_sql <- paste0("'", wsg, "'", collapse = ", ")
  tryCatch(for (nm in names(specs)) {
    s <- specs[[nm]]
    tbl <- paste0("working.", nm)
    absent <- is.na(DBI::dbGetQuery(conn, sprintf(
      "SELECT to_regclass('%s')::text AS t", tbl))$t)
    if (absent) {
      x <- utils::read.csv(system.file("extdata", s$csv, package = "fresh"),
        colClasses = s$classes, na.strings = "")
      stopifnot(identical(names(x), names(s$types)))
      DBI::dbExecute(conn, sprintf("CREATE TABLE %s (%s)", tbl,
        paste(names(s$types), s$types, collapse = ", ")))
      created <- c(created, tbl)
      DBI::dbAppendTable(conn, DBI::Id(schema = "working", table = nm), x)
    }

    located <- paste0("working.vignette_", nm)
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", located))
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s AS
       SELECT DISTINCT ON (p.row_id)
         p.*, s.wscode_ltree, s.localcode_ltree,
         ST_Force2D((ST_Dump(ST_LocateAlong(s.geom,
           LEAST(p.downstream_route_measure, s.upstream_route_measure)))).geom
         )::geometry(Point, 3005) AS geom
       FROM (SELECT row_number() OVER () AS row_id, *
             FROM %s WHERE watershed_group_code IN (%s)) p
       JOIN whse_basemapping.fwa_stream_networks_sp s
         ON s.blue_line_key = p.blue_line_key
        AND s.downstream_route_measure <= p.downstream_route_measure
        AND p.downstream_route_measure <= s.upstream_route_measure + 0.001
       ORDER BY p.row_id, s.downstream_route_measure DESC, s.linear_feature_id",
      located, tbl, wsg_sql))
    created <- c(created, located)
    n <- DBI::dbGetQuery(conn, sprintf(
      "SELECT (SELECT count(*) FROM %s WHERE watershed_group_code IN (%s)) AS n_in,
              (SELECT count(*) FROM %s) AS n_out,
              (SELECT count(*) FROM %s WHERE geom IS NULL OR wscode_ltree IS NULL) AS n_null",
      tbl, wsg_sql, located, located))
    if (n$n_in != n$n_out || n$n_null != 0) {
      stop(sprintf("%s: %s rows in %s, %s placed on a segment, %s without position",
        tbl, n$n_in, paste(wsg, collapse = ", "), n$n_out, n$n_null),
        call. = FALSE)
    }
    DBI::dbExecute(conn, sprintf(
      "ALTER TABLE %s DROP COLUMN row_id", located))
    DBI::dbExecute(conn, sprintf(
      "CREATE INDEX ON %s USING gist (wscode_ltree)", located))
    DBI::dbExecute(conn, sprintf(
      "CREATE INDEX ON %s USING btree (blue_line_key)", located))
    DBI::dbExecute(conn, sprintf("ANALYZE %s", located))
  }, error = function(e) {
    vignette_points_drop(conn, created)
    stop(e)
  })
  created
}

# frs_network() table spec for the located falls
#
# Named columns, since frs_network()'s preset for a falls table lists
# bcfishpass's falls_id, which falls.csv does not carry.
vignette_falls_table <- function() {
  list(table = "working.vignette_falls",
       cols = c("falls_name", "height_m", "barrier_ind", "blue_line_key",
                "downstream_route_measure", "watershed_group_code", "geom"))
}

# Sort an sf's rows on all its attribute columns
#
# frs_network() returns a feature table's rows in no fixed order, so a bundle
# built from it would change on every run. Rows equal in every attribute are
# interchangeable unless their geometry differs, so the geometry's text
# breaks the last ties.
vignette_rows_sort <- function(x) {
  att <- sf::st_drop_geometry(x)
  keys <- c(unname(as.list(att)), list(sf::st_as_text(sf::st_geometry(x))))
  x <- x[do.call(order, c(keys, list(method = "radix"))), ]
  rownames(x) <- NULL
  x
}

# Drop what vignette_points_load() created
vignette_points_drop <- function(conn, created) {
  for (tbl in rev(created)) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
  }
  invisible(NULL)
}

# The falls break source: barrier falls, labelled so they block access
#
# A break source with no label writes NULL labels, which block nothing, so
# the label is what makes a fall a barrier.
vignette_falls_source <- function() {
  list(list(table = "working.falls", where = "barrier_ind = TRUE",
            label = "blocked"))
}

# Run frs_habitat() for coho on a set of stream segments and read the result
#
# `lfids` are the linear_feature_ids of the area's segments, from
# frs_network(). The AOI is a WHERE string on them rather than a polygon: an
# sf AOI takes every segment touching the polygon, which reaches past the
# area along the mainstem and at its outlet. Falls block access (labelled
# `blocked`); crossings do not. frs_habitat() leaves
# working.streams_<label> and working.streams_<label>_habitat behind, so both
# are dropped before the run and after the read.
#
# Returns an sf of the classified segments, one row per segment, with the
# coho accessible / spawning / rearing / lake_rearing flags.
vignette_habitat_run <- function(conn, lfids, label) {
  stopifnot(length(lfids) > 0, !anyNA(lfids),
            grepl("^[a-z][a-z0-9_]*$", label))
  tbl_streams <- paste0("working.streams_", label)
  tbl_habitat <- paste0(tbl_streams, "_habitat")
  drop <- function() {
    for (tbl in c(tbl_habitat, tbl_streams)) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
    }
  }
  drop()
  on.exit(drop(), add = TRUE)

  aoi <- sprintf("linear_feature_id IN (%s)",
    paste(sprintf("%d", as.integer(lfids)), collapse = ", "))
  frs_habitat(conn, aoi = aoi, species = "CO", label = label,
    break_sources = vignette_falls_source())

  hab <- frs_db_query(conn, sprintf(
    "SELECT s.id_segment, s.linear_feature_id, s.blue_line_key,
            s.downstream_route_measure,
            s.watershed_group_code, s.gnis_name, s.stream_order,
            s.waterbody_key, s.gradient, s.channel_width,
            h.accessible, h.spawning, h.rearing, h.lake_rearing, s.geom
     FROM %s s
     JOIN %s h
       ON s.id_segment = h.id_segment
      AND s.watershed_group_code = h.watershed_group_code
      AND s.linear_feature_id = h.linear_feature_id
     WHERE h.species_code = 'CO'
     ORDER BY s.linear_feature_id, s.id_segment",
    tbl_streams, tbl_habitat))
  stopifnot(nrow(hab) > 0, all(hab$linear_feature_id %in% lfids))
  hab
}

# Check that each barrier fall in an area blocks access
#
# `falls` are the area's rows of working.vignette_falls (from frs_network()),
# `hab` the result of vignette_habitat_run(). Everything upstream of a fall on
# its own blue line is upstream of the fall, so no classified segment there
# may be accessible. The metre of slack allows for frs_habitat() rounding
# break measures to whole metres. Returns the number of falls checked.
vignette_falls_check <- function(falls, hab) {
  falls <- falls[falls$barrier_ind %in% TRUE, ]
  bad <- vapply(seq_len(nrow(falls)), function(i) {
    up <- hab$blue_line_key == falls$blue_line_key[i] &
      hab$downstream_route_measure >= falls$downstream_route_measure[i] + 1
    any(hab$accessible[up] %in% TRUE)
  }, logical(1))
  if (any(bad)) {
    stop(sum(bad), " barrier falls have accessible segments upstream on ",
         "their own blue line", call. = FALSE)
  }
  invisible(nrow(falls))
}
