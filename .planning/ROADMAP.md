# Roadmap: PhysProof Paradigm Page

## Overview

Build a data-driven explanatory page at `physproof.thisness.us/paradigm` that demonstrates "empirically-certified formal physics" using live codebase data. The page pulls from sorry-db, contagion-db, validation files, and axiom traces to render an interactive trust hierarchy, empirical coverage map, validation results, and axiom health dashboard -- all woven through a narrative explaining six research traditions. Data pipeline first, then Worker plumbing, then rendering in order of complexity: static sections, interactive enrichment, high-complexity visualizations.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: Data Extraction Pipeline** - Python script mining codebase into paradigm-data.json
- [ ] **Phase 2: Worker Integration** - Route, API endpoint, KV sync, navigation link
- [ ] **Phase 3: Page Skeleton and Design System** - Loading skeleton, responsive layout, dark/light theme, prose/data CSS distinction
- [ ] **Phase 4: Trust Hierarchy** - L0-L5 visual breakdown with declaration counts and drill-down
- [x] **Phase 5: Validation Results** - Experiment-vs-theory table with pass/fail, values, sources (1/1 plans complete, pending visual verification)
- [ ] **Phase 6: Narrative Thread** - Scroll-driven explanation, traditions table, inline code snippets
- [ ] **Phase 7: Axiom Health Dashboard** - Live counts, expandable declarations, sorry sparkline
- [x] **Phase 8: Empirical Coverage Map** - Physics node grid with grounding status, coverage percentage (1/1 plans complete)
- [ ] **Phase 9: Interactive Enrichment** - Prediction widget, contagion explorer, scrollytelling pyramid
- [ ] **Phase 10: Pipeline Integration and Polish** - Makefile targets, push-dashboard.sh integration, mobile QA, freshness indicators

## Phase Details

### Phase 1: Data Extraction Pipeline
**Goal**: A single Python script produces a complete, correct paradigm-data.json from the live codebase
**Depends on**: Nothing (first phase)
**Requirements**: DATA-01, DATA-02, DATA-03, DATA-04, DATA-05, DATA-06, DATA-08
**Success Criteria** (what must be TRUE):
  1. Running `python3 scripts/extract-paradigm-data.py` produces a `.paradigm-data.json` file that validates against the documented schema
  2. The JSON contains trust hierarchy with L0-L5 declaration counts that match sorry-db stats
  3. The JSON contains validation results extracted from all Validation/*.lean files with experiment names, values, uncertainties, and pass/fail status
  4. The JSON contains axiom health data (contagion chains, sorry counts, instance sorry counts, True placeholder counts) matching contagion-db
  5. The JSON contains a `generated_at` timestamp and `git_hash` for freshness tracking
**Plans**: 2 plans

Plans:
- [x] 01-01: Trust hierarchy and axiom health extraction (COMPLETE - 10 min)
- [x] 01-02: Validation results and empirical coverage extraction

### Phase 2: Worker Integration
**Goal**: The /paradigm route exists, serves data from KV, and is reachable from dashboard navigation
**Depends on**: Phase 1
**Requirements**: INFRA-01, INFRA-02, INFRA-03, DATA-07
**Success Criteria** (what must be TRUE):
  1. Navigating to `physproof.thisness.us/paradigm` returns a valid HTML page (not 404)
  2. `curl physproof.thisness.us/api/paradigm` returns the paradigm-data JSON from KV
  3. The paradigm nav link appears in the dashboard header alongside graph, live, journals, and data tabs
  4. Running push-dashboard.sh with a .paradigm-data.json file syncs it to the `paradigm-data` KV key
**Plans**: 1 plan
**UI hint**: yes

Plans:
- [x] 02-01-PLAN.md — Worker route, API endpoint, KV sync, navigation link, stub view

### Phase 3: Page Skeleton and Design System
**Goal**: The paradigm page renders a structured, themed, responsive skeleton that matches the dashboard aesthetic
**Depends on**: Phase 2
**Requirements**: INFRA-04, INFRA-05, INFRA-06, TRUST-04
**Success Criteria** (what must be TRUE):
  1. The page shows a loading skeleton with placeholder bars while KV data loads, then swaps in real content
  2. The page renders correctly in a 375px-wide mobile viewport (single column, no horizontal scroll)
  3. The page respects dark/light theme toggle using existing CSS custom properties
  4. A confidence gradient color system is defined (kernel-green, Mathlib blue-green, sorry-amber, no-strategy red, contagion dark-red) and applied via CSS classes usable by all subsequent phases
**Plans**: 1 plan
**UI hint**: yes

Plans:
- [x] 03-01-PLAN.md — Loading skeleton, responsive two-column grid, theme-integrated confidence colors, shimmer animation

### Phase 4: Trust Hierarchy
**Goal**: Users can see and explore the L0-L5 trust hierarchy with live declaration counts
**Depends on**: Phase 3
**Requirements**: TRUST-01, TRUST-02
**Success Criteria** (what must be TRUE):
  1. All 6 trust levels (L0 Lean kernel through L5 Validation proofs) render as a vertical stack with declaration counts and confidence badges
  2. Clicking a trust level expands it to show a list of actual declarations at that level, grouped by phase or file
  3. Declaration counts match the live paradigm-data.json values (not hardcoded)
**Plans**: 1 plan
**UI hint**: yes

Plans:
- [x] 04-01-PLAN.md — Data extension (declarations for all levels) + pyramid visualization with slide panel drill-down

### Phase 5: Validation Results
**Goal**: Users can see every experiment-vs-theory comparison with pass/fail status, values, and source links
**Depends on**: Phase 3
**Requirements**: EMP-01, EMP-02, EMP-06
**Success Criteria** (what must be TRUE):
  1. A table or card list shows all 20+ validation files with experiment count, pass/fail badge, and sorry-free indicator
  2. Clicking a validation row expands to show individual experiments with measured values, theoretical bounds, and uncertainty ranges
  3. Every data point links to its source: .lean file (GitHub URL) and experimental paper reference
  4. The empirical coverage percentage is displayed prominently at the top of the section
**Plans**: 1 plan
**UI hint**: yes

Plans:
- [ ] 05-01-PLAN.md — Validation file cards with expandable experiments, confidence interval bars, dual source links, coverage hero

### Phase 6: Narrative Thread
**Goal**: A scroll-driven narrative explains "empirically-certified formal physics" woven through the data sections
**Depends on**: Phase 4, Phase 5
**Requirements**: NAR-01, NAR-02, NAR-03, NAR-04, NAR-05
**Success Criteria** (what must be TRUE):
  1. A coherent narrative flows between data sections explaining what each section means and why it matters
  2. The six research traditions table (Popper, van Fraassen, Wightman, de Bruijn, blinded analysis, bootstrap) renders with each tradition's contribution and PhysProof's synthesis
  3. Each traditions table row links to the live data on the page that proves PhysProof implements that tradition
  4. 3-5 inline annotated Lean code snippets show what formally verified physics looks like (proved theorem, sorry'd theorem, validation file)
  5. All data sections support expand/collapse with progressive disclosure -- details on demand, not front-loaded
**Plans**: 3 plans
**UI hint**: yes

Plans:
- [x] 06-01-PLAN.md — Restore Phase 4 trust hierarchy regression, fix data access paths, add progressive disclosure
- [ ] 06-02-PLAN.md — Manifesto narrative text, section transitions, six traditions cards with live stats and anchor links
- [x] 06-03-PLAN.md — Lean code snippet extraction pipeline and CSS-only syntax highlighted rendering

### Phase 7: Axiom Health Dashboard
**Goal**: Users can see live integrity metrics and trace the sorry elimination trajectory over time
**Depends on**: Phase 3
**Requirements**: HEALTH-01, HEALTH-02, HEALTH-04
**Success Criteria** (what must be TRUE):
  1. A card grid shows live counts: sorry count, contagion chain count, True placeholder count, sorry'd instance count
  2. Each count card is expandable to show the actual declarations with their status and context
  3. A sorry-count sparkline shows elimination trajectory over time from session journal data, with hover to see session details
**Plans**: 1 plan
**UI hint**: yes

Plans:
- [ ] 07-01-PLAN.md — Axiom health cards with expandable declarations and dual-line sorry sparkline with hover tooltip

### Phase 8: Empirical Coverage Map
**Goal**: Users can see which physics nodes are empirically grounded and trace the path from axiom to experiment
**Depends on**: Phase 5
**Requirements**: EMP-03, EMP-04
**Success Criteria** (what must be TRUE):
  1. A grid of physics nodes renders, colored by grounding status: green (validated), amber (formalized but ungrounded), grey (planned)
  2. Clicking a grounded node traces and displays the axiom-to-experiment path as a horizontal chain
  3. Clicking an ungrounded node shows what would be needed to ground it
**Plans**: TBD
**UI hint**: yes

Plans:
- [x] 08-01: Coverage map D3 force graph with clickable node paths (COMPLETE - 6 min)

### Phase 9: Interactive Enrichment
**Goal**: Flagship interactive features that make the page genuinely novel -- prediction widget, contagion explorer, scrollytelling
**Depends on**: Phase 6, Phase 7, Phase 8
**Requirements**: EMP-05, HEALTH-03, TRUST-03
**Success Criteria** (what must be TRUE):
  1. The "Place your bets" widget lets readers guess how many predictions pass before validation results are revealed, with a reveal animation showing the actual vs. guessed count
  2. The contagion chain explorer lets users click a sorry'd definition and see an animated mini dependency graph showing the "poison" spreading downstream
  3. The trust hierarchy upgrades to a scrollytelling sticky pyramid that builds layer-by-layer as the reader scrolls through each level's explanation (degrades to static on mobile)
**Plans**: 2 plans
**UI hint**: yes

Plans:
- [ ] 09-01-PLAN.md — Restore trust hierarchy, clean duplicate sections, prediction widget with slider and animated reveal
- [ ] 09-02-PLAN.md — Contagion chain explorer with BFS ripple and scrollytelling trust pyramid with Scrollama

### Phase 10: Pipeline Integration and Polish
**Goal**: The paradigm page is fully integrated into the session lifecycle and polished for production
**Depends on**: All previous phases
**Requirements**: INFRA-07
**Success Criteria** (what must be TRUE):
  1. Running `make end` automatically extracts paradigm data and syncs it to the dashboard
  2. A `make paradigm-data` Makefile target runs the extraction independently
  3. Data freshness indicators appear on every data panel (timestamp + relative age with color coding)
  4. The page passes a mobile QA check at 375px width with no horizontal scroll, all tap targets >= 44px, and all interactive elements usable via touch
**Plans**: TBD

Plans:
- [ ] 10-01: Makefile integration, freshness indicators, mobile QA pass

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4/5/7 (parallel) -> 6 -> 8 -> 9 -> 10

Note: Phases 4, 5, and 7 all depend on Phase 3 but not on each other -- they can be executed in parallel or any order. Phase 6 depends on 4 and 5. Phase 8 depends on 5. Phase 9 depends on 6, 7, and 8.

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Data Extraction Pipeline | 0/2 | Not started | - |
| 2. Worker Integration | 0/1 | Not started | - |
| 3. Page Skeleton and Design System | 0/1 | Not started | - |
| 4. Trust Hierarchy | 0/1 | Not started | - |
| 5. Validation Results | 0/1 | Not started | - |
| 6. Narrative Thread | 0/3 | Not started | - |
| 7. Axiom Health Dashboard | 0/1 | Not started | - |
| 8. Empirical Coverage Map | 0/1 | Not started | - |
| 9. Interactive Enrichment | 0/2 | Not started | - |
| 10. Pipeline Integration and Polish | 0/1 | Not started | - |
