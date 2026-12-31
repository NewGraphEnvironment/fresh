# Code-check round 4 (enumeration), #423

## Checklist read

- `code-check.md`: the prose of the H3s under `## Mechanisms` (table rows skipped), and
  "Documentation Staleness". Its other headings were not read.
- The other checklist files were not opened this round; the index was consulted for headings.

index, diff and changed files read from file (diff = `diff_r3`; index: heading lines).

## Enumeration

Sources: **B** = function bodies in `data-raw/logs/fwa_upstream_423/*.sql`; **T / C / N** =
`truth.tsv`, `confluence.tsv`, `counts.tsv`; **R** = code under `R/`; **F** = the `findings.md`
record of a run not repeated here; **Q** = own read-only query on the local fwapg.

### Set 1: changed by the last fix

| # | first words | checked against | verdict |
|---|---|---|---|
| 1 | script "A local code that is not under the watershed code, as some rows" | Q (569) | holds |
| 2 | truth row "... the segment itself", TRUE | B, T | holds |
| 3 | truth row "... two lines on the pair", TRUE | B, T | holds |
| 4 | count row "rows with a local code outside the watershed code", 569 | Q, N | holds |
| 5 | count row "segments upstream of themselves, 8 arguments", 172 | Q, N | holds |
| 6 | count row "of those, with the local code under", 0 | Q, N | holds |
| 7 | research "So is one on another blue line with `a`'s watershed code and no local code" | B, T | holds |
| 8 | "So across blue lines this is **not** the 4-argument rule" | B | holds |
| 9 | "Two differences to watch in a fixture, both where ... two lines carrying one pair" | B | holds |
| 10 | "and where `a`'s codes differ, the same watershed code needs" | B | holds |
| 11 | "569 rows of the network have a local code outside" | Q | holds |
| 12 | "There the tributary test can pass for a pair of equal codes" | B, the file's own use of "equal" | **FALSE** as the file defines the term (Finding 2) |
| 13 | "172 segments are upstream of themselves ... all of them among the 569" | Q | holds |
| 14 | "With the default `tolerance`, a single segment ... its local code its watershed code or under it" | B, Q (0 self-upstream among such rows) | holds |
| 15 | "which is what makes `frs_cluster(direction = "both")`'s on-spawning protection observable" | B, R | holds |
| 16 | "The suite was run (2026-12-30) with a probe at each function above" | F | holds as recorded |
| 17 | "calls inside parallel workers, which run on real segments, were not seen" | F | holds as recorded |
| 18 | "Every pair it saw that one form calls upstream and the other does not" | F; Q on the three AOI subtrees the live tests use (only such pairs) | holds |
| 19 | "and the tests there assert nothing that rests on it" | F | holds as recorded |
| 20 | "The upstream walks in the `frs_network_features()` tests" | F | holds as recorded |

### Set 2: sentences that depend on local code against watershed code, or on a missing code

| # | first words | checked against | verdict |
|---|---|---|---|
| 21 | "its codes **differ** when the two are not equal" | definition | holds |
| 22 | "Where `a`'s codes are equal, `b` is upstream when both" | B | holds |
| 23 | "`<@` is descendant **or equal**" | B, T | holds |
| 24 | "Where `a`'s codes differ, `b`'s watershed code must be under" | B | holds |
| 25 | bullet "**tributary:**" (4-argument) | B | holds |
| 26 | bullet "**same watershed code:**" (4-argument) | B | holds |
| 27 | 4-argument truth table, 7 rows | T | holds |
| 28 | "**For a fixture:** segments built with `localcode_ltree = wscode_ltree`" | B | holds |
| 29 | "A segment that must be excluded by this form needs" | B | holds |
| 30 | "The form reads no measure" | B | holds |
| 31 | "**`a`'s codes equal:** `b` is on another blue line" | B | holds |
| 32 | "A segment on another blue line with **both**" | B, T | holds |
| 33 | bullet "the same blue line, at `a`'s measure" (codes differ) | B | holds |
| 34 | bullet "a tributary: `b`'s watershed code sorts" | B | holds |
| 35 | bullet "the same watershed code with a strictly larger local code" | B | holds |
| 36 | longer-form truth table, 11 rows | T | holds |
| 37 | "A tributary counts as upstream of a mainstem position" | B, T | holds |
| 38 | "Only the same-blue-line test changes" and its measure table | B, T | holds |
| 39 | "`include_equivalents` does not lift the exclusion" | B | holds |
| 40 | "With `tolerance = 0` a segment with both codes" | B, T | holds |
| 41 | "A row with no local code (328,961 ... is **not** kept out" | N, T | holds |
| 42 | "`b` has no local code, `a` has both": `a`'s line | B, T | holds |
| 43 | same table: another line, upstream 4, downstream 4 and 8 | B, T | holds |
| 44 | same table: another line, upstream 8 FALSE | B, Q | **FALSE** (Finding 1) |
| 45 | same table: a tributary, upstream 8 TRUE | B, Q | **too wide** (Finding 1) |
| 46 | same table: a tributary, the other three cells | B | holds |
| 47 | "`a` has no local code, `b` has both", three rows | B, T | holds |
| 48 | "Where the longer form answers TRUE with a local code missing" | B, Q | **too wide** (Finding 1) |
| 49 | "Every placeholder row carries one watershed code, and its local code" | N | holds |
| 50 | "So a real-coded `a` never has a placeholder" | B, N | holds |
| 51 | placeholder table, 2 rows, and "That table is for rows with the local code" | T | holds |
| 52 | "The second call is the 4-argument form ... whose codes differ" | R, B | holds |
| 53 | "With an empty watershed code everything is under it" | B | holds |
| 54 | "So this call is never TRUE for a spawning row with no local code" | B, C | holds |
| 55 | confluence rows "no local code" NULL and "`050`" FALSE | C | holds |
| 56 | "and 2,327 have no local code" | N | holds |
| 57 | "another river's code sorts above, with a local code that does too" | N, script SQL | holds |
| 58 | "14 of them with the local code the statement needs" | N, script SQL | holds |
| 59 | "**For a fixture:** use a watershed code of two labels" | B | holds |
| 60 | "**Verified:** 2026-12-30" | log stamps, commit times | **FALSE** for the newest rows (Finding 3) |
| 61 | `research/README.md` row | the file | holds |
| 62 | `CLAUDE.md` "`.frs_stream_guards()` = placeholder ... + unmapped" | R | holds |
| 63 | `CLAUDE.md` "`fwa_upstream` / `fwa_downstream` do not keep these out" | B, T | holds |
| 64 | `CLAUDE.md` "Placeholder segments all carry one code" | N, T | holds |
| 65 | `R/utils.R` "Returns SQL predicates that filter out ... do not drop these" | B, T | holds |
| 66 | script "confluence ... counts on the whole network" (header list) | script | holds |
| 67 | script "in `counts` it is the value taken on 2026-12-29 and 2026-12-30" | N stamps, commit times | **FALSE** (Finding 3) |
| 68 | script "A segment: blue line, measure ... (NA for none)" | script | holds |
| 69 | script "Every placeholder row of the network carries this one code" | N | holds |
| 70 | script "missing and placeholder codes ... `a` is the first argument's segment" | script | holds |
| 71 | script "The statement also asks the second local code" | R, B | holds |

**Total: 71 items** (a table counted as one item is so labelled). 4 FALSE (12, 44, 60, 67),
2 too wide (45, 48), 65 hold.

## Findings

### 1. **[severity: fragile]** `research/fwa_upstream_predicate.md:135-141` and `:151` (items 44, 45, 48)

The table headed "`b` has no local code, `a` has both" is measured from an `a` whose local code is
its watershed code or under it, and does not say so. For an `a` whose local code is outside its
watershed code it is wrong in both directions.

- "another line, same watershed code", upstream 8, says FALSE. Made-up `a` = `100.5` / `100.2`,
  `b` = `100.5` / none on another line: TRUE. On the real network 999 such pairs, from 53 `a` rows,
  answer TRUE (the tributary test reads `a`'s own watershed code as sorting above its local code).
- "a tributary above `a`", upstream 8, says TRUE. Where `a`'s local code sorts above its watershed
  code (made-up `100.5` / `100.7`, `b` = `100.5.3` / none) it is FALSE. On the real network,
  tributaries whose code label puts their mouth above such an `a` are FALSE in 16,379 of 16,379
  pairs (those `b` have local codes; this test does not read them).

The paragraph after the tables ("it compared measures on one blue line, or a tributary's watershed
code with the stream below it") misses the first case too: that `b` is neither.

Why it matters: this is the fact the last fix added ("569 rows ... outside"), and it was carried to
the two paragraphs about fixtures but not to these tables, which speak of any `a` that "has both".

Narrowest correction: head the table "`b` has no local code, `a` has both, its local code the
watershed code or under it:", and cut from the paragraph at `:151` the clause after "did not read
the missing one".

**Rule:** `code-check.md`, "A fixture that cannot reach the failure mode".

### 2. **[severity: fragile]** `research/fwa_upstream_predicate.md:89` (item 12)

"There the tributary test can pass for a pair of equal codes."

The file defines codes as equal or differing within one segment ("its codes **differ** when the
two are not equal"; "Where `a`'s codes are equal"). None of the 569 rows has equal codes, by
construction, so read that way the sentence says something that cannot happen. What is meant, and
measured, is two segments carrying the same codes.

Narrowest correction: "for two segments carrying the same codes".

**Rule:** none.

### 3. **[severity: fragile]** `data-raw/fwa_upstream_checks_423.R:14` and `research/fwa_upstream_predicate.md:3` (items 60, 67)

"in `counts` it is the value taken on 2026-12-29 and 2026-12-30" and "**Verified:** 2026-12-30".

The three count rows the last fix added (569, 172, 0) were first taken on 2026-12-31: the logs are
stamped `2026-12-31T07:49:39Z`, which is also 2026-12-31 in Vancouver.

Narrowest correction: "from 2026-12-29 to 2026-12-31", and "**Verified:** 2026-12-31".

**Rule:** `code-check.md`, "Documentation Staleness".
