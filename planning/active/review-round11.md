## Checklist read

Read the prose (table rows skipped) of all 14 H3s under `## Mechanisms` in code-check.md:
A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not
the property; Verification that reads its own output; A guard's scope, escape hatches, and
remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the
guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the
work; Zero-length, empty, and unset are three different things; The probe is broken before the
world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived
twice. 0 not read. Index read from file.

## Scope

`git show c71a7c62 -- R/`: two roxygen passages, `frs_habitat_connect()` (R/frs_habitat.R:1281-1283)
and `.frs_truthy_sql()` (R/utils.R:1718-1722).

## Passage 1: R/frs_habitat.R:1281-1283

"an indicator counts exactly where [frs_habitat_overlay()] would set the flag: both read it with
the same test."

- `frs_habitat_overlay()` UPDATE (R/frs_habitat_overlay.R:380-390): `AND <.frs_truthy_sql("k.<hab>")>`,
  `k` being `from`, the source table.
- `.frs_known_segments()` (R/utils.R:1765-1776): `AND <.frs_truthy_sql("k.<col>")>`, `k` being `from`
  (the `known` table, passed at R/frs_habitat.R:1409 with `col = known_col`).
- Same helper, same alias, the source's indicator column in both. Nothing else in either path
  transforms or filters the indicator value. Other predicates (species match, blue-line equality,
  `.frs_range_pred(range_mode)` from the one shared helper; the overlay's
  `h.<hab> IS NULL OR h.<hab> = FALSE`, which only skips rows already TRUE) decide which segments
  are reached, not which indicator values count. With the overlay's defaults (`by` leading on
  `blue_line_key`, `species_col = "species_code"`, bridged) the join is also the trigger's.
  Holds.

## Passage 2: R/utils.R:1718-1722

- Quoted expression matches the body (`sprintf("lower(trim(%s::text)) IN ('true', 't', '1')", expr)`). True.
- One-argument `trim()` strips spaces only: PostgreSQL's default `characters` is a single space. True.
- Integer `1` -> `'1'` counts; boolean TRUE -> `'true'` counts. True.
- numeric `1.0` -> `'1.0'` (numeric keeps its scale), not in the set. True.
- `-1` -> `'-1'`, `-4` -> `'-4'`: do not count. True.
- NULL: `NULL IN (...)` is NULL, not TRUE, so the row is excluded. True.
- "a value counts only if its text form is one of the three": read literally, a text `' TRUE '`
  counts though its raw text form is not one of the three; but the sentence follows the quoted
  `lower(trim(...))` and is fairly read as the normalised form. Not definitely false.
- "Shared by frs_habitat_overlay() and the known-habitat trigger": the only two callers (grep). True.

## Clean

No definitely false statement in either passage.

## Note outside the diff (not a finding against this commit)

The connect page now sends the reader to `frs_habitat_overlay()` for what counts, and that page
still says text indicators are "case + whitespace insensitive" (R/frs_habitat_overlay.R:22-24,
man/frs_habitat_overlay.Rd:99; also NEWS.md:624, a historical entry). By the `.frs_truthy_sql()`
doc this commit wrote, one-argument `trim()` strips spaces only, so a tab or newline around `1`
does not count: "whitespace insensitive" is false. Pre-existing (last touched 0b98effd), outside
c71a7c62's passages; flagged because the new cross-reference points readers at it.
- **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a claim's copies elsewhere must track the fix)
