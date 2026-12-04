# Generate cached data for the habitat pipeline vignette
#
# Runs the full coho habitat classification pipeline on the Byman-Ailport
# subbasin. Saves results to inst/extdata/byman_ailport_habitat.rds for
# the vignette to consume — no DB connection needed at render time.
#
# Usage:
#   Rscript data-raw/vignette_habitat_pipeline.R
#
# The vignette loads this .rds and produces all plots and tables from it.
#
# Needs a database built by fwapg, such as the one docker/ builds: the FWA
# tables, the channel width table, fwapg's functions, and a working schema
# the user can create tables in. frs_db_conn() reads the standard PG* env
# vars: point them at that database, or pass args explicitly. Falls and
# crossings come from the bundled inst/extdata/falls.csv and crossings.csv,
# loaded by data-raw/vignette_shared.R.
#
# The bundle is rewritten only when its content changed.

devtools::load_all()
library(sf)

sf_use_s2(FALSE)
source("data-raw/vignette_shared.R")

path_out <- "inst/extdata/byman_ailport_habitat.rds"
tbls_scratch <- c("working.byman_habitat", "working.breaks_access",
                  "working.breaks_habitat", "working.byman_crossings")

conn <- frs_db_conn()
created <- character(0)
tryCatch({
  for (tbl in tbls_scratch) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
  }
  created <- vignette_points_load(conn, "BULK")

  # ==========================================================================
  # Study area
  # ==========================================================================
  # Byman Creek to Ailport Creek on the Neexdzii Kwa (Upper Bulkley River)
  # mainstem in the traditional territory of the Wet'suwet'en.
  # blue_line_key identifies the stream, downstream_route_measure gives the
  # position in metres from the mouth.
  blk <- 360873822
  drm_byman <- 208877    # downstream boundary (Byman Creek)
  drm_ailport <- 233564  # upstream boundary (Ailport Creek)

  # ==========================================================================
  # Parameters
  # ==========================================================================
  # Habitat thresholds from bcfishpass defaults — spawning and rearing
  # gradient, channel width, and MAD per species. Bundled CSV mirrors
  # https://github.com/smnorris/bcfishpass/tree/main/parameters/example_newgraph
  params_all <- frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))

  # Coho thresholds:
  #   spawn: gradient 0-5.49%, channel_width >= 2m, MAD 0.164-9999 m3/s
  #   rear:  gradient 0-5.49%, channel_width >= 1.5m, MAD 0.03-40 m3/s
  params_co <- params_all$CO

  # Access gradient and spawn gradient min — fresh-specific additions.
  # Access thresholds sourced from bcfishpass model_access_ch_cm_co_pk_sk.sql:16
  # Spawn gradient min is 0, as in bcfishpass (fresh#219); the scenarios below
  # set their own floors.
  params_fresh <- read.csv(system.file("extdata",
    "parameters_fresh.csv", package = "fresh"))

  # Coho-specific fresh params:
  #   access_gradient_max = 0.15 (15% — coho cannot pass)
  co_fresh <- params_fresh[params_fresh$species_code == "CO", ]

  # Maximum spawn gradient from bcfishpass (5.49%)
  spawn_gradient_max <- params_co$spawn_gradient_max

  # Access gradient threshold (15% for coho)
  access_gradient_max <- co_fresh$access_gradient_max

  # Spawn channel width range from bcfishpass (2m to 9999m)
  spawn_cw <- params_co$ranges$spawn$channel_width

  # Lake rearing area floor from the habitat rules (the L rule of coho's rear
  # rules): the rule frs_habitat() applies, lakes and reservoirs of at least
  # this many hectares
  rule_lake <- Filter(function(r) identical(r$waterbody_type, "L"),
                      params_co$rules$rear)
  stopifnot(length(rule_lake) == 1)
  lake_ha_min <- rule_lake[[1]]$lake_ha_min
  stopifnot(is.numeric(lake_ha_min), length(lake_ha_min) == 1,
            is.finite(lake_ha_min))

  # ==========================================================================
  # Watershed polygon
  # ==========================================================================
  # Delineate the study area between the two points — network subtraction
  # (upstream of Byman minus upstream of Ailport), no spatial clipping.
  message("Delineating study area watershed...")
  aoi <- frs_watershed_at_measure(conn, blk, drm_byman,
    upstream_measure = drm_ailport)

  # ==========================================================================
  # Step 1: Extract stream network and enrich
  # ==========================================================================
  # frs_network(to=) writes the FWA base stream network to a working table
  # on PostgreSQL. Data stays on the DB — no R memory bottleneck.
  # frs_col_join() adds channel width from the fwapg regression model.
  # frs_col_generate() converts gradient to a PostgreSQL generated column
  # so it auto-recomputes when geometry is split by breaks.
  message("Extracting stream network to working table...")
  conn |>
    frs_network(blk, drm_byman, upstream_measure = drm_ailport,
      to = "working.byman_habitat") |>
    frs_col_join("working.byman_habitat",
      from = "fwa_stream_networks_channel_width",
      cols = c("channel_width", "channel_width_source"),
      by = "linear_feature_id") |>
    frs_col_generate("working.byman_habitat")

  # Snapshot of the network before any breaks (for edge type plot)
  before <- frs_db_query(conn,
    "SELECT gradient, channel_width, edge_type, waterbody_key, geom
     FROM working.byman_habitat
     ORDER BY linear_feature_id, downstream_route_measure")

  # ==========================================================================
  # Step 2: Access barriers
  # ==========================================================================
  # Two sources of access barriers for coho:
  #
  # 1. Gradient barriers — 100m segments where gradient >= 15%, sampled
  #    over 100m intervals using fwa_slopealonginterval().
  #
  # 2. Barrier falls — the bundled falls.csv (from bcfishpass) loaded to
  #    working.falls, where barrier_ind = TRUE, located on the streams in the
  #    working table (scoped to its blue_line_keys). The label "blocked" is
  #    what frs_habitat() blocks on; frs_classify(breaks =) below blocks at
  #    every break whatever its label.
  #
  # frs_habitat_access() writes both to one breaks table and adds the
  # watershed codes frs_classify() needs.
  message("Finding access barriers (gradient >= ",
          access_gradient_max * 100, "% + barrier falls)...")

  frs_habitat_access(conn, "working.byman_habitat",
    threshold = access_gradient_max,
    to = "working.breaks_access",
    break_sources = list(
      list(table = "working.falls", where = "barrier_ind = TRUE",
           label = "blocked")))

  # Split stream geometry at all access barrier locations
  frs_break_apply(conn, "working.byman_habitat",
    breaks = "working.breaks_access")

  # Label each segment as accessible or not — segments upstream of any
  # access barrier (gradient or falls) are inaccessible to coho
  conn |>
    frs_classify("working.byman_habitat", label = "accessible",
      breaks = "working.breaks_access")

  # Access break points with geometry for plotting (locate on network
  # using ST_LocateAlong — same approach as bcfishpass barriers_gradient.sql)
  breaks_access_sf <- frs_db_query(conn,
    "SELECT b.blue_line_key, b.downstream_route_measure,
       ST_Force2D((ST_Dump(ST_LocateAlong(s.geom, b.downstream_route_measure))).geom)::geometry(Point, 3005) AS geom
     FROM working.breaks_access b
     JOIN whse_basemapping.fwa_stream_networks_sp s
       ON b.blue_line_key = s.blue_line_key
       AND b.downstream_route_measure >= s.downstream_route_measure
       AND b.downstream_route_measure < s.upstream_route_measure
     ORDER BY b.blue_line_key, b.downstream_route_measure")

  # ==========================================================================
  # Step 3: Habitat classification
  # ==========================================================================
  # Break at the habitat gradient threshold (5.49%) — splits segments at
  # gradient transitions so classification is precise.
  message("Breaking at habitat gradient threshold (",
          spawn_gradient_max * 100, "%)...")
  conn |>
    frs_break("working.byman_habitat",
      attribute = "gradient",
      threshold = spawn_gradient_max,
      to = "working.breaks_habitat")

  # Classify habitat within accessible reaches only.
  # Baseline spawning uses gradient 0-5.49% (bcfishpass default, no minimum).
  # Rearing uses the same gradient range with wider channel width.
  # Lake rearing is frs_habitat()'s rule: segments in a lake or reservoir of at
  # least lake_ha_min hectares, with no width or gradient test. A
  # waterbody_key can span several polygons, and fwa_lakes_poly repeats some
  # keys, so each key takes its largest polygon's area.
  message("Joining lake and reservoir area...")
  frs_col_join(conn, "working.byman_habitat",
    from = "(SELECT waterbody_key, max(area_ha) AS lake_ha
             FROM (SELECT waterbody_key, area_ha
                   FROM whse_basemapping.fwa_lakes_poly
                   UNION ALL
                   SELECT waterbody_key, area_ha
                   FROM whse_basemapping.fwa_manmade_waterbodies_poly) u
             GROUP BY waterbody_key)",
    cols = "lake_ha", by = "waterbody_key")

  message("Classifying habitat...")
  conn |>
    frs_classify("working.byman_habitat", label = "co_spawning",
      ranges = list(gradient = c(0, spawn_gradient_max),
                    channel_width = spawn_cw),
      where = "accessible IS TRUE") |>
    frs_classify("working.byman_habitat", label = "co_rearing",
      ranges = params_co$ranges$rear[c("gradient", "channel_width")],
      where = "accessible IS TRUE") |>
    frs_classify("working.byman_habitat", label = "co_lake_rearing",
      ranges = list(lake_ha = c(lake_ha_min, 1e9)),
      where = "accessible IS TRUE")

  # Collapse boolean labels into a single mapping code column.
  # Priority order: spawning > rearing > lake rearing > accessible > inaccessible.
  conn |>
    frs_categorize("working.byman_habitat",
      label = "habitat_type",
      cols = c("co_spawning", "co_rearing", "co_lake_rearing", "accessible"),
      values = c("CO_SPAWNING", "CO_REARING", "CO_LAKE_REARING", "ACCESSIBLE"),
      default = "INACCESSIBLE")

  # Read the fully classified network
  classified <- frs_db_query(conn,
    "SELECT linear_feature_id, blue_line_key, edge_type, gradient,
            channel_width, waterbody_key, lake_ha, accessible, co_spawning,
            co_rearing, co_lake_rearing, habitat_type, geom
     FROM working.byman_habitat
     ORDER BY linear_feature_id, downstream_route_measure")

  # ==========================================================================
  # Step 4: Waterbodies
  # ==========================================================================
  # Waterbodies on coho habitat — only those connected to accessible streams
  # with rearing or lake rearing classification. Clipped to study area polygon
  # so boundary-straddling waterbodies don't extend outside the AOI.
  message("Reading waterbodies...")
  waterbodies <- frs_network(conn, blk, drm_byman,
    upstream_measure = drm_ailport, clip = aoi,
    tables = list(
      lakes = list(table = "whse_basemapping.fwa_lakes_poly",
        from = "working.byman_habitat",
        extra_where = "co_rearing IS TRUE OR co_lake_rearing IS TRUE"),
      wetlands = list(table = "whse_basemapping.fwa_wetlands_poly",
        from = "working.byman_habitat",
        extra_where = "co_rearing IS TRUE")))

  waterbodies <- lapply(waterbodies, vignette_rows_sort)

  # All accessible waterbodies (background layer for mapping)
  all_wb <- frs_network(conn, blk, drm_byman,
    upstream_measure = drm_ailport, clip = aoi,
    tables = list(
      lakes = list(table = "whse_basemapping.fwa_lakes_poly",
        from = "working.byman_habitat", extra_where = "accessible IS TRUE"),
      wetlands = list(table = "whse_basemapping.fwa_wetlands_poly",
        from = "working.byman_habitat", extra_where = "accessible IS TRUE")))
  all_wb <- lapply(all_wb, vignette_rows_sort)

  # ==========================================================================
  # Step 5: Aggregate habitat upstream of crossings
  # ==========================================================================
  # Create a points table with crossings in the subbasin plus the subbasin
  # outlet point to get total habitat lengths. frs_aggregate() traverses the
  # network upstream from each point and sums classified habitat.
  message("Aggregating habitat at crossings...")
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS working.byman_crossings")
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE working.byman_crossings AS
     SELECT aggregated_crossings_id AS id, blue_line_key, downstream_route_measure
     FROM working.crossings
     WHERE blue_line_key = %s
       AND downstream_route_measure >= %s AND downstream_route_measure <= %s
     UNION ALL
     SELECT 'subbasin_total' AS id, %s AS blue_line_key, %s AS downstream_route_measure",
    blk, drm_byman, drm_ailport, blk, drm_byman))

  crossings <- frs_db_query(conn,
    sprintf("SELECT aggregated_crossings_id, blue_line_key,
            downstream_route_measure, barrier_status, geom
     FROM working.vignette_crossings
     WHERE blue_line_key = %s
       AND downstream_route_measure >= %s AND downstream_route_measure <= %s
     ORDER BY downstream_route_measure, aggregated_crossings_id",
     blk, drm_byman, drm_ailport))

  agg <- frs_aggregate(conn,
    points = "working.byman_crossings",
    features = "working.byman_habitat",
    id_col = c("id", "blue_line_key", "downstream_route_measure"),
    metrics = c(
      total_km = "ROUND(SUM(ST_Length(f.geom))::numeric / 1000, 1)",
      accessible_km = "ROUND(SUM(CASE WHEN f.accessible IS TRUE THEN ST_Length(f.geom) ELSE 0 END)::numeric / 1000, 1)",
      spawning_km = "ROUND(SUM(CASE WHEN f.co_spawning IS TRUE THEN ST_Length(f.geom) ELSE 0 END)::numeric / 1000, 1)",
      rearing_km = "ROUND(SUM(CASE WHEN f.co_rearing IS TRUE THEN ST_Length(f.geom) ELSE 0 END)::numeric / 1000, 1)",
      lake_rearing_km = "ROUND(SUM(CASE WHEN f.co_lake_rearing IS TRUE THEN ST_Length(f.geom) ELSE 0 END)::numeric / 1000, 1)"),
    direction = "upstream")
  agg <- agg[order(agg$id, method = "radix"), ]
  rownames(agg) <- NULL

  # ==========================================================================
  # Step 6: Spawning scenario comparison
  # ==========================================================================
  # The baseline uses spawn gradient min = 0% (bcfishpass default).
  # We classify three additional scenarios with increasing minimum gradients
  # to show the effect of excluding low-gradient reaches where salmonids
  # are unlikely to spawn.
  message("Classifying spawning scenarios...")
  conn |>
    frs_classify("working.byman_habitat", label = "co_spawn_025",
      ranges = list(gradient = c(0.0025, spawn_gradient_max),
                    channel_width = c(spawn_cw[1], 9999)),
      where = "accessible IS TRUE") |>
    frs_classify("working.byman_habitat", label = "co_spawn_05",
      ranges = list(gradient = c(0.005, spawn_gradient_max),
                    channel_width = c(spawn_cw[1], 9999)),
      where = "accessible IS TRUE") |>
    frs_classify("working.byman_habitat", label = "co_spawn_075",
      ranges = list(gradient = c(0.0075, spawn_gradient_max),
                    channel_width = c(spawn_cw[1], 9999)),
      where = "accessible IS TRUE")

  scenarios <- frs_db_query(conn,
    "SELECT co_spawning, co_spawn_025, co_spawn_05, co_spawn_075, geom
     FROM working.byman_habitat
     ORDER BY linear_feature_id, downstream_route_measure")

  # ==========================================================================
  # Falls for mapping
  # ==========================================================================
  # The barrier falls, from the rows the access step read
  falls <- vignette_rows_sort(frs_network(conn, blk, drm_byman,
    upstream_measure = drm_ailport, tables = list(falls = vignette_falls_table())))

  # ==========================================================================
  # Clean up working tables
  # ==========================================================================
}, finally = {
  for (tbl in tbls_scratch) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
  }
  vignette_points_drop(conn, created)
  DBI::dbDisconnect(conn)
})

# ==========================================================================
# Save, only if the content changed
# ==========================================================================
d <- list(before = before, classified = classified,
          breaks_access_sf = breaks_access_sf,
          waterbodies = waterbodies, all_wb = all_wb, falls = falls,
          crossings = crossings, agg = agg, scenarios = scenarios, aoi = aoi)
if (file.exists(path_out) && identical(readRDS(path_out), d)) {
  message(path_out, " unchanged")
} else {
  saveRDS(d, path_out)
  message("Saved ", path_out)
}
message("  Before: ", nrow(before), " segments")
message("  Classified: ", nrow(classified), " segments")
message("  Crossings: ", nrow(crossings))
message("  Falls: ", nrow(falls))
message("Done.")
