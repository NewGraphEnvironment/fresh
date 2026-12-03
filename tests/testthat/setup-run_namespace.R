# Drop whatever this run left under its table prefix in `working` (#279), and
# the run's own schema from local_frs_test_schema() (#310), and say which
# those were: each one is a test that skipped its teardown.
# Through frs_db_conn() only: no test on the FRESH_PG* local_fwapg()
# connection writes to `working`. One that does would need sweeping there too.
#
# A run that is killed (a timeout, Ctrl-C, a stopped mutation sweep) never
# reaches this, and its names are never reused, so its tables stay. The
# CLAUDE.md testing section has the query that finds them.
withr::defer({
  conn <- tryCatch(frs_db_conn(), error = function(e) NULL)
  if (!is.null(conn)) {
    left <- tryCatch(frs_test_sweep(conn), error = function(e) {
      message("per-run table sweep failed: ", conditionMessage(e))
      character()
    })
    left_schema <- tryCatch(frs_test_sweep_schema(conn), error = function(e) {
      message("per-run schema sweep failed: ", conditionMessage(e))
      character()
    })
    DBI::dbDisconnect(conn)
    if (length(left)) {
      message("tests left ", length(left), " table(s) named for run ",
              frs_test_run_id, " in the working schema and they were dropped: ",
              paste(left, collapse = ", "))
    }
    if (length(left_schema)) {
      message("tests left the run's schema ", left_schema,
              " (local_frs_test_schema()) and it was dropped")
    }
  }
}, testthat::teardown_env())
