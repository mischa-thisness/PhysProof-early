# Domain Pitfalls

**Domain:** Interactive data-driven page in a Cloudflare Worker (PhysProof /paradigm)
**Researched:** 2026-04-03
**Overall confidence:** HIGH (grounded in measured codebase data + verified CF limits)

## Critical Pitfalls

Mistakes that cause outright failures, broken deployments, or major rewrites.

### Pitfall 1: Worker Bundle Exceeds Compressed Size Limit

**What goes wrong:** Adding the /paradigm view (HTML template, CSS, client-side JS, possibly new bundled data) pushes the esbuild output past the Cloudflare Worker compressed size limit. Deployment silently fails or returns `script_too_large`.

**Why it happens:** The current bundle is already substantial:
- `dist/index.js`: 1,195,630 bytes (1.14 MB uncompressed)
- Gzipped: 498,326 bytes (487 KB compressed)
- Three embedded woff2 fonts: ~94 KB total (binary, incompressible)
- `bundled-data.js`: 371 lines of fallback datasets embedded in the bundle
- `shell.js`: 10,063 lines of HTML template + client-side JS

The Cloudflare limits are:
- **Free plan**: 3 MB compressed
- **Paid plan**: 10 MB compressed
- **Uncompressed**: 64 MB (both plans)

At 487 KB compressed we have headroom under the 3 MB free limit, but the growth trajectory matters. Each new view adds ~200-400 KB uncompressed (HTML template + CSS + JS), which compresses to ~60-120 KB. The paradigm page with its trust hierarchy visualization, interactive drill-downs, narrative sections, and 4 data panels is likely to be the largest single view yet.

**Consequences:** Failed `make deploy`. Dashboard broken until the size is reduced. May require emergency refactoring under time pressure.

**Warning signs:**
- `dist/index.js` crosses 2 MB uncompressed
- gzip output crosses 700 KB
- Adding a new bundled dataset (e.g., embedding the full contagion graph as a fallback)

**Prevention:**
- Monitor bundle size after every build: `gzip -c dist/index.js | wc -c`
- Add a CI/build check that fails if compressed output exceeds 1.5 MB (50% of free limit, leaving room for future views)
- Never embed large datasets in the bundle. Use KV for all data; bundled-data.js should contain only minimal fallback stubs
- Consider tree-shaking CSS: each view's CSS module is imported even for pages that do not use it (all 9 CSS modules are imported into shell.js)
- If size becomes critical, fonts can be served from CDN instead of being embedded

**Phase mapping:** Address in Phase 1 (infrastructure). Add size-check script to esbuild pipeline before any new content is added.

**Confidence:** HIGH. Measurements taken from the actual codebase. CF limits verified from official docs.

---

### Pitfall 2: shell.js Monolith Becomes Uneditable

**What goes wrong:** All client-side JavaScript lives inside `shell.js` as a 10,063-line template literal. The paradigm page will add ~2,000-4,000 lines of interactive logic (drill-downs, data fetching, rendering trust hierarchy, axiom health graphs, validation panels). The file becomes 12,000-14,000 lines of string-embedded JS with zero IDE support, no syntax highlighting, no linting, and catastrophic debugging experience.

**Why it happens:** The Worker architecture serves HTML inline -- there is no separate .html or .js file that the browser loads. Everything is a JS string returned by the Worker's `fetch` handler. The project already uses esbuild to bundle multiple source modules, but the client-side JS (the part that runs in the browser) is entirely inside the HTML template literal in `shell.js`.

**Consequences:**
- A single misplaced backtick or `${` inside the template literal breaks the entire dashboard (all views, not just /paradigm)
- No TypeScript/ESLint support inside template literals -- bugs are caught only at runtime
- ~80 event listeners are registered with only ~5 removals (measured), indicating memory leak risk that grows with each view
- 103 uses of `innerHTML` (measured) -- each is a potential XSS vector if data is not sanitized, and a signal of fragile DOM construction

**Warning signs:**
- shell.js exceeds 12,000 lines
- Bug reports where "clicking X breaks unrelated view Y"
- Template literal escaping issues (the project has a known memory: `\\u0027` must be used instead of `\\'` for apostrophes in template literals, because `\\'` causes blank page)

**Prevention:**
- Factor the paradigm view's client-side JS into its own source module that gets injected as a separate `<script>` block or as a well-bounded section within the template
- Keep paradigm rendering functions namespaced (e.g., `paradigm_renderTrustHierarchy()`, `paradigm_initDrillDown()`) to avoid polluting the global scope
- Add comment banners separating view-specific code blocks
- Consider splitting shell.js into per-view HTML generators: `shell-graph.js`, `shell-live.js`, `shell-paradigm.js`, each exporting their view's HTML, composed by a thin orchestrator

**Phase mapping:** Address in Phase 1 (infrastructure). Establish the paradigm view's code isolation pattern before writing any rendering logic.

**Confidence:** HIGH. Line counts and patterns measured directly from codebase. The template literal escaping memory is from the project's own feedback history.

---

### Pitfall 3: KV Read Latency Cascade on Page Load

**What goes wrong:** The paradigm page needs data from multiple KV keys: sorry-db state (for trust hierarchy counts), contagion-db (for axiom health), validation results, audit data, maybe narratives. If each panel fetches its own API endpoint, and each API endpoint reads from KV, the page makes 4-8 serial or parallel KV reads on initial load. KV read latency is 10-50ms per read (cache-hit) or 200-500ms (cache-miss/cold edge). On cold load from a new geographic location, the page could take 1-4 seconds just for data.

**Why it happens:** The existing `/api/state` endpoint already batches multiple KV reads into one call (12 `Promise.all` KV reads). But the paradigm page needs different data (contagion chains, validation file contents, axiom traces) that are not in the current state endpoint. Naively adding 4 new API endpoints means 4 new round-trips.

**Consequences:**
- Paradigm page shows loading spinners for 2-4 seconds
- On mobile or high-latency connections, users see a blank page with "Loading..." for each panel
- Users abandon the page before the narrative engages them
- KV's eventual consistency model means recently-synced data may not be visible for up to 60 seconds after `push-dashboard.sh` runs

**Warning signs:**
- Multiple `fetch('/api/...')` calls in the paradigm view's init function
- Users report "the page loads but the data panels are empty"
- Time-to-interactive exceeds 3 seconds on Lighthouse

**Prevention:**
- Create a single `/api/paradigm-data` endpoint that batches ALL paradigm-specific KV reads into one `Promise.all` call, returning a unified JSON payload
- Pre-compute and cache the paradigm data as a single KV key (`paradigm-data`) during `push-dashboard.sh`, rather than requiring the Worker to aggregate from multiple keys on every request
- Render the narrative (static content) immediately via server-side HTML, then hydrate data panels asynchronously
- Include a last-synced timestamp in the data so the page can show "Data from 2 hours ago" rather than appearing stale

**Phase mapping:** Address in Phase 2 (data pipeline). Design the KV schema for paradigm data before building the rendering layer.

**Confidence:** HIGH. KV latency characteristics verified from Cloudflare documentation. Current `/api/state` pattern (12 KV reads via Promise.all) measured from routes.js.

---

### Pitfall 4: Sorry-DB Size Exceeds Practical KV Transfer Limits

**What goes wrong:** The sorry-db is 1,438,150 bytes (1.37 MB). With 637 entries averaging 1,100 bytes each, the full DB is already close to practical transfer limits. The paradigm page needs the full sorry-db (or a substantial subset) for the trust hierarchy visualization. If the sorry-db is stored as a single KV value and fetched by the client, the initial page load transfers 1.4 MB of JSON just for the graph data.

**Why it happens:** Each sorry-db entry contains 28 fields including `attempt_history`, `strategy`, `description`, `blocked_by`, `blocks`, and other verbose text. Much of this is irrelevant to the paradigm page (which only needs: name, file, status, difficulty, phase, blocks/blocked_by).

**Consequences:**
- On mobile (3G/4G), 1.4 MB of JSON takes 2-8 seconds to download
- JSON.parse of 1.4 MB blocks the main thread for 50-200ms on mobile devices
- The 25 MB KV value limit is not a concern yet, but the sorry-db grows ~100 bytes per entry per session (attempt history accumulation)
- If the sync payload exceeds 5 MB (the current POST limit in routes.js), the sync itself fails

**Warning signs:**
- sorry-db exceeds 2 MB
- Mobile Lighthouse performance score drops below 60
- Users on slow connections report the page "freezing" after load

**Prevention:**
- Pre-compute a slimmed "paradigm view" of the sorry-db during `push-dashboard.sh`: extract only the fields the paradigm page needs (name, file, status, difficulty, phase, blocks, blocked_by, sorry_count) and store as a separate KV key (`paradigm-sorry-summary`)
- This summary should be ~200 bytes/entry = ~127 KB total, a 10x reduction
- On the client side, paginate or lazy-load the drill-down data: show aggregate counts first, fetch individual entry details only when a user clicks to expand
- Never send the full sorry-db to the browser

**Phase mapping:** Address in Phase 2 (data pipeline). Design the slimmed schema before building the trust hierarchy visualization.

**Confidence:** HIGH. All sizes measured from the actual sorry-db. Entry structure inspected programmatically.

---

## Moderate Pitfalls

### Pitfall 5: DOM Explosion in Trust Hierarchy Visualization

**What goes wrong:** The trust hierarchy has 634 declarations across 6 levels. Rendering each as an interactive DOM element (clickable, hoverable, with tooltips and drill-down panels) creates 634+ DOM nodes per level-view. With expand/collapse, the full tree could have 3,000-5,000 DOM nodes for this single component. Combined with the existing graph view's DOM (150+ SVG nodes), the total DOM size pushes past the 1,500-node threshold where mobile browsers start to lag.

**Why it happens:** The natural implementation renders all declarations in a list/grid and relies on CSS `display:none` for collapsed sections. This keeps all nodes in the DOM even when hidden.

**Consequences:**
- Scroll jank on mobile (below 60 FPS)
- Touch event handlers fire on hidden elements
- Memory usage grows linearly with data size, not viewport size

**Warning signs:**
- `document.querySelectorAll('*').length` exceeds 3,000 on the paradigm page
- Mobile Chrome DevTools shows "Avoid an excessive DOM size" warning
- Visible scroll stutter when expanding a trust level with 300+ items

**Prevention:**
- Use windowed/virtualized rendering for lists of declarations: render only the visible ~20-30 items, swap on scroll
- For the trust hierarchy overview (Level 0-5 summary), show only aggregate counts and a progress bar -- not individual items. Individual items appear only on drill-down
- Use `<canvas>` or SVG for the coverage map visualization rather than individual DOM elements per node
- Set a hard cap: never render more than 100 items in a single list. Use "Show more..." pagination beyond that

**Phase mapping:** Address in Phase 3 (trust hierarchy visualization). Choose the rendering strategy before implementing.

**Confidence:** MEDIUM. DOM size is estimated from data dimensions. The 1,500-node threshold is a well-established Lighthouse audit criterion but actual impact depends on device.

---

### Pitfall 6: Data Staleness Creates Misleading Trust Claims

**What goes wrong:** The paradigm page shows "504 theorems proved" and "21 validation tests passing" -- but this data is from the last `push-dashboard.sh` run, which only happens at session close (`make end`). Between sessions, the data can be hours or days old. A visitor sees confident trust claims backed by data that may have regressed since the last sync.

**Why it happens:** KV data is updated only during `make end` / `make superend`. There is no continuous sync. Additionally, KV is eventually consistent: even after a sync, edge caches may serve stale data for up to 60 seconds.

**Consequences:**
- The page claims "504 proved" when a session in progress may have broken 3 proofs
- A sorry'd definition fixed in a new session still shows as "contagion source" on the paradigm page
- Trust hierarchy percentages are wrong if the sorry-db has drifted
- For a page whose core thesis is "every claim is backed by live data," staleness undermines the fundamental value proposition

**Warning signs:**
- `Last synced: 3 days ago` badge is ignored by visitors
- A proven sorry still appears as "open" on the paradigm page
- Session journals describe progress that the paradigm page does not reflect

**Prevention:**
- Show a prominent "Data as of: [timestamp]" with relative time ("2 hours ago", "3 days ago") on every data panel
- Color-code freshness: green (<1 hour), amber (1-24 hours), red (>24 hours)
- Add an explicit "data may be stale" warning when age exceeds 24 hours
- Consider adding `push-dashboard.sh` to a cron or git post-commit hook so data refreshes more frequently (the script already supports `SKIP_BUILD=1` for fast syncs)
- On the KV eventual consistency front: the sync → display latency is at most 60 seconds, which is acceptable for this use case

**Phase mapping:** Address in Phase 3-4 (every data panel). Freshness indicators should be a shared component used by all panels.

**Confidence:** HIGH. Data sync pattern verified from push-dashboard.sh and routes.js. KV eventual consistency documented by Cloudflare.

---

### Pitfall 7: Mobile Layout Breaks for Complex Interactive Panels

**What goes wrong:** The paradigm page has 4 major interactive sections (trust hierarchy, empirical coverage, validation results, axiom health) plus narrative text. On desktop, these can be side-by-side or in a grid. On mobile, they stack vertically -- but the interactive elements (expand/collapse trees, hover tooltips, multi-level drill-downs) are designed for mouse interaction and break on touch.

**Why it happens:** The existing dashboard has this problem to some degree (the graph view is mouse-oriented) but the paradigm page exacerbates it because every section is interactive, not just the main visualization.

**Consequences:**
- Hover tooltips never appear on touch devices
- Expand/collapse targets are too small for finger taps (below the 44x44px minimum)
- Multi-level drill-downs create deeply nested scrollable regions that conflict with the page's own scroll
- The 4-panel layout on a 375px-wide mobile screen forces horizontal scrolling or unreadable text

**Warning signs:**
- CSS media query breakpoints missing for the paradigm page's grid layout
- `@media (hover: hover)` not used to differentiate mouse vs. touch behavior
- Click targets smaller than 44x44px in the trust hierarchy
- Users report "can't scroll the page, it scrolls the panel instead"

**Prevention:**
- Design mobile-first: single-column layout with collapsible sections that default to collapsed on mobile
- Replace hover tooltips with tap-to-reveal on touch devices (`@media (hover: none)`)
- Set minimum tap target size to 44x44px for all interactive elements
- Use `touch-action: pan-y` on horizontally-scrollable panels to avoid scroll hijacking
- Test on a real mobile device (or Chrome DevTools device emulation) at 375px width before each phase completion
- The existing dashboard CSS (9 CSS modules) provides some responsive patterns -- reuse `COMPONENT_CSS` and `THEME_CSS` rather than creating new responsive rules

**Phase mapping:** Address in every phase, but establish the responsive grid in Phase 3 (first visual component). Check mobile at every phase transition.

**Confidence:** MEDIUM. Based on analysis of existing dashboard patterns (mouse-oriented graph view) and standard mobile interaction problems. Specific tap-target sizes are untested estimates.

---

### Pitfall 8: Event Listener Leaks Across View Transitions

**What goes wrong:** When a user navigates from /paradigm to / (graph view) and back, the paradigm view's event listeners are not cleaned up. Each navigation adds new listeners without removing old ones. After 3-4 round trips, the same click handler fires 3-4 times, causing duplicate API calls, visual glitches, and growing memory consumption.

**Why it happens:** The current codebase has 81 `addEventListener` calls and only 5 `removeEventListener` calls (measured). The SPA router re-renders views by replacing `innerHTML` of `#content`, but event listeners attached to elements outside `#content` (e.g., on `document`, `window`, or the header) persist across navigations.

**Consequences:**
- API calls multiply with each navigation cycle
- Memory grows unboundedly during a long browsing session
- Click handlers fire multiple times, causing visual artifacts
- Worst case: browser tab becomes unresponsive after extended use

**Warning signs:**
- Chrome DevTools "Event Listeners" tab shows duplicate handlers on `document`
- Network tab shows the same API call firing 2-3 times on a single click
- Performance tab shows increasing JS heap across navigations

**Prevention:**
- Establish a view lifecycle: each view exports an `init()` and `destroy()` function. The router calls `destroy()` on the current view before `init()` on the new view
- Store listener references so they can be removed: `var handler = function(){...}; el.addEventListener('click', handler); // later: el.removeEventListener('click', handler);`
- For the paradigm view specifically, use event delegation: attach one listener on the paradigm container rather than individual listeners on each declaration node
- Use `AbortController` for fetch calls initiated by the view -- abort pending fetches when the view is destroyed
- As a safety net, add a `MutationObserver` that logs a warning if `#content` is replaced while listeners remain attached to its children

**Phase mapping:** Address in Phase 1 (infrastructure). Define the view lifecycle contract before writing any view code.

**Confidence:** HIGH. The 81-vs-5 listener ratio is measured directly from the codebase. This is a known pattern in SPA applications without framework support.

---

### Pitfall 9: Narrative Text Renders as a Wall of Code

**What goes wrong:** The paradigm page needs to explain "what is empirically-certified formal physics" to outsiders. The natural implementation puts this text inline with the data panels. But the existing dashboard aesthetic is a dark-theme code-like interface (monospace font, terminal-inspired colors). Long-form narrative text rendered in monospace on a dark background is exhausting to read and drives away the non-technical audience the page is meant to reach.

**Why it happens:** Pattern inertia from the existing views, which are data-heavy and prose-light. The graph view has tooltips and short labels, not paragraphs. The live feed has short event messages. The learn view has documents in modals. None of these precedents handle sustained narrative.

**Consequences:**
- Curious outsiders -- the stated target audience -- bounce within 10 seconds
- The page fails its primary goal: explaining the methodology
- Data visualizations without narrative context are meaningless to non-experts

**Warning signs:**
- All text on the page is in JetBrains Mono
- No visual hierarchy between narrative headings and data labels
- The six research traditions table looks identical to a data panel

**Prevention:**
- Use a proportional font (Latin Modern Roman is already loaded for the paper view: `fonts.cdnfonts.com/css/latin-modern-roman`) for narrative sections
- Create a distinct "prose mode" CSS class that uses serif font, wider line-height (1.7-1.8), comfortable measure (60-75 characters), and slightly lighter background
- Use the existing `PAPER_CSS` module as a starting point -- it already has academic-paper styling
- Interleave data panels between narrative paragraphs (scrollytelling pattern, for which `scrollama` is already loaded as a dependency)
- The traditions table should be visually distinct from data tables -- different background, different typography

**Phase mapping:** Address in Phase 3 (narrative + visual design). Establish the prose/data distinction before building individual panels.

**Confidence:** MEDIUM. Based on UX principles and analysis of the existing dashboard's typography. Whether users actually bounce depends on the content quality, not just the styling.

---

## Minor Pitfalls

### Pitfall 10: D3 Overhead for Simple Visualizations

**What goes wrong:** D3.js (d3@7.9.0, loaded from CDN) is used for the graph view's force-directed layout. The paradigm page's visualizations (trust hierarchy bar charts, coverage percentage rings, contagion flow diagrams) may default to D3 out of convenience, adding unnecessary complexity for charts that could be done with CSS or SVG.

**Prevention:** Use D3 only for the coverage map (which needs force layout or hierarchical tree). For bar charts, progress rings, and simple percentages, use CSS (`linear-gradient` for progress bars, `conic-gradient` for pie charts) or inline SVG. This keeps the paradigm view independent of D3 load timing and avoids D3's learning curve for future maintainers.

**Phase mapping:** Phase 3 (visualization implementation). Decide per-component.

### Pitfall 11: Validation File Parsing Fragility

**What goes wrong:** The paradigm page needs to show pass/fail status for 21 validation files. Extracting this data requires parsing the `.lean` source files to find `TestablePrediction` instances, measurement values, and consistency results. This parsing is brittle -- a reformatted file breaks the extraction.

**Prevention:** Add a structured metadata block (YAML or JSON comment) at the top of each validation file that the extraction script reads, rather than parsing Lean syntax. Alternatively, output validation results as part of `lake build` into a structured file that `push-dashboard.sh` reads.

**Phase mapping:** Phase 2 (data pipeline). Design the extraction format before building the validation panel.

### Pitfall 12: DOMPurify Sanitization Blocking Interactivity

**What goes wrong:** The existing codebase loads DOMPurify (v3.2.4 from CDN) and uses `renderMd()` for markdown rendering. If paradigm page data (sorry descriptions, strategy text) is rendered through DOMPurify, it strips `onclick`, `data-*`, and other attributes needed for drill-down interactivity.

**Prevention:** Use DOMPurify only for user-controlled content (which this page has none of -- all data comes from the project's own sorry-db). For project-controlled data rendered into interactive templates, sanitize at the data layer (escape HTML entities) rather than the DOM layer. Never render sorry-db text via `innerHTML` without escaping.

**Phase mapping:** Phase 3 (rendering). Decide sanitization strategy per data source.

### Pitfall 13: KV Write Rate Limit During Sync

**What goes wrong:** KV allows only 1 write per second to the same key. If `push-dashboard.sh` writes 10+ separate KV keys for paradigm data, and some keys collide, writes are dropped silently. The current sync already writes 12+ keys via `Promise.all` -- adding paradigm-specific keys could trigger throttling.

**Prevention:** Batch paradigm data into a single KV key (`paradigm-data`) written once during sync, rather than splitting across multiple keys. The current `Promise.all` pattern in the sync handler writes different keys concurrently, which is fine (the 1 write/sec limit is per unique key, not per namespace).

**Phase mapping:** Phase 2 (data pipeline).

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Infrastructure / routing | shell.js monolith (P2) | Factor paradigm code into isolated module before writing any rendering logic |
| Infrastructure / routing | Event listener leaks (P8) | Define view init/destroy lifecycle |
| Infrastructure / bundle | Bundle size (P1) | Add gzip size check to build script; set 1.5 MB ceiling |
| Data pipeline / KV schema | KV read cascade (P3) | Pre-compute single `paradigm-data` KV key during push-dashboard.sh |
| Data pipeline / KV schema | Sorry-DB bloat (P4) | Design slimmed paradigm summary (~200 bytes/entry) |
| Data pipeline / extraction | Validation parsing fragility (P11) | Use structured metadata blocks in Lean files |
| Trust hierarchy viz | DOM explosion (P5) | Windowed rendering; show aggregates first, details on drill-down |
| Empirical coverage viz | D3 overhead for simple charts (P10) | Use CSS/SVG for simple viz, D3 only for force/tree layouts |
| All data panels | Data staleness (P6) | Prominent freshness indicators on every panel |
| Narrative sections | Wall-of-code text (P9) | Prose mode CSS; interleave data with narrative (scrollytelling) |
| All interactive elements | Mobile breakage (P7) | Mobile-first responsive design; 44px tap targets; test at 375px |
| Rendering layer | DOMPurify stripping interactivity (P12) | Sanitize at data layer, not DOM layer |
| Sync pipeline | KV write rate limits (P13) | Batch paradigm data into single KV key |

## Prioritized Prevention Order

1. **P1 (Bundle size) + P2 (shell.js monolith) + P8 (listener leaks)** -- Infrastructure. Must be addressed before any new code is written. The paradigm page adds the largest single view yet; doing it without architectural prep guarantees P2 and P8.

2. **P3 (KV cascade) + P4 (sorry-db bloat) + P13 (KV write rate)** -- Data pipeline. Design the KV schema and sync additions before building the rendering layer. Getting the data shape wrong means rewriting both the sync script and the client code.

3. **P5 (DOM explosion) + P7 (Mobile) + P9 (Narrative text)** -- Rendering design. These are design-time decisions that are expensive to change after implementation.

4. **P6 (Staleness) + P10 (D3 overhead) + P11 (Validation parsing) + P12 (DOMPurify)** -- Implementation details. Important but straightforward to fix after initial implementation.

## Sources

- Cloudflare Workers limits: [Limits - Cloudflare Workers docs](https://developers.cloudflare.com/workers/platform/limits/) -- verified 2026-04-03. Free: 3 MB compressed, 64 MB uncompressed. Paid: 10 MB compressed. CPU: 10ms free / 5min paid. Memory: 128 MB.
- Cloudflare KV limits: [Limits - Cloudflare Workers KV docs](https://developers.cloudflare.com/kv/platform/limits/) -- verified 2026-04-03. Value: 25 MiB. 1 write/sec per key. 1000 ops per invocation. 100K reads/day free.
- KV eventual consistency: [How KV works](https://developers.cloudflare.com/kv/concepts/how-kv-works/) -- up to 60 seconds propagation delay.
- Measured codebase data:
  - `dist/index.js`: 1,195,630 bytes uncompressed, 498,326 bytes gzipped
  - `shell.js`: 10,063 lines, 81 addEventListener / 5 removeEventListener, 103 innerHTML uses
  - `.sorry-db`: 1,438,150 bytes, 637 entries, 28 fields/entry, ~1100 bytes/entry average
  - `.contagion-db`: 9,809 bytes
  - `.audit-db`: 42,909 bytes
  - `bundled-data.js`: 371 lines
  - Embedded fonts: ~94 KB total (3x woff2 files)
- [KV Store Eventual Consistency - Cloudflare Community](https://community.cloudflare.com/t/kv-store-eventual-consistency/85664)
- [Redesigning Workers KV for increased availability](https://blog.cloudflare.com/rearchitecting-workers-kv-for-redundancy/)
