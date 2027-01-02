# Build inst/extdata/parameters_fresh.csv: fresh's per-species access,
# gradient-floor and connectivity-clustering parameters.
#
# Run from the repo root: Rscript data-raw/parameters_fresh.R
#
# Sources, per column, read at smnorris/bcfishpass commit 7bafb952
# (2026-11-26):
#
# - access_gradient_max: the gradient barrier classes each species' access
#   model blocks at, model/01_access/sql/model_access_<sp>.sql. BT, CT, DV,
#   RB: GRADIENT_25 and up (model_access_bt.sql, model_access_ct_dv_rb.sql);
#   CH, CM, CO, PK, SK: GRADIENT_15 and up (model_access_ch_cm_co_pk_sk.sql);
#   ST, WCT: GRADIENT_20 and up (model_access_st.sql, model_access_wct.sql).
# - spawn_gradient_min: 0 for every species. No spawning block in
#   model/02_habitat_linear/sql/load_habitat_linear_<sp>.sql tests a gradient
#   floor, only `s.gradient <= t.spawn_gradient_max` (fresh#219).
# - rear_gradient_min: 0. The rearing blocks test only
#   `s.gradient <= t.rear_gradient_max`.
# - cluster_*: rearing clusters for BT, CH, CO, ST and WCT as their
#   load_habitat_linear_<sp>.sql runs them: rearing downstream of spawning
#   (ST_ClusterDBSCAN, spawning upstream of the cluster or of the stream it
#   joins within 10 m of the confluence) and rearing upstream of spawning
#   (downstream trace capped at 10,000 m, no grade of 5% or more between).
#   Two parts are fresh's own: the stream a cluster joins is tried only where
#   the watershed code has more than one label (fresh#428), and spawning is
#   read in every watershed group the streams table holds, not one.
#   BT clusters like the others (load_habitat_linear_bt.sql; fresh#219).
#   CM and PK have no rearing blocks. SK's rearing is lake-based in
#   bcfishpass; fresh clusters its stream rearing and its spawning against
#   rearing (cluster_spawn_*, 3,000 m).
#
# Not modelled by bcfishpass, fresh's own: the KO row (access as the other
# salmon, spawning clustered against rearing like SK) and CT, DV and RB's
# cluster settings (none).
pf <- data.frame(
  species_code = c("BT", "CH", "CM", "CO", "CT", "DV", "KO", "PK", "RB",
                   "SK", "ST", "WCT"),
  access_gradient_max = c(0.25, 0.15, 0.15, 0.15, 0.25, 0.25, 0.15, 0.15,
                          0.25, 0.15, 0.20, 0.20),
  spawn_gradient_min = 0,
  rear_gradient_min = 0,
  cluster_rearing = c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE,
                      FALSE, TRUE, TRUE, TRUE),
  stringsAsFactors = FALSE
)
rear <- pf$cluster_rearing
pf$cluster_direction <- ifelse(rear, "both", NA_character_)
pf$cluster_bridge_gradient <- ifelse(rear, 0.05, NA_real_)
pf$cluster_bridge_distance <- ifelse(rear, 10000, NA_real_)
pf$cluster_confluence_m <- ifelse(rear, 10, NA_real_)

spawn <- pf$species_code %in% c("KO", "SK")
pf$cluster_spawning <- spawn
pf$cluster_spawn_direction <- ifelse(spawn, "both", NA_character_)
pf$cluster_spawn_bridge_gradient <- ifelse(spawn, 0.05, NA_real_)
pf$cluster_spawn_bridge_distance <- ifelse(spawn, 3000, NA_real_)
pf$cluster_spawn_confluence_m <- ifelse(spawn, 10, NA_real_)

# Empty cells stay empty (na = ""), and nothing is quoted, as the file has
# always been written.
utils::write.csv(pf, "inst/extdata/parameters_fresh.csv",
                 row.names = FALSE, quote = FALSE, na = "")
cat("Saved inst/extdata/parameters_fresh.csv:", nrow(pf), "species,",
    ncol(pf), "columns\n")
