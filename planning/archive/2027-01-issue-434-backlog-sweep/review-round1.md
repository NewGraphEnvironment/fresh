## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped), "Documentation Staleness", "Secrets in Committed Files"; the other standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: "A `data-raw/` script must load the source tree, not the installed package", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Tests that silently do not run"; the rest not read beyond their index lines
- code-check-shell.md: no section read; the diff adds no shell script, and the git and `gh` lines in progress.md are a quoted resume message
- code-check-spatial.md: "A relation between FWA watershed codes is not a place", "FWA lookup area follows watershed codes, so side channels get the river's", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone"; the rest not read beyond their index lines

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/active/findings.md:33, planning/active/task_plan.md:76-101 (published as #435, title included), planning/backlog.md:346 (the "Not covered" sentence) — the cause and the reach given for barriers deleting each other at the default tolerance are wrong, and a session that builds #435 from them will measure the wrong set.
  - **What is said:** on a line whose local code is not under its watershed code, `FWA_Upstream()` answers TRUE both ways between two measures, because "its tributary test reads the codes and not the measures"; 569 segments on 210 lines in 107 groups have such codes.
  - **The cause is another test for most of them, and for both stored examples.** The body in `data-raw/logs/fwa_upstream_423/fwa_upstream_body.sql` also has "same watershed code, with a larger local code", which reads neither the measure nor the line (`research/fwa_upstream_predicate.md` says so: it "also admits a segment below on `a`'s own line"). Of the 569 rows, the tributary test gives TRUE both ways for the 172 whose local code sorts below the watershed code. For the other 397, two positions on the row's own codes give TRUE one way only (0 of 397 both ways, run on each row at 0 m and 500 m). All 4 ATNA rows and all 3 ELKR rows are of the 397 kind. In ATNA the lowest barrier, at 328 m, is deleted by barriers higher on the line whose local code sorts lower (TRUE both ways for the pairs read).
  - **So lines with ordinary codes lose barriers too.** What is needed is a local code that falls going upstream, and every code can be under the watershed code. On the network, 3,329 neighbouring segment pairs on 1,528 lines in 185 groups, none of them on the 210 lines, have the lower segment counted as upstream of the upper one (the function returned TRUE for all 3,329). One such line, `356348366` in LNIC, with a barrier on each side of the fall: the function's `DELETE` at 1 m removes 2 of 2.
  - **Stored link runs show it.** On lines with no odd code, `working_tatr.barriers_st` has 16 barriers on line `360827040` and none of the 16 has a kept one at or below it in the stored reduced table; `working_mmus.barriers_gr` has 13 on line `359442812`, with the same result. The `DELETE` over each line's rows alone removes all 16 and all 13. Mutual deletion on such lines occurs in 52 of the 418 stored tables, most with a kept barrier lower down.
  - **Why it matters:** #435's first task is to measure the groups "this way", its title and figures bound that to 210 lines, and its tests are "with codes of this kind". The made-up pair `100.5` / `100.2` is the 172 kind, so a fix to the tributary test alone would pass it and leave ATNA, ELKR, TATR and MMUS as they are. "Correct the codes where the barriers get them" would not reach the 1,528 lines either.
  - **Suggested:** state the cause as either test ignoring the measure on one line, give both counts, retitle #435 to lines where the codes do not rise going upstream, and add a fixture with codes under the watershed code (for example `100` with local `100.3` below `100.2`). "Let the measure decide between two barriers on one line" still holds for both kinds. Correct the batch 30 sentence and findings.md the same way.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/backlog.md:346 and planning/active/findings.md:41 — "link's tests replace this function with a stand-in" does not hold for all of them. At link's `origin/main` (9557e8be), `tests/testthat/test-lnk_pipeline_load.R:237` ("a run with no crossings step stops at the break (#604, DB)") calls `lnk_pipeline_prepare()` on a live database with nothing replaced, and that runs `fresh::frs_barriers_minimal()`. It is the one link test found that sends the real `DELETE`, and it skips without a database. A build that takes the sentence as written can run link's suite with no database and count the "as on `main`" check as done. It asserts nothing about the reduced table, so the pinned text stays the proof. Suggested: say that link's tests of the preparation step use a stand-in, that one live test runs the function for real, and that the comparison is made against a local fwapg.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and true

| claim | how checked |
|---|---|
| Batch 30: what 0, 0.001 and 1 m do to two and three rows, with one above, one below, a tributary at the same measure, and two local codes | `probe_434.R` re-run; `R/frs_barriers_minimal.R` read |
| Batch 30: the help's "both are kept"; link's one call passes no tolerance | roxygen; link's `R/lnk_pipeline_prepare.R:860` |
| Batch 31: TRUE to FALSE on another river and on a placeholder, NULL to FALSE with no local code, both `100.5` cases TRUE | `probe_434.R`; the `confluence` section of `data-raw/fwa_upstream_checks_423.R` |
| Batch 31: one function writes the check for every caller; 64 frozen statements, 7 with the step | `R/frs_cluster.R`; the probe |
| Batch 31: link's text on `cluster_confluence_m`; link and the knowledge package call `frs_habitat_connect()` | both repos' `origin/main` |
| Every Touches path exists, and none the batches or issues name is missing | test on each path; the issue's own search run |
| #435's table and ATNA measures; #436's counts, indexes, `digits`, default image and 556 words | the probe; queries; the research age check |
| The bodies of #428, #432, #265 and #167 agree with the plan's texts and the batches | read side by side |
| The file parses | `lanes` FREE for six pairs, `free` lists #432 and #428, both moves tick on a copy, `backlog_edits.py` on main's copy gives this file byte for byte |
| Private text | searched for host names, home paths, account names and tunnels; none found |
