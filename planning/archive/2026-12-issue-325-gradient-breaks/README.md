## Outcome

Backlog move 8 (#325), carrying #85 and #257. `frs_break_find()` takes `exits`, and `frs_habitat()` takes `breaks_gradient_exits`: with either on, the network is also split where a stream is gentle again above a steep run. Both are off by default, and the finders' default SQL is frozen in a test, because link reads the finder's output. An exit is a place to split and never a barrier. #85 expected exits to add habitat; measured over Bulkley they took some away, because a steep piece read on its own gradient can fail a limit it passed when averaged with the gentle water above it. So the default stays off, with the numbers recorded for whoever revisits it. #257 held three deliverables and was closed as split into #391, #392 and #393 on the gradient track; none of them is built here.

What was learned outlives this issue in [research/gradient_breaks.md](../../../research/gradient_breaks.md).

## Measurement

- Segments, Bulkley, link's four access classes: 83,299 split at entries, 90,910 with exits (+9.1 %); at its ten classes +4.0 %. #85 feared a doubling.
- `frs_habitat()` over Bulkley, exits off to on: spawning 0.5 to 1.2 % lower and rearing 0.4 to 3.3 % lower across four species; accessible length unchanged at 0.1 km, one 17.2 m piece lost for three of them.
- A 500 m window in place of the 100 m one would miss 24 to 42 % of the steep runs that have an exit.
- Time: a whole `frs_habitat()` run on Burton Creek's subtree averaged 5.2 s with exits and 5.0 s without.
- link, from two installed builds: its own finder call returned the same rows, and its suite gave the same result test by test (1,795 tests, none failing).
- Wrong turns, kept: the sampling rule was written as "every vertex", corrected to "every vertex of the sampled edge types", and was still wrong, because the default also walks main-flow lines only. It is now stated once, at `blk_filter`. The measured subtree was first named Richfield Creek; its code is Burton Creek's.
- `/code-check branch`: five rounds with 6, 5, 7, 2 and 0 findings, ended on enumeration. No round found a defect in the finder or the split. Rounds 2, 3 and 4 each found something wrong inside an earlier round's fix, so the loop ended by walking every sentence the branch wrote (212), then every one its fixes changed (35), then every place that states a gradient break's comparison (37).

## Evidence

`data-raw/logs/break_exits_85/*`, produced by `data-raw/break_exits_85.R` and `data-raw/break_exits_85_link_reach.R`; its README says which run wrote each file.

Closed by: the pull request for branch 325-backlog-move-8-gradient-breaks
