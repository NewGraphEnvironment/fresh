## Outcome

At a tolerance of 0 `fwa_upstream()` counts a position as upstream of itself, so
`frs_barriers_minimal()` deleted both of two barriers at one position, and access above them
was not blocked. At 0 the function now leaves rows at one position (one `blue_line_key` and
one `downstream_route_measure`) out of each other's comparison, whatever their codes; a barrier
downstream still removes them. The `DELETE` for a tolerance above 0 is unchanged byte for
byte, and a test pins it. The fix for #435 replaces that statement: whoever merges it drops
the added clause and the test pinning the old statement, and keeps the live tests and the
help sentence.

## Measurement

On a local fwapg, 2027-01-01, ids kept by the `DELETE` predicate at a tolerance of 0 ("-" is
none):

| rows | before | after |
|---|---|---|
| two identical | - | both |
| three identical | - | all three |
| two identical, a third 400 m above | - | the pair |
| one position, two different local codes | - | both |

- The issue's test file, 15 blocks: none fails with the fix; five fail on the old statement;
  each of four other faults (the clause at every tolerance, `blue_line_key` dropped, the codes
  added, `NOT (...)` for `(...) IS NOT TRUE`) fails at least one.
- At a tolerance of 1e-12 and a measure of 1,000 m identical rows were already kept, because
  1000 + 1e-12 differs from 1000 in double precision. A tolerance too small to move the
  measure acts as 0 inside the database function and gets no clause, so the help says to pass 0.
- link's suite at `2788cad4`: 2,011 tests, none failing and 11 skipped, against fresh
  `79b7144` and against the branch. This is a regression check only: none of those tests
  reads the reduced table.
- fresh's whole suite: 1,036 tests on `main` and 1,043 on the branch, none failing, the same
  7 skipped.

Closed by: the pull request for branch 432-frs-barriers-minimal-tolerance-0-deletes
