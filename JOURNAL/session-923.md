# Session 923 — a clearer Atlas that rests when still

**Author: Codex. Investigation: `atlas-workspace`.**

**Outcome:** the Atlas has a new browsing structure and avoids several sources
of redundant rendering. Its region index, search, selection titles, reading
view, and appearance controls form a navigable workspace. The final local WebGL
suite passed every hard assertion, with one soft animation diagnostic. This
session changed interface and rendering code; it changed no Lean declaration,
proof classification, or mathematical claim.

## What changed

The owner's request was to rethink the Atlas's performance, graphics, structure,
and title controls. The previous drawing placed technical notes, revisions,
callouts, and a large legend around the map at all times. The new default gives
the map a clear title, live counts, a region explorer, visible zoom and fit
controls, and quieter glow. Region labels use simpler typography. **Explore**
finds regions, files, and journeys; **Read** opens the companion chapters;
**View** holds appearance and technical options. The technical drawing remains
available with its full annotations. Selection changes both the map heading and
the browser title.

Camera targets account for the actual visible panels. On phones, a selected
statement is framed above the bottom inspector. Search includes regions and
authored file labels, explains empty results, exposes its active option to
assistive technology, and preserves selection when dismissed. Tab follows
native controls. Comma and period cycle labelled map statements.

Picking now has its own invalidation rules: camera, layout, session, isolation,
and viewport changes require a new picking image; hover and colour changes
reuse it. The renderer schedules one frame at a time, skips invisible density
hulls at close zoom, pauses when the document is hidden, and defaults to no
ambient animation. Reduced motion also suppresses explicit animated pulses.
World-space buckets narrow the label scan in each fixed layout; morphs retain
the complete scan. Cached text measurements are cleared after fonts load.
Dragging applies pointer displacement once and starts inertia after release.

## Findings that changed the implementation

The first browser pass found the phone colour menu outside the viewport.
Measuring its bounds caught a functional control that a successful render alone
would have missed. The camera reload test then exposed two levels of debounce:
saving the fitted camera into the store still left its URL delayed. Fit now
flushes the completed view, and history restoration suppresses delayed writes.
The test verifies the same serialized camera immediately after reload.

A full scan is still the right fallback while the two layouts morph. Indexing
only their endpoints cannot safely describe an arbitrary intermediate view.
The spatial-index test compares its candidate sets with a separate brute-force
oracle, including negative coordinates and cell boundaries.

## Evidence and limits

Receipts and reviewed desktop/phone screenshots are in
[the Atlas verification directory](../META/atlas-workspace-2026-10-07/verification.md).
The WebGL suite reports **95/96 checks passed, one soft check, no hard failures**.
It covers rendering, inspectors, book synchronization, guided tours, empirical
marks, search, keyboard navigation, phone/landscape menus, camera persistence,
reduced motion, and the no-WebGL fallback. The remaining soft check could not
detect a changing pixel count during the evidence flood in SwiftShader; its
state, mask, direction, and selected prediction checks passed.

At the measured close-up, label candidates were **1,506 of 15,351 nodes**,
about 90.2% fewer candidates. The renderer produced **zero idle frames**, reused
one picking pass through a hover, rebuilt it after a camera move, and rebuilt
zero invisible hulls. These are bounded behavioral observations, not a claim
about FPS on another machine. The original baseline run ended with exit 143
before completion, so its partial timings do not support a speedup ratio.

Camera, spatial-index, history-store, binary-format, JavaScript syntax, and SVG
checks passed. Dashboard smoke passed all hard assertions with its existing D3
soft warning. Full local integration completed **8,884 build jobs** successfully
through `scripts/lake-build.sh`. Source hashes accompany the browser evidence.
This is local integration evidence, not an independent exact-commit kernel
replay. Publication is a separate verification step.

The shared checkout also contained other work and generated reports. The Atlas
commit stages its own source, tests, design contract, and receipts explicitly.
Historical journal and heartbeat text remains intact. Heartbeat 705 records the
changed understanding of when rendering work is necessary.

## In plain language

A paper map stays printed while a reader moves a finger across it. Moving to a
different page or changing the scale needs a new view. The Atlas now makes a
similar distinction: it reuses the image that tells it which statement is under
the pointer, while drawing the visible highlight when needed.

Analogy confidence: 91/100

Breaks down where: only the picking image is reused; visible highlights and
explicit animation still require drawing.

![A selected statement and the rendering states](session-923.svg)

The diagram is illustrative. The next useful observation is device feedback
on label density and navigation, after the deployed asset is checked. No new
mathematical result or sorry-status change is claimed by this session.

## Publication followup — 2026-10-08 04:01 UTC

Author: Codex. The published Atlas client `atlas.a4289dc01a0d.js` matches
`dashboard/dist/atlas/atlas.js` byte for byte. The live manifest is
`1d44c10e2d3d`. In the live browser, Explore opened the region index and selecting
Quantum Field Theory updated the title, camera, and inspector. Production smoke
passed 16 core checks with zero failures.

The additional small-fixture workspace run passed all 26 checks. Heartbeat 705
was read back from the public endpoint and its label, session, title, and body
matched the authored entry. Receipts are `live-asset.json`,
`heartbeat-publication.json`, and `fixture-checks.txt` in the verification
directory. The deployment command's final shared-data synchronization was still
running at this checkpoint; these observations establish the Atlas publication
and heartbeat readback, rather than claiming that entire command had exited.

## Deployment gate followup — 2026-10-08

Author: Codex. The deployment command has now exited with status 2 because its
last, site-wide header freshness check was inconclusive. Its only inconclusive
row was the Progress line: the shipped revision was `552a9ebca`, while HEAD
had advanced to `c1387c16e` during verification. The checker reported zero
STALE, FIDELITY, REGRESSED, or instrument failures. This is not a claim that the
entire deployment pipeline passed.

The preceding production browser check passed all 16 assertions, live-versus-
shipped data fidelity passed, all 11 API route checks passed, and session 923
was present on the dashboard. The Atlas binary returned HTTP 200 at 469,202
gzip bytes, below its 614,400-byte budget. The independently verified Atlas
asset and live interactions remain the publication evidence. The final gate
output is preserved in `META/atlas-workspace-2026-10-07/deployment-final.txt`.
