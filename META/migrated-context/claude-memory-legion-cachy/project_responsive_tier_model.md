---
name: project_responsive_tier_model
description: "s851 — the dashboard responsive tier model (phone 599 / tablet 1023 / desktop, styles/responsive.js + _isCompact()); the tablet tier was unusable for months while every gate read green; ONE nav array feeds all tiers; make mobile-audit --local-shell is the loop"
metadata:
  node_type: memory
  type: project
---

**s851 (2026-08-17)** — Full responsive rebuild of the dashboard SPA. The tablet
tier (600–1023) was not cramped, it was **broken**, and had been since ~s704
while every gate reported green.

**Measured on production before touching anything** (this is the habit that
mattered): at 768×1024 the header was 566px = **55%** of the screen; `/live`
painted its three panels on top of each other (journal column shrank to 241px,
feed to 160px, contents 37374px and 26289px spilling over each other) with the
heartbeats panel stranded at **y≈38000**; the graph route clipped **17249px**
with no scroller anywhere; and six routes (/sorrys /falsifiers /lessons
/honest-history /axiom-simulator /glossary) were reachable **only by keyboard**
on a device with no keyboard.

**Why every instrument missed it — three scoping choices that compose into a
blind spot shaped like the bug** (the reusable lesson):
1. `tests/dashboard-mobile-audit.js` set `isMobile/hasTouch` only below 600, so
   768 was measured as a small desktop.
2. Viewport height was `width*2.1`, so "768" was 1613px tall — a shape no device
   has, and **a vertical-budget failure cannot appear in a viewport with
   unlimited vertical budget**.
3. Its clip probe walked the DESCENDANTS of `#content` and never `#content`
   itself — which is exactly where the trap was (`renderCurrentView()`
   inline-sets `overflow:hidden`; the `!important` fix was scoped ≤599).
All three now fixed in the harness.

**The architecture (dashboard/src/styles/responsive.js, appended LAST in
shell.js so cascade order does the work):** phone ≤599 · tablet 600–1023 ·
desktop ≥1024 (+1024–1279 sub-tier). JS asks the same question ONE way:
`_isCompact()` / `_isPhone()` in client-app.js, replacing six spellings
(`innerWidth < 600`, `> 599`, `< 1024`, two matchMedia calls) — that spread is
precisely how the tablet ended up with phone CSS and desktop JS.

**Invariants to preserve:**
- `#content` is THE scroll container at ≤1023; everything inside flows.
  `renderCurrentView()` skips its inline overflow/padding writes on compact.
- Sub-views = `body.mobile-view-{live,journals,heartbeats}`, set whenever
  `_isCompact()`; `_syncSubviewControls()` marks both the phone tab bar and the
  tablet `.live-subnav`.
- Graph mode = `body.graph-svg-mode` + `localStorage['physproof.graph.mode']`;
  `renderGraph()` gates on `_svgGraphActive()`. Tablet defaults Graph, phone
  List. The old unconditional ≤1023 early-return also made `initTouchPanZoom()`
  **unreachable on every touch device** — pinch/zoom was written and shipped
  years before anyone could use it.
- **ONE navigation array set** (`PP_MORE_ROUTES` / `PP_PAPERS` / `PP_ESSAYS` /
  `PP_DOCS` → `renderMoreMenuHtml()`) feeds the desktop/tablet More popover AND
  the phone sheet. Adding a route or paper is one entry, one place. The phone
  used to hardcode its own list and had drifted to 6 of 11 papers.
- Type floors: 11px labels / 12px prose ≤1023 (one step larger on phone).

**Two traps worth remembering:**
- An inline `font-size` catch-all MUST carry `:not(svg *)`. SVG text is sized by
  a font-size ATTRIBUTE in viewBox units; forcing CSS px on it doesn't enlarge a
  label, it breaks the composed layout (graph node text spilled out of its
  cards). And `font-size: revert` reverts to the USER-AGENT value, not the
  author's — it makes things bigger, not original.
- Some views inject a `<style>` at render time (the sorrys wall), which lands
  after the head stylesheet and wins on source order at equal specificity.
  Those classes need `!important`.

**s899 (2026-08-31) — the third tier-scoped leak, and the missing half of
s851's own tripwire.** Both Live sub-view controls are built UNCONDITIONALLY by
client-app.js and confined to their tier by CSS alone. `.bottom-tab-bar` does it
right (base `display:none` in components.js, shown only ≤599). `.live-subnav`
did not: its only `display:none` sat INSIDE `@media (max-width: 1023px)`, so at
≥1024 **no rule matched at all** and the div fell back to UA-default block with
three native buttons — an unstyled, dead row across the top of the desktop
`/live` view (dead because `navigateTo` applies `body.mobile-view-*` only when
`_isCompact()`, so a desktop click just scrolled to top). Fixed by moving the
rule to base level, the `.bottom-tab-bar` idiom.

The reusable part: **s851 shipped the subnav and the `orphaned hamburger
visible` gate line in the SAME commit, and gave only the hamburger an
assertion.** The harness recorded `nav.liveSubnavTabs` at every width from day
one; `tests/mobile-audit/local/report.json` read **3 at 1024 and 1280** for two
weeks with `gate: {failures: [], clean: true}`, because the number fed the
console printout and nothing else. A probe is not a gate — see
[[feedback_a_gate_audits_its_scanner]] and [[project_guards_measure_proxies]].
The gate now fails `liveSubnavTabs > 0 && tier !== 'tablet'` and
`bottomTabItems > 0 && tier !== 'phone'`, mutation-tested both ways.

Also: deleting `.live-subnav` outright is NOT an option. At 600–1023 it is the
only door to the journal and heartbeats panels — no header nav, More menu, URL
(`/journals` 404s in the Worker), palette, keyboard or swipe reaches them, and
the bottom tab bar is `max-width:599px`. The panels sit behind
`display:none !important` with no second entrance.

See [[project_local_shell_render_loop]] for the verification loop and
[[project_mobile_audit_2026_06_13]] for the s649 pass this one supersedes.
