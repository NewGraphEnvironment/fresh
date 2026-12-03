## Checklist read

Headings read: all 14 H3s under `## Mechanisms` in code-check.md, table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Not read: 0. index read from file

## Scope checked

`git show 2b0b406d -- R/`, and every sentence of the `frs_habitat_connect()` roxygen from "Run the connectivity checks on classified habitat" through the paragraph under "## Known spawning as a rearing trigger" (R/frs_habitat.R:1264-1283), against the body (R/frs_habitat.R:1361-1532), `frs_cluster()`'s `connect_extra` handling (R/frs_cluster.R:155-236, 510-540), `.frs_known_segments()` and `.frs_truthy_sql()` (R/utils.R:1716-1777), and the two `frs_habitat()` call sites (R/frs_habitat.R:553-568, 699-707).

Sentences that hold:
- "The step frs_habitat() runs after frs_habitat_classify()": both `frs_habitat()` paths call `.frs_run_connectivity()` right after `frs_habitat_classify()`, unconditionally.
- Rearing clusters lose `rearing` via `frs_cluster()` when `cluster_rearing` is set and `params[[sp]]$rules` is non-NULL (the `next` at 1418 and the `isTRUE(fp$cluster_rearing)` gate).
- "then the spawning and lake and wetland bucket connectivity checks its rules and params_fresh call for run": the spawning check follows the rearing check per species; the bucket pass runs after the species loop. Names the checks without claiming conditions.
- The trigger counts for the rearing cluster check only: `known_tbl` is passed only as `connect_extra` to the `cluster_rearing` `frs_cluster()` call; the spawning cluster, `.frs_connected_waterbody()`, `.frs_distance_filter()` and `.frs_bucket_connected()` never receive it, and `frs_cluster()` never writes `connect_extra` rows into `label_connect`.
- "where any 1 triggers here": `.frs_known_segments()` is a `SELECT DISTINCT` over every truthy row, so one truthy row among overlapping negative rows makes the segment.

## Findings

- **[severity: fragile]** R/frs_habitat.R:1281-1283 — "an indicator of `1`, `t` or `true` counts, and anything else, `-1`, `-4` and empty included, does not." The code's test is `.frs_truthy_sql()` (R/utils.R:1726-1728), `lower(trim(col::text)) IN ('true', 't', '1')`, which matches case and whitespace insensitively. So a known table holding `TRUE`, `T`, `True` or ` t ` triggers, though the sentence says "anything else ... does not". The sentence is false for any known table spelled that way, and the code accepts any `known_col` type. The sibling page it points to says what the code does: `frs_habitat_overlay()`'s roxygen (R/frs_habitat_overlay.R:22-23) reads "text (`'true'`/`'t'`/`'1'` truthy, anything else falsy, case + ...". Why it matters: a reader checking which rows will trigger takes this page's closed list literally and would expect `TRUE` rows to be ignored. A fix is to state the case- and whitespace-insensitive match, as the overlay page does, or drop the closed "anything else" clause.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a universal quantifier, "anything else", left unexecuted over the population the code accepts)
