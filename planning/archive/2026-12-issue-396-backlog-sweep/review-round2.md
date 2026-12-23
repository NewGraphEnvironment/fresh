# Code review, round 2

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms` (their `|` table rows skipped), and "Documentation Staleness". The other 24 H3 sections not read.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: index only, none of their sections read. The diff has no R, shell or spatial code.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:229 — "One statement in the issue is wrong: `frs_default_cols()` does have an entry that matches `observations` ..." is no longer true of #390. This branch corrected that statement in the issue's body (task_plan.md, Phase 2, ticked). The body now reads: "whose `obsrvtn_events` entry is stale, and its test (the entry below it already matches `observations`, and the table has all ten columns it names)" (`gh api repos/NewGraphEnvironment/fresh/issues/390`).
  - **Why it matters:** the plan session reads the issue and this line together. It is told to distrust a statement in the issue that is now right, and it will look for an error that is not there. The facts after the colon hold; only "One statement in the issue is wrong" is stale. #398 does not carry the clause. findings.md and task_plan.md do, as records of what was found before the correction, and need no change.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:245 — "`test-utils.R`, the two `near_river` test files and `data-raw/rear_wetland_floor_check.R` call one each" is wrong for two of the four. At `origin/main`, `tests/testthat/test-utils.R` calls two of the three internals: `.frs_habitat_models()` 8 times and `.frs_sql_num()` 9 times. `data-raw/rear_wetland_floor_check.R` also calls two: `.frs_habitat_models()` at line 76 and `.frs_sql_num()` at line 112. The two `near_river` files do call one each (`.frs_near_river_specs()`), and `R/frs_habitat_classify.R` does call two.
  - **Why it matters:** the sentence tells the build which files change when an internal folds into its export. Read as written, `test-utils.R` has nothing to do with `.frs_sql_num()`, yet it holds the pin #387 gives as a reason to keep that internal ("one test pins its answers for a vector and a missing value", which is `test-utils.R`'s "handles every input shape it receives"). The Touches line already lists both files, and the likely outcome (that internal stays) is unaffected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:229 and planning/active/umbrella_17.md:19 (filed as #398) — the clause round 1's fix added, "(link's override files are keyed on the first; this batch does not touch them)", is too wide. This sentence was already changed once. Only link's observation override files carry `observation_key`. Reading the header of each CSV under `inst/extdata/configs/*/overrides/` at link's `origin/main`: 3 of 18 in `default` (`observation_exclusions.csv`, `observation_exclusions_link.csv`, `observations_link.csv`) and 1 of 15 in each of `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` (`observation_exclusions.csv`). The rest use other keys, such as a crossing id, a CABD id, a blue line and measure, or a watershed group.
  - **Why it matters:** the same sentence says the key changes between source refreshes, so as written it says every link override can stop matching on a refresh. "link's observation override files" is true. Batch 19's own work is not affected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found true

- **Round 1's other fixes:** batch 20's sentence on "A second instance", its first gate option, the matching line in #398 and the sentence in #389's body all agree with `docker/README.md` on `origin/main` (line 96), and still hold against PR #397's version, which mentions neither a second checkout nor a worktree. task_plan.md's "all four of batch 19's `man/` files" matches PR #388's file list. progress.md's sentence on move 12's README holds. The first half of the `observation_key` sentence, now scoped to what fresh stores, holds.
- **Waits, states and lanes:** on a copy, `list`, `next`, `free` and `lanes` read the table. `free` gives moves 5, 8, 12 and 14 and holds back 17 and 18. Moves 17 and 18 have 11 clashes, 2 of them ordered (17 on 12, 18 on 14), and none is `UNKNOWN`. "Three moves wait on an open one" is moves 10, 17 and 18. Lane D (move 13) shares no path with any lane A move, batch 20 included. `prwaits` prints nothing.
- **Batch 21 and move 18 against #387 and PR #388:** three exports beside three internals, `test-link_exports.R` new on that branch, the list and its two readers, the export's refusals, and the wait on link's release with an empty list, which is what #387 and link's own issue say. Apart from the count above, nothing disagrees.
- **Batch 19:** the examples named, `feature_id` as text, the ten default columns, and every place on `origin/main` that names the old view. Batch 19's Touches line covers each of them but the design record under `inst/issues/`, which findings.md already notes.
- **Filed text:** #398 and #399 match their files but for the final newline. `unplaced` over the 36 issues open now prints #396 and #399 alone. #322 has no label, and #396's body holds the answer "1 Move 5: a".
- **Not raised:** batch 8's section and its Order row still name #257, which the new Tracks clause and closed entry say was split. PR #395 has already built that move without it, so no later session plans from those lines.
- **Not checked:** any `docker compose` behaviour, which was read from the file and not run; the counts in the research issue and the org-wide use of the container name, which round 1 checked.

Private text: the added lines were read for hosts, addresses, credentials, home paths and private repository names. Nothing beyond the one round 1 noted.
