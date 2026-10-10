/- @dashboard
id: hydrogen_recoil_enclosure
label: Hydrogen — certified quadratic mass correction
phase: 2
difficulty: medium
blocks: hydrogen_recoil_test, hydrogen_2026_test
blockedBy: coulomb_finite_mass, hydrogen_dirac_enclosure
witness_level: declared
desc: Uniform rational bounds for the transition ratio of the displayed finite-mass model. The angular centroid term cancels, and the remaining quadratic mass term has a strictly negative effect for every positive proton/electron mass ratio. Numerical bounds use explicit coupling and mass envelopes; omitted physical terms are not bounded.
relevance: A sign theorem and a checked numerical correction give an experimental constraint that cannot be repaired by fitting a common energy scale.
diffRationale: Exact rational interval arithmetic with a nonzero denominator and a symbolic sign identity.
-/

import PhysProof.Physics.Quantum.CoulombFiniteMass
import PhysProof.Validation.ParticlePhysics.HydrogenDiracEnclosure

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CoulombFiniteMass

/-- Authored deterministic mass envelope; no joint probability is assigned. -/
def massRatioBox (rho : ℝ) : Prop :=
  (183615267 / 100000 : ℝ) ≤ rho ∧ rho ≤ 183615268 / 100000

theorem massCoefficient_pos {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : 0 < rho) : 0 < massCoefficient x rho := by
  have hp : 0 < x := by linarith [hx.1]
  unfold massCoefficient
  positivity

/-- Exact interval arithmetic; endpoint proposals are not trusted computation. -/
theorem massCoefficient_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (1810626863 / 125000000000000000 : ℝ) ≤ massCoefficient x rho ∧
    massCoefficient x rho ≤ (7242507693 / 500000000000000000 : ℝ) := by
  have hp : 0 < rho := by linarith [hr.1]
  have hxp : 0 ≤ x := by linarith [hx.1]
  have hl := mul_le_mul hx.1 hr.1 (by norm_num : (0 : ℝ) ≤ 183615267 / 100000) hxp
  have hu := mul_le_mul hx.2 hr.2 (le_of_lt hp)
    (by norm_num : (0 : ℝ) ≤ 532513549 / 10000000000000)
  have hdl : 2 * (1 + (183615267 / 100000 : ℝ)) ^ 2 ≤ 2 * (1 + rho) ^ 2 := by
    nlinarith [hr.1]
  have hdu : 2 * (1 + rho) ^ 2 ≤ 2 * (1 + (183615268 / 100000 : ℝ)) ^ 2 := by
    nlinarith [hr.2]
  have hd : 0 < 2 * (1 + rho) ^ 2 := by positivity
  unfold massCoefficient
  constructor
  · apply (le_div_iff₀ hd).2
    nlinarith
  · apply (div_le_iff₀ hd).2
    nlinarith

/-- Monotonicity of the retained binding correction on nonnegative boxes. -/
theorem quadratic_binding_bounds {b lo hi y yl yu : ℝ}
    (hb : lo ≤ b ∧ b ≤ hi) (hy : yl ≤ y ∧ y ≤ yu) (hl : 0 ≤ lo) (hyl : 0 ≤ yl) :
    lo + yl * lo ^ 2 ≤ b + y * b ^ 2 ∧ b + y * b ^ 2 ≤ hi + yu * hi ^ 2 := by
  have hbp : 0 ≤ b := hl.trans hb.1
  have hyp : 0 ≤ y := hyl.trans hy.1
  constructor
  · apply add_le_add hb.1
    exact mul_le_mul hy.1 (by nlinarith) (sq_nonneg _) hyp
  · apply add_le_add hb.2
    exact mul_le_mul hy.2 (by nlinarith) (sq_nonneg _) (hyp.trans hy.2)

-- BEGIN GENERATED BINDING CERTIFICATES
theorem oneS_binding_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (500006660217500209 / 1000000000000000000 : ℝ) ≤ binding x rho 0 1 ∧
    binding x rho 0 1 ≤ (62500832527285981 / 125000000000000000 : ℝ) := by
  have h := quadratic_binding_bounds (CoulombDirac.oneS_binding_bounds hx)
    (massCoefficient_bounds hx hr) (by norm_num : (0 : ℝ) ≤ (250003328298075030898737 / 500000000000000000000000 : ℝ))
    (by norm_num : (0 : ℝ) ≤ (1810626863 / 125000000000000000 : ℝ))
  dsimp only [binding]
  constructor <;> linarith [h.1, h.2]

theorem twoS_binding_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (125002080415486539 / 1000000000000000000 : ℝ) ≤ binding x rho 1 1 ∧
    binding x rho 1 1 ≤ (25000416083112779 / 200000000000000000 : ℝ) := by
  have h := quadratic_binding_bounds (CoulombDirac.twoS_binding_bounds hx)
    (massCoefficient_bounds hx hr) (by norm_num : (0 : ℝ) ≤ (390631500591095778133 / 3125000000000000000000 : ℝ))
    (by norm_num : (0 : ℝ) ≤ (1810626863 / 125000000000000000 : ℝ))
  dsimp only [binding]
  constructor <;> linarith [h.1, h.2]

theorem sixP1_binding_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (6944498376267603 / 500000000000000000 : ℝ) ≤ binding x rho 5 1 ∧
    binding x rho 5 1 ≤ (13888996752537551 / 1000000000000000000 : ℝ) := by
  have h := quadratic_binding_bounds (CoulombDirac.sixP1_binding_bounds hx)
    (massCoefficient_bounds hx hr) (by norm_num : (0 : ℝ) ≤ (2777799349948197209049 / 200000000000000000000000 : ℝ))
    (by norm_num : (0 : ℝ) ≤ (1810626863 / 125000000000000000 : ℝ))
  dsimp only [binding]
  constructor <;> linarith [h.1, h.2]

theorem sixP3_binding_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (6944467558554503 / 500000000000000000 : ℝ) ≤ binding x rho 4 2 ∧
    binding x rho 4 2 ≤ (13888935117110309 / 1000000000000000000 : ℝ) := by
  have h := quadratic_binding_bounds (CoulombDirac.sixP3_binding_bounds hx)
    (massCoefficient_bounds hx hr) (by norm_num : (0 : ℝ) ≤ (13888935114314810489069 / 1000000000000000000000000 : ℝ))
    (by norm_num : (0 : ℝ) ≤ (1810626863 / 125000000000000000 : ℝ))
  dsimp only [binding]
  constructor <;> linarith [h.1, h.2]
-- END GENERATED BINDING CERTIFICATES

/-- Positivity holds for every positive mass ratio, without a narrow mass box. -/
theorem transition12_pos {x rho : ℝ} (hx : CoulombDirac.couplingBox x) (hr : 0 < rho) :
    0 < transition12 x rho := by
  have h1 := CoulombDirac.oneS_binding_bounds hx
  have h2 := CoulombDirac.twoS_binding_bounds hx
  have hy := massCoefficient_pos hx hr
  have ht := CoulombDirac.transition12_pos hx
  have hs : 0 < 1 + massCoefficient x rho *
      (CoulombDirac.scaledBinding x 0 1 + CoulombDirac.scaledBinding x 1 1) := by
    have : 0 < CoulombDirac.scaledBinding x 0 1 + CoulombDirac.scaledBinding x 1 1 := by linarith
    positivity
  have he : transition12 x rho = CoulombDirac.transition12 x *
      (1 + massCoefficient x rho *
        (CoulombDirac.scaledBinding x 0 1 + CoulombDirac.scaledBinding x 1 1)) := by
    unfold transition12 binding CoulombDirac.transition12
    ring
  rw [he]
  exact mul_pos ht hs

/-- The retained mass correction lowers the ratio for every positive mass. -/
theorem transitionRatio_lt_dirac {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : 0 < rho) : transitionRatio x rho < CoulombDirac.transitionRatio x := by
  have h1 := CoulombDirac.oneS_binding_bounds hx
  have h2 := CoulombDirac.twoS_binding_bounds hx
  have hp := CoulombDirac.sixP1_binding_bounds hx
  have hq := CoulombDirac.sixP3_binding_bounds hx
  have hd := transition12_pos hx hr
  have hy := massCoefficient_pos hx hr
  have hc1 : 0 < CoulombDirac.scaledBinding x 0 1 -
      (CoulombDirac.scaledBinding x 5 1 + 2 * CoulombDirac.scaledBinding x 4 2) / 3 := by linarith
  have hc2 : 0 < CoulombDirac.scaledBinding x 1 1 -
      (CoulombDirac.scaledBinding x 5 1 + 2 * CoulombDirac.scaledBinding x 4 2) / 3 := by linarith
  have hid := ratio_shift_identity (CoulombDirac.scaledBinding x 0 1)
    (CoulombDirac.scaledBinding x 1 1) (CoulombDirac.scaledBinding x 5 1)
    (CoulombDirac.scaledBinding x 4 2) (massCoefficient x rho)
    (ne_of_gt (CoulombDirac.transition12_pos hx)) (ne_of_gt hd)
  change transitionRatio x rho - CoulombDirac.transitionRatio x = _ at hid
  have hnum : 0 <
      (CoulombDirac.scaledBinding x 0 1 -
        (CoulombDirac.scaledBinding x 5 1 + 2 * CoulombDirac.scaledBinding x 4 2) / 3) *
      (CoulombDirac.scaledBinding x 1 1 -
        (CoulombDirac.scaledBinding x 5 1 + 2 * CoulombDirac.scaledBinding x 4 2) / 3) +
      2 * (CoulombDirac.scaledBinding x 5 1 - CoulombDirac.scaledBinding x 4 2) ^ 2 / 9 := by
    exact add_pos_of_pos_of_nonneg (mul_pos hc1 hc2) (by positivity)
  have hn := div_neg_of_neg_of_pos (mul_neg_of_neg_of_pos (neg_neg_of_pos hy) hnum) hd
  apply sub_neg.mp
  rw [hid]
  exact hn

/-- Uniform ratio enclosure for the displayed terms, not a bound on omitted physics. -/
theorem transitionRatio_bounds {x rho : ℝ} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    (29629804737761 / 100000000000000 : ℝ) ≤ transitionRatio x rho ∧
    transitionRatio x rho ≤ (29629804737852 / 100000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx hr
  have h2 := twoS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  have hp := transition12_pos hx (show 0 < rho by linarith [hr.1])
  unfold transitionRatio
  constructor
  · apply (le_div_iff₀ hp).2
    dsimp [transition12, transition26]
    linarith
  · apply (div_le_iff₀ hp).2
    dsimp [transition12, transition26]
    linarith

/-- Any common positive or negative conversion scale obeys the same ratio. -/
theorem scale_cancels (x rho scale : ℝ) (hx : CoulombDirac.couplingBox x)
    (hr : 0 < rho) :
    scale * transition26 x rho = transitionRatio x rho * (scale * transition12 x rho) := by
  unfold transitionRatio
  field_simp [ne_of_gt (transition12_pos hx hr)]

#check transitionRatio_lt_dirac
#check transitionRatio_bounds
example : massRatioBox (1836152673426 / 1000000000 : ℝ) := by norm_num [massRatioBox]
assert_pure_kernel transitionRatio_lt_dirac
assert_pure_kernel transitionRatio_bounds
assert_pure_kernel scale_cancels
end PhysProof.CoulombFiniteMass
