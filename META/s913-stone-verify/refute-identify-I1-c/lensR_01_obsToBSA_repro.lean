import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Analysis.SpectralTheory.PVMBridge

/-! identify lens, probe 05: the Physics-layer `Observable` (op + IsSelfAdjoint) and the
spectral-theory `BoundedSelfAdjoint` (toClm + inner symmetry) are the same data; no bridge
exists in the tree. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

noncomputable def lensR_obsToBSA (O : Observable H) : BoundedSelfAdjoint H where
  toClm := O.op
  self_adjoint := fun x y => by
    have h := O.isSelfAdj
    rw [IsSelfAdjoint, ContinuousLinearMap.star_eq_adjoint] at h
    rw [← ContinuousLinearMap.adjoint_inner_left, h]

theorem lensR_obsToBSA_toClm (O : Observable H) : (lensR_obsToBSA O).toClm = O.op := rfl

#print axioms lensR_obsToBSA

end PhysProof
