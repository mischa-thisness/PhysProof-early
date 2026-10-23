/- @dashboard
id: consistency
label: Consistency Predicate
phase: 10
difficulty: easy
blocks: bell_test, bekenstein_test, electron_gminus2_test, lamb_shift_test, muon_gminus2_test, superconductor_test, black_hole_test, cross_validation
blockedBy: measurement
desc: Predicate for proving measurement intervals fall within theoretical bounds
relevance: The consistentWith predicate is the central formal statement that a measurement agrees with a theory. It states that the measurement's uncertainty interval [v-u, v+u] is entirely contained in the theoretical bound. Combined with Icc decomposition, it reduces physics consistency proofs to two scalar inequalities closable by norm_num/linarith.
diffRationale: Direct application of Mathlib Set.Icc_subset_Icc_iff. Zero sorrys expected.
ref: Taylor, Introduction to Error Analysis (1997)
url: https://en.wikipedia.org/wiki/Uncertainty
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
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

/- NARRATIVE
This file defines the central predicate for experimental validation in PhysProof:
consistentWith, which states that a measurement's uncertainty interval [v-u, v+u] is
entirely contained in a theoretical bound. The key workhorse lemma
consistentWith_Icc_iff decomposes interval-bound consistency into two scalar
inequalities (lo <= v-u and v+u <= hi) closable by norm_num, reducing physics
consistency proofs to mechanical arithmetic. The file also defines interval disjointness
for detecting experimental tensions (e.g., the Hubble tension) and proves that disjoint
measurements admit no common value. These predicates form the foundation layer upon
which the experimental validation files in PhysProof build their theory-vs-experiment
comparisons.
-/

/- PLAIN
Picture a tape measure reading '2 cm, give or take 1', which really stakes out the band from 1 to 3, and a manufacturer's spec saying the part must fall between 0 and 5. This file's **consistentWith** predicate is the precise statement that your whole give-or-take band sits inside the allowed window (the green bar nested in the outer frame), and it shows that checking this needs only two comparisons of endpoints (the inward chevrons). A companion notion catches the opposite case, when two readings' bands don't overlap at all (the two bars with a gap below), so no single true value could satisfy both.
confidence: 89
breaks: the band-in-window image conveys interval containment but hides that the bounds are real-number sets and that the reduction to two inequalities is a Mathlib closed-interval lemma, not arithmetic intuition.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="14" width="64" height="16" rx="2.5" stroke="var(--text2)"/>
  <rect x="26" y="18" width="28" height="8" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="14,19 18,22 14,25" stroke="var(--green)" stroke-width="2"/>
  <polyline points="66,19 62,22 66,25" stroke="var(--green)" stroke-width="2"/>
  <rect x="8" y="54" width="24" height="9" rx="1.5" stroke="var(--amber)"/>
  <rect x="48" y="54" width="24" height="9" rx="1.5" stroke="var(--amber)"/>
  <polyline points="39,55 36,58.5 39,62" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="41,55 44,58.5 41,62" stroke="var(--amber)" stroke-width="2"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Taylor, "An Introduction to Error Analysis", University Science Books, 2nd ed. (1997)
  url: https://www.uscibooks.com/taylornb.htm
  "Standard treatment of measurement uncertainty, error propagation, and interval containment"

TEXTBOOK: Bevington & Robinson, "Data Reduction and Error Analysis for the Physical Sciences", McGraw-Hill, 3rd ed. (2003)
  url: https://www.mhprofessional.com/9780072472271-usa-data-reduction-and-error-analysis-for-the-physical-sciences
  "Interval-based consistency testing and chi-squared goodness of fit"
-/

import PhysProof.Validation.Measurement

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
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

/-! ### Interval disjointness -/

/-- Two measurements are disjoint if their uncertainty intervals do not overlap.

    ## Physics context
    If two measurements of the same observable are disjoint, they are mutually
    inconsistent — at least one experimental determination is wrong, or there
    is new physics (e.g., the Hubble tension). Formally, the intervals
    [v₁-u₁, v₁+u₁] and [v₂-u₂, v₂+u₂] have empty intersection.

    ## Mathematical content
    Since both intervals are Icc (closed), disjointness requires one interval's
    upper bound to be strictly less than the other's lower bound. -/
noncomputable def Measurement.disjointFrom (m₁ m₂ : Measurement) : Prop :=
  Disjoint m₁.interval m₂.interval

/-- Two measurements are disjoint if the upper bound of one is below the lower
    bound of the other. This is the workhorse: to show two measurements are
    inconsistent, prove `v₁ + u₁ < v₂ - u₂` (or vice versa).

    Reduces to a single rational inequality closable by `norm_num`. -/
theorem Measurement.disjointFrom_of_upper_lt_lower (m₁ m₂ : Measurement)
    (h : (m₁.value : ℝ) + m₁.uncertainty < (m₂.value : ℝ) - m₂.uncertainty) :
    m₁.disjointFrom m₂ := by
  rw [Measurement.disjointFrom, Set.disjoint_iff]
  intro x ⟨hx₁, hx₂⟩
  simp [Measurement.interval, Set.mem_Icc] at hx₁ hx₂
  linarith

/-- Symmetric variant: disjoint if the second measurement's upper bound is below
    the first's lower bound. -/
theorem Measurement.disjointFrom_of_upper_lt_lower' (m₁ m₂ : Measurement)
    (h : (m₂.value : ℝ) + m₂.uncertainty < (m₁.value : ℝ) - m₁.uncertainty) :
    m₁.disjointFrom m₂ := by
  rw [Measurement.disjointFrom, Set.disjoint_iff]
  intro x ⟨hx₁, hx₂⟩
  simp [Measurement.interval, Set.mem_Icc] at hx₁ hx₂
  linarith

/-- Disjoint measurements share no common value: no real number lies in both
    uncertainty intervals. This captures "no common model" — no single
    theoretical value can explain both measurements simultaneously. -/
theorem Measurement.no_common_value_of_disjoint (m₁ m₂ : Measurement)
    (hd : m₁.disjointFrom m₂) :
    ¬∃ x : ℝ, x ∈ m₁.interval ∧ x ∈ m₂.interval := by
  intro ⟨x, hx₁, hx₂⟩
  have := Set.disjoint_iff.mp hd (Set.mem_inter hx₁ hx₂)
  exact this

/-! ### Type checks -/

#check Measurement.consistentWith
#check Measurement.consistentWith_Icc_iff
#check Measurement.consistentWith_Icc
#check Measurement.consistentWith_mono
#check Measurement.disjointFrom
#check Measurement.disjointFrom_of_upper_lt_lower
#check Measurement.disjointFrom_of_upper_lt_lower'
#check Measurement.no_common_value_of_disjoint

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

/-! ### Derived interval propagation and disjointness links -/

/-- **Additive and subtractive interval propagation matches derived endpoints.**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    the combined measurements `m₁.addValues m₂` and `m₁.subValues m₂` are
    consistent with the derived Minkowski sum `[lo₁ + lo₂, hi₁ + hi₂]` and
    difference `[lo₁ - hi₂, hi₁ - lo₂]`. -/
theorem consistency_additive_propagation_matches_derived
    (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ)
    (h₁ : m₁.consistentWith (Set.Icc lo₁ hi₁))
    (h₂ : m₂.consistentWith (Set.Icc lo₂ hi₂)) :
    (m₁.addValues m₂).consistentWith (Set.Icc (lo₁ + lo₂) (hi₁ + hi₂)) ∧
    (m₁.subValues m₂).consistentWith (Set.Icc (lo₁ - hi₂) (hi₁ - lo₂)) := by
  rw [Measurement.consistentWith_Icc_iff] at h₁ h₂
  rw [Measurement.consistentWith_Icc_iff, Measurement.consistentWith_Icc_iff]
  simp only [Measurement.addValues, Measurement.subValues]
  push_cast
  exact ⟨⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩,
         ⟨by linarith [h₁.1, h₂.2], by linarith [h₁.2, h₂.1]⟩⟩

/-- **Disjoint gap certificate matches derived uncertainty sum.**
    Whenever the combined uncertainty `(m₁.uncertainty : ℝ) + m₂.uncertainty`
    is strictly smaller than the central-value separation `(m₂.value : ℝ) - m₁.value`,
    the intervals of `m₁` and `m₂` are disjoint (`m₁.disjointFrom m₂`) and admit
    no common value. -/
theorem consistency_disjoint_gap_matches_derived
    (m₁ m₂ : Measurement)
    (hgap : (m₁.uncertainty : ℝ) + m₂.uncertainty < (m₂.value : ℝ) - m₁.value) :
    m₁.disjointFrom m₂ ∧ ¬∃ x : ℝ, x ∈ m₁.interval ∧ x ∈ m₂.interval := by
  have hlt : (m₁.value : ℝ) + m₁.uncertainty < (m₂.value : ℝ) - m₂.uncertainty := by linarith
  have hdisj : m₁.disjointFrom m₂ := Measurement.disjointFrom_of_upper_lt_lower m₁ m₂ hlt
  exact ⟨hdisj, Measurement.no_common_value_of_disjoint m₁ m₂ hdisj⟩

/-- **Precision and combined test measurements match derived rational endpoints.**
    Links the exact rational endpoints `111/50 = 242/100 - 20/100` and
    `131/50 = 242/100 + 20/100` of `precisionMeasurement`, together with the
    derived sum `testMeasurement.addValues precisionMeasurement` (`221/50 ± 6/5`),
    to their `consistentWith` interval certificates. -/
theorem consistency_precision_enclosure_matches_derived :
    precisionMeasurement.value - precisionMeasurement.uncertainty = 111 / 50 ∧
    precisionMeasurement.value + precisionMeasurement.uncertainty = 131 / 50 ∧
    precisionMeasurement.consistentWith (Set.Icc (111 / 50 : ℝ) (131 / 50)) ∧
    (testMeasurement.addValues precisionMeasurement).consistentWith
      (Set.Icc (161 / 50 : ℝ) (281 / 50)) := by
  refine ⟨by simp [precisionMeasurement]; norm_num,
          by simp [precisionMeasurement]; norm_num, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [precisionMeasurement]; norm_num)
      (by simp [precisionMeasurement]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Positive-scale and subtractive interval propagation match derived rational endpoints.**
    Links the exact rational endpoints `111/100` and `131/100` of
    `Measurement.scaleValue (1/2) precisionMeasurement` (`121/100 ± 10/100`), together
    with `precisionMeasurement.subValues testMeasurement` (`21/50 ± 6/5`), to their
    `consistentWith` interval certificates. -/
theorem consistency_scale_and_sub_propagation_matches_derived :
    (Measurement.scaleValue (1 / 2) precisionMeasurement).value -
      (Measurement.scaleValue (1 / 2) precisionMeasurement).uncertainty = 111 / 100 ∧
    (Measurement.scaleValue (1 / 2) precisionMeasurement).value +
      (Measurement.scaleValue (1 / 2) precisionMeasurement).uncertainty = 131 / 100 ∧
    (Measurement.scaleValue (1 / 2) precisionMeasurement).consistentWith
      (Set.Icc (111 / 100 : ℝ) (131 / 100)) ∧
    (precisionMeasurement.subValues testMeasurement).consistentWith
      (Set.Icc (-39 / 50 : ℝ) (81 / 50)) := by
  refine ⟨by simp [Measurement.scaleValue, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, precisionMeasurement]; norm_num, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, precisionMeasurement]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.subValues, precisionMeasurement, testMeasurement]; norm_num)
      (by simp [Measurement.subValues, precisionMeasurement, testMeasurement]; norm_num)

/-- **Theoretical bound width lower bound and symmetric disjointness match derived uncertainty width.**
    For any measurement `m` consistent with `[lo, hi]`, the theoretical window width
    `hi - lo` is at least the derived interval width `2 * (m.uncertainty : ℝ)`;
    and when `(m₂.value : ℝ) + m₂.uncertainty < (m₁.value : ℝ) - m₁.uncertainty`,
    symmetric disjointness `m₁.disjointFrom m₂` holds and rules out any common value. -/
theorem consistency_window_width_and_symm_disjoint_matches_derived
    (m m₁ m₂ : Measurement) (lo hi : ℝ)
    (hcons : m.consistentWith (Set.Icc lo hi))
    (hsymm : (m₂.value : ℝ) + m₂.uncertainty < (m₁.value : ℝ) - m₁.uncertainty) :
    ((m.value : ℝ) + m.uncertainty) - ((m.value : ℝ) - m.uncertainty) = 2 * m.uncertainty ∧
    2 * (m.uncertainty : ℝ) ≤ hi - lo ∧
    m₁.disjointFrom m₂ ∧
    ¬∃ x : ℝ, x ∈ m₁.interval ∧ x ∈ m₂.interval := by
  rw [Measurement.consistentWith_Icc_iff] at hcons
  have hdisj : m₁.disjointFrom m₂ := Measurement.disjointFrom_of_upper_lt_lower' m₁ m₂ hsymm
  exact ⟨by ring, by linarith [hcons.1, hcons.2], hdisj,
         Measurement.no_common_value_of_disjoint m₁ m₂ hdisj⟩

/-- **Sign-reflection propagation and reflected-interval disjointness match derived endpoints.**
    For any measurement `m` consistent with `[lo, hi]`, the sign-reflected measurement
    `Measurement.scaleValue (-1) m` is consistent with `[-hi, -lo]`; concretely,
    `Measurement.scaleValue (-1) precisionMeasurement` has derived endpoints `-131/50`
    and `-111/50`, is consistent with `[-131/50, -111/50]`, and `Measurement.scaleValue (-1) testMeasurement`
    is disjoint from `precisionMeasurement`. -/
theorem consistency_reflection_and_neg_disjoint_matches_derived :
    (∀ (m : Measurement) (lo hi : ℝ),
      m.consistentWith (Set.Icc lo hi) →
      (Measurement.scaleValue (-1) m).consistentWith (Set.Icc (-hi) (-lo))) ∧
    (Measurement.scaleValue (-1) precisionMeasurement).value -
      (Measurement.scaleValue (-1) precisionMeasurement).uncertainty = -131 / 50 ∧
    (Measurement.scaleValue (-1) precisionMeasurement).value +
      (Measurement.scaleValue (-1) precisionMeasurement).uncertainty = -111 / 50 ∧
    (Measurement.scaleValue (-1) precisionMeasurement).consistentWith
      (Set.Icc (-131 / 50 : ℝ) (-111 / 50)) ∧
    (Measurement.scaleValue (-1) testMeasurement).disjointFrom precisionMeasurement := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · intro m lo hi h
    rw [Measurement.consistentWith_Icc_iff] at h ⊢
    simp only [Measurement.scaleValue]
    have habs : |(-1 : ℚ)| = 1 := by norm_num
    rw [habs]
    push_cast
    exact ⟨by linarith [h.2], by linarith [h.1]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.scaleValue, testMeasurement, precisionMeasurement]; norm_num)

/-- **Convex midpoint average propagation matches derived mean interval endpoints.**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    their arithmetic mean `Measurement.scaleValue (1/2) (m₁.addValues m₂)` is consistent
    with `[(lo₁ + lo₂) / 2, (hi₁ + hi₂) / 2]`; concretely, the mean of `testMeasurement`
    and `precisionMeasurement` (`221/100 ± 3/5`) has derived endpoints `161/100` and
    `281/100` and is consistent with `[161/100, 281/100]`. -/
theorem consistency_convex_average_enclosure_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      (Measurement.scaleValue (1 / 2) (m₁.addValues m₂)).consistentWith
        (Set.Icc ((lo₁ + lo₂) / 2) ((hi₁ + hi₂) / 2))) ∧
    (Measurement.scaleValue (1 / 2) (testMeasurement.addValues precisionMeasurement)).value =
      221 / 100 ∧
    (Measurement.scaleValue (1 / 2) (testMeasurement.addValues precisionMeasurement)).uncertainty =
      3 / 5 ∧
    (Measurement.scaleValue (1 / 2) (testMeasurement.addValues precisionMeasurement)).consistentWith
      (Set.Icc (161 / 100 : ℝ) (281 / 100)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs : |(1 / 2 : ℚ)| = 1 / 2 := by norm_num
    rw [habs]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Difference interval span and scaled difference disjointness match derived endpoints.**
    For `testMeasurement` (`2 ± 1`) and `precisionMeasurement` (`242/100 ± 20/100`),
    their difference `testMeasurement.subValues precisionMeasurement` (`-21/50 ± 6/5`)
    has derived endpoints `-81/50` and `39/50` (width `12/5`), is consistent with
    `[-81/50, 39/50]`, and is disjoint from `Measurement.scaleValue (-1) precisionMeasurement`
    (`[-131/50, -111/50]`). -/
theorem consistency_w16_difference_disjoint_and_interval_span_matches_derived :
    (testMeasurement.subValues precisionMeasurement).value -
      (testMeasurement.subValues precisionMeasurement).uncertainty = -81 / 50 ∧
    (testMeasurement.subValues precisionMeasurement).value +
      (testMeasurement.subValues precisionMeasurement).uncertainty = 39 / 50 ∧
    2 * (testMeasurement.subValues precisionMeasurement).uncertainty = 12 / 5 ∧
    (testMeasurement.subValues precisionMeasurement).consistentWith
      (Set.Icc (-81 / 50 : ℝ) (39 / 50)) ∧
    (Measurement.scaleValue (-1) precisionMeasurement).disjointFrom
      (testMeasurement.subValues precisionMeasurement) := by
  refine ⟨by simp [Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.subValues, Measurement.scaleValue, testMeasurement, precisionMeasurement]; norm_num)

/-- **Asymmetric `(1/4, 3/4)` convex combination propagation matches derived blend endpoints.**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    the precision-weighted blend `(Measurement.scaleValue (1/4) m₁).addValues (Measurement.scaleValue (3/4) m₂)`
    is consistent with `[(lo₁ + 3 * lo₂) / 4, (hi₁ + 3 * hi₂) / 4]`; concretely, on
    `testMeasurement` and `precisionMeasurement` the blend has derived value `463/200`,
    uncertainty `2/5`, and is consistent with `[383/200, 543/200]`. -/
theorem consistency_w16_three_quarter_weighted_blend_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      ((Measurement.scaleValue (1 / 4) m₁).addValues
        (Measurement.scaleValue (3 / 4) m₂)).consistentWith
        (Set.Icc ((lo₁ + 3 * lo₂) / 4) ((hi₁ + 3 * hi₂) / 4))) ∧
    ((Measurement.scaleValue (1 / 4) testMeasurement).addValues
      (Measurement.scaleValue (3 / 4) precisionMeasurement)).value = 463 / 200 ∧
    ((Measurement.scaleValue (1 / 4) testMeasurement).addValues
      (Measurement.scaleValue (3 / 4) precisionMeasurement)).uncertainty = 2 / 5 ∧
    ((Measurement.scaleValue (1 / 4) testMeasurement).addValues
      (Measurement.scaleValue (3 / 4) precisionMeasurement)).consistentWith
      (Set.Icc (383 / 200 : ℝ) (543 / 200)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs1 : |(1 / 4 : ℚ)| = 1 / 4 := by norm_num
    have habs3 : |(3 / 4 : ℚ)| = 3 / 4 := by norm_num
    rw [habs1, habs3]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Asymmetric `(2/3, 1/3)` convex combination propagation matches derived blend endpoints.**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    the `(2/3, 1/3)` blend `(Measurement.scaleValue (2/3) m₁).addValues (Measurement.scaleValue (1/3) m₂)`
    is consistent with `[(2 * lo₁ + lo₂) / 3, (2 * hi₁ + hi₂) / 3]`; concretely, on
    `testMeasurement` and `precisionMeasurement` the blend has derived value `107/50`,
    uncertainty `11/15`, and is consistent with `[211/150, 431/150]`. -/
theorem consistency_w20_two_thirds_weighted_blend_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      ((Measurement.scaleValue (2 / 3) m₁).addValues
        (Measurement.scaleValue (1 / 3) m₂)).consistentWith
        (Set.Icc ((2 * lo₁ + lo₂) / 3) ((2 * hi₁ + hi₂) / 3))) ∧
    ((Measurement.scaleValue (2 / 3) testMeasurement).addValues
      (Measurement.scaleValue (1 / 3) precisionMeasurement)).value = 107 / 50 ∧
    ((Measurement.scaleValue (2 / 3) testMeasurement).addValues
      (Measurement.scaleValue (1 / 3) precisionMeasurement)).uncertainty = 11 / 15 ∧
    ((Measurement.scaleValue (2 / 3) testMeasurement).addValues
      (Measurement.scaleValue (1 / 3) precisionMeasurement)).consistentWith
      (Set.Icc (211 / 150 : ℝ) (431 / 150)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs2 : |(2 / 3 : ℚ)| = 2 / 3 := by norm_num
    have habs1 : |(1 / 3 : ℚ)| = 1 / 3 := by norm_num
    rw [habs2, habs1]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Linear combination `(2 * testMeasurement - 3 * precisionMeasurement)` interval and disjointness.**
    Evaluating `(Measurement.scaleValue 2 testMeasurement).subValues (Measurement.scaleValue 3 precisionMeasurement)`
    yields derived value `-163/50`, uncertainty `13/5`, and exact 1σ interval `[-293/50, -33/50]`,
    which is strictly disjoint from `precisionMeasurement` (`[111/50, 131/50]`). -/
theorem consistency_w20_double_minus_triple_disjoint_matches_derived :
    ((Measurement.scaleValue 2 testMeasurement).subValues
      (Measurement.scaleValue 3 precisionMeasurement)).value = -163 / 50 ∧
    ((Measurement.scaleValue 2 testMeasurement).subValues
      (Measurement.scaleValue 3 precisionMeasurement)).uncertainty = 13 / 5 ∧
    ((Measurement.scaleValue 2 testMeasurement).subValues
      (Measurement.scaleValue 3 precisionMeasurement)).consistentWith
      (Set.Icc (-293 / 50 : ℝ) (-33 / 50)) ∧
    ((Measurement.scaleValue 2 testMeasurement).subValues
      (Measurement.scaleValue 3 precisionMeasurement)).disjointFrom precisionMeasurement := by
  refine ⟨by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Convex `(3/5, 2/5)` weighted average interval enclosure and witness (`271/125 ± 17/25`).**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    their `(3/5, 2/5)` combination `(Measurement.scaleValue (3/5) m₁).addValues (Measurement.scaleValue (2/5) m₂)`
    is consistent with `[(3/5)*lo₁ + (2/5)*lo₂, (3/5)*hi₁ + (2/5)*hi₂]`, and on
    `(testMeasurement, precisionMeasurement)` evaluates to `271/125 ± 17/25` inside `[186/125, 356/125]`. -/
theorem consistency_w24_three_fifths_weighted_blend_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      ((Measurement.scaleValue (3 / 5) m₁).addValues (Measurement.scaleValue (2 / 5) m₂)).consistentWith
        (Set.Icc ((3 / 5 : ℝ) * lo₁ + (2 / 5 : ℝ) * lo₂) ((3 / 5 : ℝ) * hi₁ + (2 / 5 : ℝ) * hi₂))) ∧
    ((Measurement.scaleValue (3 / 5) testMeasurement).addValues
      (Measurement.scaleValue (2 / 5) precisionMeasurement)).value = 271 / 125 ∧
    ((Measurement.scaleValue (3 / 5) testMeasurement).addValues
      (Measurement.scaleValue (2 / 5) precisionMeasurement)).uncertainty = 17 / 25 ∧
    ((Measurement.scaleValue (3 / 5) testMeasurement).addValues
      (Measurement.scaleValue (2 / 5) precisionMeasurement)).consistentWith
      (Set.Icc (186 / 125 : ℝ) (356 / 125)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs3 : |(3 / 5 : ℚ)| = 3 / 5 := by norm_num
    have habs2 : |(2 / 5 : ℚ)| = 2 / 5 := by norm_num
    rw [habs3, habs2]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Linear combination `(3 * testMeasurement - 4 * precisionMeasurement)` interval and disjointness.**
    Evaluating `(Measurement.scaleValue 3 testMeasurement).subValues (Measurement.scaleValue 4 precisionMeasurement)`
    yields derived value `-92/25`, uncertainty `19/5`, and exact 1σ interval `[-187/25, 3/25]`,
    which is strictly disjoint from `precisionMeasurement` (`[111/50, 131/50]`). -/
theorem consistency_w24_triple_minus_quadruple_disjoint_matches_derived :
    ((Measurement.scaleValue 3 testMeasurement).subValues
      (Measurement.scaleValue 4 precisionMeasurement)).value = -92 / 25 ∧
    ((Measurement.scaleValue 3 testMeasurement).subValues
      (Measurement.scaleValue 4 precisionMeasurement)).uncertainty = 19 / 5 ∧
    ((Measurement.scaleValue 3 testMeasurement).subValues
      (Measurement.scaleValue 4 precisionMeasurement)).consistentWith
      (Set.Icc (-187 / 25 : ℝ) (3 / 25)) ∧
    ((Measurement.scaleValue 3 testMeasurement).subValues
      (Measurement.scaleValue 4 precisionMeasurement)).disjointFrom precisionMeasurement := by
  refine ⟨by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Convex `(4/5, 1/5)` weighted average interval enclosure and witness (`521/250 ± 21/25`).**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    their `(4/5, 1/5)` combination `(Measurement.scaleValue (4/5) m₁).addValues (Measurement.scaleValue (1/5) m₂)`
    is consistent with `[(4/5)*lo₁ + (1/5)*lo₂, (4/5)*hi₁ + (1/5)*hi₂]`, and on
    `(testMeasurement, precisionMeasurement)` evaluates to `521/250 ± 21/25` inside `[311/250, 731/250]`. -/
theorem consistency_w28_four_fifths_weighted_blend_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      ((Measurement.scaleValue (4 / 5) m₁).addValues (Measurement.scaleValue (1 / 5) m₂)).consistentWith
        (Set.Icc ((4 / 5 : ℝ) * lo₁ + (1 / 5 : ℝ) * lo₂) ((4 / 5 : ℝ) * hi₁ + (1 / 5 : ℝ) * hi₂))) ∧
    ((Measurement.scaleValue (4 / 5) testMeasurement).addValues
      (Measurement.scaleValue (1 / 5) precisionMeasurement)).value = 521 / 250 ∧
    ((Measurement.scaleValue (4 / 5) testMeasurement).addValues
      (Measurement.scaleValue (1 / 5) precisionMeasurement)).uncertainty = 21 / 25 ∧
    ((Measurement.scaleValue (4 / 5) testMeasurement).addValues
      (Measurement.scaleValue (1 / 5) precisionMeasurement)).consistentWith
      (Set.Icc (311 / 250 : ℝ) (731 / 250)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs4 : |(4 / 5 : ℚ)| = 4 / 5 := by norm_num
    have habs1 : |(1 / 5 : ℚ)| = 1 / 5 := by norm_num
    rw [habs4, habs1]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Linear combination `(4 * testMeasurement - 5 * precisionMeasurement)` interval and disjointness.**
    Evaluating `(Measurement.scaleValue 4 testMeasurement).subValues (Measurement.scaleValue 5 precisionMeasurement)`
    yields derived value `-41/10`, uncertainty `5`, and exact 1σ interval `[-91/10, 9/10]`,
    which is strictly disjoint from `precisionMeasurement` (`[111/50, 131/50]`). -/
theorem consistency_w28_quadruple_minus_quintuple_disjoint_matches_derived :
    ((Measurement.scaleValue 4 testMeasurement).subValues
      (Measurement.scaleValue 5 precisionMeasurement)).value = -41 / 10 ∧
    ((Measurement.scaleValue 4 testMeasurement).subValues
      (Measurement.scaleValue 5 precisionMeasurement)).uncertainty = 5 ∧
    ((Measurement.scaleValue 4 testMeasurement).subValues
      (Measurement.scaleValue 5 precisionMeasurement)).consistentWith
      (Set.Icc (-91 / 10 : ℝ) (9 / 10)) ∧
    ((Measurement.scaleValue 4 testMeasurement).subValues
      (Measurement.scaleValue 5 precisionMeasurement)).disjointFrom precisionMeasurement := by
  refine ⟨by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Convex `(5/6, 1/6)` weighted average interval enclosure and witness (`207/100 ± 13/15`).**
    For any measurements `m₁, m₂` consistent with `[lo₁, hi₁]` and `[lo₂, hi₂]`,
    their `(5/6, 1/6)` combination `(Measurement.scaleValue (5/6) m₁).addValues (Measurement.scaleValue (1/6) m₂)`
    is consistent with `[(5/6)*lo₁ + (1/6)*lo₂, (5/6)*hi₁ + (1/6)*hi₂]`, and on
    `(testMeasurement, precisionMeasurement)` evaluates to `207/100 ± 13/15` inside `[361/300, 881/300]`. -/
theorem consistency_w32_five_sixths_blend_matches_derived :
    (∀ (m₁ m₂ : Measurement) (lo₁ hi₁ lo₂ hi₂ : ℝ),
      m₁.consistentWith (Set.Icc lo₁ hi₁) →
      m₂.consistentWith (Set.Icc lo₂ hi₂) →
      ((Measurement.scaleValue (5 / 6) m₁).addValues (Measurement.scaleValue (1 / 6) m₂)).consistentWith
        (Set.Icc ((5 / 6 : ℝ) * lo₁ + (1 / 6 : ℝ) * lo₂) ((5 / 6 : ℝ) * hi₁ + (1 / 6 : ℝ) * hi₂))) ∧
    ((Measurement.scaleValue (5 / 6) testMeasurement).addValues
      (Measurement.scaleValue (1 / 6) precisionMeasurement)).value = 207 / 100 ∧
    ((Measurement.scaleValue (5 / 6) testMeasurement).addValues
      (Measurement.scaleValue (1 / 6) precisionMeasurement)).uncertainty = 13 / 15 ∧
    ((Measurement.scaleValue (5 / 6) testMeasurement).addValues
      (Measurement.scaleValue (1 / 6) precisionMeasurement)).consistentWith
      (Set.Icc (361 / 300 : ℝ) (881 / 300)) := by
  refine ⟨?_,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_⟩
  · intro m₁ m₂ lo₁ hi₁ lo₂ hi₂ h₁ h₂
    rw [Measurement.consistentWith_Icc_iff] at h₁ h₂ ⊢
    simp only [Measurement.scaleValue, Measurement.addValues]
    have habs5 : |(5 / 6 : ℚ)| = 5 / 6 := by norm_num
    have habs1 : |(1 / 6 : ℚ)| = 1 / 6 := by norm_num
    rw [habs5, habs1]
    push_cast
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.addValues, testMeasurement, precisionMeasurement]; norm_num)

/-- **Linear combination `(5 * testMeasurement - 6 * precisionMeasurement)` interval and disjointness.**
    Evaluating `(Measurement.scaleValue 5 testMeasurement).subValues (Measurement.scaleValue 6 precisionMeasurement)`
    yields derived value `-113/25`, uncertainty `31/5`, and exact 1σ interval `[-268/25, 42/25]`,
    which is strictly disjoint from `precisionMeasurement` (`[111/50, 131/50]`). -/
theorem consistency_w32_quintuple_minus_sextuple_matches_derived :
    ((Measurement.scaleValue 5 testMeasurement).subValues
      (Measurement.scaleValue 6 precisionMeasurement)).value = -113 / 25 ∧
    ((Measurement.scaleValue 5 testMeasurement).subValues
      (Measurement.scaleValue 6 precisionMeasurement)).uncertainty = 31 / 5 ∧
    ((Measurement.scaleValue 5 testMeasurement).subValues
      (Measurement.scaleValue 6 precisionMeasurement)).consistentWith
      (Set.Icc (-268 / 25 : ℝ) (42 / 25)) ∧
    ((Measurement.scaleValue 5 testMeasurement).subValues
      (Measurement.scaleValue 6 precisionMeasurement)).disjointFrom precisionMeasurement := by
  refine ⟨by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)
  · exact Measurement.disjointFrom_of_upper_lt_lower _ _
      (by simp [Measurement.scaleValue, Measurement.subValues, testMeasurement, precisionMeasurement]; norm_num)

#check @consistency_additive_propagation_matches_derived
#check @consistency_disjoint_gap_matches_derived
#check @consistency_precision_enclosure_matches_derived
#check @consistency_scale_and_sub_propagation_matches_derived
#check @consistency_window_width_and_symm_disjoint_matches_derived
#check @consistency_reflection_and_neg_disjoint_matches_derived
#check @consistency_convex_average_enclosure_matches_derived
#check @consistency_w16_difference_disjoint_and_interval_span_matches_derived
#check @consistency_w16_three_quarter_weighted_blend_matches_derived
#check @consistency_w20_two_thirds_weighted_blend_matches_derived
#check @consistency_w20_double_minus_triple_disjoint_matches_derived
#check @consistency_w24_three_fifths_weighted_blend_matches_derived
#check @consistency_w24_triple_minus_quadruple_disjoint_matches_derived
#check @consistency_w28_four_fifths_weighted_blend_matches_derived
#check @consistency_w28_quadruple_minus_quintuple_disjoint_matches_derived
#check @consistency_w32_five_sixths_blend_matches_derived
#check @consistency_w32_quintuple_minus_sextuple_matches_derived

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError
      "assert_pure_kernel failed: '{name}' depends on non-standard axiom(s) \
       {extra} (only propext, Classical.choice, Quot.sound are allowed)."

assert_pure_kernel consistency_additive_propagation_matches_derived
assert_pure_kernel consistency_disjoint_gap_matches_derived
assert_pure_kernel consistency_precision_enclosure_matches_derived
assert_pure_kernel consistency_scale_and_sub_propagation_matches_derived
assert_pure_kernel consistency_window_width_and_symm_disjoint_matches_derived
assert_pure_kernel consistency_reflection_and_neg_disjoint_matches_derived
assert_pure_kernel consistency_convex_average_enclosure_matches_derived
assert_pure_kernel consistency_w16_difference_disjoint_and_interval_span_matches_derived
assert_pure_kernel consistency_w16_three_quarter_weighted_blend_matches_derived
assert_pure_kernel consistency_w20_two_thirds_weighted_blend_matches_derived
assert_pure_kernel consistency_w20_double_minus_triple_disjoint_matches_derived
assert_pure_kernel consistency_w24_three_fifths_weighted_blend_matches_derived
assert_pure_kernel consistency_w24_triple_minus_quadruple_disjoint_matches_derived
assert_pure_kernel consistency_w28_four_fifths_weighted_blend_matches_derived
assert_pure_kernel consistency_w28_quadruple_minus_quintuple_disjoint_matches_derived
assert_pure_kernel consistency_w32_five_sixths_blend_matches_derived
assert_pure_kernel consistency_w32_quintuple_minus_sextuple_matches_derived

end PhysProof
