# Progress — Backlog move 4: docs, naming and research re-verification (#321)

## Session 2026-12-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `321-backlog-move-4-docs-naming-and-research` off origin/main
- Scaffolded PWF baseline from issue #321 with the drafted phases
- Plan review ran before the baseline; 14 findings, all folded or decided (`review-plan.md`)
- Next: parked 2026-12-02; paste the block under ### Resume into a fresh session

### Resume

```
Continue fresh#321 from its parked PWF baseline. Repo ~/Projects/repo/fresh, branch `321-backlog-move-4-docs-naming-and-research`,
parked 2026-12-02 by `/planning-init fresh#321 park review`, branched from origin/main at cf5c8d5.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/fresh && git fetch -q origin
git worktree list | grep -F '[321-backlog-move-4-docs-naming-and-research]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-321 321-backlog-move-4-docs-naming-and-research and cd there
git checkout 321-backlog-move-4-docs-naming-and-research   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- README.md DESCRIPTION _pkgdown.yml NAMESPACE NEWS.md .Rbuildignore data-raw/pipeline_wsg.R data-raw/audit_persist_282.R   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- data-raw/audit_habitat_293.R data-raw/persist_audit_282.R data-raw/habitat_audit_293.R   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- data-raw/waterbody_key_polygons_check.R data-raw/channel_width_check.R data-raw/logs/waterbody_key_polygons_316/summary.csv   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- data-raw/logs/channel_width_317/summary.csv vignettes/references.bib vignettes/habitat-pipeline.Rmd   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- vignettes/fwa-network-query.Rmd vignettes/fwa-network-query.Rmd.orig vignettes/subbasin-query.Rmd   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- vignettes/subbasin-query.Rmd.orig research/fwa_waterbody_key_polygons.md research/fwapg_channel_width.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- research/id_segment_identity.md research/README.md R/utils.R R/frs_habitat_predicates.R   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-10-issue-237-wetland-floor-rear/README.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-10-issue-234-channel-width-every-segment/findings.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-11-issue-282-persist-delete-key/README.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-11-issue-282-persist-delete-key/findings.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-11-issue-293-habitat-partition-delete/findings.md   # plan files that moved on main since the park
git diff --name-only cf5c8d5f7e2b29e78ddcff813c67fe119eca3c85 origin/main -- planning/archive/2026-11-issue-293-habitat-partition-delete/task_plan.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/321 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 5, 2026-12-02
- Completed: NEWS entry; NAMESPACE and `frs_trace_downstream` checks (found and fixed the stale `frs_waterbody_clip()` pointer in subbasin-query); lintr, `document()`, `check_pkgdown()`; full test suite on the local fwapg (FAIL 0 / PASS 2950); `/code-check branch`, five rounds ending in an enumeration (rounds 3-5 each found a defect inside the previous round's fix: quantified claims written from a restatement rather than the producer). The unmeasured explanation of the stored-MODELLED gap, the per-pair lut-area count and the vignettes' data-citation completeness claim were cut rather than reworded a third time.
- Filed during the phase: #341 (lake-rearing vignette sentence; `frs_channel_width()` parity paragraph), #342 (`.Rmd.orig` in the tarball); #340 widened to the two `.Rmd.orig` setup comments.
- Commits: 593315c, f839f95, 704de6c, 86750ee, fa02394, 8998fb8, 03e9d6f
- Next: archive, PR with `Bump: patch`; after the merge, the GitHub About text.
