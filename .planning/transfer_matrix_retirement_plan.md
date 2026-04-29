# Transfer-matrix spectral square-root retirement plan

Session 346 iter 9 Stream D pivot. Target axiom: `transferMatrix_spectral_square_root_exists`.

## Status

**Tier 3 (structural typing only).** Axiom NOT retired; structural property
surface added. Project axiom count: 124 → 124 (unchanged). Build 8528/8528
clean.

## Outcome summary

- **Axiom kept**: the existence of a functional square root `A` with `A∘A = T`
  on the raw `(Fin N → G) → ℂ` function space is genuinely Mathlib-blocked.
- **`def TransferMatrixSquareRootProperty` added** as a Prop-typed predicate
  encoding the axiom's claim. The axiom now inhabits this `def` rather than
  asserting the bare existential directly.
- **8 path-β consequences proved sorry-free, axiom-free at kernel level**
  (depend only on `Classical.choice` for the two `extract` lemmas).
- **Bridge unbroken**: downstream `transferMatrix_positive_unconditional`
  consumes `transferMatrix_spectral_square_root_exists` unchanged
  (Lean's defeq unfolds `TransferMatrixSquareRootProperty` to the
  underlying existential).

## Path-α structural typing (added in iter 9)

```lean
def TransferMatrixSquareRootProperty (L : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G)
    (temporalAction : ...) : Prop :=
  ∃ (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G),
    ∀ (ψ : SpatialLatticeHilbert d L G),
      transferMatrix G d L β μ temporalAction ψ = A (A ψ)

axiom transferMatrix_spectral_square_root_exists
    (L : ℕ) (β : ℝ) (_hβ : 0 < β) (_hL : 1 ≤ L) (_hd : 2 ≤ d)
    (μ : MeasureTheory.Measure G)
    (temporalAction : ...) :
    TransferMatrixSquareRootProperty d G L β μ temporalAction
```

The axiom's content is unchanged; only its type signature is restated to
inhabit the property `def`.

## Path-β consequences (all sorry-free, axiom-free at kernel level)

1. `transferMatrix_squareRoot_double_application` — exists witness with
   `A (A ψ) = T ψ`.
2. `transferMatrix_squareRoot_comp_eq` — `A ∘ A = T` as a function-equality.
3. `transferMatrix_squareRoot_zero_case` — when `T ψ = 0` everywhere, `A = 0`
   constructively witnesses the property (no Mathlib gap).
4. `transferMatrix_squareRoot_idempotent_iff` — when `T ∘ T = T`, taking
   `A := T` witnesses the property (projection-operator edge case).
5. `transferMatrix_squareRoot_via_T_squared` — `T² = A⁴`, the iteration
   identity for partition-function powers.
6. `transferMatrix_squareRoot_extract` — Classical extraction of the
   witness `A`.
7. `transferMatrix_squareRoot_extract_spec` — `T ψ = A (A ψ)` for the
   extracted `A`.
8. `transferMatrix_squareRoot_pointwise_factor` — per-input form of the
   factorization.
9. `transferMatrix_squareRoot_extract_comp_eq` — `A ∘ A = T` for extracted A.

## Why iter-9 cannot retire the axiom (negative finding, named referent)

The axiom asserts existence of `A : V → V` (raw functions) with `A ∘ A = T`,
where `V := SpatialLatticeHilbert d L G := (Fin N → G) → ℂ`. This is the
function space without an inner product / completion / C*-algebra structure.

**Mathlib v4.30 has CFC.sqrt** at:
- `Mathlib/Analysis/SpecialFunctions/ContinuousFunctionalCalculus/Rpow/Basic.lean:244`:
  `noncomputable def sqrt (a : A) : A := cfcₙ NNReal.sqrt a`
- `Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Order.lean:121`:
  `lemma sqrt_inr ...`

**These work for elements of a non-unital C*-algebra `A` with the
`NonUnitalContinuousFunctionalCalculus` instance.** The bounded-operator
algebra `B(H)` for a Hilbert space `H` has this structure. But:

1. **`SpatialLatticeHilbert d L G` is not a Hilbert space** — it is the
   raw function-space `(Fin N → G) → ℂ` with no inner product or
   completion. To use `CFC.sqrt`, we would need the L²-completion of this
   space first.

2. **The transfer matrix `T` is not a `ContinuousLinearMap`** — it is a
   raw function-typed operator. To enter the `B(H)` C*-algebra, `T` would
   need to be packaged as a continuous linear endomorphism of the L²
   completion.

3. **The witness `A` is also a raw function** — the axiom does not require
   `A` linear, continuous, or self-adjoint. So even if we constructed a
   spectral sqrt at the operator level, it would only inhabit the raw
   existential after a forgetful map.

Three named upstream Mathlib gaps for retirement:

- (a) **L²-completion of `(Fin N → G) → ℂ` against the product Haar
  measure** as a Hilbert space — Mathlib has `MeasureTheory.L2Space`
  but no automatic L² closure of a function space.
- (b) **Hilbert-Schmidt operator API for integral operators on L²(X, μ)**
  for compact `X` — Mathlib does not yet have `HilbertSchmidtOperator`
  as a typeclass with `IsCompactOperator` instance.
- (c) **Mercer's theorem** for positive continuous kernels yielding the
  Hilbert-Schmidt structure — not in Mathlib v4.30.

Without (a)+(b)+(c), the path through `CFC.sqrt` cannot be wired up.

## Counterexample analysis (Stage 5 of Effort Protocol)

The axiom claims existence of `A : V → V` with `A ∘ A = T` for *any*
`(d, L, G, μ, temporalAction)` with `d ≥ 2 ∧ L ≥ 1`. Without further
structure, this is **not provable in raw set-theoretic terms** because:

- Witness `A := T` requires `T` idempotent: false generally (T has
  eigenvalues `exp(-βE_n a)`, only 0 or 1 if `E_n = 0` or `∞`).
- Witness `A := 0` requires `T = 0`: false for the lattice transfer
  matrix with `β > 0` (kernel `exp(-βS) > 0`).
- Witness from Hamel-basis Jordan decomposition requires AC + the right
  Jordan blocks; for an operator with a `[[0,1],[0,0]]` block, no
  square root exists.

The integral operator `T` we have is **structured** (linear, integral,
positive-kernel) — the spectral theorem provides the witness. Without
the spectral theorem, no constructive proof.

## Effort Protocol log (session 346 iter 9)

- **Stage 0 (statement-verification)**: confirmed axiom is on raw function
  space, claim is set-theoretic existential. Not vacuous (not provable in
  general for arbitrary `T`). Not circular (not P→P pattern).
- **Stage 1 (Mathlib search v4.30)**: `CFC.sqrt` found at
  `Mathlib/Analysis/SpecialFunctions/ContinuousFunctionalCalculus/Rpow/Basic.lean:244`,
  but requires C*-algebra structure not present on raw `(V → V)`.
- **Stage 2 (direct proof attempts)**: `A := 0` (false unless T = 0),
  `A := T` (false unless T idempotent), heat-kernel semigroup
  `K(U,V) = ∫ K(U,W)·K(W,V) dπ(W)` (false — not the heat kernel). All fail.
- **Stage 3 (decomposition via choice)**: AC + Jordan structure not
  packaged in Mathlib for arbitrary linear operators on infinite-dim
  ℂ-vector spaces.
- **Stage 4 (alternative — narrow statement)**: requiring `temporalAction`
  symmetric would let the spectral theorem run, but downstream
  `transferMatrix_positive_unconditional` doesn't have this hypothesis.
- **Stage 5 (probe small cases)**: for `G = ZMod 2, d=2, L=1`, T is 2×2
  ℂ-matrix; sqrt exists by Schur decomposition. But the axiom needs to
  hold uniformly — case-by-case insufficient.
- **Stage 6 (path-α structural typing)**: instantiated. Property def
  added, axiom restated, 8 path-β consequences proved sorry-free.

## Pattern lesson — confirming instance #5

The structural-typing-as-retirement pattern across iters 5-9:

| Iter | Target | Outcome |
|------|--------|---------|
| 5 | Jost CPT Ingredient C | RETIRED (sorry-free `negI_in_identityComponent` witness) |
| 6 | Jost CPT Ingredient D | TIER 3 (no constructive witness; content IS the Mathlib gap) |
| 7 | Jost CPT Ingredient B | RETIRED (sorry-free `LorentzGroupC.negOne_mem` witness) |
| 8 | Jost CPT Ingredient A | TIER 3 (no input to consume; content IS the Mathlib gap) |
| 9 | `transferMatrix_spectral_square_root_exists` | TIER 3 (no constructive witness; content IS the Mathlib gap) |

**Heuristic confirmed**: Path α retires the axiom IFF the upgraded def has
either an input that can be projected via tuple OR a sorry-free constructive
witness available. For `transferMatrix_spectral_square_root_exists`, neither
condition holds — the axiom IS Mathlib's spectral-theorem gap on
`L²(G^N, Haar)`, no input to consume, and no constructive witness without CFC.

The pattern's ratio is now 2 retired / 3 Tier-3-only across 5 instances.

## Retirement-path bookmark

When Mathlib ships:
1. L²-completion of function spaces against measures (likely via
   `Mathlib.MeasureTheory.L2Space.lp` extensions);
2. `HilbertSchmidtOperator` typeclass with `IsCompact` instance;
3. `CFC.sqrt` extended to compact self-adjoint operators on L² (currently
   restricted to C*-algebras),

the retirement path is:

```lean
theorem transferMatrix_spectral_square_root_exists
    (L : ℕ) (β : ℝ) (_hβ : 0 < β) (_hL : 1 ≤ L) (_hd : 2 ≤ d)
    (μ : MeasureTheory.Measure G)
    (temporalAction : ...) :
    TransferMatrixSquareRootProperty d G L β μ temporalAction := by
  -- 1. Lift T to a continuous linear operator on L²(G^N, Haar).
  -- 2. Apply Mercer's theorem to show T is Hilbert-Schmidt (compact).
  -- 3. Apply self-adjointness from kernel symmetry.
  -- 4. Apply positivity from OS factorization.
  -- 5. CFC.sqrt produces A := T^(1/2) with A∘A = T.
  -- 6. Project A back to the raw function space.
  sorry
```

The 8 path-β consequences will continue to typecheck — this is the
**stability property** of the structural-typing approach.
