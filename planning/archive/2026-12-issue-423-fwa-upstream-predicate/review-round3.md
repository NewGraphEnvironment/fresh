# Code-check round 3 (enumeration), #423

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: 11 headings read ("`on.exit()` at a script's top level", "A `data-raw/` script
  must load the source tree", "testthat counts an uncaught error", "`R CMD build` ships every
  top-level directory", "A database driver's value", "A value compared as `::text`", "Postgres row
  order", "`sprintf(\"%g\", x)`", "Verify a float-formatting fix", "Rscript reads a script", "`paste()`
  with a zero-length argument"), evidence blocks only where the text was short enough; 131 not read.
- `code-check-spatial.md`: 5 headings read (the four FWA ones and "A name is not a key"); 98 not read.
- `code-check-shell.md`: none read (the diff has no shell); 79 not read.
- `code-check.md`: the prose of the 14 H3s under `## Mechanisms`, and 3 standalone headings
  ("Documentation Staleness", "A link to a repo-hosted artifact", "An assertion that matches an
  interpolated value"); 22 H3s not read.

index, diff and changed files read from file (index: heading lines and opening entries).

## Mechanism

A sentence about behaviour or membership over a whole set (every pair of codes, every segment,
every fixture), written from the members that were in view (well-formed codes, codes that are
present, fixtures a probe's calls read) and therefore wider than what was read or measured.

It reaches items 37, 58, 59, 72 and 77 below, plus one line of `findings.md` (under Findings 1).

## Enumeration

Sources: **B** = bodies in `data-raw/logs/fwa_upstream_423/*.sql`; **T / C / N** = `truth.tsv`,
`confluence.tsv`, `counts.tsv`; **R** = code under `R/`; **t** = code under `tests/`;
**Q** = own read-only query on the local fwapg; **gh** = the issue read; **F** = `findings.md` record
(a run not repeated here).

### `research/fwa_upstream_predicate.md`

| # | first words | checked against | verdict |
|---|---|---|---|
| 1 | title "`FWA_Upstream()`: what each form compares" | body of file | holds |
| 2 | "**Verified:** 2026-12-30" | log stamps (UTC 12-31, 07:35) | holds |
| 3 | "**Issues:** #242, #423, #428" | gh | holds |
| 4 | "**Produced by:** ... writes every row and count below" | script, every table row against T/C/N | holds |
| 5 | "(a local fwapg, PostgreSQL 17.5)" | Q | holds |
| 6 | "**Status:** read from the function bodies" | gh (#428 open) | holds |
| 7 | "`FWA_Upstream(a, b)` asks whether" | B, T | holds |
| 8 | "fresh calls two forms" | R | holds |
| 9 | "Below, a segment is written" | definition | holds |
| 10 | header "form, arguments, called by" | R | holds |
| 11 | row "4, the two codes" | R, every `fwa_upstream` site | holds |
| 12 | row "8 or 10, blue line, measure" | R | holds |
| 13 | "The 8-argument call reaches" | B | holds |
| 14 | "and that one calls an 11-argument" | B | holds |
| 15 | "The rule is in the" | B | holds |
| 16 | heading "The 4-argument form reads codes alone" | B | holds |
| 17 | "Where `a`'s codes are equal" | B | holds |
| 18 | "`<@` is descendant **or equal**" | B, T | holds |
| 19 | "Where `a`'s codes differ" | B | holds |
| 20 | bullet "**tributary:**" | B | holds |
| 21 | bullet "**same watershed code:**" | B | holds |
| 22 | header "`a`, `b`, result" | T | holds |
| 23 | row "`100`/`100`, `100`/`100`" | T | holds |
| 24 | row "`100`/`100`, `100.300000`" | T | holds |
| 25 | row "`100`/`100`, `200`" | T | holds |
| 26 | row "`100.200000` pair on both" | T | holds |
| 27 | row "tributary `100.300000`" | T | holds |
| 28 | row "`100.200000`/`100.200000`" | T | holds |
| 29 | row "`100.100000`/`100.100000`" | T | holds |
| 30 | "**For a fixture:** segments built with" | B | holds |
| 31 | "A segment that must be excluded" | B, in that fixture | holds |
| 32 | "The form reads no measure" | B | holds |
| 33 | "So `.frs_distance_filter()` handles" | R | holds |
| 34 | heading "The longer form adds measures" | B | holds |
| 35 | "`b`'s watershed code must be under" | B | holds |
| 36 | "Then, with `include_equivalents = false`" | B | holds |
| 37 | "**`a`'s codes equal:** `b` is on another blue line" | B, T | **too wide** (Finding 4) |
| 38 | "A segment on another blue line with **both**" | B, T | holds |
| 39 | "**`a`'s codes differ**, any one of" | B | holds |
| 40 | "the same blue line, at `a`'s measure" | B, T | holds |
| 41 | "a tributary: `b`'s watershed code sorts" | B, T | holds |
| 42 | "(`b`'s local code is not read)" | B | holds |
| 43 | "the same watershed code with a strictly larger" | B | holds |
| 44 | "This reads no blue line" | B, T | holds |
| 45 | header "`a` (blue line 1 at 1,000 m)" | T | holds |
| 46 | row "itself, FALSE" | T | holds |
| 47 | row "line 1 at 2,000 m" | T | holds |
| 48 | row "line 1 at 0 m" | T | holds |
| 49 | row "line 2, `100`/`100`" | T | holds |
| 50 | row "line 2, `100.200000` pair" | T | holds |
| 51 | row "`100`/`100`, line 2 `100`/`100.200000`" | T | holds |
| 52 | row "line 2, `100`/`100.300000`" | T | holds |
| 53 | row "line 1 at 500 m, TRUE" | T | holds |
| 54 | row "line 1 at 500 m, FALSE" | T | holds |
| 55 | row "tributary `100.300000`, TRUE" | T | holds |
| 56 | row "tributary `100.200000`, ... FALSE" | T | holds |
| 57 | "So across blue lines this is **not**" | B | holds |
| 58 | "Two differences to watch ... neither is upstream" | B, Q | **FALSE** (Finding 1) |
| 59 | "and where `a`'s codes differ, the same watershed code needs" | B, Q | **too wide** (Finding 1) |
| 60 | "A tributary counts as upstream" | B, T | holds |
| 61 | heading "`include_equivalents` and `tolerance`" | B | holds |
| 62 | "Only the same-blue-line test changes" | B | holds |
| 63 | "Against `a` at 1,000 m" | T | holds |
| 64 | header "`b`'s measure, `false`, `true`" | B | holds |
| 65 | row "998" | T | holds |
| 66 | row "999.5, 1000, 1000.5" | T | holds |
| 67 | row "1001, 1002" | T | holds |
| 68 | "`include_equivalents` does not lift" | B, T | holds |
| 69 | "With `tolerance = 0`" | B, T | holds |
| 70 | "`frs_barriers_minimal()` passes 1 m" | R | holds |
| 71 | "and `frs_network_features()` passes 1 m" | R | holds |
| 72 | "With the default `tolerance`, a single segment" | B, Q | **FALSE** over all segments (Finding 2) |
| 73 | heading "Test fixtures" | file | holds |
| 74 | "No test relied on the sentence" | F, t | holds |
| 75 | "The suite was run (2026-12-30)" | F | holds as recorded |
| 76 | "calls inside parallel workers" | F | holds as recorded |
| 77 | "No synthetic fixture holds a pair" | t, Q | **FALSE** (Finding 3) |
| 78 | "Live tests on real segments do, one way only" | Q on the live tests' AOIs | holds |
| 79 | "and assert nothing that rests on it" | F | holds as recorded |
| 80 | "The upstream walks in the `frs_network_features()` tests" | t | holds |
| 81 | heading "Missing and placeholder codes" | file | holds |
| 82 | "A row with no local code (328,961" | N, T | holds |
| 83 | ""Line" is a blue line" | definition | holds |
| 84 | "`b` has no local code, `a` has both" | T | holds |
| 85 | header "`b` is on, upstream 4 ..." | T | holds |
| 86 | row "`a`'s line" | T | holds |
| 87 | row "another line, same watershed code" | T | holds |
| 88 | row "a tributary above `a`" | T | holds |
| 89 | "`a` has no local code, `b` has both" | T | holds |
| 90 | header of that table | T | holds |
| 91 | row "`a`'s line" | T | holds |
| 92 | row "another line, same watershed code" | T | holds |
| 93 | row "a tributary above `a`" | T, B | holds |
| 94 | "Where the longer form answers TRUE with a local code missing" | B | holds |
| 95 | "`research/fwa_downstream_walk.md` has what" | that file | holds |
| 96 | "Every placeholder row carries one watershed code" | N | holds |
| 97 | "no blue line holds both" | N | holds |
| 98 | "So a real-coded `a` never has" | B, N, Q (no NULL watershed code) | holds |
| 99 | "Between placeholder rows:" | T | holds |
| 100 | header of that table | T | holds |
| 101 | row "`a`'s line" | T | holds |
| 102 | row "another placeholder line" | T | holds |
| 103 | "That table is for rows with the local code" | T | holds |
| 104 | heading "The confluence step of `frs_cluster()`" | R | holds |
| 105 | "`subpath(wscode, 0, -1)` on a one-label code" | Q | holds |
| 106 | "`.frs_cluster_up_pred()` writes:" and the SQL | R | holds |
| 107 | "The second call is the 4-argument form" | R, B | holds |
| 108 | "With an empty watershed code" | B | holds |
| 109 | "So this call is never TRUE" | B, C | holds |
| 110 | header "cluster, spawning on, result" | C | holds |
| 111 | row "`100` at 0 m, another river" | C | holds |
| 112 | row "`100` at 1,000 m" | C | holds |
| 113 | row "`100.300000` at 0 m" | C | holds |
| 114 | row "`900.100000`, no local code" | C | holds |
| 115 | row "`900.100000` / `050`" | C | holds |
| 116 | row "`200` at 0 m" | C | holds |
| 117 | row "a placeholder row" | C | holds |
| 118 | "**This is met in real data.**" | N, Q | holds |
| 119 | "3,754 segments in 35 watershed groups" | N, Q | holds |
| 120 | "In 7 of the 35 groups" | N, script predicate | holds (within each group's own rows) |
| 121 | "In the other 28 only placeholder rows" | N, script predicate | holds (same scope) |
| 122 | "These count segments that pass the measure test" | script, R | holds |
| 123 | "Whether to guard the step is #428" | gh | holds |
| 124 | "**For a fixture:** use a watershed code of two labels" | B, R | holds |

### Other files the branch wrote

| # | first words | checked against | verdict |
|---|---|---|---|
| 125 | `research/README.md` row "what each form of `FWA_Upstream()` compares" | the file | holds |
| 126 | `CLAUDE.md` "`fwa_upstream` / `fwa_downstream` do not keep these out" | B, T | holds |
| 127 | `CLAUDE.md` "Placeholder segments all carry one code" | N, T | holds |
| 128 | `R/utils.R` "Returns SQL predicates that filter out" | R | holds |
| 129 | `R/utils.R` "`fwa_upstream()` and `fwa_downstream()` do not drop these" | B, T | holds |
| 130 | `R/utils.R` "See `research/fwa_upstream_predicate.md`" | file exists | holds |
| 131 | script "Re-derive every truth table and count" | script, T/C/N | holds |
| 132 | "body  the installed FWA_Upstream()" | script, saved `.sql` | holds |
| 133 | "truth  both functions evaluated" | script | holds |
| 134 | "confluence  the statement" | script, R | holds |
| 135 | "counts  on the whole network" | script | holds |
| 136 | "Each row of a log holds" | logs | holds |
| 137 | "In `truth` and `confluence` the expected value" | F, script | holds |
| 138 | "The script writes the logs, then stops" | script | holds |
| 139 | "Usage (from the fresh repo root)" | script | holds |
| 140 | "Writes truth.tsv, confluence.tsv" | script, log folder | holds |
| 141 | "Connects through FRESH_PG*" | script | holds |
| 142 | "It only reads" | script (SELECT and SET only) | holds |
| 143 | "PGHOSTADDR and PGSERVICE are unset" | `CLAUDE.md` #311 note (not re-measured) | holds |
| 144 | "A segment: blue line, measure" | script | holds |
| 145 | "4-argument form reads the two codes alone" | B | holds |
| 146 | "Every placeholder row of the network carries" | N | holds |
| 147 | "`args` is """ | script | holds |
| 148 | "The last two arguments. Against s" | script, T | holds |
| 149 | "missing and placeholder codes, both functions" | script | holds |
| 150 | "`a` is the first argument's segment" | script | holds |
| 151 | "Upstream it is where the walk starts" | B | holds |
| 152 | "Groups holding such a segment" | script SQL | holds |
| 153 | "The statement also asks the second local code" | B, R | holds |

### Other copies, outside `planning/`

| # | where and first words | checked against | verdict |
|---|---|---|---|
| 154 | `test-frs_network_upstream.R:77` "In practice fwa_upstream() rarely returns" | B | holds |
| 155 | `test-frs_connectivity_wsg.R:18` "`wscode = \"100\"` are all mutually" | B | holds |
| 156 | same file `:106` "Cluster minima sit at drm >= 1000" | B, R | holds |
| 157 | same file `:122` "which is not upstream of itself" | B, its codes | holds |
| 158 | same file `:404` "multi-label wscode, so the empty-`subpath`" | B | holds |
| 159 | same file `:588` "Three segments on one wscode" | B | holds |
| 160 | `test-habitat_partition_293.R:731` "every wscode \"100\" segment is upstream" | B, fixture | holds |
| 161 | `R/frs_cluster.R:48` and `man/frs_cluster.Rd` "the upstream check also considers the parent stream" | B, C | holds as intent; silent on the one-label case (#428) |
| 162 | `R/frs_cluster.R:267` and `:736` "checks the parent stream via `subpath`" | B, C | holds as intent; silent on the one-label case (#428) |
| 163 | `R/frs_cluster.R:272` "FWA_Upstream returns all upstream segments" | B | holds |
| 164 | `R/frs_barriers_minimal.R:115` "`fwa_upstream(A, B)` returns TRUE when B" | B | holds |
| 165 | `research/fwa_downstream_walk.md:50` "the segment's blue line with NULL codes" | BD | holds |
| 166 | same file `:92` "`fwa_upstream()` always requires" | B | holds |
| 167 | `research/fwa_point_snap.md:23` "**Placeholder codes.**" | N | holds |
| 168 | `research/fwapg_channel_width.md:45` "FWA placeholder ... get no upstream area" | N arithmetic (366,377) | holds |
| 169 | `CLAUDE.md:332` "`.frs_stream_guards()` = placeholder" | R | holds |
| 170 | `NEWS.md:1073` "Add stream filtering guards" | R, as history | holds |
| 171 | `NEWS.md:791` "`FWA_Upstream` returns tributaries" | B, as history | holds |

**Total: 171 items.** 3 FALSE (58, 72, 77), 2 too wide (37, 59), 166 hold.

`planning/active/task_plan.md` and `findings.md`, checked for false statements about code or the
database only: Finding 5, and the line under Finding 1.

A private-text check of the added lines (home paths, network addresses and remote-shell text,
e-mail addresses, machine names, private repo names, personal names) found nothing; the only
host and port strings are the script's generic local defaults.

## Findings

Items 161 and 162 are older text the branch did not touch, and #428 owns that behaviour, so they
are not raised.

### 1. **[severity: fragile]** `research/fwa_upstream_predicate.md:80-84` (items 58, 59)

"two lines carrying one pair of codes are mutually upstream in the 4-argument form and neither is
upstream in the longer one, and where `a`'s codes differ, the same watershed code needs a strictly
larger local code here."

Both halves assume the local code is the watershed code or sits under it. The network has 569 rows
where it does not, and on 172 of them the watershed code sorts above the local code. There the
longer form's tributary arm (`wscode_b > localcode_a AND NOT wscode_b <@ localcode_a`) is met by a
`b` with `a`'s own watershed code. Measured: among ordered pairs of such rows on two blue lines
sharing both codes, 344 are TRUE in the 4-argument form and 40 of those are TRUE in the longer
form too (one example: watershed group FIRE, `200.948755.999851.877807` /
`200.948755.999851.870911.189610`, on two blue lines). A reader applying the sentence to real
segments gets the opposite answer.

Narrowest correction: "Two differences to watch in a fixture **whose local codes are the watershed
code or under it**:". The same claim is in `planning/active/findings.md`, Exploration ("where the
codes differ, a same-code segment on another blue line needs a strictly larger local code").

**Rule:** `code-check.md`, "A fixture that cannot reach the failure mode".

### 2. **[severity: fragile]** `research/fwa_upstream_predicate.md:105-106` (item 72)

"With the default `tolerance`, a single segment carrying both a cluster label and its connect label
is not upstream of itself."

Measured: of the rows in Finding 1, the 8-argument call on a row against itself is TRUE for 172
(for example watershed code `930.990608`, local code `930.989942.032019`). The tributary arm reads
the segment's own watershed code as sorting above its own local code.

Narrowest correction: "a single segment, **its local code the watershed code or under it,**
carrying both ...".

**Rule:** `code-check.md`, "A fixture that cannot reach the failure mode".

### 3. **[severity: fragile]** `research/fwa_upstream_predicate.md:116-117` (item 77)

"No synthetic fixture holds a pair that one form calls upstream and the other does not."

`tests/testthat/helper-near_river.R`, `.nr_sideline()`, holds one: `a` = id 1 (blue line 1, `100` /
`100.400`), `b` = id 40 (blue line 99, `100.500`, local code `NA`). Run on the local fwapg, the
8-argument call is TRUE and the 4-argument call NULL. The probe compared only the tables that
longer-form calls read, and this fixture feeds the near-river walk, which is downstream, so no test
relies on it. The sentence is wider than the probe.

Narrowest correction: "No synthetic fixture **those calls read** holds a pair ...".

**Rule:** `code-check.md`, "A proxy is not the property".

### 4. **[severity: fragile]** `research/fwa_upstream_predicate.md:55-58` (item 37)

"**`a`'s codes equal:** `b` is on another blue line, or ...; A segment on another blue line with
**both** codes equal to `a`'s is left out."

A third case is also FALSE: `b` on another blue line with `a`'s watershed code and no local code.
The exclusion evaluates to NULL, so the arm is not taken. The file's own log row "second unmapped,
same watershed code" measures FALSE, and the table at line 135 says so, but the rule as stated
says TRUE.

Narrowest correction: "with **both** codes equal to `a`'s**, or with `a`'s watershed code and no
local code,** is left out".

**Rule:** none.

### 5. **[severity: fragile]** `planning/active/task_plan.md`, Phase 1, `confluence` item

The ticked item says the section evaluates "`999.1` on both codes". The script evaluates the
21-label placeholder code every placeholder row carries (`placeholder`, `data-raw/fwa_upstream_checks_423.R:94`),
not `999.1`. The result is TRUE either way; the line misstates what was run.

Narrowest correction: replace "`999.1`" with "the placeholder code".

**Rule:** none.
