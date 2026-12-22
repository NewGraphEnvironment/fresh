# What exit breaks change (#85): counts, segments and habitat with
# frs_break_find(exits = ) and frs_habitat(breaks_gradient_exits = ) off and on.
# research/gradient_breaks.md quotes the CSVs this writes.
#
#   Rscript data-raw/break_exits_85.R breaks <GROUP>
#     One group's gradient breaks, with link's four access classes and with its
#     ten-class ladder: entries, exits, exits too close to a segment's end to
#     split at, segments and segments under 5 m before and after splitting,
#     and the finder's and the splitter's time with exits off, on, on, off.
#     Also checks the finder's rows against the R oracle over the whole group,
#     but for lines with two vertices at one measure.
#   Rscript data-raw/break_exits_85.R link <GROUP> <lib of main> <lib of branch>
#     link's own call from two installed builds, compared both ways.
#   Rscript data-raw/break_exits_85.R habitat <GROUP or area> <SPECIES>
#     frs_habitat() off and on for one species, at the gradients of all of
#     .species, so runs for different species split the network identically and
#     can run side by side.
#   Rscript data-raw/break_exits_85.R time
#     frs_habitat() on Burton Creek's subtree (watershed group ADMS), off, on,
#     on, off, twice. Run it with nothing else on the database.
#   Rscript data-raw/break_exits_85.R slope <GROUP> [<GROUP> ...]
#     Each group's length-weighted mean of the FWA gradient column.
#
# Each writes its CSVs to data-raw/logs/break_exits_85/, whose README lists
# them. It connects with
# frs_db_conn(), so point PG* at a database that holds fwapg.
args <- commandArgs(trailingOnly = TRUE)
mode <- args[1]
stopifnot(mode %in% c("breaks", "link", "habitat", "time", "slope"))
suppressMessages(pkgload::load_all(".", quiet = TRUE))
source("tests/testthat/helper-break_exits_85.R")
dir_log <- "data-raw/logs/break_exits_85"
dir.create(dir_log, showWarnings = FALSE, recursive = TRUE)
conn <- frs_db_conn()
DBI::dbExecute(conn, "SET client_min_messages TO warning")
run <- paste0("x85_", Sys.getpid())
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
x <- function(...) invisible(DBI::dbExecute(conn, sprintf(...)))
# Drop this run's tables at the end, and when an error halts the script: an exit
# finalizer runs in both cases, where on.exit() does nothing at the top level. A
# killed run leaves them.
invisible(reg.finalizer(environment(), function(e) {
  left <- q("SELECT relname FROM pg_class c
             JOIN pg_namespace n ON n.oid = c.relnamespace
             WHERE nspname = 'working' AND relkind = 'r'
               AND relname ~ '(^|_)%s_'", run)$relname
  for (t in left) x("DROP TABLE IF EXISTS working.%s", t)
  DBI::dbDisconnect(conn)
}, onexit = TRUE))
secs <- function(expr) {
  t0 <- Sys.time()
  force(expr)
  as.numeric(difftime(Sys.time(), t0, units = "secs"))
}
save_csv <- function(d, name) {
  utils::write.csv(d, file.path(dir_log, paste0(name, ".csv")), row.names = FALSE)
  print(d, row.names = FALSE)
}

.classes <- list(
  link_4 = c("1500" = 0.15, "2000" = 0.20, "2500" = 0.25, "3000" = 0.30),
  link_10 = c("249" = 0.0249, "349" = 0.0349, "449" = 0.0449, "549" = 0.0549,
              "649" = 0.0649, "849" = 0.0849, "1049" = 0.1049, "1500" = 0.15,
              "2000" = 0.20, "2500" = 0.25))
.species <- c("BT", "CH", "CO", "ST")
.burton <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

group_table <- function(group) {
  stopifnot(grepl("^[A-Z]{4}$", group))
  x("CREATE TEMP TABLE %s_seg AS
     SELECT linear_feature_id, blue_line_key, downstream_route_measure,
            upstream_route_measure, geom
     FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = '%s'", run, group)
  x("CREATE INDEX ON %s_seg (blue_line_key)", run)
  x("ANALYZE %s_seg", run)
}

# frs_break_apply() lists a table's columns from its schema's name, and a temp
# table's schema is pg_temp_<n>, so the split runs on a working table.
apply_breaks <- function(cut, breaks) {
  x("DROP TABLE IF EXISTS %s", cut)
  x("CREATE TABLE %s AS SELECT * FROM %s_seg", cut, run)
  secs(frs_break_apply(conn, cut, breaks))
}

if (mode == "breaks") {
  group <- args[2]
  group_table(group)
  seg <- paste0(run, "_seg")
  cut_tbl <- function(e) {
    sprintf("working.%s_cut_%s", run, if (e) "on" else "off")
  }
  v <- b85_vertices(conn, paste("SELECT blue_line_key FROM", seg))
  tied <- unique(v$blue_line_key[duplicated(v[c("blue_line_key", "m")])])
  out <- lapply(names(.classes), function(k) {
    t <- lapply(c(FALSE, TRUE, TRUE, FALSE), function(e) {
      to <- sprintf("pg_temp.%s_%s", run, if (e) "on" else "off")
      find <- secs(frs_break_find(conn, seg, to, attribute = "gradient",
                                  classes = .classes[[k]], exits = e))
      split <- apply_breaks(cut_tbl(e), to)
      data.frame(exits = e, find = find, split = split)
    })
    t <- do.call(rbind, t)
    on <- q("SELECT blue_line_key, downstream_route_measure::float8 AS m,
                    gradient_class AS cls, label
             FROM pg_temp.%s_on ORDER BY 1, 2", run)
    off <- q("SELECT blue_line_key, downstream_route_measure::float8 AS m,
                     gradient_class AS cls, label
              FROM pg_temp.%s_off ORDER BY 1, 2", run)
    ent <- on[on$label != "gradient_exit", ]
    rownames(ent) <- NULL
    stopifnot(identical(ent, off))
    # The oracle over every line with no two vertices at one measure
    keep <- !v$blue_line_key %in% tied
    want <- b85_oracle(v[keep, ], b85_class(v$g[keep], .classes[[k]]))
    got <- on[!on$blue_line_key %in% tied, ]
    stopifnot(nrow(want) == nrow(got),
              all(want$blue_line_key == got$blue_line_key),
              all(abs(want$m - got$m) < 1e-6), all(want$cls == got$cls))
    # A split is at a whole metre, more than 1 m from both ends of a segment
    pos <- q("SELECT count(*)::int AS exits_at,
                count(*) FILTER (WHERE cut)::int AS cut,
                count(*) FILTER (WHERE on_line AND NOT cut)::int AS too_close,
                count(*) FILTER (WHERE NOT on_line)::int AS outside
              FROM (SELECT DISTINCT blue_line_key b,
                      round(downstream_route_measure::numeric, 0) m
                    FROM pg_temp.%1$s_on WHERE label = 'gradient_exit') e
              CROSS JOIN LATERAL (
                SELECT EXISTS (SELECT 1 FROM %1$s_seg s
                         WHERE s.blue_line_key = e.b
                           AND e.m - s.downstream_route_measure > 1
                           AND s.upstream_route_measure - e.m > 1) AS cut,
                       EXISTS (SELECT 1 FROM %1$s_seg s
                         WHERE s.blue_line_key = e.b
                           AND e.m >= s.downstream_route_measure - 1
                           AND e.m <= s.upstream_route_measure + 1) AS on_line
              ) k", run)
    n <- function(t) q("SELECT count(*)::int AS n FROM %s", t)$n
    short <- function(t) {
      q("SELECT count(*)::int AS n FROM %s WHERE ST_Length(geom) < 5", t)$n
    }
    data.frame(
      group = group, classes = k, n_classes = length(.classes[[k]]),
      vertices = nrow(v), lines_tied = length(tied),
      entries = nrow(off), exits = sum(on$label == "gradient_exit"),
      exit_positions = pos$exits_at, exits_cut = pos$cut,
      exits_within_1m = pos$too_close, exits_outside_group = pos$outside,
      segments_base = n(seg), segments_off = n(cut_tbl(FALSE)),
      segments_on = n(cut_tbl(TRUE)),
      under_5m_base = short(seg), under_5m_off = short(cut_tbl(FALSE)),
      under_5m_on = short(cut_tbl(TRUE)),
      find_s_off = round(mean(t$find[!t$exits]), 2),
      find_s_on = round(mean(t$find[t$exits]), 2),
      split_s_off = round(mean(t$split[!t$exits]), 2),
      split_s_on = round(mean(t$split[t$exits]), 2))
  })
  for (e in c(FALSE, TRUE)) x("DROP TABLE IF EXISTS %s", cut_tbl(e))
  save_csv(do.call(rbind, out), paste0("breaks_", group))
  # How long steep runs are, and how many a 500 m window would not see (#85's
  # question about a coarser interval): a run counts as missed when no vertex
  # in it is steep over the 500 m above it. Length is from the run's first
  # vertex to its exit, so a run that reaches the last vertex is left out.
  v500 <- b85_vertices(conn, paste("SELECT blue_line_key FROM", seg), 500L)
  # One sortable number per position: no measure reaches 1e7 m
  at <- function(b, m) match(b, sort(unique(v$blue_line_key))) * 1e7 + m
  runs <- lapply(names(.classes), function(k) {
    keep <- !v$blue_line_key %in% tied
    o <- b85_oracle(v[keep, ], b85_class(v$g[keep], .classes[[k]]))
    # Entries and exits alternate by run: a run starts at the first row of a
    # line and at the first row after an exit
    o <- o[order(o$blue_line_key, o$m), ]
    n <- nrow(o)
    first <- c(TRUE, o$blue_line_key[-1] != o$blue_line_key[-n] | o$cls[-n] == 0)
    o$start <- o$m[first][cumsum(first)]
    ex <- o[o$cls == 0, ]
    len <- ex$m - ex$start
    steep <- sort(at(v500$blue_line_key, v500$m)[v500$g >= min(.classes[[k]])])
    seen <- findInterval(at(ex$blue_line_key, ex$m) - 0.005, steep) >
      findInterval(at(ex$blue_line_key, ex$start) - 0.005, steep)
    data.frame(group = group, classes = k, runs_with_exit = length(len),
               under_100m = sum(len < 100), under_500m = sum(len < 500),
               missed_by_500m_window = sum(!seen),
               median_m = round(stats::median(len), 1))
  })
  save_csv(do.call(rbind, runs), paste0("run_lengths_", group))
}

if (mode == "link") {
  group <- args[2]
  seg <- paste0("working.", run, "_seg")
  x("CREATE TABLE %s AS SELECT DISTINCT blue_line_key
     FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = '%s'", seg, group)
  one <- function(lib, side, k) {
    to <- sprintf("working.%s_%s_%s", run, side, k)
    cls <- .classes[[k]]
    code <- sprintf('library(fresh, lib.loc = "%s"); c <- frs_db_conn()
      frs_break_find(c, "%s", attribute = "gradient",
        classes = c(%s), to = "%s")', lib, seg,
      paste(sprintf("\"%s\" = %s", names(cls), cls), collapse = ", "), to)
    stopifnot(system2(file.path(R.home("bin"), "Rscript"),
                      c("-e", shQuote(code)), stdout = FALSE) == 0L)
    to
  }
  out <- lapply(names(.classes), function(k) {
    a <- one(args[3], "main", k)
    b <- one(args[4], "branch", k)
    n <- function(s) q("SELECT count(*)::int AS n FROM (%s) z", s)$n
    d <- data.frame(group = group, classes = k,
      rows_main = n(paste("SELECT * FROM", a)),
      rows_branch = n(paste("SELECT * FROM", b)),
      main_not_branch = n(sprintf("SELECT * FROM %s EXCEPT ALL SELECT * FROM %s", a, b)),
      branch_not_main = n(sprintf("SELECT * FROM %s EXCEPT ALL SELECT * FROM %s", b, a)))
    x("DROP TABLE %s", a)
    x("DROP TABLE %s", b)
    d
  })
  x("DROP TABLE %s", seg)
  save_csv(do.call(rbind, out), paste0("link_call_", group))
}

# Every gradient the four species' job would break at
all_breaks <- function() {
  p <- frs_params(
    csv = system.file("extdata", "parameters_habitat_thresholds.csv",
                      package = "fresh"),
    rules_yaml = system.file("extdata", "parameters_habitat_rules.yaml",
                             package = "fresh"))
  pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
                                    package = "fresh"))
  b <- c(pf$access_gradient_max[pf$species_code %in% .species],
         unlist(lapply(p[.species], function(s) {
           c(s$spawn_gradient_max, s$rear_gradient_max)
         })))
  sort(unique(b[!is.na(b)]))
}

job <- function(aoi, species, exits, tag) {
  t <- sprintf("working.%s_%s%s", run, tag, c(s = "_s", h = "_h"))
  names(t) <- c("s", "h")
  r <- frs_habitat(conn, aoi = aoi, species = species,
    label = paste0(run, "_", tag), breaks_gradient = all_breaks(),
    to_streams = t[["s"]], to_habitat = t[["h"]],
    breaks_gradient_exits = exits, verbose = FALSE)
  list(t = t, r = r)
}
drop_job <- function(j) for (t in j$t) x("DROP TABLE IF EXISTS %s", t)

if (mode == "habitat") {
  area <- args[2]
  sp <- args[3]
  stopifnot(sp %in% .species)
  aoi <- if (area == "BURTON") .burton else
    sprintf("watershed_group_code = '%s'", area)
  j <- list(off = job(aoi, sp, FALSE, "off"), on = job(aoi, sp, TRUE, "on"))
  km <- function(k, flag) {
    q("SELECT coalesce(sum(s.length_metre) / 1000, 0)::float8 AS km
       FROM %s s JOIN %s h USING (linear_feature_id, id_segment,
                                  watershed_group_code)
       WHERE h.%s", j[[k]]$t[["s"]], j[[k]]$t[["h"]], flag)$km
  }
  acc <- q("WITH a AS (SELECT s.*, h.accessible FROM %s s JOIN %s h USING
                       (linear_feature_id, id_segment, watershed_group_code)),
                 b AS (SELECT s.*, h.accessible FROM %s s JOIN %s h USING
                       (linear_feature_id, id_segment, watershed_group_code))
            SELECT count(*)::int AS pieces,
              count(*) FILTER (WHERE a.accessible AND NOT b.accessible)::int AS gained,
              count(*) FILTER (WHERE b.accessible AND NOT a.accessible)::int AS lost,
              coalesce(sum(a.length_metre) FILTER
                (WHERE b.accessible AND NOT a.accessible), 0)::float8 AS lost_m
            FROM a JOIN b ON b.linear_feature_id = a.linear_feature_id
              AND a.downstream_route_measure >= b.downstream_route_measure - 0.01
              AND a.upstream_route_measure <= b.upstream_route_measure + 0.01",
           j$on$t[["s"]], j$on$t[["h"]], j$off$t[["s"]], j$off$t[["h"]])
  flags <- c("accessible", "spawning", "rearing", "lake_rearing",
             "wetland_rearing")
  d <- data.frame(area = area, species = sp,
    segments_off = j$off$r$n_segments, segments_on = j$on$r$n_segments,
    pieces_matched = acc$pieces, access_gained = acc$gained,
    access_lost = acc$lost, access_lost_m = round(acc$lost_m, 1))
  for (f in flags) {
    d[[paste0(f, "_km_off")]] <- round(km("off", f), 3)
    d[[paste0(f, "_km_on")]] <- round(km("on", f), 3)
  }
  for (k in j) drop_job(k)
  save_csv(d, paste("habitat", area, sp, sep = "_"))
}

if (mode == "time") {
  # One pair first, so neither side pays for a cold cache
  for (e in c(FALSE, TRUE)) drop_job(job(.burton, .species, e, "warm"))
  out <- lapply(c(FALSE, TRUE, TRUE, FALSE, FALSE, TRUE, TRUE, FALSE), function(e) {
    s <- secs(j <- job(.burton, .species, e, "t"))
    drop_job(j)
    data.frame(area = "BURTON", exits = e, segments = j$r$n_segments,
               elapsed_s = round(s, 2))
  })
  save_csv(do.call(rbind, out), "time_BURTON")
}

if (mode == "slope") {
  groups <- args[-1]
  stopifnot(length(groups) > 0, grepl("^[A-Z]{4}$", groups))
  save_csv(q("SELECT watershed_group_code AS \"group\",
                round((sum(gradient * length_metre) / sum(length_metre))::numeric,
                      3)::float8 AS mean_gradient
              FROM whse_basemapping.fwa_stream_networks_sp
              WHERE watershed_group_code IN (%s) AND gradient IS NOT NULL
              GROUP BY 1 ORDER BY 1",
             paste0("'", groups, "'", collapse = ", ")), "mean_gradient")
}
