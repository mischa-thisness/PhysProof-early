/- @dashboard
id: consistency
label: Consistency Predicate
phase: 10
difficulty: easy
blocks: bell_test, bekenstein_test
blockedBy: measurement
desc: Predicate for proving measurement intervals fall within theoretical bounds
relevance: The consistentWith predicate is the central formal statement that a measurement agrees with a theory. It states that the measurement's uncertainty interval [v-u, v+u] is entirely contained in the theoretical bound. Combined with Icc decomposition, it reduces physics consistency proofs to two scalar inequalities closable by norm_num/linarith.
diffRationale: Direct application of Mathlib Set.Icc_subset_Icc_iff. Zero sorrys expected.
ref: Taylor, Introduction to Error Analysis (1997)
url: https://en.wikipedia.org/wiki/Uncertainty
integrity: 100
findings: 0
contagion: 0
---
Consistency Predicate for Measurement Validation

This file defines the `consistentWith` predicate for stating that a measurement's
uncertainty interval is entirely contained within a theoretical bound.

Main definitions

- `Measurement.consistentWith`       : predicate stating m.interval ⊆ bound
- `Measurement.consistentWith_Icc_iff` : decomposes Icc-bound consistency into two scalar inequalities
- `Measurement.consistentWith_Icc`   : direct construction from two scalar inequalities

Physics context

If theory T predicts that observable X lies in bound B, and we measure
X = v +- u, then the measurement is consistent with T iff [v-u, v+u] ⊆ B.
This is the formal statement of "experiment agrees with theory."

The key workhorse is `consistentWith_Icc_iff`: for interval bounds [lo, hi],
consistency reduces to just proving `lo <= v-u` and `v+u <= hi` -- two scalar
comparisons typically closed by `push_cast; norm_num` or `linarith`.

Design decisions

- D-06: consistentWith is `m.interval ⊆ bound` (not an alternative formulation)
- Uses `Set.Icc_subset_Icc_iff` from Mathlib (not hand-rolled)
-/

import PhysProof.Validation.Measurement

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-! ### The consistency predicate -/

/-- A measurement is consistent with a theoretical bound if the measurement's
    uncertainty interval is entirely contained in the bound.

    ## Physics context
    If theory T predicts that observable X lies in bound B, and we measure
    X = v +- u, then the measurement is consistent with T iff [v-u, v+u] ⊆ B.
    This is the formal statement of "experiment agrees with theory."

    ## Mathematical content
    Since `m.interval = Set.Icc (v - u) (v + u)`, this reduces to checking
    that every real number in `[v-u, v+u]` is also in `bound`. For Icc bounds,
    `consistentWith_Icc_iff` decomposes this into just two scalar inequalities. -/
noncomputable def Measurement.consistentWith (m : Measurement) (bound : Set ℝ) : Prop :=
  m.interval ⊆ bound

/-- For interval bounds, consistency decomposes into two scalar inequalities.

    This is the workhorse lemma: to prove a measurement is consistent with
    [lo, hi], just prove `lo <= v-u` and `v+u <= hi`. Both are typically
    closable by `norm_num` (for rational comparisons) or the squaring trick
    (for sqrt bounds).

    ## Mathematical content
    Uses `Set.Icc_subset_Icc_iff` from Mathlib with the well-formedness
    hypothesis `v - u <= v + u` (which follows from non-negative uncertainty).

    ## Usage
    ```
    rw [Measurement.consistentWith_Icc_iff]
    constructor
    · push_cast; norm_num  -- or linarith
    · push_cast; norm_num  -- or linarith
    ``` -/
theorem Measurement.consistentWith_Icc_iff (m : Measurement) (lo hi : ℝ) :
    m.consistentWith (Set.Icc lo hi) ↔
    lo ≤ (m.value : ℝ) - m.uncertainty ∧ (m.value : ℝ) + m.uncertainty ≤ hi :=
  Set.Icc_subset_Icc_iff m.interval_nonempty

/-- Direct construction of consistency from two scalar inequalities.

    When you already have the two bounds as hypotheses, use this lemma
    directly instead of rewriting through the iff. -/
theorem Measurement.consistentWith_Icc (m : Measurement) (lo hi : ℝ)
    (hlo : lo ≤ (m.value : ℝ) - m.uncertainty)
    (hhi : (m.value : ℝ) + m.uncertainty ≤ hi) :
    m.consistentWith (Set.Icc lo hi) :=
  Set.Icc_subset_Icc hlo hhi

/-- Consistency is monotone in the bound: if a measurement is consistent with
    a bound B1, and B1 ⊆ B2, then it is consistent with B2. -/
theorem Measurement.consistentWith_mono {m : Measurement} {B1 B2 : Set ℝ}
    (h : m.consistentWith B1) (hsub : B1 ⊆ B2) :
    m.consistentWith B2 :=
  Set.Subset.trans h hsub

/-! ### Type checks -/

#check Measurement.consistentWith
#check Measurement.consistentWith_Icc_iff
#check Measurement.consistentWith_Icc
#check Measurement.consistentWith_mono

/-! ### Examples -/

/-- A test measurement: value 2, uncertainty 1, interval [1, 3]. -/
private def testMeasurement : Measurement where
  experimentName := "test"
  source := "test"
  doi := ""
  year := 2024
  value := 2
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Example: testMeasurement (value 2, uncertainty 1) is consistent with [0, 5].
    The interval [1, 3] ⊆ [0, 5] because 0 <= 1 and 3 <= 5. -/
example : testMeasurement.consistentWith (Set.Icc 0 5) := by
  rw [Measurement.consistentWith_Icc_iff]
  simp [testMeasurement]
  norm_num

/-- Example using the direct construction lemma. -/
example : testMeasurement.consistentWith (Set.Icc (-1) 4) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [testMeasurement])
    (by simp [testMeasurement]; norm_num)

/-- A tighter example: value 242/100, uncertainty 20/100, consistent with [0, 5].
    The interval [2.22, 2.62] ⊆ [0, 5]. -/
private def precisionMeasurement : Measurement where
  experimentName := "precision test"
  source := "test"
  doi := ""
  year := 2024
  value := 242 / 100
  uncertainty := 20 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

example : precisionMeasurement.consistentWith (Set.Icc 0 5) := by
  rw [Measurement.consistentWith_Icc_iff]
  simp [precisionMeasurement]
  norm_num

end PhysProof
