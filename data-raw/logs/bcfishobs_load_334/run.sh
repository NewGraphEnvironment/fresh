#!/usr/bin/env bash
# Loader run for #334 into the second instance (instance.sh, beside this file).
#   run.sh <label> [loader flag]
#   run.sh full --bcfishobs         stages 1-4, on an empty data directory
#   run.sh again --bcfishobs-only   stage 4, on the loaded instance
# Writes beside itself, named by the label: <label>_stamp.txt, <label>.log,
# <label>_disk.tsv and, last, <label>.done holding the loader's exit status.
# Adapted from docker_rebuild_324/run.sh.
set -uo pipefail
LABEL="${1:?label for this run}"; shift
FLAG="${1:-}"
L=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$L/../../.." && pwd)
OUT="$L/$LABEL"
FLOOR_G=${FLOOR_G:-30}
finish() { echo "$1" > "$OUT.done"; exit "$1"; }

rm -f "$OUT.done"
{
  echo "launched: $(date -u +%FT%TZ)"
  echo "flag: ${FLAG:-none}"
  echo "fresh: $(git -C "$REPO" rev-parse HEAD)"
  echo "fwapg: $(git -C "${FWAPG_DIR:-$REPO/../fwapg-357}" rev-parse HEAD)"
  echo "bcfishobs: $(git -C "${BCFISHOBS_DIR:-$REPO/../bcfishobs}" rev-parse HEAD)"
} > "${OUT}_stamp.txt"
: > "$OUT.log"

if [ "$FLAG" != --bcfishobs-only ] && [ -e "$REPO/docker/postgres-data-357" ]; then
  echo "docker/postgres-data-357 exists: not an empty data directory" >> "$OUT.log"
  finish 90
fi
bash "$L/instance.sh" up >> "$OUT.log" 2>&1 || finish 91
echo "db: $(docker exec fresh-db-357 psql -U postgres -d fwapg -AtXc 'select postgis_full_version()')" >> "${OUT}_stamp.txt"

# Disk watchdog: stop the loader if the disk falls below FLOOR_G GB free.
(
  while :; do
    a=$(df -Pk "$REPO" | awk 'NR == 2 {print int($4 / 1048576)}')
    printf '%s\tavail_G=%s\n' "$(date -u +%FT%TZ)" "$a" >> "${OUT}_disk.tsv"
    if [ "$a" -lt "$FLOOR_G" ]; then
      echo "WATCHDOG: ${a} GB free < ${FLOOR_G}; stopping the loader" >> "$OUT.log"
      docker stop fresh-loader-357 >/dev/null 2>&1
      exit 0
    fi
    sleep 120
  done
) &
WD=$!
trap 'kill "$WD" 2>/dev/null' EXIT

bash "$L/instance.sh" load "$@" >> "$OUT.log" 2>&1
rc=$?
echo "finished: $(date -u +%FT%TZ)" >> "${OUT}_stamp.txt"
finish "$rc"
