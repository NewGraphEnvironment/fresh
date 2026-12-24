# Compare the scratch build's fish observations (port 5433) with the live local
# database's (5432), which is only read. #334.
#   Rscript data-raw/logs/bcfishobs_load_334/compare.R     prints to stdout;
#   writes placed_differently.csv beside itself.
#   ... compare.R rerun <csv>    compares the scratch build with an earlier
#   snapshot of itself, written by  ... compare.R snapshot <csv>
#
# The live observations and the live source table are different editions (a
# fifth of the first are not in the second), so keys on one side only are described by
# their own source text and looked for only in the scratch build's source.
#
# A shared key placed differently is one of:
#   input      a column that the row's own match type reads differs:
#              waterbody_type for all, wbody_id for D and E (lake and wetland),
#              new_watershed_code for A, B and C (stream; B is what no code
#              matched)
#   tie, line  on a blue line that one side chose, two or more segments are
#              equally near the point (1e-6 m). process.sql keeps one segment
#              per blue line without ordering equals, and the one it keeps
#              decides the line's measure, FWA codes and waterbody key
#   tie        two lines equally near, which it does not order for A, B and C
#   other      none of these: needs explaining
args <- commandArgs(TRUE)
out_dir <- "data-raw/logs/bcfishobs_load_334"
con <- function(port) {
  DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = port, dbname = "fwapg",
                 user = "postgres", password = "postgres",
                 options = "-c default_transaction_read_only=on")
}
hash <- paste("substring(encode(digest(concat_ws('|', source, species_code, observation_date,",
              "utm_zone, utm_easting, utm_northing, life_stage_code, activity_code),",
              "'sha1'), 'hex') for 10)")
sql_src <- paste("SELECT DISTINCT", hash, "AS key FROM whse_fish.fiss_fish_obsrvtn_pnt_sp")
sql_obs <- "SELECT observation_key AS key, left(match_type, 1) AS match, blue_line_key AS blk,
  downstream_route_measure AS drm, distance_to_stream AS dist, linear_feature_id::text AS seg,
  wbody_id::text, waterbody_type, new_watershed_code,
  btrim(regexp_replace(source, '[0-9].*', '')) AS family FROM bcfishobs.observations"
tbls <- c("whse_fish.fiss_fish_obsrvtn_pnt_sp", "whse_fish.species_cd",
          "whse_fish.wdic_waterbodies", "bcfishobs.observations")
rows <- function(c0) {
  vapply(tbls, function(t) as.numeric(DBI::dbGetQuery(c0, paste("SELECT count(*) AS n FROM", t))$n), 0)
}

new_con <- con(5433L)
new <- DBI::dbGetQuery(new_con, sql_obs)
new$blk <- as.numeric(new$blk)
if (identical(args[1], "snapshot")) {
  write.csv(new, args[2], row.names = FALSE)
  quit(save = "no")
}
rerun <- identical(args[1], "rerun")
if (rerun) {
  old <- read.csv(args[2], colClasses = c(key = "character", seg = "character", wbody_id = "character"))
  names_ab <- c("run 1", "run 2")
} else {
  live_con <- con(5432L)
  old <- DBI::dbGetQuery(live_con, sql_obs)
  names_ab <- c("live", "scratch")
  cat("== rows\n")
  print(cbind(live = rows(live_con), scratch = rows(new_con)))
  live_src <- DBI::dbGetQuery(live_con, sql_src)$key
  cat("live observations whose key is in the live source table:", sum(old$key %in% live_src),
      "of", nrow(old), "\n")
  DBI::dbDisconnect(live_con)
}
stopifnot(!anyDuplicated(old$key), !anyDuplicated(new$key))

cat("\n== observations by match type\n")
m <- function(x) table(factor(x$match, levels = LETTERS[1:5]))
print(structure(rbind(m(old), m(new)), dimnames = list(names_ab, LETTERS[1:5])))

cat("\n== keys on one side only\n")
src <- DBI::dbGetQuery(new_con, sql_src)$key
a <- old[!old$key %in% new$key, ]
b <- new[!new$key %in% old$key, ]
cat(sprintf("only in %s: %d; %d of them in the current source, so read and not stored\n",
            names_ab[1], nrow(a), sum(a$key %in% src)))
print(table(source = a$family, in_current_source = a$key %in% src))
cat(sprintf("only in %s: %d\n", names_ab[2], nrow(b)))
print(table(source = b$family))

cat("\n== keys on both sides\n")
x <- merge(old, new, by = "key", suffixes = c("_a", "_b"))
same <- x$blk_a == x$blk_b & x$drm_a == x$drm_b
stopifnot(!anyNA(same))
cat(sprintf("%d shared; %d (%.3f%%) on the same blue line at the same measure\n",
            nrow(x), sum(same), 100 * mean(same)))
d <- x[!same, ]
ne <- function(v) {
  p <- d[[paste0(v, "_a")]]
  q <- d[[paste0(v, "_b")]]
  is.na(p) != is.na(q) | (!is.na(p) & !is.na(q) & p != q)
}
lake <- d$match_a %in% c("D", "E") | d$match_b %in% c("D", "E")
stream <- d$match_a %in% c("A", "B", "C") | d$match_b %in% c("A", "B", "C")
input <- ne("waterbody_type") | (lake & ne("wbody_id")) | (stream & ne("new_watershed_code"))

# For each of the two blue lines chosen, how many of its segments are nearest.
invisible(DBI::dbExecute(new_con, "SET default_transaction_read_only = off"))
DBI::dbWriteTable(new_con, "pd", data.frame(key = rep(d$key, 2), blk = as.integer(c(d$blk_a, d$blk_b))),
                  temporary = TRUE)
near <- DBI::dbGetQuery(new_con, "
  WITH p AS (
    SELECT DISTINCT pd.key, pd.blk, (ST_Dump(s.geom)).geom AS g
      FROM pd JOIN bcfishobs.observations o ON o.observation_key = pd.key
      JOIN whse_fish.fiss_fish_obsrvtn_pnt_sp s USING (fish_observation_point_id)),
  n AS (
    SELECT p.key, p.blk, ST_Distance(s.geom, p.g) AS dd
      FROM p JOIN whse_basemapping.fwa_stream_networks_sp s ON s.blue_line_key = p.blk
       AND s.localcode_ltree IS NOT NULL AND s.edge_type <> 6010)
  SELECT key, blk, count(*) FILTER (WHERE dd - lo <= 1e-6)::int AS n
    FROM (SELECT *, min(dd) OVER (PARTITION BY key, blk) AS lo FROM n) q GROUP BY 1, 2")
DBI::dbDisconnect(new_con)
stopifnot(all(d$key %in% near$key))
tie_line <- d$key %in% near$key[near$n >= 2L]
tie <- d$match_a == d$match_b & stream & ne("seg") & abs(d$dist_a - d$dist_b) <= 1e-6
d$class <- ifelse(input, "input", ifelse(tie_line, "tie, line", ifelse(tie, "tie", "other")))
print(table(class = factor(d$class, levels = c("input", "tie, line", "tie", "other")),
            same_line = d$blk_a == d$blk_b))
print(table(class = d$class, match = paste(d$match_a, d$match_b, sep = " > ")))
far <- abs(d$dist_a - d$dist_b)
cat(sprintf("distance from the point changed by more than 1 m on %d, at most %.0f m\n",
            sum(far > 1), max(far, 0)))
if (!rerun) {
  names(d) <- sub("_a$", "_live", sub("_b$", "_scratch", names(d)))
  write.csv(d[order(d$class, d$key, method = "radix"), !grepl("^family", names(d))],
            file.path(out_dir, "placed_differently.csv"), row.names = FALSE)
}
