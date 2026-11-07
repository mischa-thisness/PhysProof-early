import Headlines
/-! Skeptic: are the statements about the repo's real objects? -/
open PhysProof PhysProof.Commutation
set_option pp.fullNames true
-- which `theory`, which `HKTheory`, and where they live
#check @PhysProof.Commutation.hasCommutationClustering_iff
#check @PhysProof.FreeScalarVacuumAlgebraNet.theory
open Lean Elab Command in
elab "#where " n:ident : command => do
  let env ← getEnv
  let nm := n.getId
  match env.getModuleIdxFor? nm with
  | some i => logInfo m!"{nm} : module {env.header.moduleNames[i.toNat]!}"
  | none => logInfo m!"{nm} : current file or absent"
#where PhysProof.FreeScalarVacuumAlgebraNet.theory
#where HKTheory
#where HKTheory.hasMassGap
#where WightmanTheory
#where WightmanTheory.hasMassGap
#where PhysProof.FreeScalarLocalityBoundaryMatching.timeElement
#where PhysProof.FreeScalarLocalityBoundaryMatching.boundary_match_of_commute
#where PhysProof.AnalyticCollarDecay.collar_decay
#where PhysProof.FreeScalarVacuumAlgebraNet.action_mul
#where PhysProof.Lens3.HasCollarMassGap
#where PhysProof.Lens3.hasCollarMassGap_iff
#where PhysProof.FreeScalarFiniteTubeGeometry.separatedBox_subset_causalCompletion_tube

section
variable (m : ℝ) (hm : 0 < m)
open FreeScalarVacuumAlgebraNet FreeScalarLocalityBoundaryMatching
-- the fields of the repo's `theory` are the objects used in the theorems
example : (theory m hm).poincareAction = action m hm := rfl
example : (theory m hm).vacuum = vacuumState m hm := rfl
example : (theory m hm).net.globalAlgebra = globalAlgebra m hm := rfl
-- `timeElement` is the element in `HKTheory.spectralCondition`
example (t : ℝ) : timeElement t = (⟨Pi.single 0 t, 1⟩ : PoincareCover) := rfl
-- the completed free net has the group law claimed in a docstring
example : HasGroupLaw (completion (theory m hm)) := theory_hasGroupLaw m hm
end
