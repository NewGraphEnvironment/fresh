## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 22 of 144 headings read, 122 not: `on.exit()` at top level; `data-raw/` loads the source tree; regenerated binaries; tests that silently do not run; testthat counts an error under `error`; `skip_if_not()`; base name shadowing; database driver values; RPostgres can commit nothing; `::text` spelling; `paste()` zero-length; tests under `R CMD check`; `sort()`/`order()` collation; `aggregate()`; `expect_false(identical())`; `tempfile()`; Postgres row order; a CTE used once; `sprintf("%g")`; `information_schema` lookup; Rscript reads as it runs; `read.delim()` quotes (part)
- `code-check-shell.md`: 8 of 81 headings read, 73 not, for the one small shell script: quoting; paths; parallel writers; bare `wait`; `timeout`; `grep -c`; a failed `cd`; `a && b || c`
- `code-check-spatial.md`: 5 of 103 headings read, 98 not: the four FWA rules (route measures, main flow, lookup area, watershed codes) and the main stem's downstream end
- `code-check.md`: the prose of all 14 Mechanisms, and 6 more headings (edits during a test run; preview flag; documentation staleness; interpolated-value assertions; committed secrets; credentials); 19 not

index, diff and changed files read from file

Reviewed as of commit d39d938c; line numbers are that commit's. progress.md and task_plan.md were being edited in the working tree during the review, and those edits are not reviewed.

## Findings

No bug found in the function. All seven are sentences that are false as written.

- **[severity: fragile]** (F1) R/frs_barriers_minimal.R:6-7 and man/frs_barriers_minimal.Rd:42-43 — "Where local codes rise going upstream it is the set bcfishpass's 'non-minimal removal' step leaves" is false. Run at 1 m, old statement against new function: line 1 with `100` / `100.2` at 100 m and `100` / `100.2.5` at 500 m, and `100.2.7` / `100.2.7` at 0 m on line 2, keep {1} and {1, 3}. Every local code rises and is the watershed code or under it. The third is above the second by the function, but not above the first, since its watershed code is under the first's local code; the old step removes it for a row it also removes. On 300 random sets of that kind, each line's codes rising or level, 17 differ, the smallest of them with a strict rise. Two other rising cases differ as well: `100.5` / `100.1` then `100.5` / `100.2` on one line (old keeps none, new the first), and `100.2` and `100.3` at one position (old one, new both). `research/fwa_downstream_walk.md` counts 2,013 main-flow rows with a local code nested under a tributary's code, so the first kind of code is on the network; whether it changes a real set was not measured. What holds, for any codes at the same tolerance: the result has every point that step leaves, and can have more where that step removes a point for one it also removes. This sentence, in the help's intro, was written in round 3's fix (its F4).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F2) R/frs_barriers_minimal.R:21-22 and man/frs_barriers_minimal.Rd:58-59 — "points can count as upstream of one another in a ring, on one line or across several": not on one line. The paragraph above it says that on one line the answer counts only where the downstream point has the lower measure, so there nothing can be upstream of something above it, whatever the codes. Run: 250 random sets on one line, falling and odd codes included, and the ring step never kept a row; of 60 sets on two lines it did in 15. It is true of `FWA_Upstream()` alone, which is not what the paragraph above defines. "Across lines" is enough. The ring paragraph has been changed in rounds 1 and 3.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F3) data-raw/barriers_minimal_435.R:29-30 — "A kept barrier the rule skips, within a rounded metre of a segment's end, is not counted there (`near` is)" says that `near` counts the skipped ones. It counts a part: segments that read accessible, with a barrier more than 1 m above their **start**. A kept barrier at or within 1 m of a start, near a segment's upper end, or in a segment that reads blocked is in neither. In the logs, 27 of the 84 places the three steps add are skipped by the rule; 23 of them are at 0 m of their line, and none of the 27 is in `near.tsv`. This is the `kept_uncut` passage round 3 had changed (its F2).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F4) planning/active/findings.md:71 — "those the rule skips, near a segment's end, are #440" is the same claim in another copy. #440 is a barrier 1 to 1.5 m above a segment's start, which neither cuts nor blocks. Most places the rule skips are where a segment already ends, and a barrier at or within 1 m of a start blocks, so it is not #440. The evidence is F3's. True: #440 is some of them. This is the checks bullet round 3 had changed. The body of #435 words it better ("a kept barrier too near a segment's end to cut is #440"), with the same width.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F5) R/frs_barriers_minimal.R:54 and man/frs_barriers_minimal.Rd:70 — the example's comment still says "then reduce to the minimal set for segmentation". Round 3's fix took "the minimal set" out of the intro as false, and the help says "a point more than strictly needed can stay". This copy stayed.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** (F6) planning/active/task_plan.md:41 and :42 — two ticked boxes keep what earlier rounds found false and fixed elsewhere. Line 41: the function "gives NULL for a missing code"; only a missing watershed code can (530 NULL in 14,400 pairs of codes, none with both watershed codes there). Line 42: timed "on the three largest raw sets of Phase 1"; the sets timed are the largest of each of three groups, as findings.md now says.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** (F7) planning/active/progress.md:106 — "UFRA (the one group where habitat changes)" is contradicted by findings.md:103 and :105: ATNA's rainbow trout rearing moves on six pieces, 0.255 km less. It was Phase 1's reading, and the commit that added ATNA's result corrected findings.md, #435 and link's issue, but not this line.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

66 entries, in the three parts the brief sets. "R/…" is `R/frs_barriers_minimal.R`, "man" its help page, "script" `data-raw/barriers_minimal_435.R`, "predicate" and "walk" the two research files. Sentences that state one fact share a line. review-round3.md, which the commit also added, is a record and is not listed.

### (1) Sentences commit d39d938c added or changed: 20

| where | claim | verdict |
|---|---|---|
| R/…:5-6, man:41-42 | what is left is the points needed to define blocking | held, read with "it can hold more" after it |
| R/…:6-7, man:42-43 | where local codes rise it is the set bcfishpass's step leaves | **F1** |
| R/…:7-8, man:43-44 | where they do not, it can hold more | held: falling pair, old {}, new {1} |
| R/…:21-22, man:58-59 | points can count as upstream of one another in a ring, across several lines | held: 15 of 60 two-line sets reached the ring step |
| R/…:21-22, man:58-59 | the same, on one line | **F2** |
| R/…:38-39, man tolerance | metres on the same reach, default 1, bcfishpass's convention | held |
| R/…:163 | a missing watershed code can make it NULL | held: 14,400 pairs of codes, 530 NULL, every one with a watershed code missing; 3,870 with one missing are not NULL, so "can" is right |
| script:8-10 | the three steps | held |
| script:27-28 | `kept_uncut` counts kept barriers the break rule would still cut | held, read in the query |
| script:28-29 | 0 when the rebuilt set is the set link reduced | held: max 0 in `reduction.tsv` |
| script:29-30 | a kept barrier the rule skips is counted in `near` | **F3** |
| script:414-416 | one watershed code and a falling local code, or most local codes below their watershed code | held with its last sentence. A fall to the watershed code itself (`100.3`, then `100`) is not caught: old keeps the lower one |
| script:416 | the function itself decides | held, read in the query |
| test:47 | on one line the answer counts only at a lower measure | held |
| findings:26 | tributary: below the watershed code and not an ancestor of it | held, read in the body |
| findings:71 | no kept barrier is a missing cut by the break rule, 0 in every set | held, `reduction.tsv` |
| findings:71 | those the rule skips, near a segment's end, are #440 | **F4** |
| findings:85 | label: the lower measure on one line | held |
| predicate:105-107 | any two positions on such a line | held, read in the body |
| predicate:105-107 | and on two such lines of one watershed code | held: one of the package's tests runs it |

### (2) Copies of those facts elsewhere: 26

| where | claim | verdict |
|---|---|---|
| R/…:1, man title | downstream-most per flow path | held as a title; the rule follows it |
| R/…:3-5 | remove any points that have another downstream | held as limited by lines 15-19 |
| R/…:15-19 | kept, or a kept one at or below; what is downstream | held |
| R/…:22-26 | the first position is kept; more than needed can stay; row order | held |
| R/…:54, man:70 | example: reduce to the minimal set | **F5** |
| R/…, comments in `.frs_barriers_reduce()` | ring, ending rule, `pos`, EXISTS | held |
| CLAUDE.md, "Minimal barriers" | both bullets | held: says only where the answer counts, and claims no ring on one line |
| CLAUDE.md:53, 100; README.md:92; _pkgdown.yml | name the function | held |
| NEWS.md:778 | the release that added it, bcfishpass's pattern | held, dated |
| R/frs_break.R:56, man/frs_break_find.Rd:77 | treats every row as a barrier | held |
| vignettes/ | no mention | held |
| script:97-106 | `hi` upstream of `lo`; on one line only at a lower measure | held |
| script:22-24 | `near`: 1 to 1.5 m above a start, neither cuts nor blocks | held, `near.tsv` |
| findings:25 | same watershed code, falling local code | held: the sentence before limits it to a lower row whose codes differ |
| findings:34, 48 | "the measure decides on one line" | held as the issue's own text, quoted under its heading |
| findings:72 | 430 scan rows, a kept barrier within a rounded metre of the end | held: 1.106 to 1.48 m above the start, all 430 |
| task_plan:16 | every barrier kept today is still kept | held: 0 of 300 random sets lose one, `lost_by_new` 0 |
| task_plan:17 | a ring keeps the first row, so order does not matter | plan text, overtaken by round 1 (every row at the first position); not counted as a finding |
| task_plan:41 | NULL for a missing code | **F6** |
| task_plan:42 | the three largest raw sets | **F6** |
| task_plan:44 | a superset of the plain rule on lines whose codes fall | held; it is one everywhere |
| review-plan | a missing code is safe under `EXISTS` | held |
| predicate:3; research/README.md:12 | header and index row | held |
| predicate:112-125 | pairs, lines, what the function does, 7,197 and 57 in 19 | held, logs |
| walk:12 | the access walk does not yet, #439 | held |
| test titles | codes that rise keep the lowest barrier of each path | held for its fixture, which has no nested local code (F1) |

### (3) Added to findings.md and progress.md after d1417f58: 20

| where | claim | verdict |
|---|---|---|
| findings:96 | link 0.129.3, schemas of their own, what was seeded | held, read in `scripts/build.R` |
| findings:96 | main's build equals the stored one in all four; differences past the sixth decimal in three | no log |
| findings:96 | the stalled pair, 11 minutes, under 3 minutes | no log |
| findings:100 | TATR steelhead 51 before, 1 segment | held, `reduction.tsv`, `segments.tsv`; after-side no log |
| findings:101 | UFRA 14 and 14, 1 segment, 0.038 km of all three | held on the before side; after-side no log |
| findings:102 | GLAR 168 and 168, 1 segment, 1.124 km, no habitat | held on the before side; after-side no log |
| findings:103 | ATNA five salmon 807, steelhead 496, 21 segments | held; the 0, the 52 pieces and 0.255 km: no log |
| findings:103 | no access change in ATNA | held: all 21 segments read blocked |
| findings:105 | the access changes are the ones Phase 1 gave | held against `segments.tsv`, for the table's figures |
| findings:105 | Phase 1 missed the gradient of each new piece | held: rainbow trout has 0 barriers back in ATNA |
| findings:105 | exposed: 31 to 32 segments, 8 to 9, and their km | no log; agrees with #435's body |
| findings:105 | #435's body is corrected | held, read today; the comment on link's issue was not read |
| findings:105 | every change at a barrier that came back; same tables on the second run | no log |
| findings:105 | every barrier kept before is kept after | held for the province, `lost_by_new` 0 |
| progress:106 | UFRA is the one group where habitat changes | **F7** (the line is older; findings:105 is what made it false) |
| progress:106 | GLAR, where access does; TATR and ATNA stand on blocked segments | held, `segments.tsv` |
| progress:110-113 | the state, what is done, round 3 in flight | held as a dated note; the spawn time has no log |
| progress:114-115 | what waits, and the steps then owed | held as a plan |
| progress:116-117 | owed after merge; what `scripts/` holds | held |
| progress:118 | #432's pull request is 441 and open | held, read on GitHub |

## Checked and held

- The test file on the throwaway database: 19 tests, 61 expectations, 0 failures, 0 errors, 2 skips (the two that need the real network).
- From the logs: 7,197 in each build, 84 places, 57 missing cuts, 19 groups, 41 and 42 segments with 7 and 8 accessible, `kept_uncut` 0 and `walk_differs` 0 in every row, no ring, nothing lost.
- planning/active/scripts/, read for private text only, with the rest of the added text: searched for home paths, private addresses, tailnet and host names, tunnels, e-mail addresses, local env files and credential values. Found only loopback addresses and ports and the docker default login. The repositories named are public.
- Not checked: the figures marked "no log", and link's own code.
- The probe tables in schema `working` were dropped.
