
namespace V920
def v1Out : String := "META/s920-cache-defect-reach/verify/out/full"
def v2Out : String := "META/s920-cache-defect-reach/verify/out/full"
def namedControls : Array Name := #[`PhysProof.it_from_bit, `PhysProof.Awareness.physproof_isAware,
  `PhysProof.TightBindingHamiltonian, `PhysProof.TightBindingHamiltonian.mk,
  `PhysProof.Pregeometry.Spinfoam, `PhysProof.Pregeometry.Spinfoam.mk,
  `PhysProof.LCQFT.LorentzianGlobHypSpacetime, `PhysProof.LCQFT.LorentzianGlobHypSpacetime.mk,
  `PhysProof.TestablePrediction, `PhysProof.TestablePrediction.mk,
  `PhysProof.Axioms.OrthogonalizingEvolution, `PhysProof.Axioms.OrthogonalizingEvolution.mk,
  `PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom,
  `PhysProof.ml_axiom_predicts_action_datum_in_Ici,
  `PhysProof.LCQFT.LocCovQFTTheory, `PhysProof.LCQFT.LocCovQFTTheory.mk,
  `PhysProof.LCQFT.LocCovQFT, `PhysProof.LCQFT.LocCovQFT.mk]
def projScope (m : Name) : Bool := m.getRoot == `PhysProof
end V920

