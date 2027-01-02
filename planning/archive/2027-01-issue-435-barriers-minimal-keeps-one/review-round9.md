## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 8 of 144 headings read, 136 not: Tests that silently do not run; testthat counts an uncaught error; A `skip_if_not()` skips only its own block; Postgres row order; `sprintf("%g", x)` into SQL; Verify a float-formatting fix; `information_schema` lookup; A CTE used once
- `code-check-shell.md`: 0 of 81 headings read, 81 not: the diff holds no shell
- `code-check-spatial.md`: 2 of 103 headings read, 101 not: FWA lookup area follows watershed codes; A relation between FWA watershed codes is not a place
- `code-check.md`: the prose of all 14 Mechanisms, and 3 more headings (Do not edit files a long test run is reading; Documentation Staleness; An assertion that matches an interpolated value); 22 not

index, diff and changed files read from file

Reviewed as of commit e29ccf93; line numbers are that commit's.

## Findings

No bug in the function or the tests, and nothing untrue in the help. One script comment the merge made untrue.

- **[severity: fragile]** data-raw/fwa_upstream_checks_423.R:1-3 — "Re-derive the truth tables and the network counts of research/fwa_upstream_predicate.md (#423). Its counts on a link build and of two rivers' lines come from data-raw/cluster_confluence_link_428.R." This was written on main, where the research file had no section on one line. In the merged tree it has one, and its counts come from neither script.
  - The network counts there (3,681 pairs, 1,695 lines, 1,528 of them with ordinary codes) are in `data-raw/logs/barriers_minimal_435/falling.tsv`. The counts on link's two builds (7,197 barriers, 57 places, 19 groups) are in `reduction.tsv` and `back.tsv` beside it. `data-raw/barriers_minimal_435.R` writes all three. This script's `counts` section computes none of them, and `cluster_confluence_link_428.R` does not either.
  - The resolution gave the research file's own header the third script (line 3, which is right) and left this copy of the same statement with two. Someone re-running this script after a fwapg migration to see what moved would take the one-line counts as checked.
  - Repair: name `data-raw/barriers_minimal_435.R` here for the section on one line.
  - Not one of the passages earlier rounds changed.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (its paragraph on a merge)

## Enumeration

42 entries. "Run" means run on a throwaway database with the source tree loaded; "read" means read at the source named.

### 1. What the resolution and the fix after it wrote or changed (22)

Help, `R/frs_barriers_minimal.R` and `man/frs_barriers_minimal.Rd`:

1. "Default `1`, which matches bcfishpass convention": the branch's text, unchanged. Holds.
2. "At `0`, two points on one line are compared however close they are": holds, run. Equal codes, gaps of 1e-9, 0.001, 0.5, 1 and 3 m: the lower one alone is kept each time. At 1 m the first three gaps keep both. The sentence says nothing of tolerances above 0, rightly: at 1 m, a point 0.5 m above another is still removed where its local code is the higher one.
3. "Two points with the same `blue_line_key` and the same `downstream_route_measure` do not remove each other at any tolerance, whatever their codes" (round 8's rewording): holds, run. 600 pairs over 48 combinations of the two codes, missing watershed and local codes, placeholders and local codes outside the watershed code included, at 0, 1e-12, 1 and 5: both kept in all. It also follows from the code, which needs a strictly lower measure on one line.
4. The sentence cut in round 8 ("A kept point downstream of them still removes them"): gone from both files. Cutting it was right, run: the ring of the test file keeps 1, 3 and 4 at tolerances 0 and 1.
5. "position" in the help: one meaning again, line, measure and codes, as the details give it. Round 8's second example keeps 1, 3 and 4 and removes 2, which agrees with the details and with entry 3, since it is not point 1 that removes 2.
6. The `.Rd`: `roxygen2::roxygenise()` in a copy gives every file of man/ and NAMESPACE byte for byte as committed.

Code, `R/frs_barriers_minimal.R`:

7. The reduction is the branch's. Against 148d7a12 only the `tolerance` text differs, read.
8. `same_position` and its comment: gone from R/, tests/, research/ and data-raw/.

Tests, `tests/testthat/test-frs_barriers_minimal.R`:

9. `.delete_statement()`, `.captured_delete()` and the two tests that pin the old statement: gone, and no caller is left.
10. Main's five live tests at 0 with their helper and its comment: byte for byte main's, and they pass. "The codes are literals, so no FWA rows are read": true.
11. "a tolerance too small to move the measure keeps rows at one position too": passes, and its premise holds, as 1e6 + 1e-12 equals 1e6. Its rows leave nothing at 1e-12 on v0.68.1, v0.68.2 and v0.68.3, and rows 1 and 2 here, run.
12. The file: 25 tests, 68 expectations, 0 failures, 2 errors, both because this database has no stream table. With the strictly-lower-measure condition taken out in a copy, three more tests fail, among them "tolerance 0 keeps two rows at one position with different local codes".

Research and release numbers:

13. `research/fwa_upstream_predicate.md` header, dates: the logs of the confluence step and of the section on one line are both of 2027-01-01. Holds.
14. Header, which script writes what: each section's logs are where it says. Holds. `data-raw/fwa_upstream_checks_423.R` says otherwise: the finding.
15. Header, issues: the union of both sides' lists with #438, which the text cites. Holds.
16. Header, status: "left out on a one-label watershed code since 0.68.3": holds, read. The `nlevel()` line is absent from `R/frs_cluster.R` at v0.68.1 and v0.68.2 and present at v0.68.3.
17. Header, status: "on a longer code it runs whether or not any stream carries the parent code": holds; the clause tests the number of labels alone, and the last row of the table is TRUE, run.
18. "(#428, since 0.68.3)", line 204: holds, as 16.
19. The column "through 0.68.2 (no longer in the log)", line 242: all nine rows run with and without the guard, both columns as printed. `confluence.tsv` holds only the guarded values.
20. `research/README.md`, the row: one line versus codes, the guard in `frs_barriers_minimal()`, and the confluence step each have their section, and the issues are both sides' together. Holds.
21. `research/bcfishpass_known_habitat.md:71`, "since 0.68.3, #428": holds, as 16.
22. NEWS.md, DESCRIPTION and CITATION.cff are main's, and no conflict marker is left.

### 2. Other places that say what the function does (12)

23. Help, details: "Every point of `from` is kept, or has a kept one at or below it": holds, run. 400 random sets with odd and missing codes at tolerances 0, 1e-12, 0.5, 1 and 2: no point lost, by the measures on one line.
24. Help, details: "So a point more than strictly needed can stay": holds; 5 of the 400 sets keep a point with a kept one below it.
25. Help, details: "the first position by line, measure and codes is kept, with every point at it", and "does not depend on the order of the rows": hold; in the 400 sets no points tied on all four keys were split, and no shuffle changed the result.
26. The comments in `.frs_barriers_reduce()`: a row is never below itself or a tie, and ties are settled together. Hold, as 3 and 25.
27. CLAUDE.md, "Minimal barriers": holds, as 23 to 25, with "position" in the help's sense.
28. CLAUDE.md, the gradient break notes, and `R/frs_break.R:56` with its `.Rd`: every row given is read as a barrier. Holds.
29. `research/fwa_upstream_predicate.md:114-125`: the rule, what came before it, and the counts. The rule holds; the counts match the logs (3,681, 1,695 and 1,528; 7,197, 57 and 19 in each build).
30. The same file, lines 138-140: at 0 a segment with both codes is upstream of itself, and `frs_barriers_minimal()` passes 1 m by default. Holds, read from the function's body and the formals. It is about `fwa_upstream()`, not about the reduction, and does not contradict the help.
31. `data-raw/barriers_minimal_435.R`, header and comments: v0.68.1's statement and the three steps. Holds; v0.68.2 left that statement unchanged at 1 m. It keeps one row of a ring where the function keeps every tie, and its logs count no ring.
32. Comments and names of the branch's tests: "1 and 4 are at one position, as two gradient classes at one vertex are", "two barriers at one position both stay, whatever their local codes" and "Keeping 1 removes 2, which was the only one below 3". Each holds for the rows it describes, run.
33. NEWS.md, 0.68.2: true of v0.68.2, run. At 0 it keeps both rows at one position, at 1 m nothing differs from v0.68.1, and at 1e-12 the rows are all lost, as its last sentence warns. The 0.14.0 entry that introduced the function describes its own release.
34. `planning/backlog.md`, batch 30 (#432): describes the `DELETE` of v0.68.1 on its own date. True then. README.md and `_pkgdown.yml` only name the function.

### 3. Other copies of a fact the resolution changed (8)

35. "the release after 0.68.1": no copy left outside the archive.
36. "through 0.68.1", or #428 called open: no copy left in research/, R/, man/, data-raw/ or CLAUDE.md. `planning/backlog.md` ticks #428 as done and keeps its plan as of its date.
37. `R/frs_cluster.R` (two places), `man/frs_cluster.Rd`, `R/frs_habitat.R`, `man/frs_habitat_connect.Rd` and `data-raw/parameters_fresh.R`: give the one-label rule with no release number, and agree with the code.
38. `research/bcfishpass_known_habitat.md:77`: the same rule, no release number. Holds.
39. NEWS.md: #428 under 0.68.3 and #432 under 0.68.2, as the tags have them.
40. The clause for a tolerance of 0: outside the archive it is told only in NEWS.md's 0.68.2 section, which is that release's.
41. The too-small tolerance: outside the archive, NEWS.md's 0.68.2 section, as of then, and the new test. No text still tells a caller of this version to pass `0` itself.
42. Which script writes the research file's counts: two copies, the research header (right) and `data-raw/fwa_upstream_checks_423.R:1-3` (the finding).

Private text in the lines the range adds: searched for home paths, private addresses, tailnet names, ports and passwords; none found. The probe tables were dropped.
