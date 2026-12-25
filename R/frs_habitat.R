#' Run Habitat Pipeline
#'
#' Orchestrate the full habitat pipeline: generate gradient access
#' barriers, segment the network via [frs_network_segment()], classify
#' habitat via [frs_habitat_classify()], and persist results.
#'
#' Supports three modes:
#' - **WSG mode** (`wsg`): one or more watershed group codes. Species
#'   auto-detected. Parallelizes across WSGs.
#' - **Custom AOI** (`aoi` + `species`): any spatial extent with explicit
#'   species. For sub-basins, territories, or cross-WSG study areas.
#' - **WSG + custom AOI** (`wsg` + `aoi`): WSG for species lookup and
#'   table naming, custom AOI for spatial extent.
#'
#' @section Lake and wetland rearing:
#' `lake_rearing` / `wetland_rearing` come from a species' first rear rule
#' with `waterbody_type: L` / `W`: an accessible segment inside a lake or
#' wetland polygon of at least the rule's `lake_ha_min` / `wetland_ha_min`
#' hectares. No channel-width or discharge test applies, under either
#' habitat model. That rule may also carry
#' ```yaml
#' - waterbody_type: L
#'   lake_ha_min: 10
#'   requires_connected: spawning
#'   connected_distance_max: 3000
#' ```
#' After classification, a polygon then keeps the flag only if same-species
#' spawning lies on one of its lines, or within `connected_distance_max`
#' metres downstream of it, or upstream of it within that distance (traced
#' down mainstem lines to the polygon). The polygon is the unit: one
#' connected line keeps all of it. Spawning on a sibling tributary or in
#' another watershed group does not connect, and the trace has no gradient
#' stop. Only the bucket flag is filtered: if the L / W rule also feeds
#' the main `rearing` predicate (no `area_only: true`), `rearing` is
#' unchanged. A rule without `requires_connected` keeps every polygon that
#' passes the area test.
#'
#' @section Spawning connected to rearing:
#' A spawn rule may carry `requires_connected: rearing`, with a
#' `connected_distance_max` in metres. A species has one such distance: every
#' spawn rule that carries `requires_connected` gives the same one, or none
#' does, and [frs_params()] refuses a rules file where they differ. Where
#' `params_fresh` turns `cluster_spawning` on, the check then covers all of the
#' species' spawning, whichever rule classified it, so a rule without
#' `requires_connected` beside one with it is checked too. When the species'
#' rear rules name a lake or wetland (`waterbody_type: L` / `W`), the check is
#' made against that waterbody.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param wsg Character or `NULL`. One or more watershed group codes.
#'   When provided, species are auto-detected via [frs_wsg_species()].
#' @param aoi AOI specification or `NULL`. Overrides the spatial extent.
#'   Accepts anything [frs_extract()] handles: `sf` polygon, character
#'   WSG code, WHERE clause string, or named list. When `NULL` with
#'   `wsg`, uses the WSG polygon.
#' @param species Character or `NULL`. Species codes to classify
#'   (e.g. `c("CO", "BT")`). When `NULL` with `wsg`, auto-detected.
#'   Required when `wsg` is `NULL`.
#' @param label Character or `NULL`. Short label for working table names.
#'   Auto-generated from `wsg` when available. Required when `wsg` is
#'   `NULL` and `aoi` is provided.
#' @param to_streams Character or `NULL`. Schema-qualified table for
#'   persistent stream segments. Accumulates across runs, and must not be the
#'   working table `<schema>.streams_<label>` that this call builds, where the
#'   schema is `getOption("fresh.schema_working", "working")`.
#'
#'   Each run overwrites its own partition of the table and inserts its rows in
#'   one transaction, so a run that fails leaves the partition as it was. With
#'   `wsg` and no `aoi`, the partition is the watershed group. Otherwise — a
#'   custom `aoi`, or `wsg` **and** `aoi` together, where a character `aoi` is
#'   ANDed into the group filter and an `sf` or list `aoi` replaces it, so the
#'   run covers part of the group or ground outside it — the partition is the
#'   FWA segments the run covers, keyed on `linear_feature_id`. An AOI selects whole segments, never part of one, so
#'   every row the run is about to replace goes, including sub-segments an
#'   earlier run broke at different measures. Rows for ground the run does not
#'   cover are untouched, whichever watershed group they belong to.
#'
#'   Two limits. A target that carries no `linear_feature_id` is not the
#'   Freshwater Atlas, and the custom-AOI key falls back to `id_segment`, which
#'   is only sound where that column is unique across the whole table; a target
#'   carrying it while the working table does not, or the reverse, is an error
#'   rather than a fallback. And a table written by a release before 0.53.0 may
#'   be missing rows: a custom-AOI run then keyed its delete on `id_segment`
#'   alone, which is at most unique within a watershed group, so it could remove
#'   rows no run put back. Re-running an affected group with `wsg` and no `aoi`
#'   repairs it, the whole-group overwrite being self-healing — but a table
#'   that must also gain `linear_feature_id` is repaired one group at a time,
#'   and a custom-AOI run refuses a target still holding NULL-keyed rows from
#'   the groups not yet re-run.
#'
#'   The table gets a unique index on `(linear_feature_id, id_segment)` and
#'   one on `(linear_feature_id, downstream_route_measure,
#'   upstream_route_measure)`, or one on `(id_segment, watershed_group_code)`
#'   without `linear_feature_id`, unless it already carries a unique index or
#'   primary key on other columns. An existing table holding duplicate keys is refused before the run classifies, so the
#'   shared habitat tables are not rewritten first.
#' @param to_habitat Character or `NULL`. Schema-qualified table for
#'   habitat classifications. Long format: one row per segment x species.
#'   Has the columns and unique indexes of [frs_habitat_classify()]'s `to`,
#'   and an existing table is treated as it says there, the message about
#'   rows without measures being given once, after the last job.
#' @param break_sources List of additional break source specs (falls,
#'   crossings, etc.), or `NULL`. Gradient access barriers are generated
#'   automatically from species parameters.
#' @param breaks_gradient Numeric vector or `NULL`. Extra gradient
#'   thresholds at which to break the network for sub-segment resolution
#'   (in addition to species access thresholds, which are always
#'   generated). Three modes:
#'   \itemize{
#'     \item `NULL` (default) — auto-derive from `spawn_gradient_max`
#'       and `rear_gradient_max` in `params`. Captures every biologically
#'       meaningful threshold for the species being classified.
#'     \item Numeric vector — explicit list (e.g. `c(0.06, 0.12)`).
#'       Replaces auto-derivation.
#'     \item `numeric(0)` — disable extras. Only access thresholds are
#'       generated (the fresh 0.9.0 behavior).
#'   }
#'   Auto-derived breaks give cluster analysis ([frs_cluster()]) the
#'   gradient resolution to detect within-segment steep sections that
#'   would otherwise be hidden by averaging.
#' @param gradient_recompute Logical. If `TRUE` (default), recompute
#'   gradient from DEM vertices after splitting segments. If `FALSE`,
#'   child segments inherit the parent gradient. See
#'   [frs_network_segment()] for details.
#' @param to_barriers Character or `NULL`. Schema-qualified table for
#'   persisting gradient barriers. Includes `blue_line_key`,
#'   `downstream_route_measure`, `gradient_class`, `label`, `source`,
#'   `wscode_ltree`, `localcode_ltree`, and the `linear_feature_id` and
#'   `watershed_group_code` of the segment each barrier falls on. Each job
#'   replaces only the barriers on its own segments, keyed by
#'   `linear_feature_id`, so a table shared by several watershed groups or
#'   AOIs keeps each one's barriers at its own gradient classes. Barrier
#'   detection reads whole blue lines, but the part of a line outside the
#'   job's segments (another watershed group, or beyond a custom AOI) is
#'   left to the job that covers it: run that group too if you need its
#'   barriers. Two jobs over the same segments still replace each other's.
#'   A table written before these two columns existed is refused: drop it
#'   and re-run. Useful for link's `lnk_barrier_overrides()`. Default `NULL`
#'   (barriers dropped after segmentation).
#' @param barrier_overrides Character or `NULL`. Schema-qualified table
#'   of barrier overrides prepared by link via
#'   `lnk_barrier_overrides()`. Must have columns `blue_line_key`,
#'   `downstream_route_measure`, `species_code`. When provided,
#'   matched barriers are excluded from per-species access gating.
#'   Default `NULL` (no overrides).
#' @param rules Character path to a habitat rules YAML, `FALSE`, or
#'   `NULL`. Default `NULL` uses the bundled
#'   `inst/extdata/parameters_habitat_rules.yaml`. Pass a path string
#'   to load a custom rules file (e.g. one shipped by the `link`
#'   package). Pass `FALSE` to disable rules entirely and use only
#'   the CSV ranges path (the pre-0.12.0 behavior).
#'
#'   Only consulted when `params = NULL`. If you pass your own
#'   `params` from `frs_params()`, the rules are baked into that
#'   object and `rules` here is ignored.
#'
#'   See [frs_params()] for the rules format. A rule's `near_river`
#'   pair, its own or inherited from the thresholds CSV (see
#'   [frs_habitat_predicates()]), makes classify write
#'   `<to_habitat>_near_river` (or `<streams>_habitat_near_river`),
#'   which is kept.
#' @param params Named list from [frs_params()], or `NULL` to use
#'   bundled `parameters_habitat_thresholds.csv` and rules YAML.
#' @param params_fresh Data frame from `parameters_fresh.csv`, or
#'   `NULL` to use bundled default. A cluster setting left blank takes the
#'   default [frs_habitat_connect()] lists.
#' @param params_method Data frame with `watershed_group_code` and
#'   `model` (`"cw"` or `"mad"`) columns picking the habitat size model
#'   per watershed group (bcfishpass `parameters_habitat_method.csv`), or
#'   `NULL` to use the bundled default (all `cw`). Groups missing from it
#'   use `cw`. See [frs_habitat_classify()].
#' @param workers Integer. Number of parallel workers. Default `1`.
#'   Values > 1 require the `mirai` package. Only used in WSG mode.
#' @param password Character. Database password for parallel workers.
#' @param cleanup Logical. Drop working tables when done. Default `TRUE`.
#' @param verbose Logical. Print progress. Default `TRUE`.
#' @param conn_args Named list of libpq connection keywords for the parallel
#'   workers' connections, used only when `workers > 1`. A worker cannot read
#'   back the options `conn` was opened with, so pass them again here: for
#'   example `list(connect_timeout = 30, sslmode = "require")`. Merged over
#'   [frs_db_conn()]'s defaults the way its `...` is: a value replaces a
#'   default, `NULL` removes one. A `connect_timeout` here wins over
#'   `PGCONNECT_TIMEOUT`. `dbname`, `host`, `port`, `user` and `password` are
#'   refused: workers take them from `conn` and `password`. Default `list()`.
#' @param breaks_gradient_exits Logical. If `TRUE`, also split the network
#'   where the stream is gentle again upstream of each steep run, so that water
#'   is classified on its own gradient instead of one averaged with the steep
#'   water below it (see `exits` in [frs_break_find()]). A run is steep at or
#'   above the lowest gradient the job breaks at. Default `FALSE`:
#'   gradient then splits the network only where a class begins.
#'
#'   An exit is not a barrier. It never blocks access and is never written to
#'   `to_barriers`, so a persisted run holds splits that table does not name.
#'   It can still change access in one case: a barrier within 1 m of a
#'   segment's start is too close to split at, so that segment reads
#'   accessible, and a split further up it makes a piece that reads blocked.
#' @inheritParams frs_habitat_classify
#' @inheritParams frs_network_segment
#'
#' @return A data frame with columns `label`, `n_segments`, `n_species`,
#'   `elapsed_s`.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # WSG mode — species auto-detected
#' frs_habitat(conn, "BULK",
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat",
#'   break_sources = list(
#'     list(table = "working.falls", where = "barrier_ind = TRUE",
#'          label = "blocked")))
#'
#' # Custom AOI — sub-basin via ltree filter
#' frs_habitat(conn,
#'   aoi = "wscode_ltree <@ '100.190442.999098'::ltree",
#'   species = c("BT", "CO"),
#'   label = "south_thompson",
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # WSG + custom AOI — WSG for species, polygon for extent
#' frs_habitat(conn, "ADMS",
#'   aoi = my_study_area_polygon,
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # Multiple WSGs, parallel
#' frs_habitat(conn, c("BULK", "MORR", "ZYMO"),
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat",
#'   workers = 4, password = "postgres",
#'   break_sources = list(
#'     list(table = "working.falls", label = "blocked")))
#'
#' # Custom parameters — project-specific thresholds override bundled
#' # defaults. Use when species have different gradient/channel width
#' # ranges for your study area, or when adding species not in the
#' # default parameter set.
#' frs_habitat(conn, "BULK",
#'   params = frs_params(csv = "path/to/my_thresholds.csv"),
#'   params_fresh = read.csv("path/to/my_fresh_params.csv"),
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # --- Custom habitat rules YAML ---
#'
#' # Default: ships parameters_habitat_rules.yaml with NGE-derived
#' # multi-rule species (SK and KO lake-only, other species'
#' # lake_rearing and wetland_rearing kept only where connected to
#' # spawning, all anadromous waterbody_type=R spawn). Behavior matches what
#' # consumers like the `link` package expect.
#'
#' # Custom rules from a project: pass a path string
#' frs_habitat(conn, "BULK",
#'   rules = "path/to/project_habitat_rules.yaml",
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # Disable rules entirely (pre-0.12.0 behavior — only CSV ranges)
#' frs_habitat(conn, "BULK",
#'   rules = FALSE,
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # --- Controlling gradient resolution with breaks_gradient ---
#'
#' # Default: auto-derive breaks from spawn_gradient_max +
#' # rear_gradient_max in params. For BULK with CO/BT/ST that's
#' # roughly: 0.0449, 0.0549, 0.0849, 0.1049 plus access (0.15, 0.20,
#' # 0.25). Every biologically meaningful threshold is captured.
#' # Recommended — gives frs_cluster() the resolution to find
#' # within-segment steep sections.
#' frs_habitat(conn, "BULK",
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # Custom override: explicit list. Use when you have project-specific
#' # gradient thresholds (e.g. local channel-type classification scheme)
#' # that aren't tied to a species threshold.
#' frs_habitat(conn, "BULK",
#'   breaks_gradient = c(0.03, 0.06, 0.10, 0.15),
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # Disable extras: only species access thresholds (15/20/25). Faster
#' # but coarser — fresh 0.9.0 behavior. Not recommended unless you
#' # specifically don't want sub-segment gradient resolution.
#' frs_habitat(conn, "BULK",
#'   breaks_gradient = numeric(0),
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' # Split where steep water ends as well as where it begins, so the gentle
#' # stretch above it is classified on its own gradient
#' frs_habitat(conn, "BULK",
#'   breaks_gradient_exits = TRUE,
#'   to_streams = "fresh.streams",
#'   to_habitat = "fresh.streams_habitat")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat <- function(conn, wsg = NULL,
                        aoi = NULL, species = NULL, label = NULL,
                        to_streams = NULL, to_habitat = NULL,
                        break_sources = NULL,
                        breaks_gradient = NULL,
                        gate = TRUE,
                        label_block = "blocked",
                        rules = NULL,
                        gradient_recompute = TRUE,
                        measure_precision = 0L,
                        barrier_overrides = NULL,
                        to_barriers = NULL,
                        params = NULL,
                        params_fresh = NULL,
                        params_method = NULL,
                        workers = 1L,
                        password = "",
                        cleanup = TRUE, verbose = TRUE,
                        conn_args = list(),
                        breaks_gradient_exits = FALSE) {

  if (!is.null(breaks_gradient)) {
    .frs_validate_gradient_thresholds(breaks_gradient, "breaks_gradient")
  }
  .frs_flag_required(breaks_gradient_exits, "breaks_gradient_exits")

  t_total <- proc.time()

  # -- Load parameters --------------------------------------------------------
  if (is.null(params)) {
    rules_path <- if (is.null(rules)) {
      # frs_params default points at the bundled rules YAML
      system.file("extdata", "parameters_habitat_rules.yaml",
                  package = "fresh")
    } else if (identical(rules, FALSE)) {
      NULL
    } else {
      rules
    }
    params <- frs_params(
      csv = system.file("extdata", "parameters_habitat_thresholds.csv",
                        package = "fresh"),
      rules_yaml = rules_path)
  }
  if (is.null(params_fresh)) {
    params_fresh <- utils::read.csv(system.file("extdata",
      "parameters_fresh.csv", package = "fresh"), stringsAsFactors = FALSE)
  }
  if (is.null(params_method)) {
    params_method <- utils::read.csv(system.file("extdata",
      "parameters_habitat_method.csv", package = "fresh"),
      stringsAsFactors = FALSE)
  }

  # -- Build job specs ---------------------------------------------------------
  if (!is.null(wsg)) {
    stopifnot(is.character(wsg), length(wsg) > 0)

    wsg_specs <- lapply(wsg, function(w) {
      # Species: explicit or auto-detect from WSG
      sp <- if (!is.null(species)) {
        species
      } else {
        sp_df <- frs_wsg_species(w)
        sp_df <- sp_df[!is.na(sp_df$view), ]
        sp_df <- sp_df[sp_df$species_code %in% names(params) &
                       sp_df$species_code %in% params_fresh$species_code, ]
        sp_df <- sp_df[!duplicated(sp_df$species_code), ]
        sp_df$species_code
      }
      if (length(sp) == 0) return(NULL)

      # AOI: when both wsg and aoi are provided, aoi is additive
      # (ANDed with the WSG filter for character WHERE clauses).
      # For sf/list AOIs, the spatial filter handles scoping.
      if (is.null(aoi)) {
        job_aoi <- w
      } else if (is.character(aoi) && length(aoi) == 1) {
        job_aoi <- sprintf(
          "watershed_group_code = %s AND (%s)",
          .frs_quote_string(w), aoi)
      } else {
        job_aoi <- aoi
      }
      job_label <- tolower(w)

      # wsg names the group; partition_wsg says whether this job owns all of
      # it, which is what decides the persist delete key. An aoi narrows the
      # job to a subset, so the whole-group overwrite would delete rows the
      # insert does not put back.
      list(label = job_label, aoi = job_aoi, species = sp, wsg = w,
           partition_wsg = .frs_partition_wsg(w, aoi))
    })
    wsg_specs <- Filter(Negate(is.null), wsg_specs)
  } else {
    # Custom AOI mode — no WSG
    if (is.null(species)) {
      stop("species is required when wsg is not provided", call. = FALSE)
    }
    if (is.null(aoi)) {
      stop("aoi is required when wsg is not provided", call. = FALSE)
    }
    if (is.null(label)) {
      stop("label is required when wsg is not provided", call. = FALSE)
    }

    # Validate species against params
    valid_sp <- intersect(species, names(params))
    valid_sp <- intersect(valid_sp, params_fresh$species_code)
    if (length(valid_sp) == 0) {
      stop("No valid species codes found in parameters", call. = FALSE)
    }
    missing <- setdiff(species, valid_sp)
    if (length(missing) > 0) {
      warning("Species not in parameters (skipped): ",
              paste(missing, collapse = ", "), call. = FALSE)
    }

    wsg_specs <- list(list(label = label, aoi = aoi,
                           species = valid_sp, wsg = NULL,
                           partition_wsg = NULL))
  }

  if (length(wsg_specs) == 0) {
    stop("No modelable species found", call. = FALSE)
  }

  # -- Scratch table names ----------------------------------------------------
  # Resolved here, in the calling process, and carried in each spec: an
  # option the caller set does not reach a mirai daemon (fresh#310). Both job
  # bodies read the names from the spec and set the option from it.
  schema_working <- .frs_opt("schema_working")
  wsg_specs <- lapply(wsg_specs, function(spec) {
    spec$schema_working <- schema_working
    spec$streams_tbl <- .frs_working(paste0("streams_", spec$label))
    spec$grad_tbl <- .frs_working(sprintf("barriers_%s_gradient", spec$label))
    spec
  })

  if (verbose) {
    for (spec in wsg_specs) {
      cat(spec$wsg, ": ", paste(spec$species, collapse = ", "), "\n", sep = "")
    }
  }

  # -- Parallel setup ---------------------------------------------------------
  workers <- as.integer(workers)
  use_parallel <- workers > 1L
  if (use_parallel && !requireNamespace("mirai", quietly = TRUE)) {
    stop("mirai package required for parallel execution (workers > 1)",
         call. = FALSE)
  }
  conn_params <- if (use_parallel) {
    .frs_conn_params(conn, password, conn_args)
  } else {
    NULL
  }

  # -- Per-job worker function -------------------------------------------------
  .run_job <- function(spec, conn_params, break_sources, breaks_gradient,
                       breaks_gradient_exits, gradient_recompute,
                       measure_precision, params, params_fresh, params_method,
                       to_streams, to_habitat, to_barriers, verbose) {
    # Connect (parallel) or reuse (sequential)
    if (!is.null(conn_params)) {
      library(fresh)
      w_conn <- do.call(DBI::dbConnect,
        c(list(drv = RPostgres::Postgres()), conn_params))
      on.exit(DBI::dbDisconnect(w_conn))
    } else {
      w_conn <- conn
    }

    job_label <- spec$label
    job_aoi <- spec$aoi
    species <- spec$species
    wsg_code <- spec$partition_wsg  # NULL for a custom AOI or a subset job
    withr::local_options(fresh.schema_working = spec$schema_working)
    t0 <- proc.time()

    # 1. Determine gradient thresholds at which to break the network
    #
    # Access thresholds (always): from params_fresh, mandatory for
    # accessibility classification.
    access_thresholds <- params_fresh$access_gradient_max[
      params_fresh$species_code %in% species]
    access_thresholds <- access_thresholds[!is.na(access_thresholds)]

    # Extra thresholds (configurable): default = auto-derive from
    # spawn_gradient_max + rear_gradient_max in params; explicit numeric
    # vector overrides; numeric(0) disables extras.
    extra_thresholds <- if (is.null(breaks_gradient)) {
      vals <- unlist(lapply(params[species], function(p) {
        c(p$spawn_gradient_max, p$rear_gradient_max)
      }), use.names = FALSE)
      vals[!is.na(vals)]
    } else {
      as.numeric(breaks_gradient)
    }

    # Union, sort ascending, dedupe on actual numeric value.
    # Distinct biological thresholds (e.g. 0.05 and 0.0549) are
    # preserved — they each get their own break and a unique
    # `gradient_NNNN` label that captures threshold * 10000 padded
    # to 4 digits (resolution of 1 basis point).
    all_thresholds <- sort(unique(c(access_thresholds, extra_thresholds)))

    # Validate combined thresholds — catches collisions from
    # user-supplied custom params even when breaks_gradient is NULL.
    .frs_validate_gradient_thresholds(all_thresholds,
      "combined gradient thresholds")

    # 2. Generate gradient barriers at each threshold
    streams_tbl <- spec$streams_tbl

    # Temp extract for barrier detection — use AOI
    tmp_tbl <- paste0(streams_tbl, "_tmp")
    if (is.character(job_aoi) && length(job_aoi) == 1 &&
        grepl("^[A-Z]{4}$", job_aoi)) {
      frs_extract(w_conn,
        from = "whse_basemapping.fwa_stream_networks_sp",
        to = tmp_tbl,
        where = paste0("watershed_group_code = ",
                       .frs_quote_string(job_aoi)),
        overwrite = TRUE)
    } else if (is.character(job_aoi) && length(job_aoi) == 1) {
      # WHERE clause string (e.g. ltree filter)
      frs_extract(w_conn,
        from = "whse_basemapping.fwa_stream_networks_sp",
        to = tmp_tbl,
        where = job_aoi,
        overwrite = TRUE)
    } else {
      frs_extract(w_conn,
        from = "whse_basemapping.fwa_stream_networks_sp",
        to = tmp_tbl,
        aoi = job_aoi,
        overwrite = TRUE)
    }

    all_sources <- if (!is.null(break_sources)) break_sources else list()
    barrier_tables <- character(0)

    # Build gradient class breaks from all_thresholds
    # Each threshold becomes a class boundary. Names are the gradient_NNNN
    # labels used for accessibility parsing.
    grad_classes <- all_thresholds
    names(grad_classes) <- vapply(all_thresholds, function(t) {
      as.character(as.integer(round(t * 10000)))
    }, character(1))

    grad_tbl <- spec$grad_tbl
    frs_break_find(w_conn, tmp_tbl,
      attribute = "gradient",
      classes = grad_classes,
      to = grad_tbl,
      exits = breaks_gradient_exits)

    # Add gradient_NNNN label column based on gradient_class. An exit keeps
    # its own label: gradient_0000 would read as a 0 % barrier (fresh#85).
    .frs_db_execute(w_conn, sprintf(
      "ALTER TABLE %s ADD COLUMN IF NOT EXISTS label text", grad_tbl))
    .frs_db_execute(w_conn, sprintf(
      "UPDATE %s SET label = 'gradient_' || lpad(gradient_class::text, 4, '0')
       WHERE label IS DISTINCT FROM 'gradient_exit'",
      grad_tbl))

    all_sources <- c(all_sources, list(list(
      table = grad_tbl,
      label_col = "label")))
    barrier_tables <- c(barrier_tables, grad_tbl)

    .frs_db_execute(w_conn, sprintf("DROP TABLE IF EXISTS %s", tmp_tbl))

    # 3. Segment network
    frs_network_segment(w_conn, aoi = job_aoi,
      to = streams_tbl,
      break_sources = all_sources,
      gradient_recompute = gradient_recompute,
      measure_precision = measure_precision,
      verbose = verbose && is.null(conn_params))

    n_seg <- DBI::dbGetQuery(w_conn,
      sprintf("SELECT count(*)::int AS n FROM %s", streams_tbl))$n

    # A to_streams that already exists is held to its unique key before
    # classify rewrites the shared habitat tables, so a refusal comes first
    # (fresh#322). Keyed from the working table's columns, so a target that
    # has not yet gained linear_feature_id is not keyed on the pair.
    if (!is.null(to_streams)) {
      .frs_unique_key_ensure(w_conn, to_streams,
                             cols = .frs_cols_of(w_conn, streams_tbl))
    }

    # 4. Classify habitat
    habitat_tbl <- if (!is.null(to_habitat)) {
      to_habitat
    } else {
      paste0(streams_tbl, "_habitat")
    }

    frs_habitat_classify(w_conn,
      table = streams_tbl,
      to = habitat_tbl,
      species = species,
      params = params,
      params_fresh = params_fresh,
      params_method = params_method,
      gate = gate, label_block = label_block,
      barrier_overrides = barrier_overrides,
      wsg_code = wsg_code,
      verbose = verbose && is.null(conn_params))

    # 4b. Post-classification connectivity checks (requires_connected)
    .frs_run_connectivity(w_conn, streams_tbl, habitat_tbl,
      species, params, params_fresh,
      verbose = verbose && is.null(conn_params))

    # 5. Persist streams (if to_streams provided)
    if (!is.null(to_streams)) {
      .frs_persist_streams(w_conn, to_streams, streams_tbl, wsg_code)
    }

    # 5b. Persist gradient barriers (if to_barriers provided)
    if (!is.null(to_barriers)) {
      # grad_tbl covers whole blue lines; only this job's segments are its
      # own to write (fresh#294).
      .frs_enrich_breaks(w_conn, grad_tbl, parent = TRUE)
      .frs_persist_barriers(w_conn, to_barriers, grad_tbl, streams_tbl)
    }

    # 6. Cleanup working tables
    .frs_db_execute(w_conn, sprintf(
      "DROP TABLE IF EXISTS %s", paste0(streams_tbl, "_breaks")))
    for (tbl in barrier_tables) {
      .frs_db_execute(w_conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
    }
    if (!is.null(to_streams)) {
      .frs_db_execute(w_conn, sprintf("DROP TABLE IF EXISTS %s", streams_tbl))
    }

    elapsed <- (proc.time() - t0)["elapsed"]
    data.frame(label = job_label, n_segments = n_seg,
               n_species = length(species), elapsed_s = elapsed,
               stringsAsFactors = FALSE)
  }

  # A habitat table from before rows carried the measures gains them from
  # whichever job reaches it first. How many rows are left without is only
  # known after the last one, and a message raised on a worker reaches nobody,
  # so the count is taken here, once, whether or not the run succeeds
  # (fresh#322).
  older <- Filter(function(tbl) .frs_extent_older(conn, tbl),
    if (!is.null(to_habitat)) to_habitat else
      vapply(wsg_specs, function(spec) paste0(spec$streams_tbl, "_habitat"),
             character(1)))
  on.exit(for (tbl in older) .frs_extent_waiting(conn, tbl), add = TRUE)

  # -- Run jobs ---------------------------------------------------------------
  if (use_parallel) {
    if (verbose) cat("\nRunning ", length(wsg_specs), " job(s) on ",
                     workers, " workers...\n", sep = "")
    mirai::daemons(workers)
    on.exit(mirai::daemons(0), add = TRUE)

    result_list <- mirai::mirai_map(wsg_specs, function(spec) {
      library(fresh)
      w_conn <- do.call(DBI::dbConnect,
        c(list(drv = RPostgres::Postgres()), conn_params))
      on.exit(DBI::dbDisconnect(w_conn))

      job_label <- spec$label
      job_aoi <- spec$aoi
      species <- spec$species
      wsg_code <- spec$partition_wsg
      withr::local_options(fresh.schema_working = spec$schema_working)
      t0 <- proc.time()

      # Access thresholds (always) + extra thresholds (configurable).
      # See sequential branch for full explanation.
      access_thresholds <- params_fresh$access_gradient_max[
        params_fresh$species_code %in% species]
      access_thresholds <- access_thresholds[!is.na(access_thresholds)]

      extra_thresholds <- if (is.null(breaks_gradient)) {
        vals <- unlist(lapply(params[species], function(p) {
          c(p$spawn_gradient_max, p$rear_gradient_max)
        }), use.names = FALSE)
        vals[!is.na(vals)]
      } else {
        as.numeric(breaks_gradient)
      }

      all_thresholds <- sort(unique(c(access_thresholds, extra_thresholds)))

      .frs_validate_gradient_thresholds(all_thresholds,
        "combined gradient thresholds")

      streams_tbl <- spec$streams_tbl
      tmp_tbl <- paste0(streams_tbl, "_tmp")

      # Extract for barrier detection
      if (is.character(job_aoi) && length(job_aoi) == 1 &&
          grepl("^[A-Z]{4}$", job_aoi)) {
        frs_extract(w_conn,
          from = "whse_basemapping.fwa_stream_networks_sp",
          to = tmp_tbl,
          where = paste0("watershed_group_code = '", job_aoi, "'"),
          overwrite = TRUE)
      } else if (is.character(job_aoi) && length(job_aoi) == 1) {
        frs_extract(w_conn,
          from = "whse_basemapping.fwa_stream_networks_sp",
          to = tmp_tbl, where = job_aoi, overwrite = TRUE)
      } else {
        frs_extract(w_conn,
          from = "whse_basemapping.fwa_stream_networks_sp",
          to = tmp_tbl, aoi = job_aoi, overwrite = TRUE)
      }

      all_sources <- if (!is.null(break_sources)) break_sources else list()
      barrier_tables <- character(0)

      grad_classes <- all_thresholds
      names(grad_classes) <- vapply(all_thresholds, function(t) {
        as.character(as.integer(round(t * 10000)))
      }, character(1))

      grad_tbl <- spec$grad_tbl
      frs_break_find(w_conn, tmp_tbl,
        attribute = "gradient",
        classes = grad_classes,
        to = grad_tbl,
        exits = breaks_gradient_exits)

      DBI::dbExecute(w_conn, sprintf(
        "ALTER TABLE %s ADD COLUMN IF NOT EXISTS label text", grad_tbl))
      DBI::dbExecute(w_conn, sprintf(
        "UPDATE %s SET label = 'gradient_' || lpad(gradient_class::text, 4, '0')
         WHERE label IS DISTINCT FROM 'gradient_exit'",
        grad_tbl))

      all_sources <- c(all_sources, list(list(
        table = grad_tbl,
        label_col = "label")))
      barrier_tables <- c(barrier_tables, grad_tbl)

      DBI::dbExecute(w_conn, sprintf("DROP TABLE IF EXISTS %s", tmp_tbl))

      frs_network_segment(w_conn, aoi = job_aoi,
        to = streams_tbl, break_sources = all_sources,
        gradient_recompute = gradient_recompute,
        measure_precision = measure_precision, verbose = FALSE)

      n_seg <- DBI::dbGetQuery(w_conn,
        sprintf("SELECT count(*)::int AS n FROM %s", streams_tbl))$n

      habitat_tbl <- if (!is.null(to_habitat)) to_habitat else
        paste0(streams_tbl, "_habitat")

      # As in the sequential body: an existing to_streams is held to its
      # unique key before classify writes (fresh#322).
      if (!is.null(to_streams)) {
        .frs_unique_key_ensure(w_conn, to_streams,
                               cols = .frs_cols_of(w_conn, streams_tbl))
      }

      frs_habitat_classify(w_conn, table = streams_tbl, to = habitat_tbl,
        species = species, params = params, params_fresh = params_fresh,
        params_method = params_method,
        gate = gate, label_block = label_block,
        barrier_overrides = barrier_overrides, wsg_code = wsg_code,
        verbose = FALSE)

      # Post-classification connectivity checks (requires_connected)
      .frs_run_connectivity(w_conn, streams_tbl, habitat_tbl,
        species, params, params_fresh, verbose = FALSE)

      if (!is.null(to_streams)) {
        .frs_persist_streams(w_conn, to_streams, streams_tbl, wsg_code)
      }

      # Persist gradient barriers
      if (!is.null(to_barriers)) {
        .frs_enrich_breaks(w_conn, grad_tbl, parent = TRUE)
        .frs_persist_barriers(w_conn, to_barriers, grad_tbl, streams_tbl)
      }

      DBI::dbExecute(w_conn, sprintf(
        "DROP TABLE IF EXISTS %s", paste0(streams_tbl, "_breaks")))
      for (tbl in barrier_tables) {
        DBI::dbExecute(w_conn, sprintf("DROP TABLE IF EXISTS %s", tbl))
      }
      if (!is.null(to_streams)) {
        DBI::dbExecute(w_conn, sprintf("DROP TABLE IF EXISTS %s", streams_tbl))
      }

      elapsed <- (proc.time() - t0)["elapsed"]
      data.frame(label = job_label, n_segments = n_seg,
                 n_species = length(species), elapsed_s = elapsed,
                 stringsAsFactors = FALSE)
    },
      conn_params = conn_params, break_sources = break_sources,
      breaks_gradient = breaks_gradient,
      breaks_gradient_exits = breaks_gradient_exits,
      gradient_recompute = gradient_recompute,
      measure_precision = measure_precision,
      barrier_overrides = barrier_overrides,
      params = params, params_fresh = params_fresh,
      params_method = params_method,
      to_streams = to_streams, to_habitat = to_habitat, to_barriers = to_barriers,
      gate = gate, label_block = label_block,
      verbose = verbose)[]

    errs <- vapply(result_list, inherits, logical(1), "miraiError")
    if (any(errs)) {
      msgs <- vapply(which(errs), function(i) {
        paste0(wsg_specs[[i]]$label, ": ", conditionMessage(result_list[[i]]))
      }, character(1))
      stop("Pipeline failed:\n  ", paste(msgs, collapse = "\n  "),
           call. = FALSE)
    }
  } else {
    result_list <- lapply(wsg_specs, function(spec) {
      res <- withCallingHandlers(.run_job(spec, conn_params = NULL,
        break_sources = break_sources,
        breaks_gradient = breaks_gradient,
        breaks_gradient_exits = breaks_gradient_exits,
        gradient_recompute = gradient_recompute,
        measure_precision = measure_precision,
        params = params, params_fresh = params_fresh,
        params_method = params_method,
        to_streams = to_streams, to_habitat = to_habitat, to_barriers = to_barriers,
        verbose = verbose),
        frs_extent_waiting = function(m) invokeRestart("muffleMessage"))
      if (verbose) {
        cat("  ", res$label, ": ", res$n_segments, " segs, ",
            res$n_species, " spp, ", round(res$elapsed_s, 1), "s\n", sep = "")
      }
      res
    })
  }

  results <- do.call(rbind, result_list)
  rownames(results) <- NULL

  if (verbose && use_parallel) {
    for (i in seq_len(nrow(results))) {
      cat("  ", results$label[i], ": ", results$n_segments[i], " segs, ",
          results$n_species[i], " spp, ", round(results$elapsed_s[i], 1),
          "s\n", sep = "")
    }
  }

  total_s <- (proc.time() - t_total)["elapsed"]
  if (verbose) {
    cat("Total: ", round(total_s, 1), "s\n", sep = "")
  }

  invisible(results)
}


#' Prepare a Partition for Habitat Classification
#'
#' Extract a stream network subset, enrich with channel width, and
#' pre-compute access and habitat gradient breaks. Returns a list of
#' species classification jobs ready for [frs_habitat_species()].
#'
#' A partition is any spatial subset of a stream network — a watershed
#' group, a custom polygon, a study area. The function does not assume
#' the partition is a BC watershed group; that fish-specific lookup
#' happens in [frs_habitat()] before calling this function.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param aoi AOI specification passed to [frs_extract()]. Character
#'   watershed group code, `sf` polygon, named list, or `NULL`.
#' @param label Character. Short label for table naming
#'   (e.g. `"bulk"`, `"study_area"`). Used in table names like
#'   `<schema>.streams_{label}`, `<schema>.breaks_access_{label}_{thr}`,
#'   where the schema is `getOption("fresh.schema_working", "working")`.
#' @param species Data frame with columns `species_code`,
#'   `access_gradient`, and `spawn_gradient_max`. One row per species.
#' @param params Named list from [frs_params()].
#' @param params_fresh Data frame from `parameters_fresh.csv`.
#' @param source Character. Source table for the stream network. Default
#'   `"whse_basemapping.fwa_stream_networks_sp"`.
#' @param break_sources List of break source specs passed to
#'   [frs_habitat_access()], or `NULL` for gradient-only. See
#'   [frs_habitat_access()] for spec format.
#' @param verbose Logical. Print progress. Default `TRUE`.
#'
#' @return A list with:
#'   \describe{
#'     \item{jobs}{List of job specs for [frs_habitat_species()]}
#'     \item{cleanup_tables}{Character vector of intermediate table names}
#'   }
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#' params <- frs_params(csv = system.file("extdata",
#'   "parameters_habitat_thresholds.csv", package = "fresh"))
#' params_fresh <- read.csv(system.file("extdata",
#'   "parameters_fresh.csv", package = "fresh"))
#'
#' # Prepare BULK partition
#' species <- data.frame(
#'   species_code = c("CO", "BT"),
#'   access_gradient = c(0.15, 0.25),
#'   spawn_gradient_max = c(0.0549, 0.0549))
#'
#' prep <- frs_habitat_partition(conn, aoi = "BULK", label = "bulk",
#'   species = species, params = params,
#'   params_fresh = params_fresh)
#'
#' # Run one species from the prepared jobs
#' job <- prep$jobs[[1]]
#' frs_habitat_species(conn, job$species_code, job$base_tbl,
#'   breaks = job$acc_tbl, breaks_habitat = job$hab_tbl,
#'   params_sp = job$params_sp, fresh_sp = job$fresh_sp,
#'   to = job$to)
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat_partition <- function(conn, aoi, label, species,
                                  params, params_fresh,
                                  source = "whse_basemapping.fwa_stream_networks_sp",
                                  break_sources = NULL,
                                  verbose = TRUE) {
  stopifnot(is.character(label), length(label) == 1)
  stopifnot(is.data.frame(species), nrow(species) > 0)
  stopifnot(all(c("species_code", "access_gradient", "spawn_gradient_max")
                %in% names(species)))

  cleanup_tables <- character(0)

  # -- Extract base network --------------------------------------------------
  base_tbl <- .frs_working(paste0("streams_", label))
  cleanup_tables <- c(cleanup_tables, base_tbl)

  t0 <- proc.time()

  # Build where clause: character aoi uses column filter, others use spatial
  if (is.character(aoi) && length(aoi) == 1 &&
      grepl("^[A-Z]{4}$", aoi)) {
    # Looks like a WSG code — use fast column filter
    frs_extract(conn, from = source, to = base_tbl,
      where = paste0("watershed_group_code = ", .frs_quote_string(aoi)),
      overwrite = TRUE)
  } else {
    frs_extract(conn, from = source, to = base_tbl,
      aoi = aoi, overwrite = TRUE)
  }

  frs_col_join(conn, base_tbl,
    from = "fwa_stream_networks_channel_width",
    cols = c("channel_width", "channel_width_source"),
    by = "linear_feature_id")
  frs_col_join(conn, base_tbl,
    from = "fwa_stream_networks_discharge",
    cols = "mad_m3s",
    by = "linear_feature_id")

  if (verbose) {
    n <- DBI::dbGetQuery(conn,
      sprintf("SELECT count(*)::int AS n FROM %s", base_tbl))$n
    cat("  Base: ", n, " segments (",
        round((proc.time() - t0)["elapsed"], 1), "s)\n", sep = "")
  }

  # -- Access barriers (grouped by threshold) --------------------------------
  for (thr in sort(unique(species$access_gradient))) {
    thr_label <- .frs_thr_label(thr)
    breaks_tbl <- .frs_working(paste0("breaks_access_", label, "_", thr_label))
    cleanup_tables <- c(cleanup_tables, breaks_tbl)

    t0 <- proc.time()
    frs_habitat_access(conn, base_tbl, threshold = thr,
      to = breaks_tbl, break_sources = break_sources)

    if (verbose) {
      spp <- species$species_code[species$access_gradient == thr]
      cat("  Access ", thr * 100, "%: ",
          round((proc.time() - t0)["elapsed"], 1),
          "s (", paste(spp, collapse = ", "), ")\n", sep = "")
    }
  }

  # -- Habitat breaks (grouped by spawn_gradient_max) ------------------------
  for (thr in sort(unique(species$spawn_gradient_max))) {
    thr_label <- .frs_thr_label(thr)
    breaks_tbl <- .frs_working(paste0("breaks_habitat_", label, "_", thr_label))
    cleanup_tables <- c(cleanup_tables, breaks_tbl)

    t0 <- proc.time()
    frs_break_find(conn, base_tbl,
      attribute = "gradient", threshold = thr,
      to = breaks_tbl)

    if (verbose) {
      spp <- species$species_code[species$spawn_gradient_max == thr]
      cat("  Habitat ", thr * 100, "%: ",
          round((proc.time() - t0)["elapsed"], 1),
          "s (", paste(spp, collapse = ", "), ")\n", sep = "")
    }
  }

  # -- Build jobs ------------------------------------------------------------
  jobs <- lapply(seq_len(nrow(species)), function(i) {
    sc <- species$species_code[i]
    thr_acc <- .frs_thr_label(species$access_gradient[i])
    thr_hab <- .frs_thr_label(species$spawn_gradient_max[i])
    list(
      partition = label,
      species_code = sc,
      base_tbl = base_tbl,
      access_threshold = species$access_gradient[i],
      habitat_threshold = species$spawn_gradient_max[i],
      acc_tbl = .frs_working(paste0("breaks_access_", label, "_", thr_acc)),
      hab_tbl = .frs_working(paste0("breaks_habitat_", label, "_", thr_hab)),
      to = .frs_working(paste0("streams_", label, "_", tolower(sc))),
      params_sp = params[[sc]],
      fresh_sp = params_fresh[params_fresh$species_code == sc, ]
    )
  })

  list(jobs = jobs, cleanup_tables = cleanup_tables)
}


#' Compute Access Breaks at a Gradient Threshold
#'
#' Find gradient-based access breaks and append break points from external
#' sources (e.g. falls, crossings, dams). This is the expensive step in the
#' habitat pipeline. The breaks come from [frs_break_find()], without exits,
#' because every row of an access table is a barrier.
#' Species that share the same `access_gradient_max` can reuse the same
#' breaks table, avoiding redundant computation.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Working schema table with the stream network
#'   (from [frs_extract()]).
#' @param threshold Numeric. Access gradient threshold (e.g. `0.15` for 15%).
#' @param to Character. Destination table for break points. Default
#'   `<schema>.breaks_access`, where the schema is `getOption("fresh.schema_working", "working")`.
#' @param break_sources List of break source specs, or `NULL` to skip
#'   external sources (gradient-only). Each spec is a list with:
#'   \describe{
#'     \item{table}{Schema-qualified table name with `blue_line_key` and
#'       `downstream_route_measure` columns.}
#'     \item{where}{SQL predicate to filter rows (optional).}
#'     \item{label}{Static label string for all rows (optional).}
#'     \item{label_col}{Column name to read labels from (optional).}
#'     \item{label_map}{Named character vector mapping `label_col` values
#'       to output labels (optional).}
#'   }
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
#' # Gradient-only (no external break sources)
#' frs_habitat_access(conn, "working.streams_bulk", threshold = 0.15,
#'   to = "working.breaks_access_bulk_015")
#'
#' # With falls and PSCIS crossings
#' frs_habitat_access(conn, "working.streams_bulk", threshold = 0.15,
#'   to = "working.breaks_access_bulk_015",
#'   break_sources = list(
#'     list(table = "working.falls", where = "barrier_ind = TRUE",
#'          label = "blocked"),
#'     list(table = "working.pscis",
#'          label_col = "barrier_status",
#'          label_map = c("BARRIER" = "blocked",
#'                        "POTENTIAL" = "potential"))
#'   ))
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat_access <- function(conn, table, threshold,
                               to = .frs_working("breaks_access"),
                               break_sources = NULL) {
  .frs_validate_identifier(table, "source table")
  .frs_validate_identifier(to, "destination table")
  stopifnot(is.numeric(threshold), length(threshold) == 1)

  frs_break_find(conn, table,
    attribute = "gradient", threshold = threshold,
    to = to)

  if (!is.null(break_sources)) {
    for (src in break_sources) {
      .frs_validate_identifier(src$table, "break source table")
      frs_feature_find(conn, table,
        points_table = src$table,
        where = src$where,
        label = src$label,
        label_col = src$label_col,
        label_map = src$label_map,
        col_blk = if (is.null(src$col_blk)) "blue_line_key" else src$col_blk,
        col_measure = if (is.null(src$col_measure)) "downstream_route_measure" else src$col_measure,
        to = to, overwrite = FALSE, append = TRUE)
    }
  }

  # Enrich breaks with ltree codes for fast cross-BLK classification
  .frs_enrich_breaks(conn, to)

  .frs_index_working(conn, to)

  invisible(conn)
}


#' Enrich breaks table with ltree codes from FWA base network
#'
#' Adds `wscode_ltree` and `localcode_ltree` columns by joining each break
#' point to the FWA stream segment it falls within. These columns enable
#' fast cross-BLK classification via ltree comparison instead of joining
#' back to the 4.9M row `fwa_stream_networks_sp` table at classify time.
#'
#' With `parent = TRUE` it also sets `linear_feature_id` and
#' `watershed_group_code`, the segment each break falls on, which is what
#' persisted barriers are keyed by ([.frs_persist_barriers()], fresh#294).
#' That arm takes each segment's top from the next segment's start on the
#' same blue line, not from `upstream_route_measure`, which in the FWA can
#' stop millimetres short of it (510 such gaps over 1 mm in BULK alone). The
#' barrier finder rounds a measure to 0.01 m, so a barrier can land in such a
#' gap; the plain `upstream_route_measure` bound then matches no segment, and
#' an unkeyed barrier is never persisted. The default arm is left exactly as
#' it was, so [frs_habitat_access()] gives the output it always has.
#'
#' @param conn DBI connection.
#' @param breaks Schema-qualified breaks table name.
#' @param parent Logical. Also set `linear_feature_id` and
#'   `watershed_group_code`. Default `FALSE`.
#' @noRd
.frs_enrich_breaks <- function(conn, breaks, parent = FALSE) {
  stopifnot(is.logical(parent), length(parent) == 1, !is.na(parent))
  .frs_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS wscode_ltree ltree", breaks))
  .frs_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS localcode_ltree ltree", breaks))

  if (!parent) {
    .frs_db_execute(conn, sprintf(
    "UPDATE %s b SET
       wscode_ltree = f.wscode_ltree,
       localcode_ltree = f.localcode_ltree
     FROM whse_basemapping.fwa_stream_networks_sp f
     WHERE b.blue_line_key = f.blue_line_key
       AND b.downstream_route_measure >= f.downstream_route_measure
       AND b.downstream_route_measure < f.upstream_route_measure",
    breaks))
    return(invisible(NULL))
  }

  .frs_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS linear_feature_id bigint",
    breaks))
  .frs_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS watershed_group_code
       character varying(4)", breaks))
  .frs_db_execute(conn, sprintf(
    "UPDATE %s b SET
       wscode_ltree = f.wscode_ltree,
       localcode_ltree = f.localcode_ltree,
       linear_feature_id = f.linear_feature_id,
       watershed_group_code = f.watershed_group_code
     FROM (
       SELECT blue_line_key, downstream_route_measure, linear_feature_id,
              watershed_group_code, wscode_ltree, localcode_ltree,
              coalesce(lead(downstream_route_measure) OVER (
                         PARTITION BY blue_line_key
                         ORDER BY downstream_route_measure),
                       upstream_route_measure) AS top_measure
       FROM whse_basemapping.fwa_stream_networks_sp
       WHERE blue_line_key IN (SELECT DISTINCT blue_line_key FROM %s)
     ) f
     WHERE b.blue_line_key = f.blue_line_key
       AND b.downstream_route_measure >= f.downstream_route_measure
       AND b.downstream_route_measure < f.top_measure",
    breaks, breaks))
  invisible(NULL)
}


#' Classify Habitat for One Species
#'
#' Copy a base stream network, apply pre-computed access barriers, then
#' classify spawning, rearing, and lake rearing habitat for a single species.
#' Each species gets its own output table because break points modify segment
#' geometry.
#'
#' @section Lake rearing:
#' `<sp>_lake_rearing` is TRUE on an accessible segment inside a lake or
#' reservoir of at least the `lake_ha_min` hectares of the species' first rear
#' rule with `waterbody_type: L` (any size where that rule sets none), whatever
#' the stream's width. That is what [frs_habitat_classify()] marks
#' `lake_rearing`. `habitat_type` is `<SP>_LAKE_REARING` where such a segment
#' is neither spawning nor rearing.
#'
#' It is not filtered by connection to spawning: this function runs no
#' connectivity check, for any habitat type, so a rule's `requires_connected`
#' has no effect here. [frs_habitat()] runs those checks. A species with no L
#' rule, or `params_sp` loaded with `rules_yaml = NULL`, gets the column with
#' nothing set; a species with no rear ranges gets no rearing or lake rearing
#' column, even with an L rule.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param species_code Character. Uppercase species code (e.g. `"CO"`, `"BT"`).
#' @param base_tbl Character. Schema-qualified base table with the enriched
#'   stream network (from [frs_extract()] + [frs_col_join()]).
#' @param breaks Character. Schema-qualified access breaks table from
#'   [frs_habitat_access()].
#' @param breaks_habitat Character or `NULL`. Schema-qualified habitat gradient
#'   breaks table. When provided, skips the per-species gradient scan and
#'   applies this pre-computed table instead. Default `NULL` computes on the
#'   fly.
#' @param params_sp Named list. Species parameters from [frs_params()]
#'   (e.g. `frs_params()$CO`).
#' @param fresh_sp Data frame row. Species row from `parameters_fresh.csv`
#'   with `access_gradient_max`, `spawn_gradient_min`.
#' @param to Character or `NULL`. Output table name. Default `NULL` uses
#'   `<schema>.streams_{sp}`, where the schema is `getOption("fresh.schema_working", "working")`.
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
#' params <- frs_params(csv = system.file("extdata",
#'   "parameters_habitat_thresholds.csv", package = "fresh"))
#' fresh <- read.csv(system.file("extdata",
#'   "parameters_fresh.csv", package = "fresh"))
#'
#' frs_habitat_species(conn, "CO", "working.streams_bulk",
#'   breaks = "working.breaks_access_bulk_015",
#'   breaks_habitat = "working.breaks_habitat_bulk_00549",
#'   params_sp = params$CO,
#'   fresh_sp = fresh[fresh$species_code == "CO", ],
#'   to = "working.streams_bulk_co")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat_species <- function(conn, species_code, base_tbl, breaks,
                                breaks_habitat = NULL,
                                params_sp, fresh_sp, to = NULL) {
  stopifnot(is.character(species_code), length(species_code) == 1)
  .frs_validate_identifier(base_tbl, "base table")
  .frs_validate_identifier(breaks, "breaks table")
  if (!is.null(breaks_habitat)) {
    .frs_validate_identifier(breaks_habitat, "habitat breaks table")
  }

  sp <- tolower(species_code)
  if (is.null(to)) to <- .frs_working(paste0("streams_", sp))
  .frs_validate_identifier(to, "output table")

  # -- Copy base network -----------------------------------------------------
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  .frs_db_execute(conn, sprintf("CREATE TABLE %s AS SELECT * FROM %s",
                                to, base_tbl))
  frs_col_generate(conn, to)

  # -- Apply access barriers --------------------------------------------------
  frs_break_apply(conn, to, breaks = breaks)
  frs_classify(conn, to, label = "accessible", breaks = breaks)

  # -- Habitat breaks ---------------------------------------------------------
  spawn_gradient_max <- params_sp$spawn_gradient_max
  spawn_gradient_min <- if (is.null(fresh_sp$spawn_gradient_min) ||
                           is.na(fresh_sp$spawn_gradient_min)) {
    0
  } else {
    fresh_sp$spawn_gradient_min
  }

  if (is.null(breaks_habitat)) {
    breaks_hab_tmp <- paste0(to, "_breaks_habitat")
    frs_break(conn, to,
      attribute = "gradient", threshold = spawn_gradient_max,
      to = breaks_hab_tmp)
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", breaks_hab_tmp))
  } else {
    frs_break_apply(conn, to, breaks = breaks_habitat)
  }

  # -- Habitat classification -------------------------------------------------
  frs_classify(conn, to, label = paste0(sp, "_spawning"),
    ranges = list(
      gradient = c(spawn_gradient_min, spawn_gradient_max),
      channel_width = params_sp$ranges$spawn$channel_width),
    where = "accessible IS TRUE")

  if (!is.null(params_sp$ranges$rear)) {
    cols_rear <- intersect(c("gradient", "channel_width"),
                           names(params_sp$ranges$rear))
    frs_classify(conn, to, label = paste0(sp, "_rearing"),
      ranges = params_sp$ranges$rear[cols_rear],
      where = "accessible IS TRUE")

    # By the L rule's polygons and floor, as frs_habitat_classify() marks it
    # (fresh#330, fresh#362). frs_classify() needs a range, which this has not.
    lake_label <- paste0(sp, "_lake_rearing")
    .frs_db_execute(conn, sprintf(
      "ALTER TABLE %s ADD COLUMN IF NOT EXISTS %s boolean DEFAULT NULL",
      to, lake_label))
    lake_rule <- .frs_find_waterbody_rule(params_sp[["rules"]][["rear"]], "L")
    if (!is.null(lake_rule)) {
      .frs_db_execute(conn, sprintf(
        "UPDATE %s s SET %s = TRUE WHERE s.accessible IS TRUE AND %s",
        to, lake_label, .frs_waterbody_pred(lake_rule, "L")))
    }
  }

  # -- Categorize --------------------------------------------------------------
  cols_cat <- paste0(sp, "_spawning")
  vals_cat <- paste0(toupper(sp), "_SPAWNING")

  if (!is.null(params_sp$ranges$rear)) {
    cols_cat <- c(cols_cat, paste0(sp, "_rearing"), paste0(sp, "_lake_rearing"))
    vals_cat <- c(vals_cat, paste0(toupper(sp), "_REARING"),
                  paste0(toupper(sp), "_LAKE_REARING"))
  }
  cols_cat <- c(cols_cat, "accessible")
  vals_cat <- c(vals_cat, "ACCESSIBLE")

  frs_categorize(conn, to, label = "habitat_type",
    cols = cols_cat, values = vals_cat, default = "INACCESSIBLE")

  invisible(conn)
}


#' Format a threshold value as a table name label
#'
#' @param thr Numeric. Threshold value (e.g. 0.15, 0.0549).
#' @return Character. Digits only, no dot (e.g. "015", "00549").
#' @noRd
.frs_thr_label <- function(thr) {
  gsub("\\.", "", format(thr, scientific = FALSE))
}


#' Run the connectivity checks on classified habitat
#'
#' The step [frs_habitat()] runs after [frs_habitat_classify()]: per
#' species, rearing clusters with no spawning connected to them lose
#' `rearing` ([frs_cluster()], when `params_fresh` sets `cluster_rearing`
#' and the species' `params` carry rules), then the spawning and lake and
#' wetland bucket connectivity checks its rules and `params_fresh` call for
#' run, as in [frs_habitat()].
#'
#' The spawning check covers all of a species' spawning, whichever rule
#' classified it, with one `connected_distance_max`: that of the first spawn
#' rule carrying `requires_connected`. [frs_params()] refuses a rules file where
#' two such rules differ; `params` built another way are not checked. With a
#' lake or wetland rear rule, the check is made against that waterbody.
#'
#' ## Known spawning as a rearing trigger
#'
#' With `known`, a range-keyed known-habitat table (one row per blue line,
#' measure range and species, with an indicator column per habitat type, as
#' [frs_habitat_overlay()] reads), the segments `known_col` marks count as
#' spawning for the rearing cluster check, and for no other. The trigger
#' never sets `spawning` itself; the checks that run after the rearing
#' cluster read the habitat it leaves. The segments are matched to the known
#' ranges by `range_mode` (see [frs_habitat_overlay()]), and an indicator
#' counts exactly where [frs_habitat_overlay()] would set the flag: both read
#' it with the same test.
#'
#' bcfishpass reads known spawning in its rearing model this way, but not for
#' every species in every check: its rearing-on-spawning and
#' rearing-upstream-of-spawning blocks read it for bull trout, chinook, coho,
#' steelhead and westslope cutthroat, its rearing-downstream-of-spawning block
#' for bull trout alone, and sockeye reads none. In `frs_cluster()`'s terms
#' that block is the upstream check (spawning upstream of the cluster). The
#' second example below sets those lists, with `range_mode =
#' "contain_round"`, bcfishpass's join. Three differences no argument
#' removes: where
#' known rows overlap with a `1` and a negative value, bcfishpass takes the
#' minimum and does not trigger, where any `1` triggers here; bcfishpass's
#' rearing-on-spawning block has no access test, where here an inaccessible
#' segment has no `rearing` to keep; and bcfishpass writes coho's known
#' rearing into its coho model, which this function does not.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Schema-qualified segmented streams table (from
#'   [frs_network_segment()]), carrying `watershed_group_code`, and
#'   `blue_line_key` and both route measures when `known` is given.
#' @param habitat Character. Schema-qualified habitat table (from
#'   [frs_habitat_classify()]), updated in place.
#' @param species Character vector. Species codes to check.
#' @param params Named list from [frs_params()].
#' @param params_fresh Data frame from `parameters_fresh.csv`. A cluster
#'   setting left blank (NA, or an empty cell) takes its default. For the
#'   rearing cluster: `cluster_direction` `"upstream"`,
#'   `cluster_bridge_gradient` 0.05, `cluster_bridge_distance` 10000 and
#'   `cluster_confluence_m` 10. For spawning: `cluster_spawn_direction`
#'   `"both"`, `cluster_spawn_bridge_gradient` 0.05,
#'   `cluster_spawn_bridge_distance` 3000 (used where the spawn rule gives no
#'   `connected_distance_max`) and `cluster_spawn_confluence_m` 10.
#' @param known Character or `NULL`. Schema-qualified known-habitat table
#'   with `blue_line_key`, `downstream_route_measure`,
#'   `upstream_route_measure`, `species_code` and `known_col`. `NULL`
#'   (default): no trigger, the step as [frs_habitat()] runs it. An empty
#'   table changes nothing.
#' @param known_col Character. The indicator column of `known` read as
#'   spawning. Default `"spawning"`.
#' @param known_species Character vector or `NULL`. Species whose rearing
#'   cluster takes the trigger, in the checks `known_upstream` and the
#'   species' `cluster_direction` allow. `NULL` (default): every species in
#'   `species` with `cluster_rearing`.
#' @param known_upstream Character vector or `NULL`. Species whose upstream
#'   check (spawning upstream of the cluster) takes the trigger. `NULL`
#'   (default): every species that takes the trigger. What a species left out
#'   still takes depends on its `cluster_direction`: with `"both"`, the
#'   downstream check and the protection of a segment that is itself known
#'   spawning; with `"downstream"`, the downstream check; with `"upstream"`,
#'   nothing.
#' @param range_mode Character. How a segment is matched to a known range:
#'   `"contain"` (default), `"contain_round"` or `"overlap"`, as in
#'   [frs_habitat_overlay()].
#' @param verbose Logical. Print progress. Default `TRUE`.
#'
#' @return `conn` invisibly.
#'
#' @family habitat
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn <- frs_db_conn()
#' params <- frs_params(csv = system.file("extdata",
#'   "parameters_habitat_thresholds.csv", package = "fresh"))
#' pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
#'   package = "fresh"))
#'
#' # After frs_network_segment() and frs_habitat_classify(): the same
#' # connectivity step frs_habitat() runs.
#' frs_habitat_connect(conn, "fresh.streams", "fresh.streams_habitat",
#'   species = c("BT", "CO"), params = params, params_fresh = pf)
#'
#' # With known spawning as a rearing trigger, for the species and checks
#' # bcfishpass reads it in.
#' frs_habitat_connect(conn, "fresh.streams", "fresh.streams_habitat",
#'   species = c("BT", "CO"), params = params, params_fresh = pf,
#'   known = "ws.user_habitat_classification",
#'   known_species = c("BT", "CH", "CO", "ST", "WCT"),
#'   known_upstream = "BT", range_mode = "contain_round")
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat_connect <- function(conn, table, habitat, species, params,
                                params_fresh, known = NULL,
                                known_col = "spawning",
                                known_species = NULL,
                                known_upstream = NULL,
                                range_mode = "contain",
                                verbose = TRUE) {
  for (nm in c("known_species", "known_upstream")) {
    v <- get(nm)
    if (!is.null(v) && (!is.character(v) || !all(grepl("^[A-Za-z]+$", v)))) {
      stop(sprintf("%s must be alphabetic species codes", nm), call. = FALSE)
    }
  }
  range_mode <- match.arg(range_mode, c("contain", "contain_round", "overlap"))

  # Known spawning, resolved onto segments once for every species that
  # takes it (fresh#189).
  known_tbl <- NULL
  sp_known <- character(0)
  if (!is.null(known)) {
    .frs_validate_identifier(known, "known table")
    .frs_validate_identifier(known_col, "known_col")
    cols_k <- .frs_cols_of(conn, known)
    if (length(cols_k) == 0) {
      stop(sprintf("known table %s not found", known), call. = FALSE)
    }
    miss <- setdiff(c("blue_line_key", "downstream_route_measure",
                      "upstream_route_measure", "species_code", known_col),
                    cols_k)
    if (length(miss) > 0) {
      stop(sprintf("known table %s is missing %s", known,
                   paste(miss, collapse = ", ")), call. = FALSE)
    }
    miss <- setdiff(c("blue_line_key", "downstream_route_measure",
                      "upstream_route_measure"), .frs_cols_of(conn, table))
    if (length(miss) > 0) {
      stop(sprintf(
        "streams table %s is missing %s, which the known ranges are matched on",
        table, paste(miss, collapse = ", ")), call. = FALSE)
    }
    sp_known <- params_fresh$species_code[
      params_fresh$species_code %in% species &
        vapply(params_fresh$cluster_rearing, isTRUE, logical(1))]
    if (!is.null(known_species)) sp_known <- intersect(sp_known, known_species)
    if (length(sp_known) > 0) {
      known_tbl <- "pg_temp.frs_known_trigger"
      on.exit(.frs_db_execute(conn,
        sprintf("DROP TABLE IF EXISTS %s", known_tbl)), add = TRUE)
      .frs_known_segments(conn, from = known, bridge = table,
        species = sp_known, col = known_col, range_mode = range_mode,
        to = known_tbl)
    }
  }

  for (sp in species) {
    ps <- params[[sp]]
    if (is.null(ps) || is.null(ps[["rules"]])) next

    fp <- params_fresh[params_fresh$species_code == sp, ]
    if (nrow(fp) == 0) next

    # Check rearing connectivity (cluster_rearing)
    if (isTRUE(fp$cluster_rearing)) {
      dir <- .frs_direction_or(fp$cluster_direction, "upstream")
      bg <- if (is.na(fp$cluster_bridge_gradient)) 0.05 else fp$cluster_bridge_gradient
      bd <- if (is.na(fp$cluster_bridge_distance)) 10000 else fp$cluster_bridge_distance
      cm <- if (is.na(fp$cluster_confluence_m)) 10 else fp$cluster_confluence_m
      frs_cluster(conn, table, habitat,
        label_cluster = "rearing", label_connect = "spawning",
        species = sp, direction = dir,
        bridge_gradient = bg, bridge_distance = bd,
        confluence_m = cm,
        connect_extra = if (sp %in% sp_known) known_tbl else NULL,
        connect_extra_upstream = is.null(known_upstream) ||
          sp %in% known_upstream,
        verbose = verbose)
    }

    # Check spawning connectivity (requires_connected: rearing)
    spawn_rules <- ps[["rules"]][["spawn"]]
    has_rc <- length(spawn_rules) > 0 && any(vapply(
      spawn_rules,
      function(rule) !is.null(rule[["requires_connected"]]),
      logical(1)))

    if (has_rc && isTRUE(fp$cluster_spawning)) {
      # The first connected rule's target and distance stand for all of them:
      # frs_params() refuses a species whose spawn rules differ (fresh#352).
      # Rules built in memory do not pass through it and are not checked.
      rc_target <- NULL
      rc_distance <- NULL
      for (rule in spawn_rules) {
        if (!is.null(rule[["requires_connected"]])) {
          rc_target <- rule[["requires_connected"]]
          rc_distance <- rule[["connected_distance_max"]]
          break
        }
      }
      if (!is.null(rc_target)) {
        bg <- if (is.na(fp$cluster_spawn_bridge_gradient)) 0.05 else
          fp$cluster_spawn_bridge_gradient
        bd <- if (!is.null(rc_distance)) rc_distance else
          if (is.na(fp$cluster_spawn_bridge_distance)) 3000 else
            fp$cluster_spawn_bridge_distance

        # Detect waterbody-connected rearing: use two-phase approach.
        # The floor is read from the key of the rule's type (a W rule's
        # wetland_ha_min, not lake_ha_min; fresh#237). A rule that declares
        # none has none here too, as in its rearing predicate (fresh#251):
        # this used to fall back to 200 ha that no rule stated.
        rear_rules <- ps[["rules"]][["rear"]]
        wb_type <- NULL
        wb_ha_min <- NULL
        for (rr in rear_rules) {
          wt <- rr[["waterbody_type"]]
          if (!is.null(wt) && wt %in% c("L", "W")) {
            wb_type <- wt
            ha_min <- .frs_rule_ha_min(rr)
            if (!is.null(ha_min)) wb_ha_min <- ha_min
            break
          }
        }

        if (!is.null(wb_type)) {
          wb_poly <- .frs_waterbody_tables(wb_type)
          sc <- ps[["rules"]][["spawn_connected"]]
          # Default TRUE for back-compat: callers without lake_adjacent in
          # rules.yaml get the bcfishpass-parity Phase 2 cluster gate.
          la <- if (is.null(sc[["lake_adjacent"]])) TRUE else
            isTRUE(sc[["lake_adjacent"]])
          .frs_connected_waterbody(conn, table, habitat,
            species = sp, waterbody_poly = wb_poly,
            waterbody_ha_min = wb_ha_min, bridge_gradient = bg,
            distance_max = bd, spawn_connected = sc,
            lake_adjacent = la, verbose = verbose)
        } else {
          # Generic cluster approach for non-lake rearing
          dir <- .frs_direction_or(fp$cluster_spawn_direction, "both")
          cm <- if (is.na(fp$cluster_spawn_confluence_m)) 10 else
            fp$cluster_spawn_confluence_m
          frs_cluster(conn, table, habitat,
            label_cluster = "spawning", label_connect = rc_target,
            species = sp, direction = dir,
            bridge_gradient = bg, bridge_distance = bd,
            confluence_m = cm, verbose = verbose)
          if (!is.null(rc_distance)) {
            .frs_distance_filter(conn, table, habitat,
              label_cluster = "spawning", label_connect = rc_target,
              species = sp, max_distance = rc_distance,
              verbose = verbose)
          }
        }
      }
    }
  }

  # Lake / wetland buckets connected to spawning (fresh#240). A second
  # pass so every spawning filter above has run: the test reads final
  # spawning. Same rule lookup as the bucket predicate.
  for (sp in species) {
    rear_rules <- params[[sp]][["rules"]][["rear"]]
    buckets <- list(c(type = "L", column = "lake_rearing"),
                    c(type = "W", column = "wetland_rearing"))
    for (b in buckets) {
      rule <- .frs_find_waterbody_rule(rear_rules, b[["type"]])
      if (identical(rule[["requires_connected"]], "spawning")) {
        .frs_bucket_connected(conn, table, habitat, species = sp,
          column = b[["column"]],
          distance_max = rule[["connected_distance_max"]],
          verbose = verbose)
      }
    }
  }
  invisible(conn)
}


#' A cluster direction from `parameters_fresh.csv`, or its default
#'
#' `read.csv()` returns a blank cell as `""` in a column another row fills,
#' and as NA in one that is blank throughout, so both mean "not set", as does
#' a cell of spaces (fresh#349). The numeric settings read as NA either way.
#'
#' @noRd
.frs_direction_or <- function(x, default) {
  if (is.na(x) || !nzchar(trimws(x))) default else x
}


#' Run post-classification connectivity checks
#'
#' [frs_habitat_connect()] with no known-habitat trigger. [frs_habitat()]
#' calls it with these seven arguments; a known-habitat trigger goes through
#' the export (fresh#189).
#'
#' @noRd
.frs_run_connectivity <- function(conn, table, habitat,
                                  species, params, params_fresh,
                                  verbose = TRUE) {
  frs_habitat_connect(conn, table, habitat, species, params, params_fresh,
    verbose = verbose)
}


#' Keep lake / wetland buckets only where connected to spawning
#'
#' After classification, a lake or wetland polygon keeps its bucket flag
#' (`lake_rearing` / `wetland_rearing`) for `species` only if it is
#' connected to same-species spawning within `distance_max` metres along
#' the network (fresh#240). The polygon (`waterbody_key`) is the unit: one
#' connected line keeps every bucket line of the polygon. A polygon is
#' connected when any of these holds:
#'
#' 1. spawning lies on one of the polygon's own lines;
#' 2. a downstream trace from the polygon's outlet reaches spawning
#'    within `distance_max` (spawning below the polygon);
#' 3. a downstream trace from the lowest point of a spawning cluster
#'    reaches a line of the polygon within `distance_max` (spawning above
#'    the polygon).
#'
#' Traces use [.frs_trace_downstream()] (mainstem lines, distance only,
#' no gradient stop). An outlet is traced per `(waterbody_key,
#' blue_line_key)`, so a polygon with two outflows is traced from both.
#' Spawning on a sibling tributary (neither upstream nor downstream of the
#' polygon) does not connect, and neither does spawning outside `table`
#' (e.g. in the next watershed group). Subtractive: only clears flags,
#' never sets them. `habitat` may hold other watershed groups' rows, and
#' since fresh#293 other jobs' rows for other ground in the same group (a
#' shared `to_habitat`): every join is built by `.frs_key_match()`, which
#' matches `watershed_group_code` and, where both tables carry them, the
#' parent segment and the two route measures, so neither is read or cleared.
#'
#' @param column Character. `"lake_rearing"` or `"wetland_rearing"`.
#' @param distance_max Numeric. Network distance cap in metres.
#' @noRd
.frs_bucket_connected <- function(conn, table, habitat, species, column,
                                  distance_max, verbose = TRUE) {
  .frs_validate_identifier(table, "streams table")
  .frs_validate_identifier(habitat, "habitat table")
  stopifnot(column %in% c("lake_rearing", "wetland_rearing"))
  stopifnot(is.numeric(distance_max), length(distance_max) == 1,
            is.finite(distance_max), distance_max > 0)
  sp_quoted <- .frs_quote_string(species)
  # The habitat table is shared and, since fresh#293 narrowed the partition
  # delete, one watershed group can hold two jobs' rows with independently
  # derived id_segments. Every match against it goes through the one builder,
  # and the counts go through the same key.
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)
  key <- .frs_key_match("h", "s", lfid, extent)
  part <- .frs_wsg_in(table, if (lfid) "linear_feature_id" else
                               "watershed_group_code")
  sfx <- paste0(tolower(species), "_", column)
  keys_tbl  <- paste0("pg_temp.frs_bkt_keys_", sfx)
  poly_tbl  <- paste0("pg_temp.frs_bkt_poly_", sfx)
  spawn_tbl <- paste0("pg_temp.frs_bkt_spawn_", sfx)
  drop_temp <- function() {
    for (t in c(keys_tbl, poly_tbl, spawn_tbl)) {
      .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
    }
  }

  count_bucket <- function() {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE %s)::int AS n FROM %s
       WHERE species_code = %s%s", column, habitat, sp_quoted, part))$n
  }
  n_before <- if (verbose) count_bucket() else 0L

  # The traces' straight-line prefilter prunes the join only with a GiST
  # on geom (.frs_index_working() adds none), and the plan needs current
  # statistics on both tables. Measured on NATR BT: ~48 s per species
  # without them, ~2.5 s with them.
  tbl_name <- utils::tail(strsplit(table, ".", fixed = TRUE)[[1]], 1)
  .frs_db_execute(conn, sprintf(
    "CREATE INDEX IF NOT EXISTS %s_geom_gist_idx ON %s USING gist (geom)",
    tbl_name, table))
  .frs_db_execute(conn, sprintf("ANALYZE %s", table))
  .frs_db_execute(conn, sprintf("ANALYZE %s", habitat))

  drop_temp()
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s (waterbody_key bigint)", keys_tbl))
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s (origin_id bigint, id_segment bigint)", poly_tbl))
  # id_segment is unique within `table` (one watershed group's working
  # streams) but not across groups, so every habitat join also matches
  # watershed_group_code.
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s (id_segment bigint)", spawn_tbl))

  # Segments of this species carrying the bucket / spawning flag
  hab_join <- sprintf("INNER JOIN %s h ON %s", habitat, key)
  bucket_segs <- sprintf(
    "SELECT s.* FROM %s s
     %s
     WHERE h.species_code = %s AND h.%s IS TRUE",
    table, hab_join, sp_quoted, column)
  spawn_segs <- sprintf(
    "SELECT s.* FROM %s s
     %s
     WHERE h.species_code = %s AND h.spawning IS TRUE",
    table, hab_join, sp_quoted)

  # 1. Spawning on the polygon's own lines (FWA_Downstream excludes the
  #    origin, so the traces below cannot see distance zero).
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (waterbody_key)
     SELECT DISTINCT sp.waterbody_key FROM (%s) sp
     WHERE sp.waterbody_key IN (SELECT b.waterbody_key FROM (%s) b)",
    keys_tbl, spawn_segs, bucket_segs))

  # 2. Spawning below the polygon: trace down from the lowest bucket line
  #    on each of the polygon's blue lines (a polygon can have two
  #    outflows). origin_id is that line's id_segment, unique per origin
  #    as the trace's distance window requires; it maps back to the key.
  .frs_trace_downstream(conn, table,
    origins_sql = sprintf(
      "SELECT DISTINCT ON (b.waterbody_key, b.blue_line_key)
         b.id_segment AS origin_id,
         b.blue_line_key, b.downstream_route_measure,
         b.wscode_ltree, b.localcode_ltree, b.geom
       FROM (%s) b
       ORDER BY b.waterbody_key, b.blue_line_key, b.wscode_ltree,
                b.localcode_ltree, b.downstream_route_measure", bucket_segs),
    target = poly_tbl, distance_max = distance_max, gradient_max = NULL,
    id_col = "id_segment", with_origin = TRUE, prefilter = TRUE)
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (waterbody_key)
     SELECT DISTINCT o.waterbody_key FROM %s p
     INNER JOIN %s o ON o.id_segment = p.origin_id
     INNER JOIN %s s ON s.id_segment = p.id_segment
     %s
     WHERE h.species_code = %s AND h.spawning IS TRUE",
    keys_tbl, poly_tbl, table, table, hab_join, sp_quoted))

  # 3. Spawning above the polygon: trace down from each spawning
  #    cluster's lowest point
  .frs_trace_downstream(conn, table,
    origins_sql = sprintf(
      "WITH clustered AS (
         SELECT sp.*, ST_ClusterDBSCAN(sp.geom, 1, 1) OVER () AS cluster_id
         FROM (%s) sp
       )
       SELECT DISTINCT ON (c.cluster_id)
         c.cluster_id AS origin_id,
         c.blue_line_key, c.downstream_route_measure,
         c.wscode_ltree, c.localcode_ltree, c.geom
       FROM clustered c
       ORDER BY c.cluster_id, c.wscode_ltree, c.localcode_ltree,
                c.downstream_route_measure", spawn_segs),
    target = spawn_tbl, distance_max = distance_max, gradient_max = NULL,
    id_col = "id_segment", prefilter = TRUE)
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (waterbody_key)
     SELECT DISTINCT s.waterbody_key FROM %s t
     INNER JOIN %s s ON s.id_segment = t.id_segment
     WHERE s.waterbody_key IS NOT NULL",
    keys_tbl, spawn_tbl, table))

  # Subtractive: clear the bucket on polygons with no connection
  .frs_db_execute(conn, sprintf(
    "UPDATE %s h SET %s = FALSE
     FROM %s s
     WHERE %s
       AND h.species_code = %s
       AND h.%s IS TRUE
       AND NOT EXISTS (
         SELECT 1 FROM %s k WHERE k.waterbody_key = s.waterbody_key)",
    habitat, column, table, key, sp_quoted, column, keys_tbl))

  drop_temp()

  if (verbose) {
    cat("  ", species, ": ", column, " connected to spawning within ",
        distance_max, " m: ", n_before, " -> ", count_bucket(), "\n",
        sep = "")
  }
  invisible(conn)
}


#' Filter classified segments by distance to connected habitat
#'
#' After [frs_cluster()] removes disconnected clusters, this function
#' removes individual segments within valid clusters whose network
#' distance to the nearest connected segment exceeds `max_distance`.
#'
#' Uses `downstream_route_measure` difference on the same BLK for
#' same-stream distance. Cross-BLK distance uses ltree-based
#' network traversal.
#'
#' `habitat` may hold other watershed groups' rows (a shared `to_habitat`):
#' both joins match `watershed_group_code` too, so another group's rows are
#' never cleared and never satisfy the connection test (fresh#242).
#'
#' @noRd
.frs_distance_filter <- function(conn, table, habitat,
                                 label_cluster, label_connect,
                                 species, max_distance,
                                 verbose = TRUE) {
  sp_quoted <- .frs_quote_string(species)
  dist_m <- .frs_sql_num(max_distance)
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)
  key <- .frs_key_match("h", "s", lfid, extent)
  key_r <- .frs_key_match("hr", "r", lfid, extent)
  part <- .frs_wsg_in(table, if (lfid) "linear_feature_id" else
                               "watershed_group_code")

  # Count before
  n_before <- 0L
  if (verbose) {
    n_before <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE %s)::int AS n FROM %s
       WHERE species_code = %s%s",
      label_cluster, habitat, sp_quoted, part))$n
  }

  # Remove segments that are DOWNSTREAM of rearing AND beyond the
  # distance cap. Upstream spawning has no distance cap — limited by
  # spawn-eligible contiguity (matching bcfishpass v0.5.0 SK logic).
  #
  # A segment is kept if ANY rearing segment satisfies:
  #   Same-BLK upstream: s.drm >= r.drm (segment above rearing, any distance)
  #   Same-BLK downstream within cap: s.drm < r.drm AND diff <= max
  #   Cross-BLK upstream: fwa_upstream(s, r) (rearing is upstream, any distance)
  #   Cross-BLK downstream within cap: NOT upstream AND Euclidean <= max
  .frs_db_execute(conn, sprintf(
    "UPDATE %s h SET %s = FALSE
     FROM %s s
     WHERE %s
       AND h.species_code = %s
       AND h.%s IS TRUE
       AND NOT EXISTS (
         SELECT 1 FROM %s r
         INNER JOIN %s hr ON %s
         WHERE hr.species_code = %s
           AND hr.%s IS TRUE
           AND (
             -- Same-BLK: upstream of rearing (any distance)
             (r.blue_line_key = s.blue_line_key
              AND s.downstream_route_measure >= r.downstream_route_measure)
             OR
             -- Same-BLK: downstream of rearing, within cap
             (r.blue_line_key = s.blue_line_key
              AND s.downstream_route_measure < r.downstream_route_measure
              AND r.downstream_route_measure - s.downstream_route_measure <= %s)
             OR
             -- Cross-BLK: spawning upstream of rearing (any distance)
             -- fwa_upstream(r, s) = TRUE when s is upstream of r
             (r.blue_line_key != s.blue_line_key
              AND s.wscode_ltree IS NOT NULL
              AND r.wscode_ltree IS NOT NULL
              AND fwa_upstream(r.wscode_ltree, r.localcode_ltree,
                               s.wscode_ltree, s.localcode_ltree))
             OR
             -- Cross-BLK: downstream, within Euclidean cap
             (r.blue_line_key != s.blue_line_key
              AND ST_Distance(s.geom, r.geom) <= %s)
           )
       )",
    habitat, label_cluster, table,
    key, sp_quoted, label_cluster,
    table, habitat, key_r,
    sp_quoted, label_connect,
    dist_m, dist_m))

  if (verbose) {
    n_after <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE %s)::int AS n FROM %s
       WHERE species_code = %s%s",
      label_cluster, habitat, sp_quoted, part))$n
    cat("  ", species, ": ", n_before - n_after,
        " beyond ", max_distance, "m removed (",
        n_after, " ", label_cluster, " remaining)\n", sep = "")
  }
}


#' Two-phase connected spawning for lake-rearing species
#'
#' Replaces the generic frs_cluster approach for species where
#' `requires_connected: rearing` targets lake-type rearing (SK, KO).
#'
#' Phase 1 (downstream): trace downstream from rearing lake outlets
#' via `fwa_downstreamtrace()`, cap at `distance_max`, stop at first
#' segment with gradient > `bridge_gradient`. Mainstem only.
#'
#' Phase 2 (upstream): find spawn-eligible segments upstream of
#' rearing via `FWA_Upstream()`, cluster with `ST_ClusterDBSCAN`,
#' keep only clusters within 2m of a qualifying lake or reservoir polygon
#' (`area_ha >= waterbody_ha_min` when the rule declares a floor).
#'
#' @noRd
#' Trace downstream from origins with distance cap and gradient stop
#'
#' Given a set of origin points (waterbody outlets), trace downstream
#' via `FWA_Downstream` predicate join against the broken streams
#' `table`, accumulate distance per origin group, cap at `distance_max`,
#' and stop at the first segment whose gradient exceeds `gradient_max`.
#' Returns qualifying `linear_feature_id`s into a target table.
#'
#' Earlier this function used `whse_basemapping.fwa_downstreamtrace`,
#' which iterates FWA-original `fwa_stream_networks_sp` rows with their
#' feature-averaged gradients. Localized barriers on a sub-piece of a
#' long FWA feature (e.g. a 7 m, 84% lake-outlet drop inside an
#' otherwise flat 3 km feature) are invisible to that approach because
#' the gradient is averaged across the whole feature. Switching to a
#' predicate join against the broken streams table preserves the
#' localized gradient values that `frs_network_segment()` produced —
#' see fresh#187 for the KISP SK repro at Kitwancool Lake.
#'
#' Mainstem only (`blue_line_key = watershed_key`) — matches the bcfp
#' convention and avoids side-channel double counting.
#'
#' @param conn DBI connection.
#' @param table Character. Schema-qualified broken-streams table to
#'   trace against. Must carry `blue_line_key`, `downstream_route_measure`,
#'   `wscode_ltree`, `localcode_ltree`, `watershed_key`, `length_metre`,
#'   `gradient`, and `linear_feature_id`.
#' @param origins_sql Character. SQL that produces columns: `origin_id`
#'   (grouping key), `blue_line_key`, `downstream_route_measure`,
#'   `wscode_ltree`, `localcode_ltree`. (`wscode_ltree`/`localcode_ltree`
#'   are new requirements compared to the previous interface — callers
#'   must SELECT them.)
#' @param target Character. Table to INSERT results into: column `id_col`,
#'   preceded by `origin_id` when `with_origin = TRUE`.
#' @param distance_max Numeric. Maximum cumulative trace distance (metres).
#' @param gradient_max Numeric or `NULL`. Gradient threshold — trace stops
#'   at the first segment exceeding this value. `NULL` traces on distance
#'   alone.
#' @param id_col Character. Column of `table` to return per traced
#'   segment. Default `"linear_feature_id"`; `"id_segment"` returns the
#'   broken segment itself.
#' @param with_origin Logical. Also return the `origin_id` each segment
#'   was reached from. Default `FALSE`.
#' @param prefilter Logical. When `TRUE`, `origins_sql` must also yield a
#'   `geom`, and only segments within `distance_max` (straight line) of it
#'   are joined. A segment within `distance_max` along the network starts
#'   within that straight-line distance, so the capped result is the same;
#'   the prefilter only bounds the join. Default `FALSE`.
#' @noRd
.frs_trace_downstream <- function(conn, table, origins_sql, target,
                                  distance_max, gradient_max,
                                  id_col = "linear_feature_id",
                                  with_origin = FALSE,
                                  prefilter = FALSE) {
  .frs_validate_identifier(id_col, "id_col")
  dm <- .frs_sql_num(distance_max)
  cols_out <- if (with_origin) paste0("origin_id, ", id_col) else id_col
  prefilter_sql <- if (prefilter) {
    sprintf("\n         AND ST_DWithin(t.geom, o.geom, %s)", dm)
  } else {
    ""
  }
  # Without a gradient stop every capped segment is valid.
  barrier_sql <- if (is.null(gradient_max)) {
    sprintf(
      "valid_downstream AS (
       SELECT %s FROM downstream_capped
     )", cols_out)
  } else {
    sprintf(
      "nearest_barrier AS (
       SELECT DISTINCT ON (origin_id) *
       FROM downstream_capped WHERE gradient > %s
       ORDER BY origin_id, wscode_ltree DESC, downstream_route_measure DESC
     ),
     valid_downstream AS (
       SELECT %s FROM downstream_capped d
       LEFT JOIN nearest_barrier nb ON d.origin_id = nb.origin_id
       WHERE nb.rn IS NULL OR d.rn < nb.rn
     )", .frs_sql_num(gradient_max),
      paste0("d.", strsplit(cols_out, ", ", fixed = TRUE)[[1]],
             collapse = ", "))
  }

  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (%s)
     WITH origins AS (%s),
     downstream AS (
       SELECT o.origin_id,
         t.%s, t.gradient, t.wscode_ltree,
         t.downstream_route_measure,
         -t.length_metre + SUM(t.length_metre) OVER (
           PARTITION BY o.origin_id
           ORDER BY t.wscode_ltree DESC, t.downstream_route_measure DESC
         ) AS dist_to_origin
       FROM origins o
       INNER JOIN %s t ON FWA_Downstream(
         o.blue_line_key, o.downstream_route_measure,
         o.wscode_ltree, o.localcode_ltree,
         t.blue_line_key, t.downstream_route_measure,
         t.wscode_ltree, t.localcode_ltree)
       WHERE t.blue_line_key = t.watershed_key%s
     ),
     downstream_capped AS (
       SELECT row_number() OVER (
         PARTITION BY origin_id
         ORDER BY wscode_ltree DESC, downstream_route_measure DESC
       ) AS rn, *
       FROM downstream WHERE dist_to_origin < %s
     ),
     %s
     SELECT DISTINCT %s FROM valid_downstream",
    target, cols_out, origins_sql, id_col, table, prefilter_sql, dm,
    barrier_sql, cols_out))
}


#' Filter spawning to segments connected to a qualifying waterbody
#'
#' Two-phase connectivity check for species whose spawning depends on
#' proximity to a waterbody (e.g. SK/KO lake-connected spawning):
#'
#' Phase 1: Trace downstream from waterbody outlets, capped at
#' `distance_max`, stopped at first gradient exceeding `bridge_gradient`.
#'
#' Phase 2: Find spawn-eligible segments upstream of rearing, cluster
#' spatially, keep clusters within 2m of a qualifying waterbody polygon.
#'
#' Subtractive: sets `spawning = FALSE` for segments not found in either
#' phase, preserving threshold classification from `frs_habitat_classify()`.
#'
#' `habitat` may hold other watershed groups' rows (a shared `to_habitat`):
#' every join matches `watershed_group_code` too, and the subtractive and
#' additive UPDATEs are confined to the ground present in `table` — the
#' groups, and since fresh#293 the parent segments within them where both
#' tables carry `linear_feature_id` — so no other job's rows are read or
#' written (fresh#242, fresh#293).
#'
#' @param conn DBI connection.
#' @param table Character. Schema-qualified streams table.
#' @param habitat Character. Schema-qualified habitat table.
#' @param species Character. Species code.
#' @param waterbody_poly Character vector. Schema-qualified waterbody polygon
#'   table(s) (e.g. `c("whse_basemapping.fwa_lakes_poly",
#'   "whse_basemapping.fwa_manmade_waterbodies_poly")`). Multiple tables are
#'   checked via UNION ALL — a cluster near ANY qualifying polygon qualifies.
#' @param waterbody_ha_min Numeric or `NULL`. Minimum area (ha) for
#'   qualifying waterbody polygons; `NULL` (the default) puts no area test
#'   on them, as a rule that declares no floor means (fresh#251).
#' @param bridge_gradient Numeric. Gradient threshold for downstream trace
#'   barrier detection.
#' @param distance_max Numeric. Maximum downstream trace distance (metres).
#' @param spawn_connected Named list or `NULL`. Permissive spawn thresholds
#'   for the additive step (Phase 3). When non-NULL, accessible segments
#'   in the downstream trace that meet these thresholds get `spawning = TRUE`
#'   even if they failed standard classification. Keys: `gradient_max`,
#'   `channel_width_min`, `edge_types`, `edge_types_explicit`.
#' @param lake_adjacent Logical. Phase 2 (upstream) cluster gate.
#'   `TRUE` (default) — bcfishpass-parity behaviour: candidate spawning
#'   segments are clustered via `ST_ClusterDBSCAN` and credited only if
#'   the cluster is within 2 m of a qualifying waterbody polygon.
#'   `FALSE` — relaxed: every spawn-eligible segment that is upstream of
#'   a qualifying rearing waterbody and accessible from it is credited
#'   directly. Used when callers want to credit upstream spawning
#'   reaches that don't form a single contiguous lake-touching cluster.
#'   Accessibility and lake-area-min are preserved either way: the
#'   `spawn_upstream` CTE requires `hs.spawning IS TRUE` (which classify
#'   gates on access + spawn rule) and `EXISTS (rearing_segs ...)`
#'   (rearing already gated on `area_ha >= rear_lake_ha_min`).
#' @param verbose Logical. Print before/after counts.
#' @noRd
.frs_connected_waterbody <- function(conn, table, habitat,
                                     species, waterbody_poly,
                                     waterbody_ha_min = NULL,
                                     bridge_gradient = 0.05,
                                     distance_max = 3000,
                                     spawn_connected = NULL,
                                     lake_adjacent = TRUE,
                                     verbose = TRUE) {
  sp_quoted <- .frs_quote_string(species)
  area_clause <- if (is.null(waterbody_ha_min)) "" else
    sprintf("lp.area_ha >= %s AND ", .frs_sql_num(waterbody_ha_min))
  lfid <- .frs_lfid_pair(conn, habitat, table)
  extent <- .frs_extent_pair(conn, habitat, table)
  key <- .frs_key_match("h", "s", lfid, extent)
  part <- .frs_wsg_in(table, if (lfid) "linear_feature_id" else
                               "watershed_group_code")

  n_before <- 0L
  if (verbose) {
    n_before <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE spawning)::int AS n FROM %s
       WHERE species_code = %s%s", habitat, sp_quoted, part))$n
  }

  # Temp table for qualifying segment IDs from both phases
  qual_tbl <- sprintf("pg_temp.frs_qual_spawn_%s", tolower(species))
  lfid_tbl <- sprintf("pg_temp.frs_trace_lfid_%s", tolower(species))
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", qual_tbl))
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", lfid_tbl))
  .frs_db_execute(conn, sprintf("CREATE TEMP TABLE %s (id_segment integer)",
                                qual_tbl))
  .frs_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s (linear_feature_id bigint)", lfid_tbl))

  # Phase 1: Downstream trace from waterbody outlets
  # origins_sql now also yields wscode_ltree + localcode_ltree, required
  # by the predicate-join trace (fresh#187).
  origins_sql <- sprintf(
    "SELECT DISTINCT ON (s2.waterbody_key)
       s2.waterbody_key AS origin_id,
       s2.blue_line_key, s2.downstream_route_measure,
       s2.wscode_ltree, s2.localcode_ltree
     FROM %s s2
     INNER JOIN %s hr ON %s
     WHERE hr.species_code = %s AND hr.rearing IS TRUE
     ORDER BY s2.waterbody_key, s2.wscode_ltree, s2.localcode_ltree,
             s2.downstream_route_measure",
    table, habitat, .frs_key_match("hr", "s2", lfid, extent), sp_quoted)

  .frs_trace_downstream(conn, table, origins_sql, lfid_tbl,
                         distance_max, bridge_gradient)

  # Map traced linear_feature_ids back to id_segments
  .frs_db_execute(conn, sprintf(
    "INSERT INTO %s (id_segment)
     SELECT seg.id_segment FROM %s seg
     WHERE seg.linear_feature_id IN (SELECT linear_feature_id FROM %s)",
    qual_tbl, table, lfid_tbl))
  # Keep lfid_tbl alive for Phase 3 additive step

  # Phase 2: Upstream — spawn-eligible segments upstream of rearing.
  # When `lake_adjacent` is TRUE (bcfishpass-parity), additionally cluster
  # candidates and keep only clusters within 2 m of a qualifying lake/
  # reservoir polygon. When FALSE, every spawn_upstream segment qualifies.
  # `spawn_upstream` already encodes accessibility (`hs.spawning IS TRUE`
  # is access-gated by classify) and lake-min-size (`rearing_segs` are
  # gated on `area_ha >= rear_lake_ha_min` by classify), so dropping the
  # cluster gate does not bypass either constraint — it only stops
  # requiring the spawn reach to physically touch the lake.
  #
  # `rearing_segs` is MATERIALIZED so it is read once. Inlined into the
  # EXISTS, it is joined again through the streams indexes for every spawning
  # segment. In FRAN, which has the most rearing and spawning rows of the five
  # groups timed, that took 2.1 s against 1.1 s with the lake gate and 1.0 s
  # against 0.05 s without it, and it was faster in none (fresh#384,
  # data-raw/connected_waterbody_384.R). The rows are the same.
  rearing_spawn_ctes <- sprintf(
    "WITH rearing_segs AS MATERIALIZED (
       SELECT s2.wscode_ltree, s2.localcode_ltree,
              s2.blue_line_key, s2.downstream_route_measure
       FROM %s s2
       INNER JOIN %s hr ON %s
       WHERE hr.species_code = %s AND hr.rearing IS TRUE
     ),
     spawn_upstream AS (
       SELECT s3.id_segment, s3.geom
       FROM %s s3
       INNER JOIN %s hs ON %s
       WHERE hs.species_code = %s AND hs.spawning IS TRUE
         AND EXISTS (
           SELECT 1 FROM rearing_segs r
           WHERE fwa_upstream(r.wscode_ltree, r.localcode_ltree,
                              s3.wscode_ltree, s3.localcode_ltree)
             OR (r.blue_line_key = s3.blue_line_key
                 AND s3.downstream_route_measure >= r.downstream_route_measure))
     )",
    table, habitat, .frs_key_match("hr", "s2", lfid, extent), sp_quoted,
    table, habitat, .frs_key_match("hs", "s3", lfid, extent), sp_quoted)

  if (lake_adjacent) {
    # Build EXISTS clause that checks all waterbody polygon tables
    wb_exists <- paste(vapply(waterbody_poly, function(wt) {
      sprintf(
        "EXISTS (SELECT 1 FROM %s lp
         WHERE %sST_DWithin(cg.geom, lp.geom, 2))",
        wt, area_clause)
    }, character(1)), collapse = " OR ")

    # `valid_clusters` is MATERIALIZED so it is computed once. Inlined, the
    # planner can put it on the inner side of a nested loop over `clustered`
    # and run the cluster aggregate and lake test again for every row: it
    # does when it estimates `spawn_upstream` at one row, which the join of
    # habitat to streams on its keys gives. On KOTL's kokanee input the
    # statement took 28 min where its parts take seconds (link#636). The
    # keyword changes how often the CTE runs, not its rows.
    .frs_db_execute(conn, sprintf(
      "INSERT INTO %s (id_segment)
       %s,
       clustered AS (
         SELECT id_segment,
           ST_ClusterDBSCAN(geom, 1, 1) OVER () AS cluster_id
         FROM spawn_upstream
       ),
       cluster_geoms AS (
         SELECT cluster_id, ST_Collect(su.geom) AS geom
         FROM clustered c
         INNER JOIN spawn_upstream su ON c.id_segment = su.id_segment
         GROUP BY cluster_id
       ),
       valid_clusters AS MATERIALIZED (
         SELECT cg.cluster_id FROM cluster_geoms cg
         WHERE %s
       )
       SELECT c.id_segment FROM clustered c
       WHERE c.cluster_id IN (SELECT cluster_id FROM valid_clusters)",
      qual_tbl, rearing_spawn_ctes, wb_exists))
  } else {
    .frs_db_execute(conn, sprintf(
      "INSERT INTO %s (id_segment)
       %s
       SELECT id_segment FROM spawn_upstream",
      qual_tbl, rearing_spawn_ctes))
  }

  # Subtractive: remove spawning NOT found in either phase. Joining `table`
  # on both keys is what confines the clear to the groups this job segmented:
  # without it the statement names no group at all, so on a shared `habitat`
  # it cleared the species' spawning in every other group in the table — no
  # id_segment collision required (fresh#242). `NOT EXISTS` on id_segment
  # alone is exact once `h` is pinned to a row of `table`, since id_segment is
  # unique there; it drops `NOT IN`'s fail-open behaviour on a NULL id, which
  # qual_tbl cannot hold (every id in it comes from `table`). On the extent
  # the id is the streams row's, since `h` may hold another run's.
  .frs_db_execute(conn, sprintf(
    "UPDATE %s h SET spawning = FALSE
     FROM %s s
     WHERE %s
       AND h.species_code = %s AND h.spawning IS TRUE
       AND NOT EXISTS (
         SELECT 1 FROM %s q WHERE q.id_segment = %s.id_segment)",
    habitat, table, key, sp_quoted, qual_tbl, if (extent) "s" else "h"))

  # Phase 3: Additive — promote accessible segments in the downstream
  # trace that meet spawn_connected thresholds but failed standard
  # classification. Uses permissive gradient/channel_width from the
  # spawn_connected config.
  if (!is.null(spawn_connected)) {
    sc_where <- sprintf(
      "s.gradient <= %s",
      .frs_sql_num(spawn_connected[["gradient_max"]]))

    cw_min <- spawn_connected[["channel_width_min"]]
    if (!is.null(cw_min) && cw_min > 0) {
      sc_where <- paste(sc_where, "AND", sprintf(
        "s.channel_width >= %s", .frs_sql_num(cw_min)))
    }

    # Edge type filter if present
    if (!is.null(spawn_connected[["edge_types"]])) {
      et_codes <- frs_edge_types(spawn_connected[["edge_types"]])
      sc_where <- paste(sc_where, "AND", sprintf(
        "s.edge_type IN (%s)", paste(et_codes, collapse = ", ")))
    }
    if (!is.null(spawn_connected[["edge_types_explicit"]])) {
      codes <- as.integer(spawn_connected[["edge_types_explicit"]])
      sc_where <- paste(sc_where, "AND", sprintf(
        "s.edge_type IN (%s)", paste(codes, collapse = ", ")))
    }

    .frs_db_execute(conn, sprintf(
      "UPDATE %s h SET spawning = TRUE
       FROM %s s
       WHERE %s
         AND h.species_code = %s
         AND h.accessible IS TRUE
         AND h.spawning IS FALSE
         AND s.linear_feature_id IN (SELECT linear_feature_id FROM %s)
         AND %s",
      habitat, table, key, sp_quoted, lfid_tbl, sc_where))
  }

  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", lfid_tbl))
  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", qual_tbl))

  if (verbose) {
    n_after <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE spawning)::int AS n FROM %s
       WHERE species_code = %s%s", habitat, sp_quoted, part))$n
    cat("  ", species, ": connected waterbody ",
        n_before, " -> ", n_after, "\n", sep = "")
  }
}
