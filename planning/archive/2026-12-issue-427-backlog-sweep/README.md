## Outcome

Backlog sweep of 2026-12-30, run as planned work. All 15 open issues of its frozen set are placed; one had no place before it. Move 23 (#423, the record of the upstream function re-verified) is new and free to start. Move 22 (#420) still waits on NewGraphEnvironment/link#687, now written in the form the backlog tools read, and its batch says what merged with PR #426 and what is left. Move 13 and the #265 single were read and still wait. No issue was closed. #428 was filed, and is left for the next pass to place: at the mouth of a line on a one-label watershed code, `frs_cluster()` can count spawning on another river as upstream.

The review was four rounds, the last an enumeration of 106 sentences and 25 places in the repo. No round found a fault in `planning/backlog.md`. Rounds 2 and 3 found two each in the body of #428, and one of round 3's was inside round 2's fix. The cause was one: the step the issue is about was searched for by its text, so what limits it (bcfishpass reads one watershed group, and has no such step for sockeye) and what describes it in other words were missed. An issue that proposes to change a rule needs a search for what states the rule, and a list of places in it is better written as that search.

`backlog_edits.py`, run on the file as it stood at cc35d9ee, gives this pass's `planning/backlog.md`.

## Measurement

Read on a local fwapg on 2026-12-29 and again on 2026-12-30, on segments whose watershed code has one label and which start less than 10 m above their line's mouth:

| what | count |
|---|---:|
| segments | 3,754 |
| watershed groups they lie in | 35 |
| of the segments, connectors (edge type 1450) | 3,456 |
| of the segments, on their river's main line | 3 |
| groups that also hold a river whose code sorts above, `999` left out | 7 |

The research file on `FWA_Upstream()` said this case is met in made-up data only; move 23 corrects it. In a stored build of link's default run, 19 such rearing segments in Lower Fraser had spawning on a river sorting above, for each of four species, and the ordinary check already found at least 233 spawning segments above each, so no stored flag was seen to rest on the step.

Closed by: the pull request for branch 427-backlog-sweep-2026-12-30
