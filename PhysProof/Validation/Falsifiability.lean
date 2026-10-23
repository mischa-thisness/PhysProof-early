/- @dashboard
id: falsifiability
label: Falsifiability Pattern
phase: 10
difficulty: easy
blocks: bell_test, bekenstein_test, electron_gminus2_test, lamb_shift_test, muon_gminus2_test, superconductor_test, black_hole_test
blockedBy: consistency
desc: Named contrapositive pattern -- if measurement violates bound, theory is falsified
relevance: Popper's falsifiability criterion formalized in Lean. If a theory T implies measurement m is consistent with bound B, and we observe that m is NOT consistent with B, then T is false. This is just modus tollens (mt) with a physics-meaningful name, making formal falsification discoverable by non-Lean readers.
diffRationale: Direct application of mt (modus tollens) from Lean core. Zero sorrys expected.
ref: Popper, The Logic of Scientific Discovery (1959)
url: https://en.wikipedia.org/wiki/Falsifiability
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
---
Falsifiability Pattern for Measurement Validation

This file defines the `falsifies` theorem, a named wrapper around modus tollens
(`mt`) that gives a physics-meaningful name to the contrapositive: if a theory
predicts consistency with a bound, and the measurement violates the bound,
then the theory is false.

Main definitions

- `Measurement.falsifies`   : named modus tollens for physics falsification
- `Measurement.falsifies'`  : convenience variant using interval directly

Physics context

Popper's falsifiability criterion: a theory is scientific iff it makes
predictions that could be shown wrong by experiment. This theorem IS
that criterion, formalized in Lean. Given a theory T that predicts
m.consistentWith bound, if we observe not (m.consistentWith bound),
we conclude not T.

Design decisions

- D-07: falsifies is a named wrapper around mt (not a manual proof)
- D-09: Phase 1 stays independent from BellTheorem.lean
-/

/- NARRATIVE
This file formalizes Popper's falsifiability criterion as a one-line theorem: modus
tollens (mt) with a physics-meaningful name. If a theory T predicts that measurement m
is consistent with bound B, and we observe that m is NOT consistent with B, then T is
false. Despite its simplicity, this named wrapper is the workhorse of all experimental
falsification chains in PhysProof -- it is invoked in BellTest (falsifying local hidden
variables), BekensteinTest (falsifying super-saturation), LambShiftTest (falsifying
Dirac degeneracy), and 15+ other validation files. The file includes a toy example
demonstrating the full falsification pipeline: construct a measurement, prove it
violates a bound, conclude the theory is false.
-/

/- PLAIN
This file is the **falsifies** rule: a label stuck on the everyday move "you promised the package would fit in the mailbox, it doesn't fit, so your promise was wrong." If a theory swears a measurement will land inside an allowed range (the band drawn on the left) and the measured value with its error bar falls outside it (the reading on the right), the upward inference fires and the theory is stamped false. A worked toy example (a reading of 3, error band 2.9-to-3.1, that can't fit inside the allowed band 0-to-2) walks the whole refutation through start to finish.
confidence: 85
breaks: The mailbox/package picture nails the contrapositive but glosses that 'fits' means interval containment with a measurement error band, and that the engine is general modus tollens, not this one toy refutation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="46" x2="62" y2="46" stroke="var(--text2)"/>
  <rect x="12" y="40" width="22" height="12" rx="2" stroke="var(--text2)"/>
  <line x1="48" y1="46" x2="56" y2="46" stroke="var(--amber)"/>
  <line x1="48" y1="42" x2="48" y2="50" stroke="var(--amber)"/>
  <line x1="56" y1="42" x2="56" y2="50" stroke="var(--amber)"/>
  <circle cx="52" cy="46" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="52" y1="40" x2="52" y2="28" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="48,31 52,27 56,31" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="52" cy="18" r="7" stroke="var(--red)"/>
  <line x1="47.5" y1="13.5" x2="56.5" y2="22.5" stroke="var(--red)"/>
  <line x1="56.5" y1="13.5" x2="47.5" y2="22.5" stroke="var(--red)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Popper, "The Logic of Scientific Discovery", Routledge (1959)
  url: https://doi.org/10.4324/9780203994627
  doi: 10.4324/9780203994627
  cited_by: 25000
  "Falsifiability as the demarcation criterion for science: theories must make refutable predictions"

TEXTBOOK: Lakatos, "The Methodology of Scientific Research Programmes", Cambridge University Press (1978)
  url: https://doi.org/10.1017/CBO9780511621123
  doi: 10.1017/CBO9780511621123
  cited_by: 8500
  "Refinement of Popper: progressive vs degenerative research programmes"
-/

import PhysProof.Validation.Consistency

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ### The falsification pattern -/

/-- Falsification by measurement: if theory T implies the measurement is
    consistent with bound B, but the measurement is NOT consistent with B,
    then T is false.

    This is modus tollens (mt) with a physics-meaningful name.

    ## Physics context
    Popper's falsifiability criterion: a theory is scientific iff it makes
    predictions that could be shown wrong by experiment. This theorem IS
    that criterion, formalized in Lean.

    ## Usage
    Given:
    - hTheory : T -> m.consistentWith bound  (the prediction)
    - hViolation : not (m.consistentWith bound)  (the experimental refutation)
    Conclude: not T

    ## Example
    If QM predicts S in [0, 2*sqrt(2)] and we measure S = 3.0 +- 0.01,
    then [2.99, 3.01] is NOT a subset of [0, 2*sqrt(2)],
    so QM would be falsified. (It isn't, because real experiments give
    S < 2*sqrt(2).) -/
theorem Measurement.falsifies {m : Measurement} {T : Prop} {bound : Set ℝ}
    (hTheory : T → m.consistentWith bound)
    (hViolation : ¬ (m.consistentWith bound)) : ¬ T :=
  mt hTheory hViolation

/-- Convenience variant of falsifies using interval directly.

    Sometimes the hypothesis is stated in terms of `m.interval ⊆ bound`
    rather than `m.consistentWith bound`. This variant accepts that form. -/
theorem Measurement.falsifies' {m : Measurement} {T : Prop} {bound : Set ℝ}
    (hTheory : T → m.interval ⊆ bound)
    (hViolation : ¬ (m.interval ⊆ bound)) : ¬ T :=
  mt hTheory hViolation

/-! ### Type checks -/

#check @Measurement.falsifies
#check @Measurement.falsifies'

/-! ### Toy falsification example -/

/-- A toy measurement: value 3, uncertainty 1/10, interval [2.9, 3.1]. -/
private def toyMeasurement : Measurement where
  experimentName := "toy"
  source := "toy example"
  doi := ""
  year := 2024
  value := 3
  uncertainty := 1 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The toy measurement violates the bound [0, 2].

    Proof strategy: assume [2.9, 3.1] ⊆ [0, 2]. By Icc decomposition,
    this means 3 + 1/10 <= 2, i.e., 3.1 <= 2. Contradiction. -/
private theorem toy_violates :
    ¬ (toyMeasurement.consistentWith (Set.Icc (0 : ℝ) 2)) := by
  rw [Measurement.consistentWith_Icc_iff]
  push_neg
  intro _
  simp [toyMeasurement]
  norm_num

/-- End-to-end falsification: any theory predicting toyMeasurement is consistent
    with [0, 2] is false. -/
example (T : Prop)
    (hTheory : T → toyMeasurement.consistentWith (Set.Icc (0 : ℝ) 2)) :
    ¬ T :=
  Measurement.falsifies hTheory toy_violates

/-- Alternative: falsification stated as an explicit negation.

    If all points in the measurement interval satisfy x <= 2,
    that's inconsistent with the interval [2.9, 3.1] (since 3.0 > 2). -/
example : ¬ (∀ x : ℝ, x ∈ toyMeasurement.interval → x ≤ 2) := by
  push_neg
  exact ⟨3, toyMeasurement.value_mem_interval, by norm_num⟩

/-! ### Derived overflow criteria and modus tollens falsification links -/

/-- **Upper-bound overflow matches derived modus tollens falsification.**
    When a theoretical upper bound `hi` lies strictly below the derived lower
    endpoint `(m.value : ℝ) - m.uncertainty` of measurement `m`, the interval
    consistency claim `m.consistentWith (Set.Icc lo hi)` is refuted and any
    theory `T` entailing that bound is falsified (`¬ T`). -/
theorem falsifiability_upper_overflow_matches_derived
    (m : Measurement) (lo hi : ℝ)
    (hover : hi < (m.value : ℝ) - m.uncertainty) :
    ¬ m.consistentWith (Set.Icc lo hi) ∧
    ∀ (T : Prop), (T → m.consistentWith (Set.Icc lo hi)) → ¬ T := by
  have hviol : ¬ m.consistentWith (Set.Icc lo hi) := by
    rw [Measurement.consistentWith_Icc_iff]
    push_neg
    intro _
    have hunc : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
    linarith
  exact ⟨hviol, fun _ hT => Measurement.falsifies hT hviol⟩

/-- **Lower-bound underflow matches derived modus tollens falsification.**
    When the derived upper endpoint `(m.value : ℝ) + m.uncertainty` of `m` lies
    strictly below a theoretical lower bound `lo`, `m.consistentWith (Set.Icc lo hi)`
    is refuted and any theory `T` entailing that bound is falsified (`¬ T`). -/
theorem falsifiability_lower_underflow_matches_derived
    (m : Measurement) (lo hi : ℝ)
    (hunder : (m.value : ℝ) + m.uncertainty < lo) :
    ¬ m.consistentWith (Set.Icc lo hi) ∧
    ∀ (T : Prop), (T → m.consistentWith (Set.Icc lo hi)) → ¬ T := by
  have hviol : ¬ m.consistentWith (Set.Icc lo hi) := by
    rw [Measurement.consistentWith_Icc_iff]
    push_neg
    intro hlo
    have hunc : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
    linarith
  exact ⟨hviol, fun _ hT => Measurement.falsifies hT hviol⟩

/-- **Toy measurement falsification matches derived rational margin.**
    Connects the exact derived interval endpoints `29/10 = 3 - 1/10` and
    `31/10 = 3 + 1/10` of `toyMeasurement` to the overflow margin above the
    upper bound `2` and the resulting falsification certificate `toy_violates`. -/
theorem falsifiability_toy_margin_matches_derived :
    toyMeasurement.value - toyMeasurement.uncertainty = 29 / 10 ∧
    toyMeasurement.value + toyMeasurement.uncertainty = 31 / 10 ∧
    (2 : ℝ) < (toyMeasurement.value : ℝ) - toyMeasurement.uncertainty ∧
    ¬ toyMeasurement.consistentWith (Set.Icc (0 : ℝ) 2) :=
  ⟨by simp [toyMeasurement]; norm_num,
   by simp [toyMeasurement]; norm_num,
   by simp [toyMeasurement]; norm_num,
   toy_violates⟩

/-- **Disjoint-measurement mutual refutation matches derived endpoint separation.**
    When the upper endpoint `(m₁.value : ℝ) + m₁.uncertainty` lies strictly below the
    lower endpoint `(m₂.value : ℝ) - m₂.uncertainty`, neither measurement is consistent
    with the other's interval (`¬ m₂.consistentWith m₁.interval` and
    `¬ m₁.consistentWith m₂.interval`), and any theory `T` predicting either containment
    is falsified (`¬ T`). -/
theorem falsifiability_disjoint_interval_refutation_matches_derived
    (m₁ m₂ : Measurement)
    (hgap : (m₁.value : ℝ) + m₁.uncertainty < (m₂.value : ℝ) - m₂.uncertainty) :
    ¬ m₂.consistentWith m₁.interval ∧
    ¬ m₁.consistentWith m₂.interval ∧
    (∀ (T : Prop), (T → m₂.consistentWith m₁.interval) → ¬ T) ∧
    (∀ (T : Prop), (T → m₁.consistentWith m₂.interval) → ¬ T) := by
  have h₂ := falsifiability_upper_overflow_matches_derived
    m₂ ((m₁.value : ℝ) - m₁.uncertainty) ((m₁.value : ℝ) + m₁.uncertainty) hgap
  have h₁ := falsifiability_lower_underflow_matches_derived
    m₁ ((m₂.value : ℝ) - m₂.uncertainty) ((m₂.value : ℝ) + m₂.uncertainty) hgap
  exact ⟨h₂.1, h₁.1, h₂.2, h₁.2⟩

/-- **Toy measurement overflow/underflow margins and interval falsification match derived endpoints.**
    Pins the exact lower-endpoint overflow margin `(3 - 1/10) - 2 = 9/10` above `[0, 2]`,
    the upper-endpoint underflow margin `4 - (3 + 1/10) = 9/10` below `[4, 5]`, the
    resulting underflow refutation `¬ toyMeasurement.consistentWith (Set.Icc 4 5)`, and
    the `Measurement.falsifies'` contrapositive on `toyMeasurement.interval`. -/
theorem falsifiability_toy_dual_bounds_matches_derived :
    (toyMeasurement.value - toyMeasurement.uncertainty) - 2 = 9 / 10 ∧
    4 - (toyMeasurement.value + toyMeasurement.uncertainty) = 9 / 10 ∧
    ¬ toyMeasurement.consistentWith (Set.Icc (4 : ℝ) 5) ∧
    (∀ (T : Prop), (T → toyMeasurement.interval ⊆ Set.Icc (0 : ℝ) 2) → ¬ T) := by
  refine ⟨by simp [toyMeasurement]; norm_num,
          by simp [toyMeasurement]; norm_num,
          ?_,
          fun _ hT => Measurement.falsifies' hT toy_violates⟩
  exact (falsifiability_lower_underflow_matches_derived toyMeasurement 4 5
    (by simp [toyMeasurement]; norm_num)).1

/-- **Under-resolved theoretical window refutation matches derived 2-sigma width floor.**
    Any theoretical bound `[lo, hi]` with width `hi - lo < 2 * (m.uncertainty : ℝ)` is
    refuted by `m` regardless of centering (`¬ m.consistentWith (Set.Icc lo hi)`),
    falsifying every theory `T` predicting that bound; concretely, `toyMeasurement`
    (`3 ± 1/10`, width `1/5`) refutes the centered narrower window `[59/20, 61/20]`
    (`width = 1/10`) with exact derived width deficit `1/10`. -/
theorem falsifiability_narrow_window_refutation_matches_derived :
    (∀ (m : Measurement) (lo hi : ℝ),
      hi - lo < 2 * (m.uncertainty : ℝ) →
      ¬ m.consistentWith (Set.Icc lo hi) ∧
      ∀ (T : Prop), (T → m.consistentWith (Set.Icc lo hi)) → ¬ T) ∧
    2 * toyMeasurement.uncertainty - (61 / 20 - 59 / 20) = 1 / 10 ∧
    ¬ toyMeasurement.consistentWith (Set.Icc (59 / 20 : ℝ) (61 / 20)) := by
  refine ⟨?_, by simp [toyMeasurement]; norm_num, ?_⟩
  · intro m lo hi hnarrow
    have hviol : ¬ m.consistentWith (Set.Icc lo hi) := by
      rw [Measurement.consistentWith_Icc_iff]
      rintro ⟨hlo, hhi⟩
      linarith
    exact ⟨hviol, fun _ hT => Measurement.falsifies hT hviol⟩
  · rw [Measurement.consistentWith_Icc_iff]
    push_neg
    intro _
    simp [toyMeasurement]
    norm_num

/-- **Contrapositive sub-window falsification and scaled toy overflow match derived bounds.**
    Whenever `B₁ ⊆ B₂` and `¬ m.consistentWith B₂`, consistency with the tighter bound
    `B₁` is also refuted (`¬ m.consistentWith B₁`) and falsifies any theory predicting `B₁`;
    concretely, `Measurement.scaleValue 2 toyMeasurement` (`6 ± 1/5`) overflows `[0, 5]`
    by `4/5` and refutes both `[0, 5]` and its sub-window `[1, 4]`. -/
theorem falsifiability_monotonic_subset_and_scaled_toy_matches_derived :
    (∀ (m : Measurement) (B₁ B₂ : Set ℝ),
      B₁ ⊆ B₂ → ¬ m.consistentWith B₂ →
      ¬ m.consistentWith B₁ ∧ ∀ (T : Prop), (T → m.consistentWith B₁) → ¬ T) ∧
    ((Measurement.scaleValue 2 toyMeasurement).value -
      (Measurement.scaleValue 2 toyMeasurement).uncertainty) - 5 = 4 / 5 ∧
    ¬ (Measurement.scaleValue 2 toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 5) ∧
    ¬ (Measurement.scaleValue 2 toyMeasurement).consistentWith (Set.Icc (1 : ℝ) 4) := by
  refine ⟨?_, by simp [Measurement.scaleValue, toyMeasurement]; norm_num, ?_, ?_⟩
  · intro m B₁ B₂ hsub hnotB₂
    have hnotB₁ : ¬ m.consistentWith B₁ :=
      fun hB₁ => hnotB₂ (Measurement.consistentWith_mono hB₁ hsub)
    exact ⟨hnotB₁, fun _ hT => Measurement.falsifies hT hnotB₁⟩
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue 2 toyMeasurement) 0 5
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue 2 toyMeasurement) 1 4
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **Sign-reflected toy measurement underflows non-negative theoretical windows.**
    For `Measurement.scaleValue (-1) toyMeasurement` (`-3 ± 1/10`, interval `[-31/10, -29/10]`),
    its upper endpoint `-29/10` falls below `0` by exact derived margin `29/10`, refuting
    `[0, 2]` and falsifying every theory predicting `[0, 2]`. -/
theorem falsifiability_w16_reflected_toy_underflow_matches_derived :
    0 - ((Measurement.scaleValue (-1) toyMeasurement).value +
      (Measurement.scaleValue (-1) toyMeasurement).uncertainty) = 29 / 10 ∧
    (Measurement.scaleValue (-1) toyMeasurement).value -
      (Measurement.scaleValue (-1) toyMeasurement).uncertainty = -31 / 10 ∧
    ¬ (Measurement.scaleValue (-1) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    (∀ (T : Prop),
      (T → (Measurement.scaleValue (-1) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2)) →
      ¬ T) := by
  have href := falsifiability_lower_underflow_matches_derived
    (Measurement.scaleValue (-1) toyMeasurement) 0 2
    (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  exact ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         href.1, href.2⟩

/-- **Half-scaled toy measurement consistency inside `[0, 2]` and refutation of `[0, 1]`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `1/2` yields `3/2 ± 1/20` (endpoints `29/20`
    and `31/20`), which is consistent with `[0, 2]` with derived slack `9/20` below `2`,
    while overflowing `[0, 1]` by `9/20` and refuting `[0, 1]`. -/
theorem falsifiability_w16_half_scaled_toy_margins_matches_derived :
    (Measurement.scaleValue (1 / 2) toyMeasurement).value -
      (Measurement.scaleValue (1 / 2) toyMeasurement).uncertainty = 29 / 20 ∧
    2 - ((Measurement.scaleValue (1 / 2) toyMeasurement).value +
      (Measurement.scaleValue (1 / 2) toyMeasurement).uncertainty) = 9 / 20 ∧
    ((Measurement.scaleValue (1 / 2) toyMeasurement).value -
      (Measurement.scaleValue (1 / 2) toyMeasurement).uncertainty) - 1 = 9 / 20 ∧
    (Measurement.scaleValue (1 / 2) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    ¬ (Measurement.scaleValue (1 / 2) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 1) := by
  refine ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue (1 / 2) toyMeasurement) 0 1
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **One-third-scaled toy measurement consistency inside `[0, 2]` and refutation of `[0, 9/10]`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `1/3` yields `1 ± 1/30` (endpoints `29/30`
    and `31/30`), which is consistent with `[0, 2]` with derived slack `29/30` below `2`,
    while overflowing `[0, 9/10]` by `1/15` (`29/30 - 9/10 = 1/15`) and refuting `[0, 9/10]`. -/
theorem falsifiability_w20_third_scaled_toy_margins_matches_derived :
    (Measurement.scaleValue (1 / 3) toyMeasurement).value -
      (Measurement.scaleValue (1 / 3) toyMeasurement).uncertainty = 29 / 30 ∧
    2 - ((Measurement.scaleValue (1 / 3) toyMeasurement).value +
      (Measurement.scaleValue (1 / 3) toyMeasurement).uncertainty) = 29 / 30 ∧
    ((Measurement.scaleValue (1 / 3) toyMeasurement).value -
      (Measurement.scaleValue (1 / 3) toyMeasurement).uncertainty) - 9 / 10 = 1 / 15 ∧
    (Measurement.scaleValue (1 / 3) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    ¬ (Measurement.scaleValue (1 / 3) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) (9 / 10)) := by
  refine ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue (1 / 3) toyMeasurement) 0 (9 / 10)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **Negative-half-scaled toy measurement underflows `[0, 2]` with derived margin `29/20`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `-1/2` yields `-3/2 ± 1/20` (endpoints `-31/20`
    and `-29/20`); its upper endpoint `-29/20` falls below `0` by exact derived margin `29/20`,
    refuting `[0, 2]` and falsifying every theory predicting `[0, 2]`. -/
theorem falsifiability_w20_negative_half_scaled_toy_underflow_matches_derived :
    0 - ((Measurement.scaleValue (-1 / 2) toyMeasurement).value +
      (Measurement.scaleValue (-1 / 2) toyMeasurement).uncertainty) = 29 / 20 ∧
    (Measurement.scaleValue (-1 / 2) toyMeasurement).value -
      (Measurement.scaleValue (-1 / 2) toyMeasurement).uncertainty = -31 / 20 ∧
    ¬ (Measurement.scaleValue (-1 / 2) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    (∀ (T : Prop),
      (T → (Measurement.scaleValue (-1 / 2) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2)) →
      ¬ T) := by
  have href := falsifiability_lower_underflow_matches_derived
    (Measurement.scaleValue (-1 / 2) toyMeasurement) 0 2
    (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  exact ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         href.1, href.2⟩

/-- **One-quarter-scaled toy measurement consistency inside `[0, 1]` and refutation of `[0, 7/10]`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `1/4` yields `3/4 ± 1/40` (endpoints `29/40`
    and `31/40`), which is consistent with `[0, 1]` with derived slack `9/40` below `1`,
    while overflowing `[0, 7/10]` by `1/40` (`29/40 - 7/10 = 1/40`) and refuting `[0, 7/10]`. -/
theorem falsifiability_w24_quarter_scaled_toy_margins_matches_derived :
    (Measurement.scaleValue (1 / 4) toyMeasurement).value -
      (Measurement.scaleValue (1 / 4) toyMeasurement).uncertainty = 29 / 40 ∧
    1 - ((Measurement.scaleValue (1 / 4) toyMeasurement).value +
      (Measurement.scaleValue (1 / 4) toyMeasurement).uncertainty) = 9 / 40 ∧
    ((Measurement.scaleValue (1 / 4) toyMeasurement).value -
      (Measurement.scaleValue (1 / 4) toyMeasurement).uncertainty) - 7 / 10 = 1 / 40 ∧
    (Measurement.scaleValue (1 / 4) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 1) ∧
    ¬ (Measurement.scaleValue (1 / 4) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) (7 / 10)) := by
  refine ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue (1 / 4) toyMeasurement) 0 (7 / 10)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **Negative-third-scaled toy measurement underflows `[0, 2]` with derived margin `29/30`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `-1/3` yields `-1 ± 1/30` (endpoints `-31/30`
    and `-29/30`); its upper endpoint `-29/30` falls below `0` by exact derived margin `29/30`,
    refuting `[0, 2]` and falsifying every theory predicting `[0, 2]`. -/
theorem falsifiability_w24_negative_third_scaled_toy_underflow_matches_derived :
    0 - ((Measurement.scaleValue (-1 / 3) toyMeasurement).value +
      (Measurement.scaleValue (-1 / 3) toyMeasurement).uncertainty) = 29 / 30 ∧
    (Measurement.scaleValue (-1 / 3) toyMeasurement).value -
      (Measurement.scaleValue (-1 / 3) toyMeasurement).uncertainty = -31 / 30 ∧
    ¬ (Measurement.scaleValue (-1 / 3) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    (∀ (T : Prop),
      (T → (Measurement.scaleValue (-1 / 3) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2)) →
      ¬ T) := by
  have href := falsifiability_lower_underflow_matches_derived
    (Measurement.scaleValue (-1 / 3) toyMeasurement) 0 2
    (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  exact ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         href.1, href.2⟩

/-- **One-fifth-scaled toy measurement consistency inside `[0, 1]` and refutation of `[0, 11/20]`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `1/5` yields `3/5 ± 1/50` (endpoints `29/50`
    and `31/50`), which is consistent with `[0, 1]` with derived slack `19/50` below `1`,
    while overflowing `[0, 11/20]` by `3/100` (`29/50 - 11/20 = 3/100`) and refuting `[0, 11/20]`. -/
theorem falsifiability_w28_fifth_scaled_toy_margins_matches_derived :
    (Measurement.scaleValue (1 / 5) toyMeasurement).value -
      (Measurement.scaleValue (1 / 5) toyMeasurement).uncertainty = 29 / 50 ∧
    1 - ((Measurement.scaleValue (1 / 5) toyMeasurement).value +
      (Measurement.scaleValue (1 / 5) toyMeasurement).uncertainty) = 19 / 50 ∧
    ((Measurement.scaleValue (1 / 5) toyMeasurement).value -
      (Measurement.scaleValue (1 / 5) toyMeasurement).uncertainty) - 11 / 20 = 3 / 100 ∧
    (Measurement.scaleValue (1 / 5) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 1) ∧
    ¬ (Measurement.scaleValue (1 / 5) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) (11 / 20)) := by
  refine ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue (1 / 5) toyMeasurement) 0 (11 / 20)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **Negative-quarter-scaled toy measurement underflows `[0, 2]` with derived margin `29/40`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `-1/4` yields `-3/4 ± 1/40` (endpoints `-31/40`
    and `-29/40`); its upper endpoint `-29/40` falls below `0` by exact derived margin `29/40`,
    refuting `[0, 2]` and falsifying every theory predicting `[0, 2]`. -/
theorem falsifiability_w28_negative_quarter_scaled_toy_underflow_matches_derived :
    0 - ((Measurement.scaleValue (-1 / 4) toyMeasurement).value +
      (Measurement.scaleValue (-1 / 4) toyMeasurement).uncertainty) = 29 / 40 ∧
    (Measurement.scaleValue (-1 / 4) toyMeasurement).value -
      (Measurement.scaleValue (-1 / 4) toyMeasurement).uncertainty = -31 / 40 ∧
    ¬ (Measurement.scaleValue (-1 / 4) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    (∀ (T : Prop),
      (T → (Measurement.scaleValue (-1 / 4) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2)) →
      ¬ T) := by
  have href := falsifiability_lower_underflow_matches_derived
    (Measurement.scaleValue (-1 / 4) toyMeasurement) 0 2
    (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  exact ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         href.1, href.2⟩

/-- **One-sixth-scaled toy measurement consistency inside `[0, 1]` and refutation of `[0, 9/20]`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `1/6` yields `1/2 ± 1/60` (endpoints `29/60`
    and `31/60`), which is consistent with `[0, 1]` with derived slack `29/60` below `1`,
    while overflowing `[0, 9/20]` by `1/30` (`29/60 - 9/20 = 1/30`) and refuting `[0, 9/20]`. -/
theorem falsifiability_w32_sixth_scaled_toy_matches_derived :
    (Measurement.scaleValue (1 / 6) toyMeasurement).value -
      (Measurement.scaleValue (1 / 6) toyMeasurement).uncertainty = 29 / 60 ∧
    1 - ((Measurement.scaleValue (1 / 6) toyMeasurement).value +
      (Measurement.scaleValue (1 / 6) toyMeasurement).uncertainty) = 29 / 60 ∧
    ((Measurement.scaleValue (1 / 6) toyMeasurement).value -
      (Measurement.scaleValue (1 / 6) toyMeasurement).uncertainty) - 9 / 20 = 1 / 30 ∧
    (Measurement.scaleValue (1 / 6) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 1) ∧
    ¬ (Measurement.scaleValue (1 / 6) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) (9 / 20)) := by
  refine ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
          ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  · exact (falsifiability_upper_overflow_matches_derived
      (Measurement.scaleValue (1 / 6) toyMeasurement) 0 (9 / 20)
      (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)).1

/-- **Negative-fifth-scaled toy measurement underflows `[0, 2]` with derived margin `29/50`.**
    Scaling `toyMeasurement` (`3 ± 1/10`) by `-1/5` yields `-3/5 ± 1/50` (endpoints `-31/50`
    and `-29/50`); its upper endpoint `-29/50` falls below `0` by exact derived margin `29/50`,
    refuting `[0, 2]` and falsifying every theory predicting `[0, 2]`. -/
theorem falsifiability_w32_neg_fifth_toy_matches_derived :
    0 - ((Measurement.scaleValue (-1 / 5) toyMeasurement).value +
      (Measurement.scaleValue (-1 / 5) toyMeasurement).uncertainty) = 29 / 50 ∧
    (Measurement.scaleValue (-1 / 5) toyMeasurement).value -
      (Measurement.scaleValue (-1 / 5) toyMeasurement).uncertainty = -31 / 50 ∧
    ¬ (Measurement.scaleValue (-1 / 5) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2) ∧
    (∀ (T : Prop),
      (T → (Measurement.scaleValue (-1 / 5) toyMeasurement).consistentWith (Set.Icc (0 : ℝ) 2)) →
      ¬ T) := by
  have href := falsifiability_lower_underflow_matches_derived
    (Measurement.scaleValue (-1 / 5) toyMeasurement) 0 2
    (by simp [Measurement.scaleValue, toyMeasurement]; norm_num)
  exact ⟨by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         by simp [Measurement.scaleValue, toyMeasurement]; norm_num,
         href.1, href.2⟩

#check @falsifiability_upper_overflow_matches_derived
#check @falsifiability_lower_underflow_matches_derived
#check @falsifiability_toy_margin_matches_derived
#check @falsifiability_disjoint_interval_refutation_matches_derived
#check @falsifiability_toy_dual_bounds_matches_derived
#check @falsifiability_narrow_window_refutation_matches_derived
#check @falsifiability_monotonic_subset_and_scaled_toy_matches_derived
#check @falsifiability_w16_reflected_toy_underflow_matches_derived
#check @falsifiability_w16_half_scaled_toy_margins_matches_derived
#check @falsifiability_w20_third_scaled_toy_margins_matches_derived
#check @falsifiability_w20_negative_half_scaled_toy_underflow_matches_derived
#check @falsifiability_w24_quarter_scaled_toy_margins_matches_derived
#check @falsifiability_w24_negative_third_scaled_toy_underflow_matches_derived
#check @falsifiability_w28_fifth_scaled_toy_margins_matches_derived
#check @falsifiability_w28_negative_quarter_scaled_toy_underflow_matches_derived
#check @falsifiability_w32_sixth_scaled_toy_matches_derived
#check @falsifiability_w32_neg_fifth_toy_matches_derived

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError
      "assert_pure_kernel failed: '{name}' depends on non-standard axiom(s) \
       {extra} (only propext, Classical.choice, Quot.sound are allowed)."

assert_pure_kernel falsifiability_upper_overflow_matches_derived
assert_pure_kernel falsifiability_lower_underflow_matches_derived
assert_pure_kernel falsifiability_toy_margin_matches_derived
assert_pure_kernel falsifiability_disjoint_interval_refutation_matches_derived
assert_pure_kernel falsifiability_toy_dual_bounds_matches_derived
assert_pure_kernel falsifiability_narrow_window_refutation_matches_derived
assert_pure_kernel falsifiability_monotonic_subset_and_scaled_toy_matches_derived
assert_pure_kernel falsifiability_w16_reflected_toy_underflow_matches_derived
assert_pure_kernel falsifiability_w16_half_scaled_toy_margins_matches_derived
assert_pure_kernel falsifiability_w20_third_scaled_toy_margins_matches_derived
assert_pure_kernel falsifiability_w20_negative_half_scaled_toy_underflow_matches_derived
assert_pure_kernel falsifiability_w24_quarter_scaled_toy_margins_matches_derived
assert_pure_kernel falsifiability_w24_negative_third_scaled_toy_underflow_matches_derived
assert_pure_kernel falsifiability_w28_fifth_scaled_toy_margins_matches_derived
assert_pure_kernel falsifiability_w28_negative_quarter_scaled_toy_underflow_matches_derived
assert_pure_kernel falsifiability_w32_sixth_scaled_toy_matches_derived
assert_pure_kernel falsifiability_w32_neg_fifth_toy_matches_derived

end PhysProof
