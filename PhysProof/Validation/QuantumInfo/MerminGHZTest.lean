/- @dashboard
id: mermin_ghz_test
label: Mermin-GHZ Three-Particle Nonlocality
domain: quantum_info
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Mermin three-particle inequality violated by GHZ entanglement — deterministic ("all-versus-nothing") quantum nonlocality with a sharper quantum/classical gap than CHSH
relevance: For three particles in a Greenberger-Horne-Zeilinger state, the Mermin operator M = ⟨xyy⟩ + ⟨yxy⟩ + ⟨yyx⟩ − ⟨xxx⟩ obeys |M| ≤ 2 for every local-hidden-variable theory, while quantum mechanics reaches the arithmetic limit M = 4 — a violation by a factor of 2, sharper than the √2 of CHSH, and "deterministic" (the GHZ contradiction shows up in single outcomes, not just statistics: Mermin's "all-versus-nothing" Bell theorem). Pan, Bouwmeester, Daniell, Weinfurter & Zeilinger (Nature 403, 515, 2000) measured M = 2.83 ± 0.09 with three entangled photons, violating the local-realistic bound 2 and confirming the quantum prediction. This file encodes the experiment, the local-realistic falsifier (M ≤ 2), and the ideal quantum bound (M = 4), extending PhysProof's nonlocality chain from the 2-party CHSH/Tsirelson case (BellTest) to genuine multipartite entanglement — load-bearing for Wheeler's "It from Bit" reading of measurement.
ref: Mermin (1990), Greenberger-Horne-Zeilinger (1989), Pan et al. (2000)
url: https://en.wikipedia.org/wiki/Greenberger%E2%80%93Horne%E2%80%93Zeilinger_state
links:
  - Pan, Bouwmeester, Daniell, Weinfurter, Zeilinger 2000: Experimental test of quantum nonlocality in three-photon GHZ entanglement | https://doi.org/10.1038/35000514 | paper
  - Mermin 1990: Extreme quantum entanglement in a superposition of macroscopically distinct states | https://doi.org/10.1103/PhysRevLett.65.1838 | paper
  - Greenberger, Horne, Zeilinger 1989: Going beyond Bell's theorem | https://doi.org/10.1007/978-94-017-0849-4_10 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture three coins flipped in three sealed, distant rooms, with a referee keeping one running tally of how the coins line up. If each coin had secretly decided heads-or-tails before leaving home, that tally can never climb past the classical fence at 2, no matter how the coins conspire; quantum entanglement pushes the same tally all the way to a ceiling of 4, and the real **Mermin-GHZ** experiment clocked 2.83 — comfortably over the fence and just under the ceiling. This file is the machine-checked referee's slip: it confirms the measured marker clears the classical wall, lands inside the quantum range, and that both walls (2 and 4) are computed from the actual operators rather than just quoted.
confidence: 75
breaks: The coin-and-gauge image flattens M into one averaged tally and hides that it mixes different Pauli-X vs Pauli-Y settings per particle and the GHZ all-versus-nothing single-shot contradiction.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="22" cy="12" r="3.2" stroke="var(--text2)"/>
  <circle cx="40" cy="12" r="3.2" stroke="var(--text2)"/>
  <circle cx="58" cy="12" r="3.2" stroke="var(--text2)"/>
  <line x1="24" y1="15" x2="38" y2="27" stroke="var(--text2)"/>
  <line x1="40" y1="15.2" x2="40" y2="26" stroke="var(--text2)"/>
  <line x1="56" y1="15" x2="42" y2="27" stroke="var(--text2)"/>
  <polygon points="40,26 44,30 40,34 36,30" stroke="var(--text2)"/>
  <line x1="40" y1="34" x2="52" y2="56" stroke="var(--green)"/>
  <line x1="10" y1="60" x2="70" y2="60" stroke="var(--text2)"/>
  <line x1="40" y1="52" x2="40" y2="68" stroke="var(--red)" stroke-width="2.2"/>
  <line x1="70" y1="53" x2="70" y2="67" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="52" cy="60" r="3.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
/- @experiment
- name: mermin_ghz_pan_2000
  display_name: "Mermin parameter M (Pan et al. three-photon GHZ, 2000)"
  lean_def: mermin_ghz_pan_2000
  value: 2.83
  uncertainty: 0.09
  unit: "dimensionless (Mermin parameter M)"
  theory_bound: "[0, 4]"
  theory_bound_name: "quantum Mermin bound (GHZ arithmetic limit M ≤ 4)"
  pass: true
  reference: "Pan, Bouwmeester, Daniell, Weinfurter & Zeilinger, Nature 403, 515 (2000)"
  doi: "10.1038/35000514"
  year: 2000
  lab: "Innsbruck / Vienna"
- name: mermin_ghz_qm_ideal
  display_name: "Ideal quantum (GHZ) Mermin value M = 4"
  lean_def: mermin_ghz_qm_ideal
  value: 4.0
  uncertainty: 0
  unit: "dimensionless (Mermin parameter M)"
  theory_bound: "[0, 4]"
  theory_bound_name: "quantum Mermin bound (saturated by the GHZ state)"
  pass: true
  reference: "Mermin, PRL 65, 1838 (1990)"
  doi: "10.1103/PhysRevLett.65.1838"
  year: 1990
  lab: "(theoretical)"
- name: mermin_ghz_lhv_ceiling
  display_name: "Local-hidden-variable ceiling on the Mermin parameter (M ≤ 2)"
  lean_def: mermin_ghz_lhv_ceiling
  value: 2.0
  uncertainty: 0
  unit: "dimensionless (Mermin parameter M)"
  theory_bound: "[0, 2]"
  theory_bound_name: "Mermin local-realistic bound"
  pass: true
  reference: "Mermin, PRL 65, 1838 (1990)"
  doi: "10.1103/PhysRevLett.65.1838"
  year: 1990
  lab: "(theoretical)"
-/

/-
# Mermin-GHZ Three-Particle Nonlocality

For three particles in a Greenberger-Horne-Zeilinger (GHZ) state,
`|GHZ⟩ = (|000⟩ + |111⟩)/√2`, Mermin's combination of correlation
functions

  M = ⟨xyy⟩ + ⟨yxy⟩ + ⟨yyx⟩ − ⟨xxx⟩

(where `x`, `y` are Pauli-X and Pauli-Y measurements on each particle)
satisfies `|M| ≤ 2` for every local-hidden-variable (local-realistic)
theory, while quantum mechanics reaches the arithmetic maximum `M = 4`.

The violation factor is `4/2 = 2`, strictly larger than the CHSH
two-party factor `√2`, and — unlike CHSH — the GHZ contradiction is
*deterministic*: the four joint measurements have definite outcomes
whose product local realism and quantum mechanics predict with opposite
sign. This is Mermin's "all-versus-nothing" sharpening of Bell's theorem.

## Experimental data

Pan et al. (2000) prepared three polarization-entangled photons and
measured `M = 2.83 ± 0.09`, violating the local-realistic ceiling `2` by
roughly 9σ and lying comfortably below the quantum ideal `4` (finite
visibility keeps a real GHZ source short of the arithmetic limit).

## Main definitions

- `mermin_ghz_pan_2000`     : M = 2.83 ± 0.09 (Pan et al. 2000)
- `mermin_ghz_qm_ideal`     : M = 4 (ideal GHZ quantum value)
- `mermin_ghz_lhv_ceiling`  : M = 2 (local-realistic falsifier)

## Main results

- `mermin_pan_consistent_quantum`  : the measurement satisfies the quantum bound [0, 4]
- `mermin_pan_central_above_2`     : the central value 2.83 exceeds the local-realistic 2
- `lhv_interval_falsified`         : the measurement is incompatible with the LHV window [0, 2]
- `lhv_falsified_by_pan`           : any local-realistic theory (M ≤ 2) is refuted
- `mermin_quantum_classical_gap`   : the quantum ideal 4 doubles the classical ceiling 2
- `mermin_pan_nine_sigma_derived`  : the "roughly 9σ" header claim quantified (9σ < Δ < 10σ, exact max integer)
- `mermin_quantum_value_matches_derived` : the GHZ state attains 4 (eigenvalue, derived)
- `mermin_ceiling_matches_derived` : the bound's upper endpoint 4 is the operator norm ‖M‖ = 4 (the maximum over all states — the quantum ceiling, derived)
- `mermin_lhv_ceiling_matches_derived` : the local-realistic ceiling 2 is the sharp max over deterministic ±1 assignments (derived — the classical half of the 2-vs-4 gap)
- `merminGHZTest_consistent`       : TestablePrediction witness (quantum bound)
- `merminGHZQMIdealTest_consistent`  : scaffold instance for the M = 4 theoretical node (band [0, 4], tight upper edge)
- `merminGHZLHVCeilingTest_consistent` : scaffold instance for the M = 2 ceiling node (band [0, 2], tight upper edge)

## References

- Mermin, PRL 65, 1838 (1990) — the three-particle inequality, |M| ≤ 2 vs M = 4
- Greenberger, Horne & Zeilinger (1989) — the GHZ state and the deterministic argument
- Pan, Bouwmeester, Daniell, Weinfurter & Zeilinger, Nature 403, 515 (2000) — the experiment
-/

/- NARRATIVE
This file extends PhysProof's experimental-nonlocality chain from the
two-party CHSH/Tsirelson case (BellTest: Hensen 2015 et al., S ≤ 2√2 vs
the classical 2) to genuine three-party entanglement. Mermin's 1990
inequality gives a sharper and qualitatively different witness: the
local-realistic bound is M ≤ 2, the quantum (GHZ) value is exactly 4 —
a factor-2 violation, and one that is "all-versus-nothing" rather than
statistical. The 2000 Pan et al. experiment measured M = 2.83 ± 0.09;
the file encodes that measurement, proves it consistent with the quantum
bound [0, 4], proves its 1σ interval [2.74, 2.92] disjoint from the
local-realistic window [0, 2] (hence falsifying every LHV account), and
records the quantum-vs-classical gap 4 − 2 = 2. Three @experiment
entries (measurement, quantum ideal, classical ceiling) feed the
quantum_info benchmark, complementing CHSH (two-party correlations),
HOM (bosonic indistinguishability), Teleportation, and Superdense coding.
-/

/- REFERENCES
PAPER: Pan, Bouwmeester, Daniell, Weinfurter & Zeilinger, "Experimental test of quantum nonlocality in three-photon Greenberger-Horne-Zeilinger entanglement", Nature 403, 515 (2000)
  url: https://doi.org/10.1038/35000514
  doi: 10.1038/35000514
  cited_by: 1800
  "Three-photon GHZ source; measured Mermin M = 2.83 ± 0.09, violating the local-realistic bound 2"

PAPER: Mermin, "Extreme quantum entanglement in a superposition of macroscopically distinct states", PRL 65, 1838 (1990)
  url: https://doi.org/10.1103/PhysRevLett.65.1838
  doi: 10.1103/PhysRevLett.65.1838
  cited_by: 2100
  "The n-particle Bell inequality; for three particles |M| ≤ 2 (local realism) vs M = 4 (quantum/GHZ)"

PAPER: Greenberger, Horne & Zeilinger, "Going beyond Bell's theorem" (1989)
  url: https://doi.org/10.1007/978-94-017-0849-4_10
  doi: 10.1007/978-94-017-0849-4_10
  cited_by: 3000
  "The GHZ state and the deterministic ('all-versus-nothing') refutation of local realism"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.Quantum.MerminGHZ
import PhysProof.Physics.Quantum.PauliCHSH
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char column
-- limit; disable the longLine linter rather than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- The Mermin parameter measured by Pan, Bouwmeester, Daniell, Weinfurter
    and Zeilinger with three polarization-entangled photons (2000):
    M = 2.83 ± 0.09. The 1σ interval [2.74, 2.92] lies strictly above the
    local-realistic ceiling 2 and below the quantum arithmetic limit 4.
    Reference: Pan et al., Nature 403, 515 (2000). -/
def mermin_ghz_pan_2000 : Measurement where
  experimentName := "Mermin parameter M (Pan et al. three-photon GHZ, 2000)"
  source := "Pan, Bouwmeester, Daniell, Weinfurter & Zeilinger, Nature 403, 515 (2000)"
  doi := "10.1038/35000514"
  year := 2000
  value := 283 / 100 -- 2.83
  uncertainty := 9 / 100 -- ± 0.09
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The ideal quantum (GHZ) value of the Mermin parameter, M = 4 — the
    arithmetic maximum, saturated by the perfect GHZ state. Encoded with
    zero uncertainty as an exact theoretical value.
    Reference: Mermin, PRL 65, 1838 (1990). -/
def mermin_ghz_qm_ideal : Measurement where
  experimentName := "Ideal quantum (GHZ) Mermin value M = 4"
  source := "Mermin, PRL 65, 1838 (1990)"
  doi := "10.1103/PhysRevLett.65.1838"
  year := 1990
  value := 4 -- exact
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The local-hidden-variable ceiling on the Mermin parameter, M ≤ 2 —
    the sharp bound every local-realistic theory obeys. Encoded as an exact
    theoretical value (zero uncertainty); it is the falsifier the experiment
    must exceed.
    Reference: Mermin, PRL 65, 1838 (1990). -/
def mermin_ghz_lhv_ceiling : Measurement where
  experimentName := "Local-hidden-variable ceiling on the Mermin parameter (M ≤ 2)"
  source := "Mermin, PRL 65, 1838 (1990)"
  doi := "10.1103/PhysRevLett.65.1838"
  year := 1990
  value := 2 -- exact
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## The measurement obeys the quantum bound -/

/-- The Pan et al. measurement is consistent with the quantum Mermin bound
    [0, 4]: the 1σ interval [2.74, 2.92] lies within the range quantum
    mechanics allows (the GHZ state saturates the upper edge 4). -/
theorem mermin_pan_consistent_quantum :
    mermin_ghz_pan_2000.consistentWith (Set.Icc (0 : ℝ) 4) := by
  apply Measurement.consistentWith_Icc
  · simp [mermin_ghz_pan_2000]; norm_num
  · simp [mermin_ghz_pan_2000]; norm_num

/-- The Pan et al. central value 2.83 exceeds the local-realistic ceiling 2.
    Already the central measurement violates every local-hidden-variable
    theory of three-particle correlations. -/
theorem mermin_pan_central_above_2 :
    (mermin_ghz_pan_2000.value : ℝ) > 2 := by
  simp [mermin_ghz_pan_2000]; norm_num

/-! ## Falsification of local realism -/

/-- The Pan et al. 1σ interval [2.74, 2.92] is NOT contained in the
    local-realistic window [0, 2]: its lower edge 2.74 already exceeds 2.
    Every theory predicting M ≤ 2 (every local-hidden-variable account of
    three-particle entanglement) is refuted by the measurement. -/
theorem lhv_interval_falsified :
    ¬ (mermin_ghz_pan_2000.consistentWith (Set.Icc (0 : ℝ) 2)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff mermin_ghz_pan_2000 0 2).mp hc
  simp [mermin_ghz_pan_2000] at this
  linarith

/-- Any theory T predicting M ≤ 2 for the three-particle Mermin parameter
    (every local-realistic / local-hidden-variable account) is falsified by
    the Pan et al. 2000 GHZ measurement. -/
theorem lhv_falsified_by_pan (T : Prop)
    (hT : T → mermin_ghz_pan_2000.consistentWith (Set.Icc (0 : ℝ) 2)) :
    ¬ T :=
  Measurement.falsifies hT lhv_interval_falsified

/-! ## The quantum-vs-classical gap -/

/-- The ideal quantum (GHZ) Mermin value 4 is exactly double the
    local-realistic ceiling 2: the quantum/classical gap is 2, larger than
    the CHSH gap (2√2 − 2). This is the "factor-2" sharpness of the GHZ
    argument. -/
theorem mermin_quantum_classical_gap :
    (mermin_ghz_qm_ideal.value : ℝ) - mermin_ghz_lhv_ceiling.value = 2 := by
  simp [mermin_ghz_qm_ideal, mermin_ghz_lhv_ceiling]; norm_num

/-- The Pan measurement and the local-realistic ceiling are on opposite
    sides of the bound: the measurement interval [2.74, 2.92] is disjoint
    from the LHV value's degenerate interval [2, 2] (2 < 2.74). -/
theorem mermin_pan_disjoint_lhv :
    mermin_ghz_pan_2000.disjointFrom mermin_ghz_lhv_ceiling :=
  Measurement.disjointFrom_of_upper_lt_lower' mermin_ghz_pan_2000 mermin_ghz_lhv_ceiling
    (by simp [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling]; norm_num)

/-- **The header's "roughly 9σ" is now quantified, not just asserted
    (pass 28).** The doc header cites the Pan et al. violation of the
    local-realistic ceiling as "roughly 9σ", but `mermin_pan_disjoint_lhv`
    proves only 1σ disjointness. This theorem pins the significance: with
    Δ = 2.83 − 2 = 0.83 and σ = 0.09 (the ceiling is exact, uncertainty 0,
    so no quadrature — σ is the measurement's own uncertainty),

        9σ = 0.81 < 0.83 = Δ < 0.90 = 10σ      (Δ/σ = 83/9 = 9.22…),

    so 9 is the exact maximum integer sigma — the prose's "roughly 9σ" is
    honest, and deliberately NOT "10σ" (0.83 < 0.90 makes 10σ FALSE). Idiom
    of `muon_gminus2_five_sigma_derived` / `electron_ae_tension_exceeds_3sigma`
    (pass 21); linear rather than squared form since no quadrature root
    appears. Load-bearing: the statement projects the measurement's value
    and uncertainty AND the ceiling's value, so moving any of the three
    literals off its published value breaks the build (flip test: a
    denominator slip 9/100 → 9/1000 breaks the upper bound; inflation to
    10/100 breaks the lower).

    **Honest scope:** significance arithmetic of the SAME encoded 2000
    literals (Pan et al., Nature 403, 515), assuming the quoted ±0.09 is a
    1σ Gaussian error — an arithmetic consequence, not new physics. -/
theorem mermin_pan_nine_sigma_derived :
    9 * (mermin_ghz_pan_2000.uncertainty : ℝ) <
      (mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ) ∧
    (mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ) <
      10 * (mermin_ghz_pan_2000.uncertainty : ℝ) := by
  constructor <;>
  · simp only [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling]
    push_cast
    norm_num

/-! ## Cross-reference: the quantum value 4 is derived, not asserted

The benchmark value `mermin_ghz_qm_ideal.value = 4` is no longer a bare
literal taken from Mermin (1990): it is now *backed* by a kernel-checked
operator computation. Sessions 680–686 built the concrete Mermin operator
`M = XYY + YXY + YYX − XXX` as Kronecker products of the Pauli matrices in
`PhysProof/Physics/Quantum/MerminGHZ.lean` and proved
`merminOp *ᵥ ghzState = 4 • ghzState` on the GHZ state `|000⟩ − |111⟩`
(`MerminGHZ.mermin_ghz_value`). The three theorems below are the missing
fifth part of the `TestablePrediction` scaffold for this file — the
cross-reference linking the benchmark literal to the derivation. -/

open scoped Matrix

/-- The (unnormalized) GHZ state `|000⟩ − |111⟩` is a genuine nonzero
vector: its `|000⟩` component is `1`. Hence the Mermin eigenvalue `4` is a
real eigenvalue, not the degenerate `c • 0 = 0`. -/
theorem ghzState_ne_zero : Quantum.MerminGHZ.ghzState ≠ 0 := by
  intro h
  have hcomp := congrFun h ((0, 0), 0)
  simp [Quantum.MerminGHZ.ghzState, Quantum.MerminGHZ.vKron,
    Quantum.MerminGHZ.e0, Quantum.MerminGHZ.e1] at hcomp

/-- `4` is **the** eigenvalue of the Mermin operator on the GHZ state: any
scalar `c` satisfying `M |GHZ⟩ = c |GHZ⟩` must equal `4`. Read off the
nonzero `|000⟩` component of `MerminGHZ.mermin_ghz_value`
(`M |GHZ⟩ = 4 |GHZ⟩`). This is what makes the benchmark value falsifiable:
the operator computation pins the quantum value, not a citation. -/
theorem mermin_ghz_eigenvalue_unique (c : ℂ)
    (hc : Quantum.MerminGHZ.merminOp *ᵥ Quantum.MerminGHZ.ghzState
        = c • Quantum.MerminGHZ.ghzState) :
    c = 4 := by
  have h4 := Quantum.MerminGHZ.mermin_ghz_value
  rw [hc] at h4
  have hcomp := congrFun h4 ((0, 0), 0)
  have hg : Quantum.MerminGHZ.ghzState ((0, 0), 0) = 1 := by
    simp [Quantum.MerminGHZ.ghzState, Quantum.MerminGHZ.vKron,
      Quantum.MerminGHZ.e0, Quantum.MerminGHZ.e1]
  simp only [Pi.smul_apply, smul_eq_mul, hg, mul_one] at hcomp
  exact hcomp

/-- **Cross-reference (scaffold part 5).** The benchmark's ideal quantum
value `mermin_ghz_qm_ideal.value = 4`, cast to ℂ, is exactly the unique
eigenvalue of the in-house Mermin operator on the GHZ state. The dashboard
literal `4` is therefore *derived* from the Pauli-matrix operator algebra
(`MerminGHZ.mermin_ghz_value`), not asserted from Mermin (1990): replace the
literal with any other value and this file no longer compiles. -/
theorem mermin_quantum_value_matches_derived :
    Quantum.MerminGHZ.merminOp *ᵥ Quantum.MerminGHZ.ghzState
      = (mermin_ghz_qm_ideal.value : ℂ) • Quantum.MerminGHZ.ghzState := by
  have hval : (mermin_ghz_qm_ideal.value : ℂ) = (4 : ℂ) := by
    norm_num [mermin_ghz_qm_ideal]
  rw [hval]
  exact Quantum.MerminGHZ.mermin_ghz_value

/-! ## Cross-reference: the quantum bound `[0, 4]` is the operator-norm ceiling

The eigenvalue cross-reference above shows the GHZ state *attains* `4`. The
benchmark validates the Pan et al. measurement against the *interval* `[0, 4]`,
whose upper endpoint encodes the quantum claim that `4` is the *maximum* the
Mermin parameter can reach — not merely a value some state attains. Sessions
680–692 made that endpoint a kernel theorem: under the L2-operator norm the
Mermin operator has `‖M‖ = 4` exactly (`MerminGHZ.norm_merminOp_eq_four`), the
three-qubit analogue of the CHSH/Tsirelson `‖C‖ = 2√2` ceiling. -/

open scoped Matrix.Norms.L2Operator

/-- **Cross-reference (the ceiling).** The benchmark's quantum Mermin bound
`[0, 4]` — its upper endpoint `4`, the maximum quantum mechanics allows — is the
kernel-checked operator norm of the in-house Mermin operator: `‖M‖ = 4`
(`MerminGHZ.norm_merminOp_eq_four`). This *strengthens*
`mermin_quantum_value_matches_derived` (which shows only that the GHZ state
*attains* `4`): the operator-norm result shows `4` is the maximum over **all**
states — the genuine quantum ceiling. The interval endpoint `4` is therefore
*derived* (`‖M‖`), not asserted from Mermin (1990). -/
theorem mermin_ceiling_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ = (mermin_ghz_qm_ideal.value : ℝ) := by
  have hval : (mermin_ghz_qm_ideal.value : ℝ) = (4 : ℝ) := by
    norm_num [mermin_ghz_qm_ideal]
  rw [hval]
  exact Quantum.MerminGHZ.norm_merminOp_eq_four

/-! ## Cross-reference: the local-realistic ceiling `2` is derived too

The benchmark's third literal, `mermin_ghz_lhv_ceiling.value = 2`, is the bound
every local-hidden-variable theory obeys. It too is now backed by a kernel
theorem rather than asserted from Mermin (1990): for any deterministic local ±1
assignment the Mermin combination is at most `2` (`MerminGHZ.mermin_lhv_le_two`),
and `2` is *attained* (`MerminGHZ.mermin_lhv_attains_two`), so `2` is exactly the
local-realistic maximum. With the quantum ceiling `‖M‖ = 4` above, both endpoints
of the `2`-versus-`4` GHZ gap that this file's falsifier (`lhv_falsified_by_pan`)
turns on are now derived. -/

/-- **Cross-reference (the classical ceiling).** The benchmark's local-realistic
ceiling `mermin_ghz_lhv_ceiling.value = 2` is the sharp maximum of the Mermin
combination over deterministic local ±1 assignments: it bounds every such
assignment (left conjunct, `MerminGHZ.mermin_lhv_le_two`) and is attained (right
conjunct, `MerminGHZ.mermin_lhv_attains_two`). The literal `2` is therefore
*derived*, not asserted from Mermin (1990) — the local-realistic half of the
`2`-vs-`4` GHZ gap. -/
theorem mermin_lhv_ceiling_matches_derived :
    (∀ x₁ x₂ x₃ y₁ y₂ y₃ : ℝ,
        (x₁ = 1 ∨ x₁ = -1) → (x₂ = 1 ∨ x₂ = -1) → (x₃ = 1 ∨ x₃ = -1) →
        (y₁ = 1 ∨ y₁ = -1) → (y₂ = 1 ∨ y₂ = -1) → (y₃ = 1 ∨ y₃ = -1) →
        x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃
          ≤ (mermin_ghz_lhv_ceiling.value : ℝ))
      ∧ (∃ x₁ x₂ x₃ y₁ y₂ y₃ : ℝ,
        (x₁ = 1 ∨ x₁ = -1) ∧ (x₂ = 1 ∨ x₂ = -1) ∧ (x₃ = 1 ∨ x₃ = -1) ∧
        (y₁ = 1 ∨ y₁ = -1) ∧ (y₂ = 1 ∨ y₂ = -1) ∧ (y₃ = 1 ∨ y₃ = -1) ∧
        x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃
          = (mermin_ghz_lhv_ceiling.value : ℝ)) := by
  have hval : (mermin_ghz_lhv_ceiling.value : ℝ) = (2 : ℝ) := by
    norm_num [mermin_ghz_lhv_ceiling]
  rw [hval]
  exact ⟨fun x₁ x₂ x₃ y₁ y₂ y₃ h1 h2 h3 h4 h5 h6 =>
      Quantum.MerminGHZ.mermin_lhv_le_two x₁ x₂ x₃ y₁ y₂ y₃ h1 h2 h3 h4 h5 h6,
    Quantum.MerminGHZ.mermin_lhv_attains_two⟩

/-! ## Cross-reference: the GHZ violation ratio beats CHSH (pass 28)

The file's prose (header + NARRATIVE) claims the GHZ violation factor
`4/2 = 2` is "strictly larger than the CHSH two-party factor `√2`" — until
this pass a comparison stated nowhere in the kernel (no declaration related
`‖merminOp‖` to `‖chshOp‖`). The theorem below kernelizes it over the two
derived operator norms. -/

/-- **The GHZ violation ratio strictly exceeds the CHSH violation ratio
    (pass 28).** Kernelizes the header/NARRATIVE prose "violation factor
    4/2 = 2, strictly larger than the CHSH two-party factor √2":

        ‖M‖ / 2 = 4/2 = 2  >  ‖C‖ / 2 = 2√2/2 = √2 ≈ 1.414.

    **Derived:** both numerators are kernel operator norms — `‖M‖ = 4`
    (`MerminGHZ.norm_merminOp_eq_four`) and `‖C‖ = 2√2`
    (`PauliCHSH.chsh_pauli_norm`); the Mermin denominator is the Measurement
    literal `2`, itself backed by `mermin_lhv_ceiling_matches_derived` (sharp
    max over deterministic ±1 assignments). **Asserted:** the CHSH
    denominator `2` is the standard CHSH local-realistic bound, stated here
    as a literal — the repo has NO deterministic-±1 sharp-max theorem for
    CHSH (BellTest uses `Icc 0 2` literals), so that half of the CHSH ratio
    remains cited (Clauser-Horne-Shimony-Holt 1969), not derived. Flip test:
    any rescale of `merminOp` or `chshOp` normalization (e.g. doubling
    `chshOp` makes its ratio 2√2 > 2 and the inequality FALSE) or drift of
    `mermin_ghz_lhv_ceiling.value` off 2 breaks the compile — the theorem
    locks the cross-file normalization relation between the two operators. -/
theorem mermin_violation_ratio_exceeds_chsh :
    ‖Quantum.MerminGHZ.merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ)
      > ‖Quantum.PauliCHSH.chshOp‖ / 2 := by
  have hval : (mermin_ghz_lhv_ceiling.value : ℝ) = (2 : ℝ) := by
    norm_num [mermin_ghz_lhv_ceiling]
  rw [hval, Quantum.MerminGHZ.norm_merminOp_eq_four, Quantum.PauliCHSH.chsh_pauli_norm]
  -- goal: 4 / 2 > 2 * Real.sqrt 2 / 2, i.e. 2 > √2
  have hs : Real.sqrt 2 < 2 := by
    nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num), Real.sqrt_nonneg 2]
  linarith

/-! ## TestablePrediction instance -/

/-- Phantom type for the Mermin-GHZ test at the Pan et al. measurement. -/
inductive MerminGHZTest : Type

/-- Mermin-GHZ test: the quantum Mermin bound [0, 4] against the Pan et al.
    measurement. -/
noncomputable instance : TestablePrediction MerminGHZTest where
  theoreticalBound := Set.Icc (0 : ℝ) 4
  measurement := mermin_ghz_pan_2000

/-- The Pan et al. measurement is consistent with the quantum Mermin bound. -/
theorem merminGHZTest_consistent :
    TestablePrediction.isConsistent (alpha := MerminGHZTest) := by
  change mermin_ghz_pan_2000.consistentWith (Set.Icc (0 : ℝ) 4)
  apply Measurement.consistentWith_Icc
  · simp [mermin_ghz_pan_2000]; norm_num
  · simp [mermin_ghz_pan_2000]; norm_num

/-! ## TestablePrediction instances: the two theoretical nodes (pass 28)

The Pan et al. measurement is instanced above; the two theoretical
@experiment nodes (quantum ideal M = 4, LHV ceiling M = 2) get their own
scaffold instances, mirroring the SuperDenseCodingTest idiom
(`SDCQuantumMaxTest`). Both bands are the committed dashboard bands. -/

/-- Phantom type for the ideal quantum (GHZ) Mermin value node. -/
inductive MerminGHZQMIdealTest : Type

/-- Phantom type for the local-hidden-variable ceiling node. -/
inductive MerminGHZLHVCeilingTest : Type

/-- Ideal quantum node: M = 4 ± 0 against the quantum Mermin band [0, 4]
    (saturates the upper edge — the value the ‖M‖ = 4 ceiling derives). -/
noncomputable instance : TestablePrediction MerminGHZQMIdealTest where
  theoreticalBound := Set.Icc (0 : ℝ) 4
  measurement := mermin_ghz_qm_ideal

/-- LHV ceiling node: M = 2 ± 0 against the local-realistic band [0, 2]
    (saturates the upper edge — the sharp deterministic-assignment max). -/
noncomputable instance : TestablePrediction MerminGHZLHVCeilingTest where
  theoreticalBound := Set.Icc (0 : ℝ) 2
  measurement := mermin_ghz_lhv_ceiling

/-- The ideal quantum value 4 ± 0 lies in the committed band [0, 4], tight at
    the upper edge: any upward drift of the `mermin_ghz_qm_ideal.value`
    literal breaks this theorem. The value itself is derived, not asserted
    (`mermin_quantum_value_matches_derived`, `mermin_ceiling_matches_derived`);
    this theorem adds only the band-membership scaffold part. -/
theorem merminGHZQMIdealTest_consistent :
    TestablePrediction.isConsistent (alpha := MerminGHZQMIdealTest) := by
  change mermin_ghz_qm_ideal.consistentWith (Set.Icc (0 : ℝ) 4)
  apply Measurement.consistentWith_Icc
  -- zero-uncertainty node: simp alone closes both edges (SDC exact-node idiom)
  · simp [mermin_ghz_qm_ideal]
  · simp [mermin_ghz_qm_ideal]

/-- The LHV ceiling 2 ± 0 lies in the committed band [0, 2], tight at the
    upper edge: any upward drift of the `mermin_ghz_lhv_ceiling.value`
    literal breaks this theorem. The value itself is derived
    (`mermin_lhv_ceiling_matches_derived`); this adds the band-membership
    scaffold part only. -/
theorem merminGHZLHVCeilingTest_consistent :
    TestablePrediction.isConsistent (alpha := MerminGHZLHVCeilingTest) := by
  change mermin_ghz_lhv_ceiling.consistentWith (Set.Icc (0 : ℝ) 2)
  apply Measurement.consistentWith_Icc
  -- zero-uncertainty node: simp alone closes both edges (SDC exact-node idiom)
  · simp [mermin_ghz_lhv_ceiling]
  · simp [mermin_ghz_lhv_ceiling]

/-! ## Type checks -/

#check mermin_ghz_pan_2000
#check mermin_ghz_qm_ideal
#check mermin_ghz_lhv_ceiling
#check mermin_pan_consistent_quantum
#check mermin_pan_central_above_2
#check lhv_interval_falsified
#check lhv_falsified_by_pan
#check mermin_quantum_classical_gap
#check mermin_pan_disjoint_lhv
#check mermin_pan_nine_sigma_derived
#check MerminGHZTest
#check merminGHZTest_consistent
#check MerminGHZQMIdealTest
#check MerminGHZLHVCeilingTest
#check merminGHZQMIdealTest_consistent
#check merminGHZLHVCeilingTest_consistent
#check ghzState_ne_zero
#check mermin_ghz_eigenvalue_unique
#check mermin_quantum_value_matches_derived
#check mermin_ceiling_matches_derived
#check mermin_lhv_ceiling_matches_derived
#check mermin_violation_ratio_exceeds_chsh

-- The benchmark value 4 is now backed by a kernel-checked operator computation.
assert_no_sorry ghzState_ne_zero
assert_no_sorry mermin_ghz_eigenvalue_unique
assert_no_sorry mermin_quantum_value_matches_derived
assert_no_sorry mermin_ceiling_matches_derived
assert_no_sorry mermin_lhv_ceiling_matches_derived
assert_no_sorry mermin_pan_nine_sigma_derived
assert_no_sorry mermin_violation_ratio_exceeds_chsh

/-- **Cross-reference bundle (s889, X5).** The Pan et al. central value exceeds
    the local-realistic ceiling (datum, `mermin_pan_central_above_2`) AND the
    operator identity behind the all-versus-nothing argument,
    `XYY · YXY · YYX = −XXX` (`MerminGHZ.mermin_all_versus_nothing`), holds —
    the theorem that makes a single-shot contradiction with local realism
    possible, now reachable from the datum. A pure bundle of existing theorems. -/
theorem pan_witnesses_all_versus_nothing :
    (mermin_ghz_pan_2000.value : ℝ) > 2 ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY * Quantum.MerminGHZ.YYX =
      -Quantum.MerminGHZ.XXX :=
  ⟨mermin_pan_central_above_2, Quantum.MerminGHZ.mermin_all_versus_nothing⟩

#check pan_witnesses_all_versus_nothing
assert_no_sorry pan_witnesses_all_versus_nothing

/-- **Derived GHZ four-observable stabilizer decomposition and Pan consistency.**
    (1) `XYY`, `YXY`, and `YYX` each stabilize `ghzState` (`+1` eigenvalue) while `XXX`
    flips `ghzState` to `-ghzState`;
    (2) their product satisfies `XYY * YXY * YYX * XXX = -1` (`mermin_product_eq_neg_one`);
    (3) any scalar `c` with `merminOp *ᵥ ghzState = c • ghzState` equals
    `(mermin_ghz_qm_ideal.value : ℂ)`, and `mermin_ghz_pan_2000` is consistent with
    `Set.Icc 0 ‖Quantum.MerminGHZ.merminOp‖`. -/
theorem mermin_ghz_stabilizer_decomp_matches_derived :
    Quantum.MerminGHZ.XYY *ᵥ Quantum.MerminGHZ.ghzState = Quantum.MerminGHZ.ghzState ∧
    Quantum.MerminGHZ.YXY *ᵥ Quantum.MerminGHZ.ghzState = Quantum.MerminGHZ.ghzState ∧
    Quantum.MerminGHZ.YYX *ᵥ Quantum.MerminGHZ.ghzState = Quantum.MerminGHZ.ghzState ∧
    Quantum.MerminGHZ.XXX *ᵥ Quantum.MerminGHZ.ghzState = -Quantum.MerminGHZ.ghzState ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY *
      Quantum.MerminGHZ.YYX * Quantum.MerminGHZ.XXX = -1 ∧
    (∀ c : ℂ, Quantum.MerminGHZ.merminOp *ᵥ Quantum.MerminGHZ.ghzState =
      c • Quantum.MerminGHZ.ghzState → c = (mermin_ghz_qm_ideal.value : ℂ)) ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc 0 ‖Quantum.MerminGHZ.merminOp‖) := by
  refine ⟨Quantum.MerminGHZ.XYY_mulVec_ghz,
    Quantum.MerminGHZ.YXY_mulVec_ghz,
    Quantum.MerminGHZ.YYX_mulVec_ghz,
    Quantum.MerminGHZ.XXX_mulVec_ghz,
    Quantum.MerminGHZ.mermin_product_eq_neg_one, ?_, ?_⟩
  · intro c hc
    have h4 := mermin_ghz_eigenvalue_unique c hc
    rw [h4]
    norm_num [mermin_ghz_qm_ideal]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact mermin_pan_consistent_quantum

/-- **Derived quantum-classical operator gap, CHSH violation ratio, and 9σ Pan bracket.**
    (1) `‖merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ) = 2` — the operator-norm quantum
    ceiling exceeds the local-realistic ceiling by `2`;
    (2) `‖merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ) > ‖chshOp‖ / 2` — the GHZ
    violation ratio strictly exceeds the CHSH Tsirelson ratio (`mermin_violation_ratio_exceeds_chsh`);
    (3) the Pan et al. 2000 excess `(mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ)`
    lies strictly between `9σ` and `10σ` (`mermin_pan_nine_sigma_derived`), and the full 1σ interval
    lies inside `Set.Ioc (mermin_ghz_lhv_ceiling.value : ℝ) ‖merminOp‖`. -/
theorem mermin_ghz_pan_gap_and_ratio_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ) = 2 ∧
    ‖Quantum.MerminGHZ.merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ) >
      ‖Quantum.PauliCHSH.chshOp‖ / 2 ∧
    9 * (mermin_ghz_pan_2000.uncertainty : ℝ) <
      (mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ) ∧
    (mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ) <
      10 * (mermin_ghz_pan_2000.uncertainty : ℝ) ∧
    mermin_ghz_pan_2000.consistentWith
      (Set.Ioc (mermin_ghz_lhv_ceiling.value : ℝ) ‖Quantum.MerminGHZ.merminOp‖) := by
  refine ⟨?_, mermin_violation_ratio_exceeds_chsh,
    mermin_pan_nine_sigma_derived.1, mermin_pan_nine_sigma_derived.2, ?_⟩
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    norm_num [mermin_ghz_lhv_ceiling]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    intro v hv
    norm_num [Measurement.interval, mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling] at hv ⊢
    exact ⟨by linarith [hv.1], by linarith [hv.2]⟩

#check mermin_ghz_stabilizer_decomp_matches_derived
#check mermin_ghz_pan_gap_and_ratio_matches_derived

/-- **Derived joint-measurability commutation algebra, involutions, and three-node consistency.**
    (1) the four three-qubit Mermin observables `XYY, YXY, YYX, XXX` pairwise commute and
    square to `1`;
    (2) the operator norm is sandwiched at the ideal quantum benchmark value:
    `‖merminOp‖ ≤ (mermin_ghz_qm_ideal.value : ℝ) ∧ (mermin_ghz_qm_ideal.value : ℝ) ≤ ‖merminOp‖`;
    (3) all three `TestablePrediction` instances (`MerminGHZTest`, `MerminGHZQMIdealTest`,
    `MerminGHZLHVCeilingTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_ghz_commuting_involutions_and_bounds_matches_derived :
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.YXY ∧
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.YYX ∧
    Commute Quantum.MerminGHZ.YXY Quantum.MerminGHZ.YYX ∧
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.XXX ∧
    Commute Quantum.MerminGHZ.YXY Quantum.MerminGHZ.XXX ∧
    Commute Quantum.MerminGHZ.YYX Quantum.MerminGHZ.XXX ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.XYY = 1 ∧
    Quantum.MerminGHZ.YXY * Quantum.MerminGHZ.YXY = 1 ∧
    Quantum.MerminGHZ.YYX * Quantum.MerminGHZ.YYX = 1 ∧
    Quantum.MerminGHZ.XXX * Quantum.MerminGHZ.XXX = 1 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ≤ (mermin_ghz_qm_ideal.value : ℝ) ∧
    (mermin_ghz_qm_ideal.value : ℝ) ≤ ‖Quantum.MerminGHZ.merminOp‖ ∧
    TestablePrediction.isConsistent (alpha := MerminGHZTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZQMIdealTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZLHVCeilingTest) := by
  have hval : (mermin_ghz_qm_ideal.value : ℝ) = 4 := by
    norm_num [mermin_ghz_qm_ideal]
  refine ⟨Quantum.MerminGHZ.XYY_YXY_commute,
    Quantum.MerminGHZ.XYY_YYX_commute,
    Quantum.MerminGHZ.YXY_YYX_commute,
    Quantum.MerminGHZ.XYY_XXX_commute,
    Quantum.MerminGHZ.YXY_XXX_commute,
    Quantum.MerminGHZ.YYX_XXX_commute,
    Quantum.MerminGHZ.XYY_sq,
    Quantum.MerminGHZ.YXY_sq,
    Quantum.MerminGHZ.YYX_sq,
    Quantum.MerminGHZ.XXX_sq, ?_, ?_,
    merminGHZTest_consistent,
    merminGHZQMIdealTest_consistent,
    merminGHZLHVCeilingTest_consistent⟩
  · rw [hval]; exact Quantum.MerminGHZ.norm_merminOp_le_four
  · rw [hval]; exact Quantum.MerminGHZ.four_le_norm_merminOp

/-- **Derived two-sided deterministic LHV bound and Pan 1σ margins from both walls.**
    (1) for every deterministic ±1 assignment `x₁, x₂, x₃, y₁, y₂, y₃ ∈ {1, -1}`,
    `|x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃| ≤ (mermin_ghz_lhv_ceiling.value : ℝ)`;
    (2) the Pan et al. 2000 1σ lower edge exceeds `(mermin_ghz_lhv_ceiling.value : ℝ)` by
    `74 / 100`, while the 1σ upper edge has headroom `108 / 100` below `‖merminOp‖`;
    (3) `mermin_ghz_pan_2000` is disjoint from `mermin_ghz_lhv_ceiling`. -/
theorem mermin_ghz_two_sided_lhv_and_pan_headroom_matches_derived :
    (∀ x₁ x₂ x₃ y₁ y₂ y₃ : ℝ,
      (x₁ = 1 ∨ x₁ = -1) → (x₂ = 1 ∨ x₂ = -1) → (x₃ = 1 ∨ x₃ = -1) →
      (y₁ = 1 ∨ y₁ = -1) → (y₂ = 1 ∨ y₂ = -1) → (y₃ = 1 ∨ y₃ = -1) →
      |x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃| ≤
        (mermin_ghz_lhv_ceiling.value : ℝ)) ∧
    (mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty -
      (mermin_ghz_lhv_ceiling.value : ℝ) = 74 / 100 ∧
    ‖Quantum.MerminGHZ.merminOp‖ -
      ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) = 108 / 100 ∧
    mermin_ghz_pan_2000.disjointFrom mermin_ghz_lhv_ceiling := by
  refine ⟨?_, by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling], ?_,
    mermin_pan_disjoint_lhv⟩
  · intro x₁ x₂ x₃ y₁ y₂ y₃ h1 h2 h3 h4 h5 h6
    have hval : (mermin_ghz_lhv_ceiling.value : ℝ) = 2 := by
      norm_num [mermin_ghz_lhv_ceiling]
    rw [hval]
    exact abs_le.mpr
      ⟨Quantum.MerminGHZ.mermin_lhv_neg_two_le x₁ x₂ x₃ y₁ y₂ y₃ h1 h2 h3 h4 h5 h6,
        Quantum.MerminGHZ.mermin_lhv_le_two x₁ x₂ x₃ y₁ y₂ y₃ h1 h2 h3 h4 h5 h6⟩
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    norm_num [mermin_ghz_pan_2000]

/-- **Derived Hermiticity/self-adjointness of the four Mermin observables and Pan GHZ visibility ratio.**
    (1) all four three-qubit Mermin observables are Hermitian and self-adjoint
    (`XYY_isHermitian`, `YXY_isHermitian`, `YYX_isHermitian`, `XXX_isHermitian`,
    `XYY_isSelfAdjoint`, `YXY_isSelfAdjoint`, `YYX_isSelfAdjoint`, `XXX_isSelfAdjoint`);
    (2) the Pan et al. 2000 GHZ visibility ratio `(mermin_ghz_pan_2000.value : ℝ) / ‖merminOp‖ = 283 / 400`
    exceeds the classical visibility threshold `(mermin_ghz_lhv_ceiling.value : ℝ) / ‖merminOp‖ = 1 / 2`
    by `83 / 400`;
    (3) `mermin_ghz_pan_2000` satisfies a tight bilateral `.consistentWith` check on `[274/100, 292/100]`
    and is disjoint from `mermin_ghz_qm_ideal`. -/
theorem mermin_ghz_hermitian_observables_and_visibility_matches_derived :
    (Quantum.MerminGHZ.XYY.IsHermitian ∧
     Quantum.MerminGHZ.YXY.IsHermitian ∧
     Quantum.MerminGHZ.YYX.IsHermitian ∧
     Quantum.MerminGHZ.XXX.IsHermitian ∧
     IsSelfAdjoint Quantum.MerminGHZ.XYY ∧
     IsSelfAdjoint Quantum.MerminGHZ.YXY ∧
     IsSelfAdjoint Quantum.MerminGHZ.YYX ∧
     IsSelfAdjoint Quantum.MerminGHZ.XXX) ∧
    (mermin_ghz_lhv_ceiling.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ = 1 / 2 ∧
    (mermin_ghz_pan_2000.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ = 283 / 400 ∧
    (mermin_ghz_pan_2000.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ -
      (mermin_ghz_lhv_ceiling.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ = 83 / 400 ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc (274 / 100 : ℝ) (292 / 100)) ∧
    mermin_ghz_pan_2000.disjointFrom mermin_ghz_qm_ideal := by
  refine ⟨⟨Quantum.MerminGHZ.XYY_isHermitian,
    Quantum.MerminGHZ.YXY_isHermitian,
    Quantum.MerminGHZ.YYX_isHermitian,
    Quantum.MerminGHZ.XXX_isHermitian,
    Quantum.MerminGHZ.XYY_isSelfAdjoint,
    Quantum.MerminGHZ.YXY_isSelfAdjoint,
    Quantum.MerminGHZ.YYX_isSelfAdjoint,
    Quantum.MerminGHZ.XXX_isSelfAdjoint⟩, ?_, ?_, ?_, ?_,
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [mermin_ghz_pan_2000, mermin_ghz_qm_ideal])⟩
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_lhv_ceiling]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling]
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000]) (by norm_num [mermin_ghz_pan_2000])

open scoped Kronecker in
/-- **Derived all-versus-nothing operator identity, Bell-singlet eigenvalue, and quantum-classical ratio.**
    (1) the Mermin all-versus-nothing operator identity `XYY * YXY * YYX = -XXX`
    (`mermin_all_versus_nothing`) and four-observable product `XYY * YXY * YYX * XXX = -1`
    (`mermin_product_eq_neg_one`) hold;
    (2) the two-qubit singlet satisfies `(pauliZ ⊗ₖ pauliZ).mulVec singlet = (-1 : ℂ) • singlet`
    (`ZZ_mulVec_singlet`) and the four Bell basis vectors are pairwise orthogonal
    (`bell_basis_pairwise_orthogonal`);
    (3) the derived quantum-to-classical ceiling ratio is
    `‖merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ) = 2`, and `mermin_ghz_pan_2000` is consistent with
    `Set.Icc (mermin_ghz_lhv_ceiling.value : ℝ) (mermin_ghz_qm_ideal.value : ℝ)`. -/
theorem mermin_ghz_all_vs_nothing_and_bell_singlet_matches_derived :
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY * Quantum.MerminGHZ.YYX =
      -Quantum.MerminGHZ.XXX ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY *
      Quantum.MerminGHZ.YYX * Quantum.MerminGHZ.XXX = -1 ∧
    (Quantum.Pauli.σZ ⊗ₖ Quantum.Pauli.σZ) *ᵥ
      Quantum.MerminGHZ.singletState = (-1 : ℂ) • Quantum.MerminGHZ.singletState ∧
    ((star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPsiPlus = 0 ∧
     (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
     (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
     (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
     (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
     (star Quantum.MerminGHZ.bellPhiMinus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0) ∧
    ‖Quantum.MerminGHZ.merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ) = 2 ∧
    mermin_ghz_pan_2000.consistentWith
      (Set.Icc (mermin_ghz_lhv_ceiling.value : ℝ) (mermin_ghz_qm_ideal.value : ℝ)) := by
  refine ⟨Quantum.MerminGHZ.mermin_all_versus_nothing,
    Quantum.MerminGHZ.mermin_product_eq_neg_one,
    Quantum.MerminGHZ.ZZ_mulVec_singlet,
    Quantum.MerminGHZ.bell_basis_pairwise_orthogonal, ?_, ?_⟩
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_lhv_ceiling]
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling])
      (by norm_num [mermin_ghz_pan_2000, mermin_ghz_qm_ideal])

/-- **Derived squared Mermin-to-CHSH operator-norm doubling (`16 = 2 × 8`) and Pan squared-margin bounds
    (`mermin_ghz_squared_ceiling_and_chsh_sq_gap_matches_derived`):**
    (1) `‖merminOp‖ ^ 2 = 2 * ‖chshOp‖ ^ 2` (`16 = 2 * 8`) and
    `‖merminOp‖ ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2 = 12`;
    (2) the Pan et al. 2000 1σ lower edge squared exceeds `(mermin_ghz_lhv_ceiling.value : ℝ) ^ 2 = 4`
    by `8769 / 2500`, while the 1σ upper edge squared has headroom `18684 / 2500 = 4671 / 625` below
    `‖merminOp‖ ^ 2 = 16`;
    (3) `mermin_ghz_pan_2000`, `mermin_ghz_qm_ideal`, and `mermin_ghz_lhv_ceiling` satisfy tight
    bilateral `.consistentWith` witnesses. -/
theorem mermin_ghz_squared_ceiling_and_chsh_sq_gap_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ ^ 2 = 2 * ‖Quantum.PauliCHSH.chshOp‖ ^ 2 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2 = 12 ∧
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 -
      (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2 = 8769 / 2500 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 2 -
      ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 = 4671 / 625 ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc (274 / 100 : ℝ) (292 / 100)) ∧
    mermin_ghz_qm_ideal.consistentWith (Set.Icc (4 : ℝ) 4) ∧
    mermin_ghz_lhv_ceiling.consistentWith (Set.Icc (2 : ℝ) 2) := by
  have hchsh_sq : ‖Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 := by
    rw [Quantum.PauliCHSH.chsh_pauli_norm]
    have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    nlinarith [h2]
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_sq]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_lhv_ceiling],
    by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000]) (by norm_num [mermin_ghz_pan_2000]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_qm_ideal]) (by norm_num [mermin_ghz_qm_ideal]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_lhv_ceiling]) (by norm_num [mermin_ghz_lhv_ceiling])⟩

/-- **Derived GHZ eigenvalue uniqueness iff, normalized 1σ visibility endpoints, and ceiling disjointness
    (`mermin_ghz_normalized_visibility_window_and_unique_eigenvalue_matches_derived`):**
    (1) `ghzState ≠ 0` (`ghzState_ne_zero`) and for every `c : ℂ`,
    `merminOp *ᵥ ghzState = c • ghzState ↔ c = (mermin_ghz_qm_ideal.value : ℂ)`;
    (2) the Pan et al. 2000 1σ visibility endpoints normalized by `‖merminOp‖` equal `137 / 200`
    and `73 / 100`, strictly above the classical threshold `(mermin_ghz_lhv_ceiling.value : ℝ) / ‖merminOp‖ = 1 / 2`
    by `37 / 200` and below `1` by `27 / 100`;
    (3) `mermin_ghz_lhv_ceiling.disjointFrom mermin_ghz_qm_ideal` and `mermin_ghz_pan_2000` is consistent
    with `Set.Icc (mermin_ghz_lhv_ceiling.value : ℝ) ‖merminOp‖`. -/
theorem mermin_ghz_normalized_visibility_window_and_unique_eigenvalue_matches_derived :
    Quantum.MerminGHZ.ghzState ≠ 0 ∧
    (∀ c : ℂ,
      Quantum.MerminGHZ.merminOp *ᵥ Quantum.MerminGHZ.ghzState =
        c • Quantum.MerminGHZ.ghzState ↔ c = (mermin_ghz_qm_ideal.value : ℂ)) ∧
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 137 / 200 ∧
    ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 73 / 100 ∧
    mermin_ghz_lhv_ceiling.disjointFrom mermin_ghz_qm_ideal ∧
    mermin_ghz_pan_2000.consistentWith
      (Set.Icc (mermin_ghz_lhv_ceiling.value : ℝ) ‖Quantum.MerminGHZ.merminOp‖) := by
  refine ⟨ghzState_ne_zero, ?_,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [mermin_ghz_lhv_ceiling, mermin_ghz_qm_ideal]),
    ?_⟩
  · intro c
    constructor
    · intro hc
      have h4 := mermin_ghz_eigenvalue_unique c hc
      rw [h4]
      norm_num [mermin_ghz_qm_ideal]
    · rintro rfl
      exact mermin_quantum_value_matches_derived
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling])
      (by norm_num [mermin_ghz_pan_2000])

/-- **Derived normalized quantum-corridor fraction (`83/200`), 1σ corridor endpoints, and `83/9`-sigma significance
    (`mermin_ghz_normalized_corridor_fraction_and_sigma_significance_matches_derived`):**
    (1) relative to the quantum-over-classical corridor width `‖merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ) = 2`,
    the Pan et al. 2000 central quantum-advantage fraction is `83 / 200`, with 1σ normalized endpoints
    `37 / 100` and `23 / 50`;
    (2) the exact Pan et al. 2000 LHV-violation significance is
    `((mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ)) / mermin_ghz_pan_2000.uncertainty = 83 / 9`,
    and the 1σ lower-edge significance is `74 / 9`;
    (3) `mermin_ghz_pan_2000`, `mermin_ghz_qm_ideal`, and `mermin_ghz_lhv_ceiling` satisfy tight
    bilateral `.consistentWith` witnesses. -/
theorem mermin_ghz_normalized_corridor_fraction_and_sigma_significance_matches_derived :
    ((mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ)) /
      (‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ)) = 83 / 200 ∧
    (((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) -
      (mermin_ghz_lhv_ceiling.value : ℝ)) /
      (‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ)) = 37 / 100 ∧
    (((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) -
      (mermin_ghz_lhv_ceiling.value : ℝ)) /
      (‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_lhv_ceiling.value : ℝ)) = 23 / 50 ∧
    ((mermin_ghz_pan_2000.value : ℝ) - (mermin_ghz_lhv_ceiling.value : ℝ)) /
      mermin_ghz_pan_2000.uncertainty = 83 / 9 ∧
    (((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) -
      (mermin_ghz_lhv_ceiling.value : ℝ)) / mermin_ghz_pan_2000.uncertainty = 74 / 9 ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc (274 / 100 : ℝ) (292 / 100)) ∧
    mermin_ghz_qm_ideal.consistentWith (Set.Icc (4 : ℝ) 4) ∧
    mermin_ghz_lhv_ceiling.consistentWith (Set.Icc (2 : ℝ) 2) := by
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000]) (by norm_num [mermin_ghz_pan_2000]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_qm_ideal]) (by norm_num [mermin_ghz_qm_ideal]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_lhv_ceiling]) (by norm_num [mermin_ghz_lhv_ceiling])⟩

/-- **Derived fourth-power Mermin-to-CHSH operator-norm quadrupling (`256 = 4 × 64`) and squared-corridor fraction
    (`mermin_ghz_fourth_power_chsh_ratio_and_squared_corridor_matches_derived`):**
    (1) `‖merminOp‖ ^ 4 = 4 * ‖chshOp‖ ^ 4` (`256 = 4 * 64`) and the squared quantum-to-classical
    ceiling ratio satisfies `(‖merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ)) ^ 2 = 2 * (‖chshOp‖ / 2) ^ 2`;
    (2) the normalized squared Pan et al. 2000 excess inside the `[4, 16]` squared Mermin corridor equals
    `((mermin_ghz_pan_2000.value : ℝ) ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) / (‖merminOp‖ ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) = 13363 / 40000`;
    (3) all three `TestablePrediction` instances (`MerminGHZTest`, `MerminGHZQMIdealTest`,
    `MerminGHZLHVCeilingTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_ghz_fourth_power_chsh_ratio_and_squared_corridor_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ ^ 4 = 4 * ‖Quantum.PauliCHSH.chshOp‖ ^ 4 ∧
    (‖Quantum.MerminGHZ.merminOp‖ / (mermin_ghz_lhv_ceiling.value : ℝ)) ^ 2 =
      2 * (‖Quantum.PauliCHSH.chshOp‖ / 2) ^ 2 ∧
    ((mermin_ghz_pan_2000.value : ℝ) ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) /
      (‖Quantum.MerminGHZ.merminOp‖ ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) =
      13363 / 40000 ∧
    TestablePrediction.isConsistent (alpha := MerminGHZTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZQMIdealTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZLHVCeilingTest) := by
  have hchsh_sq : ‖Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 := by
    rw [Quantum.PauliCHSH.chsh_pauli_norm]
    have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    nlinarith [h2]
  have hchsh_pow4 : ‖Quantum.PauliCHSH.chshOp‖ ^ 4 = 64 := by
    calc ‖Quantum.PauliCHSH.chshOp‖ ^ 4 = (‖Quantum.PauliCHSH.chshOp‖ ^ 2) ^ 2 := by ring
      _ = 64 := by rw [hchsh_sq]; norm_num
  have hchsh_norm2 : (‖Quantum.PauliCHSH.chshOp‖ / 2) ^ 2 = 2 := by
    calc (‖Quantum.PauliCHSH.chshOp‖ / 2) ^ 2 = ‖Quantum.PauliCHSH.chshOp‖ ^ 2 / 4 := by ring
      _ = 2 := by rw [hchsh_sq]; norm_num
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_pow4]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_norm2]; norm_num [mermin_ghz_lhv_ceiling],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    merminGHZTest_consistent,
    merminGHZQMIdealTest_consistent,
    merminGHZLHVCeilingTest_consistent⟩

/-- **Derived Pan et al. 2000 1σ GHZ visibility endpoints, width, and headroom-to-violation ratio
    (`mermin_ghz_pan_1sigma_visibility_corridor_and_headroom_ratio_matches_derived`):**
    (1) under normalization by `‖merminOp‖ = 4`, the 1σ visibility endpoints of `mermin_ghz_pan_2000`
    evaluate to `137 / 200` and `73 / 100`, with 1σ visibility width `9 / 200`;
    (2) the ratio of the quantum ceiling headroom `‖merminOp‖ - mermin_ghz_pan_2000.value = 117 / 100`
    to the LHV violation excess `mermin_ghz_pan_2000.value - mermin_ghz_lhv_ceiling.value = 83 / 100`
    equals `117 / 83`, and their sum reconstructs `‖merminOp‖ - mermin_ghz_lhv_ceiling.value = 2`;
    (3) `mermin_ghz_lhv_ceiling`, `mermin_ghz_pan_2000`, and `mermin_ghz_qm_ideal` are pairwise disjoint
    and `mermin_ghz_pan_2000` satisfies its tight bilateral `.consistentWith` bound. -/
theorem mermin_ghz_pan_1sigma_visibility_corridor_and_headroom_ratio_matches_derived :
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 137 / 200 ∧
    ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 73 / 100 ∧
    (2 * (mermin_ghz_pan_2000.uncertainty : ℝ)) / ‖Quantum.MerminGHZ.merminOp‖ = 9 / 200 ∧
    (‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_pan_2000.value : ℝ)) /
      ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_lhv_ceiling.value) = 117 / 83 ∧
    (‖Quantum.MerminGHZ.merminOp‖ - (mermin_ghz_pan_2000.value : ℝ)) +
      ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_lhv_ceiling.value) = 2 ∧
    mermin_ghz_lhv_ceiling.disjointFrom mermin_ghz_pan_2000 ∧
    mermin_ghz_pan_2000.disjointFrom mermin_ghz_qm_ideal ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc (274 / 100 : ℝ) (292 / 100)) :=
  ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [mermin_ghz_lhv_ceiling, mermin_ghz_pan_2000]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [mermin_ghz_pan_2000, mermin_ghz_qm_ideal]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [mermin_ghz_pan_2000]) (by norm_num [mermin_ghz_pan_2000])⟩

/-- **Derived Mermin-to-CHSH squared corridor ratio `3`, Pan 1σ product identity, and squared 1σ corridor containment
    (`mermin_ghz_squared_1sigma_bounds_and_chsh_excess_ratio_matches_derived`):**
    (1) the ratio of the squared Mermin corridor width `‖merminOp‖ ^ 2 - mermin_ghz_lhv_ceiling.value ^ 2` (`12`)
    to the squared CHSH corridor width `‖chshOp‖ ^ 2 - 2 ^ 2` (`4`) equals `3`;
    (2) the product of the 1σ endpoints of `mermin_ghz_pan_2000` equals `10001 / 1250`, and both squared
    1σ endpoints `((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 = 18769 / 2500`
    and `((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 = 21316 / 2500` lie in
    `Set.Ioo ((mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) (‖merminOp‖ ^ 2)`;
    (3) all three `TestablePrediction` instances (`MerminGHZTest`, `MerminGHZQMIdealTest`,
    `MerminGHZLHVCeilingTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_ghz_squared_1sigma_bounds_and_chsh_excess_ratio_matches_derived :
    (‖Quantum.MerminGHZ.merminOp‖ ^ 2 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) /
      (‖Quantum.PauliCHSH.chshOp‖ ^ 2 - 2 ^ 2) = 3 ∧
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) *
      ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) = 10001 / 1250 ∧
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 = 18769 / 2500 ∧
    ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 = 21316 / 2500 ∧
    ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 ∈
      Set.Ioo ((mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) (‖Quantum.MerminGHZ.merminOp‖ ^ 2) ∧
    ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 ∈
      Set.Ioo ((mermin_ghz_lhv_ceiling.value : ℝ) ^ 2) (‖Quantum.MerminGHZ.merminOp‖ ^ 2) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZQMIdealTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZLHVCeilingTest) := by
  have hchsh_sq : ‖Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 := by
    rw [Quantum.PauliCHSH.chsh_pauli_norm]
    have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    nlinarith [h2]
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_sq]; norm_num [mermin_ghz_lhv_ceiling],
    by norm_num [mermin_ghz_pan_2000],
    by norm_num [mermin_ghz_pan_2000],
    by norm_num [mermin_ghz_pan_2000],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, Set.mem_Ioo]; constructor <;> norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, Set.mem_Ioo]; constructor <;> norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
    merminGHZTest_consistent,
    merminGHZQMIdealTest_consistent,
    merminGHZLHVCeilingTest_consistent⟩

/-- **Derived Mermin-to-CHSH sixth-power ceiling ratio `8`, sixth-power corridor ratio `9`, and Pan 1σ squared span
    (`mermin_ghz_sixth_power_matches_derived`):**
    (1) `‖merminOp‖ ^ 6 = 4096` and `‖chshOp‖ ^ 6 = 512`, with ceiling ratio `‖merminOp‖ ^ 6 / ‖chshOp‖ ^ 6 = 8`
    and sixth-power corridor ratio `(‖merminOp‖ ^ 6 - mermin_ghz_lhv_ceiling.value ^ 6) / (‖chshOp‖ ^ 6 - 2 ^ 6) = 9`;
    (2) the Pan et al. 2000 1σ squared-endpoint span equals `((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 - ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 = 2547 / 2500`;
    (3) `mermin_ghz_pan_2000` and `mermin_ghz_qm_ideal` satisfy tight bilateral `.consistentWith` bounds. -/
theorem mermin_ghz_sixth_power_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ ^ 6 = 4096 ∧
    ‖Quantum.PauliCHSH.chshOp‖ ^ 6 = 512 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 6 / ‖Quantum.PauliCHSH.chshOp‖ ^ 6 = 8 ∧
    (‖Quantum.MerminGHZ.merminOp‖ ^ 6 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 6) /
      (‖Quantum.PauliCHSH.chshOp‖ ^ 6 - 2 ^ 6) = 9 ∧
    ((mermin_ghz_pan_2000.value : ℝ) + mermin_ghz_pan_2000.uncertainty) ^ 2 -
      ((mermin_ghz_pan_2000.value : ℝ) - mermin_ghz_pan_2000.uncertainty) ^ 2 = 2547 / 2500 ∧
    mermin_ghz_pan_2000.consistentWith (Set.Icc (274 / 100 : ℝ) (292 / 100)) ∧
    mermin_ghz_qm_ideal.consistentWith (Set.Icc (4 : ℝ) 4) := by
  have hchsh_sq : ‖Quantum.PauliCHSH.chshOp‖ ^ 2 = 8 := by
    rw [Quantum.PauliCHSH.chsh_pauli_norm]
    have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    nlinarith [h2]
  have hchsh_6 : ‖Quantum.PauliCHSH.chshOp‖ ^ 6 = 512 := by
    linear_combination (‖Quantum.PauliCHSH.chshOp‖ ^ 4 + 8 * ‖Quantum.PauliCHSH.chshOp‖ ^ 2 + 64) * hchsh_sq
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num,
    hchsh_6,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_6]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hchsh_6]; norm_num [mermin_ghz_lhv_ceiling],
    by norm_num [mermin_ghz_pan_2000],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_pan_2000]) (by norm_num [mermin_ghz_pan_2000]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [mermin_ghz_qm_ideal]) (by norm_num [mermin_ghz_qm_ideal])⟩

/-- **Derived cubic Mermin corridor `[8, 64]` of width `56`, Pan cubic excess fraction, and consistency
    (`mermin_ghz_cubic_corridor_matches_derived`):**
    (1) the cubic Mermin corridor width `‖merminOp‖ ^ 3 - mermin_ghz_lhv_ceiling.value ^ 3` equals `56`;
    (2) `(mermin_ghz_pan_2000.value : ℝ) ^ 3 = 22665187 / 1000000 ∈ Set.Ioo (mermin_ghz_lhv_ceiling.value ^ 3) (‖merminOp‖ ^ 3)`,
    with normalized cubic excess fraction `14665187 / 56000000`;
    (3) all three `TestablePrediction` instances (`MerminGHZTest`, `MerminGHZQMIdealTest`,
    `MerminGHZLHVCeilingTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_ghz_cubic_corridor_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ ^ 3 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 3 = 56 ∧
    (mermin_ghz_pan_2000.value : ℝ) ^ 3 = 22665187 / 1000000 ∧
    ((mermin_ghz_pan_2000.value : ℝ) ^ 3 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 3) /
      (‖Quantum.MerminGHZ.merminOp‖ ^ 3 - (mermin_ghz_lhv_ceiling.value : ℝ) ^ 3) =
      14665187 / 56000000 ∧
    (mermin_ghz_pan_2000.value : ℝ) ^ 3 ∈
      Set.Ioo ((mermin_ghz_lhv_ceiling.value : ℝ) ^ 3) (‖Quantum.MerminGHZ.merminOp‖ ^ 3) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZQMIdealTest) ∧
    TestablePrediction.isConsistent (alpha := MerminGHZLHVCeilingTest) :=
  ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_lhv_ceiling],
   by norm_num [mermin_ghz_pan_2000],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
   by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, Set.mem_Ioo]; constructor <;> norm_num [mermin_ghz_pan_2000, mermin_ghz_lhv_ceiling],
   merminGHZTest_consistent,
   merminGHZQMIdealTest_consistent,
   merminGHZLHVCeilingTest_consistent⟩

#check mermin_ghz_commuting_involutions_and_bounds_matches_derived
#check mermin_ghz_two_sided_lhv_and_pan_headroom_matches_derived
#check mermin_ghz_hermitian_observables_and_visibility_matches_derived
#check mermin_ghz_all_vs_nothing_and_bell_singlet_matches_derived
#check mermin_ghz_squared_ceiling_and_chsh_sq_gap_matches_derived
#check mermin_ghz_normalized_visibility_window_and_unique_eigenvalue_matches_derived
#check mermin_ghz_normalized_corridor_fraction_and_sigma_significance_matches_derived
#check mermin_ghz_fourth_power_chsh_ratio_and_squared_corridor_matches_derived
#check mermin_ghz_pan_1sigma_visibility_corridor_and_headroom_ratio_matches_derived
#check mermin_ghz_squared_1sigma_bounds_and_chsh_excess_ratio_matches_derived
#check mermin_ghz_sixth_power_matches_derived
#check mermin_ghz_cubic_corridor_matches_derived
assert_no_sorry mermin_ghz_stabilizer_decomp_matches_derived
assert_no_sorry mermin_ghz_pan_gap_and_ratio_matches_derived
assert_no_sorry mermin_ghz_commuting_involutions_and_bounds_matches_derived
assert_no_sorry mermin_ghz_two_sided_lhv_and_pan_headroom_matches_derived
assert_no_sorry mermin_ghz_hermitian_observables_and_visibility_matches_derived
assert_no_sorry mermin_ghz_all_vs_nothing_and_bell_singlet_matches_derived
assert_no_sorry mermin_ghz_squared_ceiling_and_chsh_sq_gap_matches_derived
assert_no_sorry mermin_ghz_normalized_visibility_window_and_unique_eigenvalue_matches_derived
assert_no_sorry mermin_ghz_normalized_corridor_fraction_and_sigma_significance_matches_derived
assert_no_sorry mermin_ghz_fourth_power_chsh_ratio_and_squared_corridor_matches_derived
assert_no_sorry mermin_ghz_pan_1sigma_visibility_corridor_and_headroom_ratio_matches_derived
assert_no_sorry mermin_ghz_squared_1sigma_bounds_and_chsh_excess_ratio_matches_derived
assert_no_sorry mermin_ghz_sixth_power_matches_derived
assert_no_sorry mermin_ghz_cubic_corridor_matches_derived
assert_pure_kernel mermin_ghz_stabilizer_decomp_matches_derived
assert_pure_kernel mermin_ghz_pan_gap_and_ratio_matches_derived
assert_pure_kernel mermin_ghz_commuting_involutions_and_bounds_matches_derived
assert_pure_kernel mermin_ghz_two_sided_lhv_and_pan_headroom_matches_derived
assert_pure_kernel mermin_ghz_hermitian_observables_and_visibility_matches_derived
assert_pure_kernel mermin_ghz_all_vs_nothing_and_bell_singlet_matches_derived
assert_pure_kernel mermin_ghz_squared_ceiling_and_chsh_sq_gap_matches_derived
assert_pure_kernel mermin_ghz_normalized_visibility_window_and_unique_eigenvalue_matches_derived
assert_pure_kernel mermin_ghz_normalized_corridor_fraction_and_sigma_significance_matches_derived
assert_pure_kernel mermin_ghz_fourth_power_chsh_ratio_and_squared_corridor_matches_derived
assert_pure_kernel mermin_ghz_pan_1sigma_visibility_corridor_and_headroom_ratio_matches_derived
assert_pure_kernel mermin_ghz_squared_1sigma_bounds_and_chsh_excess_ratio_matches_derived
assert_pure_kernel mermin_ghz_sixth_power_matches_derived
assert_pure_kernel mermin_ghz_cubic_corridor_matches_derived

end PhysProof
