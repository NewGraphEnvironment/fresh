# One shard of the full suite against one local fwapg, one row per test block.
#   Rscript suite_run.R <port> <shard> <shards> <out.csv>     from a repo root
# Adapted from docker_rebuild_324/suite_run.R: test files are dealt to shards,
# so the shards of a run can go at once (each names its own tables, #279).
a <- commandArgs(TRUE); port <- a[[1]]; k <- as.integer(a[[2]]); n <- as.integer(a[[3]])
Sys.setenv(PGHOST = "localhost", PGPORT = port, PGDATABASE = "fwapg",
           PGUSER = "postgres", PGPASSWORD = "postgres",
           FRESH_PGHOST = "localhost", FRESH_PGPORT = port, FRESH_PGDATABASE = "fwapg",
           FRESH_PGUSER = "postgres", FRESH_PGPASSWORD = "postgres")
Sys.unsetenv(c("PGSERVICE", "PGHOSTADDR", "FRESH_FWAPG_CURRENT", "FRESH_FWAPG_TRIAL"))
suppressMessages(devtools::load_all(quiet = TRUE))
conn <- frs_db_conn()
stopifnot(DBI::dbGetQuery(conn, "SELECT count(*) AS n FROM whse_basemapping.fwa_stream_networks_sp")$n > 4e6)
DBI::dbDisconnect(conn)
f <- sort(sub("^test-(.*)\\.R$", "\\1", list.files("tests/testthat", "^test-.*\\.R$")))
f <- f[(seq_along(f) - 1L) %% n == k - 1L]
testthat::set_max_fails(Inf)
r <- as.data.frame(devtools::test(filter = paste0("^(", paste(f, collapse = "|"), ")$"),
                                  stop_on_failure = FALSE, reporter = "summary"))
r <- r[c("file", "test", "nb", "failed", "skipped", "error", "warning", "passed")]
write.csv(r[order(r$file, r$test, method = "radix"), ], a[[4]], row.names = FALSE)
cat(sprintf("shard %d/%d: %d blocks, %d failed, %d errored, %d skipped\n", k, n, nrow(r),
            sum(r$failed > 0), sum(r$error), sum(r$skipped)))
