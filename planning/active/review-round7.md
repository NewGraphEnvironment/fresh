## Checklist read

`code-check.md`, `code-check-r.md`, `code-check-spatial.md`, `code-check-shell.md`, `code-check-infra.md`, `code-check-python.md`: the headings, index only, as the repo's `CLAUDE.md` carries them; no full text was opened.

Reviewed as of commit 2f1d6f23, that commit alone; line numbers are that commit's.

## Clean

No issues found.

## Enumeration

28 entries, in the three parts the brief sets. "R/…" is `R/frs_barriers_minimal.R` and "man" its help page. review-round6.md, which the commit also added, is a record and is not listed.

### (1) What commit 2f1d6f23 added or changed: 8

| where | claim or code | verdict |
|---|---|---|
| R/…:47-49 | each barrier gets the codes of the segment holding its measure | held: 5,647 of 5,647 random barriers that a segment holds; one that none holds gets none |
| R/…:48 | "the upper one where two do" | held: 1,175 of 1,175 random barriers that two segments hold |
| R/…:66 | `s.downstream_route_measure DESC, s.linear_feature_id` | held: with `DESC` taken out, the same 1,175 come out wrong and the tributary's barrier is lost again |
| man:63-65, 82 | the same three places | held: `devtools::document()` leaves `man/` unchanged |
| progress:123 | "each the codes of a segment holding its measure" | held as worded: it no longer says which of two. The counts add up (11,923 + 7 = 11,930); not run again on the shared database |
| progress:124 | round 6: 34 entries, one fragile place, in round 5's example | held: 16 + 11 + 7, one finding |
| progress:124 | it took the lower one's codes, against fresh's own rule | held: the old order run here; the rule is in part (2) |
| progress:124 | it takes the upper one now; round 7 reads that change alone | held |

### (2) Copies elsewhere of which segment holds a measure: 10

| where | rule | verdict |
|---|---|---|
| R/frs_aggregate.R:33-41, 168-187, man/frs_aggregate.Rd | highest start, then lowest id, half-open range | the same; 0 of 6,360 random barriers differ |
| R/frs_habitat.R, `.frs_enrich_breaks(parent = TRUE)` | a segment ends where the next one starts | the same wherever a segment holds the measure: 0 of 5,647 differ, run here. In a gap it gives the segment below, where the example gives none; the comment claims nothing there |
| R/frs_habitat.R, `.frs_enrich_breaks()` default arm | any segment holding the measure, in no fixed order | states no choice between two; does not contradict |
| R/frs_feature_index.R:293-320 | that of `.frs_enrich_breaks(parent = TRUE)` | the same |
| R/frs_network.R, frs_network_upstream.R, frs_network_downstream.R, frs_network_prune.R, frs_waterbody_network.R | the highest start at or below the measure | the same |
| R/frs_watershed_at_measure.R:177-181 | `downstream_route_measure <= measure` | does not contradict |
| data-raw/vignette_shared.R:84-94 | highest start, then lowest id | the same |
| research/fwa_point_snap.md:26, 111-130 | the tie rule; overlaps all under 1 cm, each start in exactly one other segment | the same; "two" in the comment is right |
| CLAUDE.md:351 | the higher start, then the lower id | the same |
| NEWS.md:121 | the highest start, then the lowest id | the same |

### (3) The help's example, run as written: 10

The text was taken from the help page by `tools::Rd2ex()`. Only the three table names were changed, to probe tables. The first case runs all of it between connect and disconnect, `frs_break_find()` included, on made-up lines with geometry. That function names the network in its own SQL, so the name was pointed at the probe table there too.

| case | result | verdict |
|---|---|---|
| round 6's case: line 1 `100.2` to 500.005 m and `100.3` from 500 m, the tributary `100.3` joining at 500 m; segments stored in both orders | the finder writes 500 m and 100 m; codes `100.3` and `100.3`; "Reduced 2 -> 2" both times. In round 5's order: "2 -> 1" both times | held |
| a measure two segments hold, at the upper one's start and inside the overlap | the upper one's codes | held |
| the lower one's end, which its half-open range leaves out | the upper one's codes | held |
| a measure one segment holds | its codes | held |
| a measure none holds: at a segment's end, in a gap, at the line's top, on a line with no segment | no codes; each is kept by the reduction | held |
| two barriers at one position | both get the same codes | held |
| two segments with one start | the lowest id | held |
| the hand-made cases above, segments stored in reverse | identical rows | held |
| 60 random networks, 6,360 barriers (1,175 in two segments, 4,472 in one, 713 in none), duplicates among them, storage shuffled, against an answer worked out in R | 0 wrong | held |
| the measure's type: `numeric` from the finder, `double precision` in the network, joined back on `by` | every held barrier found its row | held |

The probe tables were dropped.
