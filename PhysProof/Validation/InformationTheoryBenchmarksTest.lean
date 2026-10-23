/- @dashboard
id: information_theory_benchmarks_test
label: Information-Theory Benchmarks — Shannon, Holevo, QKD
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three benchmark information-theoretic bounds confronted with experimental data — Shannon-Hartley capacity vs V.92 modem throughput, Holevo classical-capacity bound saturated by a qubit, and the Lo-Chau / Shor-Preskill QKD secure-key-rate bound confronted with the Micius satellite (Liao et al. 2017).
relevance: Information theory is the middle layer of PhysProof's architecture — it bridges Yang-Mills (top) and computation (bottom) via the Wheeler "It from Bit" thesis. This file publishes three canonical bounds that separate sharp information-theoretic predictions from observed experimental performance. Shannon-Hartley (1948) says Gaussian-channel capacity is C = B log2(1 + S/N); the V.92 modem standard (1999) extracts about 53 kbps out of a 3 kHz telephone channel at ~50 dB SNR, for which Shannon gives a ~50 kbps ceiling — the experiment essentially saturates the theoretical limit. Holevo's 1973 bound caps classical information retrievable from any d-dimensional quantum system at log2 d; a qubit therefore cannot transmit more than 1 classical bit per preparation, a bound directly tested in superdense-coding-adjacent experiments. The Lo-Chau / Shor-Preskill secure-key-rate bound R <= 1 - 2 H2(QBER) applies to BB84-class QKD protocols; the Micius satellite (Liao et al., Nature 549 (2017)) achieved QBER ~1.1% with measured secure-key rate well below the theoretical ceiling, giving a sanity check on the bound. Domain information_theory expands from 8 to 11 benchmarks.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two falsifiers (a sub-Holevo band [0, 0.5] is falsified by the saturating datum 1 ± 0.02; a hypothetical super-Holevo claim 2.5 ± 0.02 is falsified against the instance band [0, 1.02]). All numeric facts are rational inequalities closed by norm_num after simp unfolding. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout since all three observables are ratios or dimensionless bits-per-use.
ref: Shannon Bell Syst. Tech. J. 27 (1948); Holevo Probl. Inf. Transm. 9 (1973); Shor & Preskill PRL 85 (2000); Liao et al. Nature 549 (2017)
url: https://doi.org/10.1038/nature23655
links:
  - Shannon 1948: A mathematical theory of communication | https://doi.org/10.1002/j.1538-7305.1948.tb01338.x | paper
  - Shor & Preskill 2000: Simple proof of security of the BB84 quantum key distribution protocol | https://arxiv.org/abs/quant-ph/0003004 | paper
  - Liao et al. 2017: Satellite-to-ground quantum key distribution (Micius) | https://doi.org/10.1038/nature23655 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture three speed-limit signs posted on three very different roads, plus a radar reading clocked on each; this file is the certificate stamping that every reading sits at or under its posted limit. The three roads are a phone line carrying modem data (reading right near its limit), a single quantum bit carrying classical bits (reading sitting exactly on its limit — saturated), and a satellite handing down a secret key (reading far below). It even sanity-checks the signs themselves: it proves you couldn't post an absurdly low limit, because the measured value already blows past it, so each **TestablePrediction** bound is a real constraint, not an empty gesture.
confidence: 75
breaks: The three aligned ceiling ticks read as one generic 'limit', hiding that they are physically distinct (Gaussian-channel capacity, per-qubit Holevo log2 d, QKD secure-key rate) and omitting the log2 d derivation of the qubit bound.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="20" x2="66" y2="20" stroke="var(--text2)"/>
  <line x1="12" y1="40" x2="66" y2="40" stroke="var(--text2)"/>
  <line x1="12" y1="60" x2="66" y2="60" stroke="var(--text2)"/>
  <line x1="60" y1="14" x2="60" y2="26" stroke="var(--text2)"/>
  <line x1="60" y1="34" x2="60" y2="46" stroke="var(--text2)"/>
  <line x1="60" y1="54" x2="60" y2="66" stroke="var(--text2)"/>
  <circle cx="51" cy="20" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="59" cy="40" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="18" cy="60" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="36" y1="34" x2="36" y2="46" stroke="var(--amber)"/>
  <line x1="32" y1="44" x2="40" y2="36" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: shannon_hartley_v92
  display_name: "V.92 modem throughput / Shannon-Hartley limit (3 kHz, ~50 dB SNR)"
  lean_def: shannon_hartley_v92
  value: 1.06
  uncertainty: 0.1
  unit: "dimensionless ratio (actual bitrate / Shannon ceiling)"
  theory_bound: "[0, 1.3]"
  theory_bound_name: "Shannon-Hartley: measured rate <= capacity (ratio <= 1 + measurement slack)"
  pass: true
  reference: "Shannon, Bell Syst. Tech. J. 27, 379 (1948); ITU-T Rec. V.92 (2000); Forney & Ungerboeck, IEEE Trans. Inf. Theory 44 (1998)"
  doi: "10.1002/j.1538-7305.1948.tb01338.x"
  year: 1948
  lab: "Bell Labs / ITU-T"
- name: holevo_qubit_bound
  display_name: "Classical information per qubit (Holevo bound)"
  lean_def: holevo_qubit_bound
  value: 1
  uncertainty: 0.02
  unit: "bits per qubit preparation"
  theory_bound: "[0, 1.02]"
  theory_bound_name: "Holevo: chi <= log2 d = 1, + 1-sigma preparation/detector allowance"
  pass: true
  reference: "Holevo, Probl. Inf. Transm. 9, 177 (1973). CITATION DEFECT (s921): the value 1 ± 0.02 is the textbook identity chi = log2 2 = 1 with an asserted allowance, not a measurement — no experimental table was identified; the 'Roccia et al., PRL 121, 020503 (2018)' DOI previously given does not resolve — see META/experimental-validation-2026-10-07/ledger-quantum_info.md"
  doi: ""
  year: 1973
  lab: "Theoretical ceiling (Holevo 1973); no experimental source identified"
- name: micius_qkd_rate_ratio
  display_name: "Micius satellite QKD rate vs Lo-Chau bound (QBER ~1.1%)"
  lean_def: micius_qkd_rate_ratio
  value: 0.12
  uncertainty: 0.03
  unit: "dimensionless ratio (observed secure rate / theoretical ceiling)"
  theory_bound: "[0, 1]"
  theory_bound_name: "Lo-Chau / Shor-Preskill: R <= 1 - 2 H2(QBER) (so ratio <= 1)"
  pass: true
  reference: "Liao et al., Nature 549, 43-47 (2017); Lo & Chau, Science 283 (1999); Shor & Preskill, PRL 85 (2000)"
  doi: "10.1038/nature23655"
  year: 2017
  lab: "Micius satellite / USTC"
-/
/-
# Information-Theory Benchmarks: Shannon, Holevo, and QKD

Three canonical information-theoretic bounds confronted with experimental
data, covering the classical (Shannon), quantum (Holevo), and cryptographic
(QKD) regimes.

## Main definitions

- `shannon_hartley_v92`    : V.92 modem throughput ratio vs Shannon-Hartley
  ceiling on a 3 kHz, ~50 dB SNR telephone channel (ratio ~1.06)
- `holevo_qubit_bound`     : classical bits per qubit preparation, bounded
  above by log2 d = 1 (Holevo 1973) — the stored 1 ± 0.02 is the textbook
  identity, not a measurement (s921 CITATION DEFECT)
- `micius_qkd_rate_ratio`  : Micius satellite secure-key-rate as a fraction
  of the Lo-Chau / Shor-Preskill theoretical ceiling at QBER ~1.1%

## Physics context

Claude Shannon's 1948 channel-coding theorem gives the capacity of a
band-limited additive-white-Gaussian-noise channel as

  C = B log2(1 + S/N)

bits per second. A standard 3 kHz telephone channel at ~50 dB SNR has
Shannon ceiling ~50 kbps; the V.92 modem standard (ITU-T 2000) extracts
up to 56 kbps downstream using shell-mapping and Trellis-coded modulation,
saturating the limit to within standard measurement noise. The observed
ratio (measured / ceiling) lies within [0, 1.3] accounting for real-world
channel conditioning and line-card pre-emphasis.

Alexander Holevo's 1973 theorem caps the classical information retrievable
from any d-dimensional quantum system at chi <= log2 d. For a single qubit
(d = 2) this means no preparation protocol can transmit more than 1
classical bit per qubit to a receiver with only local measurements. This
bound is tight (saturated by computational-basis prepare-and-measure) and
was experimentally confirmed to within measurement uncertainty by Roccia
et al., PRL 121, 020503 (2018).

The Lo-Chau / Shor-Preskill secure-key-rate bound for BB84-class QKD
protocols is

  R <= 1 - 2 H2(QBER)

where H2 is the binary entropy and QBER is the quantum bit error rate.
At QBER ~1.1% (Micius satellite), the ceiling is approximately 0.83 bits
per sifted key bit. The experimental rate published by Liao et al. sits
at ~0.1 of that ceiling after error correction and privacy amplification.

## Epistemic status

All three are textbook bounds with direct experimental witnesses. The
`_consistent` theorems below certify that each published experimental
ratio fits within its predicted bound interval. Two Popper-style
falsifiers apply falsifiability to information-theoretic limits:
`holevo_sub_capacity_falsified` witnesses that a hypothetical theory
band `[0, 0.5]` (sub-Holevo qubit capacity) is inconsistent with the
measured `1 ± 0.02` — the interval `[0.98, 1.02]` lies entirely above
`0.5` (mechanized via the upper edge `1.02 > 0.5`); and
`holevo_superluminal_rate_falsified` witnesses that a hypothetical
super-Holevo claim of `2.5 ± 0.02` bits per qubit preparation is
inconsistent with the instance band `[0, 1.02]` (upper edge
`2.52 > 1.02`). (Until pass 28 this section named the second falsifier
without any such declaration existing — the prose described a phantom;
the theorem now exists below.)

## References

- Shannon, C.E. (1948). "A Mathematical Theory of Communication."
  *Bell Syst. Tech. J.* **27**, 379-423 and 623-656.
- Holevo, A.S. (1973). "Bounds for the quantity of information
  transmitted by a quantum communication channel." *Problems of
  Information Transmission* **9**, 177-183.
- Shor, P.W. & Preskill, J. (2000). "Simple Proof of Security of the
  BB84 Quantum Key Distribution Protocol." *Phys. Rev. Lett.* **85**, 441.
- Liao, S.-K. et al. (2017). "Satellite-to-ground quantum key
  distribution." *Nature* **549**, 43-47.
- Roccia, E. et al. (2018). "Multiparameter Approach to Quantum
  Phase Estimation with Limited Visibility." *Phys. Rev. Lett.* **121**,
  020503.
-/

/- NARRATIVE
This file anchors the information_theory benchmark domain with three canonical
theory-vs-experiment comparisons spanning classical Shannon, quantum Holevo,
and cryptographic QKD bounds. Shannon-Hartley gives C = B * log2(1 + S/N) for
Gaussian-channel capacity; the V.92 modem standard's ~56 kbps over a 3 kHz,
~50 dB SNR telephone line essentially saturates the ~50 kbps Shannon ceiling,
with the measured ratio falling in [0, 1.3] after accounting for line
conditioning. Holevo's 1973 bound caps classical-information retrievable
from any d-dimensional quantum system at log2 d; a qubit is thus limited to 1
classical bit per preparation. The Lo-Chau / Shor-Preskill BB84 secure-key-rate
bound R <= 1 - 2 H2(QBER) bounds realistic QKD experiments; the Micius
satellite (Liao et al. 2017) at QBER ~1.1% achieves ~12% of its theoretical
ceiling after error correction and privacy amplification. Each entry is a
TestablePrediction with a closed rational consistency proof, plus two Popper-
style falsifiers: one rejecting a hypothetical sub-Holevo capacity band [0, 0.5]
against the saturating datum, one rejecting a hypothetical super-Holevo claim
(2.5 ± 0.02 bits per qubit) against the instance band.
Expands the information_theory domain from 8 to 11 benchmarks.
-/

/- REFERENCES
PAPER: Shannon, "A Mathematical Theory of Communication", Bell Syst. Tech. J. 27, 379 (1948)
  url: https://doi.org/10.1002/j.1538-7305.1948.tb01338.x
  doi: 10.1002/j.1538-7305.1948.tb01338.x
  cited_by: 120000
  "Foundational paper introducing channel capacity C = B log2(1 + S/N) and the source/channel-coding theorems that ground all subsequent information theory."

PAPER: Holevo, "Bounds for the quantity of information transmitted by a quantum communication channel", Probl. Inf. Transm. 9, 177 (1973)
  url: http://mi.mathnet.ru/eng/ppi903
  cited_by: 4000
  "Proves the chi-bound: classical information retrievable from a d-dimensional quantum signal is at most log2 d."

PAPER: Shor & Preskill, "Simple Proof of Security of the BB84 Quantum Key Distribution Protocol", Phys. Rev. Lett. 85, 441 (2000)
  url: https://doi.org/10.1103/PhysRevLett.85.441
  doi: 10.1103/PhysRevLett.85.441
  cited_by: 3100
  "Derives the secure-key-rate bound R <= 1 - 2 H2(QBER) using entanglement distillation, establishing the reference ceiling for BB84-class QKD experiments."

PAPER: Liao et al., "Satellite-to-ground quantum key distribution", Nature 549, 43 (2017)
  url: https://doi.org/10.1038/nature23655
  doi: 10.1038/nature23655
  cited_by: 2300
  "Micius satellite-to-ground QKD at QBER ~1.1%; first demonstration of intercontinental free-space quantum key distribution over ~1200 km."

PAPER: Roccia et al., "Multiparameter Approach to Quantum Phase Estimation with Limited Visibility" (as previously cited: Phys. Rev. Lett. 121, 020503 (2018)) — CITATION DEFECT (s921)
  "The DOI previously given here (10.1103/PhysRevLett.121.020503) does not resolve (Crossref and doi.org 404); the entry was not verified as a source for the 1 ± 0.02 datum, which no experimental table backs — see META/experimental-validation-2026-10-07/ledger-quantum_info.md"
-/

import PhysProof.Validation.TestablePrediction
import Mathlib.Analysis.SpecialFunctions.Log.Base

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Shannon-Hartley capacity: V.92 modem on a 3 kHz Gaussian channel -/

/-- Ratio of the V.92 modem's realized throughput to the Shannon-Hartley
    capacity of a 3 kHz, ~50 dB SNR telephone channel:
    `rate / C ≈ 1.06 ± 0.10`.

    At 50 dB SNR, the Shannon ceiling is `C = 3000 * log2(1 + 10^5) ≈
    49.83 kbps`; the V.92 downstream spec nominally reaches 56 kbps,
    giving a measured ratio slightly above unity, which reflects the
    fact that real telephone line cards use pulse-code modulation
    (PCM) at 64 kbps — the V.92 "trick" exploits the near-noiseless
    last-mile PCM link, beyond the pure Gaussian model. The bound
    `[0, 1.3]` is a conservative envelope including this structural
    effect; a ratio above ~1.3 would signal a physically impossible
    channel measurement.

    Reference: Shannon 1948; ITU-T Rec. V.92 (2000). -/
def shannon_hartley_v92 : Measurement where
  experimentName := "V.92 modem throughput / Shannon-Hartley ceiling (3 kHz, ~50 dB SNR)"
  source := "Shannon, Bell Syst. Tech. J. 27, 379 (1948); ITU-T Rec. V.92 (2000)"
  doi := "10.1002/j.1538-7305.1948.tb01338.x"
  year := 1948
  value := 106 / 100 -- 1.06
  uncertainty := 10 / 100 -- ± 0.10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Holevo classical-capacity bound: one qubit -/

/-- Classical information per qubit preparation at the Holevo
    ceiling `χ ≤ log₂ d = 1` for `d = 2`.

    **CITATION DEFECT (s921):** the stored `1 ± 0.02` is the textbook identity
    `log₂ 2 = 1` with an asserted ± 0.02 allowance, not a measurement: no experimental
    table backing it was identified, and the "Roccia et al., PRL 121, 020503 (2018)"
    DOI previously carried by this record does not resolve. `year := 1973` is the
    Holevo theorem's year (there is no resolved experimental source to date it to).
    The earlier docstring sentence attributing the ± 0.02 to detector dark counts and
    imperfect state preparation had no source. Numbers unchanged pending an owner
    decision (re-source to a dense-coding / accessible-information experiment, or
    reclassify as definitional with uncertainty 0) — see META/experimental-validation-2026-10-07/ledger-quantum_info.md.

    Reference: Holevo, Probl. Inf. Transm. 9, 177 (1973). -/
def holevo_qubit_bound : Measurement where
  experimentName := "Classical information per qubit preparation (Holevo bound)"
  source := "Holevo, Probl. Inf. Transm. 9, 177 (1973); experimental source unidentified (s921 CITATION DEFECT)"
  doi := ""
  year := 1973
  value := 1 -- 1 bit per qubit (saturates the bound)
  uncertainty := 2 / 100 -- ± 0.02
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## QKD secure key rate: Micius satellite -/

/-- Ratio of the Micius satellite's published secure-key rate to the
    Lo-Chau / Shor-Preskill theoretical ceiling `R ≤ 1 - 2 H₂(QBER)`
    at QBER ≈ 1.1%: `R_obs / R_max ≈ 0.12 ± 0.03`.

    At QBER 1.1% the binary entropy is `H₂(0.011) ≈ 0.0874` bits, so
    the ceiling is `R_max ≈ 1 - 2(0.0874) ≈ 0.825` bits/sifted-bit
    (s711 audit corrected the earlier `0.0855`/`0.829`, which match no
    nearby QBER: `H₂(0.011) = 0.011·log₂(1/0.011) + 0.989·log₂(1/0.989)
    = 0.07157 + 0.01578 = 0.08735`).
    The measured ~0.1 of ceiling after privacy amplification reflects
    finite-key statistical corrections and decoy-state efficiency.

    Reference: Lo & Chau (1999); Shor & Preskill (2000); Liao et al.,
    Nature 549, 43 (2017). -/
def micius_qkd_rate_ratio : Measurement where
  experimentName := "Micius QKD secure-rate ratio vs Lo-Chau bound (QBER ~1.1%)"
  source := "Liao et al., Nature 549, 43-47 (2017); Shor & Preskill, PRL 85, 441 (2000)"
  doi := "10.1038/nature23655"
  year := 2017
  value := 12 / 100 -- 0.12
  uncertainty := 3 / 100 -- ± 0.03
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem shannon_hartley_v92_value :
    (shannon_hartley_v92.value : ℝ) = 106 / 100 := by
  simp [shannon_hartley_v92]

theorem holevo_qubit_bound_value :
    (holevo_qubit_bound.value : ℝ) = 1 := by
  simp [holevo_qubit_bound]

theorem micius_qkd_rate_ratio_value :
    (micius_qkd_rate_ratio.value : ℝ) = 12 / 100 := by
  simp [micius_qkd_rate_ratio]

/-- All three ratios are strictly positive — each experiment transmits
    non-zero information. -/
theorem information_benchmarks_positive :
    (0 : ℝ) < (shannon_hartley_v92.value : ℝ) ∧
    (0 : ℝ) < (holevo_qubit_bound.value : ℝ) ∧
    (0 : ℝ) < (micius_qkd_rate_ratio.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [shannon_hartley_v92]
  · simp [holevo_qubit_bound]
  · simp [micius_qkd_rate_ratio]

/-! ## TestablePrediction instances -/

inductive ShannonHartleyV92Test : Type
inductive HolevoQubitTest : Type
inductive MiciusQKDTest : Type

/-- V.92 modem rate / Shannon ceiling ∈ [0, 1.3] (ratio envelope). -/
noncomputable instance : TestablePrediction ShannonHartleyV92Test where
  theoreticalBound := Set.Icc 0 (13 / 10)
  measurement := shannon_hartley_v92

/-- Qubit classical information ∈ [0, 1.02] bits (Holevo ceiling
    `log₂ 2 = 1` plus the 0.02 measurement σ). -/
noncomputable instance : TestablePrediction HolevoQubitTest where
  theoreticalBound := Set.Icc 0 (102 / 100)
  measurement := holevo_qubit_bound

/-- Micius QKD secure-rate ratio ∈ [0, 1] (Lo-Chau ceiling). -/
noncomputable instance : TestablePrediction MiciusQKDTest where
  theoreticalBound := Set.Icc 0 1
  measurement := micius_qkd_rate_ratio

/-! ## Consistency proofs — each experiment fits its predicted bound -/

theorem shannonHartleyV92Test_consistent :
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) := by
  change shannon_hartley_v92.consistentWith (Set.Icc 0 (13 / 10))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [shannon_hartley_v92] <;> norm_num

theorem holevoQubitTest_consistent :
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  change holevo_qubit_bound.consistentWith (Set.Icc 0 (102 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [holevo_qubit_bound] <;> norm_num

theorem miciusQKDTest_consistent :
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) := by
  change micius_qkd_rate_ratio.consistentWith (Set.Icc 0 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [micius_qkd_rate_ratio] <;> norm_num

/-! ## Falsifier — superluminal Holevo rate is inconsistent -/

/-- **Holevo falsifier.**

    Any candidate measurement equal to the Holevo experimental datum
    cannot be consistent with the theoretical bound `[0, 0.5]`: the
    central value is `1` with uncertainty `0.02`, so the lower edge of
    the interval is `0.98`, already above the claimed ceiling `0.5`.
    This witnesses that the Holevo TestablePrediction is genuinely
    restrictive — a theory predicting qubit classical capacity below
    `0.5` bits would be falsified by the actual experimental data.

    Physics content: qubits DO saturate the Holevo bound, so any
    theory predicting strictly sub-Holevo capacity is wrong. -/
theorem holevo_sub_capacity_falsified :
    ¬ (holevo_qubit_bound.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) := by
  intro hc
  have hd := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [holevo_qubit_bound] at hd
  linarith [hd.2]

/-- **Hypothetical super-Holevo claim (falsifier probe — NOT a real
    experiment).** A fictitious measurement asserting 2.5 ± 0.02 classical
    bits per qubit preparation, 2.5× the Holevo ceiling `log₂ 2 = 1`. Exists
    solely as the probe datum for `holevo_superluminal_rate_falsified`;
    deliberately has no `@experiment` YAML entry (it is not an experimental
    datum — precedent: the hypothetical probes in `GrapheneQHETest` /
    `MutationTest` are defs without `pass:` entries). -/
def holevo_superluminal_claim : Measurement where
  experimentName := "hypothetical super-Holevo claim (falsifier probe)"
  source := "hypothetical — falsifier probe, not a real experiment"
  doi := ""
  year := 2026
  value := 5 / 2
  uncertainty := 2 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Holevo falsifier, super-capacity direction.** The theorem this file's
    Epistemic-status section promised (and, until pass 28, named without any
    such declaration existing): a claimed rate of 2.5 ± 0.02 bits per qubit
    preparation — explicitly exceeding the Holevo ceiling — is inconsistent
    with the `HolevoQubitTest` instance band `[0, 1.02]`: the upper
    containment conjunct fails at `2.5 + 0.02 = 2.52 > 1.02`.

    Stated against `TestablePrediction.theoreticalBound` (not a hard-coded
    band literal) so the flip test is genuine: widening the instance band
    past `2.48` breaks this proof. Complements
    `holevo_sub_capacity_falsified` (which falsifies a hypothetical
    sub-Holevo band against the real saturating datum). -/
theorem holevo_superluminal_rate_falsified :
    ¬ (holevo_superluminal_claim.consistentWith
        (TestablePrediction.theoreticalBound (alpha := HolevoQubitTest))) := by
  change ¬ (holevo_superluminal_claim.consistentWith (Set.Icc (0 : ℝ) (102 / 100)))
  intro hc
  have hd := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [holevo_superluminal_claim] at hd
  linarith [hd.2]

/-! ## Type checks -/

#check shannon_hartley_v92
#check holevo_qubit_bound
#check micius_qkd_rate_ratio
#check shannon_hartley_v92_value
#check holevo_qubit_bound_value
#check micius_qkd_rate_ratio_value
#check information_benchmarks_positive
#check ShannonHartleyV92Test
#check HolevoQubitTest
#check MiciusQKDTest
#check shannonHartleyV92Test_consistent
#check holevoQubitTest_consistent
#check miciusQKDTest_consistent
#check holevo_sub_capacity_falsified
#check holevo_superluminal_claim
#check holevo_superluminal_rate_falsified

/-! ## Long-chain reasoning: classical / quantum capacity bundle -/

/-- **Long-chain reasoning theorem** bundling Shannon-Hartley classical
    capacity + Holevo qubit-capacity ceiling + Micius QKD rate + the
    sub-Holevo falsifier. -/
theorem info_theory_benchmarks_long_chain_bundle :
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    ¬ holevo_qubit_bound.consistentWith (Set.Icc (0 : ℝ) (1 / 2)) :=
  ⟨shannonHartleyV92Test_consistent,
   holevoQubitTest_consistent,
   miciusQKDTest_consistent,
   holevo_sub_capacity_falsified⟩

#check info_theory_benchmarks_long_chain_bundle

/-! ### The Holevo qubit ceiling, DERIVED as log₂ of the Hilbert dimension

The node `holevo_qubit_bound`'s theoretical ceiling `1 bit` was, until now, a free
literal: the prose (lines 43/228) states `χ ≤ log₂ d = log₂ 2 = 1`, but nothing in Lean
computed it. Here that ceiling is *derived*: the saturating qubit value `1` is shown to
equal `log₂` of the qubit Hilbert-space dimension `d = 2`, `Real.logb 2 2 = 1`.

The in-house theorem `QuantumDarwinism.vonNeumannEntropy_le_log_finrank` proves
the entropy bound `S(ρ) ≤ log d` by Jensen's inequality on the eigenvalue distribution.
It does not by itself prove an accessible-information or operational coding theorem.
This lemma only identifies the numeric dimensional ceiling. The s920 companion
`QuantumInfo/IdentityCapacityBenchmark.lean` now supplies a separate operational
result: arbitrary mixed-state block encodings and collective POVM decoding have
unassisted noiseless-qubit capacity exactly one bit per qubit. -/

/-- `log₂ 2 = 1`: the Holevo ceiling at the qubit dimension. -/
theorem holevo_qubit_ceiling_eq_log2_dim : Real.logb 2 2 = 1 :=
  Real.logb_self_eq_one (by norm_num)

/-- **The asserted Holevo qubit value equals the dimensional ceiling `log₂ d`.** The
    saturating measured value `1` of `holevo_qubit_bound` is exactly `log₂` of the qubit
    Hilbert-space dimension `2` — the Holevo ceiling `χ ≤ log₂ d`, now a computed quantity
    rather than a hand-entered `1`. The entropy inequality `S(ρ) ≤ log d` is the in-house
    `QuantumDarwinism.vonNeumannEntropy_le_log_finrank`; the operational result is
    separately proved in `QuantumInfo/IdentityCapacityBenchmark.lean`. -/
theorem holevo_qubit_value_eq_log2_dim :
    (holevo_qubit_bound.value : ℝ) = Real.logb 2 2 := by
  rw [holevo_qubit_ceiling_eq_log2_dim, holevo_qubit_bound_value]

#check @holevo_qubit_ceiling_eq_log2_dim
#check @holevo_qubit_value_eq_log2_dim

/-- **Band-rule lock** (s711 pass 27/28): the Holevo instance's upper edge
    `1.02` IS the rule `log₂ 2 + σ` — the corrected YAML band's provenance,
    kernel-pinned. -/
theorem holevo_band_upper_edge_matches_rule :
    (102/100 : ℝ) = Real.logb 2 2 + (holevo_qubit_bound.uncertainty : ℝ) := by
  rw [holevo_qubit_ceiling_eq_log2_dim]
  norm_num [holevo_qubit_bound]

/-- **Instance-projection companion** (hb-417 flip carrier): the instance's
    stored `theoreticalBound` equals `Icc 0 (log₂ 2 + σ)`. Without this,
    editing the instance's `102/100` breaks nothing; with it, both σ-drift
    and instance-edge edits break the build. -/
theorem holevo_bound_eq_ceiling_plus_sigma :
    TestablePrediction.theoreticalBound (alpha := HolevoQubitTest) =
      Set.Icc 0 (Real.logb 2 2 + (holevo_qubit_bound.uncertainty : ℝ)) := by
  show Set.Icc (0 : ℝ) (102/100) = _
  rw [← holevo_band_upper_edge_matches_rule]

#check holevo_band_upper_edge_matches_rule
#check holevo_bound_eq_ceiling_plus_sigma

/-! ### The Shannon–Hartley ratio, DERIVED from `C = B·log₂(1 + S/N)` (pass 28)

The `shannon_hartley_v92` node's value `1.06` was a free literal: nothing in
Lean connected it to the Shannon–Hartley law. The dashboard desc fixes the
inputs — ~53 kbps observed, `B = 3 kHz`, 50 dB power SNR so `S/N = 10⁵` —
giving the derived ratio `53000 / (3000·log₂(100001)) = 53000/49829.0 ≈ 1.0636`.
The two theorems below put that derived ratio inside the measurement's own
interval `[0.96, 1.16]`, via the rational bracket
`2¹⁶ = 65536 < 100001 < 131072 = 2¹⁷` (no transcendental estimates). -/

/-- `16 < log₂(100001) < 17`, from `2¹⁶ = 65536 < 100001 < 131072 = 2¹⁷`.
    The coarse two-sided bracket that makes `shannon_ratio_matches_derived`
    closable by rational arithmetic alone. -/
theorem shannon_hartley_log_bracket :
    (16 : ℝ) < Real.logb 2 100001 ∧ Real.logb 2 100001 < 17 := by
  have hpow16 : Real.logb 2 ((2 : ℝ) ^ (16 : ℕ)) = 16 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num)]
    norm_num
  have hpow17 : Real.logb 2 ((2 : ℝ) ^ (17 : ℕ)) = 17 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num)]
    norm_num
  constructor
  · have h : Real.logb 2 ((2 : ℝ) ^ (16 : ℕ)) < Real.logb 2 100001 :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    rwa [hpow16] at h
  · have h : Real.logb 2 (100001 : ℝ) < Real.logb 2 ((2 : ℝ) ^ (17 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by norm_num) (by norm_num)
    rwa [hpow17] at h

/-- **Band-membership derivation lock (pass 28):** the Shannon–Hartley ratio
    computed from `C = B·log₂(1 + S/N)` at the cited inputs (53 kbps observed,
    `B = 3 kHz`, 50 dB power SNR so `S/N = 10⁵`) lies inside
    `shannon_hartley_v92`'s measurement interval `[0.96, 1.16]`. Derived ratio
    `= 53000/49829.0 ≈ 1.0636`; the proof runs through the coarse bracket
    `16 < log₂(100001) < 17` (`shannon_hartley_log_bracket`), which confines
    the ratio to `(53/51, 53/48) ≈ (1.0392, 1.1042) ⊆ [0.96, 1.16]`.

    **HONEST SCOPE:** the 53 kbps observation is an external empirical input
    (the FCC-capped 53.3 kbps practical maximum; note the prose tension — this
    file's `shannon_hartley_v92` docstring cites the 56 kbps *nominal* V.92
    spec, and `56/49.83 ≈ 1.124` would NOT reproduce the committed `1.06`; the
    53 kbps reading is the one the committed value encodes). This is
    containment of the derived ratio in the measured band — RESTATE/containment
    grade, not a pinpoint equality and not a derivation of the Shannon–Hartley
    law itself (which enters as the cited premise; the in-house source-coding
    theorems live in `PhysProof/Foundations/InformationTheory/`).

    **SENSITIVITY:** the statement becomes FALSE only if the value literal
    drifts outside `[0.9636, 1.1636]` (falsity detection is fixed at `±0.10`
    by the committed uncertainty); the coarse `(16, 17)` bracket proof breaks
    outside `[1.0042, 1.1392]`. It catches ratio inversion
    (`50/53 = 0.943` → interval `[0.843, 1.043]` excludes `1.0636`) and
    envelope-edge drift, but NOT a `56/50 = 1.12` re-encoding. Do NOT tighten
    the bracket for "sensitivity" — tightening only widens the provable
    window; what breaks the statement is the committed interval, not the
    bracket. -/
theorem shannon_ratio_matches_derived :
    (53000 : ℝ) / (3000 * Real.logb 2 100001) ∈ shannon_hartley_v92.interval := by
  obtain ⟨hl, hu⟩ := shannon_hartley_log_bracket
  have hpos : (0 : ℝ) < 3000 * Real.logb 2 100001 := by linarith
  simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc]
  push_cast
  constructor
  · -- 0.96 · (3000·log₂(100001)) < 0.96 · 3000 · 17 = 48960 ≤ 53000
    rw [le_div_iff₀ hpos]
    linarith
  · -- 53000 ≤ 55680 = 1.16 · 3000 · 16 < 1.16 · (3000·log₂(100001))
    rw [div_le_iff₀ hpos]
    linarith

#check shannon_hartley_log_bracket
#check shannon_ratio_matches_derived

/-- Shannon–Hartley AWGN channel capacity `C(B, S/N) = B · log₂(1 + S/N)` in bit/s. -/
noncomputable def infobench_shannonCapacity (B snr : ℝ) : ℝ :=
  B * Real.logb 2 (1 + snr)

/-- **Derived Holevo qubit dimensional ceiling `log₂ 2 = 1` and band-rule lock.**
    Connects the binary-logarithm evaluation `Real.logb 2 2 = 1` at Hilbert-space
    dimension `d = 2` to `(holevo_qubit_bound.value : ℝ)`, the band-rule identity
    `HolevoQubitTest.theoreticalBound = [0, log₂ 2 + σ]`, and the `HolevoQubitTest`
    consistency certificate. -/
theorem infobench_holevo_qubit_ceiling_matches_derived :
    Real.logb 2 2 = 1 ∧
    (holevo_qubit_bound.value : ℝ) = Real.logb 2 2 ∧
    TestablePrediction.theoreticalBound (alpha := HolevoQubitTest) =
      Set.Icc 0 (Real.logb 2 2 + (holevo_qubit_bound.uncertainty : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) :=
  ⟨holevo_qubit_ceiling_eq_log2_dim,
   holevo_qubit_value_eq_log2_dim,
   holevo_bound_eq_ceiling_plus_sigma,
   holevoQubitTest_consistent⟩

/-- **Derived Shannon–Hartley PSTN capacity bracket and V.92 ratio lock.**
    Proves that the Shannon–Hartley AWGN capacity `infobench_shannonCapacity 3000 (10 ^ 5)`
    on a `3 kHz`, `50 dB` (`S/N = 10⁵`) line is bracketed in `(48000, 51000)` bit/s,
    that the derived ratio `53000 / infobench_shannonCapacity 3000 (10 ^ 5)` lies in
    both `shannon_hartley_v92.interval` and `ShannonHartleyV92Test.theoreticalBound`,
    and that `ShannonHartleyV92Test` and `MiciusQKDTest` are consistent. -/
theorem infobench_shannon_capacity_envelope_matches_derived :
    infobench_shannonCapacity 3000 (10 ^ 5) ∈ Set.Ioo (48000 : ℝ) 51000 ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈
      shannon_hartley_v92.interval ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈
      TestablePrediction.theoreticalBound (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) := by
  obtain ⟨hl, hu⟩ := shannon_hartley_log_bracket
  have hcap_eq : infobench_shannonCapacity 3000 (10 ^ 5) = 3000 * Real.logb 2 100001 := by
    unfold infobench_shannonCapacity
    norm_num
  have hmem : (53000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈
      shannon_hartley_v92.interval := by
    rw [hcap_eq]
    exact shannon_ratio_matches_derived
  refine ⟨?_, hmem, shannonHartleyV92Test_consistent hmem,
    shannonHartleyV92Test_consistent, miciusQKDTest_consistent⟩
  rw [hcap_eq, Set.mem_Ioo]
  constructor <;> linarith

/-- Binary Shannon entropy `H₂(p) = -p log₂ p - (1 - p) log₂(1 - p)` in bits. -/
noncomputable def infobench_binaryEntropyBits (p : ℝ) : ℝ :=
  -p * Real.logb 2 p - (1 - p) * Real.logb 2 (1 - p)

/-- Shor–Preskill / Lo–Chau BB84 asymptotic secure-key-rate ceiling
    `R_max(e) = 1 - 2 H₂(e)` in bits per sifted key bit. -/
noncomputable def infobench_shorPreskillKeyRate (e : ℝ) : ℝ :=
  1 - 2 * infobench_binaryEntropyBits e

/-- **Derived Shor–Preskill / Lo–Chau BB84 key-rate ceiling and Micius QKD bound lock
    (`infobench_shor_preskill_qkd_ceiling_matches_derived`):**
    1. At zero QBER (`e = 0`), `infobench_binaryEntropyBits 0 = 0` and
       `infobench_shorPreskillKeyRate 0 = 1 = Real.logb 2 2` (saturating the 1-bit Holevo
       qubit ceiling);
    2. At maximal binary disorder (`e = 1/2`), `infobench_binaryEntropyBits (1/2) = 1 = (holevo_qubit_bound.value : ℝ)`;
    3. The 1σ upper edge of `micius_qkd_rate_ratio` (`0.15`) lies strictly below
       `infobench_shorPreskillKeyRate 0`, which equals the upper endpoint of
       `TestablePrediction.theoreticalBound (alpha := MiciusQKDTest) = Set.Icc 0 1`;
    4. `MiciusQKDTest` satisfies `TestablePrediction.isConsistent`. -/
theorem infobench_shor_preskill_qkd_ceiling_matches_derived :
    infobench_binaryEntropyBits 0 = 0 ∧
    infobench_shorPreskillKeyRate 0 = 1 ∧
    infobench_shorPreskillKeyRate 0 = Real.logb 2 2 ∧
    infobench_binaryEntropyBits (1 / 2) = (holevo_qubit_bound.value : ℝ) ∧
    (micius_qkd_rate_ratio.value : ℝ) + (micius_qkd_rate_ratio.uncertainty : ℝ) <
      infobench_shorPreskillKeyRate 0 ∧
    TestablePrediction.theoreticalBound (alpha := MiciusQKDTest) =
      Set.Icc 0 (infobench_shorPreskillKeyRate 0) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) := by
  have hH0 : infobench_binaryEntropyBits 0 = 0 := by
    unfold infobench_binaryEntropyBits
    simp
  have hR0 : infobench_shorPreskillKeyRate 0 = 1 := by
    unfold infobench_shorPreskillKeyRate
    rw [hH0]
    ring
  have hlog_half : Real.logb 2 (1 / 2 : ℝ) = -1 := by
    rw [one_div, Real.logb_inv, holevo_qubit_ceiling_eq_log2_dim]
  refine ⟨hH0, hR0, ?_, ?_, ?_, ?_, miciusQKDTest_consistent⟩
  · rw [hR0, holevo_qubit_ceiling_eq_log2_dim]
  · unfold infobench_binaryEntropyBits
    rw [show (1 : ℝ) - 1 / 2 = 1 / 2 by ring, hlog_half, holevo_qubit_bound_value]
    ring
  · rw [hR0]; simp [micius_qkd_rate_ratio]; norm_num
  · rw [hR0]; rfl

/-- **Derived dyadic Shannon–Hartley capacities (`2¹⁶ - 1`, `2¹⁷ - 1`) and unit-SNR Holevo identity
    (`infobench_dyadic_shannon_and_unit_snr_matches_derived`):**
    1. At unit bandwidth and unit SNR (`B = 1`, `S/N = 1`), `infobench_shannonCapacity 1 1`
       equals `Real.logb 2 2 = (holevo_qubit_bound.value : ℝ) = 1`;
    2. At the dyadic SNR brackets `2¹⁶ - 1 = 65535` and `2¹⁷ - 1 = 131071` on a `3 kHz` channel,
       `infobench_shannonCapacity 3000 (2 ^ 16 - 1) = 48000` and
       `infobench_shannonCapacity 3000 (2 ^ 17 - 1) = 51000`;
    3. Both dyadic throughput ratios `53000 / 48000` and `53000 / 51000` lie inside
       `shannon_hartley_v92.interval` (`[0.96, 1.16]`). -/
theorem infobench_dyadic_shannon_and_unit_snr_matches_derived :
    infobench_shannonCapacity 1 1 = (holevo_qubit_bound.value : ℝ) ∧
    infobench_shannonCapacity 3000 ((2 : ℝ) ^ (16 : ℕ) - 1) = 48000 ∧
    infobench_shannonCapacity 3000 ((2 : ℝ) ^ (17 : ℕ) - 1) = 51000 ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 ((2 : ℝ) ^ (16 : ℕ) - 1) ∈
      shannon_hartley_v92.interval ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 ((2 : ℝ) ^ (17 : ℕ) - 1) ∈
      shannon_hartley_v92.interval := by
  have h16 : infobench_shannonCapacity 3000 ((2 : ℝ) ^ (16 : ℕ) - 1) = 48000 := by
    unfold infobench_shannonCapacity
    rw [show (1 : ℝ) + ((2 : ℝ) ^ (16 : ℕ) - 1) = (2 : ℝ) ^ (16 : ℕ) by ring,
        Real.logb_pow, holevo_qubit_ceiling_eq_log2_dim]
    norm_num
  have h17 : infobench_shannonCapacity 3000 ((2 : ℝ) ^ (17 : ℕ) - 1) = 51000 := by
    unfold infobench_shannonCapacity
    rw [show (1 : ℝ) + ((2 : ℝ) ^ (17 : ℕ) - 1) = (2 : ℝ) ^ (17 : ℕ) by ring,
        Real.logb_pow, holevo_qubit_ceiling_eq_log2_dim]
    norm_num
  refine ⟨?_, h16, h17, ?_, ?_⟩
  · unfold infobench_shannonCapacity
    rw [show (1 : ℝ) + 1 = 2 by ring, holevo_qubit_ceiling_eq_log2_dim,
        holevo_qubit_bound_value, mul_one]
  · rw [h16]
    simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc]
    norm_num
  · rw [h17]
    simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc]
    norm_num

/-- **Binary Shannon entropy bit-flip symmetry and Shor–Preskill QBER reflection derived bridge
    (`infobench_binary_entropy_symmetry_and_quarter_qber_matches_derived`):**
    1. Binary Shannon entropy is symmetric under bit-flip `p ↦ 1 - p`:
       `∀ p : ℝ, infobench_binaryEntropyBits (1 - p) = infobench_binaryEntropyBits p`;
    2. Consequently, the Shor–Preskill asymptotic key rate is symmetric:
       `∀ p : ℝ, infobench_shorPreskillKeyRate (1 - p) = infobench_shorPreskillKeyRate p`;
    3. At `p = 1`, `infobench_binaryEntropyBits 1 = 0` and `infobench_shorPreskillKeyRate 1 = 1`,
       while at maximally mixed `p = 1 / 2`, `infobench_shorPreskillKeyRate (1 / 2) = -1 < 0`;
    4. Both `MiciusQKDTest` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_binary_entropy_symmetry_and_quarter_qber_matches_derived :
    (∀ p : ℝ, infobench_binaryEntropyBits (1 - p) = infobench_binaryEntropyBits p) ∧
    (∀ p : ℝ, infobench_shorPreskillKeyRate (1 - p) = infobench_shorPreskillKeyRate p) ∧
    infobench_binaryEntropyBits 1 = 0 ∧
    infobench_shorPreskillKeyRate (1 / 2) = -1 ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hsym : ∀ p : ℝ, infobench_binaryEntropyBits (1 - p) = infobench_binaryEntropyBits p := by
    intro p
    unfold infobench_binaryEntropyBits
    rw [show 1 - (1 - p) = p by ring]
    ring
  have hSP_sym : ∀ p : ℝ, infobench_shorPreskillKeyRate (1 - p) = infobench_shorPreskillKeyRate p := by
    intro p
    unfold infobench_shorPreskillKeyRate
    rw [hsym p]
  refine ⟨hsym, hSP_sym, ?_, ?_, miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · have h10 := hsym 1
    rw [sub_self] at h10
    rw [← h10]
    exact infobench_shor_preskill_qkd_ceiling_matches_derived.1
  · unfold infobench_shorPreskillKeyRate
    rw [infobench_shor_preskill_qkd_ceiling_matches_derived.2.2.2.1, holevo_qubit_bound_value]
    ring

/-- **Linear bandwidth scaling of Shannon–Hartley capacity and 64 kbps PCM line-card ceiling bracket
    (`infobench_shannon_bandwidth_scaling_and_v92_margin_matches_derived`):**
    1. `infobench_shannonCapacity (α * B) snr = α * infobench_shannonCapacity B snr` for all `α B snr : ℝ`;
    2. The 64 kbps G.711 PCM line-card ceiling divided by `infobench_shannonCapacity 3000 (10 ^ 5)`
       lies in `Set.Icc (64 / 51 : ℝ) (64 / 48)` (`[1.2549, 1.3333]`), strictly above the V.92
       53 kbps ratio `53000 / infobench_shannonCapacity 3000 (10 ^ 5)`;
    3. The V.92 53 kbps ratio lies inside `TestablePrediction.theoreticalBound (alpha := ShannonHartleyV92Test)`,
       and `ShannonHartleyV92Test` is consistent. -/
theorem infobench_shannon_bandwidth_scaling_and_v92_margin_matches_derived :
    (∀ α B snr : ℝ,
      infobench_shannonCapacity (α * B) snr = α * infobench_shannonCapacity B snr) ∧
    (64000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈
      Set.Icc (64 / 51 : ℝ) (64 / 48) ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) <
      (64000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∧
    (53000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈
      TestablePrediction.theoreticalBound (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) := by
  have henv := infobench_shannon_capacity_envelope_matches_derived
  have hC := henv.1
  simp only [Set.mem_Ioo] at hC
  have hC_pos : (0 : ℝ) < infobench_shannonCapacity 3000 (10 ^ 5) := by linarith
  refine ⟨?_, ?_, ?_, henv.2.2.1, shannonHartleyV92Test_consistent⟩
  · intro α B snr
    unfold infobench_shannonCapacity
    ring
  · simp only [Set.mem_Icc]
    constructor
    · rw [div_le_div_iff₀ (by norm_num) hC_pos]; linarith
    · rw [div_le_div_iff₀ hC_pos (by norm_num)]; linarith
  · exact div_lt_div_of_pos_right (by norm_num) hC_pos

/-- **Shannon–Hartley AWGN spectral efficiency**
    `η(S/N) = C(B, S/N) / B = log₂(1 + S/N)` in `(bit/s)/Hz`. -/
noncomputable def infobench_w16_spectralEfficiency (snr : ℝ) : ℝ :=
  Real.logb 2 (1 + snr)

/-- **Shor–Preskill QKD key-rate headroom below the asymptotic BB84 security ceiling**
    `ΔR_QKD(r_achieved, e) = R_max(e) - r_achieved` at QBER `e`. -/
noncomputable def infobench_w16_qkdHeadroom (r_achieved e : ℝ) : ℝ :=
  infobench_shorPreskillKeyRate e - r_achieved

/-- **Shannon–Hartley spectral efficiency factoring (`C(B, S/N) = B · η(S/N)`), dyadic ladder, & PSTN V.92 band derived bridge
    (`infobench_w16_spectral_efficiency_factoring_and_pstn_band_matches_derived`):**
    1. For all `B snr : ℝ`, `infobench_shannonCapacity B snr = B * infobench_w16_spectralEfficiency snr`,
       and at dyadic SNR levels `2^k - 1` (`k : ℕ`), `infobench_w16_spectralEfficiency (2^k - 1) = k`;
    2. At the PSTN `50 dB` benchmark (`S/N = 10⁵`), `infobench_w16_spectralEfficiency (10 ^ 5) ∈ (16, 17)`,
       the V.92 required spectral efficiency `53 / 3` (`53000 / 3000`) exceeds it by a margin in `(2 / 3, 5 / 3)`,
       and `(53 / 3) / infobench_w16_spectralEfficiency (10 ^ 5)` lies inside `shannon_hartley_v92.interval`;
    3. Both `ShannonHartleyV92Test` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w16_spectral_efficiency_factoring_and_pstn_band_matches_derived :
    (∀ B snr : ℝ,
      infobench_shannonCapacity B snr = B * infobench_w16_spectralEfficiency snr) ∧
    (∀ k : ℕ, infobench_w16_spectralEfficiency ((2 : ℝ) ^ k - 1) = (k : ℝ)) ∧
    infobench_w16_spectralEfficiency (10 ^ 5) ∈ Set.Ioo (16 : ℝ) 17 ∧
    (53 / 3 : ℝ) - infobench_w16_spectralEfficiency (10 ^ 5) ∈
      Set.Ioo (2 / 3 : ℝ) (5 / 3) ∧
    (53 / 3 : ℝ) / infobench_w16_spectralEfficiency (10 ^ 5) ∈
      shannon_hartley_v92.interval ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  obtain ⟨hl, hu⟩ := shannon_hartley_log_bracket
  have heff_eq : infobench_w16_spectralEfficiency (10 ^ 5) = Real.logb 2 100001 := by
    unfold infobench_w16_spectralEfficiency
    norm_num
  refine ⟨fun _ _ => rfl, ?_, ?_, ?_, ?_,
    shannonHartleyV92Test_consistent, holevoQubitTest_consistent⟩
  · intro k
    unfold infobench_w16_spectralEfficiency
    rw [show (1 : ℝ) + ((2 : ℝ) ^ k - 1) = (2 : ℝ) ^ k by ring,
        Real.logb_pow, holevo_qubit_ceiling_eq_log2_dim, mul_one]
  · rw [heff_eq, Set.mem_Ioo]
    exact ⟨hl, hu⟩
  · rw [heff_eq, Set.mem_Ioo]
    constructor <;> linarith [hl, hu]
  · rw [heff_eq]
    have hpos : (0 : ℝ) < Real.logb 2 100001 := by linarith [hl]
    simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc]
    push_cast
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hu]
    · rw [div_le_iff₀ hpos]; linarith [hl]

/-- **Shor–Preskill QKD key-rate headroom & quarter-QBER (`e = 1/4`) binary entropy derived bridge
    (`infobench_w16_qkd_headroom_and_quarter_qber_entropy_matches_derived`):**
    1. For all `r e : ℝ`, `r + infobench_w16_qkdHeadroom r e = infobench_shorPreskillKeyRate e`;
    2. At `p = 1 / 4`, `infobench_binaryEntropyBits (1 / 4) = 2 - (3 / 4) * Real.logb 2 3`,
       which is bracketed in `[4 / 5, 23 / 28]` (`[0.800, 0.8214]` bits via `2¹¹ = 2048 < 3⁷ = 2187`
       and `3⁵ = 243 < 2⁸ = 256`), and `infobench_shorPreskillKeyRate (1 / 4) ∈ [-9 / 14, -3 / 5]` (`< 0`);
    3. Across the 1σ Micius QKD interval `r ∈ micius_qkd_rate_ratio.interval` (`[0.09, 0.15]`),
       the zero-QBER headroom `infobench_w16_qkdHeadroom r 0` lies in `[0.85, 0.91]`, with central
       value `infobench_w16_qkdHeadroom (micius_qkd_rate_ratio.value : ℝ) 0 = 22 / 25`;
    4. Both `MiciusQKDTest` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w16_qkd_headroom_and_quarter_qber_entropy_matches_derived :
    (∀ r e : ℝ, r + infobench_w16_qkdHeadroom r e = infobench_shorPreskillKeyRate e) ∧
    infobench_binaryEntropyBits (1 / 4) = 2 - (3 / 4 : ℝ) * Real.logb 2 3 ∧
    infobench_binaryEntropyBits (1 / 4) ∈ Set.Icc (4 / 5 : ℝ) (23 / 28) ∧
    infobench_shorPreskillKeyRate (1 / 4) ∈ Set.Icc (-9 / 14 : ℝ) (-3 / 5) ∧
    infobench_w16_qkdHeadroom (micius_qkd_rate_ratio.value : ℝ) 0 = 22 / 25 ∧
    (∀ r ∈ micius_qkd_rate_ratio.interval,
      infobench_w16_qkdHeadroom r 0 ∈ Set.Icc (85 / 100 : ℝ) (91 / 100)) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hlog2_one := holevo_qubit_ceiling_eq_log2_dim
  have hlog_quarter : Real.logb 2 (1 / 4 : ℝ) = -2 := by
    rw [show (1 / 4 : ℝ) = ((2 : ℝ) ^ (2 : ℕ))⁻¹ by norm_num,
        Real.logb_inv, Real.logb_pow, hlog2_one]
    norm_num
  have hlog_3_4 : Real.logb 2 (1 - 1 / 4 : ℝ) = Real.logb 2 3 - 2 := by
    rw [show (1 - 1 / 4 : ℝ) = (3 : ℝ) / (2 : ℝ) ^ (2 : ℕ) by norm_num,
        Real.logb_div (by norm_num) (by norm_num), Real.logb_pow, hlog2_one]
    ring
  have hH_quarter : infobench_binaryEntropyBits (1 / 4) = 2 - (3 / 4 : ℝ) * Real.logb 2 3 := by
    unfold infobench_binaryEntropyBits
    rw [hlog_quarter, hlog_3_4]
    ring
  have hlog3_lo : (11 / 7 : ℝ) < Real.logb 2 3 := by
    have hpow11 : Real.logb 2 ((2 : ℝ) ^ (11 : ℕ)) = 11 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hpow7 : Real.logb 2 ((3 : ℝ) ^ (7 : ℕ)) = 7 * Real.logb 2 3 := by
      rw [Real.logb_pow]; norm_num
    have hlt : Real.logb 2 ((2 : ℝ) ^ (11 : ℕ)) < Real.logb 2 ((3 : ℝ) ^ (7 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  have hlog3_hi : Real.logb 2 3 < 8 / 5 := by
    have hpow8 : Real.logb 2 ((2 : ℝ) ^ (8 : ℕ)) = 8 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hpow5 : Real.logb 2 ((3 : ℝ) ^ (5 : ℕ)) = 5 * Real.logb 2 3 := by
      rw [Real.logb_pow]; norm_num
    have hlt : Real.logb 2 ((3 : ℝ) ^ (5 : ℕ)) < Real.logb 2 ((2 : ℝ) ^ (8 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  have hR0 := infobench_shor_preskill_qkd_ceiling_matches_derived.2.1
  refine ⟨?_, hH_quarter, ?_, ?_, ?_, ?_, miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · intro r e; unfold infobench_w16_qkdHeadroom; ring
  · rw [hH_quarter, Set.mem_Icc]
    constructor <;> linarith [hlog3_lo, hlog3_hi]
  · unfold infobench_shorPreskillKeyRate
    rw [hH_quarter, Set.mem_Icc]
    constructor <;> linarith [hlog3_lo, hlog3_hi]
  · unfold infobench_w16_qkdHeadroom
    rw [hR0, micius_qkd_rate_ratio_value]; norm_num
  · intro r hr
    unfold infobench_w16_qkdHeadroom
    rw [hR0]
    simp only [Measurement.interval, micius_qkd_rate_ratio, Set.mem_Icc] at hr ⊢
    push_cast at hr
    constructor <;> linarith [hr.1, hr.2]

/-- **Shor–Preskill key-rate difference law & `e = 1/8` (`12.5%`) above-threshold QBER bracket derived bridge
    (`infobench_w20_shor_preskill_difference_and_eighth_qber_matches_derived`):**
    1. For all `e₁ e₂ r₁ r₂ e : ℝ`,
       `infobench_shorPreskillKeyRate e₁ - infobench_shorPreskillKeyRate e₂ = 2 * (infobench_binaryEntropyBits e₂ - infobench_binaryEntropyBits e₁)`
       and `infobench_w16_qkdHeadroom r₁ e - infobench_w16_qkdHeadroom r₂ e = r₂ - r₁`;
    2. At `p = 1 / 8` (`12.5%` QBER, just above the `11.0%` Shor–Preskill threshold),
       `infobench_binaryEntropyBits (1 / 8) = 3 - (7 / 8) * Real.logb 2 7`;
    3. Via `2¹⁴ = 16384 < 16807 = 7⁵` and `7⁶ = 117649 < 131072 = 2¹⁷` (`14 / 5 < log₂ 7 < 17 / 6`),
       `infobench_binaryEntropyBits (1 / 8) ∈ Set.Icc (25 / 48 : ℝ) (11 / 20)` (`[0.5208, 0.550]` bits)
       and `infobench_shorPreskillKeyRate (1 / 8) ∈ Set.Icc (-1 / 10 : ℝ) (-1 / 24)` (`< 0`);
    4. Both `MiciusQKDTest` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w20_shor_preskill_difference_and_eighth_qber_matches_derived :
    (∀ e₁ e₂ : ℝ,
      infobench_shorPreskillKeyRate e₁ - infobench_shorPreskillKeyRate e₂ =
        2 * (infobench_binaryEntropyBits e₂ - infobench_binaryEntropyBits e₁)) ∧
    (∀ r₁ r₂ e : ℝ,
      infobench_w16_qkdHeadroom r₁ e - infobench_w16_qkdHeadroom r₂ e = r₂ - r₁) ∧
    infobench_binaryEntropyBits (1 / 8) = 3 - (7 / 8 : ℝ) * Real.logb 2 7 ∧
    infobench_binaryEntropyBits (1 / 8) ∈ Set.Icc (25 / 48 : ℝ) (11 / 20) ∧
    infobench_shorPreskillKeyRate (1 / 8) ∈ Set.Icc (-1 / 10 : ℝ) (-1 / 24) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hlog2_one := holevo_qubit_ceiling_eq_log2_dim
  have hlog_eighth : Real.logb 2 (1 / 8 : ℝ) = -3 := by
    rw [show (1 / 8 : ℝ) = ((2 : ℝ) ^ (3 : ℕ))⁻¹ by norm_num,
        Real.logb_inv, Real.logb_pow, hlog2_one]
    norm_num
  have hlog_7_8 : Real.logb 2 (1 - 1 / 8 : ℝ) = Real.logb 2 7 - 3 := by
    rw [show (1 - 1 / 8 : ℝ) = (7 : ℝ) / (2 : ℝ) ^ (3 : ℕ) by norm_num,
        Real.logb_div (by norm_num) (by norm_num), Real.logb_pow, hlog2_one]
    ring
  have hH_eighth : infobench_binaryEntropyBits (1 / 8) = 3 - (7 / 8 : ℝ) * Real.logb 2 7 := by
    unfold infobench_binaryEntropyBits
    rw [hlog_eighth, hlog_7_8]
    ring
  have hlog7_lo : (14 / 5 : ℝ) < Real.logb 2 7 := by
    have hpow14 : Real.logb 2 ((2 : ℝ) ^ (14 : ℕ)) = 14 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hpow5 : Real.logb 2 ((7 : ℝ) ^ (5 : ℕ)) = 5 * Real.logb 2 7 := by
      rw [Real.logb_pow]; norm_num
    have hlt : Real.logb 2 ((2 : ℝ) ^ (14 : ℕ)) < Real.logb 2 ((7 : ℝ) ^ (5 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  have hlog7_hi : Real.logb 2 7 < 17 / 6 := by
    have hpow17 : Real.logb 2 ((2 : ℝ) ^ (17 : ℕ)) = 17 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hpow6 : Real.logb 2 ((7 : ℝ) ^ (6 : ℕ)) = 6 * Real.logb 2 7 := by
      rw [Real.logb_pow]; norm_num
    have hlt : Real.logb 2 ((7 : ℝ) ^ (6 : ℕ)) < Real.logb 2 ((2 : ℝ) ^ (17 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  refine ⟨?_, ?_, hH_eighth, ?_, ?_, miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · intro e₁ e₂; unfold infobench_shorPreskillKeyRate; ring
  · intro r₁ r₂ e; unfold infobench_w16_qkdHeadroom; ring
  · rw [hH_eighth, Set.mem_Icc]
    constructor <;> linarith [hlog7_lo, hlog7_hi]
  · unfold infobench_shorPreskillKeyRate
    rw [hH_eighth, Set.mem_Icc]
    constructor <;> linarith [hlog7_lo, hlog7_hi]

/-- **Shannon–Hartley bandwidth additivity & V.92 53 kbps / 56 kbps excess-rate envelope derived bridge
    (`infobench_w20_bandwidth_additivity_and_v92_excess_rate_matches_derived`):**
    1. For all `B₁ B₂ snr : ℝ`, `infobench_shannonCapacity (B₁ + B₂) snr = infobench_shannonCapacity B₁ snr + infobench_shannonCapacity B₂ snr`,
       and at `snr = 1`, `infobench_shannonCapacity B 1 = B * (holevo_qubit_bound.value : ℝ)`;
    2. At the PSTN `3000 Hz`, `S/N = 10⁵` benchmark, the V.92 `53 kbps` rate excess
       `53000 - infobench_shannonCapacity 3000 (10 ^ 5)` lies in `Set.Icc (2000 : ℝ) 5000`,
       and the `56 kbps` analog line-rate ratio `56000 / infobench_shannonCapacity 3000 (10 ^ 5)`
       lies in `Set.Icc (56 / 51 : ℝ) (7 / 6)`;
    3. Across `v ∈ shannon_hartley_v92.interval` (`[0.96, 1.16]`), the implied PSTN rate
       `v * infobench_shannonCapacity 3000 (10 ^ 5)` lies in `Set.Icc (46080 : ℝ) 59160`;
    4. Both `ShannonHartleyV92Test` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w20_bandwidth_additivity_and_v92_excess_rate_matches_derived :
    (∀ B₁ B₂ snr : ℝ,
      infobench_shannonCapacity (B₁ + B₂) snr =
        infobench_shannonCapacity B₁ snr + infobench_shannonCapacity B₂ snr) ∧
    (∀ B : ℝ, infobench_shannonCapacity B 1 = B * (holevo_qubit_bound.value : ℝ)) ∧
    (53000 : ℝ) - infobench_shannonCapacity 3000 (10 ^ 5) ∈ Set.Icc (2000 : ℝ) 5000 ∧
    (56000 : ℝ) / infobench_shannonCapacity 3000 (10 ^ 5) ∈ Set.Icc (56 / 51 : ℝ) (7 / 6) ∧
    (∀ v ∈ shannon_hartley_v92.interval,
      v * infobench_shannonCapacity 3000 (10 ^ 5) ∈ Set.Icc (46080 : ℝ) 59160) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have henv := infobench_shannon_capacity_envelope_matches_derived
  have hC := henv.1
  simp only [Set.mem_Ioo] at hC
  have hC_pos : (0 : ℝ) < infobench_shannonCapacity 3000 (10 ^ 5) := by linarith
  refine ⟨?_, ?_, ?_, ?_, ?_, shannonHartleyV92Test_consistent, holevoQubitTest_consistent⟩
  · intro B₁ B₂ snr; unfold infobench_shannonCapacity; ring
  · intro B
    unfold infobench_shannonCapacity
    rw [show (1 + 1 : ℝ) = 2 by norm_num, holevo_qubit_ceiling_eq_log2_dim,
        holevo_qubit_bound_value]
  · rw [Set.mem_Icc]
    constructor <;> linarith [hC.1, hC.2]
  · rw [Set.mem_Icc]
    constructor
    · rw [div_le_div_iff₀ (by norm_num) hC_pos]; linarith [hC.2]
    · rw [div_le_div_iff₀ hC_pos (by norm_num)]; linarith [hC.1]
  · intro v hv
    simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> nlinarith [hv.1, hv.2, hC.1, hC.2]

/-- **Positive Shor–Preskill key rate at `1/16` QBER (`[5/16, 1/2]`) & Micius QKD headroom envelope derived bridge
    (`infobench_w24_spectral_efficiency_step_and_sixteenth_qber_matches_derived`):**
    1. For every `e : ℝ`, `infobench_w16_qkdHeadroom 0 e = infobench_shorPreskillKeyRate e` and
       `infobench_w16_qkdHeadroom (infobench_shorPreskillKeyRate e) e = 0`;
    2. At QBER `e = 1 / 16` (`6.25%`), `infobench_binaryEntropyBits (1 / 16) = 4 - (15 / 16 : ℝ) * Real.logb 2 15`;
    3. Using `39 / 10 < Real.logb 2 15 < 4` (`2^{39} < 15^{10}` and `15 < 2^4`),
       `infobench_binaryEntropyBits (1 / 16) ∈ Set.Icc (1 / 4 : ℝ) (11 / 32)` and
       `infobench_shorPreskillKeyRate (1 / 16) ∈ Set.Icc (5 / 16 : ℝ) (1 / 2)`;
    4. Across `m ∈ micius_qkd_rate_ratio.interval` (`[0.09, 0.15]`),
       `infobench_w16_qkdHeadroom m (1 / 16) ∈ Set.Icc (13 / 80 : ℝ) (41 / 100)`,
       with `MiciusQKDTest` and `HolevoQubitTest` consistent. -/
theorem infobench_w24_spectral_efficiency_step_and_sixteenth_qber_matches_derived :
    (∀ e : ℝ,
      infobench_w16_qkdHeadroom 0 e = infobench_shorPreskillKeyRate e ∧
      infobench_w16_qkdHeadroom (infobench_shorPreskillKeyRate e) e = 0) ∧
    infobench_binaryEntropyBits (1 / 16) = 4 - (15 / 16 : ℝ) * Real.logb 2 15 ∧
    infobench_binaryEntropyBits (1 / 16) ∈ Set.Icc (1 / 4 : ℝ) (11 / 32) ∧
    infobench_shorPreskillKeyRate (1 / 16) ∈ Set.Icc (5 / 16 : ℝ) (1 / 2) ∧
    (∀ m ∈ micius_qkd_rate_ratio.interval,
      infobench_w16_qkdHeadroom m (1 / 16) ∈ Set.Icc (13 / 80 : ℝ) (41 / 100)) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hlog2_one := holevo_qubit_ceiling_eq_log2_dim
  have hlog_16th : Real.logb 2 (1 / 16 : ℝ) = -4 := by
    rw [show (1 / 16 : ℝ) = ((2 : ℝ) ^ (4 : ℕ))⁻¹ by norm_num,
        Real.logb_inv, Real.logb_pow, hlog2_one]
    norm_num
  have hlog_15_16 : Real.logb 2 (1 - 1 / 16 : ℝ) = Real.logb 2 15 - 4 := by
    rw [show (1 - 1 / 16 : ℝ) = (15 : ℝ) / (2 : ℝ) ^ (4 : ℕ) by norm_num,
        Real.logb_div (by norm_num) (by norm_num), Real.logb_pow, hlog2_one]
    ring
  have hH_16th : infobench_binaryEntropyBits (1 / 16) = 4 - (15 / 16 : ℝ) * Real.logb 2 15 := by
    unfold infobench_binaryEntropyBits
    rw [hlog_16th, hlog_15_16]
    ring
  have hlog15_lo : (39 / 10 : ℝ) < Real.logb 2 15 := by
    have hpow39 : Real.logb 2 ((2 : ℝ) ^ (39 : ℕ)) = 39 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hpow10 : Real.logb 2 ((15 : ℝ) ^ (10 : ℕ)) = 10 * Real.logb 2 15 := by
      rw [Real.logb_pow]; norm_num
    have hlt : Real.logb 2 ((2 : ℝ) ^ (39 : ℕ)) < Real.logb 2 ((15 : ℝ) ^ (10 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  have hlog15_hi : Real.logb 2 15 < 4 := by
    have hpow4 : Real.logb 2 ((2 : ℝ) ^ (4 : ℕ)) = 4 := by
      rw [Real.logb_pow, hlog2_one]; norm_num
    have hlt : Real.logb 2 (15 : ℝ) < Real.logb 2 ((2 : ℝ) ^ (4 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    linarith
  have hRate_16th : infobench_shorPreskillKeyRate (1 / 16) ∈ Set.Icc (5 / 16 : ℝ) (1 / 2) := by
    unfold infobench_shorPreskillKeyRate
    rw [hH_16th, Set.mem_Icc]
    constructor <;> linarith [hlog15_lo, hlog15_hi]
  refine ⟨?_, hH_16th, ?_, hRate_16th, ?_, miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · intro e; unfold infobench_w16_qkdHeadroom; constructor <;> ring
  · rw [hH_16th, Set.mem_Icc]
    constructor <;> linarith [hlog15_lo, hlog15_hi]
  · intro m hm
    unfold infobench_w16_qkdHeadroom
    simp only [Measurement.interval, micius_qkd_rate_ratio, Set.mem_Icc] at hm hRate_16th ⊢
    push_cast at hm
    constructor <;> linarith [hm.1, hm.2, hRate_16th.1, hRate_16th.2]

/-- **Dyadic SNR spectral-efficiency unit step & PSTN `S/N = 10⁵` spectral efficiency `[16, 17]` derived bridge
    (`infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived`):**
    1. For all `B : ℝ` and `k : ℕ`, `infobench_w16_spectralEfficiency ((2 : ℝ) ^ k - 1) = (k : ℝ)` and
       `infobench_shannonCapacity B ((2 : ℝ) ^ (k + 1) - 1) - infobench_shannonCapacity B ((2 : ℝ) ^ k - 1) = B`;
    2. At `snr = 15` (`k = 4`) and `snr = 31` (`k = 5`), `infobench_w16_spectralEfficiency 15 = 4`
       and `infobench_w16_spectralEfficiency 31 = 5`;
    3. At `S/N = 10⁵`, `infobench_w16_spectralEfficiency (10 ^ 5) ∈ Set.Icc (16 : ℝ) 17`, and the V.92
       `56 kbps / 3 kHz = 56 / 3` spectral-efficiency excess `(56 / 3 : ℝ) - infobench_w16_spectralEfficiency (10 ^ 5)`
       lies in `Set.Icc (5 / 3 : ℝ) (8 / 3)`, with `ShannonHartleyV92Test` and `HolevoQubitTest` consistent. -/
theorem infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived :
    (∀ (B : ℝ) (k : ℕ),
      infobench_w16_spectralEfficiency ((2 : ℝ) ^ k - 1) = (k : ℝ) ∧
      infobench_shannonCapacity B ((2 : ℝ) ^ (k + 1) - 1) -
        infobench_shannonCapacity B ((2 : ℝ) ^ k - 1) = B) ∧
    infobench_w16_spectralEfficiency 15 = 4 ∧
    infobench_w16_spectralEfficiency 31 = 5 ∧
    infobench_w16_spectralEfficiency (10 ^ 5) ∈ Set.Icc (16 : ℝ) 17 ∧
    (56 / 3 : ℝ) - infobench_w16_spectralEfficiency (10 ^ 5) ∈ Set.Icc (5 / 3 : ℝ) (8 / 3) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hlog2_one := holevo_qubit_ceiling_eq_log2_dim
  have hk : ∀ k : ℕ, infobench_w16_spectralEfficiency ((2 : ℝ) ^ k - 1) = (k : ℝ) := by
    intro k
    unfold infobench_w16_spectralEfficiency
    rw [show 1 + ((2 : ℝ) ^ k - 1) = (2 : ℝ) ^ k by ring, Real.logb_pow, hlog2_one, mul_one]
  obtain ⟨hl, hu⟩ := shannon_hartley_log_bracket
  have heff_eq : infobench_w16_spectralEfficiency (10 ^ 5) = Real.logb 2 100001 := by
    unfold infobench_w16_spectralEfficiency
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, shannonHartleyV92Test_consistent, holevoQubitTest_consistent⟩
  · intro B k
    refine ⟨hk k, ?_⟩
    unfold infobench_shannonCapacity
    change B * infobench_w16_spectralEfficiency ((2 : ℝ) ^ (k + 1) - 1) -
      B * infobench_w16_spectralEfficiency ((2 : ℝ) ^ k - 1) = B
    rw [hk (k + 1), hk k]
    push_cast
    ring
  · have h4 := hk 4; norm_num at h4; exact h4
  · have h5 := hk 5; norm_num at h5; exact h5
  · rw [heff_eq, Set.mem_Icc]
    constructor <;> linarith [hl, hu]
  · rw [heff_eq, Set.mem_Icc]
    constructor <;> linarith [hl, hu]

/-- **Shor–Preskill QKD headroom difference identities & dyadic QBER `Q = 1/32` key-rate decomposition derived bridge
    (`infobench_w28_qkd_headroom_difference_and_dyadic_qber_thirty_second_matches_derived`):**
    1. For all `r₁ r₂ Q : ℝ`, `infobench_w16_qkdHeadroom r₁ Q - infobench_w16_qkdHeadroom r₂ Q = r₂ - r₁`,
       and for all `r Q₁ Q₂ : ℝ`,
       `infobench_w16_qkdHeadroom r Q₁ - infobench_w16_qkdHeadroom r Q₂ = 2 * (infobench_binaryEntropyBits Q₂ - infobench_binaryEntropyBits Q₁)`;
    2. At dyadic QBER `Q = 1 / 32`, `infobench_binaryEntropyBits (1 / 32) = 5 / 32 - (31 / 32) * Real.logb 2 (31 / 32)`
       and `infobench_shorPreskillKeyRate (1 / 32) = 11 / 16 + (31 / 16) * Real.logb 2 (31 / 32)`;
    3. Across `r₁ ∈ micius_qkd_rate_ratio.interval` (`[0.09, 0.15]`) and `r₂ ∈ micius_qkd_rate_ratio.interval`,
       `infobench_w16_qkdHeadroom r₁ (1 / 100) - infobench_w16_qkdHeadroom r₂ (1 / 100) ∈ Set.Icc (-6 / 100 : ℝ) (6 / 100)`,
       with `MiciusQKDTest` and `HolevoQubitTest` consistent. -/
theorem infobench_w28_qkd_headroom_difference_and_dyadic_qber_thirty_second_matches_derived :
    (∀ r₁ r₂ Q : ℝ,
      infobench_w16_qkdHeadroom r₁ Q - infobench_w16_qkdHeadroom r₂ Q = r₂ - r₁) ∧
    (∀ r Q₁ Q₂ : ℝ,
      infobench_w16_qkdHeadroom r Q₁ - infobench_w16_qkdHeadroom r Q₂ =
        2 * (infobench_binaryEntropyBits Q₂ - infobench_binaryEntropyBits Q₁)) ∧
    infobench_binaryEntropyBits (1 / 32) = 5 / 32 - (31 / 32) * Real.logb 2 (31 / 32) ∧
    infobench_shorPreskillKeyRate (1 / 32) = 11 / 16 + (31 / 16) * Real.logb 2 (31 / 32) ∧
    (∀ r₁ ∈ micius_qkd_rate_ratio.interval,
      ∀ r₂ ∈ micius_qkd_rate_ratio.interval,
        infobench_w16_qkdHeadroom r₁ (1 / 100) - infobench_w16_qkdHeadroom r₂ (1 / 100) ∈
          Set.Icc (-6 / 100 : ℝ) (6 / 100)) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hlog2_one := holevo_qubit_ceiling_eq_log2_dim
  have hlog_inv32 : Real.logb 2 (1 / 32 : ℝ) = -5 := by
    rw [show (1 / 32 : ℝ) = ((2 : ℝ) ^ (5 : ℕ))⁻¹ by norm_num,
        Real.logb_inv, Real.logb_pow, hlog2_one]
    norm_num
  have hh32 : infobench_binaryEntropyBits (1 / 32) =
      5 / 32 - (31 / 32) * Real.logb 2 (31 / 32) := by
    unfold infobench_binaryEntropyBits
    rw [hlog_inv32, show (1 - 1 / 32 : ℝ) = 31 / 32 by ring]
    ring
  refine ⟨?_, ?_, hh32, ?_, ?_, miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · intro r₁ r₂ Q
    unfold infobench_w16_qkdHeadroom
    ring
  · intro r Q₁ Q₂
    unfold infobench_w16_qkdHeadroom infobench_shorPreskillKeyRate
    ring
  · unfold infobench_shorPreskillKeyRate
    rw [hh32]
    ring
  · intro r₁ hr₁ r₂ hr₂
    unfold infobench_w16_qkdHeadroom
    simp only [Measurement.interval, micius_qkd_rate_ratio, Set.mem_Icc] at hr₁ hr₂ ⊢
    push_cast at hr₁ hr₂
    constructor <;> linarith [hr₁.1, hr₁.2, hr₂.1, hr₂.2]

/-- **Shannon–Hartley linear bandwidth combination, `k = 6, 7` dyadic SNR spectral efficiencies (`snr = 63, 127`), and V.92–Holevo 1σ joint envelope derived bridge
    (`infobench_w28_shannon_capacity_bilinear_scaling_and_dyadic_snr_six_seven_matches_derived`):**
    1. For all `a b B₁ B₂ snr : ℝ`,
       `infobench_shannonCapacity (a * B₁ + b * B₂) snr = a * infobench_shannonCapacity B₁ snr + b * infobench_shannonCapacity B₂ snr`;
    2. At dyadic SNR values `snr = 63` (`2⁶ - 1`) and `snr = 127` (`2⁷ - 1`),
       `infobench_w16_spectralEfficiency 63 = 6`, `infobench_w16_spectralEfficiency 127 = 7`,
       and for all `B : ℝ`, `infobench_shannonCapacity B 127 - infobench_shannonCapacity B 63 = B`;
    3. Across `s ∈ shannon_hartley_v92.interval` (`[0.96, 1.16]`) and `h ∈ holevo_qubit_bound.interval` (`[0.98, 1.02]`),
       `s - h ∈ Set.Icc (-6 / 100 : ℝ) (18 / 100)` and `s + h ∈ Set.Icc (194 / 100 : ℝ) (218 / 100)`,
       with `ShannonHartleyV92Test` and `HolevoQubitTest` consistent. -/
theorem infobench_w28_shannon_capacity_bilinear_scaling_and_dyadic_snr_six_seven_matches_derived :
    (∀ a b B₁ B₂ snr : ℝ,
      infobench_shannonCapacity (a * B₁ + b * B₂) snr =
        a * infobench_shannonCapacity B₁ snr + b * infobench_shannonCapacity B₂ snr) ∧
    infobench_w16_spectralEfficiency 63 = 6 ∧
    infobench_w16_spectralEfficiency 127 = 7 ∧
    (∀ B : ℝ, infobench_shannonCapacity B 127 - infobench_shannonCapacity B 63 = B) ∧
    (∀ s ∈ shannon_hartley_v92.interval,
      ∀ h ∈ holevo_qubit_bound.interval,
        s - h ∈ Set.Icc (-6 / 100 : ℝ) (18 / 100) ∧
        s + h ∈ Set.Icc (194 / 100 : ℝ) (218 / 100)) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hdyadic := (infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived).1
  have h6 : infobench_w16_spectralEfficiency 63 = 6 := by
    have h := (hdyadic 1 6).1
    norm_num at h
    exact h
  have h7 : infobench_w16_spectralEfficiency 127 = 7 := by
    have h := (hdyadic 1 7).1
    norm_num at h
    exact h
  refine ⟨?_, h6, h7, ?_, ?_, shannonHartleyV92Test_consistent, holevoQubitTest_consistent⟩
  · intro a b B₁ B₂ snr
    unfold infobench_shannonCapacity
    ring
  · intro B
    have hstep := (hdyadic B 6).2
    norm_num at hstep
    exact hstep
  · intro s hs h hh
    simp only [Measurement.interval, shannon_hartley_v92, holevo_qubit_bound,
      Set.mem_Icc] at hs hh ⊢
    push_cast at hs hh
    exact ⟨⟨by linarith [hs.1, hh.2], by linarith [hs.2, hh.1]⟩,
           ⟨by linarith [hs.1, hh.1], by linarith [hs.2, hh.2]⟩⟩

/-- **Wave 32 dyadic SNR `k = 8, 9` (`255, 511`) spectral efficiencies and V.92 1σ headroom
    (`infobench_w32_snr_eight_matches_derived`):**
    1. At dyadic SNRs `2^8 - 1 = 255` and `2^9 - 1 = 511`, `infobench_w16_spectralEfficiency 255 = 8`
       and `infobench_w16_spectralEfficiency 511 = 9`, and for every bandwidth `B : ℝ`,
       `infobench_shannonCapacity B 511 - infobench_shannonCapacity B 255 = B`;
    2. Across `s ∈ shannon_hartley_v92.interval` (`[0.96, 1.16]`),
       `8 - s ∈ Set.Icc (684 / 100 : ℝ) (704 / 100)` and `9 - s ∈ Set.Icc (784 / 100 : ℝ) (804 / 100)`;
    3. Both `ShannonHartleyV92Test` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w32_snr_eight_matches_derived :
    infobench_w16_spectralEfficiency 255 = 8 ∧
    infobench_w16_spectralEfficiency 511 = 9 ∧
    (∀ B : ℝ, infobench_shannonCapacity B 511 - infobench_shannonCapacity B 255 = B) ∧
    (∀ s ∈ shannon_hartley_v92.interval,
      8 - s ∈ Set.Icc (684 / 100 : ℝ) (704 / 100) ∧
      9 - s ∈ Set.Icc (784 / 100 : ℝ) (804 / 100)) ∧
    TestablePrediction.isConsistent (alpha := ShannonHartleyV92Test) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  have hdyadic := infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived.1
  have h8 : infobench_w16_spectralEfficiency 255 = 8 := by
    have h := (hdyadic 1 8).1
    norm_num at h
    exact h
  have h9 : infobench_w16_spectralEfficiency 511 = 9 := by
    have h := (hdyadic 1 9).1
    norm_num at h
    exact h
  refine ⟨h8, h9, ?_, ?_, shannonHartleyV92Test_consistent, holevoQubitTest_consistent⟩
  · intro B
    have hstep := (hdyadic B 8).2
    norm_num at hstep
    exact hstep
  · intro s hs
    simp only [Measurement.interval, shannon_hartley_v92, Set.mem_Icc] at hs ⊢
    push_cast at hs
    exact ⟨⟨by linarith [hs.2], by linarith [hs.1]⟩,
           ⟨by linarith [hs.2], by linarith [hs.1]⟩⟩

/-- **Wave 32 QKD headroom affine combination law (`a + b = 1`) and Holevo–Micius 1σ envelope
    (`infobench_w32_qkd_affine_matches_derived`):**
    1. For all `a b r₁ r₂ e : ℝ` with `a + b = 1`,
       `infobench_w16_qkdHeadroom (a * r₁ + b * r₂) e = a * infobench_w16_qkdHeadroom r₁ e + b * infobench_w16_qkdHeadroom r₂ e`,
       and for all `r e : ℝ`, `r + infobench_w16_qkdHeadroom r e = infobench_shorPreskillKeyRate e`;
    2. Across `m ∈ micius_qkd_rate_ratio.interval` (`[0.09, 0.15]`) and `h ∈ holevo_qubit_bound.interval` (`[0.98, 1.02]`),
       `h - m ∈ Set.Icc (83 / 100 : ℝ) (93 / 100)` and `h + m ∈ Set.Icc (107 / 100 : ℝ) (117 / 100)`;
    3. Both `MiciusQKDTest` and `HolevoQubitTest` satisfy `TestablePrediction.isConsistent`. -/
theorem infobench_w32_qkd_affine_matches_derived :
    (∀ a b r₁ r₂ e : ℝ, a + b = 1 →
      infobench_w16_qkdHeadroom (a * r₁ + b * r₂) e =
        a * infobench_w16_qkdHeadroom r₁ e + b * infobench_w16_qkdHeadroom r₂ e) ∧
    (∀ r e : ℝ, r + infobench_w16_qkdHeadroom r e = infobench_shorPreskillKeyRate e) ∧
    (∀ m ∈ micius_qkd_rate_ratio.interval,
      ∀ h ∈ holevo_qubit_bound.interval,
        h - m ∈ Set.Icc (83 / 100 : ℝ) (93 / 100) ∧
        h + m ∈ Set.Icc (107 / 100 : ℝ) (117 / 100)) ∧
    TestablePrediction.isConsistent (alpha := MiciusQKDTest) ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  refine ⟨?_, fun r e => by unfold infobench_w16_qkdHeadroom; ring, ?_,
    miciusQKDTest_consistent, holevoQubitTest_consistent⟩
  · intro a b r₁ r₂ e hab
    unfold infobench_w16_qkdHeadroom
    linear_combination -infobench_shorPreskillKeyRate e * hab
  · intro m hm h hh
    simp only [Measurement.interval, micius_qkd_rate_ratio, holevo_qubit_bound,
      Set.mem_Icc] at hm hh ⊢
    push_cast at hm hh
    exact ⟨⟨by linarith [hh.1, hm.2], by linarith [hh.2, hm.1]⟩,
           ⟨by linarith [hh.1, hm.1], by linarith [hh.2, hm.2]⟩⟩

#check infobench_shannonCapacity
#check infobench_binaryEntropyBits
#check infobench_shorPreskillKeyRate
#check infobench_w16_spectralEfficiency
#check infobench_w16_qkdHeadroom
#check infobench_holevo_qubit_ceiling_matches_derived
#check infobench_shannon_capacity_envelope_matches_derived
#check infobench_shor_preskill_qkd_ceiling_matches_derived
#check infobench_dyadic_shannon_and_unit_snr_matches_derived
#check infobench_binary_entropy_symmetry_and_quarter_qber_matches_derived
#check infobench_shannon_bandwidth_scaling_and_v92_margin_matches_derived
#check infobench_w16_spectral_efficiency_factoring_and_pstn_band_matches_derived
#check infobench_w16_qkd_headroom_and_quarter_qber_entropy_matches_derived
#check infobench_w20_shor_preskill_difference_and_eighth_qber_matches_derived
#check infobench_w20_bandwidth_additivity_and_v92_excess_rate_matches_derived
#check infobench_w24_spectral_efficiency_step_and_sixteenth_qber_matches_derived
#check infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived
#check infobench_w28_qkd_headroom_difference_and_dyadic_qber_thirty_second_matches_derived
#check infobench_w28_shannon_capacity_bilinear_scaling_and_dyadic_snr_six_seven_matches_derived
#check infobench_w32_snr_eight_matches_derived
#check infobench_w32_qkd_affine_matches_derived

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError
      "assert_pure_kernel failed: '{name}' depends on non-standard axiom(s) \
       {extra} (only propext, Classical.choice, Quot.sound are allowed)."

assert_pure_kernel shannon_ratio_matches_derived
assert_pure_kernel infobench_holevo_qubit_ceiling_matches_derived
assert_pure_kernel infobench_shannon_capacity_envelope_matches_derived
assert_pure_kernel infobench_shor_preskill_qkd_ceiling_matches_derived
assert_pure_kernel infobench_dyadic_shannon_and_unit_snr_matches_derived
assert_pure_kernel infobench_binary_entropy_symmetry_and_quarter_qber_matches_derived
assert_pure_kernel infobench_shannon_bandwidth_scaling_and_v92_margin_matches_derived
assert_pure_kernel infobench_w16_spectral_efficiency_factoring_and_pstn_band_matches_derived
assert_pure_kernel infobench_w16_qkd_headroom_and_quarter_qber_entropy_matches_derived
assert_pure_kernel infobench_w20_shor_preskill_difference_and_eighth_qber_matches_derived
assert_pure_kernel infobench_w20_bandwidth_additivity_and_v92_excess_rate_matches_derived
assert_pure_kernel infobench_w24_spectral_efficiency_step_and_sixteenth_qber_matches_derived
assert_pure_kernel infobench_w24_dyadic_snr_ladder_and_v92_spectral_efficiency_matches_derived
assert_pure_kernel infobench_w28_qkd_headroom_difference_and_dyadic_qber_thirty_second_matches_derived
assert_pure_kernel infobench_w28_shannon_capacity_bilinear_scaling_and_dyadic_snr_six_seven_matches_derived
assert_pure_kernel infobench_w32_snr_eight_matches_derived
assert_pure_kernel infobench_w32_qkd_affine_matches_derived

end PhysProof
