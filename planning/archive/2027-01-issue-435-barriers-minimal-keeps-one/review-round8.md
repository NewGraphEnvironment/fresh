## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 7 of 144 headings read, 137 not: Tests that silently do not run; testthat counts an uncaught error; A `skip_if_not()` skips only its own block; Postgres row order; `sprintf("%g", x)` into SQL; Verify a float-formatting fix; `information_schema` lookup
- `code-check-shell.md`: 0 of 81 headings read, 81 not: the diff holds no shell
- `code-check-spatial.md`: 2 of 103 headings read, 101 not: FWA lookup area follows watershed codes; A relation between FWA watershed codes is not a place
- `code-check.md`: the prose of all 14 Mechanisms, and 3 more headings (Do not edit files a long test run is reading; Documentation Staleness; An assertion that matches an interpolated value); 22 not

index, diff and changed files read from file

Reviewed as of commit 31f23309; line numbers are that commit's.

## Findings

No bug in the function, the tests or the research files. Two sentences in the help, both from the new `tolerance` text.

- **[severity: fragile]** R/frs_barriers_minimal.R:36-37 and man/frs_barriers_minimal.Rd:33-34: "A kept point downstream of them still removes them" is untrue in a ring. The first position of a ring is kept although another point is below it, and that other point can be kept as well. The sentence was carried over from the single `DELETE`, where a point downstream did remove them.
  - **Counter-example, which the test file already holds** ("a ring keeps every barrier at its first position"): watershed code `100` throughout; points 1 and 4 on line 1 at 100 m, local code `100.3`; point 2 on line 1 at 500 m, `100.2`; point 3 on line 2 at 0 m, `100.25`. Kept: 1, 3 and 4, at a tolerance of 0 and of 1. `fwa_upstream()` puts 3 downstream of both 1 and 4, 3 is kept, and 1 and 4, which share a position, stay.
  - In 900 random sets with odd and missing codes, 65 kept a point that has a kept one downstream. The details above it say so rightly ("a point more than strictly needed can stay"); this sentence contradicts them.
  - The simplest repair is to cut the sentence: the details give the removal rule. "Outside a ring" would not mend it, since the point a ring's step keeps can stand above the ring and not in it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (its paragraph on a merge: main's added lines that carry the old form of an invariant the branch changed)

- **[severity: fragile]** R/frs_barriers_minimal.R:34-36 against :17-18 (man/frs_barriers_minimal.Rd:31-33 against :58-59): the new text defines "one position" as one `blue_line_key` and one `downstream_route_measure`. The details use the word for line, measure **and codes**: "the first position by line, measure and codes is kept, with every point at it". Read with the definition the help now gives, "with every point at it" is untrue. Before the merge the help had one sense of the word.
  - **Counter-example, run at a tolerance of 1, every local code under its watershed code `100`:** line 1 at 100 m, `100.3` (1) and `100.4` (2); line 3 at 500 m, `100.3` (3) and `100` (4); line 3 at 0 m, `100.4` (5). Every point has another below it, so the first position is kept. Kept: 1, 3 and 4. Point 2 is on the same line at the same measure as 1, and it is removed.
  - Either place can be reworded: "the first point by line, measure and codes is kept, with every point that ties with it on all of them" makes the details true under both senses.
  - **Rule:** none

## Checked

On a throwaway database, with the source tree loaded:

- **"At `0`, two points on one line are compared however close they are": held.** Equal codes, gaps of 1e-9, 0.001, 0.5, 1 and 3 m: the lower one alone is kept each time. At the default tolerance the first three gaps keep both, and the last two keep the lower. Where the lower point has no local code it removes nothing at any gap, by the function's answer, which the details name as the rule.
- **"do not remove each other at any tolerance, whatever their codes": held.** 559 pairs at one position, drawn from 48 combinations of the two codes (missing watershed and local codes, placeholder codes, local codes outside the watershed code) and tolerances of 0, 1e-12, 1 and 5: both kept in all.
- **The rule of the function:** the 900 random sets, tolerances 0 to 2: no point removed without a kept one below it, and the same points kept with the rows shuffled.
- **The new test:** its rows give no barrier at all on v0.68.1 and on v0.68.2 at 1e-12, and the two at one position on this commit. So the dropped help sentence was true of v0.68.2 and is not true here.
- **The five live tests at 0** pass. `test-frs_barriers_minimal.R`: 25 tests, 68 expectations, 0 failures, 2 errors, both because this database has no stream table. `test-test_table_names.R` and `test-frs_working.R`: 0 failures, 0 errors.
- **Nothing of main is lost:** the change against `origin/main` and the branch's own change differ only in the resolved passages, the clause with its two tests and helpers, and the release number in `research/bcfishpass_known_habitat.md`. NEWS.md, DESCRIPTION and CITATION.cff are main's. No conflict marker is left.
- **Release numbers:** the guard on one-label codes is absent from `R/frs_cluster.R` at v0.68.1 and v0.68.2 and present at v0.68.3, so "since 0.68.3" and the column "through 0.68.2" are right, and agree with NEWS.md. "The release after 0.68.1" is left only in archived planning files.
- **The research files:** the header's account of which script writes what, the issue list, and the README row agree with both sides' sections.
- **Readers of the function:** CLAUDE.md "Minimal barriers" uses "position" in one sense, line, measure and codes, and holds. `data-raw/barriers_minimal_435.R` names v0.68.1's statement, which 0.68.2 left unchanged at 1 m.
- **`roxygen2::roxygenise()` in a copy** leaves man/ and NAMESPACE byte for byte as committed.
- **Private text** in what the merge added to the branch: searched for home paths, private addresses, tailnet names and passwords; none found.
- The probe tables were dropped.
