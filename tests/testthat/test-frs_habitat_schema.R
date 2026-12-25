# frs_habitat()'s scratch tables follow options(fresh.schema_working) (#310),
# in watershed-group mode too, where the tables are named after the group and
# cannot carry the run id. local_frs_test_schema() gives the run a schema of
# its own, so the group-named tables are this run's alone.
#
# The AOI is the Burton Creek subtree test-frs_habitat.R uses. With `wsg`
# and a character `aoi` together the job is a subset of the group, so it is
# small, while its tables are still named after the group.

burton <- "100.190442.999098.995997.058910.432966"
burton_aoi <- sprintf("wscode_ltree <@ '%s'::ltree", burton)

burton_wsg <- function(conn) {
  sql <- paste("SELECT DISTINCT watershed_group_code AS w",
               "FROM whse_basemapping.fwa_stream_networks_sp WHERE",
               burton_aoi)
  w <- DBI::dbGetQuery(conn, sql)$w
  if (length(w) != 1L) {
    testthat::skip(sprintf("Burton Creek subtree spans %d groups here", length(w)))
  }
  w
}

schema_tables <- function(conn, schema) {
  sql <- paste("SELECT table_name FROM information_schema.tables",
               "WHERE table_schema =", DBI::dbQuoteString(conn, schema),
               "ORDER BY table_name")
  DBI::dbGetQuery(conn, sql)$table_name
}

test_that("frs_habitat() in wsg mode writes its tables to the working schema", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  schema <- local_frs_test_schema()
  wsg <- burton_wsg(conn)

  res <- frs_habitat(conn, wsg = wsg, aoi = burton_aoi, species = "CO",
                     to_streams = NULL, to_habitat = NULL, verbose = FALSE)
  expect_gt(res$n_segments, 0L)

  tbls <- schema_tables(conn, schema)
  w <- tolower(wsg)
  expect_true(paste0("streams_", w) %in% tbls, info = paste(tbls, collapse = ","))
  expect_true(paste0("streams_", w, "_habitat") %in% tbls,
              info = paste(tbls, collapse = ","))
})

test_that("frs_habitat() workers write to the caller's working schema", {
  # The mirai job body calls library(fresh), so a daemon runs the INSTALLED
  # fresh, not the one load_all() has loaded, and frs_habitat() resets any
  # daemons a test starts. The case can only run where the installed fresh is
  # this branch's: devtools::check(), or an install into a temporary library
  # run with
  #   R_LIBS=<lib> Rscript -e 'testthat::test_file(
  #     "tests/testthat/test-frs_habitat_schema.R", package = "fresh",
  #     load_package = "installed")'
  skip_if_not(.frs_db_available(), "DB not available")
  skip_if_not_installed("mirai")
  mirai::daemons(1)
  # The job body passes what this branch's functions take, so probe for the
  # newest of them (#85's exits): an older install would refuse the argument.
  probe <- function() {
    m <- mirai::mirai(exists(".frs_break_exit_sql", asNamespace("fresh")))
    isTRUE(m[])
  }
  has_branch <- tryCatch(probe(), error = function(e) FALSE)
  mirai::daemons(0)
  skip_if_not(has_branch,
              "a mirai daemon loads an installed fresh without #85")

  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  schema <- local_frs_test_schema()
  wsg <- burton_wsg(conn)

  res <- frs_habitat(conn, wsg = wsg, aoi = burton_aoi, species = "CO",
                     to_streams = NULL, to_habitat = NULL, workers = 2,
                     password = Sys.getenv("PGPASSWORD"), verbose = FALSE)
  expect_gt(res$n_segments, 0L)

  tbls <- schema_tables(conn, schema)
  w <- tolower(wsg)
  expect_true(paste0("streams_", w) %in% tbls, info = paste(tbls, collapse = ","))
  expect_true(paste0("streams_", w, "_habitat") %in% tbls,
              info = paste(tbls, collapse = ","))
})

test_that("with the option unset, frs_habitat() writes to working", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  withr::local_options(fresh.schema_working = NULL)
  streams <- frs_test_label_tbl("schema_dflt")
  # add = TRUE: a bare on.exit() would replace the restore
  # withr::local_options() registered, and the option would stay NULL.
  on.exit({
    for (tbl in c(streams, paste0(streams, "_habitat"))) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", tbl))
    }
    DBI::dbDisconnect(conn)
  }, add = TRUE)

  frs_habitat(conn, aoi = burton_aoi, species = "CO",
              label = frs_test_label("schema_dflt"),
              to_streams = NULL, to_habitat = NULL, verbose = FALSE)

  p <- frs_test_tbl_parts(streams)
  sql <- paste("SELECT count(*)::int AS n FROM information_schema.tables",
               "WHERE table_schema =", DBI::dbQuoteString(conn, p$schema),
               "AND table_name =", DBI::dbQuoteString(conn, p$table))
  n <- DBI::dbGetQuery(conn, sql)$n
  expect_identical(n, 1L)
})

# Two subtrees in two watershed groups: one AOI, two jobs.
two_group_aoi <- sprintf("(%s OR wscode_ltree <@ '%s'::ltree)", burton_aoi,
                         "100.190442.999098.995997.088471.347746")
two_groups <- function(conn) {
  DBI::dbGetQuery(conn, paste(
    "SELECT DISTINCT watershed_group_code AS w",
    "FROM whse_basemapping.fwa_stream_networks_sp WHERE", two_group_aoi))$w
}

# Make `hab` a table from before rows carried the measures, holding three rows
# of a species the next run does not classify.
habitat_older <- function(conn, hab) {
  DBI::dbExecute(conn, sprintf("DELETE FROM %s WHERE species_code = 'BT'", hab))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %1$s SELECT (jsonb_populate_record(t,
       '{\"species_code\": \"BT\"}')).* FROM %1$s t
     WHERE ctid = ANY(ARRAY(SELECT ctid FROM %1$s
       ORDER BY linear_feature_id, id_segment LIMIT 3))", hab))
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s
    DROP COLUMN downstream_route_measure, DROP COLUMN upstream_route_measure",
    hab))
}

# Every message a call raises, as text.
messages_of <- function(expr) {
  said <- character()
  withCallingHandlers(expr, message = function(m) {
    said <<- c(said, conditionMessage(m))
    invokeRestart("muffleMessage")
  })
  said
}

test_that("a run of several jobs counts the rows left without measures once", {
  # fresh#322: each job rewrites its own group, so a count taken as the first
  # one ends would hold the second group's rows too.
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  schema <- local_frs_test_schema()
  groups <- two_groups(conn)
  skip_if_not(length(groups) == 2L, "the two subtrees are not two groups here")
  hab <- paste0(schema, ".hab_older")
  run <- function() {
    frs_habitat(conn, wsg = groups, aoi = two_group_aoi, species = "CO",
                to_streams = NULL, to_habitat = hab, verbose = FALSE)
  }
  expect_length(messages_of(run()), 0)
  habitat_older(conn, hab)
  said <- messages_of(run())
  expect_length(said, 1)
  expect_match(said, "3 row(s) in it", fixed = TRUE)
})

test_that("two workers write two groups into one shared habitat table", {
  # fresh#322: two jobs writing one shared habitat table, each ensuring its
  # unique keys. Runs the INSTALLED fresh, as the test above does; see there
  # for the install-and-run recipe.
  skip_if_not(.frs_db_available(), "DB not available")
  skip_if_not_installed("mirai")
  mirai::daemons(1)
  has_branch <- tryCatch({
    m <- mirai::mirai(exists(".frs_extent_pair", asNamespace("fresh")))
    isTRUE(m[])
  }, error = function(e) FALSE)
  mirai::daemons(0)
  skip_if_not(has_branch, "a mirai daemon loads an installed fresh without the extent key of #322")

  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  schema <- local_frs_test_schema()
  groups <- two_groups(conn)
  skip_if_not(length(groups) == 2L, "the two subtrees are not two groups here")
  hab <- paste0(schema, ".hab_shared")

  run <- function() {
    frs_habitat(conn, wsg = groups, aoi = two_group_aoi, species = "CO",
                to_streams = NULL, to_habitat = hab, workers = 2,
                password = Sys.getenv("PGPASSWORD"), verbose = FALSE)
  }
  res <- run()
  expect_gt(sum(res$n_segments), 0L)
  got <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(DISTINCT watershed_group_code)::int AS g FROM %s", hab))$g
  expect_identical(got, 2L)
  # The two unique keys of fresh#322 are in place on the shared table, and
  # every row of both jobs carries its extent.
  key <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM pg_index i
      WHERE i.indrelid = to_regclass('%s') AND i.indisunique", hab))$n
  expect_identical(key, 2L)
  expect_identical(DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s WHERE downstream_route_measure IS NULL
       OR upstream_route_measure IS NULL OR linear_feature_id IS NULL",
    hab))$n, 0L)

  # What a worker says reaches nobody, so the run counts the rows left
  # without measures itself.
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  habitat_older(conn, hab)
  said <- messages_of(run())
  expect_length(said, 1)
  expect_match(said, "3 row(s) in it", fixed = TRUE)
})
