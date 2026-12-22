**If we do it:** `research/fwa_downstream_walk.md` says what is true of the code and the database image fresh uses now. **If we never do:** a new downstream walk is written from measurements nobody has checked since October.

`research_check.sh` flags the file for age alone: 1,748 words, no section named for an issue, and a first verified date of 2026-10-21, 62 days before 2026-12-22. Its later sections carry later dates (2026-10-28, 2026-10-29, 2026-11-24).

## What to check

- [ ] "`FWA_Downstream()` (11-argument body)", "What the working table holds" and "Prefiltering a walk by straight-line distance", all dated 2026-10-21: read the installed function body again, and re-derive the Bulkley and province-wide counts. `data-raw/near_river_check.R` and the probes in `planning/archive/2026-10-issue-259-near-river/` made them.
- [ ] "Prefiltering the feature side": whether `frs_network_features()` still sends the SQL the timings were taken from. `data-raw/network_features_prefilter.R` reruns them.
- [ ] "Existence walks": the end-to-end times include reading the arrays into R, and `frs_network_features()` has read without sf since #244 (2026-12-03), so the 41 s and 50 s for SETN may have moved. `data-raw/network_features_exists.R` reruns them.
- [ ] Say which database image each number was taken on. `docker/` moved to GEOS 3.13 in November, and an existing database stays on the old image until it is moved (#335).
- [ ] One `**Verified:**` date for each section, with the oldest first in the header.

A number that has not moved keeps its value and takes the new date. A timing is re-taken on an idle server or left with its old date.
