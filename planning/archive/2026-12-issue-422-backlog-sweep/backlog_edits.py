#!/usr/bin/env python3
"""Backlog sweep #422: the pass's edits to planning/backlog.md, made in place.

usage: python3 backlog_edits.py <path to a copy of planning/backlog.md>

Each edit is an insert or a replace on an anchor that must match exactly once.
A second run refuses. On any refusal nothing is written and the exit is 1.
"""
import sys

if len(sys.argv) != 2:
    sys.exit("usage: backlog_edits.py <backlog.md>")
path = sys.argv[1]
with open(path, encoding="utf-8", newline="") as f:
    text = f.read()

HOW = "How to use this file: `/backlog-sweep` writes it."
VERIFIED = """**Verified:** 2026-12-28 against 15 open issues · **Produced by:** a read of the one open issue this file did not place (#420) and its comment, its premise checked against `origin/main` at 1ccc8947 (v0.67.0) and against the discharge table a local fwapg holds (loaded from a build of 2026-10-24, with no `area_source` column and no `discharge.wet_load` beside it); move 21's wait read as met (NewGraphEnvironment/knowledge#531, closed 2026-12-28), and the default branches of NewGraphEnvironment/knowledge and link searched for takers of the internal #414 folds (none); the fwapg checks move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in · the sweep's own issue, #422

"""

ROW21_OLD = "**waiting** on NewGraphEnvironment/knowledge#531 | A | — | sonnet |\n"
ROW21_NEW = """open: NewGraphEnvironment/knowledge#531 closed | A | — | sonnet |
| - [ ] 22 | #420 | 28: the near-river checks name the discharge load they read (1 issue) | open | B | — | sonnet |
"""

LANE_OLD = "lane B is documents and vignettes, and lane D the docker database."
LANE_NEW = "lane B is documents, vignettes and the `data-raw/` checks, and lane D the docker database."

ORDER_OLD = "split from move 18, which kept the internal because the knowledge package still takes it |\n"
ORDER_NEW = """split from move 18, which kept the internal because the knowledge package took it until its v0.23.4 |
| 28 | #420 | the near-river checks name the discharge load they read: #420 | 1 | — | likely | two scripts read one table and need the same guard; no other open move edits either |
"""

WAIT_OLD = "The wait is NewGraphEnvironment/knowledge#531, which calls the export there. Read on 2026-12-27, that package's `main` (0.23.3) still takes the internal, and no pull request there changes it. Once #531 is closed the plan reads every taker again on its default branch before it removes anything."
WAIT_NEW = "It waited on NewGraphEnvironment/knowledge#531, closed on 2026-12-28: that package calls the export since v0.23.4. Read on 2026-12-28, nothing on its default branch or on link's takes the internal, and the plan reads both again before it removes anything."

NEWS_OLD = "The NEWS entry is marked **Breaking** and names the first knowledge version that calls the export. `.frs_run_connectivity()`, which that package also takes by name, is not part of this."
NEWS_NEW = "The NEWS entry is marked **Breaking** and names v0.23.4, the first knowledge version that calls the export. `.frs_run_connectivity()` stays, since `frs_habitat()` calls it. `CLAUDE.md`'s link paragraph says the knowledge package takes both internals by name and pins no fresh version; for `.frs_run_connectivity()` only one script there, kept as it ran, still does, and the package now asks for fresh 0.62.0 or later, so the paragraph is set right for both. It also names `.frs_near_river_walk_sql()`, which that package's `data-raw/walk_bank_check.R` takes and which has no export."

DONE_OLD = "`CLAUDE.md`'s link paragraph says so; `R CMD check` passes; and link's suite passes on the branch as on `main`. Members: #414."
DONE_NEW = "`CLAUDE.md`'s link paragraph says so; the NEWS entry is marked **Breaking** and names v0.23.4; a test still calls the export with `NULL`, an unknown species and none, which only the comparison that goes does today; `R CMD check` passes; and link's suite passes on the branch as on `main`. Members: #414."

SINGLES = "### Singles, tracks and closures, 2026-12-27\n"
SECTIONS = """### 28. The near-river checks name the discharge load they read

- [ ] Carried by move 22, #420

**Touches:** `data-raw/near_river_check.R`, `data-raw/near_river_measure_check.R`, a new `data-raw/near_river_load.R`

#420: both checks read each segment's mean annual flow from `discharge.fwa_v1_segment_monthly`, and wet changed that flow on 20,497 segments in the build it published on 2026-12-27. Neither script says which build it read, so a difference between a rerun and the October record cannot be traced to the load. One helper in a new file, sourced by both, does two things before either drops or creates its scratch schema. It names the load: the build and wet commit in `discharge.wet_load` for the monthly dataset's `historical` scenario, or the table's own comment, quoted whole, where that table is absent or holds no such row. It was absent on a local fwapg read on 2026-12-28, whose comment names a build of 2026-10-24; and a load of the daily dataset beside an older monthly table creates it with no monthly row. The comment names only the scenario loaded last, so the stamp says when that is not `historical`. And it stops when the table has no `area_source` column, which marks a load from before the change, unless the caller asks for the older load by an environment variable; the stamp then says so. Both stamp files carry the load. Each script also takes its output folder from an environment variable, as `data-raw/network_features_prefilter.R` does with `NF272_OUT`: the default folder of `near_river_check.R` holds the October record `data-raw/fwa_downstream_counts_399.R` reads, and a rerun would write over it. `near_river_check.R` also counts some rows twice, and that goes in the same change, or its stamp would name the load beside counts that are wrong for another reason. It walks twice into one table, at 1 km and then at 20 km. `frs_near_river()` replaced the whole group when the October record was made, and since #293 it replaces only the pair of threshold and distance it is called with, so the 1 km rows stay. Run on 2026-12-28 on the older load, the stamp read 4,236 segments within 1 km and 24,641 within 20 km, where October's reads 2,118 and 22,523 and so do the walks themselves. The script drops that table between the two walks; `near_river_measure_check.R` writes each walk to its own table and is right. This batch drops and reloads nothing in the discharge schema. The table is one per database and link's runs read it, so the reload is NewGraphEnvironment/link#687's, which also says to copy the old annual flow aside first, and #420's first task moves there. Until it is done, both checks stop unless the older load is asked for. No function of the package changes, so no link run does. The NEWS line is left to `/gh-pr-merge`. Done when: against a table with no `area_source`, each script stops before it touches its scratch schema, and the message names the load; with the older load asked for, `near_river_check.R BULK 3` (no reference file, so it ends after its stamp) and `near_river_measure_check.R BULK` each finish into a folder of their own, and each stamp names the load and says it is the older one, the first with 2,118 segments within 1 km and 22,523 within 20 km, as October's has; the helper is shown, on made-up session temp tables, to read the build from a load table, to fall back to the comment with no load table and with one that holds only the daily dataset's rows, to stop on a table without the column, and to pass one that has it; where the local table has been reloaded by then, that stop on a temp table stands for the scripts' own, both scripts run on the new load without asking for the older one, each into a folder of its own, and the first's two counts equal the rows its two walks print; and the tracked files under `data-raw/logs/near_river_259/` and `data-raw/logs/near_river_262/` are unchanged. Members: #420.

### Singles, tracks and closures, 2026-12-28

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393; speed (`track:speed`) keeps #65, #167 and #275; package boundaries (`track:package-boundaries`) keeps #288.

"""

# (what, anchor, replacement)
EDITS = [
    ("verified", HOW, VERIFIED + HOW),
    ("moves", ROW21_OLD, ROW21_NEW),
    ("lanes", LANE_OLD, LANE_NEW),
    ("order", ORDER_OLD, ORDER_NEW),
    ("batch 27 wait", WAIT_OLD, WAIT_NEW),
    ("batch 27 news", NEWS_OLD, NEWS_NEW),
    ("batch 27 done", DONE_OLD, DONE_NEW),
    ("sections", SINGLES, SECTIONS + SINGLES),
]

for mark in ("] 22 | #420 |", "### 28. "):
    if mark in text:
        sys.exit("REFUSE: already applied (%r is in %s); nothing written" % (mark, path))
bad = ["%s: anchor matches %d times" % (w, text.count(a)) for w, a, _ in EDITS if text.count(a) != 1]
if bad:
    sys.exit("REFUSE: " + "; ".join(bad) + "; nothing written")
for _, a, b in EDITS:
    text = text.replace(a, b)
with open(path, "w", encoding="utf-8", newline="") as f:
    f.write(text)
print("EDITED: %s, %d edits" % (path, len(EDITS)))
