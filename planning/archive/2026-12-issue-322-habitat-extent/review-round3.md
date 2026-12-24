# Round 3, an enumeration (#322)

Tree read: 7d25028e (a9a95c64, made while this round ran, adds only ten lines to `progress.md`).

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under "Mechanisms" (table rows skipped); from the rest, "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "Process Visibility", "Secrets in Committed Files", "Credentials". 23 of 39 headings.
- `code-check-r.md`, 25 of 137 headings: `data-raw/` loading the source tree; tests that silently do not run; `error` against `failed`; `skip_if_not()`; `expect_gt()` and `info`; `$` partial matching; a driver's value; `::text` spelling; `paste()` with zero length; `sort()` and collation; `deparse(body(f))`; `tryCatch(warning = )`; `match()` and NA; `expect_message()` and the first condition; `expect_false(identical())`; `[[` on an atomic vector; `on.exit()`; Postgres row order; `sprintf("%g")`; float formatting; `information_schema` lookups; editing a script in flight; `pkg::` in a test; a `function(...)` mock; `tryCatch()` nesting its handlers.
- `code-check-shell.md`, 8 of 77: bash 3.2 traps, parallel writers, `mktemp`, BSD and GNU sed, shadowed commands, `grep -c`, a failed `cd`, `pipefail` with `head`. The diff adds no shell.
- `code-check-spatial.md`, 1 of 103: FWA `upstream_route_measure`. The diff uses no terra, sf or GDAL call.
- The headings not listed name tools the diff does not use.

## The mechanism

The proposed name (a write that commits on its own changes what a later step believes) is right about the setting and too wide as the defect. Of the self-committing statements in Table A, all but one leave a state the next run **reads again from the database**: a missing index, a missing column, a duplicate key. Those repair themselves. The one that does not is the count of waiting rows, because its trigger is a **transition** ("this run added the columns") standing in for a **state** ("rows hold NULL measures") that the table can be asked about at any time. Findings 1 and 2 of round 1, finding 2 of round 2 and finding 1 below are that one proxy, met at successive points between the `ALTER` and the message. `.frs_null_key_guard()`'s own roxygen describes the same shape ("a proxy for it, and a one-shot one") and asks the table instead.

## Tokens

| token | computed from | what it does not cover |
|---|---|---|
| index name hash | table oid, schema, name, key columns | nothing relied on: whether a key is there is read from `pg_index`, never from a name |
| `.frs_unique_indexes()` | key columns of valid, whole, non-expression unique indexes | who made the index (decision 3) |
| `.frs_extent_pair()` | the three column names on both tables | types and NULLs; writers check both, a stand-alone reader on such a table matches nothing |
| `.frs_extent_older()` before the write | a measure column is missing now | rows that already hold NULL in columns an earlier run added (finding 1) |
| `.frs_extent_waiting()`'s `n` being 0 | the count, **or** any error while counting | "could not count" reads as "none wait" (finding 1) |
| `extent_added` | whether this call sent the `ALTER` | nothing: it only gates the second ensure, and the next run's first ensure builds a key left unbuilt |
| `.frs_extent_required()` | NULL in a measure; one extent twice | a NULL parent with both measures (recorded in round 1; no worse than the id match) |
| message class `frs_extent_waiting` | the condition's class | nothing found |
| `owner_key` in the audit script | both of fresh's keys | nothing found |

## Table A. Statements that commit outside the overwrite transaction, in order

"Reads again" means the next run looks at the database, not at a memory of this run. In a caller's own open transaction every statement below is inside it: a failure aborts it, the caller's rollback undoes all of them, and the next run starts from the old state. The `ALTER` is undone too, so the next run is "older" again and gives the count.

### `frs_habitat()`, both job bodies (same order)

| # | statement | left if the next step fails | the next run believes | lost, wrong or unsaid |
|---|---|---|---|---|
| 1 | `frs_extract()` temporary streams copy | a scratch table | replaces it | nothing |
| 2 | `frs_break_find()`, then `ALTER` and `UPDATE` of its label | a scratch breaks table | replaces it | nothing |
| 3 | `DROP` of the copy | nothing | nothing | nothing |
| 4 | `frs_network_segment()`, the working streams | a working table | replaces it | nothing |
| 5 | `CREATE UNIQUE INDEX` on `to_streams`, up to two | one key without the other | reads `pg_index` again, builds what is missing | nothing |
| 6 | `frs_habitat_classify()` | below | below | below |
| 7 | connectivity `UPDATE`s on `to_habitat` | flags before or part-way through connectivity | classifies its species' ground again | nothing if run again; as on main |
| 8 | `.frs_persist_streams()` | below | below | below |
| 9 | `.frs_enrich_breaks()`, `.frs_persist_barriers()` | `to_barriers` a column wider | reads its columns again | nothing; unchanged by the branch |
| 10 | `DROP`s of the working tables | scratch tables | replaces them | nothing |

The parent reads `older` before job 1 and counts after the last job. A job that fails, or one that never starts, does not lose the count. A count that itself fails does (finding 1).

### `frs_habitat_classify()` and `.frs_habitat_target()`

| # | statement | left if the next step fails | the next run believes | lost, wrong or unsaid |
|---|---|---|---|---|
| 1 | `CREATE TABLE IF NOT EXISTS` | an empty table without measures | "older", then counts 0 rows | nothing, no message |
| 2 | `ALTER` per missing flag | some flags added | looks for the rest | nothing |
| 3 | `ALTER … linear_feature_id` | the column, NULL on every old row | the NULL-key guard asks the table, so it still refuses | nothing |
| 4 | `CREATE INDEX …_lfid_idx` | step 3 done, this index missing | does not build it here; the id key leads with the same column | nothing |
| 5 | id key | the key | reads `pg_index` again | nothing |
| 6 | `ALTER` adding both measures | columns added, every old row NULL | not "older": says nothing | the count, if it cannot be taken (finding 1) |
| 7 | extent key | step 6 done, key missing | builds it at step 5 | nothing |
| 8 | indexes on the working streams and breaks | indexes | finds them | nothing |
| 9 | `frs_near_river()` | below, its own transaction committed | walks its ground again | distances newer than the habitat rows until then; as on main |
| 10 | `<table>_acc_*` tables | scratch tables | drops them first | nothing |
| – | overwrite transaction | rolled back whole | | |
| 11 | `DROP` of 10, `.frs_index_working(to)` | rows in place, a plain index missing | builds it | nothing |

### `.frs_unique_key_ensure()`

Every key's duplicate check runs before the first `CREATE`, so a refusal leaves nothing. A first index built and a second that fails leaves the first, and the next run builds the other. A build that loses a race is accepted only when that same key is there afterwards.

### `.frs_persist_streams()`

`CREATE TABLE … LIMIT 0`, `ALTER`s from `.frs_persist_columns()`, the keys, then the transaction. Each is read again by the next run, and the NULL-key guard asks the table.

### `frs_near_river()` and `.frs_near_river_table()`

| # | statement | left if the next step fails | the next run believes | lost, wrong or unsaid |
|---|---|---|---|---|
| 1 | GiST index and `ANALYZE` on the streams | an index | finds it | nothing |
| 2 | `CREATE TABLE IF NOT EXISTS`, three plain indexes | an empty or older table | each is `IF NOT EXISTS` | nothing |
| 3 | `.frs_extent_add()` `ALTER` | columns added, old rows NULL | rows for its own ground are deleted by parent and walked again | nothing: no message is promised, and the help says those rows hold NULL |
| 4 | both keys | one or both missing | builds them | nothing |
| – | delete, walks and inserts in one transaction | rolled back whole | | |

## Table B. Handlers in the functions the branch changed

An error in one `on.exit()` expression does not stop the others.

| where | what it runs | can it mask an error | order | can it swallow what it should not |
|---|---|---|---|---|
| frs_habitat.R:464, 665 | disconnects the worker | no error expected | only handler in its frame | no |
| frs_habitat.R:652 | the count, per older table | no, guarded inside | before `daemons(0)` | **yes**, through R/utils.R:2098 |
| frs_habitat.R:659 | `mirai::daemons(0)` | no | last; every job is collected by then unless interrupted, when the count can be high | no |
| frs_habitat.R:819 | drops only messages of class `frs_extent_waiting` | no: a handler that restarts cannot touch an error | also in force while a failing classify unwinds (probed: no message from the job, the job's own error kept) | no: the parent counts for it |
| frs_habitat.R:1475 | drops `frs_habitat_connect()`'s known-habitat table, not in a `try()` | yes, in a caller's aborted transaction | only one | no. On main as it is; not in the diff |
| frs_habitat_classify.R:318 | the count | no | registered first, run after the rollback | **yes**, through R/utils.R:2098 |
| frs_habitat_classify.R:438 | `dbBegin()`; a nested transaction gives `FALSE`, else `stop(e)` | no | | no |
| frs_habitat_classify.R:457 | rollback in `try()`, `after = FALSE` | no | before the count | only its own failure |
| frs_near_river.R:164 | drops the walk table in `try()` | no | after the rollback | only its own failure |
| frs_near_river.R:209, 247 | as classify's pair | no | rollback first | no |
| utils.R:1723, 1728 | re-reads `pg_index` after a failed `CREATE` | no: a failed re-read gives an empty list and the first error is raised | | no: only that same key is accepted |
| utils.R:2098 | the count, `error = function(e) 0` | no | | **yes**: every failure to count becomes "none wait" (finding 1) |
| utils.R:2425, 2436 | persist's begin and rollback | no | only one | no |
| utils.R:2522, 2533 | barriers' begin and rollback | no | only one | no; unchanged |
| frs_habitat_overlay.R:237 | a table that does not exist has no columns, else `stop(e)` | no | | no; unchanged |

One property, not a defect: a caller's `tryCatch(frs_habitat_classify(…), message =, error =)` over an older table gets the message, not the error, when the call fails after the `ALTER`, because the message is raised while the error unwinds (probed). With `error =` alone, or `withCallingHandlers()`, both arrive.

## Table C. Sentences

Taken by script from the added lines of NEWS.md, CLAUDE.md, `research/`, roxygen and comments in `R/`, comments in the changed `data-raw/` scripts, and test names and comments: **380 examined**, plus 51 in `man/`, which repeat the roxygen. Fragments of a sentence whose other lines did not change were read with those lines.

| group | count | verdict |
|---|---|---|
| CLAUDE.md | 17 | true |
| NEWS.md | 10 | nine true; "the run that adds the columns gives their count in a message" does not hold where the count fails (finding 1) |
| `research/` | 35 | 34 true, every number walked to its CSV; "the run that adds the columns says how many" as in NEWS.md (finding 1) |
| roxygen, R/frs_cluster.R | 10 | nine true; the `habitat` sentence is **false** (finding 2) |
| roxygen, R/frs_habitat_classify.R | 18 | 17 true; "The call that adds the columns gives their count in a message" as in NEWS.md (finding 1) |
| roxygen, R/frs_habitat.R | 5 | four true; `to_habitat`'s "the message … being given once, after the last job" as in NEWS.md (finding 1) |
| roxygen, R/utils.R | 86 | 85 true or a tag or title; `.frs_extent_waiting()`'s "nothing that fails between the `ALTER` and the end of the run can lose the count" is **false** (finding 1) |
| roxygen, the other six files | 29 | true |
| comments in `R/` | 20 | true |
| comments in `data-raw/` | 33 | true, headings and usage lines included |
| test names | 26 | true of what each test asserts |
| test comments | 91 | true |

Loose, not a finding: `.frs_extent_waiting()`'s "nothing reads them" (the same block's message says "nothing in fresh matches them", which is exact: species discovery and printed counts do read them, as `research/` says).

Four quantified sentences, with their members:

- "Every query is inside the `tryCatch()`": two, both inside.
- "`.frs_unique_key_ensure()`, called by every writer before its transaction opens": classify, `near_river` and persist, all three; `frs_habitat()` calls it earlier as well.
- "Every such match in fresh is built by `.frs_key_match()`": the namespace test passes (25 tests).
- "Now refused, before anything is written": the three refusals in classify and `near_river` run before the `CREATE`; the overlay's before its `UPDATE`.

## The extent joins

All 20 `.frs_key_match()` callers and `.frs_near_river_sql()` were read against the `FROM` they sit in. No wrong alias. On the extent arm each intermediate table carries the streams row's `id_segment`, never the habitat row's. A NULL measure on either side matches nothing, which is what the documentation says; the anti-joins (`NOT EXISTS`, and `NOT IN` on a cluster id that is never NULL) are not turned by a NULL. The id arm returns the text frozen from origin/main (`sql_baseline_323`, and the frozen strings in `habitat_extent_322`).

## Findings

- **[severity: fragile]** R/utils.R:2098-2107, `.frs_extent_waiting()` (`error = function(e) 0`), reached from R/frs_habitat_classify.R:318 and R/frs_habitat.R:652 — the count of waiting rows can still be lost for good, in silence. Any failure to count reads as "no rows wait", so nothing is said, and the next run finds the columns there and says nothing either. An aborted transaction is the case the handler was written for, and silence is right there, since the rollback takes the columns away. A `statement_timeout` on the count, or a connection dropped after the `ALTER` committed, is not that case: the columns stay. `frs_habitat(workers > 1)` is the most exposed, because its parent connection sits idle for the whole run and is then asked for the count. Probed on temp tables: with only the count query made to fail, `frs_habitat_classify()` succeeded with no message, the rerun succeeded with no message, and 9 of 18 rows held NULL measures, where the control run gave the message; a real `statement_timeout` over 3,000,000 waiting rows gave no message; a closed connection gave none. This hits sentences already reworded once: the roxygen's "nothing that fails between the `ALTER` and the end of the run can lose the count" is false, and NEWS.md's older-table sub-bullet, the `to` entry of `frs_habitat_classify()`, the `to_habitat` entry of `frs_habitat()` and `research/id_segment_identity.md` promise a count that is then not given. It is the root of the earlier findings here, not one more step to move. Two ways to close it by construction: say that the rows could not be counted, and how to count them, when the count fails while the columns are there or cannot be looked for (a caller's aborted transaction excepted); or ask the table on every run whether rows hold NULL measures, which changes what decision 5 settled and is the owner's.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** R/frs_cluster.R:20-22 (and man/frs_cluster.Rd:35-37) — the help for `habitat` says that rows a species kept from an earlier cut of the same stream "are neither read nor cleared". That is too wide. A kept row whose parent and both measures are still a current segment's is read, and is cleared like any other. Probed on temp tables: 9 rows of one species kept from an earlier run under other ids, all 9 cleared by `frs_cluster()`. The branch's own measurement says the same (`data-raw/logs/habitat_key_322/repro_300_readers_after.csv`: cluster changed 287 of 287 `same_extent` rows), as do the help of `frs_habitat_classify()` and `frs_order_child()`. The behaviour is the intended one; a caller who trusts this sentence would run the check over a shared table expecting the other run's species to be left alone. Only rows whose extent is no current segment's are left alone.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Notes, not findings

- Rounds 1 and 2's fixes hold: a failure after the `ALTER` still gives the count, an aborted transaction still reports its own error, a run of several jobs gives one message, and a worker run gives it from the parent.
- A run killed outright between the `ALTER` and its end gives no count. That follows from decision 5 and no handler can reach it.
- link would see no new message and no change of match in a normal run: its working habitat table is new each time. Its suite and pipeline were not run here.
- Tests, one file at a time, 0 failed, 0 errors, 0 skipped: `habitat_extent_322` (24), `habitat_partition_293` (25), `sql_baseline_323` (2), `habitat_key_322` (16), `habitat_key_322_pipeline` (2), and `frs_habitat_schema` (5) against the installed copy, its worker tests included.
- Private text: the added lines were searched for home paths, addresses, port numbers, email addresses, keys, passwords and session links. Nothing found.
- Not read this round: the changed lines of `man/` beyond the script's extraction, and parts of `planning/active/progress.md` and `review-plan.md`.

index, diff and changed files read from file
