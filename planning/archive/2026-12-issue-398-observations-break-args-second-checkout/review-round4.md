## Checklist read

- `code-check-infra.md`: in full
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows and evidence blocks skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "A preview flag is only safe if it previews", "Test the cold/create path of idempotent code, not just the warm no-op"; 21 headings not read
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `function(...)` mock hides arguments the real callee no longer accepts", "`expect_false(identical(x, y))` cannot fail when the two are different types", "Tests that silently do not run"; 132 headings not read
- `code-check-shell.md`: "Paths"; 76 headings not read
- `code-check-spatial.md`: index lines only; 103 headings not read

index, diff and changed files read from file

## Findings

- **[severity: fragile]** docker/README.md:112 — the sentence round 3 added ("The names and port in that section are examples ... choose others") lists what to change and leaves out the data directory, the one setting where a clash can destroy data. This is in a passage round 3 already changed.
  - When it bites: a checkout that already runs an instance built from the "A second instance" block, whose reader starts one more. Following the sentence as written, they change the project, container and port and keep `FRESH_DB_DATA=./postgres-data-2`. Both instances then use one directory. From a checkout with no such instance, `./postgres-data-2` is its own and nothing clashes.
  - Effect: two PostgreSQL servers on one data directory, which can corrupt it. PostgreSQL's own lock is not expected to stop the second. The teardown block's `rm -rf postgres-data-2` would also delete the other instance's data.
  - Evidence, nothing started: `docker compose config` in this worktree, with project, container and port set for a second and then a third instance and the block's `FRESH_DB_DATA`, prints the same `postgres-data-2` source for both. In the running container the server is PID 1 and the IPC namespace is private. PostgreSQL 17's `CreateLockFile()` skips the live-process check when the PID in `postmaster.pid` equals its own, and its other check looks for a shared memory segment, which a private IPC namespace hides. Two servers on one directory were not tried.
  - Smallest fix: "The names, port and data directory in that section are examples ...".
  - **Rule:** none

- **[severity: fragile]** docker/tuning.md:74-83 — "Applying changes" says to run `docker compose down`, then `docker compose up -d db`, and that "Data persists in `postgres-data/` — no reload needed". From a second checkout that is false, and the file has no pointer to "A second checkout". The file is not in this diff.
  - Why a reader gets there: the section is about editing `docker-compose.yml`, and a worktree is where such an edit is made on a branch.
  - Effect: `down` removes the first checkout's container, and `up` starts one on the second checkout's empty `postgres-data/`. The first data directory is not touched, and `up` from the first checkout brings the database back.
  - Evidence: same project and container name, different data directory, in `docker compose config` here against the running container's labels. The commands were not run.
  - Smallest fix: one line there pointing to "A second checkout" in the README.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## The mechanism, and each place it reaches

The mechanism: each section is written for one checkout, one shell and one instance, but its commands resolve against three things the text does not state. Those are the directory they run in (relative paths, `.env`, override file), the shell's exports, and names shared by the whole machine (project, container, port).

| Place | From a second checkout |
|---|---|
| README, "Quick start" | covered by a pointer (round 3) |
| README, "Restart after stop" | covered by a pointer |
| README, "Connect from QGIS", "Connect from R", "Ports" | true: they reach whatever answers on the port |
| README, "Directory layout", its `run --rm loader` line | no pointer beside it; covered by "A second checkout", which names `run --rm loader` |
| README, "A second checkout" | true, except the first finding |
| README, "A second instance" | true with every export set. "`postgres-data` name the first instance" is not true there, since that directory is the second checkout's own, but nothing in the section acts on it |
| README, "Image" | covered: "A second checkout" says a new checkout has no `.env` |
| README, "Fish observations" | covered by a pointer (round 3) |
| README, "Managing data" | `down` covered by a pointer; `rm -rf postgres-data` there removes only the second checkout's own directory |
| `docker-compose.yml` header | covered by a pointer. Its one-command example of a second instance keeps the database apart, with the same literal names as the README block |
| `tuning.md`, "Verifying settings" | true: it reads the running container |
| `tuning.md`, "Applying changes" | wrong, no pointer: the second finding |
| `load.sh`, usage comments | "into a loaded database" is wrong there, no pointer. Not reported: the commands are the compose header's, which has the pointer |
| Root `README.md`, "Prerequisites" (outside the list asked for) | no pointer beside its two commands, but it sends the reader to `docker/README.md` |

## Checked, nothing else found

- **Round 3's sentences, against Compose v2.15.1's source (the installed version), nothing started:**
  - `run` creates the other services first with the default recreate policy, and a changed config hash forces a recreate. This worktree's hash for `db` differs from the running container's label.
  - On a recreate, the new container's data directory comes from the second checkout's file, not from the old container. So "the first data directory is not touched, but an empty database answers in its place" holds for `up` and `run`.
  - `down` finds containers by project name, so it removes the first checkout's.
  - `COMPOSE_PROJECT_NAME` alone leaves `fresh-db` and 5432 in `docker compose config`, as line 112 says.
  - `docker compose config` prints the project, container, image and directories. The `docker inspect` line prints the first checkout's `docker/` directory.
- **`frs_break_find()`:** the refusal comes before the `DROP TABLE`. `frs_break()` passes `threshold` only. The help, `man/` and `NEWS.md` agree with the code.
- **Observations:** on the local fwapg, `bcfishobs.observations` holds 375,962 rows with a unique `observation_key` and every column the examples, script and vignette name; the old view holds 0. The bundle has 172 observations, 21 of them coho, at 15 places, as `NEWS.md` says.
- **`NEWS.md`:** it only gains lines against `origin/main`, under the development heading.
- **Not rerun:** the tests, the data script and the vignette. Round 3's commit changed only `docker/README.md` and its own review file.
- **Private text:** added lines searched for home paths, network addresses, tunnel ports, host names and credentials. None found.
