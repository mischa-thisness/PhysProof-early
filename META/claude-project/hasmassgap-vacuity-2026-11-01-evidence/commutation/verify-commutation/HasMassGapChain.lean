import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-! Read-only probes for the hasMassGap vacuity review (2026-11-04). Not part of the build. -/

noncomputable section
open Set
namespace PhysProof.HasMassGapProbe
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLorentzFrameClustering
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering

variable (m : ℝ) (hm : 0 < m)

/-! ## P1: hasMassGap is exactly the bounded estimate, up to the factor 16,
and it dies with the fixed-norm tube approximation. -/

/-- The actual stored predicate forces the bounded-region estimate. -/
theorem bounded_estimate_of_hasMassGap {Δ : ℝ} (h : (theory m hm).hasMassGap Δ) :
    ∃ C : ℝ, 0 < C ∧ BoundedCovarianceEstimate m hm Δ C := by
  obtain ⟨_, C, hC, hb⟩ := h
  refine ⟨C, hC, fun O V _ _ A B hl d hd hs => ?_⟩
  exact hb O V A B hl d hd hs

/-- The stored predicate on the actual free scalar net is equivalent to the
existence of a bounded estimate. -/
theorem hasMassGap_iff_bounded_estimate {Δ : ℝ} (hΔ : 0 < Δ) :
    (theory m hm).hasMassGap Δ ↔ ∃ C : ℝ, 0 < C ∧ BoundedCovarianceEstimate m hm Δ C :=
  ⟨bounded_estimate_of_hasMassGap m hm, fun ⟨C, hC, hb⟩ =>
    hasMassGap_of_bounded_estimate m hm Δ C hΔ hC hb⟩

/-- **The whole finding as one kernel statement.** If the nonzero separated
witness has a fixed-norm tube approximation, the actual free scalar net has
no `hasMassGap` at any rate. Only the approximation premise is open. -/
theorem not_hasMassGap_of_tube_approximation :
    ∃ A : regionAlgebra m hm FreeScalarCompactLocalMode.box,
      ∃ D : regionAlgebra m hm FreeScalarSeparatedCovarianceNonzero.separatedBox,
        vacuumCovariance m hm A D ≠ 0 ∧
        ∀ K : ℝ, 0 ≤ K → TubeVacuumApproximation m hm D K →
          ∀ Δ : ℝ, ¬ (theory m hm).hasMassGap Δ := by
  obtain ⟨A, D, hne, hall⟩ := actual_pair_incompatibility_control m hm
  refine ⟨A, D, hne, fun K hK happ Δ hgap => ?_⟩
  obtain ⟨C, hC, hb⟩ := bounded_estimate_of_hasMassGap m hm hgap
  exact hall K hK happ Δ C hgap.1 hC.le hb

/-! ## P2: the time-collar form of the gap holds on the actual net. -/

/-- Fredenhagen-form clustering: a uniform constant, and decay in the radius of a
common time-translation locality collar measured in any public Poincare frame. -/
def HasCollarMassGap (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
      (a : hk.net.algebra (poincareActOnRegion g O))
      (b : hk.net.algebra (poincareActOnRegion g V)) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r →
        directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
          causalComplement (poincareActOnRegion g O)) →
      ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
        - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
        ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r)

/-- The frame collar pulls back to a coordinate-time collar on the untransformed
regions, using invariance of the Lorentz square under the point action. -/
theorem lab_collar_of_frame_collar (g : PoincareCover) (O V : Set MinkowskiSpace) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r →
      directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O)) :
    ∀ t : ℝ, |t| < r → poincareActOnRegion (timeElement t) V ⊆ causalComplement O := by
  intro t ht
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hmem : pointAction g (x) ∈ poincareActOnRegion g O := by
    rw [region_eq_image]; exact mem_image_of_mem _ hx
  have hshift : pointAction g y + t • frameTime g ∈
      directionTranslate (frameTime g) t (poincareActOnRegion g V) := by
    refine ⟨pointAction g y, ?_, rfl⟩
    rw [region_eq_image]; exact mem_image_of_mem _ hy
  have h := hc t ht hshift _ hmem
  rw [← pointAction_add_time, pointAction_square] at h
  exact h

/-- **The actual free scalar net satisfies the collar gap at rate `2πm`, constant `1`,
with no premise.** -/
theorem theory_hasCollarMassGap :
    HasCollarMassGap (theory m hm) (2 * Real.pi * m) := by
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
      ‖((transform m hm g O a₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖((transform m hm g V b₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * r) := by
    rw [hcov, hna, hnb]
    exact hbase
  rw [one_mul]
  exact hgoal


/-! ## P2c: the three predicates are nested, at the same constant and rate. -/

/-- A collar forces the all-pairs interval: `(q + t u)² > 0` for `|t| < r` gives `q² ≥ r²`. -/
theorem sq_ge_of_collar {q u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r)
    (h : ∀ t : ℝ, |t| < r → 0 < lorentzInner (q + t • u) (q + t • u)) :
    r ^ 2 ≤ lorentzInner q q := by
  by_contra hlt
  push Not at hlt
  have hsq (t : ℝ) (ht : |t| < r) :
      0 < lorentzInner q q + 2 * t * lorentzInner q u - t ^ 2 := by
    have := h t ht
    rw [square_add_direction, hu] at this
    linarith
  set Q := lorentzInner q q
  set P := lorentzInner q u
  have hQ0 : 0 < Q := by simpa using hsq 0 (by simpa using hr)
  set s := Real.sqrt ((Q + r ^ 2) / 2) with hs
  have hs2 : s ^ 2 = (Q + r ^ 2) / 2 := Real.sq_sqrt (by positivity)
  have hs0 : 0 ≤ s := Real.sqrt_nonneg _
  have hsr : s < r := by
    apply lt_of_pow_lt_pow_left₀ 2 hr.le
    rw [hs2]; linarith
  have habs : |s| < r := by rwa [abs_of_nonneg hs0]
  have habs' : |-s| < r := by rwa [abs_neg]
  by_cases hP : 0 ≤ P
  · have := hsq (-s) habs'
    nlinarith
  · push Not at hP
    have := hsq s habs
    nlinarith

/-- `frameTime` is exactly the direction used by `HasCollarMassGap`. Collar passes to
causal completions: a time collar on `(O, V)` is a time collar on `(O'', V'')`. -/
theorem completed_pairs_of_collar {O V : Set MinkowskiSpace} {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O) :
    ∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V,
      lorentzInner (x - y) (x - y) ≥ r ^ 2 := by
  intro x hx y hy
  have hq : ∀ t : ℝ, |t| < r →
      0 < lorentzInner ((y - x) + t • u) ((y - x) + t • u) := by
    intro t ht
    -- O ⊆ (V+tu)', hence O'' ⊆ (V+tu)'
    have hO : O ⊆ causalComplement (directionTranslate u t V) := by
      intro w hw z hz
      rw [lorentzInner_sub_self_comm]
      exact hc t ht hz w hw
    have hO'' : x ∈ causalComplement (directionTranslate u t V) := by
      have h1 := causalCompletion_mono hO hx
      have h2 := causalComplement_causalCompletion (directionTranslate u t V)
      unfold causalCompletion at h1 h2
      rwa [h2] at h1
    -- x - t u ∈ V'
    have hV' : x - t • u ∈ causalComplement V := by
      intro v hv
      have hmem : v + t • u ∈ directionTranslate u t V := ⟨v, hv, rfl⟩
      have := hO'' _ hmem
      have heq : x - t • u - v = x - (v + t • u) := by abel
      rwa [heq]
    have := hy (x - t • u) hV'
    have heq : y - (x - t • u) = (y - x) + t • u := by abel
    rwa [heq] at this
  have := sq_ge_of_collar hu hr hq
  rw [lorentzInner_sub_self_comm] at this
  exact this

/-- **Chain, top link.** `hasMassGap` implies `hasCausallyCompleteMassGap`
(already on main) and the latter implies the collar gap at the same `Δ`, `C`. -/
theorem hasCollarMassGap_of_hasCausallyCompleteMassGap (hk : HKTheory) {Δ : ℝ}
    (h : hk.hasCausallyCompleteMassGap Δ) : HasCollarMassGap hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, fun g O V a b r hr hc => ?_⟩
  have hu := frameTime_unit g
  have h0 := hc 0 (by simpa using hr)
  have hloc : poincareActOnRegion g V ⊆ causalComplement (poincareActOnRegion g O) := by
    intro y hy
    apply h0
    exact ⟨y, hy, by simp⟩
  exact hb _ _ a b hloc r hr (completed_pairs_of_collar hu hr hc)

/-- The collar gap is the weakest of the three. -/
theorem hasCollarMassGap_of_hasMassGap (hk : HKTheory) {Δ : ℝ}
    (h : hk.hasMassGap Δ) : HasCollarMassGap hk Δ :=
  hasCollarMassGap_of_hasCausallyCompleteMassGap hk
    (hk.hasCausallyCompleteMassGap_of_hasMassGap h)

/-! ## P2d: the collar gap still gives invariant-distance clustering at fixed time width. -/

theorem time_width_of_hasCollarMassGap (hk : HKTheory) {Δ : ℝ} (h : HasCollarMassGap hk Δ) :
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
      directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O) := by
    intro t ht
    rw [frame_direction_translate, region_eq_image, region_eq_image]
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

#print axioms hasCollarMassGap_of_hasCausallyCompleteMassGap
#print axioms hasCollarMassGap_of_hasMassGap
#print axioms time_width_of_hasCollarMassGap

#print axioms not_hasMassGap_of_tube_approximation
#print axioms hasMassGap_iff_bounded_estimate
#print axioms lab_collar_of_frame_collar
#print axioms theory_hasCollarMassGap
end PhysProof.HasMassGapProbe
