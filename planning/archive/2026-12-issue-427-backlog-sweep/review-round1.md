# Code check, round 1: Backlog sweep 2026-12-30 (#427)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: 4 of 142 headings, the first about 40 lines of each: "An `information_schema` lookup by the literal table name misses what Postgres resolves", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "A CTE used once can re-run for every outer row". 138 not read.
- `code-check-shell.md`: 6 of 79 headings: "A failed `git fetch` leaves the comparison you make next reading stale refs", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI" (its first 60 lines), "A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages". 73 not read.
- `code-check-spatial.md`: 4 of 103 headings: "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "FWA lookup area follows watershed codes, so side channels get the river's". 99 not read.
- `code-check.md`: 22 of 39 headings: the prose of all 14 under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", and the 6 under `## Security`. 17 not read.
- Index, diff and changed files read from file.

## Claims

The database is a local fwapg, read only, session temp tables aside. Every number below was taken again in this round unless the row says otherwise.

### Batch 29, `planning/backlog.md`

| claim | source | verdict |
|---|---|---|
| the file was verified on 2026-10-28 and says "not read, only probed" | `research/fwa_upstream_predicate.md`, header | held |
| same codes on two lines: FALSE in the 8-argument call, TRUE in the 4-argument form | run, `100`/`100` and `100`/`100.2` | held |
| the file says "in a synthetic fixture rather than in production" | the file's third section, quoted across a line break | held |
| 3,754 segments in 35 groups, one-label code, start below 10 m | counted | held |
| 10 m is the default of `confluence_m` | `R/frs_cluster.R:146` | held |
| 3,456 are edge type 1450; all but 3 are off the main line | counted (`blue_line_key = watershed_key` on 3) | held |
| 7 groups hold a river sorting above, `999` left out: BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE | counted twice: by code order alone, and through the function on rows with a local code; the same 7 | held |
| the statement can count that river's spawning, where its row has a local code; several groups widen it | `.frs_cluster_up_pred()`; the 4-argument body; no group filter in the predicate | held |
| made-up cluster on `100` at 0 m kept; at 1,000 m, or on `100.300000`, removed | `frs_cluster()` run on temp tables, `upstream` and `both` | held |
| `999.1` on both codes returns TRUE | run | held |
| link's runs reach `frs_cluster()` | `CLAUDE.md`, "Architecture"; `R/frs_habitat.R` | held |
| `data-raw/fwa_downstream_counts_399.R` reads only and logs to its own folder | the script's header and `out_dir` | held |
| there are 4-, 10- and 11-argument forms | `pg_proc` | held |
| the 11-argument body where the first segment's codes differ: same line at least 0.001 m above; tributary above the local code and not under it; same watershed code with a larger local code | installed body, and nine truth-table rows | held |
| the 4-argument form also accepts an equal local code | installed body (`>=`), run | held |
| a tributary with no local code: TRUE in the longer form, NULL in the 4-argument one | run, `100`/`100.2` to `100.3` | held |
| `CLAUDE.md`'s note and the comment on `.frs_stream_guards()` hold for some forms and codes only | `CLAUDE.md:335`, `R/utils.R:1058-1061`; both functions' bodies | held |
| `frs_barriers_minimal()` passes `include_equivalents` and `tolerance` | `R/frs_barriers_minimal.R`, the DELETE | held |
| 144 `.bkt_seg()` calls, none with a second blue line on the default code | parsed, not grepped: 144 calls in 5 files; no code carries two lines within a test, default or not | held |
| other fixtures are built another way | `tests/testthat/helper-near_river.R` and inline inserts | held |
| "Done when" and Touches agree with the text, and each path has a home | `touches` and `lanes`; the new log folder is not ignored by git | held |

### Batch 28's changed sentences

| claim | source | verdict |
|---|---|---|
| `data-raw/near_river_load.R` exists; two new log subfolders | the tree; `nr_out_dir()` creates a nested folder | held |
| link#687 says to keep the old load aside first | its body, the owner's decision of 2026-12-28 | held |
| PR #426 merged on 2026-12-29 with the helper, the stop, the output folders and the count | the pull request; both scripts | held |
| both name their stamp `<group>_stamp.txt` | both scripts | held |
| left: a run of both checks on the new load, and #420's close | #420, "Where it stands" and the gate answer | held |

### The Verified paragraph, both Moves rows, the Order row, the singles list

| claim | source | verdict |
|---|---|---|
| 15 open issues, one unplaced (#423) | the open list less #428, filed since; `unplaced` over the file at `origin/main` names #423 alone | held |
| checked at cc35d9ee, v0.67.0 | `git log` | held |
| move 13's, the #265 single's and move 22's waits are open | fwapg's two issues and link#687, read | held |
| move 22 waits on link#687 | `issuewaits` prints that issue; `prwaits` prints nothing; `unwait` on PR #426 leaves the row alone | held |
| move 23 open, lane A, waits on nothing | `next` and `free` name #423; it edits `CLAUDE.md` | held |
| Order 29: two wrong sentences, two places that repeat a third statement, no other open move edits the file | the research file; a search of `R/`, `CLAUDE.md`, `research/`, `vignettes/`, `data-raw/` and tests finds those two places only; `touches` | held |
| tracks keep #391-#393, #65, #167, #275 and #288 | the issues' labels | held |

### #428

| claim | source | verdict |
|---|---|---|
| the problem paragraph and its table | the statement, the function's body, and the run above in both directions | held |
| the three counts under "How far it reaches" | as batch 29 | held |
| in one stored build only LFRA had such spawning, for four species; 19 segments; the ordinary check finds spawning above each | read again in a stored default build: LFRA only, 19 segments each for bull trout, chinook, coho and steelhead, at least 233 above | held |
| the guard is one edit that reaches both directions; the downstream check is another statement | the predicate's four callers; `R/frs_cluster.R:660` | held |
| the statement is frozen in `test-sql_baseline_323.R` | the fixture: 7 of its 64 strings hold it | held |
| parity with bcfishpass | not read again here: it rests on the plan's read of five of its queries | not re-checked |
| a side line with a longer code tries the river's parent | `subpath(wscode, 0, -1)` | held |

### #423's added section

| claim | source | verdict |
|---|---|---|
| move 23, batch 29 | the file | held |
| 3,754 segments in 35 groups; the file's sentence is wrong | as batch 29 | held |
| 7 groups; #428 has the fix | #428, open | held |
| none of the 144 calls puts two blue lines on one code | parsed, over every code | held |

### The edit script and the plan's notes

`backlog_edits.py` run on `origin/main`'s copy gives the committed file byte for byte, and refuses a second run with exit 1. Moves 13, 22 and 23 each tick on a copy, `lanes` reads `FREE` for all three pairs, `umbrellacheck` finds no difference for #420 or #423, and `unplaced` names only #427 and #428. The counts in `findings.md` that the claims above rest on were read again and agree. A check of the added text for credentials, host names and home paths found none.

## Clean

No issues found.
