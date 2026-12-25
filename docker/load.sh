#!/bin/bash
# Load fwapg data into the local Docker PostGIS instance.
#
# Runs inside the loader container. Volumes mounted by docker-compose:
#   /home/fwapg      — smnorris/fwapg repo (read-only)
#   /home/bcfishobs  — smnorris/bcfishobs repo (read-only, optional)
#   /home/fresh/extdata — fresh inst/extdata (read-only)
#
# Usage (from docker/ in the checkout that started the database: README, "A
# second checkout"):
#   docker compose run --rm loader                    # fwapg + falls
#   docker compose run --rm loader --bcfishobs        # + fish observations
#   docker compose run --rm loader --bcfishobs-only   # fish observations alone,
#                                                     # into a loaded database
#
# Stages 1-3 need an empty database (fwapg's schema.sql creates its schemas
# outright), so --bcfishobs-only is how observations are added to, or replaced
# in, one that is already loaded.

set -euo pipefail

usage() {
  echo "usage: load.sh [--bcfishobs | --bcfishobs-only]" >&2
  exit 2
}
[ $# -le 1 ] || usage
LOAD_FWAPG=true
LOAD_BCFISHOBS=false
if [ $# -eq 1 ]; then
  case "$1" in
    --bcfishobs)      LOAD_BCFISHOBS=true ;;
    --bcfishobs-only) LOAD_BCFISHOBS=true; LOAD_FWAPG=false ;;
    *) echo "ERROR: unknown argument '$1'" >&2; usage ;;
  esac
fi

FWAPG_DIR="/home/fwapg"
BCFISHOBS_DIR="/home/bcfishobs"
EXTDATA_DIR="/home/fresh/extdata"

PSQL="psql $DATABASE_URL -v ON_ERROR_STOP=1"

# ---------------------
# Validate
# ---------------------
if [ "$LOAD_FWAPG" = true ]; then
  if [ ! -d "$FWAPG_DIR/db" ]; then
    echo "ERROR: fwapg repo not mounted at $FWAPG_DIR"
    echo "Set FWAPG_DIR env var in docker-compose.yml"
    exit 1
  fi
  if [ ! -f "$FWAPG_DIR/db/schema.sql" ]; then
    echo "ERROR: $FWAPG_DIR/db/schema.sql not found"
    echo "This loader needs fwapg's db/schema.sql layout (smnorris/fwapg#193)."
    echo "A checkout with db/create.sh predates it: pull fwapg and re-run."
    exit 1
  fi
fi
# Checked before stage 1, so a missing checkout does not cost a full load first.
if [ "$LOAD_BCFISHOBS" = true ]; then
  for f in db/v0.2.0.sql load_supporting_data.sh sql/process.sql; do
    if [ ! -f "$BCFISHOBS_DIR/$f" ]; then
      echo "ERROR: $BCFISHOBS_DIR/$f not found"
      echo "Set BCFISHOBS_DIR to a current clone of smnorris/bcfishobs."
      exit 1
    fi
  done
fi

echo "=== fresh local DB loader ==="
[ "$LOAD_FWAPG" = false ] || echo "  fwapg:    $FWAPG_DIR"
[ "$LOAD_BCFISHOBS" = false ] || echo "  bcfishobs: $BCFISHOBS_DIR"
echo "  database: $DATABASE_URL"
echo ""

if [ "$LOAD_FWAPG" = true ]; then

  # ---------------------
  # Stage 1: fwapg schema + functions
  # ---------------------
  echo "--- Stage 1: fwapg schema + functions ---"

  # fwapg's load.sh uses relative paths, so we need to cd
  # but it's read-only, so copy the scripts to a writable temp dir
  WORK_DIR=$(mktemp -d)
  cp -r "$FWAPG_DIR/db" "$WORK_DIR/db"
  cp -r "$FWAPG_DIR/load.sh" "$WORK_DIR/load.sh"
  cp -r "$FWAPG_DIR/load" "$WORK_DIR/load"
  [ -d "$FWAPG_DIR/fixes" ] && cp -r "$FWAPG_DIR/fixes" "$WORK_DIR/fixes"
  [ -f "$FWAPG_DIR/.env.docker" ] && cp "$FWAPG_DIR/.env.docker" "$WORK_DIR/.env.docker"

  cd "$WORK_DIR"
  $PSQL -f db/schema.sql

  # schema.sql is a pg_dump, which does not carry database settings.
  # fwapg sets search_path in its own db image (docker/db/search_path.sh);
  # this image is not that one, so set it here. fwapg's function bodies
  # call each other unqualified (fwa_downstreamtrace -> fwa_downstream,
  # fwa_watershedatmeasure -> FWA_SliceWatershedAtPoint), and so does
  # fresh (fwa_upstream(), fwa_downstream()).
  DB_NAME=$($PSQL -AtX -c "SELECT current_database()")
  $PSQL -c "ALTER DATABASE \"$DB_NAME\" SET search_path TO public,whse_basemapping,usgs,hydrosheds"

  # schema.sql is a snapshot that fwapg regenerates only at a release, so
  # function fixes made since (the fwa_watershedatmeasure exbc fix, the
  # fwa_indexpoint tie rule) live only in db/migrations. Apply them as fwapg's
  # own CI does (test-migration.yml: schema.sql, then db/migrate.sh), after the
  # search_path above, since migrate.sh opens new sessions and SQL-language
  # function bodies resolve their tables when created. migrate.sh starts
  # fwapg.db_version at 0, applies every migration in order and stops on the
  # first error.
  (cd db && bash migrate.sh)
  echo "  fwapg.db_version: $($PSQL -AtX -c 'SELECT tag FROM fwapg.db_version ORDER BY applied_at DESC LIMIT 1')"
  echo ""

  # ---------------------
  # Stage 2: fwapg data
  # ---------------------
  echo "--- Stage 2: fwapg data (this takes a while) ---"
  cd "$WORK_DIR"
  bash load.sh
  echo ""

  # ---------------------
  # Stage 3: working schema + falls from CSV
  # ---------------------
  echo "--- Stage 3: fresh working schema + falls ---"
  $PSQL -c "CREATE SCHEMA IF NOT EXISTS working"

  FALLS_CSV="$EXTDATA_DIR/falls.csv"
  if [ -f "$FALLS_CSV" ]; then
    echo "Loading falls from $FALLS_CSV"
    $PSQL -c "DROP TABLE IF EXISTS working.falls"
    $PSQL -c "CREATE TABLE working.falls (
      blue_line_key integer,
      downstream_route_measure double precision,
      watershed_group_code character varying(4),
      falls_name text,
      height_m double precision,
      barrier_ind boolean
    )"
    $PSQL -c "\copy working.falls FROM '$FALLS_CSV' delimiter ',' csv header"
    echo "  Loaded $($PSQL -AtX -c 'SELECT count(*) FROM working.falls') falls"
  else
    echo "WARNING: $FALLS_CSV not found — skipping falls load"
    echo "  Run data-raw/bcfishpass_falls.R to generate it"
  fi

  CROSSINGS_CSV="$EXTDATA_DIR/crossings.csv"
  if [ -f "$CROSSINGS_CSV" ]; then
    echo "Loading crossings from $CROSSINGS_CSV"
    $PSQL -c "DROP TABLE IF EXISTS working.crossings"
    $PSQL -c "CREATE TABLE working.crossings (
      aggregated_crossings_id text,
      crossing_source text,
      barrier_status text,
      crossing_type_code text,
      pscis_status text,
      blue_line_key integer,
      downstream_route_measure double precision,
      watershed_group_code character varying(4),
      gnis_stream_name text,
      stream_order integer
    )"
    $PSQL -c "\copy working.crossings FROM '$CROSSINGS_CSV' delimiter ',' csv header"
    echo "  Loaded $($PSQL -AtX -c 'SELECT count(*) FROM working.crossings') crossings"
  else
    echo "WARNING: $CROSSINGS_CSV not found — skipping crossings load"
    echo "  Run data-raw/bcfishpass_crossings.R to generate it"
  fi

fi

# ---------------------
# Stage 4 (optional): bcfishobs
# ---------------------
# bcfishobs's own process.sh is not called: after loading, it publishes the
# result to upstream's object storage. Its two load steps are repeated here.
# load_supporting_data.sh only loads, so it runs as it is.

# Print a table's row count, and stop if it has none. curl -s hands an error
# page to \copy as data, which can load no rows and still exit 0.
require_rows() {
  local n
  n=$($PSQL -AtX -c "SELECT count(*) FROM $1")
  echo "  $1: $n rows"
  if [ "$n" -eq 0 ]; then
    echo "ERROR: $1 is empty after its load"
    exit 1
  fi
}

if [ "$LOAD_BCFISHOBS" = true ]; then
  echo "--- Stage 4: bcfishobs ---"
  OBS_SOURCE="whse_fish.fiss_fish_obsrvtn_pnt_sp"

  # bcfishobs's first schema file has a view on the source table, so that table
  # comes first, empty, with the catalogue's column types (observation_key is a
  # hash of the columns as text).
  $PSQL -c "CREATE SCHEMA IF NOT EXISTS whse_fish"
  HAS_SOURCE=$($PSQL -AtX -c "SELECT to_regclass('$OBS_SOURCE') IS NOT NULL")
  if [ "$HAS_SOURCE" = f ]; then
    bcdata bc2pg -e -c 1 "$OBS_SOURCE"
  fi

  # Its schema files cannot be run twice. The last one (v0.3.2) adds
  # uq_species_code to a table outside the bcfishobs schema, so with that and
  # the output table both there, the schema is kept. With only some of
  # that there, a run stopped partway, something was dropped by hand, or the
  # schema predates v0.3.2.
  HAS_SCHEMA=$($PSQL -AtX -c "SELECT to_regclass('bcfishobs.observations') IS NOT NULL
    AND EXISTS (SELECT 1 FROM pg_constraint
      WHERE conname = 'uq_species_code'
        AND conrelid = to_regclass('whse_fish.species_cd'))")
  HAS_PART=$($PSQL -AtX -c "SELECT to_regclass('whse_fish.wdic_waterbodies') IS NOT NULL
    OR to_regclass('whse_fish.species_cd') IS NOT NULL
    OR EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'bcfishobs')")
  if [ "$HAS_SCHEMA" = t ]; then
    echo "  bcfishobs schema already in place: keeping it"
  elif [ "$HAS_PART" = t ]; then
    echo "ERROR: the bcfishobs schema is incomplete: it needs both bcfishobs.observations and"
    echo "the constraint uq_species_code on whse_fish.species_cd. An earlier run stopped partway,"
    echo "part of it was dropped, or it predates bcfishobs v0.3.2. If nothing in it is needed,"
    echo "run both of these, then the loader again with --bcfishobs-only:"
    echo "  DROP SCHEMA IF EXISTS bcfishobs CASCADE;"
    echo "  DROP TABLE IF EXISTS whse_fish.wdic_waterbodies, whse_fish.species_cd;"
    exit 1
  else
    for f in $(printf '%s\n' "$BCFISHOBS_DIR"/db/v*.sql | sort -V); do
      echo "  applying $(basename "$f")"
      $PSQL -f "$f"
    done
  fi

  bash "$BCFISHOBS_DIR/load_supporting_data.sh"

  # From here to process.sql: process.sh's load, with its options.
  ogr2ogr -f PostgreSQL \
    "PG:$DATABASE_URL" \
    --config OGR_TRUNCATE=YES \
    -append \
    -preserve_fid \
    -nln "$OBS_SOURCE" \
    --config PG_USE_COPY=YES \
    "/vsicurl/https://nrs.objectstore.gov.bc.ca/bchamp/bcdata/$OBS_SOURCE.parquet" \
    "$OBS_SOURCE"

  # Before process.sql, which empties bcfishobs.observations and refills it
  # from these.
  require_rows "$OBS_SOURCE"
  require_rows whse_fish.species_cd
  require_rows whse_fish.wdic_waterbodies

  $PSQL -f "$BCFISHOBS_DIR/sql/process.sql"
  require_rows bcfishobs.observations
  echo ""
fi

# ---------------------
# Cleanup
# ---------------------
[ -z "${WORK_DIR:-}" ] || rm -rf "$WORK_DIR"

echo "=== Done ==="
echo ""
echo "Connect from R:"
echo '  conn <- DBI::dbConnect(RPostgres::Postgres(),'
echo '    host = "localhost", port = 5432,  # or the FRESH_DB_PORT you started it with'
echo '    dbname = "fwapg", user = "postgres", password = "postgres")'
