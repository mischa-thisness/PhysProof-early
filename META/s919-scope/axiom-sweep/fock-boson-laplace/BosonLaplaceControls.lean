import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.ScalarField

set_option autoImplicit false

/-!
Controls for BosonLaplace.lean (s919 axiom sweep, fock-boson-laplace).
EXPECTED: exactly one error, at the MUTANT example (C1). Everything else is informational.
-/

universe u

namespace PhysProof

open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace

-- C1 (mutant, must FAIL): the axiom does not inhabit a statement with `k j` replaced by `k 0`.
example : ∀ (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (f : h) (g : Fin n → h) (k : Fin (n + 1) → h),
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k 0) *
        bosonGramPerm h g (fun i => k (j.succAbove i)) := @bosonGramPerm_cons_laplace

-- C2 (detector positive control): a theorem that USES the axiom shows it in #print axioms.
theorem uses_axiom_s919 (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (f : h) (k : Fin 1 → h) :
    bosonGramPerm h (Fin.cons f Fin.elim0) k =
      ∑ j : Fin 1, @inner ℂ h _ f (k j) * bosonGramPerm h Fin.elim0 (fun i => k (j.succAbove i)) :=
  bosonGramPerm_cons_laplace h f Fin.elim0 k
#print axioms uses_axiom_s919

end PhysProof

-- C3 (informational): the downstream consumer named in the task currently carries the axiom.
namespace PhysProof
open private freeScalarField_fieldMap_map_smul_axiom from PhysProof.Physics.QFT.FreeField.ScalarField
#print axioms freeScalarField_fieldMap_map_smul_axiom
end PhysProof
