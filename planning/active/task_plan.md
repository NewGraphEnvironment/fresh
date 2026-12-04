# Task: Backlog move 5: id_segment identity at assignment (#322)

**If we do it:** persisted habitat tables get a key that cannot collide. **If we never do:** orphaned rows keep another run's id_segment, and no constraint catches a duplicate.

Move 5 of `planning/backlog.md`, one batch (batch 2), two members:

| issue | title |
|---|---|
| #218 | Document and enforce that id_segment is unique only within a watershed group |
| #300 | An orphaned species' habitat rows survive custom-AOI runs, and keep an id_segment from the run that wrote them |

The issue names two things for the plan gate: the unique key for persisted habitat
tables (stored data), and a migration or an orphan audit for the rows #300 describes.
They were drafted with a recommendation each, beside two more the plan review raised;
the owner answered all four at the plan gate (below). The plan review ran before this baseline
(`planning/active/review-plan.md`); each phase says what it changed.

## What exploration found (2026-12-03, `origin/main` at 70ac0230, v0.59.0)

Three findings shape the plan. Each is a reading of code, confirmed by the plan
review's own reading, and measured in Phase 0 before anything is built on it.

1. **`id_segment` has three assignment sites, not two, and the third is link's.**
   `research/id_segment_identity.md` and `CLAUDE.md` both say `fresh.streams` carries
   a per-group 1..n sequence "written by an earlier pipeline", since removed. It is
   written by link's current pipeline: link adds `id_segment` to its working streams
   table itself, numbered `row_number() OVER (ORDER BY blue_line_key,
   downstream_route_measure)`, when it prepares a watershed group and again after every
   `fresh::frs_break_apply(segment_id = "id_segment")` round, with a unique index on
   `id_segment` each time (link `main`, `R/lnk_pipeline_prepare.R` and
   `.lnk_pipeline_break_reassign_id()` in `R/lnk_pipeline_break.R`). Its persist
   tables, `fresh.streams` among them, are created with
   `PRIMARY KEY (id_segment, watershed_group_code)` (`R/lnk_persist_init.R`).
   So #218's constraint already exists on the tables link owns, and what is left for
   fresh is the tables fresh itself creates.
2. **fresh creates no unique constraint on any table it writes.** `to_streams`
   (`.frs_persist_streams()`, `CREATE TABLE ... AS SELECT * ... LIMIT 0`) gets no
   index of its own at all; the long-format habitat table (`.frs_habitat_target()`)
   and `<to>_near_river` (`.frs_near_river_table()`) carry plain indexes only.
3. **Changing the value assigned at either fresh site would not close #300.** No
   numbering survives a re-segmentation: a run with a different species list uses
   different gradient classes, so the parent's sub-segments are cut at different
   measures and any ordinal names a different stretch. link constrains the value only
   this far: the rows `frs_break_apply()` inserts into link's table must be unique
   integers, and link renumbers them straight after. What identifies a sub-segment
   across runs is its extent, `(linear_feature_id, downstream_route_measure,
   upstream_route_measure)`: the start alone is not enough, because
   `frs_break_apply()` shortens the original row and keeps its id and its start, so a
   parent's first row has the same start in two runs that cut it differently (plan
   review, finding 4). The streams table holds both measures; the habitat and
   `near_river` rows hold neither.

The key the recommended answer enforces follows from one property of current code:
**within one parent segment, every row of a table comes from one job.** A custom-AOI
overwrite deletes by `linear_feature_id` and reinserts, and a whole-group overwrite
deletes the group, so a parent's streams rows are one job's, and its habitat rows for
one species are one job's. It rests on a premise nothing checks today: `id_segment`
is unique within the working `table`, and `species` has no repeats (plan review).
The plan states it and guards both. The key goes on three tables, where #218 asks
for the habitat tables only, because the habitat key is only as good as the streams
rows it points at:

| table | Freshwater Atlas shape (carries `linear_feature_id`) | a network with no `linear_feature_id` |
|---|---|---|
| `to_streams` | `(linear_feature_id, id_segment)` | `(id_segment, watershed_group_code)` |
| habitat, long format | `(linear_feature_id, id_segment, species_code)` | `(id_segment, watershed_group_code, species_code)` |
| `<to>_near_river` | `(linear_feature_id, id_segment, measure, threshold, distance_max)` | `(id_segment, watershed_group_code, measure, threshold, distance_max)` |

#218's proposed pair, `(id_segment, watershed_group_code)` plus `species_code`, is
refused by valid data on a Freshwater Atlas table: a whole-group run followed by a
custom-AOI run in the same group leaves two jobs' rows in one group, and one job's
derived id can equal the other's base `linear_feature_id` (81 of one measured run's
275 derived ids did; `tests/testthat/test-habitat_partition_293.R` already asserts
duplicates under the pair).

## Decided at the gate

### Answered by the owner at the plan gate, 2026-12-03 (issue #322 body)

1. **The unique key fresh enforces on the tables it creates: (a).** The parent segment
   plus `id_segment`, a unique index on each of the three tables, created when fresh
   first writes one; a table that already holds duplicate keys is refused on every
   write until deduplicated or dropped.
2. **What happens to #300 after this pull request: (b).** Build the extent key next, in
   this move, as a second pull request, whatever the audit counts. So this pull request
   ships the enforced key and the audit, refers to #300 without closing it, and leaves
   the umbrella #322 open for the second pull request; no separate extent-key issue is
   filed.
3. **A target that already carries a unique key fresh did not create: (a).** Leave it:
   fresh adds its own index only to a table with no unique index or primary key.
4. **The move is named for assignment: (a).** Both assignment sites keep their values;
   `R/frs_break.R` and `R/frs_network_segment.R` change in roxygen only.

#### The options as drafted at the park

1. **The unique key fresh enforces on the tables it creates (stored data).**
   - (a) Recommended: the parent segment plus `id_segment`, as in the table above, a
     unique index on each of the three tables, created when fresh first writes one.
     Every row current code writes satisfies it. A second `overwrite = FALSE` append
     of ground already in the table then errors instead of writing a duplicate. A
     table that already holds duplicate keys is refused on **every** write, the
     whole-group run the docs call the repair included, until it is deduplicated by
     hand or dropped. Rows with a NULL in a key column are not constrained. If the
     extent key of decision 2 follows later, every table gets a second index then.
   - (b) Wait: ship no constraint until habitat and `near_river` rows carry both
     route measures, then enforce the extent key once. Nothing stops a duplicate in
     the meantime, and #218 stays open.
   - Phases 1 and 2 are written for (a).
2. **What happens to #300 after this pull request (scope).** The audit in Phase 0
   runs either way.
   - (a) Recommended: this pull request ships the audit and its counts. The piece
     that closes #300 (habitat and `near_river` rows carry both route measures, and
     every read and the unique key match on extent) changes every fresh-written
     habitat and `near_river` table and every `.frs_key_match()` reader, as 0.54.0's
     widening did, so it is its own pull request. It is filed as its own issue naming
     move 5, with the measured counts, and #300 closes with this pull request as
     split into it.
   - (b) Build the extent key next, in this move, as a second pull request, whatever
     the audit counts.
   - (c) If the audit finds no leftover row on any table, close #300 as a documented
     limit and file nothing. That trigger is nearly always met: link drops its
     working habitat table on every run, so a shared instance holds few tables a
     leftover could be in.
   - Phase 4's issue bookkeeping is written for (a).
3. **A target that already carries a unique key fresh did not create (stored
   data).** fresh's own examples write `to_streams = "fresh.streams"`, which on a
   shared instance can be link's persist table, with link's primary key on it.
   - (a) Recommended: leave it. fresh reads the table's unique indexes and adds its
     own only to a table that has none; a table constrained by its owner keeps that
     owner's key, and fresh never builds an index on a table link maintains.
   - (b) Add fresh's index beside the owner's on any target a fresh job writes. On a
     table the size of `fresh.streams` that is a one-time build under a SHARE lock,
     and one more index for every later write by its owner to maintain.
   - Phase 2 is written for (a).
4. **The move is named for assignment, and this plan changes no assigned value
   (scope).** #300 says what closes it reaches both assignment sites.
   - (a) Recommended: both sites keep their values, for the reason in finding 3;
     `R/frs_break.R` and `R/frs_network_segment.R` change in roxygen only; the move
     closes on the enforced key, the audit and the corrected record.
   - (b) Hold the move open until a change at assignment, or the extent key of
     decision 2, has shipped.

### Mechanism choices

No plan gate ran in this pane: the plan was drafted for the coordinator's plan gate.
These are mechanism choices made by the planning session on 2026-12-03, each with its
reason.

- **One chooser and one creator for the unique key**, `.frs_unique_key_cols()` and
  `.frs_unique_key_ensure()` in `R/utils.R`, called by all three writers, as
  `.frs_persist_delete_key()` is for the delete key. Three copies of one rule
  drifting is what the earlier keying defects were.
- **A table that already holds duplicate keys is refused, not skipped.** It follows
  the owner's choice for 0.54.0's legacy tables: refuse with the count and the
  remedy before anything is deleted.
- **The index is found by its columns in `pg_index`, never by its name**, and found
  before any DDL is issued. A name truncated at 63 bytes can collide, and
  `CREATE INDEX IF NOT EXISTS` takes a SHARE lock before it looks (plan review,
  finding 1).
- **`species` is deduplicated in `frs_habitat_classify()`.** A repeated code writes
  every row twice today and would violate the key; nobody means it.
- **`to_barriers` gets no constraint here.** Neither member issue is about it, and
  its identity is a position and a label, not a segment id.
- **The audit script is `data-raw/habitat_key_audit_322.R`**, its logs in
  `data-raw/logs/habitat_key_322/`, with only aggregate files committed, as
  `data-raw/habitat_audit_293.R` does: a file naming every schema on an instance
  does not belong in a public repository.
- **link's suite is compared by hand**, by the method the archive README of move 1
  records, because the automation for it is still an open issue. The installed link
  is far behind its `main`, so both sides install link's `main` into their own
  temporary library, never over the shared one.

## Phase 0: Measure

Nothing in `R/` changes in this phase. Every number is recorded in `findings.md`
with its date and the database it came from. A number that disproves a finding
above, or a duplicate key on a table fresh wrote, stops the phase and goes under
`## Open decisions`.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Read the answers to the open decisions (the issue body's last `### Answered at the plan gate` subsection), record them under "Decided at the gate", and take them out of `## Open decisions`. Ask what is still listed before Phase 1.
- [x] Write `data-raw/habitat_key_audit_322.R`, modelled on `data-raw/habitat_audit_293.R`: it connects through `frs_db_conn()`, sets `statement_timeout`, takes an output directory, and writes `data-raw/logs/habitat_key_322/`. It loads the source tree (`devtools::load_all()`), not the installed package. It records how many tables of each shape it read; a run that read none is not a measurement.
- [x] The audit, part 1, the candidate key: for every streams-shaped, habitat-shaped and `near_river`-shaped table the connection reaches, the count of duplicate groups under the recommended key and under #218's pair (among rows with no NULL key column), the NULL count in each key column, and which unique index or primary key the table already has (`pg_index`). Reported in two sets, tables where some row has `id_segment = linear_feature_id` (numbered by fresh) and tables where none has (numbered by link), as `data-raw/persist_audit_282.R` splits them. Committed as counts by shape, with no schema names.
- [x] The audit, part 2, leftover rows: pair a habitat or `near_river` table with a streams table by name only (`<x>` with `<x>_habitat`, `<x>_habitat_near_river`), and report per pair the share of rows that match a streams row on `(linear_feature_id, id_segment, watershed_group_code)`, so a wrong pairing shows as a share near zero instead of as leftovers. Then, per pair: rows that match no streams row, and parents where a species' set of `id_segment` values differs from the streams table's. An id that happens to match is invisible to this, and the report says so.
- [x] Confirm finding 1 on a table: `fresh.streams` rows numbered in `(blue_line_key, downstream_route_measure)` order within one group, so the research note's correction rests on the table and not only on link's source.
- [x] Reproduce #300 on tables current code builds. The one configuration that keeps both runs' rows: two `frs_habitat()` runs over the 464-row custom AOI the tests call `richfield_aoi`, with two labels from `frs_test_label()`, **one shared `to_habitat`** and `to_streams = NULL`; the first for coho and bull trout, the second for coho alone (their access thresholds differ in `inst/extdata/parameters_fresh.csv`; two species that share one cut identically). Assert the two runs' segment counts differ. Count the first run's bull trout rows against the second run's streams table: how many match no row, how many match a row with the same start and a different `upstream_route_measure`, and how many match on both measures. The middle count is the misreading #300 is about and has never been measured.
- [x] Answer #300's two unmeasured questions with one `pg_temp` fixture each: `frs_cluster(species = NULL)` and `frs_habitat_overlay()`'s species discovery both read species from the habitat table (`R/frs_cluster.R`, `R/frs_habitat_overlay.R`), so a species with only leftover rows is expected to be picked up. Record what each then does. A defect is filed as its own issue, not fixed in this branch.
- [x] Measure the two write shapes the review could not settle by reading: what `overwrite = FALSE` does on a second run over the same ground, and whether a whole-group write from a streams table without `linear_feature_id` into a habitat target that has the column leaves rows with NULL in it. The first is Phase 1's before-number; the second is filed as its own issue if it does.

## Phase 1: Tests first

New file `tests/testthat/test-habitat_key_322.R`. Fixtures are `pg_temp` tables
(`tests/testthat/helper-synthetic.R`) wherever no real Freshwater Atlas rows are
needed; a live test uses `frs_test_tbl()` names. A catalog lookup on a temp table
filters on `pg_my_temp_schema()`. The plan review split the list: the first set
fails before Phase 2, the second must pass before it and after it.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (as Phase 0).

Red before Phase 2:

- [x] `.frs_unique_key_cols()` returns the table above for each of the three tables, in both shapes, from column lists alone (no database, so it runs on CI).
- [x] A habitat target, a `near_river` table and a persisted streams table each carry a **unique** index on exactly the chosen columns after their first write, in both shapes. The lookup tests `indisunique`: in the shape with no `linear_feature_id`, the existing plain `near_river` index has the same columns.
- [x] A second `overwrite = FALSE` append of the same ground raises, and the table holds what it held before. The fixture's **first** write is also `overwrite = FALSE`, so a creator placed under `if (overwrite)` fails it.
- [x] A target that already holds duplicate keys is refused before anything is deleted; the message names the table, the duplicate count and the query that lists them; the row count is unchanged. Once on a plain connection and once inside a caller's `dbBegin()`, where the refusal must arrive as itself and not as "current transaction is aborted".
- [x] A legacy target whose `linear_feature_id` was just added, so its old rows hold NULL, is **not** refused for duplicates among those rows: the NULL-key guard's own message is what the caller sees, and the staged whole-group backfill still completes.
- [x] A target written before this release, with no unique index and no duplicates, gains the index on its next write and keeps its rows.
- [x] Two tables whose names share their first 63 bytes both end up with the index.
- [x] Two connections in one process ensuring the key on one table: the second finds the first's index and issues no DDL; and the lost race (its `CREATE` raising after the other connection built the index) reads `pg_index` again and accepts. Simultaneous statements from one R process are not possible over RPostgres, so the race is driven by a mock that lets the other connection win; the two-worker test is the real concurrent case.
- [x] A target that already carries another unique key (a primary key on the pair, as link's persist tables have) is left with that key alone: no index is added (open decision 3, (a)).
- [x] A repeated species code writes each row once.
- [x] A `to_streams` that holds duplicate keys is refused before the job classifies: the shared habitat table is unchanged after the refused `frs_habitat()` call.

- [x] A target that has not gained `linear_feature_id` yet is not keyed on the pair (added: the sweep found no test reaching that branch).

Green before and after:

- [x] Valid data is admitted: two jobs' rows in one watershed group, where one job's derived `id_segment` equals the other's base `linear_feature_id`, both persist. This is the test #218's pair would fail.
- [x] Leftover rows are admitted: a one-species custom-AOI run over ground that holds another species' rows from an earlier run passes, and the other species' rows are untouched.
- [x] `overwrite = TRUE` over the same ground twice passes with the index in place, on the whole-group key and on the parent key.
- [x] The mocked classify tests in `tests/testthat/test-frs_habitat_classify.R` still pass: the creator returns early for a connection that is not a `DBIConnection`.
- [x] `tests/testthat/test-habitat_partition_293.R`'s enumeration tests pass unchanged (this branch adds no join), and `tests/testthat/test-sql_baseline_323.R` still shows overlay, cluster and connectivity sending the SQL they sent.
- [x] A two-worker smoke test beside the one in `tests/testthat/test-frs_habitat_schema.R` (in that file: the sweep refuses a baseline that skips): two watershed groups, one shared `to_habitat`, inside `local_frs_test_schema()`. It runs the installed package, so it probes a daemon and skips without the branch's code.

## Phase 2: Enforce the key

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (as Phase 0).
- [x] `R/utils.R`, `.frs_unique_key_cols(cols, extra)`: pure, returns the key columns from a table's column list and the table's extra key columns.
- [x] `R/utils.R`, `.frs_unique_key_ensure(conn, to, extra)`, in this order (plan review, findings 1 and 7): return for a connection that is not a `DBIConnection`; read `pg_index` for the table and return with **no DDL** if it has a valid, unique, non-partial index with no expression columns on exactly the key, or, under open decision 3 (a), any other unique index or primary key; count duplicate groups among rows whose key columns are all non-NULL and refuse if there are any; create the index under a deterministic name of at most 63 bytes that carries a hash of the qualified table name; if the create raises, read `pg_index` again and return if the index is now there, else re-raise.
- [x] Call it from the three writers, each outside the overwrite transaction, at these places (plan review, finding 9): in `.frs_habitat_target()` after the legacy-column branch that ends with its `CREATE INDEX`, outside that branch and outside `if (overwrite)`, and after the NULL-key guard so a legacy table gets the guard's message; in `.frs_near_river_table()` beside its existing index statements, which already run before the transaction and the delete; in `.frs_persist_streams()` after `.frs_persist_columns()` and the NULL-key guard, before `dbBegin()`.
- [x] `R/frs_habitat.R`, both job bodies (sequential and mirai): when `to_streams` already exists, ensure its key before `frs_habitat_classify()` runs, so a refusal comes before the job has rewritten the shared habitat and `near_river` tables (plan review, finding 10).
- [x] `R/frs_habitat_classify.R`: `species <- unique(species)` where the argument is first read; `table`'s roxygen says `id_segment` must be unique within it; `overwrite`'s says what `FALSE` does now. `devtools::document()`.
- [x] A refusal reads as the other refusals in `R/utils.R` do: what was found, why no write can proceed, the query that lists the duplicates, and the remedy (deduplicate, or drop and re-run). It names no file under `data-raw/`, which an installed package does not have.
- [x] Prove each guard fires with `dev/mutation_sweep.R` and site lists `dev/mutation_sweep_sites_habitat_key_322{,_pipeline,_classify}.csv` (one per test file that reaches the site, since the sweep re-runs a whole file per mutation): the creator call in each writer, the pre-classify check in each job body, the `indisunique` test, the non-NULL filter, the species dedupe. Every site is caught by a test, or the gap is closed. Record the table in `findings.md`.
- [x] `/code-check` left to the branch review in Phase 5.

## Phase 3: link is unchanged

The owner's standing requirement: a fresh change must not change link's outputs or
stop a link run. link reaches `frs_habitat_classify()` with the default
`wsg_code = NULL` on its working `<schema>.streams_habitat`, so it reaches
`.frs_habitat_target()` and, through the `near_river` build, `.frs_near_river_table()`.
It never calls `frs_habitat()`, `frs_near_river()` or `frs_network_segment()`, so it
does not reach `.frs_persist_streams()` (confirmed by the plan review's trace).

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (as Phase 0).
- [x] List every fresh function link reaches: its exported calls (`lnk_preflight_fresh()` lists them), the four internals it takes through `getFromNamespace()` (`.frs_run_connectivity`, `.frs_habitat_models`, `.frs_near_river_specs`, `.frs_sql_num`) and what those call. Diff each against `origin/main` and name the ones that changed. The four internals' formals are unchanged.
- [x] Show the new index cannot stop a link run, on tables shaped as link builds them (ids 1..n unique within the table, `linear_feature_id` present, one watershed group, the habitat and `near_river` tables absent at the start): classify with a `near_river` rule in the parameters so that table is built, classify again over the same tables (a run resumed at its classify step), `frs_habitat_overlay()` with a bridge, `frs_order_child()`, and `.frs_run_connectivity()` with link's seven arguments, all with the index in place.
- [ ] Measure the cost on that shape (script committed, not run: budget; owed): the classify step with and without the index on one large group, each twice with the settings interleaved; the wait a second connection's ensure call meets while a first holds its overwrite transaction open (it should issue no DDL and not wait); and the one-time build on a large existing `to_streams`.
- [x] link's test suite against fresh `main` and against this branch, each from its own temporary library holding link's `main`, compared test by test (`planning/archive/2026-11-issue-318-watershed-group-keying/README.md` has the method). Every status and pass count identical, or the difference explained.
- [x] Not run, and said so in the pull request: a full link pipeline per watershed group, which needs link's provincial persist schema.

## Phase 4: Say what is true

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (as Phase 0).
- [x] `research/id_segment_identity.md`: correct "written by an earlier pipeline" to finding 1 (three assignment sites, which artifact each produces, and that link's persist tables carry a primary key on the pair); add the unique key fresh enforces, the premise it rests on and why the pair is not it; add Phase 0's leftover counts and why a start measure alone does not resolve a leftover row; re-date each section touched and the header. `research/README.md`'s row for the file changes with it.
- [x] `CLAUDE.md`, above the convention marker: the same correction in "Generated column names"; the enforced key in one bullet; "joined to geometry via `id_segment`" under Key Patterns; and the `{to_habitat}` column list under "Output table structure", which leaves out `watershed_group_code`, `linear_feature_id` and `wetland_rearing`.
- [x] #218's first ask, every sentence that calls `id_segment` unique. List each with a verdict, in `R/frs_network_segment.R`, `R/frs_break.R`, `R/frs_habitat_classify.R`, `R/frs_near_river.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat.R`, `R/frs_cluster.R`, `R/frs_order_child.R`, `R/frs_feature_index.R`, and any other a grep of `R/` and `man/` finds. The rule (plan review, finding 15): "unique only within a watershed group" is true of a table link numbered and **false** of a shared table fresh built, where two jobs' ids collide inside one group; each such sentence says which, or names the key instead. `frs_break_apply()`'s `segment_id` gains the sentence that new rows take `max + row_number()` and are unique within `table` only. `devtools::document()`.
- [x] `NEWS.md`: one bullet under the development heading, saying what is enforced, on which three tables, what an `overwrite = FALSE` append and a table with duplicates now do, and that a repeated species is written once. No version change; `Bump: minor` goes in the pull request body.
- [x] Issue bodies, edited and not appended: #218 says what shipped and why the key differs from the one it proposed; #300 gains the measured counts, and its `data-raw/` path is corrected to `data-raw/habitat_audit_293.R`.
- [x] Decision 2 is (b): no extent-key issue is filed. #300's body says the extent key is the second pull request of move 5, and #322's body says the move continues after this pull request.
- [x] `pkgdown::check_pkgdown()`; `lintr::lint_package()` compared per file against a worktree of `origin/main`.

## Phase 5: Review, archive, pull request

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 322 322-backlog-move-5-id-segment-identity-at-as --batch 2` (as Phase 0).
- [ ] `devtools::test()` on the committed tree, nothing edited while it runs; `NOT_CRAN=true` on any single-file re-run.
- [ ] The two-worker test against an installed copy: `R CMD INSTALL --library=<lib> .`, then `testthat::test_file()` with `load_package = "installed"`, and the record says PASS, not SKIP (plan review, finding 2).
- [ ] `/code-check branch`, three rounds at least, ending on a list of every claim the branch writes with its evidence.
- [ ] `git fetch` and read what landed on `main` while the branch was built; merge `origin/main`, never rebase.
- [ ] `/planning-archive`, the README carrying `## Measurement` and `## Evidence` (`data-raw/logs/habitat_key_322/*`).
- [ ] `/gh-pr-push`: the body closes #218, refers to #300 and the umbrella #322 without closing them (decision 2 (b): the extent key is this move's second pull request), and carries `Bump: minor`.

## Owed at the end (reported, done after merge)

- [ ] link's own pre-run check at its next fresh pin bump, which is where a full pipeline per watershed group runs against this release.
- [ ] The audit on any database the build session could not reach, with the counts added to the extent-key issue.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The key admits valid data and refuses a duplicate:** Phase 1's tests, each guard shown to fire by Phase 2's mutation sweep.
- **The key holds on tables that exist:** Phase 0's audit, duplicate groups by shape and by who numbered the table, on every database reached, with the count of tables read.
- **link is unchanged:** Phase 3's function diff, the link-shaped fixture, the lock-wait measure, and link's suite compared test by test.
- **The research note and `CLAUDE.md` are true:** finding 1 confirmed on a table in Phase 0, and Phase 4's claim list.
- **#300's size is known:** Phase 0's leftover-row counts, on the shared tables and on the reproduction, split by no match, start-only match and full match.
