import PhysProof.Physics.QFT.FreeField.FreeScalarUniformCovarianceTransfer
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDomainExtension

/-!
# Nonzero separated covariance in every open locality neighborhood

The actual free-scalar coefficient cannot vanish on an ambient-open real
locality neighborhood when its strict future-tube continuation is nonzero.
This earns existence somewhere in each neighborhood, not pointwise
nonvanishing, a lower bound, a timelike-tube density theorem, or an HK gap.
-/

noncomputable section
open Set Filter Metric
open scoped Topology

namespace PhysProof.FreeScalarSeparatedCovarianceNonzero
open FreeScalarFutureTubeCorrelation FreeScalarMassiveJointSupport
open FreeScalarLocalityDomainExtension FreeScalarVacuumAlgebraNet

/-- The actual strict future tube is convex over the real scalars. -/
theorem convex_futureTube : Convex ℝ futureTube := by
  intro z hz w hw a b ha hb hab
  have him : imagPart (a • z + b • w) = a • imagPart z + b • imagPart w := by
    ext i
    simp [imagPart, Complex.real_smul, Complex.mul_im]
  have hsp : spatialPart (a • imagPart z + b • imagPart w) =
      a • spatialPart (imagPart z) + b • spatialPart (imagPart w) := by
    ext i
    simp [spatialPart]
  have hn : ‖spatialPart (imagPart (a • z + b • w))‖ ≤
      a * ‖spatialPart (imagPart z)‖ + b * ‖spatialPart (imagPart w)‖ := by
    rw [him, hsp]
    exact (norm_add_le _ _).trans_eq (by rw [norm_smul, norm_smul,
      Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg ha, abs_of_nonneg hb])
  have hm : 0 < a * margin z + b * margin w := by
    by_cases ha0 : a = 0
    · subst a
      have hb1 : b = 1 := by simpa using hab
      simpa [hb1] using! hw
    · exact add_pos_of_pos_of_nonneg (mul_pos (lt_of_le_of_ne ha (Ne.symm ha0)) hz)
        (mul_nonneg hb hw.le)
  change 0 < margin (a • z + b • w)
  simp only [margin, him, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at *
  nlinarith

/-- One-variable uniqueness on affine complex lines propagates a local zero set
through an open convex domain. No multivariable power-series claim is used. -/
theorem eqOn_zero_of_convex {D : Set ComplexSpacetime} (hD : IsOpen D)
    (hc : Convex ℝ D) {f : ComplexSpacetime → ℂ} (hf : DifferentiableOn ℂ f D)
    {z₀ : ComplexSpacetime} (hz₀ : z₀ ∈ D) (hzero : f =ᶠ[𝓝 z₀] 0) :
    EqOn f 0 D := by
  letI : IsBoundedSMul ℝ ℂ := NormedSpace.toIsBoundedSMul
  letI : ContinuousSMul ℝ ℂ := IsBoundedSMul.continuousSMul
  intro z hz
  let L : ℂ →L[ℂ] ComplexSpacetime :=
    (ContinuousLinearMap.id ℂ ℂ).smulRight (z - z₀)
  let line : ℂ → ComplexSpacetime := fun w => z₀ + L w
  let U := line ⁻¹' D
  have hline : Differentiable ℂ line := (differentiable_const z₀).add L.differentiable
  have hopen : IsOpen U := hD.preimage hline.continuous
  have hconv : Convex ℝ U :=
    (hc.translate_preimage_right z₀).linear_preimage (L.restrictScalars ℝ).toLinearMap
  have h0 : (0 : ℂ) ∈ U := by simpa [U, line] using hz₀
  have h1 : (1 : ℂ) ∈ U := by simpa [U, line, L] using hz
  have hana : AnalyticOnNhd ℂ (fun w => f (line w)) U := by
    apply DifferentiableOn.analyticOnNhd _ hopen
    intro w hw
    exact ((hf _ hw).differentiableAt (hD.mem_nhds hw)).comp w (hline w) |>.differentiableWithinAt
  have he : (fun w => f (line w)) =ᶠ[𝓝 (0 : ℂ)] 0 := by
    have ht : Tendsto line (𝓝 0) (𝓝 z₀) := by
      simpa [line] using hline.continuous.continuousAt.tendsto (x := (0 : ℂ))
    exact hzero.comp_tendsto ht
  have hh := hana.eqOn_zero_of_preconnected_of_eventuallyEq_zero hconv.isPreconnected h0 he
  simpa [line, L] using hh h1

/-- Every positive real-centered complex ball meets the strict future tube. -/
theorem real_ball_meets_futureTube (c : MinkowskiSpace) {r : ℝ} (hr : 0 < r) :
    (ball (ofRealSpace c) r ∩ futureTube).Nonempty := by
  let τ : ℝ := r / 2
  let z := ofRealSpace c + temporal ((τ : ℂ) * Complex.I)
  refine ⟨z, ?_, ?_⟩
  · rw [mem_ball, dist_eq_norm]
    have he : z - ofRealSpace c = temporal ((τ : ℂ) * Complex.I) := by dsimp [z]; abel
    rw [he]
    have hn : ‖temporal ((τ : ℂ) * Complex.I)‖ = τ := by
      rw [temporal, Pi.norm_single, norm_mul, Complex.norm_I, mul_one,
        Complex.norm_real, Real.norm_eq_abs, abs_of_pos (half_pos hr)]
    rw [hn]
    exact half_lt_self hr
  · change 0 < margin z
    rw [show z = ofRealSpace c + temporal ((τ : ℂ) * Complex.I) from rfl,
      margin_real_add]
    rw [temporal_margin]
    simpa only [Complex.mul_im, Complex.ofReal_re, Complex.I_im, mul_one,
      Complex.ofReal_im, Complex.I_re, mul_zero, add_zero] using (half_pos hr)

variable (m : ℝ) (hm : 0 < m)
open FreeScalarTubeBoundaryGluing FreeScalarLocalityAmbientExtension

/-- An actual nonzero future-tube coefficient cannot vanish on any nonempty
ambient-open real subset of its locality interior. -/
theorem exists_nonzero_covariance {O V W : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (hne : ∃ z ∈ futureTube,
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) z ≠ 0)
    (hW : IsOpen W) (hWne : W.Nonempty)
    (hWsub : W ⊆ interior (localityDomain O V)) :
    ∃ x ∈ W, vacuumState m hm
        (embed m hm O A * action m hm (translationElement x) (embed m hm V B)) -
      vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B) ≠ 0 := by
  by_contra h
  push Not at h
  obtain ⟨c, hc⟩ := hWne
  have hcD := (real_mem_continuationDomain_iff hO hV c).2 (hWsub hc)
  obtain ⟨r₁, hr₁, hball₁⟩ := Metric.isOpen_iff.mp
    (isOpen_continuationDomain O V) (ofRealSpace c) hcD
  obtain ⟨r₂, hr₂, hball₂⟩ := Metric.isOpen_iff.mp hW c hc
  let r := min r₁ r₂
  have hr : 0 < r := lt_min hr₁ hr₂
  have hball : ball (ofRealSpace c) r ⊆ continuationDomain O V :=
    (ball_subset_ball (min_le_left _ _)).trans hball₁
  have hf : DifferentiableOn ℂ (continuation m hm A B) (ball (ofRealSpace c) r) :=
    (differentiableOn_continuation m hm A B).mono hball
  have hreal : ∀ x : MinkowskiSpace, ofRealSpace x ∈ ball (ofRealSpace c) r →
      continuation m hm A B (ofRealSpace x) = 0 := by
    intro x hx
    have hxW : x ∈ W := by
      apply hball₂
      rw [mem_ball, dist_eq_norm] at hx ⊢
      rw [← ofRealSpace_sub, norm_ofRealSpace] at hx
      exact hx.trans_le (min_le_right _ _)
    rw [continuation_real m hm hO hV A B (hWsub hxW)]
    exact h x hxW
  have hzero : EqOn (continuation m hm A B) 0 (ball (ofRealSpace c) r) := by
    intro z hz
    exact RealCenteredBallGluing.eqOn_overlap c c r r hf (differentiableOn_const (0 : ℂ))
      (fun x hx => hreal x hx.1) ⟨hz, hz⟩
  obtain ⟨z₀, hzball, hztube⟩ := real_ball_meets_futureTube c hr
  have he : (observableCorrelation m hm (embed m hm O A) (embed m hm V B))
      =ᶠ[𝓝 z₀] 0 := by
    filter_upwards [isOpen_ball.mem_nhds hzball, isOpen_futureTube.mem_nhds hztube] with z hz ht
    rw [← continuation_upper m hm A B ht]
    exact hzero hz
  have hzall := eqOn_zero_of_convex isOpen_futureTube convex_futureTube
    (fun z hz => (differentiableAt_observableCorrelation m hm _ _ hz).differentiableWithinAt)
    hztube he
  obtain ⟨z, hz, hn⟩ := hne
  exact hn (hzall hz)

/-- Positive variance of a centered actual local observable discharges the
nonzero tube premise using the already proved strong boundary continuity. -/
theorem centered_nonzero_on_open {O W : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (C : regionAlgebra m hm O)
    (hC : vacuumState m hm (embed m hm O C) = 0)
    (hp : 0 < (vacuumState m hm (star (embed m hm O C) * embed m hm O C)).re)
    (hW : IsOpen W) (hWne : W.Nonempty)
    (hWsub : W ⊆ interior (localityDomain O O)) :
    ∃ x ∈ W, vacuumState m hm
        (embed m hm O (star C) * action m hm (translationElement x) (embed m hm O C)) -
      vacuumState m hm (embed m hm O (star C)) * vacuumState m hm (embed m hm O C) ≠ 0 := by
  have hpos : 0 < (observableCorrelation m hm (embed m hm O (star C))
      (embed m hm O C) 0).re := by
    have he := observableCorrelation_real m hm (embed m hm O (star C)) (embed m hm O C) 0
    have hx : ofRealSpace 0 = 0 := by ext i; simp [ofRealSpace]
    have hg : (1 : PoincareCover) = (0, 1) := rfl
    rw [hx, ← hg, action_one, hC, mul_zero, sub_zero, map_star] at he
    rw [map_star, he]
    exact hp
  obtain ⟨ε, hε, hh⟩ := positive_height_control m hm _ _ hpos
  apply exists_nonzero_covariance m hm hO hO (star C) C _ hW hWne hWsub
  refine ⟨temporal (((ε / 2 : ℝ) : ℂ) * Complex.I), ?_,
    (hh (ε / 2) (half_pos hε) (half_lt_self hε)).2⟩
  simpa only [futureTube, mem_setOf_eq, temporal_margin, Complex.mul_im,
    Complex.ofReal_re, Complex.I_im, mul_one, Complex.ofReal_im, Complex.I_re,
    mul_zero, add_zero] using half_pos hε

open FreeScalarCompactLocalMode FreeScalarSubregionClustering
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

/-- A fixed spatial center, used independently of the observable. -/
def separatedCenter : MinkowskiSpace := ![0, 24, 0, 0]

/-- An ambient-open four-dimensional family of separated translations. -/
def separatedNeighborhood : Set MinkowskiSpace := ball separatedCenter (1 / 4)

/-- A fixed bounded box containing every translated unit box in the neighborhood. -/
def separatedBox : Set MinkowskiSpace :=
  {x | ∀ i : Fin 4, |x i - separatedCenter i| < 3 / 2}

theorem separatedBox_eq_ball : separatedBox = ball separatedCenter (3 / 2) := by
  ext x
  simp only [separatedBox, mem_setOf_eq, mem_ball, dist_eq_norm,
    pi_norm_lt_iff (by norm_num : (0 : ℝ) < 3 / 2), Pi.sub_apply, Real.norm_eq_abs]

theorem separatedBox_bounded : Bornology.IsBounded separatedBox := by
  rw [separatedBox_eq_ball]
  exact Metric.isBounded_ball

theorem separatedBox_open : IsOpen separatedBox := by
  rw [separatedBox_eq_ball]
  exact isOpen_ball

theorem separatedBox_nonempty : separatedBox.Nonempty := by
  rw [separatedBox_eq_ball]
  exact ⟨separatedCenter, mem_ball_self (by norm_num)⟩

/-- Every pair in the two fixed boxes has squared invariant separation at least 400. -/
theorem separatedBox_separation : ∀ a ∈ box, ∀ b ∈ separatedBox,
    (20 : ℝ) ^ 2 ≤ lorentzInner (a - b) (a - b) := by
  intro a ha b hb
  have ha0 := abs_lt.mp (ha 0)
  have ha1 := abs_lt.mp (ha 1)
  have hb0 := abs_lt.mp (hb 0)
  have hb1 := abs_lt.mp (hb 1)
  norm_num [separatedCenter] at hb0 hb1
  have ht : (a 0 - b 0) ^ 2 < 25 / 4 := by nlinarith
  have hs : (a 1 - b 1) ^ 2 > 1849 / 4 := by nlinarith
  rw [lorentz_square]
  simp only [Pi.sub_apply]
  nlinarith [sq_nonneg (a 2 - b 2), sq_nonneg (a 3 - b 3)]

theorem shifted_box_subset {x : MinkowskiSpace} (hx : x ∈ separatedNeighborhood) :
    poincareActOnRegion (translationElement x) box ⊆ separatedBox := by
  rw [translationElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ i
  have hc : |x i - separatedCenter i| < 1 / 4 := by
    have hnorm : ‖x - separatedCenter‖ < 1 / 4 := hx
    have hi : |x i - separatedCenter i| ≤ ‖x - separatedCenter‖ := by
      simpa only [Pi.sub_apply, Real.norm_eq_abs] using norm_le_pi_norm (x - separatedCenter) i
    exact hi.trans_lt hnorm
  have he : (y + x) i - separatedCenter i = y i + (x i - separatedCenter i) := by simp; ring
  rw [he]
  exact (abs_add_le _ _).trans_lt (by linarith [hy i])

/-- The whole open translation neighborhood lies in the actual locality interior. -/
theorem separatedNeighborhood_subset_interior :
    separatedNeighborhood ⊆ interior (localityDomain box box) := by
  apply isOpen_ball.subset_interior_iff.mpr
  intro x hx y hy a ha
  have hh := separatedBox_separation a ha y (shifted_box_subset hx hy)
  have hp : (0 : ℝ) < 20 ^ 2 := by norm_num
  rw [FreeScalarLocalityNeighborhood.lorentz_sub_comm]
  exact lt_of_lt_of_le hp hh

/-- Both the real translation family and the fixed remote box are nonempty. -/
theorem separatedNeighborhood_nonempty : separatedNeighborhood.Nonempty :=
  ⟨separatedCenter, mem_ball_self (by norm_num)⟩

/-- A genuine centered, nonscalar unit-box observable has nonzero covariance
somewhere in every nonempty ambient-open locality neighborhood. -/
theorem local_observable_nonzero_control :
    ∃ C : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box C) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re ∧
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      ∀ W : Set MinkowskiSpace, IsOpen W → W.Nonempty →
        W ⊆ interior (localityDomain box box) →
        ∃ x ∈ W, vacuumState m hm
            (embed m hm box (star C) * action m hm (translationElement x) (embed m hm box C)) -
          vacuumState m hm (embed m hm box (star C)) * vacuumState m hm (embed m hm box C) ≠ 0 := by
  obtain ⟨C, hC, hp, hn⟩ := FreeScalarCompactLocalMode.local_observable_control m hm
  exact ⟨C, hC, hp, hn, fun _ hW hne hsub =>
    centered_nonzero_on_open m hm box_bounded C hC hp hW hne hsub⟩

/-- Actual bounded operators in two fixed spacelike separated box algebras have
nonzero connected covariance. The second operator is the actual translate of C;
the translation is selected inside the four-dimensional open neighborhood. -/
theorem separated_box_nonzero_control :
    ∃ C : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box C) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re ∧
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      ∃ x ∈ separatedNeighborhood, ∃ D : regionAlgebra m hm separatedBox,
        embed m hm separatedBox D = action m hm (translationElement x) (embed m hm box C) ∧
        vacuumState m hm (embed m hm separatedBox D) = 0 ∧
        localCovariance m hm box separatedBox (star C) D ≠ 0 := by
  obtain ⟨C, hC, hp, hn, hh⟩ := local_observable_nonzero_control m hm
  obtain ⟨x, hx, hne⟩ := hh separatedNeighborhood isOpen_ball
    separatedNeighborhood_nonempty separatedNeighborhood_subset_interior
  let D := inclusion m hm (shifted_box_subset hx) (transform m hm (translationElement x) box C)
  have he : embed m hm separatedBox D = action m hm (translationElement x) (embed m hm box C) := by
    dsimp only [D]
    rw [embed_inclusion, embed_transform]
  refine ⟨C, hC, hp, hn, x, hx, D, he, ?_, ?_⟩
  · rw [he, vacuumState_invariant, hC]
  · have hi := vacuumState_invariant m hm (translationElement x) (embed m hm box C)
    simpa only [localCovariance, he, hi] using hne

/-- Nonvanishing requires the earned excitation: the zero observable gives zero
covariance at every real translation, including the separated neighborhood. -/
theorem zero_covariance_control (B : globalAlgebra m hm) (x : MinkowskiSpace) :
    vacuumState m hm ((0 : globalAlgebra m hm) * action m hm (translationElement x) B) -
      vacuumState m hm (0 : globalAlgebra m hm) * vacuumState m hm B = 0 := by
  simp

#check separatedCenter
#check separatedNeighborhood
#check separatedBox
#check exists_nonzero_covariance
#check separated_box_nonzero_control

example : separatedCenter ∈ separatedNeighborhood := mem_ball_self (by norm_num)
example : ∀ a ∈ box, ∀ b ∈ separatedBox, (20 : ℝ) ^ 2 ≤
    lorentzInner (a - b) (a - b) := separatedBox_separation

#check convex_futureTube
assert_pure_kernel convex_futureTube
assert_pure_kernel eqOn_zero_of_convex
assert_pure_kernel real_ball_meets_futureTube
assert_pure_kernel exists_nonzero_covariance
assert_pure_kernel centered_nonzero_on_open
assert_pure_kernel separatedCenter
assert_pure_kernel separatedNeighborhood
assert_pure_kernel separatedBox
assert_pure_kernel separatedBox_eq_ball
assert_pure_kernel separatedBox_bounded
assert_pure_kernel separatedBox_open
assert_pure_kernel separatedBox_nonempty
assert_pure_kernel separatedBox_separation
assert_pure_kernel shifted_box_subset
assert_pure_kernel separatedNeighborhood_subset_interior
assert_pure_kernel separatedNeighborhood_nonempty
assert_pure_kernel local_observable_nonzero_control
assert_pure_kernel separated_box_nonzero_control
assert_pure_kernel zero_covariance_control
#print axioms convex_futureTube
#print axioms eqOn_zero_of_convex
#print axioms exists_nonzero_covariance
#print axioms centered_nonzero_on_open
#print axioms separatedBox_separation
#print axioms separatedNeighborhood_subset_interior

#print axioms local_observable_nonzero_control
#print axioms separated_box_nonzero_control
#print axioms zero_covariance_control

end PhysProof.FreeScalarSeparatedCovarianceNonzero
