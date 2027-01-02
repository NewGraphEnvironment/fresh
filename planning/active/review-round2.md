# Code check of #444, round 2

## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check-r.md: 25 headings read, 120 not. Read: `on.exit()` at top level; a `data-raw/` script must load the source tree; tests that silently do not run; `skip_if_not()`; `$` partial match; a database driver's value; RPostgres can commit nothing; a value compared as `::text`; `paste()` with a zero-length argument; tests under `R CMD check`; a library call that dispatches on a global option; `stats::aggregate()`; `expect_message()` checks the first condition; `expect_false(identical())`; `tempfile()`; Postgres row order; a CTE used once; `sprintf("%g")`; verify a float-formatting fix in its consumer; `information_schema` lookup; Rscript reads a script as it runs; a `pkg::` call in a test; `expect_message()` returns the condition; `system2(stdout = TRUE)`; a `function(...)` mock
- code-check-shell.md: 0 headings read, 81 not: the diff holds no shell script
- code-check-spatial.md: 4 headings read (the four on FWA measures, edge types, lookup area and watershed codes), 99 not
- code-check.md: the prose of all 14 headings under Mechanisms, and 8 more (long test run, cold/create path, documentation staleness, an assertion that matches an interpolated value, process visibility, secrets in committed files, firewall defaults, credentials); 17 not

index, diff and changed files read from file

## Findings

No defect found in `R/`, the tests or the script. Two false statements in the notes.

- **[severity: fragile]** research/index_usability.md:24 — "Where that is older than the transactions that built the indexes (`pg_index.xmin`), the statement was planned without them" is false for an index that is not marked `indcheckxmin`, and the indexes of the copy never are. Round 1 rewrote this passage; the condition is missing from the new wording. Probed with a writer open throughout: on the updated table the index was marked, xmin 28483 against a `backend_xmin` of 28478, and the plan was a sequential scan; on a copy of that table the index was not marked, xmin 28486 against the same `backend_xmin`, and the plan was an index scan on it. After this change the copy's indexes are the only ones the walk reads, and they are always built seconds before it, so with any older writer open this test says "planned without them" of a walk that has all four. It would name the old cause for the next stall, which is the one case the note is kept for. The sentence holds only for an index whose `indcheckxmin` is true.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** CLAUDE.md:363 — "PostgreSQL leaves an index out of every plan while a writing transaction older than it is open, if the table held rows updated in place when it was built" drops the condition that the old row versions may still be needed by an open transaction. Probed twice on one fixture with 1,200 updates in place and a writer older than the index: where the writer opened before the updates the index was marked and left out; where it opened after the updates had committed and before the index was built, it was not marked and the plan used it. research/index_usability.md:7 has the condition. A fixture built from the CLAUDE.md sentence, with the writer opened just before the index, would not reach the fault and would pass.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found true

- No copy is left, and the caller sees the error that failed, after: a walk that fails in the function's own transaction, in a caller's transaction (rolled back whole or to a savepoint) and in one opened with a plain `BEGIN`; a failure just after the copy is made, where the caller then commits; a statement timeout in the walk; a call made in a transaction already aborted. A caller's healthy transaction that commits leaves none either.
- Sources: a table named without a schema in a schema whose name needs quotes, a name given in upper case, a partitioned table, a materialized view and a table of no rows all work, and the first, third and fourth give the fixture's own distances. A view, a role that does not own the table, and an owner who cannot create in its schema are refused at the index on `table`, before the copy, as before this change.
- NULL in `mad_m3s`, `channel_width` and `waterbody_key` with three measures in one call: no error and no rows, as expected.
- Two sessions on one source at once, 40 calls each: 80 right answers, nothing left.
- The walk on the copy against the walk on the source, on six random networks with bank polygons, connectors and rows of one line that share a measure, at two distances: 2,558 rows, equal in every column, the distances to the bit.
- Mutations in a worktree: walking the source, leaving out the two-column index, registering the rollback last and a temp copy always each turn a named test red. Leaving out the two GiST indexes, the index on `blue_line_key` or the `ANALYZE` of the copy leaves `test-frs_near_river.R` green, so the tests guard the check of the row above and not the join.
- The downstream package's reader of a timed-out statement still finds the walk's SQL: it is the `statement` argument of `DBI::dbExecute()`, as before.
- The medians 2.33, 2.22, 1.85, 0.98 and 1.00 s, the seven cases, the 15,985 segments, the dead rows and the index transaction numbers match `rehearsal/` and `findings.md`.
- Private text: searched the added lines for host names, addresses, ports, home paths, credentials, private repository references and e-mail addresses. Found the documented local defaults only.
