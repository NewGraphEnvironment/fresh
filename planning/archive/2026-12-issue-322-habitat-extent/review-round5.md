# Round 5, the closing enumeration of the count's savepoint (#322)

Tree read: 8278aaaf.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under "Mechanisms" (table rows skipped); from the rest, "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 24 headings.
- `code-check-r.md`, 26 headings in full: `on.exit()`; `data-raw/` loading the source tree; tests that silently do not run; `error` against `failed`; `skip_if_not()`; `expect_gt()` and `info`; `$` partial matching; a driver's value; `::text` spelling; `paste()` with zero length; `sort()` and collation; `tryCatch(warning = )`; `match()` and NA; `expect_message()` and the first condition; `expect_false(identical())`; `[[` on an atomic vector; Postgres row order; `sprintf("%g")`; float formatting; `information_schema` lookups; editing a script in flight; `pkg::` in a test; `expect_message()`'s value; a `function(...)` mock; `expect_message()` and a trailing `$`; `tryCatch()` nesting its handlers.
- `code-check-shell.md`, 6: bash 3.2 traps, parallel writers, `mktemp`, shadowed commands, `grep -c`, a failed `cd`. The diff adds no shell.
- `code-check-spatial.md`, 1: FWA `upstream_route_measure`. The diff uses no terra, sf or GDAL call.
- The headings not listed name tools the diff does not use.

## How it was run

`.frs_extent_waiting()` was run from an `on.exit()`, as both callers do, on session temp tables, with `DBI::dbExecute()` and `DBI::dbGetQuery()` standing in to put an error at one place. 951 runs:

- 840 with the connection up: 5 transaction states x 7 tables x 8 places x 3 endings. The transaction states are none, open, aborted, open with the caller's own savepoint of the same name, and opened by a plain `BEGIN`. The places are none, `SAVEPOINT`, `.frs_extent_older()`, the count (server error, client error, a real `statement_timeout`), `ROLLBACK TO` and `RELEASE`.
- 21 with the connection closed (7 tables x 3 endings).
- 90 with the backend ended by a second session (only backends these probes opened), just before each of the 5 statements, in 3 transaction states, on 2 tables (one waiting, and one read as older, a small permanent table that was only read).

## What held in every run

- **The run's own error** reached the caller in all 317 runs that ended by one.
- **The ending changes nothing else.** Message, transaction status, rows and columns were the same for a normal and a failing end. Under `frs_habitat()`'s handler the message was dropped and the state was the same.
- **One message at most**, always of the function's class. No R warning. No NOTICE or WARNING from the server and nothing on stderr during the function, in the 951 runs.
- **A `SAVEPOINT` refused outside a transaction** prints nothing and leaves the connection usable. The control, a real NOTICE and a real WARNING on the same connection, did print. It is as quiet under `options(warn = 2)`.
- **`DBI::dbWithTransaction()`** behaves: its value is returned, a refused count keeps the caller's row, and a failing body gives its own error and rolls back.
- Read-only and serializable transactions count as usual.

## Table A. Connection up (840 runs)

The endings do not matter, so each line stands for three runs per table. "Waiting" covers the plain, unqualified and upper-case names, which gave the same result.

| transaction | error at | message | status after | caller's work and measures at commit | verdict |
|---|---|---|---|---|---|
| none | none | the count where rows wait; nothing where none do, or the measures were never added; "could not be counted (does not exist)" for an absent table | none | kept (autocommitted) | right |
| none | `SAVEPOINT` | the same: this is the refusal every such call meets | none | kept | right |
| none | `.frs_extent_older()`, count (3 kinds) | "could not be counted (reason)" | none | kept | right |
| none | `ROLLBACK TO`, `RELEASE` | not reached: no savepoint was taken | none | kept | unreachable |
| open | none | as with no transaction | open, no savepoint left | kept | right |
| open | `.frs_extent_older()`, count (3 kinds) | "could not be counted (reason)" | open, no savepoint left | kept | right: round 4's finding is closed |
| open | `SAVEPOINT`, client side | the count, taken without one | open; aborted if the count then fails | kept; lost if the count then fails | needs a connection that refuses one statement and serves the next: see Table B |
| open | `ROLLBACK TO` | "could not be counted (reason)" | aborted | lost, with a message | needs a lost connection or a cancel at that statement: Table B |
| open | `RELEASE` | as without the error | open, one savepoint left | kept: a commit closes it | the same |
| aborted | any | nothing | aborted | rolled back, `ALTER` included | right: `SAVEPOINT` and the first lookup are both refused, so the later places are not reached |
| caller's own savepoint of the name | none, `.frs_extent_older()`, count | as "open" | open; the caller's is still there, at its own place | kept, committed without returning to it | right |
| the same | `SAVEPOINT`, `ROLLBACK TO`, `RELEASE` | as "open" | as "open" | as "open"; a leaked one hides the caller's | as "open" |
| plain `BEGIN` | every place | the same as "open" in all 168 runs | | | right |

**Unreachable, 120 of the 840:** a quoted name. `.frs_validate_identifier()` refuses it in the callers' first look at the table, before the count is registered. Called directly, it gives "could not be counted (invalid characters)" and harms nothing. An upper-case name is accepted, and folded as Postgres folds it.

## Table B. Connection closed or lost (111 runs)

| state | lost before | message | caller's `dbCommit()` | verdict |
|---|---|---|---|---|
| closed by the caller | | "could not be counted (reason)" | | right |
| none | `SAVEPOINT` | the count is taken on the new session RPostgres opens: a permanent table is read correctly, a temp table "does not exist" | | right |
| none | first lookup, count | "could not be counted (terminating connection)" | | right |
| open, or with the caller's savepoint | first lookup, count | "could not be counted (terminating connection)" | returns, with everything lost | the reason is named |
| the same | `ROLLBACK TO` | "could not be counted (the count's own error)" | returns, with everything lost | the loss is not named; the message is still given |
| **the same** | **`SAVEPOINT`** | **nothing** | **returns, with everything lost** | **no: the finding** |
| **the same** | **`RELEASE`** | **the count, or nothing** | **returns, with everything lost** | **no: the same finding** |

## Table C. Sentences changed since cdc2d117

| where | sentence | verdict |
|---|---|---|
| R/utils.R roxygen | in a caller's good transaction the count is under a savepoint, so its failure does not abort the transaction and undo the run | true, probed for three kinds of failure and three open states |
| R/utils.R roxygen | every query is inside a `tryCatch()` | true: five of five |
| R/utils.R roxygen, kept | "The one failure it keeps to itself is a caller's aborted transaction" | true of the count; **not of the two savepoint statements**, whose handlers keep a lost connection too (the finding) |
| R/utils.R comment | the savepoint is refused outside a transaction and in an aborted one | true of both; a lost connection is a third, and is not told apart |
| test comment | a count the server refuses undoes nothing: the caller's work and the run's are there after its commit | true, and the test asserts both |
| sites file, two rows | each pattern is in `R/utils.R` once | true. By reading, the new test catches both |
| results file | 75 rows, 49 on one tree and 26 on the other | true; no label twice |
| progress.md | 74 of 75 caught, the first pull request's 12 included; the one missed is the one named | true, recounted |
| progress.md | still to sweep: the three on the endings that round 3's fix added or moved | true. Round 4's two new sites are unswept as well |
| progress.md | round 4: one finding, inside round 3's fix; no other one-time signal | true to that file |
| progress.md | round 4's start; the background runs; the API limit | process notes, not checked |

`review-round4.md`, added in the same range, is that round's own record and was read, not re-verified.

## Findings

- **[severity: fragile]** R/utils.R:2107-2110 and 2122-2129, `.frs_extent_waiting()` — the handlers on `SAVEPOINT` and on `RELEASE` swallow every error, a lost connection included, and that turns a commit that would have failed into one that reports success. RPostgres raises a lost connection once, on the next statement, and then opens a new session. Probed, with the backend ended while a caller's transaction was open:
  - with no call to this function, `DBI::dbCommit()` raises "terminating connection";
  - with cdc2d117's version, the commit returns too, but the function says "could not be counted (terminating connection)";
  - with this version, `SAVEPOINT` takes the error, the table reads as older because its `ALTER` is gone, nothing is said, and `DBI::dbCommit()` returns normally on the new session. The caller's work and the run's are lost. The only trace is the server's own "there is no transaction in progress" at the commit.

  Lost between the count and `RELEASE`, the count is given and the commit again returns normally. It needs a caller's own transaction, an older table, and a connection that drops between the run's last statement and the savepoint, or between the count and the release. Those gaps are very short, so it is rare. link does not meet it: it opens no transaction round its classify call. It is the class of round 4's finding, a lost write that reads as success, and it is new in round 4's fix.

  A form that closes it, probed: in the `SAVEPOINT` handler, keep the error's text unless it is one of the two expected refusals ("transaction blocks", "transaction is aborted"); keep the `RELEASE` handler's text always; and where the count itself did not fail, give the kept text as the reason if a savepoint had been taken or the count was 0. Over 37 runs with a connection closed or lost, 7 changed, each from silence or a bare count to the reason. Over 63 with it up (no transaction, open and aborted; no error, a failed lookup and a failed count), none changed. It still cannot make the commit fail, only say why the work is gone. It reads the server's English text, as the aborted case already does.
  - **Rule:** code-check.md "A guard that fails toward pass"

## The last look at the whole diff, for link

The R changes from the merge base were read again. No bug found that would change link's output or stop a link run.

- The id arm of `.frs_key_match()` and of `.frs_near_river_sql()` builds the text the merge base builds. `near_river_extent` is a new last argument with a default that keeps the old match.
- On the extent arm every id carried on is the streams row's: the cluster rows, the extra-spawning match in the both-ways cluster, and the connected-waterbody clear.
- Refusals over the streams table, the target's columns and its duplicates come before the measures are added and before the overwrite.
- In `frs_habitat_classify()` the rollback runs ahead of the count, so a failed run outside a caller's transaction is counted on a clean connection.
- link's working habitat table meets the count only when an older fresh left it behind; link opens no transaction there, and every state without one was right.

## Notes, not findings

- No test file was run this round, as asked. The probes took about 45 seconds in all, more than the few asked for, on temp tables and light queries.
- Private text: the lines added since cdc2d117 were searched for home paths, addresses, host and port pairs, email addresses, passwords, tokens and session links. Nothing found.

index, diff and changed files read from file
