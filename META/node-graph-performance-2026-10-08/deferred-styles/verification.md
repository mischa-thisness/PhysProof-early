# Deferred graph styles — session 924 continuation

Author: Codex. Checked 2026-10-08. Baseline: the already optimized graph on
`7f3d51d65`, before this continuation. Same public 478-node state and intelligence
fixtures as the parent verification directory; five samples per operation,
headless Chromium, 4× CPU slowdown, and a forced layout after each operation.

| Median milliseconds | Before | After |
|---|---:|---:|
| Filter | 180.7 | 18.5 |
| Selection | 3.3 | 2.1 |
| Full graph render | 764.3 | 751.0 |

Filter time fell another 89.8% in this local comparison. Full-render time is
essentially unchanged at this sample size. These measurements do not establish
physical-phone FPS, a population average, or total page idle CPU.

The experiment isolated writes to already hidden SVG cards: avoiding those
writes reduced layout cost substantially; adding CSS containment or dropping
SVG filters did not show a comparable change. The shipped solution stores
filter opacity, pointer behavior, and selection opacity in each card record,
then applies the latest values before scrolling or keyboard navigation reveals
it. Accessibility selection attributes remain current on every card.

All 22 focused checks pass. New checks cover zero visual writes on hidden cards,
latest filter state on keyboard reveal, and correct cleared-filter styling when
scrolling to previously hidden cards. Build and emitted JavaScript validation
pass. Full local integration passed 8,926 jobs and all six linters via the
repository build wrapper; this remains local evidence, not an independent
exact-commit kernel replay. Smoke output is recorded separately.

`before.html.gz` preserves the exact baseline shell. Decompress it and the
parent directory's `state.json.gz` and `intelligence.json.gz`; the commands in
the parent verification record apply unchanged. Raw timing samples are in
`before.json` and `after.json`. `checks.json` is a separate complete behavior
run. `experiments.json` contains exploratory variants, not extra shipped modes.

## Live verification and keyboard correction

The performance release passed the complete deployment pipeline; see
`performance-release-checks.txt` and `live-graph.json`. Public runtime bytes
match the source and the live filter/End interaction applied the deferred style.

Live navigation exposed an existing Home-key boundary case after a data refresh
at the bottom of the graph. A rebuilt SVG resets the active tab stop to the
first card; Home must reveal and focus that card even when its index is already
current. The added regression fails on the published shell in
`keyboard-regression-before.txt` and passes with the correction in
`keyboard-checks.json` (23 checks). The followup also passes emitted JavaScript
validation and all hard dashboard smoke assertions. Its timing samples ran
during deployment and are not a replacement matched performance comparison.

Final source: `23f55276473459cb8f6e254bb9e7b3355ff48bdf`. The separate release
checkout passed 23 graph checks, smoke, emitted-JavaScript validation, and the
8,926-job local wrapper build (`isolated-*` receipts). `isolated-source.json`
records the concurrent-edit correction and cache reuse explicitly. Public bytes
and Home/End behavior match the source (`isolated-live.json`).

The keyboard release passed 16 production browser checks and 11 API routes.
Its initial final gate found the isolated activity history stale at session 921.
After preserving the already-published canonical activity log and running the
complete data refresh funnel, the full-tier check passed with zero findings
(`final-freshness.txt` and `.json`). `activity-snapshot.json` records the input;
`keyboard-release-checks.txt` preserves the first failure and its remedy.
