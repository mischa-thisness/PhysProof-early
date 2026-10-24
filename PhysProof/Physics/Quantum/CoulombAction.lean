import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import PhysProof.Analysis.CoulombForm.Ionization.IntegratedStability
import PhysProof.Analysis.CoulombForm.FormDomain.TrialSmoothTest
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Util.AssertPureKernel

/-!
# Fixed Coulomb action and its realization predicate

These definitions are shared by the constructive operator proof and the
hydrogen form bounds. Their types and bodies are unchanged by this extraction.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom

abbrev CoulombHilbert := Lp ℂ 2 (volume : Measure Space)

/-- The differential expression −½Δφ − Zφ/|x|, fixed on Schwartz test functions.
The assigned value at the single singular point is immaterial to L² equality. -/
def coulombAction (Z : ℝ) (φ : SchwartzMap Space ℂ) (x : Space) : ℂ :=
  -(1 / 2 : ℂ) * (∑ a : Fin 3,
    lineDeriv ℝ (fun y => lineDeriv ℝ φ y (EuclideanSpace.single a 1))
      x (EuclideanSpace.single a 1)) -
  (Z / ‖x‖ : ℝ) • φ x

/-- Agreement with the fixed Coulomb action, including the test-function domain. -/
def RealizesCoulomb (Z : ℝ) (T : UnboundedOperator CoulombHilbert) : Prop :=
  ∀ φ : SchwartzMap Space ℂ, ∃ hφ : φ.toLp 2 (volume : Measure Space) ∈ T.domain,
    (T.toFun ⟨φ.toLp 2 (volume : Measure Space), hφ⟩ : CoulombHilbert) =ᵐ[volume] coulombAction Z φ

#check coulombAction
#check RealizesCoulomb
assert_pure_kernel coulombAction
assert_pure_kernel RealizesCoulomb
end PhysProof.HydrogenForm
