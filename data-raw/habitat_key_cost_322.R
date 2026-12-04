#!/usr/bin/env Rscript
# What the unique key fresh#322 adds costs, on tables shaped as link builds
# them.
#
#   Rscript data-raw/habitat_key_cost_322.R [out_dir] [source_streams]
#
# source_streams defaults to fresh.streams, a persisted streams table numbered
# 1..n per watershed group (link's shape). Writes <out_dir>/cost.csv
# (committed: timings and row counts, no schema names). Its own tables are
# dropped at the end.
#
#   classify   frs_habitat_classify() of one large group, run A B B A: A with
#              the key (this branch), B with .frs_unique_key_ensure() stubbed
#              out and the target's unique index dropped (main's behaviour).
#              Each run overwrites the previous one's rows, as a resumed link
#              run does.
#   ensure_wait  a second connection's ensure call while a first holds an
#              open overwrite transaction on the same target: it should issue
#              no DDL and not wait.
#   build      the one-time duplicate count and index build on an existing
#              multi-group streams table of a million rows or more.

suppressMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[[1]] else "data-raw/logs/habitat_key_322"
src <- if (length(args) >= 2) args[[2]] else "fresh.streams"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

conn <- frs_db_conn()
withr::defer(DBI::dbDisconnect(conn), envir = globalenv())
invisible(DBI::dbExecute(conn, "SET statement_timeout = 3600000"))
invisible(DBI::dbExecute(conn, "SET lock_timeout = 60000"))

run_id <- paste0("c", format(Sys.time(), "%H%M%S"))
st <- .frs_working(paste0(run_id, "_streams"))
hab <- .frs_working(paste0(run_id, "_habitat"))
big <- .frs_working(paste0(run_id, "_big"))
withr::defer(for (t in c(st, hab, big)) {
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", t))
}, envir = globalenv())

# The group nearest 60,000 rows: large, and a classify of it runs in minutes.
grp <- DBI::dbGetQuery(conn, sprintf(
  "SELECT watershed_group_code AS g, count(*)::int AS n FROM %s
   GROUP BY 1 ORDER BY abs(count(*) - 60000) LIMIT 1", src))
cat("group rows:", grp$n, "\n")
DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %s AS SELECT * FROM %s WHERE watershed_group_code = %s",
  st, src, .frs_quote_string(grp$g)))
DBI::dbExecute(conn, sprintf("ANALYZE %s", st))

params <- frs_params(csv = system.file("extdata",
  "parameters_habitat_thresholds.csv", package = "fresh"), rules_yaml = NULL)
species <- c("BT", "CH", "CO", "SK", "ST")
classify <- function() {
  t0 <- proc.time()[["elapsed"]]
  frs_habitat_classify(conn, table = st, to = hab, species = species,
                       params = params, gate = FALSE, verbose = FALSE)
  proc.time()[["elapsed"]] - t0
}
drop_unique <- function() {
  idx <- DBI::dbGetQuery(conn, sprintf(
    "SELECT indexrelid::regclass::text AS i FROM pg_index
     WHERE indrelid = to_regclass(%s) AND indisunique",
    .frs_quote_string(hab)))$i
  for (i in idx) DBI::dbExecute(conn, sprintf("DROP INDEX %s", i))
}

# Warm-up, not timed: creates the target and caches the source.
classify()
res <- list()
for (arm in c("A", "B", "B", "A")) {
  if (arm == "A") {
    # The key in place before the clock starts: a B arm dropped it, and its
    # one-time build is the `build` measure below, not a per-write cost.
    .frs_unique_key_ensure(conn, hab, "species_code")
    secs <- classify()
  } else {
    drop_unique()
    secs <- testthat::with_mocked_bindings(classify(),
      .frs_unique_key_ensure = function(...) invisible(NULL))
  }
  res[[length(res) + 1]] <- data.frame(measure = "classify", arm = arm,
    n_rows = grp$n * length(species), seconds = secs)
  cat("classify", arm, round(secs, 1), "s\n")
}

# A second connection while the first holds an overwrite transaction open.
conn2 <- frs_db_conn()
DBI::dbExecute(conn2, "SET lock_timeout = 60000")
DBI::dbBegin(conn)
DBI::dbExecute(conn, sprintf(
  "DELETE FROM %s WHERE species_code = 'CO'", hab))
ddl <- 0L
t0 <- proc.time()[["elapsed"]]
testthat::with_mocked_bindings(
  .frs_unique_key_ensure(conn2, hab, "species_code"),
  .frs_db_execute = function(conn, sql) {
    ddl <<- ddl + 1L
    DBI::dbExecute(conn, sql)
  })
wait <- proc.time()[["elapsed"]] - t0
DBI::dbRollback(conn)
DBI::dbDisconnect(conn2)
res[[length(res) + 1]] <- data.frame(measure = "ensure_wait", arm = "A",
  n_rows = NA_real_, seconds = wait)
cat("ensure while another write is open:", round(wait, 3), "s,", ddl, "DDL\n")
if (ddl > 0) stop("the ensure call issued DDL on a keyed table")

# The one-time build on a large existing streams table.
grp_big <- DBI::dbGetQuery(conn, sprintf(
  "SELECT watershed_group_code AS g, count(*) AS n FROM %s GROUP BY 1
   ORDER BY 2 DESC", src))
keep <- grp_big$g[seq_len(which(cumsum(as.numeric(grp_big$n)) >= 1e6)[1])]
DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %s AS SELECT * FROM %s WHERE watershed_group_code IN (%s)",
  big, src, paste(vapply(keep, .frs_quote_string, ""), collapse = ", ")))
n_big <- DBI::dbGetQuery(conn, sprintf("SELECT count(*)::int AS n FROM %s",
                                       big))$n
t0 <- proc.time()[["elapsed"]]
.frs_unique_key_ensure(conn, big)
build <- proc.time()[["elapsed"]] - t0
res[[length(res) + 1]] <- data.frame(measure = "build", arm = "A",
  n_rows = n_big, seconds = build)
cat("one-time build on", n_big, "rows:", round(build, 1), "s\n")

out <- do.call(rbind, res)
print(out)
utils::write.csv(out, file.path(out_dir, "cost.csv"), row.names = FALSE)
