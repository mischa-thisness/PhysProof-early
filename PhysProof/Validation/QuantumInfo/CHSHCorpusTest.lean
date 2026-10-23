/- @dashboard
id: chsh_corpus_test
label: CHSH Corpus — eight experiments inside the derived window (2, 2√2]
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, bell_theorem, pauli_chsh, bell_test
witness_level: intended
domain: quantum_info
desc: Eight published CHSH S-values (1998–2022) on six physical platforms — photons, NV spins, trapped ions, neutral atoms, superconducting qubits, Josephson phase qubits — each recorded as a Measurement with its exact published 1σ uncertainty and proved to sit, as a whole 1σ band, inside the half-open window (2, 2√2] whose two edges are theorems of this library. The lower edge 2 is chsh_inequality (every local-hidden-variable model has S ≤ 2); the upper edge 2√2 is chsh_pauli_norm, the exact operator norm of the Pauli CHSH operator, itself the specialisation of the C*-algebra ceiling chsh_tsirelson_ceiling. Each datum also carries a refutation of the LHV band [0, 2], and a corpus-level theorem places every LHV model's S strictly below every datum's 1σ floor. Zero sorrys, zero axioms.
relevance: BellTest.lean and CHSHLoopholeFreeTest.lean cover the three 2015 loophole-free tests, Aspect 1982 and Storz 2023 on three platforms. This file lands the eight CHSH rows of the 2026-10-07 quantum_info ledger — three new platforms (trapped ions, neutral atoms, Josephson phase qubits), the first locality-closing test (Weihs 1998), the Hensen replication run (2016), two device-independent QKD links (Nadlinger 2022, Zhang 2022), the human-randomness BIG Bell Test (2018, ETH entry) and the two detection-loophole-closing matter-qubit firsts (Matsukevich 2008, Ansmann 2009). The window is the same derived window the siblings use, so the domain's Bell corpus now spans sixteen S-values with both edges derived rather than typed.
diffRationale: Easy. Eight Measurement records, eight TestablePrediction instances on Set.Ioc 2 (2√2), one generic containment lemma (Icc ⊆ Ioc through Set.Icc_subset_Ioc_iff, the upper edge through the squaring identity 2√2 = √8 from tsirelson_bound and Real.le_sqrt_of_sq_le), eight LHV refutations through BellTest's violates_lhv_of_lower_gt_two, and a corpus list with List-quantified theorems closed by norm_num over exact rationals. The only non-arithmetic content is imported — chsh_inequality and chsh_pauli_norm — and the matches_derived theorem binds both edges to those two names.
ref: Rosenfeld et al. (2017), Weihs et al. (1998), Nadlinger et al. (2022), Hensen et al. (2016), Zhang et al. (2022), The BIG Bell Test Collaboration (2018), Matsukevich et al. (2008), Ansmann et al. (2009), CHSH (1969), Tsirelson (1980)
url: https://doi.org/10.1103/PhysRevLett.119.010402
links:
  - Rosenfeld et al. 2017: Event-Ready Bell Test Using Entangled Atoms Simultaneously Closing Detection and Locality Loopholes | https://doi.org/10.1103/PhysRevLett.119.010402 | paper
  - Weihs et al. 1998: Violation of Bell's inequality under strict Einstein locality conditions | https://doi.org/10.1103/PhysRevLett.81.5039 | paper
  - Nadlinger et al. 2022: Experimental quantum key distribution certified by Bell's theorem | https://doi.org/10.1038/s41586-022-04941-5 | paper
  - Hensen et al. 2016: Loophole-free Bell test using electron spins in diamond — second experiment and additional analysis | https://doi.org/10.1038/srep30289 | paper
  - Zhang et al. 2022: A device-independent quantum key distribution system for distant users | https://doi.org/10.1038/s41586-022-04891-y | paper
  - The BIG Bell Test Collaboration 2018: Challenging local realism with human choices | https://doi.org/10.1038/s41586-018-0085-3 | paper
  - Matsukevich et al. 2008: Bell Inequality Violation with Two Remote Atomic Qubits | https://doi.org/10.1103/PhysRevLett.100.150404 | paper
  - Ansmann et al. 2009: Violation of Bell's inequality in Josephson phase qubits | https://doi.org/10.1038/nature08363 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- @experiment
- name: rosenfeld2017_chsh
  display_name: "Event-ready loophole-free Bell test, entangled atoms 398 m (Rosenfeld 2017)"
  lean_def: rosenfeld2017_chsh
  value: 2.221
  uncertainty: 0.033
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Rosenfeld et al., Phys. Rev. Lett. 119, 010402 (2017)"
  doi: "10.1103/PhysRevLett.119.010402"
  year: 2017
  lab: "LMU Munich (Weinfurter group)"
  witness_level: intended
- name: weihs1998_chsh
  display_name: "CHSH under strict Einstein locality, 400 m, fast random switching (Weihs 1998)"
  lean_def: weihs1998_chsh
  value: 2.73
  uncertainty: 0.02
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Weihs, Jennewein, Simon, Weinfurter & Zeilinger, Phys. Rev. Lett. 81, 5039 (1998)"
  doi: "10.1103/PhysRevLett.81.5039"
  year: 1998
  lab: "Innsbruck (Zeilinger group)"
  witness_level: intended
- name: nadlinger2022_chsh
  display_name: "Device-independent QKD link characterisation, two trapped-ion nodes (Nadlinger 2022)"
  lean_def: nadlinger2022_chsh
  value: 2.677
  uncertainty: 0.006
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Nadlinger et al., Nature 607, 682-686 (2022)"
  doi: "10.1038/s41586-022-04941-5"
  year: 2022
  lab: "Oxford (Lucas/Ballance groups)"
  witness_level: intended
- name: hensen2016_chsh
  display_name: "Loophole-free CHSH, NV spins, second run (Hensen 2016)"
  lean_def: hensen2016_chsh
  value: 2.35
  uncertainty: 0.18
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Hensen et al., Sci. Rep. 6, 30289 (2016)"
  doi: "10.1038/srep30289"
  year: 2016
  lab: "TU Delft"
  witness_level: intended
- name: zhang2022_chsh
  display_name: "DIQKD CHSH, heralded Rb-atom entanglement over 400 m (Zhang 2022)"
  lean_def: zhang2022_chsh
  value: 2.578
  uncertainty: 0.075
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Zhang et al., Nature 607, 687-691 (2022)"
  doi: "10.1038/s41586-022-04891-y"
  year: 2022
  lab: "LMU Munich / NUS"
  witness_level: intended
- name: bbt2018_eth_chsh
  display_name: "BIG Bell Test, human-chosen settings, superconducting qubits at ETH (BBT 2018, experiment 7)"
  lean_def: bbt2018_eth_chsh
  value: 2.3066
  uncertainty: 0.0012
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "The BIG Bell Test Collaboration, Nature 557, 212-216 (2018)"
  doi: "10.1038/s41586-018-0085-3"
  year: 2018
  lab: "ETH Zurich (within The BIG Bell Test Collaboration)"
  witness_level: intended
- name: matsukevich2008_chsh
  display_name: "CHSH between two remote Yb ions, detection loophole closed (Matsukevich 2008)"
  lean_def: matsukevich2008_chsh
  value: 2.22
  uncertainty: 0.07
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Matsukevich et al., Phys. Rev. Lett. 100, 150404 (2008)"
  doi: "10.1103/PhysRevLett.100.150404"
  year: 2008
  lab: "University of Maryland / JQI (Monroe group)"
  witness_level: intended
- name: ansmann2009_chsh
  display_name: "CHSH with Josephson phase qubits, detection loophole closed (Ansmann 2009)"
  lean_def: ansmann2009_chsh
  value: 2.0732
  uncertainty: 0.0003
  unit: "dimensionless (CHSH S)"
  theory_bound: "(2, 2.8284271]"
  theory_bound_name: "LHV ceiling 2 < S ≤ 2√2 Tsirelson ceiling — lower edge chsh_inequality, upper edge chsh_pauli_norm (specialising chsh_tsirelson_ceiling); chshCorpus_window_matches_derived"
  pass: true
  reference: "Ansmann et al., Nature 461, 504-506 (2009)"
  doi: "10.1038/nature08363"
  year: 2009
  lab: "UC Santa Barbara (Martinis group)"
  witness_level: intended
-/

/- NARRATIVE
Eight published CHSH S-values spanning 1998 to 2022 and six physical platforms are
recorded here as Measurement records with their exact published one-sigma
uncertainties, and each is proved — as a whole one-sigma band — to lie inside the
half-open window (2, 2√2]. Both edges of that window are theorems of this library
rather than typed literals. The lower edge is chsh_inequality from BellTheorem.lean,
which bounds the CHSH combination of every LocalHiddenVariableModel by 2; the upper
edge is chsh_pauli_norm from PauliCHSH.lean, the exact operator norm 2√2 of the
concrete two-qubit CHSH operator, itself the specialisation of the C*-algebra
ceiling chsh_tsirelson_ceiling to the four Pauli observables. The single
matches_derived theorem binds both edges to those two names and places the whole
corpus inside (2, ‖chshOp‖]. Each datum also refutes the LHV band [0, 2], and a
corpus-level theorem puts every LHV model's S strictly below every datum's floor.
The file proves only the arithmetic of the window; the loophole closures that
make each experiment a test of local realism (detection, locality, freedom of
choice) are assumptions recorded in the docstrings, outside the Lean statements.
Nothing in the data refutes the quantum ceiling: no band reaches 2√2, so the
Tsirelson side is confirmed by containment, never by a proved negation.
-/

/- PLAIN
Picture a corridor with two walls. The low wall stands at height 2 — the most that any "secret-notes" story of the world (a local-hidden-variable model, where each particle carries a private list of answers) can ever score on a Bell test. The high wall stands at about 2.83, the ceiling quantum mechanics itself cannot pass. Eight laboratories, across twenty-four years and six kinds of hardware (photons, diamond spins, trapped ions, single atoms, superconducting chips, Josephson junctions), each reported a reading with an error bar. This file redoes the arithmetic in exact fractions and certifies that every error bar sits entirely between the walls — strictly above the low wall, never over the high one. Both walls are built in this library rather than painted on — the low one from a theorem about every secret-notes story, the high one from the exact size of a small matrix.
confidence: 78
breaks: The corridor loses that the low wall is a theorem quantified over all probability-space models and the high wall an operator norm (the squaring trick 2√2 = √8 is what lets rational arithmetic compare against an irrational edge); it also hides that only the number is checked — the loophole closures that make each reading a test of local realism are assumptions outside the Lean statements.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="15" y1="8" x2="15" y2="72" stroke="var(--amber)" stroke-width="2"/>
  <line x1="71" y1="8" x2="71" y2="72" stroke="var(--text2)" stroke-width="2"/>
  <line x1="27.6" y1="14" x2="32.1" y2="14" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="63.1" y1="21" x2="65.8" y2="21" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="60.8" cy="28" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="26.4" y1="35" x2="50.8" y2="35" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="49.0" y1="42" x2="59.2" y2="42" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="35.6" cy="49" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="25.0" y1="56" x2="34.5" y2="56" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="19.8" cy="63" r="1.8" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Rosenfeld et al., "Event-Ready Bell Test Using Entangled Atoms Simultaneously Closing Detection and Locality Loopholes", Phys. Rev. Lett. 119, 010402 (2017)
  url: https://doi.org/10.1103/PhysRevLett.119.010402
  doi: 10.1103/PhysRevLett.119.010402
  "Abstract: S = 2.221 ± 0.033, P < 2.57e-9; two Rb atoms entangled over 398 m, event-ready, detection and locality loopholes closed"

PAPER: Weihs, Jennewein, Simon, Weinfurter & Zeilinger, "Violation of Bell's inequality under strict Einstein locality conditions", Phys. Rev. Lett. 81, 5039 (1998)
  url: https://doi.org/10.1103/PhysRevLett.81.5039
  doi: 10.1103/PhysRevLett.81.5039
  "S = 2.73 ± 0.02 for 14,700 coincidences in 10 s (30 standard deviations), 400 m separation, fast random switching; fair sampling assumed"

PAPER: Nadlinger et al., "Experimental quantum key distribution certified by Bell's theorem", Nature 607, 682-686 (2022)
  url: https://doi.org/10.1038/s41586-022-04941-5
  doi: 10.1038/s41586-022-04941-5
  "S = 2.677(6) in the link characterisation between two trapped-ion nodes; 95,884 secret-key bits from 1.5 million rounds"

PAPER: Hensen et al., "Loophole-free Bell test using electron spins in diamond: second experiment and additional analysis", Sci. Rep. 6, 30289 (2016)
  url: https://doi.org/10.1038/srep30289
  doi: 10.1038/srep30289
  "Second run S = 2.35 ± 0.18; combined with the 2015 run S = 2.38 ± 0.14 (the combined value is a derived statistic and is not recorded here)"

PAPER: Zhang et al., "A device-independent quantum key distribution system for distant users", Nature 607, 687-691 (2022)
  url: https://doi.org/10.1038/s41586-022-04891-y
  doi: 10.1038/s41586-022-04891-y
  "S = 2.578(75) with heralded Rb-atom entanglement, laboratories 400 m apart over 700 m of fibre"

PAPER: The BIG Bell Test Collaboration, "Challenging local realism with human choices", Nature 557, 212-216 (2018)
  url: https://doi.org/10.1038/s41586-018-0085-3
  doi: 10.1038/s41586-018-0085-3
  "Table 1, ETH superconducting-qubit entry: S = 2.3066 ± 0.0012 with settings chosen by ~100,000 human participants (97,347,490 bits); not space-like separated"

PAPER: Matsukevich, Maunz, Moehring, Olmschenk & Monroe, "Bell Inequality Violation with Two Remote Atomic Qubits", Phys. Rev. Lett. 100, 150404 (2008)
  url: https://doi.org/10.1103/PhysRevLett.100.150404
  doi: 10.1103/PhysRevLett.100.150404
  "S = 2.22 ± 0.07 from 2,276 coincidence events (> 3σ) between two remote Yb ions; detection loophole closed, locality open"

PAPER: Ansmann et al., "Violation of Bell's inequality in Josephson phase qubits", Nature 461, 504-506 (2009)
  url: https://doi.org/10.1038/nature08363
  doi: 10.1038/nature08363
  "Abstract: S = 2.0732 ± 0.0003, exceeding |S| = 2 by 244 standard deviations; first solid-state CHSH, detection loophole closed, locality open"

PAPER: Clauser, Horne, Shimony & Holt, "Proposed Experiment to Test Local Hidden-Variable Theories", Phys. Rev. Lett. 23, 880 (1969)
  url: https://doi.org/10.1103/PhysRevLett.23.880
  doi: 10.1103/PhysRevLett.23.880
  "The CHSH inequality |S| ≤ 2 for every local hidden-variable model — the lower edge of the window"

PAPER: Tsirelson, "Quantum generalizations of Bell's inequality", Lett. Math. Phys. 4, 93-100 (1980)
  url: https://doi.org/10.1007/BF00417500
  doi: 10.1007/BF00417500
  "The quantum ceiling S ≤ 2√2 — the upper edge of the window"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.Quantum.BellTheorem
import PhysProof.Physics.Quantum.PauliCHSH
import PhysProof.Validation.ParticlePhysics.BellTest
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## The derived window `(2, 2√2]`

Every instance in this file uses the half-open window `Set.Ioc 2 (2 * Real.sqrt 2)`.
Its lower edge is the CHSH bound of `chsh_inequality` (BellTheorem.lean) and is
*excluded*: a datum whose 1σ floor touched `2` would not refute local realism. Its
upper edge is the exact Tsirelson ceiling `‖chshOp‖ = 2√2` of `chsh_pauli_norm`
(PauliCHSH.lean) and is *included*: the ceiling is attained by the Bell state, so a
band reaching it would still be quantum-consistent. The lemma below is the one
containment used eight times; the irrational edge is handled through the squaring
identity `2√2 = √8` (`tsirelson_bound.1`) exactly as `consistent_qm_of_sq_le` does
in BellTest.lean. -/

/-- A CHSH datum whose 1σ floor strictly exceeds `2` and whose 1σ ceiling squares
    to at most `8` lies, as a whole band, in the window `(2, 2√2]`.
    `Icc ⊆ Ioc` reduces to the two edge inequalities
    (`Set.Icc_subset_Ioc_iff`); the upper one is lifted from the rational
    `(v + u)² ≤ 8` through `Real.le_sqrt_of_sq_le`. -/
theorem chshCorpus_in_window (m : Measurement)
    (hlo : 2 < (m.value : ℝ) - m.uncertainty)
    (hhi : ((m.value : ℝ) + m.uncertainty) ^ 2 ≤ 8) :
    m.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2)) := by
  unfold Measurement.consistentWith Measurement.interval
  refine (Set.Icc_subset_Ioc_iff m.interval_nonempty).mpr ⟨hlo, ?_⟩
  rw [tsirelson_bound.1]
  exact Real.le_sqrt_of_sq_le hhi

#check chshCorpus_in_window

-- The window excludes its lower edge and includes its upper edge (the Tsirelson
-- point is attained by the Bell state, so a band reaching it is still quantum).
example : (2 : ℝ) ∉ Set.Ioc (2 : ℝ) (2 * Real.sqrt 2) := fun h => lt_irrefl _ h.1
example : 2 * Real.sqrt 2 ∈ Set.Ioc (2 : ℝ) (2 * Real.sqrt 2) :=
  ⟨tsirelson_bound.2, le_rfl⟩

/-! ## Experimental data — eight CHSH S-values, transcribed exactly

Values and uncertainties are the published one-sigma figures, as rationals.
The loophole status of each experiment is recorded in its docstring; it is an
assumption about the experiment, not a hypothesis of any theorem here. -/

/-- Rosenfeld et al. (Phys. Rev. Lett. 119, 010402, 2017) — event-ready Bell test
    with two single Rb atoms entangled over 398 m, closing the detection and
    locality loopholes simultaneously. Abstract: S = 2.221 ± 0.033, P < 2.57 × 10⁻⁹
    (arXiv:1611.04604). First atom–atom loophole-free CHSH.
    Loophole status (ledger caveat): the repo's LHV theorem quantifies over
    real-valued outcome functions on a probability space; the experiment's
    event-ready, detection and locality loophole closures are assumptions
    outside the Lean statement. -/
def rosenfeld2017_chsh : Measurement where
  experimentName := "Rosenfeld 2017 CHSH (event-ready, entangled atoms, 398 m)"
  source := "Rosenfeld et al., Phys. Rev. Lett. 119, 010402 (2017)"
  doi := "10.1103/PhysRevLett.119.010402"
  year := 2017
  value := 2221 / 1000       -- S = 2.221
  uncertainty := 33 / 1000   -- ± 0.033
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Weihs, Jennewein, Simon, Weinfurter & Zeilinger (Phys. Rev. Lett. 81, 5039,
    1998) — CHSH under strict Einstein locality, 400 m separation, fast random
    switching of the analyser settings: S = 2.73 ± 0.02 for 14,700 coincidences
    in 10 s (30 standard deviations; arXiv:quant-ph/9810080). Historically the
    first locality-loophole-closing CHSH.
    Loophole status (ledger caveat): not detection-loophole-free — fair sampling
    assumed. The DOI string was resolved through the arXiv abstract page carrying
    the PRL citation, not separately through Crossref, in the ledger pass. -/
def weihs1998_chsh : Measurement where
  experimentName := "Weihs 1998 CHSH (strict Einstein locality, 400 m)"
  source := "Weihs, Jennewein, Simon, Weinfurter & Zeilinger, Phys. Rev. Lett. 81, 5039 (1998)"
  doi := "10.1103/PhysRevLett.81.5039"
  year := 1998
  value := 273 / 100        -- S = 2.73
  uncertainty := 2 / 100    -- ± 0.02
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Nadlinger et al. (Nature 607, 682–686, 2022) — device-independent QKD between
    two trapped-ion nodes (Oxford); the link characterisation reports
    S = 2.677(6), i.e. 2.677 ± 0.006, and 95,884 secret-key bits from 1.5 million
    rounds (arXiv:2109.14600). Highest-precision ion–ion CHSH in the ledger.
    Scope (ledger caveat): the DIQKD security proof uses S as an input; the
    repo's CHSH theorems cover only the LHV/Tsirelson window, not the key-rate
    bound. -/
def nadlinger2022_chsh : Measurement where
  experimentName := "Nadlinger 2022 CHSH (DIQKD link, two trapped-ion nodes)"
  source := "Nadlinger et al., Nature 607, 682-686 (2022)"
  doi := "10.1038/s41586-022-04941-5"
  year := 2022
  value := 2677 / 1000      -- S = 2.677
  uncertainty := 6 / 1000   -- ± 0.006
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Hensen et al. (Sci. Rep. 6, 30289, 2016) — second loophole-free run of the
    Delft NV-spin experiment: S = 2.35 ± 0.18 (arXiv:1603.05705), an independent
    replication of the 2015 node (`hensen2015`, BellTest.lean).
    Data note (ledger caveat): the paper's combined value 2.38 ± 0.14 is a derived
    statistic over both runs; the second-run value is recorded as the independent
    datum. Loophole status: same loophole-free event-ready configuration as 2015
    (detection, locality and freedom-of-choice closed). -/
def hensen2016_chsh : Measurement where
  experimentName := "Hensen 2016 CHSH (loophole-free, NV spins, second run)"
  source := "Hensen et al., Sci. Rep. 6, 30289 (2016)"
  doi := "10.1038/srep30289"
  year := 2016
  value := 235 / 100        -- S = 2.35
  uncertainty := 18 / 100   -- ± 0.18
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Zhang et al. (Nature 607, 687–691, 2022) — device-independent QKD with
    heralded entanglement between two Rb atoms in laboratories 400 m apart over
    700 m of fibre (LMU Munich / NUS): S = 2.578(75), i.e. 2.578 ± 0.075
    (arXiv:2110.00575).
    Citation note (ledger caveat): the arXiv title ("Experimental
    device-independent quantum key distribution between distant users") differs
    from the published Nature title; the DOI recorded here is the Nature record. -/
def zhang2022_chsh : Measurement where
  experimentName := "Zhang 2022 CHSH (DIQKD, heralded Rb-atom entanglement, 400 m)"
  source := "Zhang et al., Nature 607, 687-691 (2022)"
  doi := "10.1038/s41586-022-04891-y"
  year := 2022
  value := 2578 / 1000      -- S = 2.578
  uncertainty := 75 / 1000  -- ± 0.075
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The BIG Bell Test Collaboration (Nature 557, 212–216, 2018), Table 1,
    experiment 7 — superconducting qubits at ETH Zurich with measurement settings
    chosen by ~100,000 human participants (97,347,490 bits): S = 2.3066 ± 0.0012
    (arXiv:1805.04431). Smallest relative uncertainty (0.05 %) of any CHSH datum
    in the ledger.
    Loophole status (ledger caveat): the ETH entry is not loophole-free — no
    space-like separation — so this node tests the window, not the loophole
    closure. The LMU single-atom (2.427 ± 0.0223) and ICFO photon (2.25 ± 0.08)
    rows of the same table are sibling data and are not recorded here. -/
def bbt2018_eth_chsh : Measurement where
  experimentName := "BIG Bell Test 2018 CHSH (human-chosen settings, superconducting qubits, ETH)"
  source := "The BIG Bell Test Collaboration, Nature 557, 212-216 (2018)"
  doi := "10.1038/s41586-018-0085-3"
  year := 2018
  value := 23066 / 10000     -- S = 2.3066
  uncertainty := 12 / 10000  -- ± 0.0012
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Matsukevich, Maunz, Moehring, Olmschenk & Monroe (Phys. Rev. Lett. 100,
    150404, 2008) — CHSH between two remote Yb⁺ ions in separate vacuum chambers:
    S = 2.22 ± 0.07 from 2,276 coincidence events, more than 3σ above 2
    (arXiv:0801.2184). First remote-ion CHSH.
    Loophole status (ledger caveat): detection loophole closed, locality not. -/
def matsukevich2008_chsh : Measurement where
  experimentName := "Matsukevich 2008 CHSH (two remote Yb ions, detection loophole closed)"
  source := "Matsukevich et al., Phys. Rev. Lett. 100, 150404 (2008)"
  doi := "10.1103/PhysRevLett.100.150404"
  year := 2008
  value := 222 / 100        -- S = 2.22
  uncertainty := 7 / 100    -- ± 0.07
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Ansmann et al. (Nature 461, 504–506, 2009) — CHSH with two Josephson phase
    qubits (UC Santa Barbara). Abstract: "We measure a Bell signal S of
    2.0732 ± 0.0003, exceeding the maximum value |S| = 2 for a classical system
    by 244 standard deviations." First solid-state CHSH; Storz 2023
    (`storz_chsh`, CHSHLoopholeFreeTest.lean) is its loophole-free successor.
    Loophole status (ledger caveat): detection loophole closed, locality loophole
    open. -/
def ansmann2009_chsh : Measurement where
  experimentName := "Ansmann 2009 CHSH (Josephson phase qubits, detection loophole closed)"
  source := "Ansmann et al., Nature 461, 504-506 (2009)"
  doi := "10.1038/nature08363"
  year := 2009
  value := 20732 / 10000     -- S = 2.0732
  uncertainty := 3 / 10000   -- ± 0.0003
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

#check rosenfeld2017_chsh
#check weihs1998_chsh
#check nadlinger2022_chsh
#check hensen2016_chsh
#check zhang2022_chsh
#check bbt2018_eth_chsh
#check matsukevich2008_chsh
#check ansmann2009_chsh

-- Concrete instance (Core Principle 6): the tightest 1σ floor in the corpus,
-- Ansmann 2009, sits 0.0729 above the LHV edge.
example : (ansmann2009_chsh.value : ℝ) - ansmann2009_chsh.uncertainty = 20729 / 10000 := by
  norm_num [ansmann2009_chsh]

/-! ## TestablePrediction instances on the derived window -/

/-- Phantom type for the Rosenfeld 2017 event-ready atom–atom Bell test. -/
inductive Rosenfeld2017CHSHTest : Type
/-- Phantom type for the Weihs 1998 strict-Einstein-locality CHSH test. -/
inductive Weihs1998CHSHTest : Type
/-- Phantom type for the Nadlinger 2022 trapped-ion DIQKD link characterisation. -/
inductive Nadlinger2022CHSHTest : Type
/-- Phantom type for the Hensen 2016 second loophole-free NV-spin run. -/
inductive Hensen2016CHSHTest : Type
/-- Phantom type for the Zhang 2022 Rb-atom DIQKD CHSH test. -/
inductive Zhang2022CHSHTest : Type
/-- Phantom type for the BIG Bell Test 2018 ETH superconducting-qubit entry. -/
inductive BBT2018ETHCHSHTest : Type
/-- Phantom type for the Matsukevich 2008 remote-Yb-ion CHSH test. -/
inductive Matsukevich2008CHSHTest : Type
/-- Phantom type for the Ansmann 2009 Josephson-phase-qubit CHSH test. -/
inductive Ansmann2009CHSHTest : Type

/-- Rosenfeld 2017: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Rosenfeld2017CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := rosenfeld2017_chsh

/-- Weihs 1998: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Weihs1998CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := weihs1998_chsh

/-- Nadlinger 2022: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Nadlinger2022CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := nadlinger2022_chsh

/-- Hensen 2016: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Hensen2016CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := hensen2016_chsh

/-- Zhang 2022: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Zhang2022CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := zhang2022_chsh

/-- BIG Bell Test 2018 (ETH): S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction BBT2018ETHCHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := bbt2018_eth_chsh

/-- Matsukevich 2008: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Matsukevich2008CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := matsukevich2008_chsh

/-- Ansmann 2009: S belongs to the derived window (2, 2√2]. -/
noncomputable instance : TestablePrediction Ansmann2009CHSHTest where
  theoreticalBound := Set.Ioc 2 (2 * Real.sqrt 2)
  measurement := ansmann2009_chsh

/-! ## Consistency proofs: each 1σ band lies in (2, 2√2]

Floors and ceilings (exact): Rosenfeld [2.188, 2.254], Weihs [2.71, 2.75],
Nadlinger [2.671, 2.683], Hensen 2016 [2.17, 2.53], Zhang [2.503, 2.653],
BBT ETH [2.3054, 2.3078], Matsukevich [2.15, 2.29], Ansmann [2.0729, 2.0735].
The largest ceiling squared is 2.75² = 7.5625 ≤ 8. -/

/-- Rosenfeld 2017: [2.188, 2.254] ⊆ (2, 2√2]. -/
theorem rosenfeld2017CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Rosenfeld2017CHSHTest) := by
  change rosenfeld2017_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window rosenfeld2017_chsh
    (by norm_num [rosenfeld2017_chsh]) (by norm_num [rosenfeld2017_chsh])

/-- Weihs 1998: [2.71, 2.75] ⊆ (2, 2√2] — the band closest to the Tsirelson
    ceiling in this corpus (2.75² = 7.5625 ≤ 8). -/
theorem weihs1998CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Weihs1998CHSHTest) := by
  change weihs1998_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window weihs1998_chsh
    (by norm_num [weihs1998_chsh]) (by norm_num [weihs1998_chsh])

/-- Nadlinger 2022: [2.671, 2.683] ⊆ (2, 2√2]. -/
theorem nadlinger2022CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Nadlinger2022CHSHTest) := by
  change nadlinger2022_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window nadlinger2022_chsh
    (by norm_num [nadlinger2022_chsh]) (by norm_num [nadlinger2022_chsh])

/-- Hensen 2016: [2.17, 2.53] ⊆ (2, 2√2]. -/
theorem hensen2016CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Hensen2016CHSHTest) := by
  change hensen2016_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window hensen2016_chsh
    (by norm_num [hensen2016_chsh]) (by norm_num [hensen2016_chsh])

/-- Zhang 2022: [2.503, 2.653] ⊆ (2, 2√2]. -/
theorem zhang2022CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Zhang2022CHSHTest) := by
  change zhang2022_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window zhang2022_chsh
    (by norm_num [zhang2022_chsh]) (by norm_num [zhang2022_chsh])

/-- BIG Bell Test 2018 (ETH): [2.3054, 2.3078] ⊆ (2, 2√2]. -/
theorem bbt2018ETHCHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := BBT2018ETHCHSHTest) := by
  change bbt2018_eth_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window bbt2018_eth_chsh
    (by norm_num [bbt2018_eth_chsh]) (by norm_num [bbt2018_eth_chsh])

/-- Matsukevich 2008: [2.15, 2.29] ⊆ (2, 2√2]. -/
theorem matsukevich2008CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Matsukevich2008CHSHTest) := by
  change matsukevich2008_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window matsukevich2008_chsh
    (by norm_num [matsukevich2008_chsh]) (by norm_num [matsukevich2008_chsh])

/-- Ansmann 2009: [2.0729, 2.0735] ⊆ (2, 2√2] — the band closest to the LHV
    edge in this corpus, 0.0729 above it at 1σ. -/
theorem ansmann2009CHSHTest_consistent :
    TestablePrediction.isConsistent (alpha := Ansmann2009CHSHTest) := by
  change ansmann2009_chsh.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2))
  exact chshCorpus_in_window ansmann2009_chsh
    (by norm_num [ansmann2009_chsh]) (by norm_num [ansmann2009_chsh])

#check rosenfeld2017CHSHTest_consistent
#check weihs1998CHSHTest_consistent
#check nadlinger2022CHSHTest_consistent
#check hensen2016CHSHTest_consistent
#check zhang2022CHSHTest_consistent
#check bbt2018ETHCHSHTest_consistent
#check matsukevich2008CHSHTest_consistent
#check ansmann2009CHSHTest_consistent

/-! ## Refutations: the LHV band [0, 2] is incompatible with each datum

Each is `violates_lhv_of_lower_gt_two` (BellTest.lean) on the rational floor;
the refuted band is the literal `Set.Icc 0 2`. The model-level statement that
every `LocalHiddenVariableModel` sits below every floor is `chshCorpus_lhv_separation`. -/

/-- Rosenfeld 2017 refutes the LHV band: floor 2.188 > 2. -/
theorem rosenfeld2017_violates_lhv : ¬ rosenfeld2017_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two rosenfeld2017_chsh (by norm_num [rosenfeld2017_chsh])

/-- Weihs 1998 refutes the LHV band: floor 2.71 > 2. -/
theorem weihs1998_violates_lhv : ¬ weihs1998_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two weihs1998_chsh (by norm_num [weihs1998_chsh])

/-- Nadlinger 2022 refutes the LHV band: floor 2.671 > 2. -/
theorem nadlinger2022_violates_lhv : ¬ nadlinger2022_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two nadlinger2022_chsh (by norm_num [nadlinger2022_chsh])

/-- Hensen 2016 refutes the LHV band: floor 2.17 > 2. -/
theorem hensen2016_violates_lhv : ¬ hensen2016_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two hensen2016_chsh (by norm_num [hensen2016_chsh])

/-- Zhang 2022 refutes the LHV band: floor 2.503 > 2. -/
theorem zhang2022_violates_lhv : ¬ zhang2022_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two zhang2022_chsh (by norm_num [zhang2022_chsh])

/-- BIG Bell Test 2018 (ETH) refutes the LHV band: floor 2.3054 > 2. -/
theorem bbt2018_eth_violates_lhv : ¬ bbt2018_eth_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two bbt2018_eth_chsh (by norm_num [bbt2018_eth_chsh])

/-- Matsukevich 2008 refutes the LHV band: floor 2.15 > 2. -/
theorem matsukevich2008_violates_lhv : ¬ matsukevich2008_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two matsukevich2008_chsh (by norm_num [matsukevich2008_chsh])

/-- Ansmann 2009 refutes the LHV band: floor 2.0729 > 2 (244σ in the paper's
    own units; the margin here is the 1σ floor only). -/
theorem ansmann2009_violates_lhv : ¬ ansmann2009_chsh.consistentWith (Set.Icc 0 2) :=
  violates_lhv_of_lower_gt_two ansmann2009_chsh (by norm_num [ansmann2009_chsh])

#check rosenfeld2017_violates_lhv
#check weihs1998_violates_lhv
#check nadlinger2022_violates_lhv
#check hensen2016_violates_lhv
#check zhang2022_violates_lhv
#check bbt2018_eth_violates_lhv
#check matsukevich2008_violates_lhv
#check ansmann2009_violates_lhv

/-! ## The corpus as one object -/

/-- The eight data points of this file as a list, so corpus-level statements can
    quantify over them. Order follows the ledger. -/
def chshCorpus : List Measurement :=
  [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
   zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

/-- The corpus has exactly eight entries (kernel-checked count). -/
theorem chshCorpus_length : chshCorpus.length = 8 := rfl

#check chshCorpus
#check chshCorpus_length

/-- **Every datum's 1σ floor exceeds 2.** Closed by `norm_num` on the eight
    rational floors; this is the arithmetic the eight `_violates_lhv` theorems
    rest on, stated once over the list. -/
theorem chshCorpus_all_lower_edges_exceed_two :
    ∀ m ∈ chshCorpus, (2 : ℝ) < (m.value : ℝ) - m.uncertainty := by
  intro m hm
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
      zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

/-- **Every datum's 1σ band lies in the derived window** — the eight consistency
    theorems, stated once over the list. -/
theorem chshCorpus_all_in_window :
    ∀ m ∈ chshCorpus, m.consistentWith (Set.Ioc 2 (2 * Real.sqrt 2)) := by
  intro m hm
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  exacts [rosenfeld2017CHSHTest_consistent, weihs1998CHSHTest_consistent,
    nadlinger2022CHSHTest_consistent, hensen2016CHSHTest_consistent,
    zhang2022CHSHTest_consistent, bbt2018ETHCHSHTest_consistent,
    matsukevich2008CHSHTest_consistent, ansmann2009CHSHTest_consistent]

/-- **Model-level separation.** Every local-hidden-variable model's CHSH
    combination lies strictly below every datum's 1σ floor. Chain:
    `chsh_inequality` (`|S| ≤ 2` for any `LocalHiddenVariableModel`,
    measure-theoretic) → `S ≤ 2` → `2 < floor` (`chshCorpus_all_lower_edges_exceed_two`).
    This is the `*_chsh_long_chain` pattern of CHSHLoopholeFreeTest.lean,
    quantified over the corpus instead of repeated per datum. -/
theorem chshCorpus_lhv_separation :
    ∀ (model : LocalHiddenVariableModel), ∀ m ∈ chshCorpus,
      model.correlation 0 0 + model.correlation 0 1 +
      model.correlation 1 0 - model.correlation 1 1 <
      (m.value : ℝ) - m.uncertainty := by
  intro model m hm
  have hS := (abs_le.mp (chsh_inequality model)).2
  have hlo := chshCorpus_all_lower_edges_exceed_two m hm
  linarith

#check chshCorpus_all_lower_edges_exceed_two
#check chshCorpus_all_in_window
#check chshCorpus_lhv_separation

/-! ## Cross-reference (scaffold part 5): both window edges are derived

The siblings' `chsh_tsirelson_matches_derived` (BellTest.lean) binds the upper
endpoint of the Tsirelson interval to `‖chshOp‖`. The theorem below does the same
for this file's window and adds the lower edge: conjunct 1 is the CHSH bound of
`chsh_inequality` (the `2`), conjunct 2 is `chsh_pauli_norm` (the `2√2`, exact,
specialising `Tsirelson.chsh_tsirelson_ceiling` to the Pauli observables), and
conjunct 3 states the corpus containment with the upper edge written literally as
the operator norm — the window the eight bands sit in is `(2, ‖chshOp‖]`. -/

open scoped Matrix.Norms.L2Operator in
/-- **Cross-reference: the window `(2, 2√2]` is derived, not asserted.**
    (1) every `LocalHiddenVariableModel` has `S ≤ 2` — `chsh_inequality`;
    (2) `‖chshOp‖ = 2√2` — `chsh_pauli_norm`, the exact operator norm of the
    Pauli CHSH operator, the specialisation of the C*-algebra ceiling
    `Tsirelson.chsh_tsirelson_ceiling`; (3) all eight bands lie in
    `(2, ‖chshOp‖]`. Replace `2` in (1), `2√2` in (2), or any literal in a
    datum, and a conjunct stops typechecking.
    **Honest scope.** This binds the *edges* to theorems; it does not claim any
    measured S is an eigenvalue or that the saturating Bell state was prepared.
    The loophole closures are assumptions outside every statement here. -/
theorem chshCorpus_window_matches_derived :
    (∀ model : LocalHiddenVariableModel,
        model.correlation 0 0 + model.correlation 0 1 +
        model.correlation 1 0 - model.correlation 1 1 ≤ 2) ∧
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ = 2 * Real.sqrt 2 ∧
    ∀ m ∈ chshCorpus,
      m.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨fun model => (abs_le.mp (chsh_inequality model)).2,
    PhysProof.Quantum.PauliCHSH.chsh_pauli_norm, ?_⟩
  rw [PhysProof.Quantum.PauliCHSH.chsh_pauli_norm]
  exact chshCorpus_all_in_window

#check chshCorpus_window_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived Landau square and operator-norm window for the CHSH corpus.**
    (1) `Matrix.mulVec (chshOp * chshOp) chshMaxVec = (8 : ℂ) • chshMaxVec` — the explicit
    4×4 Landau sum-of-squares eigenvalue equation (`chshSq_mulVec_chshMaxVec`);
    (2) `‖chshOp‖ ^ 2 = 8` — the squared Pauli CHSH operator norm;
    (3) every corpus 1σ upper edge `(m.value : ℝ) + m.uncertainty` has square at
    most `‖chshOp‖ ^ 2 = 8`, and every `m ∈ chshCorpus` is consistent with the
    derived window `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_pauli_sq_window_matches_derived :
    Matrix.mulVec (PhysProof.Quantum.PauliCHSH.chshOp * PhysProof.Quantum.PauliCHSH.chshOp)
      PhysProof.Quantum.PauliCHSH.chshMaxVec =
      (8 : ℂ) • PhysProof.Quantum.PauliCHSH.chshMaxVec ∧
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 ∧
    (∀ m ∈ chshCorpus,
      ((m.value : ℝ) + m.uncertainty) ^ 2 ≤ ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 ∧
      m.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖)) := by
  have hnorm_sq : ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 := by
    rw [PhysProof.Quantum.PauliCHSH.chsh_pauli_norm]
    have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    nlinarith [h2]
  refine ⟨PhysProof.Quantum.PauliCHSH.chshSq_mulVec_chshMaxVec, hnorm_sq, ?_⟩
  intro m hm
  refine ⟨?_, chshCorpus_window_matches_derived.2.2 m hm⟩
  rw [hnorm_sq]
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
      zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

#check chsh_corpus_pauli_sq_window_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived LHV-to-corpus separation and endpoint lock.**
    Connects the universal `LocalHiddenVariableModel` bound `|S_LHV| ≤ 2`
    (`chsh_inequality`) and the derived Pauli operator norm `‖chshOp‖ = 2√2` to
    the tightest-above-LHV corpus datum (`ansmann2009_chsh`, 1σ floor `20729/10000`)
    and highest-violation datum (`weihs1998_chsh`, 1σ ceiling `278/100`), certifying
    a strict positive gap of at least `729/10000` above every LHV correlation across
    the entire 8-experiment corpus while remaining inside `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_lhv_gap_matches_derived :
    (∀ model : LocalHiddenVariableModel,
      |model.correlation 0 0 + model.correlation 0 1 +
        model.correlation 1 0 - model.correlation 1 1| ≤ 2) ∧
    (ansmann2009_chsh.value : ℝ) - ansmann2009_chsh.uncertainty = 20729 / 10000 ∧
    (∀ (model : LocalHiddenVariableModel), ∀ m ∈ chshCorpus,
      model.correlation 0 0 + model.correlation 0 1 +
        model.correlation 1 0 - model.correlation 1 1 + 729 / 10000 ≤
        (m.value : ℝ) - m.uncertainty) ∧
    weihs1998_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) ∧
    ansmann2009_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨chsh_inequality, by norm_num [ansmann2009_chsh], ?_,
    chshCorpus_window_matches_derived.2.2 weihs1998_chsh (by simp [chshCorpus]),
    chshCorpus_window_matches_derived.2.2 ansmann2009_chsh (by simp [chshCorpus])⟩
  intro model m hm
  have hlhv : model.correlation 0 0 + model.correlation 0 1 +
      model.correlation 1 0 - model.correlation 1 1 ≤ 2 :=
    (abs_le.mp (chsh_inequality model)).2
  have hsep : (20729 / 10000 : ℝ) ≤ (m.value : ℝ) - m.uncertainty := by
    simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
        zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]
  linarith

#check chsh_corpus_lhv_gap_matches_derived

open scoped Matrix.Norms.L2Operator in
example : ((weihs1998_chsh.value : ℝ) + weihs1998_chsh.uncertainty) ^ 2 ≤
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 :=
  (chsh_corpus_pauli_sq_window_matches_derived.2.2 weihs1998_chsh (by simp [chshCorpus])).1

open scoped Kronecker Matrix Matrix.Norms.L2Operator in
/-- **Derived Pauli commutator obstruction and Weihs ceiling margin.**
    (1) `(A0 * A1 - A1 * A0) * (B0 * B1 - B1 * B0) = (-4 : ℂ) • (σY ⊗ₖ σY)` — the concrete
    su(2) commutator obstruction (`chsh_obstruction`);
    (2) `(σY ⊗ₖ σY) *ᵥ chshMaxVec = chshMaxVec` — the off-diagonal Bell state is a `+1`
    eigenvector of the obstruction factor (`σYσY_mulVec_chshMaxVec`);
    (3) the highest-S datum in the corpus (`weihs1998_chsh`, 1σ ceiling `11/4`) has squared
    1σ ceiling `121/16`, strictly below `‖chshOp‖ ^ 2 = 8` by `7/16`, while every
    `m ∈ chshCorpus` is consistent with `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_commutator_obstruction_matches_derived :
    (PhysProof.Quantum.PauliCHSH.A0 * PhysProof.Quantum.PauliCHSH.A1 -
      PhysProof.Quantum.PauliCHSH.A1 * PhysProof.Quantum.PauliCHSH.A0) *
    (PhysProof.Quantum.PauliCHSH.B0 * PhysProof.Quantum.PauliCHSH.B1 -
      PhysProof.Quantum.PauliCHSH.B1 * PhysProof.Quantum.PauliCHSH.B0) =
      (-4 : ℂ) • (PhysProof.Quantum.Pauli.σY ⊗ₖ PhysProof.Quantum.Pauli.σY) ∧
    (PhysProof.Quantum.Pauli.σY ⊗ₖ PhysProof.Quantum.Pauli.σY) *ᵥ
      PhysProof.Quantum.PauliCHSH.chshMaxVec =
      PhysProof.Quantum.PauliCHSH.chshMaxVec ∧
    ((weihs1998_chsh.value : ℝ) + weihs1998_chsh.uncertainty) ^ 2 = 121 / 16 ∧
    ((weihs1998_chsh.value : ℝ) + weihs1998_chsh.uncertainty) ^ 2 + 7 / 16 =
      ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 ∧
    ∀ m ∈ chshCorpus,
      m.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨PhysProof.Quantum.PauliCHSH.chsh_obstruction,
    PhysProof.Quantum.PauliCHSH.σYσY_mulVec_chshMaxVec,
    by norm_num [weihs1998_chsh], ?_, chshCorpus_window_matches_derived.2.2⟩
  rw [chsh_corpus_pauli_sq_window_matches_derived.2.1]
  norm_num [weihs1998_chsh]

#check chsh_corpus_commutator_obstruction_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived Tsirelson ceiling/saturation sandwich and 2022 DIQKD node margins.**
    Connects the C*-algebra Tsirelson upper bound `‖chshOp‖ ≤ 2√2` (`chsh_pauli_ceiling`)
    and Bell-state lower saturation `2√2 ≤ ‖chshOp‖` (`chsh_pauli_saturation`) to the two
    2022 device-independent QKD CHSH benchmarks (`nadlinger2022_chsh` and `zhang2022_chsh`),
    certifying exact 1σ excesses of `671/1000` and `503/1000` above the universal LHV bound `2`
    and full containment inside `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_diqkd_nodes_matches_derived :
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ≤ 2 * Real.sqrt 2 ∧
    2 * Real.sqrt 2 ≤ ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ∧
    (nadlinger2022_chsh.value : ℝ) - nadlinger2022_chsh.uncertainty - 2 = 671 / 1000 ∧
    (zhang2022_chsh.value : ℝ) - zhang2022_chsh.uncertainty - 2 = 503 / 1000 ∧
    nadlinger2022_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) ∧
    zhang2022_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨PhysProof.Quantum.PauliCHSH.chsh_pauli_ceiling,
    PhysProof.Quantum.PauliCHSH.chsh_pauli_saturation,
    by norm_num [nadlinger2022_chsh],
    by norm_num [zhang2022_chsh],
    chshCorpus_window_matches_derived.2.2 nadlinger2022_chsh (by simp [chshCorpus]),
    chshCorpus_window_matches_derived.2.2 zhang2022_chsh (by simp [chshCorpus])⟩

#check chsh_corpus_diqkd_nodes_matches_derived

open scoped Kronecker Matrix Matrix.Norms.L2Operator in
/-- **Derived subsystem su(2) commutators and event-ready matter-qubit margins.**
    Connects the subsystem Pauli commutator factorizations
    `A0 * A1 - A1 * A0 = (2 * Complex.I) • (σY ⊗ₖ 1)` (`A0A1_commutator`),
    `B0 * B1 - B1 * B0 = (2 * Complex.I) • (1 ⊗ₖ σY)` (`B0B1_commutator`), and the
    explicit squared CHSH identity `chshOp * chshOp = 4 + (4 : ℂ) • (σY ⊗ₖ σY)`
    (`pauli_chsh_sq_explicit`) to the two event-ready loophole-free matter-qubit benchmarks
    (`rosenfeld2017_chsh` and `hensen2016_chsh`), certifying exact 1σ excesses of
    `47 / 250` and `17 / 100` above the classical LHV ceiling `2` inside `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_su2_commutators_and_matter_nodes_matches_derived :
    PhysProof.Quantum.PauliCHSH.A0 * PhysProof.Quantum.PauliCHSH.A1 -
      PhysProof.Quantum.PauliCHSH.A1 * PhysProof.Quantum.PauliCHSH.A0 =
      (2 * Complex.I) • (PhysProof.Quantum.Pauli.σY ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) ∧
    PhysProof.Quantum.PauliCHSH.B0 * PhysProof.Quantum.PauliCHSH.B1 -
      PhysProof.Quantum.PauliCHSH.B1 * PhysProof.Quantum.PauliCHSH.B0 =
      (2 * Complex.I) • ((1 : Matrix (Fin 2) (Fin 2) ℂ) ⊗ₖ PhysProof.Quantum.Pauli.σY) ∧
    PhysProof.Quantum.PauliCHSH.chshOp * PhysProof.Quantum.PauliCHSH.chshOp =
      4 + (4 : ℂ) • (PhysProof.Quantum.Pauli.σY ⊗ₖ PhysProof.Quantum.Pauli.σY) ∧
    (rosenfeld2017_chsh.value : ℝ) - rosenfeld2017_chsh.uncertainty - 2 = 47 / 250 ∧
    (hensen2016_chsh.value : ℝ) - hensen2016_chsh.uncertainty - 2 = 17 / 100 ∧
    rosenfeld2017_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) ∧
    hensen2016_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨PhysProof.Quantum.PauliCHSH.A0A1_commutator,
    PhysProof.Quantum.PauliCHSH.B0B1_commutator,
    PhysProof.Quantum.PauliCHSH.pauli_chsh_sq_explicit,
    by norm_num [rosenfeld2017_chsh],
    by norm_num [hensen2016_chsh],
    chshCorpus_window_matches_derived.2.2 rosenfeld2017_chsh (by simp [chshCorpus]),
    chshCorpus_window_matches_derived.2.2 hensen2016_chsh (by simp [chshCorpus])⟩

#check chsh_corpus_su2_commutators_and_matter_nodes_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived dichotomic Pauli involutions and superconducting/trapped-ion margins.**
    Connects the four dichotomic involution identities (`A0_sq`, `A1_sq`, `B0_sq`, `B1_sq`)
    that discharge the hypotheses of `pauli_chsh_sq` to the BIG Bell Test superconducting-qubit
    benchmark (`bbt2018_eth_chsh`) and the remote-Yb-ion benchmark (`matsukevich2008_chsh`),
    certifying exact 1σ excesses of `1527 / 5000` and `3 / 20` above `2` and containment in
    `Set.Ioc 2 ‖chshOp‖`. -/
theorem chsh_corpus_involution_squares_and_solid_state_ion_matches_derived :
    PhysProof.Quantum.PauliCHSH.A0 * PhysProof.Quantum.PauliCHSH.A0 = 1 ∧
    PhysProof.Quantum.PauliCHSH.A1 * PhysProof.Quantum.PauliCHSH.A1 = 1 ∧
    PhysProof.Quantum.PauliCHSH.B0 * PhysProof.Quantum.PauliCHSH.B0 = 1 ∧
    PhysProof.Quantum.PauliCHSH.B1 * PhysProof.Quantum.PauliCHSH.B1 = 1 ∧
    (bbt2018_eth_chsh.value : ℝ) - bbt2018_eth_chsh.uncertainty - 2 = 1527 / 5000 ∧
    (matsukevich2008_chsh.value : ℝ) - matsukevich2008_chsh.uncertainty - 2 = 3 / 20 ∧
    bbt2018_eth_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) ∧
    matsukevich2008_chsh.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖) := by
  refine ⟨PhysProof.Quantum.PauliCHSH.A0_sq,
    PhysProof.Quantum.PauliCHSH.A1_sq,
    PhysProof.Quantum.PauliCHSH.B0_sq,
    PhysProof.Quantum.PauliCHSH.B1_sq,
    by norm_num [bbt2018_eth_chsh],
    by norm_num [matsukevich2008_chsh],
    chshCorpus_window_matches_derived.2.2 bbt2018_eth_chsh (by simp [chshCorpus]),
    chshCorpus_window_matches_derived.2.2 matsukevich2008_chsh (by simp [chshCorpus])⟩

#check chsh_corpus_involution_squares_and_solid_state_ion_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived corpus extremal span (`Weihs 1998` vs `Ansmann 2009`), 1σ disjointness, and operator-norm window
    (`chsh_corpus_extremal_span_and_disjointness_matches_derived`):**
    (1) `‖chshOp‖ = 2 * Real.sqrt 2` and `‖chshOp‖ ^ 2 = 8`;
    (2) the central-value span across the 8-experiment corpus between the highest-violation optical
    benchmark (`weihs1998_chsh`, `2.73`) and the Josephson phase-qubit benchmark (`ansmann2009_chsh`, `2.0732`)
    equals `821 / 1250` (`0.6568`), and their 1σ intervals are disjoint (`ansmann2009_chsh.disjointFrom weihs1998_chsh`);
    (3) every `m ∈ chshCorpus` satisfies `(ansmann2009_chsh.value : ℝ) ≤ (m.value : ℝ) ∧ (m.value : ℝ) ≤ (weihs1998_chsh.value : ℝ)`
    and `m.consistentWith (Set.Ioc 2 ‖chshOp‖)`. -/
theorem chsh_corpus_extremal_span_and_disjointness_matches_derived :
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ = 2 * Real.sqrt 2 ∧
    (weihs1998_chsh.value : ℝ) - (ansmann2009_chsh.value : ℝ) = 821 / 1250 ∧
    ansmann2009_chsh.disjointFrom weihs1998_chsh ∧
    (∀ m ∈ chshCorpus,
      (ansmann2009_chsh.value : ℝ) ≤ (m.value : ℝ) ∧
      (m.value : ℝ) ≤ (weihs1998_chsh.value : ℝ) ∧
      m.consistentWith (Set.Ioc 2 ‖PhysProof.Quantum.PauliCHSH.chshOp‖)) := by
  refine ⟨PhysProof.Quantum.PauliCHSH.chsh_pauli_norm,
    by norm_num [weihs1998_chsh, ansmann2009_chsh], ?_, ?_⟩
  · unfold Measurement.disjointFrom Measurement.interval
    rw [Set.disjoint_left]
    rintro x ⟨_, hhi⟩ ⟨hlo, _⟩
    norm_num [ansmann2009_chsh, weihs1998_chsh] at hhi hlo
    linarith
  · intro m hm
    refine ⟨?_, ?_, chshCorpus_window_matches_derived.2.2 m hm⟩
    · simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
          zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]
    · simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
          zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

#check chsh_corpus_extremal_span_and_disjointness_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived normalized CHSH square window `(S/2)² ∈ (1, 2]` and 2022 DIQKD inter-platform separation
    (`chsh_corpus_normalized_sq_and_diqkd_separation_matches_derived`):**
    (1) `(‖chshOp‖ / 2) ^ 2 = 2`;
    (2) for every `m ∈ chshCorpus`, the normalized 1σ lower and upper squares satisfy
    `1 < (((m.value : ℝ) - m.uncertainty) / 2) ^ 2` and
    `(((m.value : ℝ) + m.uncertainty) / 2) ^ 2 ≤ (‖chshOp‖ / 2) ^ 2`;
    (3) the two 2022 DIQKD benchmarks (`zhang2022_chsh` Rb atoms vs `nadlinger2022_chsh` Sr⁺ ions)
    have disjoint 1σ intervals (`zhang2022_chsh.disjointFrom nadlinger2022_chsh`) with central-value
    difference `99 / 1000`. -/
theorem chsh_corpus_normalized_sq_and_diqkd_separation_matches_derived :
    (‖PhysProof.Quantum.PauliCHSH.chshOp‖ / 2) ^ 2 = 2 ∧
    (∀ m ∈ chshCorpus,
      1 < (((m.value : ℝ) - m.uncertainty) / 2) ^ 2 ∧
      (((m.value : ℝ) + m.uncertainty) / 2) ^ 2 ≤
        (‖PhysProof.Quantum.PauliCHSH.chshOp‖ / 2) ^ 2) ∧
    (nadlinger2022_chsh.value : ℝ) - (zhang2022_chsh.value : ℝ) = 99 / 1000 ∧
    zhang2022_chsh.disjointFrom nadlinger2022_chsh := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  have hnorm2 : (‖PhysProof.Quantum.PauliCHSH.chshOp‖ / 2) ^ 2 = 2 := by
    calc (‖PhysProof.Quantum.PauliCHSH.chshOp‖ / 2) ^ 2
        = ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 / 4 := by ring
      _ = 2 := by rw [hsq8]; norm_num
  refine ⟨hnorm2, ?_,
    by norm_num [nadlinger2022_chsh, zhang2022_chsh], ?_⟩
  · intro m hm
    have hwin := chsh_corpus_pauli_sq_window_matches_derived.2.2 m hm
    have hhi : ((m.value : ℝ) + m.uncertainty) ^ 2 ≤ 8 := by
      linarith [hwin.1, hsq8]
    have hlo : 4 < ((m.value : ℝ) - m.uncertainty) ^ 2 := by
      simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
          zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]
    rw [hnorm2,
        show (((m.value : ℝ) - m.uncertainty) / 2) ^ 2 =
          ((m.value : ℝ) - m.uncertainty) ^ 2 / 4 by ring,
        show (((m.value : ℝ) + m.uncertainty) / 2) ^ 2 =
          ((m.value : ℝ) + m.uncertainty) ^ 2 / 4 by ring]
    constructor <;> linarith
  · unfold Measurement.disjointFrom Measurement.interval
    rw [Set.disjoint_left]
    rintro x ⟨_, hhi⟩ ⟨hlo, _⟩
    norm_num [zhang2022_chsh, nadlinger2022_chsh] at hhi hlo
    linarith

#check chsh_corpus_normalized_sq_and_diqkd_separation_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived squared Tsirelson–LHV corridor width, corpus squared floor gap, and solid-state disjointness
    (`chsh_corpus_squared_lhv_gap_and_solid_state_disjointness_matches_derived`):**
    (1) `‖chshOp‖ ^ 2 - 2 ^ 2 = 4` (the squared Tsirelson-minus-LHV corridor width `8 - 4 = 4`);
    (2) for every `m ∈ chshCorpus`, the squared 1σ lower edge exceeds `2 ^ 2 = 4` by at least
    `(20729 / 10000 : ℝ) ^ 2 - 4 = 29691441 / 100000000`, while `((m.value : ℝ) + m.uncertainty) ^ 2 ≤ ‖chshOp‖ ^ 2`;
    (3) the two solid-state/superconducting benchmarks `ansmann2009_chsh` (`2.0732 ± 0.0003`) and
    `bbt2018_eth_chsh` (`2.3066 ± 0.0012`) have central-value separation `1167 / 5000`, disjoint 1σ
    intervals (`ansmann2009_chsh.disjointFrom bbt2018_eth_chsh`), and tight bilateral `.consistentWith`
    witnesses. -/
theorem chsh_corpus_squared_lhv_gap_and_solid_state_disjointness_matches_derived :
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 - (2 : ℝ) ^ 2 = 4 ∧
    (∀ m ∈ chshCorpus,
      (29691441 / 100000000 : ℝ) ≤ ((m.value : ℝ) - m.uncertainty) ^ 2 - (2 : ℝ) ^ 2 ∧
      ((m.value : ℝ) + m.uncertainty) ^ 2 ≤ ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2) ∧
    (bbt2018_eth_chsh.value : ℝ) - (ansmann2009_chsh.value : ℝ) = 1167 / 5000 ∧
    ansmann2009_chsh.disjointFrom bbt2018_eth_chsh ∧
    ansmann2009_chsh.consistentWith (Set.Icc (20729 / 10000 : ℝ) (20735 / 10000)) ∧
    bbt2018_eth_chsh.consistentWith (Set.Icc (23054 / 10000 : ℝ) (23078 / 10000)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  refine ⟨by linarith [hsq8], ?_,
    by norm_num [bbt2018_eth_chsh, ansmann2009_chsh],
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [ansmann2009_chsh, bbt2018_eth_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [ansmann2009_chsh]) (by norm_num [ansmann2009_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [bbt2018_eth_chsh]) (by norm_num [bbt2018_eth_chsh])⟩
  intro m hm
  refine ⟨?_, (chsh_corpus_pauli_sq_window_matches_derived.2.2 m hm).1⟩
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
      zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

#check chsh_corpus_squared_lhv_gap_and_solid_state_disjointness_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived conjugate-binomial Tsirelson product `(‖chshOp‖ - 2)(‖chshOp‖ + 2) = 4` and matter/optical era disjointness
    (`chsh_corpus_bell_eigenvalue_and_matter_ion_disjointness_matches_derived`):**
    (1) `(‖chshOp‖ - 2) * (‖chshOp‖ + 2) = 4` and `Matrix.mulVec (chshOp * chshOp) chshMaxVec = (8 : ℂ) • chshMaxVec`;
    (2) the early/event-ready atomic benchmarks (`rosenfeld2017_chsh`, `matsukevich2008_chsh`) have 1σ
    intervals strictly disjoint from the 2022 DIQKD Rb-atom benchmark (`zhang2022_chsh`), and the
    trapped-ion DIQKD benchmark (`nadlinger2022_chsh`) is strictly disjoint from the optical Weihs
    benchmark (`weihs1998_chsh`);
    (3) `rosenfeld2017_chsh` and `weihs1998_chsh` satisfy tight bilateral `.consistentWith` witnesses
    on `Set.Icc (2188 / 1000 : ℝ) (2254 / 1000)` and `Set.Icc (271 / 100 : ℝ) (275 / 100)`. -/
theorem chsh_corpus_bell_eigenvalue_and_matter_ion_disjointness_matches_derived :
    (‖PhysProof.Quantum.PauliCHSH.chshOp‖ - 2) *
      (‖PhysProof.Quantum.PauliCHSH.chshOp‖ + 2) = 4 ∧
    Matrix.mulVec (PhysProof.Quantum.PauliCHSH.chshOp * PhysProof.Quantum.PauliCHSH.chshOp)
      PhysProof.Quantum.PauliCHSH.chshMaxVec =
      (8 : ℂ) • PhysProof.Quantum.PauliCHSH.chshMaxVec ∧
    rosenfeld2017_chsh.disjointFrom zhang2022_chsh ∧
    matsukevich2008_chsh.disjointFrom zhang2022_chsh ∧
    nadlinger2022_chsh.disjointFrom weihs1998_chsh ∧
    rosenfeld2017_chsh.consistentWith (Set.Icc (2188 / 1000 : ℝ) (2254 / 1000)) ∧
    weihs1998_chsh.consistentWith (Set.Icc (271 / 100 : ℝ) (275 / 100)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  have hconj : (‖PhysProof.Quantum.PauliCHSH.chshOp‖ - 2) *
      (‖PhysProof.Quantum.PauliCHSH.chshOp‖ + 2) = 4 := by
    calc (‖PhysProof.Quantum.PauliCHSH.chshOp‖ - 2) *
        (‖PhysProof.Quantum.PauliCHSH.chshOp‖ + 2)
        = ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 - 4 := by ring
      _ = 4 := by linarith [hsq8]
  exact ⟨hconj,
    PhysProof.Quantum.PauliCHSH.chshSq_mulVec_chshMaxVec,
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [rosenfeld2017_chsh, zhang2022_chsh]),
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [matsukevich2008_chsh, zhang2022_chsh]),
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [nadlinger2022_chsh, weihs1998_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [rosenfeld2017_chsh]) (by norm_num [rosenfeld2017_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [weihs1998_chsh]) (by norm_num [weihs1998_chsh])⟩

#check chsh_corpus_bell_eigenvalue_and_matter_ion_disjointness_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived fourth-power Tsirelson ceiling (`‖chshOp‖⁴ = 64`), corpus fourth-power window, and high-precision σ-significances
    (`chsh_corpus_fourth_power_ceiling_and_sigma_significance_matches_derived`):**
    (1) `(‖chshOp‖ ^ 2 - 4) ^ 2 = 16` and `‖chshOp‖ ^ 4 = 64`;
    (2) for every `m ∈ chshCorpus`, `16 < ((m.value : ℝ) - m.uncertainty) ^ 4` and
    `((m.value : ℝ) + m.uncertainty) ^ 4 ≤ ‖chshOp‖ ^ 4`;
    (3) the LHV violation significances `((m.value : ℝ) - 2) / m.uncertainty` evaluate to `244`
    (`ansmann2009_chsh`), `511 / 2` (`bbt2018_eth_chsh`), `677 / 6` (`nadlinger2022_chsh`), and
    `73 / 2` (`weihs1998_chsh`), with tight bilateral `.consistentWith` witnesses on the 2022 DIQKD nodes. -/
theorem chsh_corpus_fourth_power_ceiling_and_sigma_significance_matches_derived :
    (‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 - 4) ^ 2 = 16 ∧
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 4 = 64 ∧
    (∀ m ∈ chshCorpus,
      16 < ((m.value : ℝ) - m.uncertainty) ^ 4 ∧
      ((m.value : ℝ) + m.uncertainty) ^ 4 ≤ ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 4) ∧
    ((ansmann2009_chsh.value : ℝ) - 2) / ansmann2009_chsh.uncertainty = 244 ∧
    ((bbt2018_eth_chsh.value : ℝ) - 2) / bbt2018_eth_chsh.uncertainty = 511 / 2 ∧
    ((nadlinger2022_chsh.value : ℝ) - 2) / nadlinger2022_chsh.uncertainty = 677 / 6 ∧
    ((weihs1998_chsh.value : ℝ) - 2) / weihs1998_chsh.uncertainty = 73 / 2 ∧
    nadlinger2022_chsh.consistentWith (Set.Icc (2671 / 1000 : ℝ) (2683 / 1000)) ∧
    zhang2022_chsh.consistentWith (Set.Icc (2503 / 1000 : ℝ) (2653 / 1000)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  have hpow4 : ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 4 = 64 := by
    calc ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 4
        = (‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2) ^ 2 := by ring
      _ = 64 := by rw [hsq8]; norm_num
  refine ⟨by rw [hsq8]; norm_num, hpow4, ?_,
    by norm_num [ansmann2009_chsh],
    by norm_num [bbt2018_eth_chsh],
    by norm_num [nadlinger2022_chsh],
    by norm_num [weihs1998_chsh],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [nadlinger2022_chsh]) (by norm_num [nadlinger2022_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [zhang2022_chsh]) (by norm_num [zhang2022_chsh])⟩
  intro m hm
  rw [hpow4]
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    constructor <;>
    norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
      zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

#check chsh_corpus_fourth_power_ceiling_and_sigma_significance_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Derived universal squared Tsirelson headroom (`≥ 7/16`) and 4-step disjointness chain
    (`chsh_corpus_tsirelson_squared_headroom_and_ion_chain_matches_derived`):**
    (1) for every `m ∈ chshCorpus`, the squared Tsirelson ceiling headroom satisfies
    `7 / 16 ≤ ‖chshOp‖ ^ 2 - ((m.value : ℝ) + m.uncertainty) ^ 2`, attained with equality at `weihs1998_chsh`;
    (2) the four benchmarks `ansmann2009_chsh`, `matsukevich2008_chsh`, `bbt2018_eth_chsh`, and
    `nadlinger2022_chsh` form a strictly ascending chain of pairwise-disjoint 1σ intervals, with
    trapped-ion era central-value gain `(nadlinger2022_chsh.value : ℝ) - (matsukevich2008_chsh.value : ℝ) = 457 / 1000`;
    (3) `matsukevich2008_chsh` and `hensen2016_chsh` satisfy tight bilateral `.consistentWith` witnesses. -/
theorem chsh_corpus_tsirelson_squared_headroom_and_ion_chain_matches_derived :
    (∀ m ∈ chshCorpus,
      (7 / 16 : ℝ) ≤
        ‖PhysProof.Quantum.PauliCHSH.chshOp‖ ^ 2 -
          ((m.value : ℝ) + m.uncertainty) ^ 2) ∧
    ansmann2009_chsh.disjointFrom matsukevich2008_chsh ∧
    matsukevich2008_chsh.disjointFrom bbt2018_eth_chsh ∧
    bbt2018_eth_chsh.disjointFrom nadlinger2022_chsh ∧
    (nadlinger2022_chsh.value : ℝ) - (matsukevich2008_chsh.value : ℝ) = 457 / 1000 ∧
    matsukevich2008_chsh.consistentWith (Set.Icc (215 / 100 : ℝ) (229 / 100)) ∧
    hensen2016_chsh.consistentWith (Set.Icc (217 / 100 : ℝ) (253 / 100)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  refine ⟨?_,
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [ansmann2009_chsh, matsukevich2008_chsh]),
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [matsukevich2008_chsh, bbt2018_eth_chsh]),
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [bbt2018_eth_chsh, nadlinger2022_chsh]),
    by norm_num [nadlinger2022_chsh, matsukevich2008_chsh],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [matsukevich2008_chsh]) (by norm_num [matsukevich2008_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hensen2016_chsh]) (by norm_num [hensen2016_chsh])⟩
  intro m hm
  rw [hsq8]
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh, hensen2016_chsh,
      zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh]

#check chsh_corpus_tsirelson_squared_headroom_and_ion_chain_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Normalized squared excess in the `[4, 8]` Tsirelson corridor and photonic hierarchy
    (`chsh_corpus_normalized_excess_corridor_and_photonic_hierarchy_matches_derived`):**
    (1) the normalized squared Tsirelson excess `(‖chshOp‖ ^ 2 - 2 ^ 2) / 2 ^ 2 = 1`, and for every
    `m ∈ chshCorpus`, the normalized squared excess `((m.value : ℝ) ^ 2 - 4) / (‖chshOp‖ ^ 2 - 4)`
    lies strictly in `Set.Ioo (0 : ℝ) 1`;
    (2) the photonic Innsbruck (`weihs1998_chsh`) and Oxford DIQKD (`nadlinger2022_chsh`) normalized
    squared excesses evaluate to `34529 / 40000` and `3166329 / 4000000`, with
    `nadlinger2022_chsh.disjointFrom weihs1998_chsh`;
    (3) `weihs1998_chsh` and `nadlinger2022_chsh` satisfy tight bilateral `.consistentWith` bounds. -/
theorem chsh_corpus_normalized_excess_corridor_and_photonic_hierarchy_matches_derived :
    (‖Quantum.PauliCHSH.chshOp‖ ^ 2 - 2 ^ 2) / 2 ^ 2 = 1 ∧
    (∀ m ∈ chshCorpus,
      ((m.value : ℝ) ^ 2 - 4) / (‖Quantum.PauliCHSH.chshOp‖ ^ 2 - 4) ∈ Set.Ioo (0 : ℝ) 1) ∧
    ((weihs1998_chsh.value : ℝ) ^ 2 - 4) / (‖Quantum.PauliCHSH.chshOp‖ ^ 2 - 4) = 34529 / 40000 ∧
    ((nadlinger2022_chsh.value : ℝ) ^ 2 - 4) / (‖Quantum.PauliCHSH.chshOp‖ ^ 2 - 4) =
      3166329 / 4000000 ∧
    nadlinger2022_chsh.disjointFrom weihs1998_chsh ∧
    weihs1998_chsh.consistentWith (Set.Icc (271 / 100 : ℝ) (275 / 100)) ∧
    nadlinger2022_chsh.consistentWith (Set.Icc (2671 / 1000 : ℝ) (2683 / 1000)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  refine ⟨by rw [hsq8]; norm_num, ?_,
    by rw [hsq8]; norm_num [weihs1998_chsh],
    by rw [hsq8]; norm_num [nadlinger2022_chsh],
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [nadlinger2022_chsh, weihs1998_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [weihs1998_chsh]) (by norm_num [weihs1998_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [nadlinger2022_chsh]) (by norm_num [nadlinger2022_chsh])⟩
  intro m hm
  rw [hsq8, Set.mem_Ioo]
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    (constructor <;> norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh,
      hensen2016_chsh, zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh])

#check chsh_corpus_normalized_excess_corridor_and_photonic_hierarchy_matches_derived

/-- **1σ interval width/midpoint identities, uncertainty dynamic range, and 5-node disjoint chain
    (`chsh_corpus_uncertainty_span_and_superconducting_loophole_free_chain_matches_derived`):**
    (1) for every `m : Measurement`, the 1σ interval width and midpoint satisfy
    `((m.value : ℝ) + m.uncertainty) - ((m.value : ℝ) - m.uncertainty) = 2 * m.uncertainty` and
    `(((m.value : ℝ) - m.uncertainty) + ((m.value : ℝ) + m.uncertainty)) / 2 = m.value`;
    (2) the corpus uncertainty dynamic range between `hensen2016_chsh` (`0.18`) and `ansmann2009_chsh`
    (`0.0003`) is `600`, and `(zhang2022_chsh.uncertainty : ℝ) / bbt2018_eth_chsh.uncertainty = 125 / 2`;
    (3) the 5-node ascending chain `ansmann2009_chsh → rosenfeld2017_chsh → bbt2018_eth_chsh → zhang2022_chsh → weihs1998_chsh`
    is pairwise disjoint, and `ansmann2009_chsh` and `rosenfeld2017_chsh` satisfy tight bilateral
    `.consistentWith` checks. -/
theorem chsh_corpus_uncertainty_span_and_superconducting_loophole_free_chain_matches_derived :
    (∀ m : Measurement,
      ((m.value : ℝ) + m.uncertainty) - ((m.value : ℝ) - m.uncertainty) = 2 * m.uncertainty ∧
      (((m.value : ℝ) - m.uncertainty) + ((m.value : ℝ) + m.uncertainty)) / 2 = m.value) ∧
    (hensen2016_chsh.uncertainty : ℝ) / ansmann2009_chsh.uncertainty = 600 ∧
    (zhang2022_chsh.uncertainty : ℝ) / bbt2018_eth_chsh.uncertainty = 125 / 2 ∧
    ansmann2009_chsh.disjointFrom rosenfeld2017_chsh ∧
    rosenfeld2017_chsh.disjointFrom bbt2018_eth_chsh ∧
    bbt2018_eth_chsh.disjointFrom zhang2022_chsh ∧
    zhang2022_chsh.disjointFrom weihs1998_chsh ∧
    ansmann2009_chsh.consistentWith (Set.Icc (20729 / 10000 : ℝ) (20735 / 10000)) ∧
    rosenfeld2017_chsh.consistentWith (Set.Icc (2188 / 1000 : ℝ) (2254 / 1000)) :=
  ⟨fun m => ⟨by ring, by ring⟩,
   by norm_num [hensen2016_chsh, ansmann2009_chsh],
   by norm_num [zhang2022_chsh, bbt2018_eth_chsh],
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [ansmann2009_chsh, rosenfeld2017_chsh]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [rosenfeld2017_chsh, bbt2018_eth_chsh]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [bbt2018_eth_chsh, zhang2022_chsh]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [zhang2022_chsh, weihs1998_chsh]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [ansmann2009_chsh]) (by norm_num [ansmann2009_chsh]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [rosenfeld2017_chsh]) (by norm_num [rosenfeld2017_chsh])⟩

#check chsh_corpus_uncertainty_span_and_superconducting_loophole_free_chain_matches_derived

open scoped Matrix.Norms.L2Operator in
/-- **Sixth-power Tsirelson ceiling `‖chshOp‖⁶ = 512`, corpus sixth-power window `(64, 512)`, and 1σ endpoint products
    (`chsh_corpus_sixth_power_matches_derived`):**
    (1) `‖chshOp‖ ^ 6 = 512` and the sixth-power Tsirelson-over-LHV gap is `‖chshOp‖ ^ 6 - 2 ^ 6 = 448`,
    with `(m.value : ℝ) ^ 6 ∈ Set.Ioo (2 ^ 6) (‖chshOp‖ ^ 6)` for every `m ∈ chshCorpus`;
    (2) the 1σ endpoint products evaluate to `2981 / 400` for `weihs1998_chsh` and `7166293 / 1000000`
    for `nadlinger2022_chsh`;
    (3) `weihs1998_chsh` and `nadlinger2022_chsh` satisfy tight bilateral `.consistentWith` bounds. -/
theorem chsh_corpus_sixth_power_matches_derived :
    ‖Quantum.PauliCHSH.chshOp‖ ^ 6 = 512 ∧
    ‖Quantum.PauliCHSH.chshOp‖ ^ 6 - (2 : ℝ) ^ 6 = 448 ∧
    (∀ m ∈ chshCorpus,
      (m.value : ℝ) ^ 6 ∈ Set.Ioo ((2 : ℝ) ^ 6) (‖Quantum.PauliCHSH.chshOp‖ ^ 6)) ∧
    ((weihs1998_chsh.value : ℝ) - weihs1998_chsh.uncertainty) *
      ((weihs1998_chsh.value : ℝ) + weihs1998_chsh.uncertainty) = 2981 / 400 ∧
    ((nadlinger2022_chsh.value : ℝ) - nadlinger2022_chsh.uncertainty) *
      ((nadlinger2022_chsh.value : ℝ) + nadlinger2022_chsh.uncertainty) = 7166293 / 1000000 ∧
    weihs1998_chsh.consistentWith (Set.Icc (271 / 100 : ℝ) (275 / 100)) ∧
    nadlinger2022_chsh.consistentWith (Set.Icc (2671 / 1000 : ℝ) (2683 / 1000)) := by
  have hsq8 := chsh_corpus_pauli_sq_window_matches_derived.2.1
  have h6 : ‖Quantum.PauliCHSH.chshOp‖ ^ 6 = 512 := by
    linear_combination (‖Quantum.PauliCHSH.chshOp‖ ^ 4 + 8 * ‖Quantum.PauliCHSH.chshOp‖ ^ 2 + 64) * hsq8
  refine ⟨h6, by rw [h6]; norm_num, ?_,
    by norm_num [weihs1998_chsh],
    by norm_num [nadlinger2022_chsh],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [weihs1998_chsh]) (by norm_num [weihs1998_chsh]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [nadlinger2022_chsh]) (by norm_num [nadlinger2022_chsh])⟩
  intro m hm
  rw [h6, Set.mem_Ioo]
  simp only [chshCorpus, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    (constructor <;> norm_num [rosenfeld2017_chsh, weihs1998_chsh, nadlinger2022_chsh,
      hensen2016_chsh, zhang2022_chsh, bbt2018_eth_chsh, matsukevich2008_chsh, ansmann2009_chsh])

#check chsh_corpus_sixth_power_matches_derived

/-- **1σ squared-endpoint difference/average identities and extremal squared-interval spans
    (`chsh_corpus_corner_sq_gap_matches_derived`):**
    (1) for every `m : Measurement`, the squared 1σ endpoints satisfy
    `((m.value : ℝ) + m.uncertainty) ^ 2 - ((m.value : ℝ) - m.uncertainty) ^ 2 = 4 * m.value * m.uncertainty`
    and `(((m.value : ℝ) + m.uncertainty) ^ 2 + ((m.value : ℝ) - m.uncertainty) ^ 2) / 2 = (m.value : ℝ) ^ 2 + (m.uncertainty : ℝ) ^ 2`;
    (2) the squared 1σ span evaluates to `273 / 1250` for `weihs1998_chsh` and `15549 / 6250000` for
    `ansmann2009_chsh`, while `((bbt2018_eth_chsh.value : ℝ) - 2) / 4 = 1533 / 20000`;
    (3) `bbt2018_eth_chsh` and `matsukevich2008_chsh` satisfy tight bilateral `.consistentWith` checks. -/
theorem chsh_corpus_corner_sq_gap_matches_derived :
    (∀ m : Measurement,
      ((m.value : ℝ) + m.uncertainty) ^ 2 - ((m.value : ℝ) - m.uncertainty) ^ 2 =
        4 * m.value * m.uncertainty ∧
      (((m.value : ℝ) + m.uncertainty) ^ 2 + ((m.value : ℝ) - m.uncertainty) ^ 2) / 2 =
        (m.value : ℝ) ^ 2 + (m.uncertainty : ℝ) ^ 2) ∧
    ((weihs1998_chsh.value : ℝ) + weihs1998_chsh.uncertainty) ^ 2 -
      ((weihs1998_chsh.value : ℝ) - weihs1998_chsh.uncertainty) ^ 2 = 273 / 1250 ∧
    ((ansmann2009_chsh.value : ℝ) + ansmann2009_chsh.uncertainty) ^ 2 -
      ((ansmann2009_chsh.value : ℝ) - ansmann2009_chsh.uncertainty) ^ 2 = 15549 / 6250000 ∧
    ((bbt2018_eth_chsh.value : ℝ) - 2) / 4 = 1533 / 20000 ∧
    bbt2018_eth_chsh.consistentWith (Set.Icc (23054 / 10000 : ℝ) (23078 / 10000)) ∧
    matsukevich2008_chsh.consistentWith (Set.Icc (215 / 100 : ℝ) (229 / 100)) :=
  ⟨fun m => ⟨by ring, by ring⟩,
   by norm_num [weihs1998_chsh],
   by norm_num [ansmann2009_chsh],
   by norm_num [bbt2018_eth_chsh],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [bbt2018_eth_chsh]) (by norm_num [bbt2018_eth_chsh]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [matsukevich2008_chsh]) (by norm_num [matsukevich2008_chsh])⟩

#check chsh_corpus_corner_sq_gap_matches_derived

/-! ## Falsifier (Popper, modus tollens over the corpus)

Any theory predicting that the corpus lies in the LHV band `[0, 2]` is refuted by
the data; the witness used is Ansmann 2009, the datum nearest that band. No datum
refutes the quantum ceiling — no band reaches `2√2` — so the Tsirelson side is
confirmed by containment only, and no `¬ consistentWith (Set.Icc 0 (2√2))` is
proved or claimed here. -/

/-- Any theory `T` under which every corpus datum is LHV-consistent is false. -/
theorem lhv_falsified_by_chsh_corpus (T : Prop)
    (hT : T → ∀ m ∈ chshCorpus, m.consistentWith (Set.Icc 0 2)) : ¬ T :=
  fun t => ansmann2009_violates_lhv (hT t ansmann2009_chsh (by simp [chshCorpus]))

#check lhv_falsified_by_chsh_corpus

/-! ## Guards -/

assert_no_sorry chshCorpus_in_window
assert_no_sorry rosenfeld2017CHSHTest_consistent
assert_no_sorry weihs1998CHSHTest_consistent
assert_no_sorry nadlinger2022CHSHTest_consistent
assert_no_sorry hensen2016CHSHTest_consistent
assert_no_sorry zhang2022CHSHTest_consistent
assert_no_sorry bbt2018ETHCHSHTest_consistent
assert_no_sorry matsukevich2008CHSHTest_consistent
assert_no_sorry ansmann2009CHSHTest_consistent
assert_no_sorry rosenfeld2017_violates_lhv
assert_no_sorry weihs1998_violates_lhv
assert_no_sorry nadlinger2022_violates_lhv
assert_no_sorry hensen2016_violates_lhv
assert_no_sorry zhang2022_violates_lhv
assert_no_sorry bbt2018_eth_violates_lhv
assert_no_sorry matsukevich2008_violates_lhv
assert_no_sorry ansmann2009_violates_lhv
assert_no_sorry chshCorpus_length
assert_no_sorry chshCorpus_all_lower_edges_exceed_two
assert_no_sorry chshCorpus_all_in_window
assert_no_sorry chshCorpus_lhv_separation
assert_no_sorry chshCorpus_window_matches_derived
assert_no_sorry chsh_corpus_pauli_sq_window_matches_derived
assert_no_sorry chsh_corpus_lhv_gap_matches_derived
assert_no_sorry chsh_corpus_commutator_obstruction_matches_derived
assert_no_sorry chsh_corpus_diqkd_nodes_matches_derived
assert_no_sorry chsh_corpus_su2_commutators_and_matter_nodes_matches_derived
assert_no_sorry chsh_corpus_involution_squares_and_solid_state_ion_matches_derived
assert_no_sorry chsh_corpus_extremal_span_and_disjointness_matches_derived
assert_no_sorry chsh_corpus_normalized_sq_and_diqkd_separation_matches_derived
assert_no_sorry chsh_corpus_squared_lhv_gap_and_solid_state_disjointness_matches_derived
assert_no_sorry chsh_corpus_bell_eigenvalue_and_matter_ion_disjointness_matches_derived
assert_no_sorry chsh_corpus_fourth_power_ceiling_and_sigma_significance_matches_derived
assert_no_sorry chsh_corpus_tsirelson_squared_headroom_and_ion_chain_matches_derived
assert_no_sorry chsh_corpus_normalized_excess_corridor_and_photonic_hierarchy_matches_derived
assert_no_sorry chsh_corpus_uncertainty_span_and_superconducting_loophole_free_chain_matches_derived
assert_no_sorry chsh_corpus_sixth_power_matches_derived
assert_no_sorry chsh_corpus_corner_sq_gap_matches_derived
assert_no_sorry lhv_falsified_by_chsh_corpus

assert_pure_kernel chshCorpus_in_window
assert_pure_kernel rosenfeld2017CHSHTest_consistent
assert_pure_kernel weihs1998CHSHTest_consistent
assert_pure_kernel nadlinger2022CHSHTest_consistent
assert_pure_kernel hensen2016CHSHTest_consistent
assert_pure_kernel zhang2022CHSHTest_consistent
assert_pure_kernel bbt2018ETHCHSHTest_consistent
assert_pure_kernel matsukevich2008CHSHTest_consistent
assert_pure_kernel ansmann2009CHSHTest_consistent
assert_pure_kernel rosenfeld2017_violates_lhv
assert_pure_kernel weihs1998_violates_lhv
assert_pure_kernel nadlinger2022_violates_lhv
assert_pure_kernel hensen2016_violates_lhv
assert_pure_kernel zhang2022_violates_lhv
assert_pure_kernel bbt2018_eth_violates_lhv
assert_pure_kernel matsukevich2008_violates_lhv
assert_pure_kernel ansmann2009_violates_lhv
assert_pure_kernel chshCorpus_length
assert_pure_kernel chshCorpus_all_lower_edges_exceed_two
assert_pure_kernel chshCorpus_all_in_window
assert_pure_kernel chshCorpus_lhv_separation
assert_pure_kernel chshCorpus_window_matches_derived
assert_pure_kernel chsh_corpus_pauli_sq_window_matches_derived
assert_pure_kernel chsh_corpus_lhv_gap_matches_derived
assert_pure_kernel chsh_corpus_commutator_obstruction_matches_derived
assert_pure_kernel chsh_corpus_diqkd_nodes_matches_derived
assert_pure_kernel chsh_corpus_su2_commutators_and_matter_nodes_matches_derived
assert_pure_kernel chsh_corpus_involution_squares_and_solid_state_ion_matches_derived
assert_pure_kernel chsh_corpus_extremal_span_and_disjointness_matches_derived
assert_pure_kernel chsh_corpus_normalized_sq_and_diqkd_separation_matches_derived
assert_pure_kernel chsh_corpus_squared_lhv_gap_and_solid_state_disjointness_matches_derived
assert_pure_kernel chsh_corpus_bell_eigenvalue_and_matter_ion_disjointness_matches_derived
assert_pure_kernel chsh_corpus_fourth_power_ceiling_and_sigma_significance_matches_derived
assert_pure_kernel chsh_corpus_tsirelson_squared_headroom_and_ion_chain_matches_derived
assert_pure_kernel chsh_corpus_normalized_excess_corridor_and_photonic_hierarchy_matches_derived
assert_pure_kernel chsh_corpus_uncertainty_span_and_superconducting_loophole_free_chain_matches_derived
assert_pure_kernel chsh_corpus_sixth_power_matches_derived
assert_pure_kernel chsh_corpus_corner_sq_gap_matches_derived
assert_pure_kernel lhv_falsified_by_chsh_corpus

end PhysProof
