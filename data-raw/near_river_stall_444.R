# Why the near-river walk sometimes ran until it was cancelled, and what the
# copy it now reads costs (#444).
#
#   Rscript data-raw/near_river_stall_444.R cause [WSG]
#   Rscript data-raw/near_river_stall_444.R time  [WSG ...]
#   Rscript data-raw/near_river_stall_444.R workers [WSG]
#
# Both build a scratch table as a link build leaves one: a watershed group's
# streams, no index, updated ten times over, then indexed as
# frs_habitat_classify() does just before the walk. Autovacuum is off for it.
#
# `cause` times the walk statement alone, each under a bound, and keeps each
# plan with the indexes it could use. Three tables, each made afresh:
#   nobody else        a  as it is
#                      b  after VACUUM (ANALYZE)
#   a reader, open     c  dead rows kept, indexes marked but usable
#   a writer, open     d  as it is: what v0.69.0 plans
#                      e  after VACUUM (ANALYZE)
#                      f  on the copy: what the branch plans
#                      g  the writer then ended, no cleanup
# "Reader" holds a snapshot from before the updates; "writer" holds a
# transaction id from before them and locks nothing. f comes before the writer
# ends, and the writer opens before the indexes, or neither would be tested.
#
# `time` runs the whole of frs_near_river(), v0.69.0's and the branch's, in
# turn on one table with nobody else there, and compares the rows they write.
# NR444_OLD and NR444_NEW name libraries that hold the two installs.
#
# `workers` times the walk statement alone, nobody else there, on the streams
# table, on the copy, and on a copy without its `parallel_workers` setting.
#
# Connects through FRESH_PG* (CLAUDE.md, "Tests against a pending fwapg
# migration"). Stops unless the server is quiet: no other client session, in
# any database, with a transaction id or a snapshot, and no prepared
# transaction. An idle open transaction is the very thing under test.
#
# Environment: NR444_BOUND_S (180), NR444_RUNS (5), NR444_OUT
# (data-raw/logs/near_river_stall_444).

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args)) args[1] else ""
stopifnot(mode %in% c("cause", "time", "workers"))
wsgs <- toupper(args[-1])
if (!length(wsgs)) wsgs <- if (mode == "time") c("STUL", "BULK", "LNTH") else "STUL"
stopifnot(all(grepl("^[A-Z]{4}$", wsgs)))
bound_s <- as.integer(Sys.getenv("NR444_BOUND_S", "180"))
runs <- as.integer(Sys.getenv("NR444_RUNS", "5"))
stopifnot(!is.na(bound_s), bound_s > 0, !is.na(runs), runs > 0)
out <- Sys.getenv("NR444_OUT", "data-raw/logs/near_river_stall_444")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
schema <- "near_river_stall_444"
width <- 15
dist <- 1000

connect <- function() {
  conn <- withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("FRESH_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
    dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
    user = Sys.getenv("FRESH_PGUSER", "postgres"),
    password = Sys.getenv("FRESH_PGPASSWORD", "postgres")))
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  conn
}
pid <- function(conn) DBI::dbGetQuery(conn, "SELECT pg_backend_pid() AS p")$p

# Sessions that could decide the result, apart from this script's own.
busy <- function(conn, own) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT pid::text, state FROM pg_stat_activity
      WHERE backend_type = 'client backend' AND pid NOT IN (%s)
        AND (backend_xid IS NOT NULL OR backend_xmin IS NOT NULL)
     UNION ALL SELECT gid, 'prepared' FROM pg_prepared_xacts",
    paste(own, collapse = ", ")))
}
quiet_or_stop <- function(conn, own) {
  b <- busy(conn, own)
  if (nrow(b)) {
    stop("the server is not quiet: ",
         paste(b$pid, b$state, collapse = "; "), call. = FALSE)
  }
}

# A group's streams as a link build holds them before it indexes them.
streams_make <- function(conn, tbl, wsg) {
  x <- function(...) DBI::dbExecute(conn, sprintf(...))
  x("DROP TABLE IF EXISTS %s", tbl)
  x("CREATE TABLE %s WITH (autovacuum_enabled = false) AS
     SELECT s.*, c.channel_width, d.mad_m3s,
       row_number() OVER (ORDER BY s.blue_line_key,
         s.downstream_route_measure)::integer AS id_segment
     FROM whse_basemapping.fwa_stream_networks_sp s
     LEFT JOIN whse_basemapping.fwa_stream_networks_channel_width c
       USING (linear_feature_id)
     LEFT JOIN whse_basemapping.fwa_stream_networks_discharge d
       USING (linear_feature_id)
     WHERE s.watershed_group_code = '%s' AND s.localcode_ltree IS NOT NULL
       AND s.edge_type <> 6010 AND NOT s.wscode_ltree <@ '999'::ltree",
    tbl, wsg)
}
streams_update <- function(conn, tbl) {
  for (i in 1:10) {
    DBI::dbExecute(conn, sprintf("UPDATE %s SET id_segment = id_segment", tbl))
  }
}
streams_index <- function(conn, tbl) {
  .frs_index_working(conn, tbl)
  DBI::dbExecute(conn, sprintf("CREATE INDEX ON %s USING gist (geom)", tbl))
  DBI::dbExecute(conn, sprintf("ANALYZE %s", tbl))
}

# --- cause -------------------------------------------------------------------

conn_lengths <- function(conn, tbl) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT coalesce(max(l) FILTER (WHERE main), 0)::double precision AS on_path,
       coalesce(max(l) FILTER (WHERE NOT main), 0)::double precision AS side
     FROM (SELECT blue_line_key = watershed_key AS main,
             sum(length_metre) AS l FROM %s
           WHERE edge_type IN (1400, 1450) AND waterbody_key IS NOT NULL
           GROUP BY waterbody_key, blue_line_key, watershed_key) x", tbl))
}

cause <- function(wsg) {
  conn <- connect()
  other <- connect()
  on.exit({
    DBI::dbDisconnect(other)
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
    DBI::dbDisconnect(conn)
  })
  own <- c(pid(conn), pid(other))
  quiet_or_stop(conn, own)
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  tbl <- paste0(schema, ".streams")
  rows <- list()

  walk <- function(case, what, on = tbl) {
    quiet_or_stop(conn, own)
    len <- conn_lengths(conn, tbl)
    walk_tbl <- "pg_temp.nr444_walk"
    sql <- .frs_near_river_walk_sql(on, walk_tbl, width, dist,
      conn_max = len$on_path + len$side, entry_max = len$side,
      col = "channel_width")
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", walk_tbl))
    plan <- .frs_near_river_plan(conn, on, sql, sprintf("case %s", case))
    writeLines(plan, file.path(out, sprintf("plan_%s_%s.txt",
                                            tolower(wsg), case)))
    DBI::dbExecute(conn, "SELECT pg_stat_force_next_flush()")
    st <- DBI::dbGetQuery(conn, sprintf(
      "SELECT coalesce(s.n_dead_tup, 0)::int AS dead,
         coalesce(s.n_tup_upd, 0)::int AS upd,
         coalesce(s.n_tup_hot_upd, 0)::int AS hot,
         (pg_relation_size(c.oid) / 8192)::int AS pages,
         (SELECT count(*)::int FROM pg_index i WHERE i.indrelid = c.oid
            AND i.indcheckxmin) AS marked,
         (SELECT count(*)::int FROM pg_index i WHERE i.indrelid = c.oid)
           AS indexes
       FROM pg_class c LEFT JOIN pg_stat_user_tables s ON s.relid = c.oid
       WHERE c.oid = to_regclass('%s')", on))
    DBI::dbExecute(conn, sprintf("SET statement_timeout = '%ds'", bound_s))
    t0 <- proc.time()[["elapsed"]]
    err <- tryCatch({
      DBI::dbExecute(conn, sql)
      NA_character_
    }, error = conditionMessage)
    took <- round(proc.time()[["elapsed"]] - t0, 1)
    DBI::dbExecute(conn, "RESET statement_timeout")
    if (!is.na(err) && !grepl("statement timeout", err)) stop(err)
    n <- if (is.na(err)) {
      DBI::dbGetQuery(conn, sprintf("SELECT count(*)::int AS n FROM %s",
                                    walk_tbl))$n
    } else {
      NA_integer_
    }
    r <- data.frame(wsg = wsg, case = case, what = what,
      seconds = took, finished = is.na(err), rows = n,
      indexes = st$indexes, marked = st$marked,
      unusable = lengths(regmatches(plan, gregexpr("NOT USABLE YET", plan))),
      dead_rows = st$dead, updated = st$upd, in_place = st$hot,
      pages = st$pages)
    print(r, row.names = FALSE)
    rows[[length(rows) + 1L]] <<- r
  }
  vacuum <- function() DBI::dbExecute(conn, sprintf("VACUUM (ANALYZE) %s", tbl))

  cat("nobody else\n")
  streams_make(conn, tbl, wsg)
  streams_update(conn, tbl)
  streams_index(conn, tbl)
  walk("a", "nobody else")
  vacuum()
  walk("b", "nobody else, after VACUUM (ANALYZE)")

  cat("a reader, open from before the updates\n")
  streams_make(conn, tbl, wsg)
  DBI::dbExecute(other, "BEGIN ISOLATION LEVEL REPEATABLE READ")
  DBI::dbGetQuery(other, "SELECT count(*) FROM pg_class")
  streams_update(conn, tbl)
  streams_index(conn, tbl)
  walk("c", "a reader open")
  DBI::dbExecute(other, "ROLLBACK")

  cat("a writer, open from before the updates\n")
  streams_make(conn, tbl, wsg)
  DBI::dbExecute(other, "BEGIN")
  DBI::dbGetQuery(other, "SELECT pg_current_xact_id()::text")
  streams_update(conn, tbl)
  streams_index(conn, tbl)
  walk("d", "a writer open")
  vacuum()
  walk("e", "a writer open, after VACUUM (ANALYZE)")
  t0 <- proc.time()[["elapsed"]]
  copy <- .frs_near_river_copy_name(conn, tbl)
  .frs_near_river_copy(conn, tbl, copy, "channel_width")
  cat("copy made in", round(proc.time()[["elapsed"]] - t0, 2), "s\n")
  walk("f", "a writer open, on the copy", on = copy$name)
  DBI::dbExecute(other, "ROLLBACK")
  walk("g", "the writer ended, no further cleanup")

  res <- do.call(rbind, rows)
  f <- file.path(out, sprintf("cause_%s.csv", tolower(wsg)))
  utils::write.csv(res, f, row.names = FALSE, na = "")
  cat("wrote", f, "\n")
}

# --- time --------------------------------------------------------------------

# One call in a fresh process, from the library named, so the two versions
# never share a namespace. Prints its seconds on its last line. PGHOSTADDR and
# PGSERVICE are unset as connect() does: libpq takes the address from them first.
arm_code <- '
a <- commandArgs(TRUE)
Sys.unsetenv(c("PGHOSTADDR", "PGSERVICE"))
library(fresh, lib.loc = a[1])
conn <- DBI::dbConnect(RPostgres::Postgres(), host = Sys.getenv("FRESH_PGHOST", "localhost"),
  port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
  dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
  user = Sys.getenv("FRESH_PGUSER", "postgres"),
  password = Sys.getenv("FRESH_PGPASSWORD", "postgres"))
invisible(DBI::dbExecute(conn, "SET client_min_messages = warning"))
t0 <- proc.time()[["elapsed"]]
frs_near_river(conn, a[2], a[3], threshold = c(15, 3), distance_max = c(1000, 1000),
  measure = c("channel_width", "discharge"), verbose = FALSE)
cat(round(proc.time()[["elapsed"]] - t0, 2), "\n")
DBI::dbDisconnect(conn)
'

time_one <- function(wsg, libs) {
  conn <- connect()
  on.exit({
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
    DBI::dbDisconnect(conn)
  })
  quiet_or_stop(conn, pid(conn))
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  tbl <- paste0(schema, ".streams")
  streams_make(conn, tbl, wsg)
  streams_update(conn, tbl)
  streams_index(conn, tbl)
  f <- tempfile(fileext = ".R")
  writeLines(arm_code, f)
  run <- function(arm) {
    quiet_or_stop(conn, pid(conn))
    got <- system2(file.path(R.home("bin"), "Rscript"),
      c(f, shQuote(libs[[arm]]), tbl, paste0(schema, ".near_", arm)),
      stdout = TRUE)
    if (!is.null(attr(got, "status"))) stop(arm, " failed for ", wsg)
    as.numeric(utils::tail(got, 1))
  }
  for (arm in c("old", "new")) run(arm) # to warm up; thrown away
  order <- rep_len(c("old", "new", "new", "old"), 2L * runs)
  res <- data.frame(wsg = wsg, run = seq_along(order), arm = order,
                    seconds = vapply(order, run, numeric(1)))
  # Every column both tables hold, distances as they are stored.
  same <- DBI::dbGetQuery(conn, sprintf(
    "WITH o AS (SELECT * FROM %1$s.near_old), n AS (SELECT * FROM %1$s.near_new)
     SELECT p.measure,
       (SELECT count(*)::int FROM o WHERE o.measure = p.measure) AS rows_old,
       (SELECT count(*)::int FROM n WHERE n.measure = p.measure) AS rows_new,
       (SELECT count(*)::int FROM (SELECT * FROM o WHERE o.measure = p.measure
          EXCEPT ALL SELECT * FROM n) x) AS only_old,
       (SELECT count(*)::int FROM (SELECT * FROM n WHERE n.measure = p.measure
          EXCEPT ALL SELECT * FROM o) x) AS only_new
     FROM (VALUES ('channel_width'), ('discharge')) p(measure)", schema))
  same <- cbind(wsg = wsg, same)
  print(stats::aggregate(seconds ~ arm, res, function(x) {
    c(median = stats::median(x), min = min(x), max = max(x))
  }))
  print(same, row.names = FALSE)
  list(time = res, same = same)
}

# --- workers -----------------------------------------------------------------

workers <- function(wsg) {
  conn <- connect()
  on.exit({
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
    DBI::dbDisconnect(conn)
  })
  quiet_or_stop(conn, pid(conn))
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  tbl <- paste0(schema, ".streams")
  streams_make(conn, tbl, wsg)
  streams_update(conn, tbl)
  streams_index(conn, tbl)
  copy <- function() {
    cp <- .frs_near_river_copy_name(conn, tbl)
    .frs_near_river_copy(conn, tbl, cp, "channel_width")
    cp$name
  }
  arms <- c(streams = tbl, copy = copy(), copy_unset = copy())
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s RESET (parallel_workers)",
                               arms[["copy_unset"]]))
  len <- conn_lengths(conn, tbl)
  one <- function(arm) {
    quiet_or_stop(conn, pid(conn))
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.nr444_walk")
    sql <- .frs_near_river_walk_sql(arms[[arm]], "pg_temp.nr444_walk", width,
      dist, conn_max = len$on_path + len$side, entry_max = len$side,
      col = "channel_width")
    plan <- DBI::dbGetQuery(conn, paste("EXPLAIN", sql))[[1]]
    n <- sub(".*Planned: ", "", grep("Workers Planned", plan, value = TRUE))
    t0 <- proc.time()[["elapsed"]]
    DBI::dbExecute(conn, sql)
    data.frame(wsg = wsg, arm = arm, workers = if (length(n)) n[1] else "0",
               seconds = round(proc.time()[["elapsed"]] - t0, 2))
  }
  for (arm in names(arms)) one(arm) # to warm up; thrown away
  order <- unlist(lapply(seq_len(runs), function(i) {
    if (i %% 2) names(arms) else rev(names(arms))
  }))
  res <- do.call(rbind, lapply(order, one))
  print(stats::aggregate(seconds ~ arm + workers, res, stats::median))
  f <- file.path(out, sprintf("workers_%s.csv", tolower(wsg)))
  utils::write.csv(res, f, row.names = FALSE)
}

if (mode == "cause") {
  for (w in wsgs) cause(w)
} else if (mode == "workers") {
  for (w in wsgs) workers(w)
} else {
  libs <- list(old = Sys.getenv("NR444_OLD"), new = Sys.getenv("NR444_NEW"))
  for (l in libs) stopifnot(dir.exists(file.path(l, "fresh")))
  cat("old", as.character(utils::packageVersion("fresh", libs$old)),
      "new", as.character(utils::packageVersion("fresh", libs$new)), "\n")
  res <- lapply(wsgs, time_one, libs = libs)
  utils::write.csv(do.call(rbind, lapply(res, `[[`, "time")),
                   file.path(out, "times.csv"), row.names = FALSE)
  utils::write.csv(do.call(rbind, lapply(res, `[[`, "same")),
                   file.path(out, "same_rows.csv"), row.names = FALSE)
}
