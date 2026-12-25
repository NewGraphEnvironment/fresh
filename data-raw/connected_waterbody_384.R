# Does `rearing_segs AS MATERIALIZED` make the connected-waterbody spawning
# statement faster (#384)? And which insert of the lake / wetland bucket step
# is slow on a whole group (#355)?
#
#   Rscript data-raw/connected_waterbody_384.R count
#     Segments in lakes and reservoirs at or above the SK and KO floor, per
#     watershed group. A shortlist: the rearing rows `build` counts decide.
#   Rscript data-raw/connected_waterbody_384.R build <GROUP>
#     frs_habitat() for SK and KO up to the statement, in a schema of its own
#     (frs_cw384_<group>), and the rows that enter it. Builds may run side by
#     side.
#   Rscript data-raw/connected_waterbody_384.R time <GROUP> <SK|KO>
#     Both texts on one built group, lake_adjacent on and off. Run one at a
#     time, with nothing else on the database.
#   Rscript data-raw/connected_waterbody_384.R explain <GROUP> <SK|KO>
#     One EXPLAIN (ANALYZE, BUFFERS) per text, for each lake_adjacent setting.
#   Rscript data-raw/connected_waterbody_384.R bucket [build]
#     Bulkley for BT, segmented at the gradients of BT, CH, CO and ST: each
#     insert into the bucket step's key table, for lake and wetland rearing.
#     `build` makes the input; without it, times, with nothing else running.
#   Rscript data-raw/connected_waterbody_384.R drop <GROUP>
#     Drops the group's schema. Run it once a group's timings are in.
#
# `present` in the logs is the text fresh sent before #384, with rearing_segs
# inlined; `materialized` is the one it sends since.
#
# The statement timed is the one .frs_connected_waterbody() sends: the function
# is called with its executor recording instead of running. It reads the
# pipeline's own tables and indexes, and each run inserts into a new, empty
# target. Logs go to data-raw/logs/connected_waterbody_384/. Point PG* at a
# database fwapg built.
args <- commandArgs(trailingOnly = TRUE)
mode <- args[1]
stopifnot(mode %in% c("count", "build", "time", "explain", "bucket", "drop"))
suppressMessages(pkgload::load_all(".", quiet = TRUE))
dir_log <- "data-raw/logs/connected_waterbody_384"
dir.create(dir_log, showWarnings = FALSE, recursive = TRUE)
conn <- frs_db_conn()
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
x <- function(sql) invisible(DBI::dbExecute(conn, sql))
x("SET client_min_messages TO warning")
x("SET statement_timeout TO '20min'")

save_csv <- function(d, name) {
  utils::write.csv(d, file.path(dir_log, paste0(name, ".csv")), row.names = FALSE)
  print(d, row.names = FALSE)
}
# What else is running, beside every timing.
others <- function() q(
  "SELECT count(*)::int AS n FROM pg_stat_activity
   WHERE state = 'active' AND pid <> pg_backend_pid()
     AND backend_type = 'client backend'")$n
load1 <- function() {
  as.numeric(sub(".*averages?: *([0-9.]+).*", "\\1", system("uptime", intern = TRUE)))
}
secs <- function(expr) {
  t0 <- Sys.time()
  force(expr)
  as.numeric(difftime(Sys.time(), t0, units = "secs"))
}

rules <- frs_params(csv = system.file("extdata",
  "parameters_habitat_thresholds.csv", package = "fresh"))
params_fresh <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
                                            package = "fresh"))

if (mode == "count") {
  floors <- vapply(c("SK", "KO"), function(sp) .frs_rule_ha_min(
    .frs_find_waterbody_rule(rules[[sp]]$rules$rear, "L")), numeric(1))
  stopifnot(length(unique(floors)) == 1L)
  poly <- paste(sprintf("SELECT waterbody_key FROM %s WHERE area_ha >= %s",
                        .frs_waterbody_tables("L"), .frs_sql_num(floors[[1]])),
                collapse = " UNION ")
  d <- q("SELECT s.watershed_group_code AS wsg, count(*)::int AS n_segments,
                 count(DISTINCT s.waterbody_key)::int AS n_waterbodies
          FROM whse_basemapping.fwa_stream_networks_sp s
          JOIN (%s) p USING (waterbody_key) GROUP BY 1 ORDER BY 2 DESC, 1", poly)
  pres <- utils::read.csv(system.file("extdata", "wsg_species_presence.csv",
                                      package = "fresh"))
  d$sk_present <- d$wsg %in% pres$watershed_group_code[pres$sk %in% c("t", TRUE)]
  d$floor_ha <- floors[[1]]
  save_csv(d[d$sk_present, ], "groups")
}

wsg <- if (mode == "bucket") "BULK" else args[2]
if (mode != "count") {
  stopifnot(grepl("^[A-Z]{4}$", wsg))
  schema <- paste0("frs_cw384_", tolower(wsg))
  options(fresh.schema_working = schema)
  streams <- .frs_working(paste0("streams_", tolower(wsg)))
  habitat <- paste0(streams, "_habitat")
}

# The pipeline with the statement's own step left out, so the tables hold the
# rows as they enter it.
build <- function(species, breaks_gradient = NULL) {
  x(sprintf("CREATE SCHEMA %s", schema))
  testthat::with_mocked_bindings(
    frs_habitat(conn, wsg, species = species, breaks_gradient = breaks_gradient,
                verbose = FALSE),
    .frs_connected_waterbody = function(...) invisible(NULL),
    .frs_bucket_connected = function(...) invisible(NULL),
    .package = "fresh")
  x(sprintf("ANALYZE %s", streams))
  x(sprintf("ANALYZE %s", habitat))
}

if (mode == "build") {
  s <- secs(build(c("SK", "KO")))
  d <- q("SELECT '%s' AS wsg, species_code,
            (SELECT count(*)::int FROM %s) AS n_segments,
            count(*) FILTER (WHERE rearing)::int AS n_rearing,
            count(*) FILTER (WHERE spawning)::int AS n_spawning
          FROM %s GROUP BY species_code ORDER BY species_code",
         wsg, streams, habitat)
  d$build_s <- round(s)
  save_csv(d, paste0("inputs_", tolower(wsg)))
  idx <- q("SELECT tablename, indexdef FROM pg_indexes WHERE schemaname = '%s'
              AND tablename IN ('%s', '%s') ORDER BY 1, 2", schema,
           sub(".*[.]", "", streams), sub(".*[.]", "", habitat))
  utils::write.csv(idx, file.path(dir_log,
    sprintf("indexes_%s.csv", tolower(wsg))), row.names = FALSE)
}

# The two texts of the statement for one species and setting, from the function
# itself, with the arguments the connectivity step gives it.
texts <- function(sp, lake_adjacent) {
  call_args <- NULL
  testthat::with_mocked_bindings(
    frs_habitat_connect(conn, streams, habitat, sp, rules, params_fresh,
                        verbose = FALSE),
    frs_cluster = function(...) invisible(NULL),
    .frs_connected_waterbody = function(...) call_args <<- list(...),
    .package = "fresh")
  call_args$lake_adjacent <- lake_adjacent
  sent <- character(0)
  testthat::with_mocked_bindings(
    do.call(.frs_connected_waterbody, call_args),
    .frs_db_execute = function(conn, sql, ...) {
      sent <<- c(sent, sql)
      0L
    },
    .frs_trace_downstream = function(...) invisible(NULL),
    .package = "fresh")
  sent <- sent[grepl("rearing_segs AS", sent)]
  stopifnot(length(sent) == 1L)
  # fresh sends the materialized text since #384; `present` is the one before.
  present <- sub("rearing_segs AS MATERIALIZED (", "rearing_segs AS (", sent,
                 fixed = TRUE)
  mat <- sub("rearing_segs AS (", "rearing_segs AS MATERIALIZED (", present,
             fixed = TRUE)
  stopifnot(!identical(mat, present))
  list(present = present, materialized = mat,
       target = sub("^\\s*INSERT INTO (\\S+).*", "\\1", present))
}
new_target <- function(t) {
  x(sprintf("DROP TABLE IF EXISTS %s", t))
  x(sprintf("CREATE TEMP TABLE %s (id_segment integer)", t))
}

if (mode == "time") {
  sp <- args[3]
  stopifnot(sp %in% c("SK", "KO"))
  out <- list()
  for (la in c(TRUE, FALSE)) {
    tx <- texts(sp, la)
    kept <- list()
    order <- c("present", "materialized",                    # discarded
               rep(c("present", "materialized", "materialized", "present"), 2))
    for (i in seq_along(order)) {
      arm <- order[i]
      new_target(tx$target)
      n_oth <- others()
      l1 <- load1()
      s <- secs(x(tx[[arm]]))
      kept[[i]] <- sort(q("SELECT id_segment FROM %s", tx$target)$id_segment)
      out[[length(out) + 1L]] <- data.frame(wsg = wsg, species = sp,
        lake_adjacent = la, run = i - 2L, arm = arm, warm_up = i <= 2L,
        secs = round(s, 3), n_kept = length(kept[[i]]),
        others_before = n_oth, others_after = others(), load1 = l1)
    }
    # Every run of both texts keeps the same segments, and some.
    stopifnot(length(kept[[1]]) > 0L,
              all(vapply(kept, identical, logical(1), kept[[1]])))
  }
  save_csv(do.call(rbind, out), sprintf("times_%s_%s", tolower(wsg), tolower(sp)))
}

if (mode == "explain") {
  sp <- args[3]
  for (la in c(TRUE, FALSE)) {
    tx <- texts(sp, la)
    for (arm in c("present", "materialized")) {
      new_target(tx$target)
      p <- q("%s", paste("EXPLAIN (ANALYZE, BUFFERS)", tx[[arm]]))[[1]]
      f <- sprintf("plan_%s_%s_%s_%s.txt", tolower(wsg), tolower(sp),
                   if (la) "lake_adjacent" else "relaxed", arm)
      writeLines(p, file.path(dir_log, f))
      cat(f, utils::tail(p, 1), "\n")
    }
  }
}

if (mode == "bucket") {
  sps <- c("BT", "CH", "CO", "ST")
  if (identical(args[2], "build")) {
    grads <- unlist(lapply(rules[sps], function(p) c(p$spawn_gradient_max,
                                                     p$rear_gradient_max)))
    acc <- params_fresh$access_gradient_max[params_fresh$species_code %in% sps]
    build("BT", sort(unique(c(grads[!is.na(grads)], acc))))
    quit(save = "no")
  }
  flags <- "lake_rearing, wetland_rearing"
  # The step clears flags, so each pass starts from them as they entered it,
  # kept from the first run on a build.
  x(sprintf("CREATE TABLE IF NOT EXISTS %s.entry AS SELECT id_segment, %s FROM %s",
            schema, flags, habitat))
  restore <- function() {
    x(sprintf("UPDATE %s h SET lake_rearing = e.lake_rearing,
                 wetland_rearing = e.wetland_rearing
               FROM %s.entry e WHERE e.id_segment = h.id_segment",
              habitat, schema))
    x(sprintf("ANALYZE %s", habitat))
  }
  restore()
  out <- list()
  slow <- NULL
  for (col in c("lake_rearing", "wetland_rearing")) {
    real <- .frs_db_execute
    k <- 0L
    testthat::with_mocked_bindings(
      .frs_bucket_connected(conn, streams, habitat, species = "BT",
        column = col, distance_max = 10000, verbose = FALSE),
      .frs_db_execute = function(conn, sql, ...) {
        n_oth <- others()
        l1 <- load1()
        r <- NULL
        s <- secs(r <- real(conn, sql, ...))
        is_key <- grepl("^\\s*INSERT INTO pg_temp.frs_bkt_keys_", sql)
        if (is_key) k <<- k + 1L
        out[[length(out) + 1L]] <<- data.frame(column = col,
          statement = if (is_key) paste("keys insert", k) else
            substr(gsub("\\s+", " ", sql), 1, 60),
          secs = round(s, 3), others = n_oth, load1 = l1)
        if (is_key && s > max(0, slow$secs)) {
          slow <<- list(secs = s, column = col, k = k)
        }
        r
      }, .package = "fresh")
  }
  save_csv(do.call(rbind, out), "bucket_bulk_bt")
  print(q("SELECT (SELECT count(*)::int FROM %s) AS n_segments,
             count(*) FILTER (WHERE lake_rearing)::int AS n_lake,
             count(*) FILTER (WHERE wetland_rearing)::int AS n_wetland
           FROM %s.entry", streams, schema))
  # The slowest key insert's plan, on the flags as they entered the step.
  restore()
  k <- 0L
  testthat::with_mocked_bindings(
    .frs_bucket_connected(conn, streams, habitat, species = "BT",
      column = slow$column, distance_max = 10000, verbose = FALSE),
    .frs_db_execute = function(conn, sql, ...) {
      if (grepl("^\\s*INSERT INTO pg_temp.frs_bkt_keys_", sql)) {
        k <<- k + 1L
        if (k == slow$k) {
          p <- DBI::dbGetQuery(conn, paste("EXPLAIN (ANALYZE, BUFFERS)", sql))[[1]]
          writeLines(c(sprintf("-- %s, keys insert %d", slow$column, k), p),
                     file.path(dir_log, "plan_bucket_slowest.txt"))
          return(0L)
        }
      }
      real(conn, sql, ...)
    }, .package = "fresh")
}

if (mode == "drop") x(sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
DBI::dbDisconnect(conn)
