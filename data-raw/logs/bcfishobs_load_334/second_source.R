# The line_interpolate_point error of fwa_slicewatershedatpoint() (#336): is it
# there on the scratch build (port 5433, fwapg newgraph), and does the rework
# end it? The rework is applied in a transaction that is rolled back.
#   Rscript second_source.R <path to the rework's 202610240132__indexpoint_tiebreak.sql>
devtools::load_all(quiet = TRUE)
con <- DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = 5433L, dbname = "fwapg",
                      user = "postgres", password = "postgres")
at <- data.frame(blk = c(355995099L, 359008581L, 360238943L, 356371237L),
                 m = c(617.995870748357, 53.59204243873515, 428.4865526855768, 468.7576561052412))
probe <- function(state) {
  for (i in seq_len(nrow(at))) {
    DBI::dbExecute(con, "SAVEPOINT s")
    r <- tryCatch(paste(nrow(frs_watershed_at_measure(con, at$blk[i], at$m[i])), "row(s)"),
                  error = function(e) regmatches(conditionMessage(e), regexpr("ERROR:[^\n]*", conditionMessage(e))))
    DBI::dbExecute(con, "ROLLBACK TO SAVEPOINT s")
    cat(sprintf("%-10s %d at %.17g: %s\n", state, at$blk[i], at$m[i], r))
  }
}
invisible(DBI::dbBegin(con))
probe("committed")
invisible(DBI::dbRollback(con))
local({
  frs_migration_trial(con, commandArgs(TRUE)[1])
  probe("rework")
})
DBI::dbDisconnect(con)
