# The unique key fresh enforces on the tables it writes (fresh#322, closing
# the enforcement half of fresh#218): (linear_feature_id, id_segment) plus each
# table's extra columns, or (id_segment, watershed_group_code) plus them on a
# network with no linear_feature_id. research/id_segment_identity.md says why
# the pair alone is not the key where the parent exists.

# The unique indexes of a table, each as its column vector. Its own lookup,
# not .frs_unique_indexes(): the test must not share the code it checks.
k322_unique <- function(conn, tbl) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT array_to_string(ARRAY(
       SELECT a.attname FROM unnest(i.indkey) WITH ORDINALITY k(attnum, ord)
       JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
       ORDER BY k.ord), ',') AS cols, i.indexrelid::regclass::text AS idx
     FROM pg_index i
     WHERE i.indrelid = to_regclass('%s') AND i.indisunique", tbl))
  stats::setNames(strsplit(d$cols, ",", fixed = TRUE), d$idx)
}

k322_has_key <- function(conn, tbl, key) {
  any(vapply(k322_unique(conn, tbl), function(cc)
    length(cc) == length(key) && setequal(cc, key), logical(1)))
}

k322_drop_unique <- function(conn, tbl) {
  for (idx in names(k322_unique(conn, tbl))) {
    DBI::dbExecute(conn, sprintf("DROP INDEX %s", idx))
  }
}

k322_n <- function(conn, tbl, where = "TRUE") {
  DBI::dbGetQuery(conn, sprintf("SELECT count(*)::int AS n FROM %s WHERE %s",
                                tbl, where))$n
}

k322_params <- function() {
  frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"), rules_yaml = NULL)
}

k322_classify <- function(conn, to, species = "CO", table = "pg_temp.nr_streams",
                          ...) {
  frs_habitat_classify(conn, table = table, to = to, species = species,
    params = k322_params(), gate = FALSE, verbose = FALSE, ...)
}

# --- Red before the key is enforced ------------------------------------------

test_that("the key is the parent segment plus id_segment, or the pair without it", {
  fwa <- c("id_segment", "linear_feature_id", "watershed_group_code", "geom")
  other <- c("id_segment", "watershed_group_code", "geom")
  expect_identical(.frs_unique_key_cols(fwa),
                   c("linear_feature_id", "id_segment"))
  expect_identical(.frs_unique_key_cols(other),
                   c("id_segment", "watershed_group_code"))
  expect_identical(.frs_unique_key_cols(fwa, "species_code"),
                   c("linear_feature_id", "id_segment", "species_code"))
  expect_identical(.frs_unique_key_cols(other, "species_code"),
                   c("id_segment", "watershed_group_code", "species_code"))
  nr <- c("measure", "threshold", "distance_max")
  expect_identical(.frs_unique_key_cols(fwa, nr),
                   c("linear_feature_id", "id_segment", nr))
  expect_identical(.frs_unique_key_cols(other, nr),
                   c("id_segment", "watershed_group_code", nr))
})

test_that("each table fresh writes carries its unique key after the first write", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  nr <- c("measure", "threshold", "distance_max")
  for (lfid in c(TRUE, FALSE)) {
    .nr_fixture(conn, .nr_tributary())
    if (!lfid) {
      DBI::dbExecute(conn,
        "ALTER TABLE pg_temp.nr_streams DROP COLUMN linear_feature_id")
    }
    for (t in c("pg_temp.k322_hab", "pg_temp.k322_nr", "pg_temp.k322_st")) {
      DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
    }
    base <- if (lfid) c("linear_feature_id", "id_segment") else
      c("id_segment", "watershed_group_code")

    k322_classify(conn, "pg_temp.k322_hab")
    expect_true(k322_has_key(conn, "pg_temp.k322_hab", c(base, "species_code")),
                info = paste("habitat, lfid =", lfid))

    # A plain index with these columns already exists where there is no
    # linear_feature_id; only a unique one passes.
    frs_near_river(conn, "pg_temp.nr_streams", "pg_temp.k322_nr",
                   threshold = 3, distance_max = 1000, verbose = FALSE)
    expect_true(k322_has_key(conn, "pg_temp.k322_nr", c(base, nr)),
                info = paste("near_river, lfid =", lfid))

    .frs_persist_streams(conn, "pg_temp.k322_st", "pg_temp.nr_streams",
                         wsg_code = if (lfid) NULL else "TEST")
    expect_true(k322_has_key(conn, "pg_temp.k322_st", base),
                info = paste("streams, lfid =", lfid))
  }
})

test_that("a second append of the same ground raises and writes nothing", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_app")
  # The first write is an append too, so a creator placed only on the
  # overwrite path cannot pass.
  k322_classify(conn, "pg_temp.k322_app", overwrite = FALSE)
  n0 <- k322_n(conn, "pg_temp.k322_app")
  expect_gt(n0, 0)
  expect_error(k322_classify(conn, "pg_temp.k322_app", overwrite = FALSE),
               "duplicate key|unique")
  expect_identical(k322_n(conn, "pg_temp.k322_app"), n0)
})

test_that("a target holding duplicate keys is refused before anything is deleted", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit({
    try(DBI::dbRollback(conn), silent = TRUE)
    DBI::dbDisconnect(conn)
  })
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_dup")
  k322_classify(conn, "pg_temp.k322_dup")
  # A table written before this release: no unique index, and a duplicate.
  k322_drop_unique(conn, "pg_temp.k322_dup")
  DBI::dbExecute(conn, "INSERT INTO pg_temp.k322_dup
    SELECT * FROM pg_temp.k322_dup WHERE id_segment = 11")
  n0 <- k322_n(conn, "pg_temp.k322_dup")

  err <- tryCatch(k322_classify(conn, "pg_temp.k322_dup"),
                  error = function(e) conditionMessage(e))
  expect_match(err, "pg_temp.k322_dup holds 1 group", fixed = TRUE)
  expect_match(err, "HAVING count(*) > 1", fixed = TRUE)
  expect_identical(k322_n(conn, "pg_temp.k322_dup"), n0)
  expect_false(k322_has_key(conn, "pg_temp.k322_dup",
    c("linear_feature_id", "id_segment", "species_code")))

  # Inside a caller's transaction the refusal is still itself, not
  # "current transaction is aborted".
  DBI::dbBegin(conn)
  err <- tryCatch(k322_classify(conn, "pg_temp.k322_dup"),
                  error = function(e) conditionMessage(e))
  expect_match(err, "pg_temp.k322_dup holds 1 group", fixed = TRUE)
  expect_identical(k322_n(conn, "pg_temp.k322_dup"), n0)
  DBI::dbRollback(conn)
})

test_that("rows a legacy target holds with no parent are left to the NULL-key guard", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_leg")
  # A habitat table written before fresh carried linear_feature_id (0.54.0),
  # holding a key twice: the pre-0.54.0 key could not see it.
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_leg (
    id_segment integer, watershed_group_code character varying(4),
    species_code text, accessible boolean, spawning boolean,
    rearing boolean, lake_rearing boolean, wetland_rearing boolean)")
  DBI::dbExecute(conn, "INSERT INTO pg_temp.k322_leg VALUES
    (11, 'TEST', 'CO', TRUE, FALSE, FALSE, FALSE, FALSE),
    (11, 'TEST', 'CO', TRUE, FALSE, FALSE, FALSE, FALSE)")

  # Custom AOI: the guard's own message, not a duplicate refusal.
  expect_error(k322_classify(conn, "pg_temp.k322_leg"),
               "hold NULL for it")
  # Whole group: the staged backfill completes, and the key is in place.
  expect_no_error(k322_classify(conn, "pg_temp.k322_leg", wsg_code = "TEST"))
  expect_identical(k322_n(conn, "pg_temp.k322_leg",
                          "linear_feature_id IS NULL"), 0L)
  expect_true(k322_has_key(conn, "pg_temp.k322_leg",
    c("linear_feature_id", "id_segment", "species_code")))
})

test_that("a target written before this release gains the key and keeps its rows", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_old")
  k322_classify(conn, "pg_temp.k322_old", species = c("CO", "BT"))
  k322_drop_unique(conn, "pg_temp.k322_old")
  n_co <- k322_n(conn, "pg_temp.k322_old", "species_code = 'CO'")
  expect_gt(n_co, 0)
  k322_classify(conn, "pg_temp.k322_old", species = "BT")
  expect_true(k322_has_key(conn, "pg_temp.k322_old",
    c("linear_feature_id", "id_segment", "species_code")))
  expect_identical(k322_n(conn, "pg_temp.k322_old", "species_code = 'CO'"),
                   n_co)
})

test_that("two tables whose names truncate alike each get the key", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  stem <- paste0("k322_", strrep("x", 57))  # 62 bytes
  tbls <- paste0("pg_temp.", stem, c("a", "b"))
  for (t in tbls) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s (id_segment integer, linear_feature_id bigint,
         watershed_group_code character varying(4))", t))
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO %s VALUES (1, 1, 'TEST'), (2, 1, 'TEST')", t))
  }
  for (t in tbls) .frs_unique_key_ensure(conn, t)
  for (t in tbls) {
    expect_true(k322_has_key(conn, t, c("linear_feature_id", "id_segment")),
                info = t)
  }
})

test_that("a table recreated under a renamed table's name gets its own key", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  mk <- function() {
    DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_ren (id_segment integer,
      linear_feature_id bigint, watershed_group_code character varying(4))")
  }
  for (t in c("pg_temp.k322_ren", "pg_temp.k322_ren_bak")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
  }
  mk()
  .frs_unique_key_ensure(conn, "pg_temp.k322_ren")
  # The index keeps its name through the rename.
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.k322_ren RENAME TO k322_ren_bak")
  mk()
  .frs_unique_key_ensure(conn, "pg_temp.k322_ren")
  expect_true(k322_has_key(conn, "pg_temp.k322_ren",
                           c("linear_feature_id", "id_segment")))
})

test_that("two connections ensuring one table's key leave one unique index", {
  skip_if_no_conn()
  a <- frs_db_conn()
  b <- frs_db_conn()
  tbl <- frs_test_tbl("k322_race")
  on.exit({
    DBI::dbExecute(a, sprintf("DROP TABLE IF EXISTS %s", tbl))
    DBI::dbDisconnect(a)
    DBI::dbDisconnect(b)
  })
  DBI::dbExecute(a, sprintf("DROP TABLE IF EXISTS %s", tbl))
  DBI::dbExecute(a, sprintf(
    "CREATE TABLE %s (id_segment integer, linear_feature_id bigint,
       watershed_group_code character varying(4))", tbl))
  DBI::dbExecute(a, sprintf("INSERT INTO %s VALUES (1, 1, 'TEST')", tbl))

  .frs_unique_key_ensure(a, tbl)
  # The second connection finds it and issues no DDL.
  ddl <- character()
  local_mocked_bindings(.frs_db_execute = function(conn, sql) {
    ddl <<- c(ddl, sql)
    DBI::dbExecute(conn, sql)
  })
  expect_no_error(.frs_unique_key_ensure(b, tbl))
  expect_length(ddl, 0)
  expect_length(k322_unique(a, tbl), 1)

  # The race itself: the second connection read pg_index before the first
  # committed its index, so its CREATE loses. It reads again and accepts.
  k322_drop_unique(a, tbl)
  local_mocked_bindings(.frs_db_execute = function(conn, sql) {
    DBI::dbExecute(a, sql)  # the other connection wins
    stop("duplicate key value violates unique constraint \"pg_class_relname_nsp_index\"")
  })
  expect_no_error(.frs_unique_key_ensure(b, tbl))
  expect_length(k322_unique(a, tbl), 1)
})

test_that("a target its owner already keyed keeps that key alone", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_own")
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_own
    (LIKE pg_temp.nr_streams)")
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.k322_own
    ADD PRIMARY KEY (id_segment, watershed_group_code)")
  .frs_persist_streams(conn, "pg_temp.k322_own", "pg_temp.nr_streams")
  u <- k322_unique(conn, "pg_temp.k322_own")
  expect_length(u, 1)
  expect_setequal(u[[1]], c("id_segment", "watershed_group_code"))
})

test_that("a repeated species code writes each row once", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_rep")
  k322_classify(conn, "pg_temp.k322_rep", species = c("CO", "CO"))
  expect_identical(k322_n(conn, "pg_temp.k322_rep"),
                   k322_n(conn, "pg_temp.nr_streams"))
})

test_that("a target that has not gained the parent column yet is not keyed on the pair", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_nolfid")
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_nolfid
    (id_segment integer, watershed_group_code character varying(4))")
  DBI::dbExecute(conn, "INSERT INTO pg_temp.k322_nolfid VALUES (1, 'TEST')")
  # frs_habitat() keys an existing to_streams from the working table's
  # columns: the key names linear_feature_id, which this target lacks until
  # .frs_persist_streams() adds it, so nothing is built yet.
  expect_no_error(.frs_unique_key_ensure(conn, "pg_temp.k322_nolfid",
    cols = c("id_segment", "linear_feature_id", "watershed_group_code")))
  expect_length(k322_unique(conn, "pg_temp.k322_nolfid"), 0)
})

# --- Green before and after ---------------------------------------------------

test_that("two jobs' rows in one group, ids colliding across parents, both persist", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  for (t in c("pg_temp.k322_j1", "pg_temp.k322_j2", "pg_temp.k322_jt")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
  }
  # Job 1 holds parent 11, broken into a base row (id 11) and a derived row
  # whose id is 13 -- the base id of another parent. Job 2 holds parent 13.
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_j1 AS
    SELECT * FROM pg_temp.nr_streams WHERE linear_feature_id = 11")
  DBI::dbExecute(conn, "INSERT INTO pg_temp.k322_j1
    SELECT * FROM pg_temp.k322_j1")
  DBI::dbExecute(conn, "UPDATE pg_temp.k322_j1 SET id_segment = 13
    WHERE ctid = (SELECT min(ctid) FROM pg_temp.k322_j1)")
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_j2 AS
    SELECT * FROM pg_temp.nr_streams WHERE linear_feature_id = 13")
  .frs_persist_streams(conn, "pg_temp.k322_jt", "pg_temp.k322_j1")
  expect_no_error(.frs_persist_streams(conn, "pg_temp.k322_jt",
                                       "pg_temp.k322_j2"))
  expect_identical(k322_n(conn, "pg_temp.k322_jt"), 3L)
  # The pair would have refused it.
  expect_identical(k322_n(conn, "pg_temp.k322_jt", "id_segment = 13"), 2L)
})

test_that("a one-species run over ground holding another species' rows passes", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_left")
  k322_classify(conn, "pg_temp.k322_left", species = c("CO", "BT"))
  n_bt <- k322_n(conn, "pg_temp.k322_left", "species_code = 'BT'")
  expect_no_error(k322_classify(conn, "pg_temp.k322_left", species = "CO"))
  expect_identical(k322_n(conn, "pg_temp.k322_left", "species_code = 'BT'"),
                   n_bt)
})

test_that("an overwrite of the same ground twice passes on either delete key", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  for (wsg in list(NULL, "TEST")) {
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_ow")
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k322_ows")
    for (i in 1:2) {
      expect_no_error(k322_classify(conn, "pg_temp.k322_ow", wsg_code = wsg))
      expect_no_error(.frs_persist_streams(conn, "pg_temp.k322_ows",
                                           "pg_temp.nr_streams", wsg))
    }
    expect_identical(k322_n(conn, "pg_temp.k322_ow"),
                     k322_n(conn, "pg_temp.nr_streams"))
    expect_identical(k322_n(conn, "pg_temp.k322_ows"),
                     k322_n(conn, "pg_temp.nr_streams"))
  }
})

test_that("a link-shaped run reaches every step with the key in place", {
  # link numbers its working streams table 1..n in (blue_line_key,
  # downstream_route_measure) order with linear_feature_id kept, one watershed
  # group, and drops its habitat and near_river tables before classify. It
  # never reaches .frs_persist_streams(). Every step it takes after classify
  # only updates flags, so none can break the key; this shows none is stopped.
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  .nr_fixture(conn, .nr_tributary())
  DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams s SET id_segment = r.rn
    FROM (SELECT linear_feature_id, row_number() OVER (
            ORDER BY blue_line_key, downstream_route_measure) AS rn
          FROM pg_temp.nr_streams) r
    WHERE r.linear_feature_id = s.linear_feature_id")
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.nr_streams
    ADD COLUMN upstream_route_measure double precision,
    ADD COLUMN stream_order_parent integer")
  DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET
    upstream_route_measure = downstream_route_measure + length_metre,
    stream_order_parent = CASE WHEN blue_line_key = 2 THEN 5 END")
  for (t in c("pg_temp.k322_lk", "pg_temp.k322_lk_near_river",
              "pg_temp.k322_lk_known")) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
  }
  params <- frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))
  params$CH$rules <- list(rear = list(list(
    edge_types_explicit = 1000L,
    near_river = list(discharge_min = 3, distance_max = 1000))))
  params_fresh <- utils::read.csv(system.file("extdata",
    "parameters_fresh.csv", package = "fresh"), stringsAsFactors = FALSE)
  classify <- function() {
    frs_habitat_classify(conn, table = "pg_temp.nr_streams",
      to = "pg_temp.k322_lk", species = c("CH", "CO"), params = params,
      params_fresh = params_fresh, gate = FALSE, verbose = FALSE)
  }
  expect_no_error(classify())
  # A run resumed at its classify step.
  expect_no_error(classify())
  expect_true(k322_has_key(conn, "pg_temp.k322_lk",
    c("linear_feature_id", "id_segment", "species_code")))
  expect_true(k322_has_key(conn, "pg_temp.k322_lk_near_river",
    c("linear_feature_id", "id_segment", "measure", "threshold",
      "distance_max")))
  DBI::dbExecute(conn, "CREATE TABLE pg_temp.k322_lk_known AS
    SELECT blue_line_key, downstream_route_measure, upstream_route_measure,
      'CO'::text AS species_code, TRUE AS spawning, TRUE AS rearing
    FROM pg_temp.nr_streams WHERE blue_line_key = 2")
  expect_no_error(frs_habitat_overlay(conn, from = "pg_temp.k322_lk_known",
    to = "pg_temp.k322_lk", bridge = "pg_temp.nr_streams", species = "CO",
    habitat_types = c("spawning", "rearing"), verbose = FALSE))
  expect_no_error(frs_order_child(conn, table = "pg_temp.nr_streams",
    habitat = "pg_temp.k322_lk", species = "CO", verbose = FALSE))
  expect_no_error(.frs_run_connectivity(conn, "pg_temp.nr_streams",
    "pg_temp.k322_lk", c("CH", "CO"), params, params_fresh, verbose = FALSE))
  expect_identical(k322_n(conn, "pg_temp.k322_lk"),
                   2L * k322_n(conn, "pg_temp.nr_streams"))
})

# --- A whole group from a table with no parent segment (#353) -----------------

test_that("a whole-group write that would drop the parent segment is refused (#353)", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  hab <- "pg_temp.k353_hab"
  st <- "pg_temp.k353_st"
  for (t in c(hab, st)) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t))
  }
  .nr_fixture(conn, .nr_tributary())
  k322_classify(conn, hab, wsg_code = "TEST")
  .frs_persist_streams(conn, st, "pg_temp.nr_streams", wsg_code = "TEST")
  rows <- function(tbl) DBI::dbGetQuery(conn, sprintf(
    "SELECT id_segment, linear_feature_id, watershed_group_code FROM %s
     ORDER BY id_segment", tbl))
  before <- list(rows(hab), rows(st))
  expect_gt(nrow(before[[1]]), 0L)
  expect_false(anyNA(before[[1]]$linear_feature_id))

  DBI::dbExecute(conn,
    "ALTER TABLE pg_temp.nr_streams DROP COLUMN linear_feature_id")
  for (overwrite in c(TRUE, FALSE)) {
    expect_error(
      k322_classify(conn, hab, wsg_code = "TEST", overwrite = overwrite),
      "nr_streams has no linear_feature_id", info = paste(overwrite))
  }
  expect_error(
    .frs_persist_streams(conn, st, "pg_temp.nr_streams", wsg_code = "TEST"),
    "nr_streams has no linear_feature_id")
  expect_identical(list(rows(hab), rows(st)), before)

  # A network where neither table has the column still writes whole groups.
  new <- "pg_temp.k353_new"
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", new))
  for (i in 1:2) k322_classify(conn, new, wsg_code = "TEST")
  expect_equal(k322_n(conn, new), nrow(before[[1]]))
})
