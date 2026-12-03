# Plan review of #322 (backlog move 5: id_segment identity at assignment)

Run 2026-12-03 by a Plan subagent, synchronously before the baseline, against
`origin/main` at 70ac0230 and link's `main`. It read code and issues only; nothing
was run against a database. Each finding was probed by the planning session before
it was folded in; "confirmed" means the cited lines were read and say what the
finding says.

Blockers raised: 1
Owner forks: 2

## The central claim

"Within one parent segment, every row of a table comes from one job" holds for every
write fresh's own pipeline makes, on a premise the first draft never stated:
`id_segment` is unique within the working `table`, and `species` has no repeats.
Nothing checks either. Paths that cannot violate the key: whole-group and custom-AOI
overwrite of `to_streams`, both habitat overwrites, the species-scoped delete with
leftover rows, the `near_river` rebuild, the connectivity, overlay and order-child
passes (they only update flags), the mirai path, a network with no
`linear_feature_id`. Paths that can: a second `overwrite = FALSE` append (intended),
a repeated species, a `table` whose `id_segment` is not unique, and two concurrent
jobs over one ground. A NULL in a key column is never refused, since a unique index
treats NULLs as distinct.

## Findings and verdicts

1. **Blocker, folded.** The creator as drafted ("create if not exists, then confirm")
   could not pass two of its own tests and takes a SHARE lock on every call. Confirmed:
   link's source records that `CREATE INDEX IF NOT EXISTS` locks before it finds the
   index. Phase 2 now specifies: read `pg_index` first and return with no DDL when the
   index is there; count duplicates among rows with no NULL key and refuse; create
   under a hashed name of at most 63 bytes; on a create error, read again and accept
   if it is there. The by-columns check tests `indisunique`, since the existing plain
   `near_river` index has the same columns.
2. **Acceptance, folded.** The existing two-worker test has no shared target
   (confirmed, `tests/testthat/test-frs_habitat_schema.R:75-77`), and skips under
   `devtools::test()`. The race is now tested on two connections in one process, the
   mirai test becomes a two-group smoke test with a shared habitat table, and Phase 5
   runs it against an installed copy and records PASS.
3. **Gap, folded.** The #300 reproduction works in one configuration only: two
   labels, one shared `to_habitat`, `to_streams = NULL`. Confirmed: the same label
   drops the first run's working table, and coho, chinook, chum, pink, sockeye and
   kokanee share one access threshold, so a pair from that set cuts identically. The
   checkbox now names the configuration, the species and the 464-row AOI.
4. **Assumption, folded.** `(linear_feature_id, downstream_route_measure)` names where
   a sub-segment starts, not its extent. Confirmed: `frs_break_apply()` shortens the
   original row and keeps its id and start, so a parent's base row has one position in
   two runs that cut it differently. The plan now says a row must carry both measures,
   and Phase 0 counts the start-matched rows whose upstream measure differs.
5. **Owner fork, written under `## Open decisions` (3).** Whether fresh adds its
   index to a table that already carries a unique key it did not create. Confirmed:
   fresh's own examples write `to_streams = "fresh.streams"`, which on a measured
   instance is link's persist table with its own primary key.
6. **Owner fork, written under `## Open decisions` (4).** "Neither assignment site
   changes" was listed as decided, though the move is named for assignment and #300
   says what closes it reaches both sites. It is the owner's scope call.
7. **Gap, folded.** The refusal counts before it creates, so a caller's transaction is
   never aborted by failed DDL; the count leaves out rows with a NULL key, or it
   would block the staged backfill the code documents; and the message carries the
   query, because `data-raw/` is not in an installed package.
8. **Gap, folded.** Option 1 (a) now says a table with duplicates is refused on every
   write, the whole-group repair run included, and that a later position key is a
   second index. Duplicates found in Phase 0 on a table fresh wrote stop the phase.
9. **Ordering, folded.** "Where the existing index calls sit" was true of one writer
   in three. Confirmed for `.frs_habitat_target()`: its only index statement is inside
   the legacy-column branch. Phase 2 places the call per writer.
10. **Gap, folded.** A `to_streams` refusal came after the job had rewritten the
    habitat and `near_river` tables (classify runs before persist, confirmed). The
    job bodies now check an existing `to_streams` before they classify.
11. **Gap, folded.** A mocked classify test fails the moment a database call is added
    ahead of its count (confirmed, `tests/testthat/test-frs_habitat_classify.R:512`).
    The creator returns early for a connection that is not a `DBIConnection`.
12. **Assumption, folded.** The premise is stated, `species` is deduplicated, and
    `table`'s roxygen says `id_segment` must be unique within it.
13. **Ordering, folded.** Five of Phase 1's tests pass before Phase 2. The list is
    split into red-first and must-stay-green.
14. **Gap, folded.** The audit pairs tables by the `<x>` and `<x>_habitat` names and
    reports the match share per pair, splits link-numbered from fresh-numbered tables,
    counts `near_river` leftovers, and records how many tables it read. Option 2 (c)
    now says its trigger is nearly always met.
15. **Gap, folded.** The verdict rule kept every "unique only within a watershed
    group", which is false of a shared table fresh built. Phase 4 lists the sites.
16. **Gap, folded.** Phase 3's fixture gains the connectivity step and the
    `near_river` rebuild, the cost measure gains the lock wait and the one-time build,
    and the SQL baseline test is cited.
17. **Gap, folded.** The guards are proved with `dev/mutation_sweep.R` and a site list,
    as the earlier keying branches did.
18. **Scope, folded.** The plan says in words that the key goes on three tables, where
    #218 asks for the habitat tables.

Declined: none. Not probed by the planning session and carried as the reviewer
stated them: the claim that a named index can fail a second worker while the first
is still building (the reviewer marked it unconfirmed; Phase 1's two-connection test
measures it), and the whole-group write from a source without `linear_feature_id`
into a target that has it (Phase 0 measures it).

## Files the plan names

R/utils.R
R/frs_habitat_classify.R
R/frs_near_river.R
R/frs_habitat.R
R/frs_habitat_overlay.R
R/frs_network_segment.R
R/frs_break.R
R/frs_cluster.R
R/frs_order_child.R
R/frs_feature_index.R
research/id_segment_identity.md
research/README.md
CLAUDE.md
NEWS.md
data-raw/habitat_key_audit_322.R
data-raw/habitat_audit_293.R
data-raw/logs/habitat_key_322
dev/mutation_sweep.R
dev/mutation_sweep_sites_habitat_key_322.csv
inst/extdata/parameters_fresh.csv
tests/testthat/test-habitat_key_322.R
tests/testthat/test-habitat_partition_293.R
tests/testthat/test-frs_habitat_schema.R
tests/testthat/test-frs_habitat_classify.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/helper-synthetic.R
tests/testthat/helper-db.R
