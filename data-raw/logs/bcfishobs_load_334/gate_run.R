# One state of the fwapg gate (#336): runs the gate and trial test files against
# the database FRESH_PG* names and writes one row per test, skips apart from
# passes.
#   Rscript gate_run.R <state> <out dir>     from the repo root, with
#   FRESH_PGPORT, FRESH_FWAPG_TRIAL and FRESH_FWAPG_CURRENT set for the state
a <- commandArgs(TRUE)
Sys.setenv(NOT_CRAN = "true")
Sys.unsetenv("CI")
suppressMessages(pkgload::load_all(".", quiet = TRUE))
one <- function(f) {
  r <- testthat::test_file(file.path("tests/testthat", f), reporter = "silent",
                           stop_on_failure = FALSE)
  do.call(rbind, lapply(r, function(t) {
    cl <- vapply(t$results, function(x) class(x)[[1]], "")
    msg <- vapply(t$results, conditionMessage, "")
    bad <- cl %in% c("expectation_failure", "expectation_error", "expectation_skip")
    data.frame(state = a[[1]], file = f, test = t$test,
               result = if (any(cl == "expectation_error")) "ERROR" else
                 if (any(cl == "expectation_failure")) "FAIL" else
                 if (any(cl == "expectation_skip")) "skip" else "pass",
               passes = sum(cl == "expectation_success"),
               why = paste(unique(sub("\n.*", "", msg[bad])), collapse = " | "))
  }))
}
out <- do.call(rbind, lapply(c("test-frs_fwapg_gate.R", "test-frs_migration_trial.R"), one))
write.csv(out, file.path(a[[2]], paste0("gate_", a[[1]], ".csv")), row.names = FALSE)
key <- grepl("fwapg_gate", out$file) | grepl("real fwapg", out$test)
for (i in which(key)) cat(sprintf("%-22s %-5s %s\n    %s\n", a[[1]], out$result[i], out$test[i], substr(out$why[i], 1, 170)))
cat(a[[1]], "other trial tests:", paste(names(table(out$result[!key])), table(out$result[!key]), collapse = ", "), "\n")
