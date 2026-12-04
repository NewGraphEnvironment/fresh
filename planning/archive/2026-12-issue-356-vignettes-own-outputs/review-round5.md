## Checklist read

- /tmp/fresh356/ck/round4_fix.diff and planning/active/review-round4.md (the finding it answers).
- Every sentence of the new "Matching fwapg" paragraph checked against data-raw/logs/channel_width_317/summary.csv (parity: group_rows_with_inputs 11334, fresh_equals_fwapg_formula 11334, fresh_differs_fwapg_formula 0, group_exact 3445, group_near 10649) and research/fwapg_channel_width.md (11,337 MODELLED rows, 11,334 with both group-max inputs; fresh reproduces the formula on all 11,334; 3,445 exact, 10,649 within 5%).
- R/frs_channel_width.R roxygen against man/frs_channel_width.Rd: same text, markup differences only (\code{}, \%).
- Prose of the H3s under `## Mechanisms` in /tmp/fresh356/ck/code-check.md, headings per /tmp/fresh356/ck/index.

index, diff and changed files read from file.

## Clean

No issues found. "On the Bulkley group's 11,334 MODELLED rows with inputs, fresh's width equals that formula's on all of them" is scoped to the group and to rows with inputs, and matches 11334 equal / 0 differ. "Against the widths fwapg stores there, 3,445 match exactly and 10,649 lie within 5%" matches group_exact and group_near. Round 4's finding (unscoped "every row") is resolved. No Mechanisms heading applies: none.
