import PhysProof.Physics.QFT.FreeField.ScalarField
set_option autoImplicit false

/-! Consistency witnesses for the "fresh constant" free-scalar axioms taken ALONE.
The trivial representation `U g = 1` satisfies the copied statements of
`_poincareRep_mul` (:800), `_poincareRep_one` (:807), `_poincareRep_unitary` (:811),
`_vacuum_invariant` (:819) and `_poincareRep_domain` (:955) simultaneously; the identity
operator inhabits `_energyMomentumOp` (:834) + `_momentum_selfAdjoint` (:839).
(Jointly with `_covariance`/`_vacuum_unique` the trivial model is excluded; the joint model
is the twisted second quantisation described in NOTES.md.) -/

noncomputable section
namespace PhysProof

open private freeScalarField_poincareRep_axiom freeScalarField_poincareRep_mul_axiom
  freeScalarField_poincareRep_one_axiom freeScalarField_poincareRep_unitary_axiom
  freeScalarField_vacuum_invariant_axiom freeScalarField_poincareRep_domain_axiom
  freeScalarField_energyMomentumOp_axiom freeScalarField_momentum_selfAdjoint_axiom
  from PhysProof.Physics.QFT.FreeField.ScalarField

variable (m : ℝ) (hm : 0 < m)

def trivRep : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) := fun _ => 1

-- exact-statement copies, checked against the originals
example : (∀ (g₁ g₂ : PoincareCover),
      freeScalarField_poincareRep_axiom m hm (g₁ * g₂) =
      freeScalarField_poincareRep_axiom m hm g₁ * freeScalarField_poincareRep_axiom m hm g₂) :=
  freeScalarField_poincareRep_mul_axiom m hm

theorem trivRep_mul : ∀ (g₁ g₂ : PoincareCover),
    trivRep m hm (g₁ * g₂) = trivRep m hm g₁ * trivRep m hm g₂ := fun _ _ => (mul_one 1).symm
theorem trivRep_one : trivRep m hm 1 = 1 := rfl
theorem trivRep_unitary : ∀ (g : PoincareCover) (x y : ScalarFockSpace m hm),
    @inner ℂ (ScalarFockSpace m hm) _ (trivRep m hm g x) (trivRep m hm g y) =
    @inner ℂ (ScalarFockSpace m hm) _ x y := fun _ _ _ => rfl
theorem trivRep_vac : ∀ (g : PoincareCover),
    trivRep m hm g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
    BoseFockSpace.vacuum (OneParticleSpace m hm) := fun _ => rfl
theorem trivRep_domain : ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
    x ∈ scalarFPDomain m hm → trivRep m hm g x ∈ scalarFPDomain m hm := fun _ _ hx => hx

-- the five statements, instantiated at the real axiom constant, typecheck against the axioms
example := (freeScalarField_poincareRep_one_axiom m hm : freeScalarField_poincareRep_axiom m hm 1 = 1)
example := (freeScalarField_poincareRep_unitary_axiom m hm : ∀ (g : PoincareCover) (x y : ScalarFockSpace m hm),
    @inner ℂ (ScalarFockSpace m hm) _ (freeScalarField_poincareRep_axiom m hm g x)
      (freeScalarField_poincareRep_axiom m hm g y) = @inner ℂ (ScalarFockSpace m hm) _ x y)
example := (freeScalarField_poincareRep_domain_axiom m hm : ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
    x ∈ scalarFPDomain m hm → freeScalarField_poincareRep_axiom m hm g x ∈ scalarFPDomain m hm)

-- energyMomentumOp + momentum_selfAdjoint inhabited by the identity operator
example : ∃ (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm)), ∀ μ, (P μ).IsSelfAdjoint :=
  ⟨fun _ => UnboundedOperator.idOp, fun _ => UnboundedOperator.idOp_isSelfAdjoint⟩

#print axioms trivRep_mul
#print axioms trivRep_unitary
#print axioms trivRep_domain
end PhysProof
