# PhysProof Data Verifier

## Vision
Build a full-stack experimental physics validation module for PhysProof that proves the validity of formal theorems against real experimental data. The module connects Lean4 formal proofs to measurements from CERN, LIGO, loophole-free Bell tests, lattice QCD, and precision spectroscopy — creating a living bridge between mathematical certainty and physical reality.

## Identity
"M-Claude@thisness.us : Love for all being"

## What We're Building

### Three Layers
1. **Lean Validation Module** (`PhysProof/Validation/`) — Formal theorems proving experimental measurements are consistent with proved bounds, with uncertainty propagation, prediction derivation, and falsifiability statements
2. **Data Pipeline** (Cloudflare Worker + KV) — Hybrid server-side caching + client-side refresh for live physics data from PDG, HEPData, and INSPIRE-HEP APIs
3. **Interactive Dashboard** (`/data` route) — Guided narrative journey through 4+ major physics claims, with drill-down data explorer, D3-style visualizations, animated proof-to-data flows, contradiction detector, and historical timeline

### User Experience
- **Default**: Guided narrative — walk through claims (mass gap, Bell nonlocality, Bekenstein bound, spectral theory), each with theorem → proof sketch → prediction → experiment → verdict
- **Drill-down**: Click any claim → full dataset explorer with live API queries, cross-references, Lean source viewer
- **Explore mode**: Toggle to free-form browsing across all datasets and theorems

### The "Whoa" Moments
- **Live computation**: Fetch latest PDG values, compute whether they fall within Lean-proved bounds, show the result in real time
- **Animated proof-to-data flow**: Visual animation showing formal proof → testable prediction → experimental data points appearing
- **Contradiction detector**: "If this measurement violated the bound, here's what breaks: quantum mechanics, 47 theorems, the mass of your body"
- **Historical timeline**: Show when each theorem was proved vs when experiment confirmed it — some predictions came DECADES before confirmation

### Audiences (all three, with layers of depth)
- **Curious person**: "Millennium Prize Problem" → beautiful narrative → understands why math predicts reality
- **Math/CS person**: Lean proofs, formal structure, type signatures → sees how formal verification meets physics
- **Physicist**: Raw data, lattice QCD pipeline, uncertainty propagation → sees their experiments in formal dress

## What Already Exists
- `/data` route with 5 bundled datasets (40+ measurements), 7-step mass gap pipeline, 4 claims with proof progress
- `PhysProof/Foundations/PhysicalConstants.lean` — type-safe constants in natural units
- 40+ Lean modules covering spectral theory, Bell theorem (sorry-free), Bekenstein bound, lattice QCD pipeline
- Full dashboard infrastructure (Cloudflare Worker, KV store, live feed, graph view)
- 1,159-line styling module (`dashboard/src/styles/data.js`)

## Technical Stack
- **Lean4** + Mathlib v4.29.0-rc6
- **Cloudflare Workers** (dashboard backend)
- **Cloudflare KV** (data caching)
- **D3.js** or Canvas API (scientific visualizations)
- **PDG API**, **HEPData API**, **INSPIRE-HEP API** (live physics data)

## Success Criteria
- Every physics claim links to both a Lean proof AND real experimental data
- Live API data refreshes and validates against formal bounds
- The contradiction detector shows cascading failures when bounds are hypothetically violated
- A curious non-physicist can walk through the narrative and understand why formal math predicts reality
- A physicist sees their experimental data faithfully represented with proper uncertainties
- `lake build` passes with new validation theorems
