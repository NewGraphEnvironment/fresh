#' Classify Habitat for Multiple Species
#'
#' Fish-habitat convenience wrapper. Classifies segments in a segmented
#' stream network for one or more species into a fixed output schema of
#' `accessible / spawning / rearing / lake_rearing / wetland_rearing`
#' booleans keyed by `species_code`. Produces long-format output: one
#' row per segment x species.
#'
#' For non-fish domains — thermal refugia, riparian connectivity,
#' sediment-transport models, any classification that doesn't fit the
#' fixed output schema above — compose [frs_classify()] directly on
#' your own output table. `frs_classify()` is pipeable, takes any
#' `label` column name, and has no assumptions about what's being
#' modelled.
#'
#' Requires a segmented streams table (from [frs_network_segment()])
#' with `id_segment`, gradient, channel width, and ltree columns, plus
#' a breaks table (`{streams_table}_breaks`) for accessibility checks.
#'
#' When a spawn or rear rule of any of `species` has a `near_river` pair
#' (its own mapping, or one it inherits from the thresholds CSV; see
#' [frs_habitat_predicates()]), classify first runs [frs_near_river()]
#' on `table` into `<to>_near_river`, one walk for every distinct
#' `(measure, threshold, distance_max)` the rules ask for under the size
#' models applied, and each rule reads its own pair's rows. Each pair
#' needs its measure's column on `table` (`mad_m3s`, `channel_width` or
#' `stream_order`) under either model; once a classified species has a
#' pair, that check runs for every group, `cw` included. Species with no
#' `params_fresh` row are not classified and walk nothing. The table is
#' kept after classify, so a caller can re-test the predicates against
#' it, and its walk sees only `table`: a river beyond the group's outlet
#' is not found.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#' @param table Character. Schema-qualified segmented streams table
#'   (from [frs_network_segment()]). `id_segment` must be unique within it:
#'   the habitat rows are keyed on it, and a repeated id would write two rows
#'   with one key. Where it carries `linear_feature_id`,
#'   `downstream_route_measure` and `upstream_route_measure`, both measures
#'   must be set on every row and no two rows may share all three, since
#'   later reads match a habitat row to its segment on them; a table that
#'   breaks either is refused before anything is written.
#' @param to Character. Schema-qualified output table for habitat
#'   classifications (e.g. `"fresh.streams_habitat"`). One row per segment
#'   and species: `id_segment`, `watershed_group_code`, `species_code` and the
#'   five flags, plus `linear_feature_id` and the segment's
#'   `downstream_route_measure` and `upstream_route_measure` when `table`
#'   carries them. A `to` that has the measures refuses a `table` that does
#'   not, and one that has `linear_feature_id` refuses a `table` without it,
#'   since the rows would have no parent segment. One written by an earlier release, without them, gains them: rows
#'   this call does not replace keep their flags, hold NULL measures, and are
#'   matched to no segment until their ground and species are classified
#'   again. The call that adds the columns gives their count in a message, or
#'   says that it could not take it.
#' @param species Character vector. Species codes to classify
#'   (e.g. `c("CO", "BT")`). A code given twice is classified once.
#' @param params Named list from [frs_params()]. Default reads from
#'   bundled CSV.
#' @param params_fresh Data frame from `parameters_fresh.csv`. Default
#'   reads from bundled CSV.
#' @param params_method Data frame with columns `watershed_group_code`
#'   and `model` (`"cw"` or `"mad"`), as in bcfishpass
#'   `parameters_habitat_method.csv`. Picks the habitat size model per
#'   watershed group: channel width (`cw`) or mean annual discharge
#'   (`mad`, which needs a `mad_m3s` column on `table`, as joined by
#'   [frs_network_segment()]). Watershed groups missing from it use
#'   `cw`. A table spanning groups on both models is classified per row
#'   on `watershed_group_code`. Default reads the bundled CSV (all
#'   `cw`). See [frs_habitat_predicates()] for how `mad` differs.
#'   Discharge coverage is incomplete: segments with NULL `mad_m3s` fail
#'   size thresholds in a `mad` group.
#' @param gate Logical. If `TRUE` (default), breaks restrict
#'   classification — segments upstream of a blocking break are marked
#'   inaccessible. If `FALSE`, all segments are classified regardless of
#'   breaks (raw habitat potential).
#' @param label_block Character vector. Labels that always block
#'   access. Default `"blocked"`. Gradient labels (`gradient_NNNN`,
#'   the canonical 4-digit basis-point format like `gradient_1500` for
#'   15%, or the legacy `gradient_N` like `gradient_15`) are always
#'   threshold-aware regardless of this parameter. Set to
#'   `c("blocked", "potential")` for conservative analysis.
#' @param barrier_overrides Character or `NULL`. Schema-qualified table
#'   of per-species barrier overrides (a "skip list") with columns
#'   `blue_line_key`, `downstream_route_measure`, `species_code`.
#'   Prepared by [link::lnk_barrier_overrides()] or equivalent. When
#'   provided and `gate = TRUE`, any blocking break whose position +
#'   species matches a row in this table is ignored during access
#'   gating — observations or habitat confirmations upstream have
#'   overridden the barrier for that species. Default `NULL` (no
#'   overrides; every blocking break restricts access).
#' @param wsg_code Character or `NULL`. The watershed group this call covers
#'   **in its entirety**. `NULL` (default) is the safe case and the one a
#'   custom AOI needs: only the ground `table` holds is replaced, so rows
#'   another job wrote for other ground in the same group survive. Pass a code
#'   only where the job segmented the whole group -- [frs_habitat()] does, via
#'   `.frs_partition_wsg()` -- and the call refuses a code that is not the one
#'   group `table` holds. Before 0.54.0 every group `table` mentioned was
#'   deleted whole, so a custom-AOI job removed rows it never put back
#'   (fresh#293).
#' @param overwrite Logical. If `TRUE`, replace this job's rows in the output
#'   table. Default `TRUE`. What "this job's rows" means depends on
#'   `wsg_code`: with `NULL` it is the ground `table` holds **and only the
#'   species this call classifies**, so a run for one species leaves another's
#'   rows alone; with a group code it is that whole watershed group, every
#'   species included, because a whole-group run is a wholesale replace and
#'   the repair path for a group whose rows an earlier release removed. The
#'   `<to>_near_river` table (below) is rebuilt for the same ground whatever
#'   `overwrite` says.
#'
#'   Two limits. A target written before 0.54.0 carries no
#'   `linear_feature_id`; the column is added, and the call then refuses while
#'   any row still holds NULL for it, because such a row is one no partition
#'   delete can address. Re-running each watershed group with `wsg_code` set
#'   backfills them one group at a time. And a species' rows that no later
#'   custom-AOI run classifies are not removed by one. They describe the
#'   segments of the run that wrote them: fresh reads such a row where a
#'   segment of `table` still has its parent and both measures, and leaves it
#'   alone otherwise. Its `id_segment` is from the older numbering, so a
#'   query of your own should join on `linear_feature_id` and both measures
#'   too.
#'
#'   `to` and `<to>_near_river` carry a unique index on
#'   `(linear_feature_id, id_segment)` plus `species_code` (or, on
#'   `<to>_near_river`, `measure`, `threshold` and `distance_max`), or on
#'   `(id_segment, watershed_group_code)` plus the same columns where `table`
#'   has no `linear_feature_id`. Where the rows carry the measures there is a
#'   second, on `(linear_feature_id, downstream_route_measure,
#'   upstream_route_measure)` plus the same columns. They are built on the
#'   first write to a table that has no unique index on other columns. So
#'   `overwrite = FALSE` over ground the table already holds raises a duplicate-key error and writes nothing (a row
#'   with NULL in a key column is not constrained), and a
#'   table that already holds duplicate keys is refused, with the query that
#'   lists them, before anything is deleted.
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
#' # Assumes fresh.streams built by frs_network_segment() with
#' # gradient barriers labeled "gradient_1500", "gradient_2000",
#' # "gradient_2500" (15%, 20%, 25% — see frs_network_segment()).
#'
#' # Classify CO, BT, ST — each gets species-specific accessibility.
#' # CO (15% access) is blocked by gradient_1500, gradient_2000,
#' # gradient_2500. BT (25% access) is only blocked by gradient_2500.
#' # Result: BT has ~2x the accessible habitat of CO on the same network.
#' frs_habitat_classify(conn,
#'   table = "fresh.streams",
#'   to = "fresh.streams_habitat",
#'   species = c("CO", "BT", "ST"))
#'
#' # Query results — one table, all species, no geometry. Group by the
#' # watershed group too: the table accumulates one job per group, so a
#' # total over the whole table is not one job's result.
#' DBI::dbGetQuery(conn, "
#'   SELECT watershed_group_code, species_code,
#'          count(*) FILTER (WHERE accessible) as accessible,
#'          count(*) FILTER (WHERE spawning) as spawning,
#'          count(*) FILTER (WHERE rearing) as rearing
#'   FROM fresh.streams_habitat
#'   GROUP BY watershed_group_code, species_code")
#'
#' # One group at a time, into the same shared table. `wsg_code` says the job
#' # covers that group in full, so the overwrite is the whole group — cheaper
#' # per group than the parent-segment overwrite a custom AOI needs, and the
#' # repair for a group an earlier release emptied.
#' frs_habitat_classify(conn,
#'   table = "working.streams_bulk",
#'   to = "fresh.streams_habitat",
#'   species = "CO",
#'   wsg_code = "BULK")
#'
#' # Join geometry back for mapping, on the parent segment and both route
#' # measures: the stretch of stream each row was written for. `id_segment` is
#' # at most unique WITHIN a watershed group, so joining on it alone
#' # multiplies rows by the number of groups sharing a value, and a species'
#' # rows from an earlier run can hold the id of another stretch (fresh#218,
#' # fresh#300).
#' DBI::dbExecute(conn, "
#'   CREATE OR REPLACE VIEW fresh.streams_co_vw AS
#'   SELECT s.*, h.accessible, h.spawning, h.rearing, h.lake_rearing, h.wetland_rearing
#'   FROM fresh.streams s
#'   JOIN fresh.streams_habitat h
#'     ON s.linear_feature_id = h.linear_feature_id
#'    AND s.downstream_route_measure = h.downstream_route_measure
#'    AND s.upstream_route_measure = h.upstream_route_measure
#'   WHERE h.species_code = 'CO'")
#'
#' # Re-running is safe — existing rows for these species are replaced.
#' # Run more WSGs later and both tables accumulate.
#'
#' DBI::dbDisconnect(conn)
#' }
frs_habitat_classify <- function(conn, table, to,
                                 species,
                                 params = NULL,
                                 params_fresh = NULL,
                                 params_method = NULL,
                                 gate = TRUE,
                                 label_block = "blocked",
                                 barrier_overrides = NULL,
                                 wsg_code = NULL,
                                 overwrite = TRUE,
                                 verbose = TRUE) {
  .frs_validate_identifier(table, "streams table")
  .frs_validate_identifier(to, "output table")
  stopifnot(is.character(species), length(species) > 0)
  # A repeated code would classify and write every row twice (fresh#322).
  species <- unique(species)
  stopifnot(is.logical(gate), length(gate) == 1)
  if (!is.null(barrier_overrides)) {
    .frs_validate_identifier(barrier_overrides, "barrier_overrides table")
  }

  breaks_tbl <- paste0(table, "_breaks")

  # Load parameters
  if (is.null(params)) {
    params <- frs_params(csv = system.file("extdata",
      "parameters_habitat_thresholds.csv", package = "fresh"))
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

  # Get WSG codes from streams table (for the habitat size model, and to
  # check wsg_code against the ground the job actually holds)
  wsg_codes <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT watershed_group_code FROM %s", table
  ))$watershed_group_code
  .frs_wsg_code_check(conn, table, wsg_code)

  # The species that classify, and their parameters. Derived once, here,
  # because three things need the set: the near_river pairs below, the delete
  # scope, and the classify loop. Two derivations of one set is the drift
  # .frs_persist_delete_key()'s roxygen warns about.
  species_params <- lapply(species, function(sp) {
    ps <- params[[sp]]
    fp <- params_fresh[params_fresh$species_code == sp, ]
    if (is.null(ps) || nrow(fp) == 0) return(NULL)
    list(
      species_code = sp,
      access_gradient = fp$access_gradient_max,
      spawn_gradient_max = ps$spawn_gradient_max,
      spawn_gradient_min = if (is.null(fp$spawn_gradient_min) ||
                               is.na(fp$spawn_gradient_min)) 0 else
        fp$spawn_gradient_min,
      params_sp = ps)
  })
  species_params <- Filter(Negate(is.null), species_params)
  sp_classify <- vapply(species_params, function(x) x$species_code,
                        character(1))

  # Habitat size model per WSG (cw / mad). Checked before any writes so
  # a mad group on a table without mad_m3s fails cleanly.
  models <- .frs_habitat_models(wsg_codes, params_method)
  # Column names from the table itself: information_schema lookups miss
  # mixed-case labels, temp tables and non-public search_path schemas.
  if (any(models == "mad") && !"mad_m3s" %in% names(DBI::dbGetQuery(conn,
      sprintf("SELECT * FROM %s LIMIT 0", table)))) {
    stop(sprintf(paste0(
      "params_method sets model = \"mad\" for %s but %s has no ",
      "mad_m3s column (join it with frs_col_join() or ",
      "frs_network_segment())"),
      paste(names(models)[models == "mad"], collapse = ", "), table),
      call. = FALSE)
  }

  # Predicates are built for the models applied: cw is the fallback for
  # groups missing from params_method and for an empty table, and is
  # skipped only when every group is on mad.
  pred_models <- if (length(models) > 0 && all(models == "mad")) {
    "mad"
  } else {
    c("cw", if (any(models == "mad")) "mad")
  }

  # near_river rules (#259) read a table of distances down to the nearest
  # river, measured on the column each pair names (#262). A pair is a
  # rule's own mapping or the one it inherits from the thresholds CSV
  # (#263), under each model applied. Pairs come only from species that
  # classify (a params_fresh row), so no walk is wasted, and the columns
  # are checked here, before any write.
  near_specs <- .frs_near_river_specs(params, sp_classify, pred_models)
  near_tbl <- if (nrow(near_specs) > 0) paste0(to, "_near_river")
  if (!is.null(near_tbl)) {
    # Every check the walk makes before it writes, here, before classify
    # writes: a stop inside frs_near_river() would come after the group's
    # habitat rows were deleted.
    .frs_near_river_check(conn, table, near_tbl,
      threshold = near_specs$threshold,
      distance_max = near_specs$distance_max, measure = near_specs$measure,
      wsg_code = wsg_code)
  }

  # The target's own pre-flight, after the near_river checks and before the
  # walk writes anything: create it, give it linear_feature_id when `table`
  # has one, choose the delete key, and refuse a target holding rows that key
  # can never address. Up here rather than beside the delete because the walk
  # writes <to>_near_river, so a legacy target refused down there would be
  # refused only after that write (fresh#293 review, O2).
  .frs_group_required(conn, table)
  # Registered before the call that adds the measures, since no later one will
  # know they are new.
  if (.frs_extent_older(conn, to)) {
    on.exit(.frs_extent_waiting(conn, to), add = TRUE)
  }
  tgt <- .frs_habitat_target(conn, table, to, wsg_code, overwrite)

  # Ensure input tables are indexed — critical when called directly
  # (bypassing frs_habitat which indexes during frs_network_segment)
  .frs_index_working(conn, table)
  if (gate) .frs_index_working(conn, breaks_tbl)

  # -- Distances down to the nearest river, for near_river rules -------------
  # Walked before `to` is touched: the walk reads only `table`, and a
  # failure inside it (anything Postgres refuses at run time, which no
  # check up front can list) then leaves the group's habitat rows as they
  # were rather than deleted (fresh#263 review).
  if (!is.null(near_tbl)) {
    frs_near_river(conn, table, near_tbl,
      threshold = near_specs$threshold,
      distance_max = near_specs$distance_max,
      measure = near_specs$measure, wsg_code = wsg_code, verbose = verbose)
  }

  # The delete is no longer here: it runs with the inserts, in one
  # transaction, after the accessibility tables are built (see below).

  # -- Pre-compute accessibility per unique threshold -------------------------
  # Species sharing the same access_gradient_max get identical accessibility.
  # Compute once per threshold, store in temp tables, reuse across species.
  access_thresholds <- sort(unique(vapply(species_params,
    function(x) x$access_gradient, numeric(1))))

  # Compute accessibility once per threshold (or skip if gate = FALSE)
  access_tables <- list()

  if (!gate) {
    # Ungated: all segments accessible — classify based on attributes alone
    acc_tbl <- paste0(table, "_acc_all")
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", acc_tbl))
    .frs_db_execute(conn, sprintf(
      "CREATE TABLE %s AS SELECT id_segment, TRUE AS accessible FROM %s",
      acc_tbl, table))
    .frs_db_execute(conn, sprintf("CREATE INDEX ON %s (id_segment)", acc_tbl))
    for (thr in access_thresholds) {
      access_tables[[as.character(thr)]] <- acc_tbl
    }
    if (verbose) cat("  Ungated: all segments accessible\n")
  } else {
    for (thr in access_thresholds) {
      t0 <- proc.time()
      thr_key <- as.character(thr)
      acc_tbl <- paste0(table, "_acc_", gsub("\\.", "", thr_key))

      label_filter <- .frs_access_label_filter(conn, breaks_tbl, thr,
                                                label_block)

      .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", acc_tbl))
      .frs_db_execute(conn, sprintf(
        "CREATE TABLE %s AS
         SELECT s.id_segment,
           NOT EXISTS (
             SELECT 1 FROM %s b
             WHERE (%s)
               AND b.blue_line_key = s.blue_line_key
               AND b.downstream_route_measure <= s.downstream_route_measure
           )
           AND NOT EXISTS (
             SELECT 1 FROM %s b
             WHERE (%s)
               AND b.blue_line_key != s.blue_line_key
               AND b.wscode_ltree IS NOT NULL
               AND fwa_upstream(b.wscode_ltree, b.localcode_ltree,
                                s.wscode_ltree, s.localcode_ltree)
           ) AS accessible
         FROM %s s",
        acc_tbl, breaks_tbl, label_filter, breaks_tbl, label_filter, table))

    .frs_db_execute(conn, sprintf("CREATE INDEX ON %s (id_segment)", acc_tbl))

    access_tables[[thr_key]] <- acc_tbl

    if (verbose) {
      n_acc <- DBI::dbGetQuery(conn, sprintf(
        "SELECT count(*) FILTER (WHERE accessible)::int AS n FROM %s",
        acc_tbl))$n
      cat("  Access ", thr * 100, "%%: ", n_acc, " accessible (",
          round((proc.time() - t0)["elapsed"], 1), "s)\n", sep = "")
    }
  }
  }  # end gate if/else

  # -- Overwrite this job's partition, then write it --------------------------
  # The delete and the inserts are one unit of work. Autocommitted separately,
  # anything that stops them in between -- a statement_timeout, a cancelled
  # query, a dropped connection -- leaves the partition deleted and not
  # written back, which is the loss this issue is about reached another way
  # (code-check-infra.md, "Two-statement DELETE/INSERT into a persist table is
  # not atomic"). NOT one statement: a data-modifying CTE runs every
  # sub-statement under one command id, so an insert's uniqueness check still
  # sees the rows the same statement's delete is removing (fresh#282,
  # measured). The CREATE, the ALTER and .frs_index_working() stay outside,
  # each its own transaction: CREATE INDEX takes SHARE on the shared target
  # and ALTER TABLE ACCESS EXCLUSIVE, both of which conflict with another
  # worker's open ROW EXCLUSIVE. There is no lock cycle, so this is blocking
  # rather than deadlock -- but holding the row lock for the whole species
  # loop makes the wait longer than 0.53.0's per-statement one, and under a
  # statement_timeout it surfaces as a cancelled statement
  # (code-check-infra.md, "Set statement_timeout + lock_timeout on long DB
  # ops"). Inside the transaction the DDL would be far worse: the lock would
  # then be held to commit. One case fresh does not control: a caller who
  # opened a transaction before calling us -- the `began == FALSE` branch
  # below -- has the CREATE, the ALTER and the indexes inside it, so those
  # locks are held to THEIR commit. That is the caller's choice to make, and
  # the alternative is refusing such a caller outright, which is what the
  # branch below exists to stop doing.
  #
  # dbBegin() refuses a nested transaction, and a caller who already has one
  # open has already made the pair atomic with respect to their commit, so
  # that one failure is not an error here. Only that one. A non-DBI connection
  # (the mock ones the unit tests use) has no transaction to begin.
  began <- FALSE
  if (inherits(conn, "DBIConnection")) {
    began <- tryCatch({
      DBI::dbBegin(conn)
      TRUE
    }, error = function(e) {
      # ignore.case, as the sibling in .frs_persist_streams() has: RPostgres
      # says "Nested transactions not supported." and a fixed match on the
      # lower-case singular never fires, so a caller already in a transaction
      # would have been refused outright.
      if (grepl("nested transaction", conditionMessage(e), ignore.case = TRUE)) {
        FALSE
      } else {
        stop(e)
      }
    })
  }
  if (began) {
    committed <- FALSE
    # Ahead of the count registered above, which an aborted transaction
    # would refuse.
    on.exit(if (!committed) try(DBI::dbRollback(conn), silent = TRUE),
            add = TRUE, after = FALSE)
  }

  # No species classifies, so the loop below writes nothing -- and a delete
  # that removes rows nothing replaces is the whole of fresh#293. An `if` with
  # no `else` would hand `extra_subset` a NULL here, which reads as "every
  # species" and would wipe the job's ground for all of them.
  if (overwrite && length(sp_classify) > 0) {
    # Only the ground this job will put back. The species predicate narrows a
    # subset delete to the species actually classified, which is what the
    # `overwrite` contract above promises; .frs_persist_delete_sql() drops it
    # from a whole-group delete, where a wholesale replace is both correct and
    # the repair path.
    .frs_db_execute(conn, .frs_persist_delete_sql(
      to, table, wsg_code, tgt$cols_to, tgt$cols_from,
      extra_subset = sprintf("species_code IN (%s)",
        paste(vapply(sp_classify, .frs_quote_string, character(1)),
              collapse = ", "))))
  }

  near_extent <- !is.null(near_tbl) && .frs_extent_pair(conn, near_tbl, table)

  # -- Classify each species using pre-computed accessibility -----------------
  for (sp_params in species_params) {
    t0 <- proc.time()
    sp <- sp_params$species_code
    thr_key <- as.character(sp_params$access_gradient)
    acc_tbl <- access_tables[[thr_key]]
    params_sp <- sp_params$params_sp

    # Build per-species SQL predicates (pure-R, no DB).
    # Returns list(spawn, rear, lake_rear, wetland_rear) ready to embed
    # in CASE WHEN ... THEN TRUE ELSE FALSE END.
    # Built for the models applied (pred_models, above).
    preds <- .frs_preds_by_model(
      list(cw = if ("cw" %in% pred_models) {
             frs_habitat_predicates(sp_params, model = "cw",
                                    near_river_table = near_tbl,
                                    near_river_lfid = tgt$lfid,
                                    near_river_extent = near_extent)
           },
           mad = if ("mad" %in% pred_models) {
             frs_habitat_predicates(sp_params, model = "mad",
                                    near_river_table = near_tbl,
                                    near_river_lfid = tgt$lfid,
                                    near_river_extent = near_extent)
           }),
      models)
    spawn_cond        <- preds$spawn
    rear_cond         <- preds$rear
    lake_rear_cond    <- preds$lake_rear
    wetland_rear_cond <- preds$wetland_rear

    # Barrier overrides: if a barrier_overrides table is provided,
    # recompute access for this species excluding overridden barriers.
    # The overrides table has (blue_line_key, downstream_route_measure,
    # species_code) — prepared by link via lnk_barrier_overrides().
    acc_tbl_sp <- acc_tbl  # default: use the shared threshold-based table
    if (gate && !is.null(barrier_overrides)) {
      sp_label_filter <- .frs_access_label_filter(
        conn, breaks_tbl, sp_params$access_gradient, label_block)
      acc_tbl_sp <- .frs_access_with_overrides(
        conn, table, breaks_tbl, barrier_overrides,
        sp_label_filter, sp, acc_tbl)
    }

    # INSERT joining pre-computed accessibility. Each row carries its own
    # segment's parent and measures, which later reads match on.
    cols_seg <- c(if (tgt$lfid) "linear_feature_id",
                  if (tgt$extent) .frs_extent_cols()[-1])
    sql <- sprintf(
      "INSERT INTO %s (id_segment, %swatershed_group_code, species_code, accessible, spawning, rearing, lake_rearing, wetland_rearing)
       SELECT
         s.id_segment,
         %s
         s.watershed_group_code,
         %s,
         a.accessible,
         CASE WHEN a.accessible AND (%s) THEN TRUE ELSE FALSE END,
         CASE WHEN a.accessible AND (%s) THEN TRUE ELSE FALSE END,
         CASE WHEN a.accessible AND (%s) THEN TRUE ELSE FALSE END,
         CASE WHEN a.accessible AND (%s) THEN TRUE ELSE FALSE END
       FROM %s s
       INNER JOIN %s a ON s.id_segment = a.id_segment",
      to,
      paste0(cols_seg, ", ", recycle0 = TRUE, collapse = ""),
      paste0("s.", cols_seg, ", ", recycle0 = TRUE, collapse = ""),
      .frs_quote_string(sp),
      spawn_cond, rear_cond, lake_rear_cond, wetland_rear_cond,
      table, acc_tbl_sp)

    .frs_db_execute(conn, sql)

    # Clean up per-species access table if observation override created one
    if (acc_tbl_sp != acc_tbl) {
      .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", acc_tbl_sp))
    }

    if (verbose) {
      elapsed <- round((proc.time() - t0)["elapsed"], 1)
      stats <- DBI::dbGetQuery(conn, sprintf(
        "SELECT count(*) FILTER (WHERE accessible)::int AS acc,
                count(*) FILTER (WHERE spawning)::int AS spn,
                count(*) FILTER (WHERE rearing)::int AS rr
         FROM %s WHERE species_code = %s%s",
        to, .frs_quote_string(sp), .frs_wsg_in(table, tgt$key)))
      cat("  ", sp, ": ", elapsed, "s (",
          stats$acc, " accessible, ",
          stats$spn, " spawning, ",
          stats$rr, " rearing)\n", sep = "")
    }
  }

  if (began) {
    DBI::dbCommit(conn)
    committed <- TRUE
  }

  # Clean up accessibility temp tables
  for (acc_tbl in access_tables) {
    .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", acc_tbl))
  }

  .frs_index_working(conn, to)

  invisible(conn)
}


#' Build SQL label filter for species-specific accessibility
#'
#' Determines which break labels block a species based on its access
#' gradient threshold. Gradient labels like `"gradient_1500"` (new
#' 4-digit basis-point format) or `"gradient_15"` (legacy) are parsed
#' to extract the threshold value. Labels >= the species' threshold
#' block that species. Non-gradient labels (e.g. `"blocked"`) always
#' block.
#'
#' @param conn DBI connection.
#' @param breaks_tbl Breaks table name.
#' @param access_gradient Numeric. Species access gradient max.
#' @return SQL predicate string for filtering breaks.
#' @noRd
.frs_access_label_filter <- function(conn, breaks_tbl, access_gradient,
                                     label_block = "blocked") {
  # Get distinct labels from breaks table
  labels <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT label FROM %s", breaks_tbl))$label

  # Determine which labels block this species
  # Patterns recognized:
  #   label_block — user-configured labels that always block
  #   "gradient_NNNN" — new format (4-digit basis points * 10).
  #     Parsed as N / 10000. Resolution 0.0001.
  #   "gradient_N"  — legacy format (integer percent, 1-3 digits).
  #     Parsed as N / 100. Backward compat for user-supplied labels
  #     like `frs_break_find(label = "gradient_15")`.
  # Everything else does not block
  blocking <- vapply(labels, function(lbl) {
    if (is.na(lbl)) return(FALSE)
    if (lbl %in% label_block) return(TRUE)
    # New format: gradient_NNNN
    m4 <- regmatches(lbl, regexec("^gradient_(\\d{4})$", lbl))[[1]]
    if (length(m4) == 2) {
      return(as.numeric(m4[2]) / 10000 >= access_gradient)
    }
    # Legacy format: gradient_N (1-3 digits)
    m_legacy <- regmatches(lbl, regexec("^gradient_(\\d{1,3})$", lbl))[[1]]
    if (length(m_legacy) == 2) {
      return(as.numeric(m_legacy[2]) / 100 >= access_gradient)
    }
    FALSE
  }, logical(1))

  labels_matched <- labels[blocking]

  if (length(labels_matched) == 0) {
    return("FALSE")  # nothing blocks — all accessible
  }

  quoted <- paste(vapply(labels_matched, .frs_quote_string, character(1)),
                  collapse = ", ")
  sprintf("b.label IN (%s)", quoted)
}


#' Recompute accessibility excluding overridden barriers
#'
#' For a species with entries in the `barrier_overrides` table, exclude
#' those barriers from the access computation. The overrides table has
#' `(blue_line_key, downstream_route_measure, species_code)` — prepared
#' by link via `lnk_barrier_overrides()`.
#'
#' @param conn DBI connection.
#' @param table Streams table.
#' @param breaks_tbl Breaks table.
#' @param barrier_overrides Overrides table name.
#' @param label_filter SQL predicate for blocking labels.
#' @param sp Species code.
#' @param base_acc_tbl The shared access table (for table naming).
#' @return Character. Name of the per-species access table.
#' @noRd
.frs_access_with_overrides <- function(conn, table, breaks_tbl,
                                       barrier_overrides, label_filter,
                                       sp, base_acc_tbl) {
  sp_quoted <- .frs_quote_string(sp)
  acc_tbl_sp <- sprintf("%s_ovr_%s", base_acc_tbl, tolower(sp))

  # Check if this species has any overrides
  n_ovr <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s WHERE species_code = %s",
    barrier_overrides, sp_quoted))$n

  if (n_ovr == 0) return(base_acc_tbl)

  .frs_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", acc_tbl_sp))
  .frs_db_execute(conn, sprintf(
    "CREATE TABLE %s AS
     SELECT s.id_segment,
       NOT EXISTS (
         SELECT 1 FROM %s b
         WHERE (%s)
           AND b.blue_line_key = s.blue_line_key
           AND b.downstream_route_measure <= s.downstream_route_measure
           AND NOT EXISTS (
             SELECT 1 FROM %s ovr
             WHERE ovr.blue_line_key = b.blue_line_key
               AND ovr.downstream_route_measure = b.downstream_route_measure
               AND ovr.species_code = %s
           )
       )
       AND NOT EXISTS (
         SELECT 1 FROM %s b
         WHERE (%s)
           AND b.blue_line_key != s.blue_line_key
           AND b.wscode_ltree IS NOT NULL
           AND fwa_upstream(b.wscode_ltree, b.localcode_ltree,
                            s.wscode_ltree, s.localcode_ltree)
           AND NOT EXISTS (
             SELECT 1 FROM %s ovr
             WHERE ovr.blue_line_key = b.blue_line_key
               AND ovr.downstream_route_measure = b.downstream_route_measure
               AND ovr.species_code = %s
           )
       ) AS accessible
     FROM %s s",
    acc_tbl_sp,
    breaks_tbl, label_filter, barrier_overrides, sp_quoted,
    breaks_tbl, label_filter, barrier_overrides, sp_quoted,
    table))

  .frs_db_execute(conn, sprintf("CREATE INDEX ON %s (id_segment)",
                                acc_tbl_sp))

  acc_tbl_sp
}
