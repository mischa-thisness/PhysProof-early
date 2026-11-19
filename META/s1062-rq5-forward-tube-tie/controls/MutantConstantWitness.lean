import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman
import PhysProof.Physics.QFT.Axioms.CPTTheorem
import PhysProof.Physics.QFT.Axioms.ForwardConeLaplaceW3

/-!
# Mutant (must FAIL to elaborate): the s919 constant as a tie witness

Negative control for `../ForwardTubeTieFreeField.lean`. The definitions below repeat that
file's `cptTube`, `smearedVacuum`, `connectedTwoPoint`, `TieWitness` and `zeroField`
verbatim (this file imports only modules on main, so it cannot import the META module).

Each mutant asserts that the s919 constant `‖Ω‖² = 1` is a witness. The regularity
clauses (analytic on the tube, continuous on the closure) are discharged by
`analyticOn_const` and `continuousOn_const`, so the only obligation left is the boundary
tie, and that is what fails. Both claims are refuted in the main file
(`free_constant_fails`, `zeroField_s919_constant_fails`). Expected result: two
`unsolved goals` errors: mutant 1 is left with `1 = connectedTwoPoint ... x` (refuted, not
decided, here), and mutant 2 simplifies to `False`, the boundary value `0` against `1`.
-/

noncomputable section
open Set

namespace PhysProof.ForwardTubeTieMutant

open ForwardConeLaplace (realPoint)

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def cptTube : Set (Fin 4 → ℂ) :=
  {ζ | 0 < (ζ 0).im ∧ lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0}

def smearedVacuum (qft : WightmanTheory FI H) (α : FI) (f : SchwartzSpace4) : H :=
  (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H)

def connectedTwoPoint (qft : WightmanTheory FI H) (α β : FI) (f g : SchwartzSpace4)
    (x : MinkowskiSpace) : ℂ :=
  inner ℂ (smearedVacuum qft α f) (qft.poincareRep (x, 1) (smearedVacuum qft β g)) -
    inner ℂ (smearedVacuum qft α f) qft.vacuum * inner ℂ qft.vacuum (smearedVacuum qft β g)

def TieWitness (qft : WightmanTheory FI H) (α β : FI) (f g : SchwartzSpace4)
    (F : (Fin 4 → ℂ) → ℂ) : Prop :=
  AnalyticOn ℂ F cptTube ∧ ContinuousOn F (closure cptTube) ∧
    ∀ x : MinkowskiSpace, F (realPoint x) = connectedTwoPoint qft α β f g x

def zeroField (qft : WightmanTheory FI H) : WightmanTheory FI H :=
  { qft with
    fieldMap := fun _ _ => 0
    covariance := fun g α f x => by simp
    locality := fun _ _ _ _ _ _ => rfl }

/-- MUTANT 1 (false; refuted by `free_constant_fails`): on the free theory the s919
constant is a witness for every `f`. -/
theorem mutant_free_s919_constant (f : SchwartzSpace4) :
    TieWitness (freeScalarField 1 one_pos) () () f f
      (fun _ => (‖(freeScalarField 1 one_pos).vacuum‖ : ℂ) ^ 2) := by
  refine ⟨analyticOn_const, continuousOn_const, fun x => ?_⟩
  simp only [(freeScalarField 1 one_pos).vacuum_norm, Complex.ofReal_one, one_pow]

/-- MUTANT 2 (false; refuted by `zeroField_s919_constant_fails`): on the zero-field
version of the free theory the s919 constant is a witness. -/
theorem mutant_zeroField_s919_constant (f : SchwartzSpace4) :
    TieWitness (zeroField (freeScalarField 1 one_pos)) () () f f
      (fun _ => (‖(freeScalarField 1 one_pos).vacuum‖ : ℂ) ^ 2) := by
  refine ⟨analyticOn_const, continuousOn_const, fun x => ?_⟩
  have h0 : smearedVacuum (zeroField (freeScalarField 1 one_pos)) () f = 0 := by
    change (((0 : (freeScalarField 1 one_pos).commonDomain →ₗ[ℂ]
      (freeScalarField 1 one_pos).commonDomain) ⟨(freeScalarField 1 one_pos).vacuum,
        (freeScalarField 1 one_pos).vacuum_in_domain⟩ :
          (freeScalarField 1 one_pos).commonDomain) : ScalarFockSpace 1 one_pos) = 0
    rw [LinearMap.zero_apply]
    rfl
  simp [connectedTwoPoint, h0, (freeScalarField 1 one_pos).vacuum_norm]

end PhysProof.ForwardTubeTieMutant
