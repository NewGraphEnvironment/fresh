#' Validate Cluster Connectivity on Stream Network
#'
#' Check whether clusters of segments sharing one label are connected
#' to segments with another label on the stream network. Disconnected
#' clusters have their label set to `FALSE`.
#'
#' Uses `ST_ClusterDBSCAN(geom, 1, 1)` to group physically adjacent
#' segments, then validates each cluster by checking for
#' `label_connect` in the specified direction.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Schema-qualified streams table with geometry
#'   and ltree columns (from [frs_network_segment()]). Must carry
#'   `watershed_group_code`.
#' @param habitat Character. Schema-qualified habitat table with boolean
#'   label columns (from [frs_habitat_classify()]). Must carry
#'   `watershed_group_code`. Where both tables carry `linear_feature_id`,
#'   `downstream_route_measure` and `upstream_route_measure`, as tables
#'   [frs_habitat_classify()] writes do, a habitat row is matched to its
#'   segment on those and the group, so a shared table is safe: rows for
#'   other ground, and rows a species kept from an earlier cut of the same
#'   stream whose extent is no current segment's, are neither read nor cleared
#'   (fresh#242, fresh#293, fresh#300).
#'   Without the measures the match is on `id_segment`, the group and
#'   `linear_feature_id` where both carry it, which leaves other ground alone
#'   but can take a row kept from an earlier cut for another stretch of the
#'   same parent. On a network with no `linear_feature_id`, `id_segment` and
#'   the group are the only key there is. `species = NULL` resolves the
#'   species present on `table`'s parent segments, one present only in rows
#'   from an earlier cut included.
#' @param label_cluster Character. Boolean column name in `habitat` to
#'   cluster on. Default `"rearing"`.
#' @param label_connect Character. Boolean column name in `habitat` that
#'   must exist in the specified direction for a cluster to be valid.
#'   Default `"spawning"`.
#' @param species Character vector or `NULL`. Species codes to process.
#'   `NULL` processes all species in the habitat table. Default `NULL`.
#' @param direction Character. Where the connection must be relative to
#'   the cluster: `"upstream"`, `"downstream"`, or `"both"`. Default
#'   `"upstream"`.
#' @param bridge_gradient Numeric. Maximum gradient on any single segment
#'   between cluster and connection. Applied segment-by-segment along
#'   the downstream trace path. Upstream check is boolean (no gradient
#'   constraint) because the branching network makes path ordering
#'   unreliable. Default `0.05` (5%).
#' @param bridge_distance Numeric. Maximum cumulative network distance in
#'   metres to search for connection downstream. Default `10000` (10 km).
#' @param confluence_m Numeric. Confluence tolerance in metres. When a
#'   cluster's most-downstream point is within this distance of a
#'   confluence, the upstream check also considers the parent stream. It does
#'   so only where the watershed code has more than one label: a code of one
#'   label, such as `100`, has no parent, so a cluster there is never kept by
#'   `label_connect` on another river. A river that runs into the sea has two
#'   labels, such as `920.388982`, and the first is a stretch of coast, not a
#'   stream. There the check can still count `label_connect` on another river
#'   of that coast (fresh#438). Default `10`.
#' @param connect_extra Character or `NULL`. Schema-qualified table of
#'   segments that count as `label_connect` TRUE for the cluster checks
#'   without being written into it: one row per segment and species, with
#'   `table`'s `id_segment`, `watershed_group_code`, `species_code`, and
#'   `linear_feature_id` where `habitat` and `table` both carry it.
#'   [frs_habitat_connect()] builds one from a known-habitat table, so known
#'   spawning keeps rearing connected to it while `spawning` stays modelled
#'   (fresh#189). In `"both"` mode its segments are also protected as phase 1
#'   protects a segment that is itself `label_connect`. `NULL` (default): only
#'   `label_connect` counts.
#' @param connect_extra_upstream Logical. Whether the upstream check (a
#'   connection upstream of the cluster: `"upstream"` mode, and the upstream
#'   half of `"both"`) takes `connect_extra` too. The downstream check always
#'   does. Default `TRUE`.
#' @param verbose Logical. Print progress. Default `TRUE`.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # --- Why cluster connectivity matters ---
#' #
#' # frs_habitat_classify() labels segments as rearing or spawning
#' # based on gradient and channel width. But a rearing segment has
#' # no ecological value for anadromous species unless juveniles can
#' # reach spawning habitat. A headwater stream with perfect rearing
#' # conditions but no spawning upstream or downstream is a dead end.
#' #
#' # frs_cluster() groups adjacent rearing segments into clusters,
#' # then checks if each cluster connects to spawning on the network.
#' # Disconnected clusters get rearing set to FALSE.
#'
#' # After frs_network_segment() + frs_habitat_classify():
#' DBI::dbGetQuery(conn, "
#'   SELECT watershed_group_code,
#'          count(*) FILTER (WHERE rearing) AS rearing_before
#'   FROM fresh.streams_habitat
#'   WHERE species_code = 'CO'
#'   GROUP BY watershed_group_code")
#' #>   rearing_before
#' #> 1             33
#'
#' # Upstream check: keep rearing only if spawning exists upstream.
#' # Anadromous juveniles rear downstream of where adults spawn.
#' frs_cluster(conn,
#'   table = "fresh.streams",
#'   habitat = "fresh.streams_habitat",
#'   species = "CO",
#'   direction = "upstream")
#' #>   CO: 2 disconnected removed (31 rearing remaining, 0.6s)
#'
#' # Downstream check: keep rearing only if spawning exists downstream
#' # within 10km, with no segment steeper than 5% in between.
#' # Juveniles can drift downstream but can't pass steep barriers
#' # to reach spawning habitat above.
#' frs_cluster(conn,
#'   table = "fresh.streams",
#'   habitat = "fresh.streams_habitat",
#'   species = "CO",
#'   direction = "downstream",
#'   bridge_gradient = 0.05,
#'   bridge_distance = 10000)
#'
#' # Both directions — valid if connected in either direction.
#' # Run per species with parameters from parameters_fresh.csv:
#' pf <- utils::read.csv(system.file("extdata",
#'   "parameters_fresh.csv", package = "fresh"))
#' for (i in which(pf$cluster_rearing)) {
#'   sp <- pf$species_code[i]
#'   frs_cluster(conn,
#'     table = "fresh.streams",
#'     habitat = "fresh.streams_habitat",
#'     species = sp,
#'     direction = pf$cluster_direction[i],
#'     bridge_gradient = pf$cluster_bridge_gradient[i],
#'     bridge_distance = pf$cluster_bridge_distance[i],
#'     confluence_m = pf$cluster_confluence_m[i])
#' }
#'
#' DBI::dbDisconnect(conn)
#' }
frs_cluster <- function(conn, table, habitat,
                        label_cluster = "rearing",
                        label_connect = "spawning",
                        species = NULL,
                        direction = "upstream",
                        bridge_gradient = 0.05,
                        bridge_distance = 10000,
                        confluence_m = 10,
                        connect_extra = NULL,
                        connect_extra_upstream = TRUE,
                        verbose = TRUE) {
  .frs_validate_identifier(table, "streams table")
  .frs_validate_identifier(habitat, "habitat table")
  .frs_validate_identifier(label_cluster, "label_cluster column")
  .frs_validate_identifier(label_connect, "label_connect column")
  stopifnot(is.character(label_cluster), length(label_cluster) == 1)
  stopifnot(is.character(label_connect), length(label_connect) == 1)
  stopifnot(direction %in% c("upstream", "downstream", "both"))
  stopifnot(is.numeric(bridge_gradient), length(bridge_gradient) == 1)
  stopifnot(is.numeric(bridge_distance), length(bridge_distance) == 1)
  stopifnot(is.numeric(confluence_m), length(confluence_m) == 1)
  if (!is.null(connect_extra)) {
    stopifnot(is.character(connect_extra), length(connect_extra) == 1)
    .frs_validate_identifier(connect_extra, "connect_extra table")
  }
  if (!is.logical(connect_extra_upstream) ||
      length(connect_extra_upstream) != 1 || is.na(connect_extra_upstream)) {
    stop("connect_extra_upstream must be TRUE or FALSE", call. = FALSE)
  }

  # Every habitat match below equates the group, so a segment with none would
  # be read by no pass, and the species lookup would find nothing (fresh#308).
  .frs_group_required(conn, table)

  # Resolve species list. Scoped to the ground `table` holds: a shared
  # `habitat` can carry species that only occur elsewhere, and each would
  # otherwise cost a full pass that can match nothing. Since fresh#293 the
  # scope is the job's own parent segments where both tables carry them, not
  # the whole watershed group -- a group can now hold a species another job
  # wrote, which this job has no streams for.
  lfid <- .frs_lfid_pair(conn, habitat, table)
  part_col <- if (lfid) "linear_feature_id" else "watershed_group_code"
  # The extra rows are matched to the streams rows on the habitat key, so they
  # carry every column of it (fresh#189).
  if (!is.null(connect_extra)) {
    cols_extra <- .frs_cols_of(conn, connect_extra)
    if (length(cols_extra) == 0) {
      stop(sprintf("connect_extra table %s not found", connect_extra),
           call. = FALSE)
    }
    cols_need <- c("id_segment", "watershed_group_code", "species_code",
                   if (lfid) "linear_feature_id")
    miss <- setdiff(cols_need, cols_extra)
    if (length(miss) > 0) {
      stop(sprintf(paste0(
        "connect_extra table %s is missing %s: its rows are matched to the ",
        "streams rows on the key the habitat match uses"),
        connect_extra, paste(miss, collapse = ", ")), call. = FALSE)
    }
  }
  # The upstream check (spawning upstream of the cluster) takes the extra rows
  # only where the caller says so; the downstream check always does.
  extra_up <- if (connect_extra_upstream) connect_extra else NULL
  part <- .frs_wsg_in(table, part_col)
  if (is.null(species)) {
    species <- DBI::dbGetQuery(conn, sprintf(
      "SELECT DISTINCT h.species_code FROM %s h
       WHERE EXISTS (
         SELECT 1 FROM %s s
         WHERE s.%s = h.%s)",
      habitat, table, part_col, part_col
    ))$species_code
  }

  for (sp in species) {
    t0 <- proc.time()

    n_before <- 0L
    if (verbose) {
      n_before <- DBI::dbGetQuery(conn, sprintf(
        "SELECT count(*) FILTER (WHERE %s)::int AS n FROM %s
         WHERE species_code = %s%s",
        label_cluster, habitat, .frs_quote_string(sp),
        part))$n
    }

    if (direction == "both") {
      # Both directions evaluated independently on original data,
      # then combined: valid if connected in EITHER direction
      .frs_cluster_both(conn, table, habitat,
        label_cluster, label_connect, sp,
        confluence_m, bridge_gradient, bridge_distance,
        connect_extra = connect_extra,
        connect_extra_upstream = connect_extra_upstream)
    } else if (direction == "upstream") {
      .frs_cluster_upstream(conn, table, habitat,
        label_cluster, label_connect, sp, confluence_m,
        connect_extra = extra_up)
    } else {
      .frs_cluster_downstream(conn, table, habitat,
        label_cluster, label_connect, sp,
        bridge_gradient, bridge_distance,
        connect_extra = connect_extra)
    }

    if (verbose) {
      n_after <- DBI::dbGetQuery(conn, sprintf(
        "SELECT count(*) FILTER (WHERE %s)::int AS n FROM %s
         WHERE species_code = %s%s",
        label_cluster, habitat, .frs_quote_string(sp),
        part))$n
      elapsed <- round((proc.time() - t0)["elapsed"], 1)
      cat("  ", sp, ": ", n_before - n_after, " disconnected removed (",
          n_after, " ", label_cluster, " remaining, ", elapsed, "s)\n",
          sep = "")
    }
  }

  invisible(conn)
}


#' Upstream cluster connectivity check
#'
#' For each cluster of `label_cluster` segments, check if `label_connect`
#' exists upstream of the cluster's most-downstream point. Sets
#' `label_cluster = FALSE` for segments in clusters that fail.
#'
#' Uses 8-arg `FWA_Upstream()` for positional precision. When the
#' cluster minimum is within `confluence_m` of a confluence, also
#' checks the parent stream via `subpath(wscode_ltree, 0, -1)`, where the
#' watershed code has more than one label (fresh#428).
#'
#' Note: upstream check is boolean (spawning exists anywhere upstream),
#' not path-based. FWA_Upstream returns all upstream segments including
#' tributaries — row_number ordering interleaves tributaries with
#' mainstem, making path gradient checks unreliable.
#'
#' @noRd
.frs_cluster_upstream <- function(conn, table, habitat,
                                  label_cluster, label_connect,
                                  species, confluence_m,
                                  connect_extra = NULL) {
  sp_quoted <- .frs_quote_string(species)
  conf_m <- .frs_sql_num(confluence_m)
  # The habitat table is shared, and since fresh#293 narrowed the partition
  # delete one watershed group can hold two jobs' rows with independently
  # derived id_segments. Every match against it goes through the one builder,
  # and the cluster rows carry the parent segment so the write-back can pin on
  # it too.
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)
  # On the extent the cluster rows carry the segment's own id and measures,
  # not the habitat row's id, which another run may have given it.
  seg <- if (extent) "s" else "h"
  lfid_col <- paste0(
    if (lfid) "\n         s.linear_feature_id," else "",
    if (extent) "\n         s.upstream_route_measure," else "")
  # Known spawning (fresh#189): a second branch over the same upstream test,
  # taking the streams rows the extra table names. Absent, the text is
  # unchanged.
  up_extra <- if (is.null(connect_extra)) "" else paste0(
    "\n       UNION",
    "\n       SELECT DISTINCT cm.cluster_id",
    "\n       FROM cluster_minimums cm",
    "\n       INNER JOIN ", table, " st ON ",
    .frs_cluster_extra(connect_extra, "st", sp_quoted, lfid),
    "\n       WHERE\n", .frs_cluster_up_pred(conf_m, 9))

  sql <- sprintf(
    "WITH clustering AS (
       SELECT
         %s.id_segment,
         s.watershed_group_code,%s
         ST_ClusterDBSCAN(s.geom, 1, 1) OVER () AS cluster_id,
         s.wscode_ltree,
         s.localcode_ltree,
         s.blue_line_key,
         s.downstream_route_measure
       FROM %s h
       INNER JOIN %s s ON %s
       WHERE h.species_code = %s
         AND h.%s IS TRUE
     ),

     cluster_minimums AS (
       SELECT DISTINCT ON (cluster_id)
         cluster_id,
         wscode_ltree,
         localcode_ltree,
         blue_line_key,
         downstream_route_measure
       FROM clustering
       ORDER BY cluster_id,
                wscode_ltree ASC,
                localcode_ltree ASC,
                downstream_route_measure ASC
     ),

     valid_clusters AS (
       SELECT DISTINCT cm.cluster_id
       FROM cluster_minimums cm
       INNER JOIN %s h2 ON h2.species_code = %s
         AND h2.%s IS TRUE
       INNER JOIN %s st ON %s
       WHERE
%s%s
     )

     UPDATE %s h
     SET %s = FALSE
     FROM clustering c
     WHERE %s
       AND h.species_code = %s
       AND c.cluster_id NOT IN (SELECT cluster_id FROM valid_clusters)",
    seg, lfid_col, habitat, table, .frs_key_match("h", "s", lfid, extent),
    sp_quoted, label_cluster,
    habitat, sp_quoted, label_connect, table,
    .frs_key_match("h2", "st", lfid, extent),
    .frs_cluster_up_pred(conf_m, 9), up_extra,
    habitat, label_cluster, .frs_key_match("h", "c", lfid, extent), sp_quoted)

  .frs_db_execute(conn, sql)
}


#' Downstream cluster connectivity check
#'
#' For each cluster of `label_cluster` segments, trace downstream along
#' the mainstem using `fwa_downstreamtrace()`. Check if `label_connect`
#' exists within `bridge_distance`, with no segment exceeding
#' `bridge_gradient` between the cluster and the connection.
#'
#' @noRd
.frs_cluster_downstream <- function(conn, table, habitat,
                                    label_cluster, label_connect,
                                    species, bridge_gradient,
                                    bridge_distance,
                                    connect_extra = NULL) {
  sp_quoted <- .frs_quote_string(species)
  bg <- .frs_sql_num(bridge_gradient)
  bd <- .frs_sql_num(bridge_distance)
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)
  # On the extent the cluster rows carry the segment's own id and measures,
  # not the habitat row's id, which another run may have given it.
  seg <- if (extent) "s" else "h"
  lfid_col <- paste0(
    if (lfid) "\n         s.linear_feature_id," else "",
    if (extent) "\n         s.upstream_route_measure," else "")
  # Known spawning (fresh#189) counts as a connection on the traced segment
  # too: an EXISTS on the streams rows, so no row is multiplied. Absent, the
  # text is unchanged.
  dn_open <- if (is.null(connect_extra)) "" else "("
  dn_close <- if (is.null(connect_extra)) "" else paste0(
    "\n         OR EXISTS (",
    "\n           SELECT 1 FROM ", table, " s",
    "\n           WHERE s.linear_feature_id = t.linear_feature_id",
    "\n             AND ", .frs_cluster_extra(connect_extra, "s", sp_quoted,
                                             lfid), "))")

  sql <- sprintf(
    "WITH clustering AS (
       SELECT
         %s.id_segment,
         s.watershed_group_code,%s
         ST_ClusterDBSCAN(s.geom, 1, 1) OVER () AS cluster_id,
         s.wscode_ltree,
         s.localcode_ltree,
         s.blue_line_key,
         s.downstream_route_measure
       FROM %s h
       INNER JOIN %s s ON %s
       WHERE h.species_code = %s
         AND h.%s IS TRUE
     ),

     cluster_minimums AS (
       SELECT DISTINCT ON (cluster_id)
         cluster_id,
         wscode_ltree,
         localcode_ltree,
         blue_line_key,
         downstream_route_measure
       FROM clustering
       ORDER BY cluster_id,
                wscode_ltree ASC,
                localcode_ltree ASC,
                downstream_route_measure ASC
     ),

     downstream AS (
       SELECT
         cm.cluster_id,
         t.linear_feature_id,
         t.blue_line_key,
         t.wscode,
         t.downstream_route_measure,
         t.gradient,
         %sEXISTS (
           SELECT 1 FROM %s s
           INNER JOIN %s h2 ON %s
           WHERE s.linear_feature_id = t.linear_feature_id
             AND h2.species_code = %s
             AND h2.%s IS TRUE
         )%s AS has_connect,
         -t.length_metre + SUM(t.length_metre) OVER (
           PARTITION BY cm.cluster_id
           ORDER BY t.wscode DESC, t.downstream_route_measure DESC
         ) AS dist_to_cluster
       FROM cluster_minimums cm
       CROSS JOIN LATERAL whse_basemapping.fwa_downstreamtrace(
         cm.blue_line_key,
         cm.downstream_route_measure
       ) t
       WHERE t.blue_line_key = t.watershed_key
     ),

     downstream_capped AS (
       SELECT
         row_number() OVER (
           PARTITION BY cluster_id
           ORDER BY wscode DESC, downstream_route_measure DESC
         ) AS rn,
         *
       FROM downstream
       WHERE dist_to_cluster < %s
     ),

     nearest_connect AS (
       SELECT DISTINCT ON (cluster_id) *
       FROM downstream_capped
       WHERE has_connect IS TRUE
       ORDER BY cluster_id, wscode DESC, downstream_route_measure DESC
     ),

     nearest_barrier AS (
       SELECT DISTINCT ON (cluster_id) *
       FROM downstream_capped
       WHERE gradient >= %s
       ORDER BY cluster_id, wscode DESC, downstream_route_measure DESC
     ),

     valid_clusters AS (
       SELECT a.cluster_id
       FROM nearest_connect a
       LEFT JOIN nearest_barrier b ON a.cluster_id = b.cluster_id
       WHERE b.rn IS NULL OR b.rn > a.rn
     )

     UPDATE %s h
     SET %s = FALSE
     FROM clustering c
     WHERE %s
       AND h.species_code = %s
       AND c.cluster_id NOT IN (SELECT cluster_id FROM valid_clusters)",
    seg, lfid_col, habitat, table, .frs_key_match("h", "s", lfid, extent),
    sp_quoted, label_cluster,
    dn_open, table, habitat, .frs_key_match("h2", "s", lfid, extent),
    sp_quoted, label_connect, dn_close,
    bd,
    bg,
    habitat, label_cluster, .frs_key_match("h", "c", lfid, extent), sp_quoted)

  .frs_db_execute(conn, sql)
}


#' Both-direction cluster connectivity check (three-phase)
#'
#' Phase 1: segments with BOTH `label_cluster` and `label_connect` TRUE
#' are always valid (on-spawning rearing). These are excluded from
#' clustering so they don't dilute cluster boundaries.
#'
#' Phase 2: upstream boolean — rearing clusters below spawning. Uses
#' `FWA_Upstream()` to check if spawning exists anywhere upstream.
#'
#' Phase 3: downstream trace — rearing clusters above spawning. Uses
#' `FWA_Downstream()` on the broken streams table (mainstem only) with
#' gradient bridge and distance cap.
#'
#' A cluster is valid if it passes Phase 2 OR Phase 3. Phase 1 segments
#' are always valid regardless of clustering.
#'
#' @noRd
.frs_cluster_both <- function(conn, table, habitat,
                              label_cluster, label_connect,
                              species, confluence_m,
                              bridge_gradient, bridge_distance,
                              connect_extra = NULL,
                              connect_extra_upstream = TRUE) {
  sp_quoted <- .frs_quote_string(species)
  conf_m <- .frs_sql_num(confluence_m)
  bg <- .frs_sql_num(bridge_gradient)
  bd <- .frs_sql_num(bridge_distance)
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)

  # Known spawning (fresh#189) at each place label_connect is read: phase 2's
  # upstream test (only with connect_extra_upstream), phase 3's traced
  # segment, and phase 1's protection in the final UPDATE. Each is built whole
  # here, so with no extra table every statement is today's text.
  has_extra <- !is.null(connect_extra)
  p2_extra <- if (!has_extra || !connect_extra_upstream) "" else paste0(
    "\n     UNION",
    "\n     SELECT DISTINCT cm.cluster_id",
    "\n     FROM cluster_minimums cm",
    "\n     INNER JOIN ", table, " st ON ",
    .frs_cluster_extra(connect_extra, "st", sp_quoted, lfid),
    "\n     WHERE\n", .frs_cluster_up_pred(conf_m, 7))
  p3_open <- if (has_extra) "(" else ""
  p3_close <- if (!has_extra) "" else paste0(
    "\n           OR ", .frs_cluster_extra(connect_extra, "st", sp_quoted,
                                             lfid), ")")
  p1_extra <- if (!has_extra) "" else paste0(
    "\n       AND NOT ",
    # The extra table names streams rows by id. On the extent the cluster row
    # has that id; the habitat row may hold another.
    .frs_cluster_extra(connect_extra, if (extent) "c" else "h", sp_quoted,
                       lfid))

  tmp_clusters <- sprintf("pg_temp.frs_clusters_%s",
    gsub("[^a-z0-9]", "", tolower(species)))

  # Phase 1: on-spawning segments — always valid (always retained as
  # `label_cluster = TRUE` regardless of cluster validation outcome).
  #
  # Earlier this function excluded phase-1 segments from the clustering
  # CTE itself, on the theory that they "didn't need" to participate.
  # That introduced a parity defect with bcfishpass: removing on-spawning
  # segments from clusters can shift `cluster_minimums` into the
  # confluence-boost zone (DRM < confluence_m) and re-validate clusters
  # that bridge_gradient should deny — see fresh#186 for the MORR ST
  # repro. bcfishpass keeps on-spawning segments in clusters; we now
  # match.
  #
  # Phase-1 protection lives in the final UPDATE, as `label_connect IS NOT
  # TRUE`: every row that UPDATE targets is joined to a `tmp_clusters` row,
  # and `tmp_clusters` holds exactly the habitat rows with `label_cluster IS
  # TRUE`, so on a target row "phase 1" is exactly `label_connect IS TRUE`.
  # `IS NOT TRUE`, not `= FALSE`: a NULL `label_connect` is not protected.
  # It was an `id_segment NOT IN (<ids>)` list read from `habitat` with no
  # group filter, so another group's phase-1 id protected this group's
  # segment (fresh#242).
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", tmp_clusters))
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s AS
     SELECT
       %s.id_segment,
       s.watershed_group_code,%s
       ST_ClusterDBSCAN(s.geom, 1, 1) OVER () AS cluster_id,
       s.wscode_ltree,
       s.localcode_ltree,
       s.blue_line_key,
       s.downstream_route_measure
     FROM %s h
     INNER JOIN %s s ON %s
     WHERE h.species_code = %s
       AND h.%s IS TRUE",
    tmp_clusters, if (extent) "s" else "h",
    paste0(if (lfid) "\n       s.linear_feature_id," else "",
           if (extent) "\n       s.upstream_route_measure," else ""),
    habitat, table, .frs_key_match("h", "s", lfid, extent),
    sp_quoted, label_cluster))

  .frs_db_execute(conn, sprintf(
    "CREATE INDEX ON %s (cluster_id)", tmp_clusters))

  # Phase 2: upstream boolean — rearing below spawning
  sql_phase2 <- sprintf(
    "WITH cluster_minimums AS (
       SELECT DISTINCT ON (cluster_id)
         cluster_id, wscode_ltree, localcode_ltree,
         blue_line_key, downstream_route_measure
       FROM %s
       ORDER BY cluster_id, wscode_ltree ASC, localcode_ltree ASC,
                downstream_route_measure ASC
     )
     SELECT DISTINCT cm.cluster_id
     FROM cluster_minimums cm
     INNER JOIN %s h2 ON h2.species_code = %s
       AND h2.%s IS TRUE
     INNER JOIN %s st ON %s
     WHERE
%s%s",
    tmp_clusters,
    habitat, sp_quoted, label_connect, table,
    .frs_key_match("h2", "st", lfid, extent),
    .frs_cluster_up_pred(conf_m, 7), p2_extra)

  valid_phase2 <- DBI::dbGetQuery(conn, sql_phase2)$cluster_id

  # Phase 3: downstream trace on broken streams table — rearing above spawning
  # Uses FWA_Downstream on the working streams table (not fwa_downstreamtrace)
  # Mainstem only (blue_line_key = watershed_key) for linear path
  #
  # The habitat LEFT JOIN matches watershed_group_code as well, which this
  # phase needs for its own sake, not only to leave other groups alone: on a
  # shared `habitat` a colliding row multiplied the traced segment, and the
  # running SUM of length_metre below then counted that segment twice, so a
  # cluster inside bridge_distance could read as beyond it (fresh#242).
  sql_phase3 <- sprintf(
    "WITH cluster_minimums AS (
       SELECT DISTINCT ON (cluster_id)
         cluster_id, wscode_ltree, localcode_ltree,
         blue_line_key, downstream_route_measure
       FROM %s
       ORDER BY cluster_id, wscode_ltree ASC, localcode_ltree ASC,
                downstream_route_measure ASC
     ),
     downstream AS (
       SELECT
         cm.cluster_id,
         st.gradient,
         st.wscode_ltree,
         st.downstream_route_measure,
         %sCOALESCE(h2.%s, false)%s AS has_connect,
         -st.length_metre + SUM(st.length_metre) OVER (
           PARTITION BY cm.cluster_id
           ORDER BY st.wscode_ltree DESC, st.downstream_route_measure DESC
         ) AS dist_to_cluster
       FROM cluster_minimums cm
       INNER JOIN %s st ON FWA_Downstream(
         cm.blue_line_key, cm.downstream_route_measure,
         cm.wscode_ltree, cm.localcode_ltree,
         st.blue_line_key, st.downstream_route_measure,
         st.wscode_ltree, st.localcode_ltree)
       LEFT JOIN %s h2 ON %s
         AND h2.species_code = %s
       WHERE st.blue_line_key = st.watershed_key
     ),
     downstream_capped AS (
       SELECT
         row_number() OVER (
           PARTITION BY cluster_id
           ORDER BY wscode_ltree DESC, downstream_route_measure DESC
         ) AS rn,
         *
       FROM downstream
       WHERE dist_to_cluster < %s
     ),
     nearest_connect AS (
       SELECT DISTINCT ON (cluster_id) *
       FROM downstream_capped
       WHERE has_connect IS TRUE
       ORDER BY cluster_id, wscode_ltree DESC, downstream_route_measure DESC
     ),
     nearest_barrier AS (
       SELECT DISTINCT ON (cluster_id) *
       FROM downstream_capped
       WHERE gradient >= %s
       ORDER BY cluster_id, wscode_ltree DESC, downstream_route_measure DESC
     )
     SELECT a.cluster_id
     FROM nearest_connect a
     LEFT JOIN nearest_barrier b ON a.cluster_id = b.cluster_id
     WHERE b.rn IS NULL OR b.rn > a.rn",
    tmp_clusters,
    p3_open, label_connect, p3_close,
    table, habitat, .frs_key_match("h2", "st", lfid, extent), sp_quoted,
    bd,
    bg)

  valid_phase3 <- DBI::dbGetQuery(conn, sql_phase3)$cluster_id

  # Union: valid in Phase 2 OR Phase 3
  all_valid <- unique(c(valid_phase2, valid_phase3))

  # UPDATE: set FALSE for clustered segments NOT valid in either phase.
  # Phase-1 segments (on-spawning rearing) are always retained — they
  # represent segments where label_cluster and label_connect are both
  # TRUE, which is the unambiguous "this segment is itself the
  # connection" case. Excluded from the strip regardless of cluster
  # outcome.
  valid_clause <- if (length(all_valid) == 0) {
    ""
  } else {
    sprintf("AND c.cluster_id NOT IN (%s)",
      paste(as.integer(all_valid), collapse = ", "))
  }

  .frs_db_execute(conn, sprintf(
    "UPDATE %s h SET %s = FALSE
     FROM %s c
     WHERE %s
       AND h.species_code = %s
       AND h.%s IS NOT TRUE%s
       %s",
    habitat, label_cluster, tmp_clusters, .frs_key_match("h", "c", lfid, extent),
    sp_quoted, label_connect, p1_extra,
    valid_clause))

  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", tmp_clusters))
}


#' The upstream test of a cluster check
#'
#' `FWA_Upstream()` from the cluster minimum, or from its parent stream when
#' the minimum lies within `confluence_m` of a confluence. Shared by
#' `.frs_cluster_upstream()` and phase 2 of `.frs_cluster_both()`, and by the
#' known-spawning branch of each (fresh#189), at the indent each statement
#' has always carried.
#'
#' The parent stream is tried only where the watershed code has more than one
#' label. On a code of one label `subpath(wscode_ltree, 0, -1)` is the empty ltree, every code
#' lies under it, and the call is TRUE for any river whose code sorts above
#' (fresh#428). Nothing on the cluster's own river is lost: on an empty code the
#' call is never TRUE for a code under the cluster's own. The first label of a
#' coastal river's code is no stream either, and there the step still runs
#' (fresh#438). See `research/fwa_upstream_predicate.md`.
#'
#' @param conf_m Character. The confluence distance, as `.frs_sql_num()`
#'   writes it.
#' @param ind Integer. Spaces before each line.
#' @noRd
.frs_cluster_up_pred <- function(conf_m, ind) {
  lines <- c(
    "FWA_Upstream(",
    "  cm.blue_line_key, cm.downstream_route_measure,",
    "  cm.wscode_ltree, cm.localcode_ltree,",
    "  st.blue_line_key, st.downstream_route_measure,",
    "  st.wscode_ltree, st.localcode_ltree",
    ")",
    "OR (",
    paste0("  cm.downstream_route_measure < ", conf_m),
    "  AND nlevel(cm.wscode_ltree) > 1",
    "  AND FWA_Upstream(",
    "    subpath(cm.wscode_ltree, 0, -1), cm.wscode_ltree,",
    "    st.wscode_ltree, st.localcode_ltree",
    "  )",
    ")")
  paste0(strrep(" ", ind), lines, collapse = "\n")
}


#' Whether a row is named by the connect_extra table
#'
#' An `EXISTS` on the extra table for `species`, matched to the row aliased
#' `row` on the id key (fresh#189): its rows are written from the streams
#' table, so the ids on both sides are that table's. Never a join: phase 3 of
#' `.frs_cluster_both()` sums `length_metre` over its traced rows, and a joined
#' table with two rows for one segment would count that segment twice
#' (fresh#242).
#'
#' @param extra Character. The extra table.
#' @param row Character. Alias of a row in the statement that holds the
#'   streams table's id.
#' @param sp_quoted Character. The species code, quoted.
#' @param lfid Logical. Whether the match carries `linear_feature_id`.
#' @noRd
.frs_cluster_extra <- function(extra, row, sp_quoted, lfid) {
  sprintf("EXISTS (SELECT 1 FROM %s x WHERE %s AND x.species_code = %s)",
          extra, .frs_key_match("x", row, lfid, FALSE), sp_quoted)
}
