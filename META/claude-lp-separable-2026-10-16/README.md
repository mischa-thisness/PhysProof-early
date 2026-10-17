# claude-lp-separable-2026-10-16 — free-field separability, stage 1

Author: Claude Fable worker loop. Base `3479d4c7cdfd03d268be539c6ee3ae0a54bd839b`
(= origin/main), branch `claude/lp-separable`.

## What landed

1. **New upstream-candidate shim `PhysProof/Mathlib/LpSeparable.lean`.**
   `lp E p` over a countable index type with separable fibres is separable
   (and second countable) for `1 ≤ p < ∞`. The span is taken over `ℤ`, so the
   theorem needs only `NormedAddCommGroup` on the fibres — no scalar field at
   all, which is strictly more general than the `[NormedSpace 𝕜]` form the
   scouting plan asked for. The `p ≠ ∞` hypothesis is explicit on the theorem
   and a `[Fact (p ≠ ∞)]` on the instance form.
2. **`OneParticleSpace m hm` is second countable and separable**
   (`PhysProof/Physics/QFT/FreeField/ScalarField.lean`, additive only, placed
   directly after the existing `OneParticleSpace` instance block). Chain:
   `EuclideanSpace ℝ (Fin 3)` proper ⇒ second countable ⇒ Borel σ-algebra
   countably generated; `massShellMeasure` σ-finite ⇒ `IsSeparable μ`; `ℂ`
   separable; `MeasureTheory.Lp.SecondCountableTopology`. The missing
   `Fact ((2 : ℝ≥0∞) ≠ ∞)` is supplied with a local `haveI`, never globally.

## Frozen signatures for stage 2

```lean
theorem PhysProof.lp.separableSpace_of_countable {ι : Type*} [Countable ι]
    {E : ι → Type*} [∀ i, NormedAddCommGroup (E i)]
    [∀ i, TopologicalSpace.SeparableSpace (E i)]
    {p : ENNReal} [Fact (1 ≤ p)] (hp : p ≠ ⊤) :
    TopologicalSpace.SeparableSpace (lp E p)

theorem PhysProof.lp.secondCountableTopology_of_countable  -- same binders
    (hp : p ≠ ⊤) : SecondCountableTopology (lp E p)

instance PhysProof.lp.instSeparableSpace          -- under [Fact (p ≠ ⊤)]
instance PhysProof.lp.instSecondCountableTopology -- under [Fact (p ≠ ⊤)]

theorem PhysProof.OneParticleSpace.secondCountableTopology (m : ℝ) (hm : 0 < m) :
    SecondCountableTopology (OneParticleSpace m hm)
theorem PhysProof.OneParticleSpace.separableSpace (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (OneParticleSpace m hm)
-- plus the two anonymous `instance`s wrapping them.
```

## What is NOT claimed

- `freeScalarField_separable_axiom` is **not** retired. That needs
  separability of every `BosonNParticleSpace h n` and the Fock-space wiring in
  `FockSpace.lean`, which is stage 2 and outside this claim.
- Nothing about `p = ∞` (`ℓ^∞` is not separable) or uncountable index types.
- No change to the axiom block, `freeScalarField`, or any existing
  declaration in `ScalarField.lean`.

## Receipt

`validation.json` holds the build commands, exit codes, the `#print axioms`
lines for every new theorem, and the sha256 of the gzipped build logs stored
next to it. Root import wiring (`PhysProof.lean`) is requested of the
integrator, not done here.
