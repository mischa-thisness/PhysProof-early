import PhysProof.Targets.YangMillsMassGap
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.Quantum.SchrodingerEquation
set_option autoImplicit false

open Lean in
def chk5 : List String := ["freeScalarField_vacuum_invariant_axiom",
  "freeScalarField_covariance_axiom", "freeScalarField_translations_generated_axiom",
  "freeScalarField_jointSpectralMeasure_axiom", "freeScalarField_spectralCondition_axiom"]

open Lean in
#eval show CoreM Unit from do
  for d in [`PhysProof.free_scalar_has_mass_gap, `PhysProof.OS_reconstruction_unconditional,
      `PhysProof.hydrogen_hamiltonian_selfadjoint_unconditional,
      `PhysProof.freeScalarField_isWightman, `PhysProof.freeScalarField_massGap,
      `PhysProof.freeScalarField_twoPoint, `PhysProof.freeScalarField] do
    let ax ← Lean.collectAxioms d
    let names := ax.toList.map fun n => (n.componentsRev.head!).toString
    let has5 := chk5.all names.contains
    let proj := names.filter (fun s => s != "propext" && s != "choice" && s != "sound")
    IO.println s!"{d}: total {ax.size}, project {proj.length}, all five: {has5}, sorryAx: {names.contains "sorryAx"}"
