# Compare the scratch build's fish observations (port 5433) with the live local
# database's (5432), which is only read. #334.
#   Rscript data-raw/logs/bcfishobs_load_334/compare.R     prints to stdout;
#   writes placed_differently.csv beside itself.
#
# The two were loaded from different editions of the source, so counts differ.
# Keys on one side are accounted for by whether the other side's source has
# them; keys on both are compared by position. A shared key placed differently
# is one of:
#   input  a column that the row's own match type reads differs between the two
#          editions: waterbody_type for all, wbody_id for D and E (lake and
#          wetland), new_watershed_code for A, B and C (stream; B is what no
#          code matched)
#   tie    same match type, two different segments, equally far (1e-6 m) from
#          the point. process.sql takes the nearest segment of each blue line
#          without ordering equals, and for A, B and C the nearest line too
#   other  neither, a moved measure on one segment included: needs explaining
D <- "data-raw/logs/bcfishobs_load_334"
con <- function(port) {
  DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = port, dbname = "fwapg",
                 user = "postgres", password = "postgres",
                 options = "-c default_transaction_read_only=on")
}
key <- paste("substring(encode(digest(concat_ws('|', source, species_code, observation_date,",
             "utm_zone, utm_easting, utm_northing, life_stage_code, activity_code),",
             "'sha1'), 'hex') for 10)")
get <- function(port) {
  c0 <- con(port)
  on.exit(DBI::dbDisconnect(c0))
  q <- function(...) DBI::dbGetQuery(c0, paste0(...))
  tbls <- c("whse_fish.fiss_fish_obsrvtn_pnt_sp", "whse_fish.species_cd",
            "whse_fish.wdic_waterbodies", "bcfishobs.observations")
  list(
    n = vapply(tbls, function(t) as.numeric(q("SELECT count(*) AS n FROM ", t)$n), 0),
    obs = q("SELECT observation_key AS key, left(match_type, 1) AS match, blue_line_key AS blk,
               downstream_route_measure AS drm, distance_to_stream AS dist, linear_feature_id::text AS seg, wbody_id::text,
               waterbody_type, new_watershed_code FROM bcfishobs.observations"),
    src = q("SELECT DISTINCT ON (1) ", key, " AS key, regexp_replace(source, '[0-9].*', '') AS family
             FROM whse_fish.fiss_fish_obsrvtn_pnt_sp ORDER BY 1"))
}
live <- get(5432L)
new <- get(5433L)

cat("== rows\n")
print(data.frame(live = live$n, scratch = new$n, change = new$n - live$n))
cat("\n== observations by match type\n")
m <- function(x) table(factor(x$obs$match, levels = LETTERS[1:5]))
print(rbind(live = m(live), scratch = m(new)))
stopifnot(!anyDuplicated(live$obs$key), !anyDuplicated(new$obs$key))

cat("\n== keys on one side only\n")
only <- function(a, b, name) {
  k <- setdiff(a$obs$key, b$obs$key)
  gone <- !k %in% b$src$key
  cat(sprintf("only in %s: %d; %d not in the other's source, %d in it but not matched there\n",
              name, length(k), sum(gone), sum(!gone)))
  print(sort(table(source = a$src$family[match(k[gone], a$src$key)]), decreasing = TRUE))
}
only(live, new, "live")
only(new, live, "scratch")

cat("\n== keys on both sides\n")
x <- merge(live$obs, new$obs, by = "key", suffixes = c("_live", "_scratch"))
same <- x$blk_live == x$blk_scratch & x$drm_live == x$drm_scratch
stopifnot(!anyNA(same))
cat(sprintf("%d shared; %d (%.3f%%) on the same blue line at the same measure\n",
            nrow(x), sum(same), 100 * mean(same)))
d <- x[!same, ]
ne <- function(v) {
  a <- d[[paste0(v, "_live")]]
  b <- d[[paste0(v, "_scratch")]]
  is.na(a) != is.na(b) | (!is.na(a) & !is.na(b) & a != b)
}
lake <- d$match_live %in% c("D", "E") | d$match_scratch %in% c("D", "E")
stream <- d$match_live %in% c("A", "B", "C") | d$match_scratch %in% c("A", "B", "C")
input <- ne("waterbody_type") | (lake & ne("wbody_id")) | (stream & ne("new_watershed_code"))
tie <- d$match_live == d$match_scratch & ne("seg") &
  abs(d$dist_live - d$dist_scratch) <= 1e-6
d$class <- ifelse(input, "input", ifelse(tie, "tie", "other"))
print(table(class = factor(d$class, levels = c("input", "tie", "other")),
            same_line = d$blk_live == d$blk_scratch))
write.csv(d[order(d$class, d$key, method = "radix"), ], file.path(D, "placed_differently.csv"),
          row.names = FALSE)
