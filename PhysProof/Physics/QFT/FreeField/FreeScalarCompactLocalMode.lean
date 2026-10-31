import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet
import PhysProof.Physics.QFT.FreeField.FreeScalarEuclideanDecay
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-!
# A compact real test with a genuine local free-scalar excitation

A unit-ball bump multiplied by a cosine has a strictly positive real inverse
Fourier coefficient at the chosen mass-shell point. This proves nonzero mass-shell
restriction, not merely nonzero spacetime smearing. Its actual Segal group supplies
a nonscalar bounded observable in a bounded open spacetime box.
-/

noncomputable section
open MeasureTheory Set
open scoped Topology

namespace PhysProof.FreeScalarCompactLocalMode
open BoseFockSpace FreeScalarVacuumAlgebraNet

/-- A fixed nonnegative smooth bump with unit outer radius. -/
def bump : ContDiffBump (0 : PauliJordan.Position) :=
  ⟨1 / 2, 1, by norm_num, by norm_num⟩

/-- The inverse-Fourier phase at the specified Euclidean frequency. -/
def phase (q x : PauliJordan.Position) : ℝ := 2 * Real.pi * inner ℝ x q

theorem phase_contDiff (q : PauliJordan.Position) {n : ℕ∞} : ContDiff ℝ n (phase q) := by
  exact contDiff_const.mul (contDiff_id.inner ℝ contDiff_const)

/-- Cosine modulation keeps this test real and compactly supported. -/
def test (q : PauliJordan.Position) : SchwartzSpace4 :=
  (bump.hasCompactSupport.mul_right (f' := fun x => Real.cos (phase q x))).toSchwartzMap
    (bump.contDiff.mul (Real.contDiff_cos.comp (phase_contDiff q)))

@[simp] theorem test_apply (q x : PauliJordan.Position) :
    test q x = bump x * Real.cos (phase q x) := rfl

theorem test_compact (q : PauliJordan.Position) :
    HasCompactSupport (test q : PauliJordan.Position → ℝ) :=
  bump.hasCompactSupport.mul_right

@[simp] theorem bump_zero : bump 0 = 1 :=
  bump.one_of_mem_closedBall (by simp [bump, Metric.mem_closedBall])

@[simp] theorem test_zero (q : PauliJordan.Position) : test q 0 = 1 := by
  simp [test_apply, phase]

/-- The actual bounded open region used by the local observable. -/
def box : Set MinkowskiSpace := {x | ∀ i : Fin 4, |x i| < 1}

theorem box_open : IsOpen box := by
  have he : box = ⋂ i : Fin 4, {x : MinkowskiSpace | |x i| < 1} := by ext; simp [box]
  rw [he]
  exact isOpen_iInter_of_finite (fun i => isOpen_lt (continuous_apply i).abs continuous_const)

theorem box_bounded : Bornology.IsBounded box := by
  apply (Metric.isBounded_ball (x := (0 : MinkowskiSpace)) (r := 1)).subset
  intro x hx
  simp only [Metric.mem_ball, dist_zero_right, pi_norm_lt_iff (by norm_num : (0 : ℝ) < 1),
    Real.norm_eq_abs]
  exact hx

theorem zero_mem_box : (0 : MinkowskiSpace) ∈ box := by simp [box]

theorem test_support (q : PauliJordan.Position) :
    Function.support (test q) ⊆ WithLp.ofLp ⁻¹' box := by
  intro x hx
  have hb : x ∈ Function.support bump := (mul_ne_zero_iff.mp hx).1
  rw [bump.support_eq] at hb
  have hn : ‖x‖ < 1 := by simpa [bump, Metric.mem_ball, dist_zero_right] using hb
  intro i
  simpa only [Real.norm_eq_abs] using (PiLp.norm_apply_le x i).trans_lt hn

/-- Positivity is earned by an integral of a nonnegative compact function nonzero at zero. -/
theorem inverseFourier_test_re_pos (q : PauliJordan.Position) :
    0 < (FourierTransform.fourierInv (toComplexSchwartz (test q)) q).re := by
  let F : PauliJordan.Position → ℂ := fun x =>
    Complex.exp ((phase q x : ℂ) * Complex.I) * (test q x : ℂ)
  have hFc : Continuous F :=
    ((Complex.continuous_exp.comp
      ((Complex.continuous_ofReal.comp (phase_contDiff q (n := ⊤)).continuous).mul
        continuous_const))).mul (Complex.continuous_ofReal.comp (test q).continuous)
  have hFk : HasCompactSupport F := by
    apply HasCompactSupport.mul_left
    exact (test_compact q).comp_left (g := Complex.ofReal) (by simp)
  have hFi : Integrable F := hFc.integrable_of_hasCompactSupport hFk
  have hF (x : PauliJordan.Position) : (F x).re =
      bump x * (Real.cos (phase q x)) ^ 2 := by
    simp [F, Complex.mul_re, Complex.exp_re, test_apply, Complex.cos_ofReal_re]
    ring
  have hpos : 0 < ∫ x, bump x * (Real.cos (phase q x)) ^ 2 := by
    apply Continuous.integral_pos_of_hasCompactSupport_nonneg_nonzero (x := 0)
    · exact bump.continuous.mul
        ((Real.continuous_cos.comp (phase_contDiff q (n := ⊤)).continuous).pow 2)
    · exact bump.hasCompactSupport.mul_right
    · intro x; exact mul_nonneg (bump.nonneg (x := x)) (sq_nonneg _)
    · simp [phase]
  have hf : FourierTransform.fourierInv (toComplexSchwartz (test q)) q = ∫ x, F x := by
    rw [congrFun (SchwartzMap.fourierInv_coe (toComplexSchwartz (test q))) q,
      Real.fourierInv_eq']
    rfl
  have hr : (∫ x, F x).re = ∫ x, (F x).re :=
    (Complex.reCLM.integral_comp_comm hFi).symm
  rw [hf, hr]
  simpa only [hF] using hpos

/-- The actual L² mass-shell mode cannot vanish: continuity upgrades ae equality. -/
theorem massShell_test_ne_zero (m : ℝ) (hm : 0 < m) :
    massShellRestriction m hm (test (massShellEmbed m hm 0)) ≠ 0 := by
  let f := test (massShellEmbed m hm 0)
  have hp : massShellRestrictionFn m hm f 0 ≠ 0 := by
    intro hz
    have h := inverseFourier_test_re_pos (massShellEmbed m hm 0)
    change 0 < (massShellRestrictionFn m hm f 0).re at h
    rw [hz] at h
    exact (lt_irrefl 0 h)
  intro heq
  apply hp
  have hcont := massShellRestrictionFn_continuous m hm f
  have hae : massShellRestrictionFn m hm f =ᵐ[massShellMeasure m hm] 0 := by
    have h1 := MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)
    have h2 : (massShellRestriction m hm f : Lp ℂ 2 (massShellMeasure m hm)) = 0 := heq
    change MemLp.toLp _ _ = 0 at h2
    rw [h2] at h1
    exact h1.symm.trans (Lp.coeFn_zero _ _ _)
  exact congr_fun
    ((Continuous.ae_eq_iff_eq (massShellMeasure m hm) hcont continuous_const).mp hae) 0

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- A centered nonscalar bounded observable lives in the actual bounded box algebra.
Its positive variance is earned from a nonzero vacuum-to-one-particle coefficient. -/
theorem local_observable_control (m : ℝ) (hm : 0 < m) :
    ∃ A : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box A) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box A) * embed m hm box A)).re ∧
      ∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  let f := test (massShellEmbed m hm 0)
  let v := massShellRestriction m hm f
  let Ω := vacuum (OneParticleSpace m hm)
  obtain ⟨t, _, _, ht⟩ := segalUnitaryGroup_offDiagonal_control v (massShell_test_ne_zero m hm)
  let U : regionAlgebra m hm box :=
    ⟨((segalUnitaryGroup v).U t).toClm,
      FreeScalarLocalAlgebras.generator_mem m hm _ f (test_support _) t⟩
  let c := vacuumState m hm (embed m hm box U)
  let A : regionAlgebra m hm box := U - c • 1
  have hemb : embed m hm box A = embed m hm box U - c • 1 := by
    apply Subtype.ext; rfl
  have hA : vacuumState m hm (embed m hm box A) = 0 := by
    rw [hemb, map_sub, (vacuumState m hm).map_smul, vacuumState_one,
      smul_eq_mul, mul_one, sub_self]
  have h0 : inner ℂ (segalField v Ω) Ω = 0 := segalField_vacuum_inner_zero v
  have hoff : inner ℂ (segalField v Ω)
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) ≠ 0 := by
    have he : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω =
        ((segalUnitaryGroup v).U t).toClm Ω - c • Ω := rfl
    rw [he, inner_sub_right, inner_smul_right, h0, mul_zero, sub_zero]
    exact ht
  have hne : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω ≠ 0 := by
    intro h
    exact hoff (by rw [h]; exact inner_zero_right _)
  refine ⟨A, hA, ?_, ?_⟩
  · rw [vacuumState_star_mul, Complex.ofReal_re, embed_coe]
    exact sq_pos_of_pos (norm_pos_iff.mpr hne)
  · intro d hd
    apply hoff
    rw [hd, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
    exact (inner_smul_right _ _ _).trans (by rw [h0, mul_zero])

#check test
#check local_observable_control
example : massShellRestriction 1 (by norm_num) (test (massShellEmbed 1 (by norm_num) 0)) ≠ 0 :=
  massShell_test_ne_zero 1 (by norm_num)

assert_pure_kernel test
assert_pure_kernel test_compact
assert_pure_kernel test_zero
assert_pure_kernel box_open
assert_pure_kernel box_bounded
assert_pure_kernel zero_mem_box
assert_pure_kernel test_support
assert_pure_kernel inverseFourier_test_re_pos
assert_pure_kernel massShell_test_ne_zero
assert_pure_kernel local_observable_control
#print axioms inverseFourier_test_re_pos
#print axioms massShell_test_ne_zero
#print axioms local_observable_control

end PhysProof.FreeScalarCompactLocalMode
