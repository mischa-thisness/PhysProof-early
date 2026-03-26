# Phase 3: Physics Axiom Strengthening - Research

**Researched:** 2026-03-18
**Domain:** Lean4 formalization of Wightman axioms (W3, W6), classical limit conditions, and Yang-Mills field content
**Confidence:** HIGH

## Summary

Phase 3 replaces three placeholder physics axioms with real physical content and fixes the `yangMillsFieldContent` type. This is a type-signature-level phase: all proof bodies remain `sorry`, but the type signatures must encode the correct physics. The changes propagate to 4-6 downstream files that construct or consume `WightmanTheory`.

The primary challenge is engineering: the `WightmanTheory` structure gains new fields (spinRep, poincareRep_unitary, 3 new momentum self-adjointness requirements, joint spectral measure) and one field changes its type signature (covariance). Every downstream consumer of `WightmanTheory` must be updated to provide the new fields -- most will provide `sorry` values with correct types.

The physics content is well-defined by the decisions in CONTEXT.md. The standard formulations from Streater & Wightman Ch. 3 and Reed & Simon Vol. II directly dictate the type signatures. No ambiguity remains in what these axioms should say -- the only questions are Lean-level encoding choices (Claude's Discretion items).

**Primary recommendation:** Execute in two plans: (1) WightmanAxioms.lean structural changes + immediate downstream fixes; (2) hasClassicalLimit strengthening + yangMillsFieldContent fix.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **W6 Covariance (FIX-06):** Spin representation as WightmanTheory field: `spinRep : SL2C -> (FieldIndex ->L[C] FieldIndex)`. Conjugation form: U(g) phi_alpha(f) U(g)^{-1} = Sum_beta S(Lambda)_alpha_beta phi_beta(f . Lambda^{-1}(. - a)). Standalone `poincareActTestFn`. Add `poincareRep_unitary` field.
- **W3 Spectral Condition (FIX-07):** New `JointSpectralMeasure` structure. All 4 P_mu self-adjoint. Full forward light cone V+ = {p : p0 >= 0, p0^2 - p1^2 - p2^2 - p3^2 >= 0}.
- **hasClassicalLimit (FIX-08):** Euler-Lagrange operator D parameter. D_x W_2(x,y) = -i delta(x-y) distributionally. Keep existing conditions. Keep action type.
- **yangMillsFieldContent:** Product type `Fin 4 x Fin (lieDim G)`. Add `lieDim` notion.

### Claude's Discretion
- Exact definition of `JointSpectralMeasure` structure fields
- How to define `IsUnitary` for `H ->L[C] H` (may exist in Mathlib or need custom def)
- How to handle FieldIndex needing a Module C structure for spinRep to be a linear map
- Implementation of `poincareActTestFn` -- composition f . Lambda^{-1}(. - a) with Schwartz preservation
- Whether `lieDim` is a field on CompactSimpleLieGroup or a separate parameter
- Downstream consumer updates to keep `lake build` green after WightmanTheory changes

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| FIX-06 | W6 covariance placeholder (`True`) replaced with actual Poincare covariance condition | Architecture patterns for WightmanTheory structure changes, spinRep type signature, poincareActTestFn definition, unitarity encoding |
| FIX-07 | W3 spectral condition strengthened beyond P_0 >= 0 to full forward light cone | JointSpectralMeasure structure design, forwardLightCone definition, momentum_selfAdjoint fields |
| FIX-08 | `hasClassicalLimit` strengthened to connect to actual Yang-Mills equations | Euler-Lagrange operator parameter, Schwinger-Dyson distributional equation type |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Mathlib | v4.29.0-rc6 | All mathematical foundations | Project already uses this version |
| `Mathlib.Algebra.Star.Unitary` | (in Mathlib) | `unitary` submonoid for unitarity | Mathlib's standard way to express unitarity |
| `Mathlib.Analysis.InnerProductSpace.Adjoint` | (in Mathlib) | `unitary (H ->L[K] H)` membership lemmas | Provides `inner_map_map_of_mem_unitary`, `norm_map_of_mem_unitary` |
| `Mathlib.MeasureTheory.Measure.MeasureSpace` | (in Mathlib) | Measure-theoretic foundations for joint PVM | Already imported in SpectralMeasure.lean |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `PhysProof.Analysis.UnboundedOperator.SpectralMeasure` | (project) | Existing PVM, OrthogonalProjection, SpectralMeasure | Extend for JointSpectralMeasure |
| `PhysProof.Physics.QFT.Axioms.PoincareGroup` | (project) | PoincareCover, SL2C, lorentzAction | Used for spinRep domain and poincareActTestFn |
| `PhysProof.Foundations.Convention` | (project) | lorentzInner, minkowskiMetric, SpacetimeIndex | Used for forward light cone definition |

**No new external dependencies required.** All changes use existing Mathlib and project infrastructure.

## Architecture Patterns

### Recommended File Change Map
```
PhysProof/
  Analysis/
    UnboundedOperator/
      SpectralMeasure.lean      # Add JointSpectralMeasure structure
  Physics/
    QFT/
      Axioms/
        WightmanAxioms.lean     # PRIMARY: W6 covariance, W3 spectral, hasClassicalLimit
      FreeField/
        ScalarField.lean        # Update freeScalarField for new WightmanTheory fields
  Algebra/
    LieGroup/
      CompactSimple.lean        # Add lieDim field or separate def
  Targets/
    YangMillsMassGap.lean       # Fix yangMillsFieldContent, update hasClassicalLimit call
    MassGapFromOS.lean          # Update WightmanTheory usages (if any)
    MassGapFromLattice.lean     # Update WightmanTheory usages (if any)
```

### Pattern 1: WightmanTheory Structure Extension

**What:** Add new fields to the `WightmanTheory` structure for W6 full covariance and W3 full spectral condition.

**When to use:** For all new axiom fields.

**Critical ordering:** New fields must be added in a way that all consumers can be updated atomically. The structure change and all downstream updates must compile together.

**New fields to add (in order within the structure):**

```lean
-- After hamiltonian_selfAdjoint (line ~211):
/-- All 4 energy-momentum operators P_mu are self-adjoint. -/
momentum_selfAdjoint : ∀ (μ : Fin 4), (energyMomentumOp μ).IsSelfAdjoint

-- After spectralMeasureH (line ~214):
/-- Joint spectral measure for the 4-momentum operators. -/
jointSpectralMeasure : JointSpectralMeasure (energyMomentumOp) (momentum_selfAdjoint)

-- After fieldMap (line ~237):
/-- Spin representation: S : SL(2,C) -> End(FieldIndex). -/
spinRep : SL2C → (FieldIndex →ₗ[ℂ] FieldIndex)

-- After poincareRep (line ~186):
/-- Unitarity of the Poincare representation. -/
poincareRep_unitary : ∀ g : PoincareCover,
  ∀ (x y : H), @inner ℂ H _ (poincareRep g x) (poincareRep g y) = @inner ℂ H _ x y
```

**Replace the covariance field (lines 256-261):**

```lean
/-- W6 (Full Poincare covariance):
    U(g) phi_alpha(f) U(g)^{-1} = Sum_beta S(Lambda)_alpha_beta phi_beta(f_{a,Lambda})
    where g = (a, A) in PoincareCover and Lambda = sl2c_to_lorentz A. -/
covariance : ∀ (g : PoincareCover) (α : FieldIndex) (f : SchwartzSpace4)
  (x : commonDomain),
  poincareRep g ((fieldMap α f x : H)) =
    ∑ᶠ β, (fieldMap β (poincareActTestFn g f)
      (⟨poincareRep g (x : H), sorry⟩) : H) • (spinRep g.2 (e_α) β)
  -- The exact form requires choosing how to express the sum over beta.
  -- The sorry in the domain membership is unavoidable at this stage.
```

**Note:** The exact Lean encoding of the W6 covariance sum is the most delicate part. See "Claude's Discretion" analysis below for recommended approach.

**Replace the spectralCondition field (lines 227-230):**

```lean
/-- W3 (Full spectral condition): The joint spectral measure of the
    4-momentum operators vanishes outside the closed forward light cone
    V+ = {p in R^4 : p_0 >= 0, p_0^2 - p_1^2 - p_2^2 - p_3^2 >= 0}. -/
spectralCondition :
  ∀ (S : Set (Fin 4 → ℝ)),
    S ⊆ (forwardLightCone)ᶜ →
    jointSpectralMeasure.pvm.proj S = OrthogonalProjection.zero
```

### Pattern 2: Downstream Consumer Sorry-Fill

**What:** When `WightmanTheory` gains new fields, every constructor of `WightmanTheory` must provide values for them.

**When to use:** For `freeScalarField`, `yang_mills_3d_mass_gap`, `ym_wightman_from_os`, and any other file that constructs a `WightmanTheory`.

**Example (freeScalarField):**
```lean
noncomputable def freeScalarField (m : ℝ) (hm : 0 < m) :
    WightmanTheory Unit (ScalarFockSpace m hm) where
  -- ... existing fields ...
  momentum_selfAdjoint := sorry
  jointSpectralMeasure := sorry
  spinRep := fun _ => LinearMap.id  -- scalar field: trivial spin rep
  poincareRep_unitary := sorry
  covariance := by sorry  -- now full Poincare, not just translation
  -- ... rest ...
```

### Pattern 3: Definition-Before-Structure

**What:** Define standalone types and functions before they appear as structure fields.

**When to use:** For `JointSpectralMeasure`, `forwardLightCone`, `poincareActTestFn`.

**Rationale:** Keeps the `WightmanTheory` structure readable, allows reuse, enables independent testing with `#check`.

### Anti-Patterns to Avoid

- **Incremental structure changes:** Do NOT add one field, compile, add another. The WightmanTheory structure change must be atomic -- add ALL new fields and change the covariance field in a single edit, then fix all consumers in the same commit. Otherwise intermediate states won't compile.
- **Over-constraining FieldIndex:** Do NOT require `[Fintype FieldIndex]` or `[DecidableEq FieldIndex]` globally. The spin representation sum needs finiteness, but this can be a local hypothesis on the `covariance` field.
- **Proving anything non-trivially:** This phase is about correct type signatures, not proofs. Every new proof body should be `sorry` with proper documentation. The only exception is definitions (which are computations, not proofs).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Unitarity predicate | Custom `IsUnitary` | `u ∈ unitary (H →L[ℂ] H)` from Mathlib | Mathlib provides membership lemmas, norm preservation, inner product preservation |
| Spectral measure on R^4 | PVM on arbitrary product space | Custom `JointSpectralMeasure` struct with `ProjectionValuedMeasure4` | No Mathlib infrastructure for multi-dimensional PVMs; a simple struct wrapping the right fields is correct |
| Forward light cone | Ad-hoc set predicate inline | Standalone `def forwardLightCone : Set (Fin 4 -> R)` | Reusable across W3, HaagKastler, and downstream |
| Poincare action on test functions | Inline composition | Standalone `def poincareActTestFn` | Reusable, testable with `#check`, allows separate sorry for Schwartz preservation |
| Lie algebra dimension | Computing from matrix size | `lieDim` as an abstract natural number (field or parameter) | The formula `n^2 - 1` for SU(n) etc. can be a sorry'd theorem; the type system only needs a Nat |

**Key insight:** This phase adds type-level infrastructure. Every new definition should be independently `#check`-able and every new structure field should have the physically correct type, even if its construction is sorry'd.

## Common Pitfalls

### Pitfall 1: WightmanTheory Structure Change Cascade
**What goes wrong:** Changing the WightmanTheory structure breaks ALL downstream files simultaneously. If the change is not coordinated, `lake build` fails everywhere.
**Why it happens:** WightmanTheory is the central structure consumed by 5+ files.
**How to avoid:** Make ALL structure changes AND all downstream fixes in a single atomic operation. Use `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` to verify the axioms file first, then fix consumers one by one, then run full `lake build`.
**Warning signs:** Any `lake build` error mentioning "missing field" or "unexpected field" in a WightmanTheory constructor.

### Pitfall 2: FieldIndex Module Structure for spinRep
**What goes wrong:** `spinRep : SL2C -> (FieldIndex ->L[C] FieldIndex)` requires `FieldIndex` to have `NormedAddCommGroup` and `NormedSpace C` instances. But `FieldIndex` is a type parameter (e.g., `Unit` for scalar field, `Fin 4` for vector field).
**Why it happens:** Linear maps require algebraic structure on both domain and codomain.
**How to avoid:** Use `FieldIndex ->L[C] FieldIndex` which requires `[NormedAddCommGroup FieldIndex] [NormedSpace C FieldIndex]` -- add these as instance parameters on WightmanTheory. Alternatively, use a plain function `SL2C -> (FieldIndex -> FieldIndex -> C)` representing the matrix elements, which avoids the instance requirement. The CONTEXT.md says `FieldIndex ->L[C] FieldIndex` but flags this as Claude's Discretion.
**Recommended approach:** Add `[Module C FieldIndex]` (or `[NormedAddCommGroup FieldIndex] [NormedSpace C FieldIndex]`) as parameters to WightmanTheory. This requires updating all consumers to provide instances (e.g., `Module C Unit` which exists in Mathlib). For `Fin n`, Mathlib provides `Module C (Fin n -> C)` via `Pi.module`, but `Module C (Fin n)` does not exist directly. **Better:** use `spinRep : SL2C -> (FieldIndex -> FieldIndex -> C)` as a matrix of coefficients. This is the simplest encoding and avoids the module instance issue entirely.

### Pitfall 3: Finitary Sum in Covariance
**What goes wrong:** The covariance axiom involves Sum_beta S(Lambda)_alpha_beta phi_beta(...). In Lean, `Sum` over an arbitrary type requires `[Fintype FieldIndex]` for `Finset.univ.sum` or `finsum` from Mathlib.
**Why it happens:** FieldIndex is a type parameter with no finiteness constraint.
**How to avoid:** Either add `[Fintype FieldIndex]` to WightmanTheory (physically reasonable -- field components are always finite), or state covariance without an explicit sum using existential quantification. The physically correct choice is `[Fintype FieldIndex]` since real QFTs have finitely many field components.
**Warning signs:** Errors about `Finset.univ` not being available or `finsum` needing decidable support.

### Pitfall 4: hamiltonian_selfAdjoint Redundancy
**What goes wrong:** The new field `momentum_selfAdjoint : forall mu, (energyMomentumOp mu).IsSelfAdjoint` makes the existing `hamiltonian_selfAdjoint : (energyMomentumOp 0).IsSelfAdjoint` redundant.
**Why it happens:** The old field was P_0 only; the new field covers all 4.
**How to avoid:** Remove `hamiltonian_selfAdjoint` and update all references to use `momentum_selfAdjoint 0`. OR keep both but define `hamiltonian_selfAdjoint := momentum_selfAdjoint 0` as a derived definition. The cleaner approach is to keep `hamiltonian_selfAdjoint` as a convenience alias for `momentum_selfAdjoint 0`, but this requires updating the structure definition and all consumers. **Recommendation:** Replace `hamiltonian_selfAdjoint` with `momentum_selfAdjoint` to avoid redundancy. Update `spectralMeasureH` to reference `momentum_selfAdjoint 0`.

### Pitfall 5: JointSpectralMeasure vs R^4 Borel Sets
**What goes wrong:** A PVM on R^4 maps `Set (Fin 4 -> R)` to orthogonal projections. But the existing `ProjectionValuedMeasure` is parameterized to map `Set R` to projections.
**Why it happens:** The existing PVM infrastructure is 1-dimensional only.
**How to avoid:** Define a new `ProjectionValuedMeasure4` or `JointPVM` structure that maps `Set (Fin 4 -> R)` to projections, analogous to the 1D case but for 4D Borel sets. The structure fields are the same (empty->zero, univ->id, intersection->composition, sigma-additivity) but with `Set (Fin 4 -> R)` replacing `Set R`.

## Code Examples

### Forward Light Cone Definition
```lean
/-- The closed forward light cone V+ in momentum space:
    V+ = {p in R^4 : p_0 >= 0 and p_0^2 - p_1^2 - p_2^2 - p_3^2 >= 0}. -/
def forwardLightCone : Set (Fin 4 → ℝ) :=
  { p | 0 ≤ p 0 ∧ lorentzInner p p ≤ 0 }
  -- Note: lorentzInner uses (-,+,+,+), so timelike/lightlike vectors
  -- have lorentzInner p p <= 0. The forward condition is p_0 >= 0.
```

### JointSpectralMeasure Structure
```lean
/-- A projection-valued measure on R^4 (Borel subsets of R^4 -> OrthProj(H)).
    This is the joint spectral measure for 4 commuting self-adjoint operators. -/
structure ProjectionValuedMeasure4 (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : Set (Fin 4 → ℝ) → OrthogonalProjection H
  proj_empty : proj ∅ = OrthogonalProjection.zero
  proj_univ : proj Set.univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set (Fin 4 → ℝ)),
    (proj (S ∩ T)).toClm = (proj S).toClm.comp (proj T).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set (Fin 4 → ℝ)), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

/-- Joint spectral measure for the 4-momentum operators. -/
structure JointSpectralMeasure
    (P : Fin 4 → UnboundedOperator H)
    (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
  pvm : ProjectionValuedMeasure4 H
```

### Poincare Action on Test Functions
```lean
/-- The Poincare group acts on Schwartz test functions by
    (g . f)(x) = f(Lambda^{-1}(x - a))
    where g = (a, A) and Lambda = sl2c_to_lorentz A. -/
noncomputable def poincareActTestFn (g : PoincareCover) (f : SchwartzSpace4) :
    SchwartzSpace4 :=
  sorry
  -- SORRY STATUS: Poincare action on Schwartz space
  -- DIFFICULTY: Medium
  -- STRATEGY: Compose f with the affine map x -> Lambda^{-1}(x - a).
  --   The composition of a Schwartz function with a linear isomorphism
  --   is Schwartz. The Schwartz decay bounds transform covariantly.
  -- REFERENCE: Streater & Wightman, PCT, Ch. 3
```

### hasClassicalLimit Strengthened
```lean
noncomputable def WightmanTheory.hasClassicalLimit {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_qft : WightmanTheory FI H)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) : Prop :=
  -- The action is bounded below (classical stability)
  (∃ (C : ℝ), ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C) ∧
  -- The action has a minimizer (classical vacuum configuration)
  (∃ φ₀ : MinkowskiSpace → ℝ,
    ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ) ∧
  -- The action is nontrivial
  (∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) ∧
  -- Schwinger-Dyson: D_x W_2(x,y) = -i delta(x-y) distributionally
  -- (The EL operator D applied to the 2-point function gives the propagator equation)
  (∀ (f g : SchwartzSpace4),
    sorry)  -- The distributional equation; exact type TBD
  -- SORRY STATUS: Schwinger-Dyson equation connecting quantum 2-point to EL operator
  -- STRATEGY: State as: for all test functions f, g,
  --   sum over (x,y), D_x W_2(x,y) f(x) g(y) = -i integral f(x) g(x) dx
```

### yangMillsFieldContent Fix
```lean
/-- The dimension of the Lie algebra of G. For SU(n), this is n^2 - 1.
    For SO(n), this is n(n-1)/2. -/
noncomputable def lieDim (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : ℕ := sorry
  -- SORRY STATUS: Lie algebra dimension
  -- DIFFICULTY: Medium
  -- STRATEGY: Use DynkinType.dim from classification, or define directly
  --   from the Lie algebra rank + structure constants
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction

/-- Yang-Mills field content: 4 spacetime indices x dim(g) Lie algebra indices. -/
noncomputable def yangMillsFieldContent (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] : Type :=
  Fin 4 × Fin (lieDim G)
```

## Claude's Discretion Analysis

### 1. JointSpectralMeasure Structure Fields
**Recommendation:** Define `ProjectionValuedMeasure4` as a PVM on `Set (Fin 4 -> R)` with the same axioms as `ProjectionValuedMeasure` but in 4D. Then `JointSpectralMeasure` wraps this with a reference to the operators. This is the cleanest separation. Place the definition in `SpectralMeasure.lean` alongside the existing PVM infrastructure.

### 2. IsUnitary for H ->L[C] H
**Recommendation:** Use Mathlib's existing `unitary` submonoid. The predicate `u ∈ unitary (H ->L[C] H)` is equivalent to `u * u.adjoint = 1 ∧ u.adjoint * u = 1`. For the `poincareRep_unitary` field, state it as inner product preservation (matching the existing `PoincareRep.isUnitary` field): `forall g x y, inner (poincareRep g x) (poincareRep g y) = inner x y`. This is simpler than star-algebra membership and matches the existing pattern in `PoincareRep`.

### 3. FieldIndex Module Structure
**Recommendation:** Use `spinRep : SL2C -> (FieldIndex -> FieldIndex -> C)` representing matrix coefficients S(A)_alpha_beta. This avoids requiring module instances on `FieldIndex`. The covariance axiom then uses `finsum` over beta: `Sum_beta S(A)_alpha_beta * phi_beta(...)`. Add `[Fintype FieldIndex] [DecidableEq FieldIndex]` to the WightmanTheory structure for the finite sum. This is physically correct (field components are always finite) and avoids module instance issues.

### 4. poincareActTestFn Implementation
**Recommendation:** Define as a sorry'd `SchwartzSpace4` value. The type is correct (Schwartz -> Schwartz), but the proof that Poincare transforms preserve the Schwartz class requires showing polynomial bounds transform correctly under affine maps, which is genuinely non-trivial. Place in WightmanAxioms.lean before the WightmanTheory structure.

### 5. lieDim Location
**Recommendation:** Define `lieDim` as a separate noncomputable definition taking a `CompactSimpleLieGroup G` instance, placed in CompactSimple.lean. This avoids modifying the CompactSimpleLieGroup class (which would cascade to all instances) and allows the dimension to be sorry'd independently.

### 6. Downstream Consumer Updates
**Recommendation:** Update files in this order (dependency-first):
1. SpectralMeasure.lean (add JointSpectralMeasure)
2. WightmanAxioms.lean (all structure changes, poincareActTestFn, forwardLightCone, hasClassicalLimit)
3. CompactSimple.lean (add lieDim)
4. YangMillsMassGap.lean (fix yangMillsFieldContent, update hasClassicalLimit call)
5. ScalarField.lean (update freeScalarField)
6. MassGapFromOS.lean (update if it constructs WightmanTheory)
7. MassGapFromLattice.lean (update if it constructs WightmanTheory)

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| W6 as translation-only existential | W6 as full Poincare conjugation with spin rep | This phase | Physically accurate covariance |
| W3 as P_0 >= 0 only | W3 as joint spectrum in V+ | This phase | Full spectral condition |
| hasClassicalLimit as 3 conditions | hasClassicalLimit with Schwinger-Dyson | This phase | Connects quantum to classical |
| yangMillsFieldContent = Fin 4 | yangMillsFieldContent = Fin 4 x Fin (lieDim G) | This phase | Correct YM field index structure |

**Deprecated/outdated:**
- `hamiltonian_selfAdjoint` field: replaced by `momentum_selfAdjoint 0` (but keep as derived alias if desired)
- `spectralMeasureH` referencing `hamiltonian_selfAdjoint`: update to reference `momentum_selfAdjoint 0`

## Open Questions

1. **Exact W6 Lean Encoding**
   - What we know: The physics is U(g) phi_alpha(f) U(g)^{-1} = Sum_beta S(Lambda)_alpha_beta phi_beta(f_{a,Lambda}). This involves (a) applying poincareRep g to a field operator output, (b) expressing equality with a sum over field components of transformed fields.
   - What's unclear: How to express "U(g) phi(f) U(g)^{-1}" in Lean when poincareRep maps to bounded operators but fieldMap maps to linear maps on commonDomain. The composition involves domain issues (poincareRep g applied to commonDomain vectors must land back in commonDomain).
   - Recommendation: State as: `poincareRep g (fieldMap alpha f x : H) = finsum (fun beta => (spinRep g.2 alpha beta) . (fieldMap beta (poincareActTestFn g f) (domain_element) : H))` with a sorry'd `domain_element` proof. The domain invariance under poincareRep is itself a physical requirement that can be a separate sorry'd field or assumed.

2. **Schwinger-Dyson Distributional Type**
   - What we know: D_x W_2(x,y) = -i delta(x-y) is a distributional equation. The 2-point function W_2 is the smeared Wightman function.
   - What's unclear: How to state a distributional equation when we don't have full distributional calculus. The smeared version is: for all f, g in S(R^4), integral D_x W_2(x,y) f(x) g(y) dx dy = -i integral f(x) g(x) dx.
   - Recommendation: State using smeared Wightman functions and the Euler-Lagrange operator: the EL operator D applied inside the 2-point Wightman function integral equals the delta-function pairing. The exact type will involve the `eulerLagrangeOp` parameter and `smearedWightmanFunction`. The proof body is sorry'd.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | `lake build` (Lean 4 type checker) |
| Config file | `lakefile.toml` |
| Quick run command | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` |
| Full suite command | `lake build` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| FIX-06 | W6 covariance encodes full Poincare covariance | compilation | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` | Existing file |
| FIX-07 | W3 spectral condition uses forward light cone | compilation | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` | Existing file |
| FIX-08 | hasClassicalLimit connects to EL operator | compilation | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` | Existing file |
| ALL | Downstream files still compile | compilation | `lake build` | Existing project |
| ALL | No new vacuous (True) statements | lint | `make vacuous` | Existing script |
| ALL | @audit tags removed from fixed findings | grep | `grep -c '@audit.*W[36]\|@audit.*classical.*limit\|@audit.*field.*content' PhysProof/` | N/A |

### Sampling Rate
- **Per task commit:** `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (fast, single file)
- **Per wave merge:** `lake build` (full project, ~2min)
- **Phase gate:** `lake build` green + `make vacuous` unchanged or improved

### Wave 0 Gaps
None -- existing build infrastructure covers all phase requirements. The test is: does the code typecheck? No additional test files needed.

## Sources

### Primary (HIGH confidence)
- PhysProof source code: WightmanAxioms.lean, PoincareGroup.lean, SpectralMeasure.lean, YangMillsMassGap.lean, CompactSimple.lean, ScalarField.lean (all read in full)
- Mathlib source code: `Algebra/Star/Unitary.lean` (unitary submonoid), `Analysis/InnerProductSpace/Adjoint.lean` (unitary operators on Hilbert space)
- CONTEXT.md: User decisions from discussion phase (all locked decisions verified against source code)

### Secondary (MEDIUM confidence)
- Streater & Wightman, PCT, Spin and Statistics, Ch. 3: Standard formulation of W6 covariance and W3 spectral condition
- Reed & Simon, Methods of Modern Mathematical Physics, Vol. I-II: Spectral measure infrastructure, joint spectral measures
- Jaffe & Witten, Clay Millennium Problem Statement: hasClassicalLimit requirements

### Tertiary (LOW confidence)
- None. All findings are from direct source code examination and established physics references.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - no new dependencies, all verified against existing codebase
- Architecture: HIGH - structure changes are straightforward extensions, downstream files identified and read
- Pitfalls: HIGH - based on direct examination of WightmanTheory consumers and Lean4 type system constraints
- Claude's Discretion items: MEDIUM - recommendations are well-reasoned but may need adjustment during implementation

**Research date:** 2026-03-18
**Valid until:** 2026-04-18 (30 days -- stable domain, Mathlib v4.29.0-rc6 unlikely to change relevant APIs)
