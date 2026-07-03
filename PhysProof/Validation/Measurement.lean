/- @dashboard
id: measurement
label: Measurement
phase: 10
difficulty: easy
blocks: bell_test, bekenstein_test, spectral_test, higgs_test, wboson_test, glueball_test, asymptotic_freedom_test, cmb_test, gravitational_wave_test, neutrino_test, landauer_test, teleportation_test, casimir_qhe_test, electron_gminus2_test, lamb_shift_test, muon_gminus2_test, top_quark_test, quark_mass_test, cp_violation_test, black_hole_test, superconductor_test, cross_validation, constructive_qft_test
blockedBy:
desc: Experimental measurement with uncertainty, citation, and interval containment
relevance: Every experimental physics claim in PhysProof begins as a Measurement. This structure carries a rational value with uncertainty, full citation metadata, and dimensional information. The interval construction maps to Set.Icc over R, enabling formal consistency proofs against theoretical bounds. The Lean file IS the database — every number is traceable to a published paper.
diffRationale: Structure definition and basic operations use only Mathlib interval/cast infrastructure. Zero sorrys expected.
ref: Taylor, Introduction to Error Analysis (1997)
url: https://en.wikipedia.org/wiki/Measurement_uncertainty
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
---
# Experimental Measurement with Uncertainty

This file defines the core `Measurement` structure for encoding experimental
physics data with uncertainty, citation metadata, and dimensional information.

## Main definitions

- `Measurement`                     : structure with rational value, uncertainty, citation, dimension
- `Measurement.interval`            : maps to `Set.Icc` over `R` via `Q`-to-`R` coercion
- `Measurement.interval_nonempty`   : proves lower <= upper (well-formedness for `Icc_subset_Icc_iff`)
- `Measurement.addValues`           : uncertainty propagation for addition (uncertainties add)
- `Measurement.scaleValue`          : uncertainty propagation for scalar multiplication (|q| * uncertainty)
- `Measurement.subValues`           : uncertainty propagation for subtraction (uncertainties add)

## Physics context

Every measurement in physics has uncertainty. A reading of "2.42 +- 0.20"
means the true value lies in [2.22, 2.62] with high confidence. The central
value is what the instrument reads; the uncertainty quantifies how much the
true value might differ. Both are always rational numbers (finite precision
instruments produce finite decimal outputs).

## Citation metadata

The Lean file IS the database. Every number is traceable to a published paper
via `experimentName`, `source`, `doi`, and `year` fields. This eliminates the
need for a separate data store — the formal proof carries its own evidence.

## Connection to Yang-Mills

The mass gap claim will ultimately be validated against lattice QCD measurements
(e.g., glueball mass from lattice simulations). Each such measurement will be
encoded as a `Measurement` and checked against the formally proved bound.

## Design decisions

- **D-01:** Use `Q` for all values (exact arithmetic, `norm_num`-friendly)
- **D-02:** Citation metadata as structure fields (Lean file = database)
- **D-03:** `dimension : Dimension` as plain field (not type parameter)
- **D-08:** Follows `CertifiedApprox.lean` patterns for error propagation
-/

/- NARRATIVE
This file defines the core Measurement structure that underpins all experimental
validation in PhysProof. A Measurement carries a rational central value with rational
uncertainty, full citation metadata (experiment name, source, DOI, year), and dimensional
information. The interval construction maps to Set.Icc over the reals via Q-to-R
coercion, and the well-formedness proof (lower <= upper) is derived from non-negative
uncertainty. The file also provides certified uncertainty propagation for addition,
subtraction, and scalar multiplication, each with correctness theorems proving the
propagated interval contains the pointwise operation on original intervals. By using
rational arithmetic throughout, all consistency proofs reduce to norm_num computations --
no floating-point approximation is ever needed. The Lean file IS the database: every
number is traceable to a published paper via its citation fields.
-/

/- PLAIN
Think of a **Measurement** as a tagged ruler reading like "2.42 give or take 0.20" that comes stapled to the paper it was published in: the central value (the dot) sits exactly in the middle of a range whose end-caps mark the wiggle room, and the citation card travels with it as one object. The file proves the schoolbook rules for combining such readings: when you add or even subtract two of them the wiggle rooms pile up, and scaling by a factor stretches the wiggle room by that factor's size, always with a guarantee that the true value stays inside the combined range.
confidence: 84
breaks: the ruler image hides that values are exact rationals (not decimals) and that the proved propagation adds uncertainties linearly, not in the quadrature/Gaussian sense an experimentalist usually assumes.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="29" y="9" width="22" height="18" rx="2" stroke="var(--text2)"/>
  <line x1="36" y1="9" x2="44" y2="9" stroke="var(--text2)" stroke-width="2.6"/>
  <line x1="33" y1="15" x2="47" y2="15" stroke="var(--text2)"/>
  <line x1="33" y1="19" x2="45" y2="19" stroke="var(--text2)"/>
  <line x1="33" y1="23" x2="42" y2="23" stroke="var(--text2)"/>
  <line x1="40" y1="27" x2="40" y2="43" stroke="var(--text2)"/>
  <line x1="12" y1="52" x2="68" y2="52" stroke="var(--text2)"/>
  <line x1="20" y1="52" x2="60" y2="52" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="20" y1="46" x2="20" y2="58" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="60" y1="46" x2="60" y2="58" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="40" y1="45" x2="40" y2="59" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="40" cy="52" r="3.4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Taylor, "An Introduction to Error Analysis", University Science Books, 2nd ed. (1997)
  url: https://www.uscibooks.com/taylornb.htm
  doi: 10.1063/1.882103
  cited_by: 6200
  "Standard treatment of measurement uncertainty and error propagation"

PAPER: BIPM, "Evaluation of measurement data -- Guide to the expression of uncertainty in measurement (GUM)", JCGM 100:2008 (2008)
  url: https://www.bipm.org/documents/20126/2071204/JCGM_100_2008_E.pdf
  doi: 10.59161/JCGM100-2008
  cited_by: 9500
  "International standard for expressing and propagating measurement uncertainty"
-/

import Mathlib.Data.Rat.Cast.Defs
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Order.Interval.Set.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import PhysProof.Foundations.Units

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ### The Measurement type -/

/-- A physical measurement with uncertainty and citation metadata.

Represents a measured value v +- u, where v is the central value
(a rational number from a finite-precision instrument) and u is the
measurement uncertainty (also rational, always non-negative).

## Physics context
Every measurement in physics has uncertainty. The central value is what
the instrument reads; the uncertainty quantifies how much the true value
might differ. Both are always rational (finite precision).

## Citation metadata
The Lean file IS the database. Every number is traceable to a published
paper via experimentName, source, doi, and year fields. -/
structure Measurement where
  /-- Name of the experiment (e.g., "Hensen 2015 loophole-free Bell test") -/
  experimentName : String
  /-- Full citation (e.g., "Hensen et al., Nature 526, 682-686 (2015)") -/
  source : String
  /-- Digital Object Identifier for the published paper -/
  doi : String
  /-- Publication year -/
  year : ℕ
  /-- Central measured value (rational -- all instruments have finite precision) -/
  value : ℚ
  /-- Measurement uncertainty (rational, non-negative) -/
  uncertainty : ℚ
  /-- Proof that uncertainty is non-negative -/
  uncertainty_nonneg : 0 ≤ uncertainty
  /-- Physical dimension of the measured quantity (connects to Units.lean) -/
  dimension : Dimension

/-! ### Interval construction -/

/-- The measurement interval as a closed interval in R.

Maps the rational value v +- u to the real interval [v - u, v + u].
This is `noncomputable` because it builds a `Set ℝ` from real-number
arithmetic (Mathlib's ℝ instances are noncomputable), not because of
`Set.Icc` itself.

## Physics context
The interval represents the range of values consistent with the measurement.
A measured value of 2.42 +- 0.20 means the true value lies in [2.22, 2.62]. -/
noncomputable def Measurement.interval (m : Measurement) : Set ℝ :=
  Set.Icc ((m.value : ℝ) - m.uncertainty) ((m.value : ℝ) + m.uncertainty)

/-- The measurement interval is non-empty: lower bound <= upper bound.

This follows immediately from the non-negativity of uncertainty.
Required as a hypothesis for `Set.Icc_subset_Icc_iff`. -/
theorem Measurement.interval_nonempty (m : Measurement) :
    (m.value : ℝ) - m.uncertainty ≤ (m.value : ℝ) + m.uncertainty := by
  have h : (0 : ℝ) ≤ (m.uncertainty : ℝ) := by exact_mod_cast m.uncertainty_nonneg
  linarith

/-- The central value of the measurement lies within the interval. -/
theorem Measurement.value_mem_interval (m : Measurement) :
    (m.value : ℝ) ∈ m.interval := by
  constructor
  · have h : (0 : ℝ) ≤ (m.uncertainty : ℝ) := by exact_mod_cast m.uncertainty_nonneg
    linarith
  · have h : (0 : ℝ) ≤ (m.uncertainty : ℝ) := by exact_mod_cast m.uncertainty_nonneg
    linarith

/-! ### Uncertainty propagation: Addition -/

/-- Add two measurements, propagating uncertainty by addition.

When combining independent measurements, uncertainties add:
if x = v1 +- u1 and y = v2 +- u2, then x + y = (v1 + v2) +- (u1 + u2).

## Physics context
This is the standard uncertainty propagation rule for addition of
independent measurements (linear error propagation). -/
def Measurement.addValues (m1 m2 : Measurement) : Measurement where
  experimentName := m1.experimentName ++ " + " ++ m2.experimentName
  source := "derived"
  doi := ""
  year := max m1.year m2.year
  value := m1.value + m2.value
  uncertainty := m1.uncertainty + m2.uncertainty
  uncertainty_nonneg := add_nonneg m1.uncertainty_nonneg m2.uncertainty_nonneg
  dimension := m1.dimension  -- caller ensures dimensional consistency

/-- The sum interval contains the pointwise sum of the original intervals.

If x in [v1-u1, v1+u1] and y in [v2-u2, v2+u2],
then x + y in [(v1+v2)-(u1+u2), (v1+v2)+(u1+u2)].

This is the correctness theorem for additive uncertainty propagation. -/
theorem Measurement.addValues_interval_contains (m1 m2 : Measurement)
    (x : ℝ) (y : ℝ) (hx : x ∈ m1.interval) (hy : y ∈ m2.interval) :
    x + y ∈ (m1.addValues m2).interval := by
  simp only [interval, addValues, Set.mem_Icc] at *
  push_cast
  constructor <;> linarith

/-! ### Uncertainty propagation: Scalar multiplication -/

/-- Scale a measurement by a rational factor, propagating uncertainty.

When scaling by q: if x = v +- u, then q * x = (q * v) +- (|q| * u).

## Physics context
Used for unit conversions and scaling measurements. The absolute value
handles negative scaling factors (e.g., reflecting a measurement). -/
def Measurement.scaleValue (q : ℚ) (m : Measurement) : Measurement where
  experimentName := toString q ++ " * " ++ m.experimentName
  source := "derived"
  doi := ""
  year := m.year
  value := q * m.value
  uncertainty := |q| * m.uncertainty
  uncertainty_nonneg := mul_nonneg (abs_nonneg q) m.uncertainty_nonneg
  dimension := m.dimension  -- scaling preserves dimension

/-- The scaled interval contains the pointwise scaling of the original interval.

If x in [v-u, v+u], then q*x in [(q*v) - |q|*u, (q*v) + |q|*u].

This is the correctness theorem for scalar uncertainty propagation. -/
theorem Measurement.scaleValue_interval_contains (q : ℚ) (m : Measurement)
    (x : ℝ) (hx : x ∈ m.interval) :
    (q : ℝ) * x ∈ (Measurement.scaleValue q m).interval := by
  simp only [interval, scaleValue, Set.mem_Icc] at *
  push_cast
  obtain ⟨hlo, hhi⟩ := hx
  -- Key insight: |q*(x-v)| = |q|*|x-v| <= |q|*u, so q*x in [q*v - |q|*u, q*v + |q|*u]
  constructor
  · -- Need: q*v - |q|*u <= q*x, i.e., q*(x-v) >= -|q|*u
    have h1 : -(|↑q| * ↑m.uncertainty) ≤ ↑q * (x - ↑m.value) := by
      have habs : |↑q * (x - ↑m.value)| ≤ |↑q| * ↑m.uncertainty := by
        rw [abs_mul]
        apply mul_le_mul_of_nonneg_left _ (abs_nonneg (↑q : ℝ))
        rw [abs_le]
        constructor <;> linarith
      linarith [neg_abs_le (↑q * (x - ↑m.value))]
    linarith
  · -- Need: q*x <= q*v + |q|*u, i.e., q*(x-v) <= |q|*u
    have h1 : ↑q * (x - ↑m.value) ≤ |↑q| * ↑m.uncertainty := by
      have habs : |↑q * (x - ↑m.value)| ≤ |↑q| * ↑m.uncertainty := by
        rw [abs_mul]
        apply mul_le_mul_of_nonneg_left _ (abs_nonneg (↑q : ℝ))
        rw [abs_le]
        constructor <;> linarith
      exact le_of_abs_le habs
    linarith

/-! ### Uncertainty propagation: Subtraction -/

/-- Subtract two measurements, propagating uncertainty by addition.

For independent measurements, uncertainties ADD even for subtraction:
if x = v1 +- u1 and y = v2 +- u2, then x - y = (v1 - v2) +- (u1 + u2).

## Physics context
This is perhaps the most counterintuitive rule: subtracting measurements
does NOT decrease uncertainty. Both operations contribute to the total error. -/
def Measurement.subValues (m1 m2 : Measurement) : Measurement where
  experimentName := m1.experimentName ++ " - " ++ m2.experimentName
  source := "derived"
  doi := ""
  year := max m1.year m2.year
  value := m1.value - m2.value
  uncertainty := m1.uncertainty + m2.uncertainty
  uncertainty_nonneg := add_nonneg m1.uncertainty_nonneg m2.uncertainty_nonneg
  dimension := m1.dimension  -- caller ensures dimensional consistency

/-- The difference interval contains the pointwise difference of the original intervals.

If x in [v1-u1, v1+u1] and y in [v2-u2, v2+u2],
then x - y in [(v1-v2)-(u1+u2), (v1-v2)+(u1+u2)]. -/
theorem Measurement.subValues_interval_contains (m1 m2 : Measurement)
    (x : ℝ) (y : ℝ) (hx : x ∈ m1.interval) (hy : y ∈ m2.interval) :
    x - y ∈ (m1.subValues m2).interval := by
  simp only [interval, subValues, Set.mem_Icc] at *
  push_cast
  constructor <;> linarith

/-! ### Type checks and examples -/

#check Measurement
#check Measurement.interval
#check Measurement.interval_nonempty
#check Measurement.value_mem_interval
#check Measurement.addValues
#check Measurement.addValues_interval_contains
#check Measurement.scaleValue
#check Measurement.scaleValue_interval_contains
#check Measurement.subValues
#check Measurement.subValues_interval_contains

/-- Concrete instantiation test: a simple non-negative uncertainty. -/
example : (0 : ℚ) ≤ (1 / 5 : ℚ) := by norm_num

/-- Concrete instantiation test: a measurement exists and is well-formed. -/
example : Measurement := {
  experimentName := "test measurement"
  source := "test source"
  doi := ""
  year := 2024
  value := 242 / 100
  uncertainty := 20 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless
}

/-- A measurement with zero uncertainty has a singleton interval — and the
    example now proves it: the interval of the exact measurement below is
    `{42}` (s704 upgrade; the docstring previously claimed this without
    the proof). -/
example :
    ({ experimentName := "exact measurement"
       source := "test source"
       doi := ""
       year := 2024
       value := 42
       uncertainty := 0
       uncertainty_nonneg := le_refl 0
       dimension := Dimension.energy : Measurement }).interval = {(42 : ℝ)} := by
  unfold Measurement.interval
  norm_num

end PhysProof
