# Round 6, the count's savepoint enumerated again (#322)

Tree read: fe816c7c.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under "Mechanisms" (table rows skipped); from the rest, "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 24 headings.
- `code-check-r.md`, 26 headings in full: `on.exit()`; `data-raw/` loading the source tree; tests that silently do not run; `error` against `failed`; `skip_if_not()`; `expect_gt()` and `info`; `$` partial matching; a driver's value; `::text` spelling; `paste()` with zero length; `sort()` and collation; `tryCatch(warning = )`; `match()` and NA; `expect_message()` and the first condition; `expect_false(identical())`; `[[` on an atomic vector; Postgres row order; `sprintf("%g")`; float formatting; `information_schema` lookups; editing a script in flight; `pkg::` in a test; `expect_message()`'s value; a `function(...)` mock; `expect_message()` and a trailing `$`; `tryCatch()` nesting its handlers.
- `code-check-shell.md`, 6: bash 3.2 traps, parallel writers, `mktemp`, shadowed commands, `grep -c`, a failed `cd`. The diff adds no shell.
- `code-check-spatial.md`, 1: FWA `upstream_route_measure`. The diff uses no terra, sf or GDAL call.
- The headings not listed name tools the diff does not use. The five files are byte for byte those of round 5.

## Was round 5's set of states complete

No. Its product lacked seven things, all added here:

- measures another connection committed, which is what `frs_habitat(workers > 1)` does: they outlive the caller's transaction;
- a caller's aborted transaction whose connection is then lost;
- an error from the server, not only from the client, at `SAVEPOINT`, `ROLLBACK TO` and `RELEASE`;
- errors at several statements in one call;
- an error whose text holds one of the two quiet phrases;
- a server that words its messages in another language;
- a lost connection that does not come back.

## How it was run

- **On the database, 620 runs** of the function at HEAD, from an `on.exit()`, on session temp tables: 536 with the connection up (480 = 5 transaction states x 6 tables x 8 places x 2 endings, 40 under `frs_habitat()`'s handler, 16 with a quiet phrase in the error), 4 with it closed, and 80 with it ended before one of the five statements (4 transaction states x 4 tables). "Committed by another connection" was put in by replacing the lookup's and the count's text, since no permanent table may be written.
- **Without the database, a model** of the server's transaction, savepoint and session states, with the shipped function running on it: 4 transaction states x 4 tables x who committed the measures x 4 or 5 kinds of failure at each of the five statements x reconnects or not x English or not. That is a grid of 121,792 calls and 2,566 distinct paths, 1,283 in each language.
- The model was held to the database: 572 of the 620 runs have a case in it, and message and state after agreed in all 572. The other 48 are the 40 under the handler, the 4 closed, and 4 temp tables that went with their session.

The run's own error reached the caller in all 324 database runs that ended by one. There was never more than one message, no R warning, and no raise in any path of the model.

## Table A. Every outcome that is not the right one

Everything not listed was right: the count where rows wait, silence where none do, the reason where the count failed, silence in a caller's aborted transaction, and an open transaction left open with the caller's savepoint in place.

| state | outcome | what is right | reach |
|---|---|---|---|
| caller's transaction, connection lost at `SAVEPOINT`, rows wait and the measures were committed by another connection | the count only; the caller's `dbCommit()` returns, its work is gone | the loss as well | finding 2 |
| the same, a table the new session does not have | "could not be counted (relation does not exist)" | the lost connection as the reason | a temp table only. The loss is not named, a message is given |
| caller's transaction, lookup or count fails with a quiet phrase in its text | nothing; no `ROLLBACK TO`, the transaction stays aborted, the commit undoes the run | the reason, and the rollback | not reachable found: see below |
| no transaction, the same failure | nothing | the reason | the same |
| no transaction, any error but the expected one at `SAVEPOINT`, no row waits or the measures were never added | "could not be counted", though it was | nothing | a connection lost at that moment. Loses nothing |
| caller's transaction, `RELEASE` or `SAVEPOINT` refused by the client alone | "could not be counted", though it was; after `RELEASE`, one savepoint left, which a commit closes | the count, or nothing | needs a connection that refuses one statement and serves the next. Loses nothing |
| caller's aborted transaction, then the connection is lost | a message | either | two failures at once. Loses nothing |
| server not in English, no transaction, no row waits or the measures were never added | "could not be counted (the refusal, translated)" | nothing | finding 3 |
| server not in English, caller's aborted transaction | "could not be counted (the refusal, translated)" | nothing | as before this commit. Loses nothing |

**The quiet phrases.** The live runs used a failed cast of the text `transaction blocks`. No real error of these two queries was found that carries one: the server uses the first for statements that need a transaction, and the second only when the transaction was aborted before the statement. The table name cannot carry one, since `.frs_validate_identifier()` refuses a space. So it needs a table whose own code raises such a text. It would lose the caller's work, not only a message, so it is worth closing if the function is touched again: with a savepoint taken neither refusal is expected, so the handler need keep quiet only while `saved` is not `TRUE`. In the model that removes every such loss.

**Another language** could not be set on the session (the server has no such locale), so it is from the model alone.

## Is it right by construction

Nearly. Statement by statement, what can still fail unheard:

| statement | unheard |
|---|---|
| `SAVEPOINT` | a failure here is dropped when the count is above zero (the `else if`): finding 2 |
| the lookup, the count | only a failure whose text holds a quiet phrase |
| `ROLLBACK TO` | nothing: it runs only once a failure is noted, and that one is said |
| `RELEASE` | nothing in practice. "Aborted" here would follow a count whose failure was kept quiet, the row above |
| any of the five | an interrupt, which is not an error, so no handler here sees it |

The exits:

- **Silent:** right in every reachable state, because every failure but the two phrases sets `failed`.
- **The count:** right about the rows; it can hide a lost connection (finding 2).
- **"Could not be counted":** always follows a real failure, though not always the count's own.
- **An error:** none in 2,566 paths. One call after the queries is not guarded: `trimws(failed)` raises on text that is not valid UTF-8. No server message that reaches it that way was found.

## Table B. Sentences changed since 8278aaaf

| where | sentence | verdict |
|---|---|---|
| R/utils.R roxygen | a caller's aborted transaction is not said: it takes the `ALTER` back with it | true |
| R/utils.R roxygen | in a caller's good transaction the count is under a savepoint, so its failure does not abort it | true |
| R/utils.R roxygen | a connection lost there is said too | **not always: finding 2** |
| R/utils.R roxygen | RPostgres raises that once and then opens a new session, on which the caller's commit succeeds with nothing to commit | true, probed |
| R/utils.R roxygen | every query is inside a `tryCatch()` | true: five of five |
| R/utils.R comment | every statement below reports to this one handler | true |
| R/utils.R comment | two refusals are expected and kept quiet | true on a server in English; kept by their text, so finding 3 |
| R/utils.R comment | only the savepoint failed: the count stands | true of the count; it is where finding 2 sits |
| test comment | a connection lost inside a caller's transaction is said | **the test does not show it: finding 1** |
| test comment | the next statement opens a new session, on which the caller's commit succeeds | the next one raises, the one after it runs on the new session. The commit is not in the test |
| sites file, changed row | the pattern is in `R/utils.R` once; the change is caught | once: true. By reading, the older table counted outside a transaction catches it |
| sites file, new row | "a lost connection is said" | the pattern is there once; **the test does not catch it: finding 1** |
| progress.md | 951 runs, one finding, inside round 4's fix | true to that file |
| progress.md | one handler, which keeps only the two expected refusals quiet | true of the handler; the `else if` drops one more |
| progress.md | eight sites on `.frs_extent_waiting()` still to sweep | true: eight rows name it |
| review-round5.md | its counts | its products add up (840, 21, 90, 951, 317, 168, 120, 37, 63). Its probes were not repeated one by one |

## Findings

- **[severity: fragile]** tests/testthat/test-habitat_extent_322.R:565-574 — the new test does not see the defect it was written for. Its table is a temp table, so it goes with the lost session, the count on the new one fails with "relation does not exist", and any version says "could not be counted". Probed with the test's own steps: 8278aaaf, and HEAD with the new site's mutation (`error = function(e) FALSE`), both give that message, so the test passes on both and the site "322x a lost connection is said" will come back as not caught. The code is right here; the guard on it is empty. It needs a permanent table that lacks the measures. `pg_catalog.pg_am` serves: every database has it and it is only looked up. Probed with it, the two are silent and HEAD names the terminated connection. Match "terminating connection", not "could not be counted".
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** R/utils.R:2133-2136, `.frs_extent_waiting()` — the `else if (n > 0) failed <- NULL` drops a connection lost at `SAVEPOINT` whenever the new session finds rows waiting. In a caller's transaction the caller then reads a plain count, `DBI::dbCommit()` returns, and its own uncommitted work is gone. Probed: the count, "commit returned", the caller's table gone. The new sentence "A connection lost there is said too" does not hold there. It needs all of these: the caller's own transaction round `frs_habitat(workers > 1)`, a habitat table from an older release with rows still waiting, and that connection dropping. The drop is less unlikely than in round 5's finding, because the caller's connection sits idle in its transaction while the workers run and `SAVEPOINT` is the first statement after. The run's own rows are safe, since the workers committed them. What is lost unsaid is what the caller wrote before the call. link opens no such transaction. Either say both, the count and the savepoint's failure, or narrow the sentence. Dropping the branch also closes it, at the price of no count when a connection is lost outside a transaction, and no count at all on a server not in English.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/utils.R:2110-2115, `.frs_extent_waiting()` — on a server whose `lc_messages` is not English, the refusal of `SAVEPOINT` outside a transaction is not recognised, so an ordinary run that leaves no row waiting, or is refused before the measures are added, ends by saying its rows "could not be counted". 8278aaaf was silent there. From the model, not from a server. Nothing is lost but a true silence, and where rows wait the count is still right. It needs such a server and an older table, so it is rare, and English is what the `docker/` database gives.
  - **Rule:** code-check.md "A proxy is not the property"

## Notes, not findings

- No test file was run and no file of the repo was changed but this one. The database probes took about 35 seconds, on temp tables and catalog lookups.
- Private text: the lines added since 8278aaaf were searched for home paths, addresses, host and port pairs, email addresses, passwords, tokens and session links. Nothing found.

index, diff and changed files read from file
