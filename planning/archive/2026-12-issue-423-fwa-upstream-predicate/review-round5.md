## Checklist read

- `index` in the codecheck folder (headings, by search).
- `code-check.md`: the prose of every heading under `## Mechanisms`, table rows skipped. No other section or language file: the diff is prose and script comments.
- `diff_r4`, `research/fwa_upstream_predicate.md` whole, `data-raw/fwa_upstream_checks_423.R`, the three logs (`truth`, `confluence`, `counts`), both saved function bodies.
- R code behind the file's claims (`frs_cluster.R`, `frs_habitat.R`, `frs_barriers_minimal.R`, `frs_network_features.R`), `findings.md` / `progress.md` for the probe date, and read-only queries on the local fwapg.

index, diff and changed files read from file

## Enumeration

Key: body = saved function SQL; log = tsv row; R = package code; query = read-only query.

### Set 1: sentences changed by HEAD

| # | first words | checked against | verdict |
|---|---|---|---|
| 1 | script: "in `counts` it is the value measured when..." | R code, `counts.tsv` stamps | holds |
| 2 | script: "The script writes the logs, then stops..." (reflow) | `write_log`, final `stop()` | holds |
| 3 | "**Verified:** 2026-12-31" | log stamps (UTC) | holds |
| 4 | "The rules below are the function bodies' and hold for any codes." | items 9 to 42 | too wide for a missing local code (Finding 2) |
| 5 | "The tables, and the consequences drawn from the rules, take each local code..." | every table row | FALSE for one confluence row (Finding 1) |
| 6 | "569 rows of the network have a local code that is not..." | query: 569; 172 self-upstream, all 172 among them | holds |
| 7 | "two lines carrying one pair of codes are mutually upstream..." | body, logs | holds under the premise |
| 8 | "where `a`'s codes differ, the same watershed code needs..." (across blue lines) | body | holds under the premise |
| 9 | "With the default `tolerance`, a single segment..." | body, R | holds under the premise |
| 10 | "The suite was run (2026-12-31)..." | findings "Phase 2 (2026-12-31 UTC)", commit times | holds (date in UTC) |

### Set 2: rule sentences

| # | first words | checked against | verdict |
|---|---|---|---|
| 11 | "`FWA_Upstream(a, b)` asks whether..." | body | holds |
| 12 | "...its codes **differ** when the two are not equal." | body, NULL case | too wide (Finding 2) |
| 13 | "The 8-argument call reaches the 10-argument..." (with "The rule is in...") | body | holds |
| 14 | "Where `a`'s codes are equal, `b` is upstream when..." | body | holds |
| 15 | "`<@` is descendant **or equal**, so..." | body, incl. a pair outside the watershed code | holds |
| 16 | "Where `a`'s codes differ, `b`'s watershed code must..." with both bullets | body | holds |
| 17 | "segments built with `localcode_ltree = wscode_ltree`..." | body | holds |
| 18 | "A segment that must be excluded by this form..." | body | holds in its paragraph's context (`a` with equal codes) |
| 19 | "The form reads no measure..." | body signature | holds |
| 20 | "So `.frs_distance_filter()` handles one blue line by measure..." | R | holds |
| 21 | "`b`'s watershed code must be under `a`'s." | 11-argument body | holds |
| 22 | "`a`'s codes equal: `b` is on another blue line, or..." | body | holds |
| 23 | "A segment on another blue line with **both** codes equal..." | body and its comment | holds |
| 24 | "So is one on another blue line with `a`'s watershed code and no local code." | body, log | holds |
| 25 | "the same blue line, at `a`'s measure plus..." | body, query | holds where `a`'s codes are both there (Finding 2) |
| 26 | "a tributary: `b`'s watershed code sorts above..." | body | holds |
| 27 | "the same watershed code with a strictly larger local code. This reads no blue line..." | body, log | holds |
| 28 | "So across blue lines this is **not** the 4-argument rule." | body | holds |
| 29 | "A tributary counts as upstream of a mainstem position..." | body, log | holds |
| 30 | "Only the same-blue-line test changes." (with the column headers) | body, both branches | holds |
| 31 | "`include_equivalents` does not lift the exclusion..." | body, log | holds |
| 32 | "With `tolerance = 0` a segment with both codes..." | body | holds |
| 33 | "`frs_barriers_minimal()` passes 1 m by default..." | R | holds |
| 34 | "A row with no local code (328,961...) or a placeholder..." | logs | holds |
| 35 | "\"Line\" is a blue line. Upstream, `b` is..." | body | holds |
| 36 | "Where the longer form answers TRUE with a local code missing..." | both bodies, both directions | holds |
| 37 | "Every placeholder row carries one watershed code...; no blue line holds both..." | `counts.tsv` | holds |
| 38 | "So a real-coded `a` never has a placeholder..." | bodies, logs | holds |
| 39 | "That table is for rows with the local code." | logs | holds |
| 40 | "`subpath(wscode, 0, -1)` on a one-label code..." (with the SQL block) | query, `.frs_cluster_up_pred()` | holds |
| 41 | "The second call is the 4-argument form with `a` = (empty...)" and "With an empty watershed code..." | body, R | holds in the section's one-label context |
| 42 | "So this call is never TRUE for a spawning row with no local code..." | body, log | holds |
| 43 | "3,754 segments in 35 watershed groups..." (with the 7 and 28 group split) | `counts.tsv`, script SQL | holds |
| 44 | "These count segments that pass the measure test..." | R `cluster_minimums`, `confluence_m = 10` | holds |
| 45 | "use a watershed code of two labels or more, or keep..." | body, log | holds |

Total: 45 items (10 changed, 35 further rule or supporting sentences).

Private-text check on the diff: none found, searched for host names, ports, local env files, tunnels, home paths and URLs.

## Findings

Two, both low.

### 1. The premise says the tables hold only codes under the watershed code; one table row does not

- **Where:** `research/fwa_upstream_predicate.md`, lines 9 to 11 against line 202.
- **What is wrong:** row 202 is spawning `900.100000` / `050`. `050` is neither `900.100000` nor under it.
- **Why it matters:** a fixture builder is told every table takes such codes, so may read this pair as an ordinary segment. It is one of the premise's exceptions. Its FALSE comes from a local code that sorts below the watershed code, which under the premise cannot happen.
- **Narrowest correction:** cut line 202. `confluence.tsv` keeps the case, and the prose above the table still states the local-code condition.
- **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies".

### 2. "Rules hold for any codes" plus "differ = not equal" gives the wrong answer for a missing local code on `a`

- **Where:** `research/fwa_upstream_predicate.md`, line 7 and line 9, with the bullet at line 67.
- **What is wrong:** line 7 says codes differ "when the two are not equal". A missing local code is not equal to the watershed code, so the premise sends such an `a` to the "codes differ" bullets. The first of them says a segment on the same line above is upstream. The body returns FALSE: `a`'s two codes are neither equal nor unequal in SQL, so no branch matches (`truth.tsv` "first has no local code, same line above"; re-queried, also FALSE with `include_equivalents`).
- **Why it matters:** a fixture with a no-local-code `a` built from the rules expects TRUE. The table at line 147 says FALSE, so the file contradicts itself under that reading.
- **Narrowest correction:** line 7, "and its codes **differ** when both are there and are not equal."
- **Rule:** `code-check.md`, "Zero-length, empty, and unset are three different things".
