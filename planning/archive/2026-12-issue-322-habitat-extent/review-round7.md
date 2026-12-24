# Round 7, what changed since round 5's fix (#322)

Tree read: c92ccae8. Scope: the diff from fe816c7c, `planning/` left out, and the whole of each function and script it touches.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under "Mechanisms" (table rows skipped); from the rest, "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 24 headings.
- `code-check-r.md`, 27 headings in full: `on.exit()`; `data-raw/` loading the source tree; tests that silently do not run; `error` against `failed`; `$` partial matching; a driver's value; `paste()` with zero length; two renders of one Rmd (new since round 6); `tryCatch(warning = )`; `expect_message()` and the first condition; `[[` on an atomic vector; `tempfile()`; `information_schema` lookups; editing a script in flight; `pkg::` in a test; `expect_message()`'s value; `system2()`; `Rscript -e`; a `function(...)` mock; `expect_message()` and a trailing `$`; `tryCatch()` nesting its handlers; `c(name = x)`; `read.delim()` quoting; `load_all()` and the `Imports:` floor; Postgres row order; `sort()` and collation; `normalizePath()`.
- `code-check-shell.md`, 4: quoting, shadowed commands, parallel writers, `pipefail`. The diff adds no shell.
- `code-check-spatial.md`, 2: FWA `upstream_route_measure`, an ogr2ogr load's column order. The diff uses no terra, sf or GDAL call.
- The headings not listed name tools the diff does not use. Against round 6's copies, `code-check-r.md` alone has changed.

## 1. The model on the new `.frs_extent_waiting()`

**The reading of `model_head.csv` is right.** The model was run again from the reviewed tree and gave the same file, byte for byte: 121,792 calls, 3,836 distinct paths, half in each language. None raises, none warns, none says two messages.

A call counts as undone when the caller's transaction was good at the start and is lost or aborted at the end. By language:

| | undone | said nothing | a bare count | the count and the failure | "could not be counted" |
|---|---|---|---|---|---|
| English | 1,106 | 0 | 0 | 18 | 1,088 |
| other | 1,106 | 0 | 0 | 18 | 1,088 |

**The changed classifier hides nothing.** It splits one outcome in two, on words that only the new branch writes. All 18 are one failure each, at `SAVEPOINT` or `RELEASE`, so the reason quoted is that failure. The classifier and `judge.R` were also run on four mutants (English):

| change to the function | undone and silent | undone with a bare count |
|---|---|---|
| none | 0 | 0 |
| the count never names the failure | 0 | 18 |
| a failed `SAVEPOINT` not noted | 142 | 2 |
| the two phrases quiet after `saved` too | 88 | 0 |
| the last failure kept, not the first | 0 | 0 |

So zero is a result here, not a blind spot.

What it does not show, none of it a finding:

- **A lost connection is not always the reason named.** 340 of the 1,106 say "could not be counted" for another reason. 332 need two failures in one call, such as a count that fails and then a connection lost at the rollback. The other 8 need the table dropped as well. Keeping the last failure would name the loss in all but 104, and would lose the first reason. Two rare things at once, and a message is still given.
- The quiet cases left are the accepted ones: no transaction open, and a quiet phrase inside the failure's own text.

## 2. The end of the older-table test

The test's own steps, on copies of the function. Two rows stand in for `waits`, answered by text, since no permanent table may be written here; `pg_catalog.pg_am` is the real one.

| version | `on_lost("pg_catalog.pg_am")` | `on_lost(waits)` |
|---|---|---|
| HEAD | passes | passes |
| site "a failed count is said" | **fails** (silent) | passes |
| site "a lost connection is said" | **fails** (silent) | **fails** (bare count) |
| site "a count after a lost connection says so" | passes | **fails** (bare count) |
| site "the count has a savepoint" | **fails** | **fails** |
| fe816c7c | passes | **fails** (bare count) |
| 8278aaaf | **fails** (silent) | **fails** (bare count) |

Both can fail, each on a change the other passes or on the version it was written against. Round 6's first finding is closed. The other four sites on this function pass both, and have their own assertions higher in the test.

The 0.2 s wait is enough: in 15 tries the ended session was gone by the first look, about 0.1 s.

## 3. `data-raw/habitat_extent_link_322.R`

- **Still one input on two codes: yes.** The step that builds the barriers is link's own and calls nothing from fresh. It reads the arm's own copies and the provincial streams, and writes two tables in the arm's own schema. Both arms get the same rows. The classify and connect steps read only one of the two, the barriers. It is outside the timed calls, and runs in the first run of each arm only.
- `barriers_definite_control`, which that step joins, is now copied. Where a source lacks it, the step stops with an error.
- **The resumed run proves its label for `streams_habitat`: yes.** Where the older table is main's own output, equal values alone would prove nothing, because rows left untouched would be equal too. The proof is `n_no_measure`: the columns are added empty, so 0 means every row was written again. The script records it, and stops if the older table already has the measures.
- For `near_river` it proves nothing: see the finding.
- "Every fresh refuses those, main too" holds for the call link makes, which passes no `wsg_code`.
- MORR's recorded result is not touched: its config reads no subsurface flow barriers.

## 4. The sites file

Each of the 67 sites, and the 2 in the schema file, was resolved by the sweep's own rule. All land in the function they name, change the line, and leave a file that parses. The 8 on `.frs_extent_waiting()` match one line each. 20 older sites match several lines and carry an occurrence number, as before.

## Findings

- **[severity: fragile]** data-raw/habitat_extent_link_322.R:18-20 and 174-188 — the header says older habitat **and `near_river`** tables are "classified again: a run resumed over tables from before the measures". The older `near_river` table never reaches fresh: link's classify step drops `streams_habitat_near_river` before it calls `frs_habitat_classify()`. So copying it has no effect, and the resumed run shows nothing about an older `near_river` table. The label in `link_same_input.csv` names `streams_habitat` alone and is right, and the package's own test does take an older `near_river` table through the change. Nothing in fresh or in link's output is wrong. The reach is one sentence in a script, which a reader could take as evidence it is not. Narrow the sentence to the habitat table, or say that link drops the other.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Notes, not findings

- `!saved &&` in the handler has no site in the sweep, and no test reaches it: the test's failed count says "division by zero". Round 6 found no real error that carries a quiet phrase, so it guards a state nobody has reached.
- No test file was run and no file of the repo was changed but this one. The database probes took under 15 seconds: catalog lookups, and sessions of the probe's own that it ended.
- Private text: the added lines were searched for home paths, addresses, ports, email addresses, passwords, tokens and session links. Nothing found.

index, diff and changed files read from file
