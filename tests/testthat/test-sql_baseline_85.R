# #85 adds `exits` to frs_break_find(), FALSE by default. link reads the
# default output as barriers, so the proof is that a default call sends
# exactly the statements unedited code sent, frozen by
# data-raw/sql_baseline_85.R before any function changed.
test_that("default break calls send the SQL frozen before #85", {
  baseline <- readRDS(test_path("fixtures", "sql_baseline_85.rds"))
  now <- sql_baseline_85_record()
  expect_identical(names(now), names(baseline))
  for (k in names(baseline)) {
    expect_identical(now[[k]], baseline[[k]], label = k)
  }
})

test_that("the break baseline records what each call is there for", {
  baseline <- readRDS(test_path("fixtures", "sql_baseline_85.rds"))
  # DROP + CREATE for a find; the wrapper adds frs_break_apply()'s four
  expect_identical(lengths(baseline),
    c(class_link = 2L, class_options = 2L, threshold_default = 2L,
      threshold_options = 2L, frs_break = 6L, no_overwrite = 1L))
  expect_match(baseline$class_link[2], "gradient >= 0.3 THEN 3000",
               fixed = TRUE)
  expect_match(baseline$threshold_default[2], "gradient > 0.05", fixed = TRUE)
  # The changed options are in the text, so the comparison covers them
  for (k in c("class_options", "threshold_options")) {
    expect_no_match(baseline[[k]][2], "s.watershed_key", fixed = TRUE)
    expect_match(baseline[[k]][2], "island_length >= 100", fixed = TRUE)
    expect_match(baseline[[k]][2], "downstream_route_measure + 50",
                 fixed = TRUE)
  }
})
