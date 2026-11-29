---
name: project_proof_atlas_landed
description: "s851 — Proof Atlas (/atlas) LANDED: standalone WebGL2 page of every declaration (9.5k) + 27k real ilean edges on a polar 'proof sun'; s856 blueprint pass (margins, two-channel rings, frontier lens, ?stage=blueprint); contract, pipeline, serving, gates, backlog"
metadata: 
  node_type: memory
  type: project
  originSessionId: a29748eb-ed84-4298-9a61-e4bb9302f9f5
  modified: 2026-08-20T04:25:11.881Z
---

**2026-08-17 (s851, second seat; LIVE at physproof.thisness.us/atlas since the peer's deploy that evening; commit f3cbdb8e0 + peer commits f6f09d8fa..b969277e2 carrying
the Makefile targets / DASHBOARD-GUIDE section / client-app.js links)** — the declaration-level GPU
graph view exists. Plan file: `~/.claude/plans/research-and-invent-a-zippy-stardust.md`.

**Where things live (verify before reuse):**
- Client: `dashboard/src/atlas/**` (real ES modules — first in the repo; `README.md` there is the
  interface map; `data/format.js` is the frozen `PATL v1` binary contract, mirrored by
  `scripts/atlas_format.py`; `node tests/atlas-format-roundtrip.mjs [.proof-atlas]` asserts both).
- Pipeline: `scripts/build-proof-atlas.py` (~2 s with numpy; `--allow-stale --summary --force
  --self-test`); continents in `scripts/atlas-regions.json` (13; every SEMANTIC_PATH_RULES cluster
  in exactly one — build + `graph-audit.py check_atlas_report` enforce). Output `.proof-atlas/`
  (gitignored): `atlas-<hash>.bin(.gz)`, `manifest.json`, `detail-<hash>-d<k>.json` ×13,
  `report.json`, `kv-manifest.txt`.
- Serving: `/atlas` + `/atlas/atlas.<hash>.js` (index.js, second esbuild stage via virtual
  modules `atlas:client`/`atlas:hash`), `/api/atlas/{manifest,bin/<h>,detail/<h>/d<k>}`
  (`dashboard/src/api/atlas.js`); KV `atlas:manifest`, `atlas:bin:<h>`, `atlas:detail:<h>:d<k>`;
  deploy-dashboard.sh syncs after decl-index (hashed blobs 180-day TTL, manifest LAST, failure
  keeps the previous atlas), startup smoke curls /atlas, Layer 4 probes manifest + gzip bin.
- Gates: `tests/atlas-render.mjs` (offline headless; needs `VK_LOADER_DRIVERS_SELECT=` scrubbed —
  this machine exports `*nvidia*`, which makes SwiftShader's ICD unselectable so headless Chrome
  is GL-blind), smoke ATLAS-01..06 (soft until /atlas is live on the target), mobile-audit `/atlas`,
  `make atlas / atlas-check / atlas-render`.

**Load-bearing facts learned:**
- `.ilean` v5: lines are 0-BASED; `decls` full range STARTS AT THE DOCSTRING, selection = keyword
  line; usage tuple 5th element = enclosing decl → decl→decl edges for free. Join to `.decl-index`
  by `(file, selStartLn+1)` = 96.6 %; the misses are anonymous instances/macro auxiliaries.
  Drop enclosing names `_check/_eval/_example`; filter external targets by RefIdent module `m`.
- Cloudflare does NOT compress `application/octet-stream` → store gz in KV, serve with
  `encodeBody:'manual'` + `Content-Encoding: gzip`.
- ilean names are namespace-qualified, NOT module-prefixed (store full names).
- Depth histogram: 78 % at ≤5, thin spine to 52 (spectral/YM chain) → equal-area rings need a
  min ring width or the towers vanish.
- The plan's star-radius formula was inverted; both pipeline agents chose the intent
  (`r = 25 + 60·R̄`, ubiquitous constants at the centre).

**Header nav (s851b, commit 8b64fa3c1):** /atlas is a first-class header chip —
`Graph | Live | Atlas | More` — with an inline SVG mark (core + two open depth
arcs + two declaration dots, currentColor). The entry deliberately has NO `id`,
so no `data-nav`, so `bindNavHandlers` leaves the click to the browser (it is a
standalone page). Phone keeps the 5-item tab bar; Atlas is in the More sheet
there. Known, accepted cost: the chip is ~82px and between ~810–920px viewport
it moves the nav to its own header row (131→179px, includes the audited 834) —
the same two-row shape the header already has at ≤800px (192px). An icon-only
variant at ≤1023 was tried and dropped (chip floors at the 44px tap target, so
it only narrowed the band, and an unlabelled mark among labelled chips is worse).
The levers that would close the band are the 220px fixed search input and the
8px nav gap; the peer seat declined to move either during close-out, on the
grounds that a lever with reach beyond the band deserves its own measured pass.

Verified on production after the peer's deploy (s851b): chip renders, click is a
real navigation, /atlas boots WebGL2 with 9,684 nodes and 0 page errors. The band
was re-measured live by the peer with the same remove-and-remeasure method and
reproduced exactly: 834×1112 = 181px (16%, +48), 820×1180 and 880×1000 = 256px
(+48), 810×1080 and 904×1200 = delta 0; the shipped tablet gate needs BOTH >32%
and >300px, so every row passes with room. Tooling note: `--widths` in
tests/dashboard-mobile-audit.js now takes WxH pairs and defaults include the
landscape phones (844×390, 740×360, 932×430), and /atlas is in the default route
list — so the atlas gets landscape coverage automatically from here.

**Landscape/touch fix (s851b, 031b8dedd + 86e6f166b).** /atlas has its own chrome
(`#atlas-bar`), so the SPA mobile-audit header budget CANNOT see it — it measures
`#header`, absent on a standalone page, and reported `hdr=0`, indistinguishable
from `hdr=fine`. Under that blind spot: at 844x390 the guide card opened by
default and clipped 229px of its own body (105 visible of 334) with its tools row
below the fold, because the default-closed test was `innerWidth <= 599` and a
landscape phone is 844 WIDE. Now `isCompactViewport() = innerWidth <= 599 ||
innerHeight <= 500` (the harness's `short` threshold, so code and harness agree
on "small"); a `(max-height:500px)` block bounds panels to 100dvh minus the bar;
`.a-panel-body` gained `min-height: 0` — LOAD-BEARING, a flex item defaults to
`min-height:auto`, refuses to shrink, and an `overflow:auto` body inside a
bounded card therefore overflows instead of scrolling (same default caused the
peer's /live panel overlap; see docs/GOTCHAS.md, 863972ba7); and a
`(min-width:600px) and (max-width:1023px)` block floors bar controls at 44px.
Scoping took three measured passes: short-height-only missed portrait tablets;
`<=1023` + blanket `min-width` cost 48px of bar on a 390px phone that was already
compliant. Phone tier deliberately untouched. Live: 16 -> 0 undersized controls
on landscape phones, 9 -> 0 on portrait tablets, phones and desktop unchanged.
ALSO: the deploy's atlas size budget was vacuous (Cloudflare sends no
content-length on that route; the probe's "or empty" escape passed it every
time) — now measures `%{size_download}` with a >1KB floor, verified failing
against a forced 1KB budget.

**The blind spot is now closed by a gate (peer seat, e9e9bf6e1).** tests/dashboard-mobile-audit.js
has a CHROME map: every audited route must DECLARE its chrome selector or declare
'none'; an undeclared route, a declared-but-absent selector, or a false 'none'
(fixed/sticky element present) is a hard finding. /atlas declares '#atlas-bar'
and now gets a real budget row — `chrome=#atlas-bar 105px (27%)` at 844x390,
matching my independent production measurement, and held to the same standard as
`/` (`#header 104px, 27%`). KNOWN LIMIT stated in that source: the false-'none'
falsifier catches fixed/sticky chrome only, NOT app-shell chrome — both
`#atlas-bar` and `#header` are position:static and stay put because #content
scrolls, not the document — so a route falsely declaring 'none' while rendering
the app shell still slips through; closing it needs a scroll-and-remeasure.
Correction worth keeping: /awareness has a bare `<header>`, and the right
declaration is 'none' — measured, it is position:static and scrolls away (top
30 -> -570), i.e. a masthead (content), not chrome. Declaring it chrome produced
a meaningless 182% failure. Its real defect — 711px of masthead over a 390px
landscape phone — is filed as prop-2026-08-19-001, because no chrome gate will
ever report it.

**Blueprint pass (s856 first seat; content in 6c243b56e — a lifecycle sweep took the 27
files mid-commit; provenance + the full 93-line message restored by empty commit 0c6440c5f;
live same evening via the loop's deploy).** The drawing annotates itself: persistent margin
cards (title block with live DWG hash/scale/sheet/band/stage/zone/FRONTIER/REV, 6 general
notes + DO-NOT-SCALE stamp, 10-row revision table from heartbeats, locator inset), always-on
legend, two-channel nodes (fill=honesty, shader ring=census/statement health), depth rings
as dimension lines + selection radial dimension, neatline + zone grid (`?zone=QFT/4` deep
links), frontier lens (`?lens=frontier`; all-deps-kernel-pure = closable today — 206 at
launch, live in the title block), 8 detail callouts A–H with plate strip (manifest-resolved
by name; textContent is 'Detail A', CSS uppercases — probes must match case-insensitively),
curved continent arc-names, hull hatching, hidden-line ghosts, `?stage=blueprint` cyanotype
(`--atlas-bp-*` tokens; galaxy stays default). M0 repairs: inspect attempts rendered as
count, glosses word-wrapped (was 46-char truncate), labelsDirty actually read, dead `src`
shard field dropped. Pipeline: manifest gained pathways(7, drift-checked vs client-app.js
by graph-audit)/callouts(8)/revisions(10)/regions[].chapter(13)+bedrock.chapter/
moduleDescs+moduleRefs(386 each) — so the Book's data plane already ships. sampleLit had
measured NOTHING since s851 (hulls.rebuild left its FBO bound; all prior lit figures
vacuous) — fixed by threading target.fbo. tests/atlas-render.mjs now 36 checks incl. a
blueprint ground PIXEL check and Book sync falsifiers.

**The Book (milestone B, same evening; swept into 9e9707ba0, provenance + sync fixes in
810102381).** `?book=1` / Book button / `B`: companion document in the same viewport —
desktop grid split (stage genuinely shrinks; ResizeObserver on #atlas-stage reprojects),
compact bottom sheet, print = open chapters. One chapter per continent: authored
regions[].chapter intro, live schedule table from the bin, moduleDescs/moduleRefs
sections (shard plain/phase enrich on arrival), top-fan-in landmark statements fetched
from the region shard on FIRST chapter open (atlas.detail memoised — unopened Book costs
nothing). Routes section = manifest.pathways; showing one draws a numbered file-to-file
polyline on the label overlay (labels.setRoute; steps are FILE PATHS resolved via a
file→module map; strata x uses the loader's exact seam formula). Sync is asymmetric BY
DESIGN: Book-scroll → peekRegion (mask + fitRegion flight, NO selection, NO pushState —
naive focusRegion sync = history spam); map selection → full book.reveal (mute(1100)
echo-guard, same pattern as zoneEcho). TRAPS learned: (1) flex min-height:auto is NOT
the scroll bug when overflow≠visible — css-flexbox-1 §4.5 gives those items auto-min 0
(first diagnosis wrong, retracted; comment in shell.js says DEFENSIVE); (2) under
SwiftShader rAF ticks ~2.7fps — smooth scrollIntoView / IntersectionObserver / flyTo all
rAF-aligned, so harness sync checks MUST emulate reduced motion + poll-until-moved,
never fixed waits; (3) .a-bk-scroll needs a 50vh tail spacer or the last chapters can
never reach the observer's top-45% reading band (genuinely load-bearing); (4) reveal()
honours prefers-reduced-motion (a11y). Deviations from plan, named in 810102381: width
is a clamp not a drag-resize; no band-2 shard prefetch (lazier per-chapter fetch).

**Perf + legibility pass (s877 window; swept into 6b2e772f4, provenance in 9a752e824).**
Load path PARALLELIZED: index.js /atlas route reads the KV manifest at request time
(60s per-isolate memo, fail-safe to hint-less) and inlines script+manifest+bin
preloads (serve.js atlasHtmlWithBin; bin hash joins the ETag); loader manifest fetch
dropped cache:'no-cache' SO THE PRELOAD MATCHES (mismatch = silent double fetch; no
crossorigin on same-origin as=fetch, same reason). performance.marks →
debug.loadTimings(). REAL-GPU measurements (Mischa's Chrome, Intel ARL iGPU): gpu
4.5-4.7ms/frame at band 0 (heaviest), label p95 ~5ms, boot fetches parallel at
186ms — NO GPU tuning justified (decision gate held). Browser-session traps: a
HIDDEN tab freezes rAF → debug.frame() awaits hang CDP evaluates (45s timeout);
guard every frame await AND keep total < the CDP ceiling; tab visibility follows
the USER's focus, not the tool's. Glyph legibility: shapeForNode(status,kind) in
ui/legend.js is THE JS shape source (GPU VS carries mirror pointers); inspect header
draws the node's mark (canvas + aria "Map glyph: <word>"); tooltip 2nd line; Kind
lens double-encodes (VS u_lens==1 branch, spoke4 glyph 12, 3px floor) and the
legend swaps to a shapes group (setLens). Rollovers: data-gloss + one delegated
popover (ui/gloss.js); excerpts BAKED by scripts/atlas-gloss-gen.mjs (22-id
whitelist, exit 1 on missing → wired into esbuild.config + harness build);
explicit gloss(el,id) marking only. TRAP: buildChapter's `const gloss = <p>`
shadowed the imported gloss() → "g is not a function" (harness Book falsifier
caught it; esbuild silent on shadowing) → import aliased glossTerm. Harness 51/51
(4b hardened: dead boot now FAILS checks with page errors instead of crashing the
run — a transient SwiftShader context loss taught that).

**v1.1 backlog (not done):** Milestone B above; guided tours from NAMED_PATHWAYS (data now in manifest), light "ink" stage, WebGPU
sub-graph physics module, in-client relayout, per-decl git-blame births, real-hardware fps pass
(`?debug=1` HUD exists), strata continent-label placement (the 70/140 wu stagger above each column was tuned by eye against ONE 1440×900 screenshot — symptom-scoped, per the peer's s851 lesson; replace with the sun labels' measured-AABB greedy placer), region
labels overlapping the sun's rim slightly, `getUsedConstants` kernel-true edge set. Census owners:
51 theorem-like decls outside the `PhysProof.*` root are never censused (`uncensusedOutsideCensusRoot`).

Related: [[feedback_sendmessage_forks_running_subagent]], [[project_lifecycle_blind_integrity_checks]].
