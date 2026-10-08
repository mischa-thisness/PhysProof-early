import Mathlib.Analysis.Distribution.SchwartzSpace
import PhysProof.Analysis.CoulombForm.Ionization.IntegratedStability
import PhysProof.Analysis.CoulombForm.FormDomain.TrialSmoothTest
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Util.AssertPureKernel

/-!
# A concrete hydrogen form and its open operator construction

In atomic units (ℏ = m = 1), the one-electron Coulomb form is bounded
below by −Z²/2. Its domain is inhabited and specifies L² weak derivatives,
normalization, and integrability of the Coulomb potential. These are actual
functions on ℝ³, not an arbitrary Hilbert-space operator with an assumed
self-adjointness certificate. The imported proof is adapted from OpenAI
math family 263, pinned at adc7f1241b42e322a6451854ab7e4b4c146bf78a.

The operator theorem is separately admitted: the form inequality does not
construct a self-adjoint operator. The target fixes L²(ℝ³), fixes the
Laplacian and Coulomb action on Schwartz functions, and asks for a unique
self-adjoint realization. The legacy SchrodingerEquation theorem is kept
unchanged; its arbitrary-operator witness is not used here.

PLAIN: Kinetic energy prevents the electron from falling into an infinitely
negative energy well. The checked floor is −1/2 for unit nuclear charge.
Constructing the operator that generates time evolution is still open.
PLG confidence: 97 — atomic units and a fixed nucleus; no relativistic effects.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom

/-- The domain assumption has a concrete witness; the energy bound is not vacuous. -/
theorem domain_nonempty : ∃ ψ : FormVector 1, FormAdmissible ψ :=
  formDomain_nonempty 1

/-- The Coulomb energy form, with unit nuclear charge, has the hydrogen lower bound. -/
theorem hydrogen_energy_lower_bound {ψ : FormVector 1} (hψ : FormAdmissible ψ) :
    -(1 / 2 : ℝ) ≤ formEnergy 1 ψ := by
  convert formEnergy_lower_bound (Z := 1) (by norm_num) hψ using 1 <;> norm_num

/-- The infimum over the nonempty physical form domain obeys the same bound. -/
theorem hydrogen_ground_energy_lower_bound : -(1 / 2 : ℝ) ≤ energy 1 1 := by
  simp only [energy, one_ne_zero, ↓reduceIte]
  apply le_csInf (formValues_nonempty 1 1)
  rintro e ⟨ψ, hψ, rfl⟩
  exact hydrogen_energy_lower_bound hψ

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

/-- Open Kato–Rellich construction target. Uniqueness asserts essential
self-adjointness of this concrete Schwartz restriction, not merely existence
of some unrelated self-adjoint operator. This is a newly stated target. -/
theorem coulomb_selfadjoint_realization_unconditional (Z : ℝ) (hZ : 0 < Z) :
    ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb Z T := by
  -- TODO: prove the Coulomb perturbation is relatively Laplacian bounded,
  -- construct its self-adjoint sum, and prove the Schwartz core property.
  -- NOTE: the form bound does not construct the self-adjoint realization; this target remains open.
  sorry

#check hydrogen_energy_lower_bound
#check coulomb_selfadjoint_realization_unconditional
example {ψ : FormVector 1} (hψ : FormAdmissible ψ) :
    -(1 / 2 : ℝ) ≤ formEnergy 1 ψ := hydrogen_energy_lower_bound hψ
assert_pure_kernel domain_nonempty
assert_pure_kernel hydrogen_energy_lower_bound
assert_pure_kernel hydrogen_ground_energy_lower_bound
end PhysProof.HydrogenForm
