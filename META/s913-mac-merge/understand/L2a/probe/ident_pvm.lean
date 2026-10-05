import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! PROBE L2a: the PVM THEIRS' forward theorem picks is OURS' `stoneSpectralPVMB`. -/
noncomputable section
namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- THEIRS obtains `E` from `BorelPVM.spectral_theoremB_operator A hsa` (∃!); OURS uses
-- `stoneSpectralPVMB ⟨A, hsa⟩ = BoundedTransformLift.spectralBorelPVMUnbounded A hsa`. Same PVM:
example [Nontrivial H] (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint) (E : BorelPVM H)
    (hE : BoundedTransformLift.RepresentsBW A hsa E) : E = stoneSpectralPVMB ⟨A, hsa⟩ :=
  (BoundedTransformLift.spectral_theoremB A hsa).unique hE
    (BoundedTransformLift.representsBW_lift A hsa)

-- hence THEIRS' group at its own PVM is OURS' group at OURS' PVM (stoneGroupB spelled for unitaryGroup,
-- which is rfl-equal, see probe v4):
example [Nontrivial H] (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint) (E : BorelPVM H)
    (hE : BoundedTransformLift.RepresentsBW A hsa E) :
    BorelPVM.stoneGroupB E = stonesEquivB ⟨A, hsa⟩ := by
  rw [(BoundedTransformLift.spectral_theoremB A hsa).unique hE
    (BoundedTransformLift.representsBW_lift A hsa)]
  rfl
end PhysProof
