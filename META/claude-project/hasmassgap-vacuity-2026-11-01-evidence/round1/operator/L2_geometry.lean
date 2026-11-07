import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-! lens1 probe: geometry checks, not part of the build. -/
noncomputable section
open Set
namespace PhysProof.Lens1Geo
open FreeScalarVacuumAlgebraNet FreeScalarFiniteTubeGeometry FreeScalarCompactLocalMode
open FreeScalarSeparatedCovarianceNonzero FreeScalarLocalityBoundaryMatching
open FreeScalarLorentzFrameClustering FreeScalarFiniteTubeCovarianceReduction FreeScalarMassiveJointSupport

/-- Sharp form: the true separation is linear in T with coefficient 55/2, so d ~ √(27.5 T),
stronger than the repo's `T <`. -/
theorem tube_separation_sharp {T : ℝ} (hT : 8 ≤ T) :
    ∀ a ∈ box, ∀ q ∈ tube T,
      (55 / 4 : ℝ) * (2 * T + 63 / 4) < lorentzInner (a - q) (a - q) := by
  intro a ha q hq
  have ha0 := abs_lt.mp (ha 0)
  have ha1 := abs_lt.mp (ha 1)
  have hq0 := abs_lt.mp hq.1
  have hq1 := abs_lt.mp hq.2.1
  have ht : (a 0 - q 0) ^ 2 < (T + 1) ^ 2 := by nlinarith
  have hs : (T + 59 / 4) ^ 2 < (a 1 - q 1) ^ 2 := by nlinarith
  rw [lorentz_square]
  simp only [Pi.sub_apply]
  nlinarith [sq_nonneg (a 2 - q 2), sq_nonneg (a 3 - q 3)]

/-- The tube contains the full spatial 1/4-sup-ball around the axis at every |t| < T,
so it is a genuine neighbourhood of the straight timelike axis segment. -/
theorem axis_nbhd_mem {T t y1 y2 y3 : ℝ} (ht : |t| < T) (h1 : |y1| < 1 / 4) (h2 : |y2| < 1 / 4)
    (h3 : |y3| < 1 / 4) : (![t, T + 16 + y1, y2, y3] : MinkowskiSpace) ∈ tube T := by
  refine ⟨ht, ?_, h2, h3⟩
  simpa [Matrix.cons_val_one] using h1

/-- Closed-box margin, needed because a test with `Function.support g ⊆ separatedBox` has its
closed support only in the CLOSED box. Compact containment in the open diamond still holds. -/
theorem closedBox_margin {T : ℝ} (hT : 8 ≤ T) {a : MinkowskiSpace}
    (ha : ∀ i : Fin 4, |a i - separatedCenter i| ≤ 3 / 2) :
    |a 0| + ‖spatialPart (a - tubeCenter T)‖ ≤ T - 2 := by
  have h0 := ha 0
  have h1 := ha 1
  have h2 := ha 2
  have h3 := ha 3
  norm_num [separatedCenter, Matrix.cons_val_two, Matrix.cons_val_three] at h0 h1 h2 h3
  have hb : |a 1 - (T + 16)| ≤ |a 1 - 24| + (T - 8) := by
    calc
      _ = |(a 1 - 24) + (8 - T)| := congrArg abs (by ring)
      _ ≤ |a 1 - 24| + |8 - T| := abs_add_le _ _
      _ = _ := by rw [abs_of_nonpos (show 8 - T ≤ 0 by linarith)]; ring
  have hn := spatial_norm_le_l1 (a - tubeCenter T)
  change ‖spatialPart (a - tubeCenter T)‖ ≤
    |a 1 - (T + 16)| + |a 2 - 0| + |a 3 - 0| at hn
  simp only [sub_zero] at hn
  linarith

/-- The lab time collar of (box, tube T) never exceeds 14: at t = 14 an explicit pair is exactly
null, for every T. So the proved collar estimate cannot reach `exp(-Δ√T)`, and is no contradiction. -/
theorem no_lab_collar_14 {T : ℝ} (hT : 8 ≤ T) :
    ¬ poincareActOnRegion (timeElement 14) (tube T) ⊆ causalComplement box := by
  intro h
  let a : MinkowskiSpace := ![-(15 / 16), 15 / 16, 0, 0]
  let q : MinkowskiSpace := ![T - 1 / 16, T + 16 - 3 / 16, 0, 0]
  have hq : q ∈ tube T := by
    have h0 : |T - 1 / 16| < T := by rw [abs_lt]; constructor <;> linarith
    refine ⟨h0, ?_, ?_, ?_⟩
    · change |T + 16 - 3 / 16 - (T + 16)| < 1 / 4
      rw [show T + 16 - 3 / 16 - (T + 16) = -(3 / 16 : ℝ) by ring, abs_neg, abs_of_pos] <;> norm_num
    · change |(0 : ℝ)| < 1 / 4
      norm_num
    · change |(0 : ℝ)| < 1 / 4
      norm_num
  have ha : a ∈ box := by
    intro i
    fin_cases i
    · change |(-(15 / 16) : ℝ)| < 1
      rw [abs_neg, abs_of_pos] <;> norm_num
    · change |(15 / 16 : ℝ)| < 1
      rw [abs_of_pos] <;> norm_num
    · change |(0 : ℝ)| < 1
      norm_num
    · change |(0 : ℝ)| < 1
      norm_num
  have hmem : q + Pi.single 0 14 ∈ poincareActOnRegion (timeElement 14) (tube T) := by
    rw [timeElement, translation_region]
    exact ⟨q, hq, rfl⟩
  have hpos := h hmem a ha
  have hnull : lorentzInner (q + Pi.single 0 14 - a) (q + Pi.single 0 14 - a) = 0 := by
    rw [lorentz_square]
    simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
      Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
      Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
      Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0)]
    simp [a, q, Matrix.cons_val_two, Matrix.cons_val_three]
    ring
  exact (ne_of_gt hpos) hnull

-- Numeric hand checks (T = 8, corners of the two regions).
example : (55 / 4 : ℝ) * (2 * 8 + 63 / 4) = 6985 / 16 := by norm_num
example : (6985 / 16 : ℝ) > 8 := by norm_num
-- corner pair at T=8 approaches the bound: Δt→9, Δx→91/4, interval→(91/4)^2-9^2 = 6985/16
example : ((91 / 4 : ℝ)) ^ 2 - 9 ^ 2 = 6985 / 16 := by norm_num
-- diamond tip stays at x¹ = T+16-(T-1) = 17, right of box edge 1 by 16, for all T
example (T : ℝ) : T + 16 - (T - 1) = 17 := by ring

#print axioms tube_separation_sharp
#print axioms axis_nbhd_mem
#print axioms closedBox_margin
#print axioms no_lab_collar_14
end PhysProof.Lens1Geo
