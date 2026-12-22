# frs_habitat(breaks_gradient_exits = ) (#85): exit breaks split segments, are
# never barriers, and change access only where a barrier sits too close to a
# segment's start to be split at. frs_break_find()'s own exits are tested in
# test-frs_break.R.

# Richfield Creek's subtree, plus one short stream whose second segment starts
# at 18.96 m, holds a 15 % barrier at 19 m, too close to split at, and leaves
# that steep run at 164 m with no other split between. It is the one Bulkley
# stream where these classes give that shape (2026-12-22).
.e85_aoi <- paste0("(", paste(sprintf("wscode_ltree <@ '%s'::ltree", c(
  "100.190442.999098.995997.058910.432966",
  "400.431358.415251.374477")), collapse = " OR "), ")")
.e85_species <- c("BT", "CO")
# Access gradients of the two species (0.25, 0.15) plus one habitat break
.e85_classes <- c("549" = 0.0549, "1500" = 0.15, "2500" = 0.25)

.e85_streams <- function(conn, tbl) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT linear_feature_id, blue_line_key,
            downstream_route_measure::float8 AS lo,
            upstream_route_measure::float8 AS hi
     FROM %s ORDER BY linear_feature_id, downstream_route_measure", tbl))
}

.e85_barriers <- function(conn, tbl) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s ORDER BY blue_line_key, downstream_route_measure", tbl))
}

test_that("breaks_gradient_exits must be a single TRUE or FALSE", {
  for (bad in list(NA, "yes", c(TRUE, FALSE), NULL)) {
    expect_error(frs_habitat("mock", breaks_gradient_exits = bad),
                 "breaks_gradient_exits must be TRUE or FALSE")
  }
  expect_false(formals(frs_habitat)$breaks_gradient_exits)
})

test_that("both frs_habitat() paths pass exits on and leave their label alone", {
  # Neither slip shows in an output: a job drops its working tables, no bundled
  # species is blocked at 0 %, and a mirai body runs only an installed fresh.
  body_txt <- paste(deparse(body(frs_habitat), width.cutoff = 500L),
                    collapse = "\n")
  n_of <- function(pat) lengths(regmatches(body_txt, gregexpr(pat, body_txt)))
  expect_identical(n_of("frs_break_find\\("), 2L)
  expect_identical(n_of("exits = breaks_gradient_exits\\)"), 2L)
  expect_identical(n_of("SET label = 'gradient_'"), 2L)
  expect_identical(
    n_of(paste0("lpad\\(gradient_class::text, 4, '0'\\)\\\\n *",
                "WHERE label IS DISTINCT FROM 'gradient_exit'\"")), 2L)
  # and the value reaches each of the two job bodies
  expect_identical(n_of("breaks_gradient_exits = breaks_gradient_exits"), 2L)
})

test_that("exits split segments, are not barriers, and only ever narrow access", {
  skip_if_not(.frs_db_available(), "DB not available")
  conn <- frs_db_conn()
  runs <- list(default = list(), off = list(breaks_gradient_exits = FALSE),
               on = list(breaks_gradient_exits = TRUE))
  tbl <- function(run, part) frs_test_tbl(paste0("e85_", run, "_", part))
  on.exit({
    for (r in names(runs)) {
      for (p in c("s", "h", "b")) .frs_test_drop(conn, tbl(r, p))
    }
    .frs_test_drop(conn, frs_test_tbl("e85_lines"))
    .frs_test_drop(conn, frs_test_tbl("e85_breaks"))
    DBI::dbDisconnect(conn)
  })
  for (r in names(runs)) {
    do.call(frs_habitat, c(list(conn, aoi = .e85_aoi, species = .e85_species,
      label = frs_test_label(paste0("e85_", r)),
      breaks_gradient = .e85_classes[["549"]],
      to_streams = tbl(r, "s"), to_habitat = tbl(r, "h"),
      to_barriers = tbl(r, "b"), verbose = FALSE), runs[[r]]))
  }
  seg <- lapply(names(runs), function(r) .e85_streams(conn, tbl(r, "s")))
  bar <- lapply(names(runs), function(r) .e85_barriers(conn, tbl(r, "b")))
  names(seg) <- names(bar) <- names(runs)

  # The default is exits off
  expect_identical(seg$default, seg$off)
  expect_identical(bar$default, bar$off)

  # No exit is persisted as a barrier, and no barrier moved
  expect_gt(nrow(bar$off), 0)
  expect_false("gradient_exit" %in% bar$on$label)
  expect_identical(bar$on, bar$off)

  # More segments, and each new boundary is at an exit
  frs_extract(conn, from = "whse_basemapping.fwa_stream_networks_sp",
              to = frs_test_tbl("e85_lines"), where = .e85_aoi)
  frs_break_find(conn, frs_test_tbl("e85_lines"),
                 to = frs_test_tbl("e85_breaks"), attribute = "gradient",
                 classes = .e85_classes, exits = TRUE)
  exits <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT blue_line_key,
            round(downstream_route_measure)::float8 AS m
     FROM %s WHERE label = 'gradient_exit'", frs_test_tbl("e85_breaks")))
  at <- function(d) paste(d$blue_line_key, sprintf("%.2f", d$lo))
  expect_gt(nrow(seg$on), nrow(seg$off))
  new <- seg$on[!at(seg$on) %in% at(seg$off), ]
  expect_true(all(at(seg$off) %in% at(seg$on)))
  expect_identical(nrow(new), nrow(seg$on) - nrow(seg$off))
  expect_true(all(at(new) %in% paste(exits$blue_line_key,
                                     sprintf("%.2f", exits$m))))

  # Access, piece by piece: each exits-on segment against the exits-off
  # segment it was cut from
  acc <- DBI::dbGetQuery(conn, sprintf(
    "WITH on_ AS (
       SELECT s.*, h.species_code, h.accessible
       FROM %s s JOIN %s h USING (linear_feature_id, id_segment,
                                  watershed_group_code)),
     off_ AS (
       SELECT s.*, h.species_code, h.accessible
       FROM %s s JOIN %s h USING (linear_feature_id, id_segment,
                                  watershed_group_code))
     SELECT a.species_code, a.blue_line_key,
            b.downstream_route_measure::float8 AS lo_off,
            a.accessible AS acc_on, b.accessible AS acc_off
     FROM on_ a JOIN off_ b
       ON b.linear_feature_id = a.linear_feature_id
      AND b.species_code = a.species_code
      AND a.downstream_route_measure >= b.downstream_route_measure - 0.01
      AND a.upstream_route_measure <= b.upstream_route_measure + 0.01",
    tbl("on", "s"), tbl("on", "h"), tbl("off", "s"), tbl("off", "h")))
  # every piece found its one parent, for each species
  expect_identical(nrow(acc), nrow(seg$on) * length(.e85_species))
  expect_identical(sum(acc$acc_on & !acc$acc_off), 0L)
  lost <- acc[acc$acc_off & !acc$acc_on, ]
  # The one stream: coho is blocked at 15 %, bull trout only from 25 %
  expect_identical(unique(lost$species_code), "CO")
  expect_identical(unique(lost$blue_line_key), 360783547L)
  uncut <- vapply(seq_len(nrow(lost)), function(i) {
    b <- bar$off[bar$off$blue_line_key == lost$blue_line_key[i] &
                   bar$off$gradient_class >= 1500, ]
    # frs_network_segment() cuts at whole metres
    d <- round(b$downstream_route_measure) - lost$lo_off[i]
    any(d > 0 & d <= 1)
  }, logical(1))
  expect_true(all(uncut))
})

test_that("a parallel run with exits gives the sequential run's segments", {
  # Runs the INSTALLED fresh in the daemon: see test-frs_habitat_schema.R for
  # the install-and-run recipe.
  skip_if_not(.frs_db_available(), "DB not available")
  skip_if_not_installed("mirai")
  mirai::daemons(1)
  has_branch <- tryCatch({
    m <- mirai::mirai(
      "breaks_gradient_exits" %in% names(formals(fresh::frs_habitat)))
    isTRUE(m[])
  }, error = function(e) FALSE)
  mirai::daemons(0)
  skip_if_not(has_branch, "a mirai daemon loads an installed fresh without #85")

  conn <- frs_db_conn()
  on.exit(DBI::dbDisconnect(conn))
  schema <- local_frs_test_schema()
  run <- function(tag, exits, workers) {
    s <- sprintf("%s.%s_s", schema, tag)
    b <- sprintf("%s.%s_b", schema, tag)
    frs_habitat(conn, wsg = "BULK", aoi = .e85_aoi, species = .e85_species,
                to_streams = s, to_habitat = NULL, to_barriers = b,
                breaks_gradient_exits = exits, workers = workers,
                password = Sys.getenv("PGPASSWORD"), verbose = FALSE)
    list(seg = .e85_streams(conn, s), bar = .e85_barriers(conn, b))
  }
  par_on <- run("par_on", TRUE, 2)
  seq_on <- run("seq_on", TRUE, 1)
  seq_off <- run("seq_off", FALSE, 1)
  expect_identical(par_on, seq_on)
  expect_gt(nrow(seq_on$seg), nrow(seq_off$seg))
})
