# Code check of #355, branch diff, round 5 (closing)

Reviewed at 8fd20975 against `origin/main`.

## Checklist read

This round's copy of the checklist was incomplete: its `index` was empty (0 bytes) and only `code-check-infra.md` sat beside it. The index and texts below were read from round 4's copy instead, whose infra file is byte-identical to this round's.

- `code-check-infra.md`: 0 of 45 sections read in full; index entries (heading and first sentence) only.
- `code-check-r.md`: 4 of 138 sections opened, their opening part only; the other 134 by heading. Opened: "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector".
- `code-check-shell.md`: 0 of 77 sections read, headings only. The diff holds no shell script.
- `code-check-spatial.md`: 0 of 103 sections read, headings only. The diff adds no sf, terra, bcdata or GDAL call.
- `code-check.md`: 5 of 39 sections opened, tables skipped and the longest cut short; the other 34 by heading. Opened: "A guard's scope, escape hatches, and remedies"; "A fix lands in one of two callers that share a harness"; "Verification that reads its own output"; "Zero-length, empty, and unset are three different things"; "Documentation Staleness".
- index (round 4's copy), diff and changed files read from file. The `diff` file is byte-identical to `git diff` from the merge base to HEAD. Read in full: the `R/`, `tests/`, `NEWS.md`, `CLAUDE.md` and `research/` parts, the timing script, the log README, `bucket_bulk_bt.csv` and `plan_bucket_slowest.txt`. By script: `times_*` and `inputs_*`. Not read: `man/`, `groups.csv`, `indexes_*`, the four `plan_fran_ko_*`.

## Clean

No issues found.

## Checked

### 1. The commit after round 4

- **It only cuts.** Outside `planning/` it shortens one line of `NEWS.md`, one sentence of `research/id_segment_identity.md` and the last sentence of the README's bucket section, removes one README table row, and deletes `bucket_bulk_bt_repeat.csv`. The one reworded piece, research's "is refused since #353", replaces the longer sentence it shortens. No code changed.
- **`NEWS.md`, the #353 bullet.** One whole sentence, and true. `.frs_persist_delete_key()` stops when a group is given, the target has `linear_feature_id` and the source has not. `.frs_habitat_target()` calls it before the delete, and for an append too. `.frs_persist_streams()` builds its delete through it before the transaction opens. `.frs_near_river_check_shape()` refuses the same pair before the near_river delete. Called with those columns, both functions stopped.
- **`research/id_segment_identity.md`.** The paragraph reads whole and is true. "Refused since #353" holds for all three tables now; the near_river table already refused it, which the sentence neither says nor denies.
- **The log README.** Whole sentences, and "Written by `data-raw/connected_waterbody_384.R`" is true again: every file kept has a `write.csv()` or `writeLines()` call in the script.
  - The 40 medians were recomputed from the ten `times_*` files and match, four runs each, with one count of segments kept per setting. Rearing and spawning rows match `inputs_*`.
  - Other sessions: one or two in 169 of 200 runs. Largest spread 0.792 s, BABL with the gate on.
  - Bucket: 0.058 to 0.109 s wetland, 2.975 s slowest lake, 0 or 1 other session, 6.98 s under `EXPLAIN`, an estimate of 1 row for 8,736, 94,212,565 pairs rejected, 127,396 segments.
- **Files.** 28 in the directory: the README and 27 it names, by name or pattern (1 `groups`, 5 `inputs_`, 5 `indexes_`, 10 `times_`, 4 `plan_fran_ko_`, `bucket_bulk_bt.csv`, `plan_bucket_slowest.txt`). Nothing it names is missing.
- **The removed CSV.** `git grep` finds its name only in round 4's own review file, which records the finding. #355's body no longer carries the "not stable" sentence.

### 2. Round 4's loose rows

None would make a reader act wrongly.

| row | re-read | verdict |
|---|---|---|
| NEWS, #384 times | 0.02 to 4.3 s and 0.24 to 4.5 s are the ranges of the medians; single runs go a little higher | harmless: the comparison and its size hold |
| `frs_habitat()`, "Spawning connected to rearing" | the distance caps the trace below the waterbody, not spawning upstream of it | harmless: the text claims no cap upstream |
| `frs_habitat_species()` comment, "`frs_classify()` needs a range" | it needs a range, breaks or overrides | harmless: neither of the others fits here, so the reason given for not calling it stands |
| `.frs_validate_spawn_requires()`, "from the first spawn rule that has them" | the loop takes the first rule with `requires_connected`, whether or not it has a distance | harmless: the next sentence says so, and both orders are refused |
| the `stop()` text on differing distances | "give every such rule the same one" loads when followed; leaving it off every rule loads too | harmless: the remedy works |
| README file table, "largest input" and "every statement" | largest by rows entering the statement, which the table under it shows; catalog reads are not logged | harmless |
| test comments on "first rule read" and "its silence would win" | match the loop's `break` | true |
| `.frs_lfid_pair()`, "One side only is the mismatch the chooser refuses" | refused both ways for a custom AOI, one way for a group; the other way no writer reaches it unhandled | harmless: no caller is told to rely on it |
| NEWS entry of an earlier release naming #353 | describes that release | true of it |

### 3. The branch diff, for a bug in package behaviour

None found. What was looked at:

- **`frs_habitat_species()`**: the output table is dropped and rebuilt first, so the new column starts empty unless the base table carries it, as with `frs_classify()`. The predicate's alias `s` is the one the `UPDATE` declares. With no rules or no L rule nothing is set and the final categorize still finds the column. The predicate text is the one `frs_habitat_classify()` embeds, moved and not changed; it was printed for every bundled species.
- **`.frs_direction_or()`**: `""`, spaces, NA and a blank factor give the default; a value passes through. Both reads in `R/` go through it. The other mention is a `frs_cluster()` example over the bundled rows that turn `cluster_rearing` on, all of which fill the column.
- **`.frs_validate_spawn_requires()`**: runs after each rule is validated, so a distance is a numeric scalar by then. An integer and a double compare equal, an absent one differs, and the rule numbers named are positions in the file.
- **`.frs_persist_delete_key()`**: the custom-AOI branches are unchanged; a source with the parent and a target without it still returns the group key.
- **`rearing_segs AS MATERIALIZED`**: changes how often the CTE is read, not its rows; the statement already used the keyword.
- **Tests**, on an export of HEAD against a local database, 0 failures and 0 errors: `frs_habitat` 118 passes, `frs_habitat_connect` 36, `frs_params` 273 with 2 skips, `frs_habitat_overlay` 94, `habitat_key_322` 73, `utils` 187, `sql_baseline_323` 12, `frs_near_river` 55, `frs_habitat_predicates` 120, `habitat_partition_293` 109, `link_contract` 28, `test_table_names` 33.
- **Not run:** the timing script, link's suite, `R CMD check`, the rest of the test suite.
