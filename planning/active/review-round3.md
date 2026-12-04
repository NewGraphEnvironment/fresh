# Code-check round 3 (#322), branch head f45da4e3

## Checklist read

- code-check-infra.md: in full for its Docker / Postgres sections (`IF NOT EXISTS` still waits for its lock, two-statement DELETE/INSERT, per-tenant keys, timeouts, benchmark rules). Its Cloud-Init, OpenTofu, DigitalOcean and Tailscale sections were read by heading only, since the diff touches none of them.
- code-check.md, `## Mechanisms`: read in full were "A guard that fails toward pass", "A fixture that cannot reach the failure mode" and the opening of "A proxy is not the property". The other 11 H3s were read by heading only.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: read by index line only. I read none of their full sections; I matched them against the index (Postgres row order, a database driver's value is not a base R type, `tryCatch()` nests its handlers, `paste()` with a zero-length argument, testthat 3e `expect_message`). Not read: everything else.
- I read the index, the diff and the changed files from their files.

## Mechanism behind rounds 1 and 2

Rounds 1 and 2 share one assumption: a label stood in for the thing it names. Round 1 had two cases. A count's declared SQL type was read as its R type, which zeroed counts that came back as integer64. A timer arm's name was taken for what the arm measured, so the arm timed an index build it did not name. Round 2 had two more. An index's name was taken for the index (`IF NOT EXISTS`), and a table's role was taken for the key it holds (link's working table versus its persist table). code-check.md files this as "A proxy is not the property".

I checked every place in this diff that this assumption reaches:

| Site | Verdict |
|---|---|
| `.frs_unique_indexes()`: reads `pg_index` by columns, never by name | sound |
| Step 5's index name hashes `oid`, schema and relname; no `IF NOT EXISTS` | sound. Probed: a squatted name re-raises the real error in autocommit and inside a caller's transaction, and the handler's catalog read in an aborted transaction falls back to `stop(e)` |
| Step 4's `n_dup` (bigint, so integer64): `>`, `is.na`, `format` | sound. Probed: the refusal message prints "1 group(s)", and a caller's transaction stays usable after the refusal |
| `data-raw/habitat_key_cost_322.R`: `grp_big$n` is integer64 | sound; it goes through `as.numeric()`, which bit64 dispatches |
| Key chosen from **which columns `to` has**, standing in for **which columns the rows carry** | **not sound in one shape; see finding 1** |
| Step 3: a key column present on the table, standing in for "populated" | deliberate. NULL rows are excluded and left to `.frs_null_key_guard()` |
| frs_habitat()'s pre-classify check keyed from union(working table, `to_streams`) | consistent with `.frs_persist_streams()`, which `ALTER`s the parent column on first and then keys on it |
| CLAUDE.md and research claims about link's keys | checked against link `origin/main` (3a0eadca): unique `(id_segment)` on its working streams table (`lnk_pipeline_prepare.R`, `lnk_pipeline_break.R`), and a PRIMARY KEY on its persist tables. Correct |

The round-2 fix itself held under the scenarios I could reach:
- **Two connections racing.** The loser waits on the winner's `pg_class` tuple, then errors and accepts the committed index.
- **A loser waiting behind a long overwrite transaction.** It only waits, and no lock cycle forms.
- **Inside a caller's transaction.** A failed CREATE re-raises the original error, not 25P02.
- **A table recreated after a rename.** It gets a new name, because the `oid` changes.

## Findings

**[severity: fragile]** R/utils.R:1593 (reached from R/utils.R:181 `.frs_habitat_target()` and R/utils.R:2052 `.frs_persist_streams()`). The key gets `linear_feature_id` whenever `to` **has that column**, but the rows a write inserts carry it only when the source table does too. In watershed-group mode (`wsg_code` set), `.frs_persist_delete_key()` returns `watershed_group_code` without checking that both sides carry `linear_feature_id`. So a source that lacks it, writing into a `to` that has it, inserts rows that are NULL there. A unique index never constrains rows with a NULL key column, so the new key constrains none of them.

Reproduced on pg_temp tables, in a throwaway worktree that has since been removed:
1. Copy the synthetic streams fixture and drop its `linear_feature_id`.
2. Create a habitat target that has the column.
3. Call `frs_habitat_classify(..., wsg_code = <group>, overwrite = FALSE)` twice.

Both calls succeed. The table ends with 18 rows over 9 distinct `(id_segment, species_code)` pairs, with 0 rows carrying `linear_feature_id`. Its unique index on `(linear_feature_id, id_segment, species_code)` was in place for both writes.

This contradicts what the branch states in three places:
- NEWS: "`overwrite = FALSE` over ground the table already holds now raises a duplicate-key error".
- The `frs_habitat_classify()` roxygen, which says the same.
- CLAUDE.md: "fresh enforces that key".

The duplicates are not new; earlier releases wrote them too. What is new is the guarantee claimed for this shape.

Reach is narrow. `frs_habitat()`'s working table always has `linear_feature_id`. The custom-AOI path refuses the mismatch in `.frs_persist_delete_key()`, `<to>_near_river` refuses it in `.frs_near_river_check_shape()`, and link's streams table carries the column.

A fix would choose the key from the columns both sides carry (the rule `tgt$lfid` already applies), or refuse the mismatch in watershed-group mode as the custom-AOI branch does.

**Rule:** code-check.md, "A proxy is not the property"
