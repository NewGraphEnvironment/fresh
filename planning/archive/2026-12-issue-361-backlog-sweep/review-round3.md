# Code-check round 3: #361 backlog sweep (branch diff against origin/main, HEAD 78ed511f)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness". The other 24 headings outside Mechanisms were not read: none names a tool, shape or pattern a prose-only planning diff uses.
- code-check-r.md: no heading read (136 unread): the diff has no R code, roxygen, tests or data-raw.
- code-check-shell.md: no heading read (77 unread): the diff executes no shell; the resume block in `progress.md` is a past session's instructions.
- code-check-spatial.md: no heading read (101 unread): no spatial code.

## The mechanism behind round 2's finding

A quantifier (or a member list under one) written over a set wider than the one that was checked: "every open issue is placed by an open batch" was checked over the 19 batch members and written over all 37. code-check.md, "A guard's scope, escape hatches, and remedies" (the compression paragraph: a sentence that gained a quantifier is unsupported until its source is checked) and "The probe is broken before the world is" (widening adds a quantifier over a population nobody enumerated). It reaches every sentence below that names a population. Each was checked against its population, not sampled.

## Every quantified or counted sentence the diff wrote, with its verdict

Sources: repo at HEAD (R/ identical to e3186ad; `origin/main` has not moved since e3186ad, fetched this round), `gh issue view` on fresh, link `main` via `gh api`, fwapg issue search, and `backlog_moves.sh` (`list`, `lanes`, `next`, `unplaced`) on HEAD and on a detached worktree of e3186ad (removed after).

### planning/backlog.md (added lines)

| sentence | verdict | evidence |
|---|---|---|
| Verified: "against 37 open issues" | holds (frozen set) | frozen set in findings.md has 37 entries; live open list today is 39 = those 37 + #362, #365 (accepted) |
| "every open issue this file did not place (`unplaced`: #353)" | holds | `unplaced` on e3186ad's file over the frozen set prints #353 and #361 (the sweep's own, exempt) |
| "origin/main at e3186ad (v0.60.0)" | holds | `git show e3186ad:DESCRIPTION` reads 0.60.0 |
| "the fwapg issues move 13 and the #265 single wait on ... (both still open)" | holds | fwapg#60 (lut fallback predicate) and fwapg#36 (default downstream walk) both open |
| Moves row 10 "11, 15 ... (5 issues)", waits on 5, 9 | holds | Order rows 11 (4) + 15 (1); `list` parses the row |
| Order row 15 issues = 1 | holds | #353 only |
| Order row 15 "move 5's second PR rewrites the same insert and key first, and this move waits on it" | holds | #322 body "Two pull requests", second: route measures on habitat and near_river rows, unique key on the extent; move 10 waits on 5, and move 5 stayed open after its first PR (#360) merged, so it ticks at the second |
| "writes every row with a NULL parent" | holds | `R/frs_habitat_classify.R:499-514` adds `linear_feature_id` only when `tgt$lfid`; #353 measured 9 of 9 NULL |
| "returns `watershed_group_code` for a whole-group job before it compares" | holds | `R/utils.R:1371-1387` returns before the one-sided check at 1390-1401 |
| "a later custom-AOI run ... is refused by the NULL-key guard" | holds | round 1's row (default `overwrite`; a source lacking the column meets the chooser's one-sided refusal instead, still refused) |
| "the unique key move 5 adds does not constrain a row holding a NULL" | holds | plain `CREATE UNIQUE INDEX` (`R/utils.R:1625`); #353 body says the same |
| "The chooser has four callers: habitat target, near_river guard, delete statement, `to_streams`' persist" | holds | `grep` in R/: call sites `utils.R:176` (`.frs_habitat_target()`), `frs_near_river.R:373`, `utils.R:1977` (`.frs_persist_delete_sql()`), `utils.R:2049` (`.frs_persist_streams()`), no other |
| "`frs_habitat()`'s working table always carries the column" | holds | `.frs_add_id_segment()` (`R/utils.R:719`) sets `id_segment = linear_feature_id` unconditionally, so segmentation cannot build a working table without it |
| "The `near_river` writer already refuses a one-sided `linear_feature_id` for every job" | holds | `.frs_near_river_check_shape()` (`R/frs_near_river.R:448-468`) has no `wsg_code` branch; a missing `<to>_near_river` returns early and is created without the column, which the sentence's "or with a `near_river` table that lacks the column too" covers |
| "a classify meets #353 only with no `near_river` walk, or with a `near_river` table that lacks the column too" | holds | the shape check passes only when both sides agree or the target is absent |
| "Found while move 5 was built and named there" | holds | #353 body: "Found during move 5 ... (#322); not fixed there"; PR #360 body: "Filed: #353" |
| "link calls `frs_habitat_classify()` with no `wsg_code`, so it never reaches the whole-group branch and neither option changes a link run" | holds | link `R/lnk_pipeline_classify.R:119-128` passes no `wsg_code`; link's R/ calls no `fresh::frs_habitat(` (only a roxygen example in `lnk_barrier_overrides.R`), no `frs_near_river`; its `getFromNamespace()` internals (`.frs_run_connectivity`, `.frs_near_river_specs`, `.frs_habitat_models`, `.frs_sql_num`) reach no chooser |
| Touches: seven files; option 2 "changes `research/id_segment_identity.md`'s sentence that one table carrying the column while the other does not is an error" | holds | all seven exist; the sentence is at `research/id_segment_identity.md:141-142` |

### #355 (added opening clause and Batch 15 section)

| sentence | verdict | evidence |
|---|---|---|
| opening: "a whole-group classify from a table without linear_feature_id writes rows with no parent segment" | loose, not acted on | omits "into a target that has the column"; on a network with no `linear_feature_id` at all, rows without one are the design. The Batch 15 section directly below states the condition, and the gate is read from there |
| "#353, found while move 5 was built and named there" | holds | as above |
| "The chooser also serves the `to_streams` writer, which has the same hole; the `near_river` writer already refuses" | holds | as above |
| "Move 5's second PR rewrites the same insert and key first" | holds | as above |
| "link calls classify with no `wsg_code`, so neither option changes a link run" | holds | as above |
| members table: one row, #353, title verbatim | holds | live title matches |

### planning/active/task_plan.md

| sentence | verdict | evidence |
|---|---|---|
| frame: "places every open issue in a move again" | loose, not acted on | copied verbatim from #361's body; singles and tracks are placed outside moves. It is the issue's own goal line, not a measurement |
| "Sweep: 0 moves, 1 batches, 0 closures, 37/37 placed" | holds by the skill's count | 36 placed by the file; #361 exempt (`SWEEP_ISSUE=361`); see the #361 row below |
| "Its body says it was found while move 5 was built and not fixed there" | holds | #353 body line 21 |
| "The backlog header sends an issue split from a move to some other move" | holds | backlog.md header, third paragraph |
| "Move 10 already waits on move 5 and already edits `R/utils.R` and `R/frs_habitat_classify.R`" | holds | Moves row 10 waits on 5, 9; batch 11 Touches lists both |
| "One issue fits an open move by its files, and the header adds a move only when none fits" | holds, misattributed | the rule is the skill's (`/backlog-sweep` SKILL.md: "adds a move only when no open one fits"), not `planning/backlog.md`'s header. A reader looking for it there will not find it; nothing depends on where it lives |
| "#353 is multi-file code with a design choice, which is the rubric's `opus` clause" | holds | skill rubric: "`opus`: the default: multi-file code with real design choices" |
| "members_check.sh reads (probed: it lists #353 15)" | holds | round 2 re-ran it on the live body |
| "None. Nothing in the frozen set is done, superseded or of no consequence" | holds as a judgement; all 37 still open today | live open list |
| "The two singles still waiting on the owner's word ... #105 and #246" | holds | Singles: #105 and #246 wait on the owner; #265 on fwapg, #44 long-term, #41 on spyda |
| "No new move. One fold" | holds | Moves table gains no row |
| batch 11 "#352, #349, #330, #351, unchanged" | holds | Order row 11 and #355's members table unchanged |
| "Two consequences" | holds | the two named |
| "it has four callers", "The `near_river` writer already refuses ... for every job" | holds | as above |
| "Every other move is unchanged" | holds | `git diff origin/main...HEAD -- planning/backlog.md` changes only row 10 in Moves |
| "Moves 8, 10 and 12 wait on it" (move 5) | holds, complete | of open moves 8-13 only 8, 10, 12 list 5 in `waits on` |
| "Move 9 ... waits on nothing ... lane (C)"; "Move 11 ... waits on nothing ... lane (B)" | holds | rows 9 and 11 |
| "`lanes` over the draft prints one `LANES-NEW` line, `CLASH 5 10`"; "no row's `waits on` changes"; "No older Touches line is narrowed" | holds | `lanes` on e3186ad vs HEAD differs on that one line only (gains `research/id_segment_identity.md`); no existing Touches line edited |
| "None: `research_check.sh` flagged no file" | holds (re-run this round) | every file reports OK |
| "#355 ... nothing else in the body changes" | holds | round 2's `userContentEdits` diff: the opening clause and the appended section only |
| "All 37 of the frozen set are placed" with "#361, on the `**Verified:**` line" | loose, not acted on | by the backlog header a `**Verified:**` mention is provenance, and `unplaced` at HEAD still prints #361; it passes the coverage check as the exempt sweep issue, not as placed. The PR closes #361, so nothing reads it as open work |
| "19 in batches" + list | holds | 1+2+2+4+5+2+2+1 = 19, each in an open batch section |
| "5 singles: #105, #246, #265, #44, #41" | holds | `## Singles` lists exactly those |
| "5 on tracks: speed carries #65, #167, #199 and #275; package boundaries carries #288" | holds | backlog.md Tracks line |
| "7 move umbrellas: #322, #325, #354 ... #358" | holds | the 7 open moves 5, 8-13 |
| 19 + 5 + 5 + 7 + 1 = 37 | holds | set-equal to the frozen set (round 2) |
| "None was closed or transferred" | holds | all 37 open in today's live list |
| "#304 is also named in ticked batch 7, but open batch 14 is what places it" | holds | Order rows 7 and 14 |
| Phase 1-3 boxes and Validation boxes ticked | holds | round 2's row against git log; "Every open move ticks cleanly on a copy" re-checked by round 2 for 5, 8, 9, 10, 11, 12, 13 |

### planning/active/findings.md

| sentence | verdict | evidence |
|---|---|---|
| "Open issues: 37, the same set on the first list and on the re-list" | holds | frozen set = live list minus #362, #365, both created after #361 |
| "`unplaced`: #353, plus this sweep's own issue #361" | holds | re-run on e3186ad |
| "`research_check.sh`: no file flagged" | holds | re-run |
| callers at `R/utils.R:176`, `R/frs_near_river.R:373`, `R/utils.R:1977`, `R/utils.R:2049`; `.frs_near_river_check_shape()` "for every job" | holds | as above |
| "Move 5 (#322) is two PRs. The first merged (PR #360, which closed #218). The second is outstanding and carries #300, and #322's claim is still held" | holds | PR #360 merged 2026-12-04T05:05:30Z closing [218]; #300 open; #322 labelled `in-flight` |
| link: `lnk_pipeline_classify.R:119`, no `wsg_code`; streams carry `linear_feature_id`; "no open issue or PR on `linear_feature_id` and the classify writer beyond its column-name work, which waits on #44" | holds | link's open hits for `linear_feature_id`: link#133 (waits on fresh#44) and link#332 (an export geometry join, not the writer); no open PR |
| fwapg: both waits still open | holds | fwapg#60, fwapg#36 |
| "`lanes` over the draft: one `LANES-NEW` line ... Moves 5 and 10 already clash, and move 10 already waits on move 5" | holds | as above |
| Frozen set: 37 lines | holds | counted |
| Backlog edits diff | holds | round 2: byte-identical to the applied diff |

### planning/active/progress.md

| sentence | verdict | evidence |
|---|---|---|
| "nothing moved on `origin/main` since the park (e3186ad)" | holds, still true | `git log e3186ad..origin/main` empty after fetch |
| "#361 holds no gate answers and the plan no open decisions" | holds | #361 body has no "Answered at the plan gate" subsection; task_plan.md has no "## Open decisions" |
| "Frozen set (37)" | holds | |
| "no `GO-CLOSED`, no `GO-MERGED`; two `GO-NEW` ... #362 ... #365" | holds | both titles match the live issues; no other open issue outside the frozen set |
| "Coverage: all 37 placed (#361 exempt)" | holds as written | the parenthetical states the exemption |
| "Tick check: every open move ticks on a copy" | holds | round 2 |
| "the one `LANES-NEW` is `CLASH 5 10`" | holds | |
| "Model read: every open move names a rubric word" | holds | `list`: opus or "fable then opus" on every open row |
| Phase 2: "prints `#353	15` beside batch 11's four" | holds | round 2 |
| Phase 3: "no row waits on a PR"; "committed as 1f62de07" | holds | no `**waiting** on PR` in the Moves table; 1f62de07 carries `planning/backlog.md` |

### planning/active/review-plan.md

| sentence | verdict | evidence |
|---|---|---|
| "Blockers raised: 0", "Owner forks: 0" | holds | none of the 11 items is a blocker or an owner fork |
| item 1: "the insert at line 513"; `man/frs_habitat_classify.Rd`'s `overwrite` paragraph; "`lanes` re-run: the only change is the existing `CLASH 5 10` line gaining the research file" | holds | line 513 is the conditional `linear_feature_id` column; the Rd has the `overwrite` item at line 87; lanes as above |
| item 2: "four callers, not two" | holds | |
| item 3: near_river refuses "for every job" | holds | |
| item 4: link passes no `wsg_code` | holds | |
| item 10: "#304 is also in ticked batch 7"; "the closed #218 still counted in batch 2's rows" | holds | (accepted) |
| item 11: "move 13 and the #265 single" | holds | the Verified line now reads so |

### Outside the named files

`review-round2.md`'s row "all 30 rows (headers, separators, 13 Moves rows, 15 Order rows)": the 30 are 2 headers + 13 + 15; the separator lines start `|---` and the `^| ` count does not include them. The word "separators" is wrong, the count and the verdict are right; nothing reads it.

## Clean

No issues found. Every quantified or counted sentence the diff wrote holds against the repo, the live issues, link and fwapg. Three are loose: #361's frame line, #355's opening clause, and "All 37 ... placed" listing #361. A fourth names the wrong source: "the header adds a move only when none fits" is the skill's rule. None would lead a later reader to a wrong action: each is either the issue's own goal text, qualified by the section directly beneath it, or about #361, which this PR closes.

index, diff and changed files read from file
