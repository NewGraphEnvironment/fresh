# Task: Backlog move 10: connectivity step, parameter reads and the whole-group persist key (#355)

**If we do it:** the connectivity step and the habitat readers take from their inputs what the docs say they take. **If we never do:** a blank cluster direction stops a run, a second connectivity rule is silently ignored, the wide and long outputs disagree on reservoirs and on the lake rearing rule, the overlay's docs promise rows that do not count, and a whole-group classify from a table without `linear_feature_id` writes rows with no parent segment.

Move 10 of `planning/backlog.md`. Two batches, one phase each, one pull request:

| batch | issue | title |
|---|---|---|
| 11 | #352 | Connectivity step: the first requires_connected spawn rule governs all of a species' spawning |
| 11 | #349 | A blank cluster_direction in parameters_fresh.csv reads as "" |
| 11 | #330 | frs_habitat_species() lake_rearing reads lakes only |
| 11 | #362 | frs_habitat_species() lake_rearing tests channel width with no area floor |
| 11 | #351 | frs_habitat_overlay(): docs say indicators are whitespace insensitive |
| 11 | #384 | The lake-adjacent spawning statement still inlines rearing_segs into a correlated EXISTS |
| 15 | #353 | A whole-group classify from a table without linear_feature_id writes NULL parents |

## Decided at the gate

Drafted 2026-12-24 by the planning session for the coordinator's plan gate; no one approved it in this pane. Each item is a choice of mechanism, decided here with its reason, except item 3, which changes what a caller of one exported function gets and is put to the owner below. None changes stored data's keys or what a link run writes. A Plan agent reviewed the draft before the baseline (`review-plan.md`); lines marked *(review)* are what it changed.

1. **#352: one connected target and distance per species, and the loader refuses a second.** The step already works this way, and every rules file in fresh and link `main` already fits it (SK and KO carry two connected spawn rules each, both `rearing` within 3000 m; `findings.md`). So no output changes and no file in use is refused. A check per rule would need to know which rule classified each segment, which no table records, to serve a case no file has.
   - "Differ" includes one rule giving `connected_distance_max` and another leaving it out: today the first rule's silence wins and the second's distance is never read.
   - A spawn rule may name only `rearing` as its target. The waterbody arm never reads the target, and spawning connected to spawning tests nothing, so `spawning` there is an error that nobody is told about. No file in use has it. With one legal target left, the two-rule check compares distances only. *(review)*
   - The guarantee is the loader's. Rules built in memory skip it, and the step still reads the first connected rule there. *(review)*
   - A species that mixes connected and unconnected spawn rules still loads. The docs say the check covers all of its spawning.
2. **#349: treat a blank (`""`, or spaces only, as the near_river columns are read) as missing where the step reads the two directions,** not at each CSV read. link reads its own CSV and passes the frame in, so a fix at fresh's read sites would miss it. The CSV read sites and the examples stay as they are.
3. **#330 and #362: how, if the owner takes option (a) of open decision 1.** `frs_habitat_species()` reads the L rule's polygons and floor through the code `frs_habitat_predicates()` uses, and drops the channel-width test. No link code calls it.
   - It does not apply `requires_connected`: this function runs no connectivity step for any habitat type, so its lake rearing equals `frs_habitat_classify()`'s, before `frs_habitat_connect()`. The docs say so.
   - A species with no L rule, or parameters loaded with no rules, gets the column with nothing set, as `frs_habitat_classify()` gives FALSE. Before, it got lake rearing by channel width.
   - `habitat_type`, which the function builds from its flags, moves with it. *(review)*
4. **#351: correct the sentences.** Widening the test changes which known-habitat rows count, for link too, and nobody has asked for tab-padded or `1.0` indicators.
5. **#384: measure, and keep the present text unless `MATERIALIZED` wins** by the rule in #355's body. Leaving it alone is a valid outcome.
6. **#353: refuse, in the chooser, so every writer has it.** Only one direction for a whole-group job: the target has `linear_feature_id` and the source does not. Filling the insert from the target instead could only write NULL there. In the other direction nothing is lost, and both writers add the column to the target before they ask, so it is not refused.
7. **The slow statement noted in #355's body** (the insert that lists the waterbodies a bucket touches) is not a member. It is timed beside #384 and, if it is slow with nothing else running, filed as its own issue naming move 10. It is not changed here.

## Open decisions

1. **Should `frs_habitat_species()` mark lake rearing by the same rule as `frs_habitat()`?** This older function writes one table per species. It marks a lake line as lake rearing by the width of the stream through it, and leaves reservoirs out. `frs_habitat()` goes by the lake's or reservoir's area. No code in our repositories calls the older function outside fresh itself, and link does not.
   - (a) Recommended: yes, use the area rule. Anyone who runs the older function gets different lake rearing and `habitat_type` from then on: lakes and reservoirs at or above the species' minimum area count, and stream width no longer matters. In the one place this was compared (coho, Byman-Ailport), the kilometres went from 13.3 to 37.4. A species loaded with no rules gets no lake rearing. Tables already written do not change, and the change can be undone by reverting it.
   - (b) No, leave it as it is and say so on its help page. Nobody's numbers change, and the two functions keep disagreeing about lakes and reservoirs.
   If not answered: the build uses the area rule, as (a).

## Phase 1: Batch 11: connectivity step and parameter reads

Each checkbox is one commit with its tick, unless a line says otherwise.

- [ ] Before building: the backlog's members re-check for batch 11, as /planning-init step 4 gives it. On any answer but free, build nothing of this batch: write it under `## Open decisions` and stop.
- [ ] Read #355's body for a dated `### Answered at the plan gate` subsection. Record the answer to decision 1 under `## Decided at the gate` and move it out of `## Open decisions` (the heading goes with it). Unanswered, take its `If not answered:` line and say so in the pull request body.
- [ ] Before building: a local database built by `docker/` answers (`docker/README.md`, "Restart after stop"), and the test session points at it, proved by a query. Live tests that skip prove nothing here. If it cannot be started, build what needs no database, leave the rest unticked and say so.
- [ ] Record the "before" of link's suite against fresh `main` now, from its own temporary library, on the local database. Start from link's `data-raw/logs/kokanee_connect_636/link_suite.R`, run from a detached worktree of link so its output does not land in link's tree. Record link's commit; the branch run in Phase 3 uses the same one. *(review)*

### 1a. #352, the loader

- [ ] Tests first, in `tests/testthat/test-frs_params.R`: two connected spawn rules with different distances are refused; so are one with a distance and one without; so is `requires_connected: spawning` on a spawn rule; the message names the species and both rules. Two with the same target and distance load, `3000` beside `3000.0` included, and so does a connected rule beside an unconnected one. The bundled rules file and each file under `tests/testthat/fixtures/predicates_0410/` load.
- [ ] The existing test "spawn requires_connected rules are unchanged by the rear checks" loads one rule without a distance beside one with 3000, which is the case now refused. Give both 3000, so it keeps testing what its name says.
- [ ] Implement in `R/frs_params.R`: one validator over a species' spawn rules, called beside `.frs_validate_rear_connected()`. Compare distances as numbers. In `frs_habitat_connect()`, leave the reading of the first rule as it is, with a comment saying that the loader guarantees one distance, and that rules built in memory are not checked. *(review)*
- [ ] Docs: `frs_habitat_connect()` and the rules section of `frs_habitat()` say that a species has one connected target and distance for spawning, that it covers all of the species' spawning whichever rule classified it, and that with a lake or wetland rearing rule the check is made against that waterbody.

### 1b. #349, blank directions

- [ ] Tests first, in `tests/testthat/test-frs_habitat_connect.R`, with `frs_cluster()` mocked to record its arguments: `""` and `NA` give `"upstream"` for the rearing direction and `"both"` for the spawning one; `"downstream"` passes through; `" "` does as `""`; a frame read by `read.csv()` behaves so too, from a file where one row has a direction and another is blank (a column that is blank throughout reads as `NA` and would pass today). Red before the change. *(review)*
- [ ] Implement in `R/frs_habitat.R` with one small helper used at the two direction reads. The numeric settings are not touched. `params_fresh`'s documentation says a blank setting takes its default, and names the defaults.

### 1c. #330 and #362, the wide path

Under decision 1 (b), build only the last box: the page says the function keeps its own rule, how it differs from `frs_habitat()`, and why; and a no-database test pins the present lake rearing statement.

- [ ] Move `build_wb_pred()` out of `frs_habitat_predicates()` into an internal function, so both paths build one text. No alias argument: the wide path's own `UPDATE <to> s` declares the `s.` the text uses. *(review)* `frs_habitat_predicates()` returns the text it returned before: the fixture tests under `predicates_0410` and "frs_habitat_predicates() called as link calls it returns today's text" pass unchanged.
- [ ] Tests first, in `tests/testthat/test-frs_habitat.R`. (i) No database: the statements `frs_habitat_species()` sends for lake rearing name both polygon tables, carry the L rule's floor where it has one and none where it does not, and, in that statement alone, never name `channel_width` (the spawning and rearing ones do); with no L rule the column is added and nothing is set. (ii) Live, on a network made for this test. *(review: the draft's `pg_temp` target could not work.)* What it needs:
    - `to = frs_test_tbl(...)`, dropped on exit: `frs_break_apply()` lists the target's columns from `information_schema` by schema name, which finds nothing for `pg_temp`. The base table, breaks and polygons can stay in `pg_temp`.
    - `LineStringZM` geometry whose M values are the stored measures: `frs_col_generate()` rebuilds the gradient and measures from Z and M, so the shared 2D fixtures would lose both.
    - An empty table as `breaks_habitat`: left `NULL`, the function reads the real stream network.
    - Barriers on segment ends, so nothing splits and the sets compare on `id_segment`; the same barriers as `<streams>_breaks`, labelled to block, for `frs_habitat_classify(gate = TRUE)`.
    - `.frs_waterbody_tables()` mocked to small polygon tables, still answering for `R` and `W`, and a species whose L rule has a floor (bundled coho has none).

    Segments: a lake above the floor, a lake below it, a reservoir above it, a lake line with no channel width, and an inaccessible lake line. The segments with `<sp>_lake_rearing` TRUE are the ones `frs_habitat_classify()` marks `lake_rearing` on the same network and barriers, compared as sets, and the set is written out in the test, not only compared.
- [ ] Implement in `frs_habitat_species()`. `frs_classify()` needs a range, a break or an override, so it cannot make this call without the channel width: add the column and send one `UPDATE <to> s`, for accessible segments, setting TRUE and leaving the rest NULL as the other labels are. Keep it inside the present `ranges$rear` condition, so the species that get the column are the same.
- [ ] Docs: `frs_habitat_species()`'s page says what lake rearing is, that it is not filtered by connection to spawning, that `frs_habitat()` is the path that is, and that a species with no rear ranges gets no column even if it has an L rule. Correct `CLAUDE.md`'s sentence under "Waterbody area floors" that says the wide path still hard-codes lakes.

### 1d. #351, the overlay's docs

- [ ] A live test of `.frs_truthy_sql()` over literal values, pinning what the docs will say: `'true'`, `' T '`, `'1'`, integer 1 and boolean TRUE count; a tab-padded `'true'`, a trailing newline, numeric `1.0`, `-1` and NULL do not.
- [ ] Correct every copy of the sentence: the roxygen of `frs_habitat_overlay()`, the bullet in `NEWS.md` under 0.22.0, and the header comment of `tests/testthat/test-frs_habitat_overlay.R`. Search for "insensitive" to find any other.

### 1e. #384, the timing

- [ ] `data-raw/connected_waterbody_384.R`, with logs in `data-raw/logs/connected_waterbody_384/`. It uses fresh alone and builds in a schema of its own (`options(fresh.schema_working)`), dropped at the end by the run that made it. One build per group holds both species, since the working tables are named for the group and two builds of one group would overwrite each other. For each species it runs the pipeline to the connectivity step, keeps the rows as they enter `.frs_connected_waterbody()`, and captures the spawning statement's text from the function itself, so what is timed is what the package sends.
  - *(review)* Time against the pipeline's own streams and habitat tables with their indexes, restoring the habitat rows in place. A `CREATE TABLE AS` copy drops the indexes the present text depends on and would favour the other arm. Log `pg_indexes` for both tables.
  - *(review)* Each run inserts into a fresh, empty target table. The function's own already holds the downstream trace's segments, so a comparison there could pass on those alone.
  - Groups: first a count per group of segments inside lakes and reservoirs at or above the SK and KO floor, where those species are present. That count only shortlists. Build the top four and one small group, count the rows with `rearing` TRUE as they enter the step, and take the largest from that. Record both counts. *(review)*
  - Arms: the present text, and the same with `rearing_segs AS MATERIALIZED`. Each with `lake_adjacent` on and off, on the same tables after `ANALYZE`.
  - Order A B B A, at least three rounds after one discarded warm-up, with the number of other active sessions and the host's load recorded beside each run. One group and species per invocation, each about a minute; never two timings at once. Building the inputs may run in parallel, before any timing starts.
  - Both arms keep the same segments, compared both ways, and the count is above zero.
  - One `EXPLAIN (ANALYZE, BUFFERS)` per arm on the largest input.
- [ ] In the same session, on Bulkley for BT with nothing else running: time each of the three inserts into the bucket's `keys_tbl`, for lake and for wetland rearing, and keep the plan of the slowest. It was also seen unfinished after about 6 minutes on lake rearing, with four species in one run (archive of #325). *(review)* If any takes more than 10 s alone, file an issue with the plan and the numbers, naming move 10. Otherwise record that the time seen came from the four runs side by side.
- [ ] Apply the rule: change the text only if, with `lake_adjacent` on and off alike, the new one is faster on the largest input by more than the spread of the repeats, and slower on no other by more than that spread. *(review)* If it changes, add a unit test beside "materializes valid_clusters" and say in the comment what was measured. If it does not, put the numbers in the comment at the statement in one or two lines, so the question is not asked again. Record the result in #384 either way.

## Phase 2: Batch 15: whole-group persist key

- [ ] Before building: the backlog's members re-check for batch 15, as /planning-init step 4 gives it. On any answer but free, build nothing of this batch: write it under `## Open decisions` and stop.
- [ ] Re-measure #353 on the branch: with the `pg_temp` network of `tests/testthat/helper-near_river.R`, a target that has `linear_feature_id` and no measures, written by a whole-group classify from a table without the column. Record the rows and how many have a NULL parent. If something merged since already refuses it, say so in #353 and keep only the tests.
- [ ] Tests first. In `tests/testthat/test-utils.R`: the chooser refuses a whole-group job when only the target has `linear_feature_id`, naming the source; it returns `watershed_group_code` when both have it, when neither has, and when only the source has. In `tests/testthat/test-habitat_key_322.R`, live: the classify above is refused and the target's rows are unchanged, and `.frs_persist_streams()` refuses the same shape with its rows unchanged; the same refusal holds with `overwrite = FALSE`, the append #353 names; a network where neither table has the column still writes by whole group. Assert unchanged rows, not that nothing was written: a missing flag column can be added before the refusal. *(review)*
- [ ] Implement in `.frs_persist_delete_key()`, in the whole-group branch. The message says the rows would have no parent segment and what to do: classify from a table that carries the column, or write to another table. It does not speak only of a delete, since an append is refused too. Update the function's own documentation and `frs_habitat_classify()`'s `wsg_code` or `to` entry.
- [ ] `research/id_segment_identity.md`: replace the sentence that says #353 records a way fresh writes NULL parents, and update the provenance line.

## Phase 3: Together

- [ ] `tests/testthat/fixtures/sql_baseline_323.rds` is unchanged and its test passes. #349 and #352 are not meant to move a statement; if it fails, the change is wrong, not the fixture. Do not re-freeze it.
- [ ] Prove the new tests bite, in a detached worktree, restoring each defect in turn and recording which test fails: the validator not called; an absent distance read as equal; `spawning` allowed as a target; the blank check removed at each read; the lakes-only table; the floor dropped; the access test dropped; a species with no L rule given every lake; the channel-width test back; the chooser's refusal removed; the refusal made two-way.
- [ ] link's suite against the branch, from its own library, at the link commit and on the database Phase 1 recorded, compared test by test with that base. Not at the same time as any other run of link's suite, unless its tests are shown not to share table names. Then the `link-tests` workflow on the pull request.
- [ ] One link-shaped run before and after: `frs_habitat_classify()` then `frs_habitat_connect()` on one group with SK or KO, using link's `default` rules and parameters, row for row identical.
- [ ] `NEWS.md` under the development heading: the loader's refusals, the blank direction, the wide path's new lake rearing (what changes for a caller, `habitat_type` included; reservoirs and the floor in, the channel-width test out), the whole-group refusal, and #384 only if its text changed. No version change; the pull request body carries the `Bump:` line.
- [ ] `devtools::document()` leaves nothing to commit (each commit that changes roxygen carries its own `man/`), `lintr::lint_package()` compared with `main` per file and linter, `pkgdown::check_pkgdown()`.

## Validation

- [ ] Tests pass, by a logged summary in which the new live tests ran and were not skipped. Split the suite by file into several processes run side by side: its table names are per run, so they do not collide. Add up the counts and check that every file ran once. Timings (1e) never run beside it.
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **link's output does not move:** the frozen SQL baseline, the link-shaped run compared row for row, and link's suite test by test.
- **#352:** the files in use load, and each refused shape is one the step would have misread.
- **#349:** the recorded `frs_cluster()` arguments, from a frame read off disk.
- **#330 and #362:** the wide and long paths mark the same segments on one network whose answer is written out.
- **#351:** the values in the docs are the values in the test.
- **#384:** the committed script and logs, with equal segment sets.
- **#353:** the reproduction is refused with the target's rows unchanged.
