/- @dashboard
id: torsional_local_potential
label: Positive-gap force and energy remainder
domain: condensed_matter
phase: 10
difficulty: hard
blocks: casimir_local_gap_bridge
blockedBy: torsional_potential_error
desc: Localizes Taylor and potential error to positive gaps and bounds an inverse-cube force.
relevance: Singular contact need not be smoothed away to certify finite-amplitude energy barriers.
ref: Decca et al. (2003), geometry and ideal sphere-plane force
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
The force can be smooth at every positive separation while becoming singular
at contact. A safe minimum gap makes its curvature finite over the whole
motion range. We derive the resulting torque and energy errors without
assuming that the force extends smoothly through contact.
confidence: 90
breaks: Ideal supplied force and conservative lever model; no material, lifetime or period claim.
-/

import PhysProof.Physics.CondensedMatter.TorsionalPotentialError

/-!
The older global C² theorems remain unchanged. Here C² is required only on
positive separations. The curvature bound covers the complete excursion,
not only its center. The inverse-cube family is a supplied ideal sphere-plane
force shape, not a derivation from QFT or material data. No force-pressure
conversion, damping, resonance fit, laboratory uncertainty or continuation
through contact is inferred. All previous observations and admissions remain.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.TorsionalLocalPotential
open Set Filter MeasureTheory TorsionalResonance TorsionalFiniteMotion TorsionalEnergy
open TorsionalPotentialError
open scoped Topology

/-- The sharp scalar Taylor estimate, obtained from the Lagrange remainder. -/
theorem force_remainder_bound (F : ℝ → ℝ) (z h C : ℝ)
    (hF : ContDiffOn ℝ 2 F (Ioi 0)) (hz : 0 < z) (hzh : 0 < z + h)
    (hC : CurvatureBound F z h C) :
    |forceRemainder F z h| ≤ C*h^2/2 := by
  by_cases hh : h = 0
  · simp [hh, forceRemainder]
  have hseg : uIcc z (z+h) ⊆ Ioi 0 := by
    intro y hy
    rcases mem_uIcc.mp hy with hy | hy
    · exact lt_of_lt_of_le hz hy.1
    · exact lt_of_lt_of_le hzh hy.1
  have hne : z ≠ z+h := by intro he; apply hh; linarith
  have hu : UniqueDiffOn ℝ (uIcc z (z+h)) := uniqueDiffOn_Icc (by grind)
  have hd : iteratedDerivWithin 1 F (uIcc z (z+h)) z = deriv F z := by
    rw [iteratedDerivWithin_eq_iteratedDeriv hu
      ((hF.of_le (by norm_num : (1 : WithTop ℕ∞) ≤ 2)).contDiffAt (Ioi_mem_nhds hz)) (by simp),
      iteratedDeriv_one]
  have ht : taylorWithinEval F 1 (uIcc z (z+h)) z (z+h) = F z+deriv F z*h := by
    rw [show (1 : ℕ) = 0+1 by rfl, taylorWithinEval_succ]
    simp [hd, smul_eq_mul]
    ring
  obtain ⟨y, hy, he⟩ := taylor_mean_remainder_lagrange_iteratedDeriv
    (n := 1) hne (hF.mono hseg)
  rw [ht] at he
  have hr : forceRemainder F z h = deriv (deriv F) y*h^2/2 := by
    simpa [forceRemainder, iteratedDeriv_succ, iteratedDeriv_one,
      Nat.factorial, sub_add_eq_sub_sub, mul_comm] using he
  rw [hr, abs_div, abs_mul, abs_pow, sq_abs, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  exact div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_right (hC.2 y ⟨hy.1.le, hy.2.le⟩) (sq_nonneg h)) (by norm_num)

/-- Finite-angle torque error within the stipulated linear lever geometry. -/
theorem torque_remainder_bound (F : ℝ → ℝ) (k b z x C : ℝ)
    (hF : ContDiffOn ℝ 2 F (Ioi 0)) (hz : 0 < z) (hx : x ∈ GapDomain b z)
    (hC : CurvatureBound F z (-b * x) C) :
    |torque k b z F x+stiffness k b (deriv F z)*x| ≤ C*|b|^3*x^2/2 := by
  rw [torque_remainder_identity, abs_mul, abs_neg]
  calc
    _ ≤ |b| *(C*(-b * x)^2/2) := mul_le_mul_of_nonneg_left
      (force_remainder_bound F z (-b * x) C hF hz
        (by simpa [GapDomain, sub_eq_add_neg] using hx) hC) (abs_nonneg b)
    _ = _ := by rw [mul_pow, neg_sq, ← sq_abs b]; ring

/-- The error is the integral of the actual torque remainder, with its sign retained. -/
theorem potential_error_identity (F : ℝ → ℝ) (k b z q : ℝ)
    (hF : ContinuousOn F (Ioi 0)) (hz : 0 < z) (hq : q ∈ GapDomain b z) :
    potential k b z F q - stiffness k b (deriv F z)*q^2/2 =
      -(∫ s in 0..q, torque k b z F s + stiffness k b (deriv F z)*s) := by
  have ht := (torque_continuousOn k b z F hF).mono (gap_segment b z q hz hq)
  have hk : Continuous (fun s : ℝ => stiffness k b (deriv F z)*s) := by fun_prop
  rw [intervalIntegral.integral_add ht.intervalIntegrable (hk.intervalIntegrable 0 q),
    intervalIntegral.integral_const_mul, integral_id, potential]
  norm_num
  ring

/-- Integration improves the quadratic torque remainder to the sharp cubic energy budget.
The absolute value handles negative displacement without reversing an inequality. -/
theorem potential_error_bound (F : ℝ → ℝ) (k b z A C q : ℝ)
    (hF : ContDiffOn ℝ 2 F (Ioi 0)) (hC : UniformCurvature F b z A C)
    (hg : 0 < z - |b| * A) (hq : |q| ≤ A) :
    |potential k b z F q - stiffness k b (deriv F z)*q^2/2| ≤ budget C b q := by
  have hA : 0 ≤ A := (abs_nonneg q).trans hq
  have hz : 0 < z := by nlinarith [mul_nonneg (abs_nonneg b) hA]
  have hbound : IntervalIntegrable (fun s : ℝ => C*|b|^3*s^2/2) volume 0 q :=
    (by fun_prop : Continuous (fun s : ℝ => C*|b|^3*s^2/2)).intervalIntegrable 0 q
  have hpoint : ∀ s ∈ uIcc 0 q,
      ‖torque k b z F s + stiffness k b (deriv F z)*s‖ ≤ C*|b|^3*s^2/2 := by
    intro s hs
    have hs' : |s| ≤ |q| := by simpa using abs_sub_left_of_mem_uIcc hs
    simpa only [Real.norm_eq_abs] using torque_remainder_bound F k b z s C hF hz
      (physical_slab b z A s hg (hs'.trans hq))
      (curvature_on_segment F b z A C s hC (hs'.trans hq))
  have hi := intervalIntegral.norm_integral_le_abs_of_norm_le
    ((ae_restrict_mem measurableSet_uIoc).mono
      (fun s hs => hpoint s (uIoc_subset_uIcc hs))) hbound
  rw [potential_error_identity F k b z q hF.continuousOn hz (physical_slab b z A q hg hq), abs_neg]
  apply le_trans (by simpa only [Real.norm_eq_abs] using hi)
  have he : (∫ s in 0..q, C*|b|^3*s^2/2) = C*|b|^3*q^3/6 := by
    rw [intervalIntegral.integral_div, intervalIntegral.integral_const_mul,
      integral_pow]
    norm_num
    ring
  rw [he]
  have ha : |C*|b|^3*q^3/6| = budget C b q := by
    simp only [abs_div,abs_mul,abs_pow,abs_abs,abs_of_nonneg hC.1]
    norm_num [budget]
  exact le_of_eq ha

/-- The criterion derives both actual energy inequalities; neither is assumed. -/
theorem actual_barriers (F : ℝ → ℝ) (I k b z A C q v : ℝ)
    (hF : ContDiffOn ℝ 2 F (Ioi 0)) (hC : UniformCurvature F b z A C) (hg : 0 < z - |b| * A)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A q v) :
    energy I k b z F q v < potential k b z F (-A) ∧
      energy I k b z F q v < potential k b z F A := by
  have hA : 0 ≤ A := (abs_nonneg q).trans hc.1.le
  have he := (abs_le.mp (potential_error_bound F k b z A C q hF hC hg hc.1.le)).2
  have hm := (abs_le.mp (potential_error_bound F k b z A C (-A) hF hC hg
    (by simp [abs_of_nonneg hA]))).1
  have hp := (abs_le.mp (potential_error_bound F k b z A C A hF hC hg
    (by simp [abs_of_nonneg hA]))).1
  have hneg : budget C b (-A) = budget C b A := by simp [budget]
  rw [hneg,neg_sq] at hm
  change |q| < A ∧ _ at hc
  dsimp only [energy]
  constructor <;> linarith [hc.2]

/-- Sufficient finite-amplitude criterion for any existing physical trajectory interval. -/
theorem criterion_confinement (F q v : ℝ → ℝ) (I k b z a c A C : ℝ)
    (hI : 0 < I) (hz : 0 < z) (hF : ContDiffOn ℝ 2 F (Ioi 0))
    (hC : UniformCurvature F b z A C) (hg : 0 < z - |b| * A) (h0 : (0 : ℝ) ∈ Ioo a c)
    (hd : ∀ t ∈ Ioo a c, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A (q 0) (v 0)) :
    ∀ t ∈ Ioo a c, |q t| < A := by
  have hb := actual_barriers F I k b z A C (q 0) (v 0) hF hC hg hc
  exact barrier_confinement I k b z a c A F q v hI hz hF.continuousOn
    h0 hd hc.1 hb.1 hb.2

/-- The sufficient criterion is inhabited by a constructed solution, not merely
a condition on a supplied trajectory. Its lifetime remains local. -/
theorem exists_confined_trajectory (F : ℝ → ℝ) (I k b z A C q₀ v₀ : ℝ)
    (hI : 0 < I) (hF : ContDiffOn ℝ 2 F (Ioi 0)) (hC : UniformCurvature F b z A C)
    (hg : 0 < z - |b| * A)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A q₀ v₀) :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = q₀ ∧ v 0 = v₀ ∧
      ∀ t ∈ Ioo (-ε) ε, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t ∧
        energy I k b z F (q t) (v t) = energy I k b z F q₀ v₀ ∧ |q t| < A := by
  have hA : 0 ≤ A := (abs_nonneg q₀).trans hc.1.le
  have hz : 0 < z := by nlinarith [mul_nonneg (abs_nonneg b) hA]
  obtain ⟨ε,hε,q,v,hq,hv,hd⟩ := exists_local_trajectory I k b z q₀ v₀ F
    (hF.of_le (by norm_num)) (physical_slab b z A q₀ hg hc.1.le)
  have h0 : (0 : ℝ) ∈ Ioo (-ε) ε := by constructor <;> linarith
  have hconf := criterion_confinement F q v I k b z (-ε) ε A C hI hz hF hC hg h0 hd
    (by simpa [hq,hv] using hc)
  have he := energy_conserved I k b z (-ε) ε F q v (ne_of_gt hI) hz
    hF.continuousOn h0 hd
  refine ⟨ε,hε,q,v,hq,hv,fun t ht => ⟨(hd t ht).1,(hd t ht).2,?_,hconf t ht⟩⟩
  simpa [hq,hv] using he t ht

/-- Supplied ideal attractive sphere-plane shape when γ is positive; contact is excluded. -/
def inverseCube (γ d : ℝ) : ℝ := -γ/d^3

/-- Regularity holds on every positive gap, with no global extension premise. -/
theorem inverseCube_regular (γ : ℝ) : ContDiffOn ℝ 2 (inverseCube γ) (Ioi 0) := by
  apply ContDiffOn.div contDiffOn_const (contDiffOn_id.pow 3)
  intro d hd
  exact pow_ne_zero _ (ne_of_gt hd)

lemma inverseCube_derivative (γ d : ℝ) (hd : d ≠ 0) :
    HasDerivAt (inverseCube γ) (3*γ/d^4) d := by
  change HasDerivAt (fun x : ℝ => -γ/x^3) _ d
  convert (hasDerivAt_const d (-γ)).div ((hasDerivAt_id d).pow 3) (pow_ne_zero _ hd) using 1 <;> try rfl
  simp only [Pi.pow_apply,id_eq]
  field_simp
  ring

/-- The second derivative is identified locally, not by a false identity through contact. -/
theorem inverseCube_second (γ d : ℝ) (hd : 0 < d) :
    deriv (deriv (inverseCube γ)) d = -12*γ/d^5 := by
  have he : deriv (inverseCube γ) =ᶠ[𝓝 d] (fun x : ℝ => 3*γ/x^4) := by
    filter_upwards [Ioi_mem_nhds hd] with x hx
    exact (inverseCube_derivative γ x (ne_of_gt hx)).deriv
  rw [he.deriv_eq]
  have hg : HasDerivAt (fun x : ℝ => 3*γ/x^4) (-12*γ/d^5) d := by
    convert (hasDerivAt_const d (3*γ)).div ((hasDerivAt_id d).pow 4)
      (pow_ne_zero _ (ne_of_gt hd)) using 1 <;> try rfl
    simp only [Pi.pow_apply,id_eq]
    field_simp
    ring
  exact hg.deriv

/-- Explicit curvature budget for any strictly positive lower separation. -/
def inverseCubeCurvature (γ dmin : ℝ) : ℝ := 12*|γ|/dmin^5

theorem inverseCube_uniform (γ b z A : ℝ) (hg : 0 < z - |b| * A) :
    UniformCurvature (inverseCube γ) b z A (inverseCubeCurvature γ (z - |b| * A)) := by
  refine ⟨by unfold inverseCubeCurvature; positivity,?_⟩
  intro d hd
  have hdp : 0 < d := hg.trans_le hd.1
  rw [inverseCube_second γ d hdp]
  unfold inverseCubeCurvature
  simp only [abs_div,abs_mul,abs_pow,abs_of_pos hdp]
  norm_num
  gcongr
  exact hd.1

/-- Explicit inverse-cube potential error on a slab separated from contact. -/
theorem inverseCube_potential_error (γ k b z A q : ℝ)
    (hg : 0 < z - |b| * A) (hq : |q| ≤ A) :
    |potential k b z (inverseCube γ) q - stiffness k b (3*γ/z^4)*q^2/2| ≤
      2 * |γ| * |b|^3 * |q|^3 / (z - |b| * A)^5 := by
  have hA : 0 ≤ A := (abs_nonneg q).trans hq
  have hz : 0 < z := by nlinarith [mul_nonneg (abs_nonneg b) hA]
  have h := potential_error_bound (inverseCube γ) k b z A
    (inverseCubeCurvature γ (z - |b| * A)) q (inverseCube_regular γ)
    (inverseCube_uniform γ b z A hg) hg hq
  rw [(inverseCube_derivative γ z (ne_of_gt hz)).deriv] at h
  calc
    _ ≤ budget (inverseCubeCurvature γ (z - |b| * A)) b q := h
    _ = _ := by unfold budget inverseCubeCurvature; ring

#check potential_error_bound
#check exists_confined_trajectory
#check inverseCube_uniform
assert_pure_kernel force_remainder_bound
assert_pure_kernel torque_remainder_bound
assert_pure_kernel potential_error_identity
assert_pure_kernel potential_error_bound
assert_pure_kernel actual_barriers
assert_pure_kernel criterion_confinement
assert_pure_kernel exists_confined_trajectory
assert_pure_kernel inverseCube_regular
assert_pure_kernel inverseCube_second
assert_pure_kernel inverseCube_uniform
assert_pure_kernel inverseCube_potential_error

end PhysProof.TorsionalLocalPotential
