import PhysProof.Targets.YangMillsMassGap
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness

/-! s918 ym-closure-audit: axiom closures of the YM capstone and the Stone/spectral
    theorems whose axioms were retired in s913/s914/s917. Measurement only. -/

#print axioms PhysProof.yang_mills_existence_and_mass_gap
#print axioms PhysProof.yang_mills_existence_and_mass_gap_unconditional
#print axioms PhysProof.free_scalar_has_mass_gap
#print axioms PhysProof.stones_theorem
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.BoundedTransformLift.spectral_theoremB

-- olean-freshness check: declaration line numbers recorded in the olean
open Lean in
#eval show CoreM Unit from do
  for n in [``PhysProof.stones_theorem, ``PhysProof.stones_theorem_unconditional,
            ``PhysProof.yang_mills_existence_and_mass_gap,
            ``PhysProof.yang_mills_existence_and_mass_gap_unconditional,
            ``PhysProof.free_scalar_has_mass_gap,
            ``PhysProof.BoundedTransformLift.spectral_theoremB] do
    match ← findDeclarationRanges? n with
    | some r => IO.println s!"{n} line {r.range.pos.line}"
    | none => IO.println s!"{n} no range"
