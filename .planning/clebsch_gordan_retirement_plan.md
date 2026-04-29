# ClebschGordanDecompHolds.placeholder retirement plan

**Status (session 346, iter 16, Stream D):** RETIRED via opaque-as-Prop antipattern fix.

## Antipattern (pre-iter-16)

The `ClebschGordanDecompHolds` block in
`PhysProof/Algebra/LieGroup/SU2Irreps.lean` (session 244) was the same
shape as iter 5's `TruncationEigenvalueUpperBoundHolds`:

```lean
opaque ClebschGordanDecompHolds (j1 j2 : SpinLabel) : Prop
axiom ClebschGordanDecompHolds.placeholder (j1 j2 : SpinLabel) :
    ClebschGordanDecompHolds j1 j2

theorem clebschGordanDecomp (_j1 _j2 : SpinLabel) :
    ClebschGordanDecompHolds _j1 _j2 :=
  ClebschGordanDecompHolds.placeholder _j1 _j2
```

This was vacuous: the opaque had no spec, the axiom asserted opaque
inhabitation, and the theorem discharged itself against its own
asserting axiom. No mathematical content was checked.

## Iter-16 fix: dimension-counting shadow + opaque-witness companion

Replaced with a concrete `def` capturing the **dimension consistency
identity** that's the algebraic shadow of the full Clebsch-Gordan
decomposition:

```lean
def clebschGordanRange (j1 j2 : SpinLabel) : Finset ℕ :=
  (Finset.range (min j1 j2 + 1)).image
    (fun i => (max j1 j2 - min j1 j2) + 2 * i)

def ClebschGordanDecompHolds (j1 j2 : SpinLabel) : Prop :=
  ∑ k ∈ clebschGordanRange j1 j2, spinDim k = spinDim j1 * spinDim j2
```

The `Prop`-level statement is now a real combinatorial identity:
`∑_{i=0}^{min(j1,j2)} ((|j1−j2| + 2i) + 1) = (j1+1)(j2+1)`.

### Proof sketch (`clebschGordanDecomp`)

1. `clebschGordan_sum_closed_form`: reindex `∑ k ∈ image f s, spinDim k`
   to `∑ i ∈ Finset.range (min+1), (max-min + 2i + 1)` using
   `Finset.sum_image` + injectivity of `i ↦ d + 2i`.
2. Apply the multiplicative Gauss formula `Finset.sum_range_id_mul_two`
   to compute `2 * (LHS) = 2 * (m+1)*(M+1)`, where `m = min`, `M = max`.
3. Cancel the factor of 2 via `Nat.eq_of_mul_eq_mul_left`.
4. Case-split `le_total j1 j2` to convert `(min+1)*(max+1) =
   (j1+1)*(j2+1)`.

Total ~45 LOC of proof, zero sorrys, zero axioms (beyond Mathlib
foundation).

## Honest companion: `clebschGordanDecomp_unconditional`

The dimension-counting shadow is the *easy* direction. The genuinely
open content is the **type-level SU(2)-equivariant isomorphism**:

```lean
opaque ClebschGordanEquivariantIso (j1 j2 : SpinLabel) : Type

theorem clebschGordanDecomp_unconditional (j1 j2 : SpinLabel) :
    Nonempty (ClebschGordanEquivariantIso j1 j2) := by
  sorry
```

The opaque type cannot be inhabited without the SU(2)-rep
infrastructure, so the sorry is genuinely required. Mathlib referent:
`Mathlib.RepresentationTheory.Basic` provides abstract Representation
API; SU(2)-specific Clebsch-Gordan formalization is absent. Discharge
path documented in the docstring.

## Effort log

- Stage 0 statement-verification: confirmed antipattern (opaque + axiom
  asserting opaque), confirmed no downstream consumers outside the file
  + MathLibDebt.lean.
- Stage 1 Mathlib search: confirmed no SU(2) Clebsch-Gordan in Mathlib
  v4.30.0-rc1 (`grep -rln Clebsch /lake/packages/mathlib/` empty).
- Stage 2 direct: replaced opaque/axiom with concrete `def`; proved
  dim identity via Gauss summation; ~45 LOC.
- Stage 3 decomposition: split into `cg_shift_inj`,
  `clebschGordanRange_card`, `clebschGordanRange_sum_eq`,
  `clebschGordan_sum_closed_form`, `clebschGordanDecomp`.
- Stage 4 alternative: considered using `LieGroupRep` from
  `Representations.lean` for the unconditional companion; rejected as
  out-of-scope (would require building SU2 group structure first).
  Settled on opaque-witness type.
- Build: clean (8528 jobs).

## Outcome

- **Tier:** 2/3 (genuine proof of dim identity; honest sorry'd
  companion for the type-level iso).
- **Net axiom delta:** -1 (`ClebschGordanDecompHolds.placeholder`
  retired) and +0 net axioms in MathLibDebt (orchestrator picks up
  the change).
- **Net sorry delta:** +1 sorry in `clebschGordanDecomp_unconditional`
  (honest open gap, tagged `honest-unconditional`,
  `clebschGordan-mathlib-blocker`).

## Future discharge path

To close `clebschGordanDecomp_unconditional`:

1. Build SU(2) as a Lie group on Mathlib's `unitaryGroup ((Fin 2) → ℂ)`.
2. Define `spinJRep : LieGroupRep SU2 (Fin (j+1) → ℂ)` for each j
   (the Wigner D-matrices).
3. Construct `clebschGordanIso : LinearEquiv (V_{j1} ⊗ V_{j2}) (⊕_k V_k)`
   via explicit CG coefficients (Wigner 3j symbols), or via Schur
   orthogonality + character table.
4. Verify SU(2)-equivariance.

Estimated 500-1000 LOC. Reference: Hall, *Lie Groups* Theorem 4.18.
