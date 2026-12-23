# Code review, round 1

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms` (their `|` table rows skipped), and "Documentation Staleness". The other 24 H3 sections not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" and "Regenerated binaries churn git even when nothing changed". The other 135 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The other 76 not read.
- `code-check-spatial.md`: index only, 101 sections not read. The diff has no spatial code.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:237 — the premise of batch 20 is wrong about what `docker/README.md` says today. The line reads: "`docker/README.md`'s "A second instance" gives the exports that avoid it and does not say that leaving them out reaches the first database." It does say so. `docker/README.md:96` on `origin/main` (the same at e7efe4a9) has, in that section: "without the project name, the project is named after this directory and addresses the first". What the README lacks is narrower. It says this for a second instance started from one directory, and never mentions a second checkout or a worktree (`git grep -n -i 'worktree\|checkout' origin/main -- docker` finds only the fwapg checkout and a loader message).
  - **Why it matters:** the gate offers "say so in the README alone" as the whole of option 1. A build working from this line would add a statement that is already there, or weigh the two options on a gap that is mostly closed. The work left for option 1 is to say that every checkout's `docker/` directory gives the same project name, so the parenthetical applies to a worktree too, and that a worktree has no `docker/.env` and an empty data directory of its own.
  - **Copies:** #389's body makes the same claim, which is where the line came from. planning/active/progress.md:86 says move 12's `docker/README.md` "agrees with batches 19 and 20". On batch 20 it does not: that branch keeps the parenthetical and adds, of `--bcfishobs-only`, "in whichever database it reaches, which is the first instance unless this shell holds a second one's exports". planning/active/umbrella_17.md does not repeat the claim, so #398 needs no change for it.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md:229 and planning/active/umbrella_17.md:19 (filed as #398) — "Nothing stored is keyed on `observation_key` or `fish_observation_point_id`" has no scope, and is false for `observation_key` in link. link's `origin/main` ships override tables keyed on it: `inst/extdata/configs/default/overrides/observations_link.csv` has `observation_key` as its first column, and `observation_exclusions.csv` and `observation_exclusions_link.csv` hold it too. `R/lnk_barrier_overrides.R:265` filters with `o.observation_key NOT IN (SELECT observation_key FROM ...)`. In fresh I found nothing stored that is keyed on either column.
  - **Why it matters:** the same sentence goes on to say both ids change between source refreshes. Read as written, it tells a later session that a changed key costs nothing anywhere, when link's exclusions stop matching. #390 itself changes no key, so batch 19's own work is not affected. "Nothing fresh stores is keyed on" is true. If the line was meant as an instruction to the build, it should say so.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:57 — "move 14 three of batch 19's `man/` files" is a wrong count: it is all four. `git diff --stat origin/main...origin/370-backlog-move-14-an-exported-api-for-the` over batch 19's four help pages lists `man/frs_break_find.Rd`, `man/frs_break_validate.Rd`, `man/frs_feature_find.Rd` and `man/frs_feature_index.Rd`, each with 2 added lines. The conclusion drawn from it (no wait changes) still holds, so this is a wrong number in a record and not wrong work. It is not repeated in planning/backlog.md.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and found true

Listed so the next round need not repeat them.

- **#390, code:** `frs_default_cols()` has an `observations` entry of ten columns with `fish_observation_point_id` first. `frs_network()` takes `wscode_col`, `localcode_col` and `cols` in a table specification. `vignette_rows_sort()` orders by the columns in order. `frs_break_validate()` reads only the blue line and measure, plus the columns the caller's `where` names. `frs_feature_find()` writes `feature_id`, and `frs_feature_index()`'s example passes `fish_observation_point_id`.
- **#390, data:** read-only queries on a local fwapg gave 375,962 rows in the table and 0 in the view. All ten columns are present, the codes are `wscode` and `localcode`, and the primary key is `observation_key`.
- **#394:** the class path runs only when `threshold` is NULL. Every `frs_break_find()` call was listed by parsing `R/`, `data-raw/`, `tests/`, `vignettes/` and `inst/`: 16 matches in fresh at `origin/main` (one of them the internal function), 25 on move 8's branch, 16 on move 14's and 3 in link. None names both arguments. Move 8's baseline freezes calls with one argument each.
- **#389:** the compose file's default container name, port and relative data directory. Six scripts in link's `data-raw/` name the container: two use it in commands, two as a default, one in a message and one in a comment. One link test pins it. An org code search finds the name in other repos.
- **#387:** the callers of the two internals, the two readers of the list, move 14's new test file, link's three `getFromNamespace()` calls in `R/`, and link's own issue, still open.
- **Tracks and closures:** #391, #392 and #393 carry `track:gradient`. #391 reuses move 8's frozen statements. #257 closed on 2026-12-22.
- **Counts:** 34 open issues without #398 and #399, and the split of 18, 2, 7, 6 and 1. `lanes` gives 11 clashes for moves 17 and 18, 2 of them ordered, 2 free pairs with move 13, and no `UNKNOWN`.
- **Parser, on a copy:** all eight open moves tick. `free` holds 17 and 18 back. `unplaced` prints #396 (on the Verified line) and #399 (left for the next sweep, as its text says).
- **Filed text:** #398 and #399 match the two files but for the final newline. #390's body carries the correction, and #322 has no label.
- **Research issue:** 1,748 words and the 2026-10-21 date from the check script, 62 days, the 41 s and 50 s for SETN, #244's date, and the three scripts it names.
- **Not checked:** whether #379's layers database can be reached, and any `docker compose` behaviour, which was read from the file and not run.

Private text: the added lines were searched for host names, addresses, credentials, home paths and private repository names. One hit: planning/active/progress.md:33, a private repository's name, in the generated resume block. Tracked files on `origin/main` already carry the same name, so it is noted here and not raised as a finding.
