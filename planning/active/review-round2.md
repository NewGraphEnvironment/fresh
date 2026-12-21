# Code-check round 2: backlog sweep (#385), branch diff `origin/main...HEAD`

## Checklist read

- code-check-infra.md: in full (no section applies: the diff holds no IaC, compose, cloud-init or SQL).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. 0 other headings read: the diff holds no code and no security, spreadsheet or PDF material.
- code-check-shell.md: 3 headings read ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages"), for the Resume block's commands and the open-issue list fed to `unplaced`; all other headings not read (no shell code in the diff).
- code-check-r.md: 0 headings read (no R in the diff); all not read.
- code-check-spatial.md: 0 headings read (no spatial code); all not read.
- index, diff and changed files read from file.

## What was checked

- Parser, read-only verbs on the checkout's `planning/backlog.md`: `list`, `free`, `next`, `lanes` and `prwaits` all rc 0, no `REFUSE`, `WARN` or `UNKNOWN`. `free` prints moves 5, 8, 12 and 14; `lanes` prints `ordered 10 waits on 5` for 5-10 and `UNORDERED` or `FREE` for every other pair. `unplaced` over the 28 issues open now (paginated read) prints only #385. A copy with #352 dropped from batch 11's `## Order` row still placed it, so the new `Members add #384.` sentence does not unplace batch 11's older members.
- The live bodies of #355, #357 and #370 equal the three drafts (trailing whitespace aside). Every member title in the three tables equals the live issue title. Each body's Touches line equals its batch's line in the file; each body's waits sentence agrees with `lanes` (12 shares only `CLAUDE.md` with 5, 8, 10, 14; 14 shares files with 5, 8, 10, 12; 8, 12, 14 do not wait on 10). #325's and #322's live bodies state no waits, so nothing contradicts the file. #358 is unchanged.
- Claims against GitHub and the tree: PR #383 merged 2026-12-20T15:39:15Z closing #382 (closed 15:39:16Z); #382 sits only under `## Closed and transferred`. link#573 is closed as completed (2026-12-11T15:02:37Z), and link's `R/lnk_pipeline_classify.R` passes `range_mode = .lnk_range_mode(cfg)` to `fresh::frs_habitat_overlay()`. fwapg#60 and fwapg#36 are open. No open fresh PR. On HEAD (which holds PR #383), `.frs_connected_waterbody()` builds one `rearing_spawn_ctes` string for both `lake_adjacent` settings, `rearing_segs` is used once inside `spawn_upstream`'s `EXISTS`, and only `valid_clusters` is `MATERIALIZED`, as the #384 text says.
- Public text: no host, tunnel, port, env file, private repo or client name added (the `newgraph` hits are fwapg's public branch name and an existing public issue title).

## Findings

- **[severity: fragile]** planning/backlog.md:158 (batch 11 prose), planning/active/umbrella_355.md:21, and #355's live body — this is the sentence round 1 rewrote. It now reads "link's overlay call has passed fresh's range rules since link#573 closed (...), so a wider #351 test changes the overlay rows a link run gets". The first half is true, but the "so" does not follow, and the conclusion is stated as a measured fact when nothing measured it. #351 is about `.frs_truthy_sql()` (`R/utils.R`), the indicator test `frs_habitat_overlay()` applies to the `spawning`/`rearing` columns in every mode. `range_mode` only chooses how a bridge segment is matched to a range (`R/frs_habitat_overlay.R:370`), so whether link passes range rules has no bearing on whether #351's change reaches link. Whether a wider test changes link's rows depends on the values link writes. link loads `user_habitat_classification` with `utils::read.csv()`'s default type conversion and writes it with `dbWriteTable()`, or creates the empty stub with `spawning integer, rearing integer` (`R/lnk_pipeline_prepare.R`, `R/lnk_load_overrides.R`). Integer or logical indicators cast to `'1'`/`'true'` with no padding, so `btrim(..., E' \t\r\n')` plus a numeric comparison would count exactly the rows the present test counts. Only character columns holding padded or `1.0` values would change. So the sentence tells move 10's gate that option 2 changes link's output "because of" range rules, when for link's integer columns it probably changes nothing. That steers the gate on a wrong premise. The sentence should say what link's call reaches (the indicator test, through the overlay and `frs_habitat_connect()`'s known-habitat trigger, whatever its `range_mode`). It should leave the row change to the before/after of link's suite that the gate already names, not assert it. The wording came from round 1's own description ("a wider test now changes the overlay rows a production link run already gets"), which was adopted without being executed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, not flagged

- backlog.md:45 says "Moves 8, 12 and 14 wait on none", while move 8's `waits on` cell is `1, 3`. Both are ticked, so the sentence means no open move. The parser reads the cell, not the prose, and `free` is correct.
- Batch 11's prose still opens "Five defects" with six members. #384 is not a defect (its text says not changing the statement is a valid outcome), and it is placed by both `## Order` row 11 and `Members add #384.`.
- The plan files' present-tense "PR #383 is open" wording is history, as briefed; neither backlog.md nor any live umbrella body carries it.

planning/active/review-round2.md
