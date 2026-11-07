import PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction
import Separation

/-! Skeptic extra. A gapped `WightmanTheory` with no field index and no project axiom, so the axiom-level
non-implications between the old and the commutation-form transfer need no premise. Not part of the build.

The theory is DEGENERATE on purpose: `FieldIndex = Empty`, so W4, W6 and W7 are vacuous. It reuses the actual free
scalar Poincare representation and spectral data. It is a witness that `hasMassGap` is inhabited by the structure as
written, not a physical QFT. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof

open private freeScalarField_separable_axiom freeScalarField_poincareRep_axiom
  freeScalarField_poincareRep_mul_axiom freeScalarField_poincareRep_one_axiom
  freeScalarField_poincareRep_unitary_axiom freeScalarField_vacuum_invariant_axiom
  freeScalarField_vacuum_unique_axiom freeScalarField_energyMomentumOp_axiom
  freeScalarField_momentum_selfAdjoint_axiom freeScalarField_translations_generated_axiom
  freeScalarField_spectralMeasureH_def freeScalarField_jointSpectralMeasure_axiom
  freeScalarField_spectralCondition_axiom freeScalarField_poincareRep_domain_axiom
  from PhysProof.Physics.QFT.FreeField.ScalarField

/-- The free scalar Poincare and spectral data, with an empty field index. -/
def noFieldWightman (m : ℝ) (hm : 0 < m) : WightmanTheory Empty (ScalarFockSpace m hm) where
  separable := freeScalarField_separable_axiom m hm
  commonDomain := scalarFPDomain m hm
  domain_dense := BoseFockSpace.finiteParticle_dense (OneParticleSpace m hm)
  vacuum := BoseFockSpace.vacuum (OneParticleSpace m hm)
  vacuum_in_domain := BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm)
  vacuum_norm := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
  poincareRep := freeScalarField_poincareRep_axiom m hm
  poincareRep_mul := freeScalarField_poincareRep_mul_axiom m hm
  poincareRep_one := freeScalarField_poincareRep_one_axiom m hm
  poincareRep_unitary := freeScalarField_poincareRep_unitary_axiom m hm
  vacuum_invariant := freeScalarField_vacuum_invariant_axiom m hm
  vacuum_unique := freeScalarField_vacuum_unique_axiom m hm
  energyMomentumOp := freeScalarField_energyMomentumOp_axiom m hm
  momentum_selfAdjoint := freeScalarField_momentum_selfAdjoint_axiom m hm
  translations_generated := freeScalarField_translations_generated_axiom m hm
  spectralMeasureH := freeScalarField_spectralMeasureH_def m hm
  jointSpectralMeasure := freeScalarField_jointSpectralMeasure_axiom m hm
  spectralCondition := freeScalarField_spectralCondition_axiom m hm
  fieldMap := fun α => α.elim
  spinRep := fun _ α => α.elim
  poincareRep_domain := fun g x => freeScalarField_poincareRep_domain_axiom m hm g x.val x.2
  covariance := fun _ α => α.elim
  locality := fun α => α.elim

/-- **A gapped `WightmanTheory`, standard axioms only.** Same proof as the repo's
`freeScalarField_massGap_unconditional`, without its locality axiom. -/
theorem noFieldWightman_hasMassGap (m : ℝ) (hm : 0 < m) : (noFieldWightman m hm).hasMassGap m := by
  let qft := noFieldWightman m hm
  have hnt : Nontrivial (BoseFockSpace (OneParticleSpace m hm)) := by
    refine ⟨⟨BoseFockSpace.vacuum (OneParticleSpace m hm), 0, ?_⟩⟩
    intro h
    have hn := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
    rw [h, norm_zero] at hn
    exact zero_ne_one hn
  let _ : Nontrivial (ScalarFockSpace m hm) := hnt
  let E : SpectralMeasureB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0) :=
    ⟨qft.jointSpectralMeasure.pvm.marginalPVMB 0, qft.jointSpectralMeasure.represents 0⟩
  have hE : HasMassGapB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0) E m :=
    constructedEnergy_hasGap_mass m hm
  exact hasMassGapB_witness_independent hE

/-- A nonvacuity control for the witness: it is not silently the zero theory. -/
theorem noFieldWightman_vacuum_ne_zero (m : ℝ) (hm : 0 < m) : (noFieldWightman m hm).vacuum ≠ 0 := by
  intro h
  have hn := (noFieldWightman m hm).vacuum_norm
  rw [h, norm_zero] at hn
  exact zero_ne_one hn

section Bounded
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem proj_eq_zero_of_toClm (P : OrthogonalProjection H) (h : P.toClm = 0) :
    P = OrthogonalProjection.zero := by
  cases P
  subst h
  rfl

/-- The set of gap rates of a Borel PVM is bounded above. -/
theorem hasGap_bounded (E : BorelPVM H) {Δ₀ : ℝ} (h0 : E.HasGap Δ₀) :
    ∃ B : ℝ, ∀ Δ : ℝ, E.HasGap Δ → Δ ≤ B := by
  by_contra hne
  push Not at hne
  let f : ℕ → Set ℝ := fun n => Set.Ico (Δ₀ + n) (Δ₀ + n + 1)
  have hf : ∀ i, MeasurableSet (f i) := fun _ => measurableSet_Ico
  have hzero : ∀ i, E.proj (f i) (hf i) = OrthogonalProjection.zero := by
    intro i
    obtain ⟨Δ, hΔ, hlt⟩ := hne (Δ₀ + i + 1)
    refine hΔ.2.1 _ (hf i) (fun x hx => ⟨?_, by have := hx.2; linarith⟩)
    have hi : (0 : ℝ) ≤ i := Nat.cast_nonneg i
    have := hx.1
    have := h0.1
    linarith
  have hdisj : Pairwise (Function.onFun Disjoint f) := by
    intro i j hij
    simp only [Function.onFun]
    rw [Set.disjoint_left]
    intro x hxi hxj
    rcases lt_or_gt_of_ne hij with hl | hl
    · have : ((i : ℝ) + 1) ≤ j := by exact_mod_cast hl
      have h1 := hxi.2
      have h2 := hxj.1
      linarith
    · have : ((j : ℝ) + 1) ≤ i := by exact_mod_cast hl
      have h1 := hxj.2
      have h2 := hxi.1
      linarith
  have hU : (⋃ i, f i) = Set.Ici Δ₀ := by
    ext x
    simp only [Set.mem_iUnion, Set.mem_Ici]
    constructor
    · rintro ⟨i, hi⟩
      have hi0 : (0 : ℝ) ≤ i := Nat.cast_nonneg i
      have := hi.1
      linarith
    · intro hx
      have hn : 0 ≤ x - Δ₀ := by linarith
      refine ⟨⌊x - Δ₀⌋₊, ?_, ?_⟩
      · have := Nat.floor_le hn
        linarith
      · have := Nat.lt_floor_add_one (x - Δ₀)
        linarith
  apply h0.2.2
  apply proj_eq_zero_of_toClm
  ext x
  have hc := E.proj_iUnion_disjoint f hf hdisj x
  have hs : (fun n => Finset.sum (Finset.range n) (fun i => (E.proj (f i) (hf i)).toClm x)) =
      fun _ => (0 : H) := by
    funext n
    apply Finset.sum_eq_zero
    intro i _
    rw [hzero i]
    rfl
  rw [hs] at hc
  have hlim := tendsto_nhds_unique hc tendsto_const_nhds
  have hproj : E.proj (Set.Ici Δ₀) measurableSet_Ici = E.proj (⋃ i, f i) (MeasurableSet.iUnion hf) :=
    E.proj_congr hU.symm _ _
  rw [hproj]
  simpa using hlim

end Bounded

/-- **Negated control.** The witness is not gapped at every positive rate. -/
theorem noFieldWightman_not_all_rates (m : ℝ) (hm : 0 < m) :
    ∃ Δ : ℝ, 0 < Δ ∧ ¬ (noFieldWightman m hm).hasMassGap Δ := by
  obtain ⟨B, hB⟩ := hasGap_bounded _ (noFieldWightman_hasMassGap m hm)
  refine ⟨|B| + 1, by positivity, fun h => ?_⟩
  have h1 := hB _ h
  have h2 := le_abs_self B
  linarith

namespace CommutationSkeptic
open Commutation FreeScalarVacuumAlgebraNet

/-- The colleague's model of the old statement, as a named net. -/
def scalarModel {FI : Type} [Fintype FI] [DecidableEq FI]
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_ : WightmanTheory FI H) : HKTheory.{0, 0} := scalarHK

/-- **The old transfer does not imply the commutation-form transfer, as statements of the axiom's shape, with
no premise left.** Universe zero, as in the colleague's own model statements. -/
theorem old_not_imp_new :
    ¬ ∀ net : (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H],
        WightmanTheory FI H → HKTheory.{0, 0}),
      (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H) (Δ : ℝ), qft.hasMassGap Δ → (net qft).hasMassGap Δ) →
      (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H) (Δ : ℝ), qft.hasMassGap Δ →
          HasCommutationClustering (net qft) Δ) := by
  intro hall
  exact scalar_not_clustering 1 (hall @scalarModel (fun _ _ hgap => scalar_hasMassGap hgap.1)
    (noFieldWightman 1 one_pos) 1 (noFieldWightman_hasMassGap 1 one_pos))

/-- A model of the commutation-form transfer, chosen per theory so that the rate cap never bites. -/
def capNet {FI : Type} [Fintype FI] [DecidableEq FI]
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) : HKTheory.{0, 0} :=
  open Classical in
  if h : ∃ M : ℝ, ∃ hM : 0 < M, ∀ Δ : ℝ, qft.hasMassGap Δ → Δ ≤ 2 * Real.pi * M then
    completion (theory h.choose h.choose_spec.choose)
  else onePointHK

theorem capNet_new {FI : Type} [Fintype FI] [DecidableEq FI]
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) (Δ : ℝ) (hgap : qft.hasMassGap Δ) :
    HasCommutationClustering (capNet qft) Δ := by
  unfold capNet
  split_ifs with h
  · exact (completion_clustering_exact _ _).2 ⟨hgap.1, h.choose_spec.choose_spec Δ hgap⟩
  · exact onePoint_hasCommutationClustering hgap.1

theorem capNet_not_old {FI : Type} [Fintype FI] [DecidableEq FI]
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) {Δ₀ : ℝ} (h0 : qft.hasMassGap Δ₀) (Δ : ℝ) :
    ¬ (capNet qft).hasMassGap Δ := by
  have hb : ∃ M : ℝ, ∃ hM : 0 < M, ∀ Δ : ℝ, qft.hasMassGap Δ → Δ ≤ 2 * Real.pi * M := by
    obtain ⟨B, hB⟩ := hasGap_bounded _ h0
    refine ⟨(|B| + 1) / (2 * Real.pi), by positivity, fun Δ hΔ => ?_⟩
    have h1 : Δ ≤ B := hB Δ hΔ
    have h2 : B ≤ |B| := le_abs_self B
    have hpi := Real.pi_pos
    have h3 : 2 * Real.pi * ((|B| + 1) / (2 * Real.pi)) = |B| + 1 := by field_simp
    rw [h3]
    linarith
  unfold capNet
  rw [dif_pos hb]
  exact completion_not_hasMassGap _ _ Δ

/-- **The commutation-form transfer does not imply the old transfer, with no premise left.** -/
theorem new_not_imp_old :
    ¬ ∀ net : (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H],
        WightmanTheory FI H → HKTheory.{0, 0}),
      (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H) (Δ : ℝ), qft.hasMassGap Δ →
          HasCommutationClustering (net qft) Δ) →
      (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H) (Δ : ℝ), qft.hasMassGap Δ → (net qft).hasMassGap Δ) := by
  intro hall
  have h1 := noFieldWightman_hasMassGap 1 one_pos
  exact capNet_not_old _ h1 1 (hall @capNet (fun q Δ hgap => capNet_new q Δ hgap)
    (noFieldWightman 1 one_pos) 1 h1)

end CommutationSkeptic
end PhysProof

#print axioms PhysProof.noFieldWightman
#print axioms PhysProof.noFieldWightman_hasMassGap
#print axioms PhysProof.noFieldWightman_vacuum_ne_zero
#print axioms PhysProof.hasGap_bounded
#print axioms PhysProof.noFieldWightman_not_all_rates
#print axioms PhysProof.CommutationSkeptic.old_not_imp_new
#print axioms PhysProof.CommutationSkeptic.capNet_new
#print axioms PhysProof.CommutationSkeptic.capNet_not_old
#print axioms PhysProof.CommutationSkeptic.new_not_imp_old
