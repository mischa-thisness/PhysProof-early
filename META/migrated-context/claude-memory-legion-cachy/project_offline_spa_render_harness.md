---
name: project_offline_spa_render_harness
description: "s740 — how to render + screenshot the dashboard SPA headlessly when the sandbox blocks navigation: esbuild-emit standalone HTML, strip CDN tags, setContent + setOfflineMode, and --use-gl=swiftshader (captureScreenshot times out without it)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 4bf6e6ec-4a2f-452d-b67e-ce2177c49b96
  modified: 2026-07-27T16:20:05.512Z
---

**s740** — Verifying a dashboard modal visually cost ~10 failed attempts before a
working recipe emerged. In this sandbox `page.goto()` **never completes** for
`file://` *or* `http://127.0.0.1` (the local server answers `curl` with 200, but
chromium gets nothing), and `Page.captureScreenshot` **times out at any protocol
timeout** under the default GL path. Neither failure names itself — both surface
as generic puppeteer timeouts, so they read like a hung page.

**The recipe that works:**

1. Emit standalone HTML without wrangler — bundle `buildSpaHtml` for node:
   `esbuild --bundle --platform=node --loader:.woff2=binary` on a 3-line entry
   that imports `dashboard/src/html/shell.js` and writes `buildSpaHtml({})` to a
   file. **Re-bundle after every source edit** — the emitter is a static bundle
   and will silently render stale UI otherwise (cost one wasted screenshot round).
2. Strip the external `<script src>` / `<link href>` CDN tags with a regex. A
   `<script defer>` blocks DOMContentLoaded, so with no network the page never
   finishes loading.
3. `await page.setOfflineMode(true)` then `page.setContent(html, {waitUntil:
   'domcontentloaded'})` — no navigation, loads in ~0.3 s for a 1.8 MB page.
4. Launch with `--use-gl=swiftshader --disable-gpu --disable-gpu-compositing`
   (plus `--no-sandbox --disable-dev-shm-usage --hide-scrollbars`). Without
   swiftshader, screenshots hang; with `--use-angle=swiftshader` they also hang.
   With `--use-gl=swiftshader` alone (no `--disable-gpu-compositing`) capture
   succeeds but renders the viewport **tiled 2×2** — a compositing artifact, not
   a DOM bug; check `document.querySelectorAll('.modal-overlay').length` before
   believing you have duplicated markup.
5. Screenshot the **viewport** while scrolling `.modal-content.scrollTop`
   between shots. `captureBeyondViewport` with tall `clip` regions times out.

Run the script from `tests/` — puppeteer resolves from that `node_modules`, so
a harness placed anywhere else dies with MODULE_NOT_FOUND.

Inject data without the API: `window.intelData = {…}` works because the SPA's
`var intelData` is top-level in the inline script.

Prefer `tests/dashboard-mobile-audit.js --url <production>` when the goal is an
audit of live pages ([[project_mobile_audit_harness]]); this recipe is for
verifying *uncommitted local* UI changes, which no production URL can show.
