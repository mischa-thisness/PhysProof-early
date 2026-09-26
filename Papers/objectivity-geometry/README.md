# Objectivity Costs Geometry

**Status:** V1.2 · 2026-09-25 · LIVE
**Slug / URL:** `/objectivity-geometry` → physproof.thisness.us/objectivity-geometry
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`)

## Thesis

Quantum Darwinism's redundancy R_δ counts how many observers can independently
learn a system's pointer state from disjoint environment fragments; the
Bekenstein bound caps the entropy a bounded region can hold. Composed — in
Lean 4, kernel-checked, zero new axioms — they give the **objectivity bound**:

    R_δ · (1−δ) · S(ρ_S) ≤ 2·(2πRE),   i.e.   R_δ ≤ 4πRE / ((1−δ)·S(ρ_S))

Only finitely many observers can independently know a fact inside a bounded
region of spacetime, and the ceiling is geometric — the richer the fact, the
fewer its possible independent witnesses.

- **The constant is sharp, and it is the quantum/classical divide (V1.0, s845):**
  a two-Bell-pair witness attains 2NL with equality at δ = 0
  (`bellPair_saturates_capacity`; no c < 2 is provable over the bound's
  hypothesis class, `capacity_constant_lt_two_fails`), while the Holevo
  classicality premise — true for cq states, hence for the spectrum-broadcast
  regime objectivity actually lives in — provably halves the bound:
  R_δ ≤ 2πRE/((1−δ)·S). The divide is a theorem pair
  (`broadcastQubit_holevo` with equality vs `bellPair_not_classical` at {0}).
- **Discrete twin over causal sets:** record-holders of an event inject into
  its causal future; two spacelike record-holders force a strict common cause.
- **Emergence chain:** objectivity composed with Jacobson's Clausius route to
  the Einstein equations at honest **composition, not derivation** grade (the
  Clausius-from-records middle is an explicitly held field).
- **First witnesses:** the GHZ broadcast (s841) and two Bell pairs (s845) are
  the first and second `QDarwinismSetup` instances in the tree; the first
  candidate oracle assignment was caught *unrealizable by any quantum state*
  (the satisfiable-vs-realizable honesty axis).

Premises (hAL / hcap / hBek / hHolevo) are named binders, never smuggled; the
headline chains carry `assert_pure_kernel` guards.

## Lean anchors (built clean against the full library)

| File | Content |
|------|---------|
| `Foundations/QuantumDarwinism/ObjectivityBound.lean` | capacity + geometric + closed-form bounds, GHZ witness (s841–842) |
| `Foundations/QuantumDarwinism/ObjectivitySharpness.lean` | sharpness both ways: Bell-pair saturation, c < 2 refuted, classical halving, divide pair (s845) |
| `Foundations/QuantumDarwinism/CausalRecords.lean` | discrete twin over causal sets |
| `Foundations/QuantumDarwinism/EmergenceChain.lean` | classicality→gravity composition chain |
| `Validation/QuantumInfo/QuantumDarwinismTest.lean` | Chen et al. 2019 fidelities as ℚ Measurements + Popper falsifier |

## Figures (3 hand-authored inline SVGs)

1. Fig. 1 — mutual-information plateau (GHZ exact; 2025 experiment ≈1.83·S) + the bounded-region observer ceiling
2. Fig. 2 — causal-diamond probe + the compiled classicality→gravity chain (open middle labeled as a field)
3. Fig. 3 (V1.0) — the two extremal profiles (plateau vs linear) + the factor-2 divide, theorem-paired

## Publishing

HTML-first (no TeX pipeline); figures are inline SVG in `index.html`, so there
is no `figures/` directory. `refs.bib` is the citation ledger for the inline
citations. Bundler `scripts/bundle-objectivity-geometry-paper.js` →
`dashboard/src/assets/objectivity-geometry-paper.js`; route
`/objectivity-geometry` in `dashboard/src/index.js` (registered s843).
Re-run the bundler after every `index.html` edit, then `make deploy`.

## Version history

- **V1.2** (2026-09-25, Lean s912, text s913) — non-claim 3 (§6) carries the
  region-capacity witness (`hBek_dualRail`, `dualRail_objectivity`, RegionCapacity.lean),
  the regime disclosure that the geometry does not bind there
  (`dualRail_geometry_not_binding`), and the counter-model: confinement alone does not
  imply hBek (`singleRail_dilute_breaks`); the single-rail regime is hBek restated
  (`singleRail_hBek_all_iff_regime`). No theorem row, grade or other non-claim changed.
- **V1.1** (2026-08-16, post-s848, on Mischa's request) — readability &
  significance revision; no mathematical content changed. New §1 (why quantum
  Darwinism matters: intersubjectivity half of the measurement problem,
  Riedel–Zurek everyday-redundancy numbers, Brandão–Piani–Horodecki
  genericity), five "In plain terms" boxes (aware-sun convention), §8
  four-platform experimental survey (Ciampini 2018 + Unden 2019 in prose;
  Measurement discipline unchanged), new §9 back-of-envelope scale section
  (desk ceiling ≈3×10²⁶ knowers/bit-fact; capacity-filling facts admit ≤1
  knower; Schwarzschild identity as units check). Sections renumbered 1–10
  (old §2b → §4, §4b → §7). refs.bib +6 verified entries.
- **V1.0** (2026-08-16) — sharp-constant section §2b (now §4) + Fig. 3 folded in from
  s845 `ObjectivitySharpness.lean`, per `prop-2026-08-16-001` (approved by
  Mischa); structural parity (this README, refs.bib, papers-index entry).
- **V0.2** (2026-08-15, s843) — two figures, two-axis literature sweep,
  dashboard route + glossary registration.
- **V0.1** (2026-08-15, s841–842) — initial draft from the landed Lean anchors.
