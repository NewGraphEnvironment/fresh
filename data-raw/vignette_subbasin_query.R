# Generate cached data for the subbasin-query vignette
#
# Pulls everything between Byman Creek and Ailport Creek on the Neexdzii Kwa
# (Upper Bulkley River) with frs_network(): streams, lakes, wetlands and the
# bundled crossings and falls in one call, and fish observations in a second
# (on the database that holds them, below).
# Classifies coho habitat there with frs_habitat() (barrier falls from the
# bundled falls.csv block access; crossings do not), clips roads, forest
# service roads and railway to the subbasin, and saves it all to
# inst/extdata/subbasin_data.rds for the vignette to map, with no database
# needed at render time.
#
# Usage:
#   Rscript data-raw/vignette_subbasin_query.R
#
# Needs two kinds of data:
#   - A database built by fwapg, such as the one docker/ builds: the FWA
#     tables, fwapg's functions, and a working schema the user can create
#     tables in. frs_db_conn() reads the standard PG* env vars: point them at
#     that database.
#   - Layers a docker/ database does not hold by default: the road, forest
#     service road and railway layers (whse_basemapping.transport_line,
#     whse_forest_tenure.ften_road_section_lines_svw,
#     whse_basemapping.gba_railway_tracks_sp), and fish observations placed
#     on the network by bcfishobs (bcfishobs.observations; docker/'s loader
#     adds them with --bcfishobs). Each is read from the first database when
#     it has it, and otherwise from one named by LAYERS_PGHOST, LAYERS_PGPORT,
#     LAYERS_PGDATABASE, LAYERS_PGUSER and LAYERS_PGPASSWORD, which also needs
#     the FWA stream network to place the observations.
#
# The bundle is rewritten only when its content changed.

devtools::load_all()
library(sf)

sf_use_s2(FALSE)
source("data-raw/vignette_shared.R")

blk <- 360873822
drm_byman <- 208877     # just upstream of Byman Creek
drm_ailport <- 233564   # just upstream of Ailport Creek
path_out <- "inst/extdata/subbasin_data.rds"

tbls_roads <- c("whse_basemapping.transport_line",
                "whse_forest_tenure.ften_road_section_lines_svw",
                "whse_basemapping.gba_railway_tracks_sp")
tbl_obs <- "bcfishobs.observations"

# TRUE when every table in `tbls` exists on `conn` and holds a row
has_layers <- function(conn, tbls) {
  all(vapply(tbls, function(t) {
    if (is.na(DBI::dbGetQuery(conn, sprintf(
      "SELECT to_regclass('%s')::text AS t", t))$t)) return(FALSE)
    nrow(DBI::dbGetQuery(conn, sprintf("SELECT 1 FROM %s LIMIT 1", t))) > 0
  }, logical(1)))
}

# The connection that holds `tbls`: `conn` if it does, else the LAYERS_PG*
# database, opened on first use
conn_layers <- NULL
layers_for <- function(tbls) {
  if (has_layers(conn, tbls)) return(conn)
  if (is.null(conn_layers)) {
    env <- Sys.getenv(c("LAYERS_PGHOST", "LAYERS_PGPORT", "LAYERS_PGDATABASE",
                        "LAYERS_PGUSER", "LAYERS_PGPASSWORD"))
    if (!nzchar(env[["LAYERS_PGHOST"]])) {
      stop("The database frs_db_conn() reached lacks ",
           paste(tbls, collapse = ", "),
           ": set LAYERS_PGHOST and its fellows to one that has them.",
           call. = FALSE)
    }
    conn_layers <<- frs_db_conn(host = env[["LAYERS_PGHOST"]],
      port = env[["LAYERS_PGPORT"]], dbname = env[["LAYERS_PGDATABASE"]],
      user = env[["LAYERS_PGUSER"]], password = env[["LAYERS_PGPASSWORD"]])
  }
  if (!has_layers(conn_layers, tbls)) {
    stop("The LAYERS_PG* database lacks one of ",
         paste(tbls, collapse = ", "), call. = FALSE)
  }
  conn_layers
}

conn <- frs_db_conn()
created <- character(0)

tryCatch({
  conn_roads <- layers_for(tbls_roads)
  conn_obs <- layers_for(tbl_obs)

  created <- vignette_points_load(conn, "BULK")

  # Subbasin polygon (downstream watershed minus upstream watershed)
  aoi <- frs_watershed_at_measure(conn, blk, drm_byman,
    upstream_measure = drm_ailport)

  # Network features between the two points
  result <- frs_network(conn, blk, drm_byman, upstream_measure = drm_ailport,
    tables = list(
      streams = "whse_basemapping.fwa_stream_networks_sp",
      lakes = "whse_basemapping.fwa_lakes_poly",
      wetlands = "whse_basemapping.fwa_wetlands_poly",
      crossings = "working.vignette_crossings",
      falls = vignette_falls_table()
    )
  )
  # bcfishobs names its watershed code columns wscode and localcode. The
  # columns lead with the table's key, which vignette_rows_sort() sorts on
  # first
  result$fish_obs <- frs_network(conn_obs, blk, drm_byman,
    upstream_measure = drm_ailport,
    tables = list(
      fish_obs = list(
        table = tbl_obs,
        cols = c("observation_key", "species_code", "observation_date",
                 "life_stage", "activity", "blue_line_key",
                 "downstream_route_measure", "watershed_group_code", "geom"),
        wscode_col = "wscode", localcode_col = "localcode"
      )
    )
  )
  for (k in names(result)) {
    result[[k]] <- vignette_rows_sort(result[[k]])
  }

  # Coho habitat on the same segments
  hab <- vignette_habitat_run(conn, result$streams$linear_feature_id,
    "vignette_subbasin_query")
  vignette_falls_check(result$falls, hab)

  # Roads, FSRs, railway: spatial query against the AOI bbox, clipped to the
  # subbasin. The bbox corners are bound as query parameters ($1 to $4)
  bb <- st_bbox(aoi)
  env <- as.list(unname(bb[c("xmin", "ymin", "xmax", "ymax")]))

  roads <- frs_db_query(conn_roads,
    "SELECT transport_line_type_code, geom
     FROM whse_basemapping.transport_line
     WHERE transport_line_type_code IN
       ('RF','RH1','RH2','RA','RA1','RA2','RC1','RC2','RLO')
     AND ST_Intersects(geom, ST_MakeEnvelope($1, $2, $3, $4, 3005))",
    params = env
  )
  fsr <- frs_db_query(conn_roads,
    "SELECT road_section_name, geom
     FROM whse_forest_tenure.ften_road_section_lines_svw
     WHERE life_cycle_status_code = 'ACTIVE'
     AND file_type_description = 'Forest Service Road'
     AND ST_Intersects(geom, ST_MakeEnvelope($1, $2, $3, $4, 3005))",
    params = env
  )
  railway <- frs_db_query(conn_roads,
    "SELECT track_name, geom
     FROM whse_basemapping.gba_railway_tracks_sp
     WHERE ST_Intersects(geom, ST_MakeEnvelope($1, $2, $3, $4, 3005))",
    params = env
  )

  # Keymap data: BC outline + Bulkley/Morice watershed groups
  bc <- frs_db_query(conn,
    "SELECT ST_Simplify(geom, 5000) as geom FROM whse_basemapping.fwa_bcboundary
     ORDER BY bcboundary_id"
  )
  wsg <- frs_db_query(conn,
    "SELECT watershed_group_code, geom
     FROM whse_basemapping.fwa_watershed_groups_poly
     WHERE watershed_group_code IN ('BULK', 'MORR')
     ORDER BY watershed_group_code"
  )
}, finally = {
  vignette_points_drop(conn, created)
  if (!is.null(conn_layers)) DBI::dbDisconnect(conn_layers)
  DBI::dbDisconnect(conn)
})

roads <- st_collection_extract(st_intersection(roads, aoi), "LINESTRING")
fsr <- st_collection_extract(st_intersection(fsr, aoi), "LINESTRING")
if (nrow(railway) > 0) {
  railway <- st_collection_extract(st_intersection(railway, aoi), "LINESTRING")
}

# Feature queries return rows in no fixed order
roads <- vignette_rows_sort(roads)
fsr <- vignette_rows_sort(fsr)
railway <- vignette_rows_sort(railway)

# Split highways from other roads for distinct styling
highways <- roads[roads$transport_line_type_code %in% c("RF", "RH1", "RH2"), ]
roads_other <- roads[!roads$transport_line_type_code %in% c("RF", "RH1", "RH2"), ]

# Habitat as one class per segment for mapping
hab$habitat_type <- ifelse(hab$spawning %in% TRUE, "Spawning",
  ifelse(hab$rearing %in% TRUE, "Rearing",
    ifelse(hab$lake_rearing %in% TRUE, "Lake rearing", NA_character_)))
result$habitat <- hab[, c("linear_feature_id", "stream_order", "accessible",
                          "spawning", "rearing", "lake_rearing",
                          "habitat_type")]

d <- list(aoi = aoi, result = result, roads_other = roads_other,
          highways = highways, fsr = fsr, railway = railway, bc = bc,
          wsg = wsg)

if (file.exists(path_out) && identical(readRDS(path_out), d)) {
  message(path_out, " unchanged")
} else {
  saveRDS(d, path_out)
  message("Saved ", path_out, " (", round(file.size(path_out) / 1e6, 2), " MB)")
}
message("  ", paste(names(result), vapply(result, nrow, integer(1)),
                    sep = ": ", collapse = "; "))
message("  roads: ", nrow(roads_other), "; highways: ", nrow(highways),
        "; fsr: ", nrow(fsr), "; railway: ", nrow(railway))
