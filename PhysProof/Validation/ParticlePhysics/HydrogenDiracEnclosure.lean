/- @dashboard
id: hydrogen_dirac_enclosure
label: Hydrogen Dirac correction — certified enclosure
phase: 2
difficulty: hard
blocks: hydrogen_2026_test
blockedBy: coulomb_dirac_quantization, coulomb_dirac_polynomial_witness
witness_level: declared
desc: Rational enclosures for the all-orders one-body Coulomb–Dirac transition ratio. The squared-coupling input is an authored envelope, and each square-root bound is checked by squaring rational endpoints. The bound controls numerical evaluation and parameter variation, not omitted radiative, recoil or finite-size physics.
relevance: Produces a correction before comparison with the two hydrogen frequencies, with an inspectable connection to the radial equations.
diffRationale: Exact rational inequalities plus monotonic interval arithmetic; no fitted frequency correction.
-/

/- NARRATIVE
Dividing each binding energy by the common squared coupling removes a large
cancellation before numerical evaluation. The common rest-energy scale and
squared coupling then cancel from the ratio of the 2S–6P centroid to 1S–2S.
The centroid weights are one third for 6P(1/2), two thirds for 6P(3/2), after
hyperfine corrections. The necessary energy formula comes from the radial
polynomial model. The narrow numerical box does not bound missing QED terms.
-/

/- PLAIN
The relativistic correction is computed inside a box with exact rational edges.
Every square root must pass a check obtained by squaring those edges. The box
includes uncertainty in the chosen coupling envelope but says nothing about
physical effects absent from the model.
confidence: 90
breaks: A tight numerical calculation of a model can still disagree with experiment.
-/

import PhysProof.Physics.Quantum.CoulombDiracPolynomialWitness
import Mathlib.Tactic.GCongr

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CoulombDirac

/-- Authored conservative envelope for alpha squared, without a confidence level.
It includes the authored alpha envelope proved below; the endpoint choice is
not fitted to either hydrogen transition. -/
def couplingBox (x : ℝ) : Prop :=
  (532513540 / 10000000000000 : ℝ) ≤ x ∧ x ≤ 532513549 / 10000000000000

/-- Includes alpha in [0.00729735255, 0.00729735259], a conservative envelope of
CODATA 2022 and the cited Rb/Cs recoil determinations. No independence or joint
probability interpretation is inferred from this deterministic containment. -/
theorem alpha_envelope_in_couplingBox {a : ℝ}
    (ha : (729735255 / 100000000000 : ℝ) ≤ a)
    (hb : a ≤ (729735259 / 100000000000 : ℝ)) : couplingBox (a ^ 2) := by
  constructor <;> dsimp [couplingBox] <;> nlinarith

private theorem sqrt_bounds {x lo hi : ℝ} (hhi : 0 ≤ hi)
    (hl : lo ^ 2 ≤ x) (hh : x ≤ hi ^ 2) : lo ≤ Real.sqrt x ∧ Real.sqrt x ≤ hi := by
  have hx : 0 ≤ x := le_trans (sq_nonneg lo) hl
  have hs := Real.sq_sqrt hx
  have hp := Real.sqrt_nonneg x
  constructor <;> nlinarith

/-- Certificate checker for a rational enclosure of one scaled binding energy.
All numerical side conditions are propositions checked by Lean, never trusted output. -/
theorem scaledBinding_bounds {x : ℝ} (N : ℕ) (k gl gu sl su bl bu : ℝ)
    (hx : couplingBox x) (hgl : 0 ≤ gl) (hgu : gl ≤ gu) (hsl : 0 < sl)
    (hgl2 : gl ^ 2 ≤ k ^ 2 - 532513549 / 10000000000000)
    (hgu2 : k ^ 2 - 532513540 / 10000000000000 ≤ gu ^ 2)
    (hsl2 : sl ^ 2 ≤ ((N : ℝ) + gl) ^ 2 + 532513540 / 10000000000000)
    (hsu2 : ((N : ℝ) + gu) ^ 2 + 532513549 / 10000000000000 ≤ su ^ 2)
    (hsu : 0 ≤ su)
    (hbl : bl ≤ 1 / (su * (su + ((N : ℝ) + gu))))
    (hbu : 1 / (sl * (sl + ((N : ℝ) + gl))) ≤ bu) :
    bl ≤ scaledBinding x N k ∧ scaledBinding x N k ≤ bu := by
  have hg := sqrt_bounds (le_trans hgl hgu)
    (show gl ^ 2 ≤ k ^ 2 - x by linarith [hx.2])
    (show k ^ 2 - x ≤ gu ^ 2 by linarith [hx.1])
  let d := (N : ℝ) + Real.sqrt (k ^ 2 - x)
  have hdl : (N : ℝ) + gl ≤ d := by dsimp [d]; linarith [hg.1]
  have hdu : d ≤ (N : ℝ) + gu := by dsimp [d]; linarith [hg.2]
  have hdp : 0 ≤ d := by dsimp [d]; positivity
  have hn : 0 ≤ (N : ℝ) := Nat.cast_nonneg N
  have hs := sqrt_bounds hsu
    (show sl ^ 2 ≤ d ^ 2 + x by nlinarith [hx.1])
    (show d ^ 2 + x ≤ su ^ 2 by nlinarith [hx.2])
  have hsp : 0 < Real.sqrt (d ^ 2 + x) := lt_of_lt_of_le hsl hs.1
  have hlow : 0 < sl * (sl + ((N : ℝ) + gl)) := by positivity
  have hmid : 0 < Real.sqrt (d ^ 2 + x) * (Real.sqrt (d ^ 2 + x) + d) := by positivity
  have hdenl : sl * (sl + ((N : ℝ) + gl)) ≤
      Real.sqrt (d ^ 2 + x) * (Real.sqrt (d ^ 2 + x) + d) := by
    exact mul_le_mul hs.1 (add_le_add hs.1 hdl) (by positivity) (by positivity)
  have hdenu : Real.sqrt (d ^ 2 + x) * (Real.sqrt (d ^ 2 + x) + d) ≤
      su * (su + ((N : ℝ) + gu)) := by
    exact mul_le_mul hs.2 (add_le_add hs.2 hdu) (by positivity) hsu
  change bl ≤ 1 / (Real.sqrt (d ^ 2 + x) * (Real.sqrt (d ^ 2 + x) + d)) ∧
    1 / (Real.sqrt (d ^ 2 + x) * (Real.sqrt (d ^ 2 + x) + d)) ≤ bu
  exact ⟨hbl.trans (one_div_le_one_div_of_le hmid hdenu),
    (one_div_le_one_div_of_le hlow hdenl).trans hbu⟩

-- Numerical certificates follow. The generator uses integer square roots to
-- propose rational endpoints; `norm_num` checks every proposal in the kernel.
-- BEGIN NUMERICAL CERTIFICATES

/-- Exact enclosure for the oneS scaled binding energy on the full coupling box. -/
theorem oneS_binding_bounds {x : ℝ} (hx : couplingBox x) :
    (250003328298075030898737 / 500000000000000000000000 : ℝ) ≤ scaledBinding x 0 1 ∧
    scaledBinding x 0 1 ≤ (500006656596937579770467 / 1000000000000000000000000 : ℝ) := by
  exact scaledBinding_bounds 0 1 (999973373968077212023337 / 1000000000000000000000000 : ℝ) (249993343492131806001343 / 250000000000000000000000 : ℝ) (999999999999549999999999 / 1000000000000000000000000 : ℝ) (1000000000000450000000001 / 1000000000000000000000000 : ℝ) (250003328298075030898737 / 500000000000000000000000 : ℝ) (500006656596937579770467 / 1000000000000000000000000 : ℝ) hx
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Exact enclosure for the twoS scaled binding energy on the full coupling box. -/
theorem twoS_binding_bounds {x : ℝ} (hx : couplingBox x) :
    (390631500591095778133 / 3125000000000000000000 : ℝ) ≤ scaledBinding x 1 1 ∧
    scaledBinding x 1 1 ≤ (25000416037845599205783 / 200000000000000000000000 : ℝ) := by
  exact scaledBinding_bounds 1 1 (999973373968077212023337 / 1000000000000000000000000 : ℝ) (249993343492131806001343 / 250000000000000000000000 : ℝ) (999993343469752105535267 / 500000000000000000000000 : ℝ) (1999986686940179221554781 / 1000000000000000000000000 : ℝ) (390631500591095778133 / 3125000000000000000000 : ℝ) (25000416037845599205783 / 200000000000000000000000 : ℝ) hx
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Exact enclosure for the sixP1 scaled binding energy on the full coupling box. -/
theorem sixP1_binding_bounds {x : ℝ} (hx : couplingBox x) :
    (2777799349948197209049 / 200000000000000000000000 : ℝ) ≤ scaledBinding x 5 1 ∧
    scaledBinding x 5 1 ≤ (13888996749743329877813 / 1000000000000000000000000 : ℝ) := by
  exact scaledBinding_bounds 5 1 (999973373968077212023337 / 1000000000000000000000000 : ℝ) (249993343492131806001343 / 250000000000000000000000 : ℝ) (1499994452899740562075443 / 250000000000000000000000 : ℝ) (5999977811599487260228331 / 1000000000000000000000000 : ℝ) (2777799349948197209049 / 200000000000000000000000 : ℝ) (13888996749743329877813 / 1000000000000000000000000 : ℝ) hx
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Exact enclosure for the sixP3 scaled binding energy on the full coupling box. -/
theorem sixP3_binding_bounds {x : ℝ} (hx : couplingBox x) :
    (13888935114314810489069 / 1000000000000000000000000 : ℝ) ≤ scaledBinding x 4 2 ∧
    scaledBinding x 4 2 ≤ (13888935114316112585629 / 1000000000000000000000000 : ℝ) := by
  exact scaledBinding_bounds 4 2 (249998335889620848291999 / 125000000000000000000000 : ℝ) (1999986687117191787833703 / 1000000000000000000000000 : ℝ) (1199998224947601066920233 / 200000000000000000000000 : ℝ) (1199998224947661067208681 / 200000000000000000000000 : ℝ) (13888935114314810489069 / 1000000000000000000000000 : ℝ) (13888935114316112585629 / 1000000000000000000000000 : ℝ) hx
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

-- END NUMERICAL CERTIFICATES

/-- Scaled 1S–2S transition, with the common alpha squared factored out. -/
noncomputable def transition12 (x : ℝ) : ℝ := scaledBinding x 0 1 - scaledBinding x 1 1

/-- Scaled hyperfine-corrected 2S–6P centroid, using weights 1:2. -/
noncomputable def transition26 (x : ℝ) : ℝ :=
  scaledBinding x 1 1 - (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3

noncomputable def transitionRatio (x : ℝ) : ℝ := transition26 x / transition12 x

/-- The four radical certificates give a denominator strictly away from zero. -/
theorem transition12_pos {x : ℝ} (hx : couplingBox x) : 0 < transition12 x := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  dsimp [transition12]
  linarith

/-- Uniform ratio enclosure on the entire authored coupling envelope.
Its width bounds numerical evaluation and input variation, not missing physics. -/
theorem transitionRatio_bounds {x : ℝ} (hx : couplingBox x) :
    (29629804946397 / 100000000000000 : ℝ) ≤ transitionRatio x ∧
    transitionRatio x ≤ (29629804946488 / 100000000000000 : ℝ) := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have hp := transition12_pos hx
  unfold transitionRatio
  constructor
  · apply (le_div_iff₀ hp).2
    dsimp [transition12, transition26]
    linarith
  · apply (div_le_iff₀ hp).2
    dsimp [transition12, transition26]
    linarith

/-- Reconnect the computational scale cancellation to the derived energies. -/
theorem transition12_matches_energy (a : ℝ) (ha : 0 < a) :
    energy a 1 1 - energy a 0 1 = a ^ 2 * transition12 (a ^ 2) := by
  rw [energy_eq_scaledBinding a 1 1 ha, energy_eq_scaledBinding a 0 1 ha]
  dsimp [transition12]
  ring

theorem transition26_matches_energy (a : ℝ) (ha : 0 < a) :
    (energy a 5 1 + 2 * energy a 4 2) / 3 - energy a 1 1 =
      a ^ 2 * transition26 (a ^ 2) := by
  rw [energy_eq_scaledBinding a 5 1 ha, energy_eq_scaledBinding a 4 2 ha,
    energy_eq_scaledBinding a 1 1 ha]
  dsimp [transition26]
  ring

/-- Any common mass scale cancels; this includes a common reduced-mass substitution. -/
theorem centroid_scale_cancels (a scale : ℝ) (ha : 0 < a) (hx : couplingBox (a ^ 2)) :
    scale * ((energy a 5 1 + 2 * energy a 4 2) / 3 - energy a 1 1) =
      transitionRatio (a ^ 2) * (scale * (energy a 1 1 - energy a 0 1)) := by
  rw [transition12_matches_energy a ha, transition26_matches_energy a ha]
  unfold transitionRatio
  field_simp [ne_of_gt (transition12_pos hx)]

/-- The radial Dirac polynomial witnesses for `1S_{1/2}` (`N = 0, k = -1`) and
`2S_{1/2}` (`N = 1, k = -1`) match the scaled `1S–2S` transition formula
`a ^ 2 * transition12 (a ^ 2)` and are strictly positive on `couplingBox (a ^ 2)`. -/
theorem radial_transition12_matches_derived (a : ℝ) (ha : 0 < a) (hx : couplingBox (a ^ 2))
    (s1 : RegularPolynomialLevel a 0 (-1)) (s2 : RegularPolynomialLevel a 1 (-1)) :
    s2.E - s1.E = a ^ 2 * transition12 (a ^ 2) ∧ 0 < s2.E - s1.E := by
  have heq : s2.E - s1.E = a ^ 2 * transition12 (a ^ 2) := by
    rw [s2.energy_eq, s1.energy_eq, energy_neg_k, energy_neg_k]
    exact transition12_matches_energy a ha
  refine ⟨heq, ?_⟩
  rw [heq]
  exact mul_pos (sq_pos_of_pos ha) (transition12_pos hx)

/-- The radial Dirac polynomial witnesses for `1S_{1/2}`, `2S_{1/2}`, `6P_{1/2}`,
and `6P_{3/2}` match `transitionRatio (a ^ 2)` and lie inside its certified rational
enclosure on `couplingBox (a ^ 2)`. -/
theorem radial_transitionRatio_matches_derived (a : ℝ) (ha : 0 < a) (hx : couplingBox (a ^ 2))
    (s1 : RegularPolynomialLevel a 0 (-1)) (s2 : RegularPolynomialLevel a 1 (-1))
    (p1 : RegularPolynomialLevel a 5 1) (p3 : RegularPolynomialLevel a 4 (-2)) :
    ((p1.E + 2 * p3.E) / 3 - s2.E) / (s2.E - s1.E) = transitionRatio (a ^ 2) ∧
    (29629804946397 / 100000000000000 : ℝ) ≤ ((p1.E + 2 * p3.E) / 3 - s2.E) / (s2.E - s1.E) ∧
    ((p1.E + 2 * p3.E) / 3 - s2.E) / (s2.E - s1.E) ≤ (29629804946488 / 100000000000000 : ℝ) := by
  have h12 : s2.E - s1.E = a ^ 2 * transition12 (a ^ 2) := by
    rw [s2.energy_eq, s1.energy_eq, energy_neg_k, energy_neg_k]
    exact transition12_matches_energy a ha
  have h26 : (p1.E + 2 * p3.E) / 3 - s2.E = a ^ 2 * transition26 (a ^ 2) := by
    rw [p1.energy_eq, p3.energy_eq, s2.energy_eq, energy_neg_k, energy_neg_k]
    exact transition26_matches_energy a ha
  have hrat : ((p1.E + 2 * p3.E) / 3 - s2.E) / (s2.E - s1.E) = transitionRatio (a ^ 2) := by
    rw [h12, h26]
    unfold transitionRatio
    exact mul_div_mul_left (transition26 (a ^ 2)) (transition12 (a ^ 2))
      (ne_of_gt (sq_pos_of_pos ha))
  rw [hrat]
  exact ⟨rfl, (transitionRatio_bounds hx).1, (transitionRatio_bounds hx).2⟩

/-- Scaled `6P_{1/2} - 6P_{3/2}` binding-energy fine-structure splitting, with
    common `α²` factored out. -/
noncomputable def hdirac_w6_fineStructure6P (x : ℝ) : ℝ :=
  scaledBinding x 5 1 - scaledBinding x 4 2

/-- The radial Dirac polynomial witnesses `p1` (`6P_{1/2}`, `N = 5, κ = 1`) and
    `p3` (`6P_{3/2}`, `N = 4, κ = -2`) satisfy `p3.E - p1.E = a ^ 2 * hdirac_w6_fineStructure6P (a ^ 2)`,
    with `hdirac_w6_fineStructure6P (a ^ 2)` bracketed in
    `[6163542 / 10 ^ 14, 6163543 / 10 ^ 14]` and `0 < p3.E - p1.E` across `couplingBox (a ^ 2)`. -/
theorem hdirac_w6_fine_structure_6p_matches_derived (a : ℝ) (ha : 0 < a)
    (hx : couplingBox (a ^ 2))
    (p1 : RegularPolynomialLevel a 5 1) (p3 : RegularPolynomialLevel a 4 (-2)) :
    p3.E - p1.E = a ^ 2 * hdirac_w6_fineStructure6P (a ^ 2) ∧
    (6163542 / 10 ^ 14 : ℝ) ≤ hdirac_w6_fineStructure6P (a ^ 2) ∧
    hdirac_w6_fineStructure6P (a ^ 2) ≤ (6163543 / 10 ^ 14 : ℝ) ∧
    0 < p3.E - p1.E := by
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have heq : p3.E - p1.E = a ^ 2 * hdirac_w6_fineStructure6P (a ^ 2) := by
    rw [p3.energy_eq, p1.energy_eq, energy_neg_k,
      energy_eq_scaledBinding a 4 2 ha, energy_eq_scaledBinding a 5 1 ha]
    unfold hdirac_w6_fineStructure6P
    ring
  have hlo : (6163542 / 10 ^ 14 : ℝ) ≤ hdirac_w6_fineStructure6P (a ^ 2) := by
    unfold hdirac_w6_fineStructure6P
    linarith [h3.1, h4.2]
  have hhi : hdirac_w6_fineStructure6P (a ^ 2) ≤ (6163543 / 10 ^ 14 : ℝ) := by
    unfold hdirac_w6_fineStructure6P
    linarith [h3.2, h4.1]
  refine ⟨heq, hlo, hhi, ?_⟩
  rw [heq]
  exact mul_pos (sq_pos_of_pos ha) (by linarith [hlo])

/-- For any coupling `a` in the authored fine-structure envelope
    `[729735255 / 10 ^ 11, 729735259 / 10 ^ 11]`, the explicitly constructed
    Laguerre radial polynomial witnesses `hydrogen1SLevel`, `hydrogen2SLevel`,
    `hydrogen6PHalfLevel`, and `hydrogen6PThreeHalvesLevel` have exact upper
    polynomial degrees `0, 1, 5, 4` and transition ratio inside
    `[29629804946397 / 10 ^ 14, 29629804946488 / 10 ^ 14]`. -/
theorem hdirac_w6_constructed_levels_ratio_matches_derived (a : ℝ)
    (ha_lo : (729735255 / 100000000000 : ℝ) ≤ a)
    (ha_hi : a ≤ (729735259 / 100000000000 : ℝ)) :
    let ha : 0 < a := by linarith
    let ha1 : a < 1 := by linarith
    (hydrogen1SLevel ha ha1).p.natDegree = 0 ∧
    (hydrogen2SLevel ha ha1).p.natDegree = 1 ∧
    (hydrogen6PHalfLevel ha ha1).p.natDegree = 5 ∧
    (hydrogen6PThreeHalvesLevel ha ha1).p.natDegree = 4 ∧
    (((hydrogen6PHalfLevel ha ha1).E + 2 * (hydrogen6PThreeHalvesLevel ha ha1).E) / 3 -
      (hydrogen2SLevel ha ha1).E) /
      ((hydrogen2SLevel ha ha1).E - (hydrogen1SLevel ha ha1).E) ∈
      Set.Icc (29629804946397 / 100000000000000 : ℝ) (29629804946488 / 100000000000000) := by
  intro ha ha1
  have hx : couplingBox (a ^ 2) := alpha_envelope_in_couplingBox ha_lo ha_hi
  have hrat := radial_transitionRatio_matches_derived a ha hx
    (hydrogen1SLevel ha ha1) (hydrogen2SLevel ha ha1)
    (hydrogen6PHalfLevel ha ha1) (hydrogen6PThreeHalvesLevel ha ha1)
  refine ⟨finitePolynomialLevel_degree ha (by nlinarith) (Or.inl rfl) (Or.inr (by norm_num)),
    finitePolynomialLevel_degree ha (by nlinarith) (Or.inr (Or.inl rfl)) (Or.inl (by norm_num)),
    finitePolynomialLevel_degree ha (by nlinarith) (Or.inr (Or.inr (Or.inr rfl))) (Or.inl (by norm_num)),
    finitePolynomialLevel_degree ha (by nlinarith) (Or.inr (Or.inr (Or.inl rfl))) (Or.inl (by norm_num)),
    ⟨hrat.2.1, hrat.2.2⟩⟩

/-- The radial Dirac polynomial witnesses for `2S_{1/2}` (`N = 1, k = -1`),
    `6P_{1/2}` (`N = 5, k = 1`), and `6P_{3/2}` (`N = 4, k = -2`) match the scaled
    `2S–6P` centroid formula `a ^ 2 * transition26 (a ^ 2)`, with `transition26 (a ^ 2)`
    enclosed in `[111113124529 / 10 ^ 12, 111113124530 / 10 ^ 12]` and `transition12 (a ^ 2)`
    enclosed in `[375004576406 / 10 ^ 12, 375004576408 / 10 ^ 12]` across `couplingBox (a ^ 2)`. -/
theorem hdirac_w6_radial_transition26_enclosure_matches_derived (a : ℝ) (ha : 0 < a)
    (hx : couplingBox (a ^ 2))
    (s2 : RegularPolynomialLevel a 1 (-1))
    (p1 : RegularPolynomialLevel a 5 1) (p3 : RegularPolynomialLevel a 4 (-2)) :
    (p1.E + 2 * p3.E) / 3 - s2.E = a ^ 2 * transition26 (a ^ 2) ∧
    (111113124529 / 10 ^ 12 : ℝ) ≤ transition26 (a ^ 2) ∧
    transition26 (a ^ 2) ≤ (111113124530 / 10 ^ 12 : ℝ) ∧
    (375004576406 / 10 ^ 12 : ℝ) ≤ transition12 (a ^ 2) ∧
    transition12 (a ^ 2) ≤ (375004576408 / 10 ^ 12 : ℝ) ∧
    0 < (p1.E + 2 * p3.E) / 3 - s2.E := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have heq : (p1.E + 2 * p3.E) / 3 - s2.E = a ^ 2 * transition26 (a ^ 2) := by
    rw [p1.energy_eq, p3.energy_eq, s2.energy_eq, energy_neg_k, energy_neg_k]
    exact transition26_matches_energy a ha
  have h26lo : (111113124529 / 10 ^ 12 : ℝ) ≤ transition26 (a ^ 2) := by
    unfold transition26
    linarith [h2.1, h3.2, h4.2]
  have h26hi : transition26 (a ^ 2) ≤ (111113124530 / 10 ^ 12 : ℝ) := by
    unfold transition26
    linarith [h2.2, h3.1, h4.1]
  have h12lo : (375004576406 / 10 ^ 12 : ℝ) ≤ transition12 (a ^ 2) := by
    unfold transition12
    linarith [h1.1, h2.2]
  have h12hi : transition12 (a ^ 2) ≤ (375004576408 / 10 ^ 12 : ℝ) := by
    unfold transition12
    linarith [h1.2, h2.1]
  refine ⟨heq, h26lo, h26hi, h12lo, h12hi, ?_⟩
  rw [heq]
  exact mul_pos (sq_pos_of_pos ha) (by linarith [h26lo])

/-- Across `couplingBox x`, all four Dirac scaled binding energies strictly exceed
    their non-relativistic Schrödinger–Bohr limits `1 / (2 n²)` (`1/2, 1/8, 1/72, 1/72`),
    and the relativistic `2S–6P / 1S–2S` transition ratio `transitionRatio x` strictly
    exceeds the non-relativistic Bohr ratio `(1/8 − 1/72) / (1/2 − 1/8) = 8/27` with
    shift bracketed in `[175316767 / 10 ^ 14, 175316859 / 10 ^ 14]`. -/
theorem hdirac_w6_relativistic_bohr_excess_matches_derived {x : ℝ} (hx : couplingBox x) :
    (1 / 2 : ℝ) < scaledBinding x 0 1 ∧
    (1 / 8 : ℝ) < scaledBinding x 1 1 ∧
    (1 / 72 : ℝ) < scaledBinding x 5 1 ∧
    (1 / 72 : ℝ) < scaledBinding x 4 2 ∧
    ((1 / 8 - 1 / 72 : ℝ) / (1 / 2 - 1 / 8) = 8 / 27) ∧
    (175316767 / 10 ^ 14 : ℝ) ≤ transitionRatio x - 8 / 27 ∧
    transitionRatio x - 8 / 27 ≤ (175316859 / 10 ^ 14 : ℝ) := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have hr := transitionRatio_bounds hx
  refine ⟨by linarith [h1.1], by linarith [h2.1], by linarith [h3.1], by linarith [h4.1],
    by norm_num, by linarith [hr.1], by linarith [hr.2]⟩

/-- **Derived `2S–6P` centroid fine-structure decomposition and individual `2S–6P_{1/2}`, `2S–6P_{3/2}` transition enclosures.**
    Proves that the `1:2` weighted centroid `transition26 x` decomposes algebraically into
    `(scaledBinding x 1 1 - scaledBinding x 4 2) - hdirac_w6_fineStructure6P x / 3` and
    `(scaledBinding x 1 1 - scaledBinding x 5 1) + 2 * hdirac_w6_fineStructure6P x / 3`,
    and encloses the individual `2S–6P_{1/2}` and `2S–6P_{3/2}` scaled transitions in
    width-`10⁻¹²` rational intervals across `couplingBox x`. -/
theorem hdirac_w14_centroid_fine_structure_decomposition_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    transition26 x =
      (scaledBinding x 1 1 - scaledBinding x 4 2) - hdirac_w6_fineStructure6P x / 3 ∧
    transition26 x =
      (scaledBinding x 1 1 - scaledBinding x 5 1) + 2 * hdirac_w6_fineStructure6P x / 3 ∧
    scaledBinding x 1 1 - scaledBinding x 5 1 ∈
      Set.Icc (111113083439 / 10 ^ 12 : ℝ) (111113083440 / 10 ^ 12) ∧
    scaledBinding x 1 1 - scaledBinding x 4 2 ∈
      Set.Icc (111113145074 / 10 ^ 12 : ℝ) (111113145075 / 10 ^ 12) := by
  have h2 := twoS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  refine ⟨by unfold transition26 hdirac_w6_fineStructure6P; ring,
    by unfold transition26 hdirac_w6_fineStructure6P; ring,
    ⟨by linarith [h2.1, h3.2], by linarith [h2.2, h3.1]⟩,
    ⟨by linarith [h2.1, h4.2], by linarith [h2.2, h4.1]⟩⟩

/-- **Derived Ritz `1S → 2S → 6P` cascade identity, `(1 + transitionRatio x) * transition12 x` reconstruction, and relativistic `4 B(2S) − B(1S)` excess.**
    Proves that `transition12 x + transition26 x` eliminates the intermediate `2S` state to give
    `scaledBinding x 0 1 - (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3`, equals
    `(1 + transitionRatio x) * transition12 x`, lies in `[486117700936 / 10 ^ 12, 486117700938 / 10 ^ 12]`,
    and that the Dirac `1S–2S` scaling excess `4 * scaledBinding x 1 1 - scaledBinding x 0 1`
    lies in `[1664159 / 10 ^ 12, 1664161 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w14_ritz_cascade_and_scaling_excess_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    transition12 x + transition26 x =
      scaledBinding x 0 1 - (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 ∧
    (1 + transitionRatio x) * transition12 x = transition12 x + transition26 x ∧
    transition12 x + transition26 x ∈
      Set.Icc (486117700936 / 10 ^ 12 : ℝ) (486117700938 / 10 ^ 12) ∧
    4 * scaledBinding x 1 1 - scaledBinding x 0 1 ∈
      Set.Icc (1664159 / 10 ^ 12 : ℝ) (1664161 / 10 ^ 12) := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have hp : transition12 x ≠ 0 := ne_of_gt (transition12_pos hx)
  refine ⟨by unfold transition12 transition26; ring,
    by unfold transitionRatio; field_simp [hp],
    ⟨by unfold transition12 transition26; linarith [h1.1, h3.2, h4.2],
     by unfold transition12 transition26; linarith [h1.2, h3.1, h4.1]⟩,
    ⟨by linarith [h1.2, h2.1], by linarith [h1.1, h2.2]⟩⟩

/-- **Derived `6P` centroid fine-structure decomposition, `2S–6P` doublet transition
    difference, and width-`10⁻¹²` `transition26` enclosure.**
    Proves `(scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 = scaledBinding x 4 2 + hdirac_w6_fineStructure6P x / 3`,
    proves `(scaledBinding x 1 1 - scaledBinding x 4 2) - (scaledBinding x 1 1 - scaledBinding x 5 1) = hdirac_w6_fineStructure6P x`,
    and encloses `transition26 x` in `[111113124529 / 10 ^ 12, 111113124530 / 10 ^ 12]`
    and `hdirac_w6_fineStructure6P x` in `[61634 / 10 ^ 12, 61636 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w18_six_p_centroid_and_doublet_splitting_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 =
      scaledBinding x 4 2 + hdirac_w6_fineStructure6P x / 3 ∧
    (scaledBinding x 1 1 - scaledBinding x 4 2) -
      (scaledBinding x 1 1 - scaledBinding x 5 1) =
      hdirac_w6_fineStructure6P x ∧
    transition26 x ∈
      Set.Icc (111113124529 / 10 ^ 12 : ℝ) (111113124530 / 10 ^ 12) ∧
    hdirac_w6_fineStructure6P x ∈
      Set.Icc (61634 / 10 ^ 12 : ℝ) (61636 / 10 ^ 12) := by
  have hd := hdirac_w14_centroid_fine_structure_decomposition_matches_derived hx
  have hp1 := Set.mem_Icc.mp hd.2.2.1
  have hp3 := Set.mem_Icc.mp hd.2.2.2
  have ht26 : transition26 x =
      ((scaledBinding x 1 1 - scaledBinding x 5 1) +
        2 * (scaledBinding x 1 1 - scaledBinding x 4 2)) / 3 := by
    unfold transition26; ring
  have hfs : hdirac_w6_fineStructure6P x =
      (scaledBinding x 1 1 - scaledBinding x 4 2) -
        (scaledBinding x 1 1 - scaledBinding x 5 1) := by
    unfold hdirac_w6_fineStructure6P; ring
  refine ⟨by unfold hdirac_w6_fineStructure6P; ring,
    hfs.symm,
    ⟨by linarith [ht26, hp1.1, hp3.1], by linarith [ht26, hp1.2, hp3.2]⟩,
    ⟨by linarith [hfs, hp1.2, hp3.1], by linarith [hfs, hp1.1, hp3.2]⟩⟩

/-- **Derived `(1 - transitionRatio x) * transition12 x` complement identity and
    `transition12 x - transition26 x` enclosure.**
    Proves that `(1 - transitionRatio x) * transition12 x = transition12 x - transition26 x`,
    that `transition12 x - transition26 x = scaledBinding x 0 1 - 2 * scaledBinding x 1 1 + (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3`,
    and encloses `transition12 x - transition26 x` in
    `[263891451876 / 10 ^ 12, 263891451880 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w18_transition_difference_and_ratio_complement_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (1 - transitionRatio x) * transition12 x = transition12 x - transition26 x ∧
    transition12 x - transition26 x =
      scaledBinding x 0 1 - 2 * scaledBinding x 1 1 +
        (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 ∧
    transition12 x - transition26 x ∈
      Set.Icc (263891451876 / 10 ^ 12 : ℝ) (263891451880 / 10 ^ 12) := by
  have hsum := Set.mem_Icc.mp (hdirac_w14_ritz_cascade_and_scaling_excess_matches_derived hx).2.2.1
  have ht26 := Set.mem_Icc.mp (hdirac_w18_six_p_centroid_and_doublet_splitting_matches_derived hx).2.2.1
  have hp : transition12 x ≠ 0 := ne_of_gt (transition12_pos hx)
  refine ⟨by unfold transitionRatio; field_simp [hp],
    by unfold transition12 transition26; ring,
    ⟨by linarith [hsum.1, ht26.2], by linarith [hsum.2, ht26.1]⟩⟩

/-- **Derived `1S–6P_{1/2}` and `1S–6P_{3/2}` Lyman-series doublet transitions and
    Ritz centroid decomposition.**
    Proves that `(scaledBinding x 0 1 - scaledBinding x 4 2) - (scaledBinding x 0 1 - scaledBinding x 5 1) = hdirac_w6_fineStructure6P x`,
    that the `1:2` spin-weighted `1S–6P` average equals `transition12 x + transition26 x`,
    and encloses `scaledBinding x 0 1 - scaledBinding x 5 1` in
    `[486117659846 / 10 ^ 12, 486117659848 / 10 ^ 12]` and
    `scaledBinding x 0 1 - scaledBinding x 4 2` in
    `[486117721481 / 10 ^ 12, 486117721483 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w22_one_s_six_p_doublet_transitions_and_splitting_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (scaledBinding x 0 1 - scaledBinding x 4 2) -
      (scaledBinding x 0 1 - scaledBinding x 5 1) =
      hdirac_w6_fineStructure6P x ∧
    ((scaledBinding x 0 1 - scaledBinding x 5 1) +
      2 * (scaledBinding x 0 1 - scaledBinding x 4 2)) / 3 =
      transition12 x + transition26 x ∧
    scaledBinding x 0 1 - scaledBinding x 5 1 ∈
      Set.Icc (486117659846 / 10 ^ 12 : ℝ) (486117659848 / 10 ^ 12) ∧
    scaledBinding x 0 1 - scaledBinding x 4 2 ∈
      Set.Icc (486117721481 / 10 ^ 12 : ℝ) (486117721483 / 10 ^ 12) := by
  have h1 := oneS_binding_bounds hx
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  refine ⟨by unfold hdirac_w6_fineStructure6P; ring,
    by unfold transition12 transition26; ring,
    ⟨by linarith [h1.1, h3.2], by linarith [h1.2, h3.1]⟩,
    ⟨by linarith [h1.1, h4.2], by linarith [h1.2, h4.1]⟩⟩

/-- **Derived `(transition12 x + transition26 x) / transition12 x = 1 + transitionRatio x`
    cascade ratio identity and `1S–2S` relativistic excess over `3/8`.**
    Proves `(transition12 x + transition26 x) / transition12 x = 1 + transitionRatio x`,
    encloses `(transition12 x + transition26 x) / transition12 x` in
    `[129629804946397 / 10 ^ 14, 129629804946488 / 10 ^ 14]`, proves
    `transition12 x - 3 / 8 = (scaledBinding x 0 1 - 1 / 2) - (scaledBinding x 1 1 - 1 / 8)`,
    and encloses `transition12 x - 3 / 8` in
    `[4576406 / 10 ^ 12, 4576408 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w22_cascade_sum_ratio_and_one_s_two_s_excess_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (transition12 x + transition26 x) / transition12 x = 1 + transitionRatio x ∧
    (transition12 x + transition26 x) / transition12 x ∈
      Set.Icc (129629804946397 / 10 ^ 14 : ℝ) (129629804946488 / 10 ^ 14) ∧
    transition12 x - 3 / 8 =
      (scaledBinding x 0 1 - 1 / 2) - (scaledBinding x 1 1 - 1 / 8) ∧
    transition12 x - 3 / 8 ∈
      Set.Icc (4576406 / 10 ^ 12 : ℝ) (4576408 / 10 ^ 12) := by
  have hp : transition12 x ≠ 0 := ne_of_gt (transition12_pos hx)
  have hrat := transitionRatio_bounds hx
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have hratio_id : (transition12 x + transition26 x) / transition12 x = 1 + transitionRatio x := by
    unfold transitionRatio; field_simp [hp]
  have ht12 : transition12 x = scaledBinding x 0 1 - scaledBinding x 1 1 := rfl
  refine ⟨hratio_id,
    ⟨by linarith [hratio_id, hrat.1], by linarith [hratio_id, hrat.2]⟩,
    by unfold transition12; ring,
    ⟨by linarith [ht12, h1.1, h2.2], by linarith [ht12, h1.2, h2.1]⟩⟩

/-- **Derived `6P` centroid binding enclosure `[13888955659 × 10⁻¹², 13888955660 × 10⁻¹²]`
    and `2S–6P` relativistic excess over `1/9`.**
    Proves `(scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 = scaledBinding x 5 1 - 2 * hdirac_w6_fineStructure6P x / 3`,
    proves `transition26 x - 1 / 9 = (scaledBinding x 1 1 - 1 / 8) - ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72)`,
    and encloses `(scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3` in
    `[13888955659 / 10 ^ 12, 13888955660 / 10 ^ 12]` and `transition26 x - 1 / 9` in
    `[2013417 / 10 ^ 12, 2013419 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w26_six_p_centroid_binding_and_bohr_excess_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 =
      scaledBinding x 5 1 - 2 * hdirac_w6_fineStructure6P x / 3 ∧
    transition26 x - 1 / 9 =
      (scaledBinding x 1 1 - 1 / 8) -
        ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72) ∧
    (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 ∈
      Set.Icc (13888955659 / 10 ^ 12 : ℝ) (13888955660 / 10 ^ 12) ∧
    transition26 x - 1 / 9 ∈
      Set.Icc (2013417 / 10 ^ 12 : ℝ) (2013419 / 10 ^ 12) := by
  have h3 := sixP1_binding_bounds hx
  have h4 := sixP3_binding_bounds hx
  have ht26 := Set.mem_Icc.mp
    (hdirac_w18_six_p_centroid_and_doublet_splitting_matches_derived hx).2.2.1
  refine ⟨by unfold hdirac_w6_fineStructure6P; ring,
    by unfold transition26; ring,
    ⟨by linarith [h3.1, h4.1], by linarith [h3.2, h4.2]⟩,
    ⟨by linarith [ht26.1], by linarith [ht26.2]⟩⟩

/-- **Derived `(transition12 x - transition26 x) / transition12 x = 1 - transitionRatio x`
    complement ratio enclosure and relativistic excess over `19/72`.**
    Proves `(transition12 x - transition26 x) / transition12 x = 1 - transitionRatio x`,
    encloses `(transition12 x - transition26 x) / transition12 x` in
    `[70370195053512 / 10 ^ 14, 70370195053603 / 10 ^ 14]`, proves
    `(transition12 x - transition26 x) - 19 / 72 = (transition12 x - 3 / 8) - (transition26 x - 1 / 9)`,
    and encloses `(transition12 x - transition26 x) - 19 / 72` in
    `[2562987 / 10 ^ 12, 2562992 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w26_transition_difference_ratio_and_bohr_excess_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    (transition12 x - transition26 x) / transition12 x = 1 - transitionRatio x ∧
    (transition12 x - transition26 x) / transition12 x ∈
      Set.Icc (70370195053512 / 10 ^ 14 : ℝ) (70370195053603 / 10 ^ 14) ∧
    (transition12 x - transition26 x) - 19 / 72 =
      (transition12 x - 3 / 8) - (transition26 x - 1 / 9) ∧
    (transition12 x - transition26 x) - 19 / 72 ∈
      Set.Icc (2562987 / 10 ^ 12 : ℝ) (2562992 / 10 ^ 12) := by
  have hp : transition12 x ≠ 0 := ne_of_gt (transition12_pos hx)
  have hrat := transitionRatio_bounds hx
  have hdiff := Set.mem_Icc.mp
    (hdirac_w18_transition_difference_and_ratio_complement_matches_derived hx).2.2
  have hratio_id : (transition12 x - transition26 x) / transition12 x = 1 - transitionRatio x := by
    unfold transitionRatio; field_simp [hp]
  refine ⟨hratio_id,
    ⟨by linarith [hratio_id, hrat.2], by linarith [hratio_id, hrat.1]⟩,
    by ring,
    ⟨by linarith [hdiff.1], by linarith [hdiff.2]⟩⟩

/-- **Derived `1S–6P` doublet decompositions around the Ritz sum and relativistic
    cascade excess over the `35/72` Bohr baseline.**
    Proves `scaledBinding x 0 1 - scaledBinding x 4 2 = (transition12 x + transition26 x) + hdirac_w6_fineStructure6P x / 3`
    and `scaledBinding x 0 1 - scaledBinding x 5 1 = (transition12 x + transition26 x) - 2 * hdirac_w6_fineStructure6P x / 3`,
    proves `(transition12 x + transition26 x) - 35 / 72 = (transition12 x - 3 / 8) + (transition26 x - 1 / 9)`,
    and encloses `(transition12 x + transition26 x) - 35 / 72` in
    `[6589823 / 10 ^ 12, 6589827 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w30_cascade_sum_bohr_excess_and_individual_1s_6p_centroid_decomposition_matches_derived
    {x : ℝ} (hx : couplingBox x) :
    scaledBinding x 0 1 - scaledBinding x 4 2 =
      (transition12 x + transition26 x) + hdirac_w6_fineStructure6P x / 3 ∧
    scaledBinding x 0 1 - scaledBinding x 5 1 =
      (transition12 x + transition26 x) - 2 * hdirac_w6_fineStructure6P x / 3 ∧
    (transition12 x + transition26 x) - 35 / 72 =
      (transition12 x - 3 / 8) + (transition26 x - 1 / 9) ∧
    (transition12 x + transition26 x) - 35 / 72 ∈
      Set.Icc (6589823 / 10 ^ 12 : ℝ) (6589827 / 10 ^ 12) := by
  have h12_ex := Set.mem_Icc.mp
    (hdirac_w22_cascade_sum_ratio_and_one_s_two_s_excess_matches_derived hx).2.2.2
  have h26_ex := Set.mem_Icc.mp
    (hdirac_w26_six_p_centroid_binding_and_bohr_excess_matches_derived hx).2.2.2
  refine ⟨by unfold transition12 transition26 hdirac_w6_fineStructure6P; ring,
    by unfold transition12 transition26 hdirac_w6_fineStructure6P; ring,
    by ring,
    ⟨by linarith [h12_ex.1, h26_ex.1], by linarith [h12_ex.2, h26_ex.2]⟩⟩

/-- **Derived `1S`, `2S`, and `6P`-centroid relativistic binding excesses over their
    Schrödinger–Bohr limits `1/2`, `1/8`, `1/72` and `36 B(6P) - B(1S)` identity.**
    Proves `36 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 0 1 = 36 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72) - (scaledBinding x 0 1 - 1 / 2)`,
    and encloses `scaledBinding x 0 1 - 1 / 2` in `[6656596 / 10 ^ 12, 6656597 / 10 ^ 12]`,
    `scaledBinding x 1 1 - 1 / 8` in `[2080189 / 10 ^ 12, 2080190 / 10 ^ 12]`, and
    `(scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72` in
    `[66770 / 10 ^ 12, 66772 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w30_level_bohr_excesses_and_six_p_scaling_excess_matches_derived {x : ℝ}
    (hx : couplingBox x) :
    36 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 0 1 =
      36 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72) -
        (scaledBinding x 0 1 - 1 / 2) ∧
    scaledBinding x 0 1 - 1 / 2 ∈
      Set.Icc (6656596 / 10 ^ 12 : ℝ) (6656597 / 10 ^ 12) ∧
    scaledBinding x 1 1 - 1 / 8 ∈
      Set.Icc (2080189 / 10 ^ 12 : ℝ) (2080190 / 10 ^ 12) ∧
    (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72 ∈
      Set.Icc (66770 / 10 ^ 12 : ℝ) (66772 / 10 ^ 12) := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h6p := Set.mem_Icc.mp
    (hdirac_w26_six_p_centroid_binding_and_bohr_excess_matches_derived hx).2.2.1
  refine ⟨by ring,
    ⟨by linarith [h1.1], by linarith [h1.2]⟩,
    ⟨by linarith [h2.1], by linarith [h2.2]⟩,
    ⟨by linarith [h6p.1], by linarith [h6p.2]⟩⟩

/-- **Derived `4 B(2S) - B(1S)` relativistic scaling excess and individual `6P_{1/2}`,
    `6P_{3/2}` binding excesses over the `1/72` Bohr baseline.**
    Proves `4 * scaledBinding x 1 1 - scaledBinding x 0 1 = 4 * (scaledBinding x 1 1 - 1 / 8) - (scaledBinding x 0 1 - 1 / 2) = 3 * scaledBinding x 1 1 - transition12 x`,
    encloses `4 * scaledBinding x 1 1 - scaledBinding x 0 1` in `[1664159 / 10 ^ 12, 1664164 / 10 ^ 12]`,
    and encloses `scaledBinding x 5 1 - 1 / 72` in `[107860 / 10 ^ 12, 107861 / 10 ^ 12]`
    and `scaledBinding x 4 2 - 1 / 72` in `[46225 / 10 ^ 12, 46226 / 10 ^ 12]`. -/
theorem hdirac_w34_1s2s_scale_matches_derived {x : ℝ} (hx : couplingBox x) :
    4 * scaledBinding x 1 1 - scaledBinding x 0 1 =
      4 * (scaledBinding x 1 1 - 1 / 8) - (scaledBinding x 0 1 - 1 / 2) ∧
    4 * scaledBinding x 1 1 - scaledBinding x 0 1 =
      3 * scaledBinding x 1 1 - transition12 x ∧
    4 * scaledBinding x 1 1 - scaledBinding x 0 1 ∈
      Set.Icc (1664159 / 10 ^ 12 : ℝ) (1664164 / 10 ^ 12) ∧
    scaledBinding x 5 1 - 1 / 72 ∈
      Set.Icc (107860 / 10 ^ 12 : ℝ) (107861 / 10 ^ 12) ∧
    scaledBinding x 4 2 - 1 / 72 ∈
      Set.Icc (46225 / 10 ^ 12 : ℝ) (46226 / 10 ^ 12) := by
  have h1 := oneS_binding_bounds hx
  have h2 := twoS_binding_bounds hx
  have h6p1 := sixP1_binding_bounds hx
  have h6p3 := sixP3_binding_bounds hx
  refine ⟨by ring, by unfold transition12; ring,
    ⟨by linarith [h1.2, h2.1], by linarith [h1.1, h2.2]⟩,
    ⟨by linarith [h6p1.1], by linarith [h6p1.2]⟩,
    ⟨by linarith [h6p3.1], by linarith [h6p3.2]⟩⟩

/-- **Derived `9 B(6P) - B(2S)` relativistic scaling excess and doublet-weighted
    `6P` Bohr excess decomposition.**
    Proves `9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 1 1 = 9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72) - (scaledBinding x 1 1 - 1 / 8) = 8 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - transition26 x`,
    proves `((scaledBinding x 5 1 - 1 / 72) + 2 * (scaledBinding x 4 2 - 1 / 72)) / 3 = (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72`,
    and encloses `9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 1 1`
    in `[-1479255 / 10 ^ 12, -1479254 / 10 ^ 12]` across `couplingBox x`. -/
theorem hdirac_w34_2s6p_scale_matches_derived {x : ℝ} (hx : couplingBox x) :
    9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 1 1 =
      9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72) -
        (scaledBinding x 1 1 - 1 / 8) ∧
    9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 1 1 =
      8 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - transition26 x ∧
    ((scaledBinding x 5 1 - 1 / 72) + 2 * (scaledBinding x 4 2 - 1 / 72)) / 3 =
      (scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3 - 1 / 72 ∧
    9 * ((scaledBinding x 5 1 + 2 * scaledBinding x 4 2) / 3) - scaledBinding x 1 1 ∈
      Set.Icc (-1479255 / 10 ^ 12 : ℝ) (-1479254 / 10 ^ 12) := by
  have h2 := twoS_binding_bounds hx
  have h6p1 := sixP1_binding_bounds hx
  have h6p3 := sixP3_binding_bounds hx
  refine ⟨by ring, by unfold transition26; ring, by ring,
    ⟨by linarith [h2.2, h6p1.1, h6p3.1], by linarith [h2.1, h6p1.2, h6p3.2]⟩⟩

#check transitionRatio_bounds
#check centroid_scale_cancels
#check radial_transition12_matches_derived
#check radial_transitionRatio_matches_derived
#check hdirac_w6_fineStructure6P
#check hdirac_w6_fine_structure_6p_matches_derived
#check hdirac_w6_constructed_levels_ratio_matches_derived
#check hdirac_w6_radial_transition26_enclosure_matches_derived
#check hdirac_w6_relativistic_bohr_excess_matches_derived
#check hdirac_w14_centroid_fine_structure_decomposition_matches_derived
#check hdirac_w14_ritz_cascade_and_scaling_excess_matches_derived
#check hdirac_w18_six_p_centroid_and_doublet_splitting_matches_derived
#check hdirac_w18_transition_difference_and_ratio_complement_matches_derived
#check hdirac_w22_one_s_six_p_doublet_transitions_and_splitting_matches_derived
#check hdirac_w22_cascade_sum_ratio_and_one_s_two_s_excess_matches_derived
#check hdirac_w26_six_p_centroid_binding_and_bohr_excess_matches_derived
#check hdirac_w26_transition_difference_ratio_and_bohr_excess_matches_derived
#check hdirac_w30_cascade_sum_bohr_excess_and_individual_1s_6p_centroid_decomposition_matches_derived
#check hdirac_w30_level_bohr_excesses_and_six_p_scaling_excess_matches_derived
#check hdirac_w34_1s2s_scale_matches_derived
#check hdirac_w34_2s6p_scale_matches_derived
example : couplingBox ((72973525643 / 10000000000000 : ℝ) ^ 2) := by
  apply alpha_envelope_in_couplingBox <;> norm_num

assert_pure_kernel alpha_envelope_in_couplingBox
assert_pure_kernel transitionRatio_bounds
assert_pure_kernel centroid_scale_cancels
assert_pure_kernel radial_transition12_matches_derived
assert_pure_kernel radial_transitionRatio_matches_derived
assert_pure_kernel hdirac_w6_fine_structure_6p_matches_derived
assert_pure_kernel hdirac_w6_constructed_levels_ratio_matches_derived
assert_pure_kernel hdirac_w6_radial_transition26_enclosure_matches_derived
assert_pure_kernel hdirac_w6_relativistic_bohr_excess_matches_derived
assert_pure_kernel hdirac_w14_centroid_fine_structure_decomposition_matches_derived
assert_pure_kernel hdirac_w14_ritz_cascade_and_scaling_excess_matches_derived
assert_pure_kernel hdirac_w18_six_p_centroid_and_doublet_splitting_matches_derived
assert_pure_kernel hdirac_w18_transition_difference_and_ratio_complement_matches_derived
assert_pure_kernel hdirac_w22_one_s_six_p_doublet_transitions_and_splitting_matches_derived
assert_pure_kernel hdirac_w22_cascade_sum_ratio_and_one_s_two_s_excess_matches_derived
assert_pure_kernel hdirac_w26_six_p_centroid_binding_and_bohr_excess_matches_derived
assert_pure_kernel hdirac_w26_transition_difference_ratio_and_bohr_excess_matches_derived
assert_pure_kernel hdirac_w30_cascade_sum_bohr_excess_and_individual_1s_6p_centroid_decomposition_matches_derived
assert_pure_kernel hdirac_w30_level_bohr_excesses_and_six_p_scaling_excess_matches_derived
assert_pure_kernel hdirac_w34_1s2s_scale_matches_derived
assert_pure_kernel hdirac_w34_2s6p_scale_matches_derived
end PhysProof.CoulombDirac


