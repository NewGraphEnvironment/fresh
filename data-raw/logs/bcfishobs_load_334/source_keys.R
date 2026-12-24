# Which column hashed into bcfishobs's observation_key separates two exports of
# whse_fish.fiss_fish_obsrvtn_pnt_sp, live.csv and new.csv in the directory given:
# the id, then the eight hashed columns, as text, with NULL written <NULL>.
S <- commandArgs(TRUE)[1]
r <- function(f) read.csv(file.path(S, f), colClasses = "character", na.strings = "<NULL>")
a <- r("live.csv"); b <- r("new.csv"); cols <- names(a)[-1]
key <- function(d, cc) do.call(paste, c(d[cc], sep = "\x1f"))
cat("distinct live:", length(unique(key(a, cols))), " shared:", sum(unique(key(a, cols)) %in% key(b, cols)), "\n")
for (d in cols) { cc <- setdiff(cols, d); ka <- unique(key(a, cc))
  cat(sprintf("without %-17s live %d  found in new %d\n", d, length(ka), sum(ka %in% key(b, cc)))) }
miss <- a[!key(a, cols) %in% key(b, cols), ]; extra <- b[!key(b, cols) %in% key(a, cols), ]
cat("missing", nrow(miss), "extra", nrow(extra), "\n")
j <- merge(miss, extra, by = setdiff(cols, "source"))
cat("source pairs differing:", nrow(j), "\n"); print(utils::head(j[c("source.x", "source.y")], 12), right = FALSE)
cat("ids shared:", sum(a[[1]] %in% b[[1]]), "of", nrow(a), "\n")
g <- function(x) sub("[0-9].*", "", x); print(utils::head(sort(table(g(miss$source)), decreasing = TRUE), 8)); print(utils::head(sort(table(g(extra$source)), decreasing = TRUE), 8))
