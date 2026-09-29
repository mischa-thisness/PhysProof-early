import PhysProof.Targets.ItFromBitBridge

/-! refute-prose-F-P2-01 probe 01: is the former axiom now a theorem, and on what
    does bit_implies_it_unconditional rest? -/

#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  for n in [``PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum, ``PhysProof.bit_implies_it_unconditional] do
    match env.find? n with
    | some (.axiomInfo _) => logInfo m!"{n}: AXIOM"
    | some (.thmInfo _) => logInfo m!"{n}: THEOREM"
    | some (.defnInfo _) => logInfo m!"{n}: DEF"
    | some _ => logInfo m!"{n}: OTHER"
    | none => logInfo m!"{n}: NOT FOUND"
