/- @dashboard
id: gw250114_ringdown_test
label: GW250114 Black-Hole Spectroscopy — Kerr deviations consistent with zero
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: The loudest black-hole merger yet recorded, analysed as a spectroscopy experiment. General relativity predicts that a remnant Kerr hole rings at frequencies and damping times fixed entirely by its mass and spin, so every fractional deviation parameter is exactly zero. LVK report the 220 mode constrained to a few percent and the first overtone to tens of percent, with the mass and spin inferred separately from the inspiral and the post-merger agreeing. This file records five such null parameters against pre-registered tolerances.
relevance: The area-theorem side of GW250114 is already formalized (Foundations/Holography/AreaTheoremGW250114.lean, and the two horizon-area Measurements in GravitationalWaveTest.lean), and both files advertise "Kerr-uniqueness consistent" in prose. This benchmark closes that advertised-but-unproved claim with the actual spectroscopy numbers. The theoretical content is a null: for a Kerr remnant every fractional deviation vanishes identically, so the measurement can only ever fail, never confirm by construction — the cleanest shape a benchmark can have. Domain cosmology_gravity gains 7 benchmarks.
diffRationale: Seven Measurements (three quasinormal-mode deviation parameters, two inspiral-versus-postmerger consistency parameters, and the 220 frequency and damping time as scale context) with symmetric-superset uncertainties over the published asymmetric credible intervals, each with a TestablePrediction instance and consistency proof, a conjunction recording that all five deviations bracket the GR null, and a falsifier. Bands are pre-registered tolerances, not derived — no Kerr quasinormal-mode spectrum exists in the library, and the module says so.
ref: LIGO-Virgo-KAGRA (2025), arXiv:2509.08099
url: https://doi.org/10.48550/arXiv.2509.08099
links:
  - LVK 2025: Black Hole Spectroscopy and Tests of General Relativity with GW250114 | https://doi.org/10.48550/arXiv.2509.08099 | paper
  - LVK 2025: GW250114 discovery paper (horizon areas, Hawking area theorem) | https://doi.org/10.48550/arXiv.2509.08054 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
When two black holes finish merging, the leftover hole rings like a struck bell and then goes quiet. Einstein's theory makes an unusually rigid promise about that ringing: the pitch and the fade time are fixed entirely by the hole's mass and spin, with nothing else allowed to matter. This file records the loudest such ringing yet heard and how far its pitch and fade sit from the predicted values — the answer being "zero, to within a few percent" for the main tone. It also records that the mass and spin read off the spiralling-in phase agree with those read off the ringing afterwards, which is a second, independent way for the theory to have been caught out and was not.
confidence: 86
breaks: The bell image suggests we compute the predicted pitch here — we do not. No Kerr ringing spectrum exists in this library, so the tolerance bands are pre-registered by hand rather than derived, and the benchmark tests only that the published deviations sit inside them.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="24" cy="30" r="7" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="42" cy="30" r="5.5" fill="var(--text2)" stroke="var(--text2)"/>
  <path d="M14 52 Q20 44 26 52 T38 52 T50 52" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M50 52 Q56 47 62 52 T70 52" stroke="var(--green)" stroke-width="1.4"/>
  <line x1="10" y1="66" x2="70" y2="66" stroke="var(--text2)"/>
  <line x1="40" y1="70" x2="40" y2="62" stroke="var(--amber)" stroke-width="2.2"/>
  <text x="43" y="74" font-size="7" fill="var(--amber)" stroke="none">δ=0</text>
</svg>
-/
/- @experiment
- name: gw250114_delta_f_220
  display_name: "GW250114 fractional deviation of the 220 QNM frequency"
  lean_def: gw250114_delta_f_220
  value: 0.02
  uncertainty: 0.02
  unit: "dimensionless (fractional deviation from the Kerr 220 frequency)"
  theory_bound: "[-0.1, 0.1]"
  theory_bound_name: "General relativity: Kerr remnant, deviation exactly zero"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (pSEOBNR full inspiral-merger-ringdown analysis)"
  witness_level: intended
- name: gw250114_delta_tau_220
  display_name: "GW250114 fractional deviation of the 220 QNM damping time"
  lean_def: gw250114_delta_tau_220
  value: -0.01
  uncertainty: 0.10
  unit: "dimensionless (fractional deviation from the Kerr 220 damping time)"
  theory_bound: "[-0.3, 0.3]"
  theory_bound_name: "General relativity: Kerr remnant, deviation exactly zero"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (pSEOBNR full inspiral-merger-ringdown analysis)"
  witness_level: intended
- name: gw250114_delta_f_221
  display_name: "GW250114 fractional deviation of the 221 overtone frequency"
  lean_def: gw250114_delta_f_221
  value: 0.09
  uncertainty: 0.30
  unit: "dimensionless (fractional deviation from the Kerr 221 frequency)"
  theory_bound: "[-1, 1]"
  theory_bound_name: "General relativity: Kerr remnant, deviation exactly zero"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (ringdown-only 220+221 model from t >= 6 t_Mf)"
  witness_level: intended
- name: gw250114_imr_delta_mass
  display_name: "GW250114 inspiral-vs-postmerger remnant mass consistency"
  lean_def: gw250114_imr_delta_mass
  value: 0.02
  uncertainty: 0.07
  unit: "dimensionless (fractional remnant-mass difference between signal portions)"
  theory_bound: "[-0.35, 0.35]"
  theory_bound_name: "General relativity: one remnant, so the difference is exactly zero"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (inspiral-merger-ringdown consistency test)"
  witness_level: intended
- name: gw250114_imr_delta_spin
  display_name: "GW250114 inspiral-vs-postmerger remnant spin consistency"
  lean_def: gw250114_imr_delta_spin
  value: -0.01
  uncertainty: 0.11
  unit: "dimensionless (fractional remnant-spin difference between signal portions)"
  theory_bound: "[-0.35, 0.35]"
  theory_bound_name: "General relativity: one remnant, so the difference is exactly zero"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (inspiral-merger-ringdown consistency test)"
  witness_level: intended
- name: gw250114_f_220
  display_name: "GW250114 measured 220 quasinormal-mode frequency"
  lean_def: gw250114_f_220
  value: 251.7
  uncertainty: 5.1
  unit: "Hz"
  theory_bound: "[100, 500]"
  theory_bound_name: "Stellar-mass binary-black-hole remnant ringdown band (asserted scale window)"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (pSEOBNR full-signal posterior)"
  witness_level: stub
- name: gw250114_tau_220
  display_name: "GW250114 measured 220 quasinormal-mode damping time"
  lean_def: gw250114_tau_220
  value: 0.00409
  uncertainty: 0.00042
  unit: "s"
  theory_bound: "[0.001, 0.02]"
  theory_bound_name: "Stellar-mass binary-black-hole remnant damping band (asserted scale window)"
  pass: true
  reference: "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi: "10.48550/arXiv.2509.08099"
  year: 2025
  lab: "LIGO Hanford / Livingston (pSEOBNR full-signal posterior)"
  witness_level: stub
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # GW250114: black-hole spectroscopy as a null test

A perturbed Kerr black hole rings at a discrete set of complex frequencies — the
quasinormal modes — determined *entirely* by its mass and spin. That rigidity is what makes
ringdown a test rather than a fit: parameterize each mode's frequency and damping time by a
fractional deviation `δf̂`, `δτ̂` from the Kerr value, and general relativity predicts every
such deviation is exactly `0`. GW250114 is the loudest merger recorded to date and gives the
sharpest constraints so far.

**Every number here carries its analysis provenance, because they differ.**

* `δf̂₂₂₀ = 0.02 −0.02/+0.02` and `δτ̂₂₂₀ = −0.01 −0.09/+0.10` come from the **pSEOBNR
  parameterized full inspiral-merger-ringdown** analysis — *not* from a ringdown-only fit.
* `δf̂₂₂₁ = 0.09 −0.30/+0.29` is the only quantity here from the **ringdown-only** `220+221`
  damped-sinusoid model, at start time `t ≥ 6 t_Mf`.
* `ΔM_f/M̄_f = 0.02 −0.06/+0.07` and `Δχ_f/χ̄_f = −0.01 ± 0.11` are the
  **inspiral-versus-postmerger consistency test** — mass and spin inferred separately from
  the low- and high-frequency portions of the signal. They are *not* a two-mode Kerr
  consistency check between the 220 and 221 modes, and calling them that would misattribute
  the measurement.
* `f₂₂₀ = 251.7 −5.0/+5.1 Hz` and `τ₂₂₀ = 4.09 −0.38/+0.42 ms` are from the pSEOBNR
  full-signal posterior.
* The event's network SNR is `76` in total (`65` up to merger, `40` post-merger). The
  **ringdown** SNR is the `40`, not the `76`.

**Encoding conventions.** Published credible intervals are asymmetric; each record uses the
*symmetric superset* `σ = max(|lower|, |upper|)`, so the encoded interval contains the
published one and nothing is understated. The asymmetric values are quoted verbatim in each
docstring. This follows the `speed_of_gravity` convention in `GravitationalWaveTest.lean`.

**Honest scope — the bands are asserted, not derived.** No Kerr quasinormal-mode spectrum
exists anywhere in this library, so nothing here computes `f₂₂₀` from a mass and a spin. The
theory side that *is* exact is the null: for a Kerr remnant every fractional deviation is
zero, and `0` is what the bands are centred on. The tolerance widths themselves are
pre-registered by hand at roughly two to three times each datum's half-width. The two
scale-context records (`f₂₂₀`, `τ₂₂₀`) carry deliberately loose asserted windows and are
marked `witness_level: stub`; they record what was measured, they do not test it.

This closes a claim the project already advertised: both
`Foundations/Holography/AreaTheoremGW250114.lean` and the `gw250114_*` horizon-area records
in `GravitationalWaveTest.lean` describe the event as "Kerr-uniqueness consistent" in prose,
with no spectroscopy encoded anywhere until now.

## Theorems
- `gw250114*Test_consistent` : each record lies in its pre-registered band.
- `gw250114_kerr_deviations_all_include_gr_null` : all five deviation intervals contain the
  general-relativistic value `0`.
- `non_kerr_ringdown_theory_falsified` : a theory forcing `δf̂₂₂₀` outside its band is refuted.
-/

/-! ## Quasinormal-mode deviation parameters -/

/-- Fractional deviation of the `220` quasinormal-mode frequency from the Kerr prediction:
    published `δf̂₂₂₀ = 0.02 −0.02/+0.02` (symmetric already). From the pSEOBNR
    parameterized full inspiral-merger-ringdown analysis. GR predicts exactly `0`. -/
-- hygiene-ok: a NULL-TEST parameter — general relativity predicts exactly 0, so an
-- interval containing 0 is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is a FRACTIONAL deviation (δX/X), so the units of the
-- underlying frequency, time or mass cancel in the ratio. The name-based linter reads
-- the `f`/`tau`/`mass` cue and infers a dimensionful quantity; the ratio is not one.
def gw250114_delta_f_220 : Measurement where
  experimentName := "GW250114 fractional deviation of the 220 QNM frequency"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := 2 / 100 -- 0.02
  uncertainty := 2 / 100 -- ± 0.02 (published symmetric)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Fractional deviation of the `220` damping time: published `δτ̂₂₂₀ = −0.01 −0.09/+0.10`.
    Encoded with the symmetric superset `σ = 0.10`. Same pSEOBNR full-IMR analysis. -/
-- hygiene-ok: a NULL-TEST parameter — general relativity predicts exactly 0, so an
-- interval containing 0 is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is a FRACTIONAL deviation (δX/X), so the units of the
-- underlying frequency, time or mass cancel in the ratio. The name-based linter reads
-- the `f`/`tau`/`mass` cue and infers a dimensionful quantity; the ratio is not one.
def gw250114_delta_tau_220 : Measurement where
  experimentName := "GW250114 fractional deviation of the 220 QNM damping time"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := -(1 / 100) -- −0.01
  uncertainty := 10 / 100 -- symmetric superset of the published −0.09/+0.10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Fractional deviation of the `221` overtone frequency: published
    `δf̂₂₂₁ = 0.09 −0.30/+0.29`, encoded with the symmetric superset `σ = 0.30`. This is the
    one quantity in this file from the ringdown-only `220+221` damped-sinusoid model, fitted
    from `t ≥ 6 t_Mf`. -/
-- hygiene-ok: a NULL-TEST parameter — general relativity predicts exactly 0, so an
-- interval containing 0 is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is a FRACTIONAL deviation (δX/X), so the units of the
-- underlying frequency, time or mass cancel in the ratio. The name-based linter reads
-- the `f`/`tau`/`mass` cue and infers a dimensionful quantity; the ratio is not one.
def gw250114_delta_f_221 : Measurement where
  experimentName := "GW250114 fractional deviation of the 221 overtone frequency"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := 9 / 100 -- 0.09
  uncertainty := 30 / 100 -- symmetric superset of the published −0.30/+0.29
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Inspiral-versus-postmerger consistency -/

/-- Fractional remnant-mass difference between the inspiral-inferred and postmerger-inferred
    values: published `ΔM_f/M̄_f = 0.02 −0.06/+0.07`, symmetric superset `σ = 0.07`.
    One remnant means one mass, so general relativity predicts exactly `0`. -/
-- hygiene-ok: a NULL-TEST parameter — general relativity predicts exactly 0, so an
-- interval containing 0 is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is a FRACTIONAL deviation (δX/X), so the units of the
-- underlying frequency, time or mass cancel in the ratio. The name-based linter reads
-- the `f`/`tau`/`mass` cue and infers a dimensionful quantity; the ratio is not one.
def gw250114_imr_delta_mass : Measurement where
  experimentName := "GW250114 inspiral-vs-postmerger remnant mass consistency"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := 2 / 100 -- 0.02
  uncertainty := 7 / 100 -- symmetric superset of the published −0.06/+0.07
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Fractional remnant-spin difference between signal portions: published
    `Δχ_f/χ̄_f = −0.01 ± 0.11` (symmetric as published). GR predicts exactly `0`. -/
-- hygiene-ok: a NULL-TEST parameter — general relativity predicts exactly 0, so an
-- interval containing 0 is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is a FRACTIONAL deviation (δX/X), so the units of the
-- underlying frequency, time or mass cancel in the ratio. The name-based linter reads
-- the `f`/`tau`/`mass` cue and infers a dimensionful quantity; the ratio is not one.
def gw250114_imr_delta_spin : Measurement where
  experimentName := "GW250114 inspiral-vs-postmerger remnant spin consistency"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := -(1 / 100) -- −0.01
  uncertainty := 11 / 100 -- ± 0.11 (published symmetric)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Scale context (measured, not tested) -/

/-- The measured `220` quasinormal-mode frequency, `f₂₂₀ = 251.7 −5.0/+5.1 Hz` (symmetric
    superset `σ = 5.1`), from the pSEOBNR full-signal posterior. Recorded for scale: the
    band below is an asserted stellar-mass-remnant window, not a Kerr computation. -/
def gw250114_f_220 : Measurement where
  experimentName := "GW250114 measured 220 quasinormal-mode frequency"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := 2517 / 10 -- 251.7 Hz
  uncertainty := 51 / 10 -- symmetric superset of the published −5.0/+5.1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- The measured `220` damping time, `τ₂₂₀ = 4.09 −0.38/+0.42 ms` (symmetric superset
    `σ = 0.42 ms`), encoded in seconds. Recorded for scale. -/
def gw250114_tau_220 : Measurement where
  experimentName := "GW250114 measured 220 quasinormal-mode damping time"
  source := "LIGO-Virgo-KAGRA, arXiv:2509.08099 (2025)"
  doi := "10.48550/arXiv.2509.08099"
  year := 2025
  value := 409 / 100000 -- 4.09 ms in seconds
  uncertainty := 42 / 100000 -- symmetric superset of the published −0.38/+0.42 ms
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-! ## TestablePrediction instances -/

inductive GW250114DeltaF220Test : Type
inductive GW250114DeltaTau220Test : Type
inductive GW250114DeltaF221Test : Type
inductive GW250114IMRMassTest : Type
inductive GW250114IMRSpinTest : Type
inductive GW250114F220Test : Type
inductive GW250114Tau220Test : Type

noncomputable instance : TestablePrediction GW250114DeltaF220Test where
  theoreticalBound := Set.Icc (-(1 : ℝ) / 10) (1 / 10)
  measurement := gw250114_delta_f_220

noncomputable instance : TestablePrediction GW250114DeltaTau220Test where
  theoreticalBound := Set.Icc (-(3 : ℝ) / 10) (3 / 10)
  measurement := gw250114_delta_tau_220

noncomputable instance : TestablePrediction GW250114DeltaF221Test where
  theoreticalBound := Set.Icc (-1 : ℝ) 1
  measurement := gw250114_delta_f_221

noncomputable instance : TestablePrediction GW250114IMRMassTest where
  theoreticalBound := Set.Icc (-(35 : ℝ) / 100) (35 / 100)
  measurement := gw250114_imr_delta_mass

noncomputable instance : TestablePrediction GW250114IMRSpinTest where
  theoreticalBound := Set.Icc (-(35 : ℝ) / 100) (35 / 100)
  measurement := gw250114_imr_delta_spin

noncomputable instance : TestablePrediction GW250114F220Test where
  theoreticalBound := Set.Icc (100 : ℝ) 500
  measurement := gw250114_f_220

noncomputable instance : TestablePrediction GW250114Tau220Test where
  theoreticalBound := Set.Icc (1 / 1000 : ℝ) (1 / 50)
  measurement := gw250114_tau_220

/-! ## Consistency proofs -/

theorem gw250114DeltaF220Test_consistent :
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) := by
  change gw250114_delta_f_220.consistentWith (Set.Icc (-(1 : ℝ) / 10) (1 / 10))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_delta_f_220]

theorem gw250114DeltaTau220Test_consistent :
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  change gw250114_delta_tau_220.consistentWith (Set.Icc (-(3 : ℝ) / 10) (3 / 10))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_delta_tau_220]

theorem gw250114DeltaF221Test_consistent :
    TestablePrediction.isConsistent (alpha := GW250114DeltaF221Test) := by
  change gw250114_delta_f_221.consistentWith (Set.Icc (-1 : ℝ) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_delta_f_221]

theorem gw250114IMRMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114IMRMassTest) := by
  change gw250114_imr_delta_mass.consistentWith (Set.Icc (-(35 : ℝ) / 100) (35 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_imr_delta_mass]

theorem gw250114IMRSpinTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114IMRSpinTest) := by
  change gw250114_imr_delta_spin.consistentWith (Set.Icc (-(35 : ℝ) / 100) (35 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_imr_delta_spin]

theorem gw250114F220Test_consistent :
    TestablePrediction.isConsistent (alpha := GW250114F220Test) := by
  change gw250114_f_220.consistentWith (Set.Icc (100 : ℝ) 500)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_f_220]

theorem gw250114Tau220Test_consistent :
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  change gw250114_tau_220.consistentWith (Set.Icc (1 / 1000 : ℝ) (1 / 50))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [gw250114_tau_220]

/-! ## The null test -/

/-- **All five deviation parameters bracket the general-relativistic value.**

    For a Kerr remnant each fractional deviation is exactly `0`, and `0` lies inside every
    one of the five measured intervals. This is the content of "consistent with Kerr".

    One honest detail: for `δf̂₂₂₀` the published offset equals its own uncertainty
    (`0.02 ± 0.02`), so `0` sits exactly at the *edge* of that interval rather than in its
    interior — the tightest of the five constraints is also the one closest to excluding
    the null. The other four contain `0` strictly. -/
theorem gw250114_kerr_deviations_all_include_gr_null :
    (0 : ℝ) ∈ gw250114_delta_f_220.interval ∧
    (0 : ℝ) ∈ gw250114_delta_tau_220.interval ∧
    (0 : ℝ) ∈ gw250114_delta_f_221.interval ∧
    (0 : ℝ) ∈ gw250114_imr_delta_mass.interval ∧
    (0 : ℝ) ∈ gw250114_imr_delta_spin.interval := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    · rw [Measurement.interval, Set.mem_Icc]
      constructor <;>
        norm_num [gw250114_delta_f_220, gw250114_delta_tau_220, gw250114_delta_f_221,
          gw250114_imr_delta_mass, gw250114_imr_delta_spin]

/-! ## Falsifier -/

/-- **Falsifier.** Any theory `T` predicting a `220` frequency deviation outside
    `[−0.1, 0.1]` — a remnant that is not a Kerr black hole, or a modified dispersion
    altering the ringing — is refuted by the GW250114 measurement, which is consistent with
    that band. -/
theorem non_kerr_ringdown_theory_falsified (T : Prop)
    (hT : T → ¬ gw250114_delta_f_220.consistentWith (Set.Icc (-(1 : ℝ) / 10) (1 / 10))) :
    ¬ T := by
  intro h
  exact absurd gw250114DeltaF220Test_consistent (hT h)

/-- Dimension locks for the two scale-context records: a frequency is a frequency and a
    damping time is a time, so a unit slip in either record is kernel-caught. -/
theorem gw250114_ringdown_dimensions :
    gw250114_f_220.dimension = Dimension.frequency ∧
    gw250114_tau_220.dimension = Dimension.time_ := ⟨rfl, rfl⟩

#check gw250114_delta_f_220
#check gw250114_delta_tau_220
#check gw250114_delta_f_221
#check gw250114_imr_delta_mass
#check gw250114_imr_delta_spin
#check gw250114_f_220
#check gw250114_tau_220
#check gw250114DeltaF220Test_consistent
#check gw250114DeltaTau220Test_consistent
#check gw250114DeltaF221Test_consistent
#check gw250114IMRMassTest_consistent
#check gw250114IMRSpinTest_consistent
#check gw250114F220Test_consistent
#check gw250114Tau220Test_consistent
#check gw250114_kerr_deviations_all_include_gr_null
#check non_kerr_ringdown_theory_falsified
#check gw250114_ringdown_dimensions

/-- Fractional quasinormal-mode deviation `(obs - pred) / pred` relative to
the single-Kerr prediction `pred`. -/
noncomputable def kerrFractionalDeviation (obs pred : ℝ) : ℝ :=
  (obs - pred) / pred

/-- When an observed ringdown parameter matches the Kerr prediction (`obs = pred`),
its fractional deviation is identically `0`. -/
theorem kerrFractionalDeviation_self (pred : ℝ) :
    kerrFractionalDeviation pred pred = 0 := by
  unfold kerrFractionalDeviation
  ring

/-- The Kerr no-hair null prediction `kerrFractionalDeviation pred pred = 0` for
the `221` overtone frequency lies inside `gw250114_delta_f_221.interval` and is
consistent with `GW250114DeltaF221Test`. -/
theorem gw250114_kerr_221_null_matches_derived (pred : ℝ) :
    kerrFractionalDeviation pred pred = 0 ∧
    (0 : ℝ) ∈ gw250114_delta_f_221.interval ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF221Test) :=
  ⟨kerrFractionalDeviation_self pred,
   gw250114_kerr_deviations_all_include_gr_null.2.2.1,
   gw250114DeltaF221Test_consistent⟩

/-- The Kerr no-hair null prediction `0` for the dominant `220` mode damping
time and frequency lies inside both `gw250114_delta_tau_220.interval` and
`gw250114_delta_f_220.interval`. -/
theorem gw250114_kerr_tau220_null_matches_derived :
    (0 : ℝ) ∈ gw250114_delta_tau_220.interval ∧
    (0 : ℝ) ∈ gw250114_delta_f_220.interval :=
  ⟨gw250114_kerr_deviations_all_include_gr_null.2.1,
   gw250114_kerr_deviations_all_include_gr_null.1⟩

/-- Symmetric inspiral–merger–ringdown (IMR) fractional consistency parameter
`(inspiral - postmerger) / ((inspiral + postmerger) / 2)` for remnant mass and spin. -/
noncomputable def ringdown_w5_imrFractionalConsistency (inspiral postmerger : ℝ) : ℝ :=
  (inspiral - postmerger) / ((inspiral + postmerger) / 2)

/-- Dimensionless ringdown damping cycle count `N_220 = f_220 · τ_220` for the
dominant quadrupolar quasinormal mode. -/
noncomputable def ringdown_w5_qnmCycles (f tau : ℝ) : ℝ :=
  f * tau

/-- In General Relativity, the inspiral and post-merger remnant parameters
agree (`inspiral = postmerger`), yielding `ringdown_w5_imrFractionalConsistency = 0`
for both final mass `M_f` and spin `χ_f`, which lies inside both GW250114 IMR
1σ intervals alongside `GW250114IMRMassTest` and `GW250114IMRSpinTest` consistency. -/
theorem gw250114_imr_mass_spin_consistency_matches_derived (M_f chi_f : ℝ) :
    ringdown_w5_imrFractionalConsistency M_f M_f = 0 ∧
    ringdown_w5_imrFractionalConsistency chi_f chi_f = 0 ∧
    (0 : ℝ) ∈ gw250114_imr_delta_mass.interval ∧
    (0 : ℝ) ∈ gw250114_imr_delta_spin.interval ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRSpinTest) := by
  refine ⟨by unfold ringdown_w5_imrFractionalConsistency; ring,
          by unfold ringdown_w5_imrFractionalConsistency; ring,
          gw250114_kerr_deviations_all_include_gr_null.2.2.2.1,
          gw250114_kerr_deviations_all_include_gr_null.2.2.2.2,
          gw250114IMRMassTest_consistent,
          gw250114IMRSpinTest_consistent⟩

/-- Across the GW250114 1σ frequency interval `gw250114_f_220.interval` (`[246.6, 256.8]` Hz)
and damping-time interval `gw250114_tau_220.interval` (`[3.67, 4.51]` ms), the derived
damping-cycle product `ringdown_w5_qnmCycles f tau = f · τ` evaluates to `1.029453` at
the central values and lies in `[0.905022, 1.158168]` across the 1σ box, with both
`GW250114F220Test` and `GW250114Tau220Test` consistent. -/
theorem gw250114_qnm_220_damping_cycles_matches_derived :
    ringdown_w5_qnmCycles (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) =
      1029453 / 1000000 ∧
    (∀ f ∈ gw250114_f_220.interval, ∀ tau ∈ gw250114_tau_220.interval,
      ringdown_w5_qnmCycles f tau ∈ Set.Icc (905022 / 1000000 : ℝ) (1158168 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_, ?_, gw250114F220Test_consistent, gw250114Tau220Test_consistent⟩
  · unfold ringdown_w5_qnmCycles
    simp [gw250114_f_220, gw250114_tau_220]
    norm_num
  · intro f hf tau htau
    rw [Measurement.interval, Set.mem_Icc] at hf htau
    simp only [gw250114_f_220] at hf
    simp only [gw250114_tau_220] at htau
    unfold ringdown_w5_qnmCycles
    rw [Set.mem_Icc]
    constructor <;> nlinarith [hf.1, hf.2, htau.1, htau.2]

/-- Quasinormal-mode oscillation period `T_220 = 1 / f_220` (seconds) for the
    dominant quadrupolar ringdown mode. -/
noncomputable def ringdown_w4_wavePeriod (f : ℝ) : ℝ :=
  1 / f

/-- Quasinormal-mode exponential damping rate `γ_220 = 1 / τ_220` (`s⁻¹`) for the
    dominant quadrupolar ringdown mode. -/
noncomputable def ringdown_w4_dampingRate (tau : ℝ) : ℝ :=
  1 / tau

/-- **GW250114 220 wave period and damping rate match derived QNM scale bounds.**
    At the measured GW250114 central frequency `gw250114_f_220.value = 251.7` Hz and
    damping time `gw250114_tau_220.value = 4.09` ms (`0.00409` s):
    1. the oscillation period `ringdown_w4_wavePeriod` equals `10 / 2517` s (`≈ 3.973` ms),
       lies in `[3.97, 3.98]` ms (`[397/100000, 398/100000]` s), and is strictly shorter
       than the e-folding damping time `gw250114_tau_220.value`;
    2. the damping rate `ringdown_w4_dampingRate` equals `100000 / 409` `s⁻¹` (`≈ 244.50` `s⁻¹`),
       lies in `[244, 245]` `s⁻¹`, and is strictly smaller than `gw250114_f_220.value`;
    3. the cycle product satisfies `ringdown_w5_qnmCycles f τ * ringdown_w4_wavePeriod f = τ`
       and `gw250114_ringdown_dimensions` locks the frequency and time dimensions. -/
theorem gw250114_qnm_220_period_and_damping_rate_matches_derived :
    ringdown_w4_wavePeriod (gw250114_f_220.value : ℝ) = 10 / 2517 ∧
    ringdown_w4_dampingRate (gw250114_tau_220.value : ℝ) = 100000 / 409 ∧
    ringdown_w4_wavePeriod (gw250114_f_220.value : ℝ) ∈
      Set.Icc (397 / 100000 : ℝ) (398 / 100000) ∧
    ringdown_w4_dampingRate (gw250114_tau_220.value : ℝ) ∈
      Set.Icc (244 : ℝ) 245 ∧
    ringdown_w4_wavePeriod (gw250114_f_220.value : ℝ) < (gw250114_tau_220.value : ℝ) ∧
    ringdown_w4_dampingRate (gw250114_tau_220.value : ℝ) < (gw250114_f_220.value : ℝ) ∧
    ringdown_w5_qnmCycles (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) *
      ringdown_w4_wavePeriod (gw250114_f_220.value : ℝ) = (gw250114_tau_220.value : ℝ) ∧
    (gw250114_f_220.dimension = Dimension.frequency ∧
     gw250114_tau_220.dimension = Dimension.time_) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, gw250114_ringdown_dimensions⟩
  · unfold ringdown_w4_wavePeriod; simp [gw250114_f_220]
  · unfold ringdown_w4_dampingRate; simp [gw250114_tau_220]
  · unfold ringdown_w4_wavePeriod; simp only [gw250114_f_220, Set.mem_Icc]
    constructor <;> norm_num
  · unfold ringdown_w4_dampingRate; simp only [gw250114_tau_220, Set.mem_Icc]
    constructor <;> norm_num
  · unfold ringdown_w4_wavePeriod; simp [gw250114_f_220, gw250114_tau_220]; norm_num
  · unfold ringdown_w4_dampingRate; simp [gw250114_f_220, gw250114_tau_220]; norm_num
  · unfold ringdown_w5_qnmCycles ringdown_w4_wavePeriod
    simp [gw250114_f_220, gw250114_tau_220]; norm_num

/-- **GW250114 null-boundary saturation on `δf̂₂₂₀`, strict interior containment, and uncertainty hierarchy.**
    Proves the spectroscopy precision hierarchy highlighted in the module narrative:
    1. the lower 1σ endpoint of `gw250114_delta_f_220` (`0.02 - 0.02 = 0`) sits *exactly* on
       the Kerr null prediction `kerrFractionalDeviation pred pred = 0`;
    2. the other four null-test parameters (`δτ̂₂₂₀`, `δf̂₂₂₁`, `ΔM_f/M̄_f`, `Δχ_f/χ̄_f`)
       contain `0` strictly in the interior of their 1σ intervals (`lower < 0 < upper`);
    3. the 1σ uncertainty widens by `5×` from `δf̂₂₂₀` (`0.02`) to `δτ̂₂₂₀` (`0.10`) and by
       `15×` from `δf̂₂₂₀` (`0.02`) to the first overtone `δf̂₂₂₁` (`0.30`), with all three
       QNM `TestablePrediction` instances consistent. -/
theorem gw250114_overtone_precision_hierarchy_and_null_boundary_matches_derived (pred : ℝ) :
    (gw250114_delta_f_220.value : ℝ) - gw250114_delta_f_220.uncertainty =
      kerrFractionalDeviation pred pred ∧
    ((gw250114_delta_tau_220.value : ℝ) - gw250114_delta_tau_220.uncertainty < 0 ∧
     0 < (gw250114_delta_tau_220.value : ℝ) + gw250114_delta_tau_220.uncertainty ∧
     (gw250114_delta_f_221.value : ℝ) - gw250114_delta_f_221.uncertainty < 0 ∧
     0 < (gw250114_delta_f_221.value : ℝ) + gw250114_delta_f_221.uncertainty ∧
     (gw250114_imr_delta_mass.value : ℝ) - gw250114_imr_delta_mass.uncertainty < 0 ∧
     0 < (gw250114_imr_delta_mass.value : ℝ) + gw250114_imr_delta_mass.uncertainty ∧
     (gw250114_imr_delta_spin.value : ℝ) - gw250114_imr_delta_spin.uncertainty < 0 ∧
     0 < (gw250114_imr_delta_spin.value : ℝ) + gw250114_imr_delta_spin.uncertainty) ∧
    (gw250114_delta_tau_220.uncertainty = 5 * gw250114_delta_f_220.uncertainty ∧
     gw250114_delta_f_221.uncertainty = 15 * gw250114_delta_f_220.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF221Test) := by
  refine ⟨?_, ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩, ⟨?_, ?_⟩,
    gw250114DeltaF220Test_consistent,
    gw250114DeltaTau220Test_consistent,
    gw250114DeltaF221Test_consistent⟩
  · rw [kerrFractionalDeviation_self pred]
    simp [gw250114_delta_f_220]
  · norm_num [gw250114_delta_tau_220]
  · norm_num [gw250114_delta_tau_220]
  · norm_num [gw250114_delta_f_221]
  · norm_num [gw250114_delta_f_221]
  · norm_num [gw250114_imr_delta_mass]
  · norm_num [gw250114_imr_delta_mass]
  · norm_num [gw250114_imr_delta_spin]
  · norm_num [gw250114_imr_delta_spin]
  · norm_num [gw250114_delta_tau_220, gw250114_delta_f_220]
  · norm_num [gw250114_delta_f_221, gw250114_delta_f_220]

/-- Quasinormal-mode quality factor `Q_220 = π · f_220 · τ_220 = π · N_220` measuring
    radians of oscillation per e-folding damping time. -/
noncomputable def ringdown_w12_qualityFactor (f tau : ℝ) : ℝ :=
  Real.pi * f * tau

/-- Fractional 1σ measurement uncertainty `σ / v` for a positive scale observable. -/
def ringdown_w12_relativeUncertainty (val sigma : ℚ) : ℚ :=
  sigma / val

/-- Dimensionless pull `|δ| / σ` of a ringdown null-test parameter from the Kerr null `0`. -/
def ringdown_w12_nullPull (val sigma : ℚ) : ℚ :=
  |val| / sigma

/-- **Derived GW250114 220 quality factor `Q_220 = π f_220 τ_220` and scale relative uncertainties.**
    Proves that:
    1. `ringdown_w12_qualityFactor f tau = Real.pi * ringdown_w5_qnmCycles f tau` holds identically
       and evaluates into `[3.234, 3.235]` at the measured GW250114 central values (`251.7` Hz, `4.09` ms);
    2. the direct 220 frequency relative uncertainty `5.1 / 251.7 = 51 / 2517 ∈ [0.020, 0.021]` is
       more than five times tighter than the damping-time relative uncertainty
       `0.42 / 4.09 = 42 / 409 ∈ [0.102, 0.103]`;
    3. `GW250114F220Test`, `GW250114Tau220Test`, `GW250114DeltaF220Test`, and
       `GW250114DeltaTau220Test` are all consistent. -/
theorem gw250114_qnm_220_quality_factor_and_fractional_precision_matches_derived :
    (∀ f tau : ℝ, ringdown_w12_qualityFactor f tau = Real.pi * ringdown_w5_qnmCycles f tau) ∧
    ringdown_w12_qualityFactor (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) ∈
      Set.Icc (3234 / 1000 : ℝ) (3235 / 1000) ∧
    (ringdown_w12_relativeUncertainty gw250114_f_220.value gw250114_f_220.uncertainty = 51 / 2517 ∧
     ringdown_w12_relativeUncertainty gw250114_f_220.value gw250114_f_220.uncertainty ∈
       Set.Icc (20 / 1000 : ℚ) (21 / 1000) ∧
     ringdown_w12_relativeUncertainty gw250114_tau_220.value gw250114_tau_220.uncertainty = 42 / 409 ∧
     ringdown_w12_relativeUncertainty gw250114_tau_220.value gw250114_tau_220.uncertainty ∈
       Set.Icc (102 / 1000 : ℚ) (103 / 1000) ∧
     5 * ringdown_w12_relativeUncertainty gw250114_f_220.value gw250114_f_220.uncertainty <
       ringdown_w12_relativeUncertainty gw250114_tau_220.value gw250114_tau_220.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  refine ⟨fun f tau => by unfold ringdown_w12_qualityFactor ringdown_w5_qnmCycles; ring,
    ?_, ⟨?_, ?_, ?_, ?_, ?_⟩,
    gw250114F220Test_consistent, gw250114Tau220Test_consistent,
    gw250114DeltaF220Test_consistent, gw250114DeltaTau220Test_consistent⟩
  · unfold ringdown_w12_qualityFactor
    simp only [gw250114_f_220, gw250114_tau_220, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [Real.pi_gt_d4, Real.pi_lt_d4]
  · unfold ringdown_w12_relativeUncertainty gw250114_f_220; norm_num
  · simp only [ringdown_w12_relativeUncertainty, gw250114_f_220, Set.mem_Icc]
    constructor <;> norm_num
  · unfold ringdown_w12_relativeUncertainty gw250114_tau_220; norm_num
  · simp only [ringdown_w12_relativeUncertainty, gw250114_tau_220, Set.mem_Icc]
    constructor <;> norm_num
  · unfold ringdown_w12_relativeUncertainty gw250114_f_220 gw250114_tau_220; norm_num

/-- **Derived five-parameter GW250114 null-pull spectrum and IMR fractional antisymmetry.**
    Proves that:
    1. `ringdown_w5_imrFractionalConsistency a b = - ringdown_w5_imrFractionalConsistency b a`
       under exchange of inspiral and post-merger remnant estimates;
    2. the five dimensionless pulls `|δ| / σ` evaluate to `1/11` (`Δχ_f/χ̄_f`), `1/10` (`δτ̂₂₂₀`),
       `2/7` (`ΔM_f/M̄_f`), `3/10` (`δf̂₂₂₁`), and `1` (`δf̂₂₂₀`), satisfying the strict hierarchy
       `1/11 < 1/10 < 2/7 < 3/10 < 1`;
    3. all five intervals contain the GR null `0` (`gw250114_kerr_deviations_all_include_gr_null`)
       and all five `TestablePrediction` instances are consistent. -/
theorem gw250114_five_parameter_pull_and_imr_antisymmetry_matches_derived :
    (∀ a b : ℝ,
       ringdown_w5_imrFractionalConsistency a b = - ringdown_w5_imrFractionalConsistency b a) ∧
    (ringdown_w12_nullPull gw250114_imr_delta_spin.value gw250114_imr_delta_spin.uncertainty =
       1 / 11 ∧
     ringdown_w12_nullPull gw250114_delta_tau_220.value gw250114_delta_tau_220.uncertainty =
       1 / 10 ∧
     ringdown_w12_nullPull gw250114_imr_delta_mass.value gw250114_imr_delta_mass.uncertainty =
       2 / 7 ∧
     ringdown_w12_nullPull gw250114_delta_f_221.value gw250114_delta_f_221.uncertainty =
       3 / 10 ∧
     ringdown_w12_nullPull gw250114_delta_f_220.value gw250114_delta_f_220.uncertainty = 1 ∧
     ringdown_w12_nullPull gw250114_imr_delta_spin.value gw250114_imr_delta_spin.uncertainty <
       ringdown_w12_nullPull gw250114_delta_tau_220.value gw250114_delta_tau_220.uncertainty ∧
     ringdown_w12_nullPull gw250114_delta_tau_220.value gw250114_delta_tau_220.uncertainty <
       ringdown_w12_nullPull gw250114_imr_delta_mass.value gw250114_imr_delta_mass.uncertainty ∧
     ringdown_w12_nullPull gw250114_imr_delta_mass.value gw250114_imr_delta_mass.uncertainty <
       ringdown_w12_nullPull gw250114_delta_f_221.value gw250114_delta_f_221.uncertainty ∧
     ringdown_w12_nullPull gw250114_delta_f_221.value gw250114_delta_f_221.uncertainty <
       ringdown_w12_nullPull gw250114_delta_f_220.value gw250114_delta_f_220.uncertainty) ∧
    ((0 : ℝ) ∈ gw250114_delta_f_220.interval ∧
     (0 : ℝ) ∈ gw250114_delta_tau_220.interval ∧
     (0 : ℝ) ∈ gw250114_delta_f_221.interval ∧
     (0 : ℝ) ∈ gw250114_imr_delta_mass.interval ∧
     (0 : ℝ) ∈ gw250114_imr_delta_spin.interval) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF221Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRSpinTest) := by
  refine ⟨fun a b => by unfold ringdown_w5_imrFractionalConsistency; ring,
    ⟨by norm_num [ringdown_w12_nullPull, gw250114_imr_delta_spin],
     by norm_num [ringdown_w12_nullPull, gw250114_delta_tau_220],
     by norm_num [ringdown_w12_nullPull, gw250114_imr_delta_mass],
     by norm_num [ringdown_w12_nullPull, gw250114_delta_f_221],
     by norm_num [ringdown_w12_nullPull, gw250114_delta_f_220],
     by norm_num [ringdown_w12_nullPull, gw250114_imr_delta_spin, gw250114_delta_tau_220],
     by norm_num [ringdown_w12_nullPull, gw250114_delta_tau_220, gw250114_imr_delta_mass],
     by norm_num [ringdown_w12_nullPull, gw250114_imr_delta_mass, gw250114_delta_f_221],
     by norm_num [ringdown_w12_nullPull, gw250114_delta_f_221, gw250114_delta_f_220]⟩,
    gw250114_kerr_deviations_all_include_gr_null,
    gw250114DeltaF220Test_consistent,
    gw250114DeltaTau220Test_consistent,
    gw250114DeltaF221Test_consistent,
    gw250114IMRMassTest_consistent,
    gw250114IMRSpinTest_consistent⟩

/-- Reconstructed ringdown observable `obs = kerr * (1 + δ)` from Kerr baseline `kerr`
    and fractional deviation `δ`. -/
noncomputable def ringdown_s995_reconstructedObservable (kerr δ : ℝ) : ℝ :=
  kerr * (1 + δ)

/-- Dimensionless ratio `γ / f = (1 / τ) / f` of QNM damping rate to oscillation frequency. -/
noncomputable def ringdown_s995_dampingToFreqRatio (f tau : ℝ) : ℝ :=
  ringdown_w4_dampingRate tau / f

/-- **Derived Kerr baseline inversion and GW250114 `1σ` interval enclosure.**
    Proves that `ringdown_s995_reconstructedObservable kerr (kerrFractionalDeviation obs kerr) = obs`
    for all `kerr ≠ 0`, and that the reconstructed Kerr GR baseline frequency
    `f_220 / (1 + δf_220) = 4195 / 17` Hz (`≈ 246.76` Hz) and damping time
    `τ_220 / (1 + δτ_220) = 409 / 99000` s (`≈ 4.131` ms) both lie inside their respective
    measured `1σ` intervals `gw250114_f_220.interval` and `gw250114_tau_220.interval`,
    with `GW250114F220Test` and `GW250114Tau220Test` consistent. -/
theorem gw250114_s995_kerr_baseline_inversion_and_interval_enclosure_matches_derived :
    (∀ obs kerr : ℝ, kerr ≠ 0 →
      ringdown_s995_reconstructedObservable kerr (kerrFractionalDeviation obs kerr) = obs) ∧
    ((gw250114_f_220.value : ℝ) / (1 + gw250114_delta_f_220.value) = 4195 / 17 ∧
     ((4195 / 17 : ℝ) ∈ Set.Icc (2467 / 10 : ℝ) (2468 / 10)) ∧
     ((gw250114_f_220.value : ℝ) / (1 + gw250114_delta_f_220.value)) ∈
       gw250114_f_220.interval) ∧
    ((gw250114_tau_220.value : ℝ) / (1 + gw250114_delta_tau_220.value) = 409 / 99000 ∧
     ((409 / 99000 : ℝ) ∈ Set.Icc (413 / 100000 : ℝ) (414 / 100000)) ∧
     ((gw250114_tau_220.value : ℝ) / (1 + gw250114_delta_tau_220.value)) ∈
       gw250114_tau_220.interval) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [gw250114_f_220, gw250114_delta_f_220],
           by rw [Set.mem_Icc]; norm_num,
           by rw [Measurement.interval, Set.mem_Icc]; norm_num [gw250114_f_220, gw250114_delta_f_220]⟩,
          ⟨by norm_num [gw250114_tau_220, gw250114_delta_tau_220],
           by rw [Set.mem_Icc]; norm_num,
           by rw [Measurement.interval, Set.mem_Icc]; norm_num [gw250114_tau_220, gw250114_delta_tau_220]⟩,
          gw250114F220Test_consistent,
          gw250114Tau220Test_consistent⟩
  intro obs kerr hkerr
  unfold ringdown_s995_reconstructedObservable kerrFractionalDeviation
  field_simp [hkerr]
  ring

/-- **Derived QNM damping-to-frequency ratio reciprocity and GW250114 central bracket.**
    Proves that for any non-vanishing frequency `f` and damping time `τ`,
    `ringdown_s995_dampingToFreqRatio f τ = ringdown_w4_wavePeriod f / τ` and
    `ringdown_w5_qnmCycles f τ * ringdown_s995_dampingToFreqRatio f τ = 1`, evaluates the
    GW250114 central ratio `γ_220 / f_220 = 1000000 / 1029453 ∈ [0.971, 0.972]`, and
    certifies `GW250114DeltaF220Test` and `GW250114DeltaTau220Test` consistency. -/
theorem gw250114_s995_damping_to_frequency_ratio_and_reciprocity_matches_derived :
    (∀ f tau : ℝ, f ≠ 0 → tau ≠ 0 →
      ringdown_s995_dampingToFreqRatio f tau = ringdown_w4_wavePeriod f / tau ∧
      ringdown_w5_qnmCycles f tau * ringdown_s995_dampingToFreqRatio f tau = 1) ∧
    ringdown_s995_dampingToFreqRatio (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) =
      1000000 / 1029453 ∧
    ringdown_s995_dampingToFreqRatio (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) ∈
      Set.Icc (971 / 1000 : ℝ) (972 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  refine ⟨?_,
          by norm_num [ringdown_s995_dampingToFreqRatio, ringdown_w4_dampingRate,
                       gw250114_f_220, gw250114_tau_220],
          by rw [Set.mem_Icc]; norm_num [ringdown_s995_dampingToFreqRatio, ringdown_w4_dampingRate,
                                         gw250114_f_220, gw250114_tau_220],
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent⟩
  intro f tau hf htau
  unfold ringdown_s995_dampingToFreqRatio ringdown_w4_dampingRate
    ringdown_w4_wavePeriod ringdown_w5_qnmCycles
  constructor <;> (field_simp [hf, htau]; try ring)

/-- **Wave 21 (s999): Multiplicative QNM cycle perturbation factor `(1 + δf)(1 + δτ)`.** -/
noncomputable def ringdown_s999_perturbedCyclesFactor (δf δτ : ℝ) : ℝ :=
  (1 + δf) * (1 + δτ)

/-- **Wave 21 (s999): Single-observable Gaussian pull-squared contribution `(val / unc)²`.** -/
def ringdown_s999_chiSqContribution (val unc : ℚ) : ℚ :=
  (val / unc) ^ 2

/-- **Derived QNM cycle perturbation factorization and GW250114 Kerr baseline cycle count.**
    Proves that `ringdown_w5_qnmCycles` of reconstructed observables factors into the Kerr
    baseline cycle count times `ringdown_s999_perturbedCyclesFactor δf δτ` with fractional shift
    `δf + δτ + δf * δτ`, evaluates the GW250114 `(2,2,0)` cycle shift factor `5049 / 5000`
    (`+0.98%`) and Kerr baseline cycle count `343151 / 336600 ∈ [1.019, 1.020]`, and certifies
    consistency of the `(2,2,0)` frequency and damping tests. -/
theorem gw250114_s999_qnm_cycles_perturbation_and_kerr_product_matches_derived :
    (∀ f_kerr tau_kerr δf δτ : ℝ,
      ringdown_w5_qnmCycles
        (ringdown_s995_reconstructedObservable f_kerr δf)
        (ringdown_s995_reconstructedObservable tau_kerr δτ) =
        ringdown_w5_qnmCycles f_kerr tau_kerr *
          ringdown_s999_perturbedCyclesFactor δf δτ ∧
      ringdown_s999_perturbedCyclesFactor δf δτ - 1 = δf + δτ + δf * δτ) ∧
    (ringdown_s999_perturbedCyclesFactor
       (gw250114_delta_f_220.value : ℝ) (gw250114_delta_tau_220.value : ℝ) = 5049 / 5000 ∧
     ringdown_s999_perturbedCyclesFactor
       (gw250114_delta_f_220.value : ℝ) (gw250114_delta_tau_220.value : ℝ) - 1 = 49 / 5000 ∧
     (49 / 5000 : ℝ) ∈ Set.Icc (9 / 1000 : ℝ) (10 / 1000)) ∧
    (ringdown_w5_qnmCycles (4195 / 17 : ℝ) (409 / 99000 : ℝ) = 343151 / 336600 ∧
     (343151 / 336600 : ℝ) ∈ Set.Icc (1019 / 1000 : ℝ) (1020 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [ringdown_s999_perturbedCyclesFactor, gw250114_delta_f_220,
                        gw250114_delta_tau_220],
           by norm_num [ringdown_s999_perturbedCyclesFactor, gw250114_delta_f_220,
                        gw250114_delta_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [ringdown_w5_qnmCycles],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent,
          gw250114F220Test_consistent,
          gw250114Tau220Test_consistent⟩
  intro f_kerr tau_kerr δf δτ
  unfold ringdown_w5_qnmCycles ringdown_s995_reconstructedObservable
    ringdown_s999_perturbedCyclesFactor
  constructor <;> ring

/-- **Derived five-parameter Kerr null-test `χ²` sum and reduced `χ² / dof < 0.24` bound.**
    Proves sign-inversion symmetry of `ringdown_s999_chiSqContribution`, evaluates the five
    GW250114 Kerr null-test pull-squared contributions (`1`, `1/100`, `9/100`, `4/49`, `1/121`),
    shows their total `χ² = 70549 / 59290 ∈ [1.189, 1.190]` and reduced `χ² / 5 ∈ [0.237, 0.238]`,
    and certifies consistency of all five Kerr deviation tests. -/
theorem gw250114_s999_five_parameter_chi_sq_and_dof_average_matches_derived :
    (∀ val unc : ℚ,
      ringdown_s999_chiSqContribution (-val) unc =
        ringdown_s999_chiSqContribution val unc) ∧
    (ringdown_s999_chiSqContribution
       gw250114_delta_f_220.value gw250114_delta_f_220.uncertainty +
     ringdown_s999_chiSqContribution
       gw250114_delta_tau_220.value gw250114_delta_tau_220.uncertainty +
     ringdown_s999_chiSqContribution
       gw250114_delta_f_221.value gw250114_delta_f_221.uncertainty +
     ringdown_s999_chiSqContribution
       gw250114_imr_delta_mass.value gw250114_imr_delta_mass.uncertainty +
     ringdown_s999_chiSqContribution
       gw250114_imr_delta_spin.value gw250114_imr_delta_spin.uncertainty =
       70549 / 59290) ∧
    (70549 / 59290 : ℚ) ∈ Set.Icc (1189 / 1000 : ℚ) (1190 / 1000) ∧
    ((70549 / 59290 : ℚ) / 5) ∈ Set.Icc (237 / 1000 : ℚ) (238 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF221Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114IMRSpinTest) := by
  refine ⟨?_,
          by norm_num [ringdown_s999_chiSqContribution,
                       gw250114_delta_f_220, gw250114_delta_tau_220, gw250114_delta_f_221,
                       gw250114_imr_delta_mass, gw250114_imr_delta_spin],
          by rw [Set.mem_Icc]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent,
          gw250114DeltaF221Test_consistent,
          gw250114IMRMassTest_consistent,
          gw250114IMRSpinTest_consistent⟩
  intro val unc
  unfold ringdown_s999_chiSqContribution
  ring

/-- **Wave 25 (s1003): Perturbed damping-to-frequency multiplicative factor `1 / ((1 + δf)(1 + δτ))`.** -/
noncomputable def ringdown_s1003_perturbedDampingToFreqFactor (df dtau : ℝ) : ℝ :=
  1 / ((1 + df) * (1 + dtau))

/-- **Wave 25 (s1003): Quadrature fractional variance `(σ_f / f)² + (σ_τ / τ)²` for QNM cycle count `N = f · τ`.** -/
def ringdown_s1003_quadratureRelativeUncertaintySq (f df tau dtau : ℚ) : ℚ :=
  (df / f) ^ 2 + (dtau / tau) ^ 2

/-- **Derived perturbed damping-to-frequency scaling, reciprocal cycle identity, and GW250114 factor.**
    Proves that `ringdown_s995_dampingToFreqRatio (f(1 + δf)) (τ(1 + δτ))` factors into the Kerr
    baseline ratio times `ringdown_s1003_perturbedDampingToFreqFactor δf δτ` for non-zero parameters,
    establishes exact reciprocity with `ringdown_s999_perturbedCyclesFactor δf δτ`, and evaluates the
    GW250114 `(2,2,0)` central factor `5000 / 5049 ∈ [0.990, 0.991]`. -/
theorem gw250114_s1003_perturbed_damping_freq_factor_and_reciprocity_matches_derived :
    (∀ f tau df dtau : ℝ, f ≠ 0 → tau ≠ 0 → 1 + df ≠ 0 → 1 + dtau ≠ 0 →
      ringdown_s995_dampingToFreqRatio
        (ringdown_s995_reconstructedObservable f df)
        (ringdown_s995_reconstructedObservable tau dtau) =
        ringdown_s995_dampingToFreqRatio f tau *
          ringdown_s1003_perturbedDampingToFreqFactor df dtau ∧
      ringdown_s999_perturbedCyclesFactor df dtau *
        ringdown_s1003_perturbedDampingToFreqFactor df dtau = 1) ∧
    (∀ df dtau : ℝ,
      ringdown_s999_perturbedCyclesFactor df dtau - 1 = df + dtau + df * dtau) ∧
    (ringdown_s1003_perturbedDampingToFreqFactor
       gw250114_delta_f_220.value gw250114_delta_tau_220.value = 5000 / 5049 ∧
     (5000 / 5049 : ℝ) ∈ Set.Icc (990 / 1000 : ℝ) (991 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [ringdown_s1003_perturbedDampingToFreqFactor,
                        gw250114_delta_f_220, gw250114_delta_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent⟩
  · intro f tau df dtau hf htau hdf hdtau
    have htau' : tau * (1 + dtau) ≠ 0 := mul_ne_zero htau hdtau
    have hf' : f * (1 + df) ≠ 0 := mul_ne_zero hf hdf
    unfold ringdown_s995_dampingToFreqRatio ringdown_w4_dampingRate
      ringdown_s995_reconstructedObservable
      ringdown_s1003_perturbedDampingToFreqFactor ringdown_s999_perturbedCyclesFactor
    constructor <;> (field_simp [hf, htau, hdf, hdtau, htau', hf']; try ring)
  · intro df dtau
    unfold ringdown_s999_perturbedCyclesFactor
    ring

/-- **Derived QNM cycle-count quadrature fractional variance and damping-dominated error budget.**
    Proves that `ringdown_s1003_quadratureRelativeUncertaintySq` equals the sum of squared relative
    uncertainties and is invariant under independent unit rescalings `(c₁ f, c₁ σ_f)` and `(c₂ τ, c₂ σ_τ)`,
    bounds the GW250114 `(2,2,0)` quadrature fractional variance in `[0.0109, 0.0110]`, and proves that
    the damping-time fractional variance exceeds `25×` the frequency fractional variance. -/
theorem gw250114_s1003_qnm_quadrature_uncertainty_and_variance_dominance_matches_derived :
    (∀ f df tau dtau : ℚ,
      ringdown_s1003_quadratureRelativeUncertaintySq f df tau dtau =
        (ringdown_w12_relativeUncertainty f df) ^ 2 +
          (ringdown_w12_relativeUncertainty tau dtau) ^ 2) ∧
    (∀ c1 c2 f df tau dtau : ℚ, c1 ≠ 0 → c2 ≠ 0 → f ≠ 0 → tau ≠ 0 →
      ringdown_s1003_quadratureRelativeUncertaintySq (c1 * f) (c1 * df) (c2 * tau) (c2 * dtau) =
        ringdown_s1003_quadratureRelativeUncertaintySq f df tau dtau) ∧
    ringdown_s1003_quadratureRelativeUncertaintySq
      gw250114_f_220.value gw250114_f_220.uncertainty
      gw250114_tau_220.value gw250114_tau_220.uncertainty ∈
      Set.Icc (109 / 10000 : ℚ) (110 / 10000) ∧
    25 * (ringdown_w12_relativeUncertainty gw250114_f_220.value gw250114_f_220.uncertainty) ^ 2 <
      (ringdown_w12_relativeUncertainty gw250114_tau_220.value gw250114_tau_220.uncertainty) ^ 2 ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  refine ⟨?_, ?_,
          by rw [Set.mem_Icc]; norm_num [ringdown_s1003_quadratureRelativeUncertaintySq,
               gw250114_f_220, gw250114_tau_220],
          by norm_num [ringdown_w12_relativeUncertainty, gw250114_f_220, gw250114_tau_220],
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent⟩
  · intro f df tau dtau
    unfold ringdown_s1003_quadratureRelativeUncertaintySq ringdown_w12_relativeUncertainty
    ring
  · intro c1 c2 f df tau dtau hc1 hc2 hf htau
    unfold ringdown_s1003_quadratureRelativeUncertaintySq
    field_simp [hc1, hc2, hf, htau]

/-- **Wave 29 (s1007): Ratio of QNM frequency to damping time `f / τ = f · γ` in `s⁻²`.** -/
noncomputable def ringdown_s1007_freqToTauRatio (f tau : ℝ) : ℝ :=
  f / tau

/-- **Wave 29 (s1007): 1σ upper-to-lower observable dynamic range `(val + unc) / (val - unc)`.** -/
def ringdown_s1007_observableDynamicRange (val unc : ℚ) : ℚ :=
  (val + unc) / (val - unc)

/-- **Derived QNM frequency-to-damping ratio `f / τ`, perturbation factor `(1 + δf)/(1 + δτ)`, and GW250114 bracket.**
    Proves that `ringdown_s1007_freqToTauRatio` of reconstructed observables factors into the Kerr
    baseline ratio times `(1 + δf) / (1 + δτ)` and satisfies `(f / τ) * τ² = ringdown_w5_qnmCycles f τ`,
    evaluates the GW250114 central ratio `25170000 / 409 ∈ [61540, 61541] s⁻²` and perturbation
    factor `34 / 33 ∈ [1.030, 1.031]`, and certifies `(2,2,0)` test consistency. -/
theorem gw250114_s1007_freq_to_tau_ratio_and_perturbation_factor_matches_derived :
    (∀ f tau df dtau : ℝ, tau ≠ 0 → 1 + dtau ≠ 0 →
      ringdown_s1007_freqToTauRatio
        (ringdown_s995_reconstructedObservable f df)
        (ringdown_s995_reconstructedObservable tau dtau) =
        ringdown_s1007_freqToTauRatio f tau * ((1 + df) / (1 + dtau)) ∧
      ringdown_s1007_freqToTauRatio f tau * tau ^ 2 = ringdown_w5_qnmCycles f tau) ∧
    (ringdown_s1007_freqToTauRatio (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) =
       25170000 / 409 ∧
     (25170000 / 409 : ℝ) ∈ Set.Icc (61540 : ℝ) 61541) ∧
    (((1 + (gw250114_delta_f_220.value : ℝ)) / (1 + (gw250114_delta_tau_220.value : ℝ)) =
       34 / 33) ∧
     (34 / 33 : ℝ) ∈ Set.Icc (1030 / 1000 : ℝ) (1031 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [ringdown_s1007_freqToTauRatio, gw250114_f_220, gw250114_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [gw250114_delta_f_220, gw250114_delta_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent,
          gw250114F220Test_consistent,
          gw250114Tau220Test_consistent⟩
  intro f tau df dtau htau hdtau
  have htau' : tau * (1 + dtau) ≠ 0 := mul_ne_zero htau hdtau
  unfold ringdown_s1007_freqToTauRatio ringdown_s995_reconstructedObservable
    ringdown_w5_qnmCycles
  constructor <;> (field_simp [htau, hdtau, htau']; try ring)

/-- **Derived Cayley transform between 1σ dynamic range and relative uncertainty for GW250114 `(2,2,0)`.**
    Proves that `ringdown_s1007_observableDynamicRange val unc` equals the Cayley transform
    `(1 + σ/μ) / (1 - σ/μ)` of `ringdown_w12_relativeUncertainty val unc` and inverts via
    `(R - 1) / (R + 1) = σ / μ`, and brackets the GW250114 `(2,2,0)` 1σ dynamic ranges
    `428 / 411 ∈ [1.041, 1.042]` for `f_220` and `451 / 367 ∈ [1.228, 1.229]` for `τ_220`. -/
theorem gw250114_s1007_observable_dynamic_range_cayley_and_220_bounds_matches_derived :
    (∀ val unc : ℚ, val ≠ 0 → val - unc ≠ 0 →
      ringdown_s1007_observableDynamicRange val unc =
        (1 + ringdown_w12_relativeUncertainty val unc) /
          (1 - ringdown_w12_relativeUncertainty val unc) ∧
      (ringdown_s1007_observableDynamicRange val unc - 1) /
        (ringdown_s1007_observableDynamicRange val unc + 1) =
        ringdown_w12_relativeUncertainty val unc) ∧
    (ringdown_s1007_observableDynamicRange
       gw250114_f_220.value gw250114_f_220.uncertainty = 428 / 411 ∧
     (428 / 411 : ℚ) ∈ Set.Icc (1041 / 1000 : ℚ) (1042 / 1000)) ∧
    (ringdown_s1007_observableDynamicRange
       gw250114_tau_220.value gw250114_tau_220.uncertainty = 451 / 367 ∧
     (451 / 367 : ℚ) ∈ Set.Icc (1228 / 1000 : ℚ) (1229 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [ringdown_s1007_observableDynamicRange, gw250114_f_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [ringdown_s1007_observableDynamicRange, gw250114_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114F220Test_consistent,
          gw250114Tau220Test_consistent⟩
  intro val unc hval hvu
  have h1mr : 1 - unc / val ≠ 0 := by
    intro h0
    apply hvu
    have h1 : val * (1 - unc / val) = val - unc := by field_simp [hval]
    linarith [h1, mul_eq_zero_of_right val h0]
  have hsum : (val + unc) / (val - unc) + 1 ≠ 0 := by
    intro h0
    apply hval
    have h2 : (val - unc) * ((val + unc) / (val - unc) + 1) = 2 * val := by
      field_simp [hvu]; ring
    linarith [h2, mul_eq_zero_of_right (val - unc) h0]
  unfold ringdown_s1007_observableDynamicRange ringdown_w12_relativeUncertainty
  constructor
  · field_simp [hval, hvu, h1mr]
  · field_simp [hval, hvu, hsum]; ring

/-- **Derived QNM period-rate ratio reciprocity and GW250114 `(2,2,0)` cycle-excess brackets.**
    Proves that `ringdown_s1007_freqToTauRatio f τ * ringdown_s995_dampingToFreqRatio f τ = (ringdown_w4_dampingRate τ)²`,
    `ringdown_w4_dampingRate τ / ringdown_w4_wavePeriod f = ringdown_s1007_freqToTauRatio f τ`,
    and `ringdown_w5_qnmCycles f τ * (ringdown_w4_dampingRate τ)² = ringdown_s1007_freqToTauRatio f τ`
    for `f ≠ 0, τ ≠ 0`, and brackets the GW250114 `(2,2,0)` cycle excess `f_220 τ_220 - 1 = 29453 / 1000000 ∈ [0.029, 0.030]`
    and damping-ratio deficit `1 - γ_220 / f_220 = 29453 / 1029453 ∈ [0.028, 0.029]`. -/
theorem gw250114_s1011_qnm_ratios_matches_derived :
    (∀ f tau : ℝ, f ≠ 0 → tau ≠ 0 →
      ringdown_s1007_freqToTauRatio f tau * ringdown_s995_dampingToFreqRatio f tau =
        (ringdown_w4_dampingRate tau) ^ 2 ∧
      ringdown_w4_dampingRate tau / ringdown_w4_wavePeriod f =
        ringdown_s1007_freqToTauRatio f tau ∧
      ringdown_w5_qnmCycles f tau * (ringdown_w4_dampingRate tau) ^ 2 =
        ringdown_s1007_freqToTauRatio f tau) ∧
    (ringdown_w5_qnmCycles (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) - 1 =
       29453 / 1000000 ∧
     (29453 / 1000000 : ℝ) ∈ Set.Icc (29 / 1000 : ℝ) (30 / 1000)) ∧
    (1 - ringdown_s995_dampingToFreqRatio
           (gw250114_f_220.value : ℝ) (gw250114_tau_220.value : ℝ) =
       29453 / 1029453 ∧
     (29453 / 1029453 : ℝ) ∈ Set.Icc (28 / 1000 : ℝ) (29 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114F220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114Tau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [ringdown_w5_qnmCycles, gw250114_f_220, gw250114_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [ringdown_s995_dampingToFreqRatio, ringdown_w4_dampingRate,
                        gw250114_f_220, gw250114_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114F220Test_consistent,
          gw250114Tau220Test_consistent⟩
  intro f tau hf htau
  unfold ringdown_s1007_freqToTauRatio ringdown_s995_dampingToFreqRatio
    ringdown_w4_dampingRate ringdown_w4_wavePeriod ringdown_w5_qnmCycles
  refine ⟨by field_simp [hf, htau],
          by field_simp [hf, htau],
          by field_simp [hf, htau]⟩

/-- **Derived 1σ dynamic-range sign reciprocity and joint `(f_220, τ_220)` product bracket.**
    Proves that `ringdown_s1007_observableDynamicRange val unc * ringdown_s1007_observableDynamicRange val (-unc) = 1`
    and `ringdown_s1007_observableDynamicRange val unc - 1 = 2 * (unc / val) / (1 - unc / val)` for
    `val ≠ 0, val - unc ≠ 0, val + unc ≠ 0`, and brackets the GW250114 `(2,2,0)` joint cycle-count
    1σ dynamic-range product `(428 / 411) * (451 / 367) = 193028 / 150837 ∈ [1.279, 1.280]`. -/
theorem gw250114_s1011_range_prod_matches_derived :
    (∀ val unc : ℚ, val ≠ 0 → val - unc ≠ 0 → val + unc ≠ 0 →
      ringdown_s1007_observableDynamicRange val unc *
        ringdown_s1007_observableDynamicRange val (-unc) = 1 ∧
      ringdown_s1007_observableDynamicRange val unc - 1 =
        2 * ringdown_w12_relativeUncertainty val unc /
          (1 - ringdown_w12_relativeUncertainty val unc)) ∧
    (ringdown_s1007_observableDynamicRange
       gw250114_f_220.value gw250114_f_220.uncertainty *
     ringdown_s1007_observableDynamicRange
       gw250114_tau_220.value gw250114_tau_220.uncertainty = 193028 / 150837 ∧
     (193028 / 150837 : ℚ) ∈ Set.Icc (1279 / 1000 : ℚ) (1280 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaF220Test) ∧
    TestablePrediction.isConsistent (alpha := GW250114DeltaTau220Test) := by
  refine ⟨?_,
          ⟨by norm_num [ringdown_s1007_observableDynamicRange, gw250114_f_220, gw250114_tau_220],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw250114DeltaF220Test_consistent,
          gw250114DeltaTau220Test_consistent⟩
  intro val unc hval hvu hvpu
  have h1mr : 1 - unc / val ≠ 0 := by
    intro h0
    apply hvu
    have h1 : val * (1 - unc / val) = val - unc := by field_simp [hval]
    linarith [h1, mul_eq_zero_of_right val h0]
  unfold ringdown_s1007_observableDynamicRange ringdown_w12_relativeUncertainty
  constructor
  · have hvpu' : val - -unc ≠ 0 := by
      intro h0
      apply hvpu
      linarith
    field_simp [hvu, hvpu, hvpu']
    ring
  · field_simp [hval, hvu, h1mr]
    ring

example : ringdown_w5_imrFractionalConsistency 62 62 = 0 :=
  (gw250114_imr_mass_spin_consistency_matches_derived 62 0).1

#check kerrFractionalDeviation
#check kerrFractionalDeviation_self
#check ringdown_w5_imrFractionalConsistency
#check ringdown_w5_qnmCycles
#check ringdown_w4_wavePeriod
#check ringdown_w4_dampingRate
#check ringdown_w12_qualityFactor
#check ringdown_w12_relativeUncertainty
#check ringdown_w12_nullPull
#check ringdown_s995_reconstructedObservable
#check ringdown_s995_dampingToFreqRatio
#check ringdown_s999_perturbedCyclesFactor
#check ringdown_s999_chiSqContribution
#check ringdown_s1003_perturbedDampingToFreqFactor
#check ringdown_s1003_quadratureRelativeUncertaintySq
#check ringdown_s1007_freqToTauRatio
#check ringdown_s1007_observableDynamicRange
#check gw250114_kerr_221_null_matches_derived
#check gw250114_kerr_tau220_null_matches_derived
#check gw250114_imr_mass_spin_consistency_matches_derived
#check gw250114_qnm_220_damping_cycles_matches_derived
#check gw250114_qnm_220_period_and_damping_rate_matches_derived
#check gw250114_overtone_precision_hierarchy_and_null_boundary_matches_derived
#check gw250114_qnm_220_quality_factor_and_fractional_precision_matches_derived
#check gw250114_five_parameter_pull_and_imr_antisymmetry_matches_derived
#check gw250114_s995_kerr_baseline_inversion_and_interval_enclosure_matches_derived
#check gw250114_s995_damping_to_frequency_ratio_and_reciprocity_matches_derived
#check gw250114_s999_qnm_cycles_perturbation_and_kerr_product_matches_derived
#check gw250114_s999_five_parameter_chi_sq_and_dof_average_matches_derived
#check gw250114_s1003_perturbed_damping_freq_factor_and_reciprocity_matches_derived
#check gw250114_s1003_qnm_quadrature_uncertainty_and_variance_dominance_matches_derived
#check gw250114_s1007_freq_to_tau_ratio_and_perturbation_factor_matches_derived
#check gw250114_s1007_observable_dynamic_range_cayley_and_220_bounds_matches_derived
#check gw250114_s1011_qnm_ratios_matches_derived
#check gw250114_s1011_range_prod_matches_derived

assert_pure_kernel kerrFractionalDeviation_self
assert_pure_kernel gw250114_kerr_221_null_matches_derived
assert_pure_kernel gw250114_kerr_tau220_null_matches_derived
assert_pure_kernel gw250114_imr_mass_spin_consistency_matches_derived
assert_pure_kernel gw250114_qnm_220_damping_cycles_matches_derived
assert_pure_kernel gw250114_qnm_220_period_and_damping_rate_matches_derived
assert_pure_kernel gw250114_overtone_precision_hierarchy_and_null_boundary_matches_derived
assert_pure_kernel gw250114_qnm_220_quality_factor_and_fractional_precision_matches_derived
assert_pure_kernel gw250114_five_parameter_pull_and_imr_antisymmetry_matches_derived
assert_pure_kernel gw250114_s995_kerr_baseline_inversion_and_interval_enclosure_matches_derived
assert_pure_kernel gw250114_s995_damping_to_frequency_ratio_and_reciprocity_matches_derived
assert_pure_kernel gw250114_s999_qnm_cycles_perturbation_and_kerr_product_matches_derived
assert_pure_kernel gw250114_s999_five_parameter_chi_sq_and_dof_average_matches_derived
assert_pure_kernel gw250114_s1003_perturbed_damping_freq_factor_and_reciprocity_matches_derived
assert_pure_kernel gw250114_s1003_qnm_quadrature_uncertainty_and_variance_dominance_matches_derived
assert_pure_kernel gw250114_s1007_freq_to_tau_ratio_and_perturbation_factor_matches_derived
assert_pure_kernel gw250114_s1007_observable_dynamic_range_cayley_and_220_bounds_matches_derived
assert_pure_kernel gw250114_s1011_qnm_ratios_matches_derived
assert_pure_kernel gw250114_s1011_range_prod_matches_derived

end PhysProof
