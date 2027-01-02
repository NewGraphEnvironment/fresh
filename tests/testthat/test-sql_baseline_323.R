# #323 adds arguments to frs_habitat_overlay(), frs_cluster() and the
# connectivity step, each defaulting to today's behaviour. The proof is that a
# default call sends exactly the statements unedited code sent, frozen by
# data-raw/sql_baseline_323.R before any function changed. Recorded again for
# #428, which adds one line to the cluster's upstream check on purpose; that
# script's header says what moved.
test_that("default calls send the frozen SQL (#323, #428)", {
  baseline <- readRDS(test_path("fixtures", "sql_baseline_323.rds"))
  now <- sql_baseline_323_record()
  expect_identical(names(now), names(baseline))
  for (k in names(baseline)) {
    expect_identical(now[[k]], baseline[[k]], label = k)
  }
})

test_that("the baseline records something for every call", {
  baseline <- readRDS(test_path("fixtures", "sql_baseline_323.rds"))
  expect_true(all(lengths(baseline) > 0))
  # "both" sends its phase 2 and 3 through DBI::dbGetQuery(): the recorder
  # must have caught them, or the comparison is blind to those two statements.
  both <- baseline$cluster_both_lfid
  expect_true(any(grepl("SELECT DISTINCT cm.cluster_id", both, fixed = TRUE)))
  expect_true(any(grepl("COALESCE(h2.spawning, false)", both, fixed = TRUE)))
})
