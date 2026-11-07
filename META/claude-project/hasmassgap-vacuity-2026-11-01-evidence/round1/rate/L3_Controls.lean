import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-! Lens 3 skeptic controls for HasCollarMassGap. Not part of the build. -/

noncomputable section
open Set
namespace PhysProof.Lens3
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLorentzFrameClustering
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarTubeBoundaryGluing FreeScalarLocalityNeighborhood

variable (m : ℝ) (hm : 0 < m)

/-- verbatim from P1_P2.lean -/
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

/-! ## Control 1: a concrete pair, positive collar, actual nonzero covariance -/

/-- Radius 19 is an actual lab collar between `box` and `separatedBox`. -/
theorem separated_lab_collar (t : ℝ) (ht : |t| < 19) :
    poincareActOnRegion (timeElement t) separatedBox ⊆ causalComplement box := by
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hy0 := abs_lt.mp (hy 0)
  have hy1 := abs_lt.mp (hy 1)
  have ht' := abs_lt.mp ht
  norm_num [separatedCenter] at hy0 hy1
  rw [gt_iff_lt, lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  have hs : (21.5 : ℝ) < y 1 - x 1 := by linarith
  have htime : |y 0 + t - x 0| < 21.5 := by
    rw [abs_lt]; constructor <;> linarith
  have h1 : (y 0 + t - x 0) ^ 2 < 21.5 ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ htime (abs_nonneg _) (by norm_num)
  have h2 : (21.5 : ℝ) ^ 2 < (y 1 - x 1) ^ 2 :=
    pow_lt_pow_left₀ hs (by norm_num) (by norm_num)
  nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

/-- **Control 1.** A concrete pair: the premise holds at radius 19 and the actual
connected covariance is NOT zero, so the collar estimate is a nonvacuous inequality
`0 < ‖cov‖ ≤ ‖A‖ ‖D‖ exp(-2π m 19)`. -/
theorem control_nonzero_at_positive_collar :
    ∃ (A : regionAlgebra m hm box) (D : regionAlgebra m hm separatedBox),
      (∀ t : ℝ, |t| < 19 →
        poincareActOnRegion (timeElement t) separatedBox ⊆ causalComplement box) ∧
      0 < ‖localCovariance m hm box separatedBox A D‖ ∧
      ‖localCovariance m hm box separatedBox A D‖ ≤
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(D : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-(2 * Real.pi * m) * 19) := by
  obtain ⟨C, _, _, _, x, _, D, _, _, hne⟩ := separated_box_nonzero_control m hm
  refine ⟨star C, D, separated_lab_collar, norm_pos_iff.mpr hne, ?_⟩
  exact FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm box separatedBox
    (by norm_num : (0 : ℝ) < 19) separated_lab_collar (star C) D

/-! ## Control 2: nonzero covariance at EVERY collar radius, one fixed observable -/

/-- Spatial center at distance `R`. -/
def far (R : ℝ) : MinkowskiSpace := ![0, R, 0, 0]

theorem far_collar {R : ℝ} {x : MinkowskiSpace} (hx : x ∈ Metric.ball (far R) (1 / 4))
    (t : ℝ) (ht : |t| < R - 9 / 2) :
    poincareActOnRegion (timeElement t) (poincareActOnRegion (translationElement x) box) ⊆
      causalComplement box := by
  have hc0 : |x 0| < 1 / 4 := by
    have hnorm : ‖x - far R‖ < 1 / 4 := by simpa [dist_eq_norm] using hx
    have hi := norm_le_pi_norm (x - far R) 0
    simp only [Pi.sub_apply, Real.norm_eq_abs] at hi
    have : far R 0 = 0 := rfl
    rw [this, sub_zero] at hi
    linarith
  have hc1 : |x 1 - R| < 1 / 4 := by
    have hnorm : ‖x - far R‖ < 1 / 4 := by simpa [dist_eq_norm] using hx
    have hi := norm_le_pi_norm (x - far R) 1
    simp only [Pi.sub_apply, Real.norm_eq_abs] at hi
    have : far R 1 = R := rfl
    rw [this] at hi
    linarith
  rw [timeElement, translation_region, translationElement, translation_region]
  rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩ a ha
  have ha0 := abs_lt.mp (ha 0)
  have ha1 := abs_lt.mp (ha 1)
  have hw0 := abs_lt.mp (hw 0)
  have hw1 := abs_lt.mp (hw 1)
  have ht' := abs_lt.mp ht
  have hc0' := abs_lt.mp hc0
  have hc1' := abs_lt.mp hc1
  rw [gt_iff_lt, lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  have hs : R - 9 / 4 < w 1 + x 1 - a 1 := by linarith
  have htime : |w 0 + x 0 + t - a 0| < R - 9 / 4 := by
    rw [abs_lt]; constructor <;> linarith
  have hRpos : 0 < R - 9 / 4 := lt_of_le_of_lt (abs_nonneg _) htime
  have h1 : (w 0 + x 0 + t - a 0) ^ 2 < (R - 9 / 4) ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ htime (abs_nonneg _) (by norm_num)
  have h2 : (R - 9 / 4) ^ 2 < (w 1 + x 1 - a 1) ^ 2 :=
    pow_lt_pow_left₀ hs hRpos.le (by norm_num)
  nlinarith [sq_nonneg (w 2 + x 2 - a 2), sq_nonneg (w 3 + x 3 - a 3)]

theorem far_interior {R : ℝ} (hR : 9 / 2 < R) :
    Metric.ball (far R) (1 / 4) ⊆ interior (localityDomain box box) := by
  apply Metric.isOpen_ball.subset_interior_iff.mpr
  intro x hx
  have h := far_collar hx 0 (by rw [abs_zero]; linarith)
  have ht0 : timeElement 0 = 1 := by
    apply Prod.ext
    · change (Pi.single 0 (0 : ℝ) : MinkowskiSpace) = 0
      simp
    · rfl
  rw [ht0] at h
  have hone : poincareActOnRegion (1 : PoincareCover)
      (poincareActOnRegion (translationElement x) box) =
      poincareActOnRegion (translationElement x) box := by
    have : (1 : PoincareCover) = ((0 : MinkowskiSpace), (1 : SL2C)) := rfl
    rw [this, translation_region]
    simp
  rw [hone] at h
  exact h

/-- **Control 2.** One fixed nonscalar observable `C` in the unit box has a nonzero connected
covariance with an actual translate at EVERY collar radius. So the collar premise is not
satisfied only by uncorrelated pairs at large radius; the rate is not vacuous. Existence only:
no quantitative lower bound. -/
theorem control_nonzero_at_every_radius :
    ∃ C : regionAlgebra m hm box,
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      ∀ r : ℝ, 0 < r → ∃ (x : MinkowskiSpace) (D : regionAlgebra m hm
          (poincareActOnRegion (translationElement x) box)),
        ‖(D : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
          ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ∧
        (∀ t : ℝ, |t| < r →
          poincareActOnRegion (timeElement t) (poincareActOnRegion (translationElement x) box) ⊆
            causalComplement box) ∧
        localCovariance m hm box _ (star C) D ≠ 0 := by
  obtain ⟨C, _, _, hn, hh⟩ := local_observable_nonzero_control m hm
  refine ⟨C, hn, fun r hr => ?_⟩
  obtain ⟨x, hx, hne⟩ := hh (Metric.ball (far (r + 9 / 2)) (1 / 4)) Metric.isOpen_ball
    ⟨far (r + 9 / 2), Metric.mem_ball_self (by norm_num)⟩ (far_interior (by linarith))
  refine ⟨x, transform m hm (translationElement x) box C,
    norm_transform m hm _ box C, ?_, ?_⟩
  · intro t ht
    exact far_collar hx t (by linarith)
  · have hi := vacuumState_invariant m hm (translationElement x) (embed m hm box C)
    simp only [localCovariance, embed_transform, hi]
    exact hne

/-! ## Control 3: the one-point net -/

/-- The one-point net: every local algebra is `ℂ`. -/
def onePointNet : LocalAlgebraNet.{0,0} where
  algebra := fun _ => ℂ
  inclusion := fun _ _ _ => StarAlgHom.id ℂ ℂ
  globalAlgebra := ℂ
  embed := fun _ => StarAlgHom.id ℂ ℂ
  embed_compatible := fun _ _ _ _ => rfl

def onePointHK : HKTheory.{0,0} where
  net := onePointNet
  locality := fun _ _ _ a b => mul_comm (G := ℂ) a b
  poincareAction := fun _ => StarAlgHom.id ℂ ℂ
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := ContinuousLinearMap.id ℂ ℂ
  vacuum_positive := fun (a : ℂ) => by
    change 0 ≤ (star a * a : ℂ).re
    have h : (star a * a : ℂ).re = a.re * a.re + a.im * a.im := by
      simp [Complex.mul_re, Complex.star_def]
    rw [h]
    nlinarith [mul_self_nonneg a.re, mul_self_nonneg a.im]
  vacuum_normalized := rfl
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

theorem onePoint_collar {Δ : ℝ} (hΔ : 0 < Δ) : HasCollarMassGap onePointHK Δ := by
  refine ⟨hΔ, 1, one_pos, fun g O V a b r _ _ => ?_⟩
  have h0 : onePointHK.vacuum (onePointHK.net.embed _ a * onePointHK.net.embed _ b)
      - onePointHK.vacuum (onePointHK.net.embed _ a) * onePointHK.vacuum (onePointHK.net.embed _ b)
      = 0 := sub_self _
  rw [h0, norm_zero]
  positivity

theorem onePoint_hasMassGap {Δ : ℝ} (hΔ : 0 < Δ) : onePointHK.hasMassGap Δ := by
  refine ⟨hΔ, 1, one_pos, fun O₁ O₂ a b _ d _ _ => ?_⟩
  have h0 : onePointHK.vacuum (onePointHK.net.embed O₁ a * onePointHK.net.embed O₂ b)
      - onePointHK.vacuum (onePointHK.net.embed O₁ a) * onePointHK.vacuum (onePointHK.net.embed O₂ b)
      = 0 := sub_self _
  rw [h0, norm_zero]
  positivity

/-! ## Control 4: exact reduction of the frame quantifier -/

theorem pointAction_inv_cancel (g : PoincareCover) (x : MinkowskiSpace) :
    pointAction g (pointAction g⁻¹ x) = x := by
  obtain ⟨a, A⟩ := g
  change lorentzAction (sl2c_to_lorentz A)
      (lorentzAction (sl2c_to_lorentz A⁻¹) x + -lorentzAction (sl2c_to_lorentz A⁻¹) a) + a = x
  simp only [lorentzAction, Matrix.mulVec_add, Matrix.mulVec_neg, Matrix.mulVec_mulVec,
    ← RestrictedLorentzGroup.mul_val, ← map_mul, mul_inv_cancel, map_one,
    RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  abel

theorem region_cancel (g : PoincareCover) (O : Set MinkowskiSpace) :
    poincareActOnRegion g (poincareActOnRegion g⁻¹ O) = O := by
  rw [region_eq_image, region_eq_image, image_image]
  have : (fun x => pointAction g (pointAction g⁻¹ x)) = id := funext (pointAction_inv_cancel g)
  simp [this]

/-- **The frame quantifier acts only through the direction.** Every pair of regions is a pair of
transformed regions in every frame, so `g` contributes nothing but the unit vector `frameTime g`. -/
theorem collar_iff_direction (hk : HKTheory) (Δ : ℝ) :
    HasCollarMassGap hk Δ ↔
      0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
          (a : hk.net.algebra O) (b : hk.net.algebra V) (r : ℝ), 0 < r →
          (∀ t : ℝ, |t| < r → directionTranslate (frameTime g) t V ⊆ causalComplement O) →
          ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
            - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
            ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by
  constructor
  · rintro ⟨hΔ, C, hC, hb⟩
    refine ⟨hΔ, C, hC, fun g O V a b r hr hc => ?_⟩
    obtain ⟨O', rfl⟩ : ∃ O', O = poincareActOnRegion g O' :=
      ⟨poincareActOnRegion g⁻¹ O, (region_cancel g O).symm⟩
    obtain ⟨V', rfl⟩ : ∃ V', V = poincareActOnRegion g V' :=
      ⟨poincareActOnRegion g⁻¹ V, (region_cancel g V).symm⟩
    exact hb g O' V' a b r hr hc
  · rintro ⟨hΔ, C, hC, hb⟩
    exact ⟨hΔ, C, hC, fun g O V a b r hr hc => hb g _ _ a b r hr hc⟩

theorem frameTime_one : frameTime (1 : PoincareCover) = Pi.single 0 1 := by
  change lorentzAction (sl2c_to_lorentz 1) _ = _
  rw [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]

#print axioms control_nonzero_at_positive_collar
#print axioms control_nonzero_at_every_radius
#print axioms onePoint_collar
#print axioms onePoint_hasMassGap
#print axioms collar_iff_direction

/-! ## Control 5: wedges, unbounded regions, collar = invariant distance -/

def wedgeR (a : ℝ) : Set MinkowskiSpace := {x | |x 0| < x 1 - a}
def wedgeL (a : ℝ) : Set MinkowskiSpace := {x | |x 0| < -x 1 - a}

/-- Opposite wedges at tips `∓a` have a lab collar of radius `2 a`, exactly their distance. -/
theorem wedge_collar (a : ℝ) (t : ℝ) (ht : |t| < 2 * a) :
    poincareActOnRegion (timeElement t) (wedgeR a) ⊆ causalComplement (wedgeL a) := by
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hy' : |y 0| < y 1 - a := hy
  have hx' : |x 0| < -x 1 - a := hx
  rw [gt_iff_lt, lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  have hs : |y 0 + t - x 0| < y 1 - x 1 := by
    have h1 := abs_lt.mp hy'
    have h2 := abs_lt.mp hx'
    have h3 := abs_lt.mp ht
    rw [abs_lt]
    constructor <;> linarith [h1.1, h1.2, h2.1, h2.2, h3.1, h3.2]
  have hpos : 0 ≤ y 1 - x 1 := (abs_nonneg _).trans hs.le
  have h4 : (y 0 + t - x 0) ^ 2 < (y 1 - x 1) ^ 2 := by
    rw [← sq_abs]
    exact pow_lt_pow_left₀ hs (abs_nonneg _) (by norm_num)
  nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

/-- The unbounded wedge pair gets the same bound with constant 1 on the actual net. -/
theorem wedge_covariance {a : ℝ} (ha : 0 < a) (A : regionAlgebra m hm (wedgeL a))
    (B : regionAlgebra m hm (wedgeR a)) :
    ‖localCovariance m hm (wedgeL a) (wedgeR a) A B‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * (2 * a)) :=
  FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm _ _ (by positivity)
    (wedge_collar a) A B

#print axioms wedge_covariance
end PhysProof.Lens3
