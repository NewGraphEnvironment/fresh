## Outcome

`frs_barriers_minimal()` could delete every barrier on a stream, because the database function it asks can say of two barriers that each is upstream of the other. It now keeps every barrier of the input or has a kept one at or below it, whatever the codes: on one blue line the answer counts only where the lower barrier has the lower measure, only a **kept** barrier removes another, and where every barrier left has another below it the first position is kept and the loop goes on. On the network the fault left 7,197 barriers with no kept one at or below them. The settled part is in `research/fwa_upstream_predicate.md`, "On one line the codes can contradict the measures".

## Measurement

Local fwapg, 2027-01-01, on both province builds (`default_minimal` / `default`), all 241 groups and 2,422 barrier sets:

- 7,197 barriers had no kept one at or below them, in each build. 84 places come back, 57 of them a missing cut, in 19 groups.
- Access was overstated on 2.9 km / 2.5 km of stream, 0.04 km of it drawn as spawning and rearing.
- Nothing the old statement keeps is lost, and no set on the network holds a ring.
- The new function takes 1.0 to 1.3 times as long as the old on sets of 84,000 to 140,000 rows (5.7 to 12.8 s).
- Builds with link 0.129.3, `default`, before and after: TATR, no flag changes; UFRA, 0.038 km less access, spawning and rearing for bull trout and rainbow trout; GLAR, 1.124 km less access for chinook and grayling; ATNA, no access change, rainbow trout rearing 0.255 km less in all over six pieces.
- fresh's suite: 1,047 tests, 0 failures, 7 skips. link's suite: 2,011 tests, the same answer for every one on fresh `main` and on the branch.

Wrong turns:

- The first account of the effect said habitat could change only above a restored cut. ATNA's build showed another way: a cut gives each piece its own gradient, for every species that reads the segment accessible. About 1.6 km of rainbow trout rearing and 0.2 km of bull trout's stand on such segments. The issue was corrected.
- The first version of the measuring took 343 s on one group; dropping indexes nobody read took it to 74 s.
- `/code-check` ran seven rounds (`review-verdict.md`). Round 1 found that a ring's pick hung on row order. Rounds 2 to 6 found no bug in the function: they found sentences that state for every code what holds for ordinary ones, and a help example that gave a barrier the codes of any segment on its line.

After the merge of `main` at 0.68.3 (#432, #428), 2027-01-01:

- #432's clause for a tolerance of 0 went, with the two tests of the old statement; its five live tests stay and pass, and a new one shows that a tolerance too small to move the measure also keeps barriers at one position.
- The 25 tests of the function pass on a throwaway database with fwapg's two functions and made-up rows. The whole suite: 0 failures with no database (313 of 1,054 tests skip); on the throwaway database the same 142 tests fail on the branch and on `main`, as it holds no Freshwater Atlas data, and no other fails. Not run again on a real fwapg, which a long build held, nor was link's suite.
- Rounds 8 to 10 of `/code-check` read the resolution: two untrue sentences in the help on a tolerance of 0, one script header that left out a source, then clean.

## Evidence

`data-raw/logs/barriers_minimal_435/`, written by `data-raw/barriers_minimal_435.R`. `scripts/` holds the scripts for the builds, the comparisons, the random sets and link's suite (`SCRATCH` stands for a scratch folder).

Filed on the way: #439 (the access walk can count a barrier above a segment as below it) and #440 (a barrier 1 to 1.5 m above a segment's start neither cuts nor blocks).

## Owed

- [ ] An issue in link to move its fresh pin to the release that holds this, naming the groups whose cuts, access and habitat move, and that its stored builds are owed again there

Closed by: the pull request for branch 435-frs-barriers-minimal-can-delete-every-ba
