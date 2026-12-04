# The fresh internals link calls through getFromNamespace(), with their
# formals in order (fresh#329).
#
# Editing this list means link needs a matching change to its own list,
# link:::.lnk_fresh_required_internal_formals(): link's preflight refuses a
# fresh whose internals do not match it. The link-tests workflow compares the
# two lists and runs link's suite against the pull request, so it shows the
# break.
#
# Read by test-link_contract.R and by .github/scripts/link_tests.R. Not a
# helper- file, so testthat does not source it on its own.
frs_link_internals <- list(
  # link: lnk_pipeline_connect(), `conn` positionally, the rest by name.
  .frs_run_connectivity = c("conn", "table", "habitat", "species",
                            "params", "params_fresh", "verbose"),
  # link: .lnk_wsg_model() in R/lnk_config.R, positionally.
  .frs_habitat_models = c("wsg_codes", "params_method"),
  # link: .lnk_near_river_pairs() in R/lnk_discharge.R, positionally.
  .frs_near_river_specs = c("params", "species", "models"),
  # link: .lnk_near_river_pair_sets() in R/lnk_persist_write.R, positionally,
  # through vapply().
  .frs_sql_num = "value"
)
