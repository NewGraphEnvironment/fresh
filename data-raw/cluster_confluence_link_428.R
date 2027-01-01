#!/usr/bin/env Rscript
# Does trying the parent stream only where the watershed code has more than one
# label (fresh#428) change what link builds?
#
#   Rscript data-raw/cluster_confluence_link_428.R link <link checkout> \
#     <lib with fresh main> <lib with the branch> <watershed group> \
#     <link config> [out_dir]
#   Rscript data-raw/cluster_confluence_link_428.R rivers [out_dir]
#
# `link` runs link's own steps once with fresh `main`, from setup to classify,
# in a schema this script creates. Its connectivity step,
# lnk_pipeline_connect(), then runs on two copies of those tables, one per
# fresh, each in an R process of its own, so a difference can only come from
# that step. Two files, <group>_<config>_*.csv:
#   reach    per species that clusters rearing, on the classified habitat: the
#            clusters whose lowest segment has a one-label code and starts under
#            the confluence distance; of those, how many today's parent step
#            answers TRUE for, and how many of these the first call does not.
#            The last is the most clusters the guard can remove
#   compare  every habitat row of the two copies on (id_segment, species_code):
#            rows, rows in one copy alone, rows that differ per flag column,
#            the `rearing` changes outside the clusters `reach` names, and the
#            `rearing` flags the step takes away with fresh `main`
# It stops when a row is in one copy alone, when a `rearing` flag changes outside
# those clusters, or when another flag changes for a species with no `rearing`
# change.
#
# `rivers` looks, in the seven groups where another river's code sorts above a
# one-label code at a mouth, for stream lines of two rivers within 1 m of each
# other, the distance frs_cluster() joins segments at. There one cluster could
# touch both, and only its lowest segment is tested. Two rivers are two first
# labels, so two rivers of one coast prefix read as one (fresh#438 is theirs).
# Writes rivers.csv, with the pairs on one first label beside them, which shows
# that the search finds pairs, and rivers_pairs.csv, each pair of two rivers with
# how many segments the group has of each.
#
# Connects through PG*. Creates three schemas, zz428_<config>_<pid> and the same
# with _a and _b, and drops them at the end or on an error; names no other. A
# signal (a timeout's SIGTERM) ends R before it can drop them, so run it where
# nothing will, and drop leftovers no running script owns:
#   SELECT nspname FROM pg_namespace WHERE nspname ~ '^zz428_';

args <- commandArgs(trailingOnly = TRUE)
mode <- args[1]
stopifnot(mode %in% c("link", "rivers", "build", "connect"))

db <- function() {
  conn <- DBI::dbConnect(RPostgres::Postgres())
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  DBI::dbExecute(conn, "SET lock_timeout = 60000")
  conn
}
# Fill `{name}` in a statement from the named arguments, and run it. The dots
# keep R from matching a short name such as `s` to a formal by its first letters
fill <- function(.sql, ...) {
  v <- list(...)
  for (k in names(v)) .sql <- gsub(paste0("{", k, "}"), v[[k]], .sql, fixed = TRUE)
  .sql
}
ask <- function(.conn, .sql, ...) DBI::dbGetQuery(.conn, fill(.sql, ...))
run <- function(.conn, .sql, ...) invisible(DBI::dbExecute(.conn, fill(.sql, ...)))

# -- One step of link's, in a process of its own --------------------------------
if (mode %in% c("build", "connect")) {
  a <- stats::setNames(as.list(args),
                       c("mode", "link", "lib", "schema", "group", "config", "out"))
  .libPaths(c(a$lib, .libPaths()))
  stopifnot(identical(dirname(find.package("fresh")), normalizePath(a$lib)))
  suppressMessages(pkgload::load_all(a$link, quiet = TRUE, export_all = FALSE))
  f <- function(x) get(x, asNamespace("link"))
  conn <- f("lnk_db_conn")()
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  cfg <- f("lnk_config")(a$config)
  loaded <- f("lnk_load_overrides")(cfg)
  step <- function(name, ...) {
    f(paste0("lnk_pipeline_", name))(conn, aoi = a$group, cfg = cfg,
                                     loaded = loaded, schema = a$schema, ...)
  }
  if (mode == "build") {
    # lnk_pipeline_run()'s order
    f("lnk_pipeline_setup")(conn, a$schema)
    step("load")
    step("prepare", conn_tunnel = conn)
    step("crossings")
    step("break")
    step("classify")
    ksc <- cfg$pipeline[["known_spawning_connect"]]
    saveRDS(list(species = f("lnk_pipeline_species")(cfg, loaded, a$group),
      params_fresh = as.data.frame(loaded$parameters_fresh), known = ksc,
      range_mode = f(".lnk_range_mode")(cfg)), a$out)
  } else {
    step("connect")
    # Which statement this fresh sends, so the two arms are known to differ
    saveRDS(grepl("nlevel", fresh:::.frs_cluster_up_pred("10", 0L),
                  fixed = TRUE), a$out)
  }
  DBI::dbDisconnect(conn)
  quit(save = "no")
}

# -- Two rivers within the clustering distance ------------------------------------
if (mode == "rivers") {
  out_dir <- if (length(args) >= 2L) args[[2]] else "data-raw/logs/cluster_confluence_428"
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  groups <- c("BARR", "CHWK", "FRCN", "INKR", "KISP", "LFRA", "LSKE")
  one <- function(g) {
    conn <- db()
    on.exit(DBI::dbDisconnect(conn))
    DBI::dbExecute(conn, "SET statement_timeout = '10min'")
    run(conn, "
      CREATE TEMP TABLE s AS
      SELECT linear_feature_id::text AS id, subltree(wscode_ltree, 0, 1) AS river,
        wscode_ltree AS ws, blue_line_key AS blk, edge_type,
        round(length_metre::numeric, 1)::float8 AS length_m, geom
      FROM whse_basemapping.fwa_stream_networks_sp
      WHERE watershed_group_code = '{g}' AND NOT wscode_ltree <@ '999'", g = g)
    run(conn, "CREATE INDEX ON s USING gist (geom)")
    run(conn, "ANALYZE s")
    run(conn, "
      CREATE TEMP TABLE pair AS
      SELECT a.id AS a, b.id AS b, a.river <> b.river AS two
      FROM s a JOIN s b ON ST_DWithin(a.geom, b.geom, 1) AND a.id < b.id")
    list(
      counts = ask(conn, "
        SELECT '{g}' AS watershed_group,
          (SELECT count(*)::int FROM s) AS segments,
          (SELECT count(DISTINCT river)::int FROM s) AS rivers,
          count(*) FILTER (WHERE NOT two)::int AS pairs_one_river,
          count(*) FILTER (WHERE two)::int AS pairs_two_rivers
        FROM pair", g = g),
      pairs = ask(conn, "
        WITH n AS (SELECT river, count(*)::int AS segments FROM s GROUP BY river)
        SELECT '{g}' AS watershed_group,
          lo.id AS lower_id, lo.blk AS lower_blk, lo.ws::text AS lower_wscode,
          lo.edge_type AS lower_edge_type, lo.length_m AS lower_length_m,
          nl.segments AS lower_river_segments,
          hi.id AS upper_id, hi.blk AS upper_blk, hi.ws::text AS upper_wscode,
          hi.edge_type AS upper_edge_type, hi.length_m AS upper_length_m,
          nh.segments AS upper_river_segments
        FROM pair p
        JOIN s lo ON lo.id IN (p.a, p.b) JOIN s hi ON hi.id IN (p.a, p.b)
         AND lo.river < hi.river
        JOIN n nl ON nl.river = lo.river JOIN n nh ON nh.river = hi.river
        WHERE p.two ORDER BY lo.id, hi.id", g = g))
  }
  r <- parallel::mclapply(groups, one, mc.cores = 3L)
  bad <- vapply(r, inherits, logical(1), "try-error")
  if (any(bad)) stop(paste(groups[bad], unlist(r[bad]), collapse = "\n"))
  pairs <- do.call(rbind, lapply(r, `[[`, "pairs"))
  r <- do.call(rbind, lapply(r, `[[`, "counts"))
  stopifnot(nrow(r) == length(groups), r$pairs_one_river > 0,
            nrow(pairs) == sum(r$pairs_two_rivers))
  utils::write.csv(r, file.path(out_dir, "rivers.csv"), row.names = FALSE)
  utils::write.csv(pairs, file.path(out_dir, "rivers_pairs.csv"), row.names = FALSE)
  print(r, row.names = FALSE)
  print(pairs, row.names = FALSE)
  quit(save = "no")
}

# -- link, before and after --------------------------------------------------------
stopifnot(length(args) >= 6L)
a <- stats::setNames(as.list(args[1:6]),
                     c("mode", "link", "lib_main", "lib_branch", "group", "config"))
out_dir <- if (length(args) >= 7L) args[[7]] else "data-raw/logs/cluster_confluence_428"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
stopifnot(grepl("^[A-Z]{4}$", a$group), grepl("^[a-z_]+$", a$config))
libs <- c(main = a$lib_main, branch = a$lib_branch)
conn <- db()
id <- paste0("zz428_", a$config, "_", Sys.getpid())
schemas <- c(src = id, main = paste0(id, "_a"), branch = paste0(id, "_b"))
held <- ask(conn, "SELECT count(*)::int AS n FROM pg_namespace WHERE nspname IN ('{s}')",
            s = paste(schemas, collapse = "', '"))$n
stopifnot(held == 0L)

main <- function() {
  on.exit({
    for (s in schemas) run(conn, "DROP SCHEMA IF EXISTS {s} CASCADE", s = s)
    DBI::dbDisconnect(conn)
  })
  self <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  child <- function(mode, arm, schema) {
    f <- tempfile(fileext = ".rds")
    st <- system2(file.path(R.home("bin"), "Rscript"),
      shQuote(c(self, mode, a$link, libs[[arm]], schema, a$group, a$config, f)))
    if (st != 0L) stop("link's ", mode, " with fresh ", arm, " failed")
    readRDS(f)
  }
  t0 <- Sys.time()
  b <- child("build", "main", schemas[["src"]])
  cat("built", a$group, a$config, "in",
      round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")

  for (arm in names(libs)) {
    run(conn, "CREATE SCHEMA {s}", s = schemas[[arm]])
    for (t in c("streams", "streams_habitat", "user_habitat_classification")) {
      have <- ask(conn, "SELECT to_regclass('{s}.{t}') IS NOT NULL AS b",
                  s = schemas[["src"]], t = t)$b
      if (!have && t == "user_habitat_classification") next
      run(conn, "CREATE TABLE {to}.{t} AS SELECT * FROM {from}.{t}",
          to = schemas[[arm]], from = schemas[["src"]], t = t)
      run(conn, "ANALYZE {to}.{t}", to = schemas[[arm]], t = t)
    }
  }

  # What the guard can reach, on the classified habitat. `reached` holds the
  # segments of every cluster the parent step alone keeps
  pf <- b$params_fresh
  clustered <- intersect(b$species,
    pf$species_code[vapply(pf$cluster_rearing, isTRUE, logical(1))])
  up <- intersect(intersect(b$known$species, clustered),
                  if (is.null(b$known$upstream)) b$known$species else b$known$upstream)
  run(conn, "CREATE TEMP TABLE known_up (id_segment integer, species_code text)")
  if (length(up)) {
    fresh_main <- loadNamespace("fresh", lib.loc = libs[["main"]])
    fresh_main$.frs_known_segments(conn,
      from = paste0(schemas[["src"]], ".user_habitat_classification"),
      bridge = paste0(schemas[["src"]], ".streams"), species = up,
      col = "spawning", range_mode = b$range_mode, to = "pg_temp.known_rows")
    run(conn, "INSERT INTO known_up SELECT id_segment, species_code FROM pg_temp.known_rows")
  }
  run(conn, "CREATE TEMP TABLE reached (id_segment integer, species_code text)")
  reach <- do.call(rbind, lapply(clustered, function(sp) {
    conf_m <- pf$cluster_confluence_m[pf$species_code == sp]
    if (is.na(conf_m)) conf_m <- 10
    run(conn, "DROP TABLE IF EXISTS pg_temp.cl")
    run(conn, "
      CREATE TEMP TABLE cl AS
      SELECT s.id_segment, ST_ClusterDBSCAN(s.geom, 1, 1) OVER () AS cluster_id,
        s.wscode_ltree, s.localcode_ltree, s.blue_line_key, s.downstream_route_measure
      FROM {src}.streams s JOIN {src}.streams_habitat h USING (id_segment)
      WHERE h.species_code = '{sp}' AND h.rearing IS TRUE",
      src = schemas[["src"]], sp = sp)
    run(conn, "DROP TABLE IF EXISTS pg_temp.cm")
    run(conn, "
      CREATE TEMP TABLE cm AS
      WITH low AS (
        SELECT DISTINCT ON (cluster_id) * FROM cl
        ORDER BY cluster_id, wscode_ltree, localcode_ltree, downstream_route_measure),
      st AS (
        SELECT s.* FROM {src}.streams s
        WHERE EXISTS (SELECT 1 FROM {src}.streams_habitat h
                      WHERE h.id_segment = s.id_segment AND h.species_code = '{sp}'
                        AND h.spawning IS TRUE)
           OR EXISTS (SELECT 1 FROM known_up k
                      WHERE k.id_segment = s.id_segment AND k.species_code = '{sp}'))
      SELECT low.cluster_id, x.*
      FROM low CROSS JOIN LATERAL (
        SELECT coalesce(bool_or(whse_basemapping.fwa_upstream(
            low.blue_line_key, low.downstream_route_measure,
            low.wscode_ltree, low.localcode_ltree,
            st.blue_line_key, st.downstream_route_measure,
            st.wscode_ltree, st.localcode_ltree)), false) AS first_call,
          coalesce(bool_or(whse_basemapping.fwa_upstream(
            subpath(low.wscode_ltree, 0, -1), low.wscode_ltree,
            st.wscode_ltree, st.localcode_ltree)), false) AS parent_step
        FROM st) x
      WHERE nlevel(low.wscode_ltree) = 1 AND low.downstream_route_measure < {m}",
      src = schemas[["src"]], sp = sp, m = conf_m)
    run(conn, "INSERT INTO reached SELECT cl.id_segment, '{sp}' FROM cl JOIN cm USING (cluster_id)
               WHERE cm.parent_step AND NOT cm.first_call", sp = sp)
    ask(conn, "
      SELECT '{sp}' AS species_code,
        (SELECT count(DISTINCT cluster_id)::int FROM cl) AS clusters,
        count(*)::int AS at_a_mouth_on_one_label,
        count(*) FILTER (WHERE parent_step)::int AS parent_step_true,
        count(*) FILTER (WHERE parent_step AND NOT first_call)::int AS by_it_alone
      FROM cm", sp = sp)
  }))

  guarded <- unlist(parallel::mclapply(names(libs), function(arm) {
    child("connect", arm, schemas[[arm]])
  }, mc.cores = 2L))
  # One arm with today's statement and one with the guard, or nothing is compared
  if (!identical(guarded, c(FALSE, TRUE))) {
    stop("the two libraries do not hold the statement before and after: ",
         paste(guarded, collapse = ", "))
  }

  cols <- ask(conn, "
    SELECT attname AS c FROM pg_attribute
    WHERE attrelid = '{s}.streams_habitat'::regclass AND attnum > 0
      AND NOT attisdropped AND atttypid = 'boolean'::regtype ORDER BY attnum",
    s = schemas[["main"]])$c
  compare <- ask(conn, paste0("
    SELECT coalesce(a.species_code, b.species_code) AS species_code,
      count(*)::int AS rows,
      count(*) FILTER (WHERE a.id_segment IS NULL OR b.id_segment IS NULL)::int
        AS in_one_alone,
      count(*) FILTER (WHERE b.rearing IS DISTINCT FROM a.rearing AND NOT EXISTS (
        SELECT 1 FROM reached r WHERE r.id_segment = a.id_segment
          AND r.species_code = a.species_code))::int AS rearing_outside_reach, ",
    paste0("count(*) FILTER (WHERE a.", cols, " IS DISTINCT FROM b.", cols,
           ")::int AS ", cols, "_differ", collapse = ", "), "
    FROM {m}.streams_habitat a FULL JOIN {b}.streams_habitat b
      ON a.id_segment = b.id_segment AND a.species_code = b.species_code
    GROUP BY 1 ORDER BY 1"), m = schemas[["main"]], b = schemas[["branch"]])
  # The step must have taken something away, or equal copies say nothing
  removed <- ask(conn, "
    SELECT species_code, count(*)::int AS n FROM {src}.streams_habitat a
    JOIN {m}.streams_habitat b USING (id_segment, species_code)
    WHERE a.rearing AND b.rearing IS NOT TRUE GROUP BY 1",
    src = schemas[["src"]], m = schemas[["main"]])
  stopifnot(nrow(removed) > 0L)
  n <- removed$n[match(compare$species_code, removed$species_code)]
  compare$rearing_removed_main <- ifelse(is.na(n), 0L, n)

  save <- function(x, what) {
    utils::write.csv(x, file.path(out_dir, sprintf("%s_%s_%s.csv", a$group,
                                                   a$config, what)), row.names = FALSE)
    cat("\n", what, "\n", sep = "")
    print(x, row.names = FALSE)
  }
  save(reach, "reach")
  save(compare, "compare")
  differ <- as.matrix(compare[paste0(cols, "_differ")]) > 0
  other <- rowSums(differ[, colnames(differ) != "rearing_differ", drop = FALSE]) > 0
  if (any(compare$in_one_alone > 0) || any(compare$rearing_outside_reach > 0) ||
        any(other & !differ[, "rearing_differ"])) {
    stop("a difference the guard does not explain")
  }
}
main()
