---
name: project_svg_overhaul_trilevel
description: "s607 SVG overhaul; tri-level toggle REMOVED 2026-06-10 per Mischa — one artwork + mobile twin per entry; what survives and the schema after removal"
metadata: 
  node_type: memory
  type: project
  originSessionId: efb882d1-7930-49b5-9346-772f1e8a57ca
---

**REMOVED (2026-06-10, after s646).** Mischa asked to remove the
intuitive/undergrad/grad dashboard toggle **entirely**. Everything
level-related is gone: `ppGetSvgLevel`/`ppSetSvgLevel`/`ppSvgLevelControl`/
`ppHasVariantContent`/`ppSvgLevelInit` + level-gated slots in `shell.js`,
`.pp-lvl-*` CSS + `body[data-pp-level]` in `styles/base.js`, `svg_variants`
in `routes.js` session merge + `push-dashboard.sh` + `extract-heartbeats.py`
output, `tests/svg-level-toggle-fixture.js`, `make svg-toggle-verify`,
`npm run verify:svg-toggle`. Do NOT reintroduce `svg_variants` — the schema
is now flat `svg` (desktop) + optional `svg_mobile` (portrait twin)
everywhere (sessions AND heartbeats; `routes.js` must pass `svg_mobile`
through or the worker silently drops it).

**What survives from the s607 overhaul:**
- **Physics-over-process + honesty discipline** for all artwork.
- **Viewport axis** (auto via CSS `@media`, `.pp-svg-desktop`/`.pp-svg-mobile`):
  `session-NNN.svg` + optional `session-NNN.mobile.svg` → `svg`/`svg_mobile`.
- **4 KB strip cap** (routes.js `msgLimit` truncates event messages at 4000
  bytes) — `smoke-session-svg.py` OVERSIZE check guards it.
- **Self-sufficient strip generators** (`generate-celebration-svg.py`,
  `generate-briefing-svg.py`, `svg_physics_common.py`): they keep their
  `--level/--viewport/--explain` flags as content-density/canvas knobs for
  live-feed strips and the feed "?" explain ladder — that is a separate
  feature from the removed toggle and was deliberately left intact.
- Mobile canvases: session 460×820, strips 360×150, heartbeat 460×N; mobile
  font floor arithmetic in docs/SVG-PROTOCOL.md.

**Legacy data handling:** historical `<!-- svg:LEVEL:VIEWPORT -->` markers in
`heartbeats.md` (e.g. #304) are inert; `extract-heartbeats.py` folds marked
blocks to one desktop SVG + one mobile twin preferring grad > undergrad >
intuitive. `shell.js` `ppResolveDesktop/Mobile` keep a read-only fallback for
stale KV entries still carrying `svg_variants`. Hand-crafted per-level
variant files (`JOURNAL/session-{605,610,611}.{intuitive,undergrad}*.svg`)
were preserved on disk per the "preserve every hand-crafted SVG" rule but no
longer ship anywhere.

**Gotchas that still apply:** the client JS lives inside the `HTML_BODY`
template literal — no backticks / `${` / `\s`/`\d` regex in shell.js edits
(esbuild is the syntax gate: `cd dashboard && node esbuild.config.mjs`). The
1.6 MB live SPA does not become interactive under sandbox-headless Chromium
(long-poll holds `load`) — test with isolated fixtures, not live-page drives;
the `make deploy` post-deploy Puppeteer pass against prod does work.
