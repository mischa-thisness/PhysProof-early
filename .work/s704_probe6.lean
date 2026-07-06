-- s704 scratch probe 6: Awareness A4 capstone-epsilon lock + A3 fibre-count lock
import PhysProof.Validation.AwarenessTest
import Mathlib.Data.Set.Card

set_option autoImplicit false

namespace PhysProof

-- A4: bare equality drift-lock (the un-defeatable form)
theorem awareness_A4_matches_capstone_probe :
    ((awareness_A4_error_budget.value : ℚ) : ℝ) / 100 = 0.03 := by
  norm_num [awareness_A4_error_budget]

-- A4: the capstone restated with the Measurement literal in the epsilon slot
theorem awareness_isAware_at_measured_budget_probe :
    Awareness.PhysicalAwareSystem.IsAware Awareness.physproofSystem
      (((awareness_A4_error_budget.value : ℚ) : ℝ) / 100) := by
  have h : ((awareness_A4_error_budget.value : ℚ) : ℝ) / 100 = 0.03 := by
    norm_num [awareness_A4_error_budget]
  rw [h]
  exact Awareness.physproof_isAware_unconditional

-- A3: the classifier's range is exactly the two buckets
theorem awareness_A3_range_probe :
    Set.range Awareness.classifyProofKindClassifier.classify =
      {Awareness.ProofKind.genuine, Awareness.ProofKind.unclassified} := by
  ext k
  constructor
  · rintro ⟨d, rfl⟩
    cases d with
    | nil => left; rfl
    | cons c cs => right; rfl
  · rintro (rfl | rfl)
    · exact ⟨[], rfl⟩
    · exact ⟨['a'], rfl⟩

-- A3: fibre count = 2, locked to the Measurement literal
theorem awareness_A3_matches_derived_probe :
    (Set.range Awareness.classifyProofKindClassifier.classify).ncard = 2 ∧
    ((awareness_A3_classifier_buckets.value : ℚ) : ℝ) = 2 := by
  constructor
  · rw [awareness_A3_range_probe]
    exact Set.ncard_pair (by decide)
  · norm_num [awareness_A3_classifier_buckets]

end PhysProof
