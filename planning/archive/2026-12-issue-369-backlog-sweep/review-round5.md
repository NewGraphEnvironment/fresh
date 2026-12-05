# Code check, round 5: Backlog sweep 2026-12-05 (#369)

## Checklist read

- code-check-infra.md: read in full (prose and evidence blocks; `|` table rows skipped). Nothing in it applies to a diff that touches only `planning/` and two issue bodies.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped). The ones this diff uses are "A guard's scope, escape hatches, and remedies" (restatements as member lists, compression, quantifiers, terminating by enumeration) and "One fact derived twice". No heading under "Rules that stand alone", "Security" or "Spreadsheets and PDFs" names a tool or shape the diff uses, so none was read.
- code-check-r.md: 0 headings read. The diff holds no R code.
- code-check-shell.md: 0 headings read. No shell, sed, git or `gh` code is changed. The resume block is `/planning-init`'s template. (While verifying, this session's `diff` turned out to be a shell function that silently reads a `<( )` operand as empty; every body comparison below was re-run with `/usr/bin/diff` on files. That concerns my probe, not the diff.)
- code-check-spatial.md: 0 headings read. No spatial code is changed.

## Round 4's fixes

All three hold, checked 2026-12-05 against `origin/main` 777c0f7, HEAD a52c0156 and GitHub as it reads now:

- **"No link open issue or PR matches `lake_rearing`"** (task_plan.md, move 10's link bullet): true. GitHub search gives 0 open issues and 0 open PRs for `lake_rearing`. A literal scan of every open link issue and PR body for `lake_rearing`, `getFromNamespace` and `fresh internals` finds none. The three open issues that match the phrase "lake rearing" (link#516, link#20, link#130) contain no `lake_rearing` token in their bodies or comments.
- **#355's live body against its previous revision** (GraphQL `userContentEdits`, 2026-12-04T15:25:50Z against 2026-12-05T07:24:55Z; the newest revision equals the live body): it changes in exactly the five places task_plan.md and findings.md now list. Those are the opening line (adds "and on the lake rearing rule"), batch 11's **Why here** (adds the #362 sentences), its **Touches** (adds `R/frs_habitat_predicates.R`), the #330 gate bullet (now #330 and #362 together) and the #362 members row. One trailing blank line is also added, which is whitespace only. The live #355 and #370 bodies equal findings.md's drafts once blank lines are ignored (`/usr/bin/diff -B`).
- **Phase 1 step 5's list against the `## Backlog edits` diff**: they match exactly. The committed `git diff origin/main...HEAD -- planning/backlog.md` changes the same things: the Verified line, move 10's row, move 14's new row, the lanes sentence, Order rows 11 and 16, batch 11's Touches line and paragraph, and the `### 16.` section. There are no other hunks.

## Re-walk of round 4's table (claims resting on a search or an external read)

All of these hold:

- link's `getFromNamespace()` call sites in `R/` are `lnk_config.R` (`.frs_habitat_models`), `lnk_discharge.R` (`.frs_near_river_specs`), `lnk_persist_write.R` (`.frs_sql_num`) and `lnk_pipeline_connect.R` (`.frs_run_connectivity`). `.lnk_fresh_required_internal_formals()` lists the same four, with the same formals as `frs_link_internals`. link's one `fresh:::.frs_rule_to_sql` is in `data-raw/`, uses `:::` and not `getFromNamespace()`, and link's own comment keeps it off the pinned list.
- The org code search for `frs_habitat_species` finds hits in fresh and in two memory notes only, so no link code calls it.
- fwapg#36 and fwapg#60 are open. `repos/NewGraphEnvironment/spyda` gives a 404.
- One open PR, #348, which touches only `inst/extdata/parameters_habitat_rules.yaml`. PR #368 touches none of `R/`, `NAMESPACE`, `man/` or `_pkgdown.yml`. PR #360 merged and closed #218. #354 is closed, and #354 and #370 both have no labels. #322 carries `in-flight`.
- There are 3 open link issues for `range_mode` (one of them, #573, opts the overlay into fresh's range rules). #362's body says "One change can close both". #365's body calls itself #329's second part, split out because of `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`.
- The open issue list equals the 30-issue frozen set plus #370.
- 52bae2c2 (the #338 pass) adds move 10's row, so "#355: move 10 of `planning/backlog.md` (#338)" holds.
- Move 11's archive gives "lake rearing 13.3 -> 37.4 km under the area rule (lakes and reservoirs >= 2 ha)".
- Function locations on `origin/main`: `.frs_run_connectivity` `R/frs_habitat.R:1567`; `.frs_sql_num` `R/utils.R:232`; `.frs_waterbody_tables` `:336`; `.frs_rule_ha_min` `:673`; `.frs_habitat_models` `:2242`; `.frs_near_river_specs` `R/frs_habitat_predicates.R:389`; `build_wb_pred` nested at `:293` in `frs_habitat_predicates()` (`:171`). `export(frs_habitat_connect)` is at `NAMESPACE:26`. The wide path's `<sp>_lake_rearing` call reads as quoted. The only `frs_habitat_species` hit in `tests/` is a comment in `helper-test_names.R:40`.
- Parser: `lanes` over HEAD prints exactly the four `CLASH … 14` pairs with the files the plan names, and `next` prints `/planning-init #322`. `tick` on a copy, run for each of #322, #325, #355, #357, #358 and #370, ticks every open move and leaves no unticked carry line. The only other Touches line naming `R/frs_habitat_predicates.R` is batch 3's (move 2, ticked), so "its only new pair is with move 14" holds.
- "Move 14 … runs after every open lane A move": the open lane A moves are 5, 8, 10 and 12, all in move 14's `waits on`.
- Private information: a scan of the added lines for host, tunnel, port, env-file, machine, login and private-repo terms finds only the reviews' own statements that there are none.

## Clean

No issues found.

index, diff and changed files read from file
