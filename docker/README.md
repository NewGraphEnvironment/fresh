# Local fwapg (Docker)

Local PostGIS instance with BC Freshwater Atlas data for running the fresh habitat pipeline without the remote DB. Everything runs in containers — no need for local ogr2ogr, psql, or bcdata.

## Prerequisites

- Docker Desktop
- Local clone of [smnorris/fwapg](https://github.com/smnorris/fwapg) (default: `../../fwapg` sibling directory)
- Optional: local clone of [smnorris/bcfishobs](https://github.com/smnorris/bcfishobs) for fish observation queries

## Quick start (first time — empty `postgres-data/`)

(In a git worktree or a second clone of fresh, `postgres-data/` is empty even when a database is already running. Read "A second checkout" first: these commands would replace that database's container.)

```bash
cd docker

# Start PostGIS
docker compose up -d db

# Load fwapg data + falls (runs in loader container)
# First run builds the loader image (~5 min), data load takes a while (~hours)
docker compose run --rm loader

# Optional: then add fish observations
docker compose run --rm loader --bcfishobs-only
```

`loader --bcfishobs` does both in one run, on an empty database. A database the loader has already filled takes `--bcfishobs-only`: stages 1-3 cannot run on it twice, because fwapg's `schema.sql` creates its schemas outright.

## Restart after stop (data already loaded)

(A second instance: see "A second instance"; the `fresh-db` below is the first. In a git worktree or a second clone of fresh, read "A second checkout" before running `docker compose`.)

If `postgres-data/` is already populated from a previous run, **don't re-run the loader** — just start the DB:

```bash
cd docker
docker compose up -d db

# Wait a few seconds, then verify
docker exec fresh-db pg_isready -U postgres -d fwapg
docker exec fresh-db psql -U postgres -d fwapg -c "\dn"
```

The schema list should include `whse_basemapping`, `fwapg`, `psf`, `usgs`, `hydrosheds`, `postgisftw` and `working`, and, once the fish observations are loaded, `bcfishobs` and `whse_fish`. The loader makes `working` only after the data load, so a list without it means that load did not finish. If you only see `public` and the postgis system schemas, the loader hasn't been run — go back to "Quick start" above.

## Connect from QGIS

Data Source Manager → PostgreSQL → **New**:

| Field | Value |
|---|---|
| Name | `fresh-local` (or anything) |
| Host | `localhost` |
| Port | `5432` |
| Database | `fwapg` |
| Username | `postgres` |
| Password | `postgres` |
| SSL mode | `disable` |

Test Connection → Save. The spatial tables appear under the connection in the Browser panel: the Freshwater Atlas layers (`whse_basemapping.fwa_*`); once the fish observations are loaded, `bcfishobs.observations` and their source, `whse_fish.fiss_fish_obsrvtn_pnt_sp`; and after the example under "Connect from R", `working.streams_adms`.

## Directory layout

Default layout assumes sibling repos under a common parent:

```
repo/
  fresh/          # this package
  fwapg/          # smnorris/fwapg
  bcfishobs/      # smnorris/bcfishobs (optional)
```

Override with env vars if your layout differs (in a second checkout beside a running database, read "A second checkout" first):

```bash
FWAPG_DIR=/path/to/fwapg docker compose run --rm loader
```

## Connect from R

```r
library(fresh)

conn <- DBI::dbConnect(
  RPostgres::Postgres(),
  host = "localhost", port = 5432,  # or the FRESH_DB_PORT you started it with
  dbname = "fwapg", user = "postgres", password = "postgres"
)

# Run the habitat pipeline on one watershed group. The falls the loader put in
# working.falls block access
frs_habitat(conn, "ADMS",
  break_sources = list(list(table = "working.falls", label = "blocked")))

DBI::dbDisconnect(conn)
```

The call names no output table, so the results stay in the `working` schema: the stream segments, with their geometry, in `working.streams_adms`, and one row per segment and species in `working.streams_adms_habitat`. A second run for the same group replaces them.

## Ports

The database is published on port 5432 of 127.0.0.1, so only the machine it runs on can reach it. `FRESH_DB_PORT` names another port (see "A second instance"), as a bare number, and `FRESH_DB_BIND` another address. `FRESH_DB_BIND=0.0.0.0` opens it to the network, on every IPv4 interface and, with Docker Desktop for Mac, over IPv6 too. Set either in the shell or in `docker/.env` (gitignored). Docker Engine older than 28.0.0 also lets other hosts on the same network segment reach a port published to 127.0.0.1 ([Docker's port publishing page](https://docs.docker.com/engine/network/port-publishing/)).

**Change the login before opening the port.** `postgres` / `postgres` is written in `docker-compose.yml`, which is public. `POSTGRES_PASSWORD` is read only when the data directory is empty, so change an existing database's with `ALTER ROLE postgres PASSWORD '...'`, and give the loader's `PGPASSWORD` and `DATABASE_URL` the same value (the loader prints `DATABASE_URL`, password included). Use letters and digits: Compose reads a `$` in an override's value, and `@`, `/` or `%` break `DATABASE_URL`. Put the new values in `docker/docker-compose.override.yml` (gitignored), as `environment:` for both `db` and `loader`, never in the tracked file. A second instance whose `COMPOSE_FILE` leaves that file out takes them in one of the files it names.

**Do not add a `ports:` entry in an override file, and remove one that is there.** Use the two variables. `docker compose config` shows the port entries a command would use.

**A container that already exists keeps the port it was created with.** A database made before this file bound the port to 127.0.0.1 is published as it was until its container is recreated, on every interface unless `FRESH_DB_PORT` held an address; starting the old container does not change that. From the checkout that started it (see "A second checkout"), with nothing running on it:

1. Bring the checkout up to date.
2. If `FRESH_DB_PORT` holds an address (`127.0.0.1:5432`), in `docker/.env` or the shell, cut it to the port number (`5432`). Compose refuses the file until you do. Keep this order: under the old file a bare port is published on every interface.
3. Run `docker compose config` and read the `db` service's `ports:`, `image:` and volume `source:`. There must be one port entry, on 127.0.0.1 (or the address in `FRESH_DB_BIND`), publishing the port your clients use; remove the `ports:` from an override file that adds or changes one. The other two must match the container you have, which these print:

   ```bash
   docker inspect -f '{{.Config.Image}}' fresh-db
   docker inspect -f '{{range .Mounts}}{{.Source}}{{end}}' fresh-db
   ```

   With no `FRESH_DB_IMAGE` set, the image is this file's default, so a database built on an older one would be moved to it. If the image differs, set `FRESH_DB_IMAGE` as "Image" says before going on. If the directory differs, you are in the wrong checkout or `FRESH_DB_DATA` is missing.
4. Run `docker compose up -d db`, which recreates the container on what step 3 showed. `run --rm loader` would recreate it too.

These steps act on one instance. For each other one (`docker ps -a` lists the containers), repeat them with that instance's exports set (see "A second instance") and its container name in place of `fresh-db`, or remove it.

Anyone who connected from another machine then needs `FRESH_DB_BIND`, after the login is changed.

## A second checkout

Every checkout of fresh, a git worktree or a second clone, gives Compose the same project name (`docker`, after this directory) and the same container name (`fresh-db`). So a bare `docker compose` command typed in a second checkout acts on the database the first one started: `down` stops and removes its container, and `up`, or `run --rm loader`, which starts the database first, can replace that container with one made from the second checkout's settings. The first data directory is not touched, but an empty database answers in its place. The settings differ, and nothing says so:

- there is no `docker/.env` or `docker-compose.override.yml` in a new checkout (both are gitignored), so the image is this file's default, whatever image the first checkout names;
- `./postgres-data` is the second checkout's own, and starts empty;
- the fwapg and bcfishobs clones are looked for beside the second checkout.

To work on the database that is already there, run Compose from the checkout that started it. This prints that checkout's `docker/` directory:

```bash
docker inspect -f '{{ index .Config.Labels "com.docker.compose.project.working_dir" }}' fresh-db
```

To start another database from the second checkout, set every export in "A second instance" first. `COMPOSE_PROJECT_NAME` alone is not enough: the container name and the port are still the first database's. The names, port and data directory in that section are examples, the same in every checkout, so if an instance already uses them (`docker ps -a` lists the containers), choose others. Two databases must never share a data directory: it can corrupt the data.

`docker compose config` prints the project, container, image and directories a command would use, and starts nothing.

## A second instance

To build or try a database beside the one you use (a new image, a rebuild from current fwapg), give the second its own compose project, container name, port and data directory, and name its image. The defaults are the first instance's. Exported, `COMPOSE_PROJECT_NAME` and `COMPOSE_FILE` keep every later `docker compose` in that shell on the second and its files (without the project name, the project is named after this directory and addresses the first; with no files named, Compose also merges a `docker-compose.override.yml` here, which on a host that keeps one can name the first instance's volume; and a command given fewer files than the `up` recreates the db from them). `FRESH_DB_IMAGE` and `FRESH_DB_BIND` are exported because a `docker/.env` holding the first instance on an older image, or open to the network, is read by every project in this directory, and only an exported variable outranks it:

```bash
cd docker
export COMPOSE_PROJECT_NAME=fresh-2 COMPOSE_FILE=docker-compose.yml:/path/to/second.yml \
  FRESH_DB_IMAGE=imresamu/postgis:17-3.6.1-trixie FRESH_DB_CONTAINER=fresh-db-2 \
  FRESH_DB_BIND=127.0.0.1 FRESH_DB_PORT=5433 FRESH_DB_DATA=./postgres-data-2 FWAPG_DIR=/path/to/fwapg
docker compose up -d --wait db
docker compose run --rm --name fresh-loader-2 loader
```

`docker compose run` ignores `container_name`, hence `--name` (`FRESH_LOADER_CONTAINER` applies only under `up`). Every other section of this file assumes a shell without these exports: its literal `fresh-db` and `postgres-data` name the first instance. Stop and remove the second, then leave its settings, with

```bash
docker compose down
rm -rf postgres-data-2
unset COMPOSE_PROJECT_NAME COMPOSE_FILE FRESH_DB_IMAGE FRESH_DB_CONTAINER FRESH_DB_BIND FRESH_DB_PORT FRESH_DB_DATA FWAPG_DIR
```

Point `FWAPG_DIR` at an fwapg checkout that is current, by absolute path. Both instances share the machine's memory, so size the second with a `command:` override, the `second.yml` in `COMPOSE_FILE` (see `tuning.md`; `data-raw/logs/docker_rebuild_324/second.yml` is the one #324's load used, sized for the loader alone, one session). To run on the base file's memory, set `COMPOSE_FILE=docker-compose.yml`, never leave it unset. `postgres-data*/` is gitignored.

## Image

`imresamu/postgis:17-3.6.1-trixie`: PostgreSQL 17, PostGIS 3.6, GEOS 3.13. Up to 2026-11 it was `17-3.5-bullseye` (PostGIS 3.5.2, GEOS 3.9.0), whose GEOS returns an empty intersection for an exactly vertical line lying wholly inside a box and, on arm64, simplifies a polygon differently from one call to the next (`data-raw/logs/docker_rebuild_324/image_probe.txt`). Upstream fwapg's own db image is still PostGIS 3.5.2 / GEOS 3.9.0 (`postgis/postgis:16-3.5`, amd64).

A database built on the old image is not moved by changing this file alone: `up` over its data directory would start it on the new image, with a new glibc collation version (text indexes need a `REINDEX`) and a PostGIS library one minor version ahead of its catalog (`ALTER EXTENSION postgis UPDATE`). Every machine holding a data directory built on the old image keeps it there with `FRESH_DB_IMAGE=imresamu/postgis:17-3.5-bullseye` in `docker/.env` (gitignored), written before it next runs `up` on this file (not `image:` in an override, which an exported `FRESH_DB_IMAGE` cannot outrank), until it is moved deliberately (#335).

## What's loaded

| Stage | Source | Contents |
|-------|--------|----------|
| 1 | fwapg `db/schema.sql`, then `db/migrate.sh` | Extensions (PostGIS, ltree), schemas, tables, SQL functions; the database `search_path` (`public,whse_basemapping,usgs,hydrosheds`), which `schema.sql` does not carry; then every migration in `db/migrations/` (function fixes made since the snapshot), recorded in `fwapg.db_version` |
| 2 | fwapg `load.sh` | Stream networks, lakes, wetlands, watersheds, channel width, discharge, precip lookups |
| 3 | `inst/extdata/falls.csv` | 3,294 barrier falls → `working.falls` table |
| 4 | bcfishobs (optional: `--bcfishobs`, `--bcfishobs-only`) | BC's fish observations → `whse_fish.fiss_fish_obsrvtn_pnt_sp`, its two lookups (`whse_fish.wdic_waterbodies`, `whse_fish.species_cd`), and the observations placed on the stream network → `bcfishobs.observations` |

### Fish observations

Read `bcfishobs.observations`. bcfishobs also creates `fiss_fish_obsrvtn_events`, `fiss_fish_obsrvtn_events_vw` and `fiss_fish_obsrvtn_unmatched`, which it no longer fills, so they stay empty.

Stage 4 repeats the two load steps of bcfishobs's `process.sh` and never calls it, because that script goes on to publish the result to its own object storage.

Running `--bcfishobs-only` again replaces what is there: it empties and reloads the source table, the two lookups and `bcfishobs.observations`, in whichever database it reaches, which, from the checkout that started the first instance, is that one unless this shell holds a second one's exports (from another checkout, see "A second checkout"). The source is refreshed upstream, so observations come and go. Some also move when the source has not changed: where two stream segments are equally near a point, bcfishobs keeps either one. Between two runs on one source (2026-12-22), 0.6% of 375,958 observations changed place, some by more than a kilometre, and six were in one run only. A run that fails partway leaves the old observations beside source and lookup tables that are newer, or empty, until a run finishes. The stage prints the row counts of the three input tables before matching and of `bcfishobs.observations` at the end, and exits non-zero if any is 0.

## Managing data

In a shell holding a second instance's exports, use that section's commands instead: here `rm -rf postgres-data` deletes the first instance's data. In a second checkout, `docker compose down` removes the first checkout's container ("A second checkout").

```bash
# Stop container (data persists in postgres-data/)
docker compose down

# Stop and delete all data
docker compose down -v
rm -rf postgres-data

# Rebuild loader image after Dockerfile changes
docker compose build loader
```

## Updating falls data

Falls are shipped as `inst/extdata/falls.csv`, sourced from `bcfishpass.falls_vw` on the remote DB. To refresh:

```r
source("data-raw/bcfishpass_falls.R")
```

Requires a connection to a database holding `bcfishpass`. Commit the updated CSV.

## Container details

The loader image (`docker/Dockerfile`) includes:

- GDAL 3.12 (`ogr2ogr` for loading spatial data from BC object storage)
- PostgreSQL client 17 (`psql` for SQL execution)
- bcdata (Python, for BC Data Catalogue downloads)
- AWS CLI (for S3 cached lookups)

Same toolchain as fwapg and bcfishpass, portable across machines.
