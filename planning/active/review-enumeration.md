# Enumeration after round 3 (fresh#323)

Round 3 found a defect inside round 1's fix: the `@param range_mode` line kept the pre-fix definition of `"overlap"`. Mechanism, from rounds 1 and 3: a definition or scope stated in several places, with an edit reaching only some of them (round 1: two measures naming one boundary assumed equal; round 3: copies of a definition and of a function's scope left behind).

Candidate set, by construction: every shipped prose line the branch adds or changes. `git diff -U0 17b17718 -- R/ NEWS.md CLAUDE.md vignettes/` filtered to added lines: 225 roxygen lines and 19 comment lines in `R/`, three NEWS bullets, three CLAUDE.md lines, two vignette lines. Each read against the code it describes, 2026-12-03.

| where | claim | verdict |
|---|---|---|
| R/frs_cluster.R `@param connect_extra` | columns, lfid condition, never written, phase-1 protection in "both" regardless of `connect_extra_upstream` | holds (`p1_extra` built on `has_extra` alone) |
| R/frs_cluster.R `@param connect_extra_upstream` | upstream mode and the upstream half of "both"; downstream always | holds (`extra_up`, `p2_extra`) |
| R/frs_cluster.R comments (4) and `.frs_cluster_up_pred`, `.frs_cluster_extra` docs | EXISTS not join; text unchanged without extra | holds (SQL baseline green) |
| R/frs_habitat.R `frs_habitat_connect` description | rearing check needs `cluster_rearing` | **short**: also needs the species' `params` to carry rules (the loop skips it otherwise). Fixed, scoped to the rearing clause only (the bucket pass needs no `params_fresh` row) |
| same | spawning check needs `requires_connected` | **short** (round 3): also `cluster_spawning`. Fixed |
| same, "Known spawning" section | trigger only; rearing cluster alone; indicator values | holds (`.frs_truthy_sql`) |
| same, bcfishpass paragraph and three differences | which species and blocks; min(); access; coho | holds (round 3 read bcfishpass 7bafb952) |
| same, `@param` table, known, known_col, known_species, known_upstream, range_mode, `@return` | columns required; empty table no-op; NULL defaults; invisible conn | holds (code, tests) |
| R/frs_habitat.R `.frs_run_connectivity` doc | seven formals, link pins them | holds (test) |
| R/frs_habitat_overlay.R "Range rules" | three rules; not nested | holds; overlap wording made exact |
| R/frs_habitat_overlay.R `@param range_mode` | overlap definition | **stale** (round 3): fixed, exact wording |
| R/frs_habitat_overlay.R `@param bridge` | rule is `range_mode` | holds |
| R/utils.R `.frs_range_pred` doc | overlap definition; ~half of boundaries, up to ~9 mm | holds (ADMS 3,692 of 7,313, 4.1 mm; round 3: 50% of 3,124,152, 9.27 mm); wording made exact |
| R/utils.R `.frs_truthy_sql`, `.frs_known_segments` docs | values; columns; distinct rows | holds |
| NEWS #219 bullet | `frs_habitat_classify()` also loses BT rearing | **wrong** (round 3): classify runs no clustering. Fixed |
| NEWS #178 bullet | overlap definition | wording made exact |
| NEWS #189 bullet | "every default sends the same SQL" | **wrong** (round 3): the bundled CSV changes `frs_habitat()`'s defaults. Fixed to "given the same parameters" |
| CLAUDE.md (3 lines) | connectivity step exported; `.frs_run_connectivity` pinned | holds |
| vignette (2 lines) | spawning floor 0 by default as in bcfishpass | holds (CSV, data-raw) |
| link#573 body | overlap definition | wording made exact (edited) |

Copies of the overlap definition, all now one wording: overlay Range rules, overlay `@param range_mode`, `.frs_range_pred` doc, NEWS, link#573. Nothing in the set sits above its source.

## Corrected after round 4

Round 4 found two rows above marked "holds" that hold only for `cluster_direction = "both"`, the direction every connect fixture used: `@param known_species` and `@param known_upstream` of `frs_habitat_connect()`. Under `"upstream"` (the default when `cluster_direction` is empty) a species left out of `known_upstream` takes no trigger; under `"downstream"` it takes only the downstream check. The same scope sat unqualified in the bcfishpass recipe paragraph and the NEWS #189 bullet. All four now say it; a fixture with `cluster_direction = "upstream"` pins the upstream case (`test-frs_habitat_connect.R`); the downstream case needs the real FWA trace and is pinned in `test-frs_cluster.R`.

Second pass over the set, on that axis: every added roxygen line and NEWS bullet that names or implies a parameter the fixtures held fixed (`cluster_direction`, the parent-segment `lfid` arm, `species_col`). Ten lines name one: `@param connect_extra` (lfid condition: holds, `cols_need`), `@param connect_extra_upstream` (upstream mode and half of "both": holds), `frs_habitat_connect()`'s description of the rearing check (holds for every direction), the four corrected above, the `.frs_cluster_up_pred` and `.frs_cluster_extra` docs (direction-neutral: holds), `@param bridge` and the overlay's Range rules (no direction or lfid dependence: holds). The overlay's `species_col` is not used by `.frs_known_segments()`, which reads `species_code`, as `@param known` says: holds.

## Corrected after round 5

Round 5 found two defects inside round 4's fix and one more on the same axis. The sentences were cut, not reworded a third time:
- `@param known_upstream`: "(the default when `cluster_direction` is empty)" cut. The fallback fires only on `NA`, and `read.csv()` reads a blank cell as `""`; that pre-existing defect is fresh#349.
- The bcfishpass recipe paragraph: the claim that the lists "reproduce" bcfishpass for species clustered in both directions "as the bundled parameters cluster every species" (they cluster 6 of 12) is cut. It now says the second example sets those lists with `range_mode = "contain_round"`, bcfishpass's join, and calls the three listed differences the ones "no argument removes", which is what they are (overlapping negative rows, access, coho known rearing), rather than "remain", which implied a complete list under any settings.
- NEWS #189: the reproduction claim and its qualifier cut; it states which species and check bcfishpass reads known spawning in.

Every remaining prose line was walked by round 5 against every parameter the new code branches on (`range_mode`, `bridge`, lfid, `connect_extra`, `connect_extra_upstream`, direction including `NA`, `known`, `known_species`, `known_upstream`, `cluster_rearing` and rules, an empty `sp_known`, `known_col`, indicator values): no other line depends on one without saying so.

## Corrected after round 6

Round 6 found a sentence about the trigger's reach false for a species with a spawning check (SK under the defaults): the trigger goes only to the rearing cluster, but the spawning and bucket checks run after it and read the `rearing` it leaves. Axis: what `known` can change downstream of the check it is passed to. Candidate set, every shipped sentence about what the trigger affects (`grep -n "trigger\|never written\|without being written"` over R/, NEWS.md, CLAUDE.md), 7:

| where | claim | verdict |
|---|---|---|
| `frs_cluster()` `@param connect_extra` | rows count without being written into `label_connect` | holds: `frs_cluster()` only clears `label_cluster` |
| connect description, "trigger only" | `spawning` never written; reach not reported as modelled spawning | **too wide**: a later `spawn_connected` promotion can set it on thresholds. Now "the trigger never sets `spawning` itself" |
| connect description, "reaches the rearing cluster alone" | later checks read modelled habitat | **wrong** (round 6). Now says the later checks read the rearing it leaves, and can keep or add spawning |
| `@param known` | NULL is the step as `frs_habitat()` runs it; empty changes nothing | holds (baseline; test) |
| NEWS #189 | "never written into `spawning`" | **too wide**, same as row 2. Reworded |
| CLAUDE.md, Key Patterns | known spawning reaches the rearing cluster as a trigger | holds (no exclusivity claim) |
| example comment | sets bcfishpass's lists | holds |

## Cut after round 7

Round 7 found round 6's rewording wrong on three axes: a spawn rule's `requires_connected` can name `spawning` (the generic arm then never reads `rearing`); the bucket check reads `spawning`, not `rearing`; and `spawn_connected` promotes only on the waterbody arm (an L or W rear rule). The paragraph had been found short twice, so it is cut to what holds by the code's own definitions: known spawning counts "for the rearing cluster check, and for no other"; "the trigger never sets `spawning` itself; the checks that run after the rearing cluster read the habitat it leaves". The spawning clause of the description (found short in round 3 and again here, "spawning not connected to rearing") now reads "spawning loses `spawning` where its spawn rule's `requires_connected` check fails (when `params_fresh` sets `cluster_spawning`)". NEWS #189 likewise.

Final walk of the whole `frs_habitat_connect()` roxygen block and the three NEWS bullets, sentence by sentence, against the function body (2026-12-03, after the cut): description (rearing, spawning, bucket clauses: each conditioned by the code's own test); trigger paragraph (rearing check only, never sets `spawning`); matching and indicator values (`.frs_range_pred`, `.frs_truthy_sql`); bcfishpass paragraph (facts verified in round 3; the example's settings; three differences no argument removes); each `@param` (direction cases for `known_upstream` from round 4, blank-cell default cut in round 5); `@return`; examples. No sentence makes a claim whose truth depends on a parameter value it does not name.

For the owner: the passages cut rather than reworded a third time are the bcfishpass "reproduces it" sentence (round 5), the trigger's downstream effects (round 7) and the spawning clause's "connected to rearing" (round 7). If the exported page should describe how a kept rearing cluster carries into the spawning and bucket checks, that wants a sentence per arm (generic `requires_connected: rearing`, generic `: spawning`, waterbody with `spawn_connected`), written from the code.

## Cut after round 8

Round 8 found the spawning clause short a third time: the code applies the first spawn rule carrying `requires_connected` to all of a species' spawning, and on the waterbody arm tests nearness to a qualifying waterbody whatever that rule names. The clause and the bucket clause beside it are cut: the description names the rearing check, which the trigger is about, and says the spawning and bucket checks the rules and `params_fresh` call for run after it, as in `frs_habitat()`. Those checks are unchanged by this branch; describing them is left to their own documentation (for the owner, with the round 7 list above).

## Corrected after round 9

Round 9 (on the original text, not a fix): the connect page said only `1`, `t` or `true` count, but `.frs_truthy_sql()` ignores case and surrounding whitespace. Every copy of the indicator claim (`grep` for the values over R/ roxygen and NEWS): the overlay's (pre-existing, says case and whitespace insensitive: holds), `.frs_truthy_sql()`'s (holds), the connect page's (fixed to match). NEWS bullets of this release state no indicator values.

## Cut after round 10

Round 10 found round 9's indicator sentence over-stated: one-argument `trim()` strips spaces only, and a numeric `1.0` reads as `'1.0'`. Found short twice, so cut to a cross-reference true by construction: an indicator counts exactly where `frs_habitat_overlay()` would set the flag, both reading it with `.frs_truthy_sql()`. That helper's own doc now quotes its expression, probed on the local fwapg (integer `1` -> `'1'`, TRUE -> `'true'`, numeric `1.0` -> `'1.0'`, `'1\t'` not matched). The overlay's own roxygen ("case + whitespace insensitive") and a NEWS entry from an earlier release carry the same over-statement; both predate this branch and are left for the owner.
