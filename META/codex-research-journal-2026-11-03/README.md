# Research journal and compact telemetry

Codex research journal worker (Codex / GPT-6 agent), unassigned investigation
`codex-research-journal-2026-11-03`. Base: `f912a04419f04e6e2a4f6e5d3e531a67b919224a`.
The registry binds this committed receipt to the exact submitted HEAD.

## Result

Live now has two independent frames: Research journal and Recorded activity.
The journal composes short explanations, their teaching diagrams, recorded
outcomes, session reflections, current context and open questions. Original
journals, source artwork, attributed capsules, warnings and dated follow-ups
remain accessible under disclosures. Older journals still load on demand.
Activity keeps its separate lens controls and scroll. Phones open the journal
by default, with Activity and Journal navigation; old Heartbeats links reveal
the appropriate reflection. Details, scroll and summary keyboard focus survive
live polling, including asynchronous and cached historical journal hydration.
Explicit investigation links are honored; unassigned reflections remain labeled.

Three new source-guided reading notes explain s1031 attainment, remote-box
error floors and complement-grid information. Each has distinct desktop/mobile
SVGs, source links, analogy limits, attribution and an open-question boundary.
They preserve the corrected positive error floor, not convergence of error to
one. No Lean statements or historical journals/heartbeats were modified.

Desktop telemetry measures 75 px versus 153 px before (1287 and 1527 widths).
It retains primary values, genuine time-based traces and Details & history.
Phone390 is 168 px versus 308; tablet768 is 140 versus 296. Missing/stale warnings
remain visible and add height when needed. No collector/API data changed.

## Dependencies and integration

This branch contains normal ancestry-preserving merges of submitted tasks:
- `codex-telemetry-compact-2026-11-03` at `f31ddc01c07fd8e1b071b2c4c841fbb6569502f6`.
- `codex-research-explainers-2026-11-03` at `b794d73b0acd21d5521213b3a6573220a88b8ce5`.

Merge the parent fixed SHA once, then close all three task records against the
landed descendant. Gemini remains the named integrator. Canonical reports,
main integration, deployment and public revision readback remain integrator
steps. Worker-generated unified-validation.json was left uncommitted.

## Validation

- `node tests/research-journal.mjs`: six widths; exactly two frames; correction
  preservation; source disclosures/scroll/focus; compact and legacy links;
  late heartbeat-only/unassigned entries; errors/retry; exact investigation
  scope; delayed historical journals and cached source/reflection restoration.
- `node tests/research-explainers.mjs`: 14 source, PLG, SVG and safety checks.
- `node tests/host-telemetry-history.mjs` and
  `node tests/heartbeat-loading.mjs`: history, freshness, loading and retry pass.
- `node tests/session-continuity-rendering.js` and
  `node tests/session-continuity-browser.js`: normal and shared-capsule modes
  pass, including originals/artwork/corrections, links, keyboard, reduced
  motion, failure and legacy records at 320/390/1440 in both themes.
- `node tests/spa-header-browser.mjs`: 210 artwork entries and lazy old artwork.
- `node tests/dashboard-observatory.mjs`: 12 layouts and event-only refresh,
  context and focus preservation. `dashboard-surfaces-browser.js`: four widths.
- `node tests/design-system-browser.mjs`: 90 route/theme/viewport cases, no failures.
- `python3 tests/dashboard-freshness-check.py`: 59 passed; final helper stub
  rerun `CoverageMarkup`: 8 passed.
- `npm run build` in dashboard; `node scripts/validate-dashboard-js.js`:
  bundle and all emitted inline JavaScript passed; no inconclusive checks.
- `node tests/dashboard-smoke.js`:local Wrangler identity verified; all graph,
  narrative, contradiction and Atlas assertions passed; no uncaught errors.
- Normal signing and commit hooks retained. No Lean source changes or fresh
  Lean build/kernel replay is claimed.

The sibling logs and `validation.json` record commands/source hashes. Broad
UI checks preceded the final small navigation-cancellation guard; the final
research-journal suite and stable public-data preview include that guard.

## Public-data local preview

`public-preview.mjs` renders current local source against read-only captured
public API responses. The stable run had 400 current events,3074 merged
records,1031 journal rows,1030 indexed sessions and 842 heartbeats. Two frames,
no browser errors, no horizontal overflow. Ready in 2.30s at 1287 and 1.38s at 390
on this workstation; older session 100 loaded in 0.76s. These are local rendering
timings with captured responses, not site-latency or deployment claims.
Original session 1031 journal/reflection diagrams were checked in both sizes.

`public-preview-{1287,390}.png` are the corresponding local previews. Frozen
telemetry ages visibly into historical/unavailable status. The JSON receipt
contains snapshot hashes and times; large raw public-snapshot files are kept
untracked and excluded from this submission. No public state was changed.
