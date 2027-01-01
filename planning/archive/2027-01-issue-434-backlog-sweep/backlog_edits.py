#!/usr/bin/env python3
"""Backlog sweep #434: the pass's edits to planning/backlog.md, made in place.

usage: python3 backlog_edits.py <path to a copy of planning/backlog.md>

Each edit is an insert on an anchor that must match exactly once. No open move's
row, wait or batch is edited, so nothing here depends on a move still being open.
A second run refuses. On any refusal nothing is written and the exit is 1.
"""
import sys

if len(sys.argv) != 2:
    sys.exit("usage: backlog_edits.py <backlog.md>")
path = sys.argv[1]
with open(path, encoding="utf-8", newline="") as f:
    text = f.read()

HOW = "How to use this file: `/backlog-sweep` writes it."
VERIFIED = """**Verified:** 2027-01-01 against 16 open issues · **Produced by:** a read of the two open issues this file did not place (#428, #432), which have no comments, each premise checked against `origin/main` at 4102bbc9 (v0.68.1) and run on a local fwapg with session temp tables; the guard #428 names and the tie-break #432 names run the same way, and one more form for #432; link's call to `frs_barriers_minimal()` read at link's `origin/main`; the open issues and pull requests of link and fwapg searched for work on either function (none); the fwapg checks move 13 and the #265 single wait on, and the reload move 22 waits on, read for state (all still open); a Plan review of the report, folded in · the sweep's own issue, #434

"""

LANES = "\nLanes: a shared file is no wait."
ROWS = """| - [ ] 24 | #432 | 30: coincident barriers at zero tolerance (1 issue) | open | A | — | sonnet |
| - [ ] 25 | #428 | 31: the cluster check's confluence step on a one-label watershed code (1 issue) | open | A | — | opus |
"""

ORDER_29 = "| 29 | #423 | the record of the upstream function re-verified: #423 | 1 | — | likely | one research file, two of whose sentences are wrong, and the two places that repeat a third; no other open move edits the file |\n"
ORDER_NEW = """| 30 | #432 | coincident barriers at zero tolerance: #432 | 1 | — | likely | one function and its tests; kept apart from batch 31, which shares no file with it and waits for an answer |
| 31 | #428 | the cluster check's confluence step on a one-label watershed code: #428 | 1 | guard the step in fresh, or keep bcfishpass's rule and say so | — | one clause of one statement, and every text that describes it; link's runs reach it |
"""

SINGLES = "### Singles, tracks and closures, 2026-12-29\n"
SECTIONS = """### 30. Coincident barriers at zero tolerance

- [ ] Carried by move 24, #432

**Touches:** `R/frs_barriers_minimal.R`, `man/frs_barriers_minimal.Rd`, `tests/testthat/test-frs_barriers_minimal.R`

#432: `frs_barriers_minimal()` accepts `tolerance = 0`, and there `FWA_Upstream()` counts a position as upstream of itself, so rows at one position are each deleted for the other. Run on 2027-01-01 on session temp tables with the function's own `DELETE`: two identical rows both go, and so do three; with a third barrier 400 m above two identical ones, all three go and nothing is left on that line. At 1 m and at 0.001 m the two stay, where the local code is the watershed code or under it. Settled here, as mechanism: at 0, rows at one position are not compared with each other, so all of them stay, and 0 is not refused. That is what the help says of coincident points at the default 1 m ("both are kept"). The issue's tie-break, which keeps one row and drops the others, is not taken: rows at one vertex can carry different gradient classes, and the one kept would rest on row order. The new test on position goes into the statement only where `tolerance` is 0. In every statement it would change an answer at 1 m: two rows at one position with two different local codes, neither of them the watershed code (`100.2` and `100.3` on `100`), are reduced to one today, and both would stay. So the statement for any tolerance above 0 keeps its text, and link, whose one call passes no tolerance, sends the statement it sends now. The help also says that a tolerance too small to move the measure it is added to (1e-12 at 1,000,000 m) acts as 0 inside the function, and that 0 is the value to pass. Not covered: on a line whose local code falls going upstream, or sorts below its watershed code, barriers at different positions can each delete the other at any tolerance, 1 m included. That is another defect, which this sweep files as an issue of its own. The NEWS line is left to `/gh-pr-merge`. Done when: a live test at 0, with two identical rows, a third above them and, in a second case, one below them, keeps the two and drops the third in the first case, keeps only the lowest in the second, and its first case fails on today's statement; in a third case a barrier on a tributary at the same measure as the pair is dropped, and in a fourth two rows at one position on `100`, with local codes `100.2` and `100.3`, both stay (a tiny tolerance sent in place of 0 would pass the first three and not this one); a test pins the statement at 1, 5 and 0.001 as the text sent today; the help says what 0 does; and link's suite, run against a local fwapg, passes on the branch as on `main`. That shows little here: link's tests of the step that calls this function use a stand-in for it, and its live test of a run with no crossings step, which does send the real `DELETE`, checks nothing in the reduced table. So the pinned text is the proof. Members: #432.

### 31. The cluster check's confluence step on a one-label watershed code

- [ ] Carried by move 25, #428

**Touches:** `R/frs_cluster.R`, `R/frs_habitat.R`, `man/frs_cluster.Rd`, `man/frs_habitat_connect.Rd`, `tests/testthat/test-frs_cluster.R`, `tests/testthat/test-frs_connectivity_wsg.R`, `tests/testthat/test-sql_baseline_323.R`, `tests/testthat/helper-sql_baseline_323.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `data-raw/sql_baseline_323.R`, `data-raw/parameters_fresh.R`, `data-raw/fwa_upstream_checks_423.R`, `data-raw/logs/fwa_upstream_423/confluence.tsv`, `research/fwa_upstream_predicate.md`, `research/bcfishpass_known_habitat.md`, `research/README.md`

#428: where a cluster starts within `confluence_m` (10 m) of its line's mouth, the upstream check also tries the parent stream, and a watershed code of one label has none, so spawning on another river whose codes sort above counts as upstream. The issue's body is the plan's source: its table, how far the case reaches, and its tasks. Run again on 2027-01-01 on the statement `.frs_cluster_up_pred()` writes, as it is and with the issue's guard (`nlevel(cm.wscode_ltree) > 1`): a cluster on `100` at its mouth with spawning on `900.1` goes from TRUE to FALSE, and so does one whose spawning is on a placeholder code; spawning on `100.5` stays TRUE, from a cluster on `100` (its own tributary) and from one on `100.3` at its mouth (a tributary of the river it joins). The guard is one line in that function, which writes the upstream check for both directions, for rearing and for spawning clusters, and for known spawning. It changes frozen statements in `tests/testthat/fixtures/sql_baseline_323.rds`, so the plan records the baseline again in its own commit and shows that the added line is the only difference. `data-raw/fwa_upstream_checks_423.R` evaluates the same function and stops when a row differs from the value it expects, so three of its expected values change with the guard (the other river, the placeholder, and the row with no local code, from NULL to FALSE) and its `confluence` section is run again. The texts to correct are found by the issue's search when the guard is written, not taken from a list. link calls `frs_habitat_connect()`, which runs this check, and so does the knowledge package, so the plan compares link's suite, and one LFRA run on each of link's `default` and `bcfishpass` bundles, before and after. link's own description of `cluster_confluence_m` says the check "also considers the parent stream", so if the step is guarded the plan files an issue in link to correct it, and link takes the change when it moves its fresh pin. The NEWS line is left to `/gh-pr-merge`.

**Gate:** guard the step in fresh (recommended), or keep bcfishpass's rule as it is. Guarded, a cluster at the mouth of a line on a top-level river is no longer kept by spawning on another river, and fresh differs there from five of bcfishpass's queries; no stored flag was seen to change in the one build read, where only LFRA had such spawning. Kept, no code changes, and the help of `frs_cluster()` and the research file say the step can reach another river.

**Done when:** if guarded, each of the issue's tasks is done, the new test fails on today's statement in both directions, a second test shows that a cluster on `100.3` at its mouth is still kept upstream by spawning on `100.5`, which only the parent step finds, and the LFRA runs change no flag, or each changed flag is on a cluster at a mouth on a one-label code whose only spawning was on another river; if kept, the help and `research/fwa_upstream_predicate.md` say so and no longer call it open. Members: #428.

### Singles, tracks and closures, 2027-01-01

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393; speed (`track:speed`) keeps #65, #167 and #275; package boundaries (`track:package-boundaries`) keeps #288.

"""

# (what, anchor, replacement)
EDITS = [
    ("verified", HOW, VERIFIED + HOW),
    ("moves 24 and 25", LANES, ROWS + LANES),
    ("order", ORDER_29, ORDER_29 + ORDER_NEW),
    ("sections", SINGLES, SECTIONS + SINGLES),
]

for mark in ("] 24 | #432 |", "] 25 | #428 |", "### 30. ", "### 31. "):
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
