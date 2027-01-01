# Freeze the SQL a fixed set of default calls sends, before #323 edits any
# function under R/, so the later phases can show their defaults send the same
# statements: `tests/testthat/test-sql_baseline_323.R` re-records and compares.
#
# Calls (all in `tests/testthat/helper-sql_baseline_323.R`, which this sources
# so the script and the test record the same way): one bridged
# frs_habitat_overlay() on its defaults; frs_cluster() per direction, with and
# without linear_feature_id on both tables; one .frs_run_connectivity() over
# species that reach the rearing cluster, the spawning cluster with its
# distance filter, and the lake bucket filter.
#
# Run from the repo root on the commit to freeze:
#   Rscript data-raw/sql_baseline_323.R
# Run 2026-12-03 at 024767ea (origin/main 17b17718, fresh 0.58.0, unedited R/).
# Run again 2027-01-01 at 124bd17d, for #428: the upstream check of a cluster
# tries the parent stream only where the watershed code has more than one label,
# which adds the line `AND nlevel(cm.wscode_ltree) > 1` in 7 places. With that
# line taken out, the record is identical() to the one of 2026-12-03.
pkgload::load_all(".", quiet = TRUE)
source("tests/testthat/helper-sql_baseline_323.R")
out <- sql_baseline_323_record()
saveRDS(out, "tests/testthat/fixtures/sql_baseline_323.rds", version = 3)
cat("wrote", length(out), "call records,", sum(lengths(out)), "statements\n")
