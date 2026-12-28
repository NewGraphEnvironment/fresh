# Review round 1: branch diff, by enumeration of claims (#422)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped), and Do not edit files a long test run is reading; Test the cold/create path of idempotent code, not just the warm no-op; Do not write to an artifact a human is testing on; Documentation Staleness; An assertion that matches an interpolated value cannot see the claim around it; Process Visibility; Secrets in Committed Files; Credentials; Gitleaks pre-commit hook (their longest lines cut at 700 to 900 characters). 16 of 39 headings not read.
- `code-check-r.md`: A `data-raw/` script must load the source tree; `on.exit()` at a script's top level; A database driver's value; A value compared as `::text`; An `information_schema` lookup; Postgres row order; Rscript reads a script as it runs; `paste()` with a zero-length argument; `R CMD build` ships every top-level directory; Regenerated binaries churn git; `sprintf("%g", x)`. 128 of 139 not read.
- `code-check-shell.md`: `gh` CLI; `gh api` prints an HTTP error's body; A failed `git fetch`; `git diff a..b` compares TIPS; Paths; A `git push` can land. 72 of 78 not read.
- `code-check-spatial.md`: FWA lookup area follows watershed codes; A relation between FWA watershed codes is not a place; A point on a polygon edge; FWA main flow is not edge type 1000 alone. 99 of 103 not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:320 (batch 28; the same text at planning/active/backlog_edits.py:51) — `data-raw/near_river_check.R` writes wrong counts to its stamp on current `main`, and batch 28 neither says so nor would catch it. The batch exists so that a difference from the October record can be traced to the load. As written, a builder ships a stamp that names the load beside counts that are wrong for a reason in the script, and the difference then reads as the load's.
  - **Cause.** The script walks twice into one table, `near`, at 1 km and then at 20 km (lines 101 and 104). In October `frs_near_river()` deleted the whole group first, so the second walk replaced the first (`R/frs_near_river.R` at 450bdb57, lines 175-177). Since #293 the delete covers only the `(measure, threshold, distance_max)` pairs of the call (`R/frs_near_river.R` on `origin/main`, "Scoped to the pairs this call walks"; `.frs_near_river_pairs_in()`). So the 1 km rows stay, and every later read of `near` that does not filter on `distance_max` counts them twice. The script has not been edited since #262/#263 (450bdb57).
  - **Evidence.** I ran a copy of the script for `BULK 3` at v0.67.0 on a local fwapg, on the older load, in session temp tables and with its own output folder. The copy left out the two centreline walks, which feed only the bank-offset line.

    | stamp line | October record | v0.67.0 | what the walk itself printed at v0.67.0 |
    |---|---:|---:|---:|
    | segments / with mad / at or above q | 32472 / 30011 / 1087 | 32472 / 30011 / 1087 | |
    | within 1 km | 2118 | **4236** | 2118 |
    | within 20 km | 22523 | **24641** | 22523 |
    | Coffin Creek segments below q | 33 | **35** | |
    | Coffin Creek within 1 km | 2 | **4** | |

    The walk's own counts equal October's, so the load and the walk did not cause the difference. 24641 is 22523 + 2118. A small synthetic network shows the same: 4 rows after the first call, and 10 rows for 6 segments after the second.
  - **Also affected, from reading the code.** The bank-offset line joins `near` to the centreline table, so it counts the 1 km rows twice. The second half of the 1 km against 20 km check (`near_1km` EXCEPT `near`) can no longer find a difference, because `near` still holds the 1 km rows. With a reference file, the pool the starts are drawn from holds repeated rows, so `set.seed(259)` draws a different sample from October's.
  - **Not affected.** `near_river_measure_check.R` writes each walk to its own table. A copy run the same way for `BULK` finished with October's counts (2118, 2452, 3616) and no differences in its equivalence table.
  - **Fix.** Add to batch 28: the script drops `near` between the two walks (or reads it at `distance_max = 20000` only). Add to its "Done when": on the older load, `near_river_check.R BULK 3` stamps 2,118 within 1 km and 22,523 within 20 km, as the October stamp does. Carry a line into #420's added section, since the issue is the other place a builder reads.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** planning/backlog.md:320 (batch 28, "Done when"; the same text at planning/active/backlog_edits.py:51) — two clauses cannot both hold once the local table has been reloaded. One says "both scripts run on the new load with no variable set". The next says the tracked files under `data-raw/logs/near_river_259/` and `near_river_262/` are unchanged.
  - The batch also puts the output folder behind an environment variable, with today's folders as the default. With no variable set, `near_river_check.R BULK 3` writes `near_river_259/bulk_stamp.txt`, and `near_river_measure_check.R BULK` writes the four `near_river_262/bulk_*` files. All five are tracked. A builder who follows the first clause overwrites the October stamp and the #262 record, which is what the batch means to prevent.
  - **Fix.** Write "both scripts run on the new load without asking for the older one, each into a folder of its own".
  - **Rule:** none

## Every claim, with its verdict

Sources: `origin/main` of fresh at 1ccc8947; the default branches of knowledge (v0.23.5), link and wet (v0.17.1), fetched for this round; live issues; the discharge table on a local fwapg.

### planning/backlog.md

| where | claim | verdict | source |
|---|---|---|---|
| Verified | 15 open issues | held | 16 open now, the 16th being #423, filed by this pass |
| Verified | #420 was the one unplaced issue, with one comment | held | the backlog tool's unplaced check over the frozen set; the issue |
| Verified | the local table is from a build of 2026-10-24, with no `area_source` and no `discharge.wet_load` | held | table comment, column list, `to_regclass()` |
| Verified | knowledge#531 closed 2026-12-28 | held | closed as completed, 2026-12-28T01:08Z |
| Verified | no taker of the internal on knowledge's or link's default branch | held | `git grep` of both: calls to the export, and prose or logs only |
| Verified | the checks move 13 and #265 wait on are both still open | held | fwapg#60 and fwapg#36 open; line 45 of the lookup table's load script on `newgraph` still tests `ST_Intersects` |
| Moves 21, 22 | state, lane, waits, model, batch numbers | held | both rows parse, both read as free, and each ticks its own row and section on a copy |
| Lanes | lane B is documents, vignettes and the `data-raw/` checks; no open move waits on another | held | the lane check gives `FREE` for 13/21, 13/22 and 21/22 |
| Order 27 | the knowledge package took the internal until its v0.23.4 | held | knowledge `NEWS.md`, 0.23.4 |
| Order 28 | two scripts read one table; no other open move edits either | held | `git grep`; the Touches lines of batches 14 and 27 |
| 27 | that package calls the export since v0.23.4 | held | knowledge `R/compare_rules.R:711`; `NEWS.md` |
| 27 | v0.23.4 is the first version that calls the export | held | same; 0.23.3 did not |
| 27 | `frs_habitat()` calls `.frs_run_connectivity()` | held | `R/frs_habitat.R:622` and `:782` |
| 27 | `CLAUDE.md` says the package takes both internals and pins no version | held | `CLAUDE.md:28` |
| 27 | one script there, kept as it ran, still takes `.frs_run_connectivity()` | held | knowledge `scripts/0298-ch-rule-compare.R:215`; knowledge#531 calls it frozen |
| 27 | the package now asks for fresh 0.62.0 or later | held | knowledge `DESCRIPTION`, `fresh (>= 0.62.0)` |
| 27 | `walk_bank_check.R` takes `.frs_near_river_walk_sql()`, which has no export | held | knowledge `data-raw/walk_bank_check.R:88`; fresh `NAMESPACE` |
| 27 | only the comparison calls the export with `NULL`, an unknown species and none | held | `test-link_exports.R:67-76`; the other tests of an unknown species call the internal |
| 28 | both checks read the mean annual flow from that table | held | `near_river_check.R:86`, `near_river_measure_check.R:52` |
| 28 | the flow changed on 20,497 segments in the build published 2026-12-27 | held | wet `NEWS.md` 0.16.0 and its segment flow comparison |
| 28 | neither script says which build it read | held | both stamps; the second gives only a row count |
| 28 | a difference from the October record "cannot be traced to the load" | true, but incomplete | finding 1: the script now makes a difference of its own |
| 28 | `wet_load` holds the build and wet commit by dataset and scenario | held | wet `R/wet_db_load.R`, `cols_load` and `wet_load_record()` |
| 28 | a daily load beside an older monthly table creates it with no monthly row | held | `wet_load_record()` writes only the loaded dataset's rows |
| 28 | the comment names only the scenario loaded last | held | wet `R/wet_db_load.R`, its help text and the `COMMENT ON TABLE` |
| 28 | no `area_source` marks a load from before the change | held | wet `NEWS.md` 0.16.0; the loader refuses new parts into an old table |
| 28 | `network_features_prefilter.R` takes its folder from `NF272_OUT` | held | line 55 |
| 28 | `fwa_downstream_counts_399.R` reads the October record, and a rerun would write over it | held | line 280; the compare file is written only when a reference is given, the stamp always |
| 28 | link#687 plans the reload and says to copy the old annual flow first | held | its Proposed list |
| 28 | no package function changes, so no link run does | held | the Touches line is `data-raw/` only |
| 28 | with no reference file, `near_river_check.R` ends after its stamp | held | lines 213-219 |
| 28 | the tracked logs are unchanged | conflicts with the clause before it | finding 2 |
| Singles | the track members | held | the same as the 2026-12-27 section; all open |

### Issue bodies

| issue | claim | verdict | source |
|---|---|---|---|
| #414 | what it waited on, v0.23.4, no taker left, batch 27 is the plan's source | held | as above; the tool that compares the body with the file reports no difference |
| #414 | its older checklist line says to drop the export-against-internal test, where batch 27 keeps that test's later checks | differs from the file | not raised: the line is older than this pass, and the body names batch 27 as the source |
| #420 | `wet_load` can be absent or hold no monthly row; the comment is the fallback | held | as above |
| #420 | fresh does not reload; the first task moves to link#687; both checks stop until then | held, agrees with the file | batch 28; link#687's last line |
| #420 | both scripts write over their October logs, and one is read elsewhere | held | as above |
| #423 | the "Across blue lines" sentence is wrong | held | the same codes on two blue lines return FALSE, and the installed body excludes that case under the quoted comment |
| #423 | eight arguments reach a 10-argument function that only calls the 11-argument one | held | the installed function bodies |
| #423 | the tributary sentence and the tables still hold | held by reading | the installed 4- and 11-argument bodies; the tables were not run again |
| #423 | `.frs_cluster_up_pred()` holds the statement the file quotes | held | `R/frs_cluster.R:746` |
| #423 | 488 words | not checked | `wc -w` gives 597 for the whole file; the checker's own count was not run |
| link#687 | fresh#420 leaves the reload to it, and both checks will stop until it is done | held, agrees with the file | batch 28 |

### Can batch 28 be built as written?

| clause | verdict |
|---|---|
| each script stops before it touches its scratch schema, and the message names the load | yes: the connection opens before the `DROP SCHEMA` in both |
| `near_river_measure_check.R BULK` finishes on the older load | yes, run on a copy |
| `near_river_check.R BULK 3` finishes on the older load | likely: every walk but the last ran on copies; the last, without jumps, was cut off by my own time limit. Its counts are wrong (finding 1) |
| each stamp names the load and says it is the older one | yes |
| the helper is shown on session temp tables | yes, if it takes the table names as arguments |
| both scripts run on the new load with no variable set, and the tracked files are unchanged | no, not both (finding 2) |

`backlog_edits.py`, run on a copy of main's file, gives the branch's file byte for byte, and refuses a second run without writing.

Searched the diff and the three fresh issue bodies for host names, addresses, home paths and connection details: none found.
