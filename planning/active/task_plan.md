# Task: frs_barriers_minimal() can delete every barrier on a line whose local codes do not rise going upstream (#435)

**If we do it:** each barrier this removes still has a kept one at or below it. **If we never do:** a line, and the tributaries above it, can lose all their barriers at the default tolerance, and a network cut at the reduced table is not cut there.

`frs_barriers_minimal()` deletes each row that has another row downstream of it, in one statement, and asks `FWA_Upstream()` (measure form) which is downstream. Where the two codes of the lower row differ, that function also answers from the codes alone, so two barriers on one line can each delete the other, and a barrier can be deleted by one that is itself deleted.

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. The owner decided on 2027-01-01, in the issue: the measuring comes first, before link's next province-wide build; nothing reads or writes the shared fwapg database until the `default` run there has ended and passed its checks; what it changes in access and habitat is reported as soon as it is measured, before the fix is built. These were decided while planning, as mechanism:

- **Loss is measured as the barriers that come back.** link drops each group's working tables after a run, so the raw set of a group and species is rebuilt from the persisted barriers and overrides, and reduced twice in session temp tables: by today's statement, and by the three steps of the issue. What the second keeps and the first does not is what a build lacks. (Changed by the Plan review: the first draft looked for accessible segments with a barrier inside, which misses the lines of the issue.)
- **The effect on access is not assumed to go one way.** link's stored `access_<sp>` comes from `fwa_downstream()`, and the habitat flags follow it. On one line that function also answers from the codes alone, so where the local code falls it can count a barrier **above** a segment as below it. Such a segment reads blocked already, and a restored cut does not open it. So the report splits the missing cuts: on a segment that reads accessible, the length above the cut is access overstated, and the fix changes it; on one that reads blocked, this fix changes no access, and the stretch below the lowest barrier may be access understated.
- **That second defect gets its own issue,** with its count, and is not fixed here. It is in the walk, not in the reduction.
- **Habitat is bounded, not measured, in Phase 1.** A cut gives each piece its own gradient, and a cluster can lose its link to spawning. So Phase 1 gives the habitat on the affected segments as what is exposed. The builds of Phase 3 give the change.
- **The report does not stop the build.** The owner asked to be told before the fix is built, not to be asked again. The report goes out, then Phase 2 starts.
- **The fix adds to what is kept and never takes away.** On one line the function's answer counts only where the lower row's measure is lower. That can only remove comparisons, so every barrier kept today is still kept. link's reduced tables gain barriers and lose none.
- **In a ring, the row kept is the first by blue line, then measure, then codes,** so the result does not depend on the order of the rows.
- **The fix also settles the case of #432** (two rows at one position at a tolerance of 0: neither measure is lower, so both stay). #432 is claimed and planned on a branch of its own, which edits the same function and test file. The order, as its plan gives it too: this plan's measuring, then #432's pull request, then this plan's fix. The fix takes #432 in by merging `origin/main`: its clause and the test that pins the old statement go with that statement, and its live tests at 0 and its help sentence stay and must pass. If this fix is ready first, it does not wait: #432 then keeps only its tests and help.

## Phase 1: Measure what link's builds lose

- [x] Read the last comments of link's issue on its province-wide builds. Go on only when they say the `default` run has ended and passed its checks. Until then wait, with a background check of that issue every 10 minutes, and write this phase's script meanwhile without connecting. After 12 hours with no such word, stop and report, with no connection made
- [x] `data-raw/barriers_minimal_435.R`: reads only, plus session temp tables, on a local fwapg through `FRESH_PG*`; writes to `data-raw/logs/barriers_minimal_435/`. It runs one watershed group per query over 4 connections, each with a statement timeout, and is timed on 5 groups before the province
- [x] Part A, what comes back. Per persisted build (`fresh_default_minimal`, `fresh_default`), group and species: the raw set, by the access view's SQL over the build's `barriers` and `barrier_overrides` (the views themselves are made in a working schema that is dropped), on every line the group has a segment on, with falls from the group alone, as link's raw table has them. Reduce it by today's statement, its text written into the script so that #432's merge does not move it, and by the three steps. Log the barriers with no kept one at or below them today, and those that come back
- [x] Part B, the cuts missing. A barrier that comes back is a missing cut where a segment would be split there by `frs_break_apply()`'s own rule: the measure rounded to the metre, more than 1 m from both ends. The rest are already cut by another source, and are counted
- [x] Part C, what it touches. For each segment with a missing cut: `access_<sp>` (1 or 2 is accessible, 0 blocked), whether any of the species' barriers lies at or below its start on its own line by measure, the km above and below the lowest missing cut, and its spawning and rearing km, each beside the group's total. Name the column: `accessible` in the habitat tables is set from `access_<sp>` afterwards
- [x] Part D, the walk's own defect. On the lines where the local code falls: segments that read 0 though no barrier of the species is below them by measure on their line, and none on another line by the function. Number and km, for the new issue
- [x] Checks: today's reduction gives the issue's table and the two lines it names, where those barriers are still in the builds; every segment that reads accessible with a barrier inside it is among the missing cuts, or is logged with the reason (the reduction asks `fwa_upstream()` and access asks `fwa_downstream()`, so odd codes can part them)
- [x] Report to the owner: the groups and species, the access overstated that the fix corrects, the access that stays wrong after it and why, the habitat exposed, and how the two builds differ. Put it in #435's body under `## Measured`, with one comment on link's builds issue that points at it
- [x] File the walk's defect as an issue of this repo, after a search for one already open: two positions on one line, the codes, the count of part D, and the sentence in `research/fwa_downstream_walk.md` that already says to let the measure decide
- [x] Commit the script, its logs and the findings

## Phase 2: Tests, then the fix

- [x] Read link's builds issue again before any block of database work in this phase, and once more before the last `devtools::test()`. While a province-wide run is going, wait: write code and help, and connect to nothing
- [x] Fetch, and read whether #432 has merged; if it has, merge `origin/main` first
- [x] The five tests of the issue, live, at 1 m, on tables named by `frs_test_tbl()`, with each test's rows in both orders. Each is held to the rule (every row kept, or a kept one at or below it, one line read by the measures alone), and the named barriers must be kept. All five fail on today's statement
- [x] Five more, at 1 m: on a set of ordinary rising codes the rows kept equal today's; two rows at one position with local codes `100.2` and `100.3` on `100` both stay; the ring of the third test beside a barrier on an unrelated river, where both the river's barrier and one of the ring are kept; a row with no local code ends kept or above a kept one; the output table has the columns of the input and no others
- [x] `R/frs_barriers_minimal.R`: copy the input to `to` as now; take the rows' keys into a session temp table with a fixed order; then repeat until no row is left: keep the rows with no remaining row below them, or the first remaining row where every one has another below it, and drop the rows that have a kept one below them. Delete from `to` what was not kept, and drop the temp table on exit. "Below" is the function's answer, and on one line also a lower measure
- [x] The loop ends only when no row is left: when the step that keeps free rows keeps none, the step for a ring runs, and when that keeps none either, it is done. It never ends because nothing was dropped. Both steps are read from the number of rows a statement reports, so the tests that use a stand-in connection still run; rewrite the one that pins the `DELETE`
- [x] "Below" is asked with `EXISTS` / `NOT EXISTS`, never with `NOT` in front of the function, which can give NULL for a missing watershed code
- [x] Time old and new in turn, old, new, new, old, on the largest raw set of each of three groups. The new one takes no more than twice as long, or the plan of the slow step is read and fixed
- [x] Show the tests can fail: a build without the measure rule, one without the kept-only rule, one that drops a ring, and one that ends when nothing was dropped. Each must fail at least one named test, and the log says which. The first passes all five of the issue's tests when a ring keeps its lowest row, as this one does, so the test of two rows at one position has to catch it
- [x] Help: what is kept, that the call needs a session that can create temp tables, and that the result is a superset of the plain rule on lines whose codes fall. `devtools::document()`, `lintr::lint_package()`, `devtools::test()`

## Phase 3: link's outputs before and after

- [ ] Read link's builds issue again before each block of database work here and in Phase 2. While a province-wide run is going, wait; no build of this phase runs beside one
- [ ] link's test suite on fresh `main` and on the branch, each from its own temporary library, one after the other, compared test by test. The shared library is not touched: link is far behind its release there, and runs may be using it
- [x] TATR and ATNA, built with link's current release on fresh `main` and on the branch, into working and results schemas of their own. The results schemas are first given the `barriers` and `barrier_overrides` of the groups downstream, copied from the persisted build, or access there would read as if nothing blocked below. The stored working tables of those groups are copied first if they are still there, since the issue's counts rest on them
- [x] Every barrier of each raw table is kept or has a kept one at or below it. Every barrier kept before is kept after. Each segment, access or habitat flag that differs is explained by a barrier that came back. The change in km is set beside what Phase 1 gave for the same group
- [x] Drop the schemas this phase made, by name

## Phase 4: Records

- [x] `research/fwa_upstream_predicate.md`: what the measure form does to two positions on one line whose local code falls, how many lines that reaches, and how `frs_barriers_minimal()` guards against it; its row in `research/README.md`
- [x] `CLAUDE.md`, technical notes: the rule the function holds to, in three lines
- [ ] #432: its live tests at 0 pass on this branch; if it has not merged, its body says the clause is no longer needed
- [ ] `/code-check branch`, then archive and open the pull request, `Bump: minor`. Its body says that link's output moves at its next fresh pin, and by how much. The NEWS line is left to the release step

## Owed at the end (reported, done after merge)

- [ ] An issue in link to move its fresh pin to the release that holds this, naming the groups whose cuts, access and habitat move, and that its stored builds are owed again there

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the measure by the issue's own figures and by a scan that runs no reduction; the fix by five tests that fail today and by builds with one step left out; link's outputs by two builds of the same groups that differ only in fresh.
