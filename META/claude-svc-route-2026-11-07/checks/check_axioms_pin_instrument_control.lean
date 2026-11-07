import PhysProof.Foundations.Metatheory.Soundness
open PhysProof PhysProof.Metatheory
-- Instrument control: #check_failure must ERROR ("unexpected success") on the live type,
-- which shows the two mutant checks in check_axioms_soundness_compiler.lean are informative.
#check_failure ((fun _ _ _ => self_verification_chain_conclusion_degenerate :
  type_of% @self_verification_chain))
