#!/usr/bin/env python3
"""Backlog sweep #427: the pass's edits to planning/backlog.md, made in place.

usage: python3 backlog_edits.py <path to a copy of planning/backlog.md>

Each edit is an insert or a replace on an anchor that must match exactly once.
The edits to move 22 are skipped, and printed, when that move has ticked since.
A second run refuses. On any refusal nothing is written and the exit is 1.
"""
import sys

if len(sys.argv) != 2:
    sys.exit("usage: backlog_edits.py <backlog.md>")
path = sys.argv[1]
with open(path, encoding="utf-8", newline="") as f:
    text = f.read()

HOW = "How to use this file: `/backlog-sweep` writes it."
VERIFIED = """**Verified:** 2026-12-29 against 15 open issues · **Produced by:** a read of the one open issue this file did not place (#423), its premise checked against `origin/main` at cc35d9ee (v0.67.0) and against the `FWA_Upstream()` bodies a local fwapg holds; the stream network counted for one-label watershed codes near a mouth, by watershed group; `frs_cluster()` run on made-up session temp tables for the case #423's third task asks about; every `.bkt_seg()` call in the tests read for two blue lines on one code (144 calls, none); the fwapg checks move 13 and the #265 single wait on, and the reload move 22 waits on, read for state (all still open); a Plan review of the report, folded in · the sweep's own issue, #427

"""

ROW22_OLD = "**waiting** on link#687's reload of the discharge table, after which both checks are rerun and #420 closes; the guard itself merged with PR #426 on 2026-12-29 | B | — | sonnet |\n"
ROW22_NEW = "**waiting** on NewGraphEnvironment/link#687 (its reload of the discharge table; the guard merged with PR #426) | B | — | sonnet |\n"

LANES = "\nLanes: a shared file is no wait."
ROW23 = "| - [ ] 23 | #423 | 29: the record of the upstream function re-verified (1 issue) | open | A | — | sonnet |\n"

ORDER_OLD = "two scripts read one table and need the same guard; no other open move edits either |\n"
ORDER_NEW = ORDER_OLD + "| 29 | #423 | the record of the upstream function re-verified: #423 | 1 | — | likely | one research file, two of whose sentences are wrong, and the two places that repeat a third; no other open move edits the file |\n"

TOUCH28_OLD = "**Touches:** `data-raw/near_river_check.R`, `data-raw/near_river_measure_check.R`, a new `data-raw/near_river_load.R`\n"
TOUCH28_NEW = "**Touches:** `data-raw/near_river_check.R`, `data-raw/near_river_measure_check.R`, `data-raw/near_river_load.R`, a new `data-raw/logs/near_river_420/near_river_259/`, a new `data-raw/logs/near_river_420/near_river_262/`\n"

DONE28_OLD = "and the tracked files under `data-raw/logs/near_river_259/` and `data-raw/logs/near_river_262/` are unchanged. Members: #420."
DONE28_NEW = "and the tracked files under `data-raw/logs/near_river_259/` and `data-raw/logs/near_river_262/` are unchanged. Merged with PR #426 on 2026-12-29: the helper, the stop, the output folders and the count. Left for this move, once NewGraphEnvironment/link#687 has reloaded the table: a run of both checks on the new load without asking for the older one, each written to its own subfolder of `data-raw/logs/near_river_420/`, since both name their stamp `<group>_stamp.txt`, and #420's close. Members: #420."

ASIDE28_OLD = "which also says to copy the old annual flow aside first,"
ASIDE28_NEW = "which also says to keep the old load aside first,"

SINGLES = "### Singles, tracks and closures, 2026-12-28\n"
SECTIONS = """### 29. The record of the upstream function re-verified

- [ ] Carried by move 23, #423

**Touches:** `research/fwa_upstream_predicate.md`, `research/README.md`, `CLAUDE.md`, `R/utils.R`, a new `data-raw/fwa_upstream_checks_423.R`, a new `data-raw/logs/fwa_upstream_423/`

#423: the research file on `FWA_Upstream()` was verified on 2026-10-28, says its longer form was "not read, only probed", and two of its sentences are wrong. The first is #423's own: across blue lines the 8-argument call does not fall back to the 4-argument rule, since two segments on different lines with the same two codes return FALSE there and TRUE in the 4-argument form. The second was found in this pass: the file says a one-label watershed code near a mouth is met "in a synthetic fixture rather than in production". Read on a local fwapg on 2026-12-29, 3,754 stream segments in 35 watershed groups have a one-label code and start within 10 m of their line's mouth, the distance `frs_cluster()` uses by default (`confluence_m`); 3,456 of them are connectors (edge type 1450), and all but 3 are off the river's main line. In 7 of those groups (BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE) another river's code sorts above, not counting the `999` placeholder codes, so in a table of one group the statement `.frs_cluster_up_pred()` in `R/frs_cluster.R` writes can count spawning on that river as upstream, where the spawning row has a local code; a table of several groups widens that. Run on made-up temp tables, a rearing cluster at the mouth of a line on code `100`, whose only spawning is on `900.100000`, keeps its rearing, and loses it when it starts at 1,000 m or sits on `100.300000`. The placeholder codes sort above too: `999.1` on both codes returns TRUE. The file is set right on that; the statement is not changed here, since link's runs reach `frs_cluster()`, and the sweep files the fix as an issue of its own, which the plan names in the research file. Every count and truth-table row the file keeps comes from one new script, which reads only and logs to its own folder, as `data-raw/fwa_downstream_counts_399.R` does for the downstream file, so the next re-verification is a rerun. The script saves the installed bodies of the 4-, 10- and 11-argument forms. What the 11-argument body does where the two codes of the first segment differ, read on 2026-12-29, is the same blue line, at least `tolerance` (0.001 m) above the measure; a tributary whose watershed code is above the local code and not under it; or the same watershed code with a larger local code, where the 4-argument form also accepts an equal one. The two forms differ on a missing local code as well: a tributary with none is TRUE in the longer form (`100` / `100.2` to `100.3` with no local code) and NULL in the 4-argument one. So `CLAUDE.md`'s technical note that placeholder and unmapped segments are never returned by `fwa_upstream` or `fwa_downstream`, and the comment on `.frs_stream_guards()` in `R/utils.R` that says the same, hold for some forms and codes only. The plan reads both functions before it rewords them, and changes no code: `R/utils.R` takes a comment edit alone. The arguments `include_equivalents` and `tolerance` are described too, since `frs_barriers_minimal()` passes both. No fixture built with `.bkt_seg()` relied on the first sentence: none of its 144 calls in the tests puts a second blue line on the default code. The plan reads the fixtures built another way (`tests/testthat/helper-near_river.R` and the inline ones) before it says so for all. Any check connects to a local fwapg by explicit arguments and writes nothing outside session temp tables. The NEWS line is left to `/gh-pr-merge`. Done when: the file describes the 11-argument body from its text, for both cases of the first segment's codes, for a missing local code, and for `include_equivalents` and `tolerance`; both sentences are corrected; it says whether any test fixture relied on the first, from a read of them all; `CLAUDE.md`'s note and the comment in `R/utils.R` say what holds for each form; each truth-table row and count in it is printed by the script and logged; it says which groups a one-label code can reach another river in, and names the issue for the fix; the header's `**Verified:**` date is new and its status no longer says the longer form was only probed; its row in `research/README.md` agrees; and the research-file check no longer flags it. Members: #423.

### Singles, tracks and closures, 2026-12-29

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393; speed (`track:speed`) keeps #65, #167 and #275; package boundaries (`track:package-boundaries`) keeps #288.

"""

# (what, anchor, replacement)
EDITS = [
    ("verified", HOW, VERIFIED + HOW),
    ("move 23 row", LANES, ROW23 + LANES),
    ("order", ORDER_OLD, ORDER_NEW),
    ("sections", SINGLES, SECTIONS + SINGLES),
]
MOVE22 = [
    ("move 22 row", ROW22_OLD, ROW22_NEW),
    ("batch 28 touches", TOUCH28_OLD, TOUCH28_NEW),
    ("batch 28 left", DONE28_OLD, DONE28_NEW),
    ("batch 28 old load", ASIDE28_OLD, ASIDE28_NEW),
]

for mark in ("] 23 | #423 |", "### 29. "):
    if mark in text:
        sys.exit("REFUSE: already applied (%r is in %s); nothing written" % (mark, path))
if "| - [x] 22 |" in text:
    for w, _, _ in MOVE22:
        print("SKIPPED: %s (move 22 has ticked)" % w)
else:
    EDITS += MOVE22
bad = ["%s: anchor matches %d times" % (w, text.count(a)) for w, a, _ in EDITS if text.count(a) != 1]
if bad:
    sys.exit("REFUSE: " + "; ".join(bad) + "; nothing written")
for _, a, b in EDITS:
    text = text.replace(a, b)
with open(path, "w", encoding="utf-8", newline="") as f:
    f.write(text)
print("EDITED: %s, %d edits" % (path, len(EDITS)))
