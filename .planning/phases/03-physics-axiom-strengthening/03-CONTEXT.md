# Phase 3: Physics Axiom Strengthening - Context

**Gathered:** 2026-03-18
**Status:** Ready for planning

<domain>
## Phase Boundary

Replace three placeholder physics axioms with real physical content. All proofs stay as `sorry` — this phase is about type signature honesty, not proof completion. Additionally fix the `yangMillsFieldContent` WEAK finding to include Lie algebra indices.

Targets:
1. W6 covariance: translation-only → full Poincare covariance with spin representation
2. W3 spectral condition: P₀ ≥ 0 → full forward light cone V⁺ via joint spectral measure
3. hasClassicalLimit: bounded-below/minimizer/nontrivial → Euler-Lagrange/Schwinger-Dyson connection
4. yangMillsFieldContent: Fin 4 → Fin 4 × Fin (lieDim G) for proper YM field content

</domain>

<decisions>
## Implementation Decisions

### W6 Covariance (FIX-06)
- **Spin representation as WightmanTheory field:** Add `spinRep : SL2C → (FieldIndex →ₗ[ℂ] FieldIndex)` as a new structure field. Each theory specifies its own spin content.
- **Conjugation form:** State covariance as U(g) φ_α(f) U(g)⁻¹ = Σ_β S(Λ)_αβ φ_β(f ∘ Λ⁻¹(· - a)). This matches the standard physics statement exactly.
- **Standalone Poincare action on test functions:** Define `poincareActTestFn : PoincareCover → SchwartzSpace4 → SchwartzSpace4` as a reusable definition. Proof that the Poincare action preserves Schwartz class is sorry'd.
- **Unitarity of poincareRep:** Add `poincareRep_unitary : ∀ g, IsUnitary (poincareRep g)` as a new WightmanTheory field. Required for the conjugation form and physically required by W2.

### W3 Spectral Condition (FIX-07)
- **Joint spectral measure:** Define a new `JointSpectralMeasure` structure — a PVM on ℝ⁴ (Borel sets of ℝ⁴ → orthogonal projections) associated with 4 commuting self-adjoint operators. Construction is sorry'd but the type is right.
- **All 4 P_μ self-adjoint:** Add self-adjointness requirements for P₁, P₂, P₃ (currently only P₀ has `hamiltonian_selfAdjoint`). All are physically observables.
- **Full forward light cone:** The joint spectral measure vanishes outside V⁺ = {p ∈ ℝ⁴ : p₀ ≥ 0, p₀² - p₁² - p₂² - p₃² ≥ 0}.

### hasClassicalLimit (FIX-08)
- **Euler-Lagrange operator connection:** Add to the existing conditions: the classical action has an Euler-Lagrange operator D, and the quantum 2-point function satisfies D_x W₂(x,y) = -iδ(x-y) distributionally. D is a parameter. Proof body sorry'd.
- **Keep existing conditions:** Bounded below, has minimizer, nontrivial — these remain as necessary conditions.
- **Keep action type:** `(MinkowskiSpace → ℝ) → ℝ` stays as-is. Good enough for scalar content; YM gauge field structure is handled separately.

### yangMillsFieldContent Fix
- **Product type Fin 4 × Fin n:** Add a `lieDim` notion (as a field on CompactSimpleLieGroup or a parameter), then `yangMillsFieldContent G := Fin 4 × Fin (lieDim G)`. For SU(n), lieDim = n²-1.
- **In Phase 3 scope:** Fix alongside the axiom strengthening since it directly affects the YM theorem statement's physical accuracy.

### Claude's Discretion
- Exact definition of `JointSpectralMeasure` structure fields
- How to define `IsUnitary` for `H →L[ℂ] H` (may exist in Mathlib or need a custom def)
- How to handle FieldIndex needing a Module ℂ structure for spinRep to be a linear map
- Implementation of `poincareActTestFn` — the composition f ∘ Λ⁻¹(· - a) with Schwartz preservation
- Whether `lieDim` is a field on CompactSimpleLieGroup or a separate parameter
- Downstream consumer updates to keep `lake build` green after WightmanTheory changes

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Wightman Axioms (W6, W3)
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` — Current WightmanTheory structure (lines 155-293), covariance field (256-269), spectral condition (227-230), hasClassicalLimit (372-382)
- `PhysProof/Physics/QFT/Axioms/PoincareGroup.lean` — PoincareCover, SL2C, MinkowskiSpace definitions (semidirect product law)
- `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean` — OVD infrastructure used by field operators
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — Existing SpectralMeasure, HasMassGap definitions

### Classical Limit
- `PhysProof/Physics/Classical/YangMillsClassical.lean` — YM action, field equations, Euler-Lagrange operator
- `PhysProof/Physics/Classical/Lagrangian.lean` — Action, Euler-Lagrange framework

### Yang-Mills Theorem (downstream consumers)
- `PhysProof/Targets/YangMillsMassGap.lean` — THE theorem statement, yangMillsFieldContent (line 128), uses hasClassicalLimit (line 180)
- `PhysProof/Targets/MassGapFromOS.lean` — OS strategy, uses WightmanTheory
- `PhysProof/Targets/MassGapFromLattice.lean` — Lattice strategy, uses WightmanTheory
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean` — Free scalar field, must still satisfy updated axioms

### Lie Algebra Infrastructure
- `PhysProof/Algebra/LieGroup/CompactSimple.lean` — CompactSimpleLieGroup class, may need lieDim field
- `PhysProof/Algebra/LieGroup/Representations.lean` — Adjoint representation (relevant for spin rep)

### Audit Findings
- `.audit-db` — WEAK findings on W3, W6, hasClassicalLimit, yangMillsFieldContent with fix hints
- `CLAUDE.md` §Sorry Documentation — Required sorry template for new sorry'd proofs

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `SpectralMeasure` (SpectralMeasure.lean): Existing PVM infrastructure for single operators — JointSpectralMeasure extends this to ℝ⁴
- `PoincareCover` (PoincareGroup.lean): Already has `SL2C` component and group law — spinRep maps from SL2C
- `lorentzInner` (WightmanAxioms.lean:289): Minkowski inner product already defined — reusable for forward light cone definition
- `SchwartzMap` (Mathlib): The Schwartz space type — need to define Poincare action on it
- `UnboundedOperator` (Basic.lean): Core operator type with `IsSelfAdjoint` — extend to all 4 P_μ
- `CompactSimpleLieGroup` (CompactSimple.lean): Class for gauge groups — may need `lieDim` field

### Established Patterns
- WightmanTheory is a structure with fields for each axiom — new axioms (unitarity, spin rep, joint PVM) follow the same pattern
- Sorry'd construction with real type signatures (Phase 2 approach) — apply same pattern to joint PVM and Schwinger-Dyson
- `@audit` tags mark findings — remove tags and add sorry documentation when fixing

### Integration Points
- WightmanTheory structure change propagates to ALL consumers: ScalarField, MassGapFromOS, MassGapFromLattice, YangMillsMassGap
- `yangMillsFieldContent` change affects YangMillsMassGap theorem statement and any WightmanTheory instantiation using it
- New JointSpectralMeasure likely goes in SpectralMeasure.lean or a new file
- `poincareActTestFn` likely goes in WightmanAxioms.lean or PoincareGroup.lean

</code_context>

<specifics>
## Specific Ideas

- The conjugation form U(g) φ(f) U(g)⁻¹ = S(Λ) φ(f_{a,Λ}) is the standard formulation from Streater & Wightman Ch. 3 — match this exactly
- Joint spectral measure on ℝ⁴ is the mathematically correct object (not 4 separate measures with commutativity) — even though construction is sorry'd, the type must be right
- Euler-Lagrange connection via D_x W₂(x,y) = -iδ(x-y) is the minimal non-trivial content from Schwinger-Dyson — stronger than "bounded below" but weaker than full SD hierarchy
- For lieDim: SU(2) → 3, SU(3) → 8, SO(n) → n(n-1)/2 — the exact formula can be a sorry'd theorem

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-physics-axiom-strengthening*
*Context gathered: 2026-03-18*
