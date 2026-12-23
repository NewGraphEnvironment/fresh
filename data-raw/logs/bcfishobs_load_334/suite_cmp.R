# Compare two runs of suite_run.R test by test: Rscript suite_cmp.R <dir> <a> <b>
a <- commandArgs(TRUE)
r <- function(p) do.call(rbind, lapply(list.files(a[[1]], paste0("^", p, "_[0-9]+\\.csv$"), full.names = TRUE), read.csv))
x <- r(a[[2]]); y <- r(a[[3]]); id <- function(d) { k <- paste(d$file, d$test, sep = " :: "); paste(k, ave(k, k, FUN = seq_along)) }
x$id <- id(x); y$id <- id(y); m <- merge(x, y, by = "id"); v <- c("nb", "failed", "skipped", "error", "warning", "passed")
d <- Reduce(`|`, lapply(v, function(i) m[[paste0(i, ".x")]] != m[[paste0(i, ".y")]]))
cat(sprintf("%s %d blocks, %s %d; shared %d, of which %d differ\n", a[[2]], nrow(x), a[[3]], nrow(y), nrow(m), sum(d)))
for (i in setdiff(x$id, y$id)) cat("only in", a[[2]], ":", i, "\n"); for (i in setdiff(y$id, x$id)) cat("only in", a[[3]], ":", i, "\n")
if (any(d)) print(m[d, c("id", paste0("nb", c(".x", ".y")), paste0("passed", c(".x", ".y")), paste0("skipped", c(".x", ".y")))])
cat(sprintf("failed or errored: %d and %d; expectations passed: %d and %d\n", sum(x$failed > 0 | x$error), sum(y$failed > 0 | y$error), sum(x$passed), sum(y$passed)))
