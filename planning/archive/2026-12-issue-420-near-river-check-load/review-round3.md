## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: "Read-back shape must match write-back shape", "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "A database driver's value is not a base R type", "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument", "`[[` on a named ATOMIC vector", "Postgres row order is never fixed", "An `information_schema` lookup", "Rscript reads a script as it runs". The other headings were seen in the index only.
- `code-check-shell.md`: "Paths", "Git plumbing calls whose default answers a different question". The other headings were seen in the index only.
- `code-check-spatial.md`: "A name is not a key". The other headings were seen in the index only.
- `code-check.md`: the prose of every H3 under "Mechanisms" (table rows skipped), "Do not edit files a long test run is reading", "A preview flag is only safe if it previews", "Documentation Staleness". The other headings were seen in the index only.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/near_river_load.R:41-43` (also the header, line 4): the refusal message says the table "holds a load from before wet's build of 2026-12-27, whose annual flow differs on 20,497 segments". The guard only knows that `area_source` is absent, so the message is shown for a load of any age, and the count describes one step only (the 2026-12-27 build against the build just before it).
  - It is false for the load this message actually fires on here. The local table was built 2026-10-24, before the zone-adjustment blend that went live 2026-12-15. wet's `research/discharge_publish.md` records that the blend moved the month-0 `pick` at 10,656 segments, and the blend also changes the balance's flow across a 20 km band at every zone line. That load therefore differs from the current build on far more than 20,497 segments.
  - Even against the build just before, the same file says the default annual flow changed on 20,186 of the 20,497 segments (276 hold 0 in both builds, 35 the same flow). 20,497 is the count of adjusted segments whose default is the balance, taken from the issue.
  - Why it matters: this is the text someone reads when deciding whether to set `NR_OLD_LOAD=1`. It tells them the older load is off on about 20,000 segments when it is off on many more.
  - A fix is to drop the count from the message, or to say that the 2026-12-27 build changed about 20,000 segments from the build before it and that an older load can differ on many more.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, not raised as findings

- The message was reproduced by calling `nr_load_guard()` read-only on the local docker database.
- `planning/active/task_plan.md:87-88` says the mismatch check "goes from comparing the 1 km walk with itself to a real comparison". Only one direction was a self-comparison. A temp-table probe of the old doubled table shows the direction (rows at or under 1 km, except `near_1km`) did catch a differing 20 km row. The reverse direction could not catch a segment the 20 km walk missed. This is history in the plan and changes nothing anyone runs.
- The October comparisons `findings.md` reports for both scripts agree with the outputs in the two scratch folders and the tracked records.
- The diff's private-text check covered home paths, host names and private repository names and found nothing.
