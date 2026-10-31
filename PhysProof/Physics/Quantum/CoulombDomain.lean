import PhysProof.Physics.Quantum.CoulombAction
import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv

/-!
# The Coulomb action on Schwartz functions belongs to L²

The singular potential is controlled by the existing three-dimensional Hardy
inequality. Directional derivatives of Schwartz functions remain Schwartz.
This establishes an actual domain obligation for the fixed hydrogen operator
construction. Self-adjointness is not proved here: `coulombOperator_isSelfAdjoint`
(CoulombResolvent) proves it for the full-domain operator, and
`coulombSchwartz_graph_closure` (CoulombRealization) proves the Schwartz core
as a graph-closure identity.

PLAIN: The potential becomes singular at the nucleus. Hardy's inequality
controls the total squared output using the wave function's squared gradient.
This makes the operator's test inputs meaningful. The self-adjoint operator
itself is constructed and certified in later files, not here.
PLG confidence: 94 — the estimate is exact, but says nothing here about dynamics.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom
open LineDeriv
open scoped LineDeriv ContDiff

/-- Schwartz functions have their classical directional derivatives as weak derivatives. -/
theorem schwartz_weak_gradient (f : SchwartzMap Space ℂ)
    {φ : Space → ℝ} (hφ : ContDiff ℝ ∞ φ) (hcφ : HasCompactSupport φ) (v : Space) :
    (∫ x, f x * Complex.ofReal (lineDeriv ℝ φ x v)) =
      -(∫ x, (∂_{v} f) x * (φ x : ℂ)) := by
  let g : SchwartzMap Space ℂ :=
    (hcφ.comp_left (g := Complex.ofReal) (by rfl)).toSchwartzMap
      (Complex.ofRealCLM.contDiff.comp hφ)
  have h := SchwartzMap.integral_mul_lineDerivOp_right_eq_neg_left (μ := volume) f g v
  change (∫ x, f x * fderiv ℝ (fun y => (φ y : ℂ)) x v) = _ at h
  simp_rw [smooth_complex_ofReal_derivative hφ] at h
  exact h

/-- Hardy's inequality controls the singularity at the nucleus for every Schwartz input. -/
theorem schwartz_hardy (f : SchwartzMap Space ℂ) :
    Integrable (fun x => ‖f x‖ ^ 2 / ‖x‖ ^ 2) ∧
    (∫ x, ‖f x‖ ^ 2 / ‖x‖ ^ 2) ≤
      4 * ∑ a : Fin 3, ∫ x, ‖(∂_{EuclideanSpace.single a (1 : ℝ)} f) x‖ ^ 2 := by
  exact linear_hardy_integrable_bound (ContinuousLinearMap.id ℝ Space)
    (fun a => EuclideanSpace.single a 1) (fun _ => rfl)
    (f.memLp 2) (fun a => (∂_{EuclideanSpace.single a (1 : ℝ)} f).memLp 2)
    (fun a φ hφ hcφ => schwartz_weak_gradient f hφ hcφ _)

/-- Multiplication by the Coulomb potential maps Schwartz inputs into L². -/
theorem coulombPotential_memLp (Z : ℝ) (f : SchwartzMap Space ℂ) :
    MemLp (fun x => (Z / ‖x‖ : ℝ) • f x) 2 := by
  have hm : AEStronglyMeasurable (fun x => (Z / ‖x‖ : ℝ) • f x) volume :=
    ((measurable_const.div measurable_id.norm).complex_ofReal.mul
      f.continuous.measurable).aestronglyMeasurable
  rw [memLp_two_iff_integrable_sq_norm hm]
  convert (schwartz_hardy f).1.const_mul (Z ^ 2) using 1
  funext x
  rw [Complex.real_smul, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    mul_pow, sq_abs, div_pow]
  ring

/-- The squared L² size of the singular potential is bounded by the gradient energy. -/
theorem coulombPotential_sq_integral_le (Z : ℝ) (f : SchwartzMap Space ℂ) :
    (∫ x, ‖(Z / ‖x‖ : ℝ) • f x‖ ^ 2) ≤
      4 * Z ^ 2 * ∑ a : Fin 3,
        ∫ x, ‖(∂_{EuclideanSpace.single a (1 : ℝ)} f) x‖ ^ 2 := by
  have he : (fun x => ‖(Z / ‖x‖ : ℝ) • f x‖ ^ 2) =
      (fun x => Z ^ 2 * (‖f x‖ ^ 2 / ‖x‖ ^ 2)) := by
    funext x
    rw [Complex.real_smul, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      mul_pow, sq_abs, div_pow]
    ring
  rw [he, integral_const_mul]
  nlinarith [mul_le_mul_of_nonneg_left (schwartz_hardy f).2 (sq_nonneg Z)]

/-- Each iterated coordinate derivative in the fixed differential expression belongs to L². -/
theorem coulomb_second_derivative_memLp (f : SchwartzMap Space ℂ) (v : Space) :
    MemLp (fun x => lineDeriv ℝ (fun y => lineDeriv ℝ f y v) x v) 2 := by
  have he : (fun y => lineDeriv ℝ f y v) = (fun x => (∂_{v} f : SchwartzMap Space ℂ) x) := by
    funext x
    exact f.differentiableAt.lineDeriv_eq_fderiv
  rw [he]
  simp_rw [(∂_{v} f).differentiableAt.lineDeriv_eq_fderiv]
  exact (∂_{v} (∂_{v} f) : SchwartzMap Space ℂ).memLp 2 volume

/-- The action fixed by `RealizesCoulomb` is an L² function for every test input. -/
theorem coulombAction_memLp (Z : ℝ) (f : SchwartzMap Space ℂ) :
    MemLp (coulombAction Z f) 2 := by
  apply MemLp.sub
  · exact (memLp_finset_sum _ (fun a _ => coulomb_second_derivative_memLp f _)).const_mul _
  · exact coulombPotential_memLp Z f

#check schwartz_hardy
#check coulombAction_memLp
example (f : SchwartzMap Space ℂ) : MemLp (coulombAction 1 f) 2 :=
  coulombAction_memLp 1 f
assert_pure_kernel schwartz_weak_gradient
assert_pure_kernel schwartz_hardy
assert_pure_kernel coulombPotential_memLp
assert_pure_kernel coulombPotential_sq_integral_le
assert_pure_kernel coulomb_second_derivative_memLp
assert_pure_kernel coulombAction_memLp
end PhysProof.HydrogenForm
