# Fetch bcfishpass habitat parameters from upstream (smnorris/bcfishpass)
#
# These are the NewGraph defaults — thresholds by species and the
# MAD vs channel_width method control per watershed group.
#
# Source: https://github.com/smnorris/bcfishpass/tree/main/parameters/example_newgraph

base_url <- "https://raw.githubusercontent.com/smnorris/bcfishpass/main/parameters/example_newgraph"

thresholds <- read.csv(paste0(base_url, "/parameters_habitat_thresholds.csv"))
method <- read.csv(paste0(base_url, "/parameters_habitat_method.csv"))

write.csv(thresholds, "inst/extdata/parameters_habitat_thresholds.csv",
          row.names = FALSE)
write.csv(method, "inst/extdata/parameters_habitat_method.csv",
          row.names = FALSE)

# inst/extdata/parameters_fresh.csv is built by data-raw/parameters_fresh.R.

cat("Saved inst/extdata/parameters_habitat_thresholds.csv\n")
cat("  Species:", paste(thresholds$species_code, collapse = ", "), "\n")
cat("Saved inst/extdata/parameters_habitat_method.csv\n")
cat("  Watershed groups:", nrow(method), "\n")
cat("  Methods:", paste(unique(method$model), collapse = ", "), "\n")
