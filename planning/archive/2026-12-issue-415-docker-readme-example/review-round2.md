## Checklist read

- code-check-infra.md: in full.
- code-check-python.md: in full.
- code-check-r.md: read "`R CMD build` ships every top-level directory not in `.Rbuildignore`"; the other headings not read.
- code-check-shell.md: none of its headings read (the diff adds no shell of its own; the Resume block is out of scope).
- code-check-spatial.md: none of its headings read (no spatial code or QGIS project file in the diff).
- code-check.md: the prose of every H3 under "Mechanisms"; "Documentation Staleness", "Secrets in Committed Files", "Credentials"; the other headings outside "Mechanisms" not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** docker/README.md:88 — the block hardcodes `port = 5432` and does not say to change it, and it now writes. A reader running a second instance on another port who pastes it writes into the first instance. There `frs_habitat()` drops and rebuilds `working.streams_adms` and replaces the ADMS rows of `working.streams_adms_habitat`, including ones made earlier with other break sources or an `aoi`. The second instance stays untouched, and the run looks like it succeeded on it. "A second instance" (line 159) warns that other sections' literal `fresh-db` and `postgres-data` name the first instance, but says nothing about the port. The old block could not do this, because it stopped before writing. `docker/load.sh:268` prints the same connect call with `# or the FRESH_DB_PORT you started it with`; the README block needs that comment or a sentence like it.
  - **Rule:** none

- **[severity: fragile]** planning/active/task_plan.md (the bullet starting "The check run installs the branch into a scratch library", which an earlier round already changed) — "`fresh` 0.67.0 stops `link` v0.115.0 and earlier (NEWS 0.67.0)" is not what the cited source says. NEWS 0.67.0 says "Breaking for link v0.56.0 to v0.115.0". The older `link` tags spot-checked (v0.55.0, v0.40.0, v0.20.0) name none of the functions this release removed. The sentence is not needed for the decision in that bullet, so it can be dropped or given the NEWS range.
  - **Rule:** none

## Checked and found true

- Schema list: each listed schema is created by fwapg's `db/schema.sql` (both refs), `docker/load.sh` or bcfishobs's `db/`. The builds made by the earlier loader, which ran fwapg's `db/create.sh`, create the same fwapg schemas and `working`.
- "A list without `working` means the load did not finish": both fwapg `load.sh` refs run under `set -e`, and `working` is created after them.
- QGIS paragraph: each table it names from a loader stage has a geometry column on the local database (read-only query).
- "A second run for the same group replaces them": the streams table is dropped and rebuilt, and a whole-group job deletes the group's habitat rows before inserting.
- The example leaves `working.falls` and `working.crossings` as they were. The other tables it drops are named `streams_adms_*` or `barriers_adms_gradient`.
- ADMS has 7 bundled falls, all `barrier_ind` TRUE.
- The code block was not run (it writes to a database), so the run figures in `progress.md` were not re-measured.
- Private text: searched the added lines for home paths, host names and private repository names; none found.
