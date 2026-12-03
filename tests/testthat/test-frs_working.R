# The working schema is an option (#310): `fresh.schema_working`, default
# "working", read through .frs_working(). No database.

test_that(".frs_working() names a table in the working schema", {
  withr::local_options(fresh.schema_working = NULL)
  expect_identical(.frs_working("breaks"), "working.breaks")
  withr::local_options(fresh.schema_working = "frs_t1a2b3c")
  expect_identical(.frs_working("breaks"), "frs_t1a2b3c.breaks")
  expect_identical(.frs_working("streams_bulk_co"), "frs_t1a2b3c.streams_bulk_co")
})

test_that(".frs_working() refuses a schema that is not a bare identifier", {
  # Every site pastes the schema into SQL unquoted.
  bad <- list("a.b", "A", "x; drop", "", NA_character_, c("a", "b"), 1,
              "1abc", strrep("a", 64))
  for (b in bad) {
    withr::local_options(fresh.schema_working = b)
    expect_error(.frs_working("x"), "fresh.schema_working",
                 info = paste(deparse(b), collapse = ""))
  }
})

test_that("the default `to` of each scratch writer follows the option", {
  withr::local_options(fresh.schema_working = "frs_tq")
  fns <- c(frs_break_find = "breaks", frs_break = "breaks",
           frs_feature_find = "features", frs_feature_index = "feature_index",
           frs_barriers_minimal = "barriers_minimal",
           frs_habitat_access = "breaks_access")
  for (f in names(fns)) {
    to <- eval(formals(get(f, asNamespace("fresh")))$to,
               envir = asNamespace("fresh"))
    expect_identical(to, paste0("frs_tq.", fns[[f]]), info = f)
  }
})

test_that("no function in the namespace hardcodes the working schema", {
  # Over the namespace, not R/: under R CMD check there is no R/, and a scan
  # of it would count zero over zero. A deparse holds no roxygen or comments,
  # so prose that names `working.` is not seen; code that builds the name is.
  ns <- asNamespace("fresh")
  hits <- character()
  n_scanned <- 0L
  for (f in ls(ns, all.names = TRUE)) {
    fn <- get(f, envir = ns)
    if (!is.function(fn)) next
    n_scanned <- n_scanned + 1L
    txt <- c(deparse(formals(fn)), deparse(body(fn)))
    if (any(grepl("working\\.", txt))) hits <- c(hits, f)
  }
  # Positive controls: the walk saw functions, and the pattern catches a
  # hardcoded name in a deparse.
  expect_gt(n_scanned, 100L)
  expect_true(any(grepl("working\\.", deparse(function() "working.x"))))
  msg <- paste("hardcoded working schema in:", paste(hits, collapse = ", "))
  expect(length(hits) == 0L, msg)
})
