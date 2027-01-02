# Code check of #444, round 1

## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check-r.md: 26 headings read, 119 not. Read: `$` partial match; `paste()` with a zero-length argument; `on.exit()` at top level; a `data-raw/` script must load the source tree; tests that silently do not run; `skip_if_not()`; `R CMD build` ships every top-level directory; a database driver's value; RPostgres can commit nothing; a library call that dispatches on a global option; `stats::aggregate()`; `expect_message()` checks the first condition; `expect_message()` returns the condition; `expect_message(regexp = "...$")`; tests under `R CMD check`; `expect_false(identical())`; `tempfile()`; Postgres row order; a CTE used once; `sprintf("%g")`; `information_schema` lookup; Rscript reads a script as it runs; a `pkg::` call in a test; `system2(stdout = TRUE)`; a `function(...)` mock; `load_all()` and the dependency floor
- code-check-shell.md: 2 headings read (Quoting, Paths), 79 not: the diff holds no shell script
- code-check-spatial.md: 2 headings read (FWA `upstream_route_measure`; a relation between FWA watershed codes), 101 not
- code-check.md: the prose of all 14 headings under Mechanisms, and 6 more (long test run, cold/create path, documentation staleness, an assertion that matches an interpolated value, process visibility, credentials); 19 not

index, diff and changed files read from file

## Findings

No defect found in `R/`. What follows is one connection in the measuring script and four false statements.

- **[severity: fragile]** data-raw/near_river_stall_444.R:234 — `time` mode's child process connects without unsetting `PGHOSTADDR` and `PGSERVICE`; the parent's `connect()` (line 54) unsets both. libpq takes the address from `PGHOSTADDR` ahead of the `host` argument, so with it set the parent builds the table on the `FRESH_PG*` server and the timed `frs_near_river()` call goes to another one. Probed: with `PGHOSTADDR` set to an unused address, the parent built its table in the scratch database and the child tried that other address and failed. It fails loudly unless the other server holds a table of that name, but it sends a writing call to a server the script was told not to use. It also breaks the header's "Connects through FRESH_PG*" and CLAUDE.md's rule that `data-raw/` scripts unset both for the connect. In the same block, line 230 says the child prints its "seconds and version" on its last line; it prints the seconds only.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
- **[severity: fragile]** research/index_usability.md:59 — "So dead rows alone slow the walk somewhat and do not stall it" is contradicted by the run it is drawn from. In `cause_synt.csv`, case a (nobody else) has 159,836 dead rows in 16,001 pages and takes 1.2 s, and case g (the writer ended, no cleanup) has 159,841 in 16,002 pages and takes 1.2 s. The slower case c (4.1 s) has 159,850 in 16,002 pages. Dead rows are the same in all three and only c is slow, so what differs is the reader's snapshot still open, not the dead rows. `VACUUM` on case a's table gains 0.1 s. The table above the sentence leaves out the dead-row column, so a reader cannot see this.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** CLAUDE.md:364 — "A copy is small, so it gets no parallel workers unless made `WITH (parallel_workers = n)`" is false for a larger group. Probed on a made-up group of 95,910 segments: its copy is 17.5 MB and, with the setting reset, the walk's plan has 1 worker (3 when asked). "None" is the result at 15,985 short segments. research/index_usability.md:39 has it right: "fewer parallel workers, or none".
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"
- **[severity: fragile]** research/index_usability.md:24 — "a `backend_xmin` older than its own `backend_xid` means an older writer was open when the statement began" is false where the session takes its id after its snapshot. Probed: a `REPEATABLE READ` session took its snapshot with nobody writing, four other transactions then began and ended, and the session took its id. `pg_stat_activity` showed xmin 26031 and xid 26035, with no older writer at any time. The sign needs the condition that the session had its id before the snapshot, or that ids it gave out itself lie between the two (as they did for the stalled table, whose own index ids do). As written it will name a writer that was not there when the next stall is read.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** research/index_usability.md:43 — "With `blue_line_key, downstream_route_measure` left out, each look-up reads the whole table" is false when only that index is left out. Probed on the made-up group with that one index dropped and the rest usable: the look-up is an index scan on `blue_line_key` with a filter on the measure, and the walk takes 1 s. The whole-table read needs the `blue_line_key` index left out as well, as it was in the stall.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found true

- `test-frs_near_river.R` and `test-test_table_names.R` pass on the branch; `test-habitat_partition_293.R` has one error, among those expected for want of real data.
- `CREATE INDEX IF NOT EXISTS` on an index that exists is refused to a table's owner who cannot create in its schema, so the copy needs no new right.
- A writer in another database of the server holds the snapshot horizon.
- On 95,910 segments updated ten times, v0.69.0's walk plans 5 workers and the copy's 3, and they take the same time (5.7 to 6.3 s against 5.3 to 5.9 s).
- The medians 2.33 s and 2.22 s, the seven cases' times and marks, and the equal rows match the files in `rehearsal/`. The 1.65 s and 0.90 s in research/index_usability.md:61 are in no committed file.
- Private text: searched the added lines for host names, addresses, ports, home paths, credentials, private repository references and e-mail addresses. Found none beyond the documented local defaults.
