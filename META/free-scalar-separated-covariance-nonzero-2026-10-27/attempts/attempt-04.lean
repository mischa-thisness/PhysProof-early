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
      simpa [hb1] using hw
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
    rw [he]
    exact hp
  obtain ⟨ε, hε, hh⟩ := positive_height_control m hm _ _ hpos
  apply exists_nonzero_covariance m hm hO hO (star C) C _ hW hWne hWsub
  refine ⟨temporal (((ε / 2 : ℝ) : ℂ) * Complex.I), ?_,
    (hh (ε / 2) (half_pos hε) (half_lt_self hε)).2⟩
  simpa only [futureTube, mem_setOf_eq, temporal_margin, Complex.mul_im,
    Complex.ofReal_re, Complex.I_im, mul_one, Complex.ofReal_im, Complex.I_re,
    mul_zero, add_zero] using half_pos hε

#check convex_futureTube
assert_pure_kernel convex_futureTube
assert_pure_kernel eqOn_zero_of_convex
assert_pure_kernel real_ball_meets_futureTube
assert_pure_kernel exists_nonzero_covariance
assert_pure_kernel centered_nonzero_on_open
#print axioms convex_futureTube
#print axioms eqOn_zero_of_convex
#print axioms real_ball_meets_futureTube
#print axioms exists_nonzero_covariance
#print axioms centered_nonzero_on_open

end PhysProof.FreeScalarSeparatedCovarianceNonzero
