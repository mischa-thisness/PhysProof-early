# Roadmap: PhysProof Data Verifier

## Overview

This roadmap delivers a full-stack experimental physics validation module for PhysProof. It starts with Lean4 formal infrastructure (Measurement types, consistency proofs, falsifiability patterns), builds the Bell test showcase as the first dramatic demonstration, extends to Bekenstein and spectral theory, then constructs the data pipeline and interactive dashboard layer-by-layer: narrative journey first (the default experience), then data explorer, live computation, contradiction detector, historical timeline, and scientific visualizations. Accessibility is woven throughout with a dedicated polish phase at the end.

The Lean validation module must exist before the dashboard can reference it. The data pipeline must exist before live computation works. The narrative journey is the default view and comes before the explorer. Bell test comes before Bekenstein (algebraic bounds before pi bounds). The contradiction detector and timeline can run in parallel.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: Lean Core Infrastructure** - Measurement structure, consistency predicates, uncertainty propagation, falsifiability patterns
- [ ] **Phase 2: Bell Test Showcase** - Encode 4 loophole-free Bell experiments and prove QM consistency + LHV violation
- [ ] **Phase 3: Bekenstein & Spectral Validation** - Black hole entropy and hydrogen spectral line validation against formal bounds
- [ ] **Phase 4: TestablePrediction Generalization** - Typeclass abstracting the theory-vs-experiment pattern from concrete examples
- [ ] **Phase 5: Data Pipeline** - Server-side API fetching, KV caching, client-triggered refresh, fallback to bundled data (1/2 plans complete)
- [ ] **Phase 6: Narrative Journey** - Guided scrollytelling through 4+ physics claims with proof sketches, data, and verdicts
- [ ] **Phase 7: Core Scientific Visualizations** - D3.js theorem dependency graphs, animated proof-to-data flow, uncertainty error bars
- [ ] **Phase 8: Data Explorer** - Drill-down dataset browser with Lean proof links, cross-references, and mode toggle
- [ ] **Phase 9: Live Computation** - Real-time PDG value fetching with Lean-proved bound comparison and pass/fail indicators
- [x] **Phase 10: Contradiction Detector** - "What if this violated the bound?" cascading failure visualization with D3.js ripple (completed 2026-03-28)
- [x] **Phase 11: Historical Timeline** - When theorems were proved vs when experiments confirmed them, with PhysProof overlay (completed 2026-03-28)
- [x] **Phase 12: Mass Gap Pipeline Visualization** - Interactive 7-step lattice QCD to continuum flow with drill-down steps (completed 2026-03-28)
- [x] **Phase 13: Accessibility & Polish** - Semantic HTML, ARIA roles, keyboard navigation, reduced motion, responsive layout (completed 2026-03-28)

## Phase Details

### Phase 1: Lean Core Infrastructure
**Goal**: Users can define experimental measurements with uncertainties and formally prove whether they are consistent with theoretical bounds
**Depends on**: Nothing (first phase)
**Requirements**: LEAN-01, LEAN-02, LEAN-03, LEAN-04
**Success Criteria** (what must be TRUE):
  1. `lake build PhysProof.Validation.Measurement` succeeds with zero errors
  2. A `Measurement` structure exists with rational value, uncertainty, and a proof that uncertainty is nonneg
  3. `consistentWith` predicate can be used to state "measurement interval is contained in theoretical bound" and a simple example compiles
  4. Uncertainty propagation for addition and scalar multiplication produces correct wider intervals (verified by `example` proofs)
  5. `Falsifiable` pattern exists: given a consistency theorem, the contrapositive "violation implies theory is wrong" can be stated and proved
**Plans:** 2 plans
Plans:
- [x] 01-01-PLAN.md -- Measurement structure with interval construction and uncertainty propagation (LEAN-01, LEAN-03)
- [x] 01-02-PLAN.md -- Consistency predicate, falsifiability pattern, and file registration (LEAN-02, LEAN-04)

### Phase 2: Bell Test Showcase
**Goal**: The first dramatic demonstration -- four real Bell test experiments are encoded in Lean and formally proved consistent with quantum mechanics while violating local hidden variables
**Depends on**: Phase 1
**Requirements**: LEAN-05, LEAN-06, LEAN-07
**Success Criteria** (what must be TRUE):
  1. `lake build PhysProof.Validation.BellTest` succeeds with zero errors
  2. Hensen 2015 (S=2.42 +/- 0.20), Aspect 1982, Giustina 2015, and Shalm 2015 measurements exist as `Measurement` definitions with cited docstrings
  3. `hensen_consistent_with_qm` theorem compiles: Hensen measurement interval is subset of [0, 2*sqrt(2)] using the squaring trick
  4. `hensen_violates_lhv` theorem compiles: Hensen measurement lower bound exceeds 2 (pure rational arithmetic)
  5. At least one additional experiment (Aspect or Giustina) has both consistency and violation proofs
**Plans:** 1 plan
Plans:
- [x] 02-01-PLAN.md -- Generic lemmas, four experiment definitions, per-experiment proofs, falsification chain (LEAN-05, LEAN-06, LEAN-07)

### Phase 3: Bekenstein & Spectral Validation
**Goal**: Extend experimental validation beyond Bell tests to black hole entropy bounds and hydrogen spectral line predictions
**Depends on**: Phase 1
**Requirements**: LEAN-08, LEAN-09
**Success Criteria** (what must be TRUE):
  1. `lake build PhysProof.Validation.BekensteinTest` succeeds with zero errors
  2. Sgr A* and/or M87* black hole entropy measurements are encoded as `Measurement` values (in natural units)
  3. A theorem proves the encoded entropy measurements are consistent with the Bekenstein bound S <= 2*pi*R*E using pi comparison infrastructure
  4. Hydrogen transition frequency data from CODATA is encoded and compared against spectral theory predictions
  5. The pi bounds used are tight (using `pi_gt_three` / tighter bounds), not weakened approximations
**Plans:** 2 plans
Plans:
- [ ] 03-01-PLAN.md -- BekensteinTest.lean: black hole saturation proofs with Sgr A* and M87* EHT data (LEAN-08)
- [x] 03-02-PLAN.md -- SpectralTest.lean: Rydberg formula, energy ratio E_2/E_1 = 1/4, 1S-2S consistency (LEAN-09)

### Phase 4: TestablePrediction Generalization
**Goal**: A reusable typeclass pattern emerges from the concrete Bell and Bekenstein examples, enabling any future theory-vs-experiment validation to follow the same structure
**Depends on**: Phase 2, Phase 3
**Requirements**: LEAN-10
**Success Criteria** (what must be TRUE):
  1. `TestablePrediction` typeclass exists with `theoreticalBound`, `measurement`, and `isConsistent` fields
  2. Both `BellTest` and `BekensteinTest` instantiate `TestablePrediction` and the instances compile
  3. A generic `falsify` theorem works across all `TestablePrediction` instances (proved once, used everywhere)
**Plans:** 1 plan
Plans:
- [x] 04-01-PLAN.md -- TestablePrediction typeclass, instances in BellTest/BekensteinTest/SpectralTest, generic falsify (LEAN-10)

### Phase 5: Data Pipeline
**Goal**: The Cloudflare Worker can fetch live physics data from external APIs, cache it in KV with tiered TTLs, and serve structured JSON to the dashboard client
**Depends on**: Nothing (parallel with Lean phases, but must complete before Phase 9)
**Requirements**: DATA-01, DATA-02, DATA-03, DATA-04, DATA-05, DATA-06
**Success Criteria** (what must be TRUE):
  1. `/api/data/pdg` endpoint returns structured JSON with particle masses and coupling constants from the PDG API
  2. `/api/data/codata` endpoint returns fundamental constants from NIST/CODATA
  3. Cached responses are served from KV on subsequent requests (observable via response headers or timing)
  4. When external APIs are unreachable, bundled fallback data is returned (testable by blocking the upstream URL)
  5. Client can trigger a refresh for a specific dataset and see loading/success/error states
**Plans**: 2 (1 complete, 1 pending)
**UI hint**: yes

### Phase 6: Narrative Journey
**Goal**: A curious non-physicist can walk through 4+ physics claims and understand why formal math predicts reality, seeing theorem to proof sketch to prediction to experiment to verdict for each claim
**Depends on**: Phase 2 (Bell test Lean proofs must exist to reference), Phase 5 (data pipeline for live data)
**Requirements**: NAR-01, NAR-02, NAR-03, NAR-04, NAR-05, NAR-06
**Success Criteria** (what must be TRUE):
  1. Loading `/data` shows a guided narrative with at least 4 claim cards (mass gap, Bell nonlocality, Bekenstein, spectral theory)
  2. Scrolling through a claim progresses through 5 stages: theorem statement, proof sketch, testable prediction, experimental data, verdict
  3. Lean proof snippets expand on click and render math with KaTeX
  4. Experimental data points appear with animated transitions as the user scrolls into the experiment section
  5. Each verdict displays a clear pass/fail indicator with a plain-language explanation accessible to non-physicists
**Plans:** 1/2 plans executed
Plans:
- [x] 06-01-PLAN.md -- Narrative CSS + HTML structure + Scrollama init + interactive behavior (NAR-01, NAR-02, NAR-03, NAR-04, NAR-05, NAR-06)
- [x] 06-02-PLAN.md -- Smoke test extension + visual verification checkpoint (NAR-01, NAR-02, NAR-03, NAR-04, NAR-05, NAR-06)
**UI hint**: yes

### Phase 7: Core Scientific Visualizations
**Goal**: Interactive D3.js visualizations bring the formal structure to life -- theorem dependency graphs, animated proof-to-data pipelines, and proper uncertainty visualization with error bars
**Depends on**: Phase 6 (visualizations embed within the narrative)
**Requirements**: VIZ-01, VIZ-02, VIZ-03
**Success Criteria** (what must be TRUE):
  1. Each claim card contains a force-directed D3.js subgraph showing which theorems support the claim
  2. An animated 4-stage pipeline (Theorem -> Prediction -> Measurement -> Verdict) plays when the user scrolls to the proof-to-data section
  3. Measurement data points render with proper error bars showing the uncertainty interval
  4. All visualizations are interactive (hoverable nodes, clickable for detail) not static images
**Plans:** 2 plans
Plans:
- [x] 07-01-PLAN.md -- D3 CDN integration + force-directed theorem dependency subgraphs (VIZ-01)
- [x] 07-02-PLAN.md -- Pipeline animation + uncertainty error bars + smoke test extension (VIZ-02, VIZ-03)
**UI hint**: yes

### Phase 8: Data Explorer
**Goal**: Users who want to go deeper can toggle from narrative mode to a full dataset browser, seeing every measurement linked to its Lean proof and cross-referenced with related theorems
**Depends on**: Phase 5 (data pipeline), Phase 6 (narrative as default, explorer as alternate)
**Requirements**: EXP-01, EXP-02, EXP-03, EXP-04, EXP-05
**Success Criteria** (what must be TRUE):
  1. A visible toggle switches between narrative mode and explorer mode
  2. Explorer mode shows a browsable list of all datasets (PDG, Bell experiments, Lattice QCD, CODATA)
  3. Clicking a dataset shows all measurements, each linking to its Lean proof module with formal status (proved/sorry)
  4. A cross-reference panel shows which theorems a selected measurement validates
  5. Each dataset has a refresh button that triggers a live API fetch with visual loading/success/error feedback
**Plans:** 1 plan
Plans:
- [x] 08-01-PLAN.md -- Mode toggle, explorer layout with collapsible datasets, cross-reference panel, Lean proof links (EXP-01, EXP-02, EXP-03, EXP-04, EXP-05)
**UI hint**: yes

### Phase 9: Live Computation
**Goal**: The dashboard fetches the latest PDG values in real time, computes whether they fall within Lean-proved bounds, and shows the result with a clear pass/fail indicator and data provenance
**Depends on**: Phase 5 (data pipeline must serve live data), Phase 4 (Lean bounds must be defined)
**Requirements**: LIVE-01, LIVE-02, LIVE-03
**Success Criteria** (what must be TRUE):
  1. The dashboard fetches current PDG values and displays them alongside Lean-proved theoretical bounds
  2. A visual comparison shows formal bound (from Lean) vs live measurement (from API) with a green/red pass/fail indicator
  3. A timestamp shows when data was last fetched and from which source (PDG, CODATA, or bundled fallback)
**Plans:** 1 plan
Plans:
- [x] 09-01-PLAN.md -- Formal bounds definition, client-side validation logic, live validation panel with pass/fail indicators and provenance timestamps (LIVE-01, LIVE-02, LIVE-03)
**UI hint**: yes

### Phase 10: Contradiction Detector
**Goal**: Users can ask "what if this measurement violated the bound?" and see a cascading ripple of theorem failures, ending with a human-impact summary
**Depends on**: Phase 7 (D3.js visualization infrastructure), Phase 6 (narrative context)
**Requirements**: CTR-01, CTR-02, CTR-03, CTR-04
**Success Criteria** (what must be TRUE):
  1. Clicking "What if this violated the bound?" on any claim launches the contradiction detector
  2. A D3.js dependency graph shows theorems lighting up in BFS order with 100-200ms delay between hops
  3. After the cascade completes, a human-impact summary appears ("the mass of your body depends on this gap existing")
  4. Users can interactively adjust a measurement value with a slider and see the cascade update in response
**Plans:** 1/1 plans complete
Plans:
- [x] 10-01-PLAN.md -- Contradiction detector engine, D3 BFS cascade visualization, interactive slider, human-impact summaries, smoke test (CTR-01, CTR-02, CTR-03, CTR-04)
**UI hint**: yes

### Phase 11: Historical Timeline
**Goal**: Users see when each theorem was mathematically proved vs when experiment confirmed it, revealing that some predictions came decades before confirmation
**Depends on**: Phase 6 (narrative context for timeline placement)
**Requirements**: TIME-01, TIME-02, TIME-03
**Success Criteria** (what must be TRUE):
  1. A horizontal timeline shows theorem-proved dates and experiment-confirmed dates as distinct markers
  2. Predictions that preceded confirmation by decades are visually highlighted (e.g., Dirac 1928 -> positron 1932)
  3. PhysProof formalization dates are overlaid on the timeline with a distinct marker style
**Plans:** 1/1 plans complete
Plans:
- [x] 11-01-PLAN.md -- Timeline data, D3 horizontal visualization with theorem/experiment/PhysProof markers, decade-spanning prediction connectors, smoke test (TIME-01, TIME-02, TIME-03)
**UI hint**: yes

### Phase 12: Mass Gap Pipeline Visualization
**Goal**: The 7-step lattice QCD to continuum limit pipeline is interactively visualized, letting users click through each step to understand how the mass gap is established
**Depends on**: Phase 7 (visualization infrastructure)
**Requirements**: VIZ-04
**Success Criteria** (what must be TRUE):
  1. The mass gap pipeline visualization shows all 7 steps from lattice gauge theory to continuum limit
  2. Each step is clickable, expanding to show the Lean module, sorry status, and a plain-language explanation
  3. The flow animates forward, showing how each step feeds the next
**Plans:** 1/1 plans complete
Plans:
- [x] 12-01-PLAN.md -- Interactive pipeline with expand/collapse, D3 flow animation, sorry status, smoke test (VIZ-04)
**UI hint**: yes

### Phase 13: Accessibility & Polish
**Goal**: Every interactive element is accessible via keyboard, screen reader, and mobile device, with reduced-motion support for all animations
**Depends on**: All previous phases (polish pass over completed features)
**Requirements**: A11Y-01, A11Y-02, A11Y-03, A11Y-04, A11Y-05
**Success Criteria** (what must be TRUE):
  1. All interactive elements have ARIA roles and labels (verifiable by running an accessibility audit tool)
  2. Every feature is operable via keyboard alone -- Tab to navigate, Enter to activate, Escape to close
  3. Screen readers receive data table fallbacks for all visualizations (D3 graphs, timelines, pipeline)
  4. All animations respect `prefers-reduced-motion` -- setting the OS preference disables transitions
  5. Layout adapts from 3-column to 2-column to 1-column at standard breakpoints (1200px, 768px)
**Plans:** 0/2 plans complete
Plans:
- [ ] 13-01-PLAN.md -- ARIA roles, labels, keyboard navigation for all data view interactive elements (A11Y-01, A11Y-02)
- [ ] 13-02-PLAN.md -- Screen reader data table fallbacks, prefers-reduced-motion enforcement, responsive breakpoints (A11Y-03, A11Y-04, A11Y-05)
**UI hint**: yes

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 7 -> 8 -> 9 -> 10 -> 11 -> 12 -> 13

Note: Phase 5 (Data Pipeline) can execute in parallel with Phases 1-4 (Lean work). Phases 10 and 11 can execute in parallel.

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Lean Core Infrastructure | 0/2 | Planning complete | - |
| 2. Bell Test Showcase | 0/1 | Planning complete | - |
| 3. Bekenstein & Spectral Validation | 0/2 | Planning complete | - |
| 4. TestablePrediction Generalization | 0/0 | Not started | - |
| 5. Data Pipeline | 0/0 | Not started | - |
| 6. Narrative Journey | 1/2 | In Progress|  |
| 7. Core Scientific Visualizations | 0/2 | Planning complete | - |
| 8. Data Explorer | 0/1 | Planning complete | - |
| 9. Live Computation | 0/1 | Planning complete | - |
| 10. Contradiction Detector | 1/1 | Complete    | 2026-03-28 |
| 11. Historical Timeline | 1/1 | Complete    | 2026-03-28 |
| 12. Mass Gap Pipeline Visualization | 1/1 | Complete    | 2026-03-28 |
| 13. Accessibility & Polish | 0/2 | Complete    | 2026-03-28 |
