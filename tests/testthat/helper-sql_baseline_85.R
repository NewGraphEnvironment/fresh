# Record every statement a fixed set of gradient-break calls sends, for #85's
# baseline of the SQL those calls sent before `exits` existed.
# `data-raw/sql_baseline_85.R` runs this on unedited code and writes
# `fixtures/sql_baseline_85.rds`; `test-sql_baseline_85.R` runs it on the tree
# under test and compares. link calls frs_break_find(classes = ) and reads the
# result as barriers, so the default statements must not move.
#
# The recording connection is helper-sql_baseline_323.R's: it catches every
# DBI call, whichever path sent it. `...` goes to each frs_break_find() call,
# so the test can ask for `exits = FALSE` and `exits = TRUE` over the same set.

sql_baseline_85_record <- function(...) {
  ns <- asNamespace("fresh")
  cols <- c("linear_feature_id", "blue_line_key", "downstream_route_measure",
            "upstream_route_measure", "gradient", "geom")
  record <- function(fn) {
    cn <- .frs323_conn()
    testthat::with_mocked_bindings(
      fn(cn),
      .frs_table_columns = function(conn, table, exclude_generated = FALSE) cols,
      .package = "fresh")
    cn@log$sql
  }
  # link's four access classes (.lnk_resolve_classes()'s default)
  classes <- c("1500" = 0.15, "2000" = 0.20, "2500" = 0.25, "3000" = 0.30)

  list(
    # link's call exactly: .lnk_pipeline_prep_gradient()
    class_link = record(function(cn) {
      ns$frs_break_find(cn, "w.streams_blk", attribute = "gradient",
        classes = classes, to = "w.gradient_barriers_raw", ...)
    }),
    class_options = record(function(cn) {
      ns$frs_break_find(cn, "w.streams", attribute = "gradient",
        classes = classes, to = "w.breaks", blk_filter = FALSE,
        min_length = 100L, distance = 50L, ...)
    }),
    threshold_default = record(function(cn) {
      ns$frs_break_find(cn, "w.streams", attribute = "gradient",
        threshold = 0.05, to = "w.breaks", ...)
    }),
    threshold_options = record(function(cn) {
      ns$frs_break_find(cn, "w.streams", attribute = "gradient",
        threshold = 0.0549, to = "w.breaks", blk_filter = FALSE,
        min_length = 100L, distance = 50L, ...)
    }),
    # The wrapper takes no `exits`, so `...` does not reach it.
    frs_break = record(function(cn) {
      ns$frs_break(cn, "w.streams", to = "w.breaks", attribute = "gradient",
        threshold = 0.05)
    }),
    no_overwrite = record(function(cn) {
      ns$frs_break_find(cn, "w.streams", attribute = "gradient",
        classes = classes, to = "w.breaks", overwrite = FALSE, ...)
    })
  )
}
