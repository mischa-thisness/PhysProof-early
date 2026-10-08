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
