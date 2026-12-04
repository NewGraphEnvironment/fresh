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
})
