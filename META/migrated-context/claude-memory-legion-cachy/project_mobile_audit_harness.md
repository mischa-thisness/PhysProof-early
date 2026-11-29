---
name: project_mobile_audit_harness
description: "mobile audit — reusable harness (+s584 scroll-trap probe & tab-driving), --tabbar-h safe-area token, 599/1023 breakpoints, s584 phone scroll model (#content is the ONE scroller; .live-container was the clip-trap), header-stat pills, paper pipeline"
metadata: 
  node_type: memory
  type: project
  originSessionId: b4269457-0d25-4c7a-a344-d7f6a60ee844
---

**s579** — Comprehensive mobile audit + optimization of the dashboard.

**Reusable harness: `tests/dashboard-mobile-audit.js`** (committed). Renders every
SPA route + papers at widths 320/360/390/768, measuring horizontal overflow (with
named culprit elements), sub-44px tap targets, sub-12px fonts, safe-area/tab-bar
overlap. Writes `tests/mobile-audit/{report.json,*.png}`. Run:
`node tests/dashboard-mobile-audit.js --url https://physproof.thisness.us` (production,
real data — best for audits) or no `--url` (boots local wrangler, empty KV so counts
aren't comparable, but chrome/breakpoint/font fixes still verifiable). The smoke test
only covers 1280×800 — this filled a real mobile-coverage gap.

**Breakpoint system (now consistent):** phone = `@media (max-width: 599px)`, tablet =
`@media (max-width: 1023px)`. The "768px tablet dead-zone" bug was the graph→list-view
swap being gated at 599 while every other tablet rule used 1023 → full SVG graph at
~5.5px node text. Fix pattern: widen phone-only swaps to 1023 where the tablet should
get the phone layout. `renderGraphView` emits BOTH `.graph-wrap` + list-view at all
widths; the swap is 100% CSS (`components.js`).

**`--tabbar-h` token** (theme.js `:root`) = `calc(52px + env(safe-area-inset-bottom, 0px))`
— single source of truth for the phone bottom-tab-bar height. Use it for body
padding-bottom, drawer/scrim `bottom:`, and any bottom-anchored overlay so notched
phones don't hide content behind the bar. The SPA shell DOES ship `viewport-fit=cover`
(shell.js ~19), so `env(safe-area-inset-*)` is live — earlier "missing viewport-fit"
assumption was on the wrong meta tag (index.js:171 is a different one).

**Papers are GENERATED** — never edit `dashboard/src/assets/*-paper.js` directly (they
regress on rebuild). Source = `Papers/<name>/index.html`; bundlers = `scripts/bundle-*-paper.js`
(read source, write the asset). in-verse source is `Papers/in-verse-elephant/index.html`;
validation-as-proof uses a different template (640/1080 breakpoints, not 860). Papers
pinned the layout viewport at ~595px because unbreakable Lean `<code>` file-paths had no
`overflow-wrap`; also needed mobile table/math scroll containers. After editing source,
re-run the bundlers + `npm run build`.

**HEARTBEATS panel (FIXED s579):** `.hb-card-svg` art is authored at viewBox 900x104;
in the ~330–548px panel its text scales to ~3–6px — it was the dominant /live sub-12px
source (and small on DESKTOP too, panel is only ~548px). Fix: `@media (max-width:1023px)
{ .hb-card-svg { display:none } }` — every heartbeat has a readable `body_md` text body
(281/281; only 52 have art, 0 art-only), so hiding the art loses no content. Verified live:
/live min-font 6→8px, 281 text bodies @10.5px preserved. The SVGs being sub-legible even
on desktop (decorative thumbnails; substance is the text) is a separate open design question
(widen panel / tap-to-expand). Also deferred: 768px header typography (phone floor scoped
to 599 by design).

**s584 — phone scroll was fully broken; root cause + fix + harness upgrade.**

*The bug (user: "scrolling doesn't work on any of the tab views"):* on phone, `#content`
is the single scroll container (`@media(max-width:599px){#content{overflow-y:auto}}`), but
`.live-container { height:100%; overflow:hidden }` (base.js, the Live/Journals/Heartbeats
wrapper) was NEVER overridden on phone — it sat at `#content`'s exact height and clipped its
content, so `#content.scrollHeight == clientHeight` and there was nothing to scroll. Graph
(`.main-3col`, not `.live-container`) scrolled fine. *Fix (all `@media(max-width:599px)`):*
`.live-container{height:auto!important;overflow:visible!important}` + `.journal-panel,.feed,
.heartbeats-panel{overflow:visible!important}` + `.graph-list-view{overflow:visible!important}`
+ `.hb-scroll{overflow-y:visible!important;flex:0 0 auto;min-height:0}` so every inner wrapper
flows into the page scroll. Verified live: Heartbeats sub-view scrollHeight 439→479218px.

*Two non-obvious gotchas (caught by the adversarial workflow verifier, not by me):*
(1) **Tab-bar clearance must live on `#content`, NOT `body`.** `body{padding-bottom:var(--tabbar-h)}`
does nothing once `#content` (not body) is the scroller — the last ~52px hides behind the fixed
bar. AND it must carry `!important`, because `renderCurrentView()` inline-sets
`content.style.padding='0 20px'` on EVERY render (shell.js ~16879), which wins over a
non-important CSS padding. Final: `#content{...; padding:0 12px var(--tabbar-h) !important}`.
(2) Don't blanket `min-height:0 !important` on `.heartbeats-panel` — it defeats the
non-important `min-height:70vh` floor (base.js `body.mobile-view-heartbeats .heartbeats-panel`)
and collapses the panel on short/loading data; re-arm that floor with `!important` instead.
The inline `content.style.overflow='hidden'` for graph/live (SCROLLABLE map) does NOT break the
fix — non-important inline loses to `overflow-y:auto !important`.

*Header-stat pills (s584 HDR-STATS):* the phone header read as a run-on wall of numbers above
stray dotted rules with dead 44px gaps — because the `|` `.pp-stat-sep` was hidden, the desktop
`.pp-stat-clickable{border-bottom:1px dotted}` bled through as stray rules, and `min-height:44px`
+ `align-items:baseline` made invisible empty boxes. Fix: on phone each `.pp-stat-clickable`
becomes a bounded centered PILL (border+`var(--bg2)` fill+`border-radius:10px`+padding,
`align-items:center`), `.pp-stat-sep{display:none!important}`, value 14px / label 10px. The wide
proved chip uses `.pp-stat-clickable:has(.pp-progress){flex-wrap:wrap;white-space:normal}` so
it can't overflow at 320px (verified `overflow=0` on production with the real 811→757.85 pill).
Also: removed DEAD phone rules `.pp-header-grid/.pp-header-row/.honest-banner` (never emitted).

*s584c — mobile header collapses to proved-count + "more" ONLY (user: header took too much
room).* Two follow-ups after the pill redesign: (1) shrank the pills — dropped the 44px WCAG
min-height, padding `6px11px→3px8px`, value `14→13px`, radius `10→7px` → ~22px-tall pills
(accepted sub-44px tap tradeoff per direct request). (2) On phone, hide every primary chip
EXCEPT proved until "more" is tapped, via `:has`:
`.pp-stats > .pp-stat-clickable ~ .pp-stat-clickable{display:none}` +
`.pp-stats:has(.pp-stats-extra.expanded) > .pp-stat-clickable ~ .pp-stat-clickable{display:inline-flex}`.
So collapsed = proved pill + "more" toggle (statsBlock ~49px); tapping "more" flips
`.pp-stats-extra.expanded` which (via :has, looking forward to a later sibling) reveals the
hidden primary chips AND the physics/integrity/narrative groups. DON'T "fix" the hidden mobile
chips as a bug — it is intentional. Desktop shows all chips inline (rules are phone-only).

*Harness upgrade (committed):* `tests/dashboard-mobile-audit.js` now has `SCROLL_FN` — a
vertical-scroll-health probe that reports `#content` scrollability + clip-traps (elements with
`overflowY:hidden/clip` whose scrollHeight>clientHeight = unreachable content) and DRIVES the
phone bottom-tab bar (`.bottom-tab-item` clicks) to re-probe each sub-view (Graph/Live/Journals/
Heartbeats/More) with a screenshot each. The summary prints `SCROLL-TRAPPED{view@width}`. This is
what reproduced the bug; the prior harness only saw horizontal-overflow/tap/font, not scroll.
Tap-fixes: `.pp-stats-toggle` "more" → 44px/12px pill (components.js), `.sorry-filter-pill`
`min-width:44px` (shell.js), `.bottom-tab-item` 9→10px. VIS: alffa SVG no longer overlaps the
"PhysProof" wordmark (`.alffa-wrap{margin-left:7px}` + `.pp-header h1{flex-wrap:nowrap}`); the
absolutely-positioned README badge reset to inline flow on phone (like sr.ht).

NOTE: a concurrent autonomous loop sharing the git index swept these dashboard edits into its own
s584 proof commit (`git add` collision — see [[project_concurrent_committer_main]]); the code is
correct in HEAD but buried under a Lean-proof commit message. `dist/index.js` is gitignored (built
at deploy).

**Routing:** retired `/paradigm` + `/learn` (render fns deleted s156, only ever showed
the graph fallback) → 301→`/` in `index.js`, removed from palette ROUTES (shell.js ~10086),
pathMap (~13715), SCROLLABLE/padding (~16474), SPA_ROUTES (index.js), and the dead init
branches (~17586). `/api/paradigm` data pipeline + `paradigmData` var are SEPARATE and
still load-bearing (graph validation badges / trust bars / empirical-coverage stat) — do
NOT remove those. See [[feedback_dashboard]] and [[project_dashboard_mobile_nav]].

## Former index line (preserved verbatim at the s646 trim)

- [project_mobile_audit_harness.md](project_mobile_audit_harness.md) — **s579** — Reusable mobile-audit harness (`tests/dashboard-mobile-audit.js`, widths 320/360/390/768); `--tabbar-h` safe-area token; phone=599/tablet=1023 breakpoint system + 768 dead-zone fix; papers are GENERATED from `Papers/*/index.html` (don't edit `src/assets/*-paper.js`); retired /paradigm + /learn (keep /api/paradigm).
