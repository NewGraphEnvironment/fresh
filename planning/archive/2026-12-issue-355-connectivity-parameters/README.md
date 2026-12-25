# Backlog move 10: connectivity step, parameter reads and the whole-group persist key (#355)

## Outcome

Seven issues, in two batches. The rules loader refuses a species whose connected spawn rules give different distances, or whose spawn rule names a target other than `rearing`, because the connectivity step reads one and applies it to all of the species' spawning (#352). A blank cluster direction takes its default (#349). `frs_habitat_species()` marks lake rearing by the L rule's polygons and area floor, through the text `frs_habitat_classify()` uses, which was the owner's choice (#330, #362). The overlay's help says which indicators count (#351). The connected spawning statement reads its rearing segments once (#384). A whole-group write that would leave rows with no parent segment is refused in the one place every such writer asks (#353). link's outputs do not change.

What the review taught: five rounds found nothing wrong in package behaviour. Nearly every finding was a sentence that dropped the condition its fact holds under, some of them written by the fixes themselves, and walking all 191 sentences of the diff is what closed it.

## Measurement

- **#384.** On five watershed groups for two species, with the lake gate on and off, `rearing_segs AS MATERIALIZED` was faster on every input and kept the same segments: on the input with the most rearing rows, 2.1 s to 1.1 s with the gate and 1.0 s to 0.05 s without. So the text changed.
- **The slow bucket insert noted in #355.** With one run on the same 127,396 segments it took at most 3.0 s, where 75 to 85 s had been seen with four runs side by side. It did not reproduce, its cause is not known, and no issue was filed.
- **#353.** Reproduced before the change: 9 of 9 rows with no parent, 18 of 18 after an append.
- **link, before and after.** Its suite: 107 files, 1,822 tests and 8,523 expectations on each side, no test different. Classify then connect on Chilliwack with link's own rules: 82,116 rows under one configuration and 68,430 under another, identical.
- **Mutation sweep.** Fourteen defects restored one at a time; each failed a new test.
- **A wrong turn.** link's suite first showed 18 failures against `main` and 23 against the branch. Another run of the suite was using the same fixed schema names on the same database; run alone, those files passed on both sides.

## Evidence

`data-raw/logs/connected_waterbody_384/`, written by `data-raw/connected_waterbody_384.R`. What the key is and which writes are refused: `research/id_segment_identity.md`.

Closed by: the pull request for branch 355-backlog-move-10-connectivity-step-parame
