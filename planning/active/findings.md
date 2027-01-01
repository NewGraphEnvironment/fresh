# Findings — frs_barriers_minimal(tolerance = 0) deletes both of two barriers at one position (#432)

## Issue context

**If we do it:** a barrier listed twice stays in the reduced table. **If we never do:** a call with `tolerance = 0` drops it altogether, and access upstream of it is not blocked.

## Problem

`frs_barriers_minimal()` accepts `tolerance = 0`. At that value `FWA_Upstream()` (measure form, `include_equivalents` false) counts a position as upstream of itself, since the same-line test is `measure_b >= measure_a + tolerance`. Two rows with one `blue_line_key`, measure and pair of codes are then each upstream of the other. `b.ctid <> a.ctid` does not stop that, so the single `DELETE` removes both.

Run on 2026-12-30 on a session temp table with the function's `DELETE` predicate: two rows at `(1, 1000, 100, 100)`, tolerance 0, `DELETE 2`.

The default is `tolerance = 1`, under which neither row counts as upstream of the other and both are kept.

## Proposed

- [ ] At `tolerance = 0`, do not compare rows at one position with each other, so all of them stay. (First written as: refuse 0, or keep one row. Settled by the sweep of 2027-01-01, below.)
- [ ] A live test with two identical rows.

Found by the plan review of #423.

## Added by the backlog sweep of 2027-01-01

This is move 24 of `planning/backlog.md`; batch 30 there is the plan's source.

- The first task is settled as a third form: at 0, rows at one position are not compared with each other, so all of them stay. A tie-break would drop all but one, and rows at one vertex can carry different gradient classes. The help already says coincident points are both kept at the default.
- Three identical rows all go today, and so does a barrier above them, which leaves nothing on that line.
- The statement for any tolerance above 0 keeps its text. In every statement the new test would also change an answer at 1 m, for two rows at one position with two different local codes, neither of them the watershed code.
- Barriers at different positions that delete each other, at the default too, are #435, not this issue.
- This goes before #167 tags the same test file.

## Measured while drafting the plan (2027-01-01)

Session temp table on a local fwapg, the function's own `DELETE` predicate, literal codes.
Ids kept ("-" is none):

| rows | tol 0 today | tol 0 with the position clause | tol 1 today |
|---|---|---|---|
| two identical | - | 1,2 | 1,2 |
| three identical | - | 1,2,3 | 1,2,3 |
| two identical, third 400 m above | - | 1,2 | 1,2 |
| one position, local codes `100.200000` and `100.300000` | - | 1,2 | 1 |
| same measure on two lines, the second a tributary | 1 | 1 | 1 |

- At tolerance 1 the differing-codes pair keeps only one row. A position clause applied at
  every tolerance would keep both, so the clause is built only at 0.
- A clause keyed on the measure alone keeps both rows of the two-line case.
- At tolerance `1e-12` the identical rows are kept today: 1000 + 1e-12 is not 1000 in double
  precision. Near 1e-13 and below at 1,000 m it would be.
- #435's plan, being drafted the same day, replaces the `DELETE` with a loop that counts a
  row on one line as below another only where its measure is lower. That keeps rows at one
  position at any tolerance, and expects the two-local-codes pair to stay at 1 m too.
- No database query was made after the coordinator asked for the database to be left to a
  long run on it.
- The 11-argument `fwa_upstream()` body was read: at equal codes the same-line test is
  `downstream_route_measure_b >= upstream_route_measure_a + tolerance`, and the shorter
  forms pass a row's downstream measure as its upstream one.
