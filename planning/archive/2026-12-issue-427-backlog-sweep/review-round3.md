# Code check, round 3: Backlog sweep 2026-12-30 (#427)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: 3 of 142 headings, the first 20 to 30 lines of each: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A CTE used once can re-run for every outer row", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's". 139 not read.
- `code-check-shell.md`: 3 of 79 headings, the first 20 to 25 lines of each: "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A verification command can be shadowed by a shell function or alias". 76 not read.
- `code-check-spatial.md`: 4 of 103 headings: "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "FWA `upstream_route_measure` misses the next segment's start". 99 not read.
- `code-check.md`: 15 of 39 headings: the prose of all 14 under `## Mechanisms` (table rows skipped, very long lines cut at 700 to 900 characters), and "Documentation Staleness". 24 not read.
- Index, diff and changed files read from file.

## Claims

"Run" means run in this round on a local fwapg, session temp tables aside a read. bcfishpass was read at its `main`, commit ff36d9f4. "Read" means the code or the live issue was read in this round.

### #428, the two texts round 2 changed

| claim | source | verdict |
|---|---|---|
| the queries for bull trout, chinook, coho, steelhead and westslope cutthroat hold the step | all eight species queries fetched and searched: `_bt.sql:178`, `_ch.sql:189`, `_co.sql:192`, `_st.sql:187`, `_wct.sql:189`, the same expression and the same 10 m; chum, pink and `horsefly_sk.sql` have none | held |
| each reads spawning in one watershed group only | the same statement in each ends `AND st.watershed_group_code = :'wsg'` (`:182`, `:192`, `:195`, `:190`, `:192`) | held |
| its sockeye query does not hold it | `_sk.sql` calls `FWA_Upstream()` once, with no confluence arm | held |
| fresh's check has no group filter | `.frs_cluster_up_pred()` and its four uses: none names the group | held |
| `parameters_fresh.csv` clusters sockeye too | the csv: `cluster_rearing` TRUE for SK. SK and KO spawning goes another way, since both have a lake rearing rule, so kokanee never reaches this check on the bundled rules | held |
| the `subpath()` section of the research file describes the unguarded step | read | held |
| the comments named in the two test files | `test-frs_connectivity_wsg.R:106-109` and `:404-405`, `test-frs_cluster.R:241-242`; a search for the step's words over tests, `R/`, `man/`, `vignettes/`, `research/` and `data-raw/` finds no other that describes the empty code | held |
| no test fails to say so | with the guard in a scratch copy: `test-frs_cluster.R`, `test-frs_connectivity_wsg.R`, `test-frs_habitat_connect.R` and `test-frs_bucket_connected.R` pass; only `test-sql_baseline_323.R` fails, on 5 records | held |
| the text the task lists is all that a guard makes false ("That is ...") | finding 1 | false |
| the live body and the plan's copy agree | compared line by line | held |

### #428, the rest

| claim | source | verdict |
|---|---|---|
| the problem paragraph | the installed 4-argument body, and `''` / `100` to `200`, to `900.1` with no local code, and to `100.3`: TRUE, NULL, FALSE | held |
| the table's three rows, both directions | run: kept, removed, removed | held |
| the guard: one edit, both directions | run: the first row becomes removed in both; a true parent-stream case (`100.300000` at 0 m, spawning on `100.500000`) stays kept | held |
| 3,754 segments, 3,456 of edge type 1450; the 7 groups; `999` sorts above | run | held |
| only LFRA in one stored build, and none of 19 rests on the step | not read again; rounds 1 and 2 each did | not re-checked |
| the downstream check is another statement; the statement is frozen in `test-sql_baseline_323.R`; `frs_habitat_connect()` runs it, and link calls that | read | held |
| not covered: a side line whose code has several labels | `subpath(wscode, 0, -1)` | held |

### Batch 29, `planning/backlog.md`

| claim | source | verdict |
|---|---|---|
| verified 2026-10-28; "not read, only probed"; "in a synthetic fixture rather than in production" | the research file | held |
| same codes on two lines: FALSE in the 8-argument call, TRUE in the 4-argument form | both installed bodies | held |
| the counts (3,754; 35 groups; 3,456; all but 3 off the main line; 7 groups, `999` left out) | run | held |
| 10 m is `confluence_m`'s default; the statement counts such spawning where its row has a local code; several groups widen it | the code and the 4-argument body | held |
| `100` at 0 m kept; at 1,000 m or on `100.300000` removed; `999.1` TRUE | run | held |
| the statement is not changed here; the fix is an issue of its own, which the plan names | #428, open. Its first task may decide against a fix: finding 2 | held, with that condition |
| 4-, 10- and 11-argument forms; the 11-argument body where the codes differ; an equal local code; a missing one | the installed bodies | held |
| `CLAUDE.md`'s note and the `.frs_stream_guards()` comment hold for some forms and codes only | both read against the bodies of `fwa_upstream` | held |
| `frs_barriers_minimal()` passes `include_equivalents` and `tolerance` | `R/frs_barriers_minimal.R`, the DELETE | held |
| 144 `.bkt_seg()` calls, none with a second blue line on the default code | parsed: 144 in 5 files; every call on the default code is on the default line | held |
| fixtures built another way are still to be read | the text says so and claims nothing more | held |
| the new script, its log folder, "Done when" and Touches agree | read together; `lanes` parses the paths | held |

### Batch 28's changed sentences, the Verified paragraph, both Moves rows, the Order row, the singles list

| claim | source | verdict |
|---|---|---|
| PR #426 merged on 2026-12-29; link#687 open; the helper file exists | read | held |
| two subfolders, since both stamps have one name; what is left for the move | not run again; rounds 1 and 2 did | not re-checked |
| 15 open issues, #423 the one unplaced | 16 open now, #428 filed since | held |
| the waits of move 13 and the #265 single | not read again | not re-checked |
| move 22 waiting, move 23 open in lane A | `list`; `lanes` reads `FREE` for all three pairs | held |
| Order 29: two wrong sentences, and two places that repeat a third | the research file, `CLAUDE.md`, `R/utils.R` | held |
| the tracks | the seven issues are open; labels not read again | held in part |
| `backlog_edits.py` makes the committed file | run on `origin/main`'s copy: byte for byte | held |

### #423's added section and `findings.md`

| claim | source | verdict |
|---|---|---|
| the third task's answer and its counts | run | held |
| "#428 has the fix; this issue corrects the file only" | #428 holds the question first and the fix second: finding 2 | held, with that condition |
| none of the 144 calls puts two blue lines on one code | parsed within each test block: none, on any code | held |
| `findings.md`: the sentence added on the five queries, the one group and the sockeye query | the queries | held |

No credential, host name or home path was found in the added text.

## The mechanism behind round 2's findings

The step was read as a string and not as a rule. "bcfishpass has the same expression" was taken for "bcfishpass has the same rule", and "one edit in one function" for "one place says this". Both follow from searching for the step's own text. The search finds each copy of the expression and misses what bounds it (the filter on the next line, the species whose query has none) and what restates it in other words. Round 2's fix was built the same way: its list of text to correct holds the places that name the empty code or the boost, and leaves out the places that say fresh follows bcfishpass's rule.

Every place in the diff and in the three live bodies that rests on such a reading:

| place | what it takes as whole | verdict |
|---|---|---|
| #428, first task, and its copy in `task_plan.md` | the five queries' step is fresh's step | held now: species, group and sockeye are said |
| #428, second task: one edit reaches both directions | one place writes the statement | held: one definition, four uses, run |
| #428, fourth task: the statement is one frozen in one test | no other test pins it | held: run with the guard |
| #428, fifth task: "That is ..." | the places that name the step are all that describe it | **false: finding 1** |
| #428, fifth task: "If guarded" | only a guard leaves text to correct | **incomplete: finding 2** |
| #428, sixth task: link's suite and an LFRA run | link reaches the check through `frs_habitat_connect()` | held |
| #428, "Not covered" | the guard's edge | held |
| #423, "#428 has the fix" | a fix follows | holds only if #428 guards: finding 2 |
| #423, 144 calls | `.bkt_seg()` is one of several ways a fixture is built | held: the text says the others are unread |
| #420 | no text of this kind | not reached |
| batch 29: the fix is an issue of its own, and "Done when ... names the issue for the fix" | a fix follows | holds only if #428 guards: finding 2 |
| batch 29: the note in `CLAUDE.md` and the comment in `R/utils.R` are the copies of the third statement | the claim was searched, not only its words (round 2) | held |
| batch 28 | no text of this kind | not reached |
| `findings.md`: "a rule fresh follows for parity: the same expression ... is in five" | the same reading | held now, by the sentence added after it |
| `task_plan.md`, "Decided at the gate": "part of the clustering rule fresh follows for parity" | the same reading, unbounded | held: it points to the issue, which has the bounds |
| `review-plan.md`, item 3 | the same reading | a record of that review; no change needed |

## Findings

- **[severity: fragile]** issue #428, "Proposed", fifth task (its copy in `planning/active/task_plan.md`, "If guarded: correct the text ...") — The list is closed ("That is ...") and leaves out the text that says fresh follows bcfishpass here. A guard makes the upstream check differ from bcfishpass for the five species, whose queries have no guard, and three places then say something false. `frs_habitat_connect()`'s help counts "Three differences no argument removes" between its rearing check and bcfishpass's (`R/frs_habitat.R:1067-1074`, and `man/frs_habitat_connect.Rd`). `research/bcfishpass_known_habitat.md:69` gives the same three. `data-raw/parameters_fresh.R:19-22` says the rearing clusters run "as their `load_habitat_linear_<sp>.sql` runs them", spawning "upstream of the cluster or of the stream it joins within 10 m" included. The first is public help for the function link calls. With the guard in, no test of those files fails, so a session that works the list as written ships help that undercounts the differences. Add the three places to the task.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** issue #428, first and fifth tasks, against batch 29 (`planning/backlog.md:332`) and #423's added section — The three texts agree on who does what, but not on whether a fix will come. Batch 29's "Done when" has move 23 write a research file that "names the issue for the fix", and #423 says "#428 has the fix". #428 can decide to "keep the rule as it is and say so in the help", and its task to correct the text runs only "If guarded". If the rule is kept, #428 closes with the research file still naming it as the fix, and a reader who sees a closed issue takes the step as fixed, then builds a fixture on a one-label code below 10 m that passes for the wrong reason. That file exists to stop exactly that. One clause in #428's first task closes it: if the rule is kept, say so in the research file as well as in the help. Batch 29 needs no change.
  - **Rule:** none

Neither finding makes a line of `planning/backlog.md` false.
