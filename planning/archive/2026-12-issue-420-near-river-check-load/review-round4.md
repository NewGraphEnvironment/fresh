## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all H3s under Mechanisms (table rows skipped), plus "Do not write to an artifact a human is testing on", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Credentials". The rest of its 39 H3s not read.
- `code-check-r.md` (142 H3s): "on.exit()", "R CMD build ships every top-level directory", "as.POSIXct on a Date", "identical() on two reader results", "vapply(..., USE.NAMES = FALSE)", "[[ on a named atomic vector", "system2(stdout = TRUE)", "c(name = x)", "$ on a list partial-matches", "A database driver's value", "nzchar(NA)", "Postgres row order", "information_schema lookup", "A value compared as ::text", "paste() with a zero-length argument", "sprintf(\"%g\")", "Rscript reads a script", "A data-raw/ script must load the source tree". The other 124 not read.
- `code-check-shell.md` (79 H3s): "Paths". The other 78 not read.
- `code-check-spatial.md` (103 H3s): "A name is not a key", "FWA main flow is not edge type 1000 alone". The other 101 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/near_river_load.R:43` (the refusal message, changed in round 1). The remedy says "Reload it before running this check" and names no precondition. wet will not load the new build into a table without `area_source`, so reloading means dropping the table. The issue's comment, quoted in `planning/active/findings.md`, says the old annual pick must be copied aside first, because the old flow is gone after the drop and link's task still needs it. Someone who follows the message on such a database loses that flow. The plan keeps the reload out of this work for that reason, but the message does not carry the condition. Either say to copy the annual pick aside before dropping, or say the reload is a separate task (drop the imperative).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/task_plan.md:4` (a different sentence from the one round 2 changed). "wet changed that flow on 20,497 segments in its build of 2026-12-27" is not what the build did. 20,497 is the number of adjusted segments whose default is the balance. This branch's own `findings.md` (round 3 section) records that the build changed the default flow on 20,186 of them, and wet's `research/discharge_publish.md` says the same. The round 3 fix reached the message and the header but not this copy, and the file will be archived into a public repo.
  - **Rule:** code-check.md "Documentation Staleness"

## The mechanism, and every place it reaches

**Mechanism:** the issue's sentence gives a count for one population (adjusted segments where the balance is the default). It was copied into new sentences with a different subject ("what the build changed", "what an older load differs by") without re-deriving what it counts. The general form is a claim whose subject is wider than what the code or the run established.

| Place | Claim | Verdict |
|---|---|---|
| `task_plan.md:4` | build changed flow on 20,497 segments | wrong (finding above) |
| `task_plan.md:107` | new stamp matches October's "line for line apart from date, version, walk times and the added load lines" | overstated: October's stamp also has the reference-walk and class-table lines, which this run did not produce. `findings.md` states this correctly |
| `near_river_load.R:3-4` | build of 2026-12-27 changed "the annual pick" on some segments | holds if "pick" means the value, as the two scripts use it. wet uses "pick" for the source choice and records that none moved, so "annual flow" would be unambiguous |
| `near_river_load.R:43-44` and the stamp's `area_source: absent (...)` | no column means a load from before that build, whose annual flow is not that build's | holds: wet's loader takes a new table's columns from the parts, and no count is given |
| `near_river_load.R:103-107` | a comment lacking "scenario historical last loaded" "does not name historical" | holds for wet's comment format (checked against the installed loader); only a hand-written comment could make it false |
| stamp `built_earliest` / `built_latest` / `wet_commit` / `loaded_at_latest` | describe the monthly historical load | holds: a load replaces all of a scenario's rows in one transaction |
| `near_river_check.R:81-82`, `near_river_measure_check.R:49-50` | a reload during the run cannot change what the stamp names | holds for the `load_` lines. It does not say the walks read that load if a reload commits between the stamp read and the `UPDATE`. `wet_rows` (measure check, line 142, older code) is still read at the end of the run |
| check-script headers | a table from before that build has no `area_source` and stops the script before it writes anything | holds |
| `near_river_check.R`, comment before `DROP TABLE` | a second walk would hold every segment within 1 km twice | holds (4,236 = 2 x 2,118) |
| `findings.md` "Code-check round 3" and "Verification runs" | 20,186; 2,118 and 22,523; walk times | consistent with wet's research file and October's stamp |
| `findings.md` "Read at the build" | local comment names the 2026-10-24 build, no `wet_load` | confirmed by a read-only probe of the local database |

`findings.md` "Issue context" is a quotation and is not counted. No private text found (searched for home paths, host names, ports and private repository names in the three scripts and the four planning files in the diff).
