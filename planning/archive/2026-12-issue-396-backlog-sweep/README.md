## Outcome

Backlog sweep of 2026-12-22, run as planned work and built on 2026-12-23. It placed all 34 open issues of its frozen set: seven had no place before it. Two moves were added: move 17 (#398), fish observations and the break finder's arguments (#390, #394) and a second checkout's `docker compose` (#389), which waits on move 12; and move 18 (#387), retiring the internals link used to call, which waits on a link release now that move 14 has merged (PR #388, 2026-12-23, while this pass was in review; `planning/backlog.md` says so). #391, #392 and #393 went on the gradient track, and #257 was recorded as closed. No issue was closed by the sweep. #399 was filed for `research/fwa_downstream_walk.md`, whose oldest sections are two months old; the next sweep places it. On the owner's answer the `in-flight` label came off #322 (move 5), since nothing carries its second pull request, so move 5 is the next free move. #389's and #390's bodies each had one wrong sentence corrected.

The review was four rounds over prose and ended on an enumeration (`review-verdict.md`). What it found had one shape: a sentence that restated a source more widely than the reading behind it, or from an older version of it. Three of the ten findings sat inside an earlier round's fix, and cutting the sentence ended each. It also found that two timing scripts, `data-raw/network_features_prefilter.R` and `data-raw/network_features_exists.R`, capture their SQL from a function `frs_network_features()` stopped calling with #244; #399 says so.

`backlog_edits.patch`, `umbrella_17.md` and `research_issue.md` are the drafts; the patch is as drafted before the review, and the filed issues and `planning/backlog.md` are current.

Closed by: the pull request for branch 396-backlog-sweep-2026-12-22
