import PhysProof.Foundations.Cognition.AppraisalSurprisal
import PhysProof.Foundations.InformationTheory.CrossEntropyKL

/-! Scoping check (cognition map, 2026-10-04). Schmidhuber S3.5 against the in-tree
appraisal clauses. Uses only existing declarations. -/

namespace SchmidhuberScope.Cognition

open PhysProof PhysProof.Cognition PhysProof.InformationTheory

variable {α : Type*} [Fintype α]

/-- White noise is the MAXIMUM of the in-tree Shannon appraisal: every distribution's
expected appraisal is at most that of the uniform one. -/
theorem shannon_appraisal_max_at_noise [Nonempty α] (d : FinDist α) :
    ∑ i, d.prob i * infoContent d i
      ≤ ∑ i, (uniformDist α).prob i * infoContent (uniformDist α) i := by
  rw [expected_appraisal_eq_entropy, expected_appraisal_eq_entropy,
    H_uniform_eq_log_card]
  exact H_le_log_card d

/-- Dark room: the Shannon appraisal of a point mass is zero. -/
theorem shannon_appraisal_zero_at_darkroom [DecidableEq α] (a : α) :
    ∑ i, (dirac a).prob i * infoContent (dirac a) i = 0 := by
  rw [expected_appraisal_eq_entropy, H_dirac]

/-- A non-updating learner (posterior = prior) earns zero under BOTH in-tree
distribution-comparison measures, whatever the entropy of its belief. -/
theorem no_update_no_progress (p : FinDist α) :
    hellingerSq p p = 0 ∧ klDivD p p = 0 :=
  ⟨hellingerSq_self p, klDivD_self p⟩

/-- The S3.5 separation, at the fair coin: Shannon appraisal strictly positive
(in fact maximal) while the update-based measures are zero. -/
theorem noise_surprising_but_not_interesting :
    0 < ∑ i, (uniformDist Bool).prob i * infoContent (uniformDist Bool) i ∧
    hellingerSq (uniformDist Bool) (uniformDist Bool) = 0 ∧
    klDivD (uniformDist Bool) (uniformDist Bool) = 0 := by
  refine ⟨?_, hellingerSq_self _, klDivD_self _⟩
  rw [expected_appraisal_eq_entropy, H_uniform_eq_log_card]
  simp only [Fintype.card_bool]
  exact Real.log_pos (by norm_num)

end SchmidhuberScope.Cognition

#print axioms SchmidhuberScope.Cognition.shannon_appraisal_max_at_noise
#print axioms SchmidhuberScope.Cognition.shannon_appraisal_zero_at_darkroom
#print axioms SchmidhuberScope.Cognition.no_update_no_progress
#print axioms SchmidhuberScope.Cognition.noise_surprising_but_not_interesting
