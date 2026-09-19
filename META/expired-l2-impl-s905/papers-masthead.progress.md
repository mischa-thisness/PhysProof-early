# papers-masthead (prop-2026-08-19-001), option B: progress

Status: DONE, not committed. Diff: `papers-masthead.diff` (2 files, +218/-2).
Worktree: `.claude/worktrees/wf_89134ad6-d22-1`, based on fda369a56 (8b0a50c80 is an ancestor; neither target file differs from main 3c3337b47).

## What landed
- `dashboard/src/lib/satellite-chrome.js`: `PAPER_SHORT_CSS`, injected after `CHROME_CSS` for section `paper` | `pillar` only. Every selector is boosted with `html body`. Scoped `@media screen and (max-width:1023px) and (max-height:500px)`. Rules follow the final_plan, with option B: dateline and disclaimer 12px/1.4, disclaimer `margin: 8px 0 0; padding: 6px 10px`. `.pp-sat-mast` is untouched.
- `tests/dashboard-mobile-audit.js`: report-only `paperFold` per row (title-block bottom, first-prose top, both as px and as a fraction of innerHeight, plus `aboveFold`). Also a `report.paperFold` roll-up with `gated:false` and findings, a per-route `PAPER_FOLD` first-prose map (a missing selector gives null plus a finding, never 0), and 16 paper/pillar routes declared `'none'` in CHROME. Nothing was added to the gate block.

## Deviations (each measured)
1. `div.byline, div.affil`, not `.byline, .affil`. The literal rule reaches `p.byline` on /objectivity-geometry and /einselection-coarse-grained. There, inline `<code>` fell from 11.5 to 10.7px, and both routes went from clearing the 11px compact-type floor (the harness gates on it) to failing it at all 3 landscape viewports. That is 6 new gate findings. Cost of the fix: einselection gains 42px instead of 72px.
2. The disclaimer's "margin 8px" is read as `8px 0 0` (the original rule is `22px 0 0`). A literal `margin:8px` would also inset it 8px left and right.
3. The paperFold title block also counts `.disclaimer` in the fallback list (plan: .dateline/.affil/.byline/h1.subtitle). The 8 header-less papers carry the same disclaimer that sits inside header.masthead on the other 8.
4. /extractable-fraction and /p-vs-np stay declared `'#pp-sat-mast'` (added by another seat after the verdict). Only the undeclared routes were added as `'none'`.

## Measured (working-tree Worker bundle run under node, CSP self-only, 57 landscape rows)
/awareness first prose: 789/811/811 -> 541/558/541 (844x390, 740x360, 932x430). The before-values equal the verdict's. Rows starting on the first screen: 2 -> 11 of 57. Full table: `papers-masthead-verify/fold-table.txt`.

## Verification: all pass on final; every test fails on pre-change code; 16/16 mutants caught
T1a–T8, see `papers-masthead-verify/final-verdict.txt` and `mutants-verdict.txt`. The final source rebuilds byte-identical (md5 1a58156b) to the bundle that was measured. The kit scripts hardcode the scratchpad and worktree paths; adjust `P`/`WT` to rerun.

## Residual (not fixed, reported)
- A 12px disclaimer puts its 0.88em inline code at 10.6px on 7 pages that were already under the 11px floor. The datelines already carried the same 10.6px code on 11 papers. No route newly crosses the floor (T8).
- validation-as-proof is unchanged (665): body padding +10 cancels p.eyebrow margin -10.
- Five 11px datelines rise to 12px (cyclic-universe and the pillar papers), per the literal option-B size.
- Pre-existing and outside this unit: /objectivity-geometry renders zoomed out (innerWidth 1055 on an 844px device), so the harness's overflowPx=0 there is a blind spot. /validation-as-proof at 1280 trips the 'none' falsifier (sticky 560px nav.toc).

Step 4 (deploy and the prod re-measure) was skipped per instructions.
