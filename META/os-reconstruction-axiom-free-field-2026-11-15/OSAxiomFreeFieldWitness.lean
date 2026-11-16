/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Targets.MassGapFromOS
import PhysProof.Targets.MassGapFromLattice
import PhysProof.Util.AssertPureKernel

/-!
# The OS-reconstruction axiom's statement holds for copies of the free scalar field
(META evidence, session 1061)

**The finding.** The exact type of `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
(`Reconstruction.lean`) is proved here with `[propext, Classical.choice, Quot.sound]` and no
project axiom (`os_reconstruction_axiom_statement`). The witness for every `FI`, `os`, `Δ` is
`replicate (freeWightman (Δ / (2π)) _) FI`: `FI` copies of the in-tree free massive scalar field.
Nothing of Osterwalder–Schrader is used. Three in-tree facts do the work:

* `OSTheoryCollapse.OSTheory_schwinger_eq_zero` (s920): every `OSTheory` has `S₂ ≡ 0`. So the s799
  `OSReconstructionTwoPointTie os qft` holds with `R = 0` for EVERY `os` and EVERY `qft`
  (`twoPointTie_zero`; no mass-gap hypothesis is needed, which is stronger than the s919
  `twoPointTie_of_hasMassGap`).
* `WightmanTie.freeWightman_hasMassGap_iff` (`WightmanFreeRealization.lean`): the free theory of
  mass parameter `m` has `hasMassGap Δ` exactly for `0 < Δ ≤ 2πm`. At `m = Δ/(2π)` the gap is `Δ`.
* `WightmanTie.freeWightman_isNontrivial`: a smeared field applied to the vacuum creates a
  one-particle vector, which is not a multiple of the vacuum.

`replicate` turns a one-component theory into an `FI`-component one: every component is the
SAME field operator, and `spinRep` is the identity matrix `δ_{αβ}` times the scalar's entry.
`hasMassGap` reads only `energyMomentumOp 0` and `spectralMeasureH`, which are copied, so the
gap transfers unchanged (`replicate_hasMassGap_iff`). Nontriviality transfers exactly when `FI`
is nonempty (`replicate_isNontrivial_iff`, `not_isNontrivial_of_isEmpty`).

**What this shows.** As typed, the axiom asserts nothing beyond "for each `Δ > 0` there is a
nontrivial Wightman theory over `FI` with spectral gap `Δ`" (the s919 reduction), and that residue
is now a theorem: one witness serves every OS input at once (`one_witness_for_every_input`). The
full types of the five in-tree theorems whose closures name the axiom are proved the same way:
`lattice_to_wightman_unconditional`, `lattice_to_wightman_unconditional_strong`,
`yang_mills_3d_mass_gap_unconditional`, `os_reconstruction_with_mass_gap_unconditional` (all via
`ym_conclusion_of_freeField` or the main theorem) and
`OS_massGap_implies_Wightman_massGap_unconditional` (at `FI = Unit`, pure kernel). The four
Yang–Mills ones name `compact_simple_classification` and nothing else from the project; it enters
only through the field-index type `yangMillsFieldContent G = Fin 4 × Fin (lieDim G)`, as in the
originals.

**What this does not show.**

* No Osterwalder–Schrader reconstruction. The Euclidean input is not read: `OSTheory` has one
  inhabitant (s920), and the tie is met by `R = 0`. Nothing here reconstructs a Hilbert space from
  Schwinger functions, continues analytically, or transfers a Euclidean decay rate.
* The `FI` components are identical copies of one scalar field, not independent fields. The
  structure `WightmanTheory` does not demand independence, irreducibility or hermiticity.
* No Yang–Mills content. The Yang–Mills anchors use a FREE SCALAR theory indexed by
  `yangMillsFieldContent G`; there is no gauge field, no interaction, and `lieDim G` is
  group-independent (s647 note in `CompactSimple.lean`).
* `WightmanTheory` has no field for the tempered continuity of `f ↦ φ(f)` (noted in
  `WightmanFreeRealization.lean`), so W4's continuity is neither required nor shown.
* Nothing in the tree changes. This file is META evidence: it retires no axiom and relabels no
  `.sorry-db` item. Landing it in-tree, retiring the axiom and relabelling its axiom-discharged
  consumers is the owner's decision (`s919-degenerate-restatement-queue`; the OS-layer repair is
  `s920-ostheory-test-function-restatement`).

**Negative controls (kernel-checked here).** `nonempty_needed` (the statement with `[Nonempty FI]`
dropped is false at `FI = Empty`), `light_free_field_misses_gap` (mass parameter `Δ/(4π)` gives no
gap `Δ`, so the gap conjunct rules witnesses out and the mass choice is load-bearing), and
`zeroField_meets_gap_and_tie_not_nontriviality` (the witness with every field set to zero, on the
same Hilbert space and spectral measure, still meets the gap and the tie but is not nontrivial).
That last control shows only that nontriviality is the one conjunct that reads `fieldMap`. The tie
is met by `R = 0`. The gap reads only the copied spectral data, and that data must still put nonzero
spectral mass at or above `Δ` and none in `(0, Δ)` (`BorelPVM.HasGap`), so the gap conjunct has
spectral content of its own. Failing mutants are in `controls/` and recorded in `receipt.json`.

Normalisation: `m` in `freeWightman m` is a parameter, not the gap. `freeWightman_hasMassGap_iff`
gives the gap set `(0, 2πm]`, so the largest gap of `P₀` (the physical mass) is `2πm`. The witness's
mass parameter is `Δ/(2π)`, so its physical mass is `Δ`.

Provenance: META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean (s919 reduction),
PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean (s920), WightmanFreeRealization.lean (Yes 1).
-/

set_option autoImplicit false

universe u

namespace PhysProof.OSAxiomFreeFieldWitness

open PhysProof

/-! ## Copies of a one-component theory -/

section Replicate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **`FI` identical copies of a one-component Wightman theory.** Every component is the field of
`qft`; the spin matrix is `δ_{αβ}` times `qft`'s `1 × 1` entry. All other data (Hilbert space,
vacuum, Poincaré representation, energy-momentum operators, spectral measures, domain) are
`qft`'s. The copies are the same operator, so this is a multiplet only in the bookkeeping sense. -/
def replicate (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI] [DecidableEq FI] :
    WightmanTheory FI H where
  separable := qft.separable
  commonDomain := qft.commonDomain
  domain_dense := qft.domain_dense
  vacuum := qft.vacuum
  vacuum_in_domain := qft.vacuum_in_domain
  vacuum_norm := qft.vacuum_norm
  poincareRep := qft.poincareRep
  poincareRep_mul := qft.poincareRep_mul
  poincareRep_one := qft.poincareRep_one
  poincareRep_unitary := qft.poincareRep_unitary
  vacuum_invariant := qft.vacuum_invariant
  vacuum_unique := qft.vacuum_unique
  energyMomentumOp := qft.energyMomentumOp
  momentum_selfAdjoint := qft.momentum_selfAdjoint
  translations_generated := qft.translations_generated
  spectralMeasureH := qft.spectralMeasureH
  jointSpectralMeasure := qft.jointSpectralMeasure
  spectralCondition := qft.spectralCondition
  fieldMap := fun _ => qft.fieldMap ()
  spinRep := fun A α β => if α = β then qft.spinRep A () () else 0
  poincareRep_domain := qft.poincareRep_domain
  covariance := fun g α f x => by
    rw [qft.covariance g () f x]
    simp [ite_smul]
  locality := fun _ _ f g hsep x => qft.locality () () f g hsep x

/-- Every component of `replicate qft FI` is `qft`'s field: the copies are identical. -/
theorem replicate_fieldMap (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] (α : FI) : (replicate qft FI).fieldMap α = qft.fieldMap () := rfl

/-- The spin matrix of `replicate qft FI` is diagonal. -/
theorem replicate_spinRep (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] (A : SL2C) (α β : FI) :
    (replicate qft FI).spinRep A α β = if α = β then qft.spinRep A () () else 0 := rfl

/-- **The gap is the one-component theory's gap.** `hasMassGap` reads only `energyMomentumOp 0`,
`momentum_selfAdjoint 0` and `spectralMeasureH`, and `replicate` copies them. -/
theorem replicate_hasMassGap_iff (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] (Δ : ℝ) : (replicate qft FI).hasMassGap Δ ↔ qft.hasMassGap Δ := Iff.rfl

theorem replicate_hasMassGap (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] {Δ : ℝ} (h : qft.hasMassGap Δ) : (replicate qft FI).hasMassGap Δ :=
  (replicate_hasMassGap_iff qft FI Δ).2 h

/-- **Nontriviality transfers both ways when `FI` is nonempty.** -/
theorem replicate_isNontrivial_iff (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] [Nonempty FI] : (replicate qft FI).isNontrivial ↔ qft.isNontrivial := by
  constructor
  · rintro ⟨_, f, hf⟩
    exact ⟨(), f, hf⟩
  · rintro ⟨_, f, hf⟩
    exact ⟨Classical.arbitrary FI, f, hf⟩

theorem replicate_isNontrivial (qft : WightmanTheory Unit H) (FI : Type*) [Fintype FI]
    [DecidableEq FI] [Nonempty FI] (h : qft.isNontrivial) : (replicate qft FI).isNontrivial :=
  (replicate_isNontrivial_iff qft FI).2 h

end Replicate

/-! ## The two-point tie is met by `R = 0` -/

/-- **The s799 two-point tie holds for every OS input and every Wightman theory**, with `R = 0`.
Both sides of both clauses are `0`: the left because `R f = 0` (`inner_zero_left`,
`BorelPVM.offDiagIntegralB_zero_left`), the right because every `OSTheory` has `S₂ ≡ 0`
(`OSTheoryCollapse.OSTheory_schwinger_eq_zero`). No mass-gap hypothesis is used. -/
theorem twoPointTie_zero {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (os : OSTheory) (qft : WightmanTheory FI H) : OSReconstructionTwoPointTie os qft := by
  refine ⟨fun _ => 0, ?_, ?_⟩
  · intro f g _ _
    rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num)]
    simp
  · intro s _ f g _ _
    rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num),
      BorelPVM.offDiagIntegralB_zero_left]
    simp

/-! ## The axiom's statement, proved -/

open WightmanTie in
/-- The free mass parameter `Δ / (2π)` gives spectral gap exactly `Δ` (the in-tree normalisation:
`freeWightman m` is gapped at `Δ` iff `0 < Δ ≤ 2πm`). -/
theorem freeWightman_hasMassGap_div {Δ : ℝ} (hΔ : 0 < Δ) (hm : 0 < Δ / (2 * Real.pi)) :
    (freeWightman (Δ / (2 * Real.pi)) hm).hasMassGap Δ := by
  rw [freeWightman_hasMassGap_iff]
  refine ⟨hΔ, le_of_eq ?_⟩
  field_simp

open WightmanTie in
/-- **The conclusion of `os_reconstruction_with_mass_gap_and_nontriviality_axiom`, proved.**
The witness is `FI` copies of the free scalar field of mass parameter `Δ/(2π)`. The OS input `os`
enters only through the tie, which `R = 0` meets; `hos` is not used (the property's own
definition does not read it either: its binder is `_hos`). -/
theorem os_reconstruction_property_of_freeField {FI : Type} [Fintype FI] [DecidableEq FI]
    [Nonempty FI] (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos := by
  have hm : 0 < Δ / (2 * Real.pi) := by positivity
  exact ⟨ScalarFockSpace (Δ / (2 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (2 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm),
    replicate_hasMassGap _ FI (freeWightman_hasMassGap_div hΔ hm),
    twoPointTie_zero os _⟩

/-- **Exact-statement anchor, as a named theorem.** Its type is elaborated from the axiom's own
type by `type_of%`, so it cannot drift from the declaration in `Reconstruction.lean`. -/
theorem os_reconstruction_axiom_statement :
    type_of% @PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom :=
  @os_reconstruction_property_of_freeField

open WightmanTie in
/-- **One witness for every OS input.** For fixed `FI` and `Δ`, a single Wightman theory is
nontrivial, has gap `Δ`, and meets the two-point tie against every `OSTheory`. The theory chosen
by the axiom therefore need not depend on its OS input `os` at all. It must still depend on `Δ`:
a theory with gap `Δ` at every `Δ > 0` would, by countable additivity of its spectral measure,
have no spectral mass in `(0, ∞)`, against `proj (Ici Δ) ≠ 0` (argued, not kernel-checked here). -/
theorem one_witness_for_every_input (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (Δ : ℝ) (hΔ : 0 < Δ) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : WightmanTheory FI H),
      qft.isNontrivial ∧ qft.hasMassGap Δ ∧ ∀ os : OSTheory, OSReconstructionTwoPointTie os qft := by
  have hm : 0 < Δ / (2 * Real.pi) := by positivity
  exact ⟨ScalarFockSpace (Δ / (2 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (2 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm),
    replicate_hasMassGap _ FI (freeWightman_hasMassGap_div hΔ hm),
    fun os => twoPointTie_zero os _⟩

/-! ## The Yang–Mills conclusion types -/

/-- `yangMillsFieldContent G = Fin 4 × Fin (lieDim G)` is nonempty (`lieDim_pos`). Its closure
names `compact_simple_classification`, through `lieDim`. -/
theorem yangMillsFieldContent_nonempty (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : Nonempty (yangMillsFieldContent G) := by
  unfold yangMillsFieldContent
  exact ⟨(⟨0, by omega⟩, ⟨0, lieDim_pos G⟩)⟩

open WightmanTie in
/-- **The shared conclusion of the three Yang–Mills `_unconditional` theorems, from a free scalar
field.** The witness is `replicate (freeWightman 1 _) (yangMillsFieldContent G)`, with gap `2π`.
It is a free scalar theory indexed by the Yang–Mills field-content type, not a gauge theory. -/
theorem ym_conclusion_of_freeField {G : Type u} [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space) (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space) (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧ ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  have := yangMillsFieldContent_nonempty G
  exact ⟨ScalarFockSpace 1 one_pos, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman 1 one_pos) (yangMillsFieldContent G),
    replicate_isNontrivial _ _ (freeWightman_isNontrivial 1 one_pos),
    2 * Real.pi * 1, by positivity,
    replicate_hasMassGap _ _ (freeWightman_hasMassGap 1 one_pos)⟩

/-- Anchor: the full type of `lattice_to_wightman_unconditional`. -/
theorem lattice_to_wightman_statement :
    type_of% @PhysProof.lattice_to_wightman_unconditional.{u} :=
  @ym_conclusion_of_freeField.{u}

/-- Anchor: the full type of `yang_mills_3d_mass_gap_unconditional` (`G` explicit there). -/
theorem yang_mills_3d_mass_gap_statement :
    type_of% @PhysProof.yang_mills_3d_mass_gap_unconditional.{u} :=
  fun G _ _ _ => @ym_conclusion_of_freeField.{u} G _ _ _

/-- Anchor: the full type of `os_reconstruction_with_mass_gap_unconditional`. Routed through
`os_reconstruction_property_of_freeField` with the given input, exactly where the in-tree proof
calls the axiom. Its `os` and the content of `hgap` beyond `0 < Δ` play no role in the witness,
and `Δ` only sets the mass parameter `Δ/(2π)`, so the gap returned is `Δ`. Since the conclusion
asks only for some gap, `ym_conclusion_of_freeField` meets it without `os`, `Δ` or `hgap`. -/
theorem os_reconstruction_with_mass_gap_statement :
    type_of% @PhysProof.os_reconstruction_with_mass_gap_unconditional.{u} := by
  intro G _ _ _ os Δ hgap
  have := yangMillsFieldContent_nonempty G
  obtain ⟨H, i1, i2, i3, qft, hnt, hgap', _⟩ :=
    os_reconstruction_property_of_freeField (FI := yangMillsFieldContent G) os Δ hgap.1 hgap
  exact ⟨H, i1, i2, i3, qft, hnt, Δ, hgap.1, hgap'⟩

/-- A nontrivial theory has a smeared field `φ_α(f)Ω` of positive norm: if it were `0`, it would
be `0 • Ω`, against nontriviality. This is the step the in-tree `_strong` theorem adds. -/
theorem exists_pos_twoPoint_of_isNontrivial {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) (hnt : qft.isNontrivial) :
    ∃ (alpha : FI) (f : SchwartzSpace4),
      let vac : qft.commonDomain := ⟨qft.vacuum, qft.vacuum_in_domain⟩
      let φf : H := qft.fieldMap alpha f vac
      0 < (@inner ℂ H _ φf φf).re := by
  obtain ⟨α, f, h⟩ := hnt
  refine ⟨α, f, ?_⟩
  have hne : ((qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : qft.commonDomain) : H)
      ≠ 0 := by
    intro h0
    refine h ⟨0, Subtype.ext ?_⟩
    show ((qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : qft.commonDomain) : H) =
      (0 : ℂ) • qft.vacuum
    rw [zero_smul, h0]
  exact (re_inner_self_pos (𝕜 := ℂ)).2 hne

/-- Anchor: the full type of `lattice_to_wightman_unconditional_strong`. Its third conjunct
follows from nontriviality (`exists_pos_twoPoint_of_isNontrivial`), as in the in-tree proof. -/
theorem lattice_to_wightman_strong_statement :
    type_of% @PhysProof.lattice_to_wightman_unconditional_strong.{u} := by
  intro G _ _ _
  obtain ⟨H, i1, i2, i3, qft, hnt, hgap⟩ := ym_conclusion_of_freeField (G := G)
  exact ⟨H, i1, i2, i3, qft, hnt, hgap, exists_pos_twoPoint_of_isNontrivial qft hnt⟩

/-- Anchor: the full type of `OS_massGap_implies_Wightman_massGap_unconditional`
(`Reconstruction.lean`), at `FI = Unit`. No `yangMillsFieldContent`, so pure kernel. -/
theorem OS_massGap_implies_Wightman_massGap_statement :
    type_of% @PhysProof.OS_massGap_implies_Wightman_massGap_unconditional := by
  intro os Δ hΔ hos
  obtain ⟨H, i1, i2, i3, qft, _, hgap, _⟩ :=
    os_reconstruction_property_of_freeField (FI := Unit) os Δ hΔ hos
  exact ⟨H, i1, i2, i3, qft, hgap⟩

/-! ## Negative controls -/

/-- A Wightman theory over an empty field-index type is never nontrivial. -/
theorem not_isNontrivial_of_isEmpty {FI : Type*} [Fintype FI] [DecidableEq FI] [IsEmpty FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) : ¬ qft.isNontrivial := by
  rintro ⟨α, _⟩
  exact isEmptyElim α

/-- **Control: `[Nonempty FI]` does work.** The axiom's conclusion with `[Nonempty FI]` dropped
(unfolded, since `OSReconstructionWithMassGapProperty` itself demands the instance) is FALSE:
at `FI = Empty` no theory is nontrivial. -/
theorem nonempty_needed :
    ¬ ∀ (FI : Type) [Fintype FI] [DecidableEq FI] (os : OSTheory) (Δ : ℝ), 0 < Δ →
      os.hasMassGap Δ →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
        (qft : WightmanTheory FI H),
        qft.isNontrivial ∧ qft.hasMassGap Δ ∧ OSReconstructionTwoPointTie os qft := by
  intro h
  obtain ⟨H, _, _, _, qft, hnt, _⟩ :=
    h Empty trivialOSTheory 1 one_pos (trivialOSTheory_hasMassGap one_pos)
  exact not_isNontrivial_of_isEmpty qft hnt

open WightmanTie in
/-- **Control: the mass choice is load-bearing.** The free field of mass parameter `Δ/(4π)` has
gap set `(0, Δ/2]` (its physical mass is `2π · Δ/(4π) = Δ/2`), so it does NOT have gap `Δ`, and
neither do its copies. This kernel-checked negation, not the mutant in `controls/`, is what
establishes that the gap conjunct rules witnesses out. -/
theorem light_free_field_misses_gap (FI : Type*) [Fintype FI] [DecidableEq FI] {Δ : ℝ}
    (hΔ : 0 < Δ) (hm : 0 < Δ / (4 * Real.pi)) :
    ¬ (replicate (freeWightman (Δ / (4 * Real.pi)) hm) FI).hasMassGap Δ := by
  rw [replicate_hasMassGap_iff, freeWightman_hasMassGap_iff]
  rintro ⟨_, hle⟩
  have hpi : 0 < Real.pi := Real.pi_pos
  have : 2 * Real.pi * (Δ / (4 * Real.pi)) = Δ / 2 := by field_simp; ring
  linarith

open WightmanTie in
/-- **Control: nontriviality is the only conjunct that reads `fieldMap`.** `zeroFieldTheory` keeps
the witness's Hilbert space, vacuum, energy-momentum operators and spectral measures and sets every
field to `0`. It still has gap `Δ` and meets the tie against every `os`, and it is not nontrivial.
So the free field's one-particle vector `φ(f)Ω` is what the nontriviality conjunct needs.

What this does NOT show: that the gap conjunct is free. The tie is met by `R = 0`. The gap reads
only the spectral data, which `zeroFieldTheory` borrows from the free field, and that data must
still put nonzero spectral mass at or above `Δ` and none in `(0, Δ)` (`BorelPVM.HasGap`).
`light_free_field_misses_gap` shows the gap conjunct rules witnesses out. -/
theorem zeroField_meets_gap_and_tie_not_nontriviality (FI : Type) [Fintype FI] [DecidableEq FI]
    {Δ : ℝ} (hΔ : 0 < Δ) (hm : 0 < Δ / (2 * Real.pi)) :
    let qft := zeroFieldTheory (replicate (freeWightman (Δ / (2 * Real.pi)) hm) FI)
    qft.hasMassGap Δ ∧ (∀ os : OSTheory, OSReconstructionTwoPointTie os qft) ∧
      ¬ qft.isNontrivial :=
  ⟨replicate_hasMassGap _ FI (freeWightman_hasMassGap_div hΔ hm),
    fun os => twoPointTie_zero os _, zeroFieldTheory_not_isNontrivial _⟩

/-! ## Concrete instances -/

/-- Three identical copies, unit gap, the (only) OS theory. -/
example : OSReconstructionWithMassGapProperty (Fin 3) trivialOSTheory 1 one_pos
    (trivialOSTheory_hasMassGap one_pos) :=
  os_reconstruction_property_of_freeField _ _ _ _

/-- The one-component case: `FI = Unit`, gap `2π`. -/
example : OSReconstructionWithMassGapProperty Unit trivialOSTheory (2 * Real.pi)
    (by positivity) (trivialOSTheory_hasMassGap (by positivity)) :=
  os_reconstruction_property_of_freeField _ _ _ _

/-- The copies of the free field have diagonal spin matrix `δ_{αβ}`. -/
example (α β : Fin 2) (A : SL2C) :
    (replicate (WightmanTie.freeWightman 1 one_pos) (Fin 2)).spinRep A α β =
      if α = β then 1 else 0 := rfl

/-- `light_free_field_misses_gap` at `Δ = 1`, two copies. -/
example : ¬ (replicate (WightmanTie.freeWightman (1 / (4 * Real.pi)) (by positivity))
    (Fin 2)).hasMassGap 1 :=
  light_free_field_misses_gap (Fin 2) one_pos _

#check @replicate
#check @twoPointTie_zero
#check @os_reconstruction_axiom_statement
#check @one_witness_for_every_input
#check @lattice_to_wightman_statement
#check @nonempty_needed

end PhysProof.OSAxiomFreeFieldWitness

#print axioms PhysProof.OSAxiomFreeFieldWitness.replicate
#print axioms PhysProof.OSAxiomFreeFieldWitness.replicate_hasMassGap_iff
#print axioms PhysProof.OSAxiomFreeFieldWitness.replicate_isNontrivial_iff
#print axioms PhysProof.OSAxiomFreeFieldWitness.twoPointTie_zero
#print axioms PhysProof.OSAxiomFreeFieldWitness.freeWightman_hasMassGap_div
#print axioms PhysProof.OSAxiomFreeFieldWitness.os_reconstruction_property_of_freeField
#print axioms PhysProof.OSAxiomFreeFieldWitness.os_reconstruction_axiom_statement
#print axioms PhysProof.OSAxiomFreeFieldWitness.one_witness_for_every_input
#print axioms PhysProof.OSAxiomFreeFieldWitness.not_isNontrivial_of_isEmpty
#print axioms PhysProof.OSAxiomFreeFieldWitness.nonempty_needed
#print axioms PhysProof.OSAxiomFreeFieldWitness.light_free_field_misses_gap
#print axioms PhysProof.OSAxiomFreeFieldWitness.zeroField_meets_gap_and_tie_not_nontriviality
-- These name `compact_simple_classification` (through `lieDim` in `yangMillsFieldContent`).
#print axioms PhysProof.OSAxiomFreeFieldWitness.yangMillsFieldContent_nonempty
#print axioms PhysProof.OSAxiomFreeFieldWitness.ym_conclusion_of_freeField
#print axioms PhysProof.OSAxiomFreeFieldWitness.lattice_to_wightman_statement
#print axioms PhysProof.OSAxiomFreeFieldWitness.yang_mills_3d_mass_gap_statement
#print axioms PhysProof.OSAxiomFreeFieldWitness.os_reconstruction_with_mass_gap_statement
#print axioms PhysProof.OSAxiomFreeFieldWitness.lattice_to_wightman_strong_statement
-- Pure kernel: no `yangMillsFieldContent` in these two.
#print axioms PhysProof.OSAxiomFreeFieldWitness.exists_pos_twoPoint_of_isNontrivial
#print axioms PhysProof.OSAxiomFreeFieldWitness.OS_massGap_implies_Wightman_massGap_statement
-- For comparison: the in-tree theorems whose statements are anchored above.
#print axioms PhysProof.lattice_to_wightman_unconditional
#print axioms PhysProof.os_reconstruction_with_mass_gap_unconditional
#print axioms PhysProof.yang_mills_3d_mass_gap_unconditional
#print axioms PhysProof.lattice_to_wightman_unconditional_strong
#print axioms PhysProof.OS_massGap_implies_Wightman_massGap_unconditional

-- Pure-kernel pins: these must stay axiom-free.
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.replicate
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.replicate_hasMassGap_iff
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.replicate_isNontrivial_iff
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.twoPointTie_zero
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.freeWightman_hasMassGap_div
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.os_reconstruction_property_of_freeField
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.os_reconstruction_axiom_statement
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.one_witness_for_every_input
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.exists_pos_twoPoint_of_isNontrivial
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.OS_massGap_implies_Wightman_massGap_statement
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.not_isNontrivial_of_isEmpty
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.nonempty_needed
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.light_free_field_misses_gap
assert_pure_kernel PhysProof.OSAxiomFreeFieldWitness.zeroField_meets_gap_and_tie_not_nontriviality
