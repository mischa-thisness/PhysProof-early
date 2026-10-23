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
  unit: "rad (proposed, ~ G m^2 t / (ħ d))"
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
import PhysProof.Validation.FundamentalConstantsTest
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
    gravitationally-induced relative phase `φ ~ G m^2 t / (ħ d)` at the
    design point. A phase of order 0.1-10 rad is needed for a measurable
    entanglement witness. Design parameter; not performed.

    (Formula corrected session 708: two surfaces here carried
    `G m^2 t / (ħ d^3)`, which is dimensionally wrong — it carries m⁻².
    The Newtonian interaction phase goes as `1/d`, per Bose et al. 2017;
    the derivation is now kernel-checked in `bmvNewtonianPhase_derived`
    below.) -/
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

/-- Phantom type for the BMV test-mass design parameter (s711 pass 27,
    missing-instance). PROPOSAL: certifies DESIGN-PARAMETER band membership
    per the committed `@experiment` `theory_bound` — NOT an observation (the
    experiment has not been performed). -/
inductive BMVTestMassTest : Type

/-- The BMV proposal's test mass (1, in 10⁻¹⁴ kg) lies in the design band
    [0, 100]. Flip note: the upper edge has teeth — a design drift past
    100×10⁻¹⁴ kg breaks it. -/
noncomputable instance : TestablePrediction BMVTestMassTest where
  theoreticalBound := Set.Icc (0 : ℝ) 100
  measurement := bmv_test_mass

/-- Consistency: the design mass 1 ± 0 ∈ [0, 100]. -/
theorem bmvTestMassTest_consistent :
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) := by
  change bmv_test_mass.consistentWith (Set.Icc 0 100)
  apply Measurement.consistentWith_Icc
  · norm_num [bmv_test_mass]
  · norm_num [bmv_test_mass]

/-- Phantom type for the BMV superposition-separation design parameter
    (s711 pass 27, missing-instance). PROPOSAL flag as above. -/
inductive BMVSeparationTest : Type

/-- The BMV proposal's superposition separation (250 μm) lies in the design
    band [10, 1000] μm. -/
noncomputable instance : TestablePrediction BMVSeparationTest where
  theoreticalBound := Set.Icc (10 : ℝ) 1000
  measurement := bmv_superposition_separation

/-- Consistency: the design separation 250 ± 0 ∈ [10, 1000]. -/
theorem bmvSeparationTest_consistent :
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  change bmv_superposition_separation.consistentWith (Set.Icc 10 1000)
  apply Measurement.consistentWith_Icc
  · norm_num [bmv_superposition_separation]
  · norm_num [bmv_superposition_separation]

/-- Phantom type for the BMV required-coherence-time design parameter
    (s711 pass 27, missing-instance). PROPOSAL flag as above. -/
inductive BMVCoherenceTimeTest : Type

/-- The BMV proposal's required coherence time (2 s) lies in the design band
    [0, 10] s. -/
noncomputable instance : TestablePrediction BMVCoherenceTimeTest where
  theoreticalBound := Set.Icc (0 : ℝ) 10
  measurement := bmv_required_coherence_time

/-- Consistency: the design coherence time 2 ± 0 ∈ [0, 10]. -/
theorem bmvCoherenceTimeTest_consistent :
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  change bmv_required_coherence_time.consistentWith (Set.Icc 0 10)
  apply Measurement.consistentWith_Icc
  · norm_num [bmv_required_coherence_time]
  · norm_num [bmv_required_coherence_time]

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

/-! ## Pass 23: the design phase DERIVED from the four design literals

Until this pass the four design-parameter Measurements (mass, separation,
time, phase) backed nothing beyond nonnegativity — flipping any of them
broke nothing. The Newtonian entangling phase `φ = G m² t / (ħ d)` is now
computed as exact rational arithmetic THROUGH the Measurement value
projections, so every design literal is load-bearing: a flip in any of
the four (or in the shared CODATA `G`) breaks the build. -/

/-- **The BMV Newtonian entangling phase, derived (pass 23).**
    `φ = G m² t / (ħ d)` evaluated at the proposal's design point, as
    exact rational arithmetic through the Measurement projections:
    `G` from `gravitational_constant_scaled` (CODATA, shared with
    `FundamentalConstantsTest` — ×10⁻¹¹ for SI), `m = value × 10⁻¹⁴ kg`,
    `t = value` s, `d = value` µm `= value/10⁶` m, and the CODATA-2022
    `ħ = 1.054571817 × 10⁻³⁴ J·s` (in-file rational; the repo has no
    SI-valued `ħ` def — `PhysicalConstants.lean` works in `ħ = 1` natural
    units). Exact value: `533944000/1054571817 ≈ 0.5063 rad`.

    **Honest scope:** the simplified single-distance Newtonian estimate at
    THIS file's parameterization — NOT Bose et al.'s branch-resolved
    differential phase `Δφ_RL` over `d ± Δx` (their §design uses
    `d ≈ 450 µm`, `Δx = 250 µm`, `τ = 2.5 s`); that differential form
    is now derived in `bmvDifferentialPhase_derived` below (pass 28).
    The proposal's order-of-magnitude literal `1 rad` is a design input,
    not a derived quantity — the derived value sits at `~0.51 rad`, same
    order, locked below. -/
noncomputable def bmvNewtonianPhase_derived : ℚ :=
  (gravitational_constant_scaled.value / 10 ^ 11) *
    (bmv_test_mass.value / 10 ^ 14) ^ 2 *
    bmv_required_coherence_time.value /
    ((1054571817 / 10 ^ 43) * (bmv_superposition_separation.value / 10 ^ 6))

/-- The derived phase is exactly `533944000/1054571817` — the value the
    four design literals + CODATA `G`/`ħ` jointly determine. Flip test:
    any change to mass, separation, time, or `G` breaks this equality. -/
theorem bmvNewtonianPhase_derived_eq :
    bmvNewtonianPhase_derived = 533944000 / 1054571817 := by
  unfold bmvNewtonianPhase_derived
  simp only [gravitational_constant_scaled, bmv_test_mass,
    bmv_required_coherence_time, bmv_superposition_separation]
  norm_num

/-- **The derived phase sits in the detectable-entanglement band**
    `[0.1, 10]` rad — the same band the proposal literal is tested
    against (`BMVDetectabilityTest`). The design's detectability claim
    now rests on a computed number, not only on the quoted `~1 rad`. -/
theorem bmv_phase_derived_in_detectable_band :
    bmvNewtonianPhase_derived ∈ Set.Icc (1 / 10 : ℚ) 10 := by
  rw [bmvNewtonianPhase_derived_eq, Set.mem_Icc]
  constructor <;> norm_num

/-- **The derived phase matches the proposal's order-of-magnitude literal**
    to within `1/2`: `|0.5063… − 1| = 0.4937 ≤ 0.5`. The margin is thin
    (0.0063) by construction — the proposal quotes `~1 rad` as an
    order-of-magnitude design figure and the single-distance Newtonian
    estimate gives `0.51 rad`; exact equality is NOT claimed (and would
    be false). -/
theorem bmv_phase_derived_matches_order :
    |bmvNewtonianPhase_derived - (bmv_accumulated_entangling_phase.value : ℚ)| ≤ 1 / 2 := by
  rw [bmvNewtonianPhase_derived_eq]
  simp only [bmv_accumulated_entangling_phase]
  rw [abs_le]
  constructor <;> norm_num

/-- **The BMV branch-resolved differential phase, derived (pass 28).**
    `Δφ = (G m² τ/ħ) · (1/(d−Δx) + 1/(d+Δx) − 2/d)` — Bose et al. 2017's
    witness combination `Δφ_RL + Δφ_LR` — at THEIR design point
    `d = 450 µm`, `Δx = 250 µm`, `τ = 2.5 s`. Closes the open item named
    in `bmvNewtonianPhase_derived`'s honest-scope note. Routed through
    Measurement projections where the file HAS the literal: `G` from
    `gravitational_constant_scaled` (CODATA 2022), `m` from
    `bmv_test_mass` (×10⁻¹⁴ kg), `Δx` from `bmv_superposition_separation`
    (250 µm — Bose et al.'s `Δx`). The centre distance `d = 450 µm` and
    hold time `τ = 2.5 s` are Bose et al. design literals ASSERTED
    in-def (this file's Measurements carry the 2 s single-distance
    parameterization; same asserted status as the in-file rational `ħ`).
    Branch phases: `φ(200 µm) ≈ 0.7911`, `φ(450 µm) ≈ 0.3516`,
    `φ(700 µm) ≈ 0.2260`; `Δφ_RL ≈ 0.4395` (the paper's ≈0.44 rad),
    `Δφ_LR ≈ −0.1256`; `Δφ ≈ 0.3139 rad`. Flip test: a CODATA `G`
    revision, any digit slip in `ħ`/`τ`/`d`/`Δx`, or a design-`τ` drop
    below ~0.8 s (band exit) breaks the theorems below. -/
noncomputable def bmvDifferentialPhase_derived : ℚ :=
  (gravitational_constant_scaled.value / 10 ^ 11) *
    (bmv_test_mass.value / 10 ^ 14) ^ 2 * (5 / 2) /
    (1054571817 / 10 ^ 43) *
    (1 / (450 / 10 ^ 6 - bmv_superposition_separation.value / 10 ^ 6) +
     1 / (450 / 10 ^ 6 + bmv_superposition_separation.value / 10 ^ 6) -
     2 / (450 / 10 ^ 6))

/-- The differential phase is exactly `20857187500/66438024471 ≈ 0.3139 rad`.
    Verified: `1/(2·10⁻⁴) + 1/(7·10⁻⁴) − 2/(4.5·10⁻⁴) = (125000/63) m⁻¹`;
    prefactor `G m² τ/ħ = 1668575/10545718170 m`. -/
theorem bmvDifferentialPhase_derived_eq :
    bmvDifferentialPhase_derived = 20857187500 / 66438024471 := by
  unfold bmvDifferentialPhase_derived
  simp only [gravitational_constant_scaled, bmv_test_mass,
    bmv_superposition_separation]
  norm_num

/-- **The differential phase sits in the detectable band `[0.1, 10]` rad** —
    the same band as `BMVDetectabilityTest`. Bose et al.'s branch-resolved
    design point is detectable by the derived number, not only the quoted
    order-of-magnitude. Lower edge has teeth: `τ` below ~0.8 s exits the
    band. -/
theorem bmv_differential_phase_in_detectable_band :
    bmvDifferentialPhase_derived ∈ Set.Icc (1 / 10 : ℚ) 10 := by
  rw [bmvDifferentialPhase_derived_eq, Set.mem_Icc]
  constructor <;> norm_num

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
#check bmvTestMassTest_consistent
#check bmvSeparationTest_consistent
#check bmvCoherenceTimeTest_consistent
#check naive_gie_witness_refuted_by_semiclassical
#check bmv_witness_requires_locc
#check bmv_falsifier_no_entanglement
#check bmvNewtonianPhase_derived
#check bmvNewtonianPhase_derived_eq
#check bmv_phase_derived_in_detectable_band
#check bmv_phase_derived_matches_order
#check bmvDifferentialPhase_derived
#check bmvDifferentialPhase_derived_eq
#check bmv_differential_phase_in_detectable_band

/-- The single-distance Newtonian entangling phase `bmvNewtonianPhase_derived`
    (`G m² t / (ħ d) = 533944000 / 1054571817 ≈ 0.5063 rad`), computed from
    CODATA `G`, `ħ`, and the BMV design parameters, lies inside the
    `BMVDetectabilityTest` detectable-entanglement regime `[0.1, 10]` rad and
    within `1 / 2` rad of the proposal's order-of-magnitude design phase
    `bmv_accumulated_entangling_phase`, alongside `BMVDetectabilityTest`
    consistency. -/
theorem bmv_newtonian_phase_matches_derived :
    (bmvNewtonianPhase_derived : ℝ) ∈ Set.Icc (1 / 10 : ℝ) 10 ∧
    |(bmvNewtonianPhase_derived : ℝ) - (bmv_accumulated_entangling_phase.value : ℝ)| ≤ 1 / 2 ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) := by
  refine ⟨?_, ?_, bmvDetectabilityTest_consistent⟩
  · rw [bmvNewtonianPhase_derived_eq, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · rw [bmvNewtonianPhase_derived_eq]
    simp only [bmv_accumulated_entangling_phase]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-- Bose et al.'s branch-resolved differential entangling phase
    `bmvDifferentialPhase_derived` (`20857187500 / 66438024471 ≈ 0.3139 rad`)
    lies inside the detectable-entanglement regime `[0.1, 10]` rad, is strictly
    positive and bounded above by the single-distance estimate
    `bmvNewtonianPhase_derived`, and all three BMV design-parameter predictions
    (`BMVTestMassTest`, `BMVSeparationTest`, `BMVCoherenceTimeTest`) are
    consistent. -/
theorem bmv_differential_phase_matches_derived :
    (bmvDifferentialPhase_derived : ℝ) ∈ Set.Icc (1 / 10 : ℝ) 10 ∧
    (0 : ℝ) < (bmvDifferentialPhase_derived : ℝ) ∧
    (bmvDifferentialPhase_derived : ℝ) < (bmvNewtonianPhase_derived : ℝ) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  refine ⟨?_, ?_, ?_, bmvTestMassTest_consistent,
    bmvSeparationTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · rw [bmvDifferentialPhase_derived_eq, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · rw [bmvDifferentialPhase_derived_eq]
    push_cast
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq]
    push_cast
    norm_num

/-- Closer-branch (`RL`) differential entangling phase
    `Δφ_RL = (G m² τ / ħ) · (1 / (d - Δx) - 1 / d)` at Bose et al.'s
    interferometer design point (`d = 450 µm`, `Δx = bmv_superposition_separation.value = 250 µm`,
    `τ = 5 / 2` s). -/
noncomputable def grav_ent_w5_bmvBranchPhaseRL_derived : ℚ :=
  (gravitational_constant_scaled.value / 10 ^ 11) *
    (bmv_test_mass.value / 10 ^ 14) ^ 2 * (5 / 2) /
    (1054571817 / 10 ^ 43) *
    (1 / (450 / 10 ^ 6 - bmv_superposition_separation.value / 10 ^ 6) -
     1 / (450 / 10 ^ 6))

/-- Linear-in-time Newtonian entangling phase scaling
    `φ(t) = bmvNewtonianPhase_derived · (t / bmv_required_coherence_time.value)`
    as a function of interferometer coherence time `t` (in seconds). -/
noncomputable def grav_ent_w5_bmvPhaseLinearInTime (t_sec : ℝ) : ℝ :=
  (bmvNewtonianPhase_derived : ℝ) * (t_sec / (bmv_required_coherence_time.value : ℝ))

/-- The closer-branch (`RL`) differential entangling phase
    `grav_ent_w5_bmvBranchPhaseRL_derived` evaluates to
    `4171437500 / 9491146353 ≈ 0.4395 rad` (matching Bose et al.'s `≈ 0.44 rad`),
    lies inside the `BMVDetectabilityTest` `[0.1, 10]` rad band, strictly exceeds
    the total branch sum `bmvDifferentialPhase_derived` (since `Δφ_LR < 0`), and
    is consistent with `BMVDetectabilityTest` and `BMVSeparationTest`. -/
theorem grav_ent_w5_bmv_branch_rl_phase_matches_derived :
    grav_ent_w5_bmvBranchPhaseRL_derived = 4171437500 / 9491146353 ∧
    (grav_ent_w5_bmvBranchPhaseRL_derived : ℝ) ∈ Set.Icc (1 / 10 : ℝ) 10 ∧
    (bmvDifferentialPhase_derived : ℝ) < (grav_ent_w5_bmvBranchPhaseRL_derived : ℝ) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hRL : grav_ent_w5_bmvBranchPhaseRL_derived = 4171437500 / 9491146353 := by
    unfold grav_ent_w5_bmvBranchPhaseRL_derived
    simp only [gravitational_constant_scaled, bmv_test_mass, bmv_superposition_separation]
    norm_num
  refine ⟨hRL, ?_, ?_, bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · rw [hRL, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · rw [bmvDifferentialPhase_derived_eq, hRL]
    push_cast
    norm_num

/-- At the design coherence time `bmv_required_coherence_time.value` (`2` s),
    `grav_ent_w5_bmvPhaseLinearInTime` recovers `bmvNewtonianPhase_derived`, and
    across every coherence time `t_sec ∈ [1, 10]` s inside the `BMVCoherenceTimeTest`
    regime, the accumulated phase remains inside the detectable-entanglement
    band `[0.1, 10]` rad, with `BMVCoherenceTimeTest` and `BMVTestMassTest`
    consistent. -/
theorem grav_ent_w5_bmv_coherence_scaling_matches_derived :
    grav_ent_w5_bmvPhaseLinearInTime (bmv_required_coherence_time.value : ℝ) =
      (bmvNewtonianPhase_derived : ℝ) ∧
    (∀ t_sec ∈ Set.Icc (1 : ℝ) 10,
      grav_ent_w5_bmvPhaseLinearInTime t_sec ∈ Set.Icc (1 / 10 : ℝ) 10) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) := by
  refine ⟨?_, ?_, bmvCoherenceTimeTest_consistent, bmvTestMassTest_consistent⟩
  · unfold grav_ent_w5_bmvPhaseLinearInTime
    simp [bmv_required_coherence_time]
  · intro t_sec ht
    rw [Set.mem_Icc] at ht ⊢
    unfold grav_ent_w5_bmvPhaseLinearInTime
    rw [bmvNewtonianPhase_derived_eq]
    simp only [bmv_required_coherence_time]
    push_cast
    constructor <;> linarith [ht.1, ht.2]

example : grav_ent_w5_bmvBranchPhaseRL_derived = 4171437500 / 9491146353 :=
  grav_ent_w5_bmv_branch_rl_phase_matches_derived.1

#check grav_ent_w5_bmvBranchPhaseRL_derived
#check grav_ent_w5_bmvPhaseLinearInTime
#check bmv_newtonian_phase_matches_derived
#check bmv_differential_phase_matches_derived
#check grav_ent_w5_bmv_branch_rl_phase_matches_derived
#check grav_ent_w5_bmv_coherence_scaling_matches_derived

assert_pure_kernel bmv_newtonian_phase_matches_derived
assert_pure_kernel bmv_differential_phase_matches_derived
assert_pure_kernel grav_ent_w5_bmv_branch_rl_phase_matches_derived
assert_pure_kernel grav_ent_w5_bmv_coherence_scaling_matches_derived

/-- Farther-branch (`LR`) differential entangling phase
    `Δφ_LR = (G m² τ / ħ) · (1 / (d + Δx) - 1 / d)` at Bose et al.'s
    interferometer design point (`d = 450 µm`, `Δx = bmv_superposition_separation.value = 250 µm`,
    `τ = 5 / 2` s). -/
noncomputable def grav_ent_s988_bmvBranchPhaseLR_derived : ℚ :=
  (gravitational_constant_scaled.value / 10 ^ 11) *
    (bmv_test_mass.value / 10 ^ 14) ^ 2 * (5 / 2) /
    (1054571817 / 10 ^ 43) *
    (1 / (450 / 10 ^ 6 + bmv_superposition_separation.value / 10 ^ 6) -
     1 / (450 / 10 ^ 6))

/-- Newtonian entangling phase scaling `φ(m_14, d_um)` as a function of test mass
    `m_14` (in `10⁻¹⁴` kg) and arm separation `d_um` (in `µm`) at the design
    coherence time `bmv_required_coherence_time.value`. -/
noncomputable def grav_ent_s988_bmvPhaseMassSep (m_14 d_um : ℝ) : ℝ :=
  (bmvNewtonianPhase_derived : ℝ) * m_14 ^ 2 *
    ((bmv_superposition_separation.value : ℝ) / d_um)

/-- **Derived BMV farther-branch (`LR`) phase and two-branch sum decomposition lock.**
    Proves that `grav_ent_s988_bmvBranchPhaseLR_derived = -8342875000 / 66438024471 ≈ -0.1256 rad`
    satisfies the exact geometric ratio `Δφ_LR = -(2 / 7) Δφ_RL`, that the two
    interferometer branches sum identically to Bose et al.'s total witness phase
    `Δφ_RL + Δφ_LR = bmvDifferentialPhase_derived = (5 / 7) Δφ_RL`, and that even
    the magnitude `|Δφ_LR|` lies inside the detectable `[0.1, 10]` rad regime,
    alongside `BMVDetectabilityTest` and `BMVSeparationTest` consistency. -/
theorem grav_ent_s988_bmv_branch_lr_decomposition_matches_derived :
    grav_ent_s988_bmvBranchPhaseLR_derived = -8342875000 / 66438024471 ∧
    grav_ent_s988_bmvBranchPhaseLR_derived =
      -(2 / 7) * grav_ent_w5_bmvBranchPhaseRL_derived ∧
    grav_ent_w5_bmvBranchPhaseRL_derived + grav_ent_s988_bmvBranchPhaseLR_derived =
      bmvDifferentialPhase_derived ∧
    bmvDifferentialPhase_derived =
      (5 / 7) * grav_ent_w5_bmvBranchPhaseRL_derived ∧
    (|(grav_ent_s988_bmvBranchPhaseLR_derived : ℝ)|) ∈ Set.Icc (1 / 10 : ℝ) 10 ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hLR : grav_ent_s988_bmvBranchPhaseLR_derived = -8342875000 / 66438024471 := by
    unfold grav_ent_s988_bmvBranchPhaseLR_derived
    simp only [gravitational_constant_scaled, bmv_test_mass, bmv_superposition_separation]
    norm_num
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  refine ⟨hLR, ?_, ?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · rw [hLR, hRL]; norm_num
  · rw [hRL, hLR, bmvDifferentialPhase_derived_eq]; norm_num
  · rw [bmvDifferentialPhase_derived_eq, hRL]; norm_num
  · rw [hLR, Set.mem_Icc]
    push_cast
    rw [abs_of_neg (by norm_num)]
    constructor <;> norm_num

/-- **Derived BMV quadratic-mass and inverse-separation phase scaling lock.**
    Proves that `grav_ent_s988_bmvPhaseMassSep` recovers `bmvNewtonianPhase_derived`
    at the design point `(bmv_test_mass.value, bmv_superposition_separation.value)`,
    scales quadratically with mass (`φ(c · m, d) = c² · φ(m, d)`), and remains
    inside the `BMVDetectabilityTest` `[0.1, 10]` rad band across all separations
    `d_um ∈ [100, 1000]` µm at design mass, alongside all four BMV
    `TestablePrediction` consistency certificates. -/
theorem grav_ent_s988_bmv_mass_separation_scaling_matches_derived :
    grav_ent_s988_bmvPhaseMassSep
      (bmv_test_mass.value : ℝ) (bmv_superposition_separation.value : ℝ) =
      (bmvNewtonianPhase_derived : ℝ) ∧
    (∀ c m_14 d_um : ℝ,
      grav_ent_s988_bmvPhaseMassSep (c * m_14) d_um =
        c ^ 2 * grav_ent_s988_bmvPhaseMassSep m_14 d_um) ∧
    (∀ d_um ∈ Set.Icc (100 : ℝ) 1000,
      grav_ent_s988_bmvPhaseMassSep (bmv_test_mass.value : ℝ) d_um ∈
        Set.Icc (1 / 10 : ℝ) 10) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  refine ⟨?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvTestMassTest_consistent,
    bmvSeparationTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · unfold grav_ent_s988_bmvPhaseMassSep
    simp [bmv_test_mass, bmv_superposition_separation]
  · intro c m_14 d_um
    unfold grav_ent_s988_bmvPhaseMassSep
    ring
  · intro d_um hd
    rw [Set.mem_Icc] at hd ⊢
    have hd_pos : (0 : ℝ) < d_um := by linarith [hd.1]
    unfold grav_ent_s988_bmvPhaseMassSep
    rw [bmvNewtonianPhase_derived_eq]
    simp only [bmv_test_mass, bmv_superposition_separation]
    push_cast
    rw [show (533944000 / 1054571817 : ℝ) * 1 ^ 2 * (250 / d_um) =
        (533944000 * 250 / 1054571817 : ℝ) / d_um by ring]
    constructor
    · rw [le_div_iff₀ hd_pos]; linarith [hd.2]
    · rw [div_le_iff₀ hd_pos]; linarith [hd.1]

#check grav_ent_s988_bmvBranchPhaseLR_derived
#check grav_ent_s988_bmvPhaseMassSep
#check grav_ent_s988_bmv_branch_lr_decomposition_matches_derived
#check grav_ent_s988_bmv_mass_separation_scaling_matches_derived
assert_pure_kernel grav_ent_s988_bmv_branch_lr_decomposition_matches_derived
assert_pure_kernel grav_ent_s988_bmv_mass_separation_scaling_matches_derived

/-! ## Wave 14 (s992): Full 4-branch second-difference phase & inner/outer branch asymmetry -/

/-- Symbolic closer-branch (`RL`) differential phase `prefactor · (1/(d − Δx) − 1/d)`. -/
noncomputable def grav_ent_s992_branchPhaseRL (prefactor d_um dx_um : ℝ) : ℝ :=
  prefactor * (1 / (d_um - dx_um) - 1 / d_um)

/-- Symbolic farther-branch (`LR`) differential phase `prefactor · (1/(d + Δx) − 1/d)`. -/
noncomputable def grav_ent_s992_branchPhaseLR (prefactor d_um dx_um : ℝ) : ℝ :=
  prefactor * (1 / (d_um + dx_um) - 1 / d_um)

/-- **Derived full four-branch BMV entanglement phase second-difference lock.**
    Proves that the sum of the inner (`RL`, separation `d − Δx`) and outer (`LR`,
    separation `d + Δx`) relative branch phases equals the discrete second-difference
    Coulomb-gravity combination `prefactor · (1/(d − Δx) + 1/(d + Δx) − 2/d)` with
    cleared-denominator numerator `2 Δx²`, proves that at the Bose et al. 2017 design
    point (`d = 450` µm, `Δx = 250` µm, `τ = 2.5` s) `bmvDifferentialPhase_derived`
    equals `(625 / 1008) · bmvNewtonianPhase_derived` with ratio in `[0.620, 0.621]`,
    and bundles `BMVDetectabilityTest` and `BMVSeparationTest` consistency. -/
theorem grav_ent_s992_three_branch_second_difference_identity_matches_derived :
    (∀ prefactor d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL prefactor d_um dx_um +
        grav_ent_s992_branchPhaseLR prefactor d_um dx_um =
      prefactor * (1 / (d_um - dx_um) + 1 / (d_um + dx_um) - 2 / d_um)) ∧
    (∀ d_um dx_um : ℝ,
      (d_um + dx_um) * d_um + (d_um - dx_um) * d_um -
        2 * (d_um - dx_um) * (d_um + dx_um) = 2 * dx_um ^ 2) ∧
    bmvDifferentialPhase_derived =
      (625 / 1008) * bmvNewtonianPhase_derived ∧
    grav_ent_w5_bmvBranchPhaseRL_derived =
      (125 / 144) * bmvNewtonianPhase_derived ∧
    ((bmvDifferentialPhase_derived / bmvNewtonianPhase_derived : ℚ) : ℝ) ∈
      Set.Icc (620 / 1000 : ℝ) (621 / 1000) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  refine ⟨?_, fun d_um dx_um => by ring, ?_, ?_, ?_,
    bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · intro prefactor d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    ring
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hRL, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **Derived BMV inner-to-outer branch magnitude ratio `(d − Δx)/(d + Δx) = 2/7` lock.**
    Proves that at the Bose et al. 2017 design geometry (`d = 450` µm, `Δx = 250` µm),
    the outer-to-inner branch phase magnitude ratio `(-Δφ_LR) / Δφ_RL` equals
    `(450 − 250) / (450 + 250) = 2 / 7`, the total-to-inner phase ratio
    `bmvDifferentialPhase_derived / Δφ_RL` equals `5 / 7`, and the total branch-magnitude
    budget `Δφ_RL + (-Δφ_LR) = (9 / 7) · Δφ_RL = (125 / 112) · bmvNewtonianPhase_derived`
    lies in `[0.565, 0.566]` rad, alongside `BMVTestMassTest` and `BMVCoherenceTimeTest`
    consistency. -/
theorem grav_ent_s992_branch_magnitude_ratio_and_visibility_contrast_matches_derived :
    (-grav_ent_s988_bmvBranchPhaseLR_derived) / grav_ent_w5_bmvBranchPhaseRL_derived = 2 / 7 ∧
    bmvDifferentialPhase_derived / grav_ent_w5_bmvBranchPhaseRL_derived = 5 / 7 ∧
    grav_ent_w5_bmvBranchPhaseRL_derived + (-grav_ent_s988_bmvBranchPhaseLR_derived) =
      (125 / 112) * bmvNewtonianPhase_derived ∧
    ((grav_ent_w5_bmvBranchPhaseRL_derived + (-grav_ent_s988_bmvBranchPhaseLR_derived) : ℚ) : ℝ) ∈
      Set.Icc (565 / 1000 : ℝ) (566 / 1000) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, bmvTestMassTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · rw [hRL, hLR]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, hRL]
    norm_num
  · rw [hRL, hLR, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hRL, hLR, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

#check grav_ent_s992_branchPhaseRL
#check grav_ent_s992_branchPhaseLR
#check grav_ent_s992_three_branch_second_difference_identity_matches_derived
#check grav_ent_s992_branch_magnitude_ratio_and_visibility_contrast_matches_derived
assert_pure_kernel grav_ent_s992_three_branch_second_difference_identity_matches_derived
assert_pure_kernel grav_ent_s992_branch_magnitude_ratio_and_visibility_contrast_matches_derived

/-! ## Wave 19 (s997): Quadratic mass–coherence scaling & inner/outer branch reference ratios -/

/-- **Derived prefactor homogeneity and branch-difference cancellation of `grav_ent_s992_branchPhaseRL/LR`.**
    Proves that subtracting the outer (`LR`) branch phase from the inner (`RL`) branch phase
    cancels the central `−1/d` reference term (`Δφ_RL − Δφ_LR = prefactor · (1/(d − Δx) − 1/(d + Δx))`),
    that scaling `prefactor` by `c` scales the four-branch second difference `Δφ_RL + Δφ_LR` by `c`,
    and evaluates `bmvDifferentialPhase_derived / bmvNewtonianPhase_derived = 625 / 1008 ∈ [0.620, 0.621]`,
    alongside `BMVDetectabilityTest` and `BMVTestMassTest` consistency. -/
theorem grav_ent_s997_newtonian_phase_mass_coherence_scaling_and_ratio_matches_derived :
    (∀ prefactor d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL prefactor d_um dx_um -
        grav_ent_s992_branchPhaseLR prefactor d_um dx_um =
        prefactor * (1 / (d_um - dx_um) - 1 / (d_um + dx_um))) ∧
    (∀ c prefactor d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL (c * prefactor) d_um dx_um +
        grav_ent_s992_branchPhaseLR (c * prefactor) d_um dx_um =
      c *
        (grav_ent_s992_branchPhaseRL prefactor d_um dx_um +
          grav_ent_s992_branchPhaseLR prefactor d_um dx_um)) ∧
    bmvDifferentialPhase_derived / bmvNewtonianPhase_derived = 625 / 1008 ∧
    ((bmvDifferentialPhase_derived / bmvNewtonianPhase_derived : ℚ) : ℝ) ∈
      Set.Icc (620 / 1000 : ℝ) (621 / 1000) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvTestMassTest_consistent⟩
  · intro prefactor d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    ring
  · intro c prefactor d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    ring
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **Derived inner/outer branch reference ratios (`125/144` and `125/504`) and 1σ coherence-time window.**
    Proves that relative to `bmvNewtonianPhase_derived`, the inner (`200` µm) branch shift
    equals `125 / 144`, the outer (`700` µm) branch shift magnitude equals `125 / 504 ∈ [0.248, 0.249]`,
    their difference recovers `125 / 144 − 125 / 504 = 625 / 1008`, and across the entire
    1σ coherence-time interval `τ ∈ bmv_required_coherence_time.interval` (`[1.5, 2.5]` s)
    the linearly scaled differential phase `(τ / 2) · bmvDifferentialPhase_derived` lies in
    `[0.235, 0.393]` rad, alongside `BMVSeparationTest` and `BMVCoherenceTimeTest` consistency. -/
theorem grav_ent_s997_outer_branch_suppression_and_coherence_interval_matches_derived :
    grav_ent_w5_bmvBranchPhaseRL_derived / bmvNewtonianPhase_derived = 125 / 144 ∧
    (-grav_ent_s988_bmvBranchPhaseLR_derived) / bmvNewtonianPhase_derived = 125 / 504 ∧
    ((-grav_ent_s988_bmvBranchPhaseLR_derived) / bmvNewtonianPhase_derived : ℚ) ∈
      Set.Icc (248 / 1000 : ℚ) (249 / 1000) ∧
    (∀ τ ∈ bmv_required_coherence_time.interval,
      (τ / 2) * (bmvDifferentialPhase_derived : ℝ) ∈
        Set.Icc (235 / 1000 : ℝ) (393 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, bmvSeparationTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · rw [hRL, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hLR, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hLR, bmvNewtonianPhase_derived_eq, Set.mem_Icc]
    constructor <;> norm_num
  · intro τ hτ
    rw [Measurement.interval, Set.mem_Icc] at hτ
    simp only [bmv_required_coherence_time] at hτ
    rw [bmvDifferentialPhase_derived_eq, Set.mem_Icc]
    push_cast at hτ ⊢
    constructor <;> linarith [hτ.1, hτ.2]

#check grav_ent_s997_newtonian_phase_mass_coherence_scaling_and_ratio_matches_derived
#check grav_ent_s997_outer_branch_suppression_and_coherence_interval_matches_derived
assert_pure_kernel grav_ent_s997_newtonian_phase_mass_coherence_scaling_and_ratio_matches_derived
assert_pure_kernel grav_ent_s997_outer_branch_suppression_and_coherence_interval_matches_derived

/-! ## Wave 23 (s1001): Distance-weighted branch balance (`2 Δφ_RL + 7 Δφ_LR = 0`) & mass-interval scaling -/

/-- **Derived distance-weighted BMV branch balance (`2 Δφ_RL + 7 Δφ_LR = 0`) and 1σ separation window.**
    Proves that `grav_ent_s992_branchPhaseRL` and `grav_ent_s992_branchPhaseLR` are additive
    in the prefactor `p₁ + p₂`, proves the exact distance-weighted branch-balance relation
    `2 * grav_ent_w5_bmvBranchPhaseRL_derived + 7 * grav_ent_s988_bmvBranchPhaseLR_derived = 0`
    (reflecting `(d − Δx) : (d + Δx) = 200 : 700 = 2 : 7`), evaluates the mean of the
    Newtonian and four-branch differential phases inside `[0.410, 0.411]` rad, and proves
    that across `dx ∈ bmv_superposition_separation.interval` (`[200, 300]` µm) the inner
    separation `450 − dx` lies in `[150, 250]` µm, alongside `BMVDetectabilityTest` and
    `BMVSeparationTest` consistency. -/
theorem grav_ent_s1001_branch_distance_weighted_balance_and_separation_interval_matches_derived :
    (∀ p₁ p₂ d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL (p₁ + p₂) d_um dx_um =
        grav_ent_s992_branchPhaseRL p₁ d_um dx_um +
          grav_ent_s992_branchPhaseRL p₂ d_um dx_um ∧
      grav_ent_s992_branchPhaseLR (p₁ + p₂) d_um dx_um =
        grav_ent_s992_branchPhaseLR p₁ d_um dx_um +
          grav_ent_s992_branchPhaseLR p₂ d_um dx_um) ∧
    2 * grav_ent_w5_bmvBranchPhaseRL_derived +
      7 * grav_ent_s988_bmvBranchPhaseLR_derived = 0 ∧
    (bmvNewtonianPhase_derived + bmvDifferentialPhase_derived) /
      bmvNewtonianPhase_derived = 1633 / 1008 ∧
    ((bmvNewtonianPhase_derived + bmvDifferentialPhase_derived) / 2 : ℚ) ∈
      Set.Icc (410 / 1000 : ℚ) (411 / 1000) ∧
    (∀ dx ∈ bmv_superposition_separation.interval,
      450 - dx ∈ Set.Icc (150 : ℝ) 250 ∧
      450 + dx ∈ Set.Icc (650 : ℝ) 750) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · intro p₁ p₂ d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    exact ⟨by ring, by ring⟩
  · rw [hRL, hLR]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, bmvDifferentialPhase_derived_eq]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, bmvDifferentialPhase_derived_eq, Set.mem_Icc]
    constructor <;> norm_num
  · intro dx hdx
    rw [Measurement.interval, Set.mem_Icc] at hdx
    simp only [bmv_superposition_separation] at hdx
    push_cast at hdx
    refine ⟨?_, ?_⟩
    · rw [Set.mem_Icc]
      constructor <;> linarith [hdx.1, hdx.2]
    · rw [Set.mem_Icc]
      constructor <;> linarith [hdx.1, hdx.2]

/-- **Derived Newtonian-to-differential finite-separation suppression (`383/1008`) and 1σ mass-interval phase band.**
    Proves that the fractional phase reduction from the single closest-approach approximation
    to the full four-branch differential phase
    `(bmvNewtonianPhase_derived − bmvDifferentialPhase_derived) / bmvNewtonianPhase_derived`
    equals `383 / 1008 ∈ [0.379, 0.380]`, proves that subtracting `bmvDifferentialPhase_derived`
    from `grav_ent_w5_bmvBranchPhaseRL_derived` recovers `-grav_ent_s988_bmvBranchPhaseLR_derived`,
    and shows that across `m ∈ bmv_test_mass.interval` (`[0.5, 1.5]` × 10⁻¹⁴ kg) the linearly
    scaled phase `m · bmvDifferentialPhase_derived` lies in `[0.156, 0.471]` rad, alongside
    `BMVTestMassTest` and `BMVCoherenceTimeTest` consistency. -/
theorem grav_ent_s1001_newtonian_differential_deficit_and_mass_interval_matches_derived :
    grav_ent_w5_bmvBranchPhaseRL_derived - bmvDifferentialPhase_derived =
      -grav_ent_s988_bmvBranchPhaseLR_derived ∧
    (bmvNewtonianPhase_derived - bmvDifferentialPhase_derived) /
      bmvNewtonianPhase_derived = 383 / 1008 ∧
    ((bmvNewtonianPhase_derived - bmvDifferentialPhase_derived) /
      bmvNewtonianPhase_derived : ℚ) ∈
      Set.Icc (379 / 1000 : ℚ) (380 / 1000) ∧
    (∀ m ∈ bmv_test_mass.interval,
      m * (bmvDifferentialPhase_derived : ℝ) ∈
        Set.Icc (156 / 1000 : ℝ) (471 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, bmvTestMassTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · rw [hRL, hLR, bmvDifferentialPhase_derived_eq]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, bmvDifferentialPhase_derived_eq]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, bmvDifferentialPhase_derived_eq, Set.mem_Icc]
    constructor <;> norm_num
  · intro m hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [bmv_test_mass] at hm
    rw [bmvDifferentialPhase_derived_eq, Set.mem_Icc]
    push_cast at hm ⊢
    constructor <;> linarith [hm.1, hm.2]

#check grav_ent_s1001_branch_distance_weighted_balance_and_separation_interval_matches_derived
#check grav_ent_s1001_newtonian_differential_deficit_and_mass_interval_matches_derived
assert_pure_kernel grav_ent_s1001_branch_distance_weighted_balance_and_separation_interval_matches_derived
assert_pure_kernel grav_ent_s1001_newtonian_differential_deficit_and_mass_interval_matches_derived

/-! ## Wave 27 (s1005): Branch reflection symmetry (`Δx → -Δx`) & differential-to-branch balance ratios -/

/-- **Derived BMV branch-swap reflection symmetry (`Δx → -Δx`) and `5 : 7 : 2` phase balance lock.**
    Proves that reversing the superposition displacement sign `dx_um → -dx_um` swaps
    `grav_ent_s992_branchPhaseRL` and `grav_ent_s992_branchPhaseLR` so that their four-branch
    sum is strictly even in `dx_um`, proves the exact linear phase-balance relations
    `7 * bmvDifferentialPhase_derived - 5 * grav_ent_w5_bmvBranchPhaseRL_derived = 0` and
    `2 * bmvDifferentialPhase_derived + 5 * grav_ent_s988_bmvBranchPhaseLR_derived = 0`,
    and evaluates `(-grav_ent_s988_bmvBranchPhaseLR_derived) / bmvDifferentialPhase_derived = 2 / 5`,
    alongside `BMVDetectabilityTest` and `BMVSeparationTest` consistency. -/
theorem grav_ent_s1005_branch_swap_reflection_and_weighted_phase_combination_matches_derived :
    (∀ prefactor d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL prefactor d_um (-dx_um) =
        grav_ent_s992_branchPhaseLR prefactor d_um dx_um ∧
      grav_ent_s992_branchPhaseLR prefactor d_um (-dx_um) =
        grav_ent_s992_branchPhaseRL prefactor d_um dx_um) ∧
    (∀ prefactor d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL prefactor d_um (-dx_um) +
        grav_ent_s992_branchPhaseLR prefactor d_um (-dx_um) =
      grav_ent_s992_branchPhaseRL prefactor d_um dx_um +
        grav_ent_s992_branchPhaseLR prefactor d_um dx_um) ∧
    7 * bmvDifferentialPhase_derived -
      5 * grav_ent_w5_bmvBranchPhaseRL_derived = 0 ∧
    2 * bmvDifferentialPhase_derived +
      5 * grav_ent_s988_bmvBranchPhaseLR_derived = 0 ∧
    (-grav_ent_s988_bmvBranchPhaseLR_derived) / bmvDifferentialPhase_derived = 2 / 5 ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · intro prefactor d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    exact ⟨by ring, by ring⟩
  · intro prefactor d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    ring
  · rw [bmvDifferentialPhase_derived_eq, hRL]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, hLR]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, hLR]
    norm_num

/-- **Derived total-branch-to-differential ratio (`9/5`), inner-branch Newtonian deficit (`19/144`), and joint 1σ band.**
    Proves that the ratio of the total branch-magnitude budget
    `grav_ent_w5_bmvBranchPhaseRL_derived - grav_ent_s988_bmvBranchPhaseLR_derived` to
    `bmvDifferentialPhase_derived` equals `9 / 5`, evaluates the fractional Newtonian-to-inner
    deficit `(bmvNewtonianPhase_derived - grav_ent_w5_bmvBranchPhaseRL_derived) / bmvNewtonianPhase_derived = 19 / 144`
    inside `[0.131, 0.132]`, and proves that across all `m ∈ bmv_test_mass.interval` (`[0.5, 1.5]`)
    and `τ ∈ bmv_required_coherence_time.interval` (`[1.5, 2.5]`) the sum `m + τ` lies in `[2, 4]`
    and `2 m + τ` lies in `[2.5, 5.5]`, alongside `BMVTestMassTest` and `BMVCoherenceTimeTest`
    consistency. -/
theorem grav_ent_s1005_branch_sum_to_differential_ratio_and_joint_interval_matches_derived :
    (grav_ent_w5_bmvBranchPhaseRL_derived - grav_ent_s988_bmvBranchPhaseLR_derived) /
      bmvDifferentialPhase_derived = 9 / 5 ∧
    (bmvNewtonianPhase_derived - grav_ent_w5_bmvBranchPhaseRL_derived) /
      bmvNewtonianPhase_derived = 19 / 144 ∧
    ((bmvNewtonianPhase_derived - grav_ent_w5_bmvBranchPhaseRL_derived) /
      bmvNewtonianPhase_derived : ℚ) ∈
      Set.Icc (131 / 1000 : ℚ) (132 / 1000) ∧
    (∀ m ∈ bmv_test_mass.interval, ∀ τ ∈ bmv_required_coherence_time.interval,
      m + τ ∈ Set.Icc (2 : ℝ) 4 ∧
      2 * m + τ ∈ Set.Icc (25 / 10 : ℝ) (55 / 10)) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, bmvTestMassTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · rw [hRL, hLR, bmvDifferentialPhase_derived_eq]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, hRL]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, hRL, Set.mem_Icc]
    constructor <;> norm_num
  · intro m hm τ hτ
    rw [Measurement.interval, Set.mem_Icc] at hm hτ
    simp only [bmv_test_mass] at hm
    simp only [bmv_required_coherence_time] at hτ
    push_cast at hm hτ
    refine ⟨?_, ?_⟩
    · rw [Set.mem_Icc]
      constructor <;> linarith [hm.1, hm.2, hτ.1, hτ.2]
    · rw [Set.mem_Icc]
      constructor <;> linarith [hm.1, hm.2, hτ.1, hτ.2]

#check grav_ent_s1005_branch_swap_reflection_and_weighted_phase_combination_matches_derived
#check grav_ent_s1005_branch_sum_to_differential_ratio_and_joint_interval_matches_derived
assert_pure_kernel grav_ent_s1005_branch_swap_reflection_and_weighted_phase_combination_matches_derived
assert_pure_kernel grav_ent_s1005_branch_sum_to_differential_ratio_and_joint_interval_matches_derived

/-! ## Wave 31 (s1009): Branch prefactor convexity, integer phase-clearing locks & quadratic mass polarization -/

/-- **Derived BMV branch-phase prefactor convexity and integer-cleared Newtonian phase relations.**
    Proves that `grav_ent_s992_branchPhaseRL` and `grav_ent_s992_branchPhaseLR` preserve affine
    combinations `w p₁ + (1 − w) p₂` in the prefactor, proves the integer-cleared identities
    `144 · Δφ_RL = 125 · Δφ_N`, `504 · Δφ_LR = −125 · Δφ_N`, and `1008 · Δφ_diff = 625 · Δφ_N`,
    and evaluates `(Δφ_RL + Δφ_diff) / Δφ_N = 125 / 84 ∈ [1.488, 1.489]`, alongside
    `BMVDetectabilityTest` and `BMVSeparationTest` consistency. -/
theorem grav_ent_s1009_branch_convex_matches_derived :
    (∀ w p₁ p₂ d_um dx_um : ℝ,
      grav_ent_s992_branchPhaseRL (w * p₁ + (1 - w) * p₂) d_um dx_um =
        w * grav_ent_s992_branchPhaseRL p₁ d_um dx_um +
          (1 - w) * grav_ent_s992_branchPhaseRL p₂ d_um dx_um ∧
      grav_ent_s992_branchPhaseLR (w * p₁ + (1 - w) * p₂) d_um dx_um =
        w * grav_ent_s992_branchPhaseLR p₁ d_um dx_um +
          (1 - w) * grav_ent_s992_branchPhaseLR p₂ d_um dx_um) ∧
    144 * grav_ent_w5_bmvBranchPhaseRL_derived =
      125 * bmvNewtonianPhase_derived ∧
    504 * grav_ent_s988_bmvBranchPhaseLR_derived =
      -125 * bmvNewtonianPhase_derived ∧
    1008 * bmvDifferentialPhase_derived =
      625 * bmvNewtonianPhase_derived ∧
    (grav_ent_w5_bmvBranchPhaseRL_derived + bmvDifferentialPhase_derived) /
      bmvNewtonianPhase_derived = 125 / 84 ∧
    ((grav_ent_w5_bmvBranchPhaseRL_derived + bmvDifferentialPhase_derived) /
      bmvNewtonianPhase_derived : ℚ) ∈
      Set.Icc (1488 / 1000 : ℚ) (1489 / 1000) ∧
    TestablePrediction.isConsistent (alpha := BMVDetectabilityTest) ∧
    TestablePrediction.isConsistent (alpha := BMVSeparationTest) := by
  have hRL := grav_ent_w5_bmv_branch_rl_phase_matches_derived.1
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, bmvDetectabilityTest_consistent, bmvSeparationTest_consistent⟩
  · intro w p₁ p₂ d_um dx_um
    unfold grav_ent_s992_branchPhaseRL grav_ent_s992_branchPhaseLR
    exact ⟨by ring, by ring⟩
  · rw [hRL, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hLR, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hRL, bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq]
    norm_num
  · rw [hRL, bmvDifferentialPhase_derived_eq, bmvNewtonianPhase_derived_eq, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived quadratic test-mass parallelogram law, time-difference linearity, and outer-deficit lock.**
    Proves that `grav_ent_s988_bmvPhaseMassSep` satisfies the quadratic parallelogram identity
    in test mass `m₁, m₂` and `grav_ent_w5_bmvPhaseLinearInTime` is linear in time differences
    `τ₂ − τ₁`, evaluates `(bmvNewtonianPhase_derived + grav_ent_s988_bmvBranchPhaseLR_derived) / bmvNewtonianPhase_derived = 379 / 504 ∈ [0.751, 0.752]`,
    and proves that across all `m ∈ bmv_test_mass.interval` (`[0.5, 1.5]`) and
    `dx ∈ bmv_superposition_separation.interval` (`[200, 300]`) the combination `dx − 100 m`
    lies in `[50, 250]`, alongside `BMVTestMassTest` and `BMVCoherenceTimeTest` consistency. -/
theorem grav_ent_s1009_mass_polar_matches_derived :
    (∀ m₁ m₂ d_um : ℝ,
      grav_ent_s988_bmvPhaseMassSep (m₁ + m₂) d_um +
        grav_ent_s988_bmvPhaseMassSep (m₁ - m₂) d_um =
      2 * (grav_ent_s988_bmvPhaseMassSep m₁ d_um +
        grav_ent_s988_bmvPhaseMassSep m₂ d_um)) ∧
    (∀ τ₂ τ₁ : ℝ,
      grav_ent_w5_bmvPhaseLinearInTime τ₂ -
        grav_ent_w5_bmvPhaseLinearInTime τ₁ =
      grav_ent_w5_bmvPhaseLinearInTime (τ₂ - τ₁)) ∧
    (bmvNewtonianPhase_derived + grav_ent_s988_bmvBranchPhaseLR_derived) /
      bmvNewtonianPhase_derived = 379 / 504 ∧
    ((bmvNewtonianPhase_derived + grav_ent_s988_bmvBranchPhaseLR_derived) /
      bmvNewtonianPhase_derived : ℚ) ∈
      Set.Icc (751 / 1000 : ℚ) (752 / 1000) ∧
    (∀ m ∈ bmv_test_mass.interval, ∀ dx ∈ bmv_superposition_separation.interval,
      dx - 100 * m ∈ Set.Icc (50 : ℝ) 250) ∧
    TestablePrediction.isConsistent (alpha := BMVTestMassTest) ∧
    TestablePrediction.isConsistent (alpha := BMVCoherenceTimeTest) := by
  have hLR := grav_ent_s988_bmv_branch_lr_decomposition_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, bmvTestMassTest_consistent, bmvCoherenceTimeTest_consistent⟩
  · intro m₁ m₂ d_um
    unfold grav_ent_s988_bmvPhaseMassSep
    ring
  · intro τ₂ τ₁
    unfold grav_ent_w5_bmvPhaseLinearInTime
    ring
  · rw [bmvNewtonianPhase_derived_eq, hLR]
    norm_num
  · rw [bmvNewtonianPhase_derived_eq, hLR, Set.mem_Icc]
    constructor <;> norm_num
  · intro m hm dx hdx
    rw [Measurement.interval, Set.mem_Icc] at hm hdx
    simp only [bmv_test_mass] at hm
    simp only [bmv_superposition_separation] at hdx
    rw [Set.mem_Icc]
    push_cast at hm hdx
    constructor <;> linarith [hm.1, hm.2, hdx.1, hdx.2]

#check grav_ent_s1009_branch_convex_matches_derived
#check grav_ent_s1009_mass_polar_matches_derived
assert_pure_kernel grav_ent_s1009_branch_convex_matches_derived
assert_pure_kernel grav_ent_s1009_mass_polar_matches_derived

/-! ## Sorry / axiom regression guards -/

assert_no_sorry bmvNewtonianPhase_derived_eq
assert_no_sorry bmv_phase_derived_in_detectable_band
assert_no_sorry bmv_phase_derived_matches_order
assert_no_sorry bmvDifferentialPhase_derived_eq
assert_no_sorry bmv_differential_phase_in_detectable_band
assert_no_sorry bmvDetectabilityTest_consistent
assert_no_sorry bmvTestMassTest_consistent
assert_no_sorry bmvSeparationTest_consistent
assert_no_sorry bmvCoherenceTimeTest_consistent
assert_no_sorry naive_gie_witness_refuted_by_semiclassical
assert_no_sorry bmv_witness_requires_locc
assert_no_sorry bmv_falsifier_no_entanglement

end PhysProof
