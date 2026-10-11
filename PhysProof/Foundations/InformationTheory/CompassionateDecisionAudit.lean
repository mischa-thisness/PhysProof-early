import PhysProof.Foundations.InformationTheory.CompassionateDecision
import Lean.Elab.Command

/-!
Independent evidence instrument for the paper. This walks every reachable
constant's type and value directly, crossing module boundaries and ignoring
exported axiom caches. Each root gets a fresh visited set and one global axiom
accumulator. Cycles are harmless: a visited node is skipped, without caching
an incomplete per-node closure. Missing constants fail the audit.
This is dependency inspection, not a fresh kernel replay of imported modules.
-/

open Lean Elab Command
namespace PhysProof.CompassionateDecisionAudit

/-- Direct reachability without exported axiom caches or per-node closures. -/
partial def walk (env : Environment) (c : Name) :
    StateT (NameSet × NameSet) CommandElabM Unit := do
  if (← get).1.contains c then return
  modify fun (seen, axs) => (seen.insert c, axs)
  let some ci := env.checked.get.find? c | throwError "Missing constant: {c}"
  let mut refs := ci.type.getUsedConstants
  match ci with
  | .axiomInfo _ => modify fun (seen, axs) => (seen, axs.insert c)
  | .defnInfo v => refs := refs ++ v.value.getUsedConstants
  | .thmInfo v => refs := refs ++ v.value.getUsedConstants
  | .opaqueInfo v => refs := refs ++ v.value.getUsedConstants
  | .inductInfo v => refs := refs ++ v.ctors.toArray
  | _ => pure ()
  for r in refs do walk env r

/-- The theorem inventory is explicit so additions are reviewable. -/
def targets : List Name := [
  ``PhysProof.CompassionateDecision.belief_change_requires_mutual_information,
  ``PhysProof.CompassionateDecision.threshold_crossing_requires_information,
  ``PhysProof.CompassionateDecision.certain_belief_with_zero_information,
  ``PhysProof.CompassionateDecision.minRisk_le,
  ``PhysProof.CompassionateDecision.le_minRisk,
  ``PhysProof.CompassionateDecision.minRisk_attained,
  ``PhysProof.CompassionateDecision.policyRisk_const,
  ``PhysProof.CompassionateDecision.value_of_information_nonneg,
  ``PhysProof.CompassionateDecision.expectation_sub_le_totalVariation,
  ``PhysProof.CompassionateDecision.robust_preference,
  ``PhysProof.CompassionateDecision.totalVariation_symm,
  ``PhysProof.CompassionateDecision.product_policyRisk_ge_minPrior,
  ``PhysProof.CompassionateDecision.value_of_information_le_totalVariation,
  ``PhysProof.CompassionateDecision.zero_information_zero_value,
  ``PhysProof.CompassionateDecision.positive_value_requires_information,
  ``PhysProof.CompassionateDecision.binary_fst_half,
  ``PhysProof.CompassionateDecision.binary_snd_half,
  ``PhysProof.CompassionateDecision.binary_information_pos,
  ``PhysProof.CompassionateDecision.binary_prior_risk,
  ``PhysProof.CompassionateDecision.binary_cue_risk,
  ``PhysProof.CompassionateDecision.binary_cue_strict_improvement,
  ``PhysProof.CompassionateDecision.binary_cue_advantage,
  ``PhysProof.CompassionateDecision.positive_information_zero_decision_value,
  ``PhysProof.CompassionateDecision.avoidable_harm_increases_expected_loss,
  ``PhysProof.CompassionateDecision.history_dependent_response_requires_distinct_state,
  ``PhysProof.CompassionateDecision.distinct_response_memory_card_bound,
  ``PhysProof.InformationTheory.Bayes.expected_bayesSurprise_eq_mutualInfo,
  ``PhysProof.InformationTheory.Bayes.mutualInfo_eq_zero_iff_indep,
  ``PhysProof.InformationTheory.CuriosityRewards.predictiveInfo_eq_expected_logLoss_saving,
  ``PhysProof.InformationTheory.CuriosityRewards.expected_logLoss_saving_bounds,
  ``PhysProof.InformationTheory.CuriosityRewards.saving_negative_under_truth
]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
run_cmd do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  let ((), (_, control)) ← (walk env ``sorryAx).run ({}, {})
  unless control.contains ``sorryAx do throwError "Positive control did not detect sorryAx"
  logInfo "UNCACHED AUDIT: positive control detects sorryAx"
  for target in targets do
    let ((), (seen, axs)) ← (walk env target).run ({}, {})
    let unexpected := axs.toList.filter (fun n => !allowed.contains n)
    unless unexpected.isEmpty do
      throwError "Unexpected axioms in {target}: {unexpected}"
    let cached ← collectAxioms target
    let missing := axs.toList.filter (fun n => !cached.contains n)
    let extra := cached.toList.filter (fun n => !axs.contains n)
    unless missing.isEmpty && extra.isEmpty do
      throwError "Axiom-cache mismatch for {target}: missing {missing}; extra {extra}"
    logInfo m!"UNCACHED PASS {target}: {seen.size} constants; axioms {axs.toList}"
  logInfo m!"UNCACHED AUDIT COMPLETE: {targets.length} theorem roots; standard axioms only"

#print axioms PhysProof.CompassionateDecision.belief_change_requires_mutual_information
#print axioms PhysProof.CompassionateDecision.threshold_crossing_requires_information
#print axioms PhysProof.CompassionateDecision.certain_belief_with_zero_information
#print axioms PhysProof.CompassionateDecision.minRisk_le
#print axioms PhysProof.CompassionateDecision.le_minRisk
#print axioms PhysProof.CompassionateDecision.minRisk_attained
#print axioms PhysProof.CompassionateDecision.policyRisk_const
#print axioms PhysProof.CompassionateDecision.value_of_information_nonneg
#print axioms PhysProof.CompassionateDecision.expectation_sub_le_totalVariation
#print axioms PhysProof.CompassionateDecision.robust_preference
#print axioms PhysProof.CompassionateDecision.totalVariation_symm
#print axioms PhysProof.CompassionateDecision.product_policyRisk_ge_minPrior
#print axioms PhysProof.CompassionateDecision.value_of_information_le_totalVariation
#print axioms PhysProof.CompassionateDecision.zero_information_zero_value
#print axioms PhysProof.CompassionateDecision.positive_value_requires_information
#print axioms PhysProof.CompassionateDecision.binary_fst_half
#print axioms PhysProof.CompassionateDecision.binary_snd_half
#print axioms PhysProof.CompassionateDecision.binary_information_pos
#print axioms PhysProof.CompassionateDecision.binary_prior_risk
#print axioms PhysProof.CompassionateDecision.binary_cue_risk
#print axioms PhysProof.CompassionateDecision.binary_cue_strict_improvement
#print axioms PhysProof.CompassionateDecision.binary_cue_advantage
#print axioms PhysProof.CompassionateDecision.positive_information_zero_decision_value
#print axioms PhysProof.CompassionateDecision.avoidable_harm_increases_expected_loss
#print axioms PhysProof.CompassionateDecision.history_dependent_response_requires_distinct_state
#print axioms PhysProof.CompassionateDecision.distinct_response_memory_card_bound
#print axioms PhysProof.InformationTheory.Bayes.expected_bayesSurprise_eq_mutualInfo
#print axioms PhysProof.InformationTheory.Bayes.mutualInfo_eq_zero_iff_indep
#print axioms PhysProof.InformationTheory.CuriosityRewards.predictiveInfo_eq_expected_logLoss_saving
#print axioms PhysProof.InformationTheory.CuriosityRewards.expected_logLoss_saving_bounds
#print axioms PhysProof.InformationTheory.CuriosityRewards.saving_negative_under_truth
end PhysProof.CompassionateDecisionAudit
