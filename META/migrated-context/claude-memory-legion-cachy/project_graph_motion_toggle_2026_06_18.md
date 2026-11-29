---
name: project_graph_motion_toggle_2026_06_18
description: "s672 — graph dependency view motion OFF by default + Motion toggle (perf fix for lag/blink/CPU); class-gated, localStorage-persisted"
metadata: 
  node_type: memory
  type: project
  originSessionId: e56d1cb4-7b2d-4eee-84cf-23193b1851a0
---

**2026-06-18 (s672)** — Fixed the dependency graph view's lag / blink / high-CPU.

**Cause:** the graph SVG ran ~30 `infinite` CSS animations whose worst offenders
were `edgeFlow`/`edgeFlowFast` (stroke-dashoffset flow) on essentially every edge
plus opacity pulses on nodes (`nodeBreath`/`criticalPulse`/`heatPulse`). Live probe
found **1,151 elements carrying inline `animation:` styles** over 1,360 line/path
elements — animating stroke/opacity at that scale forces a full SVG re-rasterise at
60fps (SVG paint is CPU-bound, not GPU-accelerated). That was the lag/blink/CPU.

**Fix (commit `ae8c363df`, one file: `dashboard/src/html/shell.js`):** motion is now
**OFF by default**. The graph `<svg>` carries `class="graph-static"` (vs `graph-motion`)
chosen from a new global `GRAPH_MOTION`; a CSS rule `.graph-static * { animation-duration:
0.01ms !important; animation-iteration-count: 1 !important; }` + `.graph-static animateMotion
{ dur:0.01s; repeatCount:1; }` freezes every animation to one near-instant play. Same
mechanism as the existing `prefers-reduced-motion` block (mirrored, but class-gated). A new
**"Motion" toggle** in the graph toolbar (OVERLAY row, after Timeline) opts back in;
`toggleGraphMotion()` flips `GRAPH_MOTION`, persists `localStorage.graphMotion` (on/off),
and `renderGraph()`-rebuilds so SMIL `<animateMotion>` particles re-evaluate too.

**Gotcha hit:** my code comment used backticks (`` `infinite` ``) — but this graph code
lives INSIDE the `HTML_BODY` template literal, so the backtick closed the literal and
esbuild errored ("Expected ; but found infinite"). The recurring shell.js template-literal
trap (see [[feedback_dashboard]], [[project_node_inspect_refactor_2026_06_16]]). No
backticks / `${` in any string inside HTML_BODY.

**Verified live** at physproof.thisness.us (Chrome, desktop ≥1024px — graph is desktop-only,
`#graph-wrap` is `display:none` under the `max-width:1023px` mobile media): default
`graph-static` + edge frozen (0.00001s, 1 iter); toggle → `graph-motion` + edge 3s/infinite;
toggle back → frozen; localStorage round-trips; zero console errors. Related: [[project_graph_view_overhaul]].
