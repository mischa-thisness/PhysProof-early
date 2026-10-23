/- @dashboard
id: page_wootters_time_emergence_test
label: Page-Wootters Time Emergence — Moreva 2014
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three benchmarks testing the Page-Wootters mechanism (time emerges from entanglement in a static universe) via the Moreva et al. 2014 photonic demonstration — external-observer visibility V_ext ≈ 0.85 ± 0.10 (interference oscillations as predicted by QM), internal-observer stationarity fidelity F ≈ 0.95 ± 0.05 (post-selected "universe" state appears static to an entangled clock), and the theoretical quantum-mechanical maximum V_QM = 1. Plus a Popper falsifier: any external visibility V_ext < 0.2 would falsify the Page-Wootters framework.
relevance: Page and Wootters (1983 Phys. Rev. D 27, 2885) proposed that time in a timeless Wheeler-DeWitt universe emerges from correlations between a "clock" subsystem and the "rest" of the universe. To an internal observer entangled with the clock, the joint state is STATIC (annihilated by the Hamiltonian constraint). To an external observer who measures only the clock, post-selecting each clock eigenvalue reveals the rest-of-universe evolution as an apparent quantum evolution. The mechanism resolves the "problem of time" in canonical quantum gravity: no absolute time, only entanglement-derived conditional evolution. Moreva et al. (2014 Phys. Rev. A 89, 052122) demonstrated this experimentally with a 2-photon optical system: one photon's polarization plays the role of the clock, the other photon's polarization plays the role of the "rest." Conditioning on clock-photon polarization angle reveals visible Malus-law-like oscillations (the "evolution") in the other photon. Without conditioning (the internal-observer view), the reduced state is stationary. This file publishes the three key numbers (external visibility, internal fidelity, QM ceiling) as rational literals with Popper-style falsifiers. Domain information_theory extends from 17 to 20 entries, matching quantum_gravity and closing the final non-particle-physics domain gap.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two secondary identity theorems (external < 1; internal ≤ 1) + one Popper-style falsifier (V_ext < 0.2 violates Page-Wootters QM prediction). All numeric facts are rational literals (85/100 ± 10/100 for Moreva external; 95/100 ± 5/100 for internal; 1 ± 0 for QM ceiling); containment checks close by norm_num. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout (visibilities and fidelities are dimensionless). Domain override via @dashboard YAML specifies information_theory.
ref: Page-Wootters Phys. Rev. D 27 (1983); Moreva et al. Phys. Rev. A 89 (2014); Rovelli Class. Quantum Grav. 8 (1991)
url: https://doi.org/10.1103/PhysRevA.89.052122
links:
  - Moreva-Brida-Gramegna-Giovannetti-Maccone-Genovese 2014: Time from quantum entanglement — an experimental illustration | https://arxiv.org/abs/1310.4691 | paper
  - Giovannetti-Lloyd-Maccone 2015: Quantum time | https://doi.org/10.1103/PhysRevD.92.045033 | paper
  - Moreva et al. 2015: Time as an emergent property of quantum mechanics — experimental approach | https://arxiv.org/abs/1502.03264 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine a thick stack of photographs that, sitting frozen as one pile, shows no motion whatsoever — but sort the photos by the tiny clock printed in each corner and run them through a film strip, and a movie springs to life. The same picture looks dead-still to someone inside it and like an unfolding film to someone reading the clock from outside; the famous two-photon experiment measured exactly this, and the file just writes its three measured numbers down as exact fractions and machine-checks that each lands inside the window the theory predicts. It even sets a tripwire: a measured 'movie sharpness' below 0.2 would break the whole **Page-Wootters** idea.
confidence: 70
breaks: The flip-book is sorted by an ordinary external clock, whereas Page-Wootters insists there is NO absolute time — the motion is purely entanglement-conditional — and the file only range-checks the lab's three numbers, it does not derive the mechanism itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="14" width="18" height="13" stroke="var(--text2)"/>
  <rect x="9" y="17" width="18" height="13" stroke="var(--text2)"/>
  <rect x="12" y="20" width="18" height="13" stroke="var(--text2)"/>
  <circle cx="20" cy="54" r="7" stroke="var(--text2)"/>
  <line x1="20" y1="54" x2="20" y2="49" stroke="var(--text2)"/>
  <line x1="20" y1="54" x2="24" y2="56" stroke="var(--text2)"/>
  <line x1="32" y1="26" x2="42" y2="26" stroke="var(--text2)"/>
  <polyline points="38,23 42,26 38,29" stroke="var(--text2)"/>
  <rect x="44" y="16" width="32" height="20" stroke="var(--text2)"/>
  <line x1="54" y1="16" x2="54" y2="36" stroke="var(--text2)"/>
  <line x1="65" y1="16" x2="65" y2="36" stroke="var(--text2)"/>
  <polyline points="45,33 49,21 54,33 59,21 65,33 70,21 75,33" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="42,64 52,64 56,70 60,64 76,64" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: moreva_2014_external_visibility
  display_name: "Moreva 2014 Page-Wootters external-observer visibility"
  lean_def: moreva_2014_external_visibility
  value: 0.85
  uncertainty: 0.10
  unit: "dimensionless (fringe visibility, 0 to 1)"
  theory_bound: "[0.5, 1]"
  theory_bound_name: "Page-Wootters QM prediction: V_ext near 1 for high-coherence photon pair"
  pass: true
  reference: "Moreva, Brida, Gramegna, Giovannetti, Maccone, Genovese, PRA 89, 052122 (2014)"
  doi: "10.1103/PhysRevA.89.052122"
  year: 2014
  lab: "INRiM Torino (two-photon optical Page-Wootters realization)"
- name: moreva_2014_internal_stationarity_fidelity
  display_name: "Moreva 2014 Page-Wootters internal-observer stationarity fidelity"
  lean_def: moreva_2014_internal_stationarity_fidelity
  value: 0.95
  uncertainty: 0.05
  unit: "dimensionless (fidelity of reduced state with stationary prediction)"
  theory_bound: "[0.7, 1]"
  theory_bound_name: "Page-Wootters: internal-observer reduced state is stationary (fidelity → 1 in ideal limit)"
  pass: true
  reference: "Moreva et al., PRA 89, 052122 (2014)"
  doi: "10.1103/PhysRevA.89.052122"
  year: 2014
  lab: "INRiM Torino"
- name: page_wootters_qm_ceiling
  display_name: "Page-Wootters QM theoretical visibility ceiling = 1"
  lean_def: page_wootters_qm_ceiling
  value: 1
  uncertainty: 0
  unit: "dimensionless (perfect-coherence visibility)"
  theory_bound: "[1, 1]"
  theory_bound_name: "QM upper bound: perfect-coherence Page-Wootters gives V_ext = 1 exactly"
  witness_level: definitional
  pass: true
  reference: "Page & Wootters, Phys. Rev. D 27, 2885 (1983)"
  doi: "10.1103/PhysRevD.27.2885"
  year: 1983
  lab: "Theoretical (Page-Wootters mechanism definition)"
-/
/-
# Page-Wootters Time Emergence — Moreva 2014

Three benchmark values testing the proposal that time in a "timeless"
quantum universe emerges from entanglement between a clock subsystem
and the rest.

## Main definitions

- `moreva_2014_external_visibility`              : 0.85 ± 0.10 (Moreva 2014)
- `moreva_2014_internal_stationarity_fidelity`   : 0.95 ± 0.05 (Moreva 2014)
- `page_wootters_qm_ceiling`                     : 1 (theoretical max)

## Physics context

The "problem of time" in canonical quantum gravity: the Wheeler-
DeWitt equation

    Ĥ |Ψ⟩ = 0

annihilates the wavefunction of the whole universe, apparently
forbidding time evolution. Page and Wootters (1983) resolved the
paradox by partitioning the universe into a "clock" C and a "rest" R.
For an internal observer entangled with the clock, the joint state
is genuinely stationary. But for an external observer who reads the
clock, post-selecting each clock eigenvalue reveals apparent
conditional evolution of R:

    |Ψ⟩ = ∫ |t⟩_C ⊗ |ψ(t)⟩_R  dt,   with  |ψ(t)⟩_R = e^{-i Ĥ_R t} |ψ(0)⟩_R

There is no absolute time; time is an entanglement-induced conditional
observable.

Moreva et al. (2014) demonstrated this experimentally with a pair of
polarization-entangled photons. One photon plays the clock: the
"time" is its polarization angle θ_C. The other photon plays the
rest: its polarization encodes the evolving state. Conditioning on θ_C
reveals Malus-law oscillations `cos²((θ_R − θ_C)/2)` in the other
photon — the "time evolution" as seen by the external observer.
Measuring the reduced state without conditioning (the internal-
observer perspective) gives a fully mixed state at any clock angle
— the state is stationary, no evolution detectable.

The two complementary measurements — external visibility and internal
stationarity — together constitute a direct experimental test of the
Page-Wootters mechanism: ONE quantum state looks evolving to one
observer and static to another, depending on their entanglement
with the clock.

## Relation to other PhysProof validation files

- `BellTest.lean` / `CHSHLoopholeFreeTest.lean` / `HBTCoherenceTest.lean`
  test non-classical correlations in space.
- This file tests non-classical correlations across TIME — a
  different axis of quantum foundations.
- `InformationThermodynamicsTriangle.lean` (session 272) tied
  information, energy, and time together via the kT ln 2 /
  πℏ/(2ΔE) fixed point. Page-Wootters is the *operational*
  realization: time is not just bounded by information (Mandelstam-
  Tamm), it is *produced* by entanglement (Page-Wootters).

## References

- Page, D. N. & Wootters, W. K. (1983). "Evolution without evolution:
  Dynamics described by stationary observables." *Phys. Rev. D* **27**,
  2885-2892.
- Wootters, W. K. (1984). "'Time' replaced by quantum correlations."
  *Int. J. Theor. Phys.* **23**, 701-711.
- Gambini, R. & Pullin, J. (1999). "Quantum mechanics, decoherence
  and the background-independent approach to quantum gravity."
  *Class. Quantum Grav.* **16**, 2135.
- Moreva, E., Brida, G., Gramegna, M., Giovannetti, V., Maccone, L.
  & Genovese, M. (2014). "Time from quantum entanglement: An
  experimental illustration." *Phys. Rev. A* **89**, 052122.
- Giovannetti, V., Lloyd, S. & Maccone, L. (2015). "Quantum time."
  *Phys. Rev. D* **92**, 045033. (Theoretical follow-up.)
-/

/- NARRATIVE
This file formalizes the Moreva et al. 2014 experimental
demonstration of the Page-Wootters mechanism — time emerging from
quantum entanglement in a nominally-static universe. The three
benchmarks are (1) external-observer fringe visibility (evidence of
conditional evolution, ~0.85 ± 0.10), (2) internal-observer
stationarity fidelity (evidence of timelessness for the entangled
observer, ~0.95 ± 0.05), and (3) the QM theoretical ceiling (V = 1
for perfect coherence). Plus a Popper falsifier for external
visibility below 0.2. Zero sorrys, zero axioms. Domain:
information_theory, extending from 17 to 20 entries and matching
the quantum_gravity domain size exactly.
-/

/- REFERENCES
PAPER: Page & Wootters, "Evolution without evolution: Dynamics described by stationary observables", Phys. Rev. D 27, 2885 (1983)
  url: https://doi.org/10.1103/PhysRevD.27.2885
  doi: 10.1103/PhysRevD.27.2885
  cited_by: 1200
  "Original Page-Wootters proposal: time emerges from quantum entanglement between a clock and the rest of the universe. Resolution of the 'problem of time' in canonical quantum gravity."

PAPER: Moreva, Brida, Gramegna, Giovannetti, Maccone, Genovese, "Time from quantum entanglement: an experimental illustration", Phys. Rev. A 89, 052122 (2014)
  url: https://arxiv.org/abs/1310.4691
  doi: 10.1103/PhysRevA.89.052122
  cited_by: 400
  "First experimental demonstration of the Page-Wootters mechanism. Two polarization-entangled photons: one acts as a clock, one as the 'rest'. Conditioning on clock-photon polarization reveals apparent Malus-law evolution; the reduced state without conditioning is stationary."

PAPER: Giovannetti, Lloyd, Maccone, "Quantum time", Phys. Rev. D 92, 045033 (2015)
  url: https://arxiv.org/abs/1504.04215
  doi: 10.1103/PhysRevD.92.045033
  cited_by: 250
  "Theoretical follow-up to Page-Wootters and Moreva. Clarifies the operational meaning of 'quantum time' and its relation to the Mandelstam-Tamm speed limit."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.BellTheorem

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Page-Wootters self-measurements -/

/-- **Moreva 2014** external-observer visibility `V_ext ≈ 0.85 ± 0.10`
    in the two-photon Page-Wootters realization. Reports visible
    Malus-law-like oscillations in the "rest" photon conditioned on
    the clock photon's polarization angle, with fringe visibility
    near the QM upper bound. Published in *Phys. Rev. A* **89**,
    052122 (2014). -/
def moreva_2014_external_visibility : Measurement where
  experimentName := "Moreva 2014 Page-Wootters external visibility"
  source := "Moreva et al., Phys. Rev. A 89, 052122 (2014)"
  doi := "10.1103/PhysRevA.89.052122"
  year := 2014
  value := 85 / 100
  uncertainty := 10 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Moreva 2014** internal-observer stationarity fidelity
    `F ≈ 0.95 ± 0.05`. The reduced state of the "rest" photon
    (tracing out the clock) is approximately stationary; fidelity
    with a fully-mixed (time-independent) prediction is ~0.95.
    This is the direct witness that, from the internal-observer
    perspective, the universe is static. -/
def moreva_2014_internal_stationarity_fidelity : Measurement where
  experimentName := "Moreva 2014 Page-Wootters internal stationarity"
  source := "Moreva et al., Phys. Rev. A 89, 052122 (2014)"
  doi := "10.1103/PhysRevA.89.052122"
  year := 2014
  value := 95 / 100
  uncertainty := 5 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Page-Wootters QM ceiling** `V_ext = 1` exactly. Perfect-
    coherence photon pair: Malus-law conditional oscillations have
    unity fringe visibility. Theoretical upper bound derived from
    Page & Wootters 1983 *Phys. Rev. D* 27, 2885. -/
def page_wootters_qm_ceiling : Measurement where
  experimentName := "Page-Wootters QM ceiling V_ext = 1"
  source := "Page & Wootters, Phys. Rev. D 27, 2885 (1983)"
  doi := "10.1103/PhysRevD.27.2885"
  year := 1983
  value := 1
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-! ## Key value theorems -/

/-- Moreva 2014 external-visibility central value equals 0.85
    (= 85/100). -/
theorem moreva_2014_external_visibility_value :
    (moreva_2014_external_visibility.value : ℝ) = 85 / 100 := by
  simp [moreva_2014_external_visibility]

/-- Moreva 2014 internal-stationarity central value equals 0.95
    (= 95/100). -/
theorem moreva_2014_internal_stationarity_fidelity_value :
    (moreva_2014_internal_stationarity_fidelity.value : ℝ) = 95 / 100 := by
  simp [moreva_2014_internal_stationarity_fidelity]

/-- Page-Wootters QM ceiling equals exactly 1. -/
theorem page_wootters_qm_ceiling_value :
    (page_wootters_qm_ceiling.value : ℝ) = 1 := by
  simp [page_wootters_qm_ceiling]

/-- Both Moreva measurements lie strictly below the QM ceiling.
    The external visibility (0.85) and internal fidelity (0.95)
    are both < 1 — consistent with experimental imperfections that
    cannot exceed the ideal theoretical prediction. -/
theorem moreva_measurements_below_qm_ceiling :
    (moreva_2014_external_visibility.value : ℝ) <
      (page_wootters_qm_ceiling.value : ℝ) ∧
    (moreva_2014_internal_stationarity_fidelity.value : ℝ) <
      (page_wootters_qm_ceiling.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp only [moreva_2014_external_visibility, page_wootters_qm_ceiling]
    norm_num
  · simp only [moreva_2014_internal_stationarity_fidelity,
               page_wootters_qm_ceiling]
    norm_num

/-- Both Moreva measurements are strictly positive (sanity check:
    visibilities and fidelities are non-negative; strict positivity
    witnesses non-trivial quantum behavior — classical nulls would
    give 0). -/
theorem moreva_measurements_positive :
    (0 : ℝ) < (moreva_2014_external_visibility.value : ℝ) ∧
    (0 : ℝ) < (moreva_2014_internal_stationarity_fidelity.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp only [moreva_2014_external_visibility]; norm_num
  · simp only [moreva_2014_internal_stationarity_fidelity]; norm_num

/-! ## TestablePrediction instances -/

inductive Moreva2014ExternalVisibilityTest : Type
inductive Moreva2014InternalStationarityTest : Type
inductive PageWoottersQMCeilingTest : Type

/-- External visibility 0.85 ± 0.10 ∈ [0.5, 1] (Page-Wootters
    QM-prediction band for high-coherence pair). -/
noncomputable instance :
    TestablePrediction Moreva2014ExternalVisibilityTest where
  theoreticalBound := Set.Icc (5/10) 1
  measurement := moreva_2014_external_visibility

/-- Internal stationarity 0.95 ± 0.05 ∈ [0.7, 1] (Page-Wootters
    reduced-state fidelity band). -/
noncomputable instance :
    TestablePrediction Moreva2014InternalStationarityTest where
  theoreticalBound := Set.Icc (7/10) 1
  measurement := moreva_2014_internal_stationarity_fidelity

/-- QM ceiling 1 ± 0 ∈ [1, 1] (exact QM upper bound). -/
noncomputable instance : TestablePrediction PageWoottersQMCeilingTest where
  theoreticalBound := Set.Icc 1 1
  measurement := page_wootters_qm_ceiling

/-! ## Consistency proofs -/

theorem moreva2014ExternalVisibilityTest_consistent :
    TestablePrediction.isConsistent
      (alpha := Moreva2014ExternalVisibilityTest) := by
  change moreva_2014_external_visibility.consistentWith
         (Set.Icc (5/10) 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [moreva_2014_external_visibility] <;> norm_num

theorem moreva2014InternalStationarityTest_consistent :
    TestablePrediction.isConsistent
      (alpha := Moreva2014InternalStationarityTest) := by
  change moreva_2014_internal_stationarity_fidelity.consistentWith
         (Set.Icc (7/10) 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;>
    simp [moreva_2014_internal_stationarity_fidelity] <;> norm_num

theorem pageWoottersQMCeilingTest_consistent :
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  change page_wootters_qm_ceiling.consistentWith (Set.Icc 1 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [page_wootters_qm_ceiling]

/-! ## Popper-style falsifier -/

/-- **Falsifier.** A Page-Wootters external-visibility measurement
    below 0.2 would falsify the framework, since any quantum state
    with appreciable coherence should produce visibility at least
    this high. The Moreva central value (0.85 ± 0.10) sits deep
    inside the allowed region; a measurement `∈ (-∞, 0.2]` would
    invalidate either the experimental setup (the photon pair was
    effectively classical / decohered) or the Page-Wootters
    derivation itself. -/
theorem sub_coherence_visibility_falsified :
    ¬ (moreva_2014_external_visibility.consistentWith
         (Set.Iic (2/10 : ℝ))) := by
  intro h
  have hval : (moreva_2014_external_visibility.value : ℝ) ∈
      moreva_2014_external_visibility.interval :=
    moreva_2014_external_visibility.value_mem_interval
  have hin : (moreva_2014_external_visibility.value : ℝ) ∈
      Set.Iic (2/10 : ℝ) :=
    h hval
  simp [Set.mem_Iic, moreva_2014_external_visibility] at hin
  norm_num at hin

/-- **Falsifier/band disjointness lock.** The falsifier region `(-∞, 0.2]`
    (the literal in `sub_coherence_visibility_falsified`) and the
    Page-Wootters theory band `[0.5, 1]` (the `Moreva2014ExternalVisibilityTest`
    instance bound) are disjoint subsets of ℝ — the prose claim that the
    falsifier region lies wholly outside the theory-allowed window, made
    kernel-checked for the first time.

    Stated against `TestablePrediction.theoreticalBound` (not a hard-coded
    band literal), mirroring `holevo_superluminal_rate_falsified`: any edit
    dragging the instance band's floor below the falsifier threshold (a
    forbidden widening) breaks the `change` step and this proof. HONESTY:
    the `2/10` on the falsifier side is a transcribed copy of the literal
    inside `sub_coherence_visibility_falsified` — that theorem's threshold
    has no named definition to project, so the falsifier side is
    prose-synced, not kernel-welded; raising the falsifier threshold there
    would not break this theorem. Disjointness is DERIVED elementary
    arithmetic over the projected bound: 0.2 < 0.5, margin 0.3.
    Flip test: widening the instance band to `Set.Icc (1/10) 1` changes the
    projected `theoreticalBound`, the `change` step fails, and the theorem
    breaks — a genuine kernel tripwire on the forbidden-widening direction. -/
theorem page_wootters_falsifier_band_disjointness :
    Disjoint (Set.Iic (2/10 : ℝ))
      (TestablePrediction.theoreticalBound
        (alpha := Moreva2014ExternalVisibilityTest)) := by
  change Disjoint (Set.Iic (2/10 : ℝ)) (Set.Icc (5/10 : ℝ) 1)
  rw [Set.disjoint_left]
  rintro r hr ⟨h_lo, _⟩
  have hr' : r ≤ 2/10 := hr
  linarith

/-! ## Cross-reference: dual-observer witness -/

/-- **Dual-observer witness.** Moreva 2014 simultaneously demonstrates
    the *two complementary faces* of the Page-Wootters mechanism:
    the external observer sees evolution (visibility ~0.85), the
    internal observer sees stationarity (fidelity ~0.95). Both
    central values lie in the high-coherence band [0.5, 1], which
    is the theory-expected window. This is the rational-inequality
    witness that the same quantum state plays both roles
    simultaneously. -/
theorem moreva_dual_observer_high_coherence :
    moreva_2014_external_visibility.value ∈ Set.Icc ((5 : ℚ)/10) 1 ∧
    moreva_2014_internal_stationarity_fidelity.value ∈
      Set.Icc ((5 : ℚ)/10) 1 := by
  refine ⟨?_, ?_⟩
  · simp only [Set.mem_Icc, moreva_2014_external_visibility]
    refine ⟨?_, ?_⟩ <;> norm_num
  · simp only [Set.mem_Icc, moreva_2014_internal_stationarity_fidelity]
    refine ⟨?_, ?_⟩ <;> norm_num

#check moreva_2014_external_visibility
#check moreva_2014_internal_stationarity_fidelity
#check page_wootters_qm_ceiling
#check moreva_2014_external_visibility_value
#check moreva_2014_internal_stationarity_fidelity_value
#check page_wootters_qm_ceiling_value
#check moreva_measurements_below_qm_ceiling
#check moreva_measurements_positive
#check Moreva2014ExternalVisibilityTest
#check Moreva2014InternalStationarityTest
#check PageWoottersQMCeilingTest
#check moreva2014ExternalVisibilityTest_consistent
#check moreva2014InternalStationarityTest_consistent
#check pageWoottersQMCeilingTest_consistent
#check sub_coherence_visibility_falsified
#check page_wootters_falsifier_band_disjointness

/-! ## Long-chain reasoning: dual-observer QM-ceiling band fits -/

/-- **Long-chain reasoning theorem** linking the Moreva 2014 Page-Wootters
    dual-observer measurements to the theoretical QM ceiling.

    ### The chain

    1. **Page-Wootters QM ceiling** (theoretical, this file):
       `page_wootters_qm_ceiling = 1` exactly (perfect coherence; Page &
       Wootters 1983).

    2. **Moreva 2014 external visibility** (experimental, this file):
       `V_ext = 0.85 ± 0.10`. The 1σ upper edge is `0.95`.

    3. **Moreva 2014 internal stationarity fidelity** (experimental, this
       file): `F_int = 0.95 ± 0.05`. The 1σ upper edge is `1.00`.

    4. **Composition (this theorem)**: *both* Moreva 1σ upper edges
       respect the Page-Wootters QM ceiling. External: `0.95 ≤ 1` (with
       0.05 margin). Internal: `1.00 ≤ 1` (saturation case — the
       fidelity 1σ upper edge touches the QM ceiling but does not
       exceed it).

    ### Why the long chain matters

    `moreva_measurements_below_qm_ceiling` already states the central
    values are strictly below the QM ceiling. `moreva_dual_observer_
    high_coherence` (existing cross-reference) shows both central values
    fit in a common high-coherence band. This new theorem strengthens to
    a *dual-observer 1σ-upper-edge* containment: even at the worst
    upper edge of either Moreva measurement, both observer perspectives
    respect the same theoretical QM ceiling simultaneously. The internal
    fidelity 1σ saturation case (`0.95 + 0.05 = 1`) is the load-bearing
    instance — saturation, not strict inequality.

    Chain depth: 4 named steps. -/
theorem moreva_dual_observer_long_chain_via_qm_ceiling :
    (moreva_2014_external_visibility.value : ℝ) +
      (moreva_2014_external_visibility.uncertainty : ℝ) ≤
    (page_wootters_qm_ceiling.value : ℝ) ∧
    (moreva_2014_internal_stationarity_fidelity.value : ℝ) +
      (moreva_2014_internal_stationarity_fidelity.uncertainty : ℝ) ≤
    (page_wootters_qm_ceiling.value : ℝ) := by
  -- Chain step 1: ceiling = 1 (page_wootters_qm_ceiling_value)
  have h_ceil := page_wootters_qm_ceiling_value
  -- Chain step 2: external central = 0.85
  have h_ext := moreva_2014_external_visibility_value
  -- Chain step 3: internal central = 0.95
  have h_int := moreva_2014_internal_stationarity_fidelity_value
  -- Chain step 4: uncertainties via simp
  have h_ext_unc :
      (moreva_2014_external_visibility.uncertainty : ℝ) = 10 / 100 := by
    simp [moreva_2014_external_visibility]
  have h_int_unc :
      (moreva_2014_internal_stationarity_fidelity.uncertainty : ℝ) = 5 / 100 := by
    simp [moreva_2014_internal_stationarity_fidelity]
  rw [h_ceil, h_ext, h_int, h_ext_unc, h_int_unc]
  refine ⟨?_, ?_⟩
  · norm_num -- 0.85 + 0.10 = 0.95 ≤ 1
  · norm_num -- 0.95 + 0.05 = 1.00 ≤ 1 (saturation)

#check moreva_dual_observer_long_chain_via_qm_ceiling
#check moreva_dual_observer_high_coherence

/-! ## Cross-reference: the QM ceiling is the formula's exact amplitude -/

/-- **Cross-reference (formula ↦ ceiling), pass 28.** The
    `page_wootters_qm_ceiling` value `1` — until now a free literal with
    `theory_bound [1,1]` — is the exact amplitude of the in-repo singlet
    conditional-correlation formula
    `quantumCorrelation_singlet a b = −cos(a − b)` (`BellTheorem.lean`), the
    same formula already locked to the Pauli–Kronecker operator algebra by
    `singlet_correlation_matches_derived` (BellTest). The Moreva conditional
    fringes `cos²((θ_R − θ_C)/2)` (this file's physics-context prose) are the
    exact algebraic transform `cos²(Δ/2) = (1 + cos Δ)/2` of the same cosine,
    so the ideal fringe visibility IS the cosine amplitude. Kernel content:
    the ceiling upper-bounds `|−cos(a−b)|` for ALL angle pairs AND is
    saturated at coincident angles (`|−cos 0| = 1`). The saturation equality
    pins the literal exactly: drift `value` to `99/100` or `101/100` and this
    theorem no longer compiles.

    **Honest scope.** DERIVED: the ∀-bound and the saturation equality of the
    in-repo formula against the encoded literal; the literal itself was not
    re-fit. This pins the ceiling to the formula's *amplitude*; it is
    sign-insensitive (replace `−cos` by `+cos` and the amplitude lock still
    holds — the sign is pinned separately by BellTest's
    `singlet_correlation_matches_derived`). The identification "fringe
    visibility = cosine amplitude" is the Malus-law expansion above, carried
    in prose per Moreva et al. PRA 89, 052122 (2014) — cited, not
    kernel-derived. The bound conjunct alone would be decorative; the
    saturation conjunct is the lock. -/
theorem page_wootters_ceiling_matches_derived :
    (∀ a b : ℝ, |quantumCorrelation_singlet a b| ≤
      (page_wootters_qm_ceiling.value : ℝ)) ∧
    |quantumCorrelation_singlet 0 0| = (page_wootters_qm_ceiling.value : ℝ) := by
  have h_ceil := page_wootters_qm_ceiling_value
  rw [h_ceil]
  refine ⟨fun a b => ?_, ?_⟩
  · simpa [quantumCorrelation_singlet, abs_neg] using Real.abs_cos_le_one (a - b)
  · simp [quantumCorrelation_singlet, Real.cos_zero]

#check page_wootters_ceiling_matches_derived

/-- Conditional Page–Wootters Malus-law coincidence probability
    `P(θ_R | θ_C) = (1 - E(θ_R, θ_C)) / 2 = (1 + cos(θ_R - θ_C)) / 2`
    derived from `quantumCorrelation_singlet`. -/
noncomputable def pw_time_malusProb (θ_R θ_C : ℝ) : ℝ :=
  (1 - quantumCorrelation_singlet θ_R θ_C) / 2

/-- **Derived Malus-law fringe contrast and external-observer visibility lock.**
    For every clock angle `θ : ℝ`, the conditional probability contrast between
    aligned (`θ_R = θ`) and orthogonal (`θ_R = θ + π`) settings equals
    `(page_wootters_qm_ceiling.value : ℝ) = 1`, upper-bounds the 1σ upper edge
    of `moreva_2014_external_visibility`, and certifies consistency of
    `Moreva2014ExternalVisibilityTest` and `PageWoottersQMCeilingTest`. -/
theorem pw_time_malus_visibility_matches_derived :
    (∀ θ : ℝ,
      pw_time_malusProb θ θ - pw_time_malusProb (θ + Real.pi) θ =
        (page_wootters_qm_ceiling.value : ℝ)) ∧
    (moreva_2014_external_visibility.value : ℝ) +
        (moreva_2014_external_visibility.uncertainty : ℝ) ≤
      pw_time_malusProb 0 0 - pw_time_malusProb Real.pi 0 ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  have hcontrast : ∀ θ : ℝ,
      pw_time_malusProb θ θ - pw_time_malusProb (θ + Real.pi) θ =
        (page_wootters_qm_ceiling.value : ℝ) := by
    intro θ
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [sub_self, add_sub_cancel_left, Real.cos_zero, Real.cos_pi,
        page_wootters_qm_ceiling_value]
    ring
  refine ⟨hcontrast, ?_, moreva2014ExternalVisibilityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  have h0 := hcontrast 0
  rw [zero_add] at h0
  rw [h0]
  exact moreva_dual_observer_long_chain_via_qm_ceiling.1

/-- **Derived unconditioned clock-trace stationarity and internal-observer lock.**
    Averaging `pw_time_malusProb θ_R` across orthogonal clock states `θ_C` and
    `θ_C + π` yields the angle-independent stationary probability `1 / 2` for all
    `θ_R, θ_C : ℝ`, while the normalized stationary fidelity
    `2 * ((pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + π)) / 2)`
    equals `(page_wootters_qm_ceiling.value : ℝ)`, lies inside
    `Moreva2014InternalStationarityTest.theoreticalBound`, and certifies
    `Moreva2014InternalStationarityTest` consistency. -/
theorem pw_time_internal_stationarity_matches_derived :
    (∀ θ_R θ_C : ℝ,
      (pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + Real.pi)) / 2 = 1 / 2) ∧
    (∀ θ_R θ_C : ℝ,
      2 * ((pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + Real.pi)) / 2) ∈
        TestablePrediction.theoreticalBound (alpha := Moreva2014InternalStationarityTest)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have hstat : ∀ θ_R θ_C : ℝ,
      (pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + Real.pi)) / 2 = 1 / 2 := by
    intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    have harg : θ_R - (θ_C + Real.pi) = -((θ_C - θ_R) + Real.pi) := by ring
    have hneg : θ_C - θ_R = -(θ_R - θ_C) := by ring
    rw [harg, Real.cos_neg, Real.cos_add_pi, hneg, Real.cos_neg]
    ring
  refine ⟨hstat, ?_, moreva2014InternalStationarityTest_consistent⟩
  intro θ_R θ_C
  rw [hstat θ_R θ_C]
  simp only [TestablePrediction.theoreticalBound, Set.mem_Icc]
  constructor <;> norm_num

/-- **Derived Page–Wootters rest-photon probability conservation and quadrature clock reading
    (`pw_time_quadrature_and_conservation_matches_derived`):**
    1. At every clock angle `θ_C : ℝ`, summing `pw_time_malusProb` over orthogonal rest-photon
       polarizations `θ_R` and `θ_R + π` yields `(page_wootters_qm_ceiling.value : ℝ) = 1`;
    2. At aligned clock reading `θ_R = θ_C`, `pw_time_malusProb θ_C θ_C` lies in
       `page_wootters_qm_ceiling.interval` (`[1, 1]`), and at orthogonal reading
       `θ_R = θ_C + π`, `pw_time_malusProb (θ_C + π) θ_C = 0`;
    3. At quadrature clock displacement `θ_R = θ_C + π/2`, `pw_time_malusProb (θ_C + π/2) θ_C = 1/2`,
       matching the lower endpoint of `TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest)`. -/
theorem pw_time_quadrature_and_conservation_matches_derived :
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C + pw_time_malusProb (θ_R + Real.pi) θ_C =
        (page_wootters_qm_ceiling.value : ℝ)) ∧
    (∀ θ_C : ℝ, pw_time_malusProb θ_C θ_C ∈ page_wootters_qm_ceiling.interval) ∧
    (∀ θ_C : ℝ, pw_time_malusProb (θ_C + Real.pi) θ_C = 0) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 2) θ_C ∈
        TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring,
        Real.cos_add_pi, page_wootters_qm_ceiling_value]
    ring
  · intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [sub_self, Real.cos_zero]
    simp [Measurement.interval, page_wootters_qm_ceiling]
  · intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi]
    ring
  · intro θ_C
    change pw_time_malusProb (θ_C + Real.pi / 2) θ_C ∈ Set.Icc (5 / 10 : ℝ) 1
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi_div_two]
    simp only [Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived partially-decohered Moreva 2014 visibility contrast and dual-interval enclosure
    (`pw_time_decohered_visibility_envelope_matches_derived`):**
    1. Weighting the singlet correlation `quantumCorrelation_singlet` by the measured
       external visibility `V = (moreva_2014_external_visibility.value : ℝ)` yields a
       conditional fringe contrast identically equal to `V` at every clock angle `θ : ℝ`,
       which lies inside both `moreva_2014_external_visibility.interval` and
       `TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest)`;
    2. Both `moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`) are subsets of
       `TestablePrediction.theoreticalBound (alpha := Moreva2014InternalStationarityTest)` (`[0.7, 1.0]`). -/
theorem pw_time_decohered_visibility_envelope_matches_derived :
    (∀ θ : ℝ,
      (1 - (moreva_2014_external_visibility.value : ℝ) *
          quantumCorrelation_singlet θ θ) / 2 -
        (1 - (moreva_2014_external_visibility.value : ℝ) *
          quantumCorrelation_singlet (θ + Real.pi) θ) / 2 =
        (moreva_2014_external_visibility.value : ℝ)) ∧
    ((1 - (moreva_2014_external_visibility.value : ℝ) *
        quantumCorrelation_singlet 0 0) / 2 -
      (1 - (moreva_2014_external_visibility.value : ℝ) *
        quantumCorrelation_singlet Real.pi 0) / 2) ∈
      moreva_2014_external_visibility.interval ∧
    moreva_2014_external_visibility.interval ⊆
      TestablePrediction.theoreticalBound (alpha := Moreva2014InternalStationarityTest) ∧
    moreva_2014_internal_stationarity_fidelity.interval ⊆
      TestablePrediction.theoreticalBound (alpha := Moreva2014InternalStationarityTest) := by
  have hV : ∀ θ : ℝ,
      (1 - (moreva_2014_external_visibility.value : ℝ) *
          quantumCorrelation_singlet θ θ) / 2 -
        (1 - (moreva_2014_external_visibility.value : ℝ) *
          quantumCorrelation_singlet (θ + Real.pi) θ) / 2 =
        (moreva_2014_external_visibility.value : ℝ) := by
    intro θ
    unfold quantumCorrelation_singlet
    rw [sub_self, add_sub_cancel_left, Real.cos_zero, Real.cos_pi]
    ring
  refine ⟨hV, ?_, ?_, moreva2014InternalStationarityTest_consistent⟩
  · have h0 := hV 0
    rw [zero_add] at h0
    rw [h0]
    exact moreva_2014_external_visibility.value_mem_interval
  · change moreva_2014_external_visibility.consistentWith (Set.Icc (7 / 10) 1)
    rw [Measurement.consistentWith_Icc_iff]
    refine ⟨?_, ?_⟩ <;> simp [moreva_2014_external_visibility] <;> norm_num

/-- **Relational time-shift invariance, clock-rest exchange symmetry, and probability bounds
    (`pw_time_shift_invariance_and_exchange_symmetry_matches_derived`):**
    1. `pw_time_malusProb` is invariant under simultaneous relational phase shifts:
       `∀ θ_R θ_C δ : ℝ, pw_time_malusProb (θ_R + δ) (θ_C + δ) = pw_time_malusProb θ_R θ_C`;
    2. `pw_time_malusProb` is symmetric under exchanging the clock and rest subsystems:
       `∀ θ_R θ_C : ℝ, pw_time_malusProb θ_R θ_C = pw_time_malusProb θ_C θ_R`;
    3. For all `θ_R θ_C : ℝ`, `pw_time_malusProb θ_R θ_C ∈ Set.Icc 0 (page_wootters_qm_ceiling.value : ℝ)`;
    4. `PageWoottersQMCeilingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem pw_time_shift_invariance_and_exchange_symmetry_matches_derived :
    (∀ θ_R θ_C δ : ℝ,
      pw_time_malusProb (θ_R + δ) (θ_C + δ) = pw_time_malusProb θ_R θ_C) ∧
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C = pw_time_malusProb θ_C θ_R) ∧
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C ∈
        Set.Icc (0 : ℝ) (page_wootters_qm_ceiling.value : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_, ?_, pageWoottersQMCeilingTest_consistent⟩
  · intro θ_R θ_C δ
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show (θ_R + δ) - (θ_C + δ) = θ_R - θ_C by ring]
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R - θ_C = -(θ_C - θ_R) by ring, Real.cos_neg]
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [page_wootters_qm_ceiling_value, Set.mem_Icc]
    have hcos_lo := Real.neg_one_le_cos (θ_R - θ_C)
    have hcos_hi := Real.cos_le_one (θ_R - θ_C)
    constructor <;> linarith

/-- **Moreva 2014 external-visibility vs internal-stationarity deficit ratio and overlap bridge
    (`pw_time_visibility_fidelity_deficit_and_sum_matches_derived`):**
    1. The external visibility deficit from the QM ceiling `1 - V_ext = 15 / 100` equals
       exactly `3` times the internal stationarity deficit `1 - F_int = 5 / 100`;
    2. Their midpoint `((moreva_2014_external_visibility.value : ℝ) + (moreva_2014_internal_stationarity_fidelity.value : ℝ)) / 2 = 9 / 10`
       lies in the intersection `moreva_2014_external_visibility.interval ∩ moreva_2014_internal_stationarity_fidelity.interval`;
    3. Both `Moreva2014ExternalVisibilityTest` and `Moreva2014InternalStationarityTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem pw_time_visibility_fidelity_deficit_and_sum_matches_derived :
    (page_wootters_qm_ceiling.value : ℝ) -
      (moreva_2014_external_visibility.value : ℝ) = 15 / 100 ∧
    (page_wootters_qm_ceiling.value : ℝ) -
      (moreva_2014_internal_stationarity_fidelity.value : ℝ) = 5 / 100 ∧
    (page_wootters_qm_ceiling.value : ℝ) -
      (moreva_2014_external_visibility.value : ℝ) =
      3 * ((page_wootters_qm_ceiling.value : ℝ) -
        (moreva_2014_internal_stationarity_fidelity.value : ℝ)) ∧
    ((moreva_2014_external_visibility.value : ℝ) +
      (moreva_2014_internal_stationarity_fidelity.value : ℝ)) / 2 ∈
      moreva_2014_external_visibility.interval ∩
        moreva_2014_internal_stationarity_fidelity.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent⟩
  · simp [page_wootters_qm_ceiling, moreva_2014_external_visibility]; norm_num
  · simp [page_wootters_qm_ceiling, moreva_2014_internal_stationarity_fidelity]; norm_num
  · simp [page_wootters_qm_ceiling, moreva_2014_external_visibility,
          moreva_2014_internal_stationarity_fidelity]; norm_num
  · simp [Measurement.interval, moreva_2014_external_visibility,
          moreva_2014_internal_stationarity_fidelity, Set.mem_Icc]; norm_num

/-- **Derived `π/3` Page–Wootters clock reading and Moreva 2014 1σ lower-edge lock
    (`pw_time_pi_third_evolution_and_lower_edge_matches_derived`):**
    1. At clock displacement `θ_R = θ_C + π/3`, `pw_time_malusProb (θ_C + π/3) θ_C = 3 / 4`,
       matching the exact 1σ lower edge `(moreva_2014_external_visibility.value : ℝ) - moreva_2014_external_visibility.uncertainty`;
    2. At the orthogonal setting `θ_R = θ_C + π/3 + π`, `pw_time_malusProb (θ_C + π/3 + π) θ_C = 1 / 4`,
       so their contrast equals `1 / 2` (the lower endpoint of `Moreva2014ExternalVisibilityTest.theoreticalBound`);
    3. `pw_time_malusProb (θ_C + π/3) θ_C ∈ moreva_2014_external_visibility.interval`, paired with
       `Moreva2014ExternalVisibilityTest` consistency. -/
theorem pw_time_pi_third_evolution_and_lower_edge_matches_derived :
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 3) θ_C =
        (moreva_2014_external_visibility.value : ℝ) -
          (moreva_2014_external_visibility.uncertainty : ℝ)) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 3 + Real.pi) θ_C = 1 / 4) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 3) θ_C ∈
        moreva_2014_external_visibility.interval) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have hpi3 : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + Real.pi / 3) θ_C = 3 / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi_div_three]
    ring
  refine ⟨?_, ?_, ?_, moreva2014ExternalVisibilityTest_consistent⟩
  · intro θ_C
    rw [hpi3 θ_C]
    simp [moreva_2014_external_visibility]
    norm_num
  · intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_C + Real.pi / 3 + Real.pi - θ_C = Real.pi / 3 + Real.pi by ring,
        Real.cos_add_pi, Real.cos_pi_div_three]
    ring
  · intro θ_C
    rw [hpi3 θ_C]
    simp [Measurement.interval, moreva_2014_external_visibility, Set.mem_Icc]
    norm_num

/-- **Moreva 2014 1σ uncertainty ratio, overlap width, and quadrature-to-aligned midpoint lock
    (`pw_time_uncertainty_ratio_and_overlap_width_matches_derived`):**
    1. For every clock angle `θ_C : ℝ`, averaging the aligned (`θ_R = θ_C`) and quadrature
       (`θ_R = θ_C + π/2`) Malus probabilities yields `3 / 4`, which lies in
       `moreva_2014_external_visibility.interval`;
    2. The external visibility 1σ uncertainty (`10 / 100`) is twice the internal stationarity
       1σ uncertainty (`5 / 100`), and the 1σ interval overlap `[0.90, 0.95]` has width `5 / 100`;
    3. Both `Moreva2014InternalStationarityTest` and `PageWoottersQMCeilingTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem pw_time_uncertainty_ratio_and_overlap_width_matches_derived :
    (∀ θ_C : ℝ,
      (pw_time_malusProb θ_C θ_C + pw_time_malusProb (θ_C + Real.pi / 2) θ_C) / 2 = 3 / 4) ∧
    (moreva_2014_external_visibility.uncertainty : ℝ) =
      2 * (moreva_2014_internal_stationarity_fidelity.uncertainty : ℝ) ∧
    ((moreva_2014_external_visibility.value : ℝ) +
        (moreva_2014_external_visibility.uncertainty : ℝ)) -
      ((moreva_2014_internal_stationarity_fidelity.value : ℝ) -
        (moreva_2014_internal_stationarity_fidelity.uncertainty : ℝ)) = 5 / 100 ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_, ?_,
    moreva2014InternalStationarityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [sub_self, add_sub_cancel_left, Real.cos_zero, Real.cos_pi_div_two]
    ring
  · simp [moreva_2014_external_visibility, moreva_2014_internal_stationarity_fidelity]
    norm_num
  · simp [moreva_2014_external_visibility, moreva_2014_internal_stationarity_fidelity]
    norm_num

/-- **Derived `2π/3` Page–Wootters clock reading, `π/3` vs `2π/3` contrast, and Moreva 2014 lower-edge lock
    (`pw_time_w20_two_pi_thirds_evolution_and_contrast_matches_derived`):**
    1. At clock displacement `θ_R = θ_C + 2π/3`, `pw_time_malusProb (θ_C + 2 * Real.pi / 3) θ_C = 1 / 4`,
       and at `θ_R = θ_C + 2π/3 + π`, `pw_time_malusProb (θ_C + 2 * Real.pi / 3 + Real.pi) θ_C = 3 / 4`;
    2. For every `θ_C : ℝ`, the `π/3` and `2π/3` conditional probabilities sum to `1` and have contrast `1 / 2`;
    3. `pw_time_malusProb (θ_C + 2 * Real.pi / 3 + Real.pi) θ_C ∈ moreva_2014_external_visibility.interval`,
       paired with `Moreva2014ExternalVisibilityTest` consistency. -/
theorem pw_time_w20_two_pi_thirds_evolution_and_contrast_matches_derived :
    (∀ θ_C : ℝ, pw_time_malusProb (θ_C + 2 * Real.pi / 3) θ_C = 1 / 4) ∧
    (∀ θ_C : ℝ, pw_time_malusProb (θ_C + 2 * Real.pi / 3 + Real.pi) θ_C = 3 / 4) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 3) θ_C +
        pw_time_malusProb (θ_C + 2 * Real.pi / 3) θ_C = 1 ∧
      pw_time_malusProb (θ_C + Real.pi / 3) θ_C -
        pw_time_malusProb (θ_C + 2 * Real.pi / 3) θ_C = 1 / 2) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + 2 * Real.pi / 3 + Real.pi) θ_C ∈
        moreva_2014_external_visibility.interval) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have hpi3 : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + Real.pi / 3) θ_C = 3 / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi_div_three]
    ring
  have h2pi3 : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + 2 * Real.pi / 3) θ_C = 1 / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_C + 2 * Real.pi / 3 - θ_C = Real.pi - Real.pi / 3 by ring,
        Real.cos_pi_sub, Real.cos_pi_div_three]
    ring
  have h2pi3_pi : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + 2 * Real.pi / 3 + Real.pi) θ_C = 3 / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_C + 2 * Real.pi / 3 + Real.pi - θ_C = (Real.pi - Real.pi / 3) + Real.pi by ring,
        Real.cos_add_pi, Real.cos_pi_sub, Real.cos_pi_div_three]
    ring
  refine ⟨h2pi3, h2pi3_pi, ?_, ?_, moreva2014ExternalVisibilityTest_consistent⟩
  · intro θ_C
    rw [hpi3 θ_C, h2pi3 θ_C]
    constructor <;> norm_num
  · intro θ_C
    rw [h2pi3_pi θ_C]
    simp [Measurement.interval, moreva_2014_external_visibility, Set.mem_Icc]
    norm_num

/-- **Four-phase Page–Wootters clock tomography identity & Moreva 2014 `[9/10, 19/20]` overlap window derived bridge
    (`pw_time_w20_four_phase_tomography_average_and_overlap_bounds_matches_derived`):**
    1. For all `θ_R θ_C : ℝ`, averaging `pw_time_malusProb` across the four quarter-period settings
       `θ_R`, `θ_R + π/2`, `θ_R + π`, and `θ_R + π/2 + π` yields `1 / 2` identically;
    2. The intersection `moreva_2014_external_visibility.interval ∩ moreva_2014_internal_stationarity_fidelity.interval`
       equals `Set.Icc (9 / 10 : ℝ) (19 / 20)` (`[0.90, 0.95]`), and the QM ceiling 1σ lower edge `999 / 1000`
       belongs to `moreva_2014_internal_stationarity_fidelity.interval`;
    3. `Moreva2014ExternalVisibilityTest`, `Moreva2014InternalStationarityTest`, and
       `PageWoottersQMCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem pw_time_w20_four_phase_tomography_average_and_overlap_bounds_matches_derived :
    (∀ θ_R θ_C : ℝ,
      (pw_time_malusProb θ_R θ_C +
        pw_time_malusProb (θ_R + Real.pi / 2) θ_C +
        pw_time_malusProb (θ_R + Real.pi) θ_C +
        pw_time_malusProb (θ_R + Real.pi / 2 + Real.pi) θ_C) / 4 = 1 / 2) ∧
    moreva_2014_external_visibility.interval ∩
      moreva_2014_internal_stationarity_fidelity.interval =
      Set.Icc (9 / 10 : ℝ) (19 / 20) ∧
    (page_wootters_qm_ceiling.value : ℝ) - (page_wootters_qm_ceiling.uncertainty : ℝ) ∈
      moreva_2014_internal_stationarity_fidelity.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring,
        show θ_R + Real.pi / 2 + Real.pi - θ_C = (θ_R + Real.pi / 2 - θ_C) + Real.pi by ring,
        Real.cos_add_pi, Real.cos_add_pi]
    ring
  · ext x
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, Set.mem_inter_iff, Set.mem_Icc]
    push_cast
    constructor
    · rintro ⟨⟨h1, h2⟩, ⟨h3, h4⟩⟩
      exact ⟨by linarith, by linarith⟩
    · rintro ⟨h1, h2⟩
      exact ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩
  · simp [Measurement.interval, page_wootters_qm_ceiling,
      moreva_2014_internal_stationarity_fidelity, Set.mem_Icc]
    norm_num

/-- **Quadrature probability variance (`1/4`), four-phase second moment (`3/2`), and Moreva 2014 difference/midpoint envelopes derived bridge
    (`pw_time_w24_quadrature_variance_and_four_phase_second_moment_matches_derived`):**
    1. For all `θ_R θ_C : ℝ`, `(pw_time_malusProb θ_R θ_C - 1 / 2) ^ 2 + (pw_time_malusProb (θ_R + Real.pi / 2) θ_C - 1 / 2) ^ 2 = 1 / 4`,
       and summing the squared probabilities across the four quarter-period settings yields `3 / 2`;
    2. Across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       `f - v ∈ Set.Icc (-1 / 20 : ℝ) (1 / 4)` and `(v + f) / 2 ∈ Set.Icc (33 / 40 : ℝ) (39 / 40)`;
    3. `Moreva2014ExternalVisibilityTest`, `Moreva2014InternalStationarityTest`, and
       `PageWoottersQMCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem pw_time_w24_quadrature_variance_and_four_phase_second_moment_matches_derived :
    (∀ θ_R θ_C : ℝ,
      (pw_time_malusProb θ_R θ_C - 1 / 2) ^ 2 +
        (pw_time_malusProb (θ_R + Real.pi / 2) θ_C - 1 / 2) ^ 2 = 1 / 4 ∧
      pw_time_malusProb θ_R θ_C ^ 2 +
        pw_time_malusProb (θ_R + Real.pi / 2) θ_C ^ 2 +
        pw_time_malusProb (θ_R + Real.pi) θ_C ^ 2 +
        pw_time_malusProb (θ_R + Real.pi / 2 + Real.pi) θ_C ^ 2 = 3 / 2) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      ∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
        f - v ∈ Set.Icc (-1 / 20 : ℝ) (1 / 4) ∧
        (v + f) / 2 ∈ Set.Icc (33 / 40 : ℝ) (39 / 40)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring,
        show θ_R + Real.pi / 2 + Real.pi - θ_C = (θ_R - θ_C) + Real.pi / 2 + Real.pi by ring,
        show θ_R + Real.pi / 2 - θ_C = (θ_R - θ_C) + Real.pi / 2 by ring,
        Real.cos_add_pi, Real.cos_add_pi, Real.cos_add_pi_div_two]
    exact ⟨by linear_combination (1 / 4 : ℝ) * Real.sin_sq_add_cos_sq (θ_R - θ_C),
           by linear_combination (1 / 2 : ℝ) * Real.sin_sq_add_cos_sq (θ_R - θ_C)⟩
  · intro v hv f hf
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, Set.mem_Icc] at hv hf ⊢
    push_cast at hv hf
    exact ⟨⟨by linarith [hv.2, hf.1], by linarith [hv.1, hf.2]⟩,
           ⟨by linarith [hv.1, hf.1], by linarith [hv.2, hf.2]⟩⟩

/-- **Derived `π/4` diagonal Page–Wootters clock readings (`(2±√2)/4`), product invariant (`1/8`), and Moreva 2014 visibility-to-fidelity ratio envelope
    (`pw_time_w24_pi_fourth_diagonal_contrast_and_moreva_ratio_envelope_matches_derived`):**
    1. At diagonal clock displacements `θ_R = θ_C + π/4` and `θ_R = θ_C + π/4 + π`,
       `pw_time_malusProb (θ_C + Real.pi / 4) θ_C = (2 + Real.sqrt 2) / 4`,
       `pw_time_malusProb (θ_C + Real.pi / 4 + Real.pi) θ_C = (2 - Real.sqrt 2) / 4`,
       and their product equals `1 / 8`;
    2. Across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       the visibility deficit `1 - v` lies in `Set.Icc (1 / 20 : ℝ) (1 / 4)` and the ratio
       `v / f` lies in `Set.Icc (3 / 4 : ℝ) (19 / 18)`;
    3. Both `Moreva2014ExternalVisibilityTest` and `Moreva2014InternalStationarityTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem pw_time_w24_pi_fourth_diagonal_contrast_and_moreva_ratio_envelope_matches_derived :
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 4) θ_C = (2 + Real.sqrt 2) / 4 ∧
      pw_time_malusProb (θ_C + Real.pi / 4 + Real.pi) θ_C = (2 - Real.sqrt 2) / 4 ∧
      pw_time_malusProb (θ_C + Real.pi / 4) θ_C *
        pw_time_malusProb (θ_C + Real.pi / 4 + Real.pi) θ_C = 1 / 8) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      1 - v ∈ Set.Icc (1 / 20 : ℝ) (1 / 4)) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      ∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
        v / f ∈ Set.Icc (3 / 4 : ℝ) (19 / 18)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h1 : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + Real.pi / 4) θ_C = (2 + Real.sqrt 2) / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi_div_four]
    ring
  have h2 : ∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 4 + Real.pi) θ_C = (2 - Real.sqrt 2) / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_C + Real.pi / 4 + Real.pi - θ_C = Real.pi / 4 + Real.pi by ring,
        Real.cos_add_pi, Real.cos_pi_div_four]
    ring
  refine ⟨?_, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent⟩
  · intro θ_C
    refine ⟨h1 θ_C, h2 θ_C, ?_⟩
    rw [h1 θ_C, h2 θ_C]
    have hsq : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    linear_combination -(1 / 16 : ℝ) * hsq
  · intro v hv
    simp only [Measurement.interval, moreva_2014_external_visibility, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]
  · intro v hv f hf
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, Set.mem_Icc] at hv hf ⊢
    push_cast at hv hf
    have hf_pos : (0 : ℝ) < f := by linarith [hf.1]
    constructor
    · rw [le_div_iff₀ hf_pos]; linarith [hv.1, hf.2]
    · rw [div_le_iff₀ hf_pos]; linarith [hv.2, hf.1]

/-- **Derived `π/6` Page–Wootters clock readings (`(2±√3)/4`), product invariant (`1/16`), and Moreva 2014 joint visibility–fidelity product envelope
    (`pw_time_w28_pi_sixth_evolution_and_complement_product_matches_derived`):**
    1. At clock displacements `θ_R = θ_C + π/6` and `θ_R = θ_C + π/6 + π`,
       `pw_time_malusProb (θ_C + Real.pi / 6) θ_C = (2 + Real.sqrt 3) / 4`,
       `pw_time_malusProb (θ_C + Real.pi / 6 + Real.pi) θ_C = (2 - Real.sqrt 3) / 4`,
       and their product equals `1 / 16`;
    2. Across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       the joint product `v * f` lies in `Set.Icc (27 / 40 : ℝ) (19 / 20)`;
    3. Both `Moreva2014ExternalVisibilityTest` and `Moreva2014InternalStationarityTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem pw_time_w28_pi_sixth_evolution_and_complement_product_matches_derived :
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 6) θ_C = (2 + Real.sqrt 3) / 4 ∧
      pw_time_malusProb (θ_C + Real.pi / 6 + Real.pi) θ_C = (2 - Real.sqrt 3) / 4 ∧
      pw_time_malusProb (θ_C + Real.pi / 6) θ_C *
        pw_time_malusProb (θ_C + Real.pi / 6 + Real.pi) θ_C = 1 / 16) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      ∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
        v * f ∈ Set.Icc (27 / 40 : ℝ) (19 / 20)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h1 : ∀ θ_C : ℝ, pw_time_malusProb (θ_C + Real.pi / 6) θ_C = (2 + Real.sqrt 3) / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [add_sub_cancel_left, Real.cos_pi_div_six]
    ring
  have h2 : ∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 6 + Real.pi) θ_C = (2 - Real.sqrt 3) / 4 := by
    intro θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_C + Real.pi / 6 + Real.pi - θ_C = Real.pi / 6 + Real.pi by ring,
        Real.cos_add_pi, Real.cos_pi_div_six]
    ring
  refine ⟨?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent⟩
  · intro θ_C
    refine ⟨h1 θ_C, h2 θ_C, ?_⟩
    rw [h1 θ_C, h2 θ_C]
    have hsq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    linear_combination -(1 / 16 : ℝ) * hsq
  · intro v hv f hf
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, Set.mem_Icc] at hv hf ⊢
    push_cast at hv hf
    constructor <;> nlinarith [hv.1, hv.2, hf.1, hf.2]

/-- **Derived orthogonal clock-reading product law (`(1/4) sin²(θ_R - θ_C)`), quadrature maximum (`1/4`), and Moreva 2014 stationarity deficit envelope
    (`pw_time_w28_complement_product_quarter_sin_sq_and_fidelity_deficit_matches_derived`):**
    1. For all `θ_R θ_C : ℝ`,
       `pw_time_malusProb θ_R θ_C * pw_time_malusProb (θ_R + Real.pi) θ_C = (1 / 4 : ℝ) * Real.sin (θ_R - θ_C) ^ 2`,
       and at quadrature `θ_R = θ_C + π/2` this product equals `1 / 4`;
    2. Across `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       the stationarity deficit `(page_wootters_qm_ceiling.value : ℝ) - f` lies in `Set.Icc (0 : ℝ) (1 / 10)`,
       and across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`),
       `((page_wootters_qm_ceiling.value : ℝ) - v) - ((page_wootters_qm_ceiling.value : ℝ) - f) ∈ Set.Icc (-1 / 20 : ℝ) (1 / 4)`;
    3. `Moreva2014ExternalVisibilityTest`, `Moreva2014InternalStationarityTest`, and `PageWoottersQMCeilingTest`
       satisfy `TestablePrediction.isConsistent`. -/
theorem pw_time_w28_complement_product_quarter_sin_sq_and_fidelity_deficit_matches_derived :
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C * pw_time_malusProb (θ_R + Real.pi) θ_C =
        (1 / 4 : ℝ) * Real.sin (θ_R - θ_C) ^ 2) ∧
    (∀ θ_C : ℝ,
      pw_time_malusProb (θ_C + Real.pi / 2) θ_C *
        pw_time_malusProb (θ_C + Real.pi / 2 + Real.pi) θ_C = 1 / 4) ∧
    (∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
      (page_wootters_qm_ceiling.value : ℝ) - f ∈ Set.Icc (0 : ℝ) (1 / 10)) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      ∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
        ((page_wootters_qm_ceiling.value : ℝ) - v) -
          ((page_wootters_qm_ceiling.value : ℝ) - f) ∈ Set.Icc (-1 / 20 : ℝ) (1 / 4)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  have hprod : ∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C * pw_time_malusProb (θ_R + Real.pi) θ_C =
        (1 / 4 : ℝ) * Real.sin (θ_R - θ_C) ^ 2 := by
    intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring, Real.cos_add_pi]
    have hsc := Real.sin_sq_add_cos_sq (θ_R - θ_C)
    linear_combination -(1 / 4 : ℝ) * hsc
  refine ⟨hprod, ?_, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_C
    rw [hprod (θ_C + Real.pi / 2) θ_C, add_sub_cancel_left, Real.sin_pi_div_two]
    norm_num
  · intro f hf
    simp only [Measurement.interval, moreva_2014_internal_stationarity_fidelity,
      page_wootters_qm_ceiling, Set.mem_Icc] at hf ⊢
    push_cast at hf ⊢
    constructor <;> linarith [hf.1, hf.2]
  · intro v hv f hf
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, page_wootters_qm_ceiling,
      Set.mem_Icc] at hv hf ⊢
    push_cast at hv hf ⊢
    constructor <;> linarith [hv.1, hv.2, hf.1, hf.2]

/-- **Wave 32 antipodal Malus difference / square-difference (`cos(θ_R - θ_C)`) and Moreva 1σ midpoint envelope
    (`pw_time_w32_malus_diff_matches_derived`):**
    1. For all `θ_R θ_C : ℝ`, both `pw_time_malusProb θ_R θ_C - pw_time_malusProb (θ_R + Real.pi) θ_C`
       and `pw_time_malusProb θ_R θ_C ^ 2 - pw_time_malusProb (θ_R + Real.pi) θ_C ^ 2` equal
       `Real.cos (θ_R - θ_C)`;
    2. Across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       `(v + f) / 2 ∈ Set.Icc (33 / 40 : ℝ) (39 / 40)`;
    3. Both `Moreva2014ExternalVisibilityTest` and `Moreva2014InternalStationarityTest` satisfy `TestablePrediction.isConsistent`. -/
theorem pw_time_w32_malus_diff_matches_derived :
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C - pw_time_malusProb (θ_R + Real.pi) θ_C =
        Real.cos (θ_R - θ_C) ∧
      pw_time_malusProb θ_R θ_C ^ 2 - pw_time_malusProb (θ_R + Real.pi) θ_C ^ 2 =
        Real.cos (θ_R - θ_C)) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      ∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
        (v + f) / 2 ∈ Set.Icc (33 / 40 : ℝ) (39 / 40)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  refine ⟨?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent⟩
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring, Real.cos_add_pi]
    exact ⟨by ring, by ring⟩
  · intro v hv f hf
    simp only [Measurement.interval, moreva_2014_external_visibility,
      moreva_2014_internal_stationarity_fidelity, Set.mem_Icc] at hv hf ⊢
    push_cast at hv hf
    constructor <;> linarith [hv.1, hv.2, hf.1, hf.2]

/-- **Wave 32 shifted-antipodal four-phase average (`1/2`), antipodal second moment, and half-visibility excess envelopes
    (`pw_time_w32_eight_phase_matches_derived`):**
    1. For all `θ_R θ_C δ : ℝ`, the average of two antipodal Malus pairs separated by any phase shift `δ`
       satisfies `(pw_time_malusProb θ_R θ_C + pw_time_malusProb (θ_R + Real.pi) θ_C + pw_time_malusProb (θ_R + δ) θ_C + pw_time_malusProb (θ_R + δ + Real.pi) θ_C) / 4 = 1 / 2`,
       and `pw_time_malusProb θ_R θ_C ^ 2 + pw_time_malusProb (θ_R + Real.pi) θ_C ^ 2 = (1 + Real.cos (θ_R - θ_C) ^ 2) / 2`;
    2. Across `v ∈ moreva_2014_external_visibility.interval` (`[0.75, 0.95]`) and
       `f ∈ moreva_2014_internal_stationarity_fidelity.interval` (`[0.90, 1.00]`),
       `v - 1 / 2 ∈ Set.Icc (1 / 4 : ℝ) (9 / 20)` and `f - 1 / 2 ∈ Set.Icc (2 / 5 : ℝ) (1 / 2)`;
    3. Both `Moreva2014ExternalVisibilityTest` and `PageWoottersQMCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem pw_time_w32_eight_phase_matches_derived :
    (∀ θ_R θ_C δ : ℝ,
      (pw_time_malusProb θ_R θ_C + pw_time_malusProb (θ_R + Real.pi) θ_C +
        pw_time_malusProb (θ_R + δ) θ_C + pw_time_malusProb (θ_R + δ + Real.pi) θ_C) / 4 =
        1 / 2) ∧
    (∀ θ_R θ_C : ℝ,
      pw_time_malusProb θ_R θ_C ^ 2 + pw_time_malusProb (θ_R + Real.pi) θ_C ^ 2 =
        (1 + Real.cos (θ_R - θ_C) ^ 2) / 2) ∧
    (∀ v ∈ moreva_2014_external_visibility.interval,
      v - 1 / 2 ∈ Set.Icc (1 / 4 : ℝ) (9 / 20)) ∧
    (∀ f ∈ moreva_2014_internal_stationarity_fidelity.interval,
      f - 1 / 2 ∈ Set.Icc (2 / 5 : ℝ) (1 / 2)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_R θ_C δ
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring,
        show θ_R + δ + Real.pi - θ_C = (θ_R + δ - θ_C) + Real.pi by ring,
        Real.cos_add_pi, Real.cos_add_pi]
    ring
  · intro θ_R θ_C
    unfold pw_time_malusProb quantumCorrelation_singlet
    rw [show θ_R + Real.pi - θ_C = (θ_R - θ_C) + Real.pi by ring, Real.cos_add_pi]
    ring
  · intro v hv
    simp only [Measurement.interval, moreva_2014_external_visibility, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]
  · intro f hf
    simp only [Measurement.interval, moreva_2014_internal_stationarity_fidelity,
      Set.mem_Icc] at hf ⊢
    push_cast at hf
    constructor <;> linarith [hf.1, hf.2]

#check pw_time_malusProb
#check pw_time_malus_visibility_matches_derived
#check pw_time_internal_stationarity_matches_derived
#check pw_time_quadrature_and_conservation_matches_derived
#check pw_time_decohered_visibility_envelope_matches_derived
#check pw_time_shift_invariance_and_exchange_symmetry_matches_derived
#check pw_time_visibility_fidelity_deficit_and_sum_matches_derived
#check pw_time_pi_third_evolution_and_lower_edge_matches_derived
#check pw_time_uncertainty_ratio_and_overlap_width_matches_derived
#check pw_time_w20_two_pi_thirds_evolution_and_contrast_matches_derived
#check pw_time_w20_four_phase_tomography_average_and_overlap_bounds_matches_derived
#check pw_time_w24_quadrature_variance_and_four_phase_second_moment_matches_derived
#check pw_time_w24_pi_fourth_diagonal_contrast_and_moreva_ratio_envelope_matches_derived
#check pw_time_w28_pi_sixth_evolution_and_complement_product_matches_derived
#check pw_time_w28_complement_product_quarter_sin_sq_and_fidelity_deficit_matches_derived
#check pw_time_w32_malus_diff_matches_derived
#check pw_time_w32_eight_phase_matches_derived
assert_pure_kernel page_wootters_ceiling_matches_derived
assert_pure_kernel pw_time_malus_visibility_matches_derived
assert_pure_kernel pw_time_internal_stationarity_matches_derived
assert_pure_kernel pw_time_quadrature_and_conservation_matches_derived
assert_pure_kernel pw_time_decohered_visibility_envelope_matches_derived
assert_pure_kernel pw_time_shift_invariance_and_exchange_symmetry_matches_derived
assert_pure_kernel pw_time_visibility_fidelity_deficit_and_sum_matches_derived
assert_pure_kernel pw_time_pi_third_evolution_and_lower_edge_matches_derived
assert_pure_kernel pw_time_uncertainty_ratio_and_overlap_width_matches_derived
assert_pure_kernel pw_time_w20_two_pi_thirds_evolution_and_contrast_matches_derived
assert_pure_kernel pw_time_w20_four_phase_tomography_average_and_overlap_bounds_matches_derived
assert_pure_kernel pw_time_w24_quadrature_variance_and_four_phase_second_moment_matches_derived
assert_pure_kernel pw_time_w24_pi_fourth_diagonal_contrast_and_moreva_ratio_envelope_matches_derived
assert_pure_kernel pw_time_w28_pi_sixth_evolution_and_complement_product_matches_derived
assert_pure_kernel pw_time_w28_complement_product_quarter_sin_sq_and_fidelity_deficit_matches_derived
assert_pure_kernel pw_time_w32_malus_diff_matches_derived
assert_pure_kernel pw_time_w32_eight_phase_matches_derived

end PhysProof
