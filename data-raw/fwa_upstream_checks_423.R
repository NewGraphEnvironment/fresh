# Re-derive the truth tables and the network counts of
# research/fwa_upstream_predicate.md (#423), but for two parts: every count in
# its section on one line comes from data-raw/barriers_minimal_435.R, and the
# confluence step's on a link build and of two rivers' lines from
# data-raw/cluster_confluence_link_428.R.
#
#   body        the installed FWA_Upstream() and FWA_Downstream(), each arity,
#               saved beside the logs
#   truth       both functions evaluated on made-up pairs of segments
#   confluence  the statement .frs_cluster_up_pred() writes, evaluated on
#               made-up clusters and spawning rows; since #428 it tries the
#               parent stream only where the watershed code has more than one
#               label, whether or not any stream carries the parent code (#438)
#   counts      on the whole network: one-label watershed codes near a mouth,
#               what sorts above them, and the placeholder and missing codes
#
# Each row of a log holds the value expected and the value measured. In `truth`
# and `confluence` the expected value was read off the function bodies (and, in
# `confluence`, the statement); in `counts` it is the value measured when the
# research file was written. The script writes the logs, then stops if any row
# differs, so a rerun after a fwapg migration says what moved.
#
# Usage (from the fresh repo root), the sections in any number:
#   Rscript data-raw/fwa_upstream_checks_423.R [section ...]
# Writes truth.tsv, confluence.tsv, counts.tsv, fwa_upstream_body.sql and
# fwa_downstream_body.sql in data-raw/logs/fwa_upstream_423/, replacing its own
# earlier files.
#
# Connects through FRESH_PG*, defaulting to the docker/ container. It only reads.

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
sections_all <- c("body", "truth", "confluence", "counts")
stopifnot(all(args %in% sections_all))
sections <- if (length(args)) intersect(sections_all, args) else sections_all
out_dir <- "data-raw/logs/fwa_upstream_423"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# PGHOSTADDR and PGSERVICE are unset for the connect: libpq takes the address
# from either ahead of `host`, so FRESH_PGHOST alone would not decide it (#311).
pars <- list(
  RPostgres::Postgres(),
  host = Sys.getenv("FRESH_PGHOST", "localhost"),
  port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
  dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
  user = Sys.getenv("FRESH_PGUSER", "postgres"),
  password = Sys.getenv("FRESH_PGPASSWORD", "postgres")
)
conn <- withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), {
  do.call(DBI::dbConnect, c(pars, .frs_conn_bounds()))
})
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
invisible(DBI::dbExecute(conn, "SET statement_timeout = '10min'"))
image <- q("SELECT 'PostgreSQL ' || current_setting('server_version') ||
                   ', PostGIS ' || postgis_lib_version() AS v")$v

differ <- character(0)
write_log <- function(section, rows) {
  rows$ok <- rows$expected == rows$measured
  rows$image <- image
  rows$measured_utc <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  utils::write.table(rows, file.path(out_dir, paste0(section, ".tsv")),
                     sep = "\t", quote = FALSE, row.names = FALSE)
  if (!all(rows$ok)) {
    differ <<- c(differ, paste0(section, ": ", rows$name[!rows$ok]))
  }
  cat(sprintf("%s: %d rows, %d differ\n", section, nrow(rows), sum(!rows$ok)))
}
as_word <- function(v) if (is.na(v)) "NULL" else as.character(v)

# -- body ----------------------------------------------------------------------
section_body <- function() {
  for (fun in c("fwa_upstream", "fwa_downstream")) {
    src <- q("SELECT pg_get_functiondef(p.oid) AS def, p.pronargs::int AS n
              FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'whse_basemapping' AND p.proname = '%s'
              ORDER BY 2", fun)
    stopifnot(identical(src$n, c(4L, 10L, 11L)))
    writeLines(c(sprintf("-- whse_basemapping.%s(), its %s-argument forms",
                         fun, paste(src$n, collapse = ", ")),
                 sprintf("-- read from %s", image),
                 gsub("[ \t]+(?=\n)", "", src$def, perl = TRUE)),
               file.path(out_dir, paste0(fun, "_body.sql")))
  }
  cat("body: saved\n")
}

# -- truth ---------------------------------------------------------------------
# A segment: blue line, measure, watershed code, local code (NA for none). The
# 4-argument form reads the two codes alone
seg <- function(blk, m, ws, lc = ws) list(blk = blk, m = m, ws = ws, lc = lc)
code <- function(v) if (is.na(v)) "NULL::ltree" else sprintf("'%s'::ltree", v)
txt <- function(s) {
  ws <- if (s$ws == placeholder) "999.*" else s$ws
  lc <- if (is.na(s$lc)) "none" else if (s$lc == placeholder) "999.*" else s$lc
  sprintf("blk%d@%s %s/%s", s$blk, format(s$m, nsmall = 0), ws, lc)
}
# Every placeholder row of the network carries this one code (see counts)
placeholder <- paste(c("999", rep("999999", 20)), collapse = ".")

# `args` is "" (the measure form at its defaults) or "include_equivalents,
# tolerance"; `form` 4 takes the codes alone
truth_row <- function(name, fun, form, a, b, expected, args = "") {
  call <- if (form == 4L) {
    paste(code(a$ws), code(a$lc), code(b$ws), code(b$lc), sep = ", ")
  } else {
    one <- function(s) {
      sprintf("%d, %s::float8, %s, %s", s$blk, format(s$m, nsmall = 0),
              code(s$ws), code(s$lc))
    }
    paste(c(one(a), one(b), if (nzchar(args)) args), collapse = ", ")
  }
  got <- q("SELECT whse_basemapping.fwa_%s(%s) AS r", fun, call)$r
  data.frame(name = name, function_name = paste0("fwa_", fun),
             form = if (form == 4L) "4" else if (nzchar(args)) "10" else "8",
             extra = args, first = txt(a), second = txt(b),
             expected = expected, measured = as_word(got))
}

section_truth <- function() {
  u4 <- function(name, a, b, e) truth_row(name, "upstream", 4L, a, b, e)
  u8 <- function(name, a, b, e, args = "") {
    truth_row(name, "upstream", 8L, a, b, e, args)
  }
  s <- seg(1, 1000, "100")
  split <- seg(1, 1000, "100", "100.200000") # codes differ

  four <- list(
    u4("same codes", s, seg(2, 0, "100"), "TRUE"),
    u4("tributary", s, seg(2, 0, "100.300000"), "TRUE"),
    u4("another river", s, seg(2, 0, "200"), "FALSE"),
    u4("second has no local code, tributary", s, seg(2, 0, "100.300000", NA), "NULL"),
    u4("second has no local code, codes differ on the first", split,
       seg(2, 0, "100.300000", NA), "NULL"),
    u4("same unequal pair of codes on both", split, seg(2, 0, "100", "100.200000"), "TRUE"),
    u4("tributary above the local code", split, seg(2, 0, "100.300000"), "TRUE"),
    u4("tributary at the local code", split, seg(2, 0, "100.200000"), "FALSE"),
    u4("tributary below the local code", split, seg(2, 0, "100.100000"), "FALSE"),
    u4("first has no local code", seg(1, 1000, "100", NA), seg(2, 0, "100.300000"), "NULL")
  )

  eight <- list(
    u8("same line, the segment itself", s, seg(1, 1000, "100"), "FALSE"),
    u8("same line, above", s, seg(1, 2000, "100"), "TRUE"),
    u8("same line, below", s, seg(1, 0, "100"), "FALSE"),
    u8("two lines, one pair of equal codes", s, seg(2, 2000, "100"), "FALSE"),
    u8("two lines, one pair of unequal codes", split,
       seg(2, 2000, "100", "100.200000"), "FALSE"),
    u8("equal codes, other line on the watershed code with another local code", s,
       seg(2, 0, "100", "100.200000"), "TRUE"),
    u8("tributary below its own mouth", seg(1, 0, "100"), seg(2, 0, "100.300000"), "TRUE"),
    u8("codes differ, tributary above the local code", split, seg(2, 0, "100.300000"), "TRUE"),
    u8("codes differ, tributary at the local code", split, seg(2, 0, "100.200000"), "FALSE"),
    u8("codes differ, tributary below the local code", split, seg(2, 0, "100.100000"), "FALSE"),
    u8("codes differ, tributary of the local code", split,
       seg(2, 0, "100.200000.500000"), "FALSE"),
    u8("codes differ, side channel with a larger local code", split,
       seg(2, 0, "100", "100.300000"), "TRUE"),
    u8("codes differ, same line below with a larger local code", split,
       seg(1, 500, "100", "100.300000"), "TRUE"),
    u8("codes equal, same line below with a larger local code", s,
       seg(1, 500, "100", "100.300000"), "FALSE"),
    u8("first has no local code, same line above", seg(1, 1000, "100", NA),
       seg(1, 2000, "100"), "FALSE"),
    u8("first has no local code, tributary", seg(1, 1000, "100", NA),
       seg(2, 0, "100.300000"), "FALSE")
  )

  # The last two arguments. Against s: beyond tolerance below, within it below,
  # at, within it above, at its edge above, beyond it above
  measures <- c(998, 999.5, 1000, 1000.5, 1001, 1002)
  ten <- list()
  for (inc in c(FALSE, TRUE)) {
    expected <- if (inc) {
      c("FALSE", "TRUE", "TRUE", "TRUE", "TRUE", "TRUE")
    } else {
      c("FALSE", "FALSE", "FALSE", "FALSE", "TRUE", "TRUE")
    }
    for (i in seq_along(measures)) {
      name <- sprintf("same line at %s, tolerance 1", measures[i])
      ten[[length(ten) + 1L]] <- u8(name, s, seg(1, measures[i], "100"),
                                    expected[i], paste0(toupper(inc), ", 1"))
    }
  }
  ten <- c(ten, list(
    u8("tolerance 0, the segment itself", s, seg(1, 1000, "100"), "TRUE", "FALSE, 0"),
    u8("include_equivalents, two lines on one pair of codes", s,
       seg(2, 1000, "100"), "FALSE", "TRUE, 1")
  ))

  # A local code that is not under the watershed code, as some rows have
  out <- seg(1, 1000, "100.500000", "100.200000")
  out_two <- seg(2, 1000, "100.500000", "100.200000")
  ten <- c(ten, list(
    u8("local code outside the watershed code, the segment itself", out, out, "TRUE"),
    u8("local code outside the watershed code, two lines on the pair", out,
       out_two, "TRUE")
  ))

  # -- missing and placeholder codes, both functions, both forms ---------------
  # `a` is the first argument's segment. Upstream it is where the walk starts and
  # the second is a candidate above it; downstream, a candidate below it
  both <- function(name, fun, a, b, e4, e8) {
    rbind(truth_row(name, fun, 4L, a, b, e4), truth_row(name, fun, 8L, a, b, e8))
  }
  no_lc <- function(x) replace(x, "lc", list(NA))
  up_line <- seg(1, 2000, "100")
  up_code <- seg(2, 2000, "100", "100.200000")
  up_trib <- seg(2, 2000, "100.300000")
  down_from <- seg(1, 1000, "100", "100.200000")
  down_line <- seg(1, 0, "100")
  down_code <- seg(2, 0, "100")
  from_trib <- seg(3, 1000, "100.300000")
  p <- seg(1, 1000, placeholder)
  p_above <- seg(1, 2000, placeholder)
  p_below <- seg(1, 0, placeholder)
  p_other <- seg(2, 2000, placeholder)
  p_other_low <- seg(2, 0, placeholder)

  codes <- list(
    both("second unmapped, same line", "upstream", s, no_lc(up_line), "NULL", "TRUE"),
    both("second unmapped, same watershed code", "upstream", s, no_lc(up_code), "NULL", "FALSE"),
    both("second unmapped, tributary", "upstream", s, no_lc(up_trib), "NULL", "TRUE"),
    both("second unmapped, same watershed code, first's codes differ", "upstream",
         split, no_lc(up_code), "NULL", "FALSE"),
    both("second unmapped, tributary, first's codes differ", "upstream",
         split, no_lc(up_trib), "NULL", "TRUE"),
    both("first unmapped, same line", "upstream", no_lc(s), up_line, "NULL", "FALSE"),
    both("first unmapped, same watershed code", "upstream", no_lc(s), up_code, "NULL", "FALSE"),
    both("first unmapped, tributary", "upstream", no_lc(s), up_trib, "NULL", "FALSE"),
    both("second unmapped, same line", "downstream",
         down_from, no_lc(down_line), "NULL", "TRUE"),
    both("second unmapped, same watershed code", "downstream",
         down_from, no_lc(down_code), "NULL", "NULL"),
    both("second unmapped, first on a tributary of it", "downstream",
         from_trib, no_lc(down_code), "NULL", "NULL"),
    both("first unmapped, same line", "downstream",
         no_lc(down_from), down_line, "NULL", "TRUE"),
    both("first unmapped, same watershed code", "downstream",
         no_lc(down_from), down_code, "NULL", "NULL"),
    both("first unmapped, on a tributary of a bottom segment", "downstream",
         no_lc(from_trib), down_code, "TRUE", "TRUE"),
    both("first unmapped, on a tributary of a segment with codes that differ",
         "downstream", no_lc(from_trib), seg(2, 0, "100", "100.200000"), "NULL", "NULL"),
    both("both placeholder, same line", "upstream", p, p_above, "TRUE", "TRUE"),
    both("both placeholder, another line", "upstream", p, p_other, "TRUE", "FALSE"),
    both("second placeholder, first real", "upstream", s, p_other, "FALSE", "FALSE"),
    both("first placeholder, second real", "upstream", p, up_trib, "FALSE", "FALSE"),
    both("second placeholder with no local code, first placeholder, same line",
         "upstream", p, no_lc(p_above), "NULL", "TRUE"),
    both("both placeholder, same line", "downstream", p, p_below, "FALSE", "TRUE"),
    both("both placeholder, another line", "downstream", p, p_other_low, "FALSE", "FALSE"),
    both("second placeholder, first real", "downstream", s, p_other_low, "FALSE", "FALSE"),
    both("first placeholder, second real", "downstream", p, down_code, "FALSE", "FALSE"),
    both("second placeholder with no local code, first placeholder, same line",
         "downstream", p, no_lc(p_below), "NULL", "TRUE")
  )

  write_log("truth", do.call(rbind, c(four, eight, ten, codes)))
}

# -- confluence ----------------------------------------------------------------
section_confluence <- function() {
  conf_m <- eval(formals(frs_cluster)$confluence_m)
  pred <- .frs_cluster_up_pred(conf_m, 2L)
  cols <- "(blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree)"
  row_sql <- function(s) {
    sprintf("(VALUES (%d, %s::float8, %s, %s))", s$blk,
            format(s$m, nsmall = 0), code(s$ws), code(s$lc))
  }
  one <- function(name, cm, st, expected) {
    got <- q("SELECT (\n%s\n) AS r FROM %s cm%s, %s st%s",
             pred, row_sql(cm), cols, row_sql(st), cols)$r
    data.frame(name = name, confluence_m = conf_m, cluster = txt(cm),
               spawning = txt(st), expected = expected, measured = as_word(got))
  }
  river <- seg(2, 0, "900.100000")
  mouth <- seg(1, 0, "100")
  write_log("confluence", rbind(
    one("one-label cluster at its mouth, another river", mouth, river, "FALSE"),
    one("the same cluster above the confluence distance", seg(1, 1000, "100"), river, "FALSE"),
    one("two-label cluster at its mouth", seg(1, 0, "100.300000"), river, "FALSE"),
    one("spawning with no local code", mouth, seg(2, 0, "900.100000", NA), "FALSE"),
    one("spawning with a local code sorting below the cluster's", mouth,
        seg(2, 0, "900.100000", "050"), "FALSE"),
    one("spawning on a river sorting below the cluster's", seg(1, 0, "200"),
        seg(2, 0, "100.300000"), "FALSE"),
    one("spawning on a placeholder", mouth, seg(2, 0, placeholder), "FALSE"),
    one("one-label cluster at its mouth, its own tributary", mouth,
        seg(2, 0, "100.500000"), "TRUE"),
    one("two-label cluster at its mouth, a tributary of its parent",
        seg(1, 0, "100.300000"), seg(2, 0, "100.500000"), "TRUE"),
    one("coastal river's cluster at its mouth, another river of that coast",
        seg(1, 0, "900.100000"), seg(2, 0, "900.200000"), "TRUE")
  ))
}

# -- counts --------------------------------------------------------------------
section_counts <- function() {
  fwa <- "whse_basemapping.fwa_stream_networks_sp"
  r <- q("
    SELECT count(*)::int AS segments,
      count(DISTINCT watershed_group_code)::int AS groups,
      count(*) FILTER (WHERE edge_type = 1450)::int AS connectors,
      count(*) FILTER (WHERE blue_line_key <> watershed_key)::int AS off_main,
      count(*) FILTER (WHERE localcode_ltree IS NULL)::int AS no_local
    FROM %s
    WHERE nlevel(wscode_ltree) = 1 AND downstream_route_measure < 10", fwa)
  # Groups holding such a segment, and the rows of the same group that sort
  # above its code without being under it
  above <- function(extra) {
    d <- q("
      WITH mouth AS (
        SELECT DISTINCT watershed_group_code AS g, wscode_ltree AS w FROM %1$s
        WHERE nlevel(wscode_ltree) = 1 AND downstream_route_measure < 10)
      SELECT DISTINCT m.g FROM mouth m
      WHERE EXISTS (SELECT 1 FROM %1$s o
                    WHERE o.watershed_group_code = m.g AND o.wscode_ltree > m.w
                      AND NOT o.wscode_ltree <@ m.w %2$s)
      ORDER BY 1", fwa, extra)
    d$g
  }
  real <- "AND NOT o.wscode_ltree <@ '999'"
  other <- above(real)
  other_lc <- above(paste(real, "AND o.localcode_ltree > m.w"))
  # The statement also asks the second local code to sort above the cluster's
  # code, which a placeholder row with no local code cannot
  any_above <- above("")
  any_above_lc <- above("AND o.localcode_ltree > m.w")
  p <- q("
    SELECT count(*)::int AS n, count(localcode_ltree)::int AS with_local,
      count(DISTINCT wscode_ltree)::int AS wscodes,
      count(*) FILTER (WHERE wscode_ltree = '%s'::ltree)::int AS this_code,
      count(*) FILTER (WHERE localcode_ltree <> wscode_ltree)::int AS differ
    FROM %s WHERE wscode_ltree <@ '999'", placeholder, fwa)
  mixed <- q("
    SELECT count(*)::int AS n FROM (
      SELECT blue_line_key FROM %s GROUP BY blue_line_key
      HAVING count(DISTINCT coalesce(wscode_ltree <@ '999', false)) > 1) x", fwa)$n
  nocode <- q("SELECT count(*)::int AS n FROM %s WHERE localcode_ltree IS NULL", fwa)$n
  self <- "blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree"
  o <- q("
    SELECT count(*) FILTER (WHERE NOT localcode_ltree <@ wscode_ltree)::int AS outside,
      count(*) FILTER (WHERE up)::int AS self_up,
      count(*) FILTER (WHERE up AND localcode_ltree <@ wscode_ltree)::int AS under
    FROM (SELECT wscode_ltree, localcode_ltree,
            whse_basemapping.fwa_upstream(%s, %s) AS up
          FROM %s) s", self, self, fwa)

  count_row <- function(name, expected, measured) {
    data.frame(name = name, expected = as.character(expected),
               measured = as.character(measured))
  }
  write_log("counts", rbind(
    count_row("one-label code within 10 m of a mouth: segments", 3754, r$segments),
    count_row("the same: watershed groups", 35, r$groups),
    count_row("of those segments, connectors (edge_type 1450)", 3456, r$connectors),
    count_row("of those segments, off the main line", 3751, r$off_main),
    count_row("of those segments, with no local code", 2327, r$no_local),
    count_row("groups where another river sorts above",
              "BARR CHWK FRCN INKR KISP LFRA LSKE", paste(other, collapse = " ")),
    count_row("the same, asking the local code to sort above too",
              "BARR CHWK FRCN INKR KISP LFRA LSKE", paste(other_lc, collapse = " ")),
    count_row("groups where only a placeholder code sorts above", 28,
              length(setdiff(any_above, other))),
    count_row("groups where only a placeholder code passes, local code too", 14,
              length(setdiff(any_above_lc, other_lc))),
    count_row("placeholder (999) rows", 208189, p$n),
    count_row("placeholder rows with a local code", 37416, p$with_local),
    count_row("watershed codes among placeholder rows", 1, p$wscodes),
    count_row("placeholder rows carrying the code the truth rows use", 208189,
              p$this_code),
    count_row("placeholder rows whose two codes differ", 0, p$differ),
    count_row("blue lines holding both placeholder and other rows", 0, mixed),
    count_row("rows with no local code", 328961, nocode),
    count_row("rows with a local code outside the watershed code", 569, o$outside),
    count_row("segments upstream of themselves, 8 arguments", 172, o$self_up),
    count_row("of those, with the local code under the watershed code", 0, o$under)
  ))
}

for (s in sections) {
  switch(s, body = section_body(), truth = section_truth(),
         confluence = section_confluence(), counts = section_counts())
}
DBI::dbDisconnect(conn)
if (length(differ)) {
  stop("rows that differ from the expected value:\n  ",
       paste(differ, collapse = "\n  "), call. = FALSE)
}
