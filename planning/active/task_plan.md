# Task: Backlog sweep 2026-12-13 (#373)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work: the plan session ran the sweep's steps 0 to 4 and parks the report below as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issue, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 1 batches, 0 closures, 28/28 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and its plan goes to the owner, whose yes is the go. The mechanism choices below were made by the plan (mechanism is decided, not asked) and are part of what the owner's yes covers.

- **#372 is its own move (15), not folded into an open move.** No open move touches its files (the vignette data scripts and their shared helpers, two bundles, two vignettes); the shared-setup case for move 12 (a scratch fwapg built with `--bcfishobs`) is too thin to put #372 behind moves 5, 8 and 10, and #372's script reads fish observations from `LAYERS_PG*` where the local database lacks them anyway.
- **Move 15 is `**waiting** on PR #348`.** #372 rebuilds on the rules PR #348 brings, and PR #348 is still open (read 2026-12-13, last pushed 2026-12-13T02:28Z). The cell is the one form `backlog_moves.sh unwait` opens, which `/gh-pr-merge` step 9c runs when it merges PR #348.
- **#372 stays out of PR #348.** PR #348's body already hands the rebuild to #372, and the rules-sync workflow rebuilds that branch from `main` at each weekly run while the rules differ, so a commit added there is lost.
- **Model `sonnet`:** a rerun of existing data scripts and a prose re-read, the vignettes' counts inline values from the bundle; the one choice it holds (where the 10 km spawning check looks, below) is named in the batch with both options.
- **`NEWS.md` stays off batch 17's Touches**, as it stayed off batch 12's: `/gh-pr-merge` writes the NEWS line, and listing it would make move 15 wait on moves 10 and 14.
- **Drift from moves 5, 8 and 10 is accepted**, as batch 12 accepted it: a later move can move these vignette numbers again, and the next rebuild picks that up.
- **No closure proposed.** Since the 2026-12-05 pass's merge (`fd2eeab`), `main` gained only the 2026-12-11 pass, a README re-render and two CLAUDE.md syncs, so no open issue's premise moved.
- **Batch 11 gains one sentence** (an existing section; the Plan review found it): PR #348's rules make its sentence on what `frs_habitat()`'s lake rearing is, and its km figures, describe the rules before them, so move 10's plan reads #330 and #362 against the merged rules.

## The report

### Proposed closures

None.

### The moves and their batches

One new move. Every existing row keeps its state, lane, waits-on and model; one existing section, batch 11, gains a sentence (below).

**Move 15, umbrella to be filed, batch 17: vignette bundles on the synced habitat rules** (1 issue: #372). State `**waiting** on PR #348`, lane B, waits on —, model `sonnet` ("well-specified work with tests in place"). `## Order` row: gate `—`, headless `likely`, why here: one rerun of the two vignette data scripts on the rules PR #348 brings, checked by one re-knit.

- **Members:** #372, Rebuild the fwa-network-query and subbasin-query bundles on the synced habitat rules.
- **Why here:** the two bundles (`inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`) were built on the rules fresh bundled up to 0.60.1; PR #348 brings link's rules (coho's lake and wetland rules lose their area floor and keep their flag only where coho spawning lies within 10 km; the 1050 / 1150 rule takes the gradient and width thresholds) and adds a sentence to each vignette saying its bundle predates them. Both scripts load the source tree and call `frs_habitat()` through `data-raw/vignette_shared.R` with no rules file of their own, so a rerun on `main` after the merge is the rebuild. Every count the two vignettes print is an inline value read from the bundle, so the re-read is the prose around them (the rearing count can grow: coho's L rule still feeds `rearing` with no floor) and the sentence about the rules.
- **A choice for the move's plan, not a gate:** the 10 km spawning check reads spawning only inside the job's streams, and the vignette job is limited to the area's segments, so a lake whose connecting spawning lies outside the area loses `lake_rearing`. Either each vignette says so, or `vignette_habitat_run()` classifies a wider network and keeps the area's rows.
- **Gate:** none. The build needs the local fwapg and the second database named by `LAYERS_PG*` (road layers, fish observations) reachable.
- **Touches:** `data-raw/vignette_shared.R`, `data-raw/vignette_fwa_network_query.R`, `data-raw/vignette_subbasin_query.R`, `inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`, `vignettes/fwa-network-query.Rmd`, `vignettes/subbasin-query.Rmd` (the three scripts dropped by the move's plan where it edits none of them).
- **In flight elsewhere:** the rules-sync workflow rebuilds PR #348's branch from `main` plus link's file at each Thursday 12:00 UTC run while the rules differ (next: 2026-12-17, 5:00 AM Vancouver time), and rewrites its body. The branch's hand commit (`253117a`: the habitat-pipeline fix that keeps that vignette from stopping, the two vignette sentences, the test updates) and the PR body's hand edits go at that run unless PR #348 merges first. link has no open issue or pull request changing the rules today (searched `parameters_habitat_rules` and `rules.yaml` in link's open issues and PRs).

**Batch 11 (move 10, #355), one sentence added** at the end of its paragraph: "In flight here: the open PR #348 brings link's rules, under which coho's L rule has no area floor and keeps `lake_rearing` only where coho spawning lies within 10 km (read on its branch 2026-12-13); once it merges, this section's sentence on what `frs_habitat()`'s lake rearing is, and its 13.3 km and 37.4 km figures, describe the rules before it, so the plan reads #330 and #362 against the merged rules."

### Ranked top three

1. **Move 5 (#322)**, id_segment identity at assignment: in flight now (claimed), and moves 8, 10, 12 and 14 wait on it.
2. **Move 10 (#355)**, connectivity step and parameter reads, whole-group persist key: five defects in what the connectivity step and the habitat readers take from their inputs, three in code link calls.
3. **Move 15 (new)**, vignette bundles on the synced rules: opens when PR #348 merges, runs in its own lane beside lane A, and makes two published vignettes show what `frs_habitat()` gives today.

Recurrence rule: no open issue names a failure that has happened again since it was filed.

### The lanes the pass makes

No `LANES-NEW` line: move 15 is `FREE` against every open move (5, 8, 10, 12, 13, 14), no existing row's `waits on` changes, and no older batch's Touches line is narrowed (`backlog_moves.sh lanes` over the draft with the review folded in, 2026-12-13).

### The umbrella, as step 7 files it

**Title:** Backlog move 15: vignette bundles on the synced habitat rules

**Body:**

> **If we do it:** the `fwa-network-query` and `subbasin-query` vignettes show the coho habitat `frs_habitat()` gives on the rules fresh bundles now. **If we never do:** both keep showing what the rules fresh bundled up to 0.60.1 gave.
>
> This is move 15 of `planning/backlog.md` (#373). It waits on PR #348 and opens when that PR merges; start it then with `/planning-init <this issue>`.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 15, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.
>
> ## Batch 17: vignette bundles on the synced habitat rules
>
> **Why here:** one rerun of the vignette data scripts on the rules PR #348 brings, checked by one re-knit. Both scripts load the source tree and call `frs_habitat()` through `data-raw/vignette_shared.R` with no rules file of their own, and every count the two vignettes print is an inline value read from its bundle.
>
> **Touches:** `data-raw/vignette_shared.R`, `data-raw/vignette_fwa_network_query.R`, `data-raw/vignette_subbasin_query.R`, `inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`, `vignettes/fwa-network-query.Rmd`, `vignettes/subbasin-query.Rmd` (a script the plan edits none of drops off).
>
> **Decided at the gate:** nothing for the owner. The plan chooses how the vignettes meet the 10 km spawning check, which reads spawning only inside the job's streams: say in each vignette that a lake whose connecting spawning lies outside the area loses `lake_rearing`, or classify a wider network and keep the area's rows. The build needs the local fwapg and the second database named by `LAYERS_PG*` reachable. Output from before moves 5, 8 and 10 is accepted. The NEWS line is left to `/gh-pr-merge`.
>
> **Done when:** both bundles are rebuilt on the rules `main` carries once PR #348 has merged, a second run of each script leaves git clean, both vignettes knit and say their bundles are classified on the rules fresh bundles, with no version qualifier, and the prose around each count reads true against the new bundle.
>
> | issue | title |
> |---|---|
> | #372 | Rebuild the fwa-network-query and subbasin-query bundles on the synced habitat rules |

Where PR #348 has merged before Phase 3 files this, the second paragraph reads instead: "This is move 15 of `planning/backlog.md` (#373); start it with `/planning-init <this issue>`."

### Research issues

None: `research_check.sh` flagged no file.

### The placed count

28 frozen open issues, all placed: 6 move umbrellas (#322, #325, #355, #357, #358, #370), 15 batched (#85, #257, #300, #304, #330, #334, #335, #336, #349, #351, #352, #353, #362, #365, #372), 2 singles (#41, #265), 4 on tracks (#65, #167, #275 speed; #288 package boundaries), and this sweep's own issue (#373), named on its `**Verified:**` line. None closed, none transferred. None was left open in a ticked batch.

public repo: the file and the umbrella body will be scanned before writing.

## Phase 1: Set up the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty

## Phase 2: Write the pass (sweep steps 5 and 6)

- [ ] Step 5's re-list against the frozen set; apply each `GO-CLOSED` and `GO-NEW` as the step says, and read PR #348's `merged_at` directly (step 5's `GO-MERGED` reads `main`'s file here, which has no move 15)
- [ ] Write `planning/backlog.md` from `findings.md`'s `## Draft additions`, verbatim but for any `GO-` change
- [ ] Step 5's coverage check with `SWEEP_ISSUE=373`
- [ ] Draft the umbrella body above to `$GD/umbrella_15.md` after the go stamp (its second paragraph as above where PR #348 has merged); step 6 with `UMBRELLAS=1`, then the scan over `planning/backlog.md` and the draft

## Phase 3: File the umbrella (sweep step 7)

- [ ] File the umbrella with the title and body above (`--body-file`), and put its number in place of `#9015` in the Moves row, the `## Order` row and batch 17's carry line
- [ ] Step 7's tick check on a copy, then `lanes` over the file (expect move 15 `FREE` against every open move), then the model check
- [ ] No closure to comment on

## Phase 4: Commit the pass (sweep step 8, on this branch)

- [ ] Step 8's `prwaits` / `unwait` over the file (opens move 15 if PR #348 merged meanwhile), then commit `planning/backlog.md` on this branch, never `main`

## Phase 5: Review

- [ ] `/code-check` after the last edit to `planning/backlog.md`

## Phase 6: Pull request

- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #373` outside any code span and the line: before merging, if PR #348 has merged since Phase 4, run `backlog_moves.sh unwait https://github.com/NewGraphEnvironment/fresh/pull/348 planning/backlog.md` on this branch and commit it (`/gh-pr-merge` step 9c opens a row only on `main`'s file, and only for the PR it merges)

## Validation

- [ ] Tests pass (nothing under `R/` or `tests/` changes; the coverage, tick, lanes and model checks above are this pass's tests)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the coverage check places every frozen issue but #373; the tick check ticks every open move cleanly on a copy; `lanes` prints move 15 `FREE` against every open move; the public scan is clean; `backlog_moves.sh next` names the next move after the commit.
