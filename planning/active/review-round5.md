# Code-check round 5: branch 385-backlog-sweep-2026-12-20 at 00768e5b

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. No other heading read: the diff has no code.
- `code-check-shell.md`: 3 headings read ("`gh` CLI", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages"), because this round's evidence comes from `gh api` and `gh issue list`. The rest not read (about 95 headings): the diff runs no shell.
- `code-check-r.md`: 0 headings read (about 150 not read). The diff has no R code.
- `code-check-spatial.md`: 0 headings read (about 120 not read). The diff has no spatial code.
- Index, diff and changed files read from file.

## Clean

No issues found.

Round 4's fix (commit 00768e5b) did two things. It cut the gate item from batch 16's Gate sentence, from its `| 16 |` Order row and from #370's body. It also widened the stale-places sentence to name the first tests of `test-link_contract.R` and `test-frs_habitat_connect.R`. Neither change adds a false sentence, and neither contradicts the text around it:

- The changed stale-places sentence is true on both counts. `test-link_contract.R`'s first test, "the list of internals link calls is the four link names", hardcodes four names. `test-frs_habitat_connect.R`'s first test says "link takes the internal through getFromNamespace() and pins its formals in order".
- The cut leaves the three copies of the gate in agreement: the batch 16 Gate sentence, the Order row's gate cell and #370's first gate bullet. No sentence in batch 16 or #370 now asks for the `.frs_run_connectivity()` entry to leave `link_internals.R`. So the Done-when "`test-link_contract.R` passes unchanged" no longer conflicts with any gate item. It also holds by the construction the batch states (U12 below): each export sits beside its internal, `frs_link_internals` is unedited, and the contract test reads only that list.
- I checked that "the workflow keep[s] passing through the change" by reading `.github/scripts/link_tests.R`. `compare` fails on internals only when the PR's text differs from link's **and** from the base's (`shared_diff`). The link-tests run on PR #383 (run 50611813039, conclusion success) logged `internals: differ; ... fresh only: .frs_run_connectivity(...)` for both base and PR, and passed. Exports that leave the list alone keep that state.

Not findings, recorded so a later round does not re-derive them:
- Batch 16's Touches line still lists `tests/testthat/link_internals.R` and `tests/testthat/test-link_contract.R`, and no sentence now gives either file an edit. The line is unchanged from `origin/main`, so this round did not introduce it. `backlog_moves.sh lanes` shows that no other open move names either file, so the extra entries add no CLASH. Whether they stay is the move's call, as the brief says of the other Touches entries.
- `backlog_moves.sh unplaced`, run over the 28 open issues, prints only #385. That is the sweep's own issue, which this PR closes and the 2026-12-20 `**Verified:**` line names as provenance.
- No private text in 00768e5b's added lines: no host, tunnel, port, local env file, private repo or client name.

## Enumeration

(a) Every sentence of batch 16's section (`### 16.`), its `| 16 |` Order row and the whole of `planning/active/umbrella_370.md`. The + lines of fix4.diff are inside these three (umbrella line 9, backlog.md lines 68 and 198). Rows marked **changed** are the four that 00768e5b added or rewrote; the rest of the + lines carry text unchanged since 8dc60607. Evidence was read on 2026-12-20: link at `origin/main` d0ede5ad (cloned read-only into a mktemp directory), fresh at HEAD 00768e5b, and GitHub through `gh`.

| # | where | sentence (shortened) | verdict | evidence |
|---|---|---|---|---|
| U1 | umbrella:1 | If we do it: link calls fresh through exported functions, and the three internals it now reaches gain a contract | TRUE | link `R/`: three `getFromNamespace()` calls on fresh (lnk_config.R:428, lnk_discharge.R:506, lnk_persist_write.R:377) |
| U2 | umbrella:1 | If we never do: link keeps depending on undocumented functions, guarded by a contract test and a workflow | TRUE | no `man/` page for any of the three; `test-link_contract.R` and `.github/workflows/link-tests.yaml` exist |
| U3 | umbrella:3 | This is move 14 of `planning/backlog.md` (#369) | TRUE | Moves row 14 = #370; the 2026-12-05 `**Verified:**` line places #365, sweep #369 |
| U4 | umbrella:3 | Run `/planning-init`: batches are the scope, one phase per batch, one PR | NO FACT | instruction |
| U5 | umbrella:5 | A split piece is filed naming move 14 and placed nowhere; the next sweep folds it elsewhere | NO FACT | procedure; agrees with backlog.md's header |
| U6 | umbrella:9 | #365 is #329's second part, split from move 9 (#354), which pinned the internals with `link_internals.R`, `test-link_contract.R` and the link-tests workflow | TRUE | #354's body (batch 10, #329 and #328); PR #368's files include all three |
| U7 | umbrella:9 | Exporting edits `R/`, `NAMESPACE`, `man/`, `_pkgdown.yml`, which move 9 did not touch | TRUE | PR #368's file list has none of the four |
| U8 | umbrella:9 / backlog:198 | Link reaches three internals (`.frs_habitat_models()` and `.frs_sql_num()` in `R/utils.R`, `.frs_near_river_specs()` in `R/frs_habitat_predicates.R`); three call sites read at link `origin/main` on 2026-12-20 | TRUE | link call sites as in U1; fresh definitions at utils.R:2242, utils.R:232, frs_habitat_predicates.R:389; link's `.lnk_fresh_required_internal_formals()` lists exactly these three |
| U9 | umbrella:9 / backlog:198 | It reached a fourth, `.frs_run_connectivity()` (`R/frs_habitat.R`), until link PR #599 (merged 2026-12-11) moved it to `frs_habitat_connect()` | TRUE | PR #599 mergedAt 2026-12-11T15:02:36Z; its commit b81c98c4 replaces `getFromNamespace(".frs_run_connectivity")` with `fresh::frs_habitat_connect(` in lnk_pipeline_connect.R; the definition is at frs_habitat.R:1568 |
| U10 | umbrella:9 / backlog:198 | `link_internals.R` still lists that fourth, so the lists differ; the link-tests run on PR #383 reports it "fresh only" | TRUE | `origin/main` link_internals.R has 4 entries; run 50611813039 log: `internals: differ; link only: ; fresh only: .frs_run_connectivity(...)` |
| U11 | umbrella:9 / backlog:198 | **changed:** #365's body, `CLAUDE.md`'s seven-formals note, the first test of `test-link_contract.R` (expects four names) and the first of `test-frs_habitat_connect.R` (says link pins its formals) still name it as one link calls | TRUE | #365's body: "link calls four fresh internals ... `.frs_run_connectivity()`"; CLAUDE.md:100 "whose seven formals link pins"; the two tests quoted above |
| U12 | umbrella:9 / backlog:198 | Each export sits beside its internal (name, formals, callers kept), so the contract test and the workflow keep passing, and no other `R/` file moves | TRUE | the contract test reads only `frs_link_internals`; link_tests.R passes on a base and PR that share a diff (read in the code and in run 50611813039, which succeeded) |
| U13 | umbrella:9 / backlog:198 | The exports' formals are pinned in their own test, never in `frs_link_internals`, which `link_tests.R` compares entry by entry with link's list | TRUE | link_tests.R reads `frs_link_internals` from `link_internals.R` and takes the `setdiff()` of the name-and-formals text both ways |
| U14 | umbrella:11 | Touches line | NO FACT | plan; every existing path resolves (`backlog_moves.sh lanes` reads it with no UNKNOWN) |
| U15 | umbrella:15 | Gate: which of the three become exports, which get an `frs_` equivalent (and its name), which link copies | NO FACT | gate; agrees with B15 and O2 |
| U16 | umbrella:15 / backlog:198 | `.frs_sql_num()` is a SQL formatting helper link may be better served copying | TRUE | utils.R:232 formats a number as a SQL literal (test-link_contract.R pins `"500"` and `'Infinity'::double precision`) |
| U17 | umbrella:16 | Not a gate: file link's issue (`.lnk_fresh_required_internal_formals()` drops each export at a `fresh (>=)` floor) and a fresh retirement issue, placed nowhere | NO FACT | build instruction; the function it names exists in link |
| U18 | umbrella:18 | Done when: each of the three exported, given an equivalent or named for link to copy; `test-link_contract.R` passes unchanged; issues filed and linked | NO FACT | criterion; consistent with U12 and no longer contradicted by a gate item |
| U19 | umbrella:20 / backlog:198 | No link open issue or PR names this work (searched `getFromNamespace`, `fresh internals`) | TRUE | `search/issues`, link `is:open`, issue and PR: `getFromNamespace` 0 and 0; `fresh internals` 0 issues and 1 PR, link #652 (the kokanee step: pins fresh v0.61.3, "the pinned internals' formals are unchanged", proposes no export); `frs_habitat_models`, `frs_sql_num` and `frs_near_river_specs` 0 each |
| U20 | umbrella:20 | Waits on no move: shares files with moves 5 (#322), 8 (#325), 10 (#355), 12 (#357); the second to merge brings `main` in | TRUE | `lanes`: CLASH 14 with 5, 8, 10 and 12, FREE 13 14; Moves row 14 waits on `—`; the umbrella issues match Moves rows 5, 8, 10 and 12 |
| U21 | umbrella:20 | It needs none of their code: each export sits beside a pinned internal | TRUE | by construction (U12); `free` lists #370 |
| U22 | umbrella:20 | Nothing here is a defect, so it ranks below each | TRUE | Moves: 14 comes after 5, 8, 10 and 12 |
| U23 | umbrella:24 | table row: #365, "Export the fresh internals link calls, or give link exported equivalents" | TRUE | #365's title, OPEN |
| B1 | backlog:### 16 | `- [ ] Carried by move 14, #370` | TRUE | Moves row 14 |
| B2 | backlog:### 16 | Touches line | NO FACT | as U14; same paths as umbrella:11 |
| B3-B5 | backlog:198 | same as U8, U9, U10 | TRUE | as U8 to U10 |
| B6 | backlog:198 | **changed:** same as U11 | TRUE | as U11 |
| B7 | backlog:198 | Move 9 pinned them with a contract test and the workflow; this batch is #329's second part, split because exporting edits `R/`, `NAMESPACE`, `man/`, `_pkgdown.yml` | TRUE | as U6 and U7 |
| B8 | backlog:198 | same as U16 | TRUE | as U16 |
| B9 | backlog:198 | same as U12 | TRUE | as U12 |
| B10 | backlog:198 | same as U13 | TRUE | as U13 |
| B11 | backlog:198 | The build files link's issue and a fresh retirement issue naming move 14, placed nowhere in this file | NO FACT | build instruction; agrees with U17 |
| B12 | backlog:198 | same as U19 | TRUE | as U19 |
| B13 | backlog:198 | The planned `man/` names follow whatever the gate names the exports | NO FACT | plan; agrees with umbrella:11's parenthesis |
| B14 | backlog:198 | Done when: ... (same as U18) | NO FACT | as U18 |
| B15 | backlog:198 | **changed:** Gate: which of the three become exports, which get an `frs_` equivalent (and its name), which link copies instead | NO FACT | gate; agrees with U15 and O2; the cut clause is gone |
| B16 | backlog:198 | Waits on no move: shares files with moves 5, 8, 10, 12 and needs none of their code | TRUE | as U20 and U21 |
| B17 | backlog:198 | Nothing here is a defect, so it ranks below each | TRUE | as U22 |
| O1 | backlog:68 | `16`, `#370`, "an exported API for the internals link calls: #365", `1` | TRUE | Moves row 14; one member |
| O2 | backlog:68 | **changed:** gate cell: which of the three become exports, which get an `frs_` equivalent, which link keeps its own copy of | NO FACT | gate; agrees with B15 and U15 |
| O3 | backlog:68 | headless `—` | NO FACT | a label |
| O4 | backlog:68 | split from move 9, which pinned the internals link called | TRUE | as U6 |
| O5 | backlog:68 | no defect, so it ranks last | TRUE | among open moves, as the brief scopes it: Order rows 17 and 18 are done moves 15 and 16 |
| O6 | backlog:68 | it needs no other move's code | TRUE | as U21 |

**Counts:** 46 rows (B3-B5 counted as 3): 33 TRUE, 0 FALSE, 0 UNMEASURED, 13 NO FACT. Of the four changed rows, U11 and B6 are TRUE, and B15 and O2 are NO FACT and agree with each other.

**Contradiction check:**
- The gate (U15, B15, O2) says the same in all three places.
- The Done-when (U18, B14) asks nothing the gate or the facts block: "passes unchanged" holds by U12.
- The facts (U8 to U11) state the stale fourth entry without asking for it to be dropped, so no sentence pulls against the Done-when.
- U17/B11's retirement issue is a separate, unplaced issue, not this move's work.
- Result: no contradiction.

(b) Done by construction, not by reading:
- `git diff 8dc60607 HEAD -- planning/backlog.md planning/active/umbrella_355.md planning/active/umbrella_357.md planning/active/umbrella_370.md` is byte-identical (`cmp`) to 00768e5b's hunks for the same paths. `git rev-list 8dc60607..HEAD` is 00768e5b alone. So round 4's verdicts on 8dc60607, and round 3's 88, stand for every sentence the rows above do not replace.
- The live #370 body equals `umbrella_370.md` byte for byte except one trailing newline, which `gh --jq` adds: 4235 bytes against 4234, both ending in `|` and newlines. #355's and #357's live bodies equal their files after trailing newlines are stripped.

planning/active/review-round5.md
