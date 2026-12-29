## Checklist read

- index: all headings (R and general sections with their first sentences; infra, shell, spatial and Python by heading).
- code-check-infra.md: in full.
- code-check-python.md: in full.
- code-check-r.md: database driver's value; `data-raw/` loads the source tree; `on.exit()` at top level; `information_schema` lookup; `paste()` zero-length; `as.POSIXct` on a Date; `sprintf("%g")` into SQL; Postgres row order (first part); `nzchar(NA)`; read-back shape; Rscript reads a script as it runs. 131 headings not read.
- code-check-shell.md: failed `git fetch` (first part); shadowed verification command (first part). 77 headings not read.
- code-check-spatial.md: a name is not a key (first part). 102 headings not read.
- code-check.md: the prose of all 14 H3s under Mechanisms; Documentation Staleness. 24 headings not read.

index, diff and changed files read from file

## Clean

No issues found.

What was run, on the local docker fwapg only, with a read-only session or session temp tables:

- All three scripts parse.
- On the local table (older load) `nr_load_guard()` stops, and its message is 584 bytes, under R's 1000-byte truncation.
- On temp tables: the load-record path aggregates two parts; an absent table stops even with the older load asked for; a table with `area_source` passes.
- The comment format the fallback matches (`scenario historical last loaded`) agrees with the installed wet 0.15.0 loader.
- Private-text check on the diff (home paths, host names, local env files, IP addresses): nothing found.

Not run: the two check scripts, as instructed.

## Note (not a finding in the code)

`planning/active/progress.md`, in the Resume block, says to check that the PR body says `Closes #420`. `planning/active/task_plan.md`, "Decided at the gate", records the later answer: the PR relates to #420 and the issue stays open. Follow task_plan.md when writing the PR body.
