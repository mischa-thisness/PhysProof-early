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

/-- The displayed finite-mass `1S–2S` energy difference evaluated on the radial
Dirac polynomial witnesses `s1` and `s2` matches `reducedMass rho * a ^ 2 * transition12 (a ^ 2) rho`
and is strictly positive on `couplingBox (a ^ 2)`. -/
theorem displayed_transition12_matches_derived (a rho : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) (hr : 0 < rho)
    (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
    (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1)) :
    displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1) =
      reducedMass rho * a ^ 2 * transition12 (a ^ 2) rho ∧
    0 < displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1) := by
  have heq : displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1) =
      reducedMass rho * a ^ 2 * transition12 (a ^ 2) rho := by
    rw [s2.energy_eq, s1.energy_eq, CoulombDirac.energy_neg_k, CoulombDirac.energy_neg_k]
    exact transition12_matches_energy a rho ha hr
  refine ⟨heq, ?_⟩
  rw [heq]
  have hrm : 0 < reducedMass rho := by unfold reducedMass; positivity
  exact mul_pos (mul_pos hrm (sq_pos_of_pos ha)) (transition12_pos hx hr)

/-- The displayed finite-mass `2S–6P` centroid to `1S–2S` ratio evaluated on the
radial Dirac polynomial witnesses `s1`, `s2`, `p1`, and `p3` matches
`transitionRatio (a ^ 2) rho` and lies inside its certified rational enclosure. -/
theorem displayed_transitionRatio_matches_derived (a rho : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) (hr : massRatioBox rho)
    (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
    (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
    (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
    (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2)) :
    ((displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1)) /
      (displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1)) = transitionRatio (a ^ 2) rho ∧
    (29629804737761 / 100000000000000 : ℝ) ≤
      ((displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
        2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
        displayedEnergy (a ^ 2) rho s2.E 2 0 (-1)) /
        (displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
        displayedEnergy (a ^ 2) rho s1.E 1 0 (-1)) ∧
    ((displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1)) /
      (displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1)) ≤
      (29629804737852 / 100000000000000 : ℝ) := by
  have hr_pos : 0 < rho := by linarith [hr.1]
  have hrm : 0 < reducedMass rho := by unfold reducedMass; positivity
  have h12 : displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1) =
      (reducedMass rho * a ^ 2) * transition12 (a ^ 2) rho := by
    rw [s2.energy_eq, s1.energy_eq, CoulombDirac.energy_neg_k, CoulombDirac.energy_neg_k]
    exact transition12_matches_energy a rho ha hr_pos
  have h26 : (displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) =
      (reducedMass rho * a ^ 2) * transition26 (a ^ 2) rho := by
    rw [p1.energy_eq, p3.energy_eq, s2.energy_eq, CoulombDirac.energy_neg_k,
      CoulombDirac.energy_neg_k]
    exact transition26_matches_energy a rho ha hr_pos
  have hscale_ne : reducedMass rho * a ^ 2 ≠ 0 :=
    ne_of_gt (mul_pos hrm (sq_pos_of_pos ha))
  have hrat : ((displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1)) /
      (displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1)) = transitionRatio (a ^ 2) rho := by
    rw [h12, h26]
    unfold transitionRatio
    exact mul_div_mul_left (transition26 (a ^ 2) rho) (transition12 (a ^ 2) rho) hscale_ne
  rw [hrat]
  exact ⟨rfl, (transitionRatio_bounds hx hr).1, (transitionRatio_bounds hx hr).2⟩

/-- On `couplingBox (a ^ 2)` and `massRatioBox rho`, the difference between the
    displayed finite-mass transition ratio and the one-body Dirac transition
    ratio evaluated on radial polynomial witnesses `s1, s2, p1, p3` equals
    `transitionRatio (a ^ 2) rho - CoulombDirac.transitionRatio (a ^ 2)` and lies
    in `[-208727 / 10 ^ 14, -208545 / 10 ^ 14]`. -/
theorem hrecoil_enc_w6_ratio_shift_bounds_matches_derived (a rho : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) (hr : massRatioBox rho)
    (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
    (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
    (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
    (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2)) :
    (((displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1)) /
      (displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho s1.E 1 0 (-1)) -
      ((p1.E + 2 * p3.E) / 3 - s2.E) / (s2.E - s1.E) =
      transitionRatio (a ^ 2) rho - CoulombDirac.transitionRatio (a ^ 2)) ∧
    (-208727 / 100000000000000 : ℝ) ≤
      transitionRatio (a ^ 2) rho - CoulombDirac.transitionRatio (a ^ 2) ∧
    transitionRatio (a ^ 2) rho - CoulombDirac.transitionRatio (a ^ 2) ≤
      (-208545 / 100000000000000 : ℝ) := by
  have hdisp := displayed_transitionRatio_matches_derived a rho ha hx hr s1 s2 p1 p3
  have hdirac := CoulombDirac.radial_transitionRatio_matches_derived a ha hx s1 s2 p1 p3
  have hrb := transitionRatio_bounds hx hr
  have hdb := CoulombDirac.transitionRatio_bounds hx
  refine ⟨by rw [hdisp.1, hdirac.1], ?_, ?_⟩ <;> linarith [hrb.1, hrb.2, hdb.1, hdb.2]

/-- Instantiating the displayed finite-mass model on the explicitly constructed
    Laguerre radial polynomial levels `hydrogen1SLevel`, `hydrogen2SLevel`,
    `hydrogen6PHalfLevel`, and `hydrogen6PThreeHalvesLevel` across the authored
    `a` and `rho` boxes yields exact `6P` angular-centroid cancellation, strict
    recoil lowering below `CoulombDirac.transitionRatio (a ^ 2)`, and the
    certified rational enclosure `[29629804737761 / 10 ^ 14, 29629804737852 / 10 ^ 14]`. -/
theorem hrecoil_enc_w6_constructed_levels_recoil_matches_derived (a rho : ℝ)
    (ha_lo : (729735255 / 100000000000 : ℝ) ≤ a)
    (ha_hi : a ≤ (729735259 / 100000000000 : ℝ))
    (hr : massRatioBox rho) :
    let ha : 0 < a := by linarith
    let ha1 : a < 1 := by linarith
    (angularShift (a ^ 2) rho 6 1 1 + 2 * angularShift (a ^ 2) rho 6 1 (-2)) / 3 = 0 ∧
    transitionRatio (a ^ 2) rho < CoulombDirac.transitionRatio (a ^ 2) ∧
    ((displayedEnergy (a ^ 2) rho (CoulombDirac.hydrogen6PHalfLevel ha ha1).E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho (CoulombDirac.hydrogen6PThreeHalvesLevel ha ha1).E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho (CoulombDirac.hydrogen2SLevel ha ha1).E 2 0 (-1)) /
      (displayedEnergy (a ^ 2) rho (CoulombDirac.hydrogen2SLevel ha ha1).E 2 0 (-1) -
      displayedEnergy (a ^ 2) rho (CoulombDirac.hydrogen1SLevel ha ha1).E 1 0 (-1)) ∈
      Set.Icc (29629804737761 / 100000000000000 : ℝ) (29629804737852 / 100000000000000) := by
  intro ha ha1
  have hx : CoulombDirac.couplingBox (a ^ 2) :=
    CoulombDirac.alpha_envelope_in_couplingBox ha_lo ha_hi
  have hr_pos : 0 < rho := by linarith [hr.1]
  have hdisp := displayed_transitionRatio_matches_derived a rho ha hx hr
    (CoulombDirac.hydrogen1SLevel ha ha1)
    (CoulombDirac.hydrogen2SLevel ha ha1)
    (CoulombDirac.hydrogen6PHalfLevel ha ha1)
    (CoulombDirac.hydrogen6PThreeHalvesLevel ha ha1)
  exact ⟨angular_centroid_cancels (a ^ 2) rho,
    transitionRatio_lt_dirac hx hr_pos,
    ⟨hdisp.2.1, hdisp.2.2⟩⟩

/-- The displayed finite-mass `2S–6P` centroid transition energy evaluated on
    radial Dirac polynomial witnesses `s2`, `p1`, and `p3` matches
    `reducedMass rho * a ^ 2 * transition26 (a ^ 2) rho`, is strictly positive on
    `couplingBox (a ^ 2)` and `massRatioBox rho`, and encloses `transition26 (a ^ 2) rho`
    in `[111113124753233816 / 10 ^ 18, 333339374259938467 / (3 * 10 ^ 18)]`. -/
theorem hrecoil_enc_w9_displayed_transition26_bounds_matches_derived (a rho : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) (hr : massRatioBox rho)
    (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
    (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
    (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2)) :
    (displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) =
      reducedMass rho * a ^ 2 * transition26 (a ^ 2) rho ∧
    (111113124753233816 / 1000000000000000000 : ℝ) ≤ transition26 (a ^ 2) rho ∧
    transition26 (a ^ 2) rho ≤ (333339374259938467 / 3000000000000000000 : ℝ) ∧
    0 < (displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) := by
  have hr_pos : 0 < rho := by linarith [hr.1]
  have hrm : 0 < reducedMass rho := by unfold reducedMass; positivity
  have h26 : (displayedEnergy (a ^ 2) rho p1.E 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho p3.E 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho s2.E 2 0 (-1) =
      reducedMass rho * a ^ 2 * transition26 (a ^ 2) rho := by
    rw [p1.energy_eq, p3.energy_eq, s2.energy_eq, CoulombDirac.energy_neg_k,
      CoulombDirac.energy_neg_k]
    exact transition26_matches_energy a rho ha hr_pos
  have h2 := twoS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  have hlo : (111113124753233816 / 1000000000000000000 : ℝ) ≤ transition26 (a ^ 2) rho := by
    dsimp [transition26]
    linarith [h2.1, h3.2, h4.2]
  have hhi : transition26 (a ^ 2) rho ≤ (333339374259938467 / 3000000000000000000 : ℝ) := by
    dsimp [transition26]
    linarith [h2.2, h3.1, h4.1]
  have ht26_pos : 0 < transition26 (a ^ 2) rho := by linarith
  refine ⟨h26, hlo, hhi, ?_⟩
  rw [h26]
  exact mul_pos (mul_pos hrm (sq_pos_of_pos ha)) ht26_pos

/-- On `couplingBox x` and `massRatioBox rho`, encloses the `1S–2S` scaled binding
    difference `transition12 x rho` in
    `[375004579801936314 / 10 ^ 18, 375004579802801309 / 10 ^ 18]`, encloses the
    `6P_{1/2}–6P_{3/2}` finite-mass fine-structure binding splitting
    `binding x rho 5 1 - binding x rho 4 2` in
    `[61635424897 / 10 ^ 18, 61635428545 / 10 ^ 18]`, and locks the reduced-mass
    scale-cancellation identity. -/
theorem hrecoil_enc_w9_transition12_and_6p_splitting_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (375004579801936314 / 1000000000000000000 : ℝ) ≤ transition12 x rho ∧
    transition12 x rho ≤ (375004579802801309 / 1000000000000000000 : ℝ) ∧
    (61635424897 / 1000000000000000000 : ℝ) ≤
      binding x rho 5 1 - binding x rho 4 2 ∧
    binding x rho 5 1 - binding x rho 4 2 ≤
      (61635428545 / 1000000000000000000 : ℝ) ∧
    (reducedMass rho * x) * transition26 x rho =
      transitionRatio x rho * ((reducedMass rho * x) * transition12 x rho) := by
  have h1 := oneS_binding_bounds hx hr
  have h2 := twoS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  have hr_pos : 0 < rho := by linarith [hr.1]
  refine ⟨?_, ?_, ?_, ?_, scale_cancels x rho (reducedMass rho * x) hx hr_pos⟩
  · dsimp [transition12]; linarith [h1.1, h2.2]
  · dsimp [transition12]; linarith [h1.2, h2.1]
  · linarith [h3.1, h4.2]
  · linarith [h3.2, h4.1]

/-- On `couplingBox x` and `massRatioBox rho`, locks the reduced-mass partition of
    unity `reducedMass rho + 1 / (1 + rho) = 1`, encloses `reducedMass rho` in
    `[183615267 / 183715267, 183615268 / 183715268]`, and encloses the `6P`
    centroid binding `(binding x rho 5 1 + 2 * binding x rho 4 2) / 3` in
    `[20833433493376609 / (15 * 10 ^ 17), 41666866986758169 / (3 * 10 ^ 18)]`. -/
theorem hrecoil_enc_w14_reduced_mass_and_6p_centroid_binding_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    reducedMass rho + 1 / (1 + rho) = 1 ∧
    (183615267 / 183715267 : ℝ) ≤ reducedMass rho ∧
    reducedMass rho ≤ (183615268 / 183715268 : ℝ) ∧
    (20833433493376609 / 1500000000000000000 : ℝ) ≤
      (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 ∧
    (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 ≤
      (41666866986758169 / 3000000000000000000 : ℝ) := by
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  have h1r_pos : 0 < 1 + rho := by linarith [hr.1]
  have h1r_ne : 1 + rho ≠ 0 := ne_of_gt h1r_pos
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold reducedMass
    field_simp [h1r_ne]
    ring
  · unfold reducedMass
    exact (le_div_iff₀ h1r_pos).2 (by linarith [hr.1])
  · unfold reducedMass
    exact (div_le_iff₀ h1r_pos).2 (by linarith [hr.2])
  · linarith [h3.1, h4.1]
  · linarith [h3.2, h4.2]

/-- On `couplingBox x` and `massRatioBox rho`, locks the Ritz additive identity
    relating the `1S–6P` centroid binding difference to `transition12 x rho + transition26 x rho`
    and `(1 + transitionRatio x rho) * transition12 x rho`, and encloses the combined
    `1S–6P` scaled transition in
    `[729176556832871229 / (15 * 10 ^ 17), 729176556834055163 / (15 * 10 ^ 17)]`. -/
theorem hrecoil_enc_w14_1s_6p_transition_and_ritz_sum_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    binding x rho 0 1 - (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 =
      transition12 x rho + transition26 x rho ∧
    transition12 x rho + transition26 x rho =
      (1 + transitionRatio x rho) * transition12 x rho ∧
    (729176556832871229 / 1500000000000000000 : ℝ) ≤
      transition12 x rho + transition26 x rho ∧
    transition12 x rho + transition26 x rho ≤
      (729176556834055163 / 1500000000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  have hr_pos : 0 < rho := by linarith [hr.1]
  have h12_ne : transition12 x rho ≠ 0 := ne_of_gt (transition12_pos hx hr_pos)
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold transition12 transition26
    ring
  · unfold transitionRatio
    field_simp [h12_ne]
  · dsimp [transition12, transition26]
    linarith [h1.1, h3.2, h4.2]
  · dsimp [transition12, transition26]
    linarith [h1.2, h3.1, h4.1]

/-- On `couplingBox x` and `massRatioBox rho`, locks the `1:2` weighted-average
    decomposition of `transition26 x rho` into the individual `2S–6P_{1/2}` and
    `2S–6P_{3/2}` finite-mass transitions, locks the doublet transition difference
    `binding x rho 5 1 - binding x rho 4 2`, and encloses `transition26 x rho` in
    `[111113124753233816 / 10 ^ 18, 333339374259938467 / (3 * 10 ^ 18)]`. -/
theorem hrecoil_enc_w18_centroid_2s6p_and_doublet_average_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    transition26 x rho =
      ((binding x rho 1 1 - binding x rho 5 1) +
        2 * (binding x rho 1 1 - binding x rho 4 2)) / 3 ∧
    (binding x rho 1 1 - binding x rho 4 2) -
      (binding x rho 1 1 - binding x rho 5 1) =
      binding x rho 5 1 - binding x rho 4 2 ∧
    (111113124753233816 / 1000000000000000000 : ℝ) ≤ transition26 x rho ∧
    transition26 x rho ≤ (333339374259938467 / 3000000000000000000 : ℝ) := by
  have h2 := twoS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  refine ⟨by unfold transition26; ring, by ring, ?_, ?_⟩
  · dsimp [transition26]; linarith [h2.1, h3.2, h4.2]
  · dsimp [transition26]; linarith [h2.2, h3.1, h4.1]

/-- On `couplingBox x` and `massRatioBox rho`, locks the ratio-complement identity
    `(1 - transitionRatio x rho) * transition12 x rho = transition12 x rho - transition26 x rho`
    and encloses `transition12 x rho - transition26 x rho` in
    `[791674365145870475 / (3 * 10 ^ 18), 791674365148702479 / (3 * 10 ^ 18)]`. -/
theorem hrecoil_enc_w18_transition_difference_and_ratio_complement_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (1 - transitionRatio x rho) * transition12 x rho =
      transition12 x rho - transition26 x rho ∧
    transition12 x rho - transition26 x rho =
      binding x rho 0 1 - 2 * binding x rho 1 1 +
        (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 ∧
    (791674365145870475 / 3000000000000000000 : ℝ) ≤
      transition12 x rho - transition26 x rho ∧
    transition12 x rho - transition26 x rho ≤
      (791674365148702479 / 3000000000000000000 : ℝ) := by
  have ht12 := hrecoil_enc_w9_transition12_and_6p_splitting_matches_derived x rho hx hr
  have ht26 := hrecoil_enc_w18_centroid_2s6p_and_doublet_average_matches_derived x rho hx hr
  have hr_pos : 0 < rho := by linarith [hr.1]
  have h12_ne : transition12 x rho ≠ 0 := ne_of_gt (transition12_pos hx hr_pos)
  refine ⟨by unfold transitionRatio; field_simp [h12_ne],
    by unfold transition12 transition26; ring,
    by linarith [ht12.1, ht26.2.2.2],
    by linarith [ht12.2.1, ht26.2.2.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, decomposes the individual finite-mass
    `2S–6P_{1/2}` and `2S–6P_{3/2}` transitions around the centroid `transition26 x rho`
    by `-2/3` and `+1/3` of the `6P` fine-structure splitting, and encloses both
    doublet components in explicit rational intervals. -/
theorem hrecoil_enc_w22_individual_2s_6p_doublet_transitions_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    binding x rho 1 1 - binding x rho 5 1 =
      transition26 x rho - 2 * (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    binding x rho 1 1 - binding x rho 4 2 =
      transition26 x rho + (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    (111113083662948988 / 1000000000000000000 : ℝ) ≤
      binding x rho 1 1 - binding x rho 5 1 ∧
    binding x rho 1 1 - binding x rho 5 1 ≤
      (111113083663028689 / 1000000000000000000 : ℝ) ∧
    (111113145298376230 / 1000000000000000000 : ℝ) ≤
      binding x rho 1 1 - binding x rho 4 2 ∧
    binding x rho 1 1 - binding x rho 4 2 ≤
      (111113145298454889 / 1000000000000000000 : ℝ) := by
  have h2 := twoS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  refine ⟨by unfold transition26; ring, by unfold transition26; ring,
    by linarith [h2.1, h3.2], by linarith [h2.2, h3.1],
    by linarith [h2.1, h4.2], by linarith [h2.2, h4.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, locks the cascade-sum ratio identity
    `(transition12 x rho + transition26 x rho) / transition12 x rho = 1 + transitionRatio x rho`
    and the `1S–6P` doublet difference identity, and encloses both the cascade ratio
    and the `1S–6P_{1/2}` transition in explicit rational intervals. -/
theorem hrecoil_enc_w22_cascade_ratio_and_1s_6p_doublet_bounds_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (transition12 x rho + transition26 x rho) / transition12 x rho =
      1 + transitionRatio x rho ∧
    (binding x rho 0 1 - binding x rho 4 2) -
      (binding x rho 0 1 - binding x rho 5 1) =
      binding x rho 5 1 - binding x rho 4 2 ∧
    (129629804737761 / 100000000000000 : ℝ) ≤
      (transition12 x rho + transition26 x rho) / transition12 x rho ∧
    (transition12 x rho + transition26 x rho) / transition12 x rho ≤
      (129629804737852 / 100000000000000 : ℝ) ∧
    (486117663464962658 / 1000000000000000000 : ℝ) ≤
      binding x rho 0 1 - binding x rho 5 1 ∧
    binding x rho 0 1 - binding x rho 5 1 ≤
      (486117663465752642 / 1000000000000000000 : ℝ) := by
  have hr_pos : 0 < rho := by linarith [hr.1]
  have h12_ne : transition12 x rho ≠ 0 := ne_of_gt (transition12_pos hx hr_pos)
  have hrat := transitionRatio_bounds hx hr
  have h1 := oneS_binding_bounds hx hr
  have h3 := sixP1_binding_bounds hx hr
  have hratio_id :
      (transition12 x rho + transition26 x rho) / transition12 x rho =
        1 + transitionRatio x rho := by
    unfold transitionRatio; field_simp [h12_ne]
  refine ⟨hratio_id, by ring,
    by linarith [hratio_id, hrat.1], by linarith [hratio_id, hrat.2],
    by linarith [h1.1, h3.2], by linarith [h1.2, h3.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, decomposes the individual finite-mass
    `1S–6P_{3/2}` and `1S–6P_{1/2}` transitions around the Ritz sum
    `transition12 x rho + transition26 x rho`, proves their `1:2` weighted average
    equals `transition12 x rho + transition26 x rho`, and encloses the `1S–6P_{3/2}`
    transition in `[486117725100389900 / 10 ^ 18, 486117725101178842 / 10 ^ 18]`. -/
theorem hrecoil_enc_w26_1s_6p3_transition_and_centroid_decomposition_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    binding x rho 0 1 - binding x rho 4 2 =
      (transition12 x rho + transition26 x rho) +
        (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    binding x rho 0 1 - binding x rho 5 1 =
      (transition12 x rho + transition26 x rho) -
        2 * (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    ((binding x rho 0 1 - binding x rho 5 1) +
      2 * (binding x rho 0 1 - binding x rho 4 2)) / 3 =
      transition12 x rho + transition26 x rho ∧
    (486117725100389900 / 1000000000000000000 : ℝ) ≤
      binding x rho 0 1 - binding x rho 4 2 ∧
    binding x rho 0 1 - binding x rho 4 2 ≤
      (486117725101178842 / 1000000000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx hr
  have h4 := sixP3_binding_bounds hx hr
  refine ⟨by unfold transition12 transition26; ring,
    by unfold transition12 transition26; ring,
    by unfold transition12 transition26; ring,
    by linarith [h1.1, h4.2],
    by linarith [h1.2, h4.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, locks the complement ratio identity
    `(transition12 x rho - transition26 x rho) / transition12 x rho = 1 - transitionRatio x rho`,
    encloses it in `[70370195262148 / 10 ^ 14, 70370195262239 / 10 ^ 14]`, and encloses
    the finite-mass `1S–2S` excess over the Bohr `3/8` baseline in
    `[4579801936314 / 10 ^ 18, 4579802801309 / 10 ^ 18]`. -/
theorem hrecoil_enc_w26_transition_difference_ratio_and_1s_2s_bohr_excess_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (transition12 x rho - transition26 x rho) / transition12 x rho =
      1 - transitionRatio x rho ∧
    (70370195262148 / 100000000000000 : ℝ) ≤
      (transition12 x rho - transition26 x rho) / transition12 x rho ∧
    (transition12 x rho - transition26 x rho) / transition12 x rho ≤
      (70370195262239 / 100000000000000 : ℝ) ∧
    transition12 x rho - 3 / 8 =
      (binding x rho 0 1 - 1 / 2) - (binding x rho 1 1 - 1 / 8) ∧
    (4579801936314 / 1000000000000000000 : ℝ) ≤
      transition12 x rho - 3 / 8 ∧
    transition12 x rho - 3 / 8 ≤
      (4579802801309 / 1000000000000000000 : ℝ) := by
  have hr_pos : 0 < rho := by linarith [hr.1]
  have h12_ne : transition12 x rho ≠ 0 := ne_of_gt (transition12_pos hx hr_pos)
  have hrat := transitionRatio_bounds hx hr
  have h1 := oneS_binding_bounds hx hr
  have h2 := twoS_binding_bounds hx hr
  have hratio_id :
      (transition12 x rho - transition26 x rho) / transition12 x rho =
        1 - transitionRatio x rho := by
    unfold transitionRatio; field_simp [h12_ne]
  refine ⟨hratio_id,
    by linarith [hratio_id, hrat.2], by linarith [hratio_id, hrat.1],
    by unfold transition12; ring,
    by dsimp [transition12]; linarith [h1.1, h2.2],
    by dsimp [transition12]; linarith [h1.2, h2.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, proves the `6P` centroid binding
    decompositions around `binding x rho 5 1` and `binding x rho 4 2`, proves
    `transition26 x rho - 1 / 9 = (binding x rho 1 1 - 1 / 8) - ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3 - 1 / 72)`,
    and encloses the finite-mass `2S–6P` excess over `1/9` in
    `[2013642122704 / 10 ^ 18, 2013642201712 / 10 ^ 18]`. -/
theorem hrecoil_enc_w30_2s_6p_bohr_excess_and_6p_centroid_decomposition_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 =
      binding x rho 5 1 - 2 * (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 =
      binding x rho 4 2 + (binding x rho 5 1 - binding x rho 4 2) / 3 ∧
    transition26 x rho - 1 / 9 =
      (binding x rho 1 1 - 1 / 8) -
        ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3 - 1 / 72) ∧
    (2013642122704 / 1000000000000000000 : ℝ) ≤
      transition26 x rho - 1 / 9 ∧
    transition26 x rho - 1 / 9 ≤
      (2013642201712 / 1000000000000000000 : ℝ) := by
  have ht26 := hrecoil_enc_w18_centroid_2s6p_and_doublet_average_matches_derived x rho hx hr
  refine ⟨by ring, by ring,
    by unfold transition26; ring,
    by linarith [ht26.2.2.1],
    by linarith [ht26.2.2.2]⟩

/-- On `couplingBox x` and `massRatioBox rho`, proves that the Ritz cascade sum
    and transition-difference excesses over the Bohr `35/72` and `19/72` baselines
    decompose into `(transition12 x rho - 3 / 8) ± (transition26 x rho - 1 / 9)`,
    and encloses both excesses in explicit 18-digit rational intervals. -/
theorem hrecoil_enc_w30_cascade_sum_and_difference_bohr_excesses_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    (transition12 x rho + transition26 x rho) - 35 / 72 =
      (transition12 x rho - 3 / 8) + (transition26 x rho - 1 / 9) ∧
    (transition12 x rho - transition26 x rho) - 19 / 72 =
      (transition12 x rho - 3 / 8) - (transition26 x rho - 1 / 9) ∧
    (6593444059018 / 1000000000000000000 : ℝ) ≤
      (transition12 x rho + transition26 x rho) - 35 / 72 ∧
    (transition12 x rho + transition26 x rho) - 35 / 72 ≤
      (6593445003021 / 1000000000000000000 : ℝ) ∧
    (2566159734602 / 1000000000000000000 : ℝ) ≤
      (transition12 x rho - transition26 x rho) - 19 / 72 ∧
    (transition12 x rho - transition26 x rho) - 19 / 72 ≤
      (2566160678605 / 1000000000000000000 : ℝ) := by
  have h12 := (hrecoil_enc_w26_transition_difference_ratio_and_1s_2s_bohr_excess_matches_derived x rho hx hr).2.2.2
  have h26 := (hrecoil_enc_w30_2s_6p_bohr_excess_and_6p_centroid_decomposition_matches_derived x rho hx hr).2.2.2
  refine ⟨by ring, by ring,
    by linarith [h12.2.1, h26.1],
    by linarith [h12.2.2, h26.2],
    by linarith [h12.2.1, h26.2],
    by linarith [h12.2.2, h26.1]⟩

/-- On `couplingBox x` and `massRatioBox rho`, encloses the finite-mass `1S`, `2S`,
    and `6P`-centroid binding excesses over their Schrödinger–Bohr limits `1/2`,
    `1/8`, and `1/72` in explicit rational intervals, and proves the
    `4 B(2S) - B(1S)` Bohr-excess decomposition. -/
theorem hrecoil_w34_level_bohr_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    4 * binding x rho 1 1 - binding x rho 0 1 =
      4 * (binding x rho 1 1 - 1 / 8) - (binding x rho 0 1 - 1 / 2) ∧
    (6660217500209 / 1000000000000000000 : ℝ) ≤ binding x rho 0 1 - 1 / 2 ∧
    binding x rho 0 1 - 1 / 2 ≤ (6660218287848 / 1000000000000000000 : ℝ) ∧
    (2080415486539 / 1000000000000000000 : ℝ) ≤ binding x rho 1 1 - 1 / 8 ∧
    binding x rho 1 1 - 1 / 8 ≤ (2080415563895 / 1000000000000000000 : ℝ) ∧
    (600960259654 / 9000000000000000000 : ℝ) ≤
      (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 - 1 / 72 ∧
    (binding x rho 5 1 + 2 * binding x rho 4 2) / 3 - 1 / 72 ≤
      (600960274507 / 9000000000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx hr
  have h2 := twoS_binding_bounds hx hr
  have h6p := (hrecoil_enc_w14_reduced_mass_and_6p_centroid_binding_matches_derived x rho hx hr).2.2.2
  refine ⟨by ring,
    by linarith [h1.1],
    by linarith [h1.2],
    by linarith [h2.1],
    by linarith [h2.2],
    by linarith [h6p.1],
    by linarith [h6p.2]⟩

/-- On `couplingBox x` and `massRatioBox rho`, proves the finite-mass scaling-excess
    identities `4 B(2S) - B(1S) = 3 B(2S) - transition12 x rho` and
    `9 B(6P) - B(2S) = 8 B(6P) - transition26 x rho`, and encloses both scaling
    excesses in explicit 18-digit rational intervals. -/
theorem hrecoil_w34_scale_gap_matches_derived (x rho : ℝ)
    (hx : CoulombDirac.couplingBox x) (hr : massRatioBox rho) :
    4 * binding x rho 1 1 - binding x rho 0 1 =
      3 * binding x rho 1 1 - transition12 x rho ∧
    9 * ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3) - binding x rho 1 1 =
      8 * ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3) - transition26 x rho ∧
    (1661443658308 / 1000000000000000000 : ℝ) ≤
      4 * binding x rho 1 1 - binding x rho 0 1 ∧
    4 * binding x rho 1 1 - binding x rho 0 1 ≤
      (1661444755371 / 1000000000000000000 : ℝ) ∧
    (-1479455304241 / 1000000000000000000 : ℝ) ≤
      9 * ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3) - binding x rho 1 1 ∧
    9 * ((binding x rho 5 1 + 2 * binding x rho 4 2) / 3) - binding x rho 1 1 ≤
      (-1479455212032 / 1000000000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx hr
  have h2 := twoS_binding_bounds hx hr
  have h6p := (hrecoil_enc_w14_reduced_mass_and_6p_centroid_binding_matches_derived x rho hx hr).2.2.2
  refine ⟨by unfold transition12; ring,
    by unfold transition26; ring,
    by linarith [h1.2, h2.1],
    by linarith [h1.1, h2.2],
    by linarith [h2.2, h6p.1],
    by linarith [h2.1, h6p.2]⟩

#check transitionRatio_lt_dirac
#check transitionRatio_bounds
#check displayed_transition12_matches_derived
#check displayed_transitionRatio_matches_derived
#check hrecoil_enc_w6_ratio_shift_bounds_matches_derived
#check hrecoil_enc_w6_constructed_levels_recoil_matches_derived
#check hrecoil_enc_w9_displayed_transition26_bounds_matches_derived
#check hrecoil_enc_w9_transition12_and_6p_splitting_matches_derived
#check hrecoil_enc_w14_reduced_mass_and_6p_centroid_binding_matches_derived
#check hrecoil_enc_w14_1s_6p_transition_and_ritz_sum_matches_derived
#check hrecoil_enc_w18_centroid_2s6p_and_doublet_average_matches_derived
#check hrecoil_enc_w18_transition_difference_and_ratio_complement_matches_derived
#check hrecoil_enc_w22_individual_2s_6p_doublet_transitions_matches_derived
#check hrecoil_enc_w22_cascade_ratio_and_1s_6p_doublet_bounds_matches_derived
#check hrecoil_enc_w26_1s_6p3_transition_and_centroid_decomposition_matches_derived
#check hrecoil_enc_w26_transition_difference_ratio_and_1s_2s_bohr_excess_matches_derived
#check hrecoil_enc_w30_2s_6p_bohr_excess_and_6p_centroid_decomposition_matches_derived
#check hrecoil_enc_w30_cascade_sum_and_difference_bohr_excesses_matches_derived
#check hrecoil_w34_level_bohr_matches_derived
#check hrecoil_w34_scale_gap_matches_derived
example : massRatioBox (1836152673426 / 1000000000 : ℝ) := by norm_num [massRatioBox]
assert_pure_kernel transitionRatio_lt_dirac
assert_pure_kernel transitionRatio_bounds
assert_pure_kernel scale_cancels
assert_pure_kernel displayed_transition12_matches_derived
assert_pure_kernel displayed_transitionRatio_matches_derived
assert_pure_kernel hrecoil_enc_w6_ratio_shift_bounds_matches_derived
assert_pure_kernel hrecoil_enc_w6_constructed_levels_recoil_matches_derived
assert_pure_kernel hrecoil_enc_w9_displayed_transition26_bounds_matches_derived
assert_pure_kernel hrecoil_enc_w9_transition12_and_6p_splitting_matches_derived
assert_pure_kernel hrecoil_enc_w14_reduced_mass_and_6p_centroid_binding_matches_derived
assert_pure_kernel hrecoil_enc_w14_1s_6p_transition_and_ritz_sum_matches_derived
assert_pure_kernel hrecoil_enc_w18_centroid_2s6p_and_doublet_average_matches_derived
assert_pure_kernel hrecoil_enc_w18_transition_difference_and_ratio_complement_matches_derived
assert_pure_kernel hrecoil_enc_w22_individual_2s_6p_doublet_transitions_matches_derived
assert_pure_kernel hrecoil_enc_w22_cascade_ratio_and_1s_6p_doublet_bounds_matches_derived
assert_pure_kernel hrecoil_enc_w26_1s_6p3_transition_and_centroid_decomposition_matches_derived
assert_pure_kernel hrecoil_enc_w26_transition_difference_ratio_and_1s_2s_bohr_excess_matches_derived
assert_pure_kernel hrecoil_enc_w30_2s_6p_bohr_excess_and_6p_centroid_decomposition_matches_derived
assert_pure_kernel hrecoil_enc_w30_cascade_sum_and_difference_bohr_excesses_matches_derived
assert_pure_kernel hrecoil_w34_level_bohr_matches_derived
assert_pure_kernel hrecoil_w34_scale_gap_matches_derived
end PhysProof.CoulombFiniteMass

