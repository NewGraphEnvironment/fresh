# Re-measure research/fwa_waterbody_key_polygons.md (fresh#316): how many
# FWA waterbody keys span several polygons, and how many straddle the area
# floors a rule can set (a key with one polygon under the floor and another
# at or over it).
#
# Covers the polygon tables of the two `waterbody_type` codes that carry an
# area floor (.frs_waterbody_tables(): W = wetlands, L = lakes and manmade
# waterbodies). R (rivers) takes no floor, so it is not measured.
# Per table: rows, distinct keys, NULL-key rows, keys with more than one
# polygon, the most polygons on one key, and keys straddling 1 ha and 0.5 ha.
#
# Usage (from the fresh repo root, PG* pointing at an fwapg database):
#   Rscript data-raw/waterbody_key_polygons_check.R [out_dir]
# Writes <out_dir>/summary.csv (default
# data-raw/logs/waterbody_key_polygons_316/) and a .txt stamp naming the
# database and the time.

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[[1]] else
  "data-raw/logs/waterbody_key_polygons_316"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

conn <- frs_db_conn()
# on.exit() does not fire at a script's top level; disconnect at the end.
DBI::dbExecute(conn, "SET statement_timeout = 900000")

tables <- unique(c(.frs_waterbody_tables("W"), .frs_waterbody_tables("L")))

measure_one <- function(tbl) {
  sql <- sprintf(
    "WITH k AS (
       SELECT waterbody_key, count(*) AS n, min(area_ha) AS mn,
              max(area_ha) AS mx
       FROM %s
       WHERE waterbody_key IS NOT NULL
       GROUP BY waterbody_key
     )
     SELECT
       (SELECT count(*) FROM %s) AS polygons,
       (SELECT count(*) FROM %s WHERE waterbody_key IS NULL) AS null_key_polygons,
       count(*) AS keys,
       count(*) FILTER (WHERE n > 1) AS keys_multi_polygon,
       max(n) AS max_polygons_per_key,
       count(*) FILTER (WHERE mn < 1 AND mx >= 1) AS keys_straddling_1ha,
       count(*) FILTER (WHERE mn < 0.5 AND mx >= 0.5) AS keys_straddling_0_5ha
     FROM k",
    tbl, tbl, tbl)
  res <- DBI::dbGetQuery(conn, sql)
  res[] <- lapply(res, as.numeric)
  cbind(table = tbl, res)
}

summary_df <- do.call(rbind, lapply(tables, measure_one))
print(summary_df)

db <- DBI::dbGetQuery(conn,
  "SELECT current_database() AS db,
          version() AS version")
DBI::dbDisconnect(conn)

utils::write.csv(summary_df, file.path(out_dir, "summary.csv"),
  row.names = FALSE, na = "")
writeLines(c(
  paste("measured:", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
  paste("database:", db$db),
  paste("server:", db$version)
), file.path(out_dir, "summary.txt"))
