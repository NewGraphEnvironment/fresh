# Re-derive the counts research/fwa_downstream_walk.md gives (#399), so the
# next re-verification of that file is a rerun of this script.
#
# Each section writes one row per count: the value the file held on
# 2026-12-24, the value measured now, and the database image it was taken on.
#
#   body      the installed FWA_Downstream() (its 11-argument body, saved
#             beside the counts) and one query for each thing the file says
#             the body does
#   province  the raw network: nested local codes, side channels with no local
#             code, blue lines with two watershed codes
#   bulk      a BULK working table built by frs_network_segment() with no
#             breaks: rows with no local code, side-line connectors, connectors
#             outside their polygon, and the longest jump from a tributary to
#             the first row FWA_Downstream() returns below it
#   pairs     the answer pairs only the prefilter's strict ancestors admit, by
#             the rule and on the fixture of
#             data-raw/network_features_answer_pairs.R, for the groups that
#             script does not count; SKGT is counted too, as the control
#   record    read from a kept log and not from the database: the sampled
#             walks shorter than the reference's
#
# What it does not derive: any timing or plan figure, and any count of link's
# `fresh_default` build, which is rebuilt between runs (the file dates those).
#
# Usage (from the fresh repo root), the sections in any number:
#   Rscript data-raw/fwa_downstream_counts_399.R [section ...]
#   Rscript data-raw/fwa_downstream_counts_399.R pairs UTRE
# Group codes after `pairs` narrow it. Writes counts_<section>.tsv (or
# counts_pairs_<group>.tsv, one file per group) and fwa_downstream_body.sql in
# data-raw/logs/fwa_downstream_399/, replacing its own earlier files.
#
# Connects through FRESH_PG*, defaulting to the docker/ container. It creates
# session temp tables only. FWD399_TIMEOUT_MS caps each statement (10 minutes).

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
sections_all <- c("body", "province", "bulk", "pairs", "record")
groups <- setdiff(args, sections_all)
sections <- intersect(sections_all, args)
if (length(sections) == 0L) sections <- sections_all
if (length(groups) == 0L) {
  groups <- c("SKGT", "CHWK", "SAHD", "UPET", "UTRE")
} else if (!identical(sections, "pairs")) {
  stop("group codes go with `pairs` alone: ", paste(groups, collapse = " "),
       call. = FALSE)
}
stopifnot(all(grepl("^[A-Z]{4}$", groups)))
out_dir <- "data-raw/logs/fwa_downstream_399"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# PGHOSTADDR and PGSERVICE are unset for the connect: libpq takes the address
# from either ahead of `host`, so FRESH_PGHOST alone would not decide it (#311).
connect <- function() {
  withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), do.call(
    DBI::dbConnect, c(list(
      RPostgres::Postgres(),
      host = Sys.getenv("FRESH_PGHOST", "localhost"),
      port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
      dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
      user = Sys.getenv("FRESH_PGUSER", "postgres"),
      password = Sys.getenv("FRESH_PGPASSWORD", "postgres")
    ), .frs_conn_bounds())))
}
needs_db <- !identical(sections, "record")
if (needs_db) {
  conn <- connect()
  q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
  x <- function(...) invisible(DBI::dbExecute(conn, sprintf(...)))
  x("SET statement_timeout = %d", as.integer(Sys.getenv("FWD399_TIMEOUT_MS", "600000")))
  image <- q("SELECT 'PostgreSQL ' || current_setting('server_version') ||
                     ', PostGIS ' || postgis_lib_version() ||
                     ', GEOS ' || postgis_geos_version() AS v")$v
}

# One data frame per section: `file` is what the research file said, "" where
# the row is new
row <- function(name, file, measured) {
  data.frame(name = name, file = as.character(file),
             measured = as.character(measured))
}
write_section <- function(section, rows, image, suffix = "") {
  rows <- cbind(section = section, rows, image = image,
                measured_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  path <- file.path(out_dir, sprintf("counts_%s%s.tsv", section, suffix))
  utils::write.table(rows, path, sep = "\t", quote = FALSE, row.names = FALSE)
  print(rows[c("name", "file", "measured")], right = FALSE, row.names = FALSE)
}

fwa <- "whse_basemapping.fwa_stream_networks_sp"
down <- "whse_basemapping.fwa_downstream"

# -- body ----------------------------------------------------------------------
section_body <- function() {
  src <- q("SELECT pg_get_functiondef(p.oid) AS def, p.pronargs::int AS n
            FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'whse_basemapping' AND p.proname = 'fwa_downstream'
              AND p.pronargs IN (10, 11) ORDER BY 2 DESC")
  stopifnot(nrow(src) == 2L)
  writeLines(gsub("[ \t]+(?=\n)", "", src$def, perl = TRUE),
             file.path(out_dir, "fwa_downstream_body.sql"))
  # Made-up codes: the function is pure, so no FWA row is needed. An origin at
  # 1.2.3 with no local code, against the bottom row of 1.2 and of 1
  null_origin <- q("
    SELECT count(*) FILTER (WHERE %1$s(1, 100, '1.2.3'::ltree, NULL::ltree,
                                       v.blk, 0, v.ws, v.ws))::int AS n
    FROM (VALUES (2, '1.2'::ltree), (3, '1'::ltree)) v(blk, ws)", down)$n
  # The file's example: row 17012154, above the origin at 2,760 m on its line
  above <- q("
    SELECT t.downstream_route_measure AS row_m,
      %2$s(o.blue_line_key, o.downstream_route_measure, o.wscode_ltree,
           o.localcode_ltree, t.blue_line_key, t.downstream_route_measure,
           t.wscode_ltree, t.localcode_ltree) AS taken
    FROM %1$s t JOIN %1$s o ON o.blue_line_key = t.blue_line_key
      AND round(o.downstream_route_measure) = 2760
    WHERE t.linear_feature_id = 17012154", fwa, down)
  stopifnot(nrow(above) == 1L)
  nested <- q("
    SELECT %1$s(1, 100, '1.2.3'::ltree, '1.2.3.5'::ltree,
                2, 900, '1.2'::ltree, '1.2.3.1'::ltree) AS taken", down)$taken
  # One pair of codes on two blue lines, through the form that takes only codes
  forms <- q("
    SELECT %1$s(1, 100, '1.2'::ltree, '1.2.5.1'::ltree,
                2, 0, '1.2'::ltree, '1.2.5'::ltree) AS measures,
           %1$s('1.2'::ltree, '1.2.5.1'::ltree, '1.2'::ltree, '1.2.5'::ltree) AS codes", down)
  data.frame(rbind(
    row("the 10-argument form calls the 11-argument one with one measure twice", "",
        lengths(regmatches(src$def[2], gregexpr("downstream_route_measure_a,", src$def[2])))),
    row("codes 1.2, 1.2.5.1 against 1.2, 1.2.5 on another line: 10-argument form, 4-argument form",
        "", paste(forms$measures, forms$codes)),
    row("ancestor bottom rows taken from an origin with no local code, of 2", 2, null_origin),
    row("BULK row 17012154: its measure", 4595, round(above$row_m)),
    row("BULK row 17012154: taken from the origin at 2,760 m, below it", TRUE, above$taken),
    row("a main-flow row nested under the origin's code, above the confluence, is taken",
        TRUE, nested),
    row("subltree('1.2.3', 0, 9)", "1.2.3",
        q("SELECT subltree('1.2.3'::ltree, 0, 9)::text AS s")$s)
  ))
}

# -- province --------------------------------------------------------------------
section_province <- function() {
  r <- q("
    SELECT
      count(*) FILTER (WHERE nest)::int AS nested,
      count(*) FILTER (WHERE nest AND watershed_group_code = 'BULK')::int AS nested_bulk,
      count(*) FILTER (WHERE edge_type = 1100)::int AS side,
      count(*) FILTER (WHERE edge_type = 1100 AND localcode_ltree IS NULL)::int AS side_nocode
    FROM (SELECT *, blue_line_key = watershed_key
                 AND nlevel(localcode_ltree) > nlevel(wscode_ltree) + 1 AS nest
          FROM %s) s", fwa)
  two <- q("SELECT count(*)::int AS n FROM (
              SELECT 1 FROM %s GROUP BY blue_line_key
              HAVING count(DISTINCT wscode_ltree) > 1) x", fwa)$n
  rbind(
    row("main-flow rows whose local code nests under a tributary's code", 2013, r$nested),
    row("the same in BULK", 1, r$nested_bulk),
    row("edge 1100 rows with no local code", 50280, r$side_nocode),
    row("edge 1100 rows", 83642, r$side),
    row("blue lines with two watershed codes", 0, two)
  )
}

# -- bulk ------------------------------------------------------------------------
section_bulk <- function() {
  tbl <- "pg_temp.fwd_bulk"
  frs_network_segment(conn, aoi = "BULK", to = tbl, verbose = FALSE)
  x("ANALYZE %s", tbl)
  r <- q("
    SELECT count(*)::int AS segments,
      count(*) FILTER (WHERE localcode_ltree IS NULL)::int AS nocode,
      count(*) FILTER (WHERE localcode_ltree IS NULL
                         AND blue_line_key = watershed_key
                         AND NOT wscode_ltree <@ '999'::ltree)::int AS nocode_main,
      count(*) FILTER (WHERE edge_type = 1100)::int AS side,
      count(*) FILTER (WHERE edge_type = 1100 AND localcode_ltree IS NULL)::int AS side_nocode,
      count(*) FILTER (WHERE edge_type = 1450)::int AS conn,
      count(*) FILTER (WHERE edge_type = 1450 AND blue_line_key <> watershed_key)::int AS conn_side,
      count(*) FILTER (WHERE edge_type IN (1400, 1450) AND waterbody_key IS NOT NULL)::int AS conn_wbk
    FROM %s", tbl)
  # A connector one polygon with its key covers is inside. Only the rest are
  # measured against the union of that key's polygons, which is slow on a river
  x("CREATE TEMP TABLE fwd_open AS
     SELECT s.linear_feature_id, s.waterbody_key, s.geom FROM %1$s s
     WHERE s.edge_type IN (1400, 1450) AND s.waterbody_key IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM %2$s p
                       WHERE p.waterbody_key = s.waterbody_key
                         AND ST_Covers(p.geom, s.geom))", tbl, .frs_near_river_polygons())
  outside <- q("
    SELECT count(*)::int AS open, count(*) FILTER (WHERE l IS NULL)::int AS no_polygon,
           count(*) FILTER (WHERE l > 1)::int AS over_1m
    FROM (SELECT (SELECT ST_Length(ST_Difference(s.geom, ST_Union(p.geom)))
                  FROM %s p WHERE p.waterbody_key = s.waterbody_key) AS l
          FROM fwd_open s) d", .frs_near_river_polygons())
  # From the bottom row of each line, and the bottom one with no local code, the
  # first row the walk returns on another line (deepest ancestor code, then
  # highest measure), and the straight distance to it
  x("CREATE INDEX ON %s (wscode_ltree, downstream_route_measure)", tbl)
  jumps <- q("
    SELECT DISTINCT ON (o.linear_feature_id) o.linear_feature_id, e.entry,
           o.localcode_ltree IS NOT NULL AS coded,
           o.blue_line_key = o.watershed_key AS main,
           ST_Distance(ST_StartPoint(o.geom), e.geom) AS m
    FROM (SELECT DISTINCT ON (blue_line_key, localcode_ltree IS NULL) * FROM %1$s
          WHERE NOT wscode_ltree <@ '999'::ltree
          ORDER BY blue_line_key, localcode_ltree IS NULL, downstream_route_measure) o
    CROSS JOIN generate_series(1, nlevel(o.wscode_ltree)) k
    CROSS JOIN LATERAL (
      SELECT t.linear_feature_id AS entry, t.geom FROM %1$s t
      WHERE t.wscode_ltree = subpath(o.wscode_ltree, 0, k)
        AND t.blue_line_key = t.watershed_key AND t.blue_line_key <> o.blue_line_key
        AND %2$s(o.blue_line_key, o.downstream_route_measure, o.wscode_ltree,
                 o.localcode_ltree, t.blue_line_key, t.downstream_route_measure,
                 t.wscode_ltree, t.localcode_ltree)
      ORDER BY t.downstream_route_measure DESC LIMIT 1) e
    ORDER BY o.linear_feature_id, k DESC", tbl, down)
  longest <- function(d) {
    d <- d[which.max(d$m), ]
    sprintf("%.1f (%s to %s)", d$m / 1000, d$linear_feature_id, d$entry)
  }
  no_code <- jumps[!jumps$coded, ]
  rbind(
    row("segments", 32472, r$segments),
    row("rows with no local code", 2426, r$nocode),
    row("of those, main-flow rows not on a placeholder", 0, r$nocode_main),
    row("edge 1100 rows with no local code", 238, r$side_nocode),
    row("edge 1100 rows", 358, r$side),
    row("edge 1450 rows on side lines", 574, r$conn_side),
    row("edge 1450 rows", 1624, r$conn),
    row("connectors (1400, 1450) with a waterbody_key", "", r$conn_wbk),
    row("of those, over 1 m outside their polygon", 0, outside$over_1m),
    row("of those, with no polygon", 0, outside$no_polygon),
    row("longest jump to the first row below, km: main lines with a local code", 17.8,
        longest(jumps[jumps$coded & jumps$main, ])),
    row("the same, side lines with a local code", "", longest(jumps[jumps$coded & !jumps$main, ])),
    row("the same, rows with no local code", "", longest(no_code)),
    row("of those, the one nearest 17.8 km", "",
        longest(no_code[which.min(abs(no_code$m - 17800)), ]))
  )
}

# -- pairs -----------------------------------------------------------------------
# The fixture is the test's, parsed out of its file as the SKGT script does
pairs_fixture <- function() {
  exprs <- parse("tests/testthat/test-frs_network_features-local.R", keep.source = FALSE)
  is_fixture <- vapply(exprs, function(e) {
    is.call(e) && identical(e[[1]], as.name("<-")) &&
      identical(e[[2]], as.name("nf_local_features"))
  }, logical(1))
  stopifnot(sum(is_fixture) == 1L)
  env <- new.env(parent = globalenv())
  eval(exprs[[which(is_fixture)]], envir = env)
  env$nf_local_features(conn)
}
section_pairs <- function(wsg, features) {
  file <- list(SKGT = c(40495, 22), CHWK = c("", 0), SAHD = c("", 0),
               UPET = c("", 0), UTRE = c("1.05 M", "1.00 M"))[[wsg]]
  if (is.null(file)) file <- c("", "")
  r <- q("
    WITH own AS (SELECT blue_line_key, wscode_ltree FROM %1$s
                 WHERE watershed_group_code = '%2$s')
    SELECT count(*)::text AS pairs,
           (count(*) FILTER (
             WHERE b.blue_line_key NOT IN (SELECT blue_line_key FROM own)
               AND b.wscode_ltree NOT IN (SELECT wscode_ltree FROM own
                                          WHERE wscode_ltree IS NOT NULL)))::text
             AS ancestor_only
    FROM %1$s a INNER JOIN %3$s b ON %4$s(
      a.blue_line_key, a.downstream_route_measure, a.wscode_ltree, a.localcode_ltree,
      b.blue_line_key, b.downstream_route_measure, b.wscode_ltree, b.localcode_ltree,
      false, 1)
    WHERE a.watershed_group_code = '%2$s' AND b.linear_feature_id > 0",
    fwa, wsg, features, down)
  rbind(row(paste(wsg, "answer pairs"), file[1], r$pairs),
        row(paste(wsg, "pairs only a strict ancestor admits"), file[2], r$ancestor_only))
}

# -- record ----------------------------------------------------------------------
section_record <- function() {
  d <- utils::read.csv("data-raw/logs/near_river_259/bulk_compare.csv")
  short <- d$centre_diff_m[d$class == "entry" & !is.na(d$centre_diff_m) &
                             d$centre_diff_m < 0]
  rbind(row("sampled walks", 2462, nrow(d)),
        row("shorter than the reference where the entry points differ", 6, length(short)),
        row("by, metres", "14 to 67",
            sprintf("%.1f to %.1f", min(-short), max(-short))))
}

for (s in setdiff(sections, "pairs")) {
  rows <- switch(s, body = section_body(), province = section_province(),
                 bulk = section_bulk(), record = section_record())
  write_section(s, rows, if (s == "record") {
    "none: data-raw/logs/near_river_259/bulk_compare.csv, 2026-10-21"
  } else {
    image
  })
}
if ("pairs" %in% sections) {
  features <- pairs_fixture()
  for (g in groups) {
    write_section("pairs", section_pairs(g, features), image, paste0("_", tolower(g)))
  }
}
if (needs_db) DBI::dbDisconnect(conn)
