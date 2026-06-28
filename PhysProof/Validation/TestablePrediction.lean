/- @dashboard
id: testable_prediction
label: TestablePrediction Typeclass
phase: 10
difficulty: easy
blocks: higgs_test, wboson_test, glueball_test, asymptotic_freedom_test, cmb_test, gravitational_wave_test, neutrino_test, landauer_test, teleportation_test, casimir_qhe_test, qcd_test, gut_test, digital_test, electron_gminus2_test, lamb_shift_test, muon_gminus2_test, top_quark_test, quark_mass_test, cp_violation_test, black_hole_test, superconductor_test, constructive_qft_test
blockedBy: consistency
desc: Generic typeclass abstracting theory-vs-experiment validation pattern
relevance: Every testable prediction in PhysProof pairs a theoretical bound with an experimental measurement. This typeclass captures the common pattern from BellTest, BekensteinTest, and SpectralTest, enabling a single generic falsify theorem via modus tollens that works for all instances. Eliminates per-experiment falsification boilerplate and establishes a uniform pattern for all future theory-vs-experiment validations.
diffRationale: Pure typeclass definition with derived def and one-line mt proof. Zero sorrys expected.
ref: Popper, The Logic of Scientific Discovery (1959)
url: https://en.wikipedia.org/wiki/Falsifiability
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
---
# TestablePrediction: Generic Theory-vs-Experiment Pattern

This file defines the `TestablePrediction` typeclass that abstracts the common pattern
from BellTest, BekensteinTest, and SpectralTest into a reusable structure.

## Main definitions

- `TestablePrediction`            : typeclass pairing a theoretical bound with a measurement
- `TestablePrediction.isConsistent` : derived predicate -- measurement interval within bound
- `TestablePrediction.falsify`    : generic falsification theorem via modus tollens

## Physics context

Every scientific theory makes predictions about observable quantities. A testable
prediction encodes two pieces of data:
1. The **theoretical bound** on the observable (a set of reals)
2. The **experimental measurement** of that observable (with uncertainty)

Consistency means the measurement's uncertainty interval lies entirely within the
theoretical bound. Falsification is the contrapositive: if the measurement violates
the bound, the theory is false. This is Popper's falsifiability criterion formalized
in Lean.

## Design decisions

- D-01: `isConsistent` is a derived def (not a field), using `Measurement.consistentWith`
- D-02: Minimal fields only -- no `experimentName` or citation (those are in `Measurement`)
- D-04: Generic `falsify` uses `mt` once, works for all instances
- D-05: Typeclass defined here; instances in existing test files

## Connection to Yang-Mills

The mass gap claim will ultimately be a `TestablePrediction` instance: the theoretical
bound is the mass gap region (0, infinity), and the measurement will come from lattice
QCD glueball mass simulations. The same `falsify` theorem will apply.
-/

/- NARRATIVE
This file defines the TestablePrediction typeclass that abstracts the common
theory-vs-experiment validation pattern used across 25+ files in PhysProof. Every
testable prediction pairs a theoretical bound (a Set of reals) with an experimental
Measurement; consistency is a derived def (measurement interval contained in the bound),
and falsification is a one-line generic theorem via modus tollens that works for all
instances. This eliminates per-experiment falsification boilerplate: BellTest,
BekensteinTest, GlueballTest, and all other validation files instantiate this typeclass
with their specific bounds and measurements, then inherit the generic falsify theorem
automatically. The Yang-Mills mass gap itself will ultimately be a TestablePrediction
instance, with theoretical bound (0, infinity) and measurement from the lattice QCD
glueball spectrum.
-/

/- PLAIN
Think of a forecast that says "tomorrow will be between these two limits" — the green brackets — and a thermometer reading of "15, give or take 1," drawn as a dot with error bars. This file builds a reusable form that staples any such predicted **range** to any **measurement-with-error-bars** and checks whether the whole give-or-take window sits inside the predicted range. The amber reading fits cleanly inside, so the theory survives; the red reading pokes its window past the bracket, so the rule called **falsify** automatically declares that forecast wrong. The clever part: one short proof runs this check for every experiment in the project at once, so each new test inherits the wrongness-check for free.
confidence: 80
breaks: The two example readings can't show that ONE generic typeclass theorem (modus tollens / contrapositive) does the check for all experiments at once, and 'fits inside' is exact set-interval containment, not casual visual overlap.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="19,24 12,24 12,56 19,56" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="61,24 68,24 68,56 61,56" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="30" y1="33" x2="46" y2="33" stroke="var(--amber)"/>
  <line x1="30" y1="29" x2="30" y2="37" stroke="var(--amber)"/>
  <line x1="46" y1="29" x2="46" y2="37" stroke="var(--amber)"/>
  <circle cx="38" cy="33" r="2" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="53" y1="48" x2="75" y2="48" stroke="var(--red)"/>
  <line x1="53" y1="44" x2="53" y2="52" stroke="var(--red)"/>
  <line x1="75" y1="44" x2="75" y2="52" stroke="var(--red)"/>
  <circle cx="64" cy="48" r="2" fill="var(--red)" stroke="var(--red)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Popper, "The Logic of Scientific Discovery", Routledge (1959)
  url: https://doi.org/10.4324/9780203994627
  doi: 10.4324/9780203994627
  cited_by: 25000
  "Falsifiability as the demarcation criterion for science"

TEXTBOOK: Taylor, "An Introduction to Error Analysis", University Science Books, 2nd ed. (1997)
  url: https://www.uscibooks.com/taylornb.htm
  doi: 10.1063/1.882103
  cited_by: 6200
  "Interval containment as formal consistency between theory and experiment"
-/

import PhysProof.Validation.Consistency
import PhysProof.Linter

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ### The TestablePrediction typeclass -/

/-- A testable prediction pairs an experimental measurement with a theoretical bound.

    ## Physics context
    Every scientific theory makes predictions about observable quantities. A
    testable prediction encodes: (1) the theoretical bound on the quantity,
    and (2) the experimental measurement of that quantity. Consistency and
    falsification are derived from these two pieces of data.

    ## Usage
    Define a phantom type to label each experiment, then provide an instance:
    ```
    inductive MyExperiment : Type
    noncomputable instance : TestablePrediction MyExperiment where
      theoreticalBound := Set.Icc 0 (2 * Real.sqrt 2)
      measurement := myMeasurement
    ``` -/
class TestablePrediction (alpha : Type*) where
  /-- The theoretical bound on the observable quantity (as a set of reals) -/
  theoreticalBound : Set ℝ
  /-- The experimental measurement to compare against the bound -/
  measurement : Measurement

/-- A testable prediction is consistent if the measurement interval lies
    entirely within the theoretical bound.

    This is a derived def, not a field: consistency is computed from the
    two fields, ensuring all instances use the same definition.

    ## Physics context
    Consistency means the measurement's uncertainty interval [v-u, v+u]
    is a subset of the theoretical bound. This is the formal statement
    of "experiment agrees with theory." -/
noncomputable def TestablePrediction.isConsistent
    {alpha : Type*} [inst : TestablePrediction alpha] : Prop :=
  inst.measurement.consistentWith inst.theoreticalBound

/-- Generic falsification: if a theory T implies consistency of a testable
    prediction, but the prediction is NOT consistent, then T is false.

    This is modus tollens (mt) with a physics-meaningful name. It works
    for ALL TestablePrediction instances -- you never need to write a
    per-experiment falsification theorem again.

    ## Physics context
    Popper's falsifiability criterion: a theory is scientific iff it makes
    predictions that could be shown wrong by experiment. This theorem IS
    that criterion, applied generically to any TestablePrediction instance. -/
theorem TestablePrediction.falsify
    {alpha : Type*} [inst : TestablePrediction alpha]
    {T : Prop}
    (hTheory : T → TestablePrediction.isConsistent (alpha := alpha))
    (hViolation : ¬ TestablePrediction.isConsistent (alpha := alpha)) :
    ¬ T :=
  mt hTheory hViolation

/-! ### Type checks -/

#check @TestablePrediction
#check @TestablePrediction.isConsistent
#check @TestablePrediction.falsify

/-! ### Toy example: verify typeclass instantiation works -/

/-- Toy phantom type for testing. -/
inductive ToyExperiment : Type

/-- Toy measurement for testing. -/
private def toyMeasurement : Measurement where
  experimentName := "toy"
  source := "test"
  doi := ""
  year := 2024
  value := 5
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Toy instance to verify typeclass resolution. -/
noncomputable instance : TestablePrediction ToyExperiment where
  theoreticalBound := Set.Icc 0 10
  measurement := toyMeasurement

/-- Toy consistency: value 5 with uncertainty 1 gives [4, 6] in [0, 10]. -/
example : TestablePrediction.isConsistent (alpha := ToyExperiment) := by
  change toyMeasurement.consistentWith (Set.Icc 0 10)
  apply Measurement.consistentWith_Icc
  · simp [toyMeasurement]
  · simp [toyMeasurement]; norm_num

end PhysProof
