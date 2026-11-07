import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-! Probe against the OVERLAY olean of the candidate HaagKastler.lean. Not part of the build. -/

noncomputable section
open Set
namespace PhysProof.HasCollarProbe
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLorentzFrameClustering
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering

variable (m : ℝ) (hm : 0 < m)

/-! The HK-level helpers are definitionally the downstream ones. -/
theorem frameTime_eq (g : PoincareCover) :
    MinkowskiFrame.frameTime g = FreeScalarLorentzFrameClustering.frameTime g := rfl

theorem directionTranslate_eq (u : MinkowskiSpace) (t : ℝ) (O : Set MinkowskiSpace) :
    MinkowskiFrame.directionTranslate u t O =
      FreeScalarLorentzFrameClustering.directionTranslate u t O := rfl

/-- The frame collar pulls back to a coordinate-time collar on the untransformed regions. -/
theorem lab_collar_of_frame_collar (g : PoincareCover) (O V : Set MinkowskiSpace) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r →
      MinkowskiFrame.directionTranslate (MinkowskiFrame.frameTime g) t
          (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O)) :
    ∀ t : ℝ, |t| < r → poincareActOnRegion (timeElement t) V ⊆ causalComplement O := by
  intro t ht
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hmem : pointAction g (x) ∈ poincareActOnRegion g O := by
    rw [region_eq_image]; exact mem_image_of_mem _ hx
  have hshift : pointAction g y + t • MinkowskiFrame.frameTime g ∈
      MinkowskiFrame.directionTranslate (MinkowskiFrame.frameTime g) t
        (poincareActOnRegion g V) := by
    refine ⟨pointAction g y, ?_, rfl⟩
    rw [region_eq_image]; exact mem_image_of_mem _ hy
  have h := hc t ht hshift _ hmem
  rw [frameTime_eq, ← pointAction_add_time, pointAction_square] at h
  exact h

/-- **The actual free scalar net satisfies `HKTheory.hasCollarMassGap` at rate `2πm`,
constant `1`, with no premise.** -/
theorem theory_hasCollarMassGap :
    (theory m hm).hasCollarMassGap (2 * Real.pi * m) := by
  refine ⟨by positivity, 1, one_pos, ?_⟩
  intro g O V a b r hr hc
  have hlab := lab_collar_of_frame_collar g O V hc
  obtain ⟨a₀, rfl⟩ := transform_surjective m hm g O a
  obtain ⟨b₀, rfl⟩ := transform_surjective m hm g V b
  have hbase := FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm O V hr hlab a₀ b₀
  have hcov := localCovariance_transform m hm g O V a₀ b₀
  have hna := norm_transform m hm g O a₀
  have hnb := norm_transform m hm g V b₀
  have hgoal : ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V)
      (transform m hm g O a₀) (transform m hm g V b₀)‖ ≤
      ‖((transform m hm g O a₀ : regionAlgebra m hm _) :
          ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖((transform m hm g V b₀ : regionAlgebra m hm _) :
          ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * r) := by
    rw [hcov, hna, hnb]
    exact hbase
  rw [one_mul]
  exact hgoal

/-- The chain as used on the actual net. -/
example {Δ : ℝ} (h : (theory m hm).hasMassGap Δ) : (theory m hm).hasCollarMassGap Δ :=
  HKTheory.hasCollarMassGap_of_hasMassGap _ h

/-- The collar gap still gives invariant-distance clustering at fixed time width. -/
theorem time_width_of_hasCollarMassGap (hk : HKTheory) {Δ : ℝ} (h : hk.hasCollarMassGap Δ) :
    ∃ C : ℝ, 0 < C ∧ ∀ (D : ℝ), 0 ≤ D → ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
      (a : hk.net.algebra (poincareActOnRegion g O))
      (b : hk.net.algebra (poincareActOnRegion g V)) (d : ℝ), 0 < d →
      (∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D) →
      (∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
      ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
        - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
        ≤ (C * Real.exp (Δ * D)) * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * d) := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨C, hC, fun D hD g O V a b d hd hw hs => ?_⟩
  have hlab := time_collar hd hD hw hs
  have hframe : ∀ t : ℝ, |t| < collarRadius d D →
      MinkowskiFrame.directionTranslate (MinkowskiFrame.frameTime g) t
          (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O) := by
    intro t ht
    rw [directionTranslate_eq, frameTime_eq, frame_direction_translate, region_eq_image,
      region_eq_image]
    rintro _ ⟨y, hy, rfl⟩ _ ⟨x, hx, rfl⟩
    have := hlab t ht hy x hx
    change 0 < lorentzInner (pointAction g y - pointAction g x)
      (pointAction g y - pointAction g x)
    rw [pointAction_square]
    exact this
  have hmain := hb g O V a b _ (collarRadius_pos hd hD) hframe
  refine hmain.trans ?_
  have he : Real.exp (-Δ * collarRadius d D) ≤ Real.exp (Δ * D) * Real.exp (-Δ * d) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have hs' := distance_sub_width_le_radius (D := D) hd.le
    nlinarith
  calc C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * collarRadius d D)
      ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * (Real.exp (Δ * D) * Real.exp (-Δ * d)) :=
        mul_le_mul_of_nonneg_left he (by positivity)
    _ = _ := by ring

/-- The retargeted axiom is a logical consequence of the old axiom's shape: this states
that the new transfer is weaker, for any net. -/
theorem new_transfer_of_old_transfer {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) (hk : HKTheory)
    (hold : ∀ Δ : ℝ, qft.hasMassGap Δ → hk.hasMassGap Δ) :
    ∀ Δ : ℝ, qft.hasMassGap Δ → hk.hasCollarMassGap Δ :=
  fun Δ hΔ => hk.hasCollarMassGap_of_hasMassGap (hold Δ hΔ)

end PhysProof.HasCollarProbe

open PhysProof PhysProof.HasCollarProbe

#print axioms PhysProof.MinkowskiFrame.frameTime
#print axioms PhysProof.MinkowskiFrame.directionTranslate
#print axioms PhysProof.MinkowskiFrame.lorentzInner_lorentzAction
#print axioms PhysProof.MinkowskiFrame.frameTime_unit
#print axioms PhysProof.MinkowskiFrame.square_add_direction
#print axioms PhysProof.MinkowskiFrame.sq_ge_of_collar
#print axioms PhysProof.MinkowskiFrame.completed_pairs_of_collar
#print axioms PhysProof.HKTheory.hasCollarMassGap
#print axioms PhysProof.HKTheory.hasCollarMassGap_of_hasCausallyCompleteMassGap
#print axioms PhysProof.HKTheory.hasCollarMassGap_of_hasMassGap
#print axioms PhysProof.HasCollarProbe.theory_hasCollarMassGap
#print axioms PhysProof.HasCollarProbe.lab_collar_of_frame_collar
#print axioms PhysProof.HasCollarProbe.time_width_of_hasCollarMassGap
#print axioms PhysProof.HasCollarProbe.new_transfer_of_old_transfer
#print axioms PhysProof.wightman_to_haagKastler
#print axioms PhysProof.wightman_to_haagKastler_unconditional
#print axioms PhysProof.borchersWightmanHKNetProperty
#print axioms PhysProof.BorchersWightmanHKNetProperty
#print axioms PhysProof.BorchersWightmanHKNetProperty.gap_transfer
#print axioms PhysProof.BorchersWightmanHKNetProperty.hk_hasCollarMassGap
#print axioms PhysProof.BorchersWightmanHKNetProperty.exists_hk_hasCollarMassGap_of_qft
#print axioms PhysProof.BorchersWightmanHKNetProperty.iff_existential
#print axioms PhysProof.massGap_information_bridge
#check @PhysProof.borchers_wightman_hk_gap_transfer
#check @PhysProof.wightman_to_haagKastler_unconditional
#check @PhysProof.HasCollarProbe.theory_hasCollarMassGap
