# Dashboard Guide

Reference document for dashboard operations, smoke testing, deployment, and live feed emit protocol.
Read when editing the dashboard or emitting live events.

## Dashboard

Live at **https://physproof.thisness.us/**

### Views

| Route | Nav button | Description |
|-------|-----------|-------------|
| `/` | **Graph** | Interactive dependency graph of every `.sorry-db` node across phases 0-11 (431 as of 2026-09-07; the figure moves with the tree, so read it from `.sorry-db` rather than from this table -- the "~360" printed here until the 2026-09-07 audit had been stale by ~70 nodes). Click to inspect. Top of view carries the **Living Lighthouse** rotating hero card (today's proof / open question / honest count today / session trajectory; auto-rotates 30 s). |
| `/live` | **Live** | Real-time session activity feed with event filtering. |
| `/papers` | **Papers** (primary navigation / phone More) | Companion papers, pillar papers, first-person essays, proof stories and reading tools. |
| `/validation` | **Unified Validation** (Explore menu / phone More / Cmd-K) | Registered benchmark comparisons, reviewed derivation trails, aggregate theorems and separately graded build evidence. |
| `/sorrys` | **Sorrys** (Explore menu / phone More sheet) | **Wall of Open Sorrys** (audit follow-up F2). Masonry card grid of every open/stuck sorry with priority/cascade/triage badges. Filter by pillar, difficulty, status. Includes a **Good-First-Sorrys lane** (filter chip): trivial/easy + not poisoned + not vacuous, **excluding** any sorry whose sketch is below 30% complete. A sketch is not *required* -- with `.sketch-db.json` empty (as it has been since ~s251) every trivial/easy, non-poisoned, non-vacuous open sorry qualifies. Before 2026-09-07 the exclusion could not fire at all: the view read `sk.completion`/`sk.proved`/`sk.steps` while the generator emits `progress`/`proved_steps`/`total_steps`. Click navigates to graph and opens the detail panel. |
| `/glossary` | (Papers gallery / Cmd-K) | Deep-linkable glossary page generated from `dashboard/src/data/glossary-entries.json`; Cmd-K searchable. |
| `/openai-math` | **OpenAI math sidequest** (Explore menu / phone More / Cmd-K / stick-bug hint) | Searchable 372-family source audit, ranked integration actions, stale-claim dispositions and downloadable verification receipts. Original audit and authored status live in `META/openai-math-review-2026-10-06/`; `scripts/build-openai-math-dashboard.py` generates `/api/openai-math` data on every dashboard build. Source inspection, local builds and independent replay remain separate evidence grades. |
| `/atlas` | **Atlas** (primary navigation / phone More / Cmd-K / Graph controls) | **Proof Atlas (s851).** Standalone GPU (WebGL2) page — every module *and every declaration* of the Lean source on one polar map: radius = dependency depth above the Mathlib bedrock, angle = curated continent, colour = honest-count status / trust level, size = fan-in, edges = the compiler's own `.ilean` reference index. Three semantic-zoom bands, inspect panel per declaration, ancestry pulse, session time-lapse. Not an SPA view — its own shell + script (`dashboard/src/atlas/`), see the **Proof Atlas** section below. |
| `/awareness` | **Awareness** (Papers gallery / Cmd-K) | The Participatory Proof paper (April 2026). |
| `/awareness/live` | (Explore menu / phone More) | **AWARENESS Live (F4).** Four panels with live evaluation of A1 (Alphabetization Closure), A2 (Thermodynamic Grounding — currently CONDITIONAL), A3 (Honest Self-Accounting — bucket counts from `.proof-kind-summary.json`), A4 (Empirical Coupling). Carries the paper §4 negative-claim disclaimer. |
| `/falsifiers` | (Explore menu / phone More) | **How would PhysProof be wrong? (F5).** Curated falsifiers across pillars with status pills (UNFALSIFIED · UNTESTED · WOULD FALSIFY · TESTED PASSED). Each entry carries the falsifier description, anchor files, and pillar tag. |
| `/lessons` | (Explore menu / phone More) | **Lessons Learned (F10).** Insights extracted from the cognitive event stream — `discovery` / `pivot` / `calibration` / `counterexample` / `pattern` / `insight` events. Filterable, deduplicated. |
| `/honest-history` | (Explore menu / phone More) | **Honest-Count Trajectory (F6).** SVG line chart of cumulative proved over sessions, annotated at known framework inflection points (s247 / s273 / s308 / s392), plus today's bucket composition as a stacked bar. |
| `/axiom-simulator` | (Explore menu / phone More) | **Axiom-Discharge Simulator (F7).** Pick any axiom from a sortable list; right pane shows trust level (L0–L5), retirement plan, justification, and projected unlocks. Strategic-triage tool. |
| `/progress` | **Progress** (Live status row / Explore / phone More) | Mathematical progress observatory — see **Mathematical progress observatory** below. |
| `/roadmap` | **Roadmap** (Live status row / Cmd-K) | `ROADMAP.md` as published, rendered with the journals' markdown renderer (`renderMd`). Beside every decision id written in a list item as ``(`decision-id` …)`` it shows that decision's current status (open / answered / resolved / revised / verified, conflicting records, or no record) from `/api/session-continuity`; unavailable records show as "status unknown", never as "no record". Data: `push-dashboard.sh` sends `ROADMAP.md` (with the last commit that touched it and an uncommitted flag) as `roadmap`; the Worker stores KV `roadmap` and serves `/api/roadmap`. Before the first sync after a code deploy, `/api/roadmap` serves the copy `esbuild.config.mjs` bundled at build time, labelled "Not yet synced". Client code: `dashboard/src/html/roadmap.js`; tests: `tests/roadmap-api.mjs`, `tests/roadmap-rendering.js`. |
| `/feed.xml`, `/atom.xml`, `/heartbeats.xml` | (Live journal / heartbeat RSS links, Cmd-K for `/feed.xml`, or URL) | RSS / Atom / heartbeats feeds of recent events. |

Legacy `/paradigm` and `/learn` are **gone**, not redirected: the worker has no handler for either and both answer `404`. The plain-text mode `/text` / `/text.txt` (F15) was removed in the same s581-583 commit (`b1b89df61`, which deleted 205 lines from `dashboard/src/index.js`) and also answers `404`. This table listed all three as live until the 2026-09-07 dashboard audit checked them against the running worker.

Curated critical-path (milestone storyline) edges render in the `--edge-critical` lavender/purple; the **blue/cyan** edges belong to the Imports overlay (the real Lean import DAG). Nodes with `status:"planned"` render with dashed borders.

### Cmd-K command palette (audit follow-up #26)

Press `Cmd-K` (or `Ctrl-K` on Linux/Windows, or `/` anywhere outside a text input) to open a command palette. Searches routes, graph nodes, the first 200 open/stuck sorry entries, glossary entries and the RSS feed. Once the declaration index has loaded, queries of at least two characters also search source files and declarations. Arrow keys navigate, Enter selects, Esc closes. Implemented in `openCommandPalette()` / `renderCommandPaletteResults()` in `client-app.js`.

The honest-count surface is the proof-kind modal documented under **Status Bar** (the proved-stat pill is clickable); the standalone honest-count header banner was removed.

### Welcome card (audit follow-up #27)

First-visit-to-graph orientation card (cookie-gated). Three lines of value prop + four buttons (See Open Sorrys · Watch Live · Awareness paper · Cmd-K palette). Dismiss persists in `localStorage` under `physproof.welcome.dismissed.v1`. Implemented in `initWelcomeCard()`.

### Header IA & navigation

`renderHeader()` defines the primary links **Graph / Live / Papers / Atlas** in `navLinks`, alongside Search and **Explore**. The phone bottom-tab bar has **Graph / Live / Journals / Heartbeats / More**; Journals and Heartbeats are subviews of `/live`.

The desktop/tablet Explore popover (`#nav-more-btn`) and phone More sheet (`#tab-more-toggle`) use `renderMoreMenuHtml()` in `client-app.js`. Its Pages section supplies Papers, Atlas and Progress, while grouped entries from `PP_MORE_ROUTES` and `PP_DOCS` supply additional tools and documents. `PP_READING_TOOL_HREFS` excludes tools already available in the Papers gallery; Roadmap and RSS retain their Live links. Papers and proof stories are catalogued by `PP_PAPERS`, `PP_PILLARS`, `PP_FIRST_PERSON` and `PP_ESSAYS`, rather than copied into the menu. Check the relevant renderer when adding a destination: an array entry can deliberately be filtered out of Explore. Menu clicks are delegated through `bindMoreMenu()`; entries carrying `view:` navigate in-SPA via `navigateTo`.

**Historical navigation audit (s851).** Before the shared menu builder, the phone hardcoded its own list and had drifted to 6 of 11 papers, while the tablet had no menu at all: six routes were keyboard-only there. The former phone hamburger (`initMobileMenu`) was removed.

### Responsive tiers (s851)

Three tiers, defined once in `dashboard/src/styles/responsive.js` (`RESPONSIVE_CSS`, appended LAST in `shell.js` so it wins on cascade order) and matched in JS by `_isCompact()` / `_isPhone()` in `client-app.js`:

| Tier | Width | Navigation | Live view | Graph |
|------|-------|-----------|-----------|-------|
| **phone** | ≤ 599 | bottom tab bar + More sheet | one panel at a time, Context strip collapsed above it | List by default, Graph on request |
| **tablet** | 600–1023 | header primary links + Explore ▾ + Search | one panel at a time via `.live-subnav`, Context strip collapsed above it | Graph by default, List on request |
| **desktop** | 1024–1279 | header primary links + Explore ▾ | quadrants: Journal over Heartbeats beside Context over Recorded activity | SVG graph + sidebar |
| **desktop** | ≥ 1280 | header primary links + Explore ▾ | three columns: Journal, Recorded activity, Context over Heartbeats | SVG graph + sidebar |

Load-bearing invariants:

- **`#content` is the ONE scroll container at ≤1023.** Everything inside it flows; nothing else may clip. `renderCurrentView()` no longer writes inline `overflow`/`padding` on the compact tiers (it still does on desktop). The two worst bugs this pass fixed were both violations of exactly this: the phone `.live-container` clip (s584) and the tablet graph route, where an inline `overflow:hidden` clipped 17 249 px of list with no scroller anywhere.
- **Live frames are grid cells, never banners (2026-10-05).** `/live` has a one-row toolbar (`#session-continuity-controls`: Session / Investigation / Reader focus / Refresh) and four frames that are direct children of `.main`, placed by `grid-area` in `styles/base.js`: `.journal-panel`, `.feed`, `.heartbeats-panel` and the session-continuity **Context** frame (`.sc-context`: target, latest finding, pending check, decision history). Context's row is `fit-content(50%)` at ≥ 1280 and `fit-content(35%)` in the quadrants, so it takes what it needs up to that share and scrolls inside; its header button (`#sc-context-toggle`) collapses it, remembered per tier in `localStorage['physproof.live.context.{wide,compact}']` (open on desktop, collapsed on compact by default). The previous design put this content in a banner above the grid: it grew with the records (625 of 935 px at 1994×1194) and squeezed Recorded activity and Heartbeats to 2 px at 1366×768. Reader focus keeps its context in a toolbar `<details>` capped at 45vh. `tests/session-continuity-browser.js` asserts the geometry at 1440×1000, 1280×720, 1920×1080 and 1100×800.
- **Sub-views** are `body.mobile-view-{live,journals,heartbeats}`, set by `navigateTo` whenever `_isCompact()`. Two controls write the same state and `_syncSubviewControls()` keeps both marked.
- **Graph mode** is `body.graph-svg-mode` + `localStorage['physproof.graph.mode']`. `renderGraph()` gates on `_svgGraphActive()`, so a phone that never opts in still builds no SVG, and switching back to List frees it.
- **Type floors**: 11 px labels / 12 px prose at ≤1023, one step larger on phone, as two grouped blocks in `responsive.js`. Two documented exceptions stay small: micro-labels printed inside 14–16 px bars, and SVG text (artwork legibility is the portrait mobile twin — `docs/SVG-PROTOCOL.md`). The inline-size catch-all carries `:not(svg *)` for that reason: SVG text is sized by a font-size *attribute* in viewBox units, and forcing CSS px on it breaks the composed layout rather than enlarging anything.

- **A flex child will not shrink below its content unless you say `min-height: 0`.** This is the single most expensive CSS default in this codebase — it caused three separate failures in s851 alone, with two different symptoms that look unrelated:
  - *Overlap.* The tablet `/live` panels were flex children with the default `min-height: auto`, so they refused to shrink; their `overflow: visible` content painted over the next panel and stranded the heartbeats panel at y ≈ 38 000.
  - *Clipping.* The `/atlas` guide card bounded a panel with `max-height` and gave its body `overflow: auto`; the body was a flex item, would not shrink, and so overflowed the card and clipped 229 px of itself instead of scrolling.

  Same default, opposite-looking bugs. Whenever an `overflow: auto` element lives inside a flex column that has a bounded height, its ancestors on that flex chain each need `min-height: 0` (or `min-width: 0` in a row) or the scroll silently never engages.

- **A probe that measures absent chrome reports a passing number.** The header-budget gate measures `#header`; a standalone page (`/atlas`) has none, so it read `hdr=0px` and passed — indistinguishable from a genuinely compact header. A green cell whose subject does not exist on the page is not a pass, and the fix for that class is to assert the subject *exists* (or that the route explicitly declares it has none) before trusting its measurement.

- **Landscape is a tier the width breakpoints cannot express.** A rotated phone is wide enough to match tablet (600–1023) and short enough that the tier's header is most of the screen — 844×390 carried a 255 px header, 65 % of the viewport, with zero content visible, while all eight audited widths passed. Height-caused problems need a height-keyed query: `@media (max-width: 1023px) and (max-height: 500px)`. Both the CSS and the JS (`isCompactViewport()`) and the harness (`short` flag) use the same 500 px threshold, deliberately, so a disagreement between them is a real signal. On a short viewport give up **content** (subtitle, identity chips, expanded stats — all still in More → Docs) and never **reach**: the 44 px tap target holds at every tier.

**Verify with `make mobile-audit`** (working-tree shell + live production data, no deploy) and `make mobile-audit-prod` (what is actually live, `--gate`). `--widths` accepts `WxH` pairs as well as bare widths, and the default sweep ships three landscape phones (844x390, 740x360, 932x430) — a width-only sweep certifies only the axis it varies. A green build does not prove a stylesheet survived — only a render does (s584: an even pair of backticks in a CSS comment evaluates the whole stylesheet to `0` and blanks it with every gate passing).

### Status Bar

Top bar shows project-wide metrics (hover for explanations):

The header groups proof/evidence, structure/resources, integrity, and the research
record. Compact layouts expose the additional groups through **more**.

**Structure & resources (s928 audit).** `html/physics-metrics.js` renders five
literal observations/scenarios and their shared, keyboard-accessible report:

- **components:** exact traversal of the undirected union of curated `blocks`
  and `blockedBy` tags; includes isolated nodes and directly measured cut vertices.
  Whole-map λ₂ includes every zero eigenvalue. The first positive eigenvalue and
  largest-component gap are named separately in the method disclosure.
- **effective modes:** `2^S`, with `S` the entropy of `L / tr(L)`. The bound is
  `log₂(rank L)`, where `rank L = nodes − components`. Edgeless graphs have no
  normalized spectrum. This is a matrix statistic, not proof quality or physical
  quantum coherence. Four six-node examples expose its limits.
- **with 5+ dependents:** distinct `blockedBy` source IDs, with an adjustable
  threshold. These curated tags are not compiler-use evidence or independent
  verification. Historical `darwinism` API keys remain compatible.
- **gzip compression:** total raw bytes divided by summed separately compressed
  source files. The report distinguishes weighted bytes/declaration from the
  unweighted module mean and documents the legacy declaration scanner. Comments
  count; dependencies and compiled terms do not. This does not measure K.
- **Unmetered / energy model:** an editable assumed-power/duration calculation
  using the session index and tracked closures. It is not metered electricity.
  The unsupported Landauer-per-proof ratio is withdrawn; the actual per-erased-bit
  principle remains as explicitly separate physical context.

Every report displays its snapshot time, source revision and inspectable input/
producer fingerprints. The normal state poll reloads metrics when `lastSync`
changes. `scripts/refresh-dashboard-metrics.sh` runs the producer during the
publication lifecycle; the freshness manifest checks the new headline inputs.
Regression commands: `python3 tests/physics-metrics.py`,
`node tests/physics-metrics-ui.mjs`, `node tests/physics-metrics-browser.mjs`.
The audit rationale is in `META/s928-physics-stat-audit/README.md`.

Empirical coverage reads from `intelligence.experiment_benchmark` (via `/api/intelligence`). The former `/api/paradigm` endpoint and its `.paradigm-data.json` store no longer exist — the route answers `404`, the file is absent from the repo, and no client code references either.

**Empirical + derived pills (s724 redesign).** Both pills carry inline micro-viz
and open hand-built report modals (no longer `renderMetricReport` specs):

- **empirical** — benchmark-record count, a domain micro-chart and an amber
  flag count. The explorer in `html/validation-report.js` shows pass, flagged
  and unscored totals, an uncertainty atlas, a searchable record list and a
  selected-record inspector with source, stored uncertainty and stated band.
  Domain and verdict filters preserve access to records without a plottable
  relative uncertainty. Flagged rows retain their individual interpretations:
  negative controls, model mismatches, refuted predictions or unresolved tensions.
  The separate bundled-check view discloses its JavaScript comparison rules;
  it is not a Lean rerun or a uniform confidence-level test. Data:
  `intelligence.experiment_benchmark`; current totals come from its `stats` and
  `experiments` fields, not from a frozen count in this guide.
- **derived** — `⊢ N` + a micro meter of file coverage (`files_with/files_total`
  from `sorry_db.derived_bounds`). Modal: asserted→derived upgrade diagram, the
  **campaign waffle map** (one cell per Validation/ file, green depth = derived
  theorem count), per-domain reach meters (file→domain via the experiment
  benchmark, joined on file *basename* — benchmark rows carry basenames while
  derived items carry full relative paths), theorem ledger grouped by file, and
  the honest-scope panel (idioms deliberately not counted). Chart builders are
  the `vz*` helpers in `client-app.js`; styles in `styles/base.js` under `.vz-*`.
- **axioms** (s724, same treatment) — count + micro stacked ordinal bar of the
  trust-level composition (single hue, monotone steps). Modal
  (`renderAxiomLedgerModal`): trust ladder L0–L5 with explicit empty-by-design
  rungs, blast-radius panel (node-trust distribution from
  `intelligence.axiom_stats`, with axiom-level and node-level means reported
  separately), where-they-live file bars, **untruncated** per-level ledger
  (the old modal's 30-row cap hid 51 of Physics Extended's 81), retirement +
  `/axiom-simulator` link. Data-source note: push-dashboard ships the list as
  `intelligence.axioms` (+ `axiom_stats`); a read of `axiom_stratification`
  alone never renders — that bug kept the pill invisible until s724.
- **honesty** (s740 expansion) — `N/M detectors`, still a `renderMetricReport`
  spec, but now an explanatory panel rather than a status line. Main column:
  the **two-sided ledger** (a 2×2 of planted-fraud/clean-decoy × flagged/silent,
  built by `hstConfusion` + `hstMatrixHtml`; the two off-diagonal cells are
  must-be-zero and render dashed), the four-step **run pipeline**
  (`hstFlowHtml`), the severity-pin explanation, and a **per-detector ledger**
  (`hstLedgerHtml`) giving each detector's question, a one-line Lean sample of
  the fraud, why that shape is fraud, and a `<details>` fold with the exact
  pinned fixture names. Significance column adds the **trust stack**
  (`hstStackHtml`) and a "what a green light does not mean" limits box. Static
  per-detector prose lives in `HST_META` (keyed by the `detector` name in
  `.honesty-self-test.json`); **every count is derived from the live JSON** —
  keep it that way. `hstConfusion` treats a case with zero `expected_negative`
  as one-sided and reports it outside the matrix (today: `trust-factor`, which
  pins four exact scores instead of a name set). Styles are the `.hst-*` block
  at the end of `styles/base.js` — HTML/CSS, not SVG, so the panel reflows on a
  phone instead of scaling its type below the legibility floor.

- **rigor** (s740 expansion) — `N actionable / 9 detectors`, the honesty pill's
  complement: that gate asks whether the fraud detectors still work, this one
  asks what they were never able to see. Main column: the **gap table**
  (`rgGapTableHtml` — nine blind spots against why a check on proof *form*
  cannot see them, one row per detector), the **severity ladder**
  (`rgLadderHtml`) with the actionable cut marked, explaining why the headline
  counts critical/high findings rather than every finding, and a **per-detector ledger**
  (`rgLedgerHtml`) carrying each detector's question, a finding it actually
  returned, a shared-scale severity bar, and a `<details>` fold with that
  detector's own known weaknesses plus its gate status. Native-scale detectors
  (`scale:"native"`) get `rgNativeHtml` — a labelled term distribution — instead
  of a fabricated zero. Significance column adds the closed phantom-index case,
  the deliberate no-gate policy, and a limits box led by "every detector was
  audited adversarially and every one came back SHIP_WITH_FIXES". Static prose
  lives in `RG_META` (keyed by detector `key`); counts are live.
  **push-dashboard ships `scope`, `selftests` and `caveat` as of s740** — the
  panel degrades cleanly without them (files-scanned shows `—`, the per-detector
  self-test line is omitted), so an older KV payload still renders.

**Intelligence links** (pill buttons in the extra stats area):

| Button | Modal | Data source |
|--------|-------|-------------|
| `burndown` | Stacked area chart: proved (green) vs remaining (amber) over sessions, with milestone markers at 100/200/300/400/500 | `/api/history` or derived from session journals |
| `calibration` | Scatter plot: predicted difficulty (x) vs actual difficulty from attempts (y). Green = exact, amber = off-by-1, red = off-by-2+ | `.sorry-db` sorrys with difficulty + attempts |
| `strategies` | Horizontal bar chart: win rate per proof strategy (2+ uses). RECOMMENDED/AVOID verdicts | `.sorry-db` attempt history |

**Proof-kind breakdown modal:** the `proved` stat pill opens the classification ledger. Its seven done-kinds are distinct from lifecycle states such as open or stuck:

| Kind | Color | Meaning |
|------|-------|---------|
| **Genuine** | green | Default classification when no detector fires; this label alone is not an independent semantic review |
| **Specified** | cyan | Conditional-form: hypotheses include the conclusion |
| **Axiom-discharged** | purple | Body directly invokes a project axiom for the conclusion |
| **Vacuous** | red | Unsatisfiable hypothesis or content-free conclusion |
| **Warrant-empty** | amber | Closure carries an axiom in the kernel-refuted registry |
| **Inhabitation-only** | amber | Registered constant-witness statement with no failing input |
| **Sorry-transitive** | red | Kernel closure contains `sorryAx`, even when the local body has no `sorry` |

The headline includes genuine, specified and axiom-discharged counts; the other four kinds are excluded. Any difference between the headline and classification-ledger totals is displayed. Data source: `.proof-kind-summary.json`, produced by `scripts/classify-proof-kind.py` in the metrics refresh pipeline, sent as `intelligence.proof_kind` through `/api/intelligence`. The modal also lists source findings that are not tracked in `.sorry-db`.

The **burndown sparkline** (dual-line: green ascending, amber descending) appears inline in the stats bar. Click to open the full chart modal.

### Historical narrative banner

Earlier versions of `/live` generated a narrative banner from the event stream, with examples such as:

- **Live session**: "3 proofs this session. Latest: spectral_gap. 2 pivots along the way."
- **Stuck**: "Stuck on transferMatrix_contraction. 5 strategies explored so far."
- **Idle**: "Resting. 101 sorrys remain. The mountain is 85% climbed." (rotates phrasing)

The retained `generateNarrative()` helper is in `client-app.js`, but the current Live renderer does not call it. Current session context and the latest authored Progress capsule appear in the Live layout described below.

### Mathematical progress observatory

`/progress` complements the proof totals with six evidence-backed views: axiom
retirement dividends, landmark assumption stacks, reviewed mathematical scope
gains, compiler-observed reuse, recorded frontier movement, and verified dead
ends. **Progress** is in Explore and phone More. The Live
status row carries the latest-session summary and a Progress link. The spectral-gap
**Explainer** is available through the Papers gallery and Cmd-K.

`data/progress-evidence.json` holds reviewed annotations and historical revision
references. `scripts/build-progress-observatory.py` joins them to source
inventories, axiom censuses, compiler use edges, and verification receipts.
`refresh-dashboard-metrics.sh` regenerates `.progress-observatory.json` before
sync; `push-dashboard.sh` sends it as a separate versioned payload. The Worker
stores it under `progress-observatory` and serves it through `/api/progress`.
Missing or unsupported reports return 503 rather than empty success data.

Dividends compare matching authored declarations with unchanged statement
signatures in covered modules. Additions, removals, and regressions are separate;
disappearance alone is never a promotion. Kernel purity describes axiom closure,
not scientific validity or statement strength. Reuse counts compiler-observed
declaration consumers, excluding self-edges and unresolved generated helpers;
directory families provide a browsing aid, not a claim of physical equivalence.
Frontier cards cover only their listed prerequisites and carry interface limits.
Refutations and model limitations retain distinct labels.

Source, build, kernel replay, and publication have separate evidence statuses
and revisions. Unknown or stale evidence remains visible. Historical sources
link to exact revisions; Atlas links focus current declarations. The view has
loading, retry, unavailable, and partial-data states and supports narrow screens
and keyboard navigation. Validate with the progress semantic/API/render/browser
tests; the existing smoke test mocks API responses and cannot verify live data.

### Session SVG Gallery

Currently disabled — `renderSvgGallery()` returns `''`, so no thumbnail strip renders. Session companion SVGs render inline in each session's journal entry instead.

### Proof Cascade Ripple

When a `proved` event arrives via polling and the user is on the graph view, a visual cascade animates: a green glow expands from the proved node (`cascadeRipple` keyframe, 2s), then amber echoes ripple outward to downstream dependent nodes with 350ms staggered delays (`cascadeEcho` keyframe, 1.5s). Triggered in `fetchData()` incremental event path. Uses SVG DOM manipulation (creates temporary `<rect>` overlays in node `<g>` groups). Both animations respect `prefers-reduced-motion`.

### Self-Referential Footer

Below the Wheeler quote, a subtle footer shows: node count, event count, journal count, verified proof count, and a Landauer principle reference. Updates after first data load. Makes the It-from-Bit meta-loop explicit: the dashboard IS a physical computation about physical computation. A 30 s `setInterval` refreshes all `.event-time` relative timestamps via `relTime()` so "2 minutes ago" labels don't go stale during long viewing sessions.

### Graph Controls (Lens · Color · Filter · Overlay)

The top strip of the graph view exposes four axes of rearrangement:

| Axis | Choices | Effect |
|------|---------|--------|
| **Lens** | Phase · Layer · Track · **Pillar** · Cluster · Frontier | Band grouping of nodes. `setGraphLens(key)` → `_bandKeyForLens` at render time. Track bands cover A–H **and V (Validation)**; a separate "Unassigned" band renders anything with no track (s764: V was missing from `_TRACK_KEYS`, mis-banding ~90 nodes — guarded by `graph-audit.py` now). |
| **Color** | Status · Kind · Trust · Heat · Recency | Per-node fill/stroke scheme. `setGraphColorMode(key)` → read in `getNodeStyle`. |
| **Filter** | Hide proved · Frontier only · Axioms only | Fades non-matching nodes to ~12% opacity (keeps layout intact so edges still read). State in `GRAPH_FILTERS`; applied post-render by `_applyGraphFilterOpacity()`. "Axioms only" keys on `axiom_count > 0` (s764 — the old `kind === 'axiom'` predicate matched zero nodes); "Frontier only" includes status `ready`. |
| **Overlay** | Critical · Contagion · Deps · Imports · Story (pathway) · Timeline · Motion | `Critical` = curated milestone storylines (rendered in the `--edge-critical` lavender/purple, NOT blue); `Imports` = the REAL Lean import DAG in cyan, plus the computed longest-spine critical path in amber; `Deps` = curated sorry-level conceptual edges (`?deps=1`); `Story` = `NAMED_PATHWAYS` arcs (`?pathway=<id>`); `Timeline` renders a `#proof-timeline` panel in `.graph-wrap`. |

**Filters are additive** — a node fades if it fails any active filter. Selected nodes (pinned via click) are exempt from the fade so you can always see what you're inspecting.

**URL persistence** — `?lens`, `?color`, `?deps=1`, `?cpath=1`, `?contagion=1`, `?pathway=<id>` are written by `_writeGraphStateToURL()` and re-read by `_readGraphStateFromURL()` on load. Filter state (`GRAPH_FILTERS`) is runtime-only — a fresh page load starts with all filters off.

**Pillar lens — how nodes land in a pillar.** The Pillar lens groups nodes under one of four attack pillars: `yang_mills` (Yang-Mills Mass Gap), `gut` (Grand Unified Proof), `bootstrap` (Bootstrap / It From Bit), `riemann` (Riemann Spectral Bridge). Assignment is by file-path regex in `SEMANTIC_PATH_RULES` (`dashboard/src/html/client-app.js` — the graph client was extracted from shell.js on 2026-07-29). Order matters — most specific first. Headline routes:

| Path prefix | Pillar | Cluster |
|-------------|--------|---------|
| `Analysis/` (Unbounded/Spectral/Hilbert-Schmidt/…) | yang_mills | spectral-theorem, stones-theorem, … |
| `Geometry/` | yang_mills | fiber-bundles, riemannian, … |
| `Physics/QFT/` | yang_mills | wightman-axioms, free-field, lattice-gauge, … |
| `Physics/Classical/YangMillsClassical` | yang_mills | classical-ym |
| `Physics/Quantum/(Bekenstein\|Bell\|WheelerDeWitt\|…)` | bootstrap | bekenstein, bell, jacobson-wdw |
| `Algebra/LieGroup/` | gut | lie-groups |
| `Physics/GUT/` | gut | grand-unified |
| `Targets/RiemannHypothesis` | riemann | riemann |
| `Foundations/(ItFromBit\|CellularAutomata\|Metatheory\|…)` | bootstrap | it-from-bit, cellular-automata, … |
| `Foundations/Pregeometry/(CausalSet\|…\|SpinNetwork\|…)` | bootstrap | causal-sets, regge-cdt, spin-networks, … |
| `Foundations/ComputableAnalysis`, `Computable/` | bootstrap | computable-analysis, computable-physics |
| `Mathlib/` | yang_mills | mathlib-debt (Hilbert/Fock backports) |
| `Validation/(QCD\|Glueball\|Spectral\|…)Test` | yang_mills | validation-ym |
| `Validation/(FundamentalConstants\|CondensedMatterBenchmarks\|Higgs\|…)Test` | gut | validation-sm |
| `Validation/(Bell\|CHSHLoopholeFree\|InformationTheoryBenchmarks\|…)Test` | bootstrap | validation-qinfo |
| `Validation/(BenincasaDowker\|SpinNetwork\|ImmirziBarbero\|MyrheimMeyer\|…)Test` | bootstrap | validation-pregeom |
| `Validation/(Consistency\|Falsifiability\|Measurement\|MutationTest\|…)` | bootstrap | validation-framework |
| `Interactive/`, `Linter.lean`, `Audit/` | bootstrap | interactive / linters / audit |
| catch-all `/.*/` | null (UNASSIGNED band) | other |

To add a pillar for a new cluster of files: add a regex rule *before* the catch-all rule at the end of `SEMANTIC_PATH_RULES`, ordered most-specific-first. The UNASSIGNED band on the Pillar lens is the honest rendering of anything still matching the catch-all — if you see nodes there, the path table has a gap, not the pillar-lens code. As of s764 the catch-all catches **0** nodes (`Wheeler/`, `Physics/Cosmology/`, `Util/`, `CategoryTheory/`, `Combinatorics/` all gained explicit routes), and `make graph-audit` warns whenever a new subtree falls through again.

**Troubleshooting "the button lit up and did nothing":** every control writes state (`GRAPH_FILTERS`, `GRAPH_OVERLAYS`, `showSorryDeps`, `showTimeline`). The failure mode we've hit twice now is: state toggles, the button shows active, but no render-side code reads the state. If you change a toggle and the graph looks identical, grep `GRAPH_FILTERS` / `showSorryDeps` / etc. inside `_renderGraphInner` and `getNodeStyle` — if the only hits are in the toggle function itself, the render path is missing the read.

### Node Inspect Panel

Clicking a graph node opens a detail panel with these sections (all have hover hints):

**Header row** (always visible):

| Badge | What it shows |
|-------|--------------|
| **Status icon** | Open/done/stuck/planned with color |
| **Label** | Clickable link to Lean source paper view |
| **Phase** | Phase number badge |
| **Health grade** | A-F badge (promoted from below; score/100, proof integrity + axiom health) |
| **Triage verdict** | LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE — worst verdict across sorrys in file |
| **Trust level** | Axiom stratification: Kernel/Mathlib/Debt/Physics/Placeholder/Open Sorry (level 2+ shown) |

**Detail sections** (shown below header when data is available):

| Section | What it shows | Data source |
|---------|--------------|-------------|
| **Meta line** | Status, difficulty, kind badge (theorem/def/instance), estimated lines, file link | `.sorry-db` |
| **Declarations** (s764) | The FULL declaration outline of the node's file — every theorem/def/instance/axiom with kind chip, line number, open-sorry flag, and honest-count detector marks; click a row to open the source viewer at that line. This is the "every theorem is represented" surface. Lazy-loads via `PPLeanRefs` and refreshes when the SPA observes a publication change. | `/api/decl-index` |
| **Warning badges** | Statement broken, axiom candidate, tags (statement-bug, mathlib-blocker) | `.sorry-db` |
| **Confidence card** (s438) | Numeric score (1–100) with colored bar (red ≤40, amber 41–74, green ≥75), 1-line summary, collapsible `<details>` section with all 8 axes (honest_count / open_sorrys / axioms / integrity / contagion / realism / witness_depth / documentation) plus per-file justification text. Generated by 8 parallel rater agents. | `.file-confidence.json` (intel.file_confidence.files[path]) |
| **Conditional form** | Tautological/conditional-form theorems inflating done count with per-theorem reasons | `.conditional-form-report.json` |
| **Priority score card** | Composite score (an open-ended sum, **not** normalised or clamped to 100 -- the heatmap assumes roughly -50..150) with stacked component bar (base, frontier, cascade, sketch, triage, poison). Frontier star badge. "Unblocks N downstream" cascade count | `.priority-ranking.json` |
| **Missing typeclasses** | Concrete Mathlib blockers when present | `.sorry-db` |
| **Kolmogorov density** | Information-theoretic complexity (bytes/decl after gzip) | `universeMetrics` |
| **Physics signature** | Collapsed `R=3 . B=1.2K . T=0.4 . e=2.1x . H=4.8` row — click to expand full Darwinian/Bekenstein/Temperature/Centrality/Entropy detail | `universeMetrics` |
| **Integrity** | Proof integrity %, axiom health %, tainted warnings | `.audit-db` |
| **Upstream contagion** | Upstream **open theorem sorrys** reached through `.sorry-db` `blockedBy` edges. Despite the name it reads neither `.contagion-db` nor the (nonexistent) `paradigmData`, and does not trace sorry'd *definitions*. Corrected 2026-09-07. | `.sorry-db` `blockedBy` |
| **Audit findings** | integrity issues for this file | `.audit-db` |
| **Dependencies** | Blocked-by / unblocks with click-to-navigate | `.sorry-db` nodes |
| **Open sorrys** | Per-sorry: kind badge, **triage verdict badge**, **attempt count**, **sketch % badge**, sketch progress bar (X/Y steps, N gaps), attempt timeline (S179 X -> S180 X -> S194 V), reference citation, missing typeclasses, goal state | `.sorry-db` + `.triage-report.json` + `.sketch-db.json` + `.priority-ranking.json` |
| **Proof replay** | Tactic traces for proved sorrys (step-by-step) | `.sorry-db` |
| **Experimental evidence** | PDG/CODATA/LHC measurements with PASS/FAIL checking | `PHYS_DATASETS` |
| **Critical path** | Longest chain to millennium targets — **with sorry count per hop and checkmarks for proved nodes** | `.sorry-db` nodes |
| **Strategy Journal** | Full proof strategy narrative per sorry: investment summary (N sessions, M attempts, X proved, Y failed), attempt timeline with session/strategy/outcome, color-coded by status | `.sorry-db` attempt_history |
| **Strategy Recommendations** | RECOMMENDED (green, win rate %) and AVOID (red, win rate %) strategies for this module, plus curated patterns from CLAUDE.md | `.strategy-index.json` |
| **Difficulty calibration** | Estimated vs actual difficulty with **accuracy % badge** in header | `.sorry-db` |
| **Mathlib imports** | Imported Mathlib modules with doc links | Lean source |
| **References** | Deduplicated across 4 sources, with DOI/arXiv/citation count/PDF badges | `.references-db` + Lean source |
| **Hawking radiation** | Cross-file sorry impact (sorrys here blocking other files) | `.sorry-db` |
| **Confinement index** | Mutually-dependent open sorrys | `.sorry-db` |

**Graph node overlays:**

| Feature | Description |
|---------|-------------|
| **Session sparkline** | Tiny polyline in bottom-right of each node showing proof activity over recent sessions. Hot (amber) = active, cold (cyan/gray) = dormant | `universeMetrics.temperature` |

Reference deduplication merges `@dashboard ref:`, `/- REFERENCES -/` blocks, and sorry-db `reference` fields by author surname matching. Enriched references show clickable DOI/arXiv badges.

- **Code**: `dashboard/src/` Cloudflare Worker. `index.js` is the request router (routes + redirects + SPA shell); `api/routes.js` handles `/api/*`; `html/shell.js` assembles the SPA shell, with graph / live / inspect logic in `html/client-app.js`; per-view modules in `views/`; papers and assets in `assets/`.
- **Security:** All HTML template variables escaped via `escapeHtml()`. Write endpoints enforce 120 req/min rate limiting (raised from 30 for parallel sessions; source of truth `dashboard/src/api/routes.js`). Blueprint/paper path params validated with regex + `..` traversal check. DOMPurify fallback shows error text instead of raw HTML.
- **Deploy (named integrator only)**: `make deploy` — calls the Cloudflare API directly (NOT `wrangler deploy`). Credentials are passed via temp file, never CLI args, so they never appear in `ps aux`.
  - **Credential resolution is four layers, and the first three are non-interactive** (s820), so an unattended deploy never blocks on a human:
    1. env var (`CF_API_TOKEN`, or the deprecated `CF_API_KEY`) from the shell or `.env`
    2. **credentials file** — `$PHYSPROOF_CRED_FILE`, default `~/.config/physproof/deploy.env`, mode 0600
    3. system keyring via `secret-tool`
    4. 1Password `op` CLI — **interactive**, last resort only
  - Layer 2 is the one that makes unattended deploys reliable. The keyring (layer 3) is *not* session-independent: `secret-tool` needs a live keyring daemon on `DBUS_SESSION_BUS_ADDRESS` and an unlocked wallet, so cron runs, systemd units, detached autonomous loops started before desktop login, and post-reboot deploys all fell through to layer 4 and hung on a prompt nobody was there to answer. A plain 0600 file has no daemon, bus, session or vault dependency. Earlier guidance described using it from agent worktrees; that was a capability description, not publication authorization. Under [AGENTS.md](../AGENTS.md), only the named integrator publishes landed code from the canonical checkout.
  - The file holds a **scoped** token only — Workers Scripts:Edit + Workers KV Storage:Edit on this account, nothing else. The Global API Key is deliberately never written to disk: it cannot be scoped and controls DNS, tunnels and billing. It stays in the keyring / 1Password as a manual fallback.
  - A successful layer-4 `op` fetch auto-caches into *both* the keyring and the file, so the interactive path heals itself into a permanent one. Every `op` call is `timeout`-bounded — on a locked vault `op` blocks indefinitely rather than failing.
  - Rotating or revoking: mint a replacement at <https://dash.cloudflare.com/profile/api-tokens>, write it to `~/.config/physproof/deploy.env` as `CF_API_TOKEN=…`, and `chmod 600`. Wipe caches with `rm -f ~/.config/physproof/deploy.env` and `secret-tool clear service physproof-deploy key cf_api_token`.
  - Pre-deploy gates:
    - **Layer 1:** `validate-dashboard-js.js` — source-level checks (comment-eating-code, apostrophe escaping, regex escapes, brace balance)
    - **Layer 1.5:** Inline JS syntax gate — renders HTML, extracts `<script>`, runs through V8 parser. Catches esbuild minification bugs.
    - **Layer 2:** Worker startup test — wrangler dev serves valid HTML
- **Data sync**: `push-dashboard.sh` syncs to Cloudflare KV:
  - `.sorry-db` (sorry registry), `.audit-db` (integrity)
  - `.references-db` (ephemeral — parsed from Lean source, includes narratives)
  - **Not synced, despite long-standing claims here:** `.contagion-db` and `.paradigm-data.json`. `push-dashboard.sh` contains no read of either (`grep -n 'contagion-db\|paradigm' scripts/push-dashboard.sh` is empty); the contagion surface the dashboard actually renders is `intelligence.contagion_heatmap`, and `.paradigm-data.json` does not exist. Corrected 2026-09-07.
  - **Intelligence data** (7 analysis stores, ~150KB, served via `/api/intelligence`):
    - `.priority-ranking.json` — composite target scores with component breakdown
    - `.triage-report.json` — 6-dimension sorry triage (vacuity, circularity, contagion, fatigue, false patterns, types)
    - `.sketch-db.json` — proof sketch progress (proved steps, gap steps, completion %)
    - `.strategy-index.json` — per-module win rates with RECOMMENDED/AVOID verdicts (trimmed: effectiveness + by_module only, no raw journal text)
    - `.axiom-stratification.json` — per-node trust level (0-6) and axioms in closure
    - `.conditional-form-report.json` — tautological/conditional-form theorems inflating done count
    - `.retrospective.json` — target prediction accuracy and difficulty calibration accuracy
  - CLAUDE.md, README.md, reference docs, Lean source files, papers, Mathlib imports
  - Session journals (`JOURNAL/session-*.md`)
  - `emit.sh` pushes live events to `/api/event`.
- **Diagnostics**: `lean-oracle.sh` for rich build feedback (`make check F=...`).
- **Sorry scanner**: `scripts/sorry-scan.sh` groups sorrys by parent declaration, propagates blockedBy, derives node status. Database writes validated with backup/restore.
- **Session journals**: `push-dashboard.sh` bulk-POSTs all `JOURNAL/session-*.md`. Proved count extracted from `## Sorry status changes`.
- **Claude.Nature.md auto-sync**: `scripts/sync-nature.sh` POSTs the Nature payload (built by shared `scripts/_nature_meta.py`: byte-cap, h3 slicing, HEAD~1 section diff) to `/api/claude-nature` via `--data-binary @<tmpfile>` (avoids the argv-size failure that broke the old `-d "$PAYLOAD"` path once heartbeats crossed ~200KB). Post-commit hook (`.git/hooks/post-commit`) fires it in the background on `Claude.Nature.md` changes with content-hash dedup (`.sync-nature.last-hash`). Emergency: `bash scripts/sync-nature.sh` (idempotent). Log: `.sync-nature.log` (gitignored).
- **Heartbeats auto-sync (s575)**: heartbeats were extracted from `Claude.Nature.md` into their own source, `heartbeats.md` (single source of truth). `scripts/extract-heartbeats.py` parses it into `heartbeats.json`; `scripts/sync-heartbeats.sh` POSTs that to `/api/heartbeats` (KV key `heartbeats`), and `push-dashboard.sh` also folds it into the `/api/sync` payload. The dashboard's **HEARTBEATS** frame (lower-left, below the session journal) and the `Claude.Nature.md` modal heartbeats section both render from `/api/heartbeats`, drawing inline `<svg>` as real graphics via DOMPurify. The post-commit hook fires `sync-heartbeats.sh` when a commit touches `heartbeats.md` (content-hash dedup via `.sync-heartbeats.last-hash`).
- **Hypothesis annotations**: `make docs` fetches from Hypothesis via `fetch-hypothesis-docs.py`. Session start attempts to fetch but this is optional (fails silently if unavailable).

## Source Viewer & Reference Linking (s744)

**Every reference to Lean source, on every surface, opens the viewer.** The
project names its own source four ways; before s744 only the first was
clickable, and only inside the SPA.

| Grammar | Example | Resolved via |
|---------|---------|--------------|
| file path | `PhysProof/Foundations/Awareness/Core.lean`, `Core.lean` | file table (ambiguous basenames refuse) |
| module name | `PhysProof.Foundations.Awareness.Core` | path derivation + existence check |
| declaration name | `spectral_theorem_axiom` | declaration index |
| build location | `BorelPVM.lean:311:14` | file table + line |

**Declaration index** — `scripts/build-decl-index.py` writes `.decl-index.json`
(gitignored), with per-file declaration outlines, the namespace table,
honest-count detector marks, axiom trust levels, the import graph and last-touched
git provenance. The current declaration total is the sum of the lengths in its
`o` array; the file total is the length of `f`. The producer prints both totals
and the raw/gzipped size whenever it regenerates the index.
`deploy-dashboard.sh` regenerates and uploads it alongside the `.lean` files;
the worker serves it lazily at **`/api/decl-index`**. It is deliberately NOT in
`/api/state` — that payload sits close to the 8 MB cap.

**`dashboard/src/lib/lean-refs.js`** is the one implementation, shared by the
SPA and standalone pages that use its injection helper. It is written with `String.raw` so the embedded
payload survives HTML template-literal escaping. In the SPA it hands clicks to
the rich `openLeanFile()`; on a standalone page it carries its own compact
overlay with an "open in dashboard" escape hatch. A debounced MutationObserver
keeps late-rendered content covered. **Nothing is linkified unless the index
confirms it exists** — a confidently wrong link is worse than plain text.

**Viewer features.** Back/forward history (Alt+←/→ — clicking an import used to
be a one-way trip), a declaration outline rail (`O`, filterable, scroll-synced,
flags sorrys and detector findings), Ctrl-K reaching every file and declaration,
a meta bar (imports / imported-by / axiom count / detector findings / last
touched session), gutter marks for all four honest-count detectors alongside
sorrys, axiom trust-level badges, wrap toggle (off preserves Lean alignment),
and line-range selection sharing `#L10-L25`.

**Verification**: `node tests/render-lean-viewer.mjs` renders the SPA offline
(s740 recipe) with `/api/decl-index` and `/api/file` stubbed from disk, and runs
20 checks across resolution, enhancement, viewer render, outline, history,
honesty marks and the palette. Screenshots land in `.render-out/`.

## Dashboard Smoke Test

Run `node tests/dashboard-smoke.js` before and after every dashboard edit. The smoke test is the gate: pass before commit.

**Process** (Puppeteer):
1. Start `wrangler dev` in `dashboard/`
2. Load `http://localhost:8787/`
3. Wait 5 seconds for client-side JS rendering
4. Screenshots to `tests/dashboard-screenshot.png` + narrative/D3/contradiction variants
5. Run the main-page and `/atlas` assertions:
   - Page not blank (body text > 100 chars) — HARD
   - `#app-shell`, `#header`, `#content` visible — HARD by default
   - No D3-related page errors — HARD
   - Reduced-motion CSS, D3 script tag and fallback content, all-page-error reporting, contradiction overlay creation/closure — SOFT
   - `/atlas` root and explanatory text — HARD when the route returns HTTP 200; SOFT when the route is unavailable
   - No uncaught `/atlas` page errors — HARD; atlas fallback, script tag and WebGL tier — SOFT/report-only
6. Tear down `wrangler dev`

Soft assertions report `WARN` when unmet and do not affect the exit code.
Hard failures report `FAIL`; launch or execution errors report `FATAL`.
The local-only `--soft` option downgrades the shell visibility and atlas
root/text checks for wrangler routing quirks. Production verification never
uses `--soft`. CDN resources and API responses are intercepted by this smoke
test; the separate deployment API probes verify live data.

**Completed-run gate:** deployment's Layer 3 requires exit 0, at least one
passing assertion, exactly one successful result for each core shell check,
and the runner's successful completion summary. Any hard failure, fatal error,
missing core evidence, incomplete/zero-test run, or unavailable runner/Puppeteer
dependency fails verification. Intentional soft warnings remain nonblocking.
A failed browser check still allows later post-deploy probes to run and makes
the deployment's final verification status fail.

**Browser resolution:** the runner first respects Puppeteer's environment,
configuration and cache. `PUPPETEER_EXECUTABLE_PATH` takes precedence over a
configured executable; explicit paths (including invalid ones), browser
choices such as Firefox, and Chrome version pins are preserved. Only when
the unpinned default Chrome cache is absent does the runner try Puppeteer's
installed stable Chrome lookup for the current platform. It does not install
a browser or retry a launch crash with another executable. If no installed
Chrome is found, Puppeteer reports its normal missing-browser error.

Test production without starting wrangler:
`node tests/dashboard-smoke.js --url https://physproof.thisness.us --skip-server`.
The gate and browser-selection regressions run via
`python3 tests/deploy-browser-gate.py` and
`node tests/dashboard-browser-selection.js`, also included in `make test`.

**Puppeteer launch args** (required for Chrome 131+):
```javascript
puppeteer.launch({
  headless: true,
  args: [
    '--no-sandbox', '--disable-setuid-sandbox',
    '--disable-dev-shm-usage', '--disable-gpu',
    '--use-gl=swiftshader',  // REQUIRED: Vulkan/EGL fails, SwiftShader provides software GL
  ],
});
```

**Setup:** `cd tests && npm init -y && npm install puppeteer`

**When to run:** Before any dashboard edit, after every edit, before `make deploy`.

## Post-Deploy Verification

After `wrangler publish`, the deploy script runs 3 layers of production verification:

| Layer | Check | Pass criteria |
|-------|-------|---------------|
| **Layer 1** | `curl` HTML structure | `app-shell`, `header`, `content` IDs present |
| **Layer 2** | Extract inline JS, run through V8 `vm.Script` | No syntax errors |
| **Layer 3** | Puppeteer full browser test (same as smoke test) | All hard assertions pass |

Layer 1 warnings are expected during edge propagation (CDN takes ~30s). Layer 2 catches esbuild minification bugs. Layer 3 catches runtime rendering issues.

Layer 4 (API probes) additionally requires `/api/atlas/manifest` to match the exact atlas hash built from the current source before deployment, and `/api/atlas/bin/<hash>` to answer 200 with `Content-Encoding: gzip` under the 768 KB budget (raised from 600 KB in s967 when +72 production modules brought the graph to ~21,747 nodes / 656,223 gzipped bytes). Missing or older published atlases fail verification. The pre-deploy Worker startup smoke also fetches `/atlas` and requires the atlas shell + script tag. Failed data synchronization or KV uploads also fail deployment verification.

## Proof Atlas (`/atlas`, session 851)

The declaration-level graph. Everything is in `dashboard/src/atlas/` (real ES modules — the first in the repo; `README.md` there is the architecture and interface map) plus `dashboard/src/api/atlas.js` (Worker routes) and `scripts/build-proof-atlas.py` (data pipeline).

**Data.** `make atlas` (or the deploy step) runs `scripts/build-proof-atlas.py`, which reads the `.ilean` files Lean writes on every build (`.lake/build/lib/lean/PhysProof/**/*.ilean` — each usage carries its enclosing declaration, so declaration→declaration edges come from the compiler, not from a scan), joins them to `.decl-index.json` by `(file, selection line + 1)` (ilean lines are 0-based), and folds in `.signature-registry` (statements), `.axiom-closure-census.json` (per-declaration axiom closure → status/trust), `.sorry-db` (proof kind, sorry status, attempt sessions), `.narratives-db` / in-source `PLAIN` blocks (plain-language glosses), docstrings from source, and git history (birth session per file). It writes `.proof-atlas/` (gitignored): `atlas-<hash>.bin(.gz)`, `manifest.json`, `detail-<hash>-d<k>.json` per continent, `report.json` (join rates, orphan targets, catch-all pressure, SCCs, histograms, coverage), `kv-manifest.txt`. Continents are curated in `scripts/atlas-regions.json`; the fine-grained clusters come from the same `SEMANTIC_PATH_RULES` the Graph view uses (read via `scripts/graph-audit.py`), and every cluster must map to exactly one continent (build + `make graph-audit` enforce it). Binary contract: `dashboard/src/atlas/data/format.js` ↔ `scripts/atlas_format.py`, mirrored and round-trip tested by `node tests/atlas-format-roundtrip.mjs [.proof-atlas]`.

**Freshness (s911).** The atlas requires the paired `.axiom-closure-census.json` and `.axiom-closure-pure.json`: the same Lean source timestamp, consistent counts, and current Lean source. Missing or invalid pairs trigger a fresh kernel query, even on an otherwise cached atlas build; failed queries stop the build. The census selects declarations by their defining `PhysProof` module, including declarations outside the `PhysProof` namespace such as `bells_theorem`. Generated helpers belong to the census population; source declarations belong to the atlas population, so their totals need not match. The freshness check includes the root `PhysProof.lean` / `PhysProof.ilean` pair as well as modules under `PhysProof/`; the root controls which modules the census imports. Production preflight rejects stale or missing `.ilean` files before deploying code; the diagnostic `--allow-stale` option is never used by deployment.

The shared `scripts/refresh-dashboard-metrics.sh` runs before both deployment's atlas construction and state synchronization. It scans source, runs the honesty detectors and classifier in order, refreshes imports, empirical rows, axiom levels, trust weights, references and signature excerpts, and rebuilds the declaration index after its inputs. Internal names excluded by the kernel census retain an explicit uncensused status; that label alone does not imply the source is newer than the census.

The publication hash covers the binary and canonical, region-ordered detail shards, excluding each shard's self-referential hash field. A source-excerpt, docstring, gloss or provenance edit therefore gets a new immutable address even when every binary graph section stays identical. Source `PLAIN` blocks are read from the entire file. The inspector distinguishes estimated file-origin sessions from recorded last-commit dates and subjects.

**Serving.** `esbuild.config.mjs` runs two stages: the atlas client bundles first (iife, minified) and is exposed to the Worker build as the virtual modules `atlas:client` / `atlas:hash`; `dashboard/src/atlas/serve.js` builds the HTML shell. Routes in `dashboard/src/index.js`: `/atlas` (HTML, `max-age=60`, swr 1 h) and `/atlas/atlas.<hash>.js` (immutable). KV keys: `atlas:manifest`, `atlas:bin:<hash>`, `atlas:detail:<hash>:d<k>` — written by `scripts/deploy-dashboard.sh` after strict source preflight (hashed blobs with a 180-day TTL, manifest last). A failed blob upload retains the previous complete atlas and fails deployment verification. CSP is unchanged: same-origin script, no WASM, no blob workers.

**Verification.** `node tests/atlas-format-roundtrip.mjs .proof-atlas` (contract), `node tests/atlas-render.mjs [--data DIR] [--require-gl]` (offline headless render: no console errors, points lit, labels placed, inspect panel for a random sample of declarations, band screenshots, and the no-WebGL fallback), `node tests/dashboard-smoke.js` (ATLAS-01..06 section — names deliberately avoid the three tokens Layer 3 greps), `node tests/dashboard-mobile-audit.js --routes /atlas`, `make graph-audit` (`check_atlas_report`). Performance budget: 60 fps at the full graph on an integrated GPU, ≤ 1 pick readback per frame, payload ≤ 768 KB gzipped.

**Blueprint pass (s856).** The atlas annotates itself like an engineering drawing: a persistent margin (title block with `DWG PP-<hash8>`, live `SCALE 1 STEP = n px`, sheet/band/stage/zone rows, a live FRONTIER count; six numbered GENERAL NOTES; the `DO NOT SCALE AREA` stamp; an always-on legend), a revision table of recent sessions (rows click through to the time-lapse), dimension-line depth rings with figures set in a break, a neatline + zone grid making any location citable (`?zone=QFT/4`), lettered detail callouts A–I with a bottom plate strip (from `manifest.callouts`; nine since s888), curved continent names, per-region hull hatching, hidden-line ghosts in the time-lapse, a two-channel node encoding (fill = honesty, ring = census/statement health), the **frontier lens** (`?lens=frontier` — every prerequisite kernel-pure, closable today), and a cyanotype **blueprint stage** (`?stage=blueprint`; galaxy stays the default). Pipeline additions ride in the manifest (`moduleDescs`, `moduleRefs`, `callouts`, `revisions`, `pathways`, `regions[].chapter` — all optional; the client hides each feature when its field is absent). NAMED_PATHWAYS is parsed out of client-app.js at build time; `make graph-audit` errors if the manifest's pathway list drifts from the source. **The Book (milestone B, s856).** `?book=1` (or the Book button / `B`) opens the companion document: a desktop grid split (the stage genuinely shrinks; compact viewports get a bottom sheet), one chapter per continent with the authored `regions[].chapter` intro, a live schedule table (`FILE / DECLS / PURE / SORRY / AXIOM`, computed client-side from the bin), module sections (`moduleDescs` + `moduleRefs` now, shard `plain`/`phase` when it arrives), and landmark statements fetched from the region's detail shard on first open. Scroll-sync is bidirectional and deliberately asymmetric: Book-scroll *peeks* the camera (mask + flight via `peekRegion`, no selection, no history entry); map selection does a full `reveal` in the Book. Pathways render as an in-Book routes section; showing one draws a numbered file-to-file polyline on the label overlay (`labels.setRoute`). Printing hides the drawing and prints the open chapters. **Guided tours (s857).** Each route row also offers Tour: the pathway played one stop at a time (`ui/tour.js`; `?tour=<id>&stop=<n>`; ← → step, Esc exits). The pipeline ships `pathways[].stops` — one `{f,l,d}` per proof-chain step id, narration from the sorry-db node's label/desc — while `steps` stays the deduplicated polyline file list; consecutive same-file stops hold the camera and advance only the prose. The active badge grows a halo (label kind `route-here`); the plate strip yields the bottom edge while a tour runs (`has-tour`). **Perf + legibility pass (s85x).** The Worker inlines boot-chain preloads into /atlas at request time (script + manifest + the content-addressed bin, from a 60s-memoised KV read; `atlasHtmlWithBin` in `serve.js`) so the previously serial HTML→bundle→manifest→bin chain fetches in parallel; the loader stamps `performance.mark`s (`debug.loadTimings()`). Every node's map glyph now appears in its inspect header and hover tooltip via the shared `shapeForNode` table; the Kind lens double-encodes (shape+colour) with a 3px readability floor and a legend shapes group. Glossary rollovers: curated `data-gloss` terms across the margin/legend/inspect/Book surfaces pop the entry's PLAIN excerpt (baked at build time by `scripts/atlas-gloss-gen.mjs`, fail-loud).

**Empirical layer (s888).** The atlas's third channel: how each statement touches experiment. `scripts/build-proof-atlas.py` stage 7b joins `data/experiment-benchmark.json` rows to `Measurement` literals by `(source_path, lean_def)`, empirical-slack claims to declarations by line-in-range (base site + every `also_at`, never by the TestablePrediction tag name), `_matches_derived` theorems by the push-dashboard regex, negations from the signature's `∉ … interval` or a `disjointFrom` edge, and axiom coverage from the kernel closure (the file-level matrix is compared and reported, never shipped). Four optional PATL node sections (`EMPR/EMPQ/EMPP/EMPX`) plus `manifest.validation` carry it; a pre-s888 client ignores the sections and a pre-s888 payload turns the whole layer off (`atlas.hasEmpirical`). On the drawing: interior marks cut out of the dots (reticle · band-dot · bead outside · lock), an always-on legend group, a third tooltip line, continent stat lines, the `MARGIN` (median approach margin in decades — the distribution is the headline, never a pass count) / `REACH` title-block row, general note 7, the `?lens=empirical` accuracy colouring with its legend swap, the outward evidence flood from a selected datum, the inspect panel's "Touches the world" section (exact band, exact datum ± σ, verdict word, margin and class, provenance stamp, PLG line), the Book's validation ledger, the Empirical Anchor route and a ninth callout letter. Honesty rules: no verdict colour without the exact fact behind it; the project's own miss (red) needs a proved negation corroborating the YAML `pass:false`; unscored claims earn no mark; planted mutants are rejected errors, not own misses; `report.json` carries `yamlDrift`, `unjoinedRows` (with reasons), `unjoinedClaims`, `axiomCoverage`. Gates: `tests/atlas-format-roundtrip.mjs` (the `--empirical` fixture), `tests/atlas-render.mjs` (present/absent twins), `graph-audit.py` (join rates, staleness, drift).

**Design.** Radius = longest dependency path above the bedrock (equal-area rings with a minimum ring width so the deep spine reads as towers), angle = continent (share ∝ √count), Mathlib core = top-K "bedrock stars" + namespace plates. Status colours: kernel-pure warm white, axiom-carrying by worst trust level (amber → red), open sorry ember, permanent sorry hollow ring, axiom 4-ray star, defs cool blue squares, instances diamonds; glyph shape always encodes status (never colour-only). Guide card copy is band-aware and PLG-voiced (analogy + where it breaks); the "names" toggle swaps Lean jargon for plain words. The Graph view (`/`) is untouched — the atlas links to it via `/#node:<basename>` and to the source viewer via `PPLeanRefs.open` / `/?file=…#L…`.

## Live Feed Emit Protocol

The live feed at `physproof.thisness.us/live` shows real-time session activity. **Emit when you have something to say** — no quotas, no filler. Infrastructure events are filtered by default.

**Command:** `./scripts/emit.sh <type> <target> "<message>"`

**Good event messages:** Show the reasoning that would be invisible if you only showed results. Show where you were wrong. Show what you learned. Show the question that changed your approach.
**Bad event messages:** Generic ("Launching 10 agents"), dry status ("Build clean"), no insight ("proved theorem_name"), quota-filling decoration.

### Primary event types (11) — session 310 protocol

Cognitive events that expose reasoning. Fire at real moments — live cognition, not retroactive backfill.

| Type | When | Good example |
|------|------|-------------|
| `strategy` | Planning approach | `"gramSqrt: try Bernstein polynomial approximation pₙ(S)→√S"` |
| `discovery` | Found key lemma | `"Found Dense.eq_of_inner_left — THE missing extensionality lemma"` |
| `pivot` | Strategy failed | `"Bounded transform fails for gramSqrt: switching to Cayley transform"` |
| `stuck` | Hit hard blocker | `"character_orthogonality blocked: LieGroupRep.smooth is True placeholder"` |
| `counterexample` | Wrong statement | `"Spectrum of unbounded op is NOT compact — only closed"` |
| `surprise` | A prediction overturned — a mind updating (session 614) | `"Expected essRange = closure(range); under non-atomic μ it's strictly larger"` |
| `deadend` | An approach abandoned, with the reason + cost (session 614) | `"Bounded-transform route dropped: Cayley image leaves the analytic core (~2h)"` |
| `calibration` | Prediction vs reality (also subsumes retired `difficulty_revision` + `wrong`) | `"Predicted bitmap_nonzero_tail mechanical; fuel bookkeeping is the real blocker"` |
| `connection` | Cross-domain link (also subsumes retired `translation` + `question`) | `"PVM integral convergence is structurally identical to bounded martingale convergence"` |
| `insight` | Unexpected finding (carries SVG payloads) | `"STATEMENT BUG in hodgeStar_hodgeStar: FALSE for mixed-grade forms"` |
| `pattern` | Reusable approach | `"Orthogonal complement trick: show X closed by rewriting as Y⊥"` |
| `explain` | Educate viewers (depth=1) | `"Probability = |amplitude|². Gleason: the ONLY consistent assignment"` |
| `milestone` | Module complete | `"Lagrangian.lean is SORRY-FREE! Full Euler-Lagrange chain proved"` |

### Session 614 — emit more, richer (the audit response)

The `META/emission-audit-2026-06-04.md` audit found the feed was ~9 %
creative-intelligence and 56 % decoration/watchdog noise, with **no live
mechanism** prompting cognition during work. Session 614 fixed the
structure:

- **Two new types capture currently-invisible cognition.** `surprise`
  ("expected X, got Y") and `deadend` (an approach you abandoned + why).
  Across 226 prior cognitive events, **zero** named a surprise or a
  dead-end — the purest evidence of a mind working. Emit them.
- **Low-friction aliases** lower the cost of the reflex: `emit.sh hard
  <target> "<why>"` → `stuck`; `emit.sh aha <target> "<msg>"` →
  `discovery`; `emit.sh think "<msg>"` → `insight`.
- **At-emit richness feedback.** `emit.sh` now pipes every activity event
  through `emission-schema.py` and prints a hint to stderr the moment a
  message is thin ("Include the key insight, not just the name";
  "insight is SVG-only — emit as `figure`"). The event still sends.
- **A live nudge** (`.claude/hooks/cognitive-nudge.sh`, PostToolUse on
  `*.lean`) injects one line into context when a proof file changes and
  the feed has gone quiet for >12 min — the missing lever that converts
  the voluntary-and-forgotten emit into a habit. Tunable via
  `PHYSPROOF_NUDGE_SILENCE_MIN` / `PHYSPROOF_NUDGE_RATE_MIN`; disable with
  `PHYSPROOF_COGNITIVE_NUDGE=0`.
- **`figure`** is the new decoration channel. Auto-celebration SVG strips
  (79 % of the old `insight` volume) now route here, so `insight` is
  reserved for textual reasoning and stops inflating the cognitive count.
- **Cognition lens.** `/live` defaults to a `[Cognition]` filter that
  foregrounds the thinking stream; `[All]` and `[Build]` toggle the rest.
  `proved` events render their sorry-db difficulty + prior-attempt count
  as chips (hard-won vs first-try).

**Content conventions.** A `connection` already stated (e.g. "this
connects to Yang-Mills") should reference the prior event, not re-assert
it — reserve fresh `connection` emits for genuinely new cross-domain
links. And **emit the self-audit catches**: the feed's strongest events
all catch the project's own dishonesty (vacuity traps, fabricated-citation
refusals, masked-orphan triage). When `assert_not_vacuous`,
`attempt-log.py --show`, or a citation-refusal moment surfaces something,
that is the differentiated cognition worth emitting.

### Progress event — automatic enrichment

| Type | When | Example |
|------|------|---------|
| `proved` | Sorry eliminated | `"hermiteFunction_orthonormal: N\|n> = n\|n> by induction using CCR"` |

`proved` events are auto-enriched with sorry-db metadata (difficulty, prior
attempts, downstream sorrys unblocked) and, as of session 310, auto-emit
a celebration SVG via `generate-celebration-svg.py`.

### Deprecated types (accepted, not recommended)

Still accepted for backward compatibility, but `emission-schema.py` prints
a one-per-process warning when fired. Migration targets in parentheses.

| Type | Use instead | Reason retired |
|------|-------------|----------------|
| `wrong` | `calibration` | 1 use in 50 sessions |
| `question` | `connection` | 2 uses in 50 sessions |
| `translation` | `connection` | 0 uses in 50 sessions |
| `difficulty_revision` | `calibration` | 2 uses in 50 sessions |
| `axiom_alarm` | `stuck` (or `discovery`) | 2 uses in 50 sessions |
| `struggle` | `stuck` (with named blocker) | 7 uses, tends to be vague |

### Lifecycle + infrastructure types (auto-emitted)

| Type | When | Who emits |
|------|------|-----------|
| `session_start` | Briefing ingested | `mark-briefing-ingested.sh` |
| `session_end` | `make end` completes | `end-session.sh` (auto-emitted by the lifecycle) |
| `build` | Compilation result | `lake-build.sh` |
| `error` | Build failure | `lake-build.sh` |
| `pipeline_step` | Infrastructure step | `start-session.sh` / `end-session.sh` |
| `briefing` | Briefing metadata | `mark-briefing-ingested.sh` |
| `compliance` | Session compliance summary | `emission-compliance.py` |
| `freshness` | Staleness repair | `freshness-watchdog.py` |

### Continuous telemetry (not counted for compliance)

Daemons pump these at ~65 s cadence. They appear in `activity.log`
but do NOT count toward the `cognitive_ratio` denominator.

| Type | Source |
|------|--------|
| `context` | `emit.sh --context` every 60 s |
| `limits` | `emit.sh --limits` every 60 s |
| `vitals` | `emit.sh --vitals` every 60 s |
| `sysmetrics` | `emit-sysmetrics.py` every 5–30 s |
| `inverter` | `push-inverter.sh --loop 60` |
| `lakebuild` | `lake-build.sh` progress |

**Pipeline events (`pipeline_step`):** Emitted automatically by `start-session.sh` (~18 events) and `end-session.sh` (~15 events) at every major pipeline stage: freshness check, build, scan, integrity waves, learning loop, intelligence loop, commit, sync, briefing. In autonomous loop mode, these provide continuous proof-of-life to dashboard viewers between proof work events. Depth is always 1 (infrastructure).

**Auto-emitted thinking events:** `auto-emit-thinking.py` runs at session end and generates thinking events (pivot, stuck, calibration, discovery) from observable signals. As of session 310 these events carry target prefix `retro:` so `emission-compliance.py` and `emission-analytics.py` can distinguish live cognition from end-of-session backfill. Retro events count toward the live feed but NOT toward manual-emission compliance. Message also carries the legacy `[auto]` tag.

**Depth parameter** (optional 4th arg to emit.sh): `1` = general audience, `2` = math-literate, `3` = Lean/Mathlib-specific. **The default is per event type (s890): `explain` defaults to `1`, every other type to `2`.** Before s890 the default was a flat `2`, so an `explain` event never reached the Intuitive rung unless an author typed the `1` by hand — the renderer's `d = 1` at `client-app.js:15274` is an out-of-range fallback and `emit.sh` always sent a value, so it could not fire. The explicit 4th arg still wins in every case.
Example: `./scripts/emit.sh explain "born_rule" "Probability = |amplitude|². Gleason's theorem: it's the ONLY consistent assignment."` — depth 1 now comes from the type; passing `1` explicitly is redundant but harmless.

**Channel tagging** (automatic): Events are tagged `channel: "activity"` (proof work) or `channel: "metrics"` (context/limits/sysmetrics/vitals). The dashboard can filter the activity feed to show only proof work events, keeping telemetry in gauges where it belongs.

**Auto-enrichment**: `proved` events auto-append sorry-db metadata: difficulty rating, prior attempts, number of downstream sorrys unblocked.

**SVG Diagrams in Events:**

Inline SVG renders directly in event cards on the live feed. Use for physics explainers, proof celebrations, abstract art, session scoreboards, and dependency visualizations.

Format: `viewBox="0 0 900 70"` (wide, short). Text 7-8px. Line spacing 14px. The API allows 4KB for SVG-containing messages (vs 500 chars for text-only). The event-card renderer in `shell.js` detects `<svg` tags (`msg.indexOf('<svg')`) and renders them inline with sanitization.

Content types:
- **Physics explainers:** spectral gaps, gauge symmetry, fiber bundles, causal sets, Born rule
- **Proof celebrations:** victory cards with key insight when sorrys close
- **Session intelligence:** scoreboards, agent deployment maps, dependency graphs
- **Abstract art:** constellation graphs, wave-particle transitions, topology doodles
- **Philosophy/meta:** strange loops, formalization paradoxes, self-reference

Example:
```bash
./scripts/emit.sh insight "spectral_gap" '<svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
<text x="10" y="14" fill="#4a9eff" font-size="8">THE SPECTRAL GAP</text>
<circle cx="100" cy="40" r="4" fill="#50fa7b"/>
<rect x="120" y="34" width="200" height="12" fill="#2a1a2e" rx="2"/>
<circle cx="340" cy="40" r="4" fill="#ff6b6b"/>
</svg>'
```

**Rules:**
- Emit IMMEDIATELY when an agent completes — stream the live feed in real time
- Each proved sorry gets its own `proved` event with key insight
- Assigned workers use `scripts/emit.sh` with their assigned session and investigation; the emitter routes activity archives to the canonical checkout. Historical `setup-worktree.sh` versions copied `.env`; the coordination update at `41dc624df` removes that copy while preserving existing local files. Worker worktrees do not need publication credentials, and emitting activity does not authorize publication or global lifecycle commands.
- **Thinking events** (`wrong`, `question`, `calibration`, `pivot`, `discovery`, `counterexample`, `connection`) — show visible reasoning: where you were wrong, what question changed your approach, how predictions held up. These are what make the feed show intelligence rather than status.
- **Audience events** (`struggle`, `explain`) — show the friction and make it accessible. Emit when genuine, not to fill a quota.
- **Let `make end` emit `session_end` automatically** — the lifecycle handles it
- Build events auto-emit via PostToolUse hook on `lake build` — the hook handles it for you
- **Quality over quantity.** One genuine `wrong` event is worth ten decorative SVGs.
- **Compliance monitoring.** `emission-compliance.py` tracks emission quality at session end. Since session 614 the score has rewarded **volume** (45 pts, the dominant term — full credit needs 15 events, no more saturation at ~10), **thinking** events (25 pts, up to 6), **type diversity** (10 pts, distinct cognitive types), **message richness** (10 pts, events >120 chars carrying the reasoning), and a figure/SVG (10 pts). Watchdog/auto/decoration events no longer count as cognition. Check your score: `make compliance`. The intelligence summary in the session briefing shows last session's score and gaps.

## API Endpoints

Key endpoints in `dashboard/src/api/routes.js`:

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/state` | GET | Full project state (sorry-db, audit, metrics) |
| `/api/sync` | POST | Push state from `push-dashboard.sh` |
| `/api/event` | POST | Live feed event from `emit.sh` |
| `/api/events` | GET | Recent live feed events |
| `/api/references` | GET | Parsed references from `.references-db` (includes narratives) |
| `/api/sessions` | GET | Session journal list |
| `/api/session` | POST | Push session journal |
| `/api/history` | GET | Sorry count history over time |
| `/api/file` | GET | Lean source file content (accepts the root `PhysProof.lean`) |
| `/api/decl-index` | GET | Declaration index — name → file:line, outlines, axiom levels, detector marks, import graph, provenance (lazy, ~100 KB gz) |
| `/api/atlas/manifest` | GET | Proof Atlas manifest (hash of the current payload, counts, enums, continents, shard URLs, sources); `{"published":false}` (200) when no atlas has been synced yet |
| `/api/atlas/bin/<hash>` | GET | Proof Atlas binary payload (`PATL` container, see `dashboard/src/atlas/data/format.js`); stored pre-gzipped in KV and served with `Content-Encoding: gzip`, immutable |
| `/api/atlas/detail/<hash>/d<k>` | GET | Per-continent detail shard (statements, docstrings, closures, module PLAIN glosses), immutable |
| `/api/progress` | GET | Progress observatory report (KV `progress-observatory`); 503 when none in a supported format |
| `/api/roadmap` | GET | `ROADMAP.md` as synced (`source: "sync"`, KV `roadmap`) or, before any sync, as bundled at build time (`source: "bundled"`); 503 when neither exists |
| `/api/paper` | GET | Generated mathematical paper HTML |
| `/api/intelligence` | GET | Honesty, rigor, proof-kind, axiom stratification, file confidence, and experiment benchmark payload |
| `/api/session-continuity` | GET | Session continuity capsules, investigations, and decision status records |
| `/api/openai-math` | GET | OpenAI math sidequest 372-family audit and verification receipts |
| `/api/heartbeats` | GET / POST | Heartbeat reflection entries (`heartbeats.json` via `sync-heartbeats.sh`) |
| `/api/claude-nature` | GET / POST | `Claude.Nature.md` pointer-stub (`sync-nature.sh`) |
| `/api/analytics` | POST | Session analytics data |
| `/feed.xml` | GET | RSS feed of recent events |

All write endpoints require `X-Sync-Key` auth header and enforce 120 req/min rate limiting (raised from 30 to handle parallel sessions).

## JavaScript / HTML Editing Rules

- Use AST-safe editing (the Edit tool, structural replacement) or write to separate files for HTML/JS template literals; regex-based string replacement routinely breaks the build.
- **Apostrophe escaping:** In `shell.js`, use double quotes for apostrophes: `"Sorry'd"`. esbuild converts `\u0027` in single-quoted strings to a literal `'`, breaking the string; `&#39;` renders as literal text. Double quotes sidestep both.
- **Comment separators:** Use `// ===// Description` for separators inline with declarations. esbuild strips newlines, so a standalone `// ===` line followed by `function foo()` becomes `// ===function foo()`, which comments out the function.
- **Puppeteer:** All launches MUST include `--use-gl=swiftshader` (Chrome 131+ Vulkan/EGL crash).
- **CSS precision:** When user specifies exact CSS properties, apply precisely and show computed CSS.
- Run `node tests/dashboard-smoke.js` before and after every edit.
- For glossary editing, coverage gates (`make glossary-coverage`, `make glossary-semantic`), and inline tooltip contracts, see **Shared glossary, coverage contract, and surface receipts** below.

## Known Failure Modes & Incident History

| Session | Root Cause | Symptom | Fix | Guard Added |
|---------|-----------|---------|-----|-------------|
| 151 | `\u0027` in single-quoted strings | esbuild converts to `'`, breaking string | Use double quotes | Check 2 in `validate-dashboard-js.js` |
| 152 | `// ===` separator + function on next line | esbuild strips newline, comments out function | Use `// ===// Description` | Check 1 in `validate-dashboard-js.js` |
| 163 | Evidence entries placed after `],` (outside array) | JS syntax error, blank page | Fix array structure | Check 5 (bracket balance) in `validate-dashboard-js.js` |
| 163 | `minify: false` in esbuild.config.mjs | Build output format broken, blank page | Revert to `minify: true` | Check 6 in `validate-dashboard-js.js` |
| 163 | `wrangler deploy` from `dashboard/` | Papers/ autodiscovered as static assets, SPA overridden | Use `make deploy` (Cloudflare API) | Documented, not automated |

**Recovery procedure (Session 163):**
1. Revert dashboard files to last known-good commit: `git checkout <commit> -- dashboard/src/html/shell.js`
2. Ensure `minify: true` in `esbuild.config.mjs`
3. Rebuild: `cd dashboard && npm run build`
4. Deploy via Cloudflare API (NOT wrangler): `make deploy` or the manual `curl` commands in this doc
5. Verify: `curl -s https://physproof.thisness.us/ | grep '<title>'`
6. Reapply changes ONE AT A TIME with deploy + smoke test between each

**Syntax validation:** Use `vm.Script` for JS syntax checking. `new Function(js)` evaluates `var x = {}` in Function body context where `{` starts a block statement, producing spurious failures.

## SVG & Visual Assets

Preserve every hand-crafted SVG file; check whether the file was manually created before writing an auto-generated SVG over it. Verify visibility (opacity, z-index, contrast) in the first pass.

## Telemetry Pipeline

The live feed receives two classes of data: **activity events** (session work, emitted by attributed agents) and **metrics** (system telemetry, emitted automatically by daemons).

### Architecture

```
make session
  ├─ start-session.sh
       ├─ emit.sh --health              → verify dashboard reachable
       ├─ emit.sh --context 0 1000000   → POST /api/event (context reset)
       ├─ emit.sh --stats               → POST /api/event (limits + vitals)
       ├─ emit.sh build <id> "..."      → POST /api/event (build status)
  └─ start-daemons.sh                  → reuse healthy daemons or start them
       ├─ emit-sysmetrics.py (30s)     → POST /api/event (system metrics)
       │     └─ emit.sh --stats (60s)  → POST /api/event (limits + vitals)
       └─ push-inverter.sh (60s)       → inverter telemetry

[session work]
  └─ emit.sh <type> <target> <msg>      → POST /api/event (activity events)
       ├─ on success: flush .emit-queue
       └─ on failure: queue to .emit-queue

make end
  └─ end-session.sh
       ├─ emit.sh session_end <id> "..."→ POST /api/event (session recap)
       ├─ emit.sh --stats               → POST /api/event (final stats)
       └─ sysmetrics_stop              → identity-checked shutdown of recorded daemons
```

### Telemetry scripts

| Script | Purpose | Trigger |
|--------|---------|---------|
| `emit.sh` | Unified CLI: activity events + subcommands (`--stats`, `--context`, `--limits`, `--vitals`, `--health`, `--flush`) | All emission entry point |
| `emit-sysmetrics.py` | System metrics daemon: CPU, memory, disk I/O, RAPL energy, Lean/lake processes, agents | Background (30s interval from `start-daemons.sh`) |
| `push-inverter.sh` | Inverter telemetry polling | Background (60s interval from `start-daemons.sh`) |
| `start-daemons.sh` | Reuse healthy daemons; verify identity, startup and termination | `make session`, metrics and recovery callers |
| `session-vitals.py` | Session metrics: proofs, agents, sorry trajectory, build status, token efficiency | Called by `emit.sh --stats` |
| `usage-stats.sh` | Claude API usage query (cookie primary, OAuth fallback) | Called by `emit.sh --stats` |

The vitals build status reads the canonical build wrapper's exit sidecar and
verified full-build stamp. A newer failed attempt reports `broken`; incomplete
or malformed evidence, missing build inputs, or source/configuration changes
after verification report `unknown`. A successful targeted build cannot renew
whole-library verification, and build age remains the full-build stamp's age.
An old trace file or legacy `.build-status` text cannot certify success.
This is an mtime-based check: it cannot reconstruct deleted source files or
discover a failed invocation whose `LAKE_BUILD_LOG` points elsewhere.

### emit.sh Subcommands

| Subcommand | Replaces | Purpose |
|-----------|----------|---------|
| `--stats` | `emit-stats.sh` | Orchestrate: context + limits + vitals in one call |
| `--context [used total]` | `emit-context.sh` | Context window (auto-detect from JSONL if no args) |
| `--limits 5h_u 5h_t 5h_r 7d_u 7d_t 7d_r` | `emit-limits.sh` | Usage limit gauges |
| `--vitals` | (inline) | Session-level metrics from session-vitals.py |
| `--health` | (new) | Validate .env + dashboard connectivity |
| `--flush` | (new) | Replay events from `.emit-queue` |

### Event Queue

Failed emissions are queued to `.emit-queue` (one JSON payload per line).
Successful activity emissions attempt a bounded automatic replay, which need not
empty the queue. Use `emit.sh --flush` to request replay explicitly; normal and
super closeout do not separately invoke that command.

### Metrics Event Types

Auto-tagged `channel: "metrics"`, filtered from activity feed:

| Type | Payload | Source |
|------|---------|--------|
| `context` | `used/total` (tokens) | `emit.sh --context` |
| `limits` | `5h:used/total/reset,7d:used/total/reset` | `emit.sh --limits` |
| `sysmetrics` | JSON: cpu, mem, disk, lean procs, agents, energy, temp | `emit-sysmetrics.py` |
| `vitals` | JSON: proofs, sorrys, build, trajectory, velocity | `emit.sh --vitals` |

### Auto-Enrichment

- **Proved events**: Auto-appends `[rated DIFFICULTY | N attempts | unblocks: name1, name2, ...]` from `.sorry-db`
- **Cascade detection**: When a proved sorry unblocks 3+ downstream, auto-emits a `discovery` event with the cascade

### Daemon Lifecycle

The canonical checkout manages daemon identity and health through
`.daemon-registry.json`, heartbeat observations and PID receipts. Lifecycle
launchers reject worker-role or linked-checkout execution; daemon controls verify
the exact script path for their checkout. These are cooperative checks, not a
universal ownership fence.

- **Start**: `make session` runs `start-daemons.sh` after the startup script.
  The launcher holds a shared lock, reuses healthy matching processes, and
  verifies termination before replacing a stalled process or removing a duplicate.
- **Run**: the launcher configures system metrics at 30-second intervals and
  inverter polling at 60-second intervals; metrics also trigger `emit.sh --stats`
  approximately every 60 seconds.
- **Stop**: `end-session.sh` and `superend-session.sh` use the shared
  `sysmetrics_stop` helper. It snapshots `.sysmetrics.pid`, `.inverter.pid` and
  `.push-inverter.pid` under the launcher's lock, checks exact script and checkout
  identity before signalling, and confirms exit before removing unchanged receipts.
  Failed or replaced receipts remain for review. There is no global `pkill` fallback.
- **Manual**: `make monitor` (foreground) or `make emit` (one-shot) or `make emit STREAM=1`.

The startup script's ready banner precedes daemon startup. A complete
`make session` result and observed daemon health are the readiness evidence.

### Security

- `emit.sh` passes sync key via stdin (`-H @-`) — not visible in `ps aux`
- `usage-stats.sh` passes cookie and Bearer token via stdin (`-H @-`)
- All scripts reject non-HTTPS dashboard URLs
- `.env` credentials are git-ignored
- API responses parsed via stdin pipe (no shell interpolation)
- `--stats` API vars validated with `^[A-Z0-9_]+=\d+$` regex before sourcing

## Related Documentation

- **[SESSION-PROTOCOL.md](SESSION-PROTOCOL.md)** — Session lifecycle, `make session`/`make end` pipeline, database persistence
- **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** — integrity system, scan deduplication
- **[ARCHITECTURE.md](ARCHITECTURE.md)** — Knowledge architecture, reference enrichment pipeline
- **[PARALLEL-SESSIONS.md](PARALLEL-SESSIONS.md)** — Multi-agent sessions, worktree setup, scaling limits

## Shared glossary, coverage contract, and surface receipts (s936 / 2026-10-10)

Edit glossary entries in `dashboard/src/data/glossary-entries.json`, then run
`python3 scripts/build-glossary.py` (`--check` verifies generated freshness).
This generates the browser glossary, command-palette index, and
`docs/generated/dashboard-glossary.md` from the same entry source. Layout lives
in `glossary-template.html`, `glossary-runtime.js`, and
`styles/glossary-refresh.css`. Each entry has a nonempty definition, stable ID,
precise `match_terms` for reader popups, and separate broad search aliases.
Reviewed entries cite sources, a source revision, and analogy limits; editorial
review has separate dated scope metadata, and legacy scientific entries without
a source-verification record retain an explicit review label and remain visibly
pending (changing presentation does not certify their claims).

### Glossary coverage contract (s936)

`dashboard/src/data/glossary-coverage.json` maps every current paper/essay,
Lean source directory and top-level manual to required concept IDs and an
explicit scope. Add the appropriate entry and mapping together when introducing
reader-facing jargon. The module inventory is a baseline for discovering new
source files, not a claim that every declaration has been semantically audited.

- `make glossary-coverage` validates the source schema, duplicate IDs, definition
  markup, internal links, source-path existence, automatic matching collisions,
  generated IDs, and required mapped concepts. New papers and source domains
  fail the gate until their concept mappings are supplied. New modules within
  known domains and new manuals enter an advisory review queue. Entries pending
  source verification remain a separate, visible advisory inventory; dated
  editorial review and source-reference locators do not clear that status.
- `make glossary-semantic` compares full visible link labels with glossary IDs,
  titles and precise match terms. It catches known terms linked to the wrong
  entry without interpreting fragments of hyphenated labels as complete terms.
  Unrecognized descriptive labels still require editorial review.
- `python3 scripts/check-glossary-coverage.py --corpus --output REPORT.json`
  adds a repeatable lexical inventory across papers, essays, manuals, journals,
  heartbeats and Nature prose, with source hashes and term occurrences. It reads
  historical records without modifying them. This measures lexical mentions;
  it cannot prove that every scientifically relevant idea has been covered.

The guard remains in `INTEGRITY_CHECKS`; its stable JSON/summary keys feed the
session-end report and `regime-detect.py`. Regression fixtures run with
`python3 scripts/check-glossary-coverage.py --self-test` and
`python3 scripts/check-glossary-semantic.py --self-test`.

### Definitions beside the text (2026-10-10)

The dashboard shell, standalone papers and essays, glossary reader and Proof
Atlas load the same glossary browser client from `/glossary-tooltips.js`.
The loader also covers proof stories, explorers, older standalone pages and
HTML returned by `/api/paper`; unregistered pages keep their existing chrome.
`src/lib/glossary-tooltips.js` matches explicit `match_terms` with whole-word
boundaries and prefers the longest phrase. Search-only `aliases` never trigger
popups. Author exact phrases and acronyms; use an empty `match_terms` list for
ambiguous words whose sense needs an explicit glossary link. Duplicate automatic
phrases fail the coverage gate. All-uppercase acronyms and names match case-sensitively.
Optional `code_terms` hold ambiguous Lean words such as `sorry` and `intro`:
they match case-sensitively only when they occupy an entire inline-code label.
Use precise phrases such as “sorry placeholder” in prose. Code vocabulary is
checked for conflicting owners alongside prose vocabulary.

Hover or keyboard focus opens the full definition and its scope qualifications.
A tap pins it; Escape, the close button or an outside tap dismisses it. The
full-entry link opens the dashboard glossary reader, or navigates to the standalone
entry on a paper. Existing source and ordinary link actions remain available;
touch previews an annotated link before following it on a second tap.

A bounded mutation observer handles later journal, heartbeat, activity and modal
renders without rewriting their source files. Exact inline-code vocabulary can
receive a definition; code blocks, mathematics, editable text and controls are
excluded from automatic text rewriting. Explicit Atlas glossary controls retain
their intended entry. `data-glossary-skip` opts a subtree out when its presentation
cannot safely accept inline controls. Printed exports and external Markdown/PDF
viewers cannot run this web behavior.

The generated `popup_definition` preserves all non-analogy definition paragraphs
and scope notes. The shorter `definition` field is a search excerpt only. Atlas's
offline fallback uses the same full text. The browser endpoint revalidates its
content-derived ETag so deploying revised definitions does not retain an older
cached dictionary. Generation and runtime regressions live in
`tests/glossary-generation.mjs` and `tests/glossary-tooltips.mjs`;
`tests/glossary-tooltips-pages.mjs` exercises the built Worker and accepts
`--url https://physproof.thisness.us` for a live readback.
Run `make glossary-test` after the dashboard build; the public-checkout verifier
runs this same suite before its dashboard smoke check.

The It from Bit dialog derives its build claim from a source-hash receipt in
`META/dashboard-surface-review-2026-10-08/detector-build.json`. The bundler runs
`build-surface-receipt.mjs`; changed inputs remove the verified claim until a
new successful scoped build is recorded. Host freshness uses collector UTC
sample time. Explicit agent phase reports expire, and observed host activity
is separate from attributed agent liveness.

### Reader freshness and navigation (2026-10-09)

Host telemetry, the latest-session Progress summary and the Roadmap link appear
only on Live, together above the session controls. The status row wraps on
narrow screens. The Session journal header contains its title and RSS link;
account usage limits are omitted.
The freshness coverage instrument executes both the shared stats renderer and
the Live view. It requires working Progress/Roadmap anchors inside the Live
status row and rejects duplicates in the shared header; moving a link does not
remove its underlying freshness contract.
Heartbeat state is initialized on cold load; concurrent readers share a request,
requests time out after 15 seconds, and failures offer a retry while retaining
previous reflections. The regular dashboard poll refreshes expired heartbeat
and progress data after one minute, including when no activity has changed.

Publication changes observed in either a lite or full state response refresh
intelligence, references, narratives and the declaration index. Request generations
prevent older responses or superseded retry timers from rolling these readers
back. The selected node is rebound by ID after rebuilding the graph data; its
detail panel refreshes even when the graph geometry is unchanged, preserving
desktop and phone-drawer scroll positions. Declaration refreshes rebuild prose
links so moved, removed and newly added names resolve against the new index.
Failed requests retain the last usable data. Panel requests retry after a
30-second backoff; declaration requests receive one retry after five seconds,
with a 15-second timeout per attempt. Standalone pages still load their own
index on entry; these publication triggers belong to the polling SPA.
Regressions: `node tests/dashboard-reader-freshness.mjs --browser` and
`node tests/header-stats-regression.mjs`.

The Live Progress summary leads with the latest authored session capsule. The page
shows every account from that session, its recorded time, and the report's
generation timestamp. Each publish rebuilds these from immutable continuity
records; adding a capsule triggers the existing autosync. A new session account
does not renew the separately curated proof review in `data/progress-evidence.json`.
Stale review and receipt warnings remain visible until their evidence changes.
The freshness verifier includes capsule sources and their evidence paths.

Explore contains additional tools and project documents. Primary destinations,
papers, proof stories and gallery reading tools keep their existing homes.
`PP_READING_TOOL_HREFS` supplies both the gallery and Explore's exclusions.
Glossary pictographs remain visible beside headings while intuition prose is
collapsed, including in the embedded and narrow layouts.

### Unified validation build evidence

The catalogue's `verification.local_build` field requires a receipt matching
its current source fingerprint. A prior successful build remains evidence for
its own inputs; changing a display flag cannot make that receipt current.
Choose a new retained receipt directory for each run, replacing
`validation-NEW-RUN` below with a unique name:

```bash
python3 scripts/build-unified-validation.py --begin-build
bash scripts/lake-build.sh
python3 scripts/build-unified-validation.py --record-build --receipt META/validation-NEW-RUN/build.json
```

The recorder requires the completed **full** wrapper build, its successful
`.exit` sidecar and empty `.target` sidecar, and unchanged inputs since the
checkpoint. It copies the entire default `.last-build-output` into a new
`lean-build.log` beside the receipt, appends the receipt to the index only after
validation and retention succeed, and regenerates the unified catalogue.
Existing receipt and retained-log destinations are refused rather than replaced.

For a full wrapper build already logged to a new retained path using
`LAKE_BUILD_LOG`, pass that path as both `--log` and `--saved-log`:

```bash
python3 scripts/build-unified-validation.py --record-build --receipt META/validation-NEW-RUN/build.json --log META/validation-NEW-RUN/full-build.log --saved-log META/validation-NEW-RUN/full-build.log
```

This reads and hashes the retained log without rewriting it; its matching
sidecars must still be present. An optional `--checkpoint` path must be the
same for `--begin-build` and `--record-build`. The default checkpoint is disposable
local state; an explicit retained checkpoint is create-only. These commands
record local build evidence, separately from exact-commit replay and live
publication. Only the integrator publishes, following [AGENTS.md](../AGENTS.md).

### Temporary paper feature (2026-10-09)

The header promotion for *The Heritable Whole* was disabled at the user's
request on October 10, 2026. The `enabled` flag, original schedule, metadata,
styles and browser lifecycle live in `dashboard/src/html/paper-feature.js`.
An enabled promotion checks the start and
expiry at every header render, schedules removal on open pages, and rechecks on
visibility changes. Dismissal is stored per feature; unavailable storage falls
back to the current page. The permanent `/papers` catalogue, command palette,
reading guide and standalone route are independent of the promotion.

The Worker imports `Papers/heritable-whole/index.html` directly; `build.py` in
that directory produces it from the manuscript and assets on every standard
dashboard build and deployment. It also serves
`/heritable-whole/paper.md`, `/heritable-whole/bibliography.json` and
`/heritable-whole/claim-audit.json`. The renderer fails the build if its required
inputs or dependency are missing. No copied proof counts or changes to the
metrics producer are involved.

### Honest Ledger reader contract (2026-10-09)

The six Explore destinations share a ledger navigation strip. SPA helpers and
record-driven falsifier/history views live in `html/honest-ledger.js`, with
layout in `styles/honest-ledger.js`. The sorry wall and axiom simulator retain
their source dossiers in `html/client-app.js`.

The falsifiers page displays the actual benchmark rows and distinguishes metadata
flags from physical falsification. It links through to the validation catalogue
with a search query. The history uses producer record order, explicitly labels
that axis, breaks lines at missing values, offers a zero-based scale and exposes
every snapshot in a table. No causal explanation is inferred from a count drop.
The simulator checks attached-list counts and per-list completeness before
reporting candidates with no remaining listed project axioms. These remain
hypothetical candidates for a new build and census, never newly proved results.

`data/validation-evidence-reviews.json` supplies dated source/provenance audits
for selected benchmark rows. These are separate from authored physical-bound
trails in `data/validation-trails.json`. The catalogue generator joins exact
file/name/declaration identities, checks annotation snapshots and cited-source
hashes, and resolves declaration links. A stale audit remains visible as stale;
it never increases the derivation-review count. Falsifiers loads this catalogue
once and compares the audit with every field in the public benchmark projection
before reporting a match, with an explicit retry if the request fails.

Validation search/domain/evidence filters are URL-addressable, with a reset
control and a notice when the selected row falls outside the filters. CHSH
interval text derives its row count, threshold and limiting records from the
loaded certificate. The math sidequest keeps source inspection and dated local
receipts separate, and supports searchable action dispositions and family links.

`tests/honest-ledger-browser.cjs` checks these six pages, responsive geometry,
missing records, history gaps, incomplete axiom lists, filters and the companion
essay. Run it against a local Worker with representative state/intelligence
fixtures; it deliberately mutates only its isolated browser's in-memory fixtures.
Never run those mutation checks against a user's browser tab.

`GPT-6-Astra.Nature.md` is the authored source for `/astra-nature`.
`scripts/build-astra-nature.mjs` produces the imported text module during builds.
Claude.Nature retains its authorship and dated historical perspective; the
companion does not replace that record. Generated CLAUDE.md state is a dated
lifecycle snapshot, distinct from an exact-commit verification receipt.
