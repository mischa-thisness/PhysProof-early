import PhysProof.Physics.QFT.Axioms.WightmanAxioms
open PhysProof
-- List every field of the WightmanTheory structure.
run_cmd do
  let env ← Lean.getEnv
  let some info := Lean.getStructureInfo? env `PhysProof.WightmanTheory | throwError "no struct"
  for f in info.fieldNames do
    Lean.logInfo m!"{f}"
