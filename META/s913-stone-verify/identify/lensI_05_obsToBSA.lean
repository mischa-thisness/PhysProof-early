import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Analysis.SpectralTheory.PVMBridge

/-! identify lens, probe 05: the Physics-layer `Observable` (op + IsSelfAdjoint) and the
spectral-theory `BoundedSelfAdjoint` (toClm + inner symmetry) are the same data; no bridge
exists in the tree. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

noncomputable def lensI_obsToBSA (O : Observable H) : BoundedSelfAdjoint H where
  toClm := O.op
  self_adjoint := fun x y => by
    have h := O.isSelfAdj
    rw [IsSelfAdjoint, ContinuousLinearMap.star_eq_adjoint] at h
    rw [← ContinuousLinearMap.adjoint_inner_left, h]

theorem lensI_obsToBSA_toClm (O : Observable H) : (lensI_obsToBSA O).toClm = O.op := rfl

#print axioms lensI_obsToBSA

end PhysProof
