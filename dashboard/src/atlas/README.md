# Proof Atlas client (`/atlas`) — architecture and interfaces

Standalone GPU page: every module and declaration of the PhysProof Lean source
as a polar "proof sun". Real ES modules bundled by a second esbuild stage
(see `../../esbuild.config.mjs`) into ONE iife script served same-origin at
`/atlas/atlas.<hash>.js`; the HTML shell is built by `shell.js` and served by
`serve.js` from the Worker (`../index.js`). No CDN scripts, no WASM, no blob
workers (CSP: `script-src 'self'`). Data comes from `/api/atlas/*` (see
`data/format.js` ROUTES) produced by `scripts/build-proof-atlas.py`.

Contract of record: `data/format.js` (binary layout, enums, routes, KV keys).
Never hard-code project statistics in prose here (check-doc-freshness); counts
come from the manifest.

## Boot sequence (`main.js`)
1. `state.fromURL()` → store. 2. `document.getElementById('atlas-gl')` →
`getContext('webgl2', {antialias:false, alpha:false, premultipliedAlpha:true,
powerPreference:'high-performance'})`; failure → `fallback.render(reason)`.
3. `loader.load()` → `atlas` object (below); `AtlasDataUnavailable` →
`fallback.render('unpublished')` (page still shows chrome + explanatory text).
4. Build renderer, camera, labels, ui; `camera.fitTo(world)`; first frame.
5. `window.__atlas = { ready: Promise<void>, camera, state, atlas, renderer,
debug: { sample(), labels(), inspect(i), stats(), gl } }` — used by
`tests/atlas-render.mjs`; `sample()` renders one frame into a 256² FBO and
returns `{lit: <count of non-background pixels>}` (independent of
preserveDrawingBuffer); `labels()` returns the count of labels placed last
frame; `inspect(i)` renders the inspect panel for node i and returns its text.

## The `atlas` runtime object (from `data/loader.js`)
```
atlas = {
  manifest,                 // parsed manifest.json
  hash, N, nDecl, nStar, nPlate, M, C, R, maxDepth,
  S,                        // parsed sections (typed arrays), see format.js
  str(i),                   // string table accessor
  name(i),                  // full name of node i (= str(S.NAME[i]))
  rev: { off: Uint32Array(N+1), tgt: Uint16Array(E) },   // reverse CSR (who depends on i)
  srev: { off, tgt },       // reverse star CSR (which decls cite star/plate i)
  byName: Map<string, idx>, // full name -> node index (decls, stars, plates)
  moduleName(m), moduleFile(m), regionName(r), regionSlug(r), regionGloss(r), clusterName(c),
  polar(i) -> [r, theta],   // world units / radians (from POLR)
  sunXY(i) -> [x, y], strataXY(i) -> [x, y],   // strata: x = (theta/(2 pi) - 0.5) * 2 * R_MAX, y = -r (see below)
  detail(regionIdx) -> Promise<shard>,          // lazy, memoised, hash-checked
  world: {R_MAX, R_CORE, R_PLATES, R_MIN}, ring: Float32Array,
}
```
`strataXY` must be a fixed pure function of `(r, theta)` so the GPU can hold
both layouts in one texture: `x = (theta/(2π) - 0.5) * 2 * R_MAX`, `y = -r`
(negative so the bedrock sits at the BOTTOM of the screen — world y grows
downward through the camera — and towers rise upward).

## Renderer API (`gl/renderer.js`)
```
renderer = createRenderer(gl, atlas, {palette})
renderer.setCamera(cam)                 // mat3 + scale (px per world unit)
renderer.setLayoutT(t)                  // 0 = sun, 1 = strata (animated by ui)
renderer.setSession(s)                  // time-lapse: nodes with BRTH > s hidden; sorrys with PROV > s shown as SORRY_OPEN
renderer.setLens(id)                    // 'purity' | 'kind' | 'region' | 'age' → LUT selection
renderer.setMask(u8: Uint8Array(N))     // highlight weights (0 = dim when a selection exists, 255 = lit)
renderer.setSelection(idx | -1)          // drives edge emphasis + star edges
renderer.setPulse(t0Ms | 0)              // ancestry pulse start time (uniform)
renderer.setBand(b)                     // 0/1/2 → per-band alpha/size uniforms
renderer.pick(x, y) -> Promise<idx|-1>  // ≤ 1 readPixels per frame
renderer.requestFrame(); renderer.stats -> {fps, p50, p95, draws}
renderer.sampleLit() -> number          // FBO 256² render + count (debug)
```
Pass order per frame: hulls (density) → rings → edges → points → pick FBO (only if a pick is pending and the scene changed).

## Camera (`camera.js`)
`{cx, cy, scale}` world→screen; `band()` from scale: `< 0.55` → 0,
`0.55..3.0` → 1, `≥ 3.0` → 2, with ±8 % hysteresis; wheel zoom about the
cursor `exp(-Δy·0.0015)` clamped `[0.05, 40]`; drag with inertia; pinch;
double-tap; `fitTo(bounds)`; `flyTo({cx,cy,scale}, ms)`. Reduced motion →
no inertia, `flyTo` snaps.

## State + URL (`state.js`)
`{layout:'sun'|'strata', lens, focus:'d:<fullName>'|'m:<Module.Path>'|'r:<slug>'|'b:<Const>'|null, v:'x,y,s', t:<session>|null, names:'plain'|'lean', debug}`.
`pushState` on focus change; debounced `replaceState` (250 ms) for camera;
`popstate` restores focus + camera. Query keys: `layout lens focus v t names debug nogl`.

## Bands, labels, palette, UI — see the plan (`~/.claude/plans/...`) for the
authored copy of the guide card, the status→colour/glyph table, label caps
(band 0: continents; band 1: modules ≤ 40 + landmarks ≤ 12; band 2: decls ≤ 120;
min 12 px), inspect-panel sections, keyboard map, mobile sheet, a11y.
Colours come from CSS tokens (`getComputedStyle`), never hex in shaders;
new tokens live in `../styles/theme.js` as `--atlas-*`. Red/amber are status
colours only; region hues use `--atlas-region-0..12`.

## Handoffs to the rest of the dashboard
* Open source: `window.PPLeanRefs.open(file, line)` (injected by
  `../lib/lean-refs.js` `injectLeanRefs`; standalone pages get its overlay);
  full viewer link `/?file=<path>#L<line>`.
* Open in Graph view: `/#node:<file basename without .lean>`.
* Glossary links: `/glossary#<slug>` — every slug used must exist in
  `../html/glossary.js` (coverage gate).

## Offline harness (`tests/atlas-render.mjs`)
`node tests/atlas-render.mjs [--data DIR] [--out DIR] [--require-gl]` bundles
`main.js` with esbuild, builds the HTML with `buildAtlasHtml` (+ the shared
`injectLeanRefs` overlay, exactly as the Worker does), and drives it in
puppeteer on the fake origin `https://physproof.test`, serving `/atlas`, the
script, `/api/atlas/*`, `/api/decl-index` and `/api/file` from disk. Data dir
defaults to `.proof-atlas/` when it has a `manifest.json`, else the 2-module
fixture under `tests/fixtures/atlas/`. It probes BOTH headless flag sets
(`--use-angle=swiftshader --enable-unsafe-swiftshader` and the smoke test's
`--disable-gpu --use-gl=swiftshader`), prints the WebGL tier under each, then
asserts: `__atlas.ready`, `debug.gl === 'webgl2'` (soft unless
`--require-gl`), `sample().lit > 0`, label counts per band, `inspect(i)` over
300 random declarations, time-lapse + strata renders, no console/page errors,
and finally relaunches with `--disable-webgl --disable-3d-apis` to assert the
DOM fallback. Screenshots `atlas-band0/1/2.png`, `atlas-strata.png`,
`atlas-fallback.png` land in `--out` (default `.atlas-render-out/`).

**Environment trap (measured 2026-08-17).** A shell exporting
`VK_LOADER_DRIVERS_SELECT=*nvidia*` makes the Vulkan loader skip Chrome's
bundled SwiftShader ICD; ANGLE then fails to initialise and EVERY swiftshader
flag set silently yields *no WebGL at all* (the page falls back to the DOM
outline and a GL-blind smoke test would still pass). The harness scrubs that
variable from the browser environment and points `VK_ICD_FILENAMES` at the
bundled `vk_swiftshader_icd.json`; anything else that launches headless Chrome
expecting WebGL (`tests/dashboard-smoke.js`, the deploy Layer-3 gate) should
do the same.

## Debug surface
`?debug=1` shows a HUD (fps / p50 / p95 / draws / GPU ms when
`EXT_disjoint_timer_query_webgl2` exists / band / scale / labels / N / E).
`?nogl=1` forces the DOM fallback. `window.__atlas.debug` also exposes
`focusNode / focusModule / focusRegion / clear / fit / setSession / setLayout /
frame()` for scripted drives.
