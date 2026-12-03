# Live tests for frs_network_features() against a local fwapg (`FRESH_PG*`,
# defaulting to the `docker/` container; see helper-db.R). Never on CI.
#
# #272: an aoi-scoped downstream walk builds a session temp table of the
# AOI's segments and prefilters the features to the two things
# fwa_downstream() can return. These tests compare that path with the plain,
# unprefiltered join on real FWA data, and check the temp table is gone after.

# The AOI is SKGT. Its streams are on the Skagit (`970`) or placeholders, but one, a
# 30 m connector (linear_feature_id 868144510), is coded `100.111269`, so
# the Fraser (wscode `100`), which has no segment in SKGT, is an ancestor of
# an SKGT code. Some of its downstream features sit on a stream whose
# code is neither one of SKGT's own nor on one of its blue lines: only the
# strict ancestors in the prefilter's wscode arm admit those (22 of 40,495
# answer pairs at include_equivalents = FALSE and 22 of 40,769 at TRUE, with
# every 25th FWA segment as features, the first part of the fixture below;
# the whole fixture, with the NULL-coded copies, gives 22 of 50,417 and
# 22 of 51,698. Counted on the full province by
# data-raw/network_features_answer_pairs.R, 2026-11-24, #302).
# Cutting that arm back to the AOI's own codes changed no answer pair in
# VICT, LKEL or UPET, so a test there could not see it (measured 2026-10-28).
#
# Features: every 25th FWA segment province-wide, plus a copy of every 7th
# SKGT segment with its codes NULL and its id negated. fwa_downstream()
# returns a feature on the segment's own blue line without reading the
# feature's codes, so only the prefilter's blue-line arm admits those: in
# FWA itself no blue line carries two wscodes, and without the copies that
# arm would be untested. The whole network as `features` would be the
# densest table possible; for VICT the prefilter admits 210 k segments and
# the walk takes about 43 s (the plain join about 93 s), measured 2026-10-28.
nf_local_features <- function(conn) {
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE nf_features AS
    SELECT linear_feature_id, blue_line_key, downstream_route_measure,
           wscode_ltree, localcode_ltree
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE linear_feature_id % 25 = 0
    UNION ALL
    SELECT -linear_feature_id, blue_line_key, downstream_route_measure,
           NULL::ltree, NULL::ltree
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'SKGT' AND linear_feature_id % 7 = 0")
  DBI::dbExecute(conn, "CREATE INDEX ON nf_features (blue_line_key)")
  DBI::dbExecute(conn, "CREATE INDEX ON nf_features USING gist (wscode_ltree)")
  DBI::dbExecute(conn, "CREATE INDEX ON nf_features USING gist (localcode_ltree)")
  DBI::dbExecute(conn, "ANALYZE nf_features")
  "pg_temp.nf_features"
}

# This session's own frs_tmp_ tables. pg_my_temp_schema() keeps another
# session's pg_temp_N leftovers out; it is non-zero here because
# nf_local_features() already made this session's temp schema.
nf_tmp_tables <- function(conn) {
  DBI::dbGetQuery(conn, "
    SELECT c.relname FROM pg_class c
    WHERE c.relnamespace = pg_my_temp_schema()
      AND c.relkind = 'r'
      AND c.relname LIKE 'frs\\_tmp\\_%'")$relname
}

test_that("aoi-scoped downstream walk equals the unprefiltered join (SKGT)", {
  conn <- local_fwapg()
  features <- nf_local_features(conn)
  temp_schema <- DBI::dbGetQuery(conn, "SELECT pg_my_temp_schema()::int AS o")$o
  expect_false(identical(temp_schema, 0L))

  # The walk runs through .frs_db_get(): look for the temp table there, so
  # the "gone afterwards" check below is not vacuous.
  seen <- list()
  real_get <- .frs_db_get
  local_mocked_bindings(.frs_db_get = function(conn, sql) {
    seen[[length(seen) + 1L]] <<- nf_tmp_tables(conn)
    real_get(conn, sql)
  })

  for (ie in c(FALSE, TRUE)) {
    ours <- frs_network_features(
      conn,
      segments            = "whse_basemapping.fwa_stream_networks_sp",
      features            = features,
      segment_id_col      = "linear_feature_id",
      feature_id_col      = "linear_feature_id",
      direction           = "downstream",
      aoi                 = "SKGT",
      include_equivalents = ie
    )
    ref <- DBI::dbGetQuery(conn, sprintf("
      SELECT a.linear_feature_id::text AS id,
             array_agg(b.linear_feature_id)::text AS feature_ids
      FROM whse_basemapping.fwa_stream_networks_sp a
      INNER JOIN %s b ON whse_basemapping.fwa_downstream(
        a.blue_line_key, a.downstream_route_measure,
        a.wscode_ltree, a.localcode_ltree,
        b.blue_line_key, b.downstream_route_measure,
        b.wscode_ltree, b.localcode_ltree,
        %s, 1)
      WHERE a.watershed_group_code = 'SKGT'
      GROUP BY a.linear_feature_id", features, if (ie) "true" else "false"))

    info <- sprintf("include_equivalents = %s", ie)
    expect_gt(nrow(ref), 0L)
    expect_equal(nrow(ours), nrow(ref), info = info)
    ours_ids <- as.character(ours$linear_feature_id)
    expect_setequal(ours_ids, ref$id)
    ours_sets <- lapply(ours$feature_ids, function(x) sort(as.character(x)))
    ref_sets <- lapply(ref$feature_ids, function(x) sort(.frs_parse_pg_array(x)))
    names(ours_sets) <- ours_ids
    names(ref_sets) <- ref$id
    expect_identical(ours_sets[ref$id], ref_sets, info = info)
    # the fixture reaches both arms: NULL-coded features (blue-line arm) and
    # features on the Fraser below SKGT (ancestor arm)
    all_ids <- unlist(ref_sets, use.names = FALSE)
    expect_true(any(startsWith(all_ids, "-")), info = info)
    ancestor_sql <- sprintf("
      WITH own AS (
        SELECT blue_line_key, wscode_ltree
        FROM whse_basemapping.fwa_stream_networks_sp
        WHERE watershed_group_code = 'SKGT')
      SELECT count(*)::int AS n FROM %s f
      WHERE f.linear_feature_id = ANY ('{%s}'::bigint[])
        AND f.blue_line_key NOT IN (SELECT blue_line_key FROM own)
        AND f.wscode_ltree NOT IN (
          SELECT wscode_ltree FROM own WHERE wscode_ltree IS NOT NULL)",
      features, paste(unique(all_ids), collapse = ",")
    )
    expect_gt(DBI::dbGetQuery(conn, ancestor_sql)$n, 0L)

    expect_length(seen[[length(seen)]], 1L)
    expect_length(nf_tmp_tables(conn), 0L)
  }
})

# #281: result = "exists" returns the segments the array walk returns, on the
# same fixture, so through both prefilter arms; and drops its temp table.
# Two more tables make the forms distinguishable where the plain fixture
# cannot: SKGT's segments with every 5th repeated (the array walk's GROUP BY
# returns each id once, so must exists), and features whose ids are all NULL
# (the array walk keeps those segments, with an empty array; so must exists).
test_that("result = \"exists\" returns the array walk's segments (SKGT)", {
  conn <- local_fwapg()
  features <- nf_local_features(conn)
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE nf_segments_dup AS
    SELECT linear_feature_id, blue_line_key, downstream_route_measure,
           wscode_ltree, localcode_ltree, watershed_group_code
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'SKGT'
    UNION ALL
    SELECT linear_feature_id, blue_line_key, downstream_route_measure,
           wscode_ltree, localcode_ltree, watershed_group_code
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'SKGT' AND linear_feature_id % 5 = 0")
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE nf_features_null_id AS
    SELECT NULL::bigint AS linear_feature_id, blue_line_key,
           downstream_route_measure, wscode_ltree, localcode_ltree
    FROM whse_basemapping.fwa_stream_networks_sp
    WHERE watershed_group_code = 'SKGT' AND linear_feature_id % 7 = 0")

  walk <- function(result, direction, ie, segments, features) {
    frs_network_features(
      conn,
      segments            = segments,
      features            = features,
      segment_id_col      = "linear_feature_id",
      feature_id_col      = "linear_feature_id",
      direction           = direction,
      aoi                 = "SKGT",
      include_equivalents = ie,
      result              = result
    )
  }
  fwa <- "whse_basemapping.fwa_stream_networks_sp"
  cases <- list(
    list("downstream", FALSE, fwa, features),
    list("downstream", TRUE, fwa, features),
    list("upstream", FALSE, fwa, features),
    list("downstream", TRUE, "pg_temp.nf_segments_dup", features),
    list("downstream", TRUE, fwa, "pg_temp.nf_features_null_id")
  )
  for (cs in cases) {
    ids <- walk("ids", cs[[1]], cs[[2]], cs[[3]], cs[[4]])
    ex <- walk("exists", cs[[1]], cs[[2]], cs[[3]], cs[[4]])
    info <- sprintf("%s, include_equivalents = %s, %s, %s",
                    cs[[1]], cs[[2]], cs[[3]], cs[[4]])
    expect_gt(nrow(ids), 0L)
    expect_named(ex, c("linear_feature_id", "has_features"))
    expect_true(all(ex$has_features), info = info)
    expect_equal(anyDuplicated(ex$linear_feature_id), 0L, info = info)
    expect_identical(sort(as.character(ex$linear_feature_id)),
                     sort(as.character(ids$linear_feature_id)), info = info)
    expect_length(nf_tmp_tables(conn), 0L)
    if (cs[[4]] == "pg_temp.nf_features_null_id") {
      expect_true(all(lengths(ids$feature_ids) == 0L), info = info)
    }
  }
})


# #284: result = "distinct" returns, per segment, the ids "ids" returns, once
# each and sorted, on the same fixture. The fixture's feature ids are unique,
# so the id column here is blue_line_key, which many features share.
test_that("result = \"distinct\" returns unique() of the array walk's ids (SKGT)", {
  conn <- local_fwapg()
  features <- nf_local_features(conn)
  walk <- function(result, direction, ie) {
    frs_network_features(
      conn,
      segments            = "whse_basemapping.fwa_stream_networks_sp",
      features            = features,
      segment_id_col      = "linear_feature_id",
      feature_id_col      = "blue_line_key",
      direction           = direction,
      aoi                 = "SKGT",
      include_equivalents = ie,
      result              = result
    )
  }
  for (cs in list(list("downstream", FALSE), list("downstream", TRUE),
                  list("upstream", FALSE))) {
    ids <- walk("ids", cs[[1]], cs[[2]])
    di <- walk("distinct", cs[[1]], cs[[2]])
    info <- sprintf("%s, include_equivalents = %s", cs[[1]], cs[[2]])
    expect_gt(nrow(ids), 0L)
    expect_named(di, names(ids))
    expect_identical(sort(as.character(di$linear_feature_id)),
                     sort(as.character(ids$linear_feature_id)), info = info)
    # Compared as numbers: as.character() of a double prints a key ending in
    # zeros as "3.6e+08", which the array's text never does.
    want <- lapply(ids$feature_ids, function(x) sort(unique(as.numeric(x))))
    names(want) <- as.character(ids$linear_feature_id)
    got <- lapply(di$feature_ids, as.numeric)
    names(got) <- as.character(di$linear_feature_id)
    expect_identical(got[names(want)], want, info = info)
    # some segment must have repeated ids, or the fixture shows nothing
    expect_true(any(lengths(ids$feature_ids) > lengths(want)), info = info)
    expect_length(nf_tmp_tables(conn), 0L)
  }
})


# #244: the walk reads through .frs_db_get() (DBI::dbGetQuery()) instead of
# frs_db_query() (sf::st_read()), which warned on every call. link calls this
# function with `result =`, so each mode's result must be what the old read
# returned: a spy runs both reads on the same SQL while the aoi temp table
# exists and records whether they agree, sorted by segment id.
test_that("each result mode reads what frs_db_query() read, with no warning", {
  conn <- local_fwapg()
  features <- nf_local_features(conn)

  same <- logical()
  local_mocked_bindings(.frs_db_get = function(conn, sql) {
    old <- suppressWarnings(frs_db_query(conn, sql))
    new <- DBI::dbGetQuery(conn, sql)
    old <- old[order(old[[1]]), , drop = FALSE]
    new_sorted <- new[order(new[[1]]), , drop = FALSE]
    rownames(old) <- NULL
    rownames(new_sorted) <- NULL
    same <<- c(same, identical(old, new_sorted))
    new
  })

  for (res in c("ids", "distinct", "exists")) {
    expect_no_warning(frs_network_features(
      conn,
      segments       = "whse_basemapping.fwa_stream_networks_sp",
      features       = features,
      segment_id_col = "linear_feature_id",
      feature_id_col = "linear_feature_id",
      direction      = "downstream",
      aoi            = "SKGT",
      result         = res
    ))
  }
  expect_length(same, 3L)
  expect_true(all(same))
})
