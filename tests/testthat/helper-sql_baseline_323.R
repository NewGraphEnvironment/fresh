# Record every statement a fixed set of calls sends, for #323's baseline of
# today's SQL. `data-raw/sql_baseline_323.R` runs this and writes
# `fixtures/sql_baseline_323.rds` (on code #323 had not edited, then again for
# #428's one added line); `test-sql_baseline_323.R` runs it on the tree under
# test and compares. A change that should leave a default call's
# SQL alone is judged by that comparison.
#
# The statements are caught by a fake connection, not by mocking
# `.frs_db_execute()`: `.frs_cluster_both()` sends its phase 2 and phase 3
# through `DBI::dbGetQuery()`, which a mock of the execute helper never sees.
# Every DBI call on the fake connection is recorded, whichever path sent it.

.frs323_env <- new.env(parent = asNamespace("DBI"))

.frs323_respond <- function(statement) {
  cols <- c("id_segment", "watershed_group_code", "linear_feature_id",
            "blue_line_key", "downstream_route_measure",
            "upstream_route_measure", "species_code", "spawning",
            "rearing", "lake_rearing", "wetland_rearing")
  if (grepl("LIMIT 0", statement, fixed = TRUE)) {
    return(as.data.frame(
      stats::setNames(rep(list(character(0)), length(cols)), cols)))
  }
  if (grepl("DISTINCT species_code", statement, fixed = TRUE)) {
    return(data.frame(species_code = c("CO", "ST")))
  }
  if (grepl("cluster_minimums", statement, fixed = TRUE)) {
    return(data.frame(cluster_id = c(1L, 2L)))
  }
  data.frame(n = 0L)
}

.frs323_conn <- function() {
  if (!methods::isClass("FrsRecConn323", where = .frs323_env)) {
    methods::setClass("FrsRecConn323", contains = "DBIConnection",
      slots = c(log = "environment"), where = .frs323_env)
    methods::setMethod("dbGetQuery",
      methods::signature("FrsRecConn323", "character"),
      function(conn, statement, ...) {
        conn@log$sql <- c(conn@log$sql, statement)
        .frs323_respond(statement)
      }, where = .frs323_env)
    methods::setMethod("dbExecute",
      methods::signature("FrsRecConn323", "character"),
      function(conn, statement, ...) {
        conn@log$sql <- c(conn@log$sql, statement)
        0L
      }, where = .frs323_env)
  }
  log <- new.env()
  log$sql <- character(0)
  methods::new("FrsRecConn323", log = log)
}

# Run `expr` on a fresh recording connection `cn` and return what it sent.
# Both tables carry the parent segment unless `lfid = FALSE`, and the NULL-group
# guard is stood in, as `test-frs_cluster.R` does.
.frs323_record <- function(fn, lfid = TRUE) {
  cn <- .frs323_conn()
  cols <- c("id_segment", "watershed_group_code",
            if (lfid) "linear_feature_id")
  testthat::with_mocked_bindings(
    fn(cn),
    .frs_group_required = function(conn, table) invisible(NULL),
    .frs_cols_of = function(conn, tbl) cols,
    .package = "fresh")
  cn@log$sql
}

sql_baseline_323_record <- function() {
  ns <- asNamespace("fresh")
  out <- list()

  out$overlay_bridged <- .frs323_record(function(cn) {
    ns$frs_habitat_overlay(cn, from = "w.known", to = "w.habitat",
      bridge = "w.streams", verbose = FALSE)
  })

  for (lfid in c(TRUE, FALSE)) {
    for (d in c("upstream", "downstream", "both")) {
      key <- sprintf("cluster_%s_%s", d, if (lfid) "lfid" else "nolfid")
      out[[key]] <- .frs323_record(function(cn) {
        ns$frs_cluster(cn, "w.streams", "w.habitat", species = "CO",
          direction = d, verbose = FALSE)
      }, lfid = lfid)
    }
  }

  # CO reaches the rearing cluster ("both") and the generic spawning cluster
  # with its distance filter; BT the rearing cluster ("upstream") and the
  # lake bucket filter.
  params <- list(
    CO = list(rules = list(
      spawn = list(list(edge_types = "stream", requires_connected = "rearing",
                        connected_distance_max = 3000)),
      rear = list(list(edge_types = "stream")))),
    BT = list(rules = list(
      spawn = list(list(edge_types = "stream")),
      rear = list(list(edge_types = "stream"),
                  list(waterbody_type = "L", requires_connected = "spawning",
                       connected_distance_max = 2000)))))
  pf <- data.frame(
    species_code = c("CO", "BT"),
    cluster_rearing = c(TRUE, TRUE),
    cluster_direction = c("both", "upstream"),
    cluster_bridge_gradient = c(0.05, NA),
    cluster_bridge_distance = c(10000, NA),
    cluster_confluence_m = c(10, NA),
    cluster_spawning = c(TRUE, FALSE),
    cluster_spawn_direction = c(NA_character_, NA_character_),
    cluster_spawn_bridge_gradient = c(NA_real_, NA_real_),
    cluster_spawn_bridge_distance = c(NA_real_, NA_real_),
    cluster_spawn_confluence_m = c(NA_real_, NA_real_),
    stringsAsFactors = FALSE)
  out$run_connectivity <- .frs323_record(function(cn) {
    ns$.frs_run_connectivity(cn, "w.streams", "w.habitat",
      species = c("CO", "BT"), params = params, params_fresh = pf,
      verbose = FALSE)
  })

  out
}
