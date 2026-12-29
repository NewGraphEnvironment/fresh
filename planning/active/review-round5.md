# Code check round 5 (enumeration), #420

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: 15 headings (the 14 under `## Mechanisms`, and "Documentation Staleness"); 24 not read.
- `code-check-r.md`: 13 headings (data-raw loads the source tree; `on.exit()` at top level; a database driver's value; `nzchar(NA)`; zero-length `paste()`; `information_schema` lookup; Postgres row order; `c(name = x)`; `sprintf("%g")`; Rscript reads as it runs; regenerated binaries; `$` partial match; a value compared as `::text`, long lines cut); 129 not read.
- `code-check-shell.md`: 0 headings; 79 not read (the branch changes no shell that runs).
- `code-check-spatial.md`: 0 headings; 103 not read (the branch changes no spatial operation).
- index, diff and changed files read from file

## Enumeration

79 members: (a) 35, (b) 39, (c) 5. Verdicts: 77 hold (some on the record alone, marked), 2 false: c1 (reported below) and b9 (in part, not material).

### (a) data-raw comments and user-facing or stamp strings (35)

"demo" means re-run here on session temp tables in the local database.

| # | where | member | source of truth | verdict |
|---|---|---|---|---|
| a1 | load.R:1 | which load a check reads | code | holds |
| a2 | load.R:3 | sourced by the two checks | both `source()` lines | holds |
| a3 | load.R:3-5 | 2026-12-27 build changed the annual flow on some segments, added `area_source` | wet `research/discharge_publish.md` | holds |
| a4 | load.R:5-6 | names the load; stops without the column unless NR_OLD_LOAD=1 | code, demo | holds |
| a5 | load.R:8 | names are `schema.table` | `nr_quoted` | holds |
| a6 | load.R:8-9 | each part quoted, case kept | demo (wrong-case name stops) | holds |
| a7 | load.R:18 | one row, or none | query, demo | holds |
| a8 | load.R:18-19 | by oid, session temp table included | demo | holds |
| a9 | load.R:31-32 | stops before a check writes: absent table; old load unless `allow_old` | code, demo, call order in both scripts | holds |
| a10 | load.R:36 | "does not exist: load wet's monthly discharge first" | demo | holds |
| a11 | load.R:41-42 | no column, so a load from before the build | wet record | holds |
| a12 | load.R:42 | its annual flow is not that build's | measured here: older load against the published balance parts differs | holds |
| a13 | load.R:43 | "Set NR_OLD_LOAD=1 to run on it" | code | holds |
| a14 | load.R:43-44 | a reload drops the table, so copy its annual flow first | wet record: the loader refuses the old table and says to drop it | holds (compressed; errs on the safe side) |
| a15 | load.R:44-45 | "The load it holds:" and its lines | demo | holds |
| a16 | load.R:51-52 | from `wet_load`, one row per part, beside the table by default | wet loader, demo | holds |
| a17 | load.R:52-53 | no monthly historical record: the table comment | code, demo | holds |
| a18 | load.R:58-62 | `area_source` present / absent (before the build) | code, demo | holds |
| a19 | load.R:100 | `source: comment on <table>` | demo | holds |
| a20 | load.R:96 | "not recorded (the table has no comment)" | demo | holds |
| a21 | load.R:104-105 | note: comment names only the last scenario and not historical | wet loader's comment text, demo | holds |
| a22 | load.R:70-82 | fillers "not recorded" and "none" (subset) | nullable columns, demo | holds |
| a23 | load.R:111-112 | output folder from `var`, else default | code | holds |
| a24 | check.R:10 | the stamp names the load | stamp lines, old259 stamp | holds |
| a25 | check.R:11-12 | old table stops the script before it writes, unless NR_OLD_LOAD=1 | guard precedes folder and `DROP SCHEMA` | holds |
| a26 | check.R:61-63 | writes three files to default or NR259_OUT, drops the schema | code (the no-REFERENCE case is stated elsewhere in the header) | holds |
| a27 | check.R:81 | "Before anything is written" | call order | holds |
| a28 | check.R:81-82 | read once, a reload cannot change what the stamp names | code | holds |
| a29 | check.R:118-120 | `frs_near_river()` keeps other pairs' rows (#293), so segments within 1 km would be held twice | `R/frs_near_river.R` scoped delete; October 2,118 against 4,236 | holds |
| a30 | check.R:120 | `near_1km` is the 1 km walk "the two are compared with" | the two EXCEPT queries | holds (loosely worded) |
| a31 | check.R:189 | stamp `load <name>: <value>`, including `older allowed` | old259 stamp (label renamed since, as findings says) | holds |
| a32 | measure.R:21-24 | stamp names the load; old table stops before writing | call order, old262 stamp | holds |
| a33 | measure.R:29-31 | writes to default or NR262_OUT, drops the schema | code | holds |
| a34 | measure.R:52-53 | before anything is written; read once | code | holds |
| a35 | measure.R:144 | stamp `load_<name>: <value>` | old262 stamp | holds |

### (b) planning/active sentences and ticked boxes written by the build (39)

| # | where | member | source of truth | verdict |
|---|---|---|---|---|
| b1 | task_plan intro | 20,186 changed of 20,497 adjusted where the balance is default; column added | wet record | holds |
| b2 | task_plan decisions | decision 1 answered (a) | issue #420 body | holds |
| b3 | task_plan P1 | load record confirmed and written into findings | findings "Read at the build" | holds |
| b4 | task_plan P1 | `nr_load_guard` as described | code, demo | holds |
| b5 | task_plan P1 | `nr_load_stamp` as described | code, demo | holds |
| b6 | task_plan P1 | `nr_out_dir` | code | holds |
| b7 | task_plan P1 | shown on temp tables | findings, demo | holds |
| b8 | task_plan P2 | source the helper; guard before the first `DROP SCHEMA` | code | holds |
| b9 | task_plan P2 | drop the walk table, "say so in the comment" that the check now is a real comparison | check.R:118-120 | false in part: the table is dropped, but the comment does not say the check compared the walk with itself; not material (no tracked record came from such a run) |
| b10 | task_plan P2 | add the load lines to the stamp and the NR_OLD_LOAD state | old259 stamp | holds |
| b11 | task_plan P2 | output folder from NR259_OUT, after the guard | code | holds |
| b12 | task_plan P3 | same guard, load lines beside `wet_rows`, NR262_OUT | code | holds |
| b13 | task_plan P4 | refusal before the scratch schema, names the load | findings (record), code path | holds (record) |
| b14 | task_plan P4 | older-load runs finish; stamps say older; 2,118 and 22,523 | old259, old262 | holds |
| b15 | task_plan P4 | "Not run: the local table had not been reloaded" | local table has no column | holds |
| b16 | task_plan P4 | stamp matches October's apart from date, version, times, load lines and reference-walk lines; quoted figures | `diff` of the two stamps | holds |
| b17 | task_plan P4 | refusal proved by schema list, leftover schema, non-zero exit | findings (record) | holds (record) |
| b18 | task_plan P4 | reference branch parse-checked only | stamp lacks reference lines | holds |
| b19 | task_plan P4 | tracked logs unchanged | `git diff` empty | holds |
| b20 | findings Read | `wet_load` columns and types of 0.15.0 | installed loader | holds |
| b21 | findings Read | 43 parts, 102,790,688 rows, commit, build time, one recipe, whole load, load time | wet record and manifest (parts, rows, commit, built); load time and recipe count on record only | holds |
| b22 | findings Read | guard passes there and the stamp names those values | record only (that database is not to be read here) | holds (record) |
| b23 | findings Read | local database: older load, no column, no `wet_load`, comment's build | demo | holds |
| b24 | findings Read | list of temp-table results | demo reproduces them | holds |
| b25 | findings Runs | refusal: exit 1, names load, marker survives, no folder | code path | holds (record) |
| b26 | findings Runs | BULK check against October; 2,118 / 22,523 / 0 | diff of stamps | holds |
| b27 | findings Runs | label renamed afterwards | old259 stamp and code | holds |
| b28 | findings Runs | measure check: coverage and equivalence identical, found differs in `walk_s` | old262 against tracked | holds |
| b29 | findings Runs | 311.9 s / 72.9 s, 9.7 s / 16.3 s; another query running | stamps; the other query on record only | holds |
| b30 | findings Runs | tracked files unchanged | `git diff` empty | holds |
| b31 | findings Round 3 | 20,497 is adjusted with balance default | wet record | holds |
| b32 | findings Round 3 | 20,186 changed against the build before | wet record | holds |
| b33 | findings Round 3 | an older load (2026-10-24 included) differs on more; message and header give no count | measured here: the local load differs on 20,220 adjusted segments and many unadjusted ones | holds, reading "older" as older than the build before |
| b34 | progress | merged main; only backlog.md moved, another move's tick | `git log 69afe8e..5820f2bc` | holds |
| b35 | progress | decision 1 recorded (a) from the issue | issue body | holds |
| b36 | progress | Phase 1 commit; temp tables and a real record, read-only | `git log`, findings | holds |
| b37 | progress | Phase 2 and 3 commits, Phase 4 ticks in the latter | `git diff --stat` per commit | holds |
| b38 | progress | Phase 4 runs; reload item not run | outputs | holds |
| b39 | progress | rounds 1-2 clean, round 3 one, round 4 two, with their commits | commit messages and stats; the review files were not opened | holds (record) |

### (c) other copies of a fact the branch changed or corrected (5)

| # | where | member | verdict |
|---|---|---|---|
| c1 | planning/backlog.md:320 | wet "changed that flow on 20,497 segments" | false (finding below) |
| c2 | planning/active/findings.md:10 | "changes only where the balance is the default: 20,497 segments" | holds: a quotation of the issue, with the distinction recorded under "Code-check round 3" |
| c3 | planning/archive/2026-12-issue-422-backlog-sweep/ (backlog_edits.py:51, review-round1.md:65) | the same 20,497 sentence | holds as an archived record of what that sweep wrote; not to be edited |
| c4 | findings "Verification runs" | the old stamp label `older_load_asked` | holds |
| c5 | both script headers, helper header, task_plan | the stop rule and NR_OLD_LOAD=1 | holds: all say the same |

### Code and private text

The changed R was read again against the demo: no defect found. The load is resolved, guarded and read before any write in both scripts, and no second hard-coded read of the discharge table remains. Searched the three scripts and the build's planning files for machine labels, home paths, local hosts and ports, private network names, environment files and database variables: none.

## Findings

- **[severity: fragile]** planning/backlog.md:320 — move 28's entry says wet changed the annual flow the checks read "on 20,497 segments" in the 2026-12-27 build. 20,497 is the count of adjusted segments whose default is the balance; wet records a changed default annual flow on 20,186 of them. task_plan.md:4-5 was corrected and this copy was not. It is text from main that this branch does not edit, and nothing runs from it, so it only misleads a reader of the record. Fix by giving the sentence task_plan's wording, for instance when the move is ticked.
  **Rule:** `code-check.md`, "Documentation Staleness"
