/- @dashboard
id: grav_entanglement_test
label: Gravitationally-Induced Entanglement (BMV) — proposed witness
domain: quantum_gravity
phase: 10
difficulty: easy
witness_level: proposed
blocks:
blockedBy: testable_prediction
desc: The Bose-Marletto-Vedral (BMV) tabletop proposal — two ~10^-14 kg masses held in spatial superposition (Stern-Gerlach / nanodiamond interferometers) for ~2 s at ~250 µm separation accumulate a gravitationally-induced relative phase of order ~1 rad; if that phase entangles the two masses, gravity cannot be a classical (LOCC) channel. This file encodes the PROPOSAL design parameters as Measurements (NOT a performed experiment) plus the load-bearing honesty caveat: gravitationally-induced entanglement (GIE) is a CONTESTED witness. A 2025 Nature result (Döner-Großardt / "Classical theories of gravity produce entanglement", Nature 2025, s41586-025-09595-7) exhibits semiclassical models that ALSO generate entanglement, breaking the LOCC premise the witness rests on. The contestation is encoded in the type signatures of two theorems, never hidden in prose: the naive "GIE ⟹ quantum gravity" inference is refuted by a semiclassical counterexample, and the valid inference is shown to REQUIRE the (disputed) LOCC premise.
relevance: BMV (Bose et al. PRL 119, 240401, 2017; Marletto-Vedral PRL 119, 240402, 2017) is the leading proposal for a laboratory test of the quantum nature of gravity. The argument: a local operation and classical communication (LOCC) channel cannot create entanglement between two systems; so if the Newtonian gravitational interaction entangles two masses each in spatial superposition, the gravitational field carried non-classical information and cannot be a classical mediator. The experiment is at the frontier of nanomechanical control and has NOT been performed. Critically, the LOCC-to-quantum inference is contested: the 2025 Nature result shows some semiclassical (classical-field) gravity models nonetheless produce entanglement, so observing GIE would not by itself prove gravity is quantized. This file states the proposal's detectable-phase regime honestly and pins the contestation in two type-level theorems — matching the project's "name the gap inside the statement" discipline.
ref: Bose et al., PRL 119, 240401 (2017); Marletto & Vedral, PRL 119, 240402 (2017); "Classical theories of gravity produce entanglement", Nature (2025)
url: https://doi.org/10.1103/PhysRevLett.119.240401
links:
  - Bose et al. 2017: Spin Entanglement Witness for Quantum Gravity | https://doi.org/10.1103/PhysRevLett.119.240401 | paper
  - Marletto & Vedral 2017: Gravitationally Induced Entanglement between Two Massive Particles is Sufficient Evidence of Quantum Effects in Gravity | https://doi.org/10.1103/PhysRevLett.119.240402 | paper
  - Classical theories of gravity produce entanglement (Nature 2025) | https://doi.org/10.1038/s41586-025-09595-7 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture two tiny masses, each smeared across two places at once and hung a quarter-millimeter apart: if the faint gravitational tug between them locks the pair into a shared quantum link, gravity must be doing something quantum. This file writes down the proposed lab recipe — speck-sized masses held steady for two seconds — and, just as importantly, bakes the honest fine print straight into the math: a 2025 result shows the same linkage could appear with nothing quantum going on (the dashed alternative), so the link alone isn't proof. It records a real, falsifiable test of **gravitationally-induced entanglement** without ever claiming the experiment has been run.
confidence: 64
breaks: A drawn line between two masses reads as generic correlation, but entanglement is a strictly stronger quantum link that line-art cannot distinguish from the classical case — the very distinction the 2025 caveat turns on.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="26" r="4" stroke="var(--text2)"/>
  <circle cx="16" cy="52" r="4" stroke="var(--text2)"/>
  <line x1="16" y1="30" x2="16" y2="48" stroke="var(--text2)"/>
  <circle cx="64" cy="26" r="4" stroke="var(--text2)"/>
  <circle cx="64" cy="52" r="4" stroke="var(--text2)"/>
  <line x1="64" y1="30" x2="64" y2="48" stroke="var(--text2)"/>
  <path d="M21 39 Q31 29 40 39 T59 39" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M21 45 Q40 64 59 45" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="40" cy="55" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: bmv_test_mass
  display_name: "BMV test mass (Bose et al. 2017 PROPOSAL — not yet performed)"
  lean_def: bmv_test_mass
  value: 1
  uncertainty: 0
  unit: "10^-14 kg (proposed)"
  theory_bound: "[0, 100]"
  theory_bound_name: "Nanomechanical mass regime realizable in a spatial superposition"
  pass: true
  reference: "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi: "10.1103/PhysRevLett.119.240401"
  year: 2017
  lab: "Proposal (UCL / Oxford); not yet performed"
- name: bmv_superposition_separation
  display_name: "BMV superposition separation (Bose et al. 2017 PROPOSAL)"
  lean_def: bmv_superposition_separation
  value: 250
  uncertainty: 0
  unit: "µm (proposed)"
  theory_bound: "[10, 1000]"
  theory_bound_name: "Stern-Gerlach / nanodiamond interferometer arm separation"
  pass: true
  reference: "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi: "10.1103/PhysRevLett.119.240401"
  year: 2017
  lab: "Proposal; not yet performed"
- name: bmv_required_coherence_time
  display_name: "BMV required coherence time (Bose et al. 2017 PROPOSAL)"
  lean_def: bmv_required_coherence_time
  value: 2
  uncertainty: 0
  unit: "s (proposed)"
  theory_bound: "[0, 10]"
  theory_bound_name: "Coherence time needed to accumulate an O(1) entangling phase"
  pass: true
  reference: "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi: "10.1103/PhysRevLett.119.240401"
  year: 2017
  lab: "Proposal; not yet performed"
- name: bmv_accumulated_entangling_phase
  display_name: "BMV accumulated entangling phase (Bose et al. 2017 PROPOSAL)"
  lean_def: bmv_accumulated_entangling_phase
  value: 1
  uncertainty: 0
  unit: "rad (proposed, ~ G m^2 t / (ħ d^3))"
  theory_bound: "[0.1, 10]"
  theory_bound_name: "Detectable-entanglement regime: an O(0.1-10) rad relative phase is needed for a measurable entanglement witness"
  pass: true
  reference: "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi: "10.1103/PhysRevLett.119.240401"
  year: 2017
  lab: "Proposal; not yet performed"
-/
/-
# Gravitationally-Induced Entanglement (BMV) — a proposed, contested witness

The Bose-Marletto-Vedral (BMV) experiment is the leading proposal for a
**tabletop test of the quantum nature of gravity**. Two masses (each
~10^-14 kg) are placed in spatial superpositions (via Stern-Gerlach or
nanodiamond interferometry), held ~250 µm apart for ~2 s. The Newtonian
gravitational interaction accumulates a relative phase of order ~1 rad. If
that phase **entangles** the two masses, then — because a local-operations-
and-classical-communication (LOCC) channel cannot create entanglement —
gravity carried non-classical information and is not a classical mediator.

## What this file does, and does not, claim

The experiment **has not been performed**. This file therefore does NOT
encode a measured entanglement. It encodes:

1. The **proposal's design parameters** (mass, separation, coherence time,
   accumulated phase) as `Measurement`s, each flagged `PROPOSAL`, with
   `witness_level: proposed` in the dashboard metadata.
2. A `TestablePrediction` asserting only that the proposed accumulated phase
   (~1 rad) falls in the **detectable-entanglement regime** [0.1, 10] — a
   statement about the design, not about an observation.
3. The **contestation, encoded in the type signatures of theorems** rather
   than buried in prose:
   - `naive_gie_witness_refuted_by_semiclassical` — the naive inference
     "GIE observed ⟹ gravity is non-classical" is *false* if a semiclassical
     theory can both entangle and be classical, which is exactly the 2025
     Nature finding (`s41586-025-09595-7`).
   - `bmv_witness_requires_locc` — the *valid* inference needs the LOCC
     premise as an explicit hypothesis; it is only as strong as that premise,
     and the 2025 result is precisely an attack on the premise.

This is the project's "name the gap inside the statement" discipline applied
to a frontier proposal: the witness is real, falsifiable, and honestly
labelled as contested.

## References

- Bose et al., "Spin Entanglement Witness for Quantum Gravity", PRL 119,
  240401 (2017).
- Marletto & Vedral, "Gravitationally Induced Entanglement between Two
  Massive Particles is Sufficient Evidence of Quantum Effects in Gravity",
  PRL 119, 240402 (2017).
- "Classical theories of gravity produce entanglement", Nature (2025),
  s41586-025-09595-7 — semiclassical models that also entangle.
-/

/- NARRATIVE
This file formalizes the Bose-Marletto-Vedral (BMV) tabletop proposal to test
the quantum nature of gravity, with the proposal's status held honest at the
type level. Four rational-literal Measurements encode the design parameters
(test mass ~10^-14 kg, superposition separation 250 µm, required coherence
time 2 s, accumulated entangling phase ~1 rad), each flagged PROPOSAL because
the experiment has not been performed. One TestablePrediction asserts only that
the proposed phase lies in the detectable-entanglement regime [0.1, 10]. The
honesty core is two general propositional theorems: naive_gie_witness_refuted_
by_semiclassical shows the inference "gravitationally-induced entanglement
implies gravity is non-classical" is refuted by a semiclassical counterexample
(the 2025 Nature result), and bmv_witness_requires_locc shows the valid
inference needs the contested LOCC premise as an explicit hypothesis. A Popper
falsifier schema completes the file (a former "holographic cross-reference"
theorem — positivity of a literal constant unrelated to the BMV phase — was
demoted to a docstring reference in session 647). Zero sorrys, zero axioms.
-/

/- REFERENCES
PAPER: Bose et al., "Spin Entanglement Witness for Quantum Gravity", Phys. Rev. Lett. 119, 240401 (2017)
  url: https://doi.org/10.1103/PhysRevLett.119.240401
  doi: 10.1103/PhysRevLett.119.240401
  cited_by: 900
  "Two masses each in a spatial superposition, coupled only by Newtonian gravity, become entangled; since LOCC cannot create entanglement, gravity must be non-classical. Design: ~10^-14 kg masses, ~250 µm separation, ~2 s coherence."

PAPER: Marletto & Vedral, "Gravitationally Induced Entanglement between Two Massive Particles is Sufficient Evidence of Quantum Effects in Gravity", Phys. Rev. Lett. 119, 240402 (2017)
  url: https://doi.org/10.1103/PhysRevLett.119.240402
  doi: 10.1103/PhysRevLett.119.240402
  cited_by: 800
  "Information-theoretic form of the BMV argument: a classical mediator cannot entangle two quantum systems, so observed gravitational entanglement witnesses non-classical features of the gravitational field."

PAPER: "Classical theories of gravity produce entanglement", Nature (2025)
  url: https://doi.org/10.1038/s41586-025-09595-7
  doi: 10.1038/s41586-025-09595-7
  cited_by: 20
  "Exhibits semiclassical (classical-field) gravity models that nonetheless generate entanglement between massive systems, showing that gravitationally-induced entanglement is not by itself sufficient evidence that gravity is quantized — the LOCC premise underlying the BMV inference can fail."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.QuantumGravity.BekensteinTest
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## BMV proposal design parameters (NOT a performed experiment) -/

/-- **BMV test mass** (PROPOSAL): ~1 × 10^-14 kg. Each of the two masses held
    in spatial superposition. Encoded in units of 10^-14 kg. This is a *design*
    parameter of the Bose et al. 2017 proposal — the experiment has not been
    performed. -/
def bmv_test_mass : Measurement where
  experimentName := "BMV test mass (PROPOSAL — not yet performed)"
  source := "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi := "10.1103/PhysRevLett.119.240401"
  year := 2017
  value := 1 -- × 10^-14 kg
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.mass_

/-- **BMV superposition separation** (PROPOSAL): ~250 µm between the two
    interferometer arms. Design parameter; not performed. -/
def bmv_superposition_separation : Measurement where
  experimentName := "BMV superposition separation (PROPOSAL)"
  source := "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi := "10.1103/PhysRevLett.119.240401"
  year := 2017
  value := 250 -- µm
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.length_

/-- **BMV required coherence time** (PROPOSAL): ~2 s, the time the
    superpositions must survive for an O(1) entangling phase to accumulate.
    Design parameter; not performed. -/
def bmv_required_coherence_time : Measurement where
  experimentName := "BMV required coherence time (PROPOSAL)"
  source := "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi := "10.1103/PhysRevLett.119.240401"
  year := 2017
  value := 2 -- s
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.time_

/-- **BMV accumulated entangling phase** (PROPOSAL): ~1 rad, the
    gravitationally-induced relative phase `φ ~ G m^2 t / (ħ d^3)` at the
    design point. A phase of order 0.1-10 rad is needed for a measurable
    entanglement witness. Design parameter; not performed. -/
def bmv_accumulated_entangling_phase : Measurement where
  experimentName := "BMV accumulated entangling phase (PROPOSAL)"
  source := "Bose et al., PRL 119, 240401 (2017) — PROPOSAL"
  doi := "10.1103/PhysRevLett.119.240401"
  year := 2017
  value := 1 -- rad
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-! ## Value theorems -/

/-- BMV accumulated entangling phase central value equals 1 rad. -/
theorem bmv_accumulated_entangling_phase_value :
    (bmv_accumulated_entangling_phase.value : ℝ) = 1 := by
  simp [bmv_accumulated_entangling_phase]

/-- The four BMV design parameters are all non-negative. -/
theorem bmv_parameters_nonneg :
    (0 : ℝ) ≤ (bmv_test_mass.value : ℝ) ∧
    (0 : ℝ) ≤ (bmv_superposition_separation.value : ℝ) ∧
    (0 : ℝ) ≤ (bmv_required_coherence_time.value : ℝ) ∧
    (0 : ℝ) ≤ (bmv_accumulated_entangling_phase.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [bmv_test_mass]
  · simp [bmv_superposition_separation]
  · simp [bmv_required_coherence_time]
  · simp [bmv_accumulated_entangling_phase]

/-! ## TestablePrediction: the proposal sits in the detectable regime -/

/-- Phantom type for the BMV detectability claim. -/
inductive BMVDetectabilityTest : Type

/-- The proposed accumulated phase (1 rad) lies in the detectable-entanglement
    regime [0.1, 10]. This asserts only that the *design* is in the regime
    where an entanglement witness would be measurable — NOT that entanglement
    has been observed. -/
noncomputable instance : TestablePrediction BMVDetectabilityTest where
  theoreticalBound := Set.Icc (1 / 10) 10
  measurement := bmv_accumulated_entangling_phase

/-- Consistency: the proposed phase 1 ± 0 ∈ [0.1, 10]. -/
theorem bmvDetectabilityTest_consistent :
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) := by
  change bmv_accumulated_entangling_phase.consistentWith (Set.Icc (1 / 10) 10)
  apply Measurement.consistentWith_Icc
  · norm_num [bmv_accumulated_entangling_phase]
  · norm_num [bmv_accumulated_entangling_phase]

/-! ## The contested-witness honesty core (encoded in the types) -/

/-- **The contestation, stated as a theorem (2025).** The *naive* reading of
    the BMV experiment is the implication "gravitationally-induced entanglement
    (`GIE`) ⟹ gravity is non-classical (`NonClassical`)". This theorem proves
    that naive reading is **false** whenever a single theory can exhibit both
    `GIE` and classicality — which is exactly the content of the 2025 Nature
    result ("Classical theories of gravity produce entanglement",
    `s41586-025-09595-7`): some semiclassical models entangle two masses while
    remaining classical.

    Logically this is the tautology `(P ∧ ¬Q) → ¬(P → Q)` with `P = GIE`,
    `Q = NonClassical`. The physics content is the *hypothesis*: the 2025 paper
    supplies the witness `GIE ∧ ¬NonClassical`. It is a genuine theorem (no
    axiom, no vacuity — the hypothesis is realizable, per the 2025 result), and
    it makes the contestation load-bearing rather than a footnote. -/
theorem naive_gie_witness_refuted_by_semiclassical
    {GIE NonClassical : Prop}
    (hSemiclassicalCounterexample : GIE ∧ ¬ NonClassical) :
    ¬ (GIE → NonClassical) :=
  fun hNaive => hSemiclassicalCounterexample.2 (hNaive hSemiclassicalCounterexample.1)

/-- **The valid witness requires the LOCC premise.** The sound version of the
    BMV inference is not "GIE ⟹ non-classical" but "GIE ∧ LOCC ⟹ non-classical",
    where `LOCC` is the premise that a local-operations-and-classical-
    communication channel cannot create entanglement. This theorem exhibits the
    valid inference with `LOCC` as an **explicit hypothesis**: the conclusion
    `NonClassical` is derivable only when the LOCC premise is supplied.

    Because the 2025 Nature result attacks exactly this premise (some
    semiclassical channels do create entanglement), the witness is only as
    strong as `LOCC`. Pinning `LOCC` in the type — rather than asserting
    `NonClassical` outright — is the honest encoding. -/
theorem bmv_witness_requires_locc
    {GIE NonClassical LOCC : Prop}
    (hInference : LOCC → GIE → NonClassical)
    (hLOCC : LOCC) (hGIE : GIE) :
    NonClassical :=
  hInference hLOCC hGIE

/-! ## Popper falsifier (schema for a future null result) -/

/-- **Popper-style falsifier for the quantum-mediator hypothesis.** The BMV
    experiment is falsifiable: if a theory `T` (gravity is mediated by a
    quantum field that generates entanglement) predicts a detectable entangling
    phase (`measuredPhase ≥ 0.1`), but a future performed experiment with the
    design parameters finds no entanglement (`measuredPhase < 0.1`) while
    coherence is maintained, then `T` is refuted.

    This is the falsification *schema* (parametric in `T` and the future
    `measuredPhase`); it does not assert a result, since the experiment has not
    been performed. It records that BMV is a genuine Popperian test. -/
theorem bmv_falsifier_no_entanglement (T : Prop) (measuredPhase : ℝ)
    (hPredict : T → measuredPhase ≥ (1 / 10))
    (hNullResult : measuredPhase < (1 / 10)) :
    ¬ T :=
  fun ht => absurd (hPredict ht) (not_le.mpr hNullResult)

/-! ## Holographic cross-reference (docstring-level) -/

/- **Cross-reference to the holographic sector** (docstring-level reference,
   not a named theorem). The BMV entangling phase is bounded (the design sits
   in [0.1, 10] rad), and any bounded region carries finite Bekenstein-Hawking
   entropy — see `bekensteinHawkingEntropy_pos` in `BekensteinTest`. Session
   647 audit: a prior named theorem here proved only
   `0 < bekensteinHawkingEntropy 1` (positivity of the literal constant `4π`),
   a statement that mentions neither the BMV phase nor the test masses — the
   `0 < c` vacuity pattern dressed as cross-module content, duplicated
   verbatim in `GravitonDispersionTest` under a different physics narrative.
   Demoted to this comment + the `#check` below per the audit's
   recommendation; a genuine connection (e.g. bounding the BMV phase by a
   function of the masses' Bekenstein entropy) remains future work. -/
#check @bekensteinHawkingEntropy_pos

/-! ## Type checks -/

#check bmv_test_mass
#check bmv_superposition_separation
#check bmv_required_coherence_time
#check bmv_accumulated_entangling_phase
#check bmv_accumulated_entangling_phase_value
#check bmv_parameters_nonneg
#check BMVDetectabilityTest
#check bmvDetectabilityTest_consistent
#check naive_gie_witness_refuted_by_semiclassical
#check bmv_witness_requires_locc
#check bmv_falsifier_no_entanglement

/-! ## Sorry / axiom regression guards -/

assert_no_sorry bmvDetectabilityTest_consistent
assert_no_sorry naive_gie_witness_refuted_by_semiclassical
assert_no_sorry bmv_witness_requires_locc
assert_no_sorry bmv_falsifier_no_entanglement

end PhysProof
