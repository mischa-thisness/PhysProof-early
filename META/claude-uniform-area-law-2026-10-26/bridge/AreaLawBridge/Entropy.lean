/-
Entropy conventions: PhysProof's coefficient-matrix entropy equals QICLean's
finite-product regional entropy used by TNLean.
-/
import PhysProofMirror.GridState
import QICLean.Entropy.FiniteProduct

namespace AreaLawBridge

open PhysProof.GridQuantumState

variable {L q : ℕ}

/-- PhysProof's region/complement gluing of configurations is QICLean's inverse
coordinate split. -/
theorem joinConfigurations_eq_splitEquiv_symm (A : Finset (Vertex L))
    (x : RegionConfiguration q A) (z : RegionConfiguration q Aᶜ) :
    joinConfigurations A x z =
      (FiniteProduct.splitEquiv (fun _ : Vertex L ↦ Fin q) A).symm (x, z) := by
  funext v
  by_cases hv : v ∈ A <;>
    simp [joinConfigurations, FiniteProduct.splitEquiv, Equiv.piEquivPiSubtypeProd,
      FiniteProduct.complementEquiv, hv]

/-- PhysProof's reduced density `C Cᴴ` of the coefficient matrix is QICLean's
reduced pure-state matrix. -/
theorem reducedDensity_eq_reducedPure (Ω : State L q) (A : Finset (Vertex L)) :
    reducedDensity Ω A = FiniteProduct.reducedPure (fun _ : Vertex L ↦ Fin q) Ω A := by
  ext x y
  simp only [reducedDensity, coefficientMatrix, Matrix.mul_apply,
    Matrix.conjTranspose_apply, FiniteProduct.reducedPure,
    FiniteProduct.reducedMatrix_apply, Matrix.vecMulVec_apply, Pi.star_apply,
    joinConfigurations_eq_splitEquiv_symm]

/-- PhysProof's reduced-matrix entropy is TNLean's regional entropy. -/
theorem vonNeumannEntropy_eq_finiteProduct (Ω : State L q) (A : Finset (Vertex L)) :
    PhysProof.GridQuantumState.vonNeumannEntropy Ω A =
      FiniteProduct.entropy (fun _ : Vertex L ↦ Fin q) Ω A := by
  show _root_.vonNeumannEntropy (reducedDensity Ω A) (reducedDensity_isHermitian Ω A) = _
  exact vonNeumannEntropy_congr (reducedDensity_eq_reducedPure Ω A) _ _

end AreaLawBridge
