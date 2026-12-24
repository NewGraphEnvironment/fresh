#!/usr/bin/env Rscript
# link's classify and connect steps on two builds of fresh, from one input:
# are the outputs the same, and what does the match on the extent cost?
# (fresh#322)
#
#   Rscript data-raw/habitat_extent_link_322.R <link checkout> \
#     <lib with fresh main> <lib with the branch> <link working schema> \
#     <watershed group> <link config> [out_dir]
#
# The input is one watershed group's working tables as link left them (its
# segmented streams, breaks sources, barrier overrides and known habitat).
# Each build gets its own copy of them, in a schema this script creates and
# drops. link's own lnk_pipeline_classify() and lnk_pipeline_connect() are run
# on it, in the order main, branch, branch, main, each in its own process with
# no habitat table there, as a pipeline run finds it. Then:
#   - every habitat row is compared between the two copies on
#     (id_segment, species_code), and every near_river row on its own key;
#   - a habitat table written by an older fresh, the source's or else the main
#     build's, is copied over the branch's and classified again: a run resumed
#     over a table from before the measures. (The older near_river table is
#     copied with it, but link drops that one before it classifies.)
# Appends to <out_dir>/cost.csv (seconds per fresh call, per run) and
# <out_dir>/link_same_input.csv (what the comparison counted). Neither names a
# schema.

args <- commandArgs(trailingOnly = TRUE)

if (identical(args[1], "child")) {
  a <- stats::setNames(as.list(args[-1]),
                       c("link", "lib", "schema", "group", "config", "out"))
  .libPaths(c(a$lib, .libPaths()))
  stopifnot(identical(dirname(find.package("fresh")), normalizePath(a$lib)))
  suppressMessages(pkgload::load_all(a$link, quiet = TRUE,
                                     export_all = FALSE))
  ns_link <- asNamespace("link")
  secs <- list()
  fns <- c("frs_habitat_classify", "frs_habitat_overlay", "frs_order_child",
           "frs_habitat_connect")
  for (f in fns) {
    local({
      f <- f
      real <- get(f, envir = asNamespace("fresh"))
      timed <- function(...) {
        t0 <- proc.time()[["elapsed"]]
        on.exit(secs[[f]] <<- sum(secs[[f]], proc.time()[["elapsed"]] - t0))
        real(...)
      }
      utils::assignInNamespace(f, timed, "fresh")
    })
  }
  conn <- fresh::frs_db_conn()
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  cfg <- get("lnk_config", ns_link)(a$config)
  loaded <- get("lnk_load_overrides", ns_link)(cfg)
  species <- readRDS(paste0(a$out, ".species"))
  # A config can read subsurface flow barriers that an older run of link did
  # not leave behind. link's own step builds them, in this arm's copy.
  if ("subsurfaceflow" %in% cfg$pipeline$break_order &&
        !DBI::dbExistsTable(conn, DBI::Id(schema = a$schema,
          table = "barriers_subsurfaceflow"))) {
    get(".lnk_pipeline_prep_natural", ns_link)(conn, a$group, cfg, loaded,
                                               a$schema)
  }
  said <- character()
  withCallingHandlers({
    get("lnk_pipeline_classify", ns_link)(conn, a$group, cfg, loaded,
      a$schema, species = species)
    get("lnk_pipeline_connect", ns_link)(conn, a$group, cfg, loaded,
      a$schema, species = species)
  }, message = function(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  DBI::dbDisconnect(conn)
  saveRDS(list(secs = unlist(secs), said = said,
    known = !is.null(cfg$pipeline[["known_spawning_connect"]])), a$out)
  quit(save = "no")
}

stopifnot(length(args) >= 6L)
a <- stats::setNames(as.list(args[1:6]),
  c("link", "lib_main", "lib_branch", "src", "group", "config"))
out_dir <- if (length(args) >= 7L) args[[7]] else "data-raw/logs/habitat_key_322"
libs <- c(main = a$lib_main, branch = a$lib_branch)
conn <- DBI::dbConnect(RPostgres::Postgres())
withr::defer(DBI::dbDisconnect(conn), envir = globalenv())
run <- function(...) invisible(DBI::dbExecute(conn, sprintf(...)))
ask <- function(...) DBI::dbGetQuery(conn, sprintf(...))
run("SET client_min_messages = warning")
run("SET lock_timeout = 60000")

id <- paste0("zz322_", format(Sys.time(), "%H%M%S"), Sys.getpid() %% 1000)
schemas <- c(main = paste0(id, "_a"), branch = paste0(id, "_b"))
withr::defer(for (s in schemas) run("DROP SCHEMA IF EXISTS %s CASCADE", s),
             envir = globalenv())

cols_of <- function(tbl) {
  ask("SELECT attname AS c FROM pg_attribute WHERE attrelid = '%s'::regclass
       AND attnum > 0 AND NOT attisdropped AND attgenerated = ''
       ORDER BY attnum", tbl)$c
}
copy <- function(t, s, from = a$src) {
  cols <- paste(cols_of(paste0(from, ".", t)), collapse = ", ")
  run("CREATE TABLE %s.%s (LIKE %s.%s INCLUDING ALL)", s, t, from, t)
  run("INSERT INTO %s.%s (%s) SELECT %s FROM %s.%s", s, t, cols, cols, from, t)
  run("ANALYZE %s.%s", s, t)
}
have <- ask("SELECT relname AS r FROM pg_class WHERE relkind = 'r'
             AND relnamespace = '%s'::regnamespace", a$src)$r
inputs <- intersect(c("streams", "gradient_barriers_raw", "falls",
  "barriers_definite", "barriers_definite_control",
  "barriers_subsurfaceflow", "crossings",
  "barrier_overrides", "user_habitat_classification"), have)
for (s in schemas) {
  run("CREATE SCHEMA %s", s)
  for (t in inputs) copy(t, s)
}
species <- ask("SELECT DISTINCT species_code AS s FROM %s.streams_habitat
                ORDER BY 1", a$src)$s

self <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
child <- function(arm) {
  f <- tempfile(fileext = ".rds")
  saveRDS(species, paste0(f, ".species"))
  st <- system2(file.path(R.home("bin"), "Rscript"),
    shQuote(c(self, "child", a$link, libs[[arm]], schemas[[arm]], a$group,
              a$config, f)))
  if (st != 0L) stop("the ", arm, " run failed")
  readRDS(f)
}

busy <- ask("SELECT count(*)::int AS n FROM pg_stat_activity
  WHERE backend_type = 'client backend' AND state <> 'idle'
    AND pid <> pg_backend_pid()")$n
cat("other active connections at the start:", busy, "\n")

cost <- NULL
for (arm in c("main", "branch", "branch", "main")) {
  for (t in c("streams_habitat", "streams_habitat_near_river")) {
    run("DROP TABLE IF EXISTS %s.%s", schemas[[arm]], t)
  }
  r <- child(arm)
  cost <- rbind(cost, data.frame(group = a$group, config = a$config,
    call = c(names(r$secs), "all"), arm = arm,
    seconds = round(c(r$secs, sum(r$secs)), 2), busy = busy))
  cat(arm, round(sum(r$secs), 1), "s; known spawning passed:", r$known, "\n")
}
cost$run <- stats::ave(cost$seconds, cost$call, cost$arm, FUN = seq_along)
print(stats::xtabs(seconds ~ call + paste0(arm, run), cost))

# -- The same rows? -------------------------------------------------------------
compare <- function(t, key) {
  sides <- paste0(schemas, ".", t)
  if (!all(vapply(sides, function(x) {
    ask("SELECT to_regclass('%s') IS NOT NULL AS b", x)$b
  }, logical(1)))) return(NULL)
  vals <- setdiff(intersect(cols_of(sides[1]), cols_of(sides[2])), key)
  ask("SELECT '%s' AS tbl, count(a.id_segment)::int AS n_main,
         count(b.id_segment)::int AS n_branch,
         count(*) FILTER (WHERE a.id_segment IS NULL
           OR b.id_segment IS NULL)::int AS n_unpaired,
         count(*) FILTER (WHERE (%s) IS DISTINCT FROM (%s))::int AS n_differ,
         '%s' AS compared
       FROM %s a FULL JOIN %s b ON %s", t,
    paste0("a.", vals, collapse = ", "), paste0("b.", vals, collapse = ", "),
    paste(vals, collapse = " "), sides[1], sides[2],
    paste0("a.", key, " = b.", key, collapse = " AND "))
}
same <- rbind(
  compare("streams_habitat", c("id_segment", "species_code")),
  compare("streams_habitat_near_river",
          c("id_segment", "measure", "threshold", "distance_max")))

# -- Resumed over an older fresh's tables ----------------------------------------
older <- c("streams_habitat", "streams_habitat_near_river")
# The source's own tables, unless they are from before habitat rows carried the
# parent segment: every fresh refuses those, main too, so there the tables the
# main build has just written are the older ones.
from <- if ("linear_feature_id" %in% cols_of(paste0(a$src, ".streams_habitat"))) {
  a$src
} else {
  schemas[["main"]]
}
for (t in older) {
  run("DROP TABLE IF EXISTS %s.%s", schemas[["branch"]], t)
  if (ask("SELECT to_regclass('%s.%s') IS NOT NULL AS b", from, t)$b) {
    copy(t, schemas[["branch"]], from)
  }
}
stopifnot(!"upstream_route_measure" %in%
            cols_of(paste0(schemas[["branch"]], ".streams_habitat")))
r <- child("branch")
again <- compare("streams_habitat", c("id_segment", "species_code"))
again$tbl <- "streams_habitat, resumed over an older table"
again$n_no_measure <- ask("SELECT count(*)::int AS n FROM %s.streams_habitat
  WHERE upstream_route_measure IS NULL OR downstream_route_measure IS NULL",
  schemas[["branch"]])$n
again$n_message <- sum(grepl("route measures", r$said))
same$n_no_measure <- NA
same$n_message <- NA
same <- cbind(group = a$group, config = a$config, rbind(same, again))
print(same[setdiff(names(same), "compared")], row.names = FALSE)

add <- function(x, file) {
  f <- file.path(out_dir, file)
  utils::write.table(x, f, sep = ",", row.names = FALSE, append = file.exists(f),
                     col.names = !file.exists(f), qmethod = "double")
}
add(cost, "cost.csv")
add(same, "link_same_input.csv")
