# Backlog move 6: bcfishpass parity in habitat classification (#323)

## Outcome

Three of the batch's four members shipped, and the owner closed the fourth at the plan gate. #219: the bundled `parameters_fresh.csv` now has no spawning gradient floor and clusters bull trout rearing, as bcfishpass's habitat SQL does, built by a new `data-raw/parameters_fresh.R`. #178: `frs_habitat_overlay()` gains `range_mode` (`"contain"` default, `"contain_round"` as bcfishpass joins, `"overlap"` with a 1 cm margin). #189: `frs_cluster()` gains `connect_extra` / `connect_extra_upstream` at the five places it reads `label_connect`. The new export `frs_habitat_connect()` builds that table from a range-keyed known-habitat table, so known spawning keeps a rearing cluster as a trigger without being written into `spawning`; `.frs_run_connectivity()` keeps the seven formals link pins. #258 was closed as no longer wanted (decision 1) and Phase 6 was skipped. A committed SQL baseline, taken from unedited code through a fake DBI connection, shows every default call sends byte-identical SQL. Learned: #178's premise (that bcfishpass marks any overlapping segment) did not hold, since bcfishpass's join is metre-rounded containment. Strict overlap was also not enough on Freshwater Atlas measures, because a segment's top overshoots the next one's start by millimetres at about half of all boundaries. The verdicts are in [`research/bcfishpass_known_habitat.md`](../../../research/bcfishpass_known_habitat.md).

## Measurement

- **Range rules on bcfishpass's network** (15,696 known-habitat rows; strict overlap measured without the later 1 cm margin):
  - rounded containment: 71,589 segments (15,242.4 km), equal to the row count of `bcfishpass.streams_habitat_known`;
  - exact containment: 70,858 segments, missing 731 (256.6 km);
  - strict overlap: 933 more segments (284.4 km);
  - a closed overlap: 7,824 neighbours that only touch a range end (2,208.7 km). This is why the overlap is strict.
- **FWA measure overshoot**, found by code review in round 1:
  - ADMS: 3,692 of 7,313 boundaries, up to 4.1 mm;
  - review rounds 1 and 3, across fresh.streams and FWA: up to 9.27 mm, at 50% of 3,124,152 boundaries.

  That set the overlap margin at 1 cm.
- **#219 rebuild:** 17 cells moved and no others (12 spawning floors, 5 BT cluster cells), and a second run gives no diff.
- **fresh suite** against the local fwapg:
  - `origin/main`: 3,065 expectations passed;
  - after Phase 2: 3,084 passed, identical to `origin/main` test by test except for the new tests;
  - final tree (fbfc954f): 942 tests, 0 failed, 3,150 passed, 7 environment skips.
- **link suite** at 143ab167, each fresh installed into its own library:
  - 1,723 tests in each run, identical test by test, with the classify, connect and preflight tests run;
  - one link publish test flaked once (4 expectations), then passed 105 of 105 on three reruns against both freshes. It reads nothing of fresh.
- **`/code-check branch`:** 11 rounds, ended on an enumeration (`review-verdict.md`, `review-enumeration.md`).
  - Code findings: round 1 only (the overlap margin).
  - Rounds 3 to 10: one or more documentation sentences each, several inside the previous round's fix. The mechanism was a claim checked only against the parameter values the fixtures held fixed (`cluster_direction = "both"`, whole-metre measures, `cluster_spawning = FALSE`).
  - Four passages were cut rather than reworded a third time; they are listed in `review-enumeration.md` for the owner.
- **Wrong turns kept:**
  - the first downstream-trigger SQL was a parenthesis short;
  - a `"downstream"` connect fixture cannot run on an invented network, since its trace reads real FWA rows;
  - round 6's rewording of the trigger's reach was itself wrong on three axes, and was cut.

## Owed

- link moves its fresh pin and takes the trigger: its connectivity phase calls `frs_habitat_connect()` in place of the internal and passes the bundle's known-habitat table with `known_species` and `known_upstream` set to bcfishpass's pattern, and the parity check on a Morice steelhead run is made there, on a database with bcfishpass's tables. That is link's open issue that waits on #189; this PR ships the primitive and no parity number.
- `planning/backlog.md`: `/gh-pr-merge` ticks move 6. Move 5 (#322) waits on it.

Filed along the way: link#573 (opt the overlay and link's habitat gate into a range rule, and measure Babine sockeye), fresh#349 (a blank `cluster_direction` reads as `""`, so the default never applies).

Closed by: the pull request for branch 323-backlog-move-6-bcfishpass-parity-in-habi
