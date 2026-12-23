#!/usr/bin/env bash
# The second docker/ instance for #357: the only place this move calls
# `docker compose`. A bare call in docker/ addresses the first instance
# (project `docker`, container `fresh-db`), so every setting docker/README.md's
# "A second instance" exports is set here, by absolute path.
#
#   instance.sh up            start the db and wait until it is healthy
#   instance.sh load [flag]   run the loader, passing its flag on
#   instance.sh down          stop and remove the container; the data stays
#
# FWAPG_DIR and BCFISHOBS_DIR may be given; they default to the checkouts
# beside this repo (fwapg-357 is a worktree of fwapg at the commit in full_stamp.txt).
#
# Each call notes the first instance's container id and start time in
# first_instance.tsv, before and after, and fails if they ever differ.
set -euo pipefail
L=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$L/../../.." && pwd)
FWAPG_DIR=$(cd "${FWAPG_DIR:-$REPO/../fwapg-357}" && pwd)
BCFISHOBS_DIR=$(cd "${BCFISHOBS_DIR:-$REPO/../bcfishobs}" && pwd)
export FWAPG_DIR BCFISHOBS_DIR
export COMPOSE_PROJECT_NAME=fresh-357
export COMPOSE_FILE="$REPO/docker/docker-compose.yml:$REPO/data-raw/logs/docker_rebuild_324/second.yml"
export FRESH_DB_IMAGE=imresamu/postgis:17-3.6.1-trixie
export FRESH_DB_CONTAINER=fresh-db-357 FRESH_LOADER_CONTAINER=fresh-loader-357
export FRESH_DB_PORT=5433 FRESH_DB_DATA="$REPO/docker/postgres-data-357"

# What compose resolved, not what was exported: refuse unless it is all ours.
got=$(docker compose config --format json | jq -r '[.name,
  .services.db.container_name, (.services.db.ports | map(.published) | join(",")),
  (.services.db.volumes | map(.source) | join(",")), .services.db.image] | join(" ")')
want="fresh-357 fresh-db-357 5433 $FRESH_DB_DATA $FRESH_DB_IMAGE"
if [ "$got" != "$want" ]; then
  printf 'refusing: compose resolves to\n  %s\nand not\n  %s\n' "$got" "$want" >&2
  exit 64
fi

first_instance() {
  local now
  now=$(docker inspect fresh-db --format '{{.Id}} {{.State.StartedAt}}')
  printf '%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$1" "$now" >> "$L/first_instance.tsv"
  if [ "$(cut -f3 "$L/first_instance.tsv" | sort -u | wc -l)" -ne 1 ]; then
    echo "the first instance's container changed: see first_instance.tsv" >&2
    return 65
  fi
}

mode="${1:-}"
[ $# -gt 0 ] && shift
rc=0
first_instance "before $mode $*"
case "$mode" in
  up)   docker compose up -d --wait db || rc=$? ;;
  load) docker compose run --rm --name fresh-loader-357 loader "$@" || rc=$? ;;
  down) docker compose down || rc=$? ;;
  *)    echo "usage: instance.sh up | load [flag] | down" >&2; rc=2 ;;
esac
first_instance "after $mode $* rc=$rc"
exit "$rc"
