# Habitat and near_river rows carry the extent of the segment they were
# written for, and every read matches on it (fresh#322, fresh#300): a row a
# species kept from an earlier cut of the same ground is never read as another
# stretch. The generated network and the list of readers are in
# helper-habitat_extent_322.R.

e322_lfid <- "linear_feature_id"
e322_ext <- c(e322_lfid, e322_measures)
e322_nr <- c("measure", "threshold", "distance_max")

# The unique indexes of a table, by columns. Its own lookup, not
# .frs_unique_indexes(): the test must not share the code it checks.
e322_keys <- function(conn, tbl) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT array_to_string(ARRAY(
       SELECT a.attname FROM unnest(i.indkey) WITH ORDINALITY k(attnum, ord)
       JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
       ORDER BY k.ord), ',') AS cols, i.indexrelid::regclass::text AS idx
     FROM pg_index i
     WHERE i.indrelid = to_regclass('%s') AND i.indisunique", tbl))
  stats::setNames(lapply(strsplit(d$cols, ",", fixed = TRUE), sort), d$idx)
}

e322_drop_key <- function(conn, tbl, key) {
  k <- e322_keys(conn, tbl)
  for (idx in names(k)[vapply(k, identical, logical(1), sort(key))]) {
    DBI::dbExecute(conn, sprintf("DROP INDEX %s", idx))
  }
}

e322_n <- function(conn, tbl, where = "TRUE") {
  DBI::dbGetQuery(conn, sprintf("SELECT count(*)::int AS n FROM %s WHERE %s",
                                tbl, where))$n
}

e322_cols <- function(conn, tbl) {
  names(DBI::dbGetQuery(conn, sprintf("SELECT * FROM %s LIMIT 0", tbl)))
}

# The near_river fixture as a real run's table: with the upstream measure.
# RPostgres raises a NOTICE as an R message, and these tests listen for fresh's.
e322_nr_streams <- function(conn, upstream = TRUE) {
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  .nr_fixture(conn, .nr_tributary())
  if (upstream) {
    DBI::dbExecute(conn, "ALTER TABLE pg_temp.nr_streams
      ADD COLUMN upstream_route_measure double precision")
    DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET
      downstream_route_measure = downstream_route_measure + 1.0::float8 / 3")
    DBI::dbExecute(conn, "UPDATE pg_temp.nr_streams SET
      upstream_route_measure = downstream_route_measure + length_metre")
  }
}

e322_params <- function() {
  p <- frs_params(csv = system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))
  p$CH$rules <- list(rear = list(list(
    edge_types_explicit = 1000L,
    near_river = list(discharge_min = 3, distance_max = 1000))))
  p
}

e322_classify <- function(conn, to, species = "CO",
                          table = "pg_temp.nr_streams", ...) {
  frs_habitat_classify(conn, table = table, to = to, species = species,
    params = e322_params(), gate = FALSE, verbose = FALSE, ...)
}

e322_drop <- function(conn, ...) {
  for (t in c(...)) {
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", t))
  }
}

# --- Pure --------------------------------------------------------------------

test_that("the extent arm matches the parent, both measures and the group, not the id", {
  sql <- .frs_key_match("h", "s", TRUE, TRUE)
  for (col in c(e322_ext, "watershed_group_code")) {
    expect_match(sql, sprintf("h.%s = s.%s", col, col), fixed = TRUE)
  }
  expect_no_match(sql, "id_segment", fixed = TRUE)
  # The id arm is the text fresh sent before this.
  expect_identical(.frs_key_match("h", "s", TRUE, FALSE), paste0(
    "h.id_segment = s.id_segment\n",
    "       AND h.watershed_group_code = s.watershed_group_code\n",
    "       AND h.linear_feature_id = s.linear_feature_id"))
  expect_identical(.frs_key_match("h", "s", FALSE, FALSE), paste0(
    "h.id_segment = s.id_segment\n",
    "       AND h.watershed_group_code = s.watershed_group_code"))
  # No default: an omitted argument would be the id arm, silently.
  expect_error(.frs_key_match("h", "s", TRUE), "extent")
  expect_error(.frs_key_match("h", "s", TRUE, NA))
  # An extent without the parent is no key.
  expect_error(.frs_key_match("h", "s", FALSE, TRUE))
})

test_that("each table's keys are the id key and, where it has the columns, the extent", {
  fwa <- c("id_segment", "watershed_group_code", e322_ext)
  for (extra in list(character(), "species_code", e322_nr)) {
    k <- .frs_unique_keys(fwa, extra)
    expect_length(k, 2)
    expect_identical(k[[1]], c(e322_lfid, "id_segment", extra))
    expect_identical(k[[2]], c(e322_ext, extra))
    # Any of the three missing: the id key alone.
    for (drop in e322_ext) {
      expect_identical(.frs_unique_keys(setdiff(fwa, drop), extra),
                       list(.frs_unique_key_cols(setdiff(fwa, drop), extra)))
    }
  }
})

test_that("the near_river predicate has an extent form", {
  nr <- list(measure = "discharge", threshold = 3, distance_max = 1000)
  sql <- .frs_near_river_sql(nr, "w.near", lfid = TRUE, extent = TRUE)
  for (col in c(e322_ext, "watershed_group_code")) {
    expect_match(sql, sprintf("n.%s = s.%s", col, col), fixed = TRUE)
  }
  expect_no_match(sql, "id_segment", fixed = TRUE)
  expect_match(sql, "n.measure = 'discharge' AND n.threshold = 3", fixed = TRUE)
})

test_that("frs_habitat_predicates() called as link calls it returns today's text", {
  # Frozen from origin/main at v0.63.1, before the extent form existed.
  near <- paste0("EXISTS (SELECT 1 FROM w.streams_near_river n WHERE ",
    "n.id_segment = s.id_segment ",
    "AND n.watershed_group_code = s.watershed_group_code ",
    "AND n.linear_feature_id = s.linear_feature_id ",
    "AND n.measure = 'discharge' AND n.threshold = 3 ",
    "AND n.distance_max = 1000 AND n.dist_m <= 1000)")
  frozen <- function(grad, size) sprintf(
    "((s.edge_type IN (1000) AND s.gradient BETWEEN 0 AND %s AND (s.%s OR %s)))",
    grad, size, near)
  rule <- list(list(edge_types_explicit = 1000,
    near_river = list(discharge_min = 3, distance_max = 1000)))
  sp <- list(species_code = "CH", spawn_gradient_min = 0,
    spawn_gradient_max = 0.0449,
    params_sp = list(
      ranges = list(
        spawn = list(channel_width = c(4, 9999), mad_m3s = c(0.46, 9999)),
        rear = list(channel_width = c(1.5, 9999), mad_m3s = c(0.28, 100),
                    gradient = c(0, 0.0549))),
      rules = list(spawn = rule, rear = rule)))
  call <- function(model, ...) frs_habitat_predicates(sp, model = model,
    near_river_table = "w.streams_near_river", near_river_lfid = TRUE, ...)
  expect_identical(call("cw")$spawn,
                   frozen("0.0449", "channel_width BETWEEN 4 AND 9999"))
  expect_identical(call("cw")$rear,
                   frozen("0.0549", "channel_width BETWEEN 1.5 AND 9999"))
  expect_identical(call("mad")$spawn,
                   frozen("0.0449", "mad_m3s BETWEEN 0.46 AND 9999"))
  expect_identical(call("mad")$rear,
                   frozen("0.0549", "mad_m3s BETWEEN 0.28 AND 100"))
  # Asked for, both stages take it; anything but TRUE or FALSE is refused.
  ext <- call("cw", near_river_extent = TRUE)
  for (st in c("spawn", "rear")) {
    expect_match(ext[[st]], "n.upstream_route_measure = s.upstream_route_measure",
                 fixed = TRUE)
  }
  for (bad in list(NA, "TRUE", c(TRUE, TRUE), NULL)) {
    expect_error(call("cw", near_river_extent = bad), "near_river_extent")
  }
  # The extent rests on the parent, which the caller has to say is there.
  expect_error(frs_habitat_predicates(sp, near_river_table = "w.n",
    near_river_lfid = FALSE, near_river_extent = TRUE), "near_river_extent")
})

# --- What a write leaves -----------------------------------------------------

test_that("habitat and near_river rows carry their segment's own measures", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  to <- "pg_temp.e322_w"
  near <- "pg_temp.e322_w_near_river"
  e322_drop(conn, to, near)
  expect_no_message(e322_classify(conn, to, species = c("CH", "CO")))
  for (t in c(to, near)) {
    n <- e322_n(conn, t)
    expect_gt(n, 0)
    expect_identical(e322_n(conn, sprintf(
      "%s h JOIN pg_temp.nr_streams s ON h.id_segment = s.id_segment
         AND h.downstream_route_measure = s.downstream_route_measure
         AND h.upstream_route_measure = s.upstream_route_measure", t)), n)
    types <- .frs_col_types_of(conn, t)
    expect_identical(types$type[match(e322_measures, types$col)],
                     rep("double precision", 2))
  }
})

test_that("a network without the extent gains no column", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  for (shape in c("no parent", "no upstream measure")) {
    e322_nr_streams(conn, upstream = shape == "no parent")
    if (shape == "no parent") {
      DBI::dbExecute(conn,
        "ALTER TABLE pg_temp.nr_streams DROP COLUMN linear_feature_id")
    }
    e322_drop(conn, "pg_temp.e322_nx", "pg_temp.e322_nx_near_river")
    e322_classify(conn, "pg_temp.e322_nx", species = c("CH", "CO"))
    for (t in c("pg_temp.e322_nx", "pg_temp.e322_nx_near_river")) {
      expect_false(any(e322_measures %in% e322_cols(conn, t)),
                   info = paste(shape, t))
      expect_length(e322_keys(conn, t), 1)
    }
  }
})

test_that("each table fresh keys carries both unique indexes", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  tbls <- c("pg_temp.e322_k", "pg_temp.e322_k_near_river", "pg_temp.e322_ks")
  extra <- list("species_code", e322_nr, character())
  e322_drop(conn, tbls)
  write <- function() {
    e322_classify(conn, tbls[1], species = c("CH", "CO"))
    .frs_persist_streams(conn, tbls[3], "pg_temp.nr_streams")
  }
  both <- function(i) list(sort(c(e322_lfid, "id_segment", extra[[i]])),
                           sort(c(e322_ext, extra[[i]])))
  write()
  for (i in 1:3) {
    expect_setequal(unname(e322_keys(conn, tbls[i])), both(i))
  }
  # A table the release before this one keyed: it keeps that index, by name,
  # and gains the second.
  for (i in 1:3) e322_drop_key(conn, tbls[i], both(i)[[2]])
  was <- lapply(tbls, function(t) names(e322_keys(conn, t)))
  expect_identical(lengths(was), rep(1L, 3))
  write()
  for (i in 1:3) {
    now <- e322_keys(conn, tbls[i])
    expect_setequal(unname(now), both(i))
    expect_true(was[[i]] %in% names(now))
  }
  # And one that lost the first gains it back beside the second.
  for (i in 1:3) e322_drop_key(conn, tbls[i], both(i)[[1]])
  write()
  for (i in 1:3) {
    expect_setequal(unname(e322_keys(conn, tbls[i])), both(i))
  }
})

test_that("a table its owner keyed gains neither index", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  unkeyed <- function() {
    e322_drop(conn, "pg_temp.e322_own")
    e322_classify(conn, "pg_temp.e322_own")
    for (idx in names(e322_keys(conn, "pg_temp.e322_own"))) {
      DBI::dbExecute(conn, sprintf("DROP INDEX %s", idx))
    }
  }
  unkeyed()
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_own
    ADD PRIMARY KEY (id_segment, watershed_group_code, species_code)")
  e322_classify(conn, "pg_temp.e322_own")
  expect_identical(unname(e322_keys(conn, "pg_temp.e322_own")),
    list(sort(c("id_segment", "watershed_group_code", "species_code"))))

  # A column an index only INCLUDEs is not part of the owner's key, though
  # with it the columns would be the ones fresh's key has.
  unkeyed()
  DBI::dbExecute(conn, "CREATE UNIQUE INDEX ON pg_temp.e322_own
    (id_segment, species_code) INCLUDE (linear_feature_id)")
  e322_classify(conn, "pg_temp.e322_own")
  expect_length(e322_keys(conn, "pg_temp.e322_own"), 1)
})

test_that("two connections ensuring both keys: no second DDL, and only this key ends a race", {
  skip_if_no_conn()
  a <- frs_db_conn()
  b <- frs_db_conn()
  tbl <- frs_test_tbl("e322_race")
  on.exit({
    e322_drop(a, tbl)
    DBI::dbDisconnect(a)
    DBI::dbDisconnect(b)
  })
  e322_drop(a, tbl)
  DBI::dbExecute(a, sprintf(
    "CREATE TABLE %s (id_segment integer, linear_feature_id bigint,
       downstream_route_measure double precision,
       upstream_route_measure double precision,
       watershed_group_code character varying(4))", tbl))
  DBI::dbExecute(a, sprintf("INSERT INTO %s VALUES (1, 1, 0, 5, 'TEST')", tbl))
  .frs_unique_key_ensure(a, tbl)
  expect_length(e322_keys(a, tbl), 2)

  ddl <- character()
  local_mocked_bindings(.frs_db_execute = function(conn, sql) {
    ddl <<- c(ddl, sql)
    DBI::dbExecute(conn, sql)
  })
  .frs_unique_key_ensure(b, tbl)
  expect_length(ddl, 0)

  # The other connection wins the race for the extent key: accepted.
  e322_drop_key(a, tbl, e322_ext)
  local_mocked_bindings(.frs_db_execute = function(conn, sql) {
    DBI::dbExecute(a, sql)
    stop("lost the race")
  })
  expect_no_error(.frs_unique_key_ensure(b, tbl))
  expect_length(e322_keys(a, tbl), 2)

  # A create that fails with only the OTHER key there is a failure.
  e322_drop_key(a, tbl, e322_ext)
  local_mocked_bindings(.frs_db_execute = function(conn, sql) stop("no space"))
  expect_error(.frs_unique_key_ensure(b, tbl), "no space")
})

# --- What is refused, and when -----------------------------------------------

test_that("a table holding one extent under two ids is refused before a delete", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit({
    try(DBI::dbRollback(conn), silent = TRUE)
    DBI::dbDisconnect(conn)
  })
  e322_nr_streams(conn)
  to <- "pg_temp.e322_dup"
  e322_drop(conn, to)
  e322_classify(conn, to)
  e322_drop_key(conn, to, c(e322_ext, "species_code"))
  # A second id for one extent: the id key allows it.
  DBI::dbExecute(conn, "INSERT INTO pg_temp.e322_dup
    SELECT (jsonb_populate_record(h, '{\"id_segment\": 999}')).*
    FROM pg_temp.e322_dup h WHERE id_segment = 11")
  n0 <- e322_n(conn, to)
  refused <- function() tryCatch({
    e322_classify(conn, to)
    "not refused"
  }, error = conditionMessage)
  for (inside in c(FALSE, TRUE)) {
    if (inside) DBI::dbBegin(conn)
    msg <- refused()
    expect_match(msg, "holds 1 group", fixed = TRUE)
    expect_match(msg, "upstream_route_measure", fixed = TRUE)
    expect_identical(e322_n(conn, to), n0)
    if (inside) DBI::dbRollback(conn)
  }
})

test_that("a streams table the extent cannot key is refused before anything is written", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  to <- "pg_temp.e322_ref"
  near <- paste0(to, "_near_river")
  absent <- function(t) is.na(DBI::dbGetQuery(conn, sprintf(
    "SELECT to_regclass('%s')::text AS r", t))$r)
  breaks <- list(
    "NULL" = "UPDATE pg_temp.nr_streams SET upstream_route_measure = NULL
      WHERE id_segment = 12",
    "NULL " = "UPDATE pg_temp.nr_streams SET downstream_route_measure = NULL
      WHERE id_segment = 12",
    "more than one row" = "INSERT INTO pg_temp.nr_streams
      SELECT (jsonb_populate_record(s, '{\"id_segment\": 912}')).*
      FROM pg_temp.nr_streams s WHERE id_segment = 12")
  for (i in seq_along(breaks)) {
    e322_nr_streams(conn)
    e322_drop(conn, to, near)
    DBI::dbExecute(conn, breaks[[i]])
    for (sp in list("CO", c("CH", "CO"))) {
      expect_error(e322_classify(conn, to, species = sp),
                   trimws(names(breaks)[i]), fixed = TRUE)
      expect_true(absent(to))
      expect_true(absent(near))
    }
    expect_error(frs_near_river(conn, "pg_temp.nr_streams", near,
      threshold = 3, distance_max = 1000, verbose = FALSE),
      trimws(names(breaks)[i]), fixed = TRUE)
    expect_true(absent(near))
    # No index either: .frs_index_working() runs after the refusal.
    expect_identical(DBI::dbGetQuery(conn, "
      SELECT count(*)::int AS n FROM pg_index
      WHERE indrelid = to_regclass('pg_temp.nr_streams')")$n, 0L)
  }
})

test_that("a streams table without the measures is refused by a target that has them", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  to <- "pg_temp.e322_side"
  near <- paste0(to, "_near_river")
  e322_drop(conn, to, near)
  e322_classify(conn, to, species = c("CH", "CO"))
  n0 <- e322_n(conn, to)
  n1 <- e322_n(conn, near)
  DBI::dbExecute(conn,
    "ALTER TABLE pg_temp.nr_streams DROP COLUMN upstream_route_measure")
  for (wsg in list(NULL, "TEST")) {
    expect_error(e322_classify(conn, to, wsg_code = wsg),
                 "upstream_route_measure")
    expect_error(frs_near_river(conn, "pg_temp.nr_streams", near,
      threshold = 3, distance_max = 1000, wsg_code = wsg, verbose = FALSE),
      "upstream_route_measure")
  }
  expect_identical(e322_n(conn, to), n0)
  expect_identical(e322_n(conn, near), n1)
})

test_that("measure columns of another type are refused, not rounded into", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  to <- "pg_temp.e322_ty"
  e322_drop(conn, to)
  e322_classify(conn, to)
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_ty
    ALTER COLUMN upstream_route_measure TYPE numeric(10, 2)")
  expect_error(e322_classify(conn, to), "numeric(10,2)", fixed = TRUE)
})

# --- Older tables (fresh#322, gate decision 5) -------------------------------

test_that("an older habitat table gains the columns, keeps its rows and says how many wait", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  to <- "pg_temp.e322_old"
  near <- paste0(to, "_near_river")
  older <- function() {
    e322_drop(conn, to, near)
    e322_classify(conn, to, species = c("CH", "CO"))
    for (t in c(to, near)) {
      DBI::dbExecute(conn, sprintf("ALTER TABLE %s
        DROP COLUMN downstream_route_measure,
        DROP COLUMN upstream_route_measure", t))
    }
  }
  null_sp <- function() DBI::dbGetQuery(conn, "
    SELECT DISTINCT species_code AS s FROM pg_temp.e322_old
    WHERE downstream_route_measure IS NULL OR upstream_route_measure IS NULL")$s
  n_seg <- e322_n(conn, "pg_temp.nr_streams")

  # A custom area rewrites its species; the other species' rows wait.
  older()
  expect_message(e322_classify(conn, to, species = "CO"),
                 sprintf("%d row", n_seg))
  expect_identical(null_sp(), "CH")
  expect_identical(e322_n(conn, to), 2L * n_seg)
  # Said by the run that adds the columns, not by every later one.
  expect_no_message(e322_classify(conn, to, species = "CO"))
  # No reader matches a waiting row.
  DBI::dbExecute(conn, "UPDATE pg_temp.e322_old
    SET rearing = TRUE, spawning = FALSE WHERE species_code = 'CH'")
  frs_cluster(conn, "pg_temp.nr_streams", to, species = "CH", verbose = FALSE)
  expect_identical(e322_n(conn, to, "species_code = 'CH' AND rearing"), n_seg)
  # Classified again, it is a row like any other. The near_river table
  # gained the columns too, and was not refused.
  expect_no_message(e322_classify(conn, to, species = "CH"))
  expect_length(null_sp(), 0)
  expect_identical(e322_n(conn, near, "upstream_route_measure IS NULL"), 0L)

  # A whole-group run replaces the group, so nothing waits.
  older()
  expect_no_message(e322_classify(conn, to, species = "CO", wsg_code = "TEST"))
  expect_length(null_sp(), 0)

  # A link-shaped run resumed at its classify step: the same species, no
  # wsg_code, a table an older fresh wrote.
  older()
  expect_no_message(e322_classify(conn, to, species = c("CH", "CO")))
  expect_length(null_sp(), 0)
  expect_identical(e322_n(conn, to), 2L * n_seg)

  # A call refused over what the table holds has not used up the message: it
  # leaves the table without the columns, for the next call to add.
  older()
  has_measures <- function() {
    "downstream_route_measure" %in% .frs_cols_of(conn, to)
  }
  for (idx in names(e322_keys(conn, to))) {
    DBI::dbExecute(conn, sprintf("DROP INDEX %s", idx))
  }
  DBI::dbExecute(conn, "INSERT INTO pg_temp.e322_old
    SELECT * FROM pg_temp.e322_old WHERE species_code = 'CO'
    ORDER BY linear_feature_id, id_segment LIMIT 1")
  expect_error(e322_classify(conn, to, species = "CO"), "share one key")
  expect_false(has_measures())
  DBI::dbExecute(conn, "DELETE FROM pg_temp.e322_old WHERE species_code = 'CO'")
  expect_message(e322_classify(conn, to, species = "CO"),
                 sprintf("%d row", n_seg))
  expect_true(has_measures())
  # Both keys are there, though the first look came before the columns.
  expect_length(e322_keys(conn, to), 2)

  # Nor has a call that adds the columns and then fails: it gives the count
  # itself, since the next one finds the columns there.
  older()
  db_execute <- .frs_db_execute
  with_mocked_bindings(
    expect_message(
      expect_error(e322_classify(conn, to, species = "CO"), "no space"),
      sprintf("%d row", 2L * n_seg)),
    .frs_db_execute = function(conn, sql) {
      if (grepl("CREATE UNIQUE INDEX.*downstream_route_measure", sql)) {
        stop("no space")
      }
      db_execute(conn, sql)
    })
  expect_true(has_measures())

  # In a caller's own transaction, which the failure aborts, the count cannot
  # be taken, and the failure is still what is reported.
  older()
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_old
    ADD CHECK (species_code <> 'CO') NOT VALID")
  DBI::dbBegin(conn)
  expect_no_message(
    expect_error(e322_classify(conn, to, species = "CO"), "check constraint"))
  DBI::dbRollback(conn)

  # A count that fails is said, not read as none.
  older()
  expect_no_message(.frs_extent_waiting(conn, to))
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_old
    ADD COLUMN downstream_route_measure float8,
    ADD COLUMN upstream_route_measure float8")
  expect_message(.frs_extent_waiting(conn, to), sprintf("%d row", 2L * n_seg))
  db_get <- DBI::dbGetQuery
  with_mocked_bindings(
    expect_message(.frs_extent_waiting(conn, to),
                   "could not be counted \\(statement timeout\\)"),
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("count(*)", statement, fixed = TRUE)) stop("statement timeout")
      db_get(conn, statement, ...)
    }, .package = "DBI")

  # In a caller's own transaction a count the server refuses undoes nothing:
  # the caller's work and the run's are there after its commit.
  older()
  e322_drop(conn, "pg_temp.e322_mine")
  DBI::dbBegin(conn)
  DBI::dbExecute(conn, "CREATE TEMP TABLE e322_mine AS SELECT 1 AS a")
  with_mocked_bindings(
    expect_message(e322_classify(conn, to, species = "CO"),
                   "could not be counted \\(.*division by zero"),
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("count(*)::float8 AS n", statement, fixed = TRUE) &&
            grepl("route_measure IS NULL", statement, fixed = TRUE)) {
        statement <- "SELECT 1 / 0 AS n"
      }
      db_get(conn, statement, ...)
    }, .package = "DBI")
  DBI::dbCommit(conn)
  expect_true(has_measures())
  expect_identical(db_get(conn, "SELECT a FROM pg_temp.e322_mine")$a, 1L)

  # A connection lost inside a caller's transaction is said: the next statement
  # opens a new session, on which the caller's commit succeeds.
  # Both tables are there on the new session too: one that never had the
  # measures, and one with a row waiting.
  waits <- frs_test_tbl("e322_waits")
  on.exit(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", waits)),
          add = TRUE, after = FALSE)
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s AS SELECT 1 AS id_segment,
    NULL::float8 AS downstream_route_measure,
    NULL::float8 AS upstream_route_measure", waits))
  on_lost <- function(tbl) {
    lost <- frs_db_conn()
    on.exit(suppressWarnings(DBI::dbDisconnect(lost)))
    pid <- db_get(lost, "SELECT pg_backend_pid() AS pid")$pid
    DBI::dbBegin(lost)
    db_get(conn, sprintf("SELECT pg_terminate_backend(%d)", pid))
    Sys.sleep(0.2)
    .frs_extent_waiting(lost, tbl)
  }
  expect_message(on_lost("pg_catalog.pg_am"),
                 "could not be counted \\(.*terminating connection")
  expect_message(on_lost(waits), "1 row.*terminating connection")
})

test_that("the extent pairs only where both tables carry all of it", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_drop(conn, "pg_temp.e322_all", "pg_temp.e322_part")
  DBI::dbExecute(conn, "CREATE TEMP TABLE e322_all (linear_feature_id bigint,
    downstream_route_measure float8, upstream_route_measure float8)")
  DBI::dbExecute(conn, "CREATE TEMP TABLE e322_part (linear_feature_id bigint,
    downstream_route_measure float8)")
  all <- "pg_temp.e322_all"
  part <- "pg_temp.e322_part"
  expect_true(.frs_extent_pair(conn, all, all))
  expect_false(.frs_extent_pair(conn, all, part))
  expect_false(.frs_extent_pair(conn, part, all))
})

test_that("near_river rows for other ground wait in an older table", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  near <- "pg_temp.e322_onr"
  walk <- function(d) frs_near_river(conn, "pg_temp.nr_streams", near,
    threshold = 3, distance_max = d, verbose = FALSE)
  e322_drop(conn, near)
  walk(1000)
  walk(5000)
  n5 <- e322_n(conn, near, "distance_max = 5000")
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s
    DROP COLUMN downstream_route_measure,
    DROP COLUMN upstream_route_measure", near))
  walk(1000)
  expect_identical(e322_n(conn, near, "upstream_route_measure IS NULL"), n5)
  expect_identical(e322_n(conn, near,
    "upstream_route_measure IS NULL AND distance_max = 1000"), 0L)
})

# --- What a read matches -----------------------------------------------------

test_that("no reader reads or changes a leftover row", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  readers <- e322_readers()
  by_id <- changed <- stats::setNames(integer(length(readers)), names(readers))
  for (seed in 1:8) {
    e322_build(conn, seed)
    for (nm in names(readers)) {
      at <- paste(nm, "seed", seed)
      # The network with nothing left over is the answer.
      e322_reset(conn, leftovers = FALSE)
      before <- e322_flags(conn)
      readers[[nm]](conn)
      clean <- e322_flags(conn)
      changed[[nm]] <- changed[[nm]] + sum(before != clean)

      judge <- function(measures) {
        e322_reset(conn, measures = measures)
        was <- e322_flags(conn)
        readers[[nm]](conn)
        got <- e322_flags(conn)
        left <- !grepl("normal", names(got))
        list(left = got[left], left_was = was[left], normal = got[!left])
      }
      g <- judge(TRUE)
      expect_identical(g$left, g$left_was, info = at)
      # Rows at a current extent, whatever their id, act as its rows.
      expect_identical(g$normal, clean, info = at)
      # The same rows with no measures are matched by id, and misread: the
      # fixture can fail.
      o <- judge(FALSE)
      by_id[[nm]] <- by_id[[nm]] + (!identical(o$left, o$left_was) ||
                                      !identical(o$normal, clean))
    }
  }
  expect_identical(names(readers)[by_id == 0], character())
  expect_identical(names(readers)[changed == 0], character())
})

test_that("a keyed table without the measures is read as it was, by the id", {
  # link's persisted shape (the parent and an owner's primary key), and a
  # table with no parent at all: every statement is still sent, and gives what
  # the extent gives where no two segments share an id.
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_build(conn, 1, all_normal = TRUE)
  DBI::dbExecute(conn, "UPDATE pg_temp.e322_streams s SET id_segment = 5000
    FROM pg_temp.e322_streams o
    WHERE o.id_segment = s.id_segment AND o.k <> s.k
      AND s.id_segment = s.linear_feature_id")
  DBI::dbExecute(conn, "UPDATE pg_temp.e322_pristine h
    SET id_segment = s.id_segment
    FROM pg_temp.e322_streams s
    WHERE s.linear_feature_id = h.linear_feature_id
      AND s.downstream_route_measure = h.downstream_route_measure")
  for (nm in names(e322_readers())) {
    e322_reset(conn)
    e322_readers()[[nm]](conn)
    want <- e322_flags(conn)
    for (parent in c(TRUE, FALSE)) {
      e322_reset(conn, measures = FALSE)
      if (!parent) {
        DBI::dbExecute(conn,
          "ALTER TABLE pg_temp.e322_habitat DROP COLUMN linear_feature_id")
      }
      DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_habitat
        ADD PRIMARY KEY (id_segment, watershed_group_code, species_code)")
      e322_readers()[[nm]](conn)
      expect_identical(e322_flags(conn), want, info = paste(nm, parent))
    }
  }
})

test_that("a downstream check reads and clears no leftover row", {
  # Its trace reads the real network, so real rows (.cds_fixture()).
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  blks <- .cds_pick(conn)
  skip_if(is.null(blks), "no pair of streams to trace")
  run <- function(extra = NULL) {
    frs_cluster(conn, "pg_temp.bkt_streams", "pg_temp.bkt_habitat",
      species = "BT", direction = "downstream", bridge_gradient = 1,
      bridge_distance = 1e6, connect_extra = extra, verbose = FALSE)
  }
  ext_cols <- function() {
    for (t in c("bkt_streams", "bkt_habitat")) {
      DBI::dbExecute(conn, sprintf("ALTER TABLE pg_temp.%s
        ADD COLUMN IF NOT EXISTS downstream_route_measure double precision,
        ADD COLUMN IF NOT EXISTS upstream_route_measure double precision", t))
    }
    DBI::dbExecute(conn, "UPDATE pg_temp.bkt_streams
      SET upstream_route_measure = downstream_route_measure + length_metre")
    DBI::dbExecute(conn, "UPDATE pg_temp.bkt_habitat h SET
      downstream_route_measure = s.downstream_route_measure,
      upstream_route_measure = s.upstream_route_measure
      FROM pg_temp.bkt_streams s WHERE s.id_segment = h.id_segment")
  }
  moved <- function(id) DBI::dbExecute(conn, sprintf(
    "UPDATE pg_temp.bkt_habitat
     SET upstream_route_measure = upstream_route_measure + 1
     WHERE id_segment = %d", id))
  for (end in c("same end", "other end")) {
    seg <- .cds_fixture(conn, blks)
    ext_cols()
    # The spawning the valid stream's cluster reaches, and one rearing row of
    # the stream with none.
    if (end == "other end") {
      moved(seg$a[1])
      moved(seg$b[2])
    }
    run()
    f <- .bkt_flags(conn, "rearing")
    expect_identical(f[[as.character(seg$a[2])]], end == "same end")
    expect_identical(f[[as.character(seg$b[2])]], end == "other end")
  }
  # Known spawning is matched to the streams rows and still counts.
  seg <- .cds_fixture(conn, blks)
  ext_cols()
  moved(seg$a[1])
  e322_drop(conn, "pg_temp.e322_dsx")
  DBI::dbExecute(conn, sprintf("CREATE TEMP TABLE e322_dsx AS
    SELECT id_segment, watershed_group_code, linear_feature_id,
      'BT'::text AS species_code
    FROM pg_temp.bkt_streams WHERE id_segment = %d", seg$a[1]))
  run("pg_temp.e322_dsx")
  expect_true(.bkt_flags(conn, "rearing")[[as.character(seg$a[2])]])
})

test_that("no reader's statement matches a habitat row on its id", {
  # The behaviour tests above can miss one join of several in a statement.
  # This names each: with the measures on both tables, no statement a reader
  # sends equates a habitat alias's id_segment with anything.
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  sent <- character()
  real <- .frs_db_execute
  query <- DBI::dbGetQuery
  local_mocked_bindings(.frs_db_execute = function(conn, sql) {
    sent <<- c(sent, sql)
    real(conn, sql)
  })
  local_mocked_bindings(dbGetQuery = function(conn, statement, ...) {
    sent <<- c(sent, statement)
    query(conn, statement, ...)
  }, .package = "DBI")
  # Habitat aliases, in the order the statements use them.
  pat <- "\\b(h|h2|hr|hs)[.]id_segment\\b"
  expect_match("ON h2.id_segment = st.id_segment", pat, perl = TRUE)
  e322_build(conn, 1)
  # The downstream check traces the real network, so it finds nothing here;
  # the statement is what this test reads.
  readers <- c(e322_readers(), cluster_downstream = function(conn) {
    frs_cluster(conn, "pg_temp.e322_streams", "pg_temp.e322_habitat",
                species = "BT", direction = "downstream", verbose = FALSE)
  })
  for (nm in names(readers)) {
    e322_reset(conn)
    sent <- character()
    readers[[nm]](conn)
    expect_gt(length(sent), 0)
    expect_identical(grep(pat, sent, value = TRUE, perl = TRUE), character(),
                     info = nm)
  }
  # And without them, the id: the pattern sees what it is looking for.
  e322_reset(conn, measures = FALSE)
  sent <- character()
  e322_readers()$cluster_both(conn)
  expect_gt(length(grep(pat, sent, perl = TRUE)), 0)
})

test_that("a near_river rule reads a distance by extent", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_nr_streams(conn)
  near <- "pg_temp.e322_pr"
  e322_drop(conn, near)
  frs_near_river(conn, "pg_temp.nr_streams", near, threshold = 3,
                 distance_max = 1000, verbose = FALSE)
  nr <- list(measure = "discharge", threshold = 3, distance_max = 1000)
  hits <- function(extent) DBI::dbGetQuery(conn, sprintf(
    "SELECT id_segment AS id FROM pg_temp.nr_streams s WHERE %s ORDER BY 1",
    .frs_near_river_sql(nr, near, lfid = TRUE, extent = extent)))$id
  all_ids <- hits(TRUE)
  expect_identical(hits(FALSE), all_ids)
  expect_gt(length(all_ids), 1)
  # One row's segment now ends elsewhere; another's row has a stale id.
  DBI::dbExecute(conn, sprintf("UPDATE %s SET
    upstream_route_measure = upstream_route_measure + 1
    WHERE id_segment = %d", near, all_ids[1]))
  DBI::dbExecute(conn, sprintf("UPDATE %s SET id_segment = 9999
    WHERE id_segment = %d", near, all_ids[2]))
  expect_identical(hits(TRUE), all_ids[-1])
  expect_identical(hits(FALSE), all_ids[-2])
})

test_that("classify asks for the near_river match its tables can carry", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  real <- frs_habitat_predicates
  asked <- NULL
  local_mocked_bindings(frs_habitat_predicates = function(...) {
    asked <<- c(asked, list(...)$near_river_extent)
    real(...)
  })
  for (up in c(TRUE, FALSE)) {
    e322_nr_streams(conn, upstream = up)
    e322_drop(conn, "pg_temp.e322_as", "pg_temp.e322_as_near_river")
    asked <- NULL
    e322_classify(conn, "pg_temp.e322_as", species = "CH")
    expect_identical(unique(asked), up)
    # The rule passes on distance alone here, so the match was made.
    expect_gt(e322_n(conn, "pg_temp.e322_as", "rearing"), 0)
  }
})

# --- Direct overlay (fresh#322, gate decision 6) -----------------------------

test_that("a direct overlay on id_segment must name the measures both tables carry", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  e322_build(conn, 1)
  e322_reset(conn)
  e322_drop(conn, "pg_temp.e322_from")
  DBI::dbExecute(conn, "CREATE TEMP TABLE e322_from AS
    SELECT id_segment, watershed_group_code, linear_feature_id,
      downstream_route_measure, upstream_route_measure,
      'BT'::text AS species_code, TRUE AS spawning
    FROM pg_temp.e322_streams")
  by <- c("id_segment", "watershed_group_code", "linear_feature_id")
  go <- function(by) frs_habitat_overlay(conn, from = "pg_temp.e322_from",
    to = "pg_temp.e322_habitat", species = "BT", habitat_types = "spawning",
    by = by, verbose = FALSE)
  for (b in list(by, c(by, "downstream_route_measure"),
                 c(by, "upstream_route_measure"))) {
    expect_error(go(b), "downstream_route_measure.*upstream_route_measure")
  }
  was <- e322_flags(conn)
  left <- !grepl("normal", names(was))
  go(c(by, e322_measures))
  now <- e322_flags(conn)
  expect_identical(now[left], was[left])
  expect_false(identical(now, was))
  # A source with no measures is matched as before.
  DBI::dbExecute(conn, "ALTER TABLE pg_temp.e322_from
    DROP COLUMN downstream_route_measure, DROP COLUMN upstream_route_measure")
  expect_no_error(go(by))
})

# --- Green before and after --------------------------------------------------

test_that("one run's own tables give the flags they gave before, on either match", {
  skip_if_no_conn()
  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  # Spawning, rearing and lake rearing of the 40 segments, recorded from
  # origin/main at v0.63.1 with this generator.
  frozen <- c(
    cluster_upstream = paste0(
      "000000100010010010000010010110000010000100000000000010100000",
      "010110010010110001001001100000000000000000000010000000100000"),
    cluster_upstream_extra = paste0(
      "000000100010010010000010010110000010000100000000000010100000",
      "010110010010110001001001100000000000000000000010000000100000"),
    cluster_both = paste0(
      "000000100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000000000000010000000110000"),
    cluster_both_extra = paste0(
      "000000100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000000000000010000000110010"),
    distance_filter = paste0(
      "000000000010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000010010000010000000110010"),
    bucket_connected = paste0(
      "000000100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000010010000010000000110010"),
    connected_waterbody = paste0(
      "000000100010010010000010010010000010000000000010000010000000",
      "010010010010110001001001000000000000010010000010000000010010"),
    connected_waterbody_open = paste0(
      "100100100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000010010000010000000110010"),
    connect = paste0(
      "000000100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000010010000010000000110010"),
    connect_known = paste0(
      "000000100010010010000010010110000010000100000010000010100000",
      "010110010010110001001001100000000000010010000010000000110010"),
    overlay = paste0(
      "000000100110010110000010010110000010000100100010000010100000",
      "010110010010110001001001100000000000010010100010000100110010"),
    order_child = paste0(
      "000000100010010010000010010110000010000100000010010010100010",
      "010110010010110011011011110000010010010010010010000010110010"))
  bt <- function() {
    f <- e322_flags(conn)
    paste(substr(f[grepl("^BT", names(f))], 2, 4), collapse = "")
  }
  e322_build(conn, 1, all_normal = TRUE)
  for (nm in names(e322_readers())) {
    for (measures in c(FALSE, TRUE)) {
      e322_reset(conn, measures = measures)
      e322_readers()[[nm]](conn)
      expect_identical(bt(), frozen[[nm]], info = paste(nm, measures))
    }
  }
})
