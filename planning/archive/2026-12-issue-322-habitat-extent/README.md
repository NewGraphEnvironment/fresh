# Habitat rows carry their segment's extent and are matched on it (#322, #300)

The second pull request of #322. The first is `planning/archive/2026-12-issue-322-id-segment-unique-key/`.

## Outcome

Every habitat and `near_river` row now carries both route measures, and every match from such a row
to a stream segment is on the parent segment and those two measures where both tables have them, so
a row a species kept from an earlier cut of a stream is no longer read as another stretch (#300). A
second unique index holds one row per stretch and species. A table from an earlier release gains the
columns on its next write, and that run says how many of its rows still wait for them. link's
outputs do not change. What took longest was the smallest part: the count of waiting rows runs as a
call ends, on a connection in an unknown state, and rounds 2 to 6 of the review each found a
defect in the last round's fix to it. An enumeration of the states ended that, not another reading.
The durable facts are in `research/id_segment_identity.md`.

## Measurement

- #300, one shared table, two runs that cut the stream differently. Before: all 67 leftover rows
  that start where a current segment starts and end elsewhere were misread by four readers. After:
  none, while all 287 whose very segment is still there are read (124 before).
- link's classify and connect on one input with fresh `main` and with this branch: MORR under
  `default`, 202,076 habitat and 4,626 `near_river` rows; BULK under `bcfishpass`, 300,013 habitat
  rows. None unpaired, none different, and the same when resumed over an older table.
- Those steps took 133 s against 148 s on MORR and 82 s against 76 s on BULK, where only classify
  is slower (48 against 42 s). About 2.5 s of that is the second index, kept as the rows go in. It
  is not what makes MORR faster: connect takes 93 s there without it. The owner kept it.
- Both keys checked and built on 1,008,055 existing rows: 6.8 s, once.
- link's suite: 1,796 tests, the same against `main` and this branch, 0 failing, 10 skipped.
- fresh's suite: 1,016 tests, 0 failed, 10 skipped; the 2 worker tests among the skips pass
  against an installed copy.
- Mutation sweep: 81 sites, each caught. The first pass missed 4 of 57, and each has a test now.
- Wrong turns kept in `findings.md`: a first BULK timing taken beside a lint run (45 against 41 s),
  and a test for a lost connection that could not fail until round 6 showed it.

## Evidence

`data-raw/logs/habitat_key_322/*`, from `data-raw/habitat_leftover_repro_322.R`,
`data-raw/habitat_key_audit_322.R`, `data-raw/habitat_extent_link_322.R`,
`data-raw/habitat_key_cost_322.R` and `dev/mutation_sweep.R`.

## Owed

- [ ] link's own pre-run check at its next fresh pin bump, which is where a full pipeline per watershed group runs against this release.
- [ ] link's variants build script compares a digest of whole `streams_habitat` rows with one recorded from a base run, so a base built under an older fresh has to be rebuilt once link pins this release; tell link when the pin moves.
- [ ] The audit's new counts on any database the build session could not reach.

Closed by: the pull request for branch 322-backlog-move-5-id-segment-identity-at-as
