/- @dashboard
id: torsional_potential_error
label: Curvature bounds for nonlinear energy barriers
domain: condensed_matter
phase: 10
difficulty: hard
blocks: casimir_potential_bridge
blockedBy: torsional_energy
desc: Integrates the torque remainder into a cubic potential bound and sufficient barriers.
relevance: A finite-amplitude curvature budget now certifies actual nonlinear confinement.
ref: Decca et al. (2003), geometry and equation 2
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
A tangent spring estimates the energy stored by a small displacement. Force
curvature bounds the error in that estimate. Integrating the torque error
gives a cubic energy budget, which can certify two actual energy barriers.
The resulting guarantee applies during an existing physical trajectory.
confidence: 90
breaks: Supplied smooth force and curvature, conservative dynamics; no lifetime or period claim.
-/

import PhysProof.Physics.CondensedMatter.TorsionalEnergy
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
The predecessor's torque estimate assumes global C² regularity; this extension
retains that assumption and bounds curvature on a single finite separation
slab. It does not apply that global regularity premise to a singular inverse
power through contact. A separate positive-gap premise supports physical use
of the confinement theorem. The force, linear lever geometry and conservative
equations remain supplied; no laboratory calibration or frequency is inferred.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.TorsionalPotentialError
open Set MeasureTheory TorsionalResonance TorsionalFiniteMotion TorsionalEnergy

/-- One curvature bound on the full separation slab for angles of magnitude at most A. -/
def UniformCurvature (F : ℝ → ℝ) (b z A C : ℝ) : Prop :=
  0 ≤ C ∧ ∀ y ∈ Icc (z - |b| * A) (z+|b| *A), |deriv (deriv F) y| ≤ C

/-- The oriented cubic potential-error budget is nonnegative when C is. -/
def budget (C b q : ℝ) : ℝ := C*|b|^3*|q|^3/6

lemma curvature_on_segment (F : ℝ → ℝ) (b z A C x : ℝ)
    (hC : UniformCurvature F b z A C) (hx : |x| ≤ A) :
    CurvatureBound F z (-b*x) C := by
  have hA : 0 ≤ A := (abs_nonneg x).trans hx
  have hb : |b*x| ≤ |b| *A := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left hx (abs_nonneg b)
  have hends : z+(-b*x) ∈ Icc (z - |b| * A) (z+|b| *A) := by
    constructor <;> nlinarith [abs_le.mp hb]
  have hz : z ∈ Icc (z - |b| * A) (z+|b| *A) := by
    constructor <;> nlinarith [mul_nonneg (abs_nonneg b) hA]
  exact ⟨hC.1,fun y hy => hC.2 y (uIcc_subset_Icc hz hends hy)⟩

/-- The error is the integral of the actual torque remainder, with its sign retained. -/
theorem potential_error_identity (F : ℝ → ℝ) (k b z q : ℝ)
    (hF : Continuous F) :
    potential k b z F q - stiffness k b (deriv F z)*q^2/2 =
      -(∫ s in 0..q, torque k b z F s + stiffness k b (deriv F z)*s) := by
  have ht : Continuous (torque k b z F) := by unfold torque; fun_prop
  have hk : Continuous (fun s : ℝ => stiffness k b (deriv F z)*s) := by fun_prop
  rw [intervalIntegral.integral_add (ht.intervalIntegrable 0 q) (hk.intervalIntegrable 0 q),
    intervalIntegral.integral_const_mul, integral_id, potential]
  norm_num
  ring

/-- Integration improves the quadratic torque remainder to the sharp cubic energy budget.
The absolute value handles negative displacement without reversing an inequality. -/
theorem potential_error_bound (F : ℝ → ℝ) (k b z A C q : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : UniformCurvature F b z A C) (hq : |q| ≤ A) :
    |potential k b z F q - stiffness k b (deriv F z)*q^2/2| ≤ budget C b q := by
  have hbound : IntervalIntegrable (fun s : ℝ => C*|b|^3*s^2/2) volume 0 q :=
    (by fun_prop : Continuous (fun s : ℝ => C*|b|^3*s^2/2)).intervalIntegrable 0 q
  have hpoint : ∀ s ∈ uIcc 0 q,
      ‖torque k b z F s + stiffness k b (deriv F z)*s‖ ≤ C*|b|^3*s^2/2 := by
    intro s hs
    have hs' : |s| ≤ |q| := by simpa using abs_sub_left_of_mem_uIcc hs
    simpa only [Real.norm_eq_abs] using torque_remainder_bound F k b z s C hF
      (curvature_on_segment F b z A C s hC (hs'.trans hq))
  have hi := intervalIntegral.norm_integral_le_abs_of_norm_le
    ((ae_restrict_mem measurableSet_uIoc).mono
      (fun s hs => hpoint s (uIoc_subset_uIcc hs))) hbound
  rw [potential_error_identity F k b z q hF.continuous, abs_neg]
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

/-- Algebraic certificate using an upper bound for initial energy and lower boundary energy. -/
def BarrierCriterion (I K C b A q v : ℝ) : Prop :=
  |q| < A ∧ I*v^2/2 + K*q^2/2 + budget C b q < K*A^2/2 - budget C b A

/-- The criterion derives both actual energy inequalities; neither is assumed. -/
theorem actual_barriers (F : ℝ → ℝ) (I k b z A C q v : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : UniformCurvature F b z A C)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A q v) :
    energy I k b z F q v < potential k b z F (-A) ∧
      energy I k b z F q v < potential k b z F A := by
  have hA : 0 ≤ A := (abs_nonneg q).trans hc.1.le
  have he := (abs_le.mp (potential_error_bound F k b z A C q hF hC hc.1.le)).2
  have hm := (abs_le.mp (potential_error_bound F k b z A C (-A) hF hC
    (by simp [abs_of_nonneg hA]))).1
  have hp := (abs_le.mp (potential_error_bound F k b z A C A hF hC
    (by simp [abs_of_nonneg hA]))).1
  have hneg : budget C b (-A) = budget C b A := by simp [budget]
  rw [hneg,neg_sq] at hm
  change |q| < A ∧ _ at hc
  dsimp only [energy]
  constructor <;> linarith [hc.2]

/-- Sufficient finite-amplitude criterion for any existing physical trajectory interval. -/
theorem criterion_confinement (F q v : ℝ → ℝ) (I k b z a c A C : ℝ)
    (hI : 0 < I) (hz : 0 < z) (hF : ContDiff ℝ 2 F)
    (hC : UniformCurvature F b z A C) (h0 : (0 : ℝ) ∈ Ioo a c)
    (hd : ∀ t ∈ Ioo a c, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A (q 0) (v 0)) :
    ∀ t ∈ Ioo a c, |q t| < A := by
  have hb := actual_barriers F I k b z A C (q 0) (v 0) hF hC hc
  exact barrier_confinement I k b z a c A F q v hI hz hF.continuous.continuousOn
    h0 hd hc.1 hb.1 hb.2

/-- The full angular interval has positive separation when its worst-case gap is positive. -/
lemma physical_slab (b z A q : ℝ) (hg : 0 < z - |b| * A) (hq : |q| ≤ A) :
    q ∈ GapDomain b z := by
  have hb : |b*q| ≤ |b| *A := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left hq (abs_nonneg b)
  change 0 < z-b*q
  linarith [le_abs_self (b*q)]

/-- The sufficient criterion is inhabited by a constructed solution, not merely
a condition on a supplied trajectory. Its lifetime remains local. -/
theorem exists_confined_trajectory (F : ℝ → ℝ) (I k b z A C q₀ v₀ : ℝ)
    (hI : 0 < I) (hF : ContDiff ℝ 2 F) (hC : UniformCurvature F b z A C)
    (hg : 0 < z - |b| * A)
    (hc : BarrierCriterion I (stiffness k b (deriv F z)) C b A q₀ v₀) :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = q₀ ∧ v 0 = v₀ ∧
      ∀ t ∈ Ioo (-ε) ε, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t ∧
        energy I k b z F (q t) (v t) = energy I k b z F q₀ v₀ ∧ |q t| < A := by
  have hA : 0 ≤ A := (abs_nonneg q₀).trans hc.1.le
  have hz : 0 < z := by nlinarith [mul_nonneg (abs_nonneg b) hA]
  obtain ⟨ε,hε,q,v,hq,hv,hd⟩ := exists_local_trajectory I k b z q₀ v₀ F
    (hF.of_le (by norm_num)).contDiffOn (physical_slab b z A q₀ hg hc.1.le)
  have h0 : (0 : ℝ) ∈ Ioo (-ε) ε := by constructor <;> linarith
  have hconf := criterion_confinement F q v I k b z (-ε) ε A C hI hz hF hC h0 hd
    (by simpa [hq,hv] using hc)
  have he := energy_conserved I k b z (-ε) ε F q v (ne_of_gt hI) hz
    hF.continuous.continuousOn h0 hd
  refine ⟨ε,hε,q,v,hq,hv,fun t ht => ⟨(hd t ht).1,(hd t ht).2,?_,hconf t ht⟩⟩
  simpa [hq,hv] using he t ht

#check potential_error_bound
#check exists_confined_trajectory
example : budget 2 1 (1/10) = (1/3000 : ℝ) := by norm_num [budget]
assert_pure_kernel potential_error_identity
assert_pure_kernel potential_error_bound
assert_pure_kernel actual_barriers
assert_pure_kernel criterion_confinement
assert_pure_kernel exists_confined_trajectory

end PhysProof.TorsionalPotentialError
