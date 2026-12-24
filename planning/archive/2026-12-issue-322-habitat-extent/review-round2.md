## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under Mechanisms (table rows skipped), plus "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it". 20 of 39 headings not read.
- `code-check-r.md`: 24 sections: `on.exit()` at a script's top level, a `data-raw/` script loading the source tree, testthat's `error` against `failed`, `skip_if_not()`, cross-function normalization, `$` partial matching, a database driver's value, a value compared as `::text`, `paste()` with a zero-length argument, `deparse(body(f))`, `tryCatch(warning = )` (its opening only), an abort inside a handler, the three `expect_message()` rules, Postgres row order, `sprintf("%g", x)` into SQL, verifying a float-formatting fix, an `information_schema` lookup, Rscript reading a script as it runs, `system2(stdout = TRUE)`, `c(name = x)`, a `function(...)` mock, nested `tryCatch()` handlers. 113 of 137 headings not read. Lines past 1,400 characters were cut.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", "A name is not a key: `GNIS_NAME` matches features all over BC", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place". 99 of 103 not read. Lines past 1,200 characters were cut.
- `code-check-shell.md`: "Quoting", "Paths", "A verification command can be shadowed by a shell function or alias". 74 of 77 not read. Lines past 1,200 characters were cut.

## Tokens against what the guarded code reads

| token | computed from | what it does not cover |
|---|---|---|
| index name hash (`.frs_unique_key_ensure()`) | the table's oid, schema and name, and the key's columns | nothing relied on: whether a key exists is decided by its columns, re-read from the catalog |
| column sets from `.frs_unique_indexes()` | the key columns alone (`ord <= indnkeyatts`) of valid, non-partial, non-expression unique indexes | who made the index, which is the recorded decision; `INCLUDE` columns are now left out, checked |
| `.frs_extent_pair()` | whether both tables hold the three column names | types and NULLs. The two writers check both; a reader called on its own matches nothing there |
| `extent_added` | whether this call added the measures to a table that existed | a call that adds them and then fails before returning (finding 2) |
| `older` in `frs_habitat()`, from `.frs_extent_older()` | whether the table lacked a measure column before the first job | nothing found within one run: it is read before any job, and counted after the last |
| `.frs_extent_older()` at exit | whether a measure column is missing now | it is itself a query, and it runs unguarded (finding 1) |
| message class `frs_extent_waiting` | the condition's class | nothing: only the sequential jobs' own messages are dropped, and the parent's is raised outside that handler |
| `.frs_extent_required()` | a NULL in either measure; rows sharing all three columns | a NULL parent with both measures set, as round 1 recorded; no worse than the id match |
| `owner_key` in the audit script | both of fresh's keys, key columns alone | nothing found, a table with no unique index included |

## Findings

- **[severity: fragile]** R/utils.R, `.frs_extent_waiting()` (its first statement, the call to `.frs_extent_older()`), reached from R/frs_habitat_classify.R:318 and R/frs_habitat.R:652 — inside round 1's fix. The new check runs a catalog query outside the function's `tryCatch()`, in an `on.exit()` handler. When a caller holds its own open transaction and a statement in the run fails, that query is refused, and an error raised in `on.exit()` replaces the one being reported. So the user sees `current transaction is aborted, commands ignored until end of transaction block` and never the cause. Probed on temp tables with an older habitat table inside `dbBegin()`: a CHECK violation in `frs_habitat_classify()`'s insert, and a missing relation in `frs_habitat()`, are both reported as the aborted-transaction text. The commit before the fixes (50389dff) reports the real error in both, because its only query was inside the `tryCatch()`. Without a caller's transaction the real error is reported. The roxygen says "Never stops a run", and the comment above the call gives protecting a caller's open transaction as its reason. Putting the check inside the same `tryCatch()` keeps both properties.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/utils.R:198-199, `.frs_habitat_target()` with R/frs_habitat_classify.R:318 — inside round 1's fix. The count of waiting rows can still be lost for good on a direct `frs_habitat_classify()` call. The `ALTER` commits, then the second `.frs_unique_key_ensure()` scans the table and builds an index before `tgt` is returned. If that fails, on a `statement_timeout` or a `lock_timeout` behind another writer, the `on.exit()` is never registered, and the next call finds the columns there and says nothing. Probed with the second `CREATE UNIQUE INDEX` made to raise once: the call failed with no message, the rerun succeeded with no message, and 9 of 18 rows held NULL measures; the control run gave the message. The fix closed the two refusals round 1 found but left this step after the `ALTER`, against the comment at line 194 ("once nothing here can refuse the target any more") and the statement in NEWS.md that the run that adds the columns gives their count. `frs_habitat()` is not affected, since it decides before the first job.
  - **Rule:** code-check.md "Written data outlives the fix"

## Notes, not findings

- The other round-1 fixes hold. `INCLUDE` columns are not read as key columns. Several sequential jobs give one message. The audit script knows both keys. The CLAUDE.md and NEWS.md sentences match what `.frs_extent_fit()` and `.frs_unique_keys()` do.
- NEWS.md "gains a second unique index, on those" leaves out the extra columns (`species_code`; `measure`, `threshold`, `distance_max`) that the index also holds. `frs_habitat_classify()`'s help and CLAUDE.md give them.
- An `id_segment` carried on from a habitat row: every site in `R/frs_cluster.R` and `R/frs_habitat.R` was read again. On the extent arm each intermediate, `q` and `connect_extra` take the streams row's id. None found that still carries the habitat row's.
- Refusals: `.frs_extent_fit()` and `.frs_extent_required()` run before the `CREATE`, the `ALTER`, the indexes and the `near_river` walk.
- Two builders of one index: each build that loses is accepted only when its own key is there afterwards. A key a failed run left unbuilt is built by the next run's first ensure.
- link: read only. It passes a bridge to the overlay and `near_river_lfid` without `near_river_extent`, whose default returns the earlier text. Its working habitat table is new each run, so neither finding reaches it unless its classify step resumes over an older table. link's suite and pipeline were not run.
- Numbers walked again to their files and found right: 177 link-numbered tables with 59,579,161 rows and 3 fresh-numbered with 22,059; 127 habitat tables, 75 without the parent; 75 and 25 `near_river` tables; 287, 67 and 510 rows with 124/67/0 before and 287/0/0 after.
- Every pattern in the five `dev/mutation_sweep_sites_habitat_*322*.csv` lists (76 sites) occurs at its stated occurrence. The sweep itself was not run.
- Tests run one file at a time, 0 failed and 0 errors: `habitat_extent_322` (23 tests), `habitat_partition_293` (25), `sql_baseline_323` (2), `habitat_key_322` (16), `habitat_key_322_pipeline` (2), `frs_habitat_schema` (5, of which the 2 that need workers were skipped: the installed fresh is older than the branch). So the two-worker message was read, not run, here.
- `data-raw/habitat_key_cost_322.R` had an uncommitted edit while this round ran. It was not reviewed as part of the branch.
- Private text: the added lines were searched for home paths, IP addresses, port numbers, email addresses, passwords, access keys and host names. Nothing found.

index, diff and changed files read from file
