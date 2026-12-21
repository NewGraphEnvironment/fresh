# Code-check round 1: backlog sweep (#385), branch diff `origin/main...HEAD`

## Checklist read

- code-check-infra.md: in full (no section applies: the diff holds no IaC, compose, cloud-init or SQL).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. 0 other headings read: the diff holds no code and no security, spreadsheet or PDF material.
- code-check-shell.md: 3 headings read ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages"), because of the commands in progress.md's Resume block and the open-issue list fed to `unplaced`; all other headings not read (no shell code in the diff).
- code-check-r.md: 0 headings read (no R in the diff); all not read.
- code-check-spatial.md: 0 headings read (no spatial code); all not read.
- index, diff and changed files read from file.

## What was checked

- Parser, read-only verbs on the checkout's `planning/backlog.md`: `list`, `free`, `lanes`, `next` and `prwaits` all rc 0, no `REFUSE`, no `WARN`, no `UNKNOWN`. `free` prints moves 5, 8, 12 and 14. `lanes` prints `ordered 10 waits on 5` for the 5-10 pair, and every other pair is `UNORDERED` or `FREE`. `unplaced` over the 28 issues open now prints only #385 (the sweep's own issue, exempt). #382 is closed (2026-12-20T15:39:16Z) and sits only in `## Closed and transferred`.
- Counts: move 10's `(7 issues)` is batch 11's 6 plus batch 15's 1. The Order row for batch 11 says 6. task_plan's placed count adds up to 29.
- The live bodies of #355, #357 and #370 equal `umbrella_355.md`, `umbrella_357.md` and `umbrella_370.md`. A word diff against each body's previous revision (GraphQL `userContentEdits`) shows only the planned edits.
- Claims checked against GitHub and the tree, all true: 56b8f9b7 is v0.61.2 and origin/main is v0.61.3. PR #383 merged 2026-12-20T15:39:15Z. #322 got its `in-flight` label 2026-12-03 with a comment naming `322-backlog-move-5-id-segment-identity-at-as`, PR #360's head branch, which origin no longer has. PR #360 edited `R/frs_cluster.R`, `R/frs_habitat.R` and `R/frs_order_child.R`. fwapg#60 and fwapg#36 are both open. #384's statement uses `.frs_key_match()` (so "the habitat joins #384 times" holds), and both `lake_adjacent` settings share `rearing_spawn_ctes`. The link searches for `getFromNamespace` and `fresh internals` find nothing open. The fwapg `indexpoint` search finds fwapg#41 open.
- Waits that were dropped: lanes confirms that moves 12 and 14 share files with 5, 8 and 10 and nothing else, as the new text says. The #325 umbrella body states no waits, so it does not conflict with the file.

## Findings

- **[severity: fragile]** planning/backlog.md:158 (batch 11 prose) and planning/active/umbrella_355.md:21, which is the live body of #355 — both still say link has open work opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`), so a wider #351 test "would change rows under it". The search returns 0 today. That work was link#573, closed 2026-12-11 together with link's move umbrella #584. The sweep measured this itself: findings.md:36 says the note "now finds nothing open". Even so, this pass rewrote the same paragraph in both places (its `Waits on` sentence) and left the stale claim in. It matters for move 10's #351 gate. The text frames a wider whitespace test as disturbing someone's work in flight, but link's opt-in has shipped. So a wider test now changes the overlay rows a production link run already gets. That is a direct link-output change for the gate to weigh, not a coordination note. As written, the live umbrella and the backlog state something false about GitHub that the plan's own measurement contradicts.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:84 (batch 2 Touches) against the live body of #322 (move 5's umbrella) — this pass adds `R/frs_habitat.R`, `R/frs_cluster.R` and `R/frs_order_child.R` to batch 2's Touches line in the file, but not to #322's body. That body's Touches line still names `data-raw/` whole and none of the three files. `/planning-init #322` plans from the umbrella body, while `lanes` reads the file, so the two disagree on what move 5 edits. The plan chose this on purpose (task_plan: "#322's body is left as it is while its claim stands; that plan derives the list again"), and a clash refuses nothing. So the cost is that the next planner of move 5 reads a body that omits three files the backlog now says it edits. Reported because the brief counts a backlog/umbrella disagreement as an issue. Declining it on the plan's stated reason is defensible; if declined, the final report should name the gap.
  - **Rule:** none

## Checked, not flagged

- `this Mac` / `the other Mac` appear in findings.md:34, progress.md:86, review-plan.md:17 and task_plan.md:41, and progress.md's Resume block names a home-relative checkout path. Neither is a host name, tunnel, port, env file or private repo, and seven earlier archives in this repo carry the same wording. Not flagged under the repo convention as briefed.
- findings.md:38 lists `R/frs_habitat_predicates.R` among the files that "call `.frs_key_match()`". Its only match there is a comment (line 182). This is plan-record prose, and no edit acted on it: the file was correctly left off batch 2's Touches.
- findings.md:36 says link has no open issue or pull request on `lake_adjacent`. A search today finds link#644 and link PR #652 (opened 2026-12-20T12:25Z, which pins fresh v0.61.3 and records timings for the statement #384 would change). The same bullet names that kokanee work, so this is record wording, not a placement error. The #384 build may want to know link#652 exists, but nothing in the backlog is false because of it.
- The three-dot/two-dot question in the Resume block's `git diff --name-only 56b8f9b… origin/main`: 56b8f9b is an ancestor of origin/main, so the tip diff answers "what moved on main since the park", which is what it means.
- The `backlog_edits.patch` puts #382 under `## Singles`, while the applied file puts it under `## Closed and transferred`. This is the plan's draft, superseded at step 5 as the plan foresaw (progress.md records it).

planning/active/review-round1.md
