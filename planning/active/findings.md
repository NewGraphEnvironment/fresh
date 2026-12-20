# Findings — Backlog sweep 2026-12-20 (#385)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Measurements (2026-12-20, origin/main at 56b8f9b7, v0.61.2)

- Open issues: 29, the same set on the first list and on the re-list at step 4.
- `backlog_moves.sh unplaced`: #382 and #384, plus this sweep's own issue #385.
- `research_check.sh`: no file flagged.
- #382: PR #383 is open, mergeable, with its three checks passing. Its diff is the `MATERIALIZED` keyword, a comment, tests and a NEWS bullet. It closes #382.
- #384's premise, on `origin/main` and on PR #383's branch: `rearing_segs` is referenced once, inside `spawn_upstream`'s `EXISTS`, so PostgreSQL inlines it. `spawn_upstream` is referenced twice under the lake gate, so it is computed once there. Both settings of `lake_adjacent` are built from the one `rearing_spawn_ctes` string.
- #384's cost, read from the seven plans captured for #382 (link's open branch, `data-raw/logs/kokanee_connect_636/plans/*_a_spawn_upstream.txt`; rearing counts from `time_parts_counts.csv`). The outer side of BABL's and KOTL's `default` plans is estimated at 1 row.

  | input | outer rows | per run | whole | rearing segments |
  |---|---|---|---|---|
  | BABL, kokanee, `default` | 1,323 | 1.05 ms | 1.40 s | 1,176 |
  | KOTL, kokanee, `default` | 1,408 | 1.23 ms | 1.74 s | 617 |
  | SHUL, kokanee, `default` | 713 | 0.91 ms | 0.66 s | 715 |
  | BABL, sockeye, `default` | 1,324 | 1.08 ms | 1.44 s | 1,276 |
  | SHUL, sockeye, `default` | 1,080 | 0.81 ms | 0.88 s | 786 |
  | BABL, sockeye, `bcfishpass` | 1,206 | 1.06 ms | 1.29 s | 1,296 |
  | SHUL, sockeye, `bcfishpass` | 861 | 0.85 ms | 0.74 s | 821 |

  Each run is a bitmap scan of the streams table (its wscode and localcode GiST indexes and its blue line and measure index) that returns 225 to 423 segments, hash joined to a scan of the habitat table that stops after 51 to 115 rearing rows on average. A materialized `rearing_segs` has no index but would also stop at its first match. Neither has been timed against the other.
- `equivalence.R` there rewrites `valid_clusters AS (` alone, on SQL captured from fresh v0.60.1, and reads snapshot schemas on one database. It cannot compare #384's two texts unchanged.
- #323's SQL baseline runs CO and BT only, so it does not reach this arm. `test-frs_habitat.R` and `test-frs_habitat_connect.R` hold the arm's tests.
- Move 5 (#322): first pull request merged 2026-12-04 (PR #360). The second, carrying #300, has no branch on origin, no open pull request and no worktree on this Mac. The `in-flight` label was set 2026-12-03 and never removed. `free_moves.sh` prints it as "a stranded claim?". Not checked: the other Mac's worktrees.
- Moves 8, 12 and 14: bodies and members read (#85, #257; #334, #336; #365). Every wait they state names a shared file. Nothing in them reads another open move's code, decision or output.
- link: no open issue or pull request on `lake_adjacent`, `frs_habitat_connect`, `range_mode`, `getFromNamespace` or the bundled habitat rules. Its open work on the kokanee spawning step waits on the fresh release that carries #382. The backlog's "in flight elsewhere" note on link's overlay call (`range_mode`) now finds nothing open; move 10's plan re-runs that search.
- fwapg: the fix move 13 waits on and the decision #265 waits on are both still open.
- Files that call `.frs_key_match()`: `R/frs_cluster.R`, `R/frs_habitat.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_predicates.R`, `R/frs_order_child.R`, `R/utils.R`. PR #360 edited the first three and the last two. Move 5's Touches line named neither `R/frs_habitat.R`, `R/frs_cluster.R` nor `R/frs_order_child.R`.
- `lanes` over the draft: the same pairs, with longer file lists for 5-10 and 5-14. `free` over the draft: moves 5, 8, 12 and 14. All six open moves tick cleanly on a copy. The scan of the draft and the three bodies is clean.

## Frozen set

#41
#65
#85
#167
#257
#265
#275
#288
#300
#304
#322
#325
#330
#334
#335
#336
#349
#351
#352
#353
#355
#357
#358
#362
#365
#370
#382
#384
#385

## Backlog edits

`planning/active/backlog_edits.patch` is the draft as a zero-context diff against `planning/backlog.md` at 56b8f9b7 (`git apply --unidiff-zero`). The three umbrella bodies are beside it.
