## Outcome

`frs_cluster()` no longer keeps a habitat cluster at the mouth of a top-level river because of spawning on another river (#428, the owner's answer (a)). Within `confluence_m` of a mouth the upstream check also tries the parent stream; on a watershed code of one label that was the empty code, which every code lies under. The step is now tried only on a code of two labels or more: one line in `.frs_cluster_up_pred()`, which writes the check for both directions and for known spawning. What was learned is in `research/fwa_upstream_predicate.md`: a parent code is not always a parent stream. On the coast and in some other places no stream carries it, and there the step can still reach another river. That wider case is #438, found by the review, with its counts.

## Measurement

- **LFRA on link's `default` and `bcfishpass` bundles, before and after:** no habitat flag changed (26,335 and 27,503 segments; 9 and 7 species). Four clusters each of bull trout, chinook, coho and steelhead start at a mouth on a one-label code. The parent step was TRUE for all of them, and the first call keeps each of them without it.
- **Frozen statements:** one line added in 7 places, and the record with it removed is `identical()` to the old one.
- **Two rivers within 1 m,** where one cluster could touch both: none in six of the seven groups, one place in LSKE.
- **Wider case (#438):** 32,893 segments at a mouth have a parent code no segment carries, against 3,754 on a one-label code.
- **Suites:** fresh 1,040 tests, none failing. link 2,011 tests against fresh `main` and the branch, no regression.
- **Wrong turns:** the first guard text said the step ran "only where there is a parent", which is false on the coast. Two attempts to name the rivers it misses were false too, so the text now says what the code does. The comparison script first stopped at its first query, because R matched an argument named `s` to one named `sql`.

## Evidence

- `data-raw/logs/cluster_confluence_428/`, written by `data-raw/cluster_confluence_link_428.R`
- `data-raw/logs/fwa_upstream_423/confluence.tsv`, written by `data-raw/fwa_upstream_checks_423.R`

Closed by: the pull request for branch 428-frs-cluster-can-count-spawning-on-anothe
