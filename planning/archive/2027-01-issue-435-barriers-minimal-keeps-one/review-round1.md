## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 31 of 144 headings read, 113 not: `on.exit()` at top level; `data-raw/` loads the source tree; regenerated binaries; tests that silently do not run; `skip_if_not()`; base name shadowing; `$` partial-matches; database driver values; RPostgres can commit nothing; `::text` spelling; `paste()` zero-length; `read.delim()` quotes; `aggregate()`; Postgres row order; a CTE used once; `sprintf("%g")`; float formatting; `information_schema` lookup; Rscript reads as it runs; range totals; `tempfile()`; tests under `R CMD check`; `pkg::` in a test; `function(...)` mock; `sort()`/`order()` collation; `vapply(USE.NAMES)`; `tryCatch(warning = )`; `tryCatch()` nests; `expect_false(identical())`; `c(name = x)`; `ifelse()` all-NA
- `code-check-shell.md`: 0 of 81 headings read; the diff has no shell outside the generated Resume block
- `code-check-spatial.md`: 4 of 103 headings read, 99 not: the four FWA rules (route measures, main flow, lookup area, watershed codes)
- `code-check.md`: the prose of all 14 Mechanisms, and 6 more headings (edits during a test run; preview flag; documentation staleness; interpolated-value assertions; committed secrets; credentials); 19 not

index, diff and changed files read from file

## Findings

- **[severity: bug]** R/frs_barriers_minimal.R:200 (`sql_keep_first`), with the help at :25 and the comment at :179 — in a ring, which of two rows at one position survives depends on the row order of `from`, and the other is deleted. `id` is a `row_number()` over line, measure and codes, so rows that tie on all four get their ids in physical order. `LIMIT 1` keeps one of them, and its twin stays in `left`, where a later pass can remove it. Run on the throwaway database at 1 m: `1a` and `1b` both on line 1 at 100 m, `100` / `100.3`; `2` on line 1 at 500 m, `100` / `100.2`; `3` on line 2 at 0 m, `100` / `100.25`. Rows as given keep `1a, 3`; the same rows reversed keep `1b, 3`. Two claims in the help are false there: "The result does not depend on the order of the rows in `from`", and the `tolerance` argument's "two points within 1 m on the same `blue_line_key` are treated as coincident and both are kept" (with the second row at 100.5 m, only the first is kept too). Two gradient classes at one vertex are the case that argument names, so the surviving label is arbitrary. The rule "kept, or a kept one at or below it" still holds, and no set in the logs has a ring, so this does not change the builds measured. Keeping every row that ties with the first on the four keys would settle the order; the 1 m sentence needs either the same for rows within the tolerance or a limit in the help.
  - **Rule:** code-check-r.md "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"

- **[severity: fragile]** R/frs_barriers_minimal.R:23-24 and man/frs_barriers_minimal.Rd:64-65 — "such a line can keep a point more than it strictly needs, and never loses its last one" is false. A line can lose every point when the kept one is on another line. The change's own test "two lines that each count as upstream of the other keep one barrier" expects it: line 2 ends with none. So does a falling line with a barrier on the river below it: `100` / `100.1` on one line, and `100.5` / `100.5.3` at 100 m and `100.5` / `100.5.2` at 500 m on another, keeps only the first (run). That result is right; the sentence is not. What holds is the rule stated above it: each point is kept or has a kept one at or below it.
  - **Rule:** none

- **[severity: fragile]** R/frs_barriers_minimal.R:16-17 and man/frs_barriers_minimal.Rd:57-58 — "Between two points on one `blue_line_key` the measures decide: the one with the lower measure is downstream" is false where the lower point has no local code. The code asks `fwa_upstream()` **and** the lower measure, and the function does not answer TRUE from a point with no local code. Run: one line, `100` / NULL at 100 m and `100` / `100.2` at 500 m keeps both, and so do two rows with no local code. The result is a safe superset; the help tells a caller that the upper one goes. `CLAUDE.md`'s "on one blue line the measure decides which is lower" has the same gap. What is true: on one line the function's answer counts only where the measure is the lower one.
  - **Rule:** none

- **[severity: fragile]** research/fwa_upstream_predicate.md:110 — "On 1,529 of those lines the pairs have ordinary codes" disagrees with its own log and with planning/active/findings.md:30, which says 1,528 (3,329 pairs, 184 groups). `falling.tsv` has one row per line and watershed group. Line 359567604 has three, with `ordinary_codes` FALSE in LFRT and TRUE in MFRT and UFRT, so it is counted though five of its pairs are not ordinary. Lines whose pairs are all ordinary: 1,528, with 3,329 pairs in 184 groups, recomputed from the log. The same slip is in data-raw/barriers_minimal_435.R:434-437, whose message says "with ordinary codes throughout" over a count of lines with any ordinary row.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and held

- The test file on the throwaway database: 55 passed, 0 failed, 2 skipped (the two that need the real network).
- The mutation table in findings.md: three of its four rows re-run in a clone (measure rule, kept-only rule, ring step), each failing exactly the tests named. The fourth, the loop that ends when nothing was dropped, was not re-run. The old function fails all five of the issue's cases and passes the ordinary-codes set.
- From the logs: 7,197 in each build, 84 places, 57 missing cuts in 19 groups, 41 and 42 segments with a missing cut (34 blocked in each), 2.9 and 2.5 km, 0.04 km of habitat, 2,422 sets with no ring, 0 kept barriers uncut, 0 lost by the new steps, 0 walk differences, 430 scan rows all with a kept barrier within a rounded metre of the segment's end, 3,681 pairs on 1,695 lines. `known.tsv` matches the issue's table and its two lines.
- Not checked: the timings and the random-set counts in findings.md, which no log holds, and link's own code.
- Searched the diff for home paths, host names, private addresses and credential values, leaving out the Resume block: nothing found beyond the docker default login the brief accepts.
