# Generate bundled example data for the Byman-Ailport subbasin
#
# Output saved to inst/extdata/ for use in examples and tests without
# requiring a database.
#
# Area: Neexdzii Kwa (Upper Bulkley River), Byman Creek to Ailport Creek
#
# Usage:
#   Rscript data-raw/example_byman_ailport.R
#
# Needs a database built by fwapg, such as the one docker/ builds: the FWA
# tables, the channel width table, fwapg's functions, and a working schema
# the user can create tables in. frs_db_conn() reads the standard PG* env
# vars: point them at that database, or pass args explicitly.
#
# Each output is rewritten only when its content changed. A rewrite that
# drops a column the package examples read stops the script.

devtools::load_all()
library(sf)

sf_use_s2(FALSE)

# Write `x` to `path` only when its content differs from the committed file.
# `write` writes it and `read` reads a file back: the new content is written
# to a temporary file and read back too, so both sides of the comparison
# have been through the same writer and reader.
write_if_changed <- function(x, path, read = readRDS,
                             write = function(x, p) saveRDS(x, p)) {
  tmp <- tempfile(fileext = paste0(".", tools::file_ext(path)))
  on.exit(unlink(tmp), add = TRUE)
  write(x, tmp)
  if (file.exists(path) && identical(read(path), read(tmp))) {
    message(path, " unchanged")
  } else {
    write(x, path)
    message("Saved ", path)
  }
}

conn <- frs_db_conn()

blk <- 360873822
drm_byman <- 208877
drm_ailport <- 233564

# --- AOI: subbasin polygon ---
aoi <- frs_watershed_at_measure(conn, blk, drm_byman, upstream_measure = drm_ailport)

# --- Streams: extract to DB, enrich, read back ---
DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.byman_example")
conn |>
  frs_network(blk, drm_byman, upstream_measure = drm_ailport,
    to = "working.byman_example") |>
  frs_col_join("working.byman_example",
    from = "fwa_stream_networks_channel_width",
    cols = c("channel_width", "channel_width_source"),
    by = "linear_feature_id")

streams <- frs_db_query(conn,
  "SELECT * FROM working.byman_example ORDER BY linear_feature_id")

# --- Lakes ---
lakes <- frs_network(conn, blk, drm_byman, upstream_measure = drm_ailport,
  tables = list(lakes = "whse_basemapping.fwa_lakes_poly")
)
# frs_network() returns rows in no fixed order: sort on all attributes, then
# the geometry's text
lakes <- lakes[do.call(order, c(unname(as.list(st_drop_geometry(lakes))),
  list(st_as_text(st_geometry(lakes)), method = "radix"))), ]
rownames(lakes) <- NULL

# --- Clean up working tables ---
DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.byman_example")

# --- Columns the package examples read ---
cols_used <- c("gradient", "stream_order", "channel_width", "linear_feature_id",
               "blue_line_key", "downstream_route_measure")
missing <- setdiff(cols_used, names(streams))
if (length(missing) > 0) {
  stop("streams lacks columns the examples read: ",
       paste(missing, collapse = ", "), call. = FALSE)
}

# --- Save ---
write_if_changed(
  list(aoi = aoi, streams = streams, lakes = lakes),
  "inst/extdata/byman_ailport.rds")

# --- AOI as gpkg for loading into breaks app ---
# Compared by content: a GeoPackage's bytes change on every write
write_if_changed(aoi, "inst/extdata/byman_ailport_aoi.gpkg",
  read = function(p) st_read(p, quiet = TRUE),
  write = function(x, p) st_write(x, p, delete_dsn = TRUE, quiet = TRUE))

# --- Sub-basins from break points ---
pts <- read.csv("inst/extdata/break_points.csv")

# With AOI: sub-basins clipped to study area boundary
subbasins <- frs_watershed_split(conn, pts, aoi = aoi)
if (!"name_basin" %in% names(subbasins)) {
  stop("subbasins lacks name_basin, which the examples read", call. = FALSE)
}
write_if_changed(subbasins, "inst/extdata/byman_ailport_subbasins.rds")

# Without AOI: full upstream watersheds, pairwise subtracted
subbasins_no_aoi <- frs_watershed_split(conn, pts)
write_if_changed(subbasins_no_aoi,
  "inst/extdata/byman_ailport_subbasins_no_aoi.rds")

DBI::dbDisconnect(conn)

# --- Summary ---
cat("Streams:", nrow(streams), "\n")
cat("  with channel_width:", sum(!is.na(streams$channel_width)), "\n")
cat("Lakes:", nrow(lakes), "\n")
cat("Sub-basins (with AOI):", nrow(subbasins), "\n")
cat("Sub-basins (no AOI):", nrow(subbasins_no_aoi), "\n")
