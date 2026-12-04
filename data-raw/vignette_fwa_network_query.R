# Generate cached data for the fwa-network-query vignette
#
# Pulls the stream network, lakes and wetlands upstream of the Neexdzii Kwa /
# Wedzin Kwa confluence with frs_network(), classifies coho habitat on it with
# frs_habitat() (barrier falls from the bundled falls.csv block access), and
# saves the result to inst/extdata/fwa_network_query.rds for the vignette to
# map, with no database needed at render time.
#
# Usage:
#   Rscript data-raw/vignette_fwa_network_query.R
#
# Needs a database built by fwapg, such as the one docker/ builds: the FWA
# stream, lake, wetland and watershed tables, fwapg's functions, and a
# working schema the user can create tables in. frs_db_conn() reads the
# standard PG* env vars: point them at that database, or pass args
# explicitly.
#
# The bundle is rewritten only when its content changed.

devtools::load_all()
library(sf)

sf_use_s2(FALSE)
source("data-raw/vignette_shared.R")

blk <- 360873822
drm <- 166030.4   # Neexdzii Kwa just upstream of the Wedzin Kwa confluence
path_out <- "inst/extdata/fwa_network_query.rds"

conn <- frs_db_conn()
created <- character(0)

tryCatch({
  created <- vignette_points_load(conn, "BULK")

  aoi <- frs_watershed_at_measure(conn, blk, drm)

  result <- frs_network(conn, blk, drm, tables = list(
    streams = "whse_basemapping.fwa_stream_networks_sp",
    lakes = "whse_basemapping.fwa_lakes_poly",
    wetlands = "whse_basemapping.fwa_wetlands_poly",
    falls = vignette_falls_table()
  ))

  # frs_network() returns a table's rows in no fixed order
  result <- lapply(result, vignette_rows_sort)

  message("Classifying coho habitat on ", nrow(result$streams), " segments...")
  hab <- vignette_habitat_run(conn, result$streams$linear_feature_id,
    "vignette_fwa_network_query")
  n_falls <- vignette_falls_check(result$falls, hab)
}, finally = {
  vignette_points_drop(conn, created)
  DBI::dbDisconnect(conn)
})

# --------------------------------------------------------------------------
# Trim to what the vignette draws: 2D, simplified to 5 m (a map of the
# whole watershed draws nothing finer), the columns it reads
# --------------------------------------------------------------------------
slim <- function(x, cols = character(0)) {
  x <- st_zm(x[, cols])
  st_geometry(x) <- st_simplify(st_geometry(x), preserveTopology = TRUE,
                                dTolerance = 5)
  x
}

habitat <- hab[hab$spawning %in% TRUE | hab$rearing %in% TRUE |
                 hab$lake_rearing %in% TRUE, ]
habitat$habitat_type <- ifelse(habitat$spawning %in% TRUE, "Spawning",
  ifelse(habitat$rearing %in% TRUE, "Rearing", "Lake rearing"))

d <- list(
  aoi = slim(aoi),
  streams = slim(result$streams, "stream_order"),
  habitat = slim(habitat, c("stream_order", "habitat_type")),
  lakes = slim(result$lakes, "gnis_name_1"),
  wetlands = slim(result$wetlands),
  falls = result$falls[, c("falls_name", "barrier_ind")],
  summary = data.frame(
    segments = nrow(result$streams),
    segments_classified = nrow(hab),
    accessible_km = round(sum(as.numeric(st_length(
      hab[hab$accessible %in% TRUE, ]))) / 1000, 1),
    falls = n_falls)
)

# --------------------------------------------------------------------------
# Save only if the content changed
# --------------------------------------------------------------------------
if (file.exists(path_out) && identical(readRDS(path_out), d)) {
  message(path_out, " unchanged")
} else {
  saveRDS(d, path_out)
  message("Saved ", path_out, " (", round(file.size(path_out) / 1e6, 2), " MB)")
}
message("  Streams: ", nrow(d$streams), "; habitat segments: ",
        nrow(d$habitat), "; lakes: ", nrow(d$lakes), "; wetlands: ",
        nrow(d$wetlands), "; barrier falls: ", nrow(d$falls))
