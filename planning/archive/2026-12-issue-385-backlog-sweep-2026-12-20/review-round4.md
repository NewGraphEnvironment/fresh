# Code-check round 4: backlog sweep (#385), branch diff `origin/main...HEAD`

## Checklist read

- code-check-infra.md: in full (no section applies: the diff holds no IaC, compose, cloud-init or SQL it runs).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. 0 other headings read: the diff holds no code and no security, spreadsheet or PDF material.
- code-check-shell.md: 1 heading read ("`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`"), because this round's evidence comes from `gh api` searches. The other headings were not read: the diff holds no shell code.
- code-check-r.md: 0 headings read (no R in the diff). None read.
- code-check-spatial.md: 0 headings read (no spatial code). None read.
- index, diff and changed files read from file.

## What was checked

- **(b), by construction.** `git diff c7433af2 HEAD -- planning/backlog.md planning/active/umbrella_355.md planning/active/umbrella_357.md planning/active/umbrella_370.md` is byte-identical (`cmp`) to the hunks of `fix3.diff`, from its first `diff --git` line on. `umbrella_355.md` and `umbrella_357.md` have no hunks. The working tree is clean. The live bodies of #355, #357 and #370 (`gh issue view --json body`) are byte-equal to the three files, trailing newline aside. So the only sentences changed since round 3's enumeration are the + lines of 8dc60607, and round 3's verdicts for every other sentence still stand.
- **Parser.** Read-only verbs on the checkout's `planning/backlog.md`: `list` and `free` return rc 0, with no `REFUSE` and no `WARN`. `free` lists moves 5, 8, 12 and 14. In `lanes`, move 14 clashes with 5, 8, 10 and 12 and is FREE with 13. The `| 16 |` Order row still has 9 `|`-separated fields, the same as row 15. 8dc60607 changed no Moves row and no `**Touches:**` line, so what `lanes` reads did not move.
- **link at `origin/main`** (fresh clone into a mktemp directory, d0ede5ad, 2026-12-20): `grep -rn getFromNamespace R/` finds three call sites: `.frs_near_river_specs` (`R/lnk_discharge.R:506`), `.frs_sql_num` (`R/lnk_persist_write.R:377`) and `.frs_habitat_models` (`R/lnk_config.R:428`). `fresh:::` appears in `R/` only in comments. `.lnk_fresh_required_internal_formals()` lists those three, and its comment says `lnk_pipeline_connect()` reached `.frs_run_connectivity` until it called the exported `frs_habitat_connect()`.
- **link PR #599:** MERGED 2026-12-11T15:02:36Z, merge commit ac4fc431. In its first parent, `R/lnk_pipeline_connect.R:101` reads `getFromNamespace(".frs_run_connectivity", "fresh")`; at the merge, line 126 calls `fresh::frs_habitat_connect(`.
- **link-tests run 50611813039** (pull_request, head `382-lake-adjacent-materialize` = PR #383, success): both its base and its PR log lines read `internals: differ; link only: ; fresh only: .frs_run_connectivity(conn, table, habitat, species, params, params_fresh, verbose)`.

## Findings

- **[severity: fragile]** planning/backlog.md:198 (the batch 16 paragraph: its `Done when:` and its `Gate:` sentences) and planning/active/umbrella_370.md:16 and :19, which are the live body of #370 (the second gate bullet and `**Done when:**`). Round 3's fix (commit 8dc60607) added the gate item "whether `.frs_run_connectivity()` leaves `link_internals.R`", but left the Done-when line saying "`test-link_contract.R` passes unchanged". The two cannot both hold if the gate answers yes. `tests/testthat/test-link_contract.R:7-10` hardcodes `want <- c(".frs_run_connectivity", ".frs_habitat_models", ".frs_near_river_specs", ".frs_sql_num")` and asserts `expect_identical(sort(names(frs_link_internals)), sort(want))`. Removing the entry from `link_internals.R` therefore fails that test unless the test itself is edited, and then the move can never meet its own Done-when as written. The same yes answer also reaches `tests/testthat/test-frs_habitat_connect.R:6-11` ("link takes the internal through getFromNamespace() and pins its formals"; the test is ".frs_run_connectivity keeps the formals link pins"). That file is on batch 11's Touches, not batch 16's, and batch 16 does not name it among the places that still describe `.frs_run_connectivity()` as pinned by link. There is no lane consequence, because moves 10 and 14 already CLASH on other files. The planning session for move 14 would meet the conflict at its gate with a Done-when that rules out one of the gate's answers. Fix: make Done-when conditional on the gate (for example, "`test-link_contract.R` passes, edited only to drop an entry the gate removes"), and name `test-frs_habitat_connect.R` beside the other stale places, in backlog.md and in #370's body.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

Every sentence on an added line of 8dc60607 (`fix3.diff`), split into sentences. NO FACT is round 3's category for a statement of intent or a gate question, which asserts nothing that can be measured.

| # | where | sentence (abridged) | verdict | evidence |
|---|---|---|---|---|
| 1 | #370 / umbrella_370.md:1 | If we do it: link calls fresh through exported functions, and the **three** internals it now reaches with `getFromNamespace()` gain a stated contract. | TRUE | link `grep -rn getFromNamespace R/`: 3 call sites (above) |
| 2 | umbrella_370.md:1 | If we never do: link keeps depending on undocumented functions, guarded by a contract test and a workflow. | TRUE | `tests/testthat/test-link_contract.R` and `.github/workflows/link-tests.yaml` exist on HEAD |
| 3 | umbrella_370.md:9 | #365 is the second part of #329, split from move 9 (#354), which pinned the internals link reached with `link_internals.R`, `test-link_contract.R` and the `link-tests` workflow. | TRUE | #365 body: "This issue is the second part"; Moves row 9 = #354; `git log -- tests/testthat/link_internals.R`: 712d297c 2026-12-04 "Pin the four fresh internals link calls" |
| 4 | umbrella_370.md:9 | Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which move 9 did not touch. | TRUE | `gh pr view 368 --json files`: none under `R/`, `man/`, nor `NAMESPACE` or `_pkgdown.yml` |
| 5 | umbrella_370.md:9 | Link reaches three: `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`); its three call sites were read at link's `origin/main` on 2026-12-20. | TRUE | link clone d0ede5ad; fresh `R/utils.R:232` (`.frs_sql_num`), `:2242` (`.frs_habitat_models`), `R/frs_habitat_predicates.R:389` (`.frs_near_river_specs`) |
| 6 | umbrella_370.md:9 | It reached a fourth, `.frs_run_connectivity()` (`R/frs_habitat.R`), until link PR #599 (merged 2026-12-11) moved it to the exported `frs_habitat_connect()`. | TRUE | PR #599 mergedAt 2026-12-11T15:02:36Z; `lnk_pipeline_connect.R` before :101 `getFromNamespace(".frs_run_connectivity")`, after :126 `fresh::frs_habitat_connect(`; fresh `R/frs_habitat.R:1568` |
| 7 | umbrella_370.md:9 | `link_internals.R` still lists that fourth, so the two lists differ today; the `link-tests` run on PR #383 reports it as "fresh only". | TRUE | HEAD and origin/main `link_internals.R:14` list `.frs_run_connectivity`; run 50611813039 log: "fresh only: .frs_run_connectivity(...)" |
| 8 | umbrella_370.md:9 | #365's body and `CLAUDE.md`'s note on `.frs_run_connectivity()`'s seven formals still name it as one link pins. | TRUE | #365 body line 5 lists it among the four link calls; CLAUDE.md:100 "whose seven formals link pins"; `R/frs_habitat.R:1568-1570` has 7 formals |
| 9 | umbrella_370.md:9 | Each export is a new function beside its internal, which keeps its name, formals and callers, so the contract test and the workflow keep passing, and no other `R/` file moves. | TRUE | by construction, for an export: a new function changes neither `link_internals.R` nor the internal. (Removing an entry, the gate's other question, is the finding.) |
| 10 | umbrella_370.md:9 | The exports' formals are pinned in their own test, never added to `frs_link_internals`, which `link_tests.R` compares entry by entry with link's list. | TRUE | `.github/scripts/link_tests.R:143-147`: `setdiff` both ways over `internals_text()` |
| 11 | umbrella_370.md:15 | Gate: which of the three become exports as they are, which get an `frs_` equivalent, and which link copies. | NO FACT | gate question |
| 12 | umbrella_370.md:15 | `.frs_sql_num()` is a SQL formatting helper link may be better served copying. | TRUE | `R/utils.R:232-236` formats a number as a SQL literal |
| 13 | umbrella_370.md:16 | Whether `.frs_run_connectivity()` leaves `link_internals.R`, now that link no longer calls it. | TRUE | "no longer calls": link `grep -rn frs_run_connectivity R/ tests/` finds only the comment at `lnk_preflight_fresh.R:231` |
| 14 | umbrella_370.md:19 | Done when: each of the three is exported, has an `frs_` equivalent or is named for link to copy; `test-link_contract.R` passes unchanged; the two issues are filed and linked. | **FALSE** (if the gate answers yes) | `test-link_contract.R:7-10` hardcodes the four names; see Findings |
| 15 | backlog.md:68, Order row 16, gate cell | which of the three become exports...; whether `.frs_run_connectivity()`, which link no longer calls, leaves `link_internals.R` | TRUE | as rows 5 and 13 |
| 16 | backlog.md:68, why-here cell | split from move 9, which pinned the internals link called | TRUE | as row 3 |
| 17 | backlog.md:68, why-here cell | no defect, so it ranks last | TRUE | move 14 is the last open row in Moves; the Order rows below it (17, 18) are batches of done moves 15 and 16. Wording carried from before 8dc60607 |
| 18 | backlog.md:68, why-here cell | it needs no other move's code | TRUE | Moves row 14, waits on `—`; `free` lists 14 |
| 19 | backlog.md:198 | #365: link reaches three...; its three call sites were read at link's `origin/main` on 2026-12-20. | TRUE | as row 5 |
| 20 | backlog.md:198 | It reached a fourth... until link PR #599 (merged 2026-12-11)... | TRUE | as row 6 |
| 21 | backlog.md:198 | `link_internals.R` still lists that fourth...; the run on PR #383 reports it as "fresh only". | TRUE | as row 7 |
| 22 | backlog.md:198 | #365's body and `CLAUDE.md`'s note... still name it as one link pins. | TRUE | as row 8 |
| 23 | backlog.md:198 | Move 9 pinned them with a contract test and the `link-tests` workflow; this batch is #329's second part, split from move 9 because exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`. | TRUE | as rows 3 and 4 ("them" = the four, pinned in 712d297c) |
| 24 | backlog.md:198 | `.frs_sql_num()` is a SQL formatting helper link may be better served copying. | TRUE | as row 12 |
| 25 | backlog.md:198 | Each export is a new function beside its internal... keep passing... no other `R/` file moves. | TRUE | as row 9 |
| 26 | backlog.md:198 | The exports' formals are pinned in their own test... `link_tests.R` compares entry by entry. | TRUE | as row 10 |
| 27 | backlog.md:198 | The build files link's side as its own issue in link, and a fresh retirement issue naming move 14, placed nowhere in this file. | NO FACT | build instruction |
| 28 | backlog.md:198 | No link open issue or pull request names this work (searched `... is:open getFromNamespace` and `fresh internals`). | TRUE | `search/issues` `repo:NewGraphEnvironment/link is:open getFromNamespace`: 0. `"fresh internals"`: 1, link PR #652 (a kokanee lake-adjacent step), which says only that the pinned internals' formals are unchanged and does not propose exporting them. Wording carried from before 8dc60607 |
| 29 | backlog.md:198 | The planned `man/` names follow whatever the gate names the exports. | NO FACT | plan statement |
| 30 | backlog.md:198 | Done when: each of the three...; `test-link_contract.R` passes unchanged; ... | **FALSE** (if the gate answers yes) | as row 14 |
| 31 | backlog.md:198 | Gate: which of the three...; and whether `.frs_run_connectivity()` leaves `link_internals.R` now that link no longer calls it. | TRUE | as row 13 |
| 32 | backlog.md:198 | Waits on no move: it shares files with moves 5, 8, 10 and 12, and needs none of their code... | TRUE | `lanes`: 14 CLASHes with 5, 8, 10 and 12 and is FREE with 13; Moves row 14 waits on `—` |
| 33 | backlog.md:198 | Nothing here is a defect, so it ranks below each. | TRUE | Moves: 14 sits after 5, 8, 10 and 12 |

**Counts:** 33 sentences: 28 TRUE, 2 FALSE (rows 14 and 30, one defect written twice: the finding), 0 UNMEASURED, 3 NO FACT.

**(b):** the HEAD-vs-c7433af2 diff of `planning/backlog.md` and the three umbrella files equals 8dc60607's hunks byte for byte, and the three live bodies equal their files. So round 3's 88 verdicts stand for every sentence these 33 rows do not replace.

No private text in the added lines: no host, tunnel, port, local env file or private repo. link is PUBLIC (`gh repo view`).
