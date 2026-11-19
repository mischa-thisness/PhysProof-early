import PhysProof.Util.HeadlineScope
import PhysProof.Targets.YangMillsMassGap

/-!
# Control C2, twin (must pass): today's pin

The same ledger line as `C2MutantHeadlinePostLanding.lean` with today's footprint, the one
`PhysProof/Validation/HeadlineScopeLedger.lean` pins: it compiles.
-/

headline_scope PhysProof.yang_mills_existence_and_mass_gap
  (pillar := "yang-mills")
  (source := "Control: today's footprint, as the ledger pins it.")
  (grade := toy_model "control")
  (axioms := ["PhysProof.compact_simple_classification"])
