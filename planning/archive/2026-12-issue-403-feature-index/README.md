# The feature index on the finder's table, and the downstream walk's record re-verified (#403)

## Outcome

Two batches. `frs_feature_index()` failed on the table `frs_feature_find()` writes, because that table carries no watershed codes (#402). It now takes each feature's codes from the stream segment the feature lies on, without changing the caller's table, and says how many features can only be matched on their own blue line. With no ID column it indexes by row position, as the help said, and it refuses a table it cannot read before it drops an old output. For a table that carries the codes and an ID the statement is the one it always sent, frozen in a test.

`research/fwa_downstream_walk.md` was re-verified (#399): `data-raw/fwa_downstream_counts_399.R` keeps a query for each count, and the two timing scripts read the walk's SQL again. Each section says what was taken again and when. The timings stay at their October dates, because the server was too busy to time anything.

What it taught:

- A looked-up `ltree` code is often a pointer into the network table's TOAST storage. A join that carries it reads it again for every pair, so writing it out once (`::text::ltree` inside a subquery kept in place by `OFFSET 0`) matters at watershed-group size. A test on a small group cannot show this.
- `fwa_downstream()` has three forms, and the one that takes only codes has a body of its own. What the research file says of the others does not hold for it.
- The review found no fault in the lookup's answers. It found one slow join, one silent case (a feature on a segment with no local code) and a run of sentences wider than their evidence, several of them written by the round before. Listing every claim and checking each ended that; rewording did not.

## Measurement

- BULK, 32,472 segments and 3,889 observations: looked-up codes carried as they are ran past a 60 s limit where a table with the codes took 8.6 s. Written out once, the lookup takes 1.1 to 1.4 times as long as the table with codes, on a busy server, and no segment's array differs in either direction.
- 238 of BULK's 358 side channels (edge 1100) have no local code. A feature on one is matched on its own line only, which the message now counts.
- The 17.8 km jump the research file used to give did not reproduce. From rows with a local code the longest is 1.8 km; rows without one jump up to 124 km. The file now says so and names no cause as shown.
- Tests: fresh 1,001 on the branch and 991 on `main`, no failure, 7 skips each. link 1,822 on each side, no difference. The mutation sweep catches 23 of 23.

## Evidence

- `data-raw/logs/fwa_downstream_399/`: a tsv per section of the counts script, the installed function's body, and the repaired scripts' walks
- `review-round*.md` and `review-verdict.md` here: four rounds, the last two listing 154 claims
- `research/fwa_downstream_walk.md`

Closed by: the pull request for branch 403-backlog-move-19-the-feature-index-on-the
