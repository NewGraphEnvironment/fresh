# Freeze the SQL a fixed set of gradient-break calls sends, before #85 edits
# any function under R/, so the branch can show its default calls send the
# same statements: `tests/testthat/test-sql_baseline_85.R` re-records and
# compares.
#
# Calls (all in `tests/testthat/helper-sql_baseline_85.R`, which this sources
# with the recording connection it shares, so the script and the test record
# the same way): frs_break_find() with link's four classes in link's call
# shape; class mode and threshold mode each on defaults and with blk_filter,
# min_length and distance changed; frs_break(); overwrite = FALSE.
#
# Run from the repo root on the commit to freeze:
#   Rscript data-raw/sql_baseline_85.R
# Run 2026-12-22 on R/ as it is at e7efe4a9 (origin/main, fresh 0.61.3).
pkgload::load_all(".", quiet = TRUE)
source("tests/testthat/helper-sql_baseline_323.R")
source("tests/testthat/helper-sql_baseline_85.R")
out <- sql_baseline_85_record()
saveRDS(out, "tests/testthat/fixtures/sql_baseline_85.rds", version = 3)
cat("wrote", length(out), "call records,", sum(lengths(out)), "statements\n")
