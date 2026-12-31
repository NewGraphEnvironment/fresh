## Checklist read

Read from `code-check.md`: the 14 headings under "## Mechanisms" with the opening lines of each (table rows skipped, not the full prose). Also read: the research file, the round-5 diff, the upstream function bodies, the downstream bodies (for line 149), `truth.tsv`, `confluence.tsv`, `counts.tsv`; index, diff and changed files read from file.

## Enumeration

Total: 36 items (24 in A, 10 in B, 2 in C). No database query was run; the measured rows in the logs covered the claims checked.

**A. Table rows that write a segment's codes: 24** (4-argument 7, lines 41-47; longer form 11, lines 75-85; confluence 6, lines 198-203). Rows breaking the list: **none**.

- Every `wscode` / `localcode` pair has the local code equal to or under the watershed code. The one missing local code (line 201) is stated.
- Lines 84-85 give the tributary `b` by watershed code alone. The longer form does not read `b`'s local code there (line 69), so the results do not depend on it.

**B. Uses of "differ" / "equal" about codes: 10** (lines 7, 27, 28-29, 31, 61, 63, 66, 90-91, 149, 190). All agree with the bodies under the new definition.

- With a missing local code on `a`, the body's `=` and `!=` arms are both not true, which matches `a`'s codes being neither equal nor differing (lines 27, 31, 61, 66).
- Line 63: a `b` with no local code is not admitted by the exclusion's NULL, as the next sentence says (line 64, measured FALSE).
- Line 149: `b` has both codes, so "else" means they differ, and the downstream bodies give NULL.
- Line 190: the empty code is a value, so the two codes differ. The "`a` = (empty, ...)" wording holds for a one-label cluster code, which is the scope line 178 sets; not reported.

**C. The two edits: 2.** Neither makes another sentence false. Nothing refers to the removed row: "the same" (lines 199-200) points to line 198, and the local-code condition at lines 192-193 is stated from the body, not from that row. `confluence.tsv` still holds the `050` row, which is a superset of the table and consistent with "every row and count below" being written there.

## Clean

No findings. Checklist rule applied: `none`.
