import PhysProof.Targets.ItFromBitBridge

/-!
refute-counts-C-08 probe 01: the core FACT behind C-08 — is
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` a theorem (pure kernel)
at HEAD, so that the bootstrap paper's "named-but-not-retired ... axiom"
sentence is false since 460a785f1?
-/

#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional

-- A theorem, not an axiom: the constant must be a thmInfo (an axiom would throw).
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  match env.find? ``PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum with
  | some (.thmInfo _) => logInfo "OK: ConstantInfo.thmInfo (theorem)"
  | some (.axiomInfo _) => throwError "STILL AN AXIOM"
  | some _ => logInfo "other kind"
  | none => throwError "not found"
