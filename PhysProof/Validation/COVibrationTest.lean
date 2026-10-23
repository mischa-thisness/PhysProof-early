/- @dashboard
id: co_vibration_test
label: CO Vibrational Spacing — the harmonic oscillator's honest miss
domain: other
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction, harmonic_osc
desc: The harmonic oscillator predicts exactly equal vibrational level spacing, so the ratio of successive intervals is exactly 1. Carbon monoxide says 0.98760. This benchmark records that miss as a kernel-checked negation rather than hiding it — the model is right to one percent and wrong at one part in a thousand, and the residual is the anharmonicity that the ideal oscillator omits by construction.
relevance: Almost every benchmark in this corpus passes. This one fails on purpose, and the failure is the point — a theory that cannot be caught missing is not being tested. The harmonic oscillator's equal-spacing prediction is DERIVED here, not asserted (HO_energy_eigenstate gives E_n = omega*(n+1/2) for every n, from the proved eigenstate ladder), so the comparison is between a theorem and a catalogued measurement, and the 1.24 percent deficit is bracketed rather than waved at. It is also the first downstream consumer of HarmonicOscillator.lean, whose s797 note recorded that wiring as a deliberately open architecture decision.
diffRationale: One Measurement (the exact rational ratio of two catalogued NIST WebBook vibrational intervals) + a derived equal-spacing ratio from the harmonic ladder + the kernel-backed negation the pass-false flag asserts + a formula lock pinning the ratio to its two source literals + a companion consistency proof at an anharmonicity-sized band, so the miss is bracketed on both sides. No sorrys, no axioms beyond the kernel.
ref: Huber & Herzberg (1979) via NIST Chemistry WebBook; Guelachvili et al. (1983)
url: https://webbook.nist.gov/cgi/cbook.cgi?ID=C630080&Mask=1000
links:
  - NIST Chemistry WebBook: Constants of Diatomic Molecules for CO | https://webbook.nist.gov/cgi/cbook.cgi?ID=C630080&Mask=1000 | data
  - Huber & Herzberg 1979: Molecular Spectra and Molecular Structure IV | https://doi.org/10.1007/978-1-4757-0961-2 | book
  - Guelachvili et al. 1983: Dunham coefficients for seven isotopic species of CO | https://doi.org/10.1016/0022-2852(83)90203-5 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
A quantum harmonic oscillator is a perfect ladder: every rung is the same distance above the last one, so the gap from rung 1 to 2 divided by the gap from 0 to 1 should be exactly 1. A real carbon monoxide molecule gives 0.9876 — its rungs crowd together slightly as you climb, because a real chemical bond gets easier to stretch as it lengthens and eventually breaks, while the ideal oscillator's spring never tires. This file proves the ladder prediction from the oscillator's own mathematics, records the measured molecular numbers, and then proves — in the kernel, not in a comment — that the two disagree at the tenth-of-a-percent level. The benchmark is filed as failing, which is the honest verdict.
confidence: 90
breaks: Calling the deficit "rungs crowding" hides that the model is not merely imprecise but structurally different (a real bond has finitely many bound levels and a dissociation limit; the ideal oscillator has infinitely many), and the WebBook constants come with no published error bars, so the disagreement's size is exact while its uncertainty is unstated.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="64" x2="34" y2="64" stroke="var(--green)"/>
  <line x1="14" y1="49" x2="34" y2="49" stroke="var(--green)"/>
  <line x1="14" y1="34" x2="34" y2="34" stroke="var(--green)"/>
  <line x1="14" y1="19" x2="34" y2="19" stroke="var(--green)"/>
  <text x="16" y="14" font-size="6.5" fill="var(--green)" stroke="none">ideal</text>
  <line x1="46" y1="64" x2="66" y2="64" stroke="var(--amber)"/>
  <line x1="46" y1="49.4" x2="66" y2="49.4" stroke="var(--amber)"/>
  <line x1="46" y1="35.2" x2="66" y2="35.2" stroke="var(--amber)"/>
  <line x1="46" y1="21.6" x2="66" y2="21.6" stroke="var(--amber)"/>
  <text x="48" y="14" font-size="6.5" fill="var(--amber)" stroke="none">CO</text>
  <path d="M38 40 L42 40" stroke="var(--text2)" stroke-dasharray="2 2"/>
</svg>
-/
/- @experiment
- name: co_vibrational_spacing_ratio
  display_name: "CO vibrational interval ratio dG(3/2)/dG(1/2) (12C16O, X1Sigma+)"
  lean_def: co_vibrational_spacing_ratio
  value: 0.98760
  uncertainty: 0.0
  unit: "dimensionless (ratio of successive vibrational intervals)"
  theory_bound: "[0.999, 1.001]"
  theory_bound_name: "Ideal harmonic oscillator equal spacing: ratio exactly 1 (HO_energy_eigenstate)"
  pass: false
  reference: "K.P. Huber & G. Herzberg, Molecular Spectra and Molecular Structure IV (1979), via NIST Chemistry WebBook"
  doi: "10.1007/978-1-4757-0961-2"
  year: 1979
  lab: "NIST Chemistry WebBook (Huber-Herzberg compilation, data through Oct 1976)"
  witness_level: intended
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.Quantum.HarmonicOscillator

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # Carbon monoxide breaks the harmonic ladder (NIST WebBook)

The quantum harmonic oscillator has exactly equally spaced levels: `E_n = ω(n + 1/2)`, so
`E_{n+1} − E_n = ω` for every `n` and the ratio of successive intervals is exactly `1`.
That is not an assumption here — `HO_energy_eigenstate`
(`Physics/Quantum/HarmonicOscillator.lean`) proves the eigenvalue for every `n` from the
proved eigenstate ladder `N φ_n = n φ_n`, and this file's `HO_spacing_ratio_one` reads the
ratio off it.

A real diatomic molecule disagrees. For `¹²C¹⁶O` in its `X¹Σ⁺` ground state the standard
constants are `ω_e = 2169.81358 cm⁻¹` and `ω_e x_e = 13.28831 cm⁻¹`, giving vibrational
intervals `ΔG(v+1/2) = ω_e − 2 ω_e x_e (v+1)`:

    ΔG(1/2) = 2143.23696 cm⁻¹,    ΔG(3/2) = 2116.66034 cm⁻¹,
    ratio   = 105833017 / 107161848 = 0.9875997752…

The rungs crowd together as `v` climbs — the anharmonicity `ω_e x_e`, which the ideal
oscillator omits by construction. The deficit is `1328831/107161848 ≈ 1.24 %`.

**This benchmark is filed `pass: false`, and that is the honest verdict.** It is the third
*honest miss* in the corpus — joining the primordial lithium-7 discrepancy
(`BBNDeuteriumTest.lean`) and the holometer holographic-noise null (`DigitalTest.lean`) —
and the only one of the three where a *model in this library* is the thing that misses.

Counting care: the benchmark reports five `pass: false` records, but two of those are the
deliberate mutation-test negative controls in `MutationTest.lean` (a wrong Z mass, a
transposed α⁻¹), whose *failing is the control succeeding* — they are guarded by theorems
like `z_mass_mutant_rejected`, so a control that silently started passing would break the
build. Failing records and honest misses are different counts, and this file is the third
of the latter, not the fifth of the former. The miss is bracketed on both sides: `co_spacing_ratio_not_consistent_with_harmonic`
proves the measured ratio is outside the ideal band `[0.999, 1.001]`, and
`co_spacing_ratio_within_anharmonic_band` proves it *is* inside `[0.985, 0.99]` — so the
harmonic oscillator is right to about a percent and wrong at a tenth of a percent, which is
the precise sense in which it is a good model.

**Honest scope.** The WebBook publishes no uncertainties on `ω_e` or `ω_e x_e`, so the
record carries `uncertainty := 0` as an exact-by-definition ratio of two catalogued
literals rather than a resolved measurement; the disagreement's size is exact while its
error bar is unstated. The constants come from the Huber-Herzberg compilation (data through
October 1976), **not** from Guelachvili et al. 1983 — that later Dunham analysis is the
modern definitive treatment of CO but is not the source of these two numbers, and citing it
for them would be a citation error. Both `v = 0, 1` intervals are safely in the low-`v`
regime where the quadratic `ω_e x_e` term suffices (the WebBook's footnote adds higher-order
corrections for `v ≤ 37`).

## Main definitions
- `HO_level` : the real-valued energy ladder `ω(n + 1/2)` whose complex form is the
  eigenvalue proved in `HO_energy_eigenstate`.
- `co_vibrational_spacing_ratio` : the exact catalogued ratio, `0.98760`.

## Theorems
- `HO_level_spacing` / `HO_spacing_ratio_one` : the derived equal-spacing prediction.
- `co_ratio_matches_webbook_formula` : the value is pinned to its two source literals.
- `co_spacing_ratio_not_consistent_with_harmonic` : the kernel backing for `pass: false`.
- `co_anharmonic_deficit_bracket` : the miss is `1.24 %`, bracketed.
- `co_spacing_ratio_within_anharmonic_band` : and it *passes* at anharmonic tolerance.
- `equal_spacing_theory_falsified` : equal spacing at 0.1 % is refuted for CO.
-/

/-! ## The derived harmonic prediction -/

/-- The harmonic-oscillator energy ladder in real form: `E_n = ω(n + 1/2)`.

    This is the real-valued shadow of the eigenvalue proved in
    `HO_energy_eigenstate`, whose statement gives
    `H φ_n = (ω(n + 1/2)) φ_n` over `ℂ`. -/
noncomputable def HO_level (ω : ℝ) (n : ℕ) : ℝ := ω * ((n : ℝ) + 1 / 2)

/-- **Equal spacing.** Successive harmonic levels differ by `ω`, independent of `n`. -/
theorem HO_level_spacing (ω : ℝ) (n : ℕ) :
    HO_level ω (n + 1) - HO_level ω n = ω := by
  unfold HO_level
  push_cast
  ring

/-- **The derived interval ratio is exactly 1.**

    For the ideal oscillator the `v = 1` and `v = 0` intervals are both `ω`, so their
    ratio is `1` for every nonzero `ω` — the prediction CO is tested against. -/
theorem HO_spacing_ratio_one (ω : ℝ) (hω : ω ≠ 0) :
    (HO_level ω 2 - HO_level ω 1) / (HO_level ω 1 - HO_level ω 0) = 1 := by
  unfold HO_level
  push_cast
  field_simp
  norm_num

/-! ## The measurement -/

/-- Ratio of successive vibrational intervals of `¹²C¹⁶O` (`X¹Σ⁺`):
    `ΔG(3/2)/ΔG(1/2) = 0.9875997752…`, computed exactly from the catalogued
    `ω_e = 2169.81358 cm⁻¹` and `ω_e x_e = 13.28831 cm⁻¹`. The ideal harmonic value is `1`. -/
-- exact-by-definition: an exact rational ratio of two catalogued WebBook literals. The
-- Huber-Herzberg compilation states no uncertainties on the two constants, so no honest
-- error bar exists to quote; the theory bands, not a sigma, carry the resolution here.
def co_vibrational_spacing_ratio : Measurement where
  experimentName := "CO vibrational interval ratio ΔG(3/2)/ΔG(1/2) (12C16O, X¹Σ⁺)"
  source := "K.P. Huber & G. Herzberg, Molecular Spectra and Molecular Structure IV (1979), via NIST Chemistry WebBook"
  doi := "10.1007/978-1-4757-0961-2"
  year := 1979
  value := 105833017 / 107161848 -- 0.9875997752… (exact ratio of the two catalogued intervals)
  uncertainty := 0 -- the compilation publishes no error bars on ω_e or ω_e x_e
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-- **The recorded value is pinned to its two source literals.**

    `ΔG(3/2)/ΔG(1/2) = (ω_e − 4 ω_e x_e)/(ω_e − 2 ω_e x_e)` with
    `ω_e = 2169.81358` and `ω_e x_e = 13.28831`. A drift in either catalogued
    constant breaks this equation, so the ratio cannot silently disagree with
    the numbers it claims to come from. -/
theorem co_ratio_matches_webbook_formula :
    (co_vibrational_spacing_ratio.value : ℚ) =
      (216981358 / 100000 - 4 * (1328831 / 100000)) /
      (216981358 / 100000 - 2 * (1328831 / 100000)) := by
  norm_num [co_vibrational_spacing_ratio]

/-! ## The honest miss -/

/-- **Kernel backing for the `pass: false` flag.**

    The measured CO ratio `0.98760` is NOT consistent with the ideal harmonic band
    `[0.999, 1.001]`: containment would require `0.999 ≤ 0.98760`, false by `0.0114`.
    This is the direct negation the YAML `pass: false` asserts — the harmonic oscillator,
    tested at a tenth of a percent against a real molecule, misses. -/
theorem co_spacing_ratio_not_consistent_with_harmonic :
    ¬ co_vibrational_spacing_ratio.consistentWith
      (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  intro h
  have h1 := ((Measurement.consistentWith_Icc_iff _ _ _).mp h).1
  norm_num [co_vibrational_spacing_ratio] at h1

/-- **The size of the miss: 1.24 %.**

    `1 − ΔG(3/2)/ΔG(1/2) = 1328831/107161848 ≈ 0.0124`, bracketed strictly between
    `0.0123` and `0.0125`. Physically this deficit is `2 ω_e x_e / ΔG(1/2)` — the
    anharmonicity, in units of the first interval. -/
theorem co_anharmonic_deficit_bracket :
    (123 : ℚ) / 10 ^ 4 < 1 - co_vibrational_spacing_ratio.value ∧
    1 - co_vibrational_spacing_ratio.value < 125 / 10 ^ 4 := by
  constructor <;> norm_num [co_vibrational_spacing_ratio]

/-- **And the model passes at anharmonic tolerance.**

    The same ratio *is* consistent with `[0.985, 0.99]`. Conjoined with the negation
    above, this brackets the harmonic oscillator's accuracy from both sides: right to
    about a percent, wrong at a tenth of a percent. A model is only falsified at a
    stated resolution, and this pair states it. -/
theorem co_spacing_ratio_within_anharmonic_band :
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [co_vibrational_spacing_ratio]

/-- **The derived prediction, the band, and the miss, in one statement.**

    Three conjuncts: the harmonic ratio is exactly `1` for every nonzero `ω` (derived,
    not asserted); that `1` lies inside the band the benchmark tests; and the CO
    measurement does not. This is what makes the entry a test rather than a note — the
    theory side moves if the oscillator's mathematics changes. -/
theorem co_harmonic_prediction_matches_derived :
    (∀ ω : ℝ, ω ≠ 0 →
      (HO_level ω 2 - HO_level ω 1) / (HO_level ω 1 - HO_level ω 0) = 1)
    ∧ (1 : ℝ) ∈ Set.Icc (999 / 1000 : ℝ) (1001 / 1000)
    ∧ ¬ co_vibrational_spacing_ratio.consistentWith
        (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  refine ⟨fun ω hω => HO_spacing_ratio_one ω hω, ?_, co_spacing_ratio_not_consistent_with_harmonic⟩
  rw [Set.mem_Icc]
  norm_num

/-! ## Falsifier -/

/-- **Falsifier.** Any theory `T` implying that CO's vibrational intervals are equally
    spaced to a tenth of a percent — the ideal harmonic ladder — is refuted by the
    catalogued constants.

    Note the polarity: here it is the *model* that is refuted by the *measurement*, the
    reverse of the usual direction in this corpus, where a measurement rules out a rival
    theory. Equal spacing survives at percent-level tolerance
    (`co_spacing_ratio_within_anharmonic_band`); it is the 0.1 % claim that dies. -/
theorem equal_spacing_theory_falsified (T : Prop)
    (hT : T → co_vibrational_spacing_ratio.consistentWith
      (Set.Icc (999 / 1000 : ℝ) (1001 / 1000))) : ¬ T :=
  Measurement.falsifies hT co_spacing_ratio_not_consistent_with_harmonic

#check HO_level
#check HO_level_spacing
#check HO_spacing_ratio_one
#check co_vibrational_spacing_ratio
#check co_ratio_matches_webbook_formula
#check co_spacing_ratio_not_consistent_with_harmonic
#check co_anharmonic_deficit_bracket
#check co_spacing_ratio_within_anharmonic_band
#check co_harmonic_prediction_matches_derived
#check equal_spacing_theory_falsified
#check @HO_energy_eigenstate

/-- First-order Dunham vibrational level spacing
    `ΔG(v + 1/2) = G(v + 1) - G(v) = ω_e - 2 ω_e x_e (v + 1)`. -/
noncomputable def covib_dunhamInterval (ω_e ω_e_x_e : ℝ) (v : ℕ) : ℝ :=
  ω_e - 2 * ω_e_x_e * ((v : ℝ) + 1)

/-- **Derived Dunham spacing ratio and harmonic-limit recovery lock.**
    At zero anharmonicity (`ω_e x_e = 0`, `ω_e ≠ 0`), the Dunham ratio
    `covib_dunhamInterval ω_e 0 1 / covib_dunhamInterval ω_e 0 0` coincides with
    the harmonic-oscillator spacing ratio `(HO_level ω_e 2 - HO_level ω_e 1) / (HO_level ω_e 1 - HO_level ω_e 0) = 1`;
    at the Huber–Herzberg ¹²C¹⁶O constants (`ω_e = 2169.81358`, `ω_e x_e = 13.28831`),
    it equals `(co_vibrational_spacing_ratio.value : ℝ)` and satisfies
    `co_vibrational_spacing_ratio.consistentWith [0.985, 0.99]`. -/
theorem covib_dunham_ratio_matches_derived :
    (∀ ω_e : ℝ, ω_e ≠ 0 →
      covib_dunhamInterval ω_e 0 1 / covib_dunhamInterval ω_e 0 0 =
        (HO_level ω_e 2 - HO_level ω_e 1) / (HO_level ω_e 1 - HO_level ω_e 0)) ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 /
        covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 =
      (co_vibrational_spacing_ratio.value : ℝ) ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  refine ⟨?_, ?_, co_spacing_ratio_within_anharmonic_band⟩
  · intro ω_e hω
    rw [HO_spacing_ratio_one ω_e hω]
    unfold covib_dunhamInterval
    simp [div_self hω]
  · unfold covib_dunhamInterval
    simp [co_vibrational_spacing_ratio]
    norm_num

/-- **Derived Dunham anharmonicity deficit identity and CO bracket lock.**
    For any `ω_e, ω_e x_e` with nonzero fundamental spacing `ΔG(1/2) ≠ 0`, the
    deviation of the vibrational spacing ratio from unity satisfies the exact
    algebraic identity `1 - ΔG(3/2) / ΔG(1/2) = 2 ω_e x_e / ΔG(1/2)`; evaluated
    at the Huber–Herzberg ¹²C¹⁶O constants, this derived deficit equals
    `1 - (co_vibrational_spacing_ratio.value : ℝ)` and lies in `(0.0123, 0.0125)`. -/
theorem covib_anharmonic_deficit_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ, covib_dunhamInterval ω_e ω_e_x_e 0 ≠ 0 →
      1 - covib_dunhamInterval ω_e ω_e_x_e 1 / covib_dunhamInterval ω_e ω_e_x_e 0 =
        2 * ω_e_x_e / covib_dunhamInterval ω_e ω_e_x_e 0) ∧
    2 * (1328831 / 100000 : ℝ) /
        covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 =
      1 - (co_vibrational_spacing_ratio.value : ℝ) ∧
    1 - (co_vibrational_spacing_ratio.value : ℝ) ∈
      Set.Ioo (123 / 10 ^ 4 : ℝ) (125 / 10 ^ 4) := by
  refine ⟨?_, ?_, ?_⟩
  · intro ω_e ω_e_x_e h0
    have hnum : covib_dunhamInterval ω_e ω_e_x_e 0 - covib_dunhamInterval ω_e ω_e_x_e 1 =
        2 * ω_e_x_e := by
      unfold covib_dunhamInterval
      push_cast
      ring
    rw [one_sub_div h0, hnum]
  · unfold covib_dunhamInterval
    simp [co_vibrational_spacing_ratio]
    norm_num
  · rw [Set.mem_Ioo]
    simp [co_vibrational_spacing_ratio]
    norm_num

/-- **Dunham constant second-difference law and Huber–Herzberg interval values match derived formulas.**
    Proves that successive Dunham vibrational intervals crowd by the constant step
    `ΔG(v + 1/2) - ΔG(v + 3/2) = 2 ω_e x_e` for every `v : ℕ` (vanishing in the
    harmonic limit), and pins the derived ¹²C¹⁶O fundamental and first overtone
    spacings `ΔG(1/2) = 2143.23696 cm⁻¹` and `ΔG(3/2) = 2116.66034 cm⁻¹`. -/
theorem covib_second_difference_and_intervals_matches_derived :
    (∀ (ω_e ω_e_x_e : ℝ) (v : ℕ),
      covib_dunhamInterval ω_e ω_e_x_e v - covib_dunhamInterval ω_e ω_e_x_e (v + 1) =
        2 * ω_e_x_e) ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 = 214323696 / 100000 ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 = 211666034 / 100000 ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 -
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 =
        2 * (1328831 / 100000) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro ω_e ω_e_x_e v
    unfold covib_dunhamInterval
    push_cast
    ring
  · unfold covib_dunhamInterval; norm_num
  · unfold covib_dunhamInterval; norm_num
  · unfold covib_dunhamInterval; norm_num

/-- **Universal n-step harmonic ratio, zero-point energy, and harmonic-band miss margin match derived formulas.**
    Proves that for every `n : ℕ` and `ω ≠ 0`, the harmonic oscillator has zero-point
    energy `HO_level ω 0 = ω / 2` and unit adjacent interval ratio
    `(HO_level ω (n + 2) - HO_level ω (n + 1)) / (HO_level ω (n + 1) - HO_level ω n) = 1`,
    while the measured ¹²C¹⁶O ratio misses the `[0.999, 1.001]` lower edge `0.999` by
    a margin in `(0.0114, 0.0115)`. -/
theorem covib_harmonic_ladder_and_miss_margin_matches_derived :
    (∀ ω : ℝ, HO_level ω 0 = ω / 2) ∧
    (∀ (ω : ℝ) (n : ℕ), ω ≠ 0 →
      (HO_level ω (n + 2) - HO_level ω (n + 1)) / (HO_level ω (n + 1) - HO_level ω n) = 1) ∧
    (114 / 10000 : ℚ) < 999 / 1000 - co_vibrational_spacing_ratio.value ∧
    999 / 1000 - co_vibrational_spacing_ratio.value < 115 / 10000 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro ω
    unfold HO_level
    ring
  · intro ω n hω
    have h1 : HO_level ω (n + 2) - HO_level ω (n + 1) = ω := HO_level_spacing ω (n + 1)
    have h2 : HO_level ω (n + 1) - HO_level ω n = ω := HO_level_spacing ω n
    rw [h1, h2, div_self hω]
  · norm_num [co_vibrational_spacing_ratio]
  · norm_num [co_vibrational_spacing_ratio]

/-- **Two-quantum first-overtone transition sum and anharmonic redshift match derived formulas.**
    Proves that the harmonic two-quantum transition satisfies
    `HO_level ω 2 - HO_level ω 0 = 2 * (HO_level ω 1 - HO_level ω 0)`, whereas the Dunham
    two-quantum overtone `ΔG(1/2) + ΔG(3/2)` is redshifted below `2 * ΔG(1/2)` by `2 ω_e x_e`;
    at the Huber–Herzberg ¹²C¹⁶O constants, `ΔG(1/2) + ΔG(3/2) = 4259.8973 cm⁻¹` and its
    ratio to `2 * ΔG(1/2)` equals `(1 + co_vibrational_spacing_ratio.value) / 2`. -/
theorem covib_overtone_sum_and_redshift_matches_derived :
    (∀ ω : ℝ, HO_level ω 2 - HO_level ω 0 = 2 * (HO_level ω 1 - HO_level ω 0)) ∧
    (∀ ω_e ω_e_x_e : ℝ,
      2 * covib_dunhamInterval ω_e ω_e_x_e 0 -
        (covib_dunhamInterval ω_e ω_e_x_e 0 + covib_dunhamInterval ω_e ω_e_x_e 1) =
          2 * ω_e_x_e) ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 +
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 =
        42598973 / 10000 ∧
    (covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 +
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1) /
      (2 * covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0) =
        (1 + (co_vibrational_spacing_ratio.value : ℝ)) / 2 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro ω; unfold HO_level; ring
  · intro ω_e ω_e_x_e; unfold covib_dunhamInterval; push_cast; ring
  · unfold covib_dunhamInterval; norm_num
  · unfold covib_dunhamInterval
    simp [co_vibrational_spacing_ratio]
    norm_num

/-- **Birge–Sponer spectroscopic parameter inversion and tight CO ratio bracket match derived constants.**
    Proves the exact linear Birge–Sponer inversion identities
    `2 ΔG(1/2) - ΔG(3/2) = ω_e` and `(ΔG(1/2) - ΔG(3/2)) / 2 = ω_e x_e` reconstructing
    the equilibrium harmonic frequency and anharmonicity from the first two intervals,
    verifies recovery of `ω_e = 2169.81358 cm⁻¹` for ¹²C¹⁶O, and brackets
    `co_vibrational_spacing_ratio.value` inside `(0.9875, 0.9877) ⊆ [0.985, 0.99]`. -/
theorem covib_birge_sponer_inversion_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ,
      2 * covib_dunhamInterval ω_e ω_e_x_e 0 - covib_dunhamInterval ω_e ω_e_x_e 1 = ω_e ∧
      (covib_dunhamInterval ω_e ω_e_x_e 0 - covib_dunhamInterval ω_e ω_e_x_e 1) / 2 = ω_e_x_e) ∧
    2 * covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 -
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 = 216981358 / 100000 ∧
    (co_vibrational_spacing_ratio.value : ℝ) ∈ Set.Ioo (9875 / 10000 : ℝ) (9877 / 10000) ∧
    Set.Icc (9875 / 10000 : ℝ) (9877 / 10000) ⊆ Set.Icc (985 / 1000 : ℝ) (99 / 100) := by
  refine ⟨?_, ?_, ?_, Set.Icc_subset_Icc (by norm_num) (by norm_num)⟩
  · intro ω_e ω_e_x_e
    unfold covib_dunhamInterval
    push_cast
    exact ⟨by ring, by ring⟩
  · unfold covib_dunhamInterval; norm_num
  · rw [Set.mem_Ioo]
    simp [co_vibrational_spacing_ratio]
    norm_num

/-- **Three-point Birge–Sponer collinearity, second-overtone `v = 0 → 3` redshift, and `ΔG(5/2)/ΔG(1/2)` ratio match derived formulas.**
    Proves that any three consecutive Dunham intervals satisfy the arithmetic-mean relation
    `ΔG(v + 1/2) + ΔG(v + 5/2) = 2 ΔG(v + 3/2)` and the three-quantum second-overtone redshift
    `3 ΔG(1/2) - (ΔG(1/2) + ΔG(3/2) + ΔG(5/2)) = 6 ω_e x_e`; at the Huber–Herzberg ¹²C¹⁶O
    constants, `ΔG(5/2) = 2090.08372 cm⁻¹`, the three-quantum transition equals `6349.98102 cm⁻¹`,
    and `ΔG(5/2) / ΔG(1/2) = 2 * co_vibrational_spacing_ratio.value - 1`. -/
theorem covib_w15_second_overtone_and_three_point_linearity_matches_derived :
    (∀ (ω_e ω_e_x_e : ℝ) (v : ℕ),
      covib_dunhamInterval ω_e ω_e_x_e v + covib_dunhamInterval ω_e ω_e_x_e (v + 2) =
        2 * covib_dunhamInterval ω_e ω_e_x_e (v + 1)) ∧
    (∀ ω_e ω_e_x_e : ℝ,
      3 * covib_dunhamInterval ω_e ω_e_x_e 0 -
        (covib_dunhamInterval ω_e ω_e_x_e 0 +
         covib_dunhamInterval ω_e ω_e_x_e 1 +
         covib_dunhamInterval ω_e ω_e_x_e 2) = 6 * ω_e_x_e) ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 2 = 209008372 / 100000 ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 +
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 1 +
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 2 = 634998102 / 100000 ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 2 /
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 =
        2 * (co_vibrational_spacing_ratio.value : ℝ) - 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro ω_e ω_e_x_e v; unfold covib_dunhamInterval; push_cast; ring
  · intro ω_e ω_e_x_e; unfold covib_dunhamInterval; push_cast; ring
  · unfold covib_dunhamInterval; norm_num
  · unfold covib_dunhamInterval; norm_num
  · unfold covib_dunhamInterval
    simp [co_vibrational_spacing_ratio]
    norm_num

/-- **Multi-quantum harmonic and Dunham ladder differences and `[0.985, 0.99]` interior band margins match derived bounds.**
    Proves that `k`-step harmonic transitions scale as `HO_level ω (n + k) - HO_level ω n = k ω`
    while `k`-step Dunham interval crowding scales as `ΔG(v + 1/2) - ΔG(v + k + 1/2) = 2 k ω_e x_e`,
    brackets the lower and upper margins of `co_vibrational_spacing_ratio` inside `[0.985, 0.99]`
    within `(0.0025, 0.0027)` and `(0.0023, 0.0025)`, and confirms anharmonic band consistency. -/
theorem covib_w15_anharmonic_band_margins_and_multi_step_ladder_matches_derived :
    (∀ (ω : ℝ) (n k : ℕ), HO_level ω (n + k) - HO_level ω n = (k : ℝ) * ω) ∧
    (∀ (ω_e ω_e_x_e : ℝ) (v k : ℕ),
      covib_dunhamInterval ω_e ω_e_x_e v - covib_dunhamInterval ω_e ω_e_x_e (v + k) =
        2 * (k : ℝ) * ω_e_x_e) ∧
    (co_vibrational_spacing_ratio.value - 985 / 1000 : ℚ) ∈
      Set.Ioo (25 / 10000 : ℚ) (27 / 10000) ∧
    (99 / 100 - co_vibrational_spacing_ratio.value : ℚ) ∈
      Set.Ioo (23 / 10000 : ℚ) (25 / 10000) ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, co_spacing_ratio_within_anharmonic_band⟩
  · intro ω n k; unfold HO_level; push_cast; ring
  · intro ω_e ω_e_x_e v k; unfold covib_dunhamInterval; push_cast; ring
  · rw [Set.mem_Ioo]; simp [co_vibrational_spacing_ratio]; norm_num
  · rw [Set.mem_Ioo]; simp [co_vibrational_spacing_ratio]; norm_num

/-- **Anharmonic Dunham vibrational term value**
    `G(v) = ω_e (v + 1/2) - ω_e x_e (v + 1/2)²` (in `cm⁻¹`, Herzberg 1950 eq. III.72). -/
noncomputable def covib_w20_dunhamTerm (ω_e ω_e_x_e : ℝ) (v : ℕ) : ℝ :=
  ω_e * ((v : ℝ) + 1 / 2) - ω_e_x_e * ((v : ℝ) + 1 / 2) ^ 2

/-- **Morse / Birge–Sponer linear-extrapolation dissociation energy scale**
    `D_e = ω_e² / (4 ω_e x_e)` (in `cm⁻¹`). -/
noncomputable def covib_w20_birgeSponerDissociation_cm1 (ω_e ω_e_x_e : ℝ) : ℝ :=
  ω_e ^ 2 / (4 * ω_e_x_e)

/-- **Dunham vibrational term energy `G(v)`, exact first-difference recovery of `ΔG(v + 1/2)`, and ¹²C¹⁶O zero-point energy `G(0)` match derived formulas.**
    Proves that `covib_w20_dunhamTerm` reduces to `HO_level` when `ω_e_x_e = 0`, its adjacent
    difference `G(v + 1) - G(v)` equals `covib_dunhamInterval ω_e ω_e_x_e v`, its zero-point
    energy `G(0) = ω_e / 2 - ω_e x_e / 4` equals `86526777 / 80000 cm⁻¹ ∈ [1081.5, 1081.6] cm⁻¹`
    for ¹²C¹⁶O, and the term-difference ratio `(G(2) - G(1)) / (G(1) - G(0))` equals
    `co_vibrational_spacing_ratio.value`. -/
theorem covib_w20_dunham_term_energy_and_zpe_matches_derived :
    (∀ (ω : ℝ) (v : ℕ), covib_w20_dunhamTerm ω 0 v = HO_level ω v) ∧
    (∀ (ω_e ω_e_x_e : ℝ) (v : ℕ),
      covib_w20_dunhamTerm ω_e ω_e_x_e (v + 1) - covib_w20_dunhamTerm ω_e ω_e_x_e v =
        covib_dunhamInterval ω_e ω_e_x_e v) ∧
    (∀ ω_e ω_e_x_e : ℝ,
      covib_w20_dunhamTerm ω_e ω_e_x_e 0 = ω_e / 2 - ω_e_x_e / 4) ∧
    covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 0 = 86526777 / 80000 ∧
    covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 0 ∈
      Set.Icc (10815 / 10 : ℝ) (10816 / 10) ∧
    (covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 2 -
      covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 1) /
    (covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 1 -
      covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 0) =
      (co_vibrational_spacing_ratio.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro ω v; unfold covib_w20_dunhamTerm HO_level; ring
  · intro ω_e ω_e_x_e v; unfold covib_w20_dunhamTerm covib_dunhamInterval; push_cast; ring
  · intro ω_e ω_e_x_e; unfold covib_w20_dunhamTerm; push_cast; ring
  · unfold covib_w20_dunhamTerm; norm_num
  · unfold covib_w20_dunhamTerm; rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold covib_w20_dunhamTerm; simp [co_vibrational_spacing_ratio]; norm_num

/-- **Birge–Sponer dissociation energy scale `ω_e² / (4 ω_e x_e)`, `v = 0 → 3` telescoping term difference, and `ΔG(5/2)/ΔG(1/2)` bracket match derived bounds.**
    Proves that `G(3) - G(0) = 3 ω_e - 12 ω_e x_e`, brackets the ¹²C¹⁶O Birge–Sponer linear
    dissociation scale `covib_w20_birgeSponerDissociation_cm1` in `[88575, 88576] cm⁻¹` (`≈ 10.98 eV`),
    places `ΔG(5/2) / ΔG(1/2)` in `[0.9751, 0.9753]`, and confirms anharmonic band consistency
    together with harmonic-band refutation. -/
theorem covib_w20_birge_sponer_dissociation_scale_and_overtone_ratio_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ,
      covib_w20_dunhamTerm ω_e ω_e_x_e 3 - covib_w20_dunhamTerm ω_e ω_e_x_e 0 =
        3 * ω_e - 12 * ω_e_x_e) ∧
    covib_w20_birgeSponerDissociation_cm1 (216981358 / 100000) (1328831 / 100000) ∈
      Set.Icc (88575 : ℝ) 88576 ∧
    covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 2 /
      covib_dunhamInterval (216981358 / 100000) (1328831 / 100000) 0 ∈
      Set.Icc (9751 / 10000 : ℝ) (9753 / 10000) ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) ∧
    ¬ co_vibrational_spacing_ratio.consistentWith (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  refine ⟨?_, ?_, ?_, co_spacing_ratio_within_anharmonic_band, co_spacing_ratio_not_consistent_with_harmonic⟩
  · intro ω_e ω_e_x_e; unfold covib_w20_dunhamTerm; push_cast; ring
  · unfold covib_w20_birgeSponerDissociation_cm1; rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold covib_dunhamInterval; rw [Set.mem_Icc]; constructor <;> norm_num

/-! ## Session 1002: Dunham term second difference (`-2 ω_e x_e`), dimensionless anharmonicity `x_e`, Birge–Sponer cutoff quantum number `v_max`, and `v = 0 → 4` third overtone derived bridges -/

/-- **Dimensionless Morse/Dunham anharmonicity parameter**
    `x_e = ω_e x_e / ω_e`. -/
noncomputable def covib_w24_anharmonicityParameter (ω_e ω_e_x_e : ℝ) : ℝ :=
  ω_e_x_e / ω_e

/-- **Birge–Sponer linear dissociation cutoff vibrational quantum number**
    `v_max = ω_e / (2 ω_e x_e) - 1`, at which the extrapolated vibrational spacing
    `ω_e - 2 ω_e x_e (v_max + 1)` vanishes. -/
noncomputable def covib_w24_birgeSponerCutoffQuantumNumber (ω_e ω_e_x_e : ℝ) : ℝ :=
  ω_e / (2 * ω_e_x_e) - 1

/-- **Dunham term second difference `-2 ω_e x_e`, zero-point anharmonic ratio `1 - x_e / 2`, and ¹²C¹⁶O `x_e` bracket match derived formulas.**
    Proves that the second difference `G(v + 2) - 2 G(v + 1) + G(v)` of `covib_w20_dunhamTerm`
    is identically `-2 ω_e x_e`, the ratio `G(0) / E_HO(0)` equals `1 - x_e / 2` for `ω_e ≠ 0`,
    and for ¹²C¹⁶O `x_e = 1328831 / 216981358 ∈ [0.00612, 0.00613]`. -/
theorem covib_w24_dunham_term_second_difference_and_zpe_fraction_matches_derived :
    (∀ (ω_e ω_e_x_e : ℝ) (v : ℕ),
      covib_w20_dunhamTerm ω_e ω_e_x_e (v + 2) -
        2 * covib_w20_dunhamTerm ω_e ω_e_x_e (v + 1) +
        covib_w20_dunhamTerm ω_e ω_e_x_e v = -2 * ω_e_x_e) ∧
    (∀ ω_e ω_e_x_e : ℝ, ω_e ≠ 0 →
      covib_w20_dunhamTerm ω_e ω_e_x_e 0 / HO_level ω_e 0 =
        1 - covib_w24_anharmonicityParameter ω_e ω_e_x_e / 2) ∧
    covib_w24_anharmonicityParameter (216981358 / 100000) (1328831 / 100000) =
      1328831 / 216981358 ∧
    covib_w24_anharmonicityParameter (216981358 / 100000) (1328831 / 100000) ∈
      Set.Icc (612 / 100000 : ℝ) (613 / 100000) ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, co_spacing_ratio_within_anharmonic_band⟩
  · intro ω_e ω_e_x_e v
    unfold covib_w20_dunhamTerm
    push_cast
    ring
  · intro ω_e ω_e_x_e hne
    unfold covib_w20_dunhamTerm HO_level covib_w24_anharmonicityParameter
    push_cast
    field_simp [hne]
    ring
  · unfold covib_w24_anharmonicityParameter; norm_num
  · unfold covib_w24_anharmonicityParameter; rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Birge–Sponer cutoff quantum number `v_max ≈ 80.64` and `v = 0 → 4` third overtone wavenumber (`8413.48812 cm⁻¹`) match derived formulas.**
    Proves that `ω_e - 2 ω_e x_e (v_max + 1) = 0` for `ω_e_x_e ≠ 0`, `G(4) - G(0) = 4 ω_e - 20 ω_e x_e`,
    evaluates the ¹²C¹⁶O third overtone `G(4) - G(0) = 210337203 / 25000 cm⁻¹`, brackets
    `v_max ∈ [80, 81]`, and confirms refutation of the harmonic band. -/
theorem covib_w24_dissociation_quantum_cutoff_and_third_overtone_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ, ω_e_x_e ≠ 0 →
      ω_e - 2 * ω_e_x_e * (covib_w24_birgeSponerCutoffQuantumNumber ω_e ω_e_x_e + 1) = 0) ∧
    (∀ ω_e ω_e_x_e : ℝ,
      covib_w20_dunhamTerm ω_e ω_e_x_e 4 - covib_w20_dunhamTerm ω_e ω_e_x_e 0 =
        4 * ω_e - 20 * ω_e_x_e) ∧
    covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 4 -
      covib_w20_dunhamTerm (216981358 / 100000) (1328831 / 100000) 0 =
      210337203 / 25000 ∧
    covib_w24_birgeSponerCutoffQuantumNumber (216981358 / 100000) (1328831 / 100000) ∈
      Set.Icc (80 : ℝ) 81 ∧
    ¬ co_vibrational_spacing_ratio.consistentWith (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  refine ⟨?_, ?_, ?_, ?_, co_spacing_ratio_not_consistent_with_harmonic⟩
  · intro ω_e ω_e_x_e hne
    unfold covib_w24_birgeSponerCutoffQuantumNumber
    field_simp [hne]
    ring
  · intro ω_e ω_e_x_e; unfold covib_w20_dunhamTerm; push_cast; ring
  · unfold covib_w20_dunhamTerm; norm_num
  · unfold covib_w24_birgeSponerCutoffQuantumNumber; rw [Set.mem_Icc]; constructor <;> norm_num

/-! ## Session 1006: General `v`-th overtone excitation law (`v ω_e - v(v+1) ω_e x_e`), fourth overtone (`10450.4186 cm⁻¹`), and `v = 2 → 3` vs. `v = 1 → 2` hot-band compression ratio derived bridges -/

/-- **General `v = 0 → v` vibrational excitation wavenumber**
    `ΔG_{0→v} = G(v) - G(0)` (in `cm⁻¹`) above the zero-point level `G(0)`. -/
noncomputable def covib_w28_overtoneEnergy (ω_e ω_e_x_e : ℝ) (v : ℕ) : ℝ :=
  covib_w20_dunhamTerm ω_e ω_e_x_e v - covib_w20_dunhamTerm ω_e ω_e_x_e 0

/-- **Second-to-first hot-band vibrational spacing ratio**
    `ΔG_{5/2} / ΔG_{3/2} = (ω_e - 6 ω_e x_e) / (ω_e - 4 ω_e x_e)`. -/
noncomputable def covib_w28_hotBandRatio (ω_e ω_e_x_e : ℝ) : ℝ :=
  covib_dunhamInterval ω_e ω_e_x_e 2 / covib_dunhamInterval ω_e ω_e_x_e 1

/-- **General `v`-th vibrational excitation law (`v ω_e - v(v+1) ω_e x_e`) and ¹²C¹⁶O fourth overtone (`v = 0 → 5`, `10450.4186 cm⁻¹`) match derived formulas.**
    Proves the closed-form Dunham excitation identity for arbitrary `v : ℕ`, evaluates the ¹²C¹⁶O
    `v = 0 → 5` fourth overtone wavenumber `52252093 / 5000 cm⁻¹ ∈ [10450, 10451] cm⁻¹`, and confirms
    consistency with the anharmonic band. -/
theorem covib_w28_overtone_excitation_formula_and_fourth_overtone_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ, ∀ v : ℕ,
      covib_w28_overtoneEnergy ω_e ω_e_x_e v =
        (v : ℝ) * ω_e - (v : ℝ) * ((v : ℝ) + 1) * ω_e_x_e) ∧
    (∀ ω_e ω_e_x_e : ℝ,
      covib_w28_overtoneEnergy ω_e ω_e_x_e 1 = covib_dunhamInterval ω_e ω_e_x_e 0 ∧
      covib_w28_overtoneEnergy ω_e ω_e_x_e 5 = 5 * ω_e - 30 * ω_e_x_e) ∧
    covib_w28_overtoneEnergy (216981358 / 100000) (1328831 / 100000) 5 =
      52252093 / 5000 ∧
    covib_w28_overtoneEnergy (216981358 / 100000) (1328831 / 100000) 5 ∈
      Set.Icc (10450 : ℝ) 10451 ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, co_spacing_ratio_within_anharmonic_band⟩
  · intro ω_e ω_e_x_e v
    unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm
    push_cast
    ring
  · intro ω_e ω_e_x_e
    unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm covib_dunhamInterval
    push_cast
    exact ⟨by ring, by ring⟩
  · unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm; norm_num
  · unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm
    rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Second-to-first hot-band spacing ratio (`104504186 / 105833017`) and Birge–Sponer dissociation–cutoff identity match derived formulas.**
    Proves `4 D_e = ω_e (2 v_max + 2)`, evaluates the ¹²C¹⁶O `ΔG_{5/2} / ΔG_{3/2}` hot-band ratio
    `104504186 / 105833017 ∈ [0.985, 0.99]`, shows strict progressive anharmonic compression
    `ΔG_{5/2} / ΔG_{3/2} < ΔG_{3/2} / ΔG_{1/2}`, and confirms refutation of the harmonic band. -/
theorem covib_w28_hot_band_spacing_ratio_and_dissociation_cutoff_identity_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ, ω_e_x_e ≠ 0 →
      4 * covib_w20_birgeSponerDissociation_cm1 ω_e ω_e_x_e =
        ω_e * (2 * covib_w24_birgeSponerCutoffQuantumNumber ω_e ω_e_x_e + 2)) ∧
    covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) =
      104504186 / 105833017 ∧
    covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) ∈
      Set.Icc (985 / 1000 : ℝ) (99 / 100) ∧
    covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) <
      (co_vibrational_spacing_ratio.value : ℝ) ∧
    ¬ co_vibrational_spacing_ratio.consistentWith (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  refine ⟨?_, ?_, ?_, ?_, co_spacing_ratio_not_consistent_with_harmonic⟩
  · intro ω_e ω_e_x_e hne
    unfold covib_w20_birgeSponerDissociation_cm1 covib_w24_birgeSponerCutoffQuantumNumber
    field_simp [hne]
    ring
  · unfold covib_w28_hotBandRatio covib_dunhamInterval; norm_num
  · unfold covib_w28_hotBandRatio covib_dunhamInterval
    rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold covib_w28_hotBandRatio covib_dunhamInterval
    simp [co_vibrational_spacing_ratio]; norm_num

/-! ## Session 1010: Fifth-overtone (`v = 0 → 5`) midpoint-interval identity (`ΔG_{5,0} = 5 ΔG_{5/2}`) and `v = 2 → 3` hot-band anharmonic deficit (`2 ω_e x_e / ΔG_{3/2}`) derived bridges -/

/-- **Fifth-overtone (`v = 0 → 5`) midpoint-interval identity (`ΔG_{5,0} = 5 ΔG_{5/2}`) & CO `10450.4186 cm⁻¹` band derived bridge
    (`covib_w32_fifth_overtone_matches_derived`):**
    1. For every `ω_e, ω_e_x_e : ℝ`, the fifth overtone (`v = 5`) satisfies
       `covib_w28_overtoneEnergy ω_e ω_e_x_e 5 - covib_w28_overtoneEnergy ω_e ω_e_x_e 4 = covib_dunhamInterval ω_e ω_e_x_e 4`
       and equals five times the central (`v = 2 → 3`) hot-band spacing:
       `covib_w28_overtoneEnergy ω_e ω_e_x_e 5 = 5 * covib_dunhamInterval ω_e ω_e_x_e 2`;
    2. At the Irikura (2007) `¹²C¹⁶O` constants,
       `covib_w28_overtoneEnergy (216981358 / 100000) (1328831 / 100000) 5 = 104504186 / 10000 ∈ Set.Icc (10450 : ℝ) 10451`;
    3. `co_vibrational_spacing_ratio` is consistent with the anharmonic band `[0.985, 0.99]`. -/
theorem covib_w32_fifth_overtone_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ,
      covib_w28_overtoneEnergy ω_e ω_e_x_e 5 -
        covib_w28_overtoneEnergy ω_e ω_e_x_e 4 =
        covib_dunhamInterval ω_e ω_e_x_e 4 ∧
      covib_w28_overtoneEnergy ω_e ω_e_x_e 5 =
        5 * covib_dunhamInterval ω_e ω_e_x_e 2) ∧
    covib_w28_overtoneEnergy (216981358 / 100000) (1328831 / 100000) 5 =
      104504186 / 10000 ∧
    covib_w28_overtoneEnergy (216981358 / 100000) (1328831 / 100000) 5 ∈
      Set.Icc (10450 : ℝ) 10451 ∧
    co_vibrational_spacing_ratio.consistentWith (Set.Icc (985 / 1000 : ℝ) (99 / 100)) := by
  refine ⟨?_, ?_, ?_, co_spacing_ratio_within_anharmonic_band⟩
  · intro ω_e ω_e_x_e
    unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm covib_dunhamInterval
    push_cast
    exact ⟨by ring, by ring⟩
  · unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm; norm_num
  · unfold covib_w28_overtoneEnergy covib_w20_dunhamTerm
    rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Excited-state (`v = 2 → 3` vs. `v = 1 → 2`) hot-band anharmonic deficit (`2 ω_e x_e / ΔG_{3/2}`) derived bridge
    (`covib_w32_hot_band_shift_matches_derived`):**
    1. For every `ω_e, ω_e_x_e : ℝ` with `covib_dunhamInterval ω_e ω_e_x_e 1 ≠ 0`,
       `1 - covib_w28_hotBandRatio ω_e ω_e_x_e = (2 * ω_e_x_e) / covib_dunhamInterval ω_e ω_e_x_e 1`;
    2. At the Irikura (2007) `¹²C¹⁶O` constants,
       `1 - covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) = 1328831 / 105833017 ∈ Set.Icc (125 / 10000 : ℝ) (126 / 10000)`;
    3. `co_vibrational_spacing_ratio` refutes the harmonic `[0.999, 1.001]` band. -/
theorem covib_w32_hot_band_shift_matches_derived :
    (∀ ω_e ω_e_x_e : ℝ, covib_dunhamInterval ω_e ω_e_x_e 1 ≠ 0 →
      1 - covib_w28_hotBandRatio ω_e ω_e_x_e =
        (2 * ω_e_x_e) / covib_dunhamInterval ω_e ω_e_x_e 1) ∧
    1 - covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) =
      1328831 / 105833017 ∧
    1 - covib_w28_hotBandRatio (216981358 / 100000) (1328831 / 100000) ∈
      Set.Icc (125 / 10000 : ℝ) (126 / 10000) ∧
    ¬ co_vibrational_spacing_ratio.consistentWith (Set.Icc (999 / 1000 : ℝ) (1001 / 1000)) := by
  refine ⟨?_, ?_, ?_, co_spacing_ratio_not_consistent_with_harmonic⟩
  · intro ω_e ω_e_x_e hne
    unfold covib_w28_hotBandRatio
    rw [one_sub_div hne]
    unfold covib_dunhamInterval
    push_cast
    congr 1
    ring
  · unfold covib_w28_hotBandRatio covib_dunhamInterval; norm_num
  · unfold covib_w28_hotBandRatio covib_dunhamInterval
    rw [Set.mem_Icc]; constructor <;> norm_num

#check covib_dunhamInterval
#check covib_w20_dunhamTerm
#check covib_w20_birgeSponerDissociation_cm1
#check covib_w24_anharmonicityParameter
#check covib_w24_birgeSponerCutoffQuantumNumber
#check covib_w28_overtoneEnergy
#check covib_w28_hotBandRatio
#check covib_dunham_ratio_matches_derived
#check covib_anharmonic_deficit_matches_derived
#check covib_second_difference_and_intervals_matches_derived
#check covib_harmonic_ladder_and_miss_margin_matches_derived
#check covib_overtone_sum_and_redshift_matches_derived
#check covib_birge_sponer_inversion_matches_derived
#check covib_w15_second_overtone_and_three_point_linearity_matches_derived
#check covib_w15_anharmonic_band_margins_and_multi_step_ladder_matches_derived
#check covib_w20_dunham_term_energy_and_zpe_matches_derived
#check covib_w20_birge_sponer_dissociation_scale_and_overtone_ratio_matches_derived
#check covib_w24_dunham_term_second_difference_and_zpe_fraction_matches_derived
#check covib_w24_dissociation_quantum_cutoff_and_third_overtone_matches_derived
#check covib_w28_overtone_excitation_formula_and_fourth_overtone_matches_derived
#check covib_w28_hot_band_spacing_ratio_and_dissociation_cutoff_identity_matches_derived
#check covib_w32_fifth_overtone_matches_derived
#check covib_w32_hot_band_shift_matches_derived

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError
      "assert_pure_kernel failed: '{name}' depends on non-standard axiom(s) \
       {extra} (only propext, Classical.choice, Quot.sound are allowed)."

assert_pure_kernel co_harmonic_prediction_matches_derived
assert_pure_kernel covib_dunham_ratio_matches_derived
assert_pure_kernel covib_anharmonic_deficit_matches_derived
assert_pure_kernel covib_second_difference_and_intervals_matches_derived
assert_pure_kernel covib_harmonic_ladder_and_miss_margin_matches_derived
assert_pure_kernel covib_overtone_sum_and_redshift_matches_derived
assert_pure_kernel covib_birge_sponer_inversion_matches_derived
assert_pure_kernel covib_w15_second_overtone_and_three_point_linearity_matches_derived
assert_pure_kernel covib_w15_anharmonic_band_margins_and_multi_step_ladder_matches_derived
assert_pure_kernel covib_w20_dunham_term_energy_and_zpe_matches_derived
assert_pure_kernel covib_w20_birge_sponer_dissociation_scale_and_overtone_ratio_matches_derived
assert_pure_kernel covib_w24_dunham_term_second_difference_and_zpe_fraction_matches_derived
assert_pure_kernel covib_w24_dissociation_quantum_cutoff_and_third_overtone_matches_derived
assert_pure_kernel covib_w28_overtone_excitation_formula_and_fourth_overtone_matches_derived
assert_pure_kernel covib_w28_hot_band_spacing_ratio_and_dissociation_cutoff_identity_matches_derived
assert_pure_kernel covib_w32_fifth_overtone_matches_derived
assert_pure_kernel covib_w32_hot_band_shift_matches_derived

end PhysProof


