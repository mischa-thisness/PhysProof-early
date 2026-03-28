# Requirements: PhysProof Data Verifier

**Defined:** 2026-03-26
**Core Value:** Prove that formal mathematics predicts reality -- every theorem linked to real experimental data, accessible to anyone with curiosity.

## v1 Requirements

### Lean Validation Module

- [x] **LEAN-01**: `Measurement` structure encoding rational value +/- uncertainty with `Set.Icc` interval
- [x] **LEAN-02**: `consistentWith` predicate proving measurement interval is subset of theoretical bound
- [x] **LEAN-03**: Uncertainty propagation for addition, subtraction, and scalar multiplication
- [x] **LEAN-04**: Falsifiability pattern -- if measurement violates bound, theory is falsified (contrapositive)
- [x] **LEAN-05**: Bell/CHSH experimental data encoded (Hensen 2015, Aspect 1982, Giustina 2015, Shalm 2015)
- [x] **LEAN-06**: `hensen_consistent_with_qm` -- Hensen 2015 S=2.42+/-0.20 is consistent with Tsirelson bound 2*sqrt(2)
- [x] **LEAN-07**: `hensen_violates_lhv` -- Hensen 2015 S=2.42+/-0.20 violates classical bound S<=2
- [ ] **LEAN-08**: Bekenstein bound validation with black hole entropy data (Sgr A*, M87*)
- [x] **LEAN-09**: Spectral theory validation -- hydrogen transition predictions vs CODATA measurements
- [x] **LEAN-10**: `TestablePrediction` typeclass for reusable theory-vs-experiment pattern

### Data Pipeline (Cloudflare Worker + KV)

- [x] **DATA-01**: Server-side fetching from PDG API for particle masses and coupling constants
- [x] **DATA-02**: Server-side fetching from NIST/CODATA for fundamental constants
- [x] **DATA-03**: KV caching with tiered TTLs (30d PDG, 90d CODATA, 7d HEPData)
- [x] **DATA-04**: Client-triggered refresh for specific datasets with loading states
- [x] **DATA-05**: Fallback to bundled data when APIs are unavailable
- [x] **DATA-06**: `/api/data/:dataset` endpoint returning structured JSON for each dataset

### Narrative Journey (Guided Experience)

- [x] **NAR-01**: 4+ claim cards (mass gap, Bell nonlocality, Bekenstein, spectral theory) each with theorem -> proof -> prediction -> experiment -> verdict flow
- [x] **NAR-02**: Scrollytelling progression through each claim using Scrollama.js
- [x] **NAR-03**: Expandable Lean proof snippets with KaTeX-rendered mathematics
- [x] **NAR-04**: Experimental data points appearing with animated transitions as user scrolls
- [x] **NAR-05**: Verdict display -- green checkmark with "Nature obeys the bound. Lean proved it. Experiments confirm it."
- [x] **NAR-06**: Accessible to a curious non-physicist -- plain language explanations alongside formal statements

### Data Explorer (Drill-Down)

- [x] **EXP-01**: Dataset browser -- click any dataset (PDG, Bell, Lattice QCD, etc.) to see all measurements
- [x] **EXP-02**: Each measurement links to its Lean proof module and shows formal status
- [x] **EXP-03**: Cross-reference panel showing which theorems a measurement validates
- [x] **EXP-04**: Live API refresh button per dataset with visual loading/success/error states
- [x] **EXP-05**: Toggle between narrative mode and explorer mode

### Live Computation

- [x] **LIVE-01**: Fetch latest PDG values and compute whether they fall within Lean-proved bounds in real time
- [x] **LIVE-02**: Visual comparison: formal bound (from Lean) vs live measurement (from API) with pass/fail indicator
- [x] **LIVE-03**: Timestamp showing when data was last fetched and from which source

### Contradiction Detector

- [x] **CTR-01**: "What if this measurement violated the bound?" -- show cascading theorem failures
- [x] **CTR-02**: D3.js dependency graph visualization with progressive BFS ripple animation (100-200ms per hop)
- [x] **CTR-03**: Human-impact summary at end of cascade ("the mass of your body depends on this gap existing")
- [x] **CTR-04**: Interactive -- user can hypothetically adjust a measurement value and see what breaks

### Historical Timeline

- [x] **TIME-01**: Timeline showing when each theorem was mathematically proved vs when experiment confirmed it
- [x] **TIME-02**: Highlight predictions that came decades before confirmation (e.g., Dirac 1928 -> positron 1932)
- [x] **TIME-03**: PhysProof formalization dates overlaid -- "and now it's formally verified in Lean4"

### Scientific Visualizations

- [x] **VIZ-01**: D3.js force-directed subgraph for theorem dependencies within each claim
- [x] **VIZ-02**: Animated proof-to-data pipeline flow (4-stage: Theorem -> Prediction -> Measurement -> Verdict)
- [x] **VIZ-03**: Uncertainty visualization -- error bars, confidence intervals on measurement points
- [x] **VIZ-04**: Mass gap pipeline visualization (7-step lattice QCD -> continuum flow) with interactive steps

### Accessibility & Polish

- [ ] **A11Y-01**: Semantic HTML with ARIA roles for all interactive elements
- [ ] **A11Y-02**: Keyboard navigation for all interactive features
- [ ] **A11Y-03**: Data table fallbacks for screen readers
- [ ] **A11Y-04**: `prefers-reduced-motion` support for all animations
- [ ] **A11Y-05**: Mobile responsive layout (3-col -> 2-col -> 1-col)

## v2 Requirements

### Advanced Lean Validation

- **LEAN-V2-01**: Prediction derivation -- derive Rydberg constant from hydrogen Hamiltonian formal structure
- **LEAN-V2-02**: Multiplication uncertainty propagation (delta(a*b) = |a|*delta(b) + |b|*delta(a) + delta(a)*delta(b))
- **LEAN-V2-03**: Connection to `CertifiedApproximation.lean` -- bridge computed predictions to experimental data
- **LEAN-V2-04**: Lattice QCD mass gap data validation (glueball mass ~ 1.71 GeV)

### Advanced Visualization

- **VIZ-V2-01**: Feynman diagram rendering for QFT claims
- **VIZ-V2-02**: Lattice grid visualization showing Wilson loops and confinement
- **VIZ-V2-03**: 3D Bloch sphere for quantum state visualization

### Advanced Data

- **DATA-V2-01**: INSPIRE-HEP integration for literature cross-references with citation counts
- **DATA-V2-02**: GWOSC gravitational wave event data integration
- **DATA-V2-03**: Automated data freshness alerts when APIs publish updates

## Out of Scope

| Feature | Reason |
|---------|--------|
| Statistical hypothesis testing (p-values) | Orthogonal to formal verification; would add complexity without mathematical certainty |
| Floating-point arithmetic in Lean | Unsound; violates PhysProof's correctness guarantee. Use rational throughout |
| `Decidable` for real comparisons | Impossible in Mathlib; use Prop-valued statements proved by tactics |
| Automatic unit conversion framework | Premature abstraction; manually convert to natural units |
| `native_decide` for real comparisons | Requires external ComputableReal dependency; use squaring trick instead |
| General numerical integration in Lean | Far beyond scope; use `CertifiedApprox` for specific values |
| Live Lean server for proof interaction | Requires server-side Lean process; use pre-computed proof states in KV instead |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| LEAN-01 | Phase 1 | Complete |
| LEAN-02 | Phase 1 | Complete |
| LEAN-03 | Phase 1 | Complete |
| LEAN-04 | Phase 1 | Complete |
| LEAN-05 | Phase 2 | Complete |
| LEAN-06 | Phase 2 | Complete |
| LEAN-07 | Phase 2 | Complete |
| LEAN-08 | Phase 3 | Pending |
| LEAN-09 | Phase 3 | Complete |
| LEAN-10 | Phase 4 | Complete |
| DATA-01 | Phase 5, Plan 1 | Complete |
| DATA-02 | Phase 5, Plan 1 | Complete |
| DATA-03 | Phase 5, Plan 1 | Complete |
| DATA-04 | Phase 5 | Complete |
| DATA-05 | Phase 5, Plan 1 | Complete |
| DATA-06 | Phase 5, Plan 1 | Complete |
| NAR-01 | Phase 6 | Complete |
| NAR-02 | Phase 6 | Complete |
| NAR-03 | Phase 6 | Complete |
| NAR-04 | Phase 6 | Complete |
| NAR-05 | Phase 6 | Complete |
| NAR-06 | Phase 6 | Complete |
| VIZ-01 | Phase 7 | Complete |
| VIZ-02 | Phase 7 | Complete |
| VIZ-03 | Phase 7 | Complete |
| EXP-01 | Phase 8 | Complete |
| EXP-02 | Phase 8 | Complete |
| EXP-03 | Phase 8 | Complete |
| EXP-04 | Phase 8 | Complete |
| EXP-05 | Phase 8 | Complete |
| LIVE-01 | Phase 9 | Complete |
| LIVE-02 | Phase 9 | Complete |
| LIVE-03 | Phase 9 | Complete |
| CTR-01 | Phase 10 | Complete |
| CTR-02 | Phase 10 | Complete |
| CTR-03 | Phase 10 | Complete |
| CTR-04 | Phase 10 | Complete |
| TIME-01 | Phase 11 | Complete |
| TIME-02 | Phase 11 | Complete |
| TIME-03 | Phase 11 | Complete |
| VIZ-04 | Phase 12 | Complete |
| A11Y-01 | Phase 13 | Pending |
| A11Y-02 | Phase 13 | Pending |
| A11Y-03 | Phase 13 | Pending |
| A11Y-04 | Phase 13 | Pending |
| A11Y-05 | Phase 13 | Pending |

**Coverage:**
- v1 requirements: 46 total
- Mapped to phases: 46
- Unmapped: 0

---
*Requirements defined: 2026-03-26*
*Last updated: 2026-03-26 after roadmap creation (13 phases)*
