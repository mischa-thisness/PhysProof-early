import PhysProof.Util.HeadlineScope
import PhysProof.Targets.YangMillsMassGap

/-!
# Control C2, mutant (must fail): the post-landing pin, written today

Under landing reading B the walk predicts that `PhysProof.yang_mills_existence_and_mass_gap`
rests on no non-standard axiom. Written today, that ledger line must fail: the kernel closure
still holds `PhysProof.compact_simple_classification`, so the build pin is load-bearing and
changes exactly when that axiom lands. The passing twin is `C2TwinHeadlineToday.lean`. This file
imports neither the root module nor `HeadlineScopeLedger`, so it is the only ledger line here.
-/

headline_scope PhysProof.yang_mills_existence_and_mass_gap
  (pillar := "yang-mills")
  (source := "Control: the footprint landing reading B predicts, written before any landing.")
  (grade := toy_model "control")
  (axioms := [])
