# The exports link calls in place of the internals it once took by name
# (fresh#365, #387): their arguments, in order, and what they answer. No
# database.

lx_params <- function() {
  list(
    CH = list(rules = list(rear = list(
      list(near_river = list(discharge_min = 3, distance_max = 500)),
      list(near_river = list(channel_width_min = 15.0412345678912,
                             distance_max = 1000))))),
    CO = list(rules = list(spawn = list(
      list(near_river = list(stream_order_min = 5, distance_max = 500))))))
}

test_that("the three functions are exported, with these arguments in order", {
  want <- list(
    frs_habitat_models = c("wsg_codes", "params_method"),
    frs_near_river_specs = c("params", "species", "models"),
    frs_sql_num = "x")
  exports <- getNamespaceExports("fresh")
  ns <- asNamespace("fresh")
  for (fn in names(want)) {
    expect_true(fn %in% exports, info = fn)
    # link names the arguments of the first two and passes frs_sql_num()'s by
    # position, so both the names and the order are part of the contract.
    expect_identical(names(formals(get(fn, envir = ns))), want[[fn]],
                     info = fn)
  }
  expect_identical(formals(frs_near_river_specs)$models, "cw")
})

# -- frs_habitat_models() ----------------------------------------------------

test_that("frs_habitat_models resolves one cw / mad string per group", {
  pm <- data.frame(watershed_group_code = c("BULK", "MORR"),
                   model = c("mad", "cw"))
  expect_identical(frs_habitat_models(c("BULK", "MORR", "ELKR"), pm),
                   c(BULK = "mad", MORR = "cw", ELKR = "cw"))
  # A repeated group is answered each time it is asked, and no group at all is
  # a named character vector of length zero.
  expect_identical(frs_habitat_models(c("BULK", "BULK"), pm),
                   c(BULK = "mad", BULK = "mad"))
  none <- stats::setNames(character(0), character(0))
  expect_identical(frs_habitat_models(character(0), pm), none)
  expect_identical(frs_habitat_models(NULL, pm), none)
})

test_that("frs_habitat_models refuses a table it cannot read", {
  pm <- data.frame(watershed_group_code = "BULK", model = "mad")
  expect_error(frs_habitat_models("BULK", pm["model"]), "watershed_group_code")
  expect_error(frs_habitat_models("BULK", transform(pm, model = "width")),
               "must be \"cw\" or \"mad\", got: width")
  expect_error(frs_habitat_models("BULK", rbind(pm, pm)),
               "duplicate watershed_group_code: BULK")
})

# -- frs_near_river_specs() --------------------------------------------------

test_that("frs_near_river_specs returns one typed row per distinct pair", {
  specs <- frs_near_river_specs(lx_params(), c("CH", "CO"), c("cw", "mad"))
  expect_identical(specs, data.frame(
    measure = c("channel_width", "discharge", "stream_order"),
    threshold = c(15.0412345678912, 3, 5),
    distance_max = c(1000, 500, 500)))
})

test_that("frs_near_river_specs answers each set of species and models", {
  p <- lx_params()
  ch <- data.frame(measure = c("channel_width", "discharge"),
                   threshold = c(15.0412345678912, 3),
                   distance_max = c(1000, 500))
  co <- data.frame(measure = "stream_order", threshold = 5,
                   distance_max = 500)
  both <- data.frame(measure = c("channel_width", "discharge", "stream_order"),
                     threshold = c(15.0412345678912, 3, 5),
                     distance_max = c(1000, 500, 500))
  none <- data.frame(measure = character(0), threshold = numeric(0),
                     distance_max = numeric(0))
  # The pairs here are explicit, so they do not depend on the model, and
  # the species come back ordered by the pair, not by the order given.
  for (m in list("cw", "mad", c("cw", "mad"), c("cw", "cw"))) {
    expect_identical(frs_near_river_specs(p, "CH", m), ch)
    expect_identical(frs_near_river_specs(p, "CO", m), co)
    expect_identical(frs_near_river_specs(p, c("CO", "CH"), m), both)
    expect_identical(frs_near_river_specs(p, c("CH", "CO"), m), both)
  }
  # A species that is not in params, no species and a NULL one add no pair.
  for (sp in list("ZZ", character(0), NULL)) {
    expect_identical(frs_near_river_specs(p, sp), none)
  }
  # No model at all resolves no pair, as it always has.
  expect_identical(frs_near_river_specs(p, c("CO", "CH"), character(0)), none)
})

test_that("frs_near_river_specs reads cw by default and passes the model on", {
  p <- lx_params()
  expect_identical(frs_near_river_specs(p, "CH"),
                   frs_near_river_specs(p, "CH", "cw"))
  # The model reaches the resolver: a `model` measure reads width under cw
  # and discharge under mad.
  csv <- withr::local_tempfile(fileext = ".csv")
  th <- utils::read.csv(system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))
  th <- th[th$species_code == "CH", ]
  th$rear_river_measure <- "model"
  th$rear_river_channel_width_min <- 15
  th$rear_river_discharge_min <- 3
  th$rear_river_distance_max <- 1000
  utils::write.csv(th, csv, row.names = FALSE)
  yml <- withr::local_tempfile(fileext = ".yaml")
  writeLines(c("CH:", "  rear:", "  - edge_types_explicit: [1000]"), yml)
  pm <- frs_params(csv = csv, rules_yaml = yml)
  expect_identical(frs_near_river_specs(pm, "CH", "cw")$measure,
                   "channel_width")
  expect_identical(frs_near_river_specs(pm, "CH", "mad")$measure, "discharge")
})

test_that("frs_near_river_specs returns typed columns when no rule asks", {
  none <- frs_near_river_specs(list(CO = list(rules = list())), "CO")
  expect_identical(none, data.frame(measure = character(0),
                                    threshold = numeric(0),
                                    distance_max = numeric(0)))
})

test_that("frs_near_river_specs refuses a model it would read as cw", {
  for (bad in list("width", c("cw", "MAD"), NA_character_, 1, NULL)) {
    expect_error(frs_near_river_specs(lx_params(), "CH", bad),
                 "models must be", info = deparse(bad))
  }
})

# -- frs_sql_num() -----------------------------------------------------------

test_that("frs_sql_num writes one number as fresh stores it", {
  expect_identical(frs_sql_num(500), "500")
  expect_identical(frs_sql_num(2L), "2")
  expect_identical(frs_sql_num(0.05), "0.05")
  # 10 significant digits: what a stored threshold is compared with
  expect_identical(frs_sql_num(15.0412345678912), "15.04123457")
  expect_identical(frs_sql_num(Inf), "'Infinity'::double precision")
  expect_identical(frs_sql_num(-Inf), "'-Infinity'::double precision")
  # a yaml sequence mixing whole and decimal numbers arrives as a list
  expect_identical(frs_sql_num(list(0.05)), "0.05")
  expect_identical(frs_sql_num(list(Inf)), "'Infinity'::double precision")
  for (x in list(500, 2L, 0.05, 15.0412345678912, 1e6, 1e-7, -3, Inf, -Inf,
                 list(0.05))) {
    expect_identical(frs_sql_num(x), .frs_sql_num(x))
  }
  # link's call shape
  expect_identical(vapply(c(1, Inf), frs_sql_num, ""),
                   c("1", "'Infinity'::double precision"))
})

test_that("frs_sql_num writes the numbers a near_river predicate compares", {
  # The reason link must not keep its own copy: the pair fresh stores and the
  # pair a caller names have to be the same text.
  specs <- frs_near_river_specs(lx_params(), "CH")
  sql <- .frs_near_river_pairs_in(specs$measure, specs$threshold,
                                  specs$distance_max)
  for (v in c(specs$threshold, specs$distance_max)) {
    expect_match(sql, paste0(", ", frs_sql_num(v)), fixed = TRUE)
  }
})

test_that("frs_sql_num refuses what has no literal", {
  bad <- list(c(1, 2), c(1, Inf), list(1, 2), numeric(0), NULL, list(),
              NA_real_, NA_integer_, NaN, list(NA_real_), TRUE, "3",
              factor(3), as.Date("2020-01-01"), list("3"), list(c(1, 2)))
  for (x in bad) {
    expect_error(frs_sql_num(x), "x must be a single numeric value",
                 info = paste(deparse(x), collapse = ""))
  }
})

test_that("frs_sql_num refuses a 64-bit integer, whose bits it would write", {
  skip_if_not_installed("bit64")
  i <- bit64::as.integer64(5)
  expect_error(frs_sql_num(i), "x must be a single numeric value")
  expect_error(frs_sql_num(list(i)), "x must be a single numeric value")
})
