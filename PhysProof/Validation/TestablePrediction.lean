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

import PhysProof.Validation.Consistency
import PhysProof.Linter

set_option autoImplicit false
set_option relaxedAutoImplicit false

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
@[nolint barePropField]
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
