# Architecture: /paradigm Page within PhysProof Dashboard

**Domain:** Interactive data-driven page in an existing Cloudflare Worker
**Researched:** 2026-04-03
**Confidence:** HIGH (all recommendations based on direct codebase inspection + Cloudflare docs)

## Recommended Architecture

The /paradigm page adds a fifth SPA view to the existing single-file Cloudflare Worker dashboard. It follows the same patterns as the existing graph, live, learn, and data views: Worker-side routing returns the shared SPA shell, client-side JS fetches data from `/api/paradigm` endpoint and renders sections into `#content`.

The key architectural decision is splitting the work into three components with clear boundaries:

1. **Extraction scripts** (Python, run at session close) -- mine the Lean codebase for paradigm data
2. **Worker API + KV** (JS, Cloudflare) -- store and serve the pre-computed paradigm data
3. **Client-side renderer** (JS in shell.js) -- render the 4 interactive sections + narrative

### Why NOT a separate Worker or separate page

The existing dashboard is a single SPA with client-side routing. The graph, live, learn, and data views share state (`appData`), styles, modals, navigation, and theme. Making `/paradigm` a separate app would mean duplicating all of this. The existing pattern (add a view render function + route entry) is proven across 4 views already. The bundled Worker is 1.2 MB -- well under the 10 MB compressed limit on the paid plan.

## Component Boundaries

| Component | Responsibility | Location | Communicates With |
|-----------|---------------|----------|-------------------|
| **extract-paradigm-data.py** | Mine Lean codebase, produce `paradigm-data.json` | `scripts/` | Reads: `.lean` files, `.sorry-db`, `.contagion-db`, `.audit-db`, Validation/*.lean. Writes: `.paradigm-data.json` |
| **push-dashboard.sh** (amended) | Include paradigm data in KV sync payload | `scripts/` | Reads: `.paradigm-data.json`. Writes: Cloudflare KV key `paradigm-data` |
| **Worker API** (`/api/paradigm`) | Serve paradigm data from KV | `dashboard/src/api/routes.js` | Reads: KV key `paradigm-data`. Returns: JSON to client |
| **Client renderer** (`renderParadigmView`) | Render 4 data sections + narrative | `dashboard/src/html/shell.js` | Reads: `appData.paradigm` (fetched from API). Writes: DOM in `#content` |
| **Paradigm CSS** | Styles for paradigm-specific components | `dashboard/src/styles/paradigm.js` | Imported by `shell.js` |

### Boundary rules

- Extraction scripts do ALL computation (counting, classifying, linking). The Worker and client do zero computation beyond rendering.
- KV stores ONE key (`paradigm-data`) containing the full pre-computed JSON. No per-section keys. This means one KV read per page load, not four.
- Client renders from the pre-fetched JSON. No secondary API calls for drill-downs -- all drill-down data is in the initial payload (it will be small, under 100 KB).

## Data Flow

```
EXTRACTION (run during `make end` or `make superend`)
=====================================================

.lean files (142)            .sorry-db (637 entries)     .contagion-db (27 chains)
      |                            |                            |
      v                            v                            v
+------------------------------------------------------------------+
|  scripts/extract-paradigm-data.py                                |
|                                                                  |
|  1. Trust hierarchy: count declarations at each trust level      |
|     by parsing sorry-db status + Lean import structure           |
|  2. Empirical coverage: match Validation/*.lean TestablePrediction|
|     instances to physics nodes, compute coverage %               |
|  3. Validation results: parse Validation/*.lean for Measurement   |
|     values, bounds, pass/fail status, citations                  |
|  4. Axiom health: read contagion-db chains, sorry-db status of   |
|     physics hypotheses, cross-reference with validation           |
+------------------------------------------------------------------+
      |
      v
.paradigm-data.json  (single JSON file, ~50-80 KB)
      |
      v

SYNC (runs as part of push-dashboard.sh)
==========================================

push-dashboard.sh reads .paradigm-data.json
  -> includes in /api/sync POST body as `paradigm` field
  -> Worker stores to KV key "paradigm-data"

CLIENT (runs on page load when navigating to /paradigm)
========================================================

navigateTo('paradigm')
  -> renderParadigmView()
  -> if appData.paradigm is null:
       fetch('/api/paradigm')
       store in appData.paradigm
  -> render trust_hierarchy section
  -> render empirical_coverage section
  -> render validation_results section
  -> render axiom_health section
  -> interleave narrative text between sections
  -> wire click handlers for drill-down interactions
```

## Data Shape (paradigm-data.json)

The extraction script produces this JSON structure. Every field is pre-computed -- the client only renders.

```json
{
  "generated_at": "2026-04-03T10:00:00Z",
  "git_hash": "c2619c08",

  "trust_hierarchy": {
    "levels": [
      {
        "level": 0,
        "name": "Lean Kernel",
        "description": "Type-checker: the trusted computing base",
        "declaration_count": 0,
        "sorry_count": 0,
        "confidence": "absolute",
        "examples": ["Lean.Expr", "Lean.Environment"]
      },
      {
        "level": 1,
        "name": "Mathlib",
        "description": "Community-maintained formal math library",
        "declaration_count": null,
        "sorry_count": 0,
        "confidence": "very_high",
        "examples": ["InnerProductSpace", "MeasureTheory.Integral"]
      },
      {
        "level": 2,
        "name": "PhysProof Definitions",
        "description": "Our mathematical structures and axioms",
        "declaration_count": 637,
        "sorry_count": 130,
        "proved_count": 507,
        "confidence": "tracked",
        "breakdown": {
          "sorry_free_files": 12,
          "files_with_sorry": 130,
          "phases": {"0": {"open": 4, "done": 24}}
        }
      },
      {
        "level": 3,
        "name": "Physics Hypotheses",
        "description": "Claims about physical reality (Wightman axioms, etc.)",
        "hypothesis_count": 7,
        "sorry_backed": 5,
        "proved": 2,
        "hypotheses": [
          {"name": "Wightman W0-W7", "status": "partially_proved",
           "sorry_count": 31, "done_count": 40}
        ]
      },
      {
        "level": 4,
        "name": "Experimental Data",
        "description": "Published measurements encoded as Lean definitions",
        "measurement_count": 21,
        "sources": ["PDG 2024", "CODATA 2022", "Hensen 2015"],
        "validation_files": 17
      },
      {
        "level": 5,
        "name": "Validation Proofs",
        "description": "Formal proof that theory is consistent with experiment",
        "proved_validations": 12,
        "total_validations": 17,
        "coverage_pct": 70
      }
    ]
  },

  "empirical_coverage": {
    "total_physics_nodes": 150,
    "grounded_nodes": 42,
    "ungrounded_nodes": 108,
    "coverage_pct": 28,
    "paths": [
      {
        "axiom": "BellTheorem.tsirelson_bound",
        "chain": ["BellTheorem", "BellTest", "hensen2015"],
        "experiment": "Hensen et al. 2015",
        "status": "validated"
      }
    ],
    "ungrounded_important": [
      {"node": "YangMillsMassGap",
       "reason": "No direct experimental measurement of continuum mass gap"}
    ]
  },

  "validation_results": [
    {
      "file": "BellTest.lean",
      "name": "Bell inequality tests",
      "experiments": [
        {
          "name": "hensen2015",
          "measurement": "S = 2.42 +/- 0.20",
          "theory_bound": "[0, 2*sqrt(2)]",
          "qm_consistent": true,
          "lhv_violated": true,
          "reference": "Hensen et al., Nature 526, 682 (2015)"
        }
      ],
      "status": "all_pass",
      "sorry_free": true
    }
  ],

  "axiom_health": {
    "contagion_chains": [
      {
        "source": "sl2c_to_lorentz",
        "file": "PoincareGroup.lean",
        "severity": "critical",
        "downstream_count": 16,
        "poisoned_milestones": ["yang_mills_existence_and_mass_gap"],
        "description": "Sorry'd Lie group homomorphism poisons Poincare group law"
      }
    ],
    "milestone_health": [
      {"name": "yang_mills_existence_and_mass_gap",
       "poisoned_by": [], "status": "clean"}
    ],
    "instance_sorry_summary": {
      "critical_count": 5,
      "total_sorry_fields": 23,
      "worst": "BosonNParticleSpace.instInnerProductSpace (6 sorry'd fields)"
    },
    "integrity_scores": {
      "overall": 78,
      "proof_integrity": 85,
      "axiom_health": 72
    }
  },

  "traditions": [
    {"name": "Popper", "principle": "Falsificationism",
     "how_we_use": "Every physics claim connects to a TestablePrediction instance."},
    {"name": "Van Fraassen", "principle": "Constructive empiricism",
     "how_we_use": "We track which claims are empirically grounded vs. unobservable."},
    {"name": "Wightman", "principle": "Axiomatic QFT",
     "how_we_use": "The 7 Wightman axioms structure our physics formalization."},
    {"name": "De Bruijn", "principle": "Formal verification",
     "how_we_use": "Every line typechecks. sorry is honest. 21-dim integrity system."},
    {"name": "Blinded analysis", "principle": "Separate prediction from confirmation",
     "how_we_use": "Validation imports physics, never the reverse."},
    {"name": "Bootstrap", "principle": "Self-consistency",
     "how_we_use": "The Lean kernel checking physics IS physics (Landauer)."}
  ]
}
```

## Client-Side Section Architecture

### Section 1: Trust Hierarchy (always visible)

Renders as a vertical stack of 6 level cards. Each level shows declaration count, sorry count, and a confidence badge. Click a level to expand and show its declarations.

**Drill-down state:** `expandedTrustLevel` (null or 0-5). Click toggles. Only one level expanded at a time. The expansion reveals a sub-list of declarations at that level, grouped by phase.

**Data needed:** `paradigm.trust_hierarchy.levels[]` -- all pre-computed.

**Rendering approach:** Static HTML string construction (same pattern as `renderDataView`). No virtual DOM needed. The trust hierarchy is small (6 items) so re-rendering on drill-down is cheap -- just call `renderTrustHierarchy()` again with the new `expandedTrustLevel`.

### Section 2: Empirical Coverage Map (lazy-render on scroll)

Renders as a grid of physics nodes, colored by grounding status: green (validated), amber (formalized but ungrounded), grey (planned). A coverage percentage bar at the top. Click a node to show its axiom-to-experiment path.

**Drill-down state:** `selectedCoverageNode` (null or node id). Click shows a path trace panel below the grid.

**Data needed:** `paradigm.empirical_coverage.paths[]` and `paradigm.empirical_coverage.ungrounded_important[]`.

**Rendering approach:** The grid is a flat list of `<div>` elements. Because there are 150 nodes, use CSS grid with small cells (not SVG). The path trace for a selected node is a horizontal chain of arrows (rendered as inline HTML, not a separate fetch).

### Section 3: Validation Results Panel (lazy-render on scroll)

Renders as a table-like list of validation files. Each row shows file name, experiment count, pass/fail badge, and whether the file is sorry-free. Click a row to expand and show individual experiment results with measurement values.

**Drill-down state:** `expandedValidation` (null or file name). Click toggles expansion.

**Data needed:** `paradigm.validation_results[]` -- each with nested `experiments[]`.

**Rendering approach:** Render the collapsed list immediately. On click, re-render just that row's expansion (or use a CSS-only `<details>` element for zero-JS expansion).

### Section 4: Axiom Health Dashboard (lazy-render on scroll)

Renders as: (a) a contagion chain list showing sorry'd definitions and their downstream poison, (b) milestone health indicators, (c) instance sorry summary. Click a contagion chain to see its downstream dependents.

**Drill-down state:** `expandedChain` (null or chain name). Click shows downstream dependents inline.

**Data needed:** `paradigm.axiom_health.*` -- all pre-computed.

### Narrative Text

The six research traditions table and the "what is this?" explanation are interleaved between sections as static HTML. The traditions data comes from `paradigm.traditions[]` but could also be hardcoded in the client since it changes rarely.

### State Management

All drill-down state lives as module-level variables in the `<script>` block of shell.js, following the exact pattern used by the existing views:

```javascript
// Paradigm view state
var expandedTrustLevel = null;
var selectedCoverageNode = null;
var expandedValidation = null;
var expandedChain = null;
var paradigmDataLoaded = false;
```

No state library. No reactive framework. This is the pattern used by graph view (selectedNode), live view (event filters), and data view (pipeline expansion). It works because each view is a full re-render on navigation, and drill-downs only re-render their own section.

**Lazy loading pattern:** The paradigm data is fetched once on first navigation to `/paradigm`. It is stored in `appData.paradigm` and reused on subsequent visits (same pattern as `appData` itself being fetched on first load). Sections below the fold use IntersectionObserver to defer their initial render until they scroll into view.

## Patterns to Follow

### Pattern 1: View Registration

Follow the exact pattern of the data view added most recently.

**Where:**
- `index.js` line 166: Add `|| path === "/paradigm"` to the SPA route condition
- `shell.js` `navigateTo()`: Add `paradigm` to `pathMap`
- `shell.js`: Add `VIEW_TITLES.paradigm`
- `shell.js`: Add `renderParadigmView` function
- `shell.js` `renderCurrentView()`: Add `case 'paradigm'` that calls `renderParadigmView()`

### Pattern 2: API Endpoint

Follow the pattern of `/api/state` for the read path.

**Worker side (routes.js):**
```javascript
if (path === "/api/paradigm") {
  const data = await env.PHYSPROOF.get("paradigm-data", "json") || null;
  return Response.json(data, { headers: apiHeaders });
}
```

**Sync side (push-dashboard.sh):**
```python
paradigm = {}
if os.path.isfile('.paradigm-data.json'):
    with open('.paradigm-data.json') as f:
        paradigm = json.load(f)
```
Then include `paradigm` in the sync payload, and in routes.js `/api/sync` handler, add:
```javascript
if (body.paradigm) kvWrites.push(env.PHYSPROOF.put("paradigm-data", JSON.stringify(body.paradigm)));
```

### Pattern 3: Event Delegation

Follow the data view's event delegation pattern: one `content.addEventListener('click', ...)` handler that uses `e.target.closest('[data-*]')` to route clicks to the correct handler. Do NOT add per-element click handlers.

### Pattern 4: CSS Module

Create `dashboard/src/styles/paradigm.js` exporting a `PARADIGM_CSS` string constant, following the exact pattern of `data.js` (1603 lines). Import it in `shell.js` and concatenate into the `<style>` block.

## Anti-Patterns to Avoid

### Anti-Pattern 1: Multiple KV keys per section
**What:** Storing trust hierarchy, empirical coverage, validation results, and axiom health as separate KV keys.
**Why bad:** 4 KV reads instead of 1 per page load. KV reads are metered. More importantly, the data is all generated at the same time by the same script, so splitting it creates a consistency problem (one key could be from a newer session than another).
**Instead:** One `paradigm-data` key, one extraction script, one JSON blob.

### Anti-Pattern 2: Client-side computation from raw sorry-db
**What:** Having the client parse the raw sorry-db (1.4 MB, 637 entries) to compute trust levels.
**Why bad:** Wastes bandwidth, slows page load, duplicates logic that already runs in the extraction scripts.
**Instead:** The extraction script pre-computes everything. The client receives only the paradigm-specific data (~50-80 KB).

### Anti-Pattern 3: React/Vue/framework for one view
**What:** Introducing a reactive framework for the paradigm view.
**Why bad:** The entire dashboard is vanilla JS with string-based HTML construction. Introducing a framework for one view creates two paradigms (ironic) and increases bundle size significantly.
**Instead:** Follow the existing pattern: `var html = ''; html += '<div>...'; content.innerHTML = html;`

### Anti-Pattern 4: Secondary API calls on drill-down
**What:** Fetching additional data when the user clicks to expand a trust level or validation result.
**Why bad:** Adds latency to interactions, requires loading states, and the data is small enough to include in the initial payload.
**Instead:** Include all drill-down data in the initial `paradigm-data.json`. The total is under 100 KB.

### Anti-Pattern 5: Separate Worker endpoint per section
**What:** `/api/paradigm/trust`, `/api/paradigm/coverage`, `/api/paradigm/validation`, `/api/paradigm/axioms`.
**Why bad:** Four times the routing complexity for no benefit. The data is generated together and consumed together.
**Instead:** One endpoint: `/api/paradigm` returning the full paradigm-data.json.

## Scalability Considerations

| Concern | Current (v1) | Growth path |
|---------|-------------|-------------|
| Paradigm data size | ~50-80 KB JSON | Even at 500 declarations, stays under 200 KB. No concern. |
| KV reads | 1 per page load | Could cache client-side with `localStorage` + `generated_at` versioning if needed. Not needed for v1. |
| Worker bundle size | 1.2 MB currently | Adding paradigm view adds ~500 lines of JS + ~400 lines of CSS. Stays well under 3 MB compressed. |
| Extraction time | ~2-5 seconds (Python) | Already running 21 integrity checks that each take 1-5s. One more is noise. |
| Node count in coverage map | 150 nodes | CSS grid handles thousands. SVG would be overkill. |

## Build Order and Dependencies

### Phase 1: Extraction Script (no dashboard changes required)

Create `scripts/extract-paradigm-data.py` that reads the existing data files and produces `.paradigm-data.json`. This can be developed and tested independently.

**Depends on:** `.sorry-db`, `.contagion-db`, `.audit-db`, `Validation/*.lean` files (all exist)
**Produces:** `.paradigm-data.json`
**Test:** Run script, validate JSON output shape matches spec above

### Phase 2: Worker Integration (minimal, ~20 lines)

1. Add paradigm data to `push-dashboard.sh` sync payload
2. Add `KV.put("paradigm-data", ...)` to `/api/sync` handler in routes.js
3. Add `GET /api/paradigm` endpoint to routes.js
4. Add `/paradigm` to SPA route list in index.js

**Depends on:** Phase 1 (needs the JSON to push)
**Test:** `curl https://physproof.thisness.us/api/paradigm` returns valid JSON

### Phase 3: Client-Side Rendering (the bulk of the work)

1. Create `dashboard/src/styles/paradigm.js` with section styles
2. Add `renderParadigmView()` to shell.js
3. Implement section renderers: trust hierarchy, empirical coverage, validation results, axiom health
4. Implement drill-down interactions (click handlers via event delegation)
5. Add narrative text between sections
6. Wire up navigation (header link, mobile tab bar)
7. Run smoke test

**Depends on:** Phase 2 (needs API endpoint serving data)
**Test:** Dashboard smoke test, manual visual inspection

### Phase 4: Pipeline Integration

1. Add `extract-paradigm-data.py` to `make end` / `push-dashboard.sh` pipeline
2. Add extraction to `make session` integrity checks (optional, for freshness)
3. Add `make paradigm-data` target to Makefile

**Depends on:** Phases 1-3 all working
**Test:** Full `make end` cycle produces updated paradigm page

### Build order diagram

```
Phase 1: extract-paradigm-data.py
    |
    v
Phase 2: Worker API + KV sync  -----> can be tested with manual push
    |
    v
Phase 3: Client-side rendering -----> the main milestone
    |
    v
Phase 4: Pipeline integration  -----> automation
```

Phases 1 and 2 are prerequisites. Phase 3 is the main work. Phase 4 is integration.

## Worker File Maintainability

shell.js is already 10,063 lines. Adding a paradigm view will push it toward 11,000. This is large but manageable because:

1. **Each view is a self-contained function.** `renderGraphView` (line 2056), `renderLiveView` (line 5828), `renderLearnView` (line 6138), `renderDataView` (line 6550) are independent. Adding `renderParadigmView` at the end follows this pattern.

2. **CSS is already modular.** 9 separate style modules are imported. Adding a 10th (`paradigm.js`) is the established pattern.

3. **The extraction script is separate.** The heavy computation lives in Python, not in the Worker. The Worker just serves pre-computed JSON.

4. **No shared state between views.** Each view re-renders from scratch when navigated to. The paradigm view will not interact with graph nodes or live events -- it reads its own data.

For longer-term maintainability beyond this milestone, the views could be split into separate JS modules (e.g., `views/paradigm.js`) imported by shell.js. But that is a refactor for later -- the immediate pattern should match what exists.

## Extraction Script Internal Architecture

The extraction script (`extract-paradigm-data.py`) needs four passes:

### Pass 1: Trust Hierarchy

```
Input:  .sorry-db (stats, sorrys), Validation/*.lean file list
Output: trust_hierarchy.levels[]

Steps:
  1. Level 0 (Lean kernel): static, no extraction needed
  2. Level 1 (Mathlib): static count (null -- too large to enumerate)
  3. Level 2 (PhysProof): read sorry-db stats directly
     - declaration_count = stats.done + stats.total
     - sorry_count = stats.total
     - proved_count = stats.done
     - sorry_free_files: count nodes where all sorrys are done
     - phases: directly from stats.phases
  4. Level 3 (Physics hypotheses): identify hypothesis nodes
     - Scan sorry-db nodes with phase >= 3 that are structural (Wightman, Poincare, etc.)
     - For each, count open vs done sorrys
  5. Level 4 (Experimental data): count Measurement definitions
     - Grep Validation/*.lean for "def.*: Measurement"
     - Extract citation references from comments
  6. Level 5 (Validation proofs): count proved validations
     - Grep Validation/*.lean for "TestablePrediction" instances
     - Check sorry-db status for each
```

### Pass 2: Empirical Coverage

```
Input:  .sorry-db (nodes, sorrys), Validation/*.lean
Output: empirical_coverage

Steps:
  1. Build node -> validation_file mapping from @dashboard blockedBy/blocks
  2. For each validation file, trace back through blockedBy to physics nodes
  3. Mark nodes as grounded (has validation path) or ungrounded
  4. Compute coverage = grounded / total
  5. For ungrounded important nodes (milestone=true), note why ungrounded
```

### Pass 3: Validation Results

```
Input:  Validation/*.lean source files
Output: validation_results[]

Steps:
  1. For each *Test.lean file:
     a. Parse @dashboard header for metadata
     b. Grep for Measurement definitions (name, value, uncertainty)
     c. Grep for consistency/violation theorems
     d. Determine pass/fail from theorem names and sorry status
     e. Extract references from comments
  2. Sort by: sorry-free first, then alphabetical
```

### Pass 4: Axiom Health

```
Input:  .contagion-db, .sorry-db, .audit-db
Output: axiom_health

Steps:
  1. Read contagion-db.chains directly (27 entries, pre-computed)
  2. Read contagion-db.milestones directly (8 entries)
  3. Read audit-db auto_checks for instance sorry summary
  4. Compute integrity scores from audit-db nodes
```

## Sources

- Cloudflare Workers limits: [Workers Platform Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 10 MB compressed script limit (paid plan), 64 MB uncompressed
- Cloudflare KV limits: [KV Platform Limits](https://developers.cloudflare.com/kv/platform/limits/) -- 25 MB per value
- Codebase inspection: `dashboard/src/index.js` (192 lines), `dashboard/src/html/shell.js` (10,063 lines), `dashboard/src/api/routes.js` (610 lines), `scripts/push-dashboard.sh`
- Existing data: `.sorry-db` (637 entries, 150 nodes), `.contagion-db` (27 chains, 8 milestones), 21 Validation/*.lean files

---

*Architecture analysis: 2026-04-03*
