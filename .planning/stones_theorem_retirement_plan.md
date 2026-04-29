# Stone's Theorem Bijection — Mathlib-Debt Retirement Plan

**Axiom.** `stones_theorem_bijection_nontrivial_axiom` in
`PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2194`.

**Conclusion (post-iter-12, session 346).**
`¬ Subsingleton H → StonesBijectionNontrivialProperty H hH`,
where the named property unfolds to

```lean
∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
       StronglyContUnitaryGroup H),
  (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
  (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
    (Φ A).generator = A.val)
```

## Why this axiom exists

Stone's theorem (Stone 1932; Reed–Simon Vol. I Thm VIII.8) establishes a
natural bijection between self-adjoint unbounded operators on a complex
Hilbert space `H` and strongly continuous one-parameter unitary groups
on `H`.

* **Reverse direction** (`U ↦ generator U`) is fully proved sorry-free in
  PhysProof: `stones_theorem_reverse` (~200 lines). The generator is
  symmetric, and `Ran(A ± i) = H` follows from group-translation
  invariance.
* **Forward direction** (`A ↦ (t ↦ exp(itA))`) requires a **Borel
  functional calculus for unbounded self-adjoint operators**: define
  `f(A) := ∫ f dE_A` where `E_A` is the spectral projection-valued
  measure of `A`, then specialize `f` to `t ↦ exp(itλ)`.

Mathlib v4.30 has `ContinuousFunctionalCalculus` (and the unital variant
`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unital`)
**only for bounded operators / C*-algebras**. The unbounded
`UnboundedContinuousFunctionalCalculus` does not exist in v4.30.

## What iter-12 (session 346) accomplished

Iter-12 applied the **Tier-3 structural-typing pattern** (the same
pattern as iter-6 for `WightmanReconstructionAntiunitaryProperty`,
iter-7 for `BargmannHallWightmanProperty`, iter-11 for
`OSReconstructionWithMassGapProperty`):

1. **Named the conclusion** as a `def`
   `StonesBijectionNontrivialProperty H hH`, replacing the bare
   five-binder existential. Logically equivalent — but downstream
   consumers no longer have to unfold the existential by hand.
2. **Restated the axiom** in terms of the property. Its content
   (Borel functional calculus) is unchanged.
3. **Added 11 path-β consequences** provable from any property
   witness:
   * `equiv` — extract the bijection itself
   * `equiv_symm_isSelfAdjoint` — reverse-direction self-adjointness
   * `equiv_generator` — forward-direction generator agreement
   * `equiv_bijective`, `equiv_injective`, `equiv_surjective` — bijection
     properties from `Equiv`
   * `equiv_symm_generator_round_trip` — round-trip identity
   * `equiv_apply_map_zero` — `U(0) = 1`
   * `equiv_apply_norm_preserving` — `‖U_t x‖ = ‖x‖` for every
     `(A, t, x)`
   * `equiv_apply_injective` — `U_t` is injective for every `(A, t)`
   * `equiv_apply_strong_continuity` — `t ↦ U_t x` is continuous
   * `equiv_apply_map_add` — group law `U(s+t) = U(s) ∘ U(t)`

These 11 path-β consequences are **sorry-free** and use **no new
axioms**. They survive any future axiom retirement: when Mathlib
eventually lands the unbounded Borel functional calculus, these
projections remain valid without modification.

## What iter-12 did NOT accomplish

Iter-12 did **not** retire the axiom. The axiom's content (Stone
forward direction = Borel functional calculus for unbounded
self-adjoint operators) has no sorry-free witness in Mathlib v4.30 or
in any current PhysProof file. The structural-typing half of the
iter-7 pattern is achievable; the proof half (sorry-free witness) is
not.

This is the same situation as iter-6 with
`wightman_reconstruction_antiunitary_axiom` and iter-11 with
`os_reconstruction_with_mass_gap_and_nontriviality_axiom` — the
Tier-3 ceiling for axioms whose content IS the Mathlib gap.

## Retirement path (Mathlib roadmap)

The axiom retires when **any one** of the following lands:

1. **`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unbounded`**
   — a Borel functional calculus for unbounded self-adjoint operators.
   This is the canonical retirement path: with `e^{itA}` constructible
   from any self-adjoint `A`, the forward direction
   `A ↦ (t ↦ exp(itA))` becomes a real `def`, and bijectivity of `Φ`
   follows from generator uniqueness (also shipped with the unbounded
   functional calculus).

2. **`Mathlib.Analysis.NormedSpace.HilleYosida`** for unbounded
   self-adjoint generators — Mathlib has bounded-generator Hille-Yosida
   but lacks the unbounded extension. With Hille-Yosida for unbounded
   generators, the forward direction becomes `A ↦ (t ↦ exp(itA))` via
   the semigroup-theoretic construction, and the proof shape changes
   slightly (uniqueness via Hille-Yosida instead of via spectral
   uniqueness).

3. **PhysProof-internal completion** — the closest sorry-free PhysProof
   infrastructure is `spectral_theorem` (gives the spectral PVM `E`)
   plus `stones_theorem_forward` (already takes a hypothesis about
   Stone-quotient dominated convergence as input). Closing the
   dominated-convergence step in `spectralGenerator_extends` would
   reduce the gap to (a) bijectivity of the forward map and (b)
   uniqueness of the unitary group from its generator.

## Estimated retirement LOC

* **~80 LOC** for the forward direction wiring (`spectralUnitaryGroup` +
  `spectralGenerator_extends`/`_restriction` composed via
  `spectral_theorem`'s `∃!` witness).
* **~40 LOC** for the `Equiv` plumbing (`Equiv.ofBijective` after
  proving injectivity from generator uniqueness and surjectivity from
  forward existence).

## Session 336 decomposition POSTMORTEM

An attempt was made to replace this single axiom with a composition of:

* existing `spectral_theorem` axiom;
* existing `stones_theorem_reverse` (sorry-free) for the
  generator-is-self-adjoint direction;
* a new smaller axiom `stones_quotient_convergence_axiom` for the
  dominated-convergence step blocking `stones_theorem_forward`;
* a new smaller axiom `stones_unitary_uniqueness_axiom` for the fact
  that two strongly continuous unitary groups with equal generators
  are equal.

**Verdict.** The decomposed form has *more axiomatic surface area* than
the bundled form, not less:

1. `stones_unitary_uniqueness_axiom` is essentially Stone's theorem
   itself in disguise: showing `G₁.generator = G₂.generator → G₁ = G₂`
   for strongly continuous unitary groups requires either the full
   Borel functional calculus OR Stone-Hille-Yosida semigroup uniqueness
   (which Mathlib v4.30 also lacks for unbounded self-adjoint
   generators).
2. `stones_quotient_convergence_axiom` is the dominated-convergence
   step that `stones_theorem_forward` already passes through as a
   conditional-form hypothesis. Lifting it to an axiom does not shrink
   the trust-level depth.
3. The bundled axiom covers exactly the spectral-theoretic content;
   splitting it adds bridge plumbing without reducing the upstream
   Mathlib gap.

Conclusion: keep the single bundled axiom until Mathlib catches up.

## Iter-12 honest framing (heartbeat 130/131)

The structural-typing pattern has 8 confirming instances now (iter-5
for Jost, iter-6 for Wightman, iter-7 for BHW, iter-8 for forward-tube,
iter-11 for OS, iter-12 for Stone). For axioms whose content IS the
Mathlib gap (Wightman, OS, Stone forward), Tier 3 is the realistic
ceiling — heartbeat 131 estimates 2-4 more iterations before the
campaign genuinely runs out of structurally-attackable surface.

The retirement *will* be smaller than before iter-12: 11 path-β
consequences that previously had to be re-derived at every consumer
will now disappear into trivial projections through the named property.
