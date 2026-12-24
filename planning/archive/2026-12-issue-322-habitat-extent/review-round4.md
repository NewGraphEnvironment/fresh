# Round 4, what is left of round 3's mechanism (#322)

Tree read: cdc2d117.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under "Mechanisms" (table rows skipped); from the rest, "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "Process Visibility", "Secrets in Committed Files", "Credentials". 23 of 39 headings.
- `code-check-r.md`: `data-raw/` loading the source tree; tests that silently do not run; `error` against `failed`; `skip_if_not()`; `$` partial matching; a driver's value; `::text` spelling; `paste()` with zero length; `on.exit()`; `expect_gt()` and `info`; `tryCatch(warning = )`; `match()` and NA; `expect_message()` and the first condition; `expect_message()`'s value; `expect_message()` and a trailing `$`; `expect_false(identical())`; `[[` on an atomic vector; Postgres row order; `sprintf("%g")`; float formatting; `information_schema` lookups; editing a script in flight. 22 of 137 headings in full; the openings of `sort()` and collation, `pkg::` in a test, and `tryCatch()` nesting its handlers.
- `code-check-shell.md`, 8 of 77: bash 3.2 traps, parallel writers, `mktemp`, BSD and GNU sed, shadowed commands, `grep -c`, a failed `cd`, and the opening of the `pipefail` one. The diff adds no shell.
- `code-check-spatial.md`, 1 of 103: FWA `upstream_route_measure`. The diff uses no terra, sf or GDAL call.
- The headings not listed name tools the diff does not use.

## Table A. How the count can be entered, and how it ends

`C` is the registration in `frs_habitat_classify()` (R/frs_habitat_classify.R:319); `H` the one in `frs_habitat()` (R/frs_habitat.R:652). "Probed" is on session temp tables, this round; "tested" is an assertion in the branch's tests, read; "read" is the code alone.

| state | C | H, sequential | H, workers | right? | how known |
|---|---|---|---|---|---|
| table absent at the start | not registered | not in `older` | not in `older` | yes: a new table has no old rows | read |
| older, never altered (refused first, or `table` has no measures) | nothing | nothing | nothing | yes: the next call is "older" again | probed; tested for C |
| altered, rows wait | the count | the job's is dropped, the run gives one | a worker's reaches nobody, the run gives one | yes | probed for C; tests read for H |
| altered, none wait | nothing | nothing | nothing | yes | tested for C; read for H |
| the run itself fails after the `ALTER` | the count, and the run's own error | the same, once | the same, once | yes | tested for C; read for H |
| count fails, no transaction of the caller's | "could not be counted (reason)", with a query that works | the same, once | the same, once | yes; the columns and rows are committed | probed for C with a real `statement_timeout` |
| connection closed by the caller, or its backend ended | "could not be counted (reason)" | the same | the same | yes. After a backend ends, RPostgres raises once and reconnects on the next query | probed (closed, and ended separately) |
| table dropped by somebody during the run | "could not be counted (relation does not exist)" | the same | the same | yes, the reason says it | probed |
| caller's transaction, aborted by the run's failure | nothing; the failure is reported | the same | does not arise: workers have their own connections | yes: the rollback takes the columns back | tested for C; read for H |
| caller's transaction, healthy, count succeeds | the count | once, at the end | the same | yes; the caller's commit keeps everything | probed for C |
| **caller's transaction, healthy, count fails** | "could not be counted (reason)"; **not told the transaction is now aborted** | **the job's message is dropped; the next statement fails with "current transaction is aborted"; the run's own count then stays silent** | the caller's own earlier work on `conn` is lost the same way | **no: finding 1** | probed for C; H's chain probed by the same handler and one statement after it |

`to_habitat` given or `NULL` changes only which names `older` holds: the one shared table, or each job's own `<streams>_habitat`. With `NULL` and one group listed twice, that table is counted twice; harmless.

Two edges, not findings:

- The aborted case is told apart by the server's English text. A server with translated messages would add a needless "could not be counted" beside the real error.
- With workers, a caller whose own transaction is `REPEATABLE READ` or stricter would still read the old catalog at the end, so the table would look untouched and nothing would be said. Read, not probed: it needs two sessions on a shared table.

## Table B. Every value that means "this call did X"

Every assignment in `frs_habitat_classify()`, `.frs_habitat_target()`, `frs_near_river()`, `.frs_near_river_table()`, `.frs_unique_key_ensure()`, `.frs_extent_add()`, `.frs_persist_streams()`, `.frs_persist_barriers()` and both job bodies was read. These are the ones that hold an event rather than a reading of the table:

| value | what depends on it | does a later run depend on it? |
|---|---|---|
| "was older" (classify:318, `older` in frs_habitat.R:648) | whether the count is given | yes: the one known signal, settled by decision 5 |
| `extent_added` (utils.R:195) | a second look at the keys in the same call | no: the next call's first look finds the columns and builds the missing key |
| `cols_added` (utils.R:168; `cols$cols_added` in the persist functions) | one phrase in the NULL-key refusal; in the habitat target, also the plain index on the parent | no: the guard asks the table, and the id key leads with the same column |
| `.frs_extent_add()`'s value in `.frs_near_river_table()` | nothing; both keys are ensured every call | no |
| `began`, `committed` | the rollback and commit of this call | no |
| the dropped job message (frs_habitat.R:829) | the run's own count | no, except through finding 1 |

None other. `extent`, `near_extent`, `shape`, `lfid`, `found`, `todo` and the delete key are read from the tables on each call.

## Table C. Sentences changed since 7d25028e

| where | sentence | verdict |
|---|---|---|
| NEWS.md, older-table sub-bullet | gives their count in a message, "or says it could not take it" | true outside a caller's transaction; false for a sequential `frs_habitat()` inside one (finding 1) |
| R/frs_cluster.R `habitat`, and its `.Rd` | rows "whose extent is no current segment's, are neither read nor cleared" | true; species discovery is by parent, and the paragraph says so itself |
| R/frs_habitat_classify.R `to`, and its `.Rd` | the count, "or says that it could not take it" | true of a direct call |
| R/utils.R roxygen | asks `.frs_extent_older()` first and registers at once, because no later run will know | true at both sites |
| R/utils.R roxygen | "four ways it can end" | true, with the aborted case given as the exception after them |
| R/utils.R roxygen | a `statement_timeout` or a lost connection is said | true, probed |
| R/utils.R roxygen | the one failure it keeps to itself is a caller's aborted transaction, which takes the `ALTER` back | true |
| R/utils.R roxygen | every query is inside the `tryCatch()` | true: two of two |
| R/utils.R roxygen, "Never stops a run", kept from before | | **false** in a caller's transaction (finding 1) |
| message, rows counted | N rows still hold none, and nothing in fresh matches such a row | true |
| message, count failed | rows may still hold none; count them with this query | true outside a transaction; inside one the query fails after the caller's commit, because the column is gone (finding 1) |
| research/id_segment_identity.md | says how many, "or that it could not count them" | as NEWS.md |
| test comment | "A count that fails is said, not read as none" | true of what it asserts, which has no caller's transaction |
| the sweep sites file | two new labels, one re-pointed pattern | true; all 63 patterns are in their files |
| findings.md | link's suite: 106 files, 1,796 tests, 8,332 expectations, 0 failing, 10 skipped, rows identical | true, recounted from the four result files; the branch library was installed after af42ad3e and before the round 1 commit |
| progress.md | first sweep: 57 sites, 53 caught, 4 not, three in the downstream cluster and one in `.frs_extent_pair()` | true, recounted |
| progress.md | second sweep: those four, the sites the fixes touched, the first pull request's 12, two on `frs_habitat()` | true of its input files (12, 12 and 2 rows, the four among them); results not read |
| progress.md | round 3's start and deadline, what is left, its two findings | true |
| progress.md | "each of its endings has a test" | true of the five the roxygen names; the healthy transaction has none (finding 1) |

`review-round3.md`, added in the same range, is that round's own record and was read, not re-verified.

## Findings

- **[severity: bug]** R/utils.R:2100-2115, `.frs_extent_waiting()`, reached from R/frs_habitat_classify.R:319 and R/frs_habitat.R:652 — a count that fails inside a caller's healthy transaction aborts that transaction, and the caller is not told. PostgreSQL aborts the transaction on any failed statement; the `tryCatch()` hides the error and the message speaks only of the count. `frs_habitat_classify()` then returns normally, `DBI::dbCommit()` returns normally, and the server has rolled everything back. Probed with a real `statement_timeout` on the count alone: after the commit the measure columns were gone, and so was a row the caller had inserted before the call; `DBI::dbWithTransaction()` gave the same, with no error. With the count succeeding, the same steps kept both. Through a sequential `frs_habitat()` it is worse in another way: the job's message is dropped by the handler at R/frs_habitat.R:829, the next statement stops the run with "current transaction is aborted", and the run's own count stays silent on that text, so the timeout is named nowhere. This makes the roxygen's "Never stops a run" false, and the query the message prints fails afterwards, because the column no longer exists. It needs three things at once (an older table, a caller's own transaction, a count that fails), so it is rare. link does not meet it: it opens no transaction round its classify call. But the result is a lost write that reads as success, in code whose only job is a message. A form that closes it, probed: take the count inside `SAVEPOINT`, and `ROLLBACK TO SAVEPOINT` when it fails. In a healthy transaction the caller's row survived the commit; in an aborted one the `SAVEPOINT` itself raises the "transaction is aborted" text the handler already keeps quiet; outside a transaction it raises "can only be used in transaction blocks" and leaves the connection usable, so there the count is taken without one.
  - **Rule:** code-check.md "A guard that fails toward pass"

## The last look at the whole diff, for link

No bug found that would change link's output or stop a link run.

- link's classify call passes no `wsg_code`, writes to its working habitat table and drops its `near_river` table first. Where that habitat table is left from an older fresh, the same species' rows on the same ground are all replaced; at most a message is new.
- The id arm sends the text origin/main sends; on the extent arm every intermediate carries the streams row's id, and the extra-spawning table is matched on that id only.
- Refusals still come before any write to the habitat table.
- link's suite was compared before the review's fixes, not on this commit, as `findings.md` says.

## Notes, not findings

- No test file was run this round, as asked. The probes used temp tables only, a few seconds in all.
- Private text: the lines added since 7d25028e were searched for home paths, addresses, port numbers, email addresses, passwords, tokens and session links. Nothing found.

index, diff and changed files read from file
