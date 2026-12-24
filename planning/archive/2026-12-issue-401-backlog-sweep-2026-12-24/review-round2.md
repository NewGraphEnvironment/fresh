# Code-check round 2: backlog sweep 2026-12-24 (#401)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; 23 headings not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place", "A point on a polygon edge can test outside on arm64 and inside on amd64"; 100 not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "An `information_schema` lookup by the literal table name misses what Postgres resolves"; 135 not read.
- `code-check-shell.md`: "Parallel writers sharing one output file interleave mid-record"; 76 not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `planning/backlog.md`:266 (batch 23), `planning/active/umbrella_19.md`:43, and the body of #403, which is the same text. All three tell the build to point `NF272_OUT` and `NF281_OUT` at the one new folder, and the two scripts would then write different tables into one file.
  - **Cause:** both scripts write `file.path(out_dir, "walks.tsv")`, append to it, and write a header only when the file is absent (`data-raw/network_features_prefilter.R`:176-180, `data-raw/network_features_exists.R`:226-231). The prefilter script has 13 columns and the exists script 11. They differ from the sixth column on (`ddl_seconds` against `seconds`).
  - **Measured:** I took both `cols` vectors from the scripts and applied their own header rule to one file. The exists rows land under the prefilter header with `seconds` read as `ddl_seconds`, `timed_out` as `walk_seconds` and `d_ids` as `seconds`, and `read.delim()` reads it with no error.
  - **Why it matters:** batch 23's "Done when" needs a run of each script, so any build that follows the text reaches this. The file is the new kept log, which the research file's numbers are to rest on.
  - **Fix:** give each script its own subfolder of `data-raw/logs/fwa_downstream_399/`, in all three copies.
  - **Rule:** code-check.md "Serialization loses meaning silently"

- **[severity: fragile]** `planning/backlog.md`:266 (batch 23), `planning/active/umbrella_19.md`:41, and the body of #403. The list of counts with no kept query is not complete, so a build that writes only the listed ones does not meet "each count has a kept query or is named as resting on the kept log".
  - **The list:** the Bulkley and province-wide counts, and the answer pairs of CHWK, SAHD, UPET and UTRE.
  - **Left out:** the SALR plan figures in "Prefiltering the feature side" of `research/fwa_downstream_walk.md`: 77,961 rows estimated and about 314 returned per segment (lines 51-52), and 14.8 M rows removed by the join filter (line 56).
  - **Verified:** none of the three is in `data-raw/*.R`, `data-raw/logs/network_features_272/` or `data-raw/logs/network_features_exists_281/`. They are only in issue 272's archived planning notes. The prefilter script has no `EXPLAIN` mode, and no form in it sends the prefilter alone on the province-wide table, which is what gave the 14.8 M. #399's checklist does not name them either.
  - **Fix:** add them to the list, or name them as plan figures that rest on the archived notes and keep their date.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Batch 22's "Done when", clause by clause

Each clause can be met by a build that follows the section.

- **Finder then index, both directions, cross-line match, fails without the lookup:** the finder writes no codes, and the join's cross-line arm needs them. Any features table whose lines are in the segments table will do.
- **A feature in a gap (changed by round 1):** holds. On the blue lines of the ADMS and BULK observations, one made-up point at the middle of each gap over 1 mm: 314 points, all placed on one segment by the chosen rule, none by the `upstream_route_measure` rule.
- **A feature no segment holds (changed by round 1):** holds. One point 1 m past the top of each of the 514 lines: none placed. The finder scopes by blue line only, so such a point reaches the index. With NULL codes the join leaves only the own-line arm.
- **A filter on `blue_line_key`; row position for a table with no id column:** both follow from filtering, and carrying `ctid`, inside the subquery.
- **The three refusals, before the `DROP`:** the function already checks `segments` there, and the present test for that is the pattern.
- **The caller's columns unchanged:** the lookup is a join, not `.frs_enrich_breaks()`, which alters its table.
- **The same statement for a table with codes and an id:** the label filter is already inside the subquery today, so nothing in that path has to move.
- **The two help examples run in sequence (umbrella; prose in the backlog):** can be run. The index's join over `fresh.streams` (5.3 M rows here) ran at about 0.1 microseconds a pair on a 5,000-segment sample with 615 features, so minutes, not hours.
- **The changed sentence on the 4,332 observations:** re-counted. 4,332 rows, all placed by either rule, each on one segment.

## Batch 23's "Done when", clause by clause

- **A date for each section, oldest first; the research-file check or a named old date:** can be met. The 6 of 2,462 keeps its October date, and the second half of the last clause allows for it.
- **Each count has a kept query or rests on the kept log:** not met by the listed work (second finding).
- **Each capture proved on one small group:** can be met, but not into one folder (first finding). The v0.44.0 source still evaluates in today's namespace and sends its SQL through `frs_db_query()`. `NF272_VIEWS` narrows the run, and the script has its own oracle when the old form times out. The exists script has a busy-server override and the prefilter script has none, as stated.
- **The full default run only when timings are retaken:** consistent with the timing rule.

## Checked, and found to hold

- `frs_network_features()` reads through `.frs_db_get()` at three sites, since the #244 commit; both scripts still replace `frs_db_query()`.
- The six shorter walks differ by 24.4 to 67.1 m in the kept log. The Bulkley stamp holds the 2,426 and the 238, and `data-raw/near_river_check.R` writes to a fixed folder.
- No blue line carries two wscodes (0, re-counted). `CLAUDE.md` and the test header quote the numbers the section says they do.
- The finder's only callers in `R/` are `frs_network_segment()` and `frs_habitat_access()`.
- Moves 8, 12 and 14 merged on 2026-12-23. The `waits on` cells agree with the corrected Lanes paragraph. The files move 19 is said to share with moves 5, 10, 17 and 18 agree with their Touches lines.
- The open issue list is the 30 of the frozen set and #403. `origin/main` has not moved since ac86f09c.
- #403's body matches `umbrella_19.md` but for a trailing newline. #402's body agrees with batch 22.
- Every Moves and Order row has the seven columns of its table, and no placeholder number is left in `planning/backlog.md` or the umbrella.
- `.gitignore` does not cover the new log folder's files.
- Private text in the added lines: home paths, host names, addresses, ports and private repository names. Nothing to report.

**Not checked:** the research-file check's output and the backlog parser, which are not in this repo; the org code search and link's calls, which round 1 read.
