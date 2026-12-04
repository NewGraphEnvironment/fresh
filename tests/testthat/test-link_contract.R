# The fresh internals link reaches through getFromNamespace() (fresh#329).
# A change here breaks a link run: change link's list of internals with it.
# No database: each shape is one a link call site reads.

source(test_path("link_internals.R"), local = TRUE)

test_that("the list of internals link calls is the four link names", {
  want <- c(".frs_run_connectivity", ".frs_habitat_models",
            ".frs_near_river_specs", ".frs_sql_num")
  expect_identical(sort(names(frs_link_internals)), sort(want))
})

test_that("each internal link calls keeps its formals, in order", {
  ns <- asNamespace("fresh")
  for (fn in names(frs_link_internals)) {
    expect_true(exists(fn, envir = ns, inherits = FALSE), info = fn)
    expect_identical(names(formals(get(fn, envir = ns))),
                     frs_link_internals[[fn]], info = fn)
  }
})

test_that(".frs_habitat_models returns one cw / mad string per group", {
  # link: .lnk_wsg_model() unnames it and takes it as one model per group.
  pm <- data.frame(watershed_group_code = c("BULK", "MORR"),
                   model = c("mad", "cw"))
  m <- .frs_habitat_models(c("BULK", "MORR", "ELKR"), pm)
  expect_type(m, "character")
  expect_length(m, 3L)
  expect_identical(unname(m), c("mad", "cw", "cw"))
  m0 <- .frs_habitat_models(character(0), pm)
  expect_type(m0, "character")
  expect_length(m0, 0L)
})

test_that(".frs_near_river_specs returns typed measure, threshold, distance_max", {
  # link: .lnk_near_river_pairs(), called with both models on its persist path.
  rule <- list(near_river = list(discharge_min = 3, distance_max = 500))
  params <- list(CH = list(rules = list(rear = list(rule))))
  specs <- .frs_near_river_specs(params, "CH", c("cw", "mad"))
  expect_s3_class(specs, "data.frame")
  expect_identical(names(specs), c("measure", "threshold", "distance_max"))
  expect_type(specs$measure, "character")
  expect_type(specs$threshold, "double")
  expect_type(specs$distance_max, "double")
  expect_gt(nrow(specs), 0L)
  none <- .frs_near_river_specs(list(CO = list(rules = list())), "CO",
                                c("cw", "mad"))
  expect_identical(nrow(none), 0L)
  expect_identical(names(none), c("measure", "threshold", "distance_max"))
  expect_type(none$measure, "character")
  expect_type(none$threshold, "double")
  expect_type(none$distance_max, "double")
})

test_that(".frs_sql_num returns one SQL literal for a scalar", {
  # link: .lnk_near_river_pair_sets() calls it through vapply(..., "").
  expect_identical(.frs_sql_num(500), "500")
  expect_identical(.frs_sql_num(0.05), "0.05")
  expect_identical(.frs_sql_num(Inf), "'Infinity'::double precision")
  expect_identical(.frs_sql_num(-Inf), "'-Infinity'::double precision")
  expect_identical(vapply(c(1, Inf), .frs_sql_num, ""),
                   c("1", "'Infinity'::double precision"))
})

test_that(".frs_run_connectivity forwards every argument to frs_habitat_connect", {
  # link: lnk_pipeline_connect() ignores the return value, so only the
  # forwarding is pinned. The first six go by position, so the callee's first
  # six formals are pinned too: the mock below takes `...` and cannot see them.
  # Read before mocking: inside local_mocked_bindings() the name is the mock.
  real <- names(formals(frs_habitat_connect))
  expect_identical(real[1:6],
                   c("conn", "table", "habitat", "species", "params",
                     "params_fresh"))
  seen <- NULL
  local_mocked_bindings(frs_habitat_connect = function(...) {
    seen <<- list(...)
    invisible(NULL)
  })
  .frs_run_connectivity("conn", table = "s.streams",
                        habitat = "s.streams_habitat", species = "CO",
                        params = list(p = 1), params_fresh = list(f = 2),
                        verbose = FALSE)
  expect_identical(unname(seen[1:6]),
                   list("conn", "s.streams", "s.streams_habitat", "CO",
                        list(p = 1), list(f = 2)))
  expect_identical(seen$verbose, FALSE)
  # Every name the mock took must be one the real callee accepts.
  passed <- setdiff(names(seen), "")
  expect_identical(passed, "verbose")
  expect_true(all(passed %in% real))
})
