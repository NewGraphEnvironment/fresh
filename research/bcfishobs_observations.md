# What a rebuild of bcfishobs's observations changes

**Verified:** 2026-12-22 · **Issues:** fresh#334, fresh#357 · **Produced by:** `data-raw/logs/bcfishobs_load_334/compare.R`, on two runs of bcfishobs's `sql/process.sql` against one source table and on an older local database; the SQL read at bcfishobs dd9a5e5

- **Read `bcfishobs.observations`.** `process.sql` fills that table alone. `fiss_fish_obsrvtn_events`, `fiss_fish_obsrvtn_events_vw` and `fiss_fish_obsrvtn_unmatched` are created and stay empty (fresh#390).
- **A rerun moves observations.** Two runs on one source shared 375,958 observations, and 2,386 (0.6%) had another blue line or measure. `process.sql` keeps one nearest segment per blue line, ordered by distance alone, and two segments that meet at a vertex are often equally near. The one kept gives the line its measure and `waterbody_key`, so a lake or wetland observation can land on another line. All 2,386 are such ties, or ties between two lines.
- **A rerun can lose or gain a row.** The matches numbered 375,965 in both runs, and 375,959 and 375,963 were stored. The final insert calls `FWA_LocateAlong()` in its select list, so a measure that function cannot place gives no row.
- **`observation_key` mostly survives a new edition of the source.** It hashes eight source columns. Of 375,962 observations in the older database, 1,769 keys (0.5%, all `FDIS Database` records) are not in the December 2026 source. The type `bcdata` gives the UTM columns does not change it: equal on all 382,527 rows as integer or numeric.
- **So** a difference of this size between two databases says nothing about the loader, and a stored blue line and measure for an observation is not a key.

The ties are drafted for upstream in NewGraphEnvironment/bcfishobs#3.
