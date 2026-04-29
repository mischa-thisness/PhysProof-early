# Borchers Wightman→Haag-Kastler axiom — retirement plan

**Status as of session 346 Stream D iter 13:** Tier 3 structural typing
landed. Two principled Mathlib-debt axioms remain. Named property
`BorchersWightmanHKNetProperty` plus 11 Path β consequences added.

## What landed in iter 13

* **`BorchersWightmanHKNetProperty (qft : WightmanTheory FI H) : Prop`**
  — named structural property, definitionally equal to
  `∃ hk : HKTheory.{u, u}, ∀ Δ : ℝ, qft.hasMassGap Δ → hk.hasMassGap Δ`.
  Mirrors `OSReconstructionWithMassGapProperty` (Reconstruction.lean
  iter-11) and `StonesBijectionNontrivialProperty` (StonesTheorem.lean
  iter-12).

* **`borchersWightmanHKNetProperty`** (theorem, not axiom) — composes
  the existing two principled axioms `borchers_wightman_hk_net` and
  `borchers_wightman_hk_gap_transfer` via anonymous-constructor pairing
  to realise a witness of the named property. **No new axiom
  introduced.**

* **`wightman_to_haagKastler_unconditional`** restated to surface the
  named property: now uses `obtain ⟨hk, hgap⟩ := borchersWightmanHKNetProperty qft;
  exact ⟨hk, hgap⟩` instead of direct anonymous-constructor of two
  axioms. Genuine destructure-and-repackage on the named property.

* **11 Path β consequences** projecting the property witness:
  `BorchersWightmanHKNetProperty.{hk, gap_transfer, hk_hasMassGap,
  localAlgebraNet, locality, poincareAction, vacuum, vacuum_positive,
  vacuum_normalized, vacuum_invariant, exists_hk_hasMassGap_of_qft,
  iff_existential}`. Every projection is `h.choose`/`h.choose_spec`
  composition with HKTheory field projections. All 11 depend ONLY on
  kernel axioms (propext + Classical.choice + Quot.sound) — none
  introduce additional axiom dependencies.

## Why this is Tier 3 (and not Tier 1)

The two underlying axioms `borchers_wightman_hk_net` and
`borchers_wightman_hk_gap_transfer` encode the substantive
constructive-QFT-to-AQFT machinery that Mathlib v4.30 lacks:

* **Segal quantisation** of smeared Wightman fields (Reed-Simon X.6).
* **Weak / strong closure** of operator sets (von Neumann algebras
  beyond a skeletal `WeakOperatorTopology`).
* **Double-commutant theorem** (von Neumann 1929).
* **Reeh-Schlieder theorem** (cyclicity of the vacuum for local
  algebras).
* **Kallen-Lehmann spectral representation** + **Combes-Thomas /
  Nachtergaele-Sims exponential bounds** (for the gap-transfer half).

None of these are in Mathlib v4.30. Order-of-magnitude estimate for
full retirement: ~6,000-10,000 lines across 6-12 files.

The iter-13 upgrade does **not** retire either axiom. It makes the
existential conclusion structurally typed (named property) and exposes
a stable Path β surface that survives any eventual axiom retirement —
when Mathlib lands the missing infrastructure and the two Borchers
axioms become theorems, the Path β projections remain valid without
modification.

## Why iter-13 cannot retire the axiom pair the way iter-5/iter-7 retired their targets

iter-5 retired `jost_point_total_reflection_axiom` because the topological
half of its content (`negI_in_identityComponent`) was provable from
existing sorry-free infrastructure (the path 1→−I in `LorentzGroupC`).

iter-7 retired `bargmann_hall_wightman_extension_axiom` because the
element-existence half reduced to the sorry-free term
`⟨LorentzGroupC.negOne, rfl⟩`.

The Borchers axiom pair has **no such sorry-free witness**:

1. The data axiom `borchers_wightman_hk_net qft : HKTheory.{u, u}` IS
   the construction. Producing an `HKTheory` value requires producing
   a `LocalAlgebraNet` (a function `Set MinkowskiSpace → Type w` plus
   isotony plus embeddings into a global C*-algebra) plus locality,
   covariance, vacuum, and spectrum data — none of which Mathlib
   provides for the Wightman-to-AQFT case. The structural-typing layer
   cannot fabricate this data; only Mathlib's missing infrastructure
   can.

2. The property axiom `borchers_wightman_hk_gap_transfer` IS the
   Kallen-Lehmann transfer. Even given the data, the spectral-gap →
   exponential-clustering equivalence requires Mathlib infrastructure
   absent from v4.30.

So iter-13 is the iter-11 / iter-12 pattern: structural typing without
retirement, with Path β consequences as the deliverable.

## Retirement path (when Mathlib catches up)

When Mathlib + PhysProof acquire:

* **Segal quantisation** of smeared field operators
  (`Mathlib.Analysis.QFT.SegalQuantisation`, hypothetical);
* **Double-commutant** for von Neumann algebras
  (`Mathlib.Analysis.VonNeumannAlgebra.DoubleCommutant`, hypothetical);
* **Reeh-Schlieder** cyclicity
  (`Mathlib.Physics.QFT.ReehSchlieder`, hypothetical);
* **Kallen-Lehmann** spectral representation
  (`Mathlib.Analysis.QFT.KallenLehmann`, hypothetical);
* **Combes-Thomas** exponential bounds
  (`Mathlib.Analysis.SpectralGap.CombesThomas`, hypothetical),

then:

1. Replace `borchers_wightman_hk_net` with a `def` that constructs the
   `HKTheory` from `qft` via Segal quantisation + weak closure +
   Reeh-Schlieder.
2. Replace `borchers_wightman_hk_gap_transfer` with a `theorem`
   composing Kallen-Lehmann + Combes-Thomas to derive exponential
   clustering from the spectral gap.
3. The named property `BorchersWightmanHKNetProperty`, the witness
   theorem `borchersWightmanHKNetProperty`, the unconditional theorem
   `wightman_to_haagKastler_unconditional`, and all 11 Path β
   projections **survive without modification**.

## References

* Borchers, *Nuovo Cimento* 24 (1962) 214-236.
* Haag, *Local Quantum Physics* (2nd ed.), Ch. III.4 and Ch. V.
* Streater & Wightman, *PCT, Spin and Statistics, and All That*,
  Ch. 3-4.
* Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of
  View*, Ch. 18.
* Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II,
  X.6 (Segal quantisation).
