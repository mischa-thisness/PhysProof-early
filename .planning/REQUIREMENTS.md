# Requirements: PhysProof Paradigm Page

**Defined:** 2026-04-03
**Core Value:** Every claim on the page must be backed by live codebase data -- the page IS the evidence for the methodology it describes.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### Data Pipeline

- [x] **DATA-01**: Python extraction script produces a single `paradigm-data.json` from sorry-db, contagion-db, validation files, and axiom traces
- [x] **DATA-02**: Extraction script computes trust hierarchy (L0-L5 declaration counts, per-level breakdowns)
- [x] **DATA-03**: Extraction script computes empirical coverage (physics nodes with/without TestablePrediction paths, coverage percentage)
- [x] **DATA-04**: Extraction script extracts validation results (experiment name, theoretical bound, measured value, uncertainty, pass/fail, reference)
- [x] **DATA-05**: Extraction script computes axiom health (sorry counts, contagion chain count, True placeholder count, sorry'd instance count, per-declaration details)
- [x] **DATA-06**: Extraction script extracts sorry-count-over-time from session journals for sparkline
- [x] **DATA-07**: Pre-computed JSON pushed to single `paradigm-data` KV key (~50-80KB) during `make end` via push-dashboard.sh
- [x] **DATA-08**: Data freshness timestamp included in JSON and displayed prominently on page

### Trust Hierarchy

- [x] **TRUST-01**: Visual L0-L5 trust hierarchy showing Lean kernel, Mathlib, physics hypotheses, theorems, experimental data, validation levels
- [x] **TRUST-02**: Each trust level shows declaration count and can be drilled down to list actual declarations
- [x] **TRUST-03**: Scrollytelling sticky pyramid that builds layer-by-layer as reader scrolls through each level's narrative explanation
- [x] **TRUST-04**: Confidence gradient color system (kernel-verified green, Mathlib-backed blue-green, sorry'd-with-strategy amber, sorry'd-no-strategy red, contagion-poisoned dark red) applied consistently across all sections

### Empirical Coverage

- [x] **EMP-01**: Validation results table showing all 20+ experiment-vs-theory comparisons with pass/fail status, theoretical bounds, measured values, uncertainty ranges
- [x] **EMP-02**: Every data point links to its source -- .lean file (GitHub URL), experimental paper reference, or database
- [x] **EMP-03**: Empirical coverage map showing which physics nodes connect to TestablePrediction instances and which are UNGROUNDED
- [x] **EMP-04**: Clickable coverage map nodes -- connected nodes trace axiom-to-experiment path, ungrounded nodes show what's needed
- [x] **EMP-05**: "Place your bets" prediction widget -- reader guesses how many of N predictions pass before validation results are revealed
- [x] **EMP-06**: Coverage percentage displayed prominently (X% of physics nodes empirically grounded)

### Axiom Health

- [x] **HEALTH-01**: Dashboard showing live counts -- sorry count, contagion chain count, True placeholder count, sorry'd instance count
- [x] **HEALTH-02**: Each count expandable to show the actual declarations with their status and context
- [ ] **HEALTH-03**: Contagion chain explorer -- click a sorry'd definition and watch the "poison" spread through an animated mini dependency graph
- [x] **HEALTH-04**: Sorry-count sparkline showing elimination trajectory over time from session journal data, hover for session details

### Narrative

- [x] **NAR-01**: Scroll-driven narrative flow explaining "empirically-certified formal physics" woven through the data sections
- [x] **NAR-02**: Research traditions comparison table -- 6 traditions (Popper, van Fraassen, Wightman, de Bruijn, blinded analysis, bootstrap) showing what each contributes and how PhysProof synthesizes them
- [x] **NAR-03**: Each tradition row links to live data on the page proving PhysProof implements that tradition
- [x] **NAR-04**: Progressive disclosure -- expand/collapse on all data sections, hover for context, details-on-demand
- [x] **NAR-05**: Inline annotated Lean code snippets -- 3-5 representative examples showing what formally verified physics actually looks like (proved theorem, sorry'd theorem with docs, validation file)

### Infrastructure

- [x] **INFRA-01**: `/paradigm` route in Cloudflare Worker serving the page
- [x] **INFRA-02**: `/api/paradigm` endpoint returning paradigm-data JSON from KV
- [x] **INFRA-03**: Navigation link in main dashboard nav (5th tab: graph, live, journals, data, paradigm)
- [x] **INFRA-04**: Loading skeleton shown during KV fetch
- [x] **INFRA-05**: Responsive layout -- mobile-first, degrades gracefully (scrollytelling to static on small screens)
- [x] **INFRA-06**: Dark/light theme matching using existing CSS custom properties
- [x] **INFRA-07**: Page integrated into push-dashboard.sh sync pipeline

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Enhanced Interactivity

- **V2-01**: Animated page-level transitions between paradigm sections
- **V2-02**: Keyboard navigation for all interactive elements
- **V2-03**: URL deep-linking to specific sections/declarations

### Data Enrichment

- **V2-04**: Automated data ingestion from PDG/NIST databases (replace hardcoded validation data)
- **V2-05**: LLM adversarial review reports displayed inline
- **V2-06**: Hypothesis tracking -- which validations support which physics hypotheses, confidence accumulation

### Accessibility

- **V2-07**: Full WCAG AAA compliance audit
- **V2-08**: Screen reader optimized interactive elements

## Out of Scope

| Feature | Reason |
|---------|--------|
| Tutorial mode / guided walkthrough | Page explains paradigm, doesn't teach Lean. 10x maintenance cost |
| Gamification (badges, points) | Signals lack of confidence in content. One exception: prediction widget |
| 3D / WebGL visualizations | Breaks mobile, excludes screen readers, wrong for 2D data |
| Real-time WebSocket updates | Data changes per session (4-8hr), not per second. Over-engineering |
| Social sharing / commenting | Hypothesis annotation layer exists for team. GitHub for discussion |
| Per-user personalization | All readers need the same explanation. No accounts needed |
| Full sandbox simulation | Can't meaningfully "play with" Lean proofs without type theory knowledge |
| PDF export | Page is interactive; PDF loses the value |
| Observable Plot / heavy chart libraries | ESM incompatible, wrong abstraction, D3 covers everything |
| Editable data | Breaks "page IS evidence" principle. Read-only from pipeline |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| DATA-01 | Phase 1 | Complete |
| DATA-02 | Phase 1 | Complete |
| DATA-03 | Phase 1 | Complete |
| DATA-04 | Phase 1 | Complete |
| DATA-05 | Phase 1 | Complete |
| DATA-06 | Phase 1 | Complete |
| DATA-07 | Phase 2 | Complete |
| DATA-08 | Phase 1 | Complete |
| TRUST-01 | Phase 4 | Complete |
| TRUST-02 | Phase 4 | Complete |
| TRUST-03 | Phase 9 | Complete |
| TRUST-04 | Phase 3 | Complete |
| EMP-01 | Phase 5 | Complete |
| EMP-02 | Phase 5 | Complete |
| EMP-03 | Phase 8 | Complete |
| EMP-04 | Phase 8 | Complete |
| EMP-05 | Phase 9 | Complete |
| EMP-06 | Phase 5 | Complete |
| HEALTH-01 | Phase 7 | Complete |
| HEALTH-02 | Phase 7 | Complete |
| HEALTH-03 | Phase 9 | Pending |
| HEALTH-04 | Phase 7 | Complete |
| NAR-01 | Phase 6 | Complete |
| NAR-02 | Phase 6 | Complete |
| NAR-03 | Phase 6 | Complete |
| NAR-04 | Phase 6 | Complete |
| NAR-05 | Phase 6 | Complete |
| INFRA-01 | Phase 2 | Complete |
| INFRA-02 | Phase 2 | Complete |
| INFRA-03 | Phase 2 | Complete |
| INFRA-04 | Phase 3 | Complete |
| INFRA-05 | Phase 3 | Complete |
| INFRA-06 | Phase 3 | Complete |
| INFRA-07 | Phase 10 | Complete |

**Coverage:**
- v1 requirements: 34 total
- Mapped to phases: 34
- Unmapped: 0

---
*Requirements defined: 2026-04-03*
*Last updated: 2026-04-03 after roadmap creation*
