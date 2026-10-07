# Frontier Research: Formalization Landscape (April 2026)

Comprehensive survey of six frontier areas for potential integration into PhysProof.
Research conducted via parallel web agents checking all major proof assistants (Lean 4, Coq/Rocq, Isabelle, HOL Light).

**Dated update, 2026-10-06 (Codex).** This is an April survey with historical
estimates, not a current census. OpenAI's
[math release at adc7f12](https://github.com/openai/math/tree/adc7f1241b42e322a6451854ab7e4b4c146bf78a)
changes several absence claims below. The external statements and source
were inspected, not rebuilt here; manuscript headlines can exceed their
selected formal statements. See the audit and action ledger in
`META/openai-math-review-2026-10-06/`. Its real-coordinate Kolmogorov extension
has separately been ported and locally built in
`PhysProof/Analysis/Measure/Kolmogorov.lean`; this does not discharge Minlos.

## Summary Table

| Area | Existing Formalizations | PhysProof Infrastructure | Gap Size | Priority |
|------|------------------------|--------------------------|----------|----------|
| **Constructive QFT 4D** | Douglas et al. (free field, Lean 4, 2026) | ~80% — Wightman structure, lattice, spectral (18 sorrys in unbounded operator core; stepApprox needs Measurable f) | Medium | **HIGHEST** |
| **Confinement** | Nothing (Chatterjee 2021 on paper only) | ~50% — Wilson loops, lattice gauge, Lie groups (definitional; Chatterjee theorem not yet formalized) | Medium | HIGH |
| **GR / Einstein Eqns** | Schwarzschild coordinate pipeline (Lean 4, 2026) | 70% — fiber bundles, connections, curvature | Medium | MEDIUM |
| **Quantum Gravity** | Nothing in any proof assistant | 65% — causal sets, LCQFT, tensor networks | Medium | MEDIUM |
| **Riemann Hypothesis** | Statement in Mathlib; PNT proved | 20% — complex analysis via Mathlib | Large | LOW |
| **Hodge Conjecture** | Parameterized statement only | 30% — Hodge star, exterior algebra | Enormous | VERY LOW |

---

## 1. General Relativity (Einstein's Field Equations)

### What Exists

- **Schwarzschild Curvature Pipeline** (Lean 4, Feb 2026): ~16K lines verifying g_μν → Γ^ρ_μν → R^ρ_σμν → R_μν → K in coordinates. Proves R_μν = 0 (vacuum) and Kretschner scalar K = 48M²/r⁶. Coordinate-based only.
- **Rothgang-Massot** (active 2025): Adding affine connections to Mathlib (~7K lines, ~3K merged). Levi-Civita uniqueness proved, existence nearly done. The **first connection of any kind** in Mathlib.
- **PhysLean** (Tooby-Smith): Lorentz group algebra, index notation, twin paradox. No Lorentzian manifolds.
- **Mathlib**: `IsRiemannianManifold` typeclass (Gouëzel 2025), path lengths, tangent bundles, vector bundles, Lie brackets. Positive-definite only.

### General infrastructure still missing; concrete constructions now exist

- **General Lorentzian/semi-Riemannian geometry** remains a construction task.
  The old blanket absence claim was too strong: OpenAI family 260 defines
  a concrete Schwarzschild spacetime bilinear metric (`advancedMetric`),
  while its CKS work uses 3+1 initial data. This is not a general Lorentzian
  manifold library or an Einstein evolution theorem.
- Riemann/Ricci curvature and the Einstein condition occur in chart-based
  constructions on Mathlib manifolds in family 348 (`EinsteinFour`).
  A general reusable tensor and evolution interface is a separate task.
- Einstein field equations G_μν + Λg_μν = 8πT_μν
- Geodesics via connection (vs. integral curves)
- Christodoulou-Klainerman stability (10-20+ years out)

### Dependency Chain

```
Layer 0 (DONE): Smooth manifolds, tangent bundles, vector bundles, Lie brackets
Layer 1 (IN PROGRESS): Affine connections, Levi-Civita connection [Rothgang-Massot]
Layer 2 (1-3 yr): Curvature tensor, Ricci/scalar curvature, geodesics, tensor fields,
                   pseudo-Riemannian metrics
Layer 3 (3-10 yr): Einstein tensor, field equations, Bianchi identities, Sobolev on manifolds,
                    Choquet-Bruhat well-posedness (1952)
Layer 4 (10-20+ yr): Christodoulou-Klainerman stability, Penrose singularity theorems,
                      positive mass theorem
```

### PhysProof Advantage

Already has: fiber bundles with Ehresmann connections and curvature 2-forms, Hodge star, Regge calculus, causal sets, metric signature conventions, Jacobson derivation (Einstein eqns from thermodynamics). Can axiomatize Einstein equations as a structure (like Wightman axioms approach) well before Mathlib has the full chain.

### Key References

- Schwarzschild formalization: ResearchGate publication/400459124
- Rothgang slides: math.uni-bonn.de/people/rothgang/slides_Potsdam2025.pdf
- Mathlib IsRiemannianManifold: leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/Riemannian/Basic.html

---

## 2. Riemann Hypothesis

### What Exists

**Lean 4/Mathlib is the clear leader:**
- `RiemannHypothesis : Prop` formally stated in `Mathlib.NumberTheory.LSeries.RiemannZeta` (Loeffler-Stoll)
- Riemann zeta: analytic continuation, functional equation, Euler product, trivial zeros, non-vanishing on Re(s) ≥ 1
- Dirichlet L-functions: analytic continuation, functional equations, root numbers
- Dirichlet's theorem on primes in progressions: fully proved
- PNT proved (strongpnt project, ~25K lines; also Eberl-Paulson in Isabelle)
- Complex analysis: Cauchy integral, Taylor series, open mapping, Liouville, Phragmén-Lindelöf, Jensen, Borel-Carathéodory

**Isabelle**: 9/14 chapters of Apostol formalized (Eberl, ITP 2019).
Mathlib also has contour integrals; the missing general residue infrastructure
must not be conflated with absence of integration along contours.

### Critical Gap in Lean/Mathlib

**General residue calculus remains an in-house build task at PhysProof's pin.**
PNT+ has rectangle residue/Perron machinery, and OpenAI's release includes a
patched PNT+ snapshot with Hadamard factorization. Their existence in Lean
does not mean they are imported into Mathlib or PhysProof. The scope and
dependency chain must be checked before a port.

### April absence list, revised against the October release

- Hadamard factorization for finite-order entire functions and canonical
  products appear in the released PNT+ patch (`hadamard_factorization_of_growth`).
  This is source-inspected external work, not a local build receipt.
- The audit reports a product for completed nontrivial primitive Dirichlet
  L-functions, a smoothed explicit formula and specialized zero-density bounds.
  These are scoped claims; they must not be relabeled a zeta product or a
  general argument principle without checking the exact statements.
- Selberg trace formula
- Any actual approach to proving RH

### PhysProof Relevance

Low. Connection via Berry-Keating conjecture (zeros ↔ eigenvalues of self-adjoint operator) is speculative. PhysProof's spectral theory infrastructure could support a Berry-Keating formulation, but the number theorists (Loeffler, Stoll, Kontorovich) own this pipeline.

### Key References

- Loeffler-Stoll: arXiv:2503.00959, Annals of Formalized Mathematics 2025
- strongpnt (PNT): github.com/math-inc/strongpnt
- Eberl analytic NT: ITP 2019, LIPIcs.ITP.2019.16

---

## 3. Hodge Conjecture

### What Exists

- **LeanMillenniumPrizeProblems**: Formal statement `MillenniumHodge.HodgeConjecture` — but **parameterized over all missing infrastructure** (Hodge decomposition, cycle class map, singular cohomology as black-box input).
- **Mathlib algebraic geometry**: Schemes (124 files), affine/projective Spec, 60+ morphism properties, sheaf cohomology (Riou 2024), derived categories (20+ files).
- **Mathlib differential geometry**: Smooth manifolds (65+ files), Riemannian manifolds (basic), vector bundles, exterior algebra, differential forms on normed spaces (Kudryashov 2025) — but NOT on manifolds.

### The Massive Gaps (8 Layers)

```
Layer 0 (DONE): Algebra, homological algebra, category theory, manifolds
Layer 1 (DONE): Schemes, sheaves, sheaf cohomology, derived categories
Layer 2 (MISSING): Differential forms ON MANIFOLDS, de Rham complex, Stokes' theorem
Layer 3 (MISSING): Complex manifolds, (p,q)-forms, ∂̄-operator, Dolbeault cohomology
Layer 4 (MISSING): Elliptic PDE theory, Fredholm operators, Hodge Laplacian, HODGE DECOMPOSITION
Layer 5 (MISSING): Singular cohomology ring, Poincaré duality, Chern classes
Layer 6 (MISSING): Algebraic cycles, Chow groups, intersection theory, cycle class map
Layer 7 (MISSING): GAGA principle, Hodge filtration, polarized Hodge structures
```

**Estimated: 20-40 person-years of prerequisite infrastructure.** The most distant Millennium Problem from formalization.

### Key References

- LeanMillenniumPrizeProblems: github.com/lean-dojo/LeanMillenniumPrizeProblems
- Riou derived categories: hal.science/hal-04546712v4
- Lindauer thesis (forms on manifolds): studenttheses.uu.nl/handle/20.500.12932/49043
- Rothgang connections: math.uni-bonn.de/people/rothgang/slides_Potsdam2025.pdf

---

## 4. Constructive QFT in 4D

### What Exists

**LANDMARK: Douglas et al. (March 2026)** — Formalized the free bosonic QFT in 4D Euclidean spacetime satisfying Glimm-Jaffe axioms in Lean 4. Axiom-free. First complete machine-checked constructive QFT result. Covers Gaussian Free Field via Minlos' theorem on nuclear spaces. Code at `mrdouglasny/OSforGFF`.

**Supporting infrastructure (all Lean 4):**
- Schwartz space + tempered distributions (Doll, arXiv:2510.24060, in Mathlib)
- C*-algebra continuous functional calculus (Dedecker & Loreaux, in Mathlib)
- Brownian motion + Wiener measure (Degenne et al., arXiv:2511.20118)
- Wick's theorem (Tooby-Smith/PhysLean, 52 files, 929 lemmas)
- Gaussian measures in infinite dimensions (Douglas et al., axiom-free)
- Yang-Mills statement (LeanMillenniumPrizeProblems)

**PhysProof has the most comprehensive QFT infrastructure in any proof assistant:**
- Wightman axioms (7 axioms, W0-W7)
- Operator-valued distributions
- Unbounded spectral theory (NOT in Mathlib or Douglas et al.)
- PVMs, Stone's theorem, C₀-semigroups
- Reflection positivity, Wick rotation
- Lattice gauge theory, cluster expansion, renormalization group
- Continuum limit framework

### The Critical Path — ARCHITECTURAL BLOCKER

**`stepApprox_convergence`** — The spectral theorem for unbounded self-adjoint operators is needed for Wightman axioms (Poincaré group → self-adjoint generators) and is in NO other library. PhysProof is the only project building this. This is on the critical path for the entire field.

**Status (session 155):** SpectralTheorem.lean has 52 sorrys including a known architectural flaw in the pushforward PVM construction — integer-grid `stepApprox` only captures 2 of the (-1,1) range when ψ(λ) = λ/√(1+λ²), making the change-of-variables formula false for integer-grid integrals. Proposed fixes: (A) refine to 1/m-width intervals, (B) redefine integralUnbounded for pushforward PVMs, (C) restructure to work directly with bounded transform. This is not merely a missing proof — it requires an architectural decision before the spectral integral pipeline can close.

**Sorry-weighted reality check (session 156):** The unbounded operator module has 18 active sorrys (SpectralTheorem 13, StonesTheorem 3, PVMIntegration 2). OVDs have 1 sorry. The Wightman axioms structure has 3 sorrys remaining in domain compatibility areas.

### What's Missing (Mathematics Itself)

- Interacting QFT construction in 4D (open math problem!)
- OS reconstruction (Euclidean → Minkowski analytic continuation)
- Rigorous renormalization formalization
- Fermionic fields, gauge field measures
- Faddeev-Popov / BRST formalism

### Key References

- Douglas et al.: arXiv:2603.15770
- Doll Schwartz functions: arXiv:2510.24060
- Dedecker-Loreaux CFC: arXiv:2501.15639
- Tooby-Smith Wick: arXiv:2505.07939
- PhysLean: physlean.com

---

## 5. Confinement

### What Exists

- **Nothing directly formalized** in any proof assistant
- **Chatterjee (2021)**: Proved on paper that strong mass gap ⟹ Wilson area law (confinement) for compact gauge groups with nontrivial center. Published in Comm. Math. Phys. 385, 1007-1039. NOT machine-checked.
- **PhysProof**: Wilson loops (defined), Wilson action, lattice gauge theory structure, SU(N) Lie groups, gauge transformations, gauge quotient A/G

### Dependency Chain

```
Foundation (PARTIAL in PhysProof): Wilson loops, Wilson action, lattice gauge theory,
    SU(N) Lie groups, gauge transformations
NEEDED: Lattice path integral measure, gauge-invariant observables, strong coupling expansion,
        Chatterjee's theorem (mass gap → area law), Polyakov loop, center symmetry, string tension
DEEP: Continuum limit (THE open problem), asymptotic freedom (β-function), 't Hooft anomaly matching
```

### Strategy

Formalizing Chatterjee's conditional theorem (strong mass gap ⟹ area law) would be a significant, publishable result. It directly connects to the Yang-Mills mass gap goal. However, the existing lattice gauge infrastructure is mostly definitional (structures + types, not proved convergence properties), so the actual gap is larger than the ~500-1000 line estimate suggests — expect substantial Mathlib lemma work for measure-theoretic prerequisites.

### Key References

- Chatterjee: Comm. Math. Phys. 385 (2021) 1007-1039
- Lattice gauge theory: Tong lecture notes, damtp.cam.ac.uk/user/tong/gaugetheory/4lattice.pdf

---

## 6. Quantum Gravity

### What Exists

**The April survey found no complete quantum-gravity construction.** Since
then, PhysProof's partial foundations and the concrete classical spacetime
and conformal-net constructions described above make a blanket absence claim
misleading. A general Lorentzian library remains one shared construction need.

**Closest work:**
- PhysLean: Lorentz group algebra (not Lorentzian manifolds)
- Clifford algebras in Lean (Wieser & Song, 2021)
- Modular forms in Lean (Birkbeck)
- Douglas et al. QFT: Euclidean flat space only
- Isabelle: First-order axiomatization of special relativity (Andreka-Nemeti)
- PhysProof: The most relevant infrastructure (see below)

### PhysProof Infrastructure (Already Built)

- Causal sets as locally finite partial orders (links, chains, antichains, faithful embeddings)
- Fiber bundles with connections and curvature
- LCQFT (locally covariant QFT — background-independent)
- Tensor networks (MERA, HaPPY code, discrete holography)
- Jacobson derivation (Einstein equations from thermodynamics)
- Wheeler-DeWitt equation (minisuperspace HΨ=0)
- Dimensional emergence (graph dimension, scaling)
- Bekenstein bound (information-energy)

### Approach-Specific Gaps

**Causal Sets (most tractable):**
- DONE: Causal sets, causal intervals, faithful embeddings, Bekenstein connection
- NEEDED: Hauptvermutung (causality determines conformal geometry), Benincasa-Dowker action, classical sequential growth

**Loop Quantum Gravity:**
- PARTIAL: SU(2) as matrix group, fiber bundles
- MISSING: SU(2) irreps, spin networks, Ashtekar-Lewandowski measure, area/volume operators

**String Theory (mathematical):**
- PARTIAL: Modular forms (Birkbeck), Clifford algebras (Wieser)
- OpenAI family 280's selected statement constructs an irreducible conformal
  net from a simple unitary strongly rational VOA, with energy bounds and
  strong locality. Its scope document explicitly excludes the paper's full
  module-equivalence and extension-classification claims. General 2D CFT
  and moduli-space infrastructure remain broader tasks.

**AdS/CFT:**
- MISSING: Everything (requires Lorentzian geometry + CFT + entanglement entropy)

### Key References

- PhysLean: github.com/HEPLean/PhysLean
- Douglas et al.: arXiv:2603.15770
- Wieser-Song Clifford: Advances in Applied Clifford Algebras 2021
- Fritz algebraifolds: arXiv:2403.06548
- Causal sets: Surya arXiv:1903.11544

---

## Cross-Cutting Observations

### The Formalization Community (April 2026)

| Project | Focus | Proof Assistant | Overlap with PhysProof |
|---------|-------|----------------|----------------------|
| **Douglas et al.** | Free QFT, Glimm-Jaffe | Lean 4 | Complementary — they have Euclidean, we have Wightman/unbounded |
| **PhysLean** | Particle physics, HEP | Lean 4 | Complementary — they have Lorentz algebra, we have QFT axioms |
| **Lean-QuantumInfo** | Quantum information | Lean 4 | Complementary — they have CPTP, we have QD bridge |
| **Mathlib** | Pure mathematics | Lean 4 | Foundation — we build on their analysis/algebra |
| **strongpnt** | PNT, zeta | Lean 4 | Orthogonal — number theory |
| **Rothgang-Massot** | Differential geometry | Lean 4/Mathlib | Upstream — their connections will benefit us |

### The Biggest Blockers (Shared Across All Areas)

1. **Lorentzian/semi-Riemannian geometry** — Blocks GR, quantum gravity, AdS/CFT
2. **Differential forms on manifolds** — Blocks de Rham, Hodge, Chern-Weil
3. **General residue calculus in the shared library** — specialized rectangle
   calculus already supports external analytic number theory; reuse needs a port
4. **Interacting QFT construction** — Open mathematical problem (Clay Millennium)
5. **Unbounded spectral theory in Mathlib** — PhysProof is the only builder

### PhysProof's Unique Position

PhysProof is the **only project** with:
- Unbounded operator spectral theory (not in Mathlib, not in Douglas et al.)
- Wightman axioms as a structured formalization
- The computation-physics-information triangle
- Causal set + holographic foundations for quantum gravity
- The bridge from BF Turing completeness to physical mass gap

**Caveat:** These contributions are structurally novel but still carry sorry density — the unbounded operator module has 18 active sorrys concentrated in SpectralTheorem (13) and StonesTheorem (3). The infrastructure is a well-typed blueprint with working import chains and correct signatures, increasingly backed by genuine proofs (540 done against 112 open when this section was written; live counts in `.proof-kind-summary.json`, and the ratio has moved by more than an order of magnitude since). The gap between "structure exists" and "theorems proved" is narrowing but remains the central challenge.

The `stepApprox_convergence` architectural blocker (see §4, "The Critical Path") is on the critical path for the entire field of formalized QFT.
