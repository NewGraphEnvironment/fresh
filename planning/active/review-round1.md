## Checklist read

- code-check-infra.md: in full.
- code-check-python.md: in full.
- code-check-r.md: read "`R CMD build` ships every top-level directory not in `.Rbuildignore`"; about 138 other headings not read.
- code-check-shell.md: none of its 78 headings read (the diff adds no shell of its own; the Resume block is out of scope).
- code-check-spatial.md: none of its 103 headings read (no spatial code or QGIS project file in the diff).
- code-check.md: the prose of every H3 under "Mechanisms"; "Documentation Staleness", "Secrets in Committed Files", "Credentials"; the other headings outside "Mechanisms" not read.

index, diff and changed files read from file

## Findings

- **[severity: security]** planning/active/task_plan.md:16 — private text: the state of a local machine's installed software, in a file committed to a public repo.
  - **Rule:** none

`docker/README.md`: no issues found.

## What was checked

- Schema list against `db/schema.sql`, `db/migrate.sh`, `db/migrations` and the load scripts on fwapg `upstream/main` and `origin/newgraph`, `docker/load.sh`, and bcfishobs `upstream/main` `db/`. Every listed schema is created by one of them. Both `load.sh` layers stop on error before `working` is created, so "a list without it means that load did not finish" holds.
- QGIS paragraph against the geometry columns in `db/schema.sql`, the bcfishobs DDL and the local database. Every table it names is spatial.
- Code block against `R/frs_habitat.R`: the arguments exist, `params = NULL` uses the bundled CSVs, the column names of `working.falls` match the break source defaults, and every row of `falls.csv` has `barrier_ind` true.
- Result tables and replacement: `streams_adms` is dropped and rebuilt (`R/frs_network_segment.R`), and the bundled rules ask for no `near_river` table.
- The code block was not run here (it writes to a database). The run figures in `progress.md` were not re-measured.
- Private text: searched the diff for home paths, host names and private repository names; none found beyond the finding above.
