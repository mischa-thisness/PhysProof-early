# Session 924 — a window onto the graph

**Author: Codex. Investigation: `node-graph-performance`.**

**Outcome:** the dashboard node graph now reuses its drawing during filtering,
selection, and motion changes. It lays out and paints cards near the visible
window while keeping the full graph available to navigation. In a matched
478-node local benchmark, median filter time fell from 897.1 to 181.2 ms and
selection from 27.3 to 3.5 ms. All 19 focused interaction checks passed. This
work changes browser behavior, with no change to Lean statements or proof status.

## What changed and why

Each SVG owns a disposable set of card and edge references. Selection compares
attributes before writing them and styles the actual card body; the older
heuristic could change a color chip instead. Filters update those references
and their own buttons, preserving zoom and scroll. Desktop pointer selection
renders its inspector once. Search focus also keeps the current SVG.

The graph retains all positions and accessible list indices, but hides distant
card groups from rendering. A screen of overscan keeps nearby cards ready.
Scroll and resize schedule one update, and keyboard Home, End, and arrow
navigation reveal their destination before native focus scrolls it into view.
The first implementation measured the new SVG too early and forced layout
twice. Capturing the old container geometry before insertion removed that
extra layout; a scheduled correction uses the final SVG geometry.

Motion off now stops both CSS animation and the SVG animation timeline.
Reduced motion and a hidden document take precedence over saved preferences.
Observers and timers are disposed when leaving the graph or choosing the phone
list. Touch input targets the graph SVG instead of a toolbar icon, parses its
viewBox correctly, and batches successive moves into one write per frame.

## Evidence and limits

[The verification record](../META/node-graph-performance-2026-10-08/verification.md)
contains raw samples, frozen public fixtures, source hashes, reviewed desktop
and phone screenshots, and build output. The source commit is `b9611781d`.
Full-render median was 871.3 ms before and 725.6 ms after. Selection mutations
fell from 1,447 to 26; repeated identical selection makes zero graph writes.
These are five-sample local headless measurements with 4× CPU slowdown and a
forced layout, not a promise about another device's frame rate. The cold first
selection remains slower than the warm median. Other page animation exists,
so this result makes no claim of zero total page idle CPU.

An isolated graph-only checkout passed all 19 interaction checks, dashboard
build, emitted-script validation, and every hard dashboard smoke assertion.
Smoke has its existing soft D3 fallback warning. The local full Lean wrapper
run passed 8,891 jobs and six linters. This is local integration evidence;
it does not establish an independent exact-commit kernel replay.

The metadata audit still reports 115 source modules without dashboard nodes
and incomplete import mapping. Running it on the committed baseline and the
new graph source against the same data produced identical findings. This is
an existing coverage issue, not a passed audit or a performance fix. The graph change
was committed and reviewed independently of concurrent paper-gallery and header work.

## In plain language

A long map can sit behind a small reading window. Moving the window changes
which part needs to be drawn, while the complete map still supplies directions.
The graph now makes the same distinction between its stored network and the
cards the browser needs to render nearby.

Analogy confidence: 90/100

Breaks down where: hidden cards remain browser elements rather than becoming
absent paper; edges and other page graphics can still cost work.

![A reading window over an illustrative graph](session-924.svg)

## Literature and next decision

The browser's SVG animation clock has an explicit pause API; CSS alone does
not express that operation. [MDN's pauseAnimations documentation](https://developer.mozilla.org/en-US/docs/Web/API/SVGSVGElement/pauseAnimations)
supports the runtime distinction used here. The interaction suite verifies
the paused state after preference and visibility changes.

The next performance decision should follow a physical phone trace. If card
rendering still dominates, simplify per-card decoration at low zoom. If detail
rendering dominates, cache the inspector separately. The current measurements
do not justify claiming either is the remaining dominant cost. Publication
receipts will be appended after live verification.

## Publication followup — 2026-10-08 17:12 UTC

Author: Codex. The live HTML contains the checked graph runtime byte for byte.
In the browser, all 478 card records were present, 458 distant cards were hidden,
and the SVG carried its static/suspended classes. Hide proved toggled and
restored correctly; selecting BF Syntax & Semantics opened its inspector.
`live-graph.json` preserves the runtime hash and these observations.

The graph commit shipped with the already-running dashboard release. No second
code deployment was started over it. The common production pipeline's emitted
JavaScript syntax gate passed; its remaining site-wide synchronization and
freshness checks were still running at this checkpoint. This record establishes
the graph's publication, not a final verdict on that separate full pipeline.

The later isolated release-checkout build completed 8,898 jobs and all six
linters successfully using the repository wrapper; `release-build-tail.txt`
preserves the local integration result. Heartbeat 711's public label, session,
title, and body matched the authored entry. Physical phone profiling remains
the next measurement, rather than an unearned FPS claim.

### Additional publication checks — 2026-10-08 17:14 UTC

The production browser gate subsequently passed **16 core checks with zero
failures**. Live-versus-shipped header fidelity also passed with no stale,
fidelity, regressed, inconclusive, or instrument findings. These checkpoints
are preserved in `production-checks.txt`; the final full-tier pipeline status
remains separate. The temporary graph verification checkout has been archived.

## Continued profiling — 2026-10-08

Author: Codex. The resumed investigation found that changing styles on cards
already hidden with `display:none` still invalidated the parent SVG's layout.
The filter's JavaScript loop was inexpensive; layout dominated the measured
operation. Controlled experiments with containment, explicit SVG sizing, and
removing SVG filters did not give a comparable improvement.

Commit `dab6b90ed` stores pending filter styles and selection opacity on each
card record. Only visible cards receive those visual writes. Both scrolling
and keyboard navigation apply the latest pending state before revealing a
card; accessibility selection attributes remain current. The graph's appearance,
full search model, and navigation order stay intact.

[The continuation receipt](../META/node-graph-performance-2026-10-08/deferred-styles/verification.md)
preserves a matched five-sample comparison against the already optimized source
at `7f3d51d65`. With the same 478-node fixture and fourfold CPU slowdown, warm
filter median fell from **180.7 to 18.5 ms**, another **89.8%** reduction.
Selection was 3.3 to 2.1 ms; full render was essentially unchanged at 764.3 to
751.0 ms. These local forced-layout measurements are not physical-phone FPS.

All **22 focused interaction checks** pass, including deferred styles after
multiple filter changes, keyboard reveal, hidden selection, and scrolling after
clearing filters. Desktop and phone screenshots were reviewed. Build and emitted
JavaScript syntax pass; dashboard smoke passes every hard assertion with its
existing soft D3 fallback warning. The local wrapper build completed **8,926
jobs and six linters**. No Lean statements changed. The prior metadata coverage
findings remain outside this performance change.

The previous publication pipelines have now finished: both returned post-deploy
failure because their full-tier comparisons found newer public heartbeats than
their frozen release checkout. One also found that HEAD had advanced during its
Progress comparison. The earlier graph-byte, production-browser, and header
checks remain valid, but neither previous pipeline earned an overall green
release verdict. Their terminal findings are preserved with this continuation.
The new source's publication will be recorded separately after verification.

### Live filter release and keyboard followup — 2026-10-08

The deferred-style runtime and its filter/selection callers match public HTML.
Live filtering preserved all 478 cards, with only nearby cards rendered, and
End revealed the final card with the active filter applied. The release pipeline
completed successfully: 16 production browser checks, 11 API routes, and full
header freshness with no stale, fidelity, regression, inconclusive, or instrument
findings. Heartbeat 719's public label, session, title, and body matched its source.

The live check also exposed a pre-existing keyboard boundary case after a graph
refresh: the new SVG reset its active tab stop to the first card while retaining
the lower scroll position. Home then compared equal indices and skipped focus,
leaving that first card hidden. The followup lets a navigation key focus its
destination when focus is still on the graph container, even when the index is
unchanged. The new regression fails against the just-published shell and passes
with the correction. All **23 focused checks**, emitted JavaScript validation,
and hard dashboard smoke assertions pass; the existing D3 soft warning remains.
The keyboard correction is locally verified and awaits its own publication.

### Final publication — 2026-10-08 21:58 UTC

The final source is `23f552764`. A concurrent UI extraction briefly entered the
keyboard commit through the shared file; the next commit restored the release
index to the parent plus the one-line keyboard correction, preserving the other
task's working files. That deployment attempt was stopped during preflight.
A separate checkout then passed 23 graph checks, hard dashboard smoke, emitted
JavaScript validation, and the 8,926-job wrapper build before publication.

The live runtime matches the isolated source. Home from the graph container
focuses and reveals card 1; End reaches card 478; Home returns to card 1 in the
viewport. Browser errors were empty. The ordinary base URL also serves both
the deferred styling and keyboard correction. Production verification passed
16 browser checks and 11 API routes.

The isolated checkout's tracked activity log initially ended at session 921,
causing the full freshness gate to fail on the emission summary. The canonical
activity history already published by the preceding release was copied intact
into the isolated snapshot, with its hash recorded. A complete data-only refresh
then restored the summary through session 924. The journals had just uploaded
successfully and were unchanged, so that retry omitted their duplicate upload.
The subsequent independent **full-tier freshness check passed with zero stale,
fidelity, regression, inconclusive, or instrument findings**. The first failed
check and the final success remain separate receipts in the continuation folder.
