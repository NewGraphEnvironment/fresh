## Outcome

Backlog sweep of 2026-12-24, run as planned work. All 30 open issues of its frozen set are placed; two had no place before it. One move was added: move 19 (#403), with batch 22, the feature index on the table the finder writes (#402), and batch 23, the downstream walk's research file re-verified (#399). It waits on no move. No issue was closed, no existing move's batches or waits changed, and moves 13 and 18 and the #265 single were read and still wait. #402's body gained a second failure of the same function, found while planning, and the option chosen for it.

The review was three rounds over prose, the third clean. Its three findings had one shape: a batch holds several lists of one thing, written from different sources, and nobody had walked one against another. Batch 22's acceptance list expected a feature in a gap between two segments to find no segment, though the lookup rule the batch settles closes those gaps. Batch 23 sent two scripts whose `walks.tsv` columns differ to one folder, and its list of counts with no kept query came from #399's notes, not from the research file. `review-round3.md` walks every number in that file against what holds it, which batch 23's build can start from.

`backlog_edits.patch` is as drafted before the review, with `#9901` standing in for #403; `planning/backlog.md` and #403's body are current.

## Measurement

On a local fwapg, 2026-12-24:

- `frs_feature_index()` on the finder's table stops with `column f.wscode_ltree does not exist`, and on a table with no id column with `column f.ctid does not exist`.
- 4,332 fish observations in the Adams and Bulkley groups: every one finds a segment by either lookup rule, so real observations cannot test a gap.
- 511 made-up features, one in each gap over 1 mm on the Bulkley group's lines: the next segment's start places all 511, and `upstream_route_measure` places none. This corrected batch 22's acceptance list.

Closed by: the pull request for branch 401-backlog-sweep-2026-12-24
