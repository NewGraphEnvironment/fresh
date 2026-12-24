# fresh#322 through frs_habitat(): an existing to_streams is held to its
# unique key before the job classifies, so a refusal comes before the shared
# habitat table is rewritten. Its own file because it runs the pipeline twice
# over real Freshwater Atlas rows; the unit-level tests are in
# test-habitat_key_322.R.

# The Richfield Creek subtree the frs_habitat() tests use (464 segments).
k322p_aoi <- "wscode_ltree <@ '100.190442.999098.995997.058910.432966'::ltree"

k322p_unique <- function(conn, tbl) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT i.indexrelid::regclass::text AS idx, array_to_string(ARRAY(
       SELECT a.attname FROM unnest(i.indkey) WITH ORDINALITY k(attnum, ord)
       JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
       ORDER BY k.ord), ',') AS cols
     FROM pg_index i
     WHERE i.indrelid = to_regclass('%s') AND i.indisunique", tbl))
  stats::setNames(strsplit(d$cols, ",", fixed = TRUE), d$idx)
}

test_that("a to_streams holding duplicate keys is refused before the job classifies", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  st <- frs_test_tbl("k322_fs_streams")
  hab <- frs_test_tbl("k322_fs_habitat")
  tbls <- c(st, hab, paste0(hab, "_near_river"),
            frs_test_label_tbl("k322fs"),
            frs_test_label_tbl("k322fs", "streams_%s_breaks"),
            frs_test_label_tbl("k322fs", "barriers_%s_gradient"))
  on.exit({
    for (t in tbls) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", t))
    }
    DBI::dbDisconnect(conn)
  })
  for (t in tbls) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", t))
  }
  run <- function(sp) {
    frs_habitat(conn, aoi = k322p_aoi, species = sp,
      label = frs_test_label("k322fs"), to_streams = st, to_habitat = hab,
      verbose = FALSE)
  }
  run("CO")
  expect_true(any(vapply(k322p_unique(conn, st), setequal,
    logical(1), c("linear_feature_id", "id_segment"))))
  for (idx in names(k322p_unique(conn, st))) {
    DBI::dbExecute(conn, sprintf("DROP INDEX %s", idx))
  }
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s SELECT * FROM %s ORDER BY id_segment LIMIT 1", st, st))
  snap <- function() {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT species_code, count(*)::int AS n FROM %s
        GROUP BY 1 ORDER BY 1", hab))
  }
  h0 <- snap()
  expect_error(run("BT"), "share one key")
  expect_identical(snap(), h0)

  # The same for one extent under two ids, which the key on the id admits.
  DBI::dbExecute(conn, sprintf(
    "DELETE FROM %s WHERE ctid IN (SELECT max(ctid) FROM %s
       GROUP BY linear_feature_id, id_segment HAVING count(*) > 1)", st, st))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s SELECT (jsonb_populate_record(t, '{\"id_segment\": 1}')).*
     FROM %s t ORDER BY id_segment LIMIT 1", st, st))
  expect_error(run("BT"),
               "share one key .*downstream_route_measure.*upstream_route_measure")
  expect_identical(snap(), h0)
})

test_that("a second run's readers leave the first run's rows for another cut alone", {
  # fresh#300: coho and bull trout, then coho alone, into one habitat table.
  # Their access gradients differ, so the runs cut the network differently and
  # the bull trout rows of the first describe segments the second lacks.
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  hab <- frs_test_tbl("k322_lo_habitat")
  s1 <- frs_test_label_tbl("k322lo1")
  s2 <- frs_test_label_tbl("k322lo2")
  tbls <- c(hab, paste0(hab, "_near_river"), s1, s2, unlist(lapply(
    c("k322lo1", "k322lo2"), function(l) {
      c(frs_test_label_tbl(l, "streams_%s_breaks"),
        frs_test_label_tbl(l, "barriers_%s_gradient"))
    })))
  drop_all <- function() for (t in tbls) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", t))
  }
  on.exit({
    drop_all()
    DBI::dbDisconnect(conn)
  })
  drop_all()
  run <- function(sp, label) {
    frs_habitat(conn, aoi = k322p_aoi, species = sp,
      label = frs_test_label(label), to_streams = NULL, to_habitat = hab,
      verbose = FALSE)
  }
  run(c("CO", "BT"), "k322lo1")
  run("CO", "k322lo2")
  # Which of the bull trout rows a current segment is, by its own measures in
  # the first run's streams table, and which only share a segment's id and
  # start.
  DBI::dbExecute(conn, sprintf(
    "CREATE TEMP TABLE k322_lo AS
     SELECT a.id_segment, a.linear_feature_id,
       EXISTS (SELECT 1 FROM %s b
         WHERE b.linear_feature_id = a.linear_feature_id
           AND b.downstream_route_measure = a.downstream_route_measure
           AND b.upstream_route_measure = a.upstream_route_measure) AS same,
       EXISTS (SELECT 1 FROM %s b
         WHERE b.linear_feature_id = a.linear_feature_id
           AND b.id_segment = a.id_segment
           AND b.downstream_route_measure = a.downstream_route_measure
           AND b.upstream_route_measure <> a.upstream_route_measure) AS start
     FROM %s a", s2, s2, s1))
  DBI::dbExecute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN IF NOT EXISTS stream_order integer,
       ADD COLUMN IF NOT EXISTS stream_order_parent integer", s2))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s SET stream_order = 1, stream_order_parent = 9", s2))
  # Each reader changes every row it matches: rearing with no spawning is a
  # disconnected cluster, and every segment is a direct child of a large river.
  readers <- list(
    list(set = TRUE, run = function() {
      frs_cluster(conn, s2, hab, species = NULL, verbose = FALSE)
    }),
    list(set = FALSE, run = function() {
      frs_order_child(conn, s2, hab, species = "BT", verbose = FALSE)
    }))
  for (r in readers) {
    DBI::dbExecute(conn, sprintf(
      "UPDATE %s SET accessible = TRUE, spawning = FALSE, rearing = %s",
      hab, r$set))
    r$run()
    n <- DBI::dbGetQuery(conn, sprintf(
      "SELECT count(*) FILTER (WHERE c.start)::int AS n_start,
         count(*) FILTER (WHERE c.same)::int AS n_same,
         count(*) FILTER (WHERE h.rearing <> %s AND NOT c.same)::int AS wrong,
         count(*) FILTER (WHERE h.rearing <> %s AND c.same)::int AS right
       FROM %s h JOIN k322_lo c USING (linear_feature_id, id_segment)
       WHERE h.species_code = 'BT'", r$set, r$set, hab))
    expect_gt(n$n_start, 0L)
    expect_gt(n$n_same, 0L)
    expect_identical(n$wrong, 0L)
    expect_identical(n$right, n$n_same)
  }
})
