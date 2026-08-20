/-
empirical_slack_fixture.lean — planted corpus for
`scripts/detect-empirical-slack.py` (the EMPIRICAL DISCRIMINATION INDEX).

This file does NOT need to compile (`tests/honesty-fraud-corpus/` is outside
the `lake build` target); the detector is a static text scanner. Every
declaration below is shaped exactly like a real `PhysProof/Validation/` claim
so that the scanner's real-corpus behaviour is what is being asserted.

The planted classes, and what each one exists to prove:

  CORPUS-SLACK-NONDISCRIMINATING
    `fixture_slack_20_oom_gap`      — 20-decade gap between the data and the
                                      only informative endpoint. The Aware Sun
                                      "19–44 OOM" case, mechanized.
    `Fixture_Instance_WideBound`    — same, but reached through a
                                      `TestablePrediction` instance rather than
                                      a bare `consistentWith`, so the instance
                                      extraction path is covered too.

  CORPUS-SLACK-UNFALSIFIABLE
    `fixture_unfalsifiable_univ`          — bound is `Set.univ`.
    `fixture_unfalsifiable_positive_ray`  — bound is `Set.Ioi 0` on a strictly
                                            positive quantity: no informative
                                            finite endpoint exists at all.

  CORPUS-SLACK-VIOLATION
    `fixture_interval_escapes_bound` — the asserted consistency is
                                       arithmetically false on the literals.

  CORPUS-CLEAN (negative controls — must NOT be reported as findings)
    `fixture_tight_landauer_style`      — DISCRIMINATING (0.02 of room on a
                                          0.14-wide measurement).
    `fixture_touching_endpoint`         — the data touches the bound exactly.
    `fixture_weak_three_decades`        — WEAK at ~3 decades.
    `fixture_wide_but_disclosed`        — non-discriminating BUT carries the
                                          `slack-by-design` marker.
    `fixture_zero_uncertainty_identity` — zero-width measurement: the metric is
                                          undefined, not "discriminating".
    `fixture_falsifier_negated`         — `¬ consistentWith`: inverted
                                          semantics, deliberately unscored.
    `fixture_bound_is_setof_predicate`  — unparseable bound; must land in
                                          `unparsed`, never in a class.
    `fixture_bound_named_two_levels`    — endpoint behind TWO `def` hops;
                                          one-level indirection must give up
                                          rather than guess.
-/

import PhysProof.Validation.TestablePrediction

namespace PhysProof.SlackFixture

/-! ## Measurements -/

/-- Biosphere-scale rate: 1e26 ± 1e25 (mirrors SolarComputeTest's shape). -/
def fixture_biosphere_rate : Measurement where
  experimentName := "fixture biosphere rate"
  source := "fixture"
  doi := ""
  year := 2026
  value := 10 ^ 26
  uncertainty := 10 ^ 25
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- Landauer-style ratio: 1.02 ± 0.07 in units of kT ln 2. -/
def fixture_landauer_ratio : Measurement where
  experimentName := "fixture Landauer ratio"
  source := "fixture"
  doi := ""
  year := 2026
  value := 102 / 100
  uncertainty := 7 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- A precise dimensionless ratio: 1 ± 0.001. -/
def fixture_precise_ratio : Measurement where
  experimentName := "fixture precise ratio"
  source := "fixture"
  doi := ""
  year := 2026
  value := 1
  uncertainty := 1 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Exact integer-valued quantity with no uncertainty at all. -/
def fixture_exact_count : Measurement where
  experimentName := "fixture exact count"
  source := "fixture"
  doi := ""
  year := 2026
  value := 2
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-- Deliberately inconsistent with the bound asserted below: 5 ± 1 is [4, 6],
    which is NOT contained in [0, 4]. -/
def fixture_escaping_value : Measurement where
  experimentName := "fixture escaping value"
  source := "fixture"
  doi := ""
  year := 2026
  value := 5
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## One-level and two-level named endpoints -/

/-- Resolvable in ONE hop — the scanner must follow this. -/
def fixtureOneHopCeiling : ℝ := 3

/-- Two hops: `fixtureTwoHopCeiling → fixtureOneHopCeiling` is one hop too
    many for the deliberately shallow resolver. -/
def fixtureTwoHopCeiling : ℝ := fixtureOneHopCeiling

/-! ## Planted positives -/

-- CORPUS-SLACK-NONDISCRIMINATING
/-- 1e26 ± 1e25 inside [0, 1e45]: the lower endpoint is a positivity floor,
    the upper endpoint sits ~20 decades away. Cannot fail. -/
theorem fixture_slack_20_oom_gap :
    fixture_biosphere_rate.consistentWith (Set.Icc 0 (10 ^ 45)) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_biosphere_rate]

-- CORPUS-SLACK-NONDISCRIMINATING
inductive Fixture_Instance_WideBound : Type

/-- The same wide-bound claim reached through a `TestablePrediction` instance. -/
noncomputable instance : TestablePrediction Fixture_Instance_WideBound where
  theoreticalBound := Set.Icc 0 ((25 : ℚ) * 10 ^ 44)
  measurement := fixture_biosphere_rate

-- CORPUS-SLACK-UNFALSIFIABLE
/-- Bound is everything. Nothing could ever violate it. -/
theorem fixture_unfalsifiable_univ :
    fixture_landauer_ratio.consistentWith Set.univ := by
  intro _ _
  trivial

-- CORPUS-SLACK-UNFALSIFIABLE
/-- Bound is the positive ray. The only endpoint is the positivity floor, so
    no informative finite endpoint remains. -/
theorem fixture_unfalsifiable_positive_ray :
    fixture_biosphere_rate.consistentWith (Set.Ioi 0) := by
  norm_num [fixture_biosphere_rate]

-- CORPUS-SLACK-VIOLATION
/-- The literals say [4, 6] ⊄ [0, 4]. The scanner must notice, and must NOT
    silently classify this as a well-formed discriminating claim. -/
theorem fixture_interval_escapes_bound :
    fixture_escaping_value.consistentWith (Set.Icc 0 4) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_escaping_value]

-- CORPUS-SLACK-SELFBAND
/-- The bound is literally the measurement's own ±σ window: [0.95, 1.09] ⊆
    [0.95, 1.09]. Margin 0 on BOTH sides, which the raw discrimination scale
    would read as "maximally discriminating"; it is a tautology of
    construction and cannot fail. -/
theorem fixture_self_banded_tautology :
    fixture_landauer_ratio.consistentWith (Set.Icc (95 / 100) (109 / 100)) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_landauer_ratio]

/-! ## Negative controls -/

-- CORPUS-CLEAN
/-- [0.95, 1.09] inside [0.93, 2]: 0.02 of room on a 0.14-wide measurement.
    The test could plausibly have failed — this is what science looks like. -/
theorem fixture_tight_landauer_style :
    fixture_landauer_ratio.consistentWith (Set.Icc (93 / 100) 2) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_landauer_ratio]

-- CORPUS-CLEAN
/-- The measurement's lower edge coincides exactly with the bound's: zero room. -/
theorem fixture_touching_endpoint :
    fixture_landauer_ratio.consistentWith (Set.Icc (95 / 100) 2) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_landauer_ratio]

-- CORPUS-CLEAN
/-- 1 ± 0.001 inside [0, 3]: floor excluded, upper margin
    log10(1.999 / 0.002) ≈ 3.0 decades — WEAK, but not a finding.
    The `3` is resolved through ONE `def` hop, exercising the indirection. -/
theorem fixture_weak_three_decades :
    fixture_precise_ratio.consistentWith (Set.Icc 0 fixtureOneHopCeiling) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_precise_ratio]

-- CORPUS-CLEAN
-- slack-by-design: the width IS the claim here — this is an
-- order-of-magnitude argument in the Aware Sun idiom, not a precision test.
theorem fixture_wide_but_disclosed :
    fixture_biosphere_rate.consistentWith (Set.Icc 0 (10 ^ 49)) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_biosphere_rate]

-- CORPUS-CLEAN
/-- Exact value, zero uncertainty: "measurement widths" is undefined, so the
    claim must land in UNDEFINED_ZERO_WIDTH rather than being scored. -/
theorem fixture_zero_uncertainty_identity :
    fixture_exact_count.consistentWith (Set.Icc 0 1000) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_exact_count]

-- CORPUS-CLEAN
/-- A Popper falsifier: asserts INconsistency. The discrimination metric's
    semantics is inverted here, so the claim must be parked, not scored. -/
theorem fixture_falsifier_negated :
    ¬ (fixture_escaping_value.consistentWith (Set.Icc 0 (1 / 2))) := by
  intro h
  have := h (by norm_num [fixture_escaping_value, Measurement.interval])
  norm_num at this

-- CORPUS-CLEAN
/-- The `TestablePrediction.falsify` idiom: `consistentWith` appears inside a
    HYPOTHESIS binder, so the theorem asserts neither consistency nor
    inconsistency. The literals here are deliberately non-contained ([4,6] ⊄
    [0,1]) — reading the binder as a claim would manufacture a bogus
    containment violation. -/
theorem fixture_falsify_hypothesis_binder (T : Prop)
    (hT : T → ¬ fixture_escaping_value.consistentWith (Set.Icc (0 : ℝ) 1)) :
    ¬ T := by
  intro h
  exact absurd fixture_interval_escapes_bound (hT h)

-- CORPUS-CLEAN
/-- The SAME falsifier, written with the `Not` identifier instead of the `¬`
    glyph. Recognising only the glyph reads this as an ASSERTED consistency,
    whose literals ([4,6] ⊄ [0,0.5]) then land in `containment_violations`,
    which `--gate` exits 1 on. Must be `NEGATED_CLAIM`. -/
theorem fixture_falsifier_not_identifier :
    Not (fixture_escaping_value.consistentWith (Set.Icc 0 (1 / 4))) := by
  intro h
  have := h (by norm_num [fixture_escaping_value, Measurement.interval])
  norm_num at this

-- CORPUS-CLEAN
/-- The SAME falsifier again, in arrow-to-`False` form. Same gate hazard as
    the `Not` form. Must be `NEGATED_CLAIM`. -/
theorem fixture_falsifier_arrow_false :
    fixture_escaping_value.consistentWith (Set.Icc 0 (1 / 3)) → False := by
  intro h
  have := h (by norm_num [fixture_escaping_value, Measurement.interval])
  norm_num at this

-- CORPUS-CLEAN
/-- ONE claim, TWO syntactic sites: the `TestablePrediction` instance field and
    the `change`-form theorem that proves it. The `read_arg` extraction keeps
    the parens on the second and drops them on the first, so an un-normalised
    de-duplication key counts the same bound twice and inflates every headline
    count. Exactly one claim must survive, with the theorem recorded in
    `also_at`. -/
inductive Fixture_Dedup_Pair : Type

noncomputable instance : TestablePrediction Fixture_Dedup_Pair where
  theoreticalBound := Set.Icc 0 (10 ^ 46)
  measurement := fixture_biosphere_rate

theorem fixtureDedupPair_consistent :
    TestablePrediction.isConsistent (alpha := Fixture_Dedup_Pair) := by
  change fixture_biosphere_rate.consistentWith (Set.Icc 0 (10 ^ 46))
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_biosphere_rate]

-- CORPUS-CLEAN
/-- A `setOf` predicate bound. Unparseable by design: it must be reported as
    unparsed and must never be given a discrimination class. -/
theorem fixture_bound_is_setof_predicate :
    fixture_precise_ratio.consistentWith {x : ℝ | 0 < x ∧ x < 10} := by
  intro _ _
  constructor <;> norm_num [fixture_precise_ratio]

-- CORPUS-CLEAN
/-- Endpoint behind two `def` hops. One-level indirection must give up loudly
    rather than guess a value. -/
theorem fixture_bound_named_two_levels :
    fixture_precise_ratio.consistentWith (Set.Icc 0 fixtureTwoHopCeiling) := by
  apply Measurement.consistentWith_Icc <;> norm_num [fixture_precise_ratio]

end PhysProof.SlackFixture

-- ============================================================
-- UPPER half-line coverage (session 861)
--
-- Every half-line case above was a LOWER bound (`Set.Ioi`), so the upper arm
-- of the interval parser never ran under `--self-test`. That arm is a bare
-- unguarded fallthrough:
--
--     if head in ("Set.Ici", "Set.Ioi"):
--         return Interval(vals[0], None, ...)   -- lower
--     return Interval(None, vals[0], ...)       -- upper  <- never reached
--
-- while `Set.Iic` runs 8 times and `Set.Iio` 4 times in `Validation/`. Adding
-- `Iic` to that first tuple by mistake would read every upper-bounded claim in
-- the corpus as a lower bound and leave the self-test green. The two entries
-- below assert the CLASS, which is what flips if the endpoint is transposed.
-- ============================================================

-- CORPUS-SLACK-NON-DISCRIMINATING
/-- Upper ray with an unreachably distant ceiling — the mirror of
    `fixture_unfalsifiable_positive_ray`. The only finite endpoint sits
    fourteen orders of magnitude above the datum. -/
theorem fixture_upper_ray_unreachable :
    fixture_biosphere_rate.consistentWith (Set.Iio (10 ^ 40)) := by
  trivial

-- CORPUS-SLACK-CLEAN
/-- Upper ray with a ceiling two sigma above the datum: a revision upward
    would violate it, so the bound discriminates. -/
theorem fixture_upper_ray_tight :
    fixture_biosphere_rate.consistentWith (Set.Iic (12 * 10 ^ 25)) := by
  trivial
