# s920 structure census — `Observable` (PhysProof/Physics/Quantum/HilbertSpaceQM.lean:154)

```lean
structure Observable (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  op : H →L[ℂ] H
  isSelfAdj : IsSelfAdjoint op
```

Intended maths (docstring l.147-153): a *bounded* self-adjoint operator (explicitly the
"bounded approximation"; unbounded Hamiltonians deferred to Analysis/UnboundedOperator).
Literature object: a self-adjoint element of B(H) (von Neumann / Reed-Simon), i.e. Mathlib's
`selfAdjoint (H →L[ℂ] H)`.

Consumers (grep, s920): HilbertSpaceQM.lean (~55 binder sites), SchrodingerEquation.lean (4),
Validation/QuantumSpeedLimitTest.lean (1). No other definition named `Observable` in PhysProof/.

## Findings log (appended as probes land)

### probe1_general.lean — exit 0, every theorem [propext, Classical.choice, Quot.sound], no sorryAx
- (A) `obsEquivSelfAdjoint : Observable H ≃ selfAdjoint (H →L[ℂ] H)` — the structure is EXACTLY
  Mathlib's self-adjoint subtype of B(H); `isSelfAdj` is the standard `star op = op` with
  star = Hilbert adjoint (the file itself uses `ContinuousLinearMap.star_eq_adjoint`).
- (B) `scalarObs r := (r:ℂ)•1`, `scalarObs_expectation : ⟨r·1⟩_ψ = r`, `scalarObs_injective`,
  `observable_infinite [Nontrivial H] : Infinite (Observable H)`, `observable_not_subsingleton`,
  `identity_ne_zero` (identityObservable ≠ 0 via expectation 1 vs 0). NOT a subsingleton at any
  nontrivial H; inhabitants are separated by the physically meaningful datum ⟨A⟩_ψ.
- (C) `iOne_not_observable` / `iOne_not_selfAdjoint [Nontrivial H]`: i·1 ∈ B(H) is the op of NO
  Observable (contradiction via the library's own `expectationValue_real`). The field constrains.
- (D) degenerate parameter, correct maths not a defect: `[Subsingleton H]` ⇒ Observable H is a
  subsingleton (only 0) and `QuantumState H` is EMPTY. So every `∀ ψ : QuantumState H` consumer
  is vacuous at H = 0 — expected (the zero space has no states), no consumer pins H = 0.
