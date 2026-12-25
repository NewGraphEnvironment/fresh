#' Load Habitat Model Parameter Sets
#'
#' Load species-specific habitat thresholds from a PostgreSQL table or a local
#' CSV file. Returns a list of parameter sets, one per species, ready for
#' iteration with [lapply()] or `purrr::walk()` over the `frs_break()` /
#' `frs_classify()` pipeline.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [frs_db_conn()]).
#'   Required when reading from a database table. Use `NULL` when reading
#'   from a CSV file.
#' @param table Character. Schema-qualified table name to read parameters from.
#'   Default `"bcfishpass.parameters_habitat_thresholds"`.
#' @param csv Character or `NULL`. Path to a local CSV file. When provided,
#'   `conn` and `table` are ignored.
#' @param rules_yaml Character or `NULL`. Path to a habitat rules YAML
#'   file. Default reads the bundled
#'   `inst/extdata/parameters_habitat_rules.yaml`. Pass `NULL` to skip
#'   rules entirely (every species falls through to the CSV ranges
#'   path used pre-0.12.0). When a rules file is loaded, each species
#'   listed in the file gets `$rules$spawn`, `$rules$rear`, and
#'   optionally `$rules$spawn_connected` attached
#'   to its params entry. Species not listed in the file fall through
#'   to the CSV ranges path. See the `parameters_habitat_rules.yaml`
#'   header for the rule format, and [frs_habitat_predicates()] for a
#'   rule's `near_river` condition.
#'
#' The ten `<stage>_river_*` columns (`spawn` and `rear`: `measure`,
#' `discharge_min`, `channel_width_min`, `stream_order_min`,
#' `distance_max`) give each stage the `near_river` pair its inheriting
#' rules take (see [frs_habitat_predicates()]). NA or absent means no
#' pair. A stage has a pair when `<stage>_river_distance_max` and the
#' threshold of its measure are set; under `model` (the default) both
#' `channel_width_min` and `discharge_min` must be. Half a pair, a value
#' not finite and above zero, or an unknown measure stops; an unknown
#' `*_river_*` column warns, since it would otherwise be ignored.
#'
#' @return A named list of parameter sets, keyed by species code. Each element
#'   is a list with threshold values, a `ranges` sub-list suitable for
#'   passing to `frs_classify()`, and a `near_river` sub-list (`spawn`,
#'   `rear`, each `NULL` or the stage's pair).
#'
#' @family parameters
#'
#' @export
#'
#' @examples
#' # Load species thresholds from bundled test data
#' params <- frs_params(csv = system.file("testdata", "test_params.csv",
#'   package = "fresh"))
#' names(params)
#'
#' # Coho spawning: gradient 0-5.5%, channel width 2m+, MAD 0.16-9999 m3/s
#' params$CO$ranges$spawn
#'
#' # Bull trout rearing: no gradient or MAD constraint, just channel width 1.5m+
#' params$BT$ranges$rear
#'
#' \dontrun{
#' conn <- frs_db_conn()
#'
#' # Default: bcfishpass parameter tables (11 species)
#' params <- frs_params(conn)
#'
#' # Drive the pipeline — one iteration per species
#' lapply(params, function(p) {
#'   message(p$species_code, ": gradient max = ", p$spawn_gradient_max)
#'   # frs_break(conn, ..., threshold = p$spawn_gradient_max)
#'   # frs_classify(conn, ..., ranges = p$ranges$spawn)
#' })
#'
#' DBI::dbDisconnect(conn)
#' }
frs_params <- function(conn = NULL,
                       table = "bcfishpass.parameters_habitat_thresholds",
                       csv = NULL,
                       rules_yaml = system.file(
                         "extdata", "parameters_habitat_rules.yaml",
                         package = "fresh")) {
  if (!is.null(csv)) {
    raw <- utils::read.csv(csv, stringsAsFactors = FALSE)
  } else {
    if (is.null(conn)) {
      stop("conn is required when csv is not provided", call. = FALSE)
    }
    .frs_validate_identifier(table, "table")
    raw <- DBI::dbGetQuery(conn, sprintf("SELECT * FROM %s", table))
  }

  if (nrow(raw) == 0) {
    stop("No parameter rows found", call. = FALSE)
  }
  if (!"species_code" %in% names(raw)) {
    stop("Table must have a 'species_code' column", call. = FALSE)
  }

  # A misspelt near_river column would be inert, so name it (#263).
  river_cols <- grep("_river_", names(raw), value = TRUE)
  river_bad <- setdiff(river_cols, .frs_near_river_csv_cols())
  if (length(river_bad) > 0) {
    warning(sprintf(paste0(
      "unknown near_river column%s ignored: %s. Known: %s"),
      if (length(river_bad) > 1) "s" else "",
      paste(river_bad, collapse = ", "),
      paste(.frs_near_river_csv_cols(), collapse = ", ")), call. = FALSE)
  }

  # Build a list keyed by species_code
  species_list <- split(raw, raw$species_code)
  params <- lapply(species_list, function(row) {
    row <- as.list(row)

    # Convert numeric fields (skip character columns like edge_types)
    char_fields <- c("species_code", "spawn_edge_types", "rear_edge_types",
                     "spawn_river_measure", "rear_river_measure")
    num_fields <- setdiff(names(row), char_fields)
    for (f in num_fields) {
      row[[f]] <- as.numeric(row[[f]])
    }

    # Build ranges sub-list for frs_classify()
    row$ranges <- .frs_build_ranges(row)
    # The near_river pair each stage's rules inherit (#263): a sibling of
    # ranges, which frs_classify() types as numeric length-2 ranges.
    row$near_river <- .frs_build_near_river(row)

    row
  })

  # Attach rules from YAML if provided. Rules are validated at parse
  # time so downstream code can trust the structure.
  if (!is.null(rules_yaml) && nzchar(rules_yaml)) {
    rules <- .frs_load_rules(rules_yaml)
    for (sp in names(rules)) {
      if (!is.null(params[[sp]])) {
        params[[sp]]$rules <- rules[[sp]]
      }
    }
  }

  params
}


#' Load and validate a habitat rules YAML file
#'
#' Reads a rules YAML, validates the structure, and returns a named
#' list keyed by species code with `$spawn` and `$rear` rule lists.
#'
#' @param path Character. Path to the YAML file.
#' @return Named list keyed by species code. Each entry has
#'   `$spawn` and `$rear` rule lists. Either may be missing or empty.
#' @noRd
.frs_load_rules <- function(path) {
  if (!file.exists(path)) {
    stop(sprintf("rules_yaml file not found: %s", path), call. = FALSE)
  }
  # Read the bytes as UTF-8 without re-encoding them (#267): read_yaml()
  # converts to the session's native encoding, and under LC_CTYPE=C a
  # non-ASCII byte (the bundled file's em-dash) stops readLines() there,
  # emptying or silently truncating the rules.
  raw <- yaml::yaml.load(readLines(path, encoding = "UTF-8", warn = FALSE),
                         error.label = path)
  if (length(raw) == 0) {
    return(list())
  }

  valid_predicates <- c("edge_types", "edge_types_explicit",
                        "waterbody_type", "lake_ha_min", "wetland_ha_min",
                        "in_waterbody", "area_only",
                        "thresholds", "gradient", "channel_width", "mad",
                        "channel_width_min_bypass", "near_river",
                        "requires_connected", "connected_distance_max")

  for (sp in names(raw)) {
    sp_block <- raw[[sp]]
    for (habitat in names(sp_block)) {
      if (!habitat %in% c("spawn", "rear", "spawn_connected")) {
        stop(sprintf(
          "rules YAML for species %s has unknown habitat block '%s' (expected 'spawn', 'rear', or 'spawn_connected')",
          sp, habitat), call. = FALSE)
      }
      if (habitat == "spawn_connected") {
        .frs_validate_spawn_connected(sp_block[[habitat]], sp)
        next
      }
      rule_list <- sp_block[[habitat]]
      if (is.null(rule_list) || length(rule_list) == 0) next
      for (i in seq_along(rule_list)) {
        rule <- rule_list[[i]]
        if (!is.list(rule)) {
          stop(sprintf(
            "rules YAML %s/%s rule %d is not a mapping",
            sp, habitat, i), call. = FALSE)
        }
        .frs_validate_rule(rule, sp, habitat, i, valid_predicates)
        # yaml reads mixed int/float sequences like [0.164, 9999] as a
        # list; store each range as a plain numeric vector for downstream
        # use (#222).
        for (field in c("mad", "gradient", "channel_width")) {
          if (!is.null(rule[[field]])) {
            raw[[sp]][[habitat]][[i]][[field]] <-
              as.numeric(unlist(rule[[field]]))
          }
        }
        # A mapping is stored as (measure, threshold, distance_max); a
        # `false` opt-out stays FALSE (#263).
        if (is.list(rule[["near_river"]])) {
          raw[[sp]][[habitat]][[i]][["near_river"]] <-
            .frs_near_river_normalize(rule[["near_river"]])
        }
      }
      if (habitat == "rear") .frs_validate_rear_connected(rule_list, sp)
      if (habitat == "spawn") .frs_validate_spawn_requires(rule_list, sp)
    }
  }

  raw
}


#' Validate requires_connected placement across a species' rear rules
#'
#' The lake / wetland bucket predicate and its connectivity filter both
#' read the FIRST rear rule of each waterbody type
#' (`.frs_find_waterbody_rule()`). `requires_connected` on a later rule of
#' the same type would be read by nothing, so it errors (fresh#240).
#'
#' @noRd
.frs_validate_rear_connected <- function(rule_list, sp) {
  for (wt in c("L", "W")) {
    idx <- which(vapply(rule_list,
      function(r) identical(r[["waterbody_type"]], wt), logical(1)))
    later <- idx[-1]
    for (i in later) {
      if (!is.null(rule_list[[i]][["requires_connected"]])) {
        stop(sprintf(
          paste0("rules YAML %s/rear rule %d: requires_connected must be on ",
                 "the first waterbody_type: %s rule (rule %d), which is the ",
                 "one the %s bucket reads"),
          sp, i, wt, idx[1],
          if (wt == "L") "lake_rearing" else "wetland_rearing"),
          call. = FALSE)
      }
    }
  }
  invisible(NULL)
}


#' Validate requires_connected across a species' spawn rules
#'
#' The spawning check in [frs_habitat_connect()] covers all of a species'
#' spawning, whichever rule classified it, and reads its target and distance
#' from the first spawn rule that has them. A later rule's different distance
#' would be read by nothing, whether the first rule states one or leaves it
#' out, so either errors (fresh#352). The target must be `rearing`: the
#' waterbody check never reads it, and spawning connected to spawning tests
#' nothing.
#'
#' @noRd
.frs_validate_spawn_requires <- function(rule_list, sp) {
  idx <- which(!vapply(rule_list,
    function(r) is.null(r[["requires_connected"]]), logical(1)))
  for (i in idx) {
    if (!identical(rule_list[[i]][["requires_connected"]], "rearing")) {
      stop(sprintf(paste0("rules YAML %s/spawn rule %d: on a spawn rule ",
                          "requires_connected must be 'rearing'"), sp, i),
           call. = FALSE)
    }
  }
  # NULL stays NULL, so a rule with no distance differs from one that has it.
  dist <- lapply(rule_list[idx], function(r) {
    d <- r[["connected_distance_max"]]
    if (is.null(d)) NULL else as.numeric(d)
  })
  for (k in seq_along(dist)[-1]) {
    if (!identical(dist[[1]], dist[[k]])) {
      show <- function(d) if (is.null(d)) "none" else format(d)
      stop(sprintf(paste0(
        "rules YAML %s/spawn rules %d and %d require connected rearing with ",
        "different connected_distance_max (%s and %s). One distance covers ",
        "all of a species' spawning: give every such rule the same one"),
        sp, idx[1], idx[k], show(dist[[1]]), show(dist[[k]])), call. = FALSE)
    }
  }
  invisible(NULL)
}


#' Validate a single rule entry
#'
#' Errors on unknown predicate keys, on a key given no value, on a `mad`,
#' `gradient` or `channel_width` range that is not a finite numeric
#' `[min, max]` pair with `min <= max`, on `lake_ha_min`
#' without `waterbody_type: L` or `wetland_ha_min` without
#' `waterbody_type: W`, on bad `waterbody_type`, or on a
#' non-logical `thresholds` field.
#'
#' @noRd
.frs_validate_rule <- function(rule, sp, habitat, idx, valid_predicates) {
  keys <- names(rule)

  unknown <- setdiff(keys, valid_predicates)
  if (length(unknown) > 0) {
    stop(sprintf(
      "rules YAML %s/%s rule %d has unknown predicates: %s. Valid: %s",
      sp, habitat, idx,
      paste(unknown, collapse = ", "),
      paste(valid_predicates, collapse = ", ")), call. = FALSE)
  }

  # Use [[ ]] not $ to avoid partial matching (e.g. rule$lake matching
  # rule$lake_ha_min by prefix).
  # Key presence, not !is.null(): an empty `mad:` parses to NULL and must
  # error rather than silently mean "no MAD filter". gradient and
  # channel_width get the same check (#222): a reversed or non-finite
  # range compiles to a BETWEEN that matches nothing.
  for (field in intersect(c("mad", "gradient", "channel_width"), keys)) {
    .frs_validate_rule_range(rule[[field]], field, sp, habitat, idx)
  }

  # Every other key: an empty value (`key:`) parses to NULL, which the
  # checks below read as "absent" -- refuse it rather than drop the
  # predicate (#222). The keys skipped here refuse NULL with their own
  # messages: the ranges above, the area floors and near_river below.
  own_null <- c("mad", "gradient", "channel_width", "lake_ha_min",
                "wetland_ha_min", "near_river")
  empty <- keys[vapply(keys, function(k) is.null(rule[[k]]), logical(1)) &
                  !keys %in% own_null]
  if (length(empty) > 0) {
    stop(sprintf(
      "rules YAML %s/%s rule %d has no value for: %s",
      sp, habitat, idx, paste(empty, collapse = ", ")), call. = FALSE)
  }

  if (!is.null(rule[["waterbody_type"]])) {
    wt <- rule[["waterbody_type"]]
    if (!is.character(wt) || length(wt) != 1 ||
        !wt %in% c("L", "R", "W")) {
      stop(sprintf(
        "rules YAML %s/%s rule %d waterbody_type must be one of L, R, W (got: %s)",
        sp, habitat, idx, paste(wt, collapse = ", ")), call. = FALSE)
    }
  }

  if ("lake_ha_min" %in% keys) {
    if (is.null(rule[["waterbody_type"]]) ||
        rule[["waterbody_type"]] != "L") {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d uses lake_ha_min without ",
               "waterbody_type: L"),
        sp, habitat, idx), call. = FALSE)
    }
    # Key presence above, and NA / NaN here: an empty, null or missing
    # floor would mean "no floor" downstream (.frs_rule_ha_min), so reject
    # it rather than silently widen the polygon set (fresh#237).
    if (!is.numeric(rule[["lake_ha_min"]]) ||
        length(rule[["lake_ha_min"]]) != 1 || is.na(rule[["lake_ha_min"]])) {
      stop(sprintf(
        "rules YAML %s/%s rule %d lake_ha_min must be a non-missing numeric scalar",
        sp, habitat, idx), call. = FALSE)
    }
  }

  if ("wetland_ha_min" %in% keys) {
    if (is.null(rule[["waterbody_type"]]) ||
        rule[["waterbody_type"]] != "W") {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d uses wetland_ha_min without ",
               "waterbody_type: W"),
        sp, habitat, idx), call. = FALSE)
    }
    # Key presence above, and NA / NaN here: an empty, null or missing
    # floor would mean "no floor" downstream (.frs_rule_ha_min), so reject
    # it rather than silently widen the polygon set (fresh#237).
    if (!is.numeric(rule[["wetland_ha_min"]]) ||
        length(rule[["wetland_ha_min"]]) != 1 || is.na(rule[["wetland_ha_min"]])) {
      stop(sprintf(
        "rules YAML %s/%s rule %d wetland_ha_min must be a non-missing numeric scalar",
        sp, habitat, idx), call. = FALSE)
    }
  }

  if (!is.null(rule[["area_only"]])) {
    ao <- rule[["area_only"]]
    if (!is.logical(ao) || length(ao) != 1L || is.na(ao)) {
      stop(sprintf(
        "rules YAML %s/%s rule %d area_only must be a single TRUE or FALSE",
        sp, habitat, idx), call. = FALSE)
    }
    # area_only is only meaningful on bucket-flag rules (waterbody_type: L
    # or W). On any other rule it has no effect — flag it as a config
    # error so the author notices.
    if (isTRUE(ao)) {
      wt <- rule[["waterbody_type"]]
      if (is.null(wt) || !wt %in% c("L", "W")) {
        stop(sprintf(
          paste0("rules YAML %s/%s rule %d uses area_only: true ",
                 "without waterbody_type: L or W (no bucket flag to ",
                 "drive)"),
          sp, habitat, idx), call. = FALSE)
      }
    }
  }

  if (!is.null(rule[["thresholds"]])) {
    if (!is.logical(rule[["thresholds"]]) ||
        length(rule[["thresholds"]]) != 1) {
      stop(sprintf(
        "rules YAML %s/%s rule %d thresholds must be a logical scalar",
        sp, habitat, idx), call. = FALSE)
    }
  }

  if (!is.null(rule[["edge_types_explicit"]])) {
    et <- rule[["edge_types_explicit"]]
    # Allow integer or numeric (yaml parses 1050 as int, 1050.0 as num)
    if (!is.numeric(et) && !is.integer(et)) {
      stop(sprintf(
        "rules YAML %s/%s rule %d edge_types_explicit must be a list of integers",
        sp, habitat, idx), call. = FALSE)
    }
    if (any(is.na(et)) || any(et != as.integer(et))) {
      stop(sprintf(
        "rules YAML %s/%s rule %d edge_types_explicit values must be integers (got: %s)",
        sp, habitat, idx, paste(et, collapse = ", ")), call. = FALSE)
    }
  }

  if (!is.null(rule[["edge_types"]])) {
    et <- rule[["edge_types"]]
    if (!is.character(et)) {
      stop(sprintf(
        "rules YAML %s/%s rule %d edge_types must be a list of category names",
        sp, habitat, idx), call. = FALSE)
    }
  }

  if (!is.null(rule[["requires_connected"]])) {
    rc <- rule[["requires_connected"]]
    if (!is.character(rc) || length(rc) != 1 ||
        !rc %in% c("spawning", "rearing")) {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d requires_connected must be ",
               "'spawning' or 'rearing'"),
        sp, habitat, idx), call. = FALSE)
    }
  }

  if (!is.null(rule[["connected_distance_max"]])) {
    cdm <- rule[["connected_distance_max"]]
    if (!is.numeric(cdm) || length(cdm) != 1) {
      stop(sprintf(
        "rules YAML %s/%s rule %d connected_distance_max must be a numeric scalar",
        sp, habitat, idx), call. = FALSE)
    }
    if (is.null(rule[["requires_connected"]])) {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d has connected_distance_max without ",
               "requires_connected"),
        sp, habitat, idx), call. = FALSE)
    }
  }

  # On a rear rule, requires_connected keeps a lake / wetland bucket only
  # where it connects to same-species spawning (fresh#240). Nothing reads
  # it on any other rear rule, and an uncapped search is unstated biology,
  # so the distance is required.
  if (habitat == "rear" && !is.null(rule[["requires_connected"]])) {
    wt <- rule[["waterbody_type"]]
    if (is.null(wt) || !wt %in% c("L", "W")) {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d uses requires_connected without ",
               "waterbody_type: L or W"),
        sp, habitat, idx), call. = FALSE)
    }
    if (!identical(rule[["requires_connected"]], "spawning")) {
      stop(sprintf(
        "rules YAML %s/%s rule %d: on a rear rule requires_connected must be 'spawning'",
        sp, habitat, idx), call. = FALSE)
    }
    cdm <- rule[["connected_distance_max"]]
    if (is.null(cdm) || !is.finite(cdm) || cdm <= 0) {
      stop(sprintf(
        paste0("rules YAML %s/%s rule %d: on a rear rule ",
               "connected_distance_max must be a finite number > 0"),
        sp, habitat, idx), call. = FALSE)
    }
  }

  # channel_width_min_bypass: passthrough field consumed by
  # frs_order_child() after classification. Not used by the rule engine
  # itself — only validated for shape so a malformed YAML fails fast
  # before classify runs.
  if (!is.null(rule[["channel_width_min_bypass"]])) {
    bypass <- rule[["channel_width_min_bypass"]]
    if (!is.list(bypass) || is.null(names(bypass))) {
      stop(sprintf(
        "rules YAML %s/%s rule %d channel_width_min_bypass must be a named mapping",
        sp, habitat, idx), call. = FALSE)
    }
    bypass_keys <- c("stream_order_min", "stream_order_max",
                     "stream_order_parent_min", "distance_max",
                     "width_known_below_min")
    unknown_b <- setdiff(names(bypass), bypass_keys)
    if (length(unknown_b) > 0) {
      stop(sprintf(
        "rules YAML %s/%s rule %d channel_width_min_bypass has unknown keys: %s. Valid: %s",
        sp, habitat, idx,
        paste(unknown_b, collapse = ", "),
        paste(bypass_keys, collapse = ", ")), call. = FALSE)
    }
    # An empty sub-key reads as absent below: refuse it, as a rule key is
    # refused (#222).
    empty_b <- names(bypass)[vapply(bypass, is.null, logical(1))]
    if (length(empty_b) > 0) {
      stop(sprintf(
        "rules YAML %s/%s rule %d channel_width_min_bypass has no value for: %s",
        sp, habitat, idx, paste(empty_b, collapse = ", ")), call. = FALSE)
    }
    # All three integer keys must be positive integer scalars when present.
    for (k in c("stream_order_min", "stream_order_max", "stream_order_parent_min")) {
      v <- bypass[[k]]
      if (is.null(v)) next
      if (!is.numeric(v) || length(v) != 1L || is.na(v) ||
          v != as.integer(v) || v < 1L) {
        stop(sprintf(
          "rules YAML %s/%s rule %d channel_width_min_bypass$%s must be a positive integer scalar",
          sp, habitat, idx, k), call. = FALSE)
      }
    }
    # width_known_below_min: TRUE asks the caller to admit only lines
    # whose width is known and at most the rule's width minimum, inside the
    # rule's gradient maximum (bcfishpass's exception; frs_order_child()'s
    # channel_width_max and gradient_max).
    v <- bypass[["width_known_below_min"]]
    if (!is.null(v) && !(is.logical(v) && length(v) == 1L && !is.na(v))) {
      stop(sprintf(
        "rules YAML %s/%s rule %d channel_width_min_bypass$width_known_below_min must be TRUE or FALSE",
        sp, habitat, idx), call. = FALSE)
    }
    # distance_max is a positive numeric scalar (metres along route).
    if (!is.null(bypass[["distance_max"]])) {
      v <- bypass[["distance_max"]]
      if (!is.numeric(v) || length(v) != 1L || is.na(v) || v <= 0) {
        stop(sprintf(
          "rules YAML %s/%s rule %d channel_width_min_bypass$distance_max must be a positive numeric scalar",
          sp, habitat, idx), call. = FALSE)
      }
    }
  }

  # near_river: admit a segment that fails its size test when a river of
  # at least discharge_min lies within distance_max downstream (#259).
  # Key presence, not !is.null(): an empty `near_river:` must error.
  if ("near_river" %in% keys) {
    .frs_validate_near_river(rule, sp, habitat, idx)
  }
}


#' Validate a rule's `[min, max]` range field
#'
#' `mad`, `gradient` and `channel_width` are each a finite numeric
#' `[min, max]` with `min <= max`. Each element is checked on its own:
#' `unlist()` would coerce `list(TRUE, 5)` to `c(1, 5)` and flatten a
#' nested `[[0.1, 0.2], 5]` to `c(0.1, 0.2, 5)`. A mixed int/float
#' sequence, which yaml reads as a list, passes; the loader stores it as a
#' numeric vector.
#'
#' @noRd
.frs_validate_rule_range <- function(val, field, sp, habitat, idx) {
  all_num <- all(vapply(as.list(val),
                        function(x) is.numeric(x) && length(x) == 1L,
                        logical(1)))
  v <- unlist(val)
  if (is.null(val) || !all_num || !is.numeric(v) || length(v) != 2L ||
      !all(is.finite(v)) || v[1] > v[2]) {
    stop(sprintf(
      "rules YAML %s/%s rule %d %s must be a finite numeric [min, max] with min <= max (got: %s)",
      sp, habitat, idx, field, paste(v, collapse = ", ")), call. = FALSE)
  }
  invisible(NULL)
}


#' Validate a rule's near_river mapping
#'
#' A rule's `near_river` is either a named mapping with `distance_max`
#' (m) and exactly one size key, `discharge_min` (m3/s),
#' `channel_width_min` (m) or `stream_order_min` (an order), each a
#' finite numeric scalar above zero; or `false`, which opts the rule out
#' of a pair it would inherit from the thresholds CSV (#263). Both are
#' refused on a lake or wetland rule, whose lines route through a polygon
#' and carry no size test to relax or inherit. `true` is refused.
#'
#' @noRd
.frs_validate_near_river <- function(rule, sp, habitat, idx) {
  nr <- rule[["near_river"]]
  where <- sprintf("rules YAML %s/%s rule %d near_river", sp, habitat, idx)
  wt <- rule[["waterbody_type"]]
  on_lw <- !is.null(wt) && wt %in% c("L", "W")
  if (isFALSE(nr)) {
    if (on_lw) {
      stop(sprintf(paste0(
        "%s: false is not allowed on a waterbody_type: %s rule, which ",
        "inherits no near_river pair to opt out of"), where, wt),
        call. = FALSE)
    }
    return(invisible(NULL))
  }
  if (isTRUE(nr)) {
    stop(sprintf(paste0(
      "%s: true is not a value. Give a mapping, or false to opt out of ",
      "the pair the rule inherits from the thresholds CSV"), where),
      call. = FALSE)
  }
  size_keys <- names(.frs_near_river_keys())
  if (!is.list(nr) || is.null(names(nr)) || any(!nzchar(names(nr)))) {
    stop(sprintf(paste0(
      "%s must be a named mapping with distance_max and one of %s, ",
      "or false"), where, paste(size_keys, collapse = ", ")), call. = FALSE)
  }
  nr_keys <- c(size_keys, "distance_max")
  unknown <- setdiff(names(nr), nr_keys)
  if (length(unknown) > 0) {
    stop(sprintf("%s has unknown keys: %s. Valid: %s", where,
                 paste(unknown, collapse = ", "),
                 paste(nr_keys, collapse = ", ")), call. = FALSE)
  }
  if (!"distance_max" %in% names(nr)) {
    stop(sprintf("%s is missing: distance_max", where), call. = FALSE)
  }
  n_size <- sum(size_keys %in% names(nr))
  if (n_size != 1L) {
    stop(sprintf("%s needs exactly one of %s, got %d", where,
                 paste(size_keys, collapse = ", "), n_size), call. = FALSE)
  }
  for (k in intersect(nr_keys, names(nr))) {
    v <- nr[[k]]
    if (!is.numeric(v) || length(v) != 1L || !is.finite(v) || v <= 0) {
      stop(sprintf("%s$%s must be a finite number above zero", where, k),
           call. = FALSE)
    }
  }
  if (on_lw) {
    stop(sprintf(paste0(
      "%s is not allowed on a waterbody_type: %s rule, which has no ",
      "size test to relax"), where, wt), call. = FALSE)
  }
  invisible(NULL)
}


#' The size key of each near_river measure
#'
#' @return Named character vector, rule key = measure.
#' @noRd
.frs_near_river_keys <- function() {
  c(discharge_min = "discharge", channel_width_min = "channel_width",
    stream_order_min = "stream_order")
}


#' A near_river mapping as (measure, threshold, distance_max)
#'
#' Accepts the rule-key form (`discharge_min` / `channel_width_min` /
#' `stream_order_min` with `distance_max`) or the stored form (`measure`,
#' `threshold`, `distance_max`) and returns the stored form with numeric
#' values. `NULL` and `FALSE` pass through.
#'
#' @noRd
.frs_near_river_normalize <- function(nr) {
  if (is.null(nr) || isFALSE(nr)) return(nr)
  if (!is.null(nr[["measure"]])) {
    return(list(measure = as.character(nr[["measure"]]),
                threshold = as.numeric(nr[["threshold"]]),
                distance_max = as.numeric(nr[["distance_max"]])))
  }
  keys <- .frs_near_river_keys()
  k <- intersect(names(keys), names(nr))
  stopifnot(length(k) == 1L)
  list(measure = keys[[k]], threshold = as.numeric(nr[[k]]),
       distance_max = as.numeric(nr[["distance_max"]]))
}


#' Validate a spawn_connected configuration block
#'
#' Unlike spawn/rear (which are lists of rules), spawn_connected is a
#' single configuration block with fixed keys. Errors on unknown keys,
#' missing required keys, or invalid values.
#'
#' @param block Named list from the YAML.
#' @param sp Character. Species code (for error messages).
#' @noRd
.frs_validate_spawn_connected <- function(block, sp) {
  if (!is.list(block) || is.null(names(block))) {
    stop(sprintf(
      "rules YAML %s/spawn_connected must be a named mapping",
      sp), call. = FALSE)
  }

  valid_keys <- c("direction", "waterbody_type", "gradient_max",
                   "channel_width_min", "distance_max", "bridge_gradient",
                   "edge_types", "edge_types_explicit", "lake_adjacent")
  unknown <- setdiff(names(block), valid_keys)
  if (length(unknown) > 0) {
    stop(sprintf(
      "rules YAML %s/spawn_connected has unknown keys: %s. Valid: %s",
      sp, paste(unknown, collapse = ", "),
      paste(valid_keys, collapse = ", ")), call. = FALSE)
  }

  # Required keys
  required <- c("direction", "waterbody_type", "gradient_max",
                 "distance_max", "bridge_gradient")
  missing_keys <- setdiff(required, names(block))
  if (length(missing_keys) > 0) {
    stop(sprintf(
      "rules YAML %s/spawn_connected missing required keys: %s",
      sp, paste(missing_keys, collapse = ", ")), call. = FALSE)
  }

  if (!block[["direction"]] %in% c("upstream", "downstream", "both")) {
    stop(sprintf(
      "rules YAML %s/spawn_connected direction must be 'upstream', 'downstream', or 'both'",
      sp), call. = FALSE)
  }

  if (!block[["waterbody_type"]] %in% c("L", "R", "W")) {
    stop(sprintf(
      "rules YAML %s/spawn_connected waterbody_type must be L, R, or W",
      sp), call. = FALSE)
  }

  for (key in c("gradient_max", "distance_max", "bridge_gradient")) {
    val <- block[[key]]
    if (!is.numeric(val) || length(val) != 1) {
      stop(sprintf(
        "rules YAML %s/spawn_connected %s must be a numeric scalar",
        sp, key), call. = FALSE)
    }
  }

  if (!is.null(block[["channel_width_min"]])) {
    val <- block[["channel_width_min"]]
    if (!is.numeric(val) || length(val) != 1) {
      stop(sprintf(
        "rules YAML %s/spawn_connected channel_width_min must be a numeric scalar",
        sp), call. = FALSE)
    }
  }

  if (!is.null(block[["lake_adjacent"]])) {
    val <- block[["lake_adjacent"]]
    if (!is.logical(val) || length(val) != 1 || is.na(val)) {
      stop(sprintf(
        "rules YAML %s/spawn_connected lake_adjacent must be a logical scalar (yes/no)",
        sp), call. = FALSE)
    }
  }
}


#' Build ranges list from a parameter row
#'
#' Extracts spawn and rear threshold ranges from a flat parameter list into
#' the `list(column = c(min, max))` format expected by `frs_classify()`.
#'
#' @param row A list with threshold fields (e.g. `spawn_gradient_max`,
#'   `spawn_channel_width_min`, etc.).
#' @return A list with `spawn` and `rear` elements, each a named list of
#'   `c(min, max)` ranges. NULL thresholds are excluded.
#' @noRd
.frs_build_ranges <- function(row) {
  build_range <- function(prefix) {
    ranges <- list()

    gradient_max <- row[[paste0(prefix, "_gradient_max")]]
    if (!is.null(gradient_max) && !is.na(gradient_max)) {
      ranges$gradient <- c(0, gradient_max)
    }

    cw_min <- row[[paste0(prefix, "_channel_width_min")]]
    cw_max <- row[[paste0(prefix, "_channel_width_max")]]
    if (!is.null(cw_min) && !is.na(cw_min)) {
      max_val <- if (!is.null(cw_max) && !is.na(cw_max)) cw_max else Inf
      ranges$channel_width <- c(cw_min, max_val)
    }

    mad_min <- row[[paste0(prefix, "_mad_min")]]
    mad_max <- row[[paste0(prefix, "_mad_max")]]
    if (!is.null(mad_min) && !is.na(mad_min)) {
      max_val <- if (!is.null(mad_max) && !is.na(mad_max)) mad_max else Inf
      ranges$mad_m3s <- c(mad_min, max_val)
    }

    lake_min <- row[[paste0(prefix, "_lake_ha_min")]]
    if (!is.null(lake_min) && !is.na(lake_min)) {
      ranges$lake_ha <- c(lake_min, Inf)
    }

    if (length(ranges) == 0) return(NULL)
    ranges
  }

  list(
    spawn = build_range("spawn"),
    rear = build_range("rear")
  )
}


#' The near_river thresholds columns, per stage
#'
#' @return Character vector of the ten column names.
#' @noRd
.frs_near_river_csv_cols <- function() {
  as.vector(outer(c("spawn", "rear"), c("measure", "discharge_min",
    "channel_width_min", "stream_order_min", "distance_max"),
    function(stage, k) paste0(stage, "_river_", k)))
}


#' Build the near_river pair each stage inherits from a thresholds row
#'
#' Reads `<stage>_river_measure` (`discharge`, `channel_width`,
#' `stream_order` or `model`; NA or absent is `model`), the three
#' `<stage>_river_<measure>_min` columns and `<stage>_river_distance_max`.
#' A stage has a pair when `distance_max` is set and so is the `_min` of
#' its measure; under `model` both `channel_width_min` (read under `cw`)
#' and `discharge_min` (read under `mad`) must be set, so neither model
#' is left without one. A `_min` with no `distance_max`, a `distance_max`
#' with no usable `_min`, a value not finite and above zero, or an
#' unknown measure stops, naming the species and stage. All three `_min`
#' columns may be set at once (a ladder compares measures on one CSV);
#' the measure picks.
#'
#' @param row One species' thresholds row as a list, numerics converted.
#' @return A list with `spawn` and `rear`, each `NULL` or a list of
#'   `measure`, `discharge_min`, `channel_width_min`, `stream_order_min`
#'   (each `NULL` when not set) and `distance_max`.
#' @noRd
.frs_build_near_river <- function(row) {
  sp <- row[["species_code"]]
  measures <- c("discharge", "channel_width", "stream_order", "model")
  one <- function(stage) {
    col <- function(k) paste0(stage, "_river_", k)
    # Unset is NULL, NA, or a blank cell: read.csv() reads an empty field
    # of a character column as "", which must not read as a measure.
    get <- function(k) {
      v <- row[[col(k)]]
      if (is.null(v) || length(v) == 0 || is.na(v[1]) ||
          !nzchar(trimws(as.character(v[1])))) NULL else v[1]
    }
    measure <- get("measure")
    measure <- if (is.null(measure)) "model" else trimws(as.character(measure))
    if (!measure %in% measures) {
      stop(sprintf("%s %s: %s must be one of %s, got '%s'", sp, stage,
                   col("measure"), paste(measures, collapse = ", "), measure),
           call. = FALSE)
    }
    vals <- list(discharge_min = get("discharge_min"),
                 channel_width_min = get("channel_width_min"),
                 stream_order_min = get("stream_order_min"),
                 distance_max = get("distance_max"))
    for (k in names(vals)) {
      v <- vals[[k]]
      if (!is.null(v) && (!is.finite(v) || v <= 0)) {
        stop(sprintf("%s %s: %s must be a finite number above zero, got %s",
                     sp, stage, col(k), v), call. = FALSE)
      }
    }
    mins <- vals[c("discharge_min", "channel_width_min", "stream_order_min")]
    set <- names(mins)[!vapply(mins, is.null, logical(1))]
    if (is.null(vals$distance_max)) {
      if (length(set) > 0) {
        stop(sprintf("%s %s: %s is set but %s is not", sp, stage,
                     paste(col(set), collapse = ", "), col("distance_max")),
             call. = FALSE)
      }
      return(NULL)
    }
    need <- if (measure == "model") {
      c("channel_width_min", "discharge_min")
    } else {
      paste0(measure, "_min")
    }
    lacking <- setdiff(need, set)
    if (length(lacking) > 0) {
      stop(sprintf("%s %s: %s is set and %s is '%s', which needs %s",
                   sp, stage, col("distance_max"), col("measure"), measure,
                   paste(col(lacking), collapse = " and ")), call. = FALSE)
    }
    c(list(measure = measure), vals)
  }
  list(spawn = one("spawn"), rear = one("rear"))
}


#' A stage's inherited near_river pair, resolved for one size model
#'
#' `model` resolves to channel width under `cw` and discharge under
#' `mad`, as the size test does.
#'
#' @param stage_nr One stage of `.frs_build_near_river()`, or `NULL`.
#' @param model `"cw"` or `"mad"`.
#' @return `NULL`, or a stored-form mapping (`measure`, `threshold`,
#'   `distance_max`).
#' @noRd
.frs_near_river_resolve <- function(stage_nr, model) {
  if (is.null(stage_nr)) return(NULL)
  m <- stage_nr[["measure"]]
  if (identical(m, "model")) {
    m <- if (identical(model, "mad")) "discharge" else "channel_width"
  }
  list(measure = m, threshold = stage_nr[[paste0(m, "_min")]],
       distance_max = stage_nr[["distance_max"]])
}
