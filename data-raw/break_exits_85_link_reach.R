# Which fresh functions link can reach have a body or formals the branch
# changed (#85)? link's exported calls (fresh::x) and the internals it takes
# with getFromNamespace(), then everything those call, walked in both builds.
#
#   Rscript data-raw/break_exits_85_link_reach.R <link checkout> \
#     <lib with fresh main> <lib with the branch>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
src <- unlist(lapply(list.files(file.path(args[1], c("R", "data-raw")),
  "\\.R$", full.names = TRUE, recursive = TRUE), readLines, warn = FALSE))
src <- src[!grepl("^\\s*#", src)]
pull <- function(p) {
  unique(unlist(regmatches(src, gregexpr(p, src, perl = TRUE))))
}
entry <- unique(c(pull("(?<=fresh::)\\.?frs_\\w+"),
                  pull("(?<=getFromNamespace\\(\")\\.?frs_\\w+")))

# One namespace per process, so each library is read by its own R
walk <- function(lib) {
  f <- tempfile(fileext = ".rds")
  code <- sprintf('ns <- loadNamespace("fresh", lib.loc = "%s")
    all <- ls(ns, all.names = TRUE)
    fns <- all[vapply(all, function(n) is.function(get(n, ns)), NA)]
    text <- function(n) { g <- get(n, ns)
      paste(c(deparse(formals(g)), deparse(body(g))), collapse = "\\n") }
    todo <- intersect(%s, fns); seen <- character()
    while (length(todo)) { n <- todo[1]; todo <- todo[-1]; seen <- c(seen, n)
      g <- intersect(codetools::findGlobals(get(n, ns)), fns)
      todo <- union(todo, setdiff(g, seen)) }
    saveRDS(list(seen = vapply(sort(seen), text, ""),
                 version = getNamespaceVersion(ns)), "%s")',
    lib, paste(deparse(entry), collapse = ""), f)
  stopifnot(system2(file.path(R.home("bin"), "Rscript"),
                    c("-e", shQuote(code))) == 0L)
  readRDS(f)
}
m <- walk(args[2])$seen
b <- walk(args[3])$seen
both <- intersect(names(m), names(b))
cat("link entry points:", length(entry), "\n")
cat("reachable on main:", length(m), " on the branch:", length(b), "\n")
cat("changed:", both[m[both] != b[both]], "\n", sep = " ")
cat("only on the branch:", setdiff(names(b), names(m)), "\n", sep = " ")
cat("only on main:", setdiff(names(m), names(b)), "\n", sep = " ")
