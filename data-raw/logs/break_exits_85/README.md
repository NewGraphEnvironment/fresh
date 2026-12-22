# Exit breaks (#85): measurements

Run 2026-12-22 on a local fwapg built by `docker/`, with fresh's `R/` as committed at 10caecbf. `research/gradient_breaks.md` reads them.

| file | produced by | what it holds |
|---|---|---|
| `breaks_<GROUP>.csv` | `data-raw/break_exits_85.R breaks <GROUP>` | entries, exits, exits that split nothing, segment counts, pieces under 5 m, seconds in the finder and the splitter (mean of two runs each side, off, on, on, off; the Bulkley run shared the database with other tests for part of its time). The run also checks the rows against an R-side oracle over the whole group, but for one Bulkley line with two vertices at one measure (`lines_tied`) |
| `run_lengths_<GROUP>.csv` | the same run | length of steep runs that end, and how many a 500 m window misses |
| `habitat_<AREA>_<SPECIES>.csv` | `... habitat <AREA> <SPECIES>` | `frs_habitat()` with exits off and on; four species ran side by side, so no elapsed time is recorded |
| `time_BURTON.csv` | `... time` | elapsed time of `frs_habitat()` on Burton Creek's subtree (watershed group ADMS), nothing else active on the database |
| `mean_gradient.csv` | `... slope BULK SKGT` | each group's length-weighted mean of the FWA `gradient` column |
| `link_call_SKGT.csv` | `... link SKGT <lib of main> <lib of branch>` | link's own call from fresh `main` (e7efe4a9) and from the branch, rows that differ each way |
| `link_reach.txt` | `data-raw/break_exits_85_link_reach.R` | fresh functions link can reach whose body or formals differ |
| `link_suite.txt` | `.github/scripts/link_tests.R run`, in shards, both sides | link's test suite against each build, compared test by test |
| `tests.txt` | `devtools::test()`, in shards | fresh's own suite, and the parallel-worker tests from an installed build |
