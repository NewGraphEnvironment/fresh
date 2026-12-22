# Skip when the connected DB lacks a schema. The default connection may be
# a local fwapg (whse_basemapping, bcfishobs, working) without the
# bcfishpass schema, which lives on the shared tunnel DB.
skip_if_no_schema <- function(schema) {
  has <- tryCatch({
    conn <- frs_db_conn()
    on.exit(DBI::dbDisconnect(conn))
    nrow(DBI::dbGetQuery(conn, sprintf(
      "SELECT 1 FROM pg_namespace WHERE nspname = %s",
      DBI::dbQuoteString(conn, schema)))) > 0L
  }, error = function(e) FALSE)
  testthat::skip_if_not(has, sprintf("schema %s not in DB", schema))
}

# Skip when a connection can't actually be made. A set credential env var
# doesn't mean the server is reachable, so gate on a real connect +
# SELECT 1. `connect` is any zero-arg function returning a DBI connection,
# so live tests against a non-default DB (e.g. the bcfishpass tunnel) can
# pass their own connector. Any error skips — including bad credentials or
# a broken connector — so the error text goes into the skip message.
skip_if_no_conn <- function(connect = frs_db_conn) {
  err <- tryCatch({
    conn <- connect()
    on.exit(DBI::dbDisconnect(conn))
    DBI::dbGetQuery(conn, "SELECT 1")
    NULL
  }, error = function(e) conditionMessage(e))
  if (!is.null(err)) {
    testthat::skip(paste("DB connection failed:", err))
  }
}

# A connection to a local fwapg, or a skip. `FRESH_PG*` env vars, defaulting to
# the `docker/` container, because these tests must not reach the shared
# instance the `PG*` vars name: a trial DROPs and recreates fwapg's functions
# inside its transaction, and a rollback there is not a full undo (`dblink` is
# installed on the shared host). Never on CI: they need the database. Carries
# frs_db_conn()'s timeout bounds (#305), so a silent host skips.
#
# PGHOSTADDR and PGSERVICE are unset for the connect (#311): libpq takes the
# address from either ahead of `host`, so a shell that sets one for other work
# would send a trial to that address while FRESH_PGHOST names another.
frs_fwapg_conn <- function() {
  withr::with_envvar(c(PGHOSTADDR = NA, PGSERVICE = NA), {
    do.call(DBI::dbConnect, c(list(
      RPostgres::Postgres(),
      host = Sys.getenv("FRESH_PGHOST", "localhost"),
      port = as.integer(Sys.getenv("FRESH_PGPORT", "5432")),
      dbname = Sys.getenv("FRESH_PGDATABASE", "fwapg"),
      user = Sys.getenv("FRESH_PGUSER", "postgres"),
      password = Sys.getenv("FRESH_PGPASSWORD", "postgres")
    ), fresh:::.frs_conn_bounds()))
  })
}

local_fwapg <- function(env = parent.frame()) {
  testthat::skip_on_ci()
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("RPostgres")
  conn <- tryCatch(frs_fwapg_conn(), error = function(e) NULL)
  if (is.null(conn)) testthat::skip("no local fwapg database")
  withr::defer(DBI::dbDisconnect(conn), envir = env)
  conn
}

# The source of a function in whse_basemapping, lower case with its whitespace
# removed, so the keys below do not depend on layout; character(0) if absent.
frs_fwapg_src <- function(conn, fn) {
  sql <- paste("SELECT p.prosrc FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace",
               "WHERE n.nspname = 'whse_basemapping' AND p.proname =",
               DBI::dbQuoteString(conn, fn))
  tolower(gsub("[[:space:]]+", "", DBI::dbGetQuery(conn, sql)$prosrc))
}

# Two fwapg fixes fresh depends on, one key each (#336): a database can have the
# watershed one without the head case, as one built from fwapg's newgraph does.
# Each key reads the installed function's source and never the behaviour its
# test asserts, so a test can still fail on a database that claims the fix. An
# absent function is never current.

# Does fwa_locatealong() place a measure at a stream's head? Before the rework
# it could not, because it compared the rounded upstream measure with `>`. That
# comparison being gone is the key, so a fix worded any other way still counts.
frs_fwapg_head_current <- function(conn) {
  src <- frs_fwapg_src(conn, "fwa_locatealong")
  open_top <- "round\\([^()]*upstream_route_measure[^()]*,4\\)>round\\([^()]*v_measure[^()]*,4\\)"
  length(src) > 0L && !any(grepl(open_top, src))
}

# Is fwa_watershedatmeasure() free of the line_interpolate_point error that
# fwa_upstreambordercrossings() raises, reached through its `exbc` step? One
# migration drops that step; another keeps it and holds the slice fraction
# inside [0, 1]. This key covers that route alone: the same error can come from
# fwa_slicewatershedatpoint(), which only the second migration clamps, so a
# current database can still raise it where a measure is farther above its
# segment's start than the segment's length_metre (355995099 at
# 617.995870748357 on a newgraph build, 2026-12-22).
frs_fwapg_watershed_current <- function(conn) {
  src <- frs_fwapg_src(conn, "fwa_watershedatmeasure")
  if (!length(src)) return(FALSE)
  !any(grepl("exbc", src, fixed = TRUE)) ||
    any(grepl("least(greatest(", frs_fwapg_src(conn, "fwa_upstreambordercrossings"),
              fixed = TRUE))
}

# FRESH_FWAPG_CURRENT=true (or 1) says this database should already have both
# fixes. Then one that lacks either does not skip: that fix's test runs and
# fails, and so does its gate test, which reads committed state on its own
# connection.
# A value this does not recognise must not read as "not set": everything else
# here is built so a stale database cannot hide, and this is the one input that
# would turn the gate off quietly. A trailing space is easy to acquire from a
# Makefile variable or a YAML `env:` block.
frs_fwapg_current_wanted <- function() {
  v <- tolower(trimws(Sys.getenv("FRESH_FWAPG_CURRENT")))
  if (v %in% c("true", "1", "yes", "y", "t", "on")) {
    return(TRUE)
  }
  if (!v %in% c("", "false", "0", "no", "n", "f", "off")) {
    stop("FRESH_FWAPG_CURRENT is set to ", sQuote(Sys.getenv("FRESH_FWAPG_CURRENT")),
         ", which is neither true nor false: refusing to guess, because guessing ",
         "false would let a stale database skip instead of fail")
  }
  FALSE
}

# FRESH_FWAPG_TRIAL names the migration file(s) to apply inside a transaction
# rolled back when the test ends, so the tests below can run against a
# migration no database has yet. Several files are separated by
# .Platform$path.sep, applied in the order given.
frs_fwapg_trial_files <- function() {
  v <- Sys.getenv("FRESH_FWAPG_TRIAL")
  if (!nzchar(v)) {
    return(character())
  }
  strsplit(v, .Platform$path.sep, fixed = TRUE)[[1]]
}

# A connection to a fwapg that `is_current(conn)` (one of the two keys above)
# says has the fix, applying FRESH_FWAPG_TRIAL first, or a skip saying what is
# `missing`.
local_fwapg_current <- function(is_current, missing, env = parent.frame()) {
  conn <- local_fwapg(env)
  files <- frs_fwapg_trial_files()
  if (length(files)) {
    # testthat runs from tests/testthat, so a relative path names another file
    absent <- files[!file.exists(files)]
    if (length(absent)) {
      stop("FRESH_FWAPG_TRIAL names no such file: ", paste(absent, collapse = ", "),
           " (give an absolute path)")
    }
    # `env` passed through, or the rollback fires before the test body runs —
    # and before the disconnect local_fwapg() deferred, since defer() prepends
    frs_migration_trial(conn, files, env = env)
  }
  if (!is_current(conn) && !frs_fwapg_current_wanted()) {
    testthat::skip(paste0(missing, "; set FRESH_FWAPG_TRIAL to trial it"))
  }
  conn
}

# --- Per-run table names (#279) ---------------------------------------------
#
# Integration tests write scratch tables into the shared `working` schema. A
# fixed name there is shared by every run against the same database, so two
# runs (a suite, a mutation sweep, a reviewer's probe) create, drop and
# truncate each other's tables, and the run that loses fails in a way nobody
# can reproduce. Every table a live test creates is therefore named through
# frs_test_tbl(), and every frs_habitat() label through frs_test_label(): the
# label names frs_habitat()'s own working.streams_<label> and
# working.barriers_<label>_gradient tables, which no `to_*` argument reaches.
# test-test_table_names.R fails on a fixed `working` name in a live block.
#
# The run id comes from the session's tempdir (RtmpXXXXXX), which mkdtemp
# makes unique on this machine and random across machines, and is computed
# once, when the helpers load. Lower case, because Postgres folds unquoted
# identifiers.
frs_test_run_id <- local({
  s <- tolower(sub("^Rtmp", "", basename(tempdir())))
  if (!grepl("^[a-z0-9]{6}$", s)) {
    stop("unexpected tempdir name ", sQuote(basename(tempdir())),
         ": cannot derive a per-run table prefix from it")
  }
  paste0("t", s)
})

# "working.<run>_<name>". `name` keeps its case: one test is about how
# Postgres folds a mixed-case unquoted name.
#
# Length budget: Postgres truncates an identifier past 63 bytes with only a
# NOTICE, after which an information_schema lookup by the full name finds
# nothing. Package code appends up to about 27 characters to a table name
# (`_near_river` and then `_lfid_idx`; `_localcode_btree_idx`), so a test
# table name stays at 36 or under, run prefix included, and a label at 20,
# which frs_habitat() wraps in up to 30 more (`streams_<label>_acc_00549_ovr_bt`
# and its index suffixes).
frs_test_tbl <- function(name) {
  stopifnot(is.character(name), length(name) == 1L,
            grepl("^[A-Za-z_][A-Za-z0-9_]*$", name),
            nchar(frs_test_run_id) + 1L + nchar(name) <= 36L)
  paste0("working.", frs_test_run_id, "_", name)
}

# "<run>_<label>", for frs_habitat(label =).
frs_test_label <- function(label) {
  stopifnot(is.character(label), length(label) == 1L,
            grepl("^[A-Za-z0-9_]+$", label),
            nchar(frs_test_run_id) + 1L + nchar(label) <= 20L)
  paste0(frs_test_run_id, "_", label)
}

# A table frs_habitat() names after its label, "working.<fmt with the label>",
# for a test that drops or looks for it: streams_<label> by default, or
# barriers_<label>_gradient.
frs_test_label_tbl <- function(label, fmt = "streams_%s") {
  paste0("working.", sprintf(fmt, frs_test_label(label)))
}

# Schema and table of a frs_test_tbl() name, folded to lower case as Postgres
# stores an unquoted identifier, for information_schema / pg_catalog lookups.
frs_test_tbl_parts <- function(tbl) {
  p <- strsplit(tolower(tbl), ".", fixed = TRUE)[[1]]
  stopifnot(length(p) == 2L)
  list(schema = p[[1]], table = p[[2]])
}

# A schema of this run's own, made the working schema (#310) for the calling
# test, or a skip. Returns its name, "frs_<run id>". It lets a test run
# frs_habitat() in watershed-group mode, whose scratch tables are named after
# the group (streams_<wsg>) and so cannot carry the run id themselves.
#
# Plain CREATE SCHEMA, not IF NOT EXISTS: if the schema is already there,
# something else in this run made it, and this call must neither share nor
# drop it, so the error stands. Only a schema this call created is dropped,
# CASCADE, on a connection of its own at the end of the calling test. A role
# without CREATE on the database skips. setup-run_namespace.R drops one a
# killed test left behind.
local_frs_test_schema <- function(env = parent.frame()) {
  schema <- paste0("frs_", frs_test_run_id)
  stopifnot(grepl("^[a-z_][a-z0-9_]*$", schema), nchar(schema) <= 63L)
  conn <- tryCatch(frs_db_conn(), error = function(e) NULL)
  if (is.null(conn)) testthat::skip("DB connection failed")
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  sql_can <- "SELECT has_database_privilege(current_database(), 'CREATE') AS ok"
  can <- DBI::dbGetQuery(conn, sql_can)$ok
  if (!isTRUE(can)) {
    testthat::skip("role cannot create a schema in this database")
  }
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  withr::defer({
    c2 <- frs_db_conn()
    DBI::dbExecute(c2, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
    DBI::dbDisconnect(c2)
  }, envir = env)
  withr::local_options(fresh.schema_working = schema, .local_envir = env)
  schema
}

# Drop the schema local_frs_test_schema() makes for this run, if a test left
# it, and return its name (character(0) when there was none).
frs_test_sweep_schema <- function(conn, run_id = frs_test_run_id) {
  schema <- paste0("frs_", run_id)
  there <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM pg_namespace WHERE nspname = %s",
    DBI::dbQuoteString(conn, schema)))) > 0L
  if (!there) return(character())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA %s CASCADE", schema))
  schema
}

# Drop every relation in `working` whose name carries this run's id, and
# return the names found: the run id leads a frs_test_tbl() name and follows
# the prefix of a frs_habitat() table named after a frs_test_label(). Run at
# the end of the suite (setup-run_namespace.R); a name it finds is a test that
# did not clean up after itself.
frs_test_sweep <- function(conn, run_id = frs_test_run_id) {
  rel <- DBI::dbGetQuery(conn, sprintf(
    "SELECT c.relname, c.relkind
       FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'working' AND c.relkind IN ('r', 'p', 'v', 'm')
        AND strpos(c.relname, %s) > 0",
    DBI::dbQuoteString(conn, paste0(run_id, "_"))
  ))
  for (i in seq_len(nrow(rel))) {
    kind <- switch(rel$relkind[i], v = "VIEW", m = "MATERIALIZED VIEW", "TABLE")
    DBI::dbExecute(conn, sprintf(
      "DROP %s IF EXISTS working.%s CASCADE", kind,
      DBI::dbQuoteIdentifier(conn, rel$relname[i])
    ))
  }
  rel$relname
}
