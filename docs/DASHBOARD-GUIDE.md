# Dashboard Guide

Reference document for dashboard operations, smoke testing, deployment, and live feed emit protocol.
Read when editing the dashboard or emitting live events.

## Dashboard

Live at **https://physproof.thisness.us/**

### Views

| Route | Nav button | Description |
|-------|-----------|-------------|
| `/` (also `/classic`) | **Graph** | Interactive dependency graph of every `.sorry-db` node (read the count from `.sorry-db`, not from this guide). Click to inspect. Above the graph sits the collapsible **Living Proof** banner (`window.renderLighthouse` in `client-app.js`): the latest recorded breakthrough plus five buttons, Bit → Mass Gap and Self-Ref → AWARENESS (geodesic traces), Cascade Ripple, Surprise Me and Art Gallery (full-screen session and heartbeat artwork in a keyboard-modal dialog that fetches `/api/heartbeats`, and a missing session's `/api/session/<n>`, itself). Its collapsed state is kept in `sessionStorage['pp_lighthouse_collapsed']`. |
| `/live` | **Live** | Two reading frames below full-width host telemetry: a research journal combining session accounts, source-guided explanations, reflections and collapsed context; and recorded activity with its event filters. The latest recorded Pulse is combined with Progress in the shared masthead. |
| `/papers` | **Papers** (primary navigation / phone More) | Companion papers, pillar papers, first-person essays, proof stories and reading tools. |
| `/validation` | **Unified Validation** (Explore menu / phone More / Cmd-K) | Registered benchmark comparisons, reviewed derivation trails, aggregate theorems and separately graded build evidence. |
| `/sorrys` | **Sorrys** (Explore menu / phone More sheet) | **Wall of Open Sorrys** (audit F2): a masonry grid of every open/stuck sorry with priority, cascade and triage badges, filtered by pillar, difficulty and status. The **Good-First-Sorrys** chip keeps trivial/easy, non-poisoned, non-vacuous sorrys, excluding any whose sketch is under 30% complete (a missing sketch does not exclude). A card opens the graph detail panel. |
| `/glossary` | (Papers gallery / Cmd-K) | Deep-linkable glossary page generated from `dashboard/src/data/glossary-entries.json`; Cmd-K searchable. |
| `/openai-math` | **OpenAI math sidequest** (Explore menu / phone More / Cmd-K / stick-bug hint) | Searchable family audit of OpenAI's math release, ranked integration actions, stale-claim dispositions and verification receipts, kept as separate evidence grades. The audit lives in `META/openai-math-review-2026-10-06/`; `scripts/build-openai-math-dashboard.py` generates the `/api/openai-math` data on every build. |
| `/atlas` | **Atlas** (primary navigation / phone More / Cmd-K / Graph controls) | **Proof Atlas (s851).** Standalone WebGL2 page: every module and declaration of the Lean source on one polar map (radius = dependency depth above the Mathlib bedrock, angle = curated continent, colour = honest-count status). Not an SPA view; see **Proof Atlas** below. |
| `/awareness` | **Awareness** (Papers gallery / Cmd-K) | The Participatory Proof paper (April 2026). |
| `/awareness/live` | (Explore menu / phone More) | **AWARENESS Live (F4).** Four panels with live evaluation of A1 (Alphabetization Closure), A2 (Thermodynamic Grounding — currently CONDITIONAL), A3 (Honest Self-Accounting — bucket counts from `.proof-kind-summary.json`), A4 (Empirical Coupling). Carries the paper §4 negative-claim disclaimer. |
| `/falsifiers` | (Explore menu / phone More) | **How would PhysProof be wrong? (F5).** The experiment-benchmark rows (flagged false, passed, unscored), keeping metadata flags apart from physical falsification; see **Honest Ledger reader contract**. |
| `/lessons` | (Explore menu / phone More) | **Lessons Learned (F10).** Insights extracted from the cognitive event stream — `discovery` / `pivot` / `calibration` / `counterexample` / `pattern` / `insight` events. Filterable, deduplicated. |
| `/honest-history` | (Explore menu / phone More) | **Honest-count history (F6).** Raw and trust-weighted counts by recorded snapshot, with gaps at missing values and every snapshot in a table; see **Honest Ledger reader contract**. |
| `/axiom-simulator` | (Explore menu / phone More) | **Axiom-Discharge Simulator (F7).** Pick any axiom from a sortable list; right pane shows trust level (L0–L5), retirement plan, justification, and projected unlocks. Strategic-triage tool. |
| `/progress` | **Progress** (masthead / Explore / phone More) | Mathematical progress observatory — see **Mathematical progress observatory** below. |
| `/roadmap` | **Roadmap** (masthead / Cmd-K) | `ROADMAP.md` rendered with `renderMd`. Beside each decision id written as ``(`decision-id` …)`` in a list item it shows that decision's status from `/api/session-continuity`; unavailable records show as "status unknown", never as "no record". `push-dashboard.sh` sends the file (with its last commit and an uncommitted flag); before the first sync after a deploy, `/api/roadmap` serves the copy bundled at build time, labelled "Not yet synced". Code: `html/roadmap.js`; tests: `tests/roadmap-api.mjs`, `tests/roadmap-rendering.js`. |
| `/chsh`, `/darwinism`, `/growth`, `/paper-manifests`, `/explain/spectral-gap` | (`/chsh`, `/darwinism`, `/explain/spectral-gap`: Explore and the Papers gallery reading tools; `/growth`: Explore only; `/paper-manifests`: gallery only; all in Cmd-K) | Standalone explorers and reference pages with the shared satellite chrome: the CHSH and Quantum Darwinism explorers, the library time-lapse, per-paper honest-debt manifests and the four-level spectral-gap explainer. Registered in `dashboard/src/lib/site-registry.js`; menu entries come from `PP_MORE_ROUTES`. |
| `/story/<key>` | (Papers gallery proof stories) | Milestone proof stories rendered from KV markdown. The key must be registered in `site-registry.js` (for example `/story/fun100`); `/story/wheeler` redirects to `/wheeler-universe`, and an unknown or unsynced key answers `404`. |
| `/astra-nature` | (Papers gallery essays) | The GPT-6 Astra · Nature companion essay; see the end of this guide. |
| `/argon` | (URL only) | **PhysProof-Argon**, a separate WebGL2 + WebAssembly 3D client (`dashboard/src/argon/`, bundled to `/argon.js` by the first esbuild stage). It alone is served with `'wasm-unsafe-eval'` added to `script-src` (`withArgonSecurityHeaders` in `index.js`). Every reading of the Atlas contract (status, kind, trust, empirical bits, sectors, depth) lives in the pure helpers of `argon/decode.js`, tested by `tests/argon-decode.mjs`, which also pins how `app.js` hands them the atlas and the payloads. A `physproof-argon.*` hostname serves it at `/`, and `?classic` on that host returns the normal SPA. |
| `/feed.xml`, `/atom.xml`, `/heartbeats.xml` | (Live journal / heartbeat RSS links, Cmd-K for `/feed.xml`, or URL) | RSS / Atom / heartbeats feeds of recent events. |

Papers have their own routes, catalogued in the Papers gallery and `site-registry.js` rather than in this table. `/paradigm`, `/learn`, `/text` and `/table` have no handler and answer `404`.

Nodes with `status:"planned"` render with dashed borders; edge colours are under **Graph Controls**.

### Cmd-K command palette (audit follow-up #26)

Press `Cmd-K` (or `Ctrl-K` on Linux/Windows, or `/` anywhere outside a text input) to open a command palette. Searches routes, graph nodes, the first 200 open/stuck sorry entries, glossary entries and the RSS feed. Once the declaration index has loaded, queries of at least two characters also search source files and declarations. Arrow keys navigate, Enter selects, Esc closes the palette alone. The input is the ARIA combobox and names the selected row as its `aria-activedescendant` (`cmdkSelect()`). Implemented in `openCommandPalette()` / `renderCommandPaletteResults()` in `client-app.js`; its glossary rows come from `PALETTE_GLOSSARY`, the four fields of `GLOSSARY_INDEX` they use.

The honest-count surface is the proof-kind modal documented under **Status Bar** (the proved-stat pill is clickable).

### Welcome card (audit follow-up #27)

First-visit orientation card on the graph view. One paragraph of value prop and three actions: **Watch live** (`/live`), **Explore a spectral gap** (`/explain/spectral-gap`) and **Search** (opens the command palette). Dismissing it, or using Search, sets `localStorage['physproof.welcome.dismissed.v1']`, which also gates whether it appears. Implemented in `initWelcomeCard()`.

### Header IA & navigation

`renderHeader()` defines the primary links **Graph / Live / Papers / Atlas** in `navLinks`, alongside Search and **Explore**. **Progress latest** and Roadmap occupy the masthead between the brand/alffa mark and primary navigation. Progress combines the newest recorded activity with the latest session outcome, its timestamp and evidence warnings; see **Progress latest and recorded Pulse** below. The phone bottom-tab bar has **Graph / Activity / Journal / Papers / More**. Journal is the default `/live` subview; Activity uses `?panel=activity`. Older `?panel=heartbeats` links open the matching reflections inside Journal.

The desktop/tablet Explore popover (`#nav-more-btn`) and phone More sheet (`#tab-more-toggle`) use `renderMoreMenuHtml()` in `client-app.js`. Its Pages section supplies Papers, Atlas, Progress, Analytics and Privacy; the grouped entries come from `PP_MORE_ROUTES`, minus a fixed list in `renderMoreMenuHtml()` (`/paper-manifests`, `/glossary`, `/atlas`, `/progress`, `/roadmap`, `/feed.xml`), and the Docs section from `PP_DOCS`. `PP_READING_TOOL_HREFS` feeds only the Papers gallery's reading-tools section; Roadmap is in the masthead and RSS remains in the Live panels. Papers and proof stories are catalogued by `PP_PAPERS`, `PP_PILLARS`, `PP_FIRST_PERSON` and `PP_ESSAYS`, not copied into the menu. Menu clicks are delegated through `bindMoreMenu()`; entries carrying `view:` navigate in-SPA via `navigateTo`. Phone, tablet and desktop share this one builder; do not hand-maintain a second menu list. Both renderings are disclosures, not ARIA menus: each section is a `role="group"` named by its `.more-label` (label ids prefixed `nav-more` / `tab-more`).

**Keyboard and focus** rules are under "Layout and interactions" in [dashboard/DESIGN.md](../dashboard/DESIGN.md). In `client-app.js`: `topOpenModal()` and `focusAfterModal()` (one Escape per layer, the palette included), `ppFocusKey()` / `ppRefocus()` (focus kept across `renderHeader()`, `renderStats()` and `renderFooter()`), and the bound-once document listeners.

### Responsive tiers (s851)

Three tiers, defined in `dashboard/src/styles/responsive.js` (`RESPONSIVE_CSS`) and matched in JS by `_isCompact()` / `_isPhone()` in `client-app.js`. `RESPONSIVE_CSS` follows the legacy sheets, so it beats them at equal specificity; the feature sheets, the `#pp-design-system` contract (which also sets rules at these breakpoints) and run-time view CSS follow it and win ties. The full order is under "Shared sources" in [dashboard/DESIGN.md](../dashboard/DESIGN.md).

| Tier | Width | Navigation | Live view | Graph |
|------|-------|-----------|-----------|-------|
| **phone** | ≤ 599 | bottom tab bar + More sheet | Journal or Activity; context is a collapsed disclosure within Journal | List by default, Graph on request |
| **tablet** | 600–1023 | header primary links + Explore ▾ + Search | Journal or Activity via `.live-subnav`; context remains within Journal | Graph by default, List on request |
| **desktop** | 1024–1279 | header primary links + Explore ▾ | two columns: Research journal (about 60%) beside Recorded activity (about 40%) | SVG graph + sidebar |
| **desktop** | ≥ 1280 | header primary links + Explore ▾ | two columns: Research journal (about 60%) beside Recorded activity (about 40%) | SVG graph + sidebar |

Load-bearing invariants:

- **`#content` is the ONE scroll container at ≤1023.** Everything inside it flows; nothing else may clip. `renderCurrentView()` writes inline `overflow`/`padding` only on desktop.
- **Live has two sibling frames below full-width telemetry.** `.sc-unified .main` contains `.journal-panel.research-journal` and `.feed`. The research journal is the desktop reading scroller: session accounts, separately authored reading notes, explicit-session reflections, and the collapsed **Current context & open questions** disclosure share it. Expanding context cannot take height from another frame. The journal gets about 60% of desktop width; Activity gets the remaining 40%. At ≤1023px only the selected subview is visible and `#content` owns scrolling. Reader links hide Activity while keeping context and reflections inside the same journal.
- **Sub-views** use `body.mobile-view-{journals,live}` for Journal and Activity. `/live` defaults to Journal; `?panel=activity` selects Activity. Legacy `?panel=heartbeats` links select Journal and open/scroll to a reflection once it arrives. Session, investigation and `?reader=1` links preserve their selection and expose **Show all activity**. The phone bottom tabs and tablet `.live-subnav` share `_syncSubviewControls()`. The former independent Context and Heartbeats frames, Session / Investigation toolbar, journal focus buttons and Live Art Gallery buttons stay removed; inline source artwork and both RSS feeds remain.
- **The reading edition preserves its sources.** `scRenderJournal()` shows an explicitly scoped editorial explanation when available, or a labelled authored-outcome/journal excerpt. Every original account, technical journal, dated correction, authorship and source link remains under **Sources and full journal** or the reflection's disclosure. Multiple accounts are not blended into a single conclusion. Conflicted accounts or missing evidence cannot become an unqualified outcome summary. Editorial publication time does not renew a theorem or build receipt. The structured notes in `research-explainers.js` require explicit session/investigation matches; they supplement immutable historical records.
- **Reflections join only by explicit session.** Heartbeat-only sessions enter the journal inventory when the feed arrives, and records without a session remain under **Reflections without a session** in the unfiltered view. Within an investigation, unassigned reflections are labelled session context; an explicit different investigation is excluded. Loading, stale-cache failure and retry states stay visible inside the journal. Late requests apply to the current selection; stable disclosure keys preserve reading position through heartbeat, continuity and event refreshes. `tests/session-continuity-browser.js` and `tests/research-journal.mjs` cover geometry, navigation, immutable originals and asynchronous hydration.
- **Graph mode** is `body.graph-svg-mode` + `localStorage['physproof.graph.mode']`. `renderGraph()` gates on `_svgGraphActive()`, so a phone that never opts in still builds no SVG, and switching back to List frees it.
- **Type floors**: 11 px labels / 12 px prose at ≤1023, one step larger on phone, as two grouped blocks in `responsive.js`. Two documented exceptions stay small: micro-labels printed inside 14–16 px bars, and SVG text (artwork legibility is the portrait mobile twin — `docs/SVG-PROTOCOL.md`). The inline-size catch-all carries `:not(svg *)` for that reason: SVG text is sized by a font-size *attribute* in viewBox units, and forcing CSS px on it breaks the composed layout rather than enlarging anything.

- **A flex child will not shrink below its content without `min-height: 0`.** The default `auto` caused overlap (tablet `/live` panels painting over each other) and clipping (an `/atlas` guide card that never scrolled). An `overflow: auto` element in a bounded flex column needs `min-height: 0` (or `min-width: 0` in a row) on every ancestor in that flex chain, or it silently never scrolls.
- **A probe that measures absent chrome reports a passing number.** A standalone page such as `/atlas` has no `#header`, so the header-budget gate once read 0 px there and passed. Assert that the measured subject exists (or that the route declares it has none) before trusting the number.
- **Landscape is a tier the width breakpoints cannot express.** A rotated phone matches the tablet width while its header can fill most of the screen. Height problems need `@media (max-width: 1023px) and (max-height: 500px)`; the CSS, the JS (`isCompactViewport()`) and the audit harness (`short` flag) share that 500 px threshold on purpose, so a disagreement between them is a real signal. On a short viewport compress secondary content while retaining access: metrics remain in **All stats**, documents in **More → Docs**, and the 44 px tap target holds at every tier.

**Verify with `make mobile-audit`** (working-tree shell + live production data, no deploy) and `make mobile-audit-prod` (what is actually live, `--gate`). `--widths` accepts `WxH` pairs as well as bare widths, and the default sweep ships three landscape phones (844x390, 740x360, 932x430) — a width-only sweep certifies only the axis it varies. A green build does not prove a stylesheet survived (the s584 incident below, now Check 9); only a render proves the layout.

### Status Bar

The collapsed header uses at most two metric lines: proof & evidence above a
compact secondary line. Lower-priority metrics hide as space narrows. **All stats**
opens a bounded, scrollable popover below the strip without growing the header;
it retains the complete metric set in four groups: proof & evidence, structure &
resources, integrity, and the research record. Short landscape viewports collapse
to one metric line. Explanations remain available on the metric controls, and
the disclosure's open state and keyboard focus survive refreshes.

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

Every report shows its snapshot time, source revision and input/producer
fingerprints, and reloads when `lastSync` changes. `refresh-dashboard-metrics.sh`
runs the producer and the freshness manifest checks its headline inputs.
Tests: `python3 tests/physics-metrics.py`, `node tests/physics-metrics-ui.mjs`,
`node tests/physics-metrics-browser.mjs`. Rationale:
`META/s928-physics-stat-audit/README.md`.

**Empirical, derived, axioms, honesty and rigor pills.** The empirical,
derived and axioms pills carry inline micro-viz; all five open a report modal:

- **empirical** — benchmark-record count, a domain micro-chart and an amber
  flag count. The explorer in `html/validation-report.js` shows pass, flagged
  and unscored totals, an uncertainty atlas, a searchable record list and a
  record inspector; records without a plottable uncertainty stay reachable.
  The bundled-check view discloses its JavaScript comparison rules; it is not
  a Lean rerun. Data: `intelligence.experiment_benchmark` (via `/api/intelligence`).
- **derived** — `⊢ N` and a file-coverage meter (`sorry_db.derived_bounds`).
  The modal has the campaign waffle map (one cell per Validation/ file),
  per-domain reach meters (joined to the benchmark on file *basename*:
  benchmark rows carry basenames, derived items full paths), a theorem ledger
  and the honest-scope panel. Chart builders are the `vz*` helpers in
  `client-app.js`, styled by `.vz-*` in `styles/base.js`.
- **axioms** — count and a stacked trust-level bar. `renderAxiomLedgerModal`
  shows the L0–L5 ladder (empty rungs explicit), the blast radius from
  `intelligence.axiom_stats` (axiom-level and node-level means kept apart),
  file bars, the untruncated per-level ledger and a `/axiom-simulator` link.
  Data: `intelligence.axioms` plus `axiom_stats`; `axiom_stratification` alone
  does not carry the list.
- **honesty** — `N/M detectors`. Its panel shows the two-sided ledger (planted
  fraud and clean decoys against flagged and silent, `hstConfusion` +
  `hstMatrixHtml`; off-diagonal cells must be zero and render dashed), the run
  pipeline, a per-detector ledger with Lean samples, the trust stack and a
  "what a green light does not mean" box. Static prose lives in `HST_META`
  (keyed by `detector` in `.honesty-self-test.json`); **every count is derived
  from the live JSON** — keep it that way. A case with zero
  `expected_negative` is one-sided and reported outside the matrix.
- **rigor** — `N actionable / M detectors`: what the fraud detectors could
  never see. Its panel has the gap table, the severity ladder with the
  actionable cut (critical and high), a per-detector ledger with each
  detector's known weaknesses, and `rgNativeHtml` term distributions for
  `scale:"native"` detectors instead of a fabricated zero. Static prose lives
  in `RG_META`; counts are live, and the panel still renders without
  push-dashboard's `scope`, `selftests` and `caveat` fields.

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

### Progress latest and recorded Pulse

`renderProgressSummary()` in `html/progress.js` renders one **Progress latest**
link in the shared masthead, between the brand/alffa mark and navigation. The
former Live Pulse banner is folded into it. The newest eligible timestamped
activity event supplies a short contextual label, such as **Recorded · Next move**,
**Finding**, **Route changed** or **Closure record**, and its message. A newer
authored session outcome takes precedence over an older event; the reviewed
comparison summary remains the fallback when no outcome is available.

The displayed timestamp includes the recorded date and time, with the timezone
in the full form; the compact form retains the full timestamp in its title.
Missing times stay explicit. Event time, authored outcome time and report
generation time are distinct. The full accessible description retains the
latest outcome, snapshot time and proof-review detail, while a visible warning
marks refresh failure, conflicting accounts, missing evidence or pending/unknown
review. Recorded activity does not establish a current agent, completed build or
verified theorem. Opening the link reveals the evidence in `/progress`.

### Mathematical progress observatory

`/progress` complements the proof totals with six evidence-backed views: axiom
retirement dividends, landmark assumption stacks, reviewed mathematical scope
gains, compiler-observed reuse, recorded frontier movement, and verified dead
ends.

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

### Proof Cascade Ripple

`window.triggerCascadeRipple(nodeId)` walks breadth-first from a graph node to depth 6 (downstream, or upstream prerequisites when there are none), draws an expanding `.cascade-ripple-ring` (`cascadeRippleExpand`) on each reached node, 190 ms per hop, and writes the reach into the banner headline (`#lh-headline-text`). The banner's **Cascade Ripple** button, the inspect header's cascade button (`triggerCascadeFromBtn`) and **Surprise Me** (`rollProofOracle`) start it. Nothing starts it automatically: the call on incoming `proved` events sits in the Live-only incremental path, which draws no graph. Older `function triggerCascadeRipple` and `function renderLighthouse` declarations earlier in `client-app.js` are shadowed by the `window.*` assignments and never run.

### Footer

The footer (`WHEELER_QUOTE`) shows the Wheeler quote and a line with the Glossary, Analytics and Privacy links; `renderSelfRefFooter()` returns an empty string. A 30 s `setInterval` refreshes every `.event-time` relative timestamp via `relTime()` so "2 minutes ago" labels do not go stale during long viewing sessions.

### Graph Controls (Group · Color · Options)

The graph and compact List view share a control strip with labelled **Group**
and **Color** selects, search, a matching-node count, **Options** and **Reset
filters**. Options discloses secondary controls instead of adding permanent
rows above the graph. Search matches node name, ID, file, cluster and reference.

| Axis | Choices | Effect |
|------|---------|--------|
| **Group** | Phase · Layer · Track · **Pillar** · Cluster · Frontier + context | Band grouping via `_bandKeyForLens` in both SVG and List. Track bands cover A–H **and V (Validation)**, with "Unassigned" for missing tracks. Frontier includes open, ready, stuck and frontier-tagged records plus one-hop context. `graph-audit.py` checks `_TRACK_KEYS`. |
| **Color** | Status · Declaration kind · Axiom dependence · Curated dependents · Proof recency · Benchmark links | Per-node fill/stroke via `getNodeStyle`. Labels distinguish local classifications and linked benchmark records from independent verification. |
| **Focus** (Options) | Fade completed · Frontier · Declares axioms | `GRAPH_FILTERS` combines completion, frontier and local `axiom_count > 0` predicates. Completed means `done` with no local sorry tokens; it does not mean axiom-free. Frontier excludes the extra context nodes unless they themselves match. |
| **Edges** (Options) | Milestones · Audit propagation · Curated links · Lean imports | Author-curated milestone storylines are lavender/purple; audit propagation uses recorded transitive results when available, otherwise one-hop neighbours. Curated links are conceptual tags. Cyan Lean imports are extracted module edges within this map's coverage, with the computed longest spine in amber. |
| **Explore / Story** (Options) | Bootstrap chain · Trace a path · Timeline · Motion · Proof Atlas ↗ · Story | The chain shows It-from-Bit → Yang-Mills; path tracing follows curated connections; Timeline shows recorded proof events; Motion animates edges subject to reduced-motion preferences. Story selects a `NAMED_PATHWAYS` arc. Graph-only controls are hidden while compact List mode is active. |

**Shared matching rules.** `html/graph-runtime.js` supplies the predicates and
lens inventory used by both presentations. A node must match search and every
active filter. Unmatched SVG cards fade while preserving layout; unmatched List
rows are omitted. Selecting a node does not override its filter result. The
count uses the current lens's inventory, including its context nodes. **Reset
filters** clears search and node filters while preserving grouping and overlays.
Toggles expose `aria-pressed`; Options exposes `aria-expanded` and preserves its
open state and focused control across re-renders.

**URL persistence** — `?lens`, `?color`, `?deps=1`, `?cpath=1`, `?contagion=1`, `?imp=1`, `?timeline=1`, `?pathway=<id>`, `?node=<id>`, the filter keys `hideProved`, `onlyFrontier`, `axiomOnly`, and `graph-search` are written by `_writeGraphStateToURL()` and re-read by `_readGraphStateFromURL()` on load. Regression coverage: `node tests/graph-controls-audit.mjs --integrated` and `node tests/graph-permalink.mjs`.

**Pillar lens — how nodes land in a pillar.** The Pillar lens groups nodes under one of four attack pillars: `yang_mills` (Yang-Mills Mass Gap), `gut` (Grand Unified Proof), `bootstrap` (Bootstrap / It From Bit), `riemann` (Riemann Spectral Bridge). Assignment is by file-path regex in `SEMANTIC_PATH_RULES` (`dashboard/src/html/client-app.js`). Order matters — most specific first. In outline: **yang_mills** takes most of `Analysis/`, `Geometry/`, `Physics/QFT/`, most of `Physics/Quantum/`, `Axioms/`, the `Mathlib/` backports and the QCD, spectral and condensed-matter validation tests; **gut** `Algebra/`, `Physics/GUT/`, `Targets/GrandUnification` and the Standard-Model validation tests; **bootstrap** `Foundations/`, `Computable/`, `Bridge/`, the Bekenstein, Bell and Jacobson/Wheeler–DeWitt files in `Physics/Quantum/`, most other validation tests, `Interactive/`, `Linter*` and `Audit/`; **riemann** `Analysis/ComplexAnalysis/` and `Targets/RiemannHypothesis`. The final catch-all `/.*/` assigns no pillar (the UNASSIGNED band). Read the rules for the exact mapping.

To add a pillar for a new cluster of files: add a regex rule *before* the catch-all rule at the end of `SEMANTIC_PATH_RULES`, ordered most-specific-first. The UNASSIGNED band on the Pillar lens is the honest rendering of anything still matching the catch-all — if you see nodes there, the path table has a gap, not the pillar-lens code. `make graph-audit` warns whenever a subtree falls through to the catch-all.

**Troubleshooting "the button lit up and did nothing":** every control writes state (`GRAPH_FILTERS`, `GRAPH_OVERLAYS` such as `.sorryDeps`, `showTimeline`), and twice a toggle showed active while no render code read its state. Grep the state name inside `_renderGraphInner` and `getNodeStyle`; if only the toggle function hits, the render path is missing the read.

### Node Inspect Panel

Clicking a graph node opens a detail panel. `DETAIL_SECTIONS` in `client-app.js` is the ordered list of section renderers (`sec_*`); the tables below describe the main ones.

Before selection, the inspector stacks its short guidance, **Surprise Me** and
curated route links vertically. The fox/hedgehog graphic and **Stickbug** button
are removed from this empty state; Stickbug was a decorative dancing companion,
not a graph filter or proof feature.

**Header row** (`sec_header`, always visible):

| Badge | What it shows |
|-------|--------------|
| **Status icon** | Open/done/stuck/planned with color |
| **Label** | Clickable link to Lean source paper view |
| **Phase** | Phase number badge |
| **Triage verdict** | LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE — worst verdict across sorrys in file |
| **Trust level** | Axiom stratification: Kernel/Mathlib/Debt/Physics/Placeholder/Open Sorry (level 2+ shown) |
| **Cascade / Geodesic buttons** | Replay the cascade ripple from this node; trace a geodesic path through it |

**Detail sections** (shown below header when data is available):

| Section | What it shows | Data source |
|---------|--------------|-------------|
| **Meta line** | Status, difficulty, kind badge (theorem/def/instance), estimated lines, file link | `.sorry-db` |
| **Declarations** (s764) | Full declaration outline of the node's file (kind chip, line, open-sorry flag, detector marks); a row opens the source viewer at that line. Lazy-loads via `PPLeanRefs` and refreshes on a publication change. | `/api/decl-index` |
| **Warning badges** | Statement broken, axiom candidate, tags (statement-bug, mathlib-blocker) | `.sorry-db` |
| **Confidence card** (s438) | Score 1–100 with a coloured bar (red ≤40, amber 41–74, green ≥75), a summary and a `<details>` fold with the eight rated axes and per-file justification | `.file-confidence.json` (`intel.file_confidence.files[path]`) |
| **Conditional form** | Tautological/conditional-form theorems inflating done count with per-theorem reasons | `.conditional-form-report.json` |
| **Priority score card** | Composite score (an open-ended sum, **not** clamped to 100) with a stacked component bar (base, frontier, cascade, sketch, triage, poison), frontier star and "Unblocks N downstream" count | `.priority-ranking.json` |
| **Missing typeclasses** | Concrete Mathlib blockers when present | `.sorry-db` |
| **Kolmogorov density** | Information-theoretic complexity (bytes/decl after gzip) | `universeMetrics` |
| **Physics signature** | Collapsed `R=3 . B=1.2K . T=0.4 . e=2.1x . H=4.8` row — click to expand full Darwinian/Bekenstein/Temperature/Centrality/Entropy detail | `universeMetrics` |
| **Integrity** | Proof integrity %, axiom health %, tainted warnings | `.audit-db` |
| **Upstream contagion** | Upstream **open theorem sorrys** reached through `.sorry-db` `blockedBy` edges. Despite the name it does not read `.contagion-db` and does not trace sorry'd *definitions*. | `.sorry-db` `blockedBy` |
| **Audit findings** | integrity issues for this file | `.audit-db` |
| **Dependencies** | Blocked-by / unblocks with click-to-navigate | `.sorry-db` nodes |
| **Open sorrys** | Per-sorry: kind badge, **triage verdict badge**, **attempt count**, **sketch % badge**, sketch progress bar (X/Y steps, N gaps), attempt timeline (S179 X -> S180 X -> S194 V), reference citation, missing typeclasses, goal state | `.sorry-db` + `.triage-report.json` + `.sketch-db.json` + `.priority-ranking.json` |
| **Proof replay** | Tactic traces for proved sorrys (step-by-step) | `.sorry-db` |
| **Experimental evidence** | PDG/CODATA/LHC measurements with PASS/FAIL checking | `PHYS_DATASETS` |
| **Critical path** | Longest chain to millennium targets — **with sorry count per hop and checkmarks for proved nodes** | `.sorry-db` nodes |
| **Strategy Journal** | Full proof strategy narrative per sorry: investment summary (N sessions, M attempts, X proved, Y failed), attempt timeline with session/strategy/outcome, color-coded by status | `.sorry-db` attempt_history |
| **Strategy Recommendations** | RECOMMENDED (green, win rate %) and AVOID (red, win rate %) strategies for this module, plus the matching curated patterns | `.strategy-index.json` (`intelligence.strategies`) |
| **Difficulty calibration** | Estimated vs actual difficulty with **accuracy % badge** in header | `.sorry-db` |
| **Mathlib imports** | Imported Mathlib modules with doc links | Lean source |
| **References** | Deduplicated across 4 sources, with DOI/arXiv/citation count/PDF badges | `.references-db` + Lean source |
| **Hawking radiation** | Cross-file sorry impact (sorrys here blocking other files) | `.sorry-db` |
| **Confinement index** | Mutually-dependent open sorrys | `.sorry-db` |

**Graph node overlays:**

| Feature | Description | Data source |
|---------|-------------|-------------|
| **Session sparkline** | Tiny polyline in bottom-right of each node showing proof activity over recent sessions. Hot (amber) = active, cold (cyan/gray) = dormant | the node's `attempt_history` (`sparkSeries`), else `universeMetrics.temperature` |

Reference deduplication merges `@dashboard ref:`, `/- REFERENCES -/` blocks, and sorry-db `reference` fields by author surname matching. Enriched references show clickable DOI/arXiv badges.

### Code, deploy and data

- **Code**: `dashboard/src/` Cloudflare Worker, bundled by `dashboard/esbuild.config.mjs` into `dashboard/dist/index.js`. `index.js` is the request router (routes, redirects, standalone pages, SPA shell); `api/routes.js` handles most of `/api/*`, `api/atlas.js` serves `/api/atlas/*`, and `index.js` itself answers `/api/openai-math` and `/api/unified-validation`. `html/shell.js` assembles the SPA shell; graph / live / inspect logic is the `CLIENT_APP_JS` template in `html/client-app.js`, with further runtime fragments and standalone pages in `html/*.js`. Shared helpers are in `lib/` (`lib/http.js`: `etagMatches`, `fnv1aHex`, `escapeHtml`, `securityHeaders`), stylesheets in `styles/`, the Proof Atlas in `atlas/`, the Argon client in `argon/`, and bundled papers in `assets/`.
- **Security:** All HTML template variables escaped via `escapeHtml()`; HTML routes, `/api/paper` included, carry `securityHeaders` (CSP, `frame-ancestors 'self'`). Write endpoints are rate limited (see **API Endpoints**). Blueprint/paper path params validated with regex + `..` traversal check. DOMPurify fallback shows error text instead of raw HTML.
- **Deploy (named integrator only)**: `make deploy` runs `scripts/deploy-dashboard.sh`, which uploads `dashboard/dist/index.js` through the Cloudflare API directly (NOT `wrangler deploy`; see **Deploy Pipeline** below for its stages). Credentials are passed via temp file, never CLI args, so they never appear in `ps aux`.
  - **Credential resolution is four layers, and the first three are non-interactive** (s820), so an unattended deploy never blocks on a human:
    1. env var (`CF_API_TOKEN`) from the shell or `.env`
    2. **credentials file** — `$PHYSPROOF_CRED_FILE`, default `~/.config/physproof/deploy.env`, mode 0600
    3. system keyring via `secret-tool`
    4. 1Password `op` CLI — **interactive**, last resort only
  - Layer 2 makes unattended deploys reliable: the keyring needs a keyring daemon on `DBUS_SESSION_BUS_ADDRESS` and an unlocked wallet, which cron, systemd units, detached loops and post-reboot deploys lack; a 0600 file needs neither. Having the file is not publication authorization: under [AGENTS.md](../AGENTS.md), only the named integrator publishes landed code from the canonical checkout.
  - The file holds a **scoped** token only — Workers Scripts:Edit + Workers KV Storage:Edit on this account, nothing else. The Global API Key is not accepted at any layer (audit 2026-11, SEC-7): it cannot be scoped and controls DNS, tunnels and billing. A `CF_API_KEY` left in the environment is ignored with a warning; a deploy with no scoped token stops with the options message.
  - A successful layer-4 `op` fetch auto-caches into *both* the keyring and the file, so the interactive path heals itself into a permanent one. Every `op` call is `timeout`-bounded — on a locked vault `op` blocks indefinitely rather than failing.
  - Rotating or revoking: mint a replacement at <https://dash.cloudflare.com/profile/api-tokens>, write it to `~/.config/physproof/deploy.env` as `CF_API_TOKEN=…`, and `chmod 600`. Wipe caches with `rm -f ~/.config/physproof/deploy.env` and `secret-tool clear service physproof-deploy key cf_api_token`.
  - Worker bindings: the upload binds the `PHYSPROOF` KV namespace and, when the credential layers resolve one, the `CF_ANALYTICS_TOKEN` secret. `/api/analytics` also needs the `CF_ACCOUNT_TAG` and `CF_SITE_TAG` Worker secrets, set separately with `wrangler secret put` (see `.env.example`); without all three it answers 503 unless a result cached in the last 5 minutes exists. The `SYNC_KEY` secret authorizes the write endpoints.
- **Data sync**: `push-dashboard.sh` (`make sync`, and the lifecycle at session start and end) POSTs one payload to `/api/sync`, which the Worker writes to KV, and then the journals (skipped at session start, `SKIP_JOURNALS=1`):
  - `.sorry-db`, `.audit-db`, universe metrics, build status and git revision
  - references and narratives (parsed from Lean source), Mathlib imports, the Lean file index
  - the `intelligence` object served by `/api/intelligence`: priority, triage, sketches, strategies, axiom stratification, conditional form, proof kinds, honesty and rigor self-tests, the experiment benchmark, contagion heatmap, file confidence and more (read the `intelligence[...]` assignments in the script for the current list)
  - progress, session continuity, lessons, briefing, paper currentness and `ROADMAP.md`
  - CLAUDE.md (first 130,000 characters), Claude.Nature, README.md (first 100,000 characters) and the reference docs that `/api/doc` serves (first 150,000 each; `tests/push-dashboard-doc-cuts.py` fails when a tracked doc outgrows its cut), and the milestone essays
  - heartbeats
  - then the `JOURNAL/session-*.md` journals, POSTed to `/api/session` in sequential chunks (the proved count comes from a `sorrys_proved` frontmatter field when present, else from sections such as `## Sorry status changes`). Only changed sessions go, plus the newest: one is re-sent when its digest differs from this checkout's record for that dashboard (`git rev-parse --git-path physproof-journal-push.json`), or `/api/sessions` lacks it or shows another goal or count. No record (a fresh clone or worktree) or an unreadable index sends every journal. A failed chunk, or a newest journal the dashboard lacks, exits 1 (`tests/push-dashboard-journals.py`).
- **Deploy-only data**: Lean source files (`lean-file:*`, served by `/api/file`), `.decl-index.json`, papers from `.papers-db` and the Proof Atlas are written to KV only by `make deploy`, so after a data-only sync they lag until the next deploy.
- `emit.sh` pushes live events to `/api/event`.
- **Diagnostics**: `lean-oracle.sh` for rich build feedback (`make check F=...`).
- **Sorry scanner**: `scripts/sorry-scan.sh` groups sorrys by parent declaration, propagates blockedBy, derives node status. Database writes validated with backup/restore.
- **Claude.Nature.md auto-sync**: `scripts/sync-nature.sh` POSTs the payload built by `scripts/_nature_meta.py` to `/api/claude-nature` from a temp file (`--data-binary @<tmpfile>`). The post-commit hook runs it in the background when `Claude.Nature.md` changes, deduplicated by content hash (`.sync-nature.last-hash`). It is idempotent, so `bash scripts/sync-nature.sh` is also the manual fix; log in `.sync-nature.log`.
- **Heartbeats auto-sync (s575)**: `heartbeats.md` is the single source of heartbeats. `scripts/extract-heartbeats.py` parses it into `heartbeats.json`; `scripts/sync-heartbeats.sh` POSTs that to `/api/heartbeats` (KV key `heartbeats`), and `push-dashboard.sh` also folds it into the `/api/sync` payload. The Live research journal's reflection sections and the `Claude.Nature.md` modal render from `/api/heartbeats`, drawing inline `<svg>` via DOMPurify. The post-commit hook runs `sync-heartbeats.sh` when a commit touches `heartbeats.md` (deduplicated via `.sync-heartbeats.last-hash`). The Worker answers 413 to a body over 16 MiB (UTF-16 units); past 85% of that cap the script warns on stderr and logs `WARN near-cap` without failing, and `tests/heartbeats-post-cap.mjs` keeps the two caps equal.
- **Hypothesis annotations**: `make docs` fetches from Hypothesis via `fetch-hypothesis-docs.py`. Session start attempts to fetch but this is optional (fails silently if unavailable). Both `fetch-hypothesis-docs.py` and `sync-annotations.py` read only annotations written by allowlisted accounts: `HYPOTHESIS_USER` plus `HYPOTHESIS_ALLOWED_USERS` in `.env` (comma-separated, `name` or `acct:name@hypothes.is`), or, when neither is set, the account that owns `HYPOTHESIS_API_TOKEN`. Annotations by any other account are ignored, including ones on the project's own pages. Annotation text reaches the briefing only as fenced, untrusted quoted data, and the `[docs]` feed event carries a count, not annotation text.

## Source Viewer & Reference Linking (s744)

**Every reference to Lean source, on every surface, opens the viewer.** The
project names its own source four ways:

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
`/api/state`, which is already several megabytes; measure either with
`curl -s -o /dev/null -w '%{size_download}\n' https://physproof.thisness.us/api/state`.

**`dashboard/src/lib/lean-refs.js`** is the one implementation, shared by the
SPA and standalone pages that use its injection helper. It is written with `String.raw` so the embedded
payload survives HTML template-literal escaping. In the SPA it hands clicks to
the rich `openLeanFile()`; on a standalone page it carries its own compact
overlay with an "open in dashboard" escape hatch. A debounced MutationObserver
keeps late-rendered content covered. **Nothing is linkified unless the index
confirms it exists** — a confidently wrong link is worse than plain text.

**Viewer features.** Back/forward history (Alt+←/→), a declaration outline rail (`O`, filterable, scroll-synced,
flags sorrys and detector findings), Ctrl-K reaching every file and declaration,
a meta bar (imports / imported-by / axiom count / detector findings / last
touched session), gutter marks for all four honest-count detectors alongside
sorrys, axiom trust-level badges, wrap toggle (off preserves Lean alignment),
and line-range selection sharing `#L10-L25`.

**Verification**: `node tests/render-lean-viewer.mjs` renders the SPA offline
with `/api/decl-index` and `/api/file` stubbed from disk and checks resolution,
enhancement, viewer render, outline, history, honesty marks and the palette. Screenshots land in `.render-out/`.

## Dashboard Smoke Test

Run `node scripts/validate-dashboard-js.js` (about a second, no build) after every edit under `dashboard/src`, and `node tests/dashboard-smoke.js` before and after every dashboard edit and before `make deploy`. The smoke test is the browser gate: pass before commit. `make test-dashboard` runs the validator and the fast offline dashboard tests (no build, browser or network); `make test` includes it.

**Focused regressions (2026-10-31).** Offline: `tests/dashboard-etag-revalidation.mjs` (every 304 route, `/api/state` telemetry and settling), `tests/dashboard-write-guards.mjs` (missing `SYNC_KEY`, the `/api/sync` cap, the limiter, the retired `/api/data/*`), `tests/dashboard-api-headers.mjs`, `tests/heartbeats-post-cap.mjs`, `tests/spa-client-regressions.mjs`, `tests/atlas-gloss-terms.mjs`, `tests/deploy-smoke-teardown.py`, `tests/push-dashboard-journals.py`, `tests/push-dashboard-doc-cuts.py` and `tests/push-sync-key-stdin.py`. `tests/dashboard-worker-memos.mjs` needs a built `dist/index.js`. `tests/spa-header-browser.mjs` and `tests/spa-a11y-browser.mjs` drive Puppeteer on the SPA built from source, with no port or build.

**Process** (Puppeteer):
1. Start `wrangler dev --config ./wrangler.toml --port 8787 --var SYNC_KEY:<per-run token>` in `dashboard/` (it serves the existing `dist/index.js`, so build first). An authenticated `DELETE /api/session/<token>` must then answer 404 "Session not found", which only the server this run started can do (nothing is deleted); a wrangler that exits, or another server on 8787, fails the run
2. Load `http://localhost:8787/`
3. Wait 5 seconds for client-side JS rendering
4. Screenshots to `tests/dashboard-screenshot.png` + narrative/D3/contradiction variants
5. Run the main-page and `/atlas` assertions:
   - Page not blank (body text > 100 chars) — HARD
   - `#app-shell`, `#header`, `#content` visible — HARD by default
   - No D3-related page errors, and no uncaught page errors at all (`PAGE-ERR`) — HARD
   - Reduced-motion CSS, D3 script tag, contradiction overlay creation/closure — SOFT
   - `/atlas` root and explanatory text — HARD when the route returns HTTP 200; SOFT when the route is unavailable
   - No uncaught `/atlas` page errors — HARD; atlas fallback, script tag and WebGL tier — SOFT/report-only
6. Tear down `wrangler dev`

Soft assertions report `WARN` when unmet and do not affect the exit code.
Hard failures report `FAIL`; launch or execution errors report `FATAL`.
The local-only `--soft` option downgrades the shell visibility and atlas
root/text checks for wrangler routing quirks. Production verification never
uses `--soft`. CDN resources and API responses are intercepted by this smoke
test; the separate deployment API probes verify live data.

Deployment's Layer 3 runs this test against production; **Post-Deploy
Verification** lists what it requires. Soft warnings never block.

**Browser resolution:** Puppeteer's own environment, configuration and cache
win (`PUPPETEER_EXECUTABLE_PATH`, a configured executable, Firefox or a Chrome
version pin). Only when the unpinned default Chrome cache is absent does the
runner try the installed stable Chrome. It never installs a browser or retries
a launch crash with another executable.

Test production without starting wrangler:
`node tests/dashboard-smoke.js --url https://physproof.thisness.us --skip-server`.
The gate and browser-selection regressions run via
`python3 tests/deploy-browser-gate.py` and
`node tests/dashboard-browser-selection.js`, also included in `make test`.

**Puppeteer launch args** (required for Chrome 131+): `headless: true` with `--no-sandbox --disable-setuid-sandbox --disable-dev-shm-usage --disable-gpu --use-gl=swiftshader`. SwiftShader is required: Vulkan/EGL fails, and it provides software GL.

**Setup:** `cd tests && npm ci` (`tests/package.json` and its lockfile pin Puppeteer).


## Deploy Pipeline

`make deploy` (named integrator only) runs `scripts/deploy-dashboard.sh`. In order:

1. **Guards.** Abort if `SKIP_PREBUILD=1` is set; then the live-revision ordering check (`push-dashboard.sh` in check-only mode) refuses unless the live revision is HEAD or an ancestor of it.
2. **Source Atlas preflight.** `refresh-dashboard-metrics.sh`, then `build-proof-atlas.py`; the resulting hash is what Layer 4 later expects (see **Proof Atlas**).
3. **Build.** Every `scripts/bundle-*.js` paper bundler, then `npm run build`, whose prebuild regenerates tracked files such as the glossary.
4. **Optional glossary gate.** `check-glossary-publication.py` runs when `PHYSPROOF_GLOSSARY_STRATEGY_SHA256` is set.
5. **Layer 1:** `scripts/validate-dashboard-js.js` (see **JavaScript / HTML Editing Rules**). Check 7 renders `buildSpaHtml` in-process and V8-parses every inline `<script>` the SPA serves.
6. **Layer 1.5:** the narrative-overclaim gate, `narrative-audit.py --gate` (`SKIP_NARRATIVE_GATE=1` bypasses it).
7. **Layer 2:** Worker startup smoke on `PHYSPROOF_SMOKE_PORT` (default 8788). The port must be free: any probe result but connection refused (curl exit 7) fails before wrangler starts. `wrangler dev --config ./wrangler.toml` must then serve the SPA, the `/atlas` shell with its script tag, the `/argon` shell and a non-trivial `/argon.js`; a wrangler that exits mid-test while something still answers fails. One EXIT trap stops wrangler and removes the credential and probe temp files. `SKIP_PREDEPLOY_SMOKE=1` continues past a failure and relies on post-deploy verification.
8. **Credentials** (the four layers above); an authorized Workers API GET checks the credential.
9. **Atlas publication.** The ordering check runs a second time, before the first KV write; then the v2 blobs and finally `atlas:manifest:v2` are written. Any failure blocks the Worker upload, and a `kv-manifest.txt` naming the retired v1 key `atlas:manifest` is refused.
10. **Worker upload.** A third ordering check, then a `PUT` to the Workers scripts API uploads `dist/index.js`. A refusal here comes after step 9, so its message names the Atlas hash already live and asks for a redeploy of the live revision.
11. **Extra Workers.** The same bundle and KV binding go to each Worker named in `PHYSPROOF_EXTRA_WORKERS` (default `physproof-argon`, which serves `physproof-argon.thisness.us`); set it empty to skip. A failure only warns.
12. **Supporting KV data:** CLAUDE.md, changed `.lean` files (incremental via `.last-lean-sync`; `FORCE_FULL_LEAN_SYNC=1` re-sends all, `SKIP_LEAN_SYNC=1` skips them), the declaration index and papers.
13. **Search index.** `build-search-index.py` rebuilds the live index from the deployed sources, sharding it through `POST /api/search-index-shard` once it outgrows one KV value. A failure only warns and leaves the old index live.
14. **Post-deploy verification** (next section), with `push-dashboard.sh` running between Layers 3 and 4.

## Post-Deploy Verification

After the Cloudflare API upload, the deploy script runs five layers against production:

| Layer | Check | Pass criteria |
|-------|-------|---------------|
| **Layer 1** | `curl` HTML structure | `app-shell`, `header`, `content` IDs present (informational only) |
| **Layer 2** | Extract the largest inline `<script>` from the live page, run it through V8 `vm.Script` | No syntax errors |
| **Layer 3** | Puppeteer smoke test against production (`--skip-server`) | Exit 0, no hard failure, one PASS for each core shell check, completion summary |
| **Layer 4** | API probes after the data sync | `/api/state`, `/api/heartbeats`, `/heartbeats.xml`, `/api/atlas/manifest/v2`, `/api/intelligence`, `/api/progress`, `/api/roadmap`, `/api/session-continuity`, `/api/universe-metrics` and the newest `/api/session/<n>` answer 200 with the right shape; the v2 manifest hash equals the preflight hash; `/api/atlas/bin/<hash>` answers 200, `Content-Encoding: gzip`, within the gzip budget; `/argon` and each extra Worker's host are probed, warning only; `check-atlas-publication.py` reads back the manifest, binary and every detail shard and matches them to `.proof-atlas` (exit 3, an unreachable site, gets one retry after 3 s) |
| **Layer 5** | Header freshness, `check-dashboard-freshness.py --tier full` | Every header stat live equals what was shipped and a fresh re-derivation |

Layer 1 warnings are expected during edge propagation. A failed extra Worker or search-index rebuild only warns, and the verdict line names it. A Layer 2 syntax error, any Layer 3–5 failure, a failed data sync or any failed KV write fails the verdict, and the script exits 2. The atlas gzip budget lives in three places that must agree: `GZ_BUDGET` in `build-proof-atlas.py`, `graph-audit.py` and this Layer 4 check; `tests/atlas-budget-agreement.mjs` compares them.

## Proof Atlas (`/atlas`, session 851)

The declaration-level graph. Everything is in `dashboard/src/atlas/` (ES modules; `README.md` there is the architecture and interface map) plus `dashboard/src/api/atlas.js` (Worker routes) and `scripts/build-proof-atlas.py` (data pipeline).

**Data.** `make atlas` (or the deploy step) runs `scripts/build-proof-atlas.py`, which reads the `.ilean` files Lean writes on every build (`.lake/build/lib/lean/PhysProof/**/*.ilean` — each usage carries its enclosing declaration, so declaration→declaration edges come from the compiler, not from a scan), joins them to `.decl-index.json` by `(file, selection line + 1)` (ilean lines are 0-based), and folds in `.signature-registry` (statements), `.axiom-closure-census.json` (per-declaration axiom closure → status/trust), `.sorry-db` (proof kind, sorry status, attempt sessions), `.narratives-db` / in-source `PLAIN` blocks (plain-language glosses), docstrings from source, and git history (birth session per file). It writes `.proof-atlas/` (gitignored): `atlas-<hash>.bin(.gz)`, `manifest.json`, `detail-<hash>-d<k>.json` per continent, `report.json` (join rates, orphan targets, catch-all pressure, SCCs, histograms, coverage), `kv-manifest.txt`. Continents are curated in `scripts/atlas-regions.json`; the fine-grained clusters come from the same `SEMANTIC_PATH_RULES` the Graph view uses (read via `scripts/graph-audit.py`), and every cluster must map to exactly one continent (build + `make graph-audit` enforce it). Binary contract: `dashboard/src/atlas/data/format.js` ↔ `scripts/atlas_format.py`, mirrored and round-trip tested by `node tests/atlas-format-roundtrip.mjs [.proof-atlas]`.

**Freshness (s911).** The atlas requires the paired `.axiom-closure-census.json` and `.axiom-closure-pure.json`: the same Lean source timestamp, consistent counts, and current Lean source. A missing or invalid pair triggers a fresh kernel query, even on an otherwise cached build; a failed query stops the build. The census selects declarations by defining `PhysProof` module, including ones outside the namespace such as `bells_theorem`; it counts generated helpers and the atlas counts source declarations, so totals need not match. The check covers the root `PhysProof.lean` / `PhysProof.ilean` pair, which controls what the census imports, as well as the modules under `PhysProof/`. Production preflight rejects stale or missing `.ilean` files before deploying code; the diagnostic `--allow-stale` option is never used by deployment.

The shared `scripts/refresh-dashboard-metrics.sh` runs before both deployment's atlas construction and state synchronization. It scans source, runs the honesty detectors and classifier in order, refreshes imports, empirical rows, axiom levels, trust weights, references and signature excerpts, and rebuilds the declaration index after its inputs. Internal names excluded by the kernel census retain an explicit uncensused status; that label alone does not imply the source is newer than the census.

The publication hash covers the binary and canonical, region-ordered detail shards, excluding each shard's self-referential hash field. A source-excerpt, docstring, gloss or provenance edit therefore gets a new immutable address even when every binary graph section stays identical. Source `PLAIN` blocks are read from the entire file. The inspector distinguishes estimated file-origin sessions from recorded last-commit dates and subjects.

**Serving.** `esbuild.config.mjs` runs two stages: the atlas client bundles first (iife, minified) and is exposed to the Worker build as the virtual modules `atlas:client` / `atlas:hash`; `dashboard/src/atlas/shell.js` builds the HTML shell and `serve.js` exports it to the Worker. Routes in `dashboard/src/index.js`: `/atlas` (HTML, `max-age=60`, swr 1 h) and `/atlas/atlas.<hash>.js` (immutable); data routes in `dashboard/src/api/atlas.js`. The client reads `/api/atlas/manifest/v2` (KV `atlas:manifest:v2`), then `/api/atlas/bin/<hash>` (`atlas:bin:<hash>`) and `/api/atlas/detail/<hash>/d<k>` (`atlas:detail:<hash>:d<k>`); `format.js` `ROUTES` / `KV_KEYS` is the contract. `scripts/deploy-dashboard.sh` writes them after strict source preflight: hashed blobs with a 180-day TTL, the v2 manifest last. A failed blob upload keeps the previous complete atlas and blocks the Worker upload. The v1 route `/api/atlas/manifest` is retired and answers 404 without reading KV; its frozen keys stay in KV, unread ([ATLAS-COMPRESSION.md](ATLAS-COMPRESSION.md) covers this and the v2 encoding). The atlas bundle loads no CDN script, WASM or blob worker; the page is served with the site-wide CSP (`securityHeaders` in `lib/http.js`; only `/argon` adds `'wasm-unsafe-eval'`).

**Verification.** `node tests/atlas-format-roundtrip.mjs .proof-atlas` (contract), `node tests/atlas-render.mjs [--data DIR] [--require-gl]` (offline headless render: no console errors, points lit, labels placed, inspect panel for a random sample of declarations, band screenshots, and the no-WebGL fallback), `node tests/dashboard-smoke.js` (ATLAS-01..06 section — names deliberately avoid the three tokens Layer 3 greps), `node tests/dashboard-mobile-audit.js --routes /atlas`, `make graph-audit` (`check_atlas_report`), `node tests/atlas-verdict.mjs` (the hover, inspector, legend and GLSL verdicts all read `data/verdict.js`). Performance budget: 60 fps at the full graph on an integrated GPU, ≤ 1 pick readback per frame, payload ≤ 1 MiB gzipped.

**Blueprint pass (s856).** The atlas annotates itself like an engineering drawing: a margin title block, general notes, an always-on legend, a revision table that clicks through to the time-lapse, depth rings, a citable zone grid (`?zone=QFT/4`), lettered callouts (`manifest.callouts`) and a two-channel node encoding (fill = honesty, ring = census/statement health). It adds the **frontier lens** (`?lens=frontier`: not yet proved, but every prerequisite is), the cyanotype **blueprint stage** (`?stage=blueprint`; galaxy is the default), **the Book** (`?book=1`, the Book button or `B`: one chapter per continent) and **guided tours** (`?tour=<id>&stop=<n>`). Every manifest field these read is optional, and the client hides a feature whose field is absent. `NAMED_PATHWAYS` is parsed out of `client-app.js` at build time; `make graph-audit` errors if the manifest's pathway list drifts from it. **Boot preloads**: the Worker adds script, manifest and bin preloads to `/atlas` at request time (`atlasHtmlWithBin` in `serve.js`, from a 60 s memoised KV read). Curated `data-gloss` terms open in the shared glossary reader (`/glossary-tooltips.js`); `TERMS` in `atlas/ui/gloss.js` lists them, and the build fails on one with no shared definition. Module-level detail is in `dashboard/src/atlas/README.md`.

**Empirical layer (s888).** The atlas's third channel: how each statement touches experiment. `scripts/build-proof-atlas.py` stage 7b joins benchmark rows, empirical-slack claims, `_matches_derived` theorems, proved negations and kernel axiom coverage to declarations, and writes four optional PATL node sections (`EMPR/EMPQ/EMPP/EMPX`) plus `manifest.validation`; without both the client turns the layer off (`atlas.hasEmpirical`). Honesty rules: no verdict colour without the exact fact behind it; the project's own miss (red) needs a proved negation corroborating the YAML `pass:false`; unscored claims earn no mark; planted mutants are rejected errors, not own misses; `report.json` carries `yamlDrift`, `unjoinedRows`, `unjoinedClaims` and `axiomCoverage`. Gates: `tests/atlas-format-roundtrip.mjs` (the `--empirical` fixture), `tests/atlas-render.mjs` (present/absent twins), `graph-audit.py` (join rates, staleness, drift). The surfaces it draws are listed in `dashboard/src/atlas/README.md`.

**Design.** Radius = longest dependency path above the bedrock (equal-area rings), angle = continent (share ∝ √count), Mathlib core = top-K "bedrock stars" + namespace plates. Glyph shape always encodes status as well as colour (`ui/legend.js` is the table). The guide card is band-aware and PLG-voiced; the "names" toggle swaps Lean jargon for plain words. The atlas links to the Graph view via `/#node:<basename>` and to the source viewer via `PPLeanRefs.open` / `/?file=…#L…`.

## Live Feed Emit Protocol

The live feed at `physproof.thisness.us/live` shows real-time session activity. **Emit when you have something to say** — no quotas, no filler. Infrastructure events are filtered by default.

**Command:** `./scripts/emit.sh <type> <target> "<message>"`

**Good event messages:** Show the reasoning that would be invisible if you only showed results. Show where you were wrong. Show what you learned. Show the question that changed your approach.
**Bad event messages:** Generic ("Launching 10 agents"), dry status ("Build clean"), no insight ("proved theorem_name"), quota-filling decoration.

### Primary event types — session 310 protocol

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

`META/emission-audit-2026-06-04.md` found the feed mostly decoration and
watchdog noise, with nothing prompting cognition during work. Since session 614:

- **`surprise`** ("expected X, got Y") and **`deadend`** (an approach abandoned,
  and why) capture cognition that was otherwise invisible. Emit them.
- **Aliases:** `emit.sh hard <target> "<why>"` → `stuck`; `emit.sh aha <target>
  "<msg>"` → `discovery`; `emit.sh think "<msg>"` → `insight`.
- **Richness feedback:** `emit.sh` pipes every activity event through
  `emission-schema.py`, which prints a hint to stderr when a message is thin.
  The event still sends.
- **Live nudge:** `.claude/hooks/cognitive-nudge.sh` (PostToolUse on `*.lean`,
  opt-in through `.claude/settings.local.json`, see docs/SESSION-PROTOCOL.md)
  injects one line when a proof file changes and the feed has been quiet for
  over 12 minutes. Tune with `PHYSPROOF_NUDGE_SILENCE_MIN` /
  `PHYSPROOF_NUDGE_RATE_MIN`; disable with `PHYSPROOF_COGNITIVE_NUDGE=0`.
- **`figure`** carries decorative and auto-celebration SVG, so `insight` stays
  textual reasoning and does not inflate the cognitive count.
- **Cognition lens:** `/live` defaults to `[Cognition]`; `[All]` and `[Build]`
  show the rest. `proved` events show difficulty and prior-attempt chips.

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
attempts, downstream sorrys unblocked) and auto-emit a celebration SVG via
`generate-celebration-svg.py`. When a proved sorry unblocks 3+ downstream,
a `discovery` event with the cascade is emitted too.

### Deprecated types (accepted, not recommended)

Still accepted for backward compatibility, but `emission-schema.py` prints
a one-per-process warning when fired. Migration targets in parentheses.

| Type | Use instead |
|------|-------------|
| `wrong` | `calibration` |
| `question` | `connection` |
| `translation` | `connection` |
| `difficulty_revision` | `calibration` |
| `axiom_alarm` | `stuck` (or `discovery`) |
| `struggle` | `stuck` (with named blocker) |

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

Daemons send these on a timer. They appear in `activity.log` but do NOT
count toward the `cognitive_ratio` denominator.

| Type | Source |
|------|--------|
| `context` | `emit.sh --context` every 60 s |
| `limits` | `emit.sh --limits` every 60 s |
| `vitals` | `emit.sh --vitals` every 60 s |
| `sysmetrics` | `emit-sysmetrics.py` every 5–30 s |
| `inverter` | `push-inverter.sh --loop 60` |
| `lakebuild` | `lake-build.sh` progress |

**Pipeline events (`pipeline_step`):** emitted automatically by the lifecycle scripts (`start-session.sh`, `end-session.sh`, `session-loop.sh`) at major stages, as proof of life between proof-work events. Depth is always 1 (infrastructure).

**Auto-emitted thinking events:** `auto-emit-thinking.py` runs at session end and generates thinking events (pivot, stuck, calibration, discovery) from observable signals. These carry target prefix `retro:` so `emission-compliance.py` and `emission-analytics.py` can distinguish live cognition from end-of-session backfill. Retro events count toward the live feed but NOT toward manual-emission compliance. Message also carries the legacy `[auto]` tag.

**Depth parameter** (optional 4th arg to emit.sh): `1` = general audience, `2` = math-literate, `3` = Lean/Mathlib-specific. **The default is per event type (s890): `explain` defaults to `1`, every other type to `2`.** The explicit 4th arg still wins in every case. The renderer's `d = 1` in `ppExplainLevel()` (`client-app.js`) is only an out-of-range fallback; `emit.sh` always sends a depth.
Example: `./scripts/emit.sh explain "born_rule" "Probability = |amplitude|². Gleason's theorem: it's the ONLY consistent assignment."` (depth 1 comes from the type).

**SVG Diagrams in Events:**

Inline SVG renders directly in event cards on the live feed. Use for physics explainers, proof celebrations, abstract art, session scoreboards, and dependency visualizations.

Format: `viewBox="0 0 900 70"` (wide, short). Text 7-8px. Line spacing 14px. `emit.sh` truncates text-only messages to 600 characters and targets to 120, and warns on stderr with the total and dropped length when it cuts either (the stored text is what it was before the warning existed; lengths are in the shell's locale units: characters under UTF-8, bytes under `LC_ALL=C`). It passes SVG payloads, and `sysmetrics`/`vitals` messages, through whole. The Worker (`msgLimit` in `api/routes.js`) keeps 4000 characters of a message containing `<svg` and 2000 of any other, and `session-continuity.js` mirrors those limits. `formatEventMessage()` in `client-app.js` detects `<svg` (`msg.indexOf('<svg')`) and renders it inline with sanitization.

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
- Emit as soon as an agent completes; each proved sorry gets its own `proved` event with its key insight.
- Assigned workers use `scripts/emit.sh` with their assigned session and investigation; the emitter routes activity archives to the canonical checkout. Worker worktrees do not need publication credentials, and emitting activity does not authorize publication or global lifecycle commands.
- **Thinking events** (`THINKING_TYPES` in `scripts/emission-compliance.py`) and **audience events** (`explain`, and `stuck` with a named blocker) make the feed show reasoning rather than status. Emit them when genuine; one real `calibration` is worth ten decorative SVGs.
- Leave the automatic events alone: `make end` emits `session_end`, and `lake-build.sh` emits build events.
- **Compliance monitoring.** `emission-compliance.py` scores emission at session end: **volume** 45 pts (full credit at 15 events), **thinking** events 25 pts (up to 6), **type diversity** 10 pts, **message richness** 10 pts (events over 120 characters carrying the reasoning) and a figure/SVG 10 pts. Watchdog, auto and decoration events do not count as cognition. Check with `make compliance`; the session briefing shows last session's score and gaps.

## API Endpoints

Key endpoints. Most live in `handleApiRequest` in `dashboard/src/api/routes.js`; `/api/openai-math` and `/api/unified-validation` are answered in `dashboard/src/index.js`, and `/api/atlas/*` in `dashboard/src/api/atlas.js` (paths from `ROUTES` in `atlas/data/format.js`). Read those three files for the complete list, including the `startsWith` families (`/api/session/`, `/api/report/`, `/api/diagram/`, `/api/atlas/`).

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/state` | GET | Project state (sorry-db, audit, metrics); `?include=` adds sessions, events and sysmetrics, and `?lite=1` omits the sync-cadence blobs for polls. Host and home telemetry is private, see **Private telemetry** below |
| `/api/sysmetrics` | GET | The sysmetrics ring: full with a valid `X-Sync-Key`, coarse under `PUBLIC_TELEMETRY=coarse`, otherwise 401 |
| `/api/briefing` | GET | The synced session briefing; 401 without a valid `X-Sync-Key` (`/api/briefing-meta` stays public) |
| `/api/sync` | POST | Push state from `push-dashboard.sh` (request body capped at 24 MiB) |
| `/api/event` | POST | Live feed event from `emit.sh` |
| `/api/events` | GET | Recent live feed events |
| `/api/references` | GET | Parsed references from `.references-db` |
| `/api/narratives` | GET | Node narratives |
| `/api/sessions` | GET | Session journal list |
| `/api/session` | POST | Push session journal |
| `/api/session/<n>` | GET | One session journal (`DELETE` is auth-gated) |
| `/api/history` | GET | Sorry count history over time |
| `/api/file` | GET | Lean source file content (accepts the root `PhysProof.lean`) |
| `/api/decl-index` | GET | Declaration index — name → file:line, outlines, axiom levels, detector marks, import graph, provenance (lazy) |
| `/api/search?q=` | GET | Full-text search: the sharded index named by `search-index-meta` (`search-index-part-*`), else the single key `search-index` |
| `/api/search-index-shard` | POST | One shard of a sharded search-index upload (`build-search-index.py`) |
| `/api/doc?name=` | GET | One allowlisted reference doc (for example `DASHBOARD-GUIDE`), as synced |
| `/api/atlas/manifest/v2` | GET | Current Proof Atlas manifest (payload hash, counts, enums, continents, shard URLs, sources); `{"published":false}` (200) when none has been synced |
| `/api/atlas/manifest` | GET | Retired v1 route: 404, no KV read (see [ATLAS-COMPRESSION.md](ATLAS-COMPRESSION.md)) |
| `/api/atlas/bin/<hash>` | GET | Proof Atlas binary payload (`PATL` container, see `dashboard/src/atlas/data/format.js`); stored pre-gzipped in KV and served with `Content-Encoding: gzip`, immutable |
| `/api/atlas/detail/<hash>/d<k>` | GET | Per-continent detail shard (statements, docstrings, closures, module PLAIN glosses), immutable |
| `/api/progress` | GET | Progress observatory report (KV `progress-observatory`); 503 when none in a supported format |
| `/api/roadmap` | GET | `ROADMAP.md` as synced (`source: "sync"`, KV `roadmap`) or, before any sync, as bundled at build time (`source: "bundled"`); 503 when neither exists |
| `/api/paper` | GET | Generated mathematical paper HTML |
| `/api/intelligence` | GET | Honesty, rigor, proof-kind, axiom stratification, file confidence, and experiment benchmark payload |
| `/api/session-continuity` | GET | Session continuity capsules, investigations, and decision status records |
| `/api/openai-math` | GET | OpenAI math sidequest 372-family audit and verification receipts |
| `/api/heartbeats` | GET / POST | Heartbeat reflection entries (`heartbeats.json` via `sync-heartbeats.sh`; POST capped at 16 MiB) |
| `/api/claude-nature` | GET / POST | `Claude.Nature.md` pointer-stub (`sync-nature.sh`) |
| `/api/analytics` | GET | Cloudflare traffic analytics proxy for the Analytics view (`days=7\|30\|90`, `bots=0\|1`, `view=reach\|experience\|service`; any other value is 400); results reused for 5 minutes and failed upstream answers for 1 minute; cache misses limited to 10 a minute per client address (429); 503 without the analytics secrets |
| `/feed.xml` | GET | RSS feed of recent events |

All write endpoints require the `X-Sync-Key` header (500 when the Worker has neither `SYNC_KEYS` nor `SYNC_KEY`). Each key in `SYNC_KEYS` carries scopes naming the routes it may write (403 otherwise), a `metrics` key may post gauge events only, `force: true` on `/api/sync` needs the `sync:force` scope, and every accepted write logs its key id; the format is in `dashboard/README.md`. Failed keys are limited per client address before any key is compared: after 30 failures in a minute, every write from that address gets 429 until the oldest is a minute old. Wrong keys sent to the private read routes (`/api/state`, `/api/sysmetrics`, `/api/briefing`) count against the same limit, and a limited address reads as anonymous. All but `POST /api/universe-metrics` count against `checkRateLimit`: 120 requests a minute per endpoint and isolate, a brake rather than a global quota (429). A body over its route's cap gets 413 `{"error":"Request too large"}` (the search-index routes give a text reason).

**Private telemetry.** The build host's gauges (`sysmetrics`), the agent's usage gauges (`contextUsage`, `usageLimits`) and the Home Assistant readings (`inverter`) are served in full only to a request whose `X-Sync-Key` holds the `telemetry:read` scope (the legacy `SYNC_KEY` and `*` keys do; a `metrics` key does not); such a response is `Cache-Control: private, no-cache` and has its own ETag. Anonymous readers get `null` for all four unless the Worker variable `PUBLIC_TELEMETRY` is `coarse`, which publishes build-progress sysmetrics only (CPU and memory percentages, Lean and lake modules, build counters; no temperature, power, process ids or host identity; `COARSE_SYSMETRICS_FIELDS` in `dashboard/src/api/telemetry.js`). Usage gauges and home sensors are never public. The Worker drops `kernel`, `uptime`, `os` and process ids from every stored sysmetrics sample, and `emit-sysmetrics.py` no longer sends them.

**Untrusted content headers.** `/api/paper` (LLM-generated HTML from KV) is served with `paperSecurityHeaders` (`dashboard/src/lib/http.js`): `default-src 'none'`, scripts only from the site and the pinned KaTeX path, `connect-src 'none'` and `sandbox allow-scripts allow-popups allow-popups-to-escape-sandbox`, so its scripts run in an opaque origin. `/api/diagram/*` SVGs get `default-src 'none'; style-src 'unsafe-inline'; img-src data:; font-src data:; sandbox`. The site CSP allows jsDelivr only for `katex@0.16.21`, `mathjax@3.2.2`, `dompurify@3.2.4` and `d3@7.9.0`; adding a CDN package means adding its path there. The SPA never inserts paper HTML unsanitized (no DOMPurify, no paper, a link to the sandboxed page instead), and its DOMPurify-less SVG fallback (`ppSanitizeSvgFallback`, mirrored in `argon/app.js`) parses the SVG and walks the DOM.

**Revalidation.** `/api/state` (lite and full), `/api/heartbeats`, `/api/lessons`, `/api/references`, `/api/narratives`, `/api/decl-index` and the Atlas manifest answer 304 to a matching `If-None-Match`: weak (Cloudflare adds `W/` when it compresses), listed or `*` (`etagMatches`). The `/api/state` tag covers `last-sync`, `last-activity` (each written after the data it versions) and the telemetry text, so a 304 never hides newer telemetry; for 5 minutes after the newer stamp it carries a settling mark, so a body read mid-propagation cannot outlive that window. The SPA fetches heartbeats with `cache: 'no-cache'`.

## JavaScript / HTML Editing Rules

- Use AST-safe editing (the Edit tool, structural replacement) or write to separate files for HTML/JS template literals; regex-based string replacement routinely breaks the build.
- **Where the hazards live.** The client JS ships as template-literal text: `CLIENT_APP_JS` in `html/client-app.js`, and `HTML_HEAD` / `HTML_BODY` in `html/shell.js`, which also carry inline scripts. These three are ordinary (cooked) templates. Most other modules that export `*_JS` or `*_CSS` wrap theirs in `String.raw`, so backslashes pass through unchanged; use `String.raw` for new ones. `node scripts/validate-dashboard-js.js` enforces the rules below; its check numbers are given in brackets. Checks 1-3 and 8 scan `HTML_BODY` and `CLIENT_APP_JS` only; `HTML_HEAD`'s inline script gets just the Check 7 parse, so apply the rules there by hand.
- **Backslashes (cooked templates only):** double every backslash meant for the served code: `'\\u2713'`, `/\\s+/`, `'\\n'`. The template cooks one level, so `\s` arrives as `s` and `\b` as a backspace [Check 3], and `\n` arrives as a raw line break inside a string, which breaks the script (the LF rule in `DIRECTIVES.md`).
- **Apostrophes:** use double quotes, `"Sorry'd"`, or `\\u0027`. A single-backslash `\u0027` cooks to a bare `'` and ends a single-quoted string [Check 2]; `&#39;` renders as literal text.
- **Backticks and `${`:** an unescaped backtick anywhere in a template, comments included, ends it. Escape it as `` \` `` or leave it out [Check 8 for the client templates, Check 9 for every exported `*_JS` / `*_CSS`]. Use `${` only for deliberate interpolation (such as `${CLIENT_APP_JS}` in `shell.js`); write a literal one as `\${`.
- **Comment separators:** a `//` comment runs to the end of its line, so never join code onto a separator line: `// ===function foo()` comments out the function [Check 1]. Separator lines on their own are fine.
- **Structure:** braces and brackets must balance [Checks 4 and 5], `minify` stays `true` in `esbuild.config.mjs` [Check 6], and every inline `<script>` of the rendered SPA must parse in V8 [Check 7].
- **Puppeteer:** All launches MUST include `--use-gl=swiftshader` (Chrome 131+ Vulkan/EGL crash).
- **CSS precision:** When user specifies exact CSS properties, apply precisely and show computed CSS.
- Run `node tests/dashboard-smoke.js` before and after every edit.
- For glossary editing, coverage gates (`make glossary-coverage`, `make glossary-semantic`), and inline tooltip contracts, see **Shared glossary, coverage contract, and surface receipts** below.

## Known Failure Modes & Incident History

| Session | Root Cause | Symptom | Fix | Guard Added |
|---------|-----------|---------|-----|-------------|
| 151 | `\u0027` in single-quoted strings | esbuild converts to `'`, breaking string | Use double quotes | Check 2 in `validate-dashboard-js.js` |
| 152 | `// ===` separator + function | Function commented out (recorded cause: esbuild stripped the newline; that does not reproduce with esbuild 0.25.12 and today's inlining) | Never join code onto a comment line | Check 1 in `validate-dashboard-js.js` (flags `// ===function` on one line) |
| 163 | Evidence entries placed after `],` (outside array) | JS syntax error, blank page | Fix array structure | Check 5 (bracket balance) in `validate-dashboard-js.js` |
| 163 | `minify: false` in esbuild.config.mjs | Build output format broken, blank page | Revert to `minify: true` | Check 6 in `validate-dashboard-js.js` |
| 163 | `wrangler deploy` from `dashboard/` | Papers/ autodiscovered as static assets, SPA overridden | Use `make deploy` (Cloudflare API) | The root `wrangler.jsonc` was deleted; `npm run dev` and the deploy script's pre-deploy smoke pass `--config ./wrangler.toml` (bb727d445), and `dashboard/package.json` has no `deploy` script. `tests/dashboard-smoke.js` passes it too; a hand-run `npx wrangler deploy` is unguarded. |
| 469, 584 | Stray backtick pair in a plain-template module (`animations.js`, then a CSS comment in `responsive.js`) | Module threw at import, or the stylesheet evaluated to `0` and blanked, with the build green | Remove or escape the backticks; style modules now use `String.raw` | Check 9 in `validate-dashboard-js.js` |

**Recovery procedure (Session 163):**
1. Revert the dashboard source to the last known-good commit: `git checkout <commit> -- dashboard/src/`
2. Ensure `minify: true` in `esbuild.config.mjs`
3. Rebuild: `cd dashboard && npm run build` (the prebuild regenerates tracked files such as `html/glossary.js`; review them before committing)
4. Hand the fix to the named integrator, who deploys with `make deploy` (Cloudflare API, NOT wrangler)
5. Verify: `curl -s https://physproof.thisness.us/ | grep '<title>'`
6. Reapply changes ONE AT A TIME with a local smoke test between each, handing each verified change to the integrator

**Syntax validation:** Use `vm.Script` for JS syntax checking. `new Function(js)` evaluates `var x = {}` in Function body context where `{` starts a block statement, producing spurious failures.

## SVG & Visual Assets

Preserve every hand-crafted SVG file; check whether the file was manually created before writing an auto-generated SVG over it. Verify visibility (opacity, z-index, contrast) in the first pass.

## Telemetry Pipeline

The live feed receives two classes of data: **activity events** (session work, emitted by attributed agents) and **metrics** (system telemetry, emitted automatically by daemons).

### Host observatory

`html/surface-refresh.js` renders the full-width telemetry surface above the
Live research frames. Four instruments show observed Lean build activity, CPU
utilization, available RAM, and drive read/write throughput. Build details use
reported target, current module, process count, elapsed time and completed/total
jobs where available; missing progress stays unavailable rather than becoming a
percentage. A running compiler is activity evidence, not a completed build
receipt or evidence of a particular agent's activity.

The server retains the latest **60 observations**, not a fixed duration. Charts
use sample timestamps, disclose the actual start/end window and count, and leave
missing samples and gaps visible. A single observation is labelled as such.
**Details & history** expands CPU, available RAM, Lean process memory, drive I/O,
optional filesystem free-space and CPU package power histories, plus recorded
processes and build evidence. Samples older than 60 seconds are stale; after
five minutes current activity is unavailable, while the last observation remains
historical. Responsive layouts compress secondary notes and charts to preserve
space for the research frames.

Drive throughput is host-wide; capacity belongs to the filesystem containing
the project. Updated `emit-sysmetrics.py` collectors optionally report
`disk_used_gb`, `disk_free_gb` and `disk_total_gb`. Capacity and its trend appear
only after that collector is adopted and supplies observations; older or failed
collectors show **capacity not reported**. A dashboard deployment alone does not
restart the collector or establish a capacity history.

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
| `emit.sh` | Unified CLI for activity events and the subcommands below | All emission |
| `emit-sysmetrics.py` | System metrics daemon: CPU, memory, disk I/O, optional project-filesystem capacity, RAPL energy, Lean/lake processes, agents | Background (30s interval from `start-daemons.sh`) |
| `push-inverter.sh` | Inverter telemetry polling | Background (60s interval from `start-daemons.sh`) |
| `start-daemons.sh` | Reuse healthy daemons; verify identity, startup and termination | `make session`, metrics and recovery callers |
| `session-vitals.py` | Session metrics: proofs, agents, sorry trajectory, build status, token efficiency | Called by `emit.sh --stats` |
| `usage-stats.sh` | Claude API usage query (Claude Code OAuth login; no browser cookie) | Called by `emit.sh --stats` |

The vitals build status reads the canonical build wrapper's exit sidecar and
verified full-build stamp. A newer failed attempt reports `broken`; incomplete
evidence, missing inputs or changes after verification report `unknown`; old
trace files and legacy `.build-status` text certify nothing. A targeted build
cannot renew whole-library verification, and build age is the full-build
stamp's age. It is an mtime check: it cannot see deleted sources or a failed
run logged elsewhere via `LAKE_BUILD_LOG`.

### emit.sh Subcommands

| Subcommand | Purpose |
|-----------|---------|
| `--stats` | Orchestrate: context + limits + vitals in one call |
| `--context [used total]` | Context window (auto-detect from JSONL if no args) |
| `--limits 5h_u 5h_t 5h_r 7d_u 7d_t 7d_r` | Usage limit gauges |
| `--vitals` | Session-level metrics from session-vitals.py |
| `--health` | Validate .env + dashboard connectivity |
| `--flush` | Replay events from `.emit-queue` |

### Event Queue

Failed emissions are queued to `.emit-queue` (one JSON payload per line).
Successful activity emissions attempt a bounded automatic replay, which need not
empty the queue. Use `emit.sh --flush` to request replay explicitly; normal and
super closeout do not separately invoke that command.

### Metrics Event Types

Tagged `channel: "metrics"` (proof work is `channel: "activity"`): `context`,
`limits`, `vitals`, `sysmetrics` and `inverter` reach the gauges and
`activity.log` but never the feed or the event archive. `lakebuild`, also in
the **Continuous telemetry** table, is on the `lifecycle` channel: it is
archived and shown under the feed's [Build] lens.

### Daemon Lifecycle

The canonical checkout manages daemon identity and health through
`.daemon-registry.json`, heartbeat observations and PID receipts. Lifecycle
launchers reject worker-role or linked-checkout execution; daemon controls verify
the exact script path for their checkout. These are cooperative checks, not a
universal ownership fence.

- **Start**: `make session` runs `start-daemons.sh` after the startup script
  (sysmetrics every 30 s, the inverter every 60 s).
  The launcher holds a shared lock, reuses healthy matching processes, and
  verifies termination before replacing a stalled process or removing a duplicate.
- **Stop**: `end-session.sh` and `superend-session.sh` use the shared
  `sysmetrics_stop` helper. It snapshots `.sysmetrics.pid`, `.inverter.pid` and
  `.push-inverter.pid` under the launcher's lock, checks exact script and checkout
  identity before signalling, and confirms exit before removing unchanged receipts.
  Failed or replaced receipts remain for review. There is no global `pkill` fallback.
- **Manual**: `make monitor` (foreground) or `make emit` (one-shot) or `make emit STREAM=1`.

The startup script's ready banner precedes daemon startup. A complete
`make session` result and observed daemon health are the readiness evidence.

### Security

- `emit.sh`, `push-dashboard.sh`, `push-reports.sh`, `push-annotations.sh` and `push-diagrams.sh` pass the sync key on stdin (`-H @-`), out of `ps aux`; `tests/push-sync-key-stdin.py` fails on a new argv key under `scripts/` (two known holdouts are listed in it)
- `usage-stats.sh` passes the OAuth Bearer token via stdin (`-H @-`); the claude.ai session-cookie source was removed (SEC-4)
- Scripts read only the `.env` keys they use through `scripts/_dotenv.sh`, which parses the file without executing or exporting it; `deploy-dashboard.sh` also strips the project's secret variables from `npm run build` and `wrangler dev`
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
It generates the browser glossary, the command-palette index and
`docs/generated/dashboard-glossary.md` from that one source; layout lives in
`glossary-template.html`, `glossary-runtime.js` and
`styles/glossary-refresh.css`. Each entry has a nonempty definition, a stable
ID, precise `match_terms` for reader popups and separate broad search aliases.
Reviewed entries cite sources, a source revision and analogy limits, with
editorial review dated separately. Legacy scientific entries without a
source-verification record stay visibly pending; changing their presentation
does not certify their claims.

### Glossary coverage contract (s936)

`dashboard/src/data/glossary-coverage.json` maps every current paper/essay,
Lean source directory and top-level manual to required concept IDs and an
explicit scope. Add the entry and its mapping together when introducing
reader-facing jargon. The module inventory finds new source files; it does not
claim every declaration has been semantically audited.

- `make glossary-coverage` validates the schema, duplicate IDs, definition
  markup, internal links, source paths, automatic matching collisions,
  generated IDs and required concepts. New papers and source domains fail the
  gate until their concepts are mapped; new modules in known domains and new
  manuals enter an advisory queue. Entries pending source verification stay a
  separate advisory inventory that dated editorial review does not clear.
- `make glossary-semantic` compares full visible link labels with glossary IDs,
  titles and precise match terms, catching known terms linked to the wrong
  entry. Unrecognized descriptive labels still need editorial review.
- `python3 scripts/check-glossary-coverage.py --corpus --output REPORT.json`
  adds a lexical inventory across papers, essays, manuals, journals,
  heartbeats and Nature prose, with source hashes and term occurrences. It
  reads historical records without modifying them, and measures mentions, not
  whether every scientifically relevant idea is covered.

The guard stays in `INTEGRITY_CHECKS`; its stable JSON/summary keys feed the
session-end report and `regime-detect.py`. Regression fixtures:
`python3 scripts/check-glossary-coverage.py --self-test` and
`python3 scripts/check-glossary-semantic.py --self-test`.

### Definitions beside the text (2026-10-10)

The SPA, standalone papers, essays, proof stories, explorers, the glossary
reader, the Proof Atlas and HTML returned by `/api/paper` load one glossary
client from `/glossary-tooltips.js` (`src/lib/glossary-tooltips.js`). It
matches explicit `match_terms` on whole-word boundaries and prefers the longest
phrase; search-only `aliases` never trigger popups. Author exact phrases and
acronyms, and give ambiguous words an empty `match_terms` list so they need an
explicit glossary link. Duplicate automatic phrases, in prose or code
vocabulary, fail the coverage gate.
All-uppercase acronyms and names match case-sensitively. Optional `code_terms`
hold ambiguous Lean words such as `sorry` and `intro`: they match
case-sensitively, and only when they fill an entire inline-code label. Use precise phrases such as “sorry
placeholder” in prose.

Hover or keyboard focus opens the full definition and its scope notes. A tap
pins it; Escape, the close button or an outside tap dismisses it. The
full-entry link opens the dashboard glossary reader, or the standalone entry
on a paper. On touch, an annotated link previews first and follows on a
second tap.

A term is linked only at its first occurrence in each reading scope: an
`article` (journal, heartbeat card, glossary entry), an `aside` or named
`section`, a `details` or dialog, the activity log, or else `main`; repeats stay
plain text. A link inside a hidden part of its scope, such as a closed panel,
serves only that part, so the visible text keeps a link of its own. "First"
means first annotated: a row prepended above a linked one stays plain. A
bounded mutation observer handles later journal, heartbeat, activity and modal
renders without rewriting their source files, and hands a removed link to the
next repeat. Exact inline-code vocabulary can receive a definition; code
blocks, mathematics, editable text and controls (buttons, links, form fields,
widget roles such as `option` or `checkbox`, and anything with a non-negative
`tabindex`) never get term buttons. Explicit Atlas glossary controls keep
their intended entry. `data-glossary-skip` opts a subtree out. Printed exports
and external Markdown/PDF viewers cannot run this behavior.

The generated `popup_definition` keeps every non-analogy definition paragraph
and scope note; the shorter `definition` field is a search excerpt only.
The endpoint revalidates its content-derived ETag, so a deploy never leaves an
older dictionary cached.
Regressions: `tests/glossary-generation.mjs` and `tests/glossary-tooltips.mjs`;
`tests/glossary-tooltips-pages.mjs` exercises the built Worker and accepts
`--url https://physproof.thisness.us` for a live readback. Run
`make glossary-test` after the dashboard build; the public-checkout verifier
runs the same suite before its dashboard smoke check.

The It from Bit dialog derives its build claim from a source-hash receipt in
`META/dashboard-surface-review-2026-10-08/detector-build.json`. The bundler runs
`build-surface-receipt.mjs`; changed inputs remove the verified claim until a
new successful scoped build is recorded. Host freshness uses collector UTC
sample time. Explicit agent phase reports expire, and observed host activity
is separate from attributed agent liveness.

### Reader freshness and navigation

Progress latest and Roadmap appear once in the shared masthead; host telemetry
spans the Live view above its research frames. The separate Live progress row,
Pulse banner and default session-controls toolbar are removed; account usage
limits are omitted. Freshness coverage exercises the shared header and Live
view, including working Progress/Roadmap anchors and the absence of duplicate
summaries.
Heartbeat state is initialized on cold load and hydrated into the research journal; concurrent readers share a request,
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

The masthead Progress summary combines the latest recorded Pulse with the
latest authored session capsule, preferring a newer capsule over an older event.
Every account from that session, its recorded time and the report's generation
time remain available in the progress report, rebuilt on each publish from
immutable continuity records. A new event or session account does not renew
the separately curated proof review in
`data/progress-evidence.json`; stale review and receipt warnings stay visible.
The freshness verifier's inputs include the capsule sources and their
evidence paths.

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

### The Heritable Whole

Its header promotion, disabled since October 10, was removed on 2026-10-31;
the `/papers` catalogue, command palette, reading guide and standalone route
never depended on it. The Worker imports `Papers/heritable-whole/index.html`
directly; `build.py` in that directory regenerates it from the manuscript on
every dashboard build and fails the build if its inputs or dependency are
missing. The Worker also serves
`paper.md`, `paper.pdf`, `plain-language.md`, `bibliography.json` and
`claim-audit.json` under `/heritable-whole/`.

### Honest Ledger reader contract (2026-10-09)

Six ledger pages (Unified validation, the math sidequest, open sorrys,
falsifiers, count history and the axiom simulator) share a navigation strip.
The falsifier and history views live in `html/honest-ledger.js`, styled by
`styles/honest-ledger.js`; the sorry wall and axiom simulator stay in
`html/client-app.js`.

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
interval text takes its row count, threshold and limiting records from the
loaded certificate. The math sidequest keeps source inspection and dated
local receipts separate.

`tests/honest-ledger-browser.cjs` checks these six pages, responsive geometry,
missing records, history gaps, incomplete axiom lists, filters and the companion
essay. Run it against a local Worker with representative state/intelligence
fixtures; it deliberately mutates only its isolated browser's in-memory fixtures.
Never run those mutation checks against a user's browser tab.

### Astra Nature companion

`GPT-6-Astra.Nature.md` is the authored source for `/astra-nature`.
`scripts/build-astra-nature.mjs` produces the imported text module during builds.
Claude.Nature retains its authorship and dated historical perspective; the
companion does not replace that record. Generated CLAUDE.md state is a dated
lifecycle snapshot, distinct from an exact-commit verification receipt.
