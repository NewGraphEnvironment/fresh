## Checklist read

- `code-check-infra.md`: in full
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), "Documentation Staleness", "Test the cold/create path of idempotent code, not just the warm no-op", "An assertion that matches an interpolated value cannot see the claim around it", "Gitleaks pre-commit hook"; 21 headings not read
- `code-check-r.md`: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `function(...)` mock hides arguments the real callee no longer accepts"; 129 headings not read
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Paths"; 75 headings not read
- `code-check-spatial.md`: "Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology", "An ogr2ogr load's column order depends on whether it was the database's first"; 101 headings not read

index, diff and changed files read from file

## Findings

- **[severity: fragile]** docker/README.md:11 (with :98 and :158) — "Quick start" still leads a reader in a second checkout to replace the first checkout's database container, and the new section does not name the command that does it there.
  - The heading's condition, "first time — empty `postgres-data/`", is exactly the state of a new worktree, as the new section itself says ("starts empty"). The pointer to "A second checkout" was added to "Restart after stop" and "Managing data", but not to "Quick start", the first section and the one that condition selects. Its first command is `docker compose up -d db`.
  - The new section (line 98) names `down` and `up`, not `run`. `docker compose run --rm loader` replaces the container too, because `loader` depends on `db` and Compose brings a dependency up to the current settings first. A reader who avoids `up` and `down` can still do it with the loader commands in "Quick start" and "Fish observations".
  - Line 158 says `--bcfishobs-only` works on "the first instance unless this shell holds a second one's exports". From a second checkout that is false: the `run` replaces the first instance's container with one on the second checkout's empty directory, and the loader reaches that.
  - Effect: the database in use goes down and an empty one, on another image, answers on its port. The first data directory is not touched, and `up` from the first checkout brings it back.
  - Evidence, nothing started: `docker compose config --hash db` in this worktree differs from the running container's `com.docker.compose.config-hash` label, for the same project and container name. In Compose v2.15.1's source, `mustRecreate()` returns true when the hash differs, and `startDependencies()`, which `run` calls, creates dependencies with the default recreate policy. Neither `up` nor `run` was tried.
  - Smallest fix: the same pointer under "Quick start", `run` beside `up` in line 98, and "or is in a second checkout" in line 158.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** docker/README.md:110 — "set every export in 'A second instance' first" gives a second checkout the literal names `fresh-2`, `fresh-db-2` and port 5433, the same from every checkout. If the first checkout, or another worktree, already runs a second instance built from that block, the exports address that one: same project and container, but `./postgres-data-2` under the new checkout. It is the collision this section describes, one instance along, and the text gives no hint that the names must be ones not in use.
  - Evidence: `docker compose config` with those exports, in the first checkout and in this worktree, prints the same project, container and port and two different data directories. It bites only where such an instance exists.
  - Smallest fix: say to change the project, container and port if an instance already uses them.
  - **Rule:** none

## Checked, nothing found

- **Merge and `NEWS.md`:** against `origin/main` (a904e9f9, the merge base) the file only gains lines, and all three bullets stand under the development heading. `DESCRIPTION` and `CITATION.cff` are main's.
- **Upgrading callers:** the calls to `frs_break_find()` in fresh and in the local link checkout each give one of `threshold` and `classes`. `frs_break()` has no `classes`. The old view named without `cols` returned its 24 columns and no rows, as `NEWS.md` says. `bcfishobs.observations` named bare fails on its code columns, as before this branch; the vignette says why they are named.
- **Bundle:** the script's observation query on the local fwapg is `identical()` to the bundled `fish_obs` (172 rows). Old against new: coho 27 rows at 8 places, now 21 at 15; every other element is identical.
- **Script header, read against the code, script not run:** roads and observations are looked up separately, so a first database lacking either one works. With `LAYERS_PG*` unset the error names the missing tables and the variables. An older bcfishobs with no `observations` table gets "lacks one of"; every version of that table in bcfishobs's history has `observation_key`, `wscode` and `localcode`.
- **Vignette:** its call matches the script's, and that call ran as written. Not knitted in this round.
- **Tests:** in a copy, `test-frs_break.R` and `test-frs_network.R` pass (7 live tests skipped, no database given). Removing the new check, or moving it after the `DROP TABLE`, each fails the new test and no other.
- **Rest of the README:** the `docker inspect` line prints the first checkout's `docker/` on the running container; `.env` and the override file are ignored by git; `docker compose config` shows the project, container, image and directories.
- **Private text:** added lines searched for home paths, network addresses, tunnel ports, host names and credentials. None found.
