import PhysProof.Physics.Quantum.CoulombRealization
import PhysProof.Analysis.CoulombForm.Ionization.IntegratedStability
import PhysProof.Analysis.CoulombForm.FormDomain.TrialSmoothTest
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# A concrete hydrogen form and its unique self-adjoint operator

In atomic units (ℏ = m = 1), the one-electron Coulomb form is bounded
below by −Z²/2. Its domain is inhabited and specifies L² weak derivatives,
normalization, and integrability of the Coulomb potential. These are actual
functions on ℝ³, not an arbitrary Hilbert-space operator with an assumed
self-adjointness certificate. The imported proof is adapted from OpenAI
math family 263, pinned at adc7f1241b42e322a6451854ab7e4b4c146bf78a.

The operator construction is proved separately in `CoulombRealization`. It
fixes L²(ℝ³), the Laplacian and Coulomb action on Schwartz functions, and
constructs the unique self-adjoint realization. The form inequality alone
does not supply that result. The legacy SchrodingerEquation theorem is
unchanged; its arbitrary-operator witness is not used here.

PLAIN: Kinetic energy prevents the electron from falling into an infinitely
negative energy well. The checked floor is −1/2 for unit nuclear charge.
The fixed Coulomb expression also has a unique self-adjoint realization.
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

/-- The unique self-adjoint realization of the fixed Coulomb action.
The construction includes the full domain and the Schwartz core property.
It holds at every real charge `Z`, including zero and negative values. -/
theorem coulomb_selfadjoint_realization_unconditional (Z : ℝ) :
    ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb Z T := by
  exact coulomb_realization_exists_unique Z

#check hydrogen_energy_lower_bound
#check coulomb_selfadjoint_realization_unconditional
example {ψ : FormVector 1} (hψ : FormAdmissible ψ) :
    -(1 / 2 : ℝ) ≤ formEnergy 1 ψ := hydrogen_energy_lower_bound hψ
example : ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb (-1) T :=
  coulomb_selfadjoint_realization_unconditional (-1)
assert_pure_kernel coulomb_selfadjoint_realization_unconditional
assert_pure_kernel domain_nonempty
assert_pure_kernel hydrogen_energy_lower_bound
assert_pure_kernel hydrogen_ground_energy_lower_bound
end PhysProof.HydrogenForm

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.HydrogenForm
assert_no_sorry coulomb_selfadjoint_realization_unconditional
end PhysProof.HydrogenForm
-- ============================================================
