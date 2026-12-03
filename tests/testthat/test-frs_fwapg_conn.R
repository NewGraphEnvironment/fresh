# frs_fwapg_conn() must reach the database FRESH_PGHOST names and nothing
# else (#311). libpq reads PGHOSTADDR, and a PGSERVICE entry's hostaddr, ahead
# of `host` for the address it connects to, so either would send a migration
# trial to whatever that address is while FRESH_PGHOST says otherwise.
#
# The probe: point the redirect at a listener that is really there
# (127.0.0.1, the FRESH_PG* port and credentials) and FRESH_PGHOST at a name
# that cannot resolve. A helper that honours the redirect connects; one that
# ignores it fails to resolve the name. Without that listener the test could
# not fail either way, so it skips.

fwapg_probe_127 <- function() {
  conn <- tryCatch(
    do.call(DBI::dbConnect, c(list(
      RPostgres::Postgres(),
      host = "127.0.0.1",
      port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
      dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
      user = Sys.getenv("FRESH_PGUSER", "postgres"),
      password = Sys.getenv("FRESH_PGPASSWORD", "postgres")
    ), fresh:::.frs_conn_bounds())),
    error = function(e) NULL
  )
  if (is.null(conn)) return(FALSE)
  DBI::dbDisconnect(conn)
  TRUE
}

skip_unless_fwapg_127 <- function() {
  testthat::skip_on_ci()
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("RPostgres")
  testthat::skip_if_not(fwapg_probe_127(),
                        "no fwapg listener on 127.0.0.1 to redirect to")
}

# Expect frs_fwapg_conn() to fail on resolving FRESH_PGHOST. A connection
# wrongly made is closed before the expectation fails.
expect_host_resolution_error <- function() {
  conn <- NULL
  err <- tryCatch({
    conn <- frs_fwapg_conn()
    NULL
  }, error = function(e) conditionMessage(e))
  if (!is.null(conn)) DBI::dbDisconnect(conn)
  testthat::expect_false(is.null(err),
                         info = "frs_fwapg_conn() connected through the redirect")
  testthat::expect_match(
    if (is.null(err)) "" else err,
    "nonexistent\\.invalid|could not translate host name"
  )
}

test_that("frs_fwapg_conn() ignores PGHOSTADDR", {
  skip_unless_fwapg_127()
  withr::local_envvar(c(PGHOSTADDR = "127.0.0.1",
                        PGSERVICE = NA,
                        FRESH_PGHOST = "nonexistent.invalid"))
  expect_host_resolution_error()
})

test_that("frs_fwapg_conn() ignores a PGSERVICE entry's hostaddr", {
  skip_unless_fwapg_127()
  svc <- withr::local_tempfile(fileext = ".conf")
  writeLines(c("[frs_redirect]", "hostaddr=127.0.0.1"), svc)
  withr::local_envvar(c(PGHOSTADDR = NA,
                        PGSERVICEFILE = svc,
                        PGSERVICE = "frs_redirect",
                        FRESH_PGHOST = "nonexistent.invalid"))
  expect_host_resolution_error()
})
