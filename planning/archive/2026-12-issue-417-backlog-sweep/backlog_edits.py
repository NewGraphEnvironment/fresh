#!/usr/bin/env python3
"""Backlog sweep #417: the pass's edits to planning/backlog.md, made in place.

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

VERIFIED = """**Verified:** 2026-12-27 against 15 open issues · **Produced by:** a read of every open issue this file did not place (#414 and #415) and its comments, each premise checked against `origin/main` at a66f3cfc (v0.67.0); #415's example run as written, which stops on its `falls` argument; every `frs_*()` call in the tracked scripts, examples, vignettes and Markdown files, less those under `planning/`, `research/` and `inst/issues/`, `NEWS.md` and logs, read for an argument its function does not have (1,916 calls, #415's the only one); the schemas `docker/README.md` names set against those the loader's sources create; an org code search for takers of `.frs_near_river_specs()`, each read on its default branch; the fwapg checks move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in · the sweep's own issue, #417

"""

LANES_OLD = "move 18 also edits `docker/`, and move 13, the open docker move (D), edits none of the files it does. No move waits on an open one: every move but 13 and 18 is merged. Move 18 waited on a link release that calls the exports move 14 added; link v0.115.1 is the first (2026-12-24), so it is free."
LANES_NEW = "lane B is documents and vignettes, and lane D the docker database. No move waits on another that is open; what a waiting move waits on is in its row."

ROWS = """| - [ ] 20 | #415 | 26: the docker README against the database the loader builds (1 issue) | open: start here | B | — | sonnet |
| - [ ] 21 | #414 | 27: fold the near-river internal into its export (1 issue) | **waiting** on NewGraphEnvironment/knowledge#531 | A | — | sonnet |
"""
ROW19_END = "done: https://github.com/NewGraphEnvironment/fresh/pull/406 | A | — | opus |\n"

ORDER25_END = "no other open move edits `docker/`, and it is too small for a move of its own |\n"
ORDER = """| 26 | #415 | the docker README against the database the loader builds: #415 | 1 | — | likely | one file, two statements in it that a reader follows and that fail; no other open move edits it |
| 27 | #414 | fold the near-river internal into its export: #414 | 1 | — | likely | split from move 18, which kept the internal because the knowledge package still takes it |
"""

SINGLES = "### Singles, tracks and closures, 2026-12-25\n"
SECTIONS = """### 26. The docker README against the database the loader builds

- [ ] Carried by move 20, #415

**Touches:** `docker/README.md`

#415: "Connect from R" ends with `frs_habitat(conn, "ADMS", falls = "working.falls")`, and the call stops with `unused argument (falls = "working.falls")` (run on 2026-12-27 at v0.67.0). `break_sources` replaced that argument. The fix is the issue's: `break_sources = list(list(table = "working.falls", label = "blocked"))`. The label is what makes a fall block, since a source with none writes NULL labels; no `where` is needed, because `barrier_ind` is true on all 3,294 bundled falls. With neither `to_streams` nor `to_habitat`, the run leaves its results in `working.streams_adms` and `working.streams_adms_habitat`, and the README says so. An example that names `fresh.*` targets instead also has to create that schema, which the loader does not. A second statement in the same file fails the same reader, found in this pass and added to #415: "Restart after stop" lists the schemas a loaded database should show, and "Connect from QGIS" repeats one of the wrong ones: three of the names (`bcfishpass_ref`, `cabd`, `fresh`) are created by nothing the loader runs. Read on 2026-12-27, with fwapg at its `newgraph` branch: `fwapg`, `hydrosheds`, `pcic`, `postgisftw`, `psf`, `usgs`, `whse_basemapping` and `working`, and with the fish observations `bcfishobs` and `whse_fish`. Of fwapg's schemas the README names only those that `newgraph` and upstream fwapg both create, which leaves out `pcic`, and it marks `bcfishobs` and `whse_fish`, in both sections, as there only once the fish observations are loaded. #415 also asks for a look at the closing message of `docker/load.sh`: it prints a connection and no `frs_habitat()` call, so it needs no change. The example is run before it is committed, on a local fwapg and not on a shared database. It would replace a `working.streams_adms` somebody else made, and an existing database can lack `working.falls`, so the check always uses a scratch schema: it is created first, since fresh creates none, `options(fresh.schema_working = )` names it, a `falls` table in it is filled from `inst/extdata/falls.csv` with the loader's own `CREATE TABLE`, and it is dropped at the end. The run then differs from the README only in the schema of the falls and output tables. The NEWS line is left to `/gh-pr-merge`. Done when: the README's call is the one that was run, schema apart; the run returns its one-row summary, and for bull trout (`BT`, blocked from 25 % gradient), the segment just above one of two ADMS falls, blue line 356242028 at 1707 m or 356333292 at 2115 m, reads not accessible, and reads accessible when the label is left out (of the 7 ADMS falls in the file only these two have no stretch of 25 % or more below them, over 100 m; all 7 have one of 15 % or more, so chinook, coho and sockeye read not accessible either way); every schema the README names as loaded is one the loader's sources create, with the two that need the fish observations marked so; and no `docker compose` command was run against a database in use. Members: #415.

### 27. Fold the near-river internal into its export

- [ ] Carried by move 21, #414

**Touches:** `R/frs_habitat_predicates.R`, `R/frs_habitat_classify.R`, `R/utils.R`, `tests/testthat/test-near_river_rules.R`, `tests/testthat/test-near_river_inherit.R`, `tests/testthat/test-link_exports.R`, `CLAUDE.md`, `NEWS.md`

#414: `frs_near_river_specs()` checks its `models` and calls `.frs_near_river_specs()`, which holds the code. Move 18 kept the internal because `knw_compare_rules()` in NewGraphEnvironment/knowledge takes it by name, with no pin on fresh, and split this issue off. The wait is NewGraphEnvironment/knowledge#531, which calls the export there. Read on 2026-12-27, that package's `main` (0.23.3) still takes the internal, and no pull request there changes it. Once #531 is closed the plan reads every taker again on its default branch before it removes anything. link has not taken it since v0.115.1; its releases v0.67.0 to v0.115.0 did, and each of those already stops on fresh 0.67.0, which removed another internal they take. The export refuses a model other than `"cw"` or `"mad"`, and the one call in `R/frs_habitat_classify.R` passes only those two, so no classification changes. Beyond the issue's own list, a help comment in `R/utils.R` names the internal. In `tests/testthat/test-link_exports.R` the comparison of the export with the internal goes, and the checks after it in the same test, that the model reaches the resolver, stay. The NEWS entry is marked **Breaking** and names the first knowledge version that calls the export. `.frs_run_connectivity()`, which that package also takes by name, is not part of this. Done when: `.frs_near_river_specs()` is gone and `frs_near_river_specs()` holds its code; an org code search finds no taker of it on a default branch; `CLAUDE.md`'s link paragraph says so; `R CMD check` passes; and link's suite passes on the branch as on `main`. Members: #414.

### Singles, tracks and closures, 2026-12-27

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393; speed (`track:speed`) keeps #65, #167 and #275; package boundaries (`track:package-boundaries`) keeps #288.

"""

# (what, anchor, replacement)
EDITS = [
    ("verified", "How to use this file: `/backlog-sweep` writes it.",
     VERIFIED + "How to use this file: `/backlog-sweep` writes it."),
    ("moves", ROW19_END, ROW19_END + ROWS),
    ("lanes", LANES_OLD, LANES_NEW),
    ("order", ORDER25_END, ORDER25_END + ORDER),
    ("sections", SINGLES, SECTIONS + SINGLES),
]

for mark in ("| - [ ] 20 | #415 |", "| - [x] 20 | #415 |", "### 26. "):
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
