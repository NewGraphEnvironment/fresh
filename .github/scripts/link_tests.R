# Run link's test suite against one fresh, and compare two such runs
# (fresh#328). Called by .github/workflows/link-tests.yaml.
#
#   Rscript link_tests.R run <link_dir> <lib> <fresh_dir> <out.csv> [filter]
#   Rscript link_tests.R compare <base.csv> <pr.csv> [<pr_link> <pr_lib>
#     <pr_fresh>]
#
# `run` loads fresh from <lib> (asserted before and after the tests), runs
# link's suite from <link_dir>, and writes one row per test to <out.csv> and
# what it checked to <out.csv>.meta. It exits 0 once the meta file is
# written, whatever the tests did, so `compare` always runs.
#
# `compare` exits 1 when a test regresses (no failure or error against the
# base, one against the PR; or present against the base, absent against the
# PR; with no base results, any failure against the PR), when the PR run did
# not run, when a run loaded fresh from the wrong library or left link's
# checkout dirty, or when link's list of fresh internals cannot be shown to
# match the PR's tests/testthat/link_internals.R (a difference the base run
# shows identically is reported, not failed). Given the PR's three
# directories, it first re-runs the files holding regressions against the PR,
# and drops a regression only when its test then passes (not fails, skips or
# goes missing). Tests failing against both, and tests that skipped or ran
# fewer expectations against the PR, are listed and do not fail.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0L) stop("usage: link_tests.R run|compare ...", call. = FALSE)

meta_write <- function(out, meta) {
  vals <- gsub("[\r\n]+", " ", vapply(meta, function(v) paste(v, collapse = " "), ""))
  writeLines(paste0(names(meta), ": ", vals), paste0(out, ".meta"))
}

meta_read <- function(out) {
  f <- paste0(out, ".meta")
  if (!file.exists(f)) return(list(ran = "no", note = "no meta file"))
  x <- readLines(f)
  stats::setNames(as.list(sub("^[^:]*: ", "", x)), sub(":.*$", "", x))
}

in_lib <- function(path, lib) {
  identical(normalizePath(dirname(path), mustWork = FALSE),
            normalizePath(lib, mustWork = FALSE))
}

git_line <- function(dir, ...) {
  out <- suppressWarnings(system2("git", c("-C", dir, ...), stdout = TRUE,
                                  stderr = TRUE))
  if (!is.null(attr(out, "status"))) return(NA_character_)
  out
}

# One string per internal, "fn(a, b)", sorted, for a list of formals.
internals_text <- function(x) {
  sort(vapply(names(x), function(fn) {
    sprintf("%s(%s)", fn, paste(x[[fn]], collapse = ", "))
  }, character(1), USE.NAMES = FALSE), method = "radix")
}

run_link <- function(link_dir, lib, fresh_dir, out, filter = NULL) {
  link_dir <- normalizePath(link_dir, mustWork = TRUE)
  lib <- normalizePath(lib, mustWork = TRUE)
  fresh_dir <- normalizePath(fresh_dir, mustWork = TRUE)
  .libPaths(c(lib, .libPaths()))
  # link caches under tools::R_user_dir(): one cache per checkout.
  Sys.setenv(R_USER_CACHE_DIR = paste0(link_dir, "-cache"))
  options(testthat.progress.max_fails = Inf)
  unlink(c(out, paste0(out, ".meta")))

  meta <- list(ran = "no", fresh_dir = fresh_dir,
               fresh_sha = git_line(fresh_dir, "rev-parse", "HEAD"),
               link_sha = git_line(link_dir, "rev-parse", "HEAD"),
               fresh_version = NA, fresh_lib_before = NA,
               fresh_lib_after = NA, link_clean = NA,
               internals = NA, note = "")
  on.exit(meta_write(out, meta), add = TRUE)

  fpath <- find.package("fresh", quiet = TRUE)
  meta$fresh_lib_before <- length(fpath) == 1L && in_lib(fpath, lib)
  if (!isTRUE(meta$fresh_lib_before)) {
    meta$note <- sprintf("fresh found at '%s', not in %s",
                         paste(fpath, collapse = ", "), lib)
    message(meta$note)
    return(invisible())
  }
  meta$fresh_version <- as.character(utils::packageVersion("fresh", lib.loc = lib))
  message(sprintf("fresh %s from %s, checkout %s at %s", meta$fresh_version,
                  fpath, fresh_dir, meta$fresh_sha))
  message(sprintf("link checkout %s at %s", link_dir, meta$link_sha))

  reporter <- testthat::ProgressReporter$new(show_praise = FALSE)
  res <- tryCatch(devtools::test(link_dir, filter = filter,
                                 stop_on_failure = FALSE, reporter = reporter),
                  error = function(e) e)
  if (inherits(res, "error")) {
    meta$note <- paste("did not run:", conditionMessage(res))
    message(meta$note)
    return(invisible())
  }

  df <- as.data.frame(res)
  tests <- data.frame(file = as.character(df$file),
                      test = ifelse(is.na(df$test), "<file-level>",
                                    as.character(df$test)),
                      nb = as.integer(df$nb),
                      failed = as.integer(df$failed),
                      error = as.logical(df$error),
                      skipped = as.logical(df$skipped),
                      stringsAsFactors = FALSE)
  tests$occurrence <- stats::ave(seq_len(nrow(tests)), tests$file, tests$test,
                                 FUN = seq_along)
  utils::write.csv(tests, out, row.names = FALSE)
  meta$ran <- "yes"

  ns_path <- getNamespaceInfo("fresh", "path")
  meta$fresh_lib_after <- in_lib(ns_path, lib)
  status <- git_line(link_dir, "status", "--porcelain")
  meta$link_clean <- !anyNA(status) && length(status) == 0L
  if (!isTRUE(meta$link_clean)) {
    message("link checkout left dirty:\n", paste(status, collapse = "\n"))
  }

  link_fn <- tryCatch(get(".lnk_fresh_required_internal_formals",
                          envir = asNamespace("link")),
                      error = function(e) NULL)
  link_list <- if (is.function(link_fn)) {
    tryCatch(link_fn(), error = function(e) {
      structure(list(), msg = conditionMessage(e))
    })
  }
  own_file <- file.path(fresh_dir, "tests", "testthat", "link_internals.R")
  own_list <- if (file.exists(own_file)) {
    env <- new.env()
    sys.source(own_file, envir = env)
    env$frs_link_internals
  }
  meta$internals <- if (is.null(link_list)) {
    "link has no list"
  } else if (!is.null(attr(link_list, "msg"))) {
    paste("link's list could not be read:", attr(link_list, "msg"))
  } else if (is.null(own_list)) {
    "fresh has no list"
  } else {
    only_link <- setdiff(internals_text(link_list), internals_text(own_list))
    only_fresh <- setdiff(internals_text(own_list), internals_text(link_list))
    if (length(only_link) + length(only_fresh) == 0L) "same" else
      paste0("differ; link only: ", paste(only_link, collapse = " "),
             "; fresh only: ", paste(only_fresh, collapse = " "))
  }
  message(sprintf("%d tests; fresh namespace from %s; internals: %s",
                  nrow(tests), ns_path, meta$internals))
  invisible()
}

read_run <- function(out) {
  meta <- meta_read(out)
  tests <- if (identical(meta$ran, "yes") && file.exists(out)) {
    utils::read.csv(out, stringsAsFactors = FALSE)
  }
  if (is.null(tests)) meta$ran <- "no"
  list(meta = meta, tests = tests)
}

key_of <- function(t) paste(t$file, t$test, t$occurrence, sep = " :: ")

failing <- function(t) t$failed > 0L | t$error

# Regressions, base -> PR: tests failing against the PR and not against the
# base (a file-level error has no base row), and tests the PR lost.
regressions <- function(base, pr) {
  kb <- key_of(base)
  kp <- key_of(pr)
  new_fail <- setdiff(kp[failing(pr)], kb[failing(base)])
  lost <- setdiff(kb, kp)
  list(failing = new_fail, missing = lost,
       file = c(pr$file[match(new_fail, kp)], base$file[match(lost, kb)]))
}

show <- function(title, x) {
  if (length(x) == 0L) return(invisible())
  cat(sprintf("\n%s (%d):\n", title, length(x)))
  cat(paste0("  ", x), sep = "\n")
}

totals <- function(name, r) {
  if (!identical(r$meta$ran, "yes")) {
    cat(sprintf("%s: did not run. %s\n", name, r$meta$note))
    return(invisible())
  }
  t <- r$tests
  cat(sprintf("%s: %d tests, %d failing, %d skipped; fresh %s at %s\n", name,
              nrow(t), sum(failing(t)), sum(t$skipped & !failing(t)),
              r$meta$fresh_version, r$meta$fresh_sha))
}

rerun <- function(dirs, files, out) {
  stems <- unique(sub("^test-?", "", sub("\\.[rR]$", "", files)))
  if (any(!grepl("^[A-Za-z0-9_.-]+$", stems))) stop("unexpected test file name", call. = FALSE)
  stems <- gsub(".", "\\.", stems, fixed = TRUE)
  filter <- paste0("^(", paste(stems, collapse = "|"), ")$")
  file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)[1]
  script <- normalizePath(sub("^--file=", "", file_arg), mustWork = TRUE)
  system2(file.path(R.home("bin"), "Rscript"),
          c(script, "run", dirs[1], dirs[2], dirs[3], out, shQuote(filter)),
          env = paste0("R_LIBS=", dirs[2]))
  read_run(out)
}

compare_runs <- function(base_csv, pr_csv, dirs = NULL) {
  base <- read_run(base_csv)
  pr <- read_run(pr_csv)
  totals("base", base)
  totals("PR", pr)
  fail <- character(0)

  for (side in list(list("base", base), list("PR", pr))) {
    m <- side[[2]]$meta
    if (identical(m$fresh_lib_before, "FALSE") || identical(m$fresh_lib_after, "FALSE")) {
      fail <- c(fail, sprintf("%s run loaded fresh from the wrong library", side[[1]]))
    }
    if (identical(m$link_clean, "FALSE")) {
      fail <- c(fail, sprintf("%s run left link's checkout dirty", side[[1]]))
    }
  }
  if (!identical(base$meta$ran, "yes") && !identical(pr$meta$ran, "yes")) {
    fail <- c(fail, "neither run produced results")
  } else if (!identical(pr$meta$ran, "yes")) {
    fail <- c(fail, "the PR run produced no results; the base run did")
  } else if (!identical(base$meta$ran, "yes")) {
    # Nothing to compare against: every test failing against the PR counts.
    cat("\nThe base run produced no results: every PR failure counts as a regression.\n")
    base$tests <- pr$tests[0, ]
  }
  if (identical(pr$meta$ran, "yes")) {
    cat(sprintf("\nInternals, PR: %s\n", pr$meta$internals))
    cat(sprintf("Internals, base: %s\n", base$meta$internals))
    # Fail on anything but "same", except a difference the base shows too:
    # once main and link disagree, a PR that leaves the internals alone
    # reports the same difference. Any other state (no list, unreadable)
    # fails on both sides alike.
    shared_diff <- startsWith(pr$meta$internals, "differ") &&
      identical(pr$meta$internals, base$meta$internals)
    if (!identical(pr$meta$internals, "same") && !shared_diff) {
      fail <- c(fail, paste("link's list of fresh internals and the PR's:",
                            pr$meta$internals))
    }
  }

  if (identical(pr$meta$ran, "yes") && !is.null(base$tests)) {
    b <- base$tests
    p <- pr$tests
    kb <- key_of(b)
    kp <- key_of(p)
    both <- intersect(kb[failing(b)], kp[failing(p)])
    show("Failing against both (link's own, not this PR's)", both)
    m <- match(kb, kp)
    ran_b <- !failing(b) & !b$skipped
    skipped_now <- kb[ran_b & !is.na(m) & p$skipped[m] & !failing(p)[m]]
    fewer <- kb[ran_b & !is.na(m) & !p$skipped[m] & p$nb[m] < b$nb]
    show("Ran against the base, skipped against the PR (reported)", skipped_now)
    show("Fewer expectations against the PR (reported)", fewer)

    reg <- regressions(b, p)
    if (length(reg$file) > 0L && length(dirs) == 3L) {
      show("Regressions before the re-run", c(reg$failing, reg$missing))
      cat("\nRe-running", length(unique(reg$file)), "file(s) against the PR\n")
      p2 <- rerun(dirs, reg$file, paste0(pr_csv, ".rerun.csv"))
      if (identical(p2$meta$ran, "yes")) {
        # Flaky only when the PR side passes on its own the second time.
        k2 <- key_of(p2$tests)
        # Not passing: failing, skipped or absent in the re-run.
        passed2 <- k2[!failing(p2$tests) & !p2$tests$skipped]
        held <- setdiff(c(reg$failing, reg$missing), passed2)
        flaky <- setdiff(c(reg$failing, reg$missing), held)
        show("Passed against the PR in the re-run (flaky; reported)", flaky)
        reg$failing <- intersect(reg$failing, held)
        reg$missing <- intersect(reg$missing, held)
      } else {
        cat("The re-run produced no results: keeping the first result.\n")
      }
    }
    show("REGRESSED: passes against the base, fails against the PR", reg$failing)
    show("REGRESSED: present against the base, absent against the PR", reg$missing)
    if (length(reg$failing) + length(reg$missing) > 0L) {
      fail <- c(fail, sprintf("%d test(s) regressed",
                              length(reg$failing) + length(reg$missing)))
    }
  }

  if (length(fail) > 0L) {
    show("FAIL", fail)
    quit(status = 1)
  }
  cat("\nNo regression in link's suite.\n")
}

if (args[1] == "run") {
  if (!length(args) %in% c(5L, 6L)) {
    stop("run <link_dir> <lib> <fresh_dir> <out.csv> [filter]", call. = FALSE)
  }
  # Exit 0 whatever happened: the meta file says what, and compare decides.
  tryCatch(run_link(args[2], args[3], args[4], args[5],
                    filter = if (length(args) == 6L) args[6]),
           error = function(e) message("run stopped: ", conditionMessage(e)))
} else if (args[1] == "compare") {
  if (!length(args) %in% c(3L, 6L)) {
    stop("compare <base.csv> <pr.csv> [<pr_link> <pr_lib> <pr_fresh>]", call. = FALSE)
  }
  compare_runs(args[2], args[3], dirs = if (length(args) == 6L) args[4:6])
} else {
  stop("unknown mode: ", args[1], call. = FALSE)
}
