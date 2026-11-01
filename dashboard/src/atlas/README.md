# Proof Atlas client (`/atlas`) — architecture and interfaces

Standalone GPU page: every module and declaration of the PhysProof Lean source
as a polar "proof sun". Real ES modules bundled by a second esbuild stage
(see `../../esbuild.config.mjs`) into ONE iife script served same-origin at
`/atlas/atlas.<hash>.js`; the HTML shell is built by `shell.js` and served by
`serve.js` from the Worker (`../index.js`). The bundle loads no CDN script, WASM
or blob worker; the page is served with the site-wide CSP (`securityHeaders` in
`../lib/http.js`), which the shell's inline theme bootstrap and the Worker's
injected scripts rely on. Data comes from `/api/atlas/*` (see `data/format.js`
ROUTES; the client reads `/api/atlas/manifest/v2`, and the unversioned v1 route
is retired) produced by `scripts/build-proof-atlas.py`.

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
  validation,               // manifest.validation (the empirical layer's summary) or null
  hasEmpirical,             // ONE predicate: EMPR/EMPQ/EMPP/EMPX all present AND manifest.validation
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
renderer.setLens(id)                    // 'purity' | 'kind' | 'region' | 'age' | 'frontier' | 'empirical' → LUT selection
renderer.setStage(name)                 // 'galaxy' (default) | 'blueprint' — re-uploads the LUT + u_stage
renderer.setMask(u8: Uint8Array(N))     // highlight weights (0 = dim when a selection exists, 255 = lit)
renderer.setSelection(idx | -1)          // drives edge emphasis + star edges
renderer.setPulse(t0Ms | 0)              // ancestry pulse start time (uniform)
renderer.setBand(b)                     // 0/1/2 → per-band alpha/size uniforms
renderer.pick(x, y) -> Promise<idx|-1>  // ≤ 1 readPixels per frame
renderer.requestFrame(); renderer.stats -> {fps, p50, p95, draws}
renderer.sampleLit() -> number          // FBO 256² render + count (debug)
renderer.sampleLit({detail:true})       // -> {lit, corner:[r,g,b]} — corner = the ground the GPU painted
renderer.frontier -> Uint8Array(N)      // 1 = candidate with known kernel-pure recorded dependencies
renderer.frame                          // gl/frame.js instance: {sectors, bands, dimensions, cutMarks, F}
```
Pass order per frame: grid backdrop (blueprint only) → hulls (density) → frame
(neatline / zone ticks / dimension lines / cutting plane) → rings → edges →
points → pick FBO (only if a pick is pending and the scene changed).

**FBO trap.** `hulls.rebuild()` binds its own framebuffers and leaves the
DEFAULT one bound. Any `drawScene` into an offscreen target must pass
`target.fbo` so the pass re-binds it; without that every pass after the hull
rebuild silently drew to the canvas and `sampleLit` read an untouched texture
(fixed 2026-08-20 — the symptom was `lit` ≈ the whole 256² buffer).

## Camera (`camera.js`)
`{cx, cy, scale}` world→screen; `band()` from scale: `< 0.55` → 0,
`0.55..3.0` → 1, `≥ 3.0` → 2, with ±8 % hysteresis; wheel zoom about the
cursor `exp(-Δy·0.0015)` clamped `[0.05, 40]`; drag with inertia; pinch;
double-tap; `fitTo(bounds)`; `flyTo({cx,cy,scale}, ms)`. Reduced motion →
no inertia, `flyTo` snaps.

## State + URL (`state.js`)
`{layout:'sun'|'strata', lens, stage:'galaxy'|'blueprint', zone:'<SECTOR>/<band>'|null, focus:'d:<fullName>'|'m:<Module.Path>'|'r:<slug>'|'b:<Const>'|null, v:'x,y,s', t:<session>|null, names:'plain'|'lean', book:bool, validation:<row id>|null, tour:<id>|null, stop:<n>|null, debug, nogl}`.
`pushState` on focus change; debounced `replaceState` (250 ms) for camera;
`popstate` restores focus + camera. Query keys: `layout lens stage zone focus v t names book validation tour stop debug nogl`.
`?validation=<row id>` (or `all`) opens the Unified Validation trail panel
(`ui/validation.js`); `?book=1` and `?tour=<id>&stop=<n>` are described below.

**Deep-link trap.** `store.get()` returns the LIVE state object, not a copy.
Read boot-time URL values from the `initial` object `fromURL()` returned, or a
value something else wrote during boot (the margin publishes the camera's zone)
will be read back as if the user had asked for it.

## The drawing layer (the "blueprint" pass)
The atlas annotates itself rather than answering questions on demand:
* `ui/margin.js` — title block (drawing number, live scale in px per step of
  reasoning, sheet/lens, band, stage, zone, frontier count, build date,
  revision), six numbered GENERAL NOTES + the DO-NOT-SCALE stamp, the revision
  table (`manifest.revisions`, optional), and the locator inset.
* `ui/legend.js` — an always-on margin card, now with the ring-channel rows and
  the note disambiguating our amber from leanblueprint's `not_ready` orange.
  Exports `drawGlyph` + `shapeForNode` + `SHAPE_WORD` — the ONE JavaScript
  source for node→shape (mirrors the VS glyph branch in gl/points.js); the
  inspect header and the hover tooltip read it, and under the Kind lens the
  legend swaps to a shapes-of-kinds group (shape and colour both say kind).
* `ui/callouts.js` — circled letters A–I on landmark declarations plus the
  bottom detail-plate strip, from `manifest.callouts` (optional). Callouts join
  by NAME through `atlas.byName`: indices do not survive a rebuild, names do.
* `ui/book.js` — the Book (milestone B): the drawing's companion document in
  the same viewport. One chapter per continent (authored `regions[].chapter`
  intro + live schedule table computed from the bin + module sections from
  `moduleDescs`/`moduleRefs` + landmark statements fetched from the region's
  detail shard on first open) plus a routes section for `manifest.pathways`.
  Scroll-sync is bidirectional and asymmetric: Book scroll *peeks* the camera
  (`peekRegion` — mask + flight, no selection, no history); a map selection
  does a full `reveal` in the Book. `?book=1`, the Book button, or `B`.
  Desktop is a real grid split (the stage shrinks and the camera reprojects
  via the stage ResizeObserver); compact viewports get a bottom sheet; print
  hides the drawing and prints the open chapters.
* `ui/tour.js` — guided tours: a pathway played one stop at a time, from the
  manifest's `pathways[].stops` (`{f,l,d}` per proof-chain step id; narration
  extracted at build time from the sorry-db records). User-paced card
  (Prev/Next/dots, ← → while active, Esc exits), per-stop module framing +
  `route-here` badge halo; `?tour=<id>&stop=<n>` deep links. Degrades to
  file-name stops on an older manifest without `stops`.
* `ui/gloss.js` — glossary rollovers: `gloss(el, id)` marks a term (dotted
  underline) and the shared glossary reader (`/glossary-tooltips.js`, which
  the Worker adds to every `/atlas` page) opens the entry's complete
  definition and a link to it, the same popup every other page uses; the
  Atlas has no popover of its own. `TERMS` lists every id the Atlas marks;
  `../../esbuild.config.mjs` fails the build on one with no shared
  definition, and `tests/atlas-gloss-terms.mjs` checks the list against the
  source. `STATUS_GLOSS` maps status pills to entries. Explicit marking only
  — never regex auto-linking.
* `zones.js` — `zoneOf(r, theta) -> "<SECTOR>/<band>"`, `zoneCentre(zone)`.
  Sector = the region slug uppercased; band = the 1-based depth ring, 0 = the
  bedrock core (`BEDROCK/0`).
* `gl/frame.js` — neatline, sector ticks, stacked radial dimension lines on the
  sparsest 20° window, the SECTION A–A cutting plane, and the blueprint grid
  backdrop. It exposes the descriptors `labels.js` letters, so geometry and
  figures cannot drift apart.
* `gl/points.js` — a second channel: the glyph fill is honesty, a ring around it
  is the census/statement record (none / faint / dashed = uncensused / broken =
  conditional-form or vacuous / heavy pale = bedrock). Time-lapse nodes that do
  not exist yet are drawn as dashed hidden-line ghosts rather than dropped.
* `graph/traverse.computeFrontier` — a planning filter for selected unfinished
  or assumption-carrying statuses. Every recorded direct dependency must have
  an eligible status and a known kernel-pure axiom closure, including definitions
  and structures. Missing or unknown evidence fails closed. Compiler reference
  edges do not establish complete logical prerequisites or proof feasibility.
* **The empirical layer (s888)** — a THIRD channel: how each statement touches
  the world. Four optional PATL node sections (`EMPR` role, `EMPQ` klass|bits,
  `EMPP` bead position, `EMPX` honesty bits) ride in a fourth node texture
  (`u_aux2`); `atlas.hasEmpirical` is the one hiding predicate. Interior marks
  are cut out of plain discs/squares (reticle = cited datum record, band-dot =
  prediction proved inside its band with the bead at the datum's true position,
  bead beyond a short slit = proved outside, two slits = `_matches_derived`
  lock; `markForNode` in `ui/legend.js` mirrors the VS branch). The verdict
  words live once in `data/verdict.js` (`VERDICT_LINE`, `HOVER_WORD`,
  `negationNote`); hover, inspector, legend and Argon all print from it, and
  a CONTAINED claim reads inside its band even when a NEGATED bit rides
  beside it, unless it is an own miss or a planted mutant
  (`tests/atlas-verdict.mjs`). The empirical
  lens (`?lens=empirical`, LENS_ID 5) colours accuracy (the discrimination ramp
  on LUT 72–75) and verdict (purple outside, red own miss, grey mutant); the
  evidence flood (`setPulse(t0, -1)`) runs the pulse OUTWARD from a selected
  datum; the inspect panel's "Touches the world" section and `ui/banddot.js`
  draw the exact band/datum picture from the shard `emp` record; the Book's
  validation chapter carries a ledger; the title block gains `MARGIN`/`REACH`
  and a seventh general note. Every figure is computed by
  `scripts/build-proof-atlas.py` (stage 7b) from the benchmark, the slack
  report and the kernel closure — no authored count anywhere.

**Every manifest field this layer reads is optional.** `callouts`, `revisions`,
`moduleDescs`, `moduleRefs`, `pathways`, `validation` and `regions[].chapter` are absent in a
manifest built before them; each feature must render nothing at all rather than
throw, and `tests/atlas-render.mjs` asserts both directions.

## Bands, labels, palette, UI
Each piece lives with its code: the guide card copy in `ui/guide.js`, the
status→colour/glyph table in `ui/legend.js`, label caps in the `labels.js`
header (band 0: continents; band 1: modules ≤ 40 + landmarks ≤ 12; band 2:
decls ≤ 120, fewer on tablets and phones; min 12 px), the inspect-panel
sections in the `ui/inspect.js` header (a bottom sheet at ≤ 599 px), and the
keyboard map in the `interact.js` header.
Colours come from CSS tokens (`getComputedStyle`), never hex in shaders;
new tokens live in `../styles/theme.js` as `--atlas-*`. Red/amber are status
colours only; region hues use `--atlas-region-0..12`.

## Handoffs to the rest of the dashboard
* Open source: `window.PPLeanRefs.open(file, line)` (injected by
  `../lib/lean-refs.js` `injectLeanRefs`; standalone pages get its overlay);
  full viewer link `/?file=<path>#L<line>`.
* Open in Graph view: `/#node:<URL-encoded full repository-relative file path>`.
  The reader must resolve the exact file, or show missing/ambiguous state; a
  shared basename never authorizes selecting a different module.
* Glossary links: `/glossary#<slug>` — every slug used must exist in
  `../html/glossary.js` (coverage gate). That file is generated: edit
  `../data/glossary-entries.json` and run `scripts/build-glossary.py`.

## Offline harness (`tests/atlas-render.mjs`)
`node tests/atlas-render.mjs [--data DIR] [--out DIR] [--require-gl]` bundles
`main.js` and the shared glossary reader with esbuild, builds the HTML with
`buildAtlasHtml` (+ the shared `injectLeanRefs` overlay and the glossary
reader's loader, as the Worker adds them), and drives it in puppeteer on the
fake origin `https://physproof.test`, serving `/atlas`, the script,
`/glossary-tooltips.js`, `/api/atlas/*`, `/api/decl-index` and `/api/file`
from disk. Data dir defaults to `.proof-atlas/` when it has a `manifest.json`,
else the 2-module fixture under `tests/fixtures/atlas/`. It probes BOTH headless flag sets
(`--use-angle=swiftshader --enable-unsafe-swiftshader` and the smoke test's
`--disable-gpu --use-gl=swiftshader`), prints the WebGL tier under each, then
asserts: `__atlas.ready`, `debug.gl === 'webgl2'` (soft unless
`--require-gl`), `sample().lit > 0`, label counts per band, `inspect(i)` over
300 random declarations, time-lapse + strata renders, no console/page errors,
every `[data-gloss]` id resolving in the shared reader and a focused term
opening its exact definition in `#pp-glossary-popup` (no `#atlas-glosspop`),
the title block's live values, the legend and general notes being on the sheet
without interaction, `frontier > 0`, at least one dimension figure, the zone
grid naming the bedrock core, callouts/plates and the revision table (present
when the manifest carries them, silently absent when it does not), and
`?stage=blueprint` painting a genuinely different ground (read back from the
pixels, not from a CSS variable). Then it relaunches with `--disable-webgl
--disable-3d-apis` to assert the DOM fallback. Screenshots `atlas-band0/1/2.png`,
`atlas-galaxy-band0.png`, `atlas-blueprint-band0.png`, `atlas-strata.png`,
`atlas-fallback.png` land in `--out` (default `.atlas-render-out/`). The
empirical layer adds present/absent twins for every surface (the layer is on
exactly when the manifest carries `validation`; legend mark rows equal the
manifest roles; `MARGIN` after `REV`; note 7; the 3-line tooltip; known-node
inspects by NAME; the accuracy legend, flood and `REACH` under
`?lens=empirical`; the Book ledger) and `atlas-empirical-*.png` screenshots;
the 2-module fixture asserts the absent path and the lens coercion.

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
`EXT_disjoint_timer_query_webgl2` exists / band / scale / labels / N / E, plus
the label-pass last/p50/p95 — the overlay is the one CPU cost that grows with
every annotation drawn, so it carries its own budget line).
`?nogl=1` forces the DOM fallback. `window.__atlas.debug` also exposes
`focusNode / focusModule / focusRegion / clear / fit / setSession / setLayout /
setStage / frame()` for scripted drives, and the readouts
`labels(true) -> {kind: count}`, `labelMs()`, `frontierCount()`,
`zoneOf(x, y)`, `calloutCount()`, `stage()`, `ground()`, `titleBlock()`.
Quote a label-pass budget only after warming it: the first pass pays for font
load and a cold curved-text advance cache.
