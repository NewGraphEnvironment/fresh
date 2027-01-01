## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 28 of 144 headings read, 116 not: `on.exit()` at top level; `data-raw/` loads the source tree; regenerated binaries; tests that silently do not run; `skip_if_not()`; base name shadowing; `$` partial-matches; database driver values; RPostgres can commit nothing; `::text` spelling; `paste()` zero-length; `read.delim()` quotes; `aggregate()`; Postgres row order; a CTE used once; `sprintf("%g")`; float formatting; `information_schema` lookup; Rscript reads as it runs; `tempfile()`; tests under `R CMD check`; `pkg::` in a test; `function(...)` mock; `sort()`/`order()` collation; `expect_false(identical())`; `ifelse()` all-NA; `tolerance` is relative; testthat counts an error under `error`
- `code-check-shell.md`: 0 of 81 headings read; the diff has no shell outside the generated Resume block
- `code-check-spatial.md`: 5 of 103 headings read, 98 not: the four FWA rules (route measures, main flow, lookup area, watershed codes) and the main stem's downstream end
- `code-check.md`: the prose of all 14 Mechanisms, and 6 more headings (edits during a test run; preview flag; documentation staleness; interpolated-value assertions; committed secrets; credentials); the rest not

index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/frs_barriers_minimal.R:39-41 and man/frs_barriers_minimal.Rd (`tolerance`) — "two points within 1 m on the same `blue_line_key`, with the same codes, are treated as coincident and neither removes the other" is false on a line whose local code sorts below its own watershed code. This sentence was changed after round 1. There `fwa_upstream()` answers TRUE from the codes alone, its tributary test, so the tolerance is never asked, and `b.downstream_route_measure < a.downstream_route_measure` passes at any gap above 0. Run on the throwaway database at 1 m: two rows on one line at 100 and 100.5 m, both `100.5` / `100.2`, keep only the lower one; the same two rows with `100` / `100.2`, or with `100` / `100`, keep both. The code's result is safe (the kept one is below), so it is the sentence that needs the limit: it holds where the local code is the watershed code or under it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md, "Phase 2", the timing bullet — "on the three largest raw sets of the province" disagrees with `reduction.tsv`. The sets timed (SETN kokanee 139,917 rows, TOAD grayling 102,193, KOTL kokanee 84,259) are the largest set of each of the three groups with the largest sets. By size the second and third sets of the province are also SETN's: 139,893 rows (chinook, chum, coho, pink, sockeye) and 110,370 (steelhead). The timings are not affected; the description of what was timed is.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and held

- No bug found in the function. 300 random sets at tolerances 0, 1 and 5, with missing watershed and local codes, tied rows and codes that fall: no row without a kept one at or below it (on one line held to the measure with no tolerance), and no result that changed with the row order.
- The test file on the throwaway database: 19 tests, 61 expectations, 0 failures, 0 errors, 2 skips (the two that need the real network).
- The rows of the mutation table in findings.md, on a scratch copy: the measure rule, the kept-only rule and the ring step each fail exactly the tests named. Keeping one row of a ring's first position, not all, fails "a ring keeps every barrier at its first position" alone. Ending the loop when nothing was dropped fails the test named; that mutant also failed the tied-row test, because its own count is wrong for ties, so it says nothing more.
- From the logs: 3,681 pairs on 1,695 lines; 3,329 pairs on 1,528 lines in 184 groups with ordinary codes throughout; 7,197 in each build; 84 places, 57 missing cuts, 19 groups; 41 and 42 segments, 34 blocked in each; 2.9 and 2.5 km; 0.04 km of habitat; 2,422 sets, no ring, 0 kept barriers uncut, 0 lost; 430 scan rows; 0 walk differences; the "before" counts, segments and km of TATR, UFRA and GLAR. `known.tsv` matches the issue's table and its two lines.
- Both builds are dated 2027-01-01 in link's public tracker, as `research/fwa_upstream_predicate.md` says, and #439 and #440 are about what the text says.
- Not checked: the timings, the random-set counts and the whole-suite counts in findings.md, and the after-the-fix side of Phase 3, which no log holds. findings.md gives no result for ATNA, which progress.md says was built on both; the Phase 3 boxes are still open.
- Searched the diff for home paths, private addresses, tailnet names, e-mail addresses and credential values: nothing beyond the docker default login the brief accepts.
