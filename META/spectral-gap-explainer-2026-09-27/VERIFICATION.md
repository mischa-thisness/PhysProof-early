# Preview verification — 2026-09-27

Status: local interactive preview verified; no production deployment or new
Lean theorem claimed. The main dashboard, proof counts and Atlas were not
modified by this work.

- JavaScript extracted from the page passes `node --check`.
- Independent mathematical review verified the proposed diagonal pair,
  shared maximal domain and sufficient block inequality. This is reasoning
  review, not kernel verification.
- All eight chapter/depth combinations render their intended explanations.
- Manual reveal advances the tail; animated reveal reaches 24 tail pairs,
  displaying the smallest illustrated value as 0.042 (rounded 1/24).
- Animated coupling moved from 0.57 to 2.65 and changed the verdict from the
  passing inequality to inconclusive. Pause control was exercised.
- Passing preset: a=1, b=4, epsilon=0.5, gamma=0.5; determinant margin 1.500.
- Inconclusive preset: epsilon=2.2, gamma=0.5; no gaplessness claim.
- Cutoff keyboard End selects N=12 and resets the reveal. Home selects N=1;
  manual stepping remains usable.
- Still-frames checkbox disables continuous playback while preserving
  controls. System reduced-motion support is wired to the same branch;
  the test machine's system preference itself was not changed.
- At width 320px, both scenes at intuitive and postgraduate levels had
  document width 320px and no overflowing buttons, selects, plots or equations.
- Desktop and phone layouts were visually inspected. Browser error log empty.
- Temporary viewport override reset; preview left open as a deliverable.

Remaining production work is specified in `STORYBOARD.md`, including stable
route/deep links, embedded stills, actual journal/heartbeat publication and
source-backed graph/Atlas integration. The written journal and heartbeat
passages in that file are drafts, not entries already published to the site.

## Production publication — 2026-09-27

The production source is `dashboard/src/html/spectral-gap.html`. The original
`index.html` remains an archived prototype; its preview-only labels are
historical. The route is `/explain/spectral-gap`. Publication validation:

- Pre-edit production smoke: 16 checks passed, including all hard assertions; one existing
  soft warning for the deliberately blocked D3 fallback.
- Independent mathematical review of the production copy: no blocking issue;
  formulas, shared-domain construction, quantifiers and sufficient-only
  certificate semantics checked. This is reasoning review, not a Lean build.
- Heartbeat extraction: 671 entries, newest label 672, with PLG confidence 94.
- All 22 documentation freshness checks pass after deriving the new heartbeat
  count. No Lean source changed; the prior full build remains current.

- Production bundle build passes. Embedded JavaScript and rendered dashboard
  JavaScript validation pass.
- Local Worker route returns HTTP 200 without redirects; certificate/level=3
  selects the correct scene and explanation. Security headers are present.
- All eight chapter/depth combinations render; manual and animated tail reveal
  work, including completion at 24 pairs.
- Passing preset has determinant margin 1.500; inconclusive preset -3.090.
  Coupling animation starts and stops with still-frame mode.
- Still-frame mode disables continuous animation and preserves manual stepping.
  Keyboard End changes the cutoff to 12; the new pair resets before stepping.
- At 320px, both scenes have document width 320px with no horizontal overflow.
  Desktop hero and phone scenes visually inspected. No browser script errors.
- Local dashboard smoke passes all hard assertions, with the same existing
  soft D3 fallback warning as production baseline.

These are pre-publication checks. `scripts/deploy-dashboard.sh` additionally
checks fresh source metrics, Atlas compiler inputs, production rendering and
live APIs. Deployment output and the live feed record publication results.

## Publication-path repairs

The publication check reproduced two older defects: BSD `mktemp` treated
suffix-bearing templates as literal filenames, so a later heartbeat sync
collided; and the shell's `unknown` build-status default masked recorded
clean-build evidence. Publication scripts now use portable trailing-X
templates. Heartbeat sync stops before network access if its private header
file cannot be created or written. Unknown status falls back to build
evidence, checking that no Lean/build input is newer than the clean stamp.
Explicit failure states remain failures.

Six prerequisite tests pass, including repeated actual temporary-file
creation, failure before network access, and current/stale build cases.
Shell syntax passes. The real checkout evaluates to `clean` under an
`unknown` environment default.

## Reader-feedback revision — 2026-09-27

The original level selector changed text below the diagrams: live reproduction
placed the explanation at 2,191px in a 988px viewport. A DOM text-change check
had missed this visibility failure. The lesson now precedes the diagrams;
selection brings it and the control into view together.

- All eight scene/level combinations visibly change lesson and diagram headings.
- At 320px, all eight selected lesson headings are visible (top ~286px);
  document width remains 320px.
- Beginner mode explains plot axes and uses plain-language parameter labels;
  the determinant readout appears at mathematical levels.
- Guided examples select 0, 4 and 24 revealed pairs with corresponding prose.
- Keyboard End sets N=12 and resets the new pair; manual reveal still works
  while continuous playback is disabled.
- Certificate examples explain the ~0.92 floor for epsilon=0.5 and why
  epsilon=2.2 is inconclusive. Independent mathematical review completed.
- JavaScript syntax, dashboard build and source validation pass. Browser error
  log is empty. These checks do not establish that a reader has understood.
- Continuous playback reaches 24 pairs and stops; the coaching text follows
  the reveal and restores polite announcements on completion.
- Local dashboard smoke: all hard assertions pass; the existing soft warning
  about fallback content when D3 is deliberately blocked remains.
