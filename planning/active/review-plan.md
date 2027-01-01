# Plan review of #432

Blockers raised: 2
Owner forks: 0

A `Plan` agent read the drafted plan, the issue, batch 30 and the code on 2027-01-01, with
read-only probes on a local fwapg. Each finding and what was done with it:

1. **Blocker: tests would not reach the local database by default.** Folded: the plan names
   `Sys.setenv()` before any connect and a check of which server answered. Since the review,
   all database steps also wait for the database to be free.
2. **Blocker: nothing pinned the statement above 0.** Confirmed in batch 30. Folded: a
   mocked `expect_identical()` at 1, 5 and 0.001.
3. **Gap: live cases weaker than batch 30's.** Confirmed in batch 30. Folded: the third
   barrier below the pair, and the pair in the tributary case.
4. **Gap: the help lacked the tiny-tolerance sentence.** Confirmed in batch 30. Folded.
5. **Gap, raised as an owner decision: identical rows are still both deleted at 1 m where
   the local code sorts below the watershed code.** True by the function body where the
   watershed code is also not under the local code. Not put to the
   owner: batch 30 settles that the statement above 0 keeps its text and that rows deleting
   each other at the default are #435, whose fix compares only a lower measure on one line.
6. **Gap: the NULL handling was untested.** Folded into the exact-clause pin. A live NULL
   case was declined: #435's rule would keep both of its rows, and the clause it guards goes
   when that fix lands.
7. **Gap: the link check was not runnable.** Folded: `.github/scripts/link_tests.R`.
8. **Ordering: the tie to #435 could be missed.** Folded: a check of `origin/main` before the
   PR, and a section on the fit and the merge order.
9. **Assumption: the help's sentence on coincident points is already inaccurate.** Declined:
   #435's plan rewrites what is kept, and getting that sentence right is its subject.
10. **Assumption: how to build the SQL.** Folded: one `%s`, `""` above 0. Casting the
    measure columns was declined; they differ only past about 15 digits.
11. **Scope: the NEWS step contradicted batch 30.** Confirmed. Folded: dropped.
12. **Acceptance: link's suite proves little here.** Folded: a regression check only.
13. **Acceptance: the list of restored faults was short.** Folded.

## Files the plan names

```
R/frs_barriers_minimal.R
man/frs_barriers_minimal.Rd
tests/testthat/test-frs_barriers_minimal.R
tests/testthat/helper-db.R
tests/testthat/setup-run_namespace.R
tests/testthat/test-test_table_names.R
planning/backlog.md
.github/scripts/link_tests.R
.github/workflows/link-tests.yaml
```
