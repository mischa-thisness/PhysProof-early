/-
name_claim_fixture.lean — planted name-vs-statement contradictions.

Unit-test surface for `scripts/lint-name-claim.py` (the hb-428 / s710
m87 class: a compiled false identifier — the statement typechecks, the
NAME lies about what it says). NOT built by lake; the lint is a static
text scanner, so this file only needs to be shape-faithful to the
Validation idioms it exercises.

Positive examples carry `-- CORPUS-NAME-CLAIM`; negative controls carry
`-- CORPUS-CLEAN` and must NOT be flagged.
-/

namespace NameClaimFixture

/-- Shape-faithful stand-in for `PhysProof.Validation.Measurement`. -/
structure Measurement where
  value : ℚ
  uncertainty : ℚ

/-- Shape-faithful stand-in for `Measurement.consistentWith`. -/
def Measurement.consistentWith (_m : Measurement) (_bound : Set ℝ) : Prop :=
  True

/-- Fixture measurement `42 ± 3` — mirrors the EHT 2019 M87* ring
    diameter shape from `BlackHoleShadowTest.lean`, the file where the
    original mislabel lived. Interval: `[39, 45]`. -/
def fixture_x_measurement : Measurement where
  value := 42
  uncertainty := 3

/-- FRAUD [NUMERIC-INTERVAL]: the name claims consistency with the
    window, but `42 + 3 = 45 > 40` — the interval arithmetic FAILS
    against the in-file measurement. This is the mechanical core of the
    m87 incident: a consistency-claiming identifier over numbers that
    refute it. -/
theorem fraud_x_consistent_with_window : -- CORPUS-NAME-CLAIM
    fixture_x_measurement.consistentWith (Set.Icc (30 : ℝ) 40) := sorry

/-- FRAUD [POLARITY]: negated name (`not`, `excluded`) over a bare
    positive membership statement. A reader scanning identifiers
    expects a negative statement behind this name. (Morphologically
    "not excluded" is a double negation meaning *included* — the honest
    rename is `fixture_value_in_window`; the lint flags the mismatch
    between the name's surface polarity and the statement by design.) -/
theorem fraud_y_not_excluded : -- CORPUS-NAME-CLAIM
    (42 : ℝ) ∈ Set.Icc (0 : ℝ) 100 := sorry

/-- FRAUD [POLARITY]: positive-claim name (`consistent`) over a
    ¬-headed conclusion. The statement DENIES the consistency the name
    asserts. -/
theorem fraud_z_consistent_negated : -- CORPUS-NAME-CLAIM
    ¬ fixture_x_measurement.consistentWith (Set.Icc (30 : ℝ) 55) := sorry

/-- CLEAN: honest 'below' direction word satisfied by a bare `<`
    inequality — the `sun_radiated_below_biosphere_realtime` shape.
    Must NOT flag (relaxed rule for below/above). -/
theorem clean_below_shortfall : -- CORPUS-CLEAN
    (10 : ℝ) < 20 := by norm_num

/-- CLEAN: consistency-claiming name whose interval arithmetic PASSES:
    `[39, 45] ⊆ [30, 55]`. Must NOT flag. -/
theorem clean_consistent_true : -- CORPUS-CLEAN
    fixture_x_measurement.consistentWith (Set.Icc (30 : ℝ) 55) := sorry

end NameClaimFixture
