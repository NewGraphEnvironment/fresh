# Code-check round 1: #361 backlog sweep (branch diff against origin/main)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), plus "Documentation Staleness". Of the other 25 headings outside Mechanisms, none was read: none names a tool, shape or pattern a prose-only planning diff uses.
- code-check-r.md: no heading read (the diff has no R code, roxygen, tests or data-raw). All headings unread.
- code-check-shell.md: no heading read (no shell in the diff; the `$GD` and `UMBRELLAS=1` mentions in `planning/active/` describe a past run and execute nothing). All headings unread.
- code-check-spatial.md: no heading read (no spatial code). All headings unread.

index, diff and changed files read from file

## Claims checked against the tree at HEAD (R/ identical to origin/main e3186ad)

| claim (where) | verdict | evidence |
|---|---|---|
| `.frs_persist_delete_key()` returns `watershed_group_code` for a whole-group job before comparing `linear_feature_id` (backlog `### 15.`, #355 Batch 15) | holds | `R/utils.R:1371-1387` returns early; the one-sided check is `R/utils.R:1390-1401` |
| the insert leaves the column out | holds | `R/frs_habitat_classify.R:499-514` adds `linear_feature_id` only when `tgt$lfid`, which `R/utils.R:184` sets only when the source carries it |
| a later custom-AOI run is refused by the NULL-key guard | holds (default `overwrite = TRUE`; a source lacking the column is refused by the chooser instead) | `R/utils.R:177`, `.frs_null_key_guard()` at `R/utils.R:1446` |
| the unique key move 5 adds does not constrain a NULL row | holds | `R/utils.R:1625` builds a plain `CREATE UNIQUE INDEX` (no `NULLS NOT DISTINCT`); NEWS 0.60.0 says the same |
| the chooser has four callers: habitat target, near_river guard, delete statement, `to_streams` persist | holds | `R/utils.R:176` (`.frs_habitat_target()`), `R/frs_near_river.R:373`, `R/utils.R:1977` (`.frs_persist_delete_sql()`), `R/utils.R:2049` (`.frs_persist_streams()`); no other call in `R/` |
| `to_streams` writer adds a source's missing columns to the target, never the reverse | holds | `.frs_persist_columns()` `R/utils.R:1244-1287`; insert uses `cols_from` only (`R/utils.R:2098-2100`) |
| `near_river` writer already refuses a one-sided `linear_feature_id` for every job | holds for an existing target | `.frs_near_river_check_shape()` `R/frs_near_river.R:448-468`, called before the classify target at `R/frs_habitat_classify.R:304-310`, independent of `wsg_code`. A not-yet-existing `<to>_near_river` returns early and is then created without the column, which the sentence's "a `near_river` table that lacks the column too" covers |
| move 5's second PR rewrites the same insert and key | holds | #322 body, "Two pull requests": second PR carries both route measures on habitat and `near_river` rows and moves the unique key and every read to the extent |
| link calls `frs_habitat_classify()` with no `wsg_code` | holds | link `R/lnk_pipeline_classify.R:119-129` at `main`; link calls no `frs_habitat()` and `lnk_preflight_fresh.R` lists no other path into the chooser |
| Touches files exist; `research/id_segment_identity.md` holds the one-sided-is-an-error sentence | holds | all seven paths exist; sentence at `research/id_segment_identity.md:141-142` |
| move 10 row "11, 15 ... (5 issues)", Order row 15 count 1 | holds | 4 + 1 |
| Verified line: 37 open issues, #353 the only unplaced one | holds for the frozen set | `planning/active/findings.md` frozen set lists 37 including #361; #362 and #365 were filed after it (13:09Z, 13:41Z) and are the next sweep's, by the protocol |
| #355 title and opening sentence | holds | live title names both batches; opening list ends "... and a whole-group classify ..." as accepted |

Private-text scan of the diff and #355's body: no host, tunnel, port, local env file, private repo or absolute local path.

## Clean

No issues found.
