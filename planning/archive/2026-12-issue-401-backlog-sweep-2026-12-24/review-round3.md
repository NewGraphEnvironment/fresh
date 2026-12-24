# Code-check round 3: backlog sweep 2026-12-24 (#401)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; 23 headings not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "A point on a polygon edge can test outside on arm64 and inside on amd64"; 99 not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "An `information_schema` lookup by the literal table name misses what Postgres resolves"; 135 not read.
- `code-check-shell.md`: "Parallel writers sharing one output file interleave mid-record"; 76 not read.
- index, diff and changed files read from file

## Clean

No issues found.

## The mechanism behind rounds 1 and 2

Each batch holds two or three lists of one thing, written from different sources, and nobody had walked one list against another:

- Batch 22: the settled rules came from the code, and "Done when" came from a list of cases. The gap case was never put through the rule.
- Batch 23: the counts with no kept query came from #399's notes, not from the research file. The one output folder came from the two variable names, not from what the scripts write.

It can reach four places, each walked below: batch 22's rules against its "Done when", batch 23's instructions against its "Done when", batch 23's lists against the research file, and the three copies against each other.

## Every number in `research/fwa_downstream_walk.md`

| lines | numbers | held by | verdict |
|---|---|---|---|
| 10 | segment 17012154, 4,595 m, origin at 2,760 m | nothing kept | An example, not a count, so "each count" does not reach it, and neither list names it. Holds today: measure 4,595.4, and the installed function accepts it from the row at 2,760.0 on its line. No failure follows |
| 11 | 1 row in BULK, 2,013 province-wide | new script | re-counted: 1, and 1 + 2,012 |
| 12 | 14 to 67 m, 6 of 2,462 | kept log | covered. The six differ by 24.4 to 67.1 m on the centreline; the 14 is a bank distance of a walk that is not one of them |
| 17 | 2,426; 238 of 358; 50,280 of 83,642 | new script | 238, 358, 50,280 and 83,642 re-counted; the 2,426 is in the kept stamp |
| 18 | 574 of 1,624; connectors inside their polygons | new script; named as geometric | 574 and 1,624 re-counted |
| 19 | 17.8 km | named as geometric; #399 says it needs a query | covered |
| 40 | 0 blue lines with two wscodes | new script, as a province-wide count; its move is a trigger for `CLAUDE.md` | covered |
| 45-46 | 0 in CHWK, SAHD, UPET; 1.00 M of 1.05 M in UTRE | new script | covered |
| 46 | 22 of 40,495 in SKGT | `data-raw/network_features_answer_pairs.R` and its logs | kept |
| 51-52, 56 | 77,961; about 314; 14.8 M | #272's archived notes | named |
| 53 | 10 minutes, CH view | kept log (timed-out rows) | kept |
| 57 | 3 minutes, LKEL | #272's archived notes | a single-run timing, named |
| 60-61 | 0.07-0.15 s, 0.7 s | kept log | kept |
| 64-67 | 8 s, 240 s, 7.6 s, 2.9 s | #272's archived notes | single-run timings, named |
| 72-77 | the table, segment counts included | kept log and its README | kept |
| 90 | 11 M rows | kept log's README | kept |
| 107-111 | 5,200; 11.4, 2.8, 6.1 and 2.6 s; 1.1 to 15 times; 5 minutes | kept log and two kept plans | kept; the plans give 11.42 and 2.86 s |
| 115-120 | 180,313; 41 and 50 s; 1.00 to 1.24 times; 4,829,028; 37.9 and 45.3 s; 538,912 kB; 4.83 M; 526 MiB | kept log, its README and one kept plan | kept |
| 130 | the GEOS versions; x = 1000 and 1500 | `data-raw/docker_image_probe.sh` and its logs; the first reading of 1500 in #259's archived notes | kept |

With round 2's sentence in place, every count is in the new script, a kept log or the archived notes.

## Batch 22: each rule against the clause that tests it

- **Look the codes up; top from the next segment's start; say how many found none:** the finder-then-index, gap and past-the-top clauses. One case run read-only on ADMS, with the chosen rule. A point in a gap got the lower segment's codes and matched other lines in both directions (2 and 194 segments). A point 1 m past the top of the same line got none and matched only its own line. That second match exists upstream only, since nothing on the line lies above it; the clause names no direction, so it can be met.
- **Leave the caller's table alone:** the columns clause.
- **Filter before the lookup:** the `blue_line_key` clause.
- **Row position at the default name only; an absent named column refused:** two clauses. A subquery that selects `ctid` still gives it after a second join.
- **A view with no id, one code column, before the `DROP`:** the refusal clause, "with an existing `to` left in place".
- **Same statement with codes and an id:** its own clause. The filter is already inside the subquery today, and the three new checks add no text to the statement.
- **NULL codes match their own line only:** the join's `f.wscode_ltree IS NOT NULL` in the unchanged statement.

## Batch 23: each instruction against the clause that tests it

- **Move the capture, new form only:** the small-group clause. Both captures return on the first read, and `frs_network_features()` makes no other `.frs_db_get()` call before the walk, so the swap is enough. The v0.44.0 source reads through `frs_db_query()` at its one site.
- **A subfolder for each script:** the small-group run reaches it, and both scripts create the folder.
- **Counts, plan figures, the 6 of 2,462:** the "each count" clause, by the table above.
- **Timings only on an idle server:** the "full default run" clause and the last one agree. #399's SETN rerun is a timing, so it falls under the same rule.
- **The busy-server override:** the prefilter script refuses with no way round; the exists script has one. As stated.
- **The image of each number:** the answer-pair logs on the old and new images are identical, which supports "changes no count of codes".
- **`CLAUDE.md` and the test header, only if a number moves:** both quote the numbers named. No other tracked help page or R comment quotes a number from the file; `NEWS.md` does, as release history.

## The copies

- #403's body and `umbrella_19.md` are the same text.
- Batch 22's "Done when" is the same in the backlog and the umbrella, bar the umbrella's last sentence on the two help examples, which the backlog has in its prose. Batch 23's differ only in linking words.
- #402's and #399's bodies agree with the batches.

## Also checked

- The local tables a small-group run needs exist: `fresh_default.streams` and the barrier views both scripts read.
- Only one other batch names the research file, and its move is done, so "no open move touches the file" holds.
- Every open issue is in the frozen set of 30 or is #403. `origin/main` has not moved past this branch.
- The Moves rows all have one width, as do Order rows 20 to 23.
- Private text in the added lines: home paths, host names, addresses, ports and private repository names. Nothing to report.

**Not checked:** the research-file check and the backlog parser, which are not in this repo; the org code search and link's calls, which round 1 read; the time the UTRE answer-pair query takes.
