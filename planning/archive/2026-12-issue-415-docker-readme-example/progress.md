# Progress — docker README example calls frs_habitat() with a falls argument it does not have (#415)

## Session 2026-12-27

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `415-docker-readme-example-calls-frs-habitat` off origin/main
- Scaffolded PWF baseline from issue #415 with the drafted phases

### Resume

```
Continue fresh#415 from its parked PWF baseline. In your checkout of fresh (its origin names fresh), branch `415-docker-readme-example-calls-frs-habitat`,
parked 2026-12-27 by `/planning-init fresh#415 park review`, branched from origin/main at faadc6e.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[415-docker-readme-example-calls-frs-habitat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../fresh-415 415-docker-readme-example-calls-frs-habitat and cd there
git checkout 415-docker-readme-example-calls-frs-habitat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only faadc6e0c23cc57a8048e40b0d687a7896fd02c1 origin/main -- docker/README.md docker/load.sh inst/extdata/falls.csv inst/extdata/parameters_fresh.csv R/frs_habitat.R   # plan files that moved on main since the park
git diff --name-only faadc6e0c23cc57a8048e40b0d687a7896fd02c1 origin/main -- R/frs_habitat_classify.R R/frs_network_segment.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-415.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/fresh/issues/415 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-27 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-27 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #415 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:415-docker-readme-example-calls-frs-habitat&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:415-docker-readme-example-calls-frs-habitat&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/fresh/pulls/$(gh api 'repos/NewGraphEnvironment/fresh/pulls?head=NewGraphEnvironment:415-docker-readme-example-calls-frs-habitat&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/fresh/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/fresh/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

built on 2026-12-27 by the plan session: PLAN-GATE pass 415-docker-readme-example-calls-frs-habitat base=main sha=faadc6e0c23cc57a8048e40b0d687a7896fd02c1 n=415

## Phase 1: the "Connect from R" example (2026-12-27)

Run on the local database against this branch installed into a scratch library (fresh 0.67.0), falls in a scratch schema.

- The block as it was: `could not find function "frs_habitat"`; with `library(fresh)` first, `unused argument (falls = "working.falls")`.
- The new block, falls schema apart: `adms`, 47,029 segments, 235,145 habitat rows, 5 species. A second run gave the same two counts and no duplicate `(id_segment, species_code)`.
- `BT`, blue lines 356242028 and 356333292: the segment just above each fall (1707 m, 2115 m) not accessible and the one below accessible. With the label left out, all four accessible.
- Left in the working schema: `streams_adms` and `streams_adms_habitat`, the two the README now names. The scratch schema was dropped; `working` held no table before or after.

## Phase 2: the schema lists (2026-12-27)

Set difference: schema names in the two README paragraphs, less those a `CREATE SCHEMA` in the loader's sources makes (fwapg's `db/schema.sql`, `db/migrations`, `load.sh` and `load/` on upstream `main` and the fork's `newgraph`; `docker/load.sh`; bcfishobs's `db/`), `public` excluded.

- README as it was: listed and created by no source: `bcfishpass_ref`, `cabd`, `fresh`.
- README now: none. Listed: `bcfishobs`, `fwapg`, `hydrosheds`, `postgisftw`, `psf`, `usgs`, `whse_basemapping`, `whse_fish`, `working`.
- `pcic` is created by the fork alone, so it is not listed. Upstream bcfishobs `main` creates `bcfishobs` as the fork does.
- Each table the QGIS paragraph names from a loader stage has a geometry column on the local database.
- No other statement in the README names a removed schema or argument. The "Connect from R" block did not change after Phase 1's run.

- Code-check round 2 added a comment on the port line of that block. Parsed, the block is the same calls as the one that ran.
