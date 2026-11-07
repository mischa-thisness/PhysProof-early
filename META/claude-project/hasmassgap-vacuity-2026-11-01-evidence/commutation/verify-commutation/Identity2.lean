import Headlines
open Lean Elab Command in
elab "#where " n:ident : command => do
  let env ← getEnv
  let nm := n.getId
  match env.getModuleIdxFor? nm with
  | some i => logInfo m!"{nm} : module {env.header.moduleNames[i.toNat]!}"
  | none => logInfo m!"{nm} : current file or absent"
#where PhysProof.HKTheory
#where PhysProof.HKTheory.hasMassGap
#where PhysProof.WightmanTheory
#where PhysProof.WightmanTheory.hasMassGap
#where PhysProof.LocalAlgebraNet
set_option pp.fullNames true
#check @PhysProof.Commutation.completion_not_hasMassGap
#print PhysProof.Commutation.HasCommutationClustering
#print axioms PhysProof.FreeScalarVacuumAlgebraNet.theory
