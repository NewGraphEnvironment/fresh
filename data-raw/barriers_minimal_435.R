# What link's province-wide builds lose where frs_barriers_minimal() deletes every
# barrier on a line (#435), measured before the fix.
#
# link reduces each species' barriers once per watershed group, cuts its network
# at what is left, and drops its working tables. So the set each group reduced is
# rebuilt here from the build's stored `barriers` and `barrier_overrides`, and
# reduced twice: by the statement frs_barriers_minimal() ran at v0.68.1, whose
# text is written below, and by the three steps of the issue (on one line
# the function's answer counts only where the measure is the lower one; only a
# KEPT barrier removes another; a ring keeps its first).
#
#   falling  the lines whose codes put a lower segment upstream of a higher one
#   known    the issue's own figures, taken again on the stored tables it names
#   measure  one watershed group at a time, per build and species:
#              A  the barriers with no kept one at or below them, and those that
#                 come back under the three steps
#              B  which of those are a missing cut: the segment there would be
#                 split by frs_break_apply()'s own rule
#              C  the segments with a missing cut: access, km, habitat
#              D  on the falling lines, segments that read blocked with no
#                 barrier below them (the walk's defect, not this function's)
#   near     segments that read accessible with a barrier 1 to 1.5 m above their
#            start, which neither cuts (rounded to the metre it is within 1 m of
#            the end) nor blocks (the access walk's tolerance is 1 m)
#   summary  the logs, from the groups measured so far
#
# Two checks need no reduction of their own. `kept_uncut` counts barriers the old
# statement keeps where frs_break_apply()'s rule would still cut the build: it is
# 0 when the rebuilt set is the set link reduced. A kept barrier the rule skips,
# within a rounded metre of a segment's end, is not counted there (`near` is). `scan` lists accessible segments with a barrier inside
# them that are not among the missing cuts.
#
# Usage (from the fresh repo root):
#   Rscript data-raw/barriers_minimal_435.R [section ...] [--groups=TATR,ATNA]
#     [--builds=fresh_default_minimal,fresh_default] [--workers=4] [--cache=<dir>]
# A group already in the cache is not measured again. Writes
# data-raw/logs/barriers_minimal_435/.
#
# Connects through FRESH_PG*, defaulting to the docker/ container. It reads, and
# writes session temp tables only.

args <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default) {
  hit <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(hit)) sub("^[^=]*=", "", hit[length(hit)]) else default
}
sections_all <- c("falling", "known", "measure", "near", "summary")
sections <- args[!startsWith(args, "--")]
stopifnot(all(sections %in% sections_all))
if (!length(sections)) sections <- sections_all
groups_arg <- strsplit(opt("groups", ""), ",", fixed = TRUE)[[1]]
builds <- strsplit(opt("builds", "fresh_default_minimal,fresh_default"), ",",
                   fixed = TRUE)[[1]]
workers <- as.integer(opt("workers", "4"))
cache <- opt("cache", file.path(tools::R_user_dir("fresh", "cache"),
                                "barriers_minimal_435"))
out_dir <- opt("out", "data-raw/logs/barriers_minimal_435")
stopifnot(grepl("^[A-Z]{3,5}$", groups_arg), grepl("^[a-z_0-9]+$", builds),
          workers >= 1L)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(cache, recursive = TRUE, showWarnings = FALSE)

# -- shared with the workers ---------------------------------------------------

# PGHOSTADDR and PGSERVICE are unset for the connect: libpq takes the address
# from either ahead of `host`, so FRESH_PGHOST alone would not decide it (#311).
bm_connect <- function() {
  conn <- withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("FRESH_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
    dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
    user = Sys.getenv("FRESH_PGUSER", "postgres"),
    password = Sys.getenv("FRESH_PGPASSWORD", "postgres"),
    bigint = "numeric", connect_timeout = 10L,
    application_name = "fresh_435_measure"
  ))
  for (s in c("SET client_min_messages = warning",
              "SET statement_timeout = '10min'", "SET lock_timeout = '30s'",
              "SET search_path = public, whse_basemapping",
              "SET temp_buffers = '128MB'", "SET maintenance_work_mem = '256MB'")) {
    DBI::dbExecute(conn, s)
  }
  conn
}

bm_run <- function(conn, ...) invisible(DBI::dbExecute(conn, paste0(...)))
bm_get <- function(conn, ...) DBI::dbGetQuery(conn, paste0(...))
bm_temp <- function(conn, name, sql, gist = character(0), btree = character(0)) {
  bm_run(conn, "DROP TABLE IF EXISTS pg_temp.", name)
  bm_run(conn, "CREATE TEMP TABLE ", name, " AS ", sql)
  for (i in gist) bm_run(conn, "CREATE INDEX ON ", name, " USING gist (", i, ")")
  for (i in btree) bm_run(conn, "CREATE INDEX ON ", name, " (", i, ")")
  bm_run(conn, "ANALYZE ", name)
}

# `hi` is upstream of `lo`, as frs_barriers_minimal() asks it at 1 m
bm_up <- function(lo, hi) {
  sprintf("whse_basemapping.fwa_upstream(
      %1$s.blue_line_key, %1$s.downstream_route_measure,
      %1$s.wscode_ltree, %1$s.localcode_ltree,
      %2$s.blue_line_key, %2$s.downstream_route_measure,
      %2$s.wscode_ltree, %2$s.localcode_ltree, false, 1)", lo, hi)
}
# the same, and on one line only where its measure is lower
bm_below <- function(lo, hi) {
  sprintf("%s AND (%2$s.blue_line_key <> %3$s.blue_line_key OR
      %2$s.downstream_route_measure < %3$s.downstream_route_measure)",
          bm_up(lo, hi), lo, hi)
}

# Reduce the temp table `raw` (rid, blue_line_key, downstream_route_measure, both
# codes) both ways. rid numbers the rows by line, measure and codes, so "the
# first" of a ring is the lowest rid. Returns the rids each way keeps and the
# rids each leaves with no kept row at or below: on one line by the measures
# alone, between two lines by the function.
#
# The three steps start from what the old statement keeps. Those rows have no
# row upstream-of which they count, so the first step keeps them whatever the
# order, and what is left to decide is only the rows with none of them below.
bm_reduce <- function(conn) {
  cols <- "rid, blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree"
  sel <- paste("SELECT", cols, "FROM raw")
  count <- function(t) bm_get(conn, "SELECT count(*) n FROM ", t)$n
  rids <- function(sql) bm_get(conn, sql, " ORDER BY rid")$rid
  none_below <- function(kept) rids(paste0("SELECT r.rid FROM todo r
    WHERE NOT EXISTS (SELECT 1 FROM ", kept, " k WHERE k.rid = r.rid)
      AND NOT EXISTS (SELECT 1 FROM ", kept, " k
        WHERE k.blue_line_key = r.blue_line_key
          AND k.downstream_route_measure <= r.downstream_route_measure + 1)
      AND NOT EXISTS (SELECT 1 FROM ", kept, " k
        WHERE k.blue_line_key <> r.blue_line_key AND ", bm_up("k", "r"), ")"))

  t0 <- Sys.time()
  bm_temp(conn, "bm", sel, "wscode_ltree", "blue_line_key")
  # frs_barriers_minimal() at v0.68.1, word for word but for the table's name
  bm_run(conn, "
    DELETE FROM bm a
    WHERE EXISTS (
      SELECT 1 FROM bm b
      WHERE b.ctid <> a.ctid
        AND whse_basemapping.fwa_upstream(
          b.blue_line_key, b.downstream_route_measure,
          b.wscode_ltree, b.localcode_ltree,
          a.blue_line_key, a.downstream_route_measure,
          a.wscode_ltree, a.localcode_ltree,
          false, 1
        )
    )")
  secs_old <- as.numeric(Sys.time() - t0, units = "secs")

  t0 <- Sys.time()
  bm_temp(conn, "kn", "SELECT * FROM bm", "wscode_ltree", c("blue_line_key", "rid"))
  # every row dropped here has a kept one below it
  bm_temp(conn, "todo", paste0(
    "SELECT ", cols, " FROM raw a
     WHERE NOT EXISTS (SELECT 1 FROM kn k WHERE k.rid = a.rid)
       AND NOT EXISTS (SELECT 1 FROM kn k WHERE ", bm_below("k", "a"), ")"),
    btree = "rid")
  none_old <- none_below("kn")
  bm_temp(conn, "lft", "SELECT * FROM todo", "wscode_ltree", c("blue_line_key", "rid"))
  rings <- 0L
  while (count("lft") > 0) {
    bm_temp(conn, "nw", paste0(
      "SELECT ", cols, " FROM lft a WHERE NOT EXISTS (
         SELECT 1 FROM lft b WHERE b.rid <> a.rid AND ", bm_below("b", "a"), ")"))
    if (count("nw") == 0) {
      bm_run(conn, "INSERT INTO nw SELECT ", cols, " FROM lft ORDER BY rid LIMIT 1")
      rings <- rings + 1L
    }
    bm_run(conn, "INSERT INTO kn SELECT ", cols, " FROM nw")
    bm_run(conn, "DELETE FROM lft a
      WHERE EXISTS (SELECT 1 FROM nw k WHERE k.rid = a.rid)
         OR EXISTS (SELECT 1 FROM nw k WHERE ", bm_below("k", "a"), ")")
  }
  list(old = rids("SELECT rid FROM bm"), new = rids("SELECT rid FROM kn"),
       none_old = none_old, none_new = none_below("kn"), rings = rings,
       secs_old = secs_old, secs_new = as.numeric(Sys.time() - t0, units = "secs"))
}

# frs_break_apply()'s rule: the measure rounded to the metre, more than 1 m from
# both ends of the segment
bm_cuts <- function(b, s) {
  sprintf("%2$s.blue_line_key = %1$s.blue_line_key
    AND round(%1$s.downstream_route_measure::numeric, 0) - %2$s.downstream_route_measure > 1
    AND %2$s.upstream_route_measure - round(%1$s.downstream_route_measure::numeric, 0) > 1",
          b, s)
}
# the access view's filter (link, lnk_barriers_views()), for one species
bm_blocks <- function(build, code) {
  sprintf("'%2$s' = ANY (b.blocks_species)
    AND (b.src = 'USER_DEFINITE' OR NOT EXISTS (
      SELECT 1 FROM %1$s.barrier_overrides o
      WHERE o.species_code = '%2$s' AND o.blue_line_key = b.blue_line_key
        AND abs(o.downstream_route_measure - b.downstream_route_measure) < 1))",
          build, code)
}

bm_measure <- function(g, builds, falling, cache) {
  file <- file.path(cache, paste0(g, ".rds"))
  if (file.exists(file)) return(data.frame(group = g, status = "cached", secs = 0))
  started <- Sys.time()
  conn <- bm_connect()
  on.exit(DBI::dbDisconnect(conn))
  res <- list()
  add <- function(what, x) {
    if (nrow(x)) res[[what]] <<- rbind(res[[what]], x)
  }
  reduced <- list()

  bm_temp(conn, "ln", sprintf(
    "SELECT DISTINCT blue_line_key FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = '%s' AND edge_type <> 6010", g),
    btree = "blue_line_key")

  for (build in builds) {
    acc <- bm_get(conn, sprintf(
      "SELECT * FROM %s.streams_access WHERE watershed_group_code = '%s' LIMIT 1", build, g))
    if (!nrow(acc)) next
    sps <- sub("^access_", "", grep("^access_[a-z]+$", names(acc), value = TRUE))
    sps <- sps[vapply(sps, function(sp) {
      v <- acc[[paste0("access_", sp)]]
      !is.na(v) && v != -9
    }, logical(1))]
    if (!length(sps)) next

    bm_temp(conn, "st", sprintf(
      "SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure,
              s.upstream_route_measure, s.wscode_ltree, s.localcode_ltree,
              s.length_metre, %s
       FROM %2$s.streams s
       JOIN %2$s.streams_access x USING (id_segment, watershed_group_code)
       WHERE s.watershed_group_code = '%3$s'",
      paste0("x.access_", sps, collapse = ", "), build, g),
      btree = c("blue_line_key", "id_segment"))

    # every natural or user-definite barrier on a line of the group (= ANY (ARRAY())
    # so the two arms can each use their index), and the
    # ones link's own reduction reads: gradient on every line the group scans,
    # the other sources from the group alone
    bm_temp(conn, "rawall", sprintf(
      "SELECT b.id_barrier, b.barrier_source AS src, b.blocks_species, b.blue_line_key,
              b.downstream_route_measure, b.wscode_ltree, b.localcode_ltree,
              b.wscode_ltree IS NOT NULL AND (b.barrier_source = 'GRADIENT'
                OR b.watershed_group_code = '%2$s') AS in_raw
       FROM %1$s.barriers b
       WHERE b.barrier_source IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW', 'USER_DEFINITE')
         AND (b.blue_line_key = ANY (ARRAY(SELECT blue_line_key FROM ln))
              OR (b.barrier_source <> 'GRADIENT' AND b.watershed_group_code = '%2$s'))",
      build, g), btree = "blue_line_key")

    # part D reads the barriers fwa_downstream() can reach from the falling
    # lines: on the line, or on a watershed code above it
    bm_temp(conn, "fl", paste0(
      "SELECT * FROM st WHERE blue_line_key = ANY ('{",
      paste(format(falling, scientific = FALSE, trim = TRUE), collapse = ","),
      "}'::integer[])"), btree = "blue_line_key")
    has_fl <- bm_get(conn, "SELECT count(*) n FROM fl")$n > 0
    if (has_fl) {
      bm_temp(conn, "dn", sprintf(
        "SELECT b.barrier_source AS src, b.blocks_species, b.blue_line_key,
                b.downstream_route_measure, b.wscode_ltree, b.localcode_ltree
         FROM %s.barriers b
         WHERE b.barrier_source IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW', 'USER_DEFINITE')
           AND (b.blue_line_key = ANY (ARRAY(SELECT blue_line_key FROM fl))
                OR b.wscode_ltree = ANY (ARRAY(
                  SELECT DISTINCT subpath(f.wscode_ltree, 0, k)
                  FROM (SELECT DISTINCT wscode_ltree FROM fl) f,
                       generate_series(1, nlevel(f.wscode_ltree)) k)))", build))
    }

    for (sp in sps) {
      code <- toupper(sp)
      key <- data.frame(build = build, group = g, species = code)
      bm_temp(conn, "spall", paste0(
        "SELECT b.* FROM rawall b WHERE ", bm_blocks(build, code)),
        btree = "blue_line_key")
      bm_temp(conn, "raw",
        "SELECT (row_number() OVER (ORDER BY blue_line_key, downstream_route_measure,
                   wscode_ltree, localcode_ltree, src, id_barrier))::integer AS rid,
                src, blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree
         FROM spall WHERE in_raw", btree = "rid")
      # species, and the two builds, often share a set: reduce each once
      h <- bm_get(conn, "SELECT count(*) AS n, coalesce(md5(string_agg(
          concat_ws(':', blue_line_key, downstream_route_measure, wscode_ltree,
                    localcode_ltree), ',' ORDER BY rid)), 'none') AS h FROM raw")
      if (is.null(reduced[[h$h]])) reduced[[h$h]] <- bm_reduce(conn)
      r <- reduced[[h$h]]
      back <- setdiff(r$new, r$old)
      ids <- function(x) paste0("'{", paste(x, collapse = ","), "}'::integer[]")

      # B: where each barrier that comes back stands on the build's network
      bm_temp(conn, "bk", paste0(
        "SELECT r.*, c.id_segment, c.id_segment IS NOT NULL AS missing,
           EXISTS (SELECT 1 FROM st s WHERE s.blue_line_key = r.blue_line_key
             AND r.downstream_route_measure >= s.downstream_route_measure - 1
             AND r.downstream_route_measure <= s.upstream_route_measure + 1) AS in_group
         FROM raw r LEFT JOIN st c ON ", bm_cuts("r", "c"),
        " WHERE r.rid = ANY (", ids(back), ")"))
      bks <- bm_get(conn, "SELECT src, blue_line_key, downstream_route_measure,
          wscode_ltree::text AS wscode, localcode_ltree::text AS localcode,
          missing, in_group, id_segment FROM bk ORDER BY rid")
      if (nrow(bks)) add("back", cbind(key, bks))
      uncut <- bm_get(conn, paste0(
        "SELECT count(*) n FROM raw r JOIN st c ON ", bm_cuts("r", "c"),
        " WHERE r.rid = ANY (", ids(r$old), ")"))$n
      add("reduction", cbind(key, data.frame(
        raw = h$n, kept_old = length(r$old), none_below_old = length(r$none_old),
        kept_new = length(r$new), none_below_new = length(r$none_new),
        lost_by_new = length(setdiff(r$old, r$new)), rings = r$rings,
        back = nrow(bks), back_missing = sum(bks$missing),
        back_cut_already = sum(!bks$missing & bks$in_group),
        back_other_group = sum(!bks$in_group), kept_uncut = uncut,
        secs_old = round(r$secs_old, 2), secs_new = round(r$secs_new, 2))))

      # C: the segments with a missing cut
      hab <- sprintf("%s.streams_habitat_%s", build, sp)
      a <- paste0("access_", sp)
      segs <- bm_get(conn, sprintf(
        "SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure AS seg_from,
                s.upstream_route_measure AS seg_to, s.%1$s AS access, m.cuts, m.lowest,
                EXISTS (SELECT 1 FROM spall b WHERE b.blue_line_key = s.blue_line_key
                  AND b.downstream_route_measure <= s.downstream_route_measure + 1) AS own_line_below,
                s.length_metre / 1000 AS km,
                s.length_metre / 1000 * (s.upstream_route_measure - m.lowest) /
                  (s.upstream_route_measure - s.downstream_route_measure) AS km_above,
                h.spawning, h.rearing
         FROM (SELECT id_segment, count(DISTINCT round(downstream_route_measure::numeric, 0)) AS cuts,
                      min(round(downstream_route_measure::numeric, 0))::float8 AS lowest
               FROM bk WHERE missing GROUP BY id_segment) m
         JOIN st s USING (id_segment)
         LEFT JOIN %2$s h ON h.id_segment = s.id_segment AND h.watershed_group_code = '%3$s'
         ORDER BY s.id_segment", a, hab, g))
      if (nrow(segs)) add("segments", cbind(key, segs))
      add("totals", cbind(key, bm_get(conn, sprintf(
        "SELECT count(*) AS segments, sum(length_metre) / 1000 AS km,
                coalesce(sum(length_metre) FILTER (WHERE s.%1$s IN (1, 2)), 0) / 1000 AS km_accessible,
                coalesce(sum(length_metre) FILTER (WHERE h.spawning), 0) / 1000 AS km_spawning,
                coalesce(sum(length_metre) FILTER (WHERE h.rearing), 0) / 1000 AS km_rearing
         FROM st s LEFT JOIN %2$s h ON h.id_segment = s.id_segment
           AND h.watershed_group_code = '%3$s'", a, hab, g))))

      # the check: accessible, a barrier inside, and no missing cut. The kept
      # barrier below it, where there is one, says why the reduction dropped it
      bm_temp(conn, "knw", paste0("SELECT * FROM raw WHERE rid = ANY (", ids(r$new), ")"),
              "wscode_ltree", "blue_line_key")
      scan <- bm_get(conn, sprintf(
        "SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure AS seg_from,
                s.upstream_route_measure AS seg_to, s.%1$s AS access,
                r.downstream_route_measure AS barrier, r.src, r.in_raw,
                r.wscode_ltree::text AS wscode, r.localcode_ltree::text AS localcode,
                k.blue_line_key AS kept_line, k.downstream_route_measure AS kept_measure,
                k.wscode_ltree::text AS kept_wscode, k.localcode_ltree::text AS kept_localcode
         FROM st s JOIN spall r ON %2$s
         LEFT JOIN LATERAL (SELECT * FROM knw k WHERE %3$s ORDER BY k.rid LIMIT 1) k ON true
         WHERE s.%1$s IN (1, 2) AND s.id_segment NOT IN (SELECT id_segment FROM bk WHERE missing)
         ORDER BY s.id_segment, r.downstream_route_measure",
        a, bm_cuts("r", "s"), bm_below("k", "r")))
      if (nrow(scan)) add("scan", cbind(key, scan))

      # D: the walk on the falling lines. `walk` is fwa_downstream() as
      # frs_network_features() asks it for link's access
      if (has_fl) {
        bm_temp(conn, "dns", paste0("SELECT b.* FROM dn b WHERE ", bm_blocks(build, code)),
                "wscode_ltree", "blue_line_key")
        add("walk", cbind(key, bm_get(conn, sprintf(
          "WITH w AS (
             SELECT s.length_metre / 1000 AS km, s.%1$s AS access,
               -- the part of the segment below the first barrier inside it
               s.length_metre / 1000 * (coalesce((SELECT min(b.downstream_route_measure)
                   FROM dns b WHERE b.blue_line_key = s.blue_line_key
                     AND b.downstream_route_measure > s.downstream_route_measure
                     AND b.downstream_route_measure < s.upstream_route_measure),
                   s.upstream_route_measure) - s.downstream_route_measure) /
                 (s.upstream_route_measure - s.downstream_route_measure) AS km_open,
               EXISTS (SELECT 1 FROM dns b WHERE b.blue_line_key = s.blue_line_key
                 AND b.downstream_route_measure <= s.downstream_route_measure + 1) AS own_line,
               EXISTS (SELECT 1 FROM dns b WHERE b.blue_line_key <> s.blue_line_key AND %2$s) AS other_line,
               EXISTS (SELECT 1 FROM dns b WHERE %2$s) AS walk
             FROM fl s)
           SELECT count(*) AS segments, sum(km) AS km,
             count(*) FILTER (WHERE access = 0) AS blocked,
             count(*) FILTER (WHERE access = 0 AND NOT own_line AND NOT other_line) AS blocked_from_above,
             coalesce(sum(km_open) FILTER (WHERE access = 0 AND NOT own_line AND NOT other_line), 0)
               AS km_blocked_from_above,
             count(*) FILTER (WHERE (access = 0) <> walk) AS walk_differs
           FROM w", a,
          "whse_basemapping.fwa_downstream(s.blue_line_key, s.downstream_route_measure,
             s.wscode_ltree, s.localcode_ltree, b.blue_line_key, b.downstream_route_measure,
             b.wscode_ltree, b.localcode_ltree, true, 1)"))))
      }
    }
  }
  secs <- as.numeric(Sys.time() - started, units = "secs")
  res$timing <- data.frame(group = g, secs = round(secs, 1))
  part <- paste0(file, ".part")
  saveRDS(res, part)
  file.rename(part, file)
  data.frame(group = g, status = "done", secs = round(secs, 1))
}

# -- sections ------------------------------------------------------------------

log_write <- function(x, name) {
  num <- vapply(x, is.numeric, logical(1))
  x[num] <- lapply(x[num], round, 3)
  utils::write.table(x, file.path(out_dir, paste0(name, ".tsv")), sep = "\t",
                     quote = FALSE, row.names = FALSE, na = "")
}
falling_file <- file.path(cache, "falling.rds")

if ("falling" %in% sections) {
  conn <- bm_connect()
  # neighbouring segments with the lower one counted upstream of the upper one:
  # one watershed code and a falling local code, or most local codes that sort
  # below their own watershed code. The function itself decides.
  falling <- bm_get(conn, "
    SELECT blue_line_key, watershed_group_code AS \"group\", count(*) AS pairs,
           bool_or(w = w2 AND l > l2) AS local_code_falls,
           bool_and(l <@ w AND l2 <@ w2) AS ordinary_codes
    FROM (
      SELECT blue_line_key, watershed_group_code, downstream_route_measure AS lo,
             wscode_ltree AS w, localcode_ltree AS l,
             lead(downstream_route_measure) OVER x AS hi,
             lead(wscode_ltree) OVER x AS w2, lead(localcode_ltree) OVER x AS l2
      FROM whse_basemapping.fwa_stream_networks_sp
      WHERE localcode_ltree IS NOT NULL
      WINDOW x AS (PARTITION BY blue_line_key
                   ORDER BY downstream_route_measure, linear_feature_id)) t
    WHERE hi > lo AND whse_basemapping.fwa_upstream(
      blue_line_key, hi, w2, l2, blue_line_key, lo, w, l, false, 1)
    GROUP BY 1, 2 ORDER BY 1, 2")
  DBI::dbDisconnect(conn)
  saveRDS(falling, falling_file)
  log_write(falling, "falling")
  # a line can have rows in several groups: it is ordinary where all of them are
  odd <- falling$blue_line_key[!falling$ordinary_codes]
  ordinary <- falling[!falling$blue_line_key %in% odd, ]
  cat(sprintf("falling: %d pairs on %d lines; with ordinary codes throughout: %d pairs, %d lines, %d groups\n",
              sum(falling$pairs), length(unique(falling$blue_line_key)), sum(ordinary$pairs),
              length(unique(ordinary$blue_line_key)), length(unique(ordinary$group))))
}

if ("known" %in% sections) {
  conn <- bm_connect()
  known <- utils::read.delim(quote = "", text = paste(c(
    "stored\tsp\twhere_sql\trows\told\tnew",
    "working_tatr\tst\twscode_ltree <@ '990.295215.297059.168420'\t60\t51\t0",
    "working_mmus\tgr\twscode_ltree <@ '200.692231.350733.577347.402991.245140.841879'\t38\t35\t0",
    "working_atna\tch\twscode_ltree <@ '910.275583.999439.282241'\t808\t807\t0",
    "working_elkr\twct\twscode_ltree <@ '300.625474.584724.668704'\t40\t9\t0",
    "working_tatr\tst\tblue_line_key = 360827040\t16\t16\t0",
    "working_mmus\tgr\tblue_line_key = 359442812\t13\t13\t0"), collapse = "\n"))
  group <- toupper(sub("working_", "", known$stored))
  rows <- list()
  for (i in seq_len(nrow(known))) {
    k <- known[i, ]
    src <- c(stored = sprintf("SELECT * FROM %s.barriers_%s", k$stored, k$sp))
    for (b in builds) src[b] <- sprintf(
      "SELECT b.* FROM (SELECT *, barrier_source AS src FROM %1$s.barriers) b
       WHERE b.src IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW', 'USER_DEFINITE') AND %2$s
         AND (b.watershed_group_code = '%3$s' OR (b.src = 'GRADIENT' AND b.blue_line_key IN (
           SELECT blue_line_key FROM whse_basemapping.fwa_stream_networks_sp
           WHERE watershed_group_code = '%3$s' AND edge_type <> 6010)))",
      b, bm_blocks(b, toupper(k$sp)), group[i])
    for (s in names(src)) {
      there <- if (s == "stored") sprintf("%s.barriers_%s", k$stored, k$sp) else paste0(s, ".barriers")
      if (is.na(bm_get(conn, "SELECT to_regclass('", there, "')::text AS t")$t)) next
      bm_temp(conn, "raw", sprintf(
        "SELECT (row_number() OVER (ORDER BY blue_line_key, downstream_route_measure,
           wscode_ltree, localcode_ltree))::integer AS rid, blue_line_key,
           downstream_route_measure, wscode_ltree, localcode_ltree
         FROM (%s) t WHERE %s", src[[s]], k$where_sql),
        btree = "rid")
      n <- bm_get(conn, "SELECT count(*) n FROM raw")$n
      r <- bm_reduce(conn)
      rows[[length(rows) + 1L]] <- data.frame(
        set = paste0(group[i], " ", toupper(k$sp), ": ", k$where_sql), read_from = s,
        rows_issue = k$rows, rows = n, none_below_old_issue = k$old,
        none_below_old = length(r$none_old), none_below_new = length(r$none_new),
        kept_old = length(r$old), kept_new = length(r$new), rings = r$rings)
    }
  }
  DBI::dbDisconnect(conn)
  known_out <- do.call(rbind, rows)
  log_write(known_out, "known")
  print(known_out, row.names = FALSE)
}

if ("measure" %in% sections) {
  falling <- readRDS(falling_file)
  groups <- groups_arg
  if (!length(groups)) {
    conn <- bm_connect()
    groups <- bm_get(conn, paste(sprintf(
      "SELECT DISTINCT watershed_group_code AS g FROM %s.streams_access", builds),
      collapse = " UNION "), " ORDER BY 1")$g
    DBI::dbDisconnect(conn)
  }
  mirai::daemons(workers)
  fns <- mget(c("bm_connect", "bm_run", "bm_get", "bm_temp", "bm_up", "bm_below",
                "bm_reduce", "bm_cuts", "bm_blocks", "bm_measure"))
  invisible(mirai::everywhere(
    for (n in names(fns)) assign(n, fns[[n]], envir = globalenv()), fns = fns))
  t0 <- Sys.time()
  jobs <- mirai::mirai_map(groups, function(g, builds, falling, cache) {
    globalenv()$bm_measure(g, builds, falling, cache)
  }, .args = list(builds = builds, falling = unique(falling$blue_line_key), cache = cache))
  out <- jobs[]
  mirai::daemons(0)
  bad <- !vapply(out, is.data.frame, logical(1))
  for (i in which(bad)) cat("FAILED", groups[i], as.character(out[[i]]), "\n")
  cat(sprintf("measure: %d groups, %d failed, %.1f min on %d connections\n", length(groups),
              sum(bad), as.numeric(Sys.time() - t0, units = "mins"), workers))
  if (any(bad)) quit(status = 1)
}

# one species of one build; found by `scan`, which sees such a barrier only where
# another lies above it in the same segment
bm_near <- function(build, sp) {
  conn <- bm_connect()
  on.exit(DBI::dbDisconnect(conn))
  x <- bm_get(conn, sprintf(
    "SELECT s.watershed_group_code AS \"group\", s.id_segment, s.blue_line_key,
            s.downstream_route_measure AS seg_from, s.upstream_route_measure AS seg_to,
            min(b.downstream_route_measure) AS barrier, s.length_metre / 1000 AS km,
            h.spawning, h.rearing
     FROM %1$s.streams s
     JOIN %1$s.streams_access x USING (id_segment, watershed_group_code)
     JOIN %1$s.streams_habitat_%2$s h USING (id_segment, watershed_group_code)
     JOIN (SELECT *, barrier_source AS src FROM %1$s.barriers) b
       ON b.blue_line_key = s.blue_line_key
      AND b.downstream_route_measure > s.downstream_route_measure + 1
      AND b.downstream_route_measure < s.downstream_route_measure + 2
     WHERE x.access_%2$s IN (1, 2)
       AND round(b.downstream_route_measure::numeric, 0) - s.downstream_route_measure <= 1
       AND s.upstream_route_measure - b.downstream_route_measure > 1
       AND b.src IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW', 'USER_DEFINITE') AND %3$s
     GROUP BY 1, 2, 3, 4, 5, 7, 8, 9 ORDER BY 1, 2",
    build, sp, bm_blocks(build, toupper(sp))))
  if (nrow(x)) cbind(build = build, species = toupper(sp), x) else NULL
}

if ("near" %in% sections) {
  conn <- bm_connect()
  jobs <- do.call(rbind, lapply(builds, function(b) {
    cols <- names(bm_get(conn, "SELECT * FROM ", b, ".streams_access LIMIT 0"))
    data.frame(build = b, sp = sub("^access_", "", grep("^access_[a-z]+$", cols, value = TRUE)))
  }))
  DBI::dbDisconnect(conn)
  mirai::daemons(workers)
  fns <- mget(c("bm_connect", "bm_get", "bm_blocks", "bm_near"))
  invisible(mirai::everywhere(
    for (n in names(fns)) assign(n, fns[[n]], envir = globalenv()), fns = fns))
  out <- mirai::mirai_map(jobs, function(build, sp) globalenv()$bm_near(build, sp))[]
  mirai::daemons(0)
  bad <- vapply(out, mirai::is_error_value, logical(1))
  if (any(bad)) stop("near failed: ", as.character(out[bad][[1]]))
  near <- do.call(rbind, out)
  log_write(near, "near")
  u <- unique(near[c("build", "group", "id_segment", "km")])
  print(stats::aggregate(cbind(segments = 1, km) ~ build, u, sum))
}

if ("summary" %in% sections) {
  files <- list.files(cache, "^[A-Z]{3,5}[.]rds$", full.names = TRUE)
  files <- files[toupper(basename(files)) == sub("rds$", "RDS", basename(files))]
  stopifnot(length(files) > 0)
  all <- lapply(files, readRDS)
  bind <- function(what) do.call(rbind, lapply(all, `[[`, what))
  for (what in c("reduction", "back", "segments", "totals", "scan", "walk", "timing")) {
    x <- bind(what)
    if (!is.null(x)) log_write(x, what)
  }
  red <- bind("reduction")
  cat(length(files), "groups,", nrow(red), "sets\n")
  print(stats::aggregate(red[c("raw", "kept_old", "none_below_old", "kept_new", "none_below_new",
                               "lost_by_new", "rings", "back", "back_missing", "back_cut_already",
                               "back_other_group", "kept_uncut")], red["build"], sum))
}
