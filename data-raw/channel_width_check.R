# Re-measure research/fwapg_channel_width.md (fresh#317) on an fwapg
# database as it stands.
#
# Writes one long table, section / metric / value:
#   sources   - fwa_stream_networks_channel_width rows by channel_width_source,
#               province-wide
#   orders    - in the watershed group: segments per stream order and how many
#               have a width, by source
#   parity    - the group's MODELLED rows against the poisson2021 formula on
#               today's inputs, three ways of taking the area:
#                 own   - each segment's own watershed polygon (via the lut)
#                 mid   - the watershed polygon the segment's midpoint is in
#                 group - the largest area over the code pair's segments, as
#                         fwapg's channel_width_modelled.sql takes it
#               exact = within 0.01 m, near = within 5%. It also compares
#               fresh's SQL (.frs_channel_width_sql(), poisson2021) with
#               fwapg's formula as written in channel_width_modelled.sql, on
#               the same group-max inputs, row for row.
#   no_inputs - placeholder (999 code) and unmapped (NULL local code)
#               segments province-wide, which fwapg's lut build excludes; in
#               the group, the real-network order-1 segments with both inputs,
#               and the excluded segments by edge type, in or out of a
#               waterbody (count and km)
#   vca       - every drainage area (ha) where hall2007 and poisson2021 (both
#               presets from .frs_channel_width_models(), poisson unrounded)
#               cross, largest first, at four precipitations; arithmetic,
#               no database
#
# Usage (from the fresh repo root, PG* pointing at an fwapg database):
#   Rscript data-raw/channel_width_check.R [WSG] [out_dir]
# Defaults to BULK and data-raw/logs/channel_width_317/; writes summary.csv
# and a .txt stamp naming the database and the time.

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
wsg <- toupper(if (length(args) >= 1) args[[1]] else "BULK")
stopifnot(grepl("^[A-Z]{4}$", wsg))
out_dir <- if (length(args) >= 2) args[[2]] else
  "data-raw/logs/channel_width_317"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

conn <- frs_db_conn()
# on.exit() does not fire at a script's top level; disconnect at the end.
DBI::dbExecute(conn, "SET statement_timeout = 1800000")

q <- function(sql) {
  res <- DBI::dbGetQuery(conn, sql)
  num <- vapply(res, function(x) inherits(x, "integer64") || is.numeric(x),
                logical(1))
  res[num] <- lapply(res[num], as.numeric)
  res
}
long <- function(section, df, metric_cols, value_col) {
  data.frame(
    section = section,
    metric = do.call(paste, c(unname(as.list(df[metric_cols])), sep = ":")),
    value = df[[value_col]])
}
wsg_sql <- sprintf("'%s'", wsg)
streams <- "whse_basemapping.fwa_stream_networks_sp"
cw_tbl <- "whse_basemapping.fwa_stream_networks_channel_width"

# ---- sources ---------------------------------------------------------------
src <- q(sprintf(
  "SELECT coalesce(channel_width_source, 'NULL') AS source, count(*) AS n
   FROM %s GROUP BY 1 ORDER BY 1", cw_tbl))
src <- rbind(src, data.frame(source = "total", n = sum(src$n)))

# ---- orders ----------------------------------------------------------------
ord <- q(sprintf(
  "SELECT s.stream_order::text AS stream_order,
          coalesce(cw.channel_width_source, 'none') AS source, count(*) AS n
   FROM %s s
   LEFT JOIN %s cw ON cw.linear_feature_id = s.linear_feature_id
                  AND cw.channel_width IS NOT NULL
   WHERE s.watershed_group_code = %s
   GROUP BY 1, 2 ORDER BY 1, 2", streams, cw_tbl, wsg_sql))

# ---- parity ----------------------------------------------------------------
m <- .frs_channel_width_models("poisson2021")
fresh_expr <- .frs_channel_width_sql(m, "g.area_group", "p.map_upstream")
par <- q(sprintf(
  "WITH grp AS (
     -- fwapg channel_width_modelled.sql: largest area over the code pair
     SELECT s.wscode_ltree, s.localcode_ltree, s.watershed_group_code,
            max(coalesce(ua.upstream_area_ha, 0)) AS area_group
     FROM %1$s s
     LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l
       ON s.linear_feature_id = l.linear_feature_id
     JOIN whse_basemapping.fwa_watersheds_upstream_area ua
       ON l.watershed_feature_id = ua.watershed_feature_id
     WHERE s.localcode_ltree IS NOT NULL AND s.watershed_group_code = %3$s
     GROUP BY 1, 2, 3
   ),
   r AS (
     SELECT cw.channel_width AS stored, ua.upstream_area_ha AS area_own,
            g.area_group, p.map_upstream,
            CASE WHEN ua.upstream_area_ha IS NOT NULL AND p.map_upstream IS NOT NULL
              THEN round(exp(0.3071300 + 0.4577882 *
                (ln(ua.upstream_area_ha + 1) + ln(p.map_upstream + 1) - ln(100) - ln(1000)))::numeric, 2)
            END AS est_own,
            CASE WHEN g.area_group IS NOT NULL AND p.map_upstream IS NOT NULL
              THEN round(exp(0.3071300 + 0.4577882 *
                (ln(g.area_group + 1) + ln(coalesce(p.map_upstream, 0) + 1) - ln(100) - ln(1000)))::numeric, 2)
            END AS est_group,
            CASE WHEN g.area_group IS NOT NULL AND p.map_upstream IS NOT NULL
              THEN %4$s END AS est_fresh
     FROM %1$s s
     JOIN %2$s cw ON cw.linear_feature_id = s.linear_feature_id
     LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l
       ON s.linear_feature_id = l.linear_feature_id
     LEFT JOIN whse_basemapping.fwa_watersheds_upstream_area ua
       ON l.watershed_feature_id = ua.watershed_feature_id
     LEFT JOIN grp g ON g.wscode_ltree = s.wscode_ltree
       AND g.localcode_ltree = s.localcode_ltree
       AND g.watershed_group_code = s.watershed_group_code
     LEFT JOIN whse_basemapping.fwa_stream_networks_mean_annual_precip p
       ON p.wscode_ltree = s.wscode_ltree AND p.localcode_ltree = s.localcode_ltree
     WHERE s.watershed_group_code = %3$s AND cw.channel_width_source = 'MODELLED'
   )
   SELECT
     count(*) AS modelled_rows,
     count(est_own) AS own_rows_with_inputs,
     count(*) FILTER (WHERE abs(est_own - stored::numeric) <= 0.01) AS own_exact,
     count(*) FILTER (WHERE abs(est_own - stored::numeric) <= 0.05 * stored::numeric) AS own_near,
     count(est_group) AS group_rows_with_inputs,
     count(*) FILTER (WHERE abs(est_group - stored::numeric) <= 0.01) AS group_exact,
     count(*) FILTER (WHERE abs(est_group - stored::numeric) <= 0.05 * stored::numeric) AS group_near,
     percentile_cont(0.5) WITHIN GROUP (
       ORDER BY (est_group / nullif(stored::numeric, 0))::double precision
     ) AS group_median_ratio,
     count(*) FILTER (WHERE est_fresh IS NOT NULL AND est_fresh::numeric = est_group) AS fresh_equals_fwapg_formula,
     count(*) FILTER (WHERE est_fresh IS NOT NULL AND est_fresh::numeric <> est_group) AS fresh_differs_fwapg_formula
   FROM r", streams, cw_tbl, wsg_sql, fresh_expr))
# A third way of taking "the segment's own" area: the fundamental watershed
# polygon its midpoint falls in (lowest watershed_feature_id on a tie).
mid <- q(sprintf(
  "WITH s AS (
     SELECT s.wscode_ltree, s.localcode_ltree, cw.channel_width AS stored,
            ST_LineInterpolatePoint(ST_Force2D(ST_LineMerge(s.geom)), 0.5) AS pt
     FROM %1$s s
     JOIN %2$s cw ON cw.linear_feature_id = s.linear_feature_id
     WHERE s.watershed_group_code = %3$s AND cw.channel_width_source = 'MODELLED'
   ),
   o AS (
     SELECT s.*, (
       SELECT ua.upstream_area_ha
       FROM whse_basemapping.fwa_watersheds_poly w
       JOIN whse_basemapping.fwa_watersheds_upstream_area ua
         USING (watershed_feature_id)
       WHERE w.watershed_group_code = %3$s AND ST_Intersects(w.geom, s.pt)
       ORDER BY w.watershed_feature_id LIMIT 1) AS area_mid
     FROM s
   ),
   r AS (
     SELECT o.stored,
            round(exp(0.3071300 + 0.4577882 *
              (ln(o.area_mid + 1) + ln(p.map_upstream + 1) - ln(100) - ln(1000)))::numeric, 2) AS est
     FROM o
     LEFT JOIN whse_basemapping.fwa_stream_networks_mean_annual_precip p
       ON p.wscode_ltree = o.wscode_ltree AND p.localcode_ltree = o.localcode_ltree
   )
   SELECT count(est) AS mid_rows_with_inputs,
          count(*) FILTER (WHERE abs(est - stored::numeric) <= 0.01) AS mid_exact,
          count(*) FILTER (WHERE abs(est - stored::numeric) <= 0.05 * stored::numeric) AS mid_near
   FROM r", streams, cw_tbl, wsg_sql))
par <- cbind(par, mid)
# How many code pairs give their MODELLED segments more than one distinct lut
# area. count(DISTINCT) ignores NULL, so a segment with no lut area of its own
# is not counted here; it still differs from the group max (which has one).
lut_pairs <- q(sprintf(
  "SELECT count(*) AS code_pairs,
          count(*) FILTER (WHERE n_area > 1) AS code_pairs_lut_area_varies
   FROM (
     SELECT s.wscode_ltree, s.localcode_ltree,
            count(DISTINCT ua.upstream_area_ha) AS n_area
     FROM %1$s s
     JOIN %2$s cw ON cw.linear_feature_id = s.linear_feature_id
     LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l
       ON l.linear_feature_id = s.linear_feature_id
     LEFT JOIN whse_basemapping.fwa_watersheds_upstream_area ua
       ON ua.watershed_feature_id = l.watershed_feature_id
     WHERE s.watershed_group_code = %3$s AND cw.channel_width_source = 'MODELLED'
     GROUP BY 1, 2) k", streams, cw_tbl, wsg_sql))
par <- cbind(par, lut_pairs)
par_long <- data.frame(section = "parity", metric = names(par),
                       value = unlist(par[1, ], use.names = FALSE))

# ---- no_inputs -------------------------------------------------------------
excluded <- "(s.fwa_watershed_code LIKE '999%' OR s.local_watershed_code IS NULL)"
prov <- q(sprintf(
  "SELECT count(*) AS segments,
          count(*) FILTER (WHERE %s) AS excluded
   FROM %s s", excluded, streams))
o1 <- q(sprintf(
  "SELECT count(*) AS real_order1,
          count(*) FILTER (WHERE ua.upstream_area_ha IS NOT NULL
                             AND p.map_upstream IS NOT NULL) AS real_order1_both_inputs
   FROM %s s
   LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l
     ON s.linear_feature_id = l.linear_feature_id
   LEFT JOIN whse_basemapping.fwa_watersheds_upstream_area ua
     ON l.watershed_feature_id = ua.watershed_feature_id
   LEFT JOIN whse_basemapping.fwa_stream_networks_mean_annual_precip p
     ON p.wscode_ltree = s.wscode_ltree AND p.localcode_ltree = s.localcode_ltree
   WHERE s.watershed_group_code = %s AND s.stream_order = 1
     AND NOT %s", streams, wsg_sql, excluded))
exc <- q(sprintf(
  "SELECT CASE WHEN s.fwa_watershed_code LIKE '999%%' THEN 'placeholder'
               ELSE 'unmapped' END AS kind,
          s.edge_type::text AS edge_type,
          CASE WHEN s.waterbody_key IS NULL THEN 'out' ELSE 'in' END AS waterbody,
          count(*) AS n, round(sum(s.length_metre)::numeric / 1000, 1) AS km
   FROM %s s
   WHERE s.watershed_group_code = %s AND %s
   GROUP BY 1, 2, 3 ORDER BY 1, 2, 3", streams, wsg_sql, excluded))
# A group with no placeholder or unmapped segments gives zero rows, which
# transform() cannot label; it then adds nothing to the summary.
exc_long <- if (nrow(exc) == 0) NULL else rbind(
  long("no_inputs", transform(exc, unit = "n"), c("kind", "edge_type", "waterbody", "unit"), "n"),
  long("no_inputs", transform(exc, unit = "km"), c("kind", "edge_type", "waterbody", "unit"), "km"))

# ---- vca -------------------------------------------------------------------
hall <- .frs_channel_width_models("hall2007")
width <- function(mm, area, precip) {
  mm$k * ((area + mm$a_off) / mm$a_div)^mm$a * ((precip + mm$p_off) / mm$p_div)^mm$b
}
gap <- function(area, precip) width(hall, area, precip) - width(m, area, precip)
# Every crossing: scan a log grid of areas for sign changes, refine each.
crossings <- function(precip) {
  grid <- 10^seq(-6, 7, length.out = 5001)
  g <- gap(grid, precip)
  i <- which(diff(sign(g)) != 0)
  roots <- vapply(i, function(j) {
    stats::uniroot(gap, grid[c(j, j + 1)], precip = precip, tol = 1e-10)$root
  }, numeric(1))
  sort(roots, decreasing = TRUE)
}
precips <- c(12, 100, 1000, 4000)
vca <- do.call(rbind, lapply(precips, function(pp) {
  x <- crossings(pp)
  if (length(x) == 0) return(data.frame(precip_mm = pp, crossing = "none", ha = NA_real_))
  data.frame(precip_mm = pp, crossing = seq_along(x), ha = x)
}))

# ---- write -----------------------------------------------------------------
summary_df <- rbind(
  long("sources", src, "source", "n"),
  long("orders", ord, c("stream_order", "source"), "n"),
  par_long,
  data.frame(section = "no_inputs",
             metric = c("province_segments", "province_excluded",
                        paste0(tolower(wsg), "_real_order1"),
                        paste0(tolower(wsg), "_real_order1_both_inputs")),
             value = c(prov$segments, prov$excluded, o1$real_order1,
                       o1$real_order1_both_inputs)),
  exc_long,
  long("vca", vca, c("precip_mm", "crossing"), "ha"))
summary_df$value <- signif(summary_df$value, 10)
print(summary_df, row.names = FALSE)

db <- DBI::dbGetQuery(conn,
  "SELECT current_database() AS db, version() AS version")
DBI::dbDisconnect(conn)

utils::write.csv(summary_df, file.path(out_dir, "summary.csv"),
  row.names = FALSE, na = "")
writeLines(c(
  paste("measured:", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
  paste("watershed group:", wsg),
  paste("database:", db$db),
  paste("server:", db$version)
), file.path(out_dir, "summary.txt"))
