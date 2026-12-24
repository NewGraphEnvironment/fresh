# Code-check round 1: backlog sweep 2026-12-24 (#401)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and "Documentation Staleness"; 24 headings not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "A point on a polygon edge can test outside on arm64 and inside on amd64"; 99 not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "An `information_schema` lookup by the literal table name misses what Postgres resolves"; 135 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs"; 75 not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `planning/backlog.md`:258 (batch 22), `planning/active/umbrella_19.md`:26, and the body of #403, which is the same text. The "Done when" list contradicts the lookup rule the batch settles, so the two cannot both be met.
  - **The rule:** a segment's top is the next segment's start on the same blue line, as in `.frs_enrich_breaks(parent = TRUE)`. That rule closes the gaps between `upstream_route_measure` and the next start.
  - **The criterion:** "a feature in a gap is counted in the message and matched on its own line only". Under the rule, a feature in a gap does find a segment, gets its codes, is not counted as unfound, and can match across blue lines.
  - **Measured** on a local fwapg, read-only: one made-up feature at the midpoint of each gap over 1 mm on the blue lines of the Bulkley group, 511 features. The default rule (`measure < upstream_route_measure`) places 0 of them; the chosen rule places all 511.
  - **Why it matters:** the acceptance test written as stated passes only with the rule the batch rejects, so a build that works to "Done when" is pushed back to `upstream_route_measure`. The sentence before it, "so a test of the gap needs a made-up feature", points at the same wrong case.
  - **Fix:** split it into two cases, in all three copies. A feature in a gap gets the codes of the segment below it, is not counted, and matches across lines. A feature no segment holds (for example, a measure at or past the top of its line's last segment) is the one that is counted in the message and matched on its own line only.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Checked, and found to hold

**Batch 22 and #402**
- `frs_feature_find()` writes no codes, and no `feature_id` without `col_id`. Both error texts were reproduced with read-only queries of the same shape; a view has no `ctid`.
- The tests' fixture has codes and an id, on invented blue lines.
- `frs_network_segment()` and `frs_habitat_access()` are the only callers of the finder in `R/`.
- `.frs_enrich_breaks()` alters its table, and its two arms end a segment as described.
- The installed 4-argument walk functions return no match for a feature with NULL codes, so such a feature matches on its own line only.
- 4,332 observations in the two groups; both rules place all of them.
- The code search finds no caller of either function outside fresh, only logs, notes and planning files.
- Move 17's plan leaves #402 out and corrects the example's id column.

**Batch 23 and #399**
- Both `network_features` scripts replace `frs_db_query()`; `frs_network_features()` reads through `.frs_db_get()` at three sites, since the #244 commit. The v0.44.0 source still uses `frs_db_query()`.
- Both scripts append to their old logs unless `NF272_OUT` / `NF281_OUT` is set. Only the exists script has a busy-server override.
- `data-raw/near_river_check.R` writes over its own record, and gives the 2,426 and the 238. Its reference walk is an outside file, not in the repo.
- The kept log has 2,462 rows; the six shorter ones differ by 24.4 to 67.1 m.
- `data-raw/network_features_answer_pairs.R` is fixed to SKGT, so the other four groups' pairs have no kept query.
- `CLAUDE.md` quotes the ratio and the two-wscode count (0, re-counted); 50,280 of 83,642 re-counted. The tables a small-group run needs exist locally.

**The file itself**
- The patch applied to the file at ac86f09c, with the placeholder swapped, gives `planning/backlog.md` byte for byte.
- #403's body matches `umbrella_19.md` but for a trailing newline. #402's body carries the second failure and the chosen option.
- The new Moves and Order rows have the same seven columns as their tables. The frozen set has 30 issues and the placed count adds to 30; every open issue is one of them or #403.
- The merge dates of moves 8, 12 and 14, and the `waits on` cells against the corrected Lanes paragraph.
- The four lane pairs against the Touches lines, and that no open move's Touches line but move 19's names the research file.
- link still takes the three internals; fwapg's load script still tests with `ST_Intersects`; the fwapg issue #265 waits on is open.
- Private text in the added lines: home paths, host names, addresses and ports, and private repository names. Nothing to report.

**Not checked:** the research-file check's output and the backlog parser, which are not in this repo.
