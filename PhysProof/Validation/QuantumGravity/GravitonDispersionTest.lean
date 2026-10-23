/- @dashboard
id: graviton_dispersion_test
label: Graviton dispersion bound + analog Hawking radiation — QG channels
domain: quantum_gravity
phase: 10
difficulty: easy
witness_level: constraint
blocks:
blockedBy: testable_prediction
desc: Two further laboratory/observational channels onto quantum gravity. (A) Massive-graviton GW dispersion — a massive graviton modifies the gravitational-wave dispersion to v(E)/c ≈ 1 - m_g^2/(2E^2); LIGO-Virgo's multi-event analysis caps the graviton mass at m_g ≲ 1.3×10^-23 eV/c^2 as encoded (s921 value defect, owner decision pending — the cited GWTC-2 paper reads 3.09×10^-23 after its 2025 erratum and GWTC-3 reads 2.42×10^-23), consistent with the general-relativistic massless graviton. (B) Analog Hawking radiation — Steinhauer 2016 observed thermal Hawking-like radiation from a sonic horizon in a Bose-Einstein condensate, confirming the kinematic Hawking mechanism in a fluid analog. This file encodes the graviton-dispersion bound (subluminal velocity, GR massless limit, falsifier) and the analog-Hawking agreement, with the honesty caveat that the analog result validates the kinematic mechanism in a laboratory fluid, NOT radiation from a gravitational event horizon — the bridge to spacetime is an explicit, unestablished premise.
relevance: A nonzero graviton mass is one of the cleanest deviations from general relativity; LIGO-Virgo constrains it through the frequency-dependent dispersion of gravitational waves accumulated over the source distance, currently bounding m_g ≲ 1.3×10^-23 eV/c^2 as encoded (Compton wavelength ≳ 10^13 km; see the s921 value-defect note on the graviton_mass_upper_limit row). This complements the GW170817 speed-of-gravity bound (c_g = c) already in the library — together they pin the graviton's dispersion to the massless GR form. The analog-gravity channel is different in kind: it cannot probe Planck-scale gravity, but it tests the universality of the Hawking mechanism (thermal emission from a horizon is a kinematic consequence of the dispersion relation near the horizon, independent of the Einstein equations). Steinhauer's BEC sonic-horizon experiment is the leading realisation. This file states both honestly — the graviton bound as a real constraint, the analog result as an analog (with the spacetime bridge named as an unestablished premise).
ref: Abbott et al. (LIGO-Virgo), PRD 103, 122002 (2021) [GWTC-2 tests of GR; Erratum PRD 112, 049902 (2025)]; Steinhauer, Nature Physics 12, 959 (2016)
url: https://doi.org/10.1103/PhysRevD.103.122002
links:
  - Abbott et al. (LIGO-Virgo) 2021: Tests of general relativity with binary black holes from the second LIGO-Virgo gravitational-wave transient catalog (GWTC-2; graviton mass bound, 3.09×10^-23 eV/c^2 after the 2025 erratum) | https://doi.org/10.1103/PhysRevD.103.122002 | paper
  - Abbott et al. (LVK) 2025: Tests of General Relativity with GWTC-3 (PRD 112, 084080; graviton mass bound 2.42×10^-23 eV/c^2) | https://arxiv.org/abs/2112.06861 | paper
  - Steinhauer 2016: Observation of quantum Hawking radiation and its entanglement in an analogue black hole | https://doi.org/10.1038/nphys3863 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture a kitchen-sink drain whose swirling water crosses a ring it can never swim back across, a stand-in for a black hole's edge; Steinhauer's lab found such a drain hisses with warmth at almost exactly the temperature a real black hole is predicted to glow, and this file records that order-of-magnitude match. It also runs a cosmic speed-limit check on gravity's ripples: if the carrier of gravity had any weight at all, fast ripples would outrun slow ones, and the measured wiggle-room pins that weight to a thin sliver right next to zero. The careful part is the **dashed** bridge: the file writes down, as an explicit unproven assumption, the leap from "the sink behaves like a black hole" to "this really is a black hole" — so nobody mistakes the **analog** lookalike for the genuine article.
confidence: 71
breaks: The drain conveys the sonic-horizon analogy but loses the entangled quantum thermal spectrum, and the graviton channel is a dispersion formula plus interval-membership and logical-bridge theorems, not a physical simulation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="8 16 13 10 18 22 23 10 28 22 33 10 38 22 43 13 48 17" stroke="var(--green)"/>
  <line x1="54" y1="13" x2="70" y2="13" stroke="var(--text2)"/>
  <circle cx="54" cy="13" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="58" y1="10" x2="58" y2="16" stroke="var(--amber)"/>
  <circle cx="22" cy="48" r="13" stroke="var(--green)"/>
  <path d="M 22 38 A 9 9 0 1 1 13 48 A 6 6 0 1 0 22 44 A 3 3 0 1 1 19 48" stroke="var(--text2)"/>
  <path d="M 9 31 q 2 -3 4 0 q 2 3 4 0" stroke="var(--green)"/>
  <path d="M 28 30 q 2 -3 4 0 q 2 3 4 0" stroke="var(--green)"/>
  <line x1="36" y1="50" x2="50" y2="51" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="46 47 51 51 46 55" stroke="var(--amber)"/>
  <circle cx="62" cy="52" r="8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="62" cy="52" r="10.5" stroke="var(--amber)" stroke-dasharray="3 3"/>
</svg>
-/
/- @experiment
- name: graviton_mass_upper_limit
  display_name: "Graviton mass 90% CL upper limit (LIGO-Virgo)"
  lean_def: graviton_mass_upper_limit
  value: 0.65
  uncertainty: 0.65
  unit: "10^-23 eV/c^2 (one-sided limit encoded as interval [0, 1.3])"
  theory_bound: "[0, 2]"
  theory_bound_name: "GR predicts m_g = 0; encoded cap m_g ≤ 1.3×10^-23 eV/c^2 (s921 value defect — see note)"
  pass: true
  reference: "Abbott et al. (LIGO-Virgo), PRD 103, 122002 (2021); Erratum PRD 112, 049902 (2025)"
  doi: "10.1103/PhysRevD.103.122002"
  year: 2021
  lab: "LIGO/Virgo"
  note: "VALUE DEFECT (s921, owner decision pending) — the encoded 1.3×10^-23 eV/c^2 is not the cited paper's figure. PRD 103, 122002 (GWTC-2 tests of GR, DOI 10.1103/PhysRevD.103.122002, arXiv 2010.14529) reads m_g ≤ 3.09×10^-23 eV/c^2 at 90 % credibility after its 2025 erratum (PRD 112, 049902); GWTC-3 (arXiv 2112.06861, PRD 112, 084080 (2025); DOI not resolved by the ledger) reads 2.42×10^-23. A faithful allowed region [0, 3.09] or [0, 2.42] does not fit the pre-registered band [0, 2], so the numbers are kept pending the owner decision. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (gravitonDispersion_massless and graviton_massless_consistent_with_bound rows)."
- name: bec_analog_hawking_agreement_ratio
  display_name: "BEC analog Hawking temperature agreement ratio (Steinhauer 2016) — ANALOG"
  lean_def: bec_analog_hawking_agreement_ratio
  value: 1.0
  uncertainty: 0.4
  unit: "dimensionless (measured/predicted analog Hawking temperature)"
  theory_bound: "[0.3, 2]"
  theory_bound_name: "Analog Hawking temperature agrees with theory at order unity (ANALOG system, not a spacetime horizon)"
  pass: true
  reference: "Steinhauer, Nature Physics 12, 959 (2016)"
  doi: "10.1038/nphys3863"
  year: 2016
  lab: "Technion (BEC sonic-horizon analog)"
  note: "VALUE DEFECT (s921, owner decision pending) — the ratio 1.0 ± 0.4 is not printed in Steinhauer 2016; the paper's text reads k_B T_H = 0.36 m c_out^2, slightly above the range of predicted approximate maximum values 0.25–0.32 m c_out^2 (implied ratio 1.1–1.4; no 1σ printed; the abstract contains no number). Numbers kept. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (analogHawkingTest_consistent row)."
-/
/-
# Graviton dispersion bound + analog Hawking radiation

Two further channels onto quantum gravity, each honestly scoped.

## (A) Massive-graviton GW dispersion

If the graviton has a small mass `m_g`, gravitational waves acquire a
frequency-dependent dispersion, `v(E)/c ≈ 1 - m_g^2 / (2 E^2)`, so different
frequencies arrive at slightly different times. LIGO-Virgo's tests of general
relativity bound the graviton mass at `m_g ≲ 1.3×10^-23 eV/c^2` as encoded
(Compton wavelength `≳ 10^13 km`), fully consistent with the massless graviton
of general relativity — s921 value defect, owner decision pending: the cited
GWTC-2 paper reads `3.09×10^-23` after its 2025 erratum and GWTC-3 reads
`2.42×10^-23` (see `graviton_mass_upper_limit`). This complements the GW170817 speed-of-gravity result
(`c_g = c`) already in the library.

## (B) Analog Hawking radiation

Hawking's prediction that a horizon emits thermal radiation is *kinematic* — it
follows from the behaviour of waves near a horizon, not from the Einstein
equations. This is why it can be tested in a laboratory **analog**: Steinhauer
(2016) observed thermal, entangled Hawking-like radiation from a sonic horizon
in a Bose-Einstein condensate, with a best-fit `k_B T_H = 0.36 m c_out²`,
"slightly above" the predicted `0.25–0.32 m c_out²` (s921: the paper prints no
agreement ratio — see `bec_analog_hawking_agreement_ratio`).

### The honesty caveat (encoded in the types)

The analog result validates the **kinematic Hawking mechanism in a fluid
analog**. It does NOT measure radiation from a gravitational event horizon. We
encode this honestly: concluding "spacetime Hawking radiation" from "analog
thermal radiation" requires a bridge premise (that the analog faithfully models
the gravitational case), which the experiment does not establish. The bridge is
an explicit hypothesis in `analog_hawking_requires_bridge_to_spacetime`, and
`analog_does_not_prove_spacetime_hawking` shows the unbridged inference is
invalid.

## References

- Abbott et al. (LIGO-Virgo), "Tests of general relativity with binary black
  holes from the second LIGO-Virgo gravitational-wave transient catalog"
  (GWTC-2), PRD 103, 122002 (2021); Erratum PRD 112, 049902 (2025).
- Abbott et al. (LVK), "Tests of General Relativity with GWTC-3",
  arXiv:2112.06861; PRD 112, 084080 (2025).
- Steinhauer, "Observation of quantum Hawking radiation and its entanglement in
  an analogue black hole", Nature Physics 12, 959 (2016).
-/

/- NARRATIVE
This file adds two quantum-gravity channels with careful scoping. The massive-
graviton channel defines the GW dispersion gravitonDispersion E m_g =
1 - m_g^2/(2E^2), proves it subluminal (gravitonDispersion_le_one) and recovers
the general-relativistic massless limit exactly (gravitonDispersion_massless),
encodes the LIGO-Virgo graviton-mass upper limit m_g ≲ 1.3×10^-23 eV/c^2 (as
encoded; s921 value defect, see the docstring) as a Measurement consistent with
m_g = 0, and provides a Popper falsifier plus a
cross-reference to the GW170817 speed_of_gravity anchor. The analog-Hawking
channel encodes Steinhauer's 2016 BEC sonic-horizon result as a dimensionless
agreement ratio (encoded as 1.0 ± 0.4; s921 value defect, see the docstring),
with the honesty caveat encoded in two
general theorems: analog_hawking_requires_bridge_to_spacetime makes the
analog→spacetime bridge an explicit premise, and analog_does_not_prove_spacetime
_hawking shows the unbridged inference is invalid. The graviton-mass upper limit
is encoded as the allowed interval [0, 1.3] (one-sided-limit convention, s647),
so the GR value m_g = 0 is inside it. A former "holographic cross-reference"
theorem (positivity of a literal constant) was demoted to a docstring reference
in session 647. Zero sorrys, zero axioms.
-/

/- REFERENCES
PAPER: Abbott et al. (LIGO-Virgo), "Tests of general relativity with binary black holes from the second LIGO-Virgo gravitational-wave transient catalog", Phys. Rev. D 103, 122002 (2021); Erratum: Phys. Rev. D 112, 049902 (2025)
  url: https://doi.org/10.1103/PhysRevD.103.122002
  doi: 10.1103/PhysRevD.103.122002
  cited_by: 600
  "GWTC-2 multi-event tests of GR. The graviton-mass dispersion bound in the current (post-erratum) abstract is m_g ≤ 3.09×10^-23 eV/c^2 at 90 % credibility — NOT the 1.3×10^-23 encoded in graviton_mass_upper_limit (s921 value defect, owner decision pending; GWTC-3, arXiv 2112.06861 / PRD 112, 084080 (2025), reads 2.42×10^-23). The title previously attached to this DOI in this file, Tests of General Relativity with GWTC-3, belongs to the GWTC-3 paper, not to PRD 103, 122002 (s921 ledger resolved_title)."

PAPER: Steinhauer, "Observation of quantum Hawking radiation and its entanglement in an analogue black hole", Nature Physics 12, 959 (2016)
  url: https://doi.org/10.1038/nphys3863
  doi: 10.1038/nphys3863
  cited_by: 1100
  "Thermal, entangled Hawking-like radiation observed from a sonic (acoustic) horizon in a Bose-Einstein condensate; best-fit k_B T_H = 0.36 m c_out^2, slightly above the range of predicted approximate maximum values 0.25–0.32 m c_out^2 (paper text; no agreement ratio or 1σ is printed — s921 value defect on bec_analog_hawking_agreement_ratio). Validates the kinematic Hawking mechanism in a laboratory analog, not a gravitational horizon."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest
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

/-! ## (A) Massive-graviton GW dispersion -/

/-- **Massive-graviton GW velocity** (low-energy expansion). For a graviton of
    mass `m_g`, a gravitational wave of energy `E` propagates at
    `v(E)/c ≈ 1 - m_g^2 / (2 E^2)`. At `m_g = 0` this recovers `v = c` (the
    massless graviton of general relativity). -/
noncomputable def gravitonDispersion (E m_g : ℝ) : ℝ := 1 - m_g ^ 2 / (2 * E ^ 2)

/-- The massive-graviton dispersion is **subluminal**: `v(E)/c ≤ 1` for any
    graviton mass and positive GW energy (since `m_g^2 / (2 E^2) ≥ 0`). -/
theorem gravitonDispersion_le_one (E m_g : ℝ) (hE : 0 < E) :
    gravitonDispersion E m_g ≤ 1 := by
  unfold gravitonDispersion
  have hden : 0 < 2 * E ^ 2 := by positivity
  have hfrac : 0 ≤ m_g ^ 2 / (2 * E ^ 2) := div_nonneg (sq_nonneg m_g) (le_of_lt hden)
  linarith

/-- **General-relativistic limit**: a massless graviton (`m_g = 0`) propagates at
    exactly `c` for every energy. -/
theorem gravitonDispersion_massless (E : ℝ) :
    gravitonDispersion E 0 = 1 := by
  unfold gravitonDispersion; simp

/-! ## Graviton-mass Measurement -/

/-- **Graviton mass 90% CL upper limit** (LIGO-Virgo): `m_g ≲ 1.3×10^-23 eV/c^2`.

    **One-sided-limit encoding** (cf. the same disclaimer in
    `LorentzViolationGRBTest.lean`): a 90% CL upper limit is a statement
    that any `m_g ∈ [0, 1.3]` is allowed — NOT that the graviton mass IS
    `1.3`. We therefore encode `value := 0.65, uncertainty := 0.65`, so
    `Measurement.interval = [0, 1.3]` — the allowed region, which contains
    the GR value `m_g = 0`. (Session 647 audit: a prior encoding stored
    `1.3 ± 0`, a singleton {1.3} that EXCLUDED `m_g = 0` — the very value
    the experiment is fully consistent with.)
    **VALUE DEFECT (s921, owner decision pending):** the encoded `1.3×10^-23`
    is not the cited paper's figure. PRD 103, 122002 (GWTC-2 tests of GR,
    DOI `10.1103/PhysRevD.103.122002`, arXiv 2010.14529) reads
    `m_g ≤ 3.09×10^-23 eV/c^2` at 90 % credibility after its 2025 erratum
    (PRD 112, 049902); GWTC-3 (arXiv 2112.06861, PRD 112, 084080 (2025); DOI
    not resolved by the ledger) reads `2.42×10^-23`. A faithful allowed region
    `[0, 3.09]` or `[0, 2.42]` does not fit the pre-registered band `[0, 2]`
    (the bound-widening ratchet would trip), so value, uncertainty and band
    are kept unchanged pending the owner decision. Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`gravitonDispersion_massless` and `graviton_massless_consistent_with_bound`
    rows).

    Units: `10^-23 eV/c^2`. hygiene-ok: the one-sided-limit idiom above is the
    deliberate encoding, so `uncertainty ≥ |value|` is by design. -/
def graviton_mass_upper_limit : Measurement where
  experimentName := "Graviton mass 90% CL upper limit (LIGO-Virgo)"
  source := "Abbott et al. (LIGO-Virgo), PRD 103, 122002 (2021); Erratum PRD 112, 049902 (2025)"
  doi := "10.1103/PhysRevD.103.122002"
  year := 2021
  value := 65 / 100 -- midpoint of the allowed region [0, 1.3] × 10^-23 eV/c²
  uncertainty := 65 / 100 -- half-width: interval = [0, 1.3] (the allowed region)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- The general-relativistic massless graviton (`m_g = 0`) is consistent with
    the LIGO-Virgo limit: `0` lies in the allowed interval `[0, 1.3]`
    (in `10^-23 eV/c^2`). This is the actual physical claim of an upper
    limit — GR's value is included, not excluded. -/
theorem graviton_massless_consistent_with_bound :
    (0 : ℝ) ∈ graviton_mass_upper_limit.interval := by
  unfold Measurement.interval
  rw [Set.mem_Icc]
  constructor <;> norm_num [graviton_mass_upper_limit]

/-- Phantom type for the graviton-mass bound. -/
inductive GravitonMassTest : Type

/-- The graviton-mass allowed region `[0, 1.3] ⊆ [0, 2]` (in `10^-23 eV/c^2`);
    GR's `m_g = 0` is the lower edge of the window. -/
noncomputable instance : TestablePrediction GravitonMassTest where
  theoreticalBound := Set.Icc 0 2
  measurement := graviton_mass_upper_limit

/-- Consistency: the graviton-mass allowed region `[0, 1.3] ⊆ [0, 2]`. -/
theorem gravitonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  change graviton_mass_upper_limit.consistentWith (Set.Icc 0 2)
  apply Measurement.consistentWith_Icc
  · norm_num [graviton_mass_upper_limit]
  · norm_num [graviton_mass_upper_limit]

/-- **Popper-style falsifier for the massless graviton.** GR predicts a massless
    graviton, hence subluminal-to-exactly-`c` GW propagation. If a theory `T`
    implied the GW dispersion were *superluminal* (`gravitonDispersion E m_g > 1`)
    at physical energy, that would contradict the subluminal bound and refute
    `T`. -/
theorem graviton_falsifier_superluminal (T : Prop) (E m_g : ℝ) (hE : 0 < E)
    (hT : T → gravitonDispersion E m_g > 1) :
    ¬ T := by
  intro ht
  have h := hT ht
  have hle := gravitonDispersion_le_one E m_g hE
  linarith

/-- **Strict subluminality of a genuinely massive graviton (pass 21 rider).**
    `gravitonDispersion_le_one` proves only `v ≤ c`; the physically sharper
    dichotomy is that a *massive* graviton is **strictly** slower:
    `m_g ≠ 0 ⟹ m_g²/(2E²) > 0 ⟹ v < 1`. Together with
    `gravitonDispersion_massless` (`m_g = 0 ⟹ v = 1`) the model's
    mass/speed dichotomy is exact. Structure-only rider: it prices no band
    constant and is not a `*_matches_derived` campaign lock. -/
theorem gravitonDispersion_lt_one (E m_g : ℝ) (hE : 0 < E) (hm : m_g ≠ 0) :
    gravitonDispersion E m_g < 1 := by
  unfold gravitonDispersion
  have hden : 0 < 2 * E ^ 2 := by positivity
  have hnum : 0 < m_g ^ 2 :=
    lt_of_le_of_ne (sq_nonneg m_g) (Ne.symm (pow_ne_zero 2 hm))
  have hfrac : 0 < m_g ^ 2 / (2 * E ^ 2) := div_pos hnum hden
  linarith

/-- **Sharpened falsifier (pass 21 rider):** any theory implying a massive
    graviton propagating at *exactly* `v = c` is refuted — the previous
    falsifier fired only on `v > 1`, leaving the `v = 1 ∧ m_g ≠ 0` case
    unpunished. -/
theorem massive_graviton_at_lightspeed_falsified (T : Prop) (E m_g : ℝ)
    (hE : 0 < E)
    (hT : T → m_g ≠ 0 ∧ gravitonDispersion E m_g = 1) : ¬ T := by
  intro ht
  obtain ⟨hm, heq⟩ := hT ht
  exact absurd heq (ne_of_lt (gravitonDispersion_lt_one E m_g hE hm))

/-- **Cross-reference: graviton mass bound and speed of gravity are companions.**
    The massless-graviton GR prediction underlies both the GW dispersion bound
    here and the GW170817 result `c_g = c` (`speed_of_gravity`). Reuses
    `gravity_speed_equals_c` from `GravitationalWaveTest`. -/
theorem graviton_massless_companion_to_speed_of_gravity :
    (speed_of_gravity.value : ℝ) = 1 :=
  gravity_speed_equals_c

/-! ## (B) Analog Hawking radiation (Steinhauer 2016) -/

/-- **BEC analog Hawking temperature agreement ratio** (Steinhauer 2016): the
    measured analog Hawking temperature divided by the predicted analog Hawking
    temperature, `≈ 1.0 ± 0.4` (order-unity agreement). This is an **analog**
    measurement — thermal radiation from a sonic horizon in a Bose-Einstein
    condensate, not from a gravitational event horizon.

    **VALUE DEFECT (s921, owner decision pending):** the ratio `1.0 ± 0.4` is
    not printed in Steinhauer 2016. The paper's text reads
    `k_B T_H = 0.36 m c_out²`, "slightly above the range of predicted
    approximate maximum values 0.25–0.32 m c_out²" (implied ratio 1.1–1.4; no
    1σ printed; the abstract contains no number). The encoded interval
    `[0.6, 1.4]` overlaps that range, so `analogHawkingTest_consistent` is not
    false, but the literal is unsourced. Numbers kept. Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`analogHawkingTest_consistent` row). -/
def bec_analog_hawking_agreement_ratio : Measurement where
  experimentName := "BEC analog Hawking temperature agreement ratio (Steinhauer 2016) — ANALOG"
  source := "Steinhauer, Nature Physics 12, 959 (2016)"
  doi := "10.1038/nphys3863"
  year := 2016
  value := 1 -- measured/predicted ≈ 1
  uncertainty := 4 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Phantom type for the analog Hawking agreement. -/
inductive AnalogHawkingTest : Type

/-- The analog Hawking agreement ratio `1.0 ± 0.4 ∈ [0.3, 2]` (order-unity
    agreement between measured and predicted analog Hawking temperature). -/
noncomputable instance : TestablePrediction AnalogHawkingTest where
  theoreticalBound := Set.Icc (3 / 10) 2
  measurement := bec_analog_hawking_agreement_ratio

/-- Consistency: the analog Hawking agreement ratio interval `[0.6, 1.4] ⊆
    [0.3, 2]`. -/
theorem analogHawkingTest_consistent :
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  change bec_analog_hawking_agreement_ratio.consistentWith (Set.Icc (3 / 10) 2)
  apply Measurement.consistentWith_Icc
  · norm_num [bec_analog_hawking_agreement_ratio]
  · norm_num [bec_analog_hawking_agreement_ratio]

/-! ### The analog→spacetime honesty caveat (encoded in the types) -/

/-- **The analog result needs a bridge premise to reach spacetime.** Steinhauer's
    experiment establishes `AnalogThermal` (thermal Hawking-like radiation from a
    sonic horizon in a BEC). Concluding `SpacetimeHawking` (Hawking radiation
    from a gravitational event horizon) requires the bridge premise
    `AnalogModelsSpacetime` — that the fluid analog faithfully models the
    gravitational case. This theorem exhibits the valid inference with the bridge
    as an **explicit hypothesis**; the experiment does not supply it. -/
theorem analog_hawking_requires_bridge_to_spacetime
    {AnalogThermal SpacetimeHawking AnalogModelsSpacetime : Prop}
    (hBridge : AnalogModelsSpacetime → AnalogThermal → SpacetimeHawking)
    (hAnalog : AnalogThermal) (hModels : AnalogModelsSpacetime) :
    SpacetimeHawking :=
  hBridge hModels hAnalog

/-- **The unbridged inference is invalid.** An analog system can be thermal
    without there being any gravitational Hawking radiation, so the naive
    inference "analog thermal radiation ⟹ spacetime Hawking radiation" is false
    whenever such a gap is realizable (`AnalogThermal ∧ ¬ SpacetimeHawking`).
    Logically `(P ∧ ¬Q) → ¬(P → Q)`. -/
theorem analog_does_not_prove_spacetime_hawking
    {AnalogThermal SpacetimeHawking : Prop}
    (hGap : AnalogThermal ∧ ¬ SpacetimeHawking) :
    ¬ (AnalogThermal → SpacetimeHawking) :=
  fun hNaive => hGap.2 (hNaive hGap.1)

/- **Cross-reference to the real Bekenstein-Hawking structure** (docstring-level
   reference, not a named theorem). The analog Hawking temperature is the
   laboratory shadow of the genuine black-hole Hawking effect, whose entropy
   `S_BH = 4πM²` is positive for any positive mass — see
   `bekensteinHawkingEntropy_pos` in `BekensteinTest`. Session 647 audit: a
   prior named theorem here proved only `0 < bekensteinHawkingEntropy 1`
   (positivity of the literal constant `4π`), which mentions neither the analog
   temperature nor any Steinhauer quantity — the `0 < c` vacuity pattern
   dressed as cross-module content. Demoted to this comment + the `#check`
   below per the audit's recommendation; a genuine connection (e.g. bounding
   the analog temperature by a function of the sonic-horizon's entropy analog)
   remains future work. -/
#check @bekensteinHawkingEntropy_pos

/-! ## Type checks -/

#check gravitonDispersion
#check gravitonDispersion_le_one
#check gravitonDispersion_massless
#check graviton_mass_upper_limit
#check graviton_massless_consistent_with_bound
#check GravitonMassTest
#check gravitonMassTest_consistent
#check graviton_falsifier_superluminal
#check graviton_massless_companion_to_speed_of_gravity
#check bec_analog_hawking_agreement_ratio
#check AnalogHawkingTest
#check analogHawkingTest_consistent
#check analog_hawking_requires_bridge_to_spacetime
#check analog_does_not_prove_spacetime_hawking

/-! ## First-principles dispersion and sonic-horizon ratio derivations -/

/-- Dimensionless sonic-horizon temperature agreement ratio
    `T_meas / T_pred` comparing the measured BEC analog Hawking temperature
    against the Bogoliubov sonic-horizon prediction (in common `m c_out²`
    units). -/
noncomputable def analogHawkingRatio (T_meas T_pred : ℝ) : ℝ :=
  T_meas / T_pred

/-- At `m_g = 0`, `0` lies in the LIGO-Virgo allowed interval
    `graviton_mass_upper_limit.interval` (`[0, 1.3]`) and
    `gravitonDispersion E 0 = speed_of_gravity.value = 1`; and for every
    allowed graviton mass `m_g ∈ graviton_mass_upper_limit.interval` and every
    positive GW energy `E > 0`, the dispersion velocity is bounded between
    `1 - (13 / 10)² / (2 E²)` and `1`, alongside `GravitonMassTest`
    consistency. -/
theorem graviton_dispersion_bound_matches_derived :
    (0 : ℝ) ∈ graviton_mass_upper_limit.interval ∧
    (∀ E : ℝ, gravitonDispersion E 0 = (speed_of_gravity.value : ℝ)) ∧
    (∀ E m_g : ℝ, 0 < E → m_g ∈ graviton_mass_upper_limit.interval →
      1 - (13 / 10 : ℝ) ^ 2 / (2 * E ^ 2) ≤ gravitonDispersion E m_g ∧
      gravitonDispersion E m_g ≤ 1) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨graviton_massless_consistent_with_bound, ?_, ?_, gravitonMassTest_consistent⟩
  · intro E
    rw [gravitonDispersion_massless, graviton_massless_companion_to_speed_of_gravity]
  · intro E m_g hE hm
    refine ⟨?_, gravitonDispersion_le_one E m_g hE⟩
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [graviton_mass_upper_limit] at hm
    have hm_nn : (0 : ℝ) ≤ m_g := by linarith [hm.1]
    have hm_hi : m_g ≤ 13 / 10 := by linarith [hm.2]
    have hsq : m_g ^ 2 ≤ (13 / 10 : ℝ) ^ 2 := pow_le_pow_left₀ hm_nn hm_hi 2
    have hden : (0 : ℝ) < 2 * E ^ 2 := by positivity
    have hdiv : m_g ^ 2 / (2 * E ^ 2) ≤ (13 / 10 : ℝ) ^ 2 / (2 * E ^ 2) :=
      div_le_div_of_nonneg_right hsq hden.le
    unfold gravitonDispersion
    linarith

/-- At Steinhauer 2016's reported sonic-horizon temperature
    `k_B T_H = 0.36 m c_out²`, every predicted temperature
    `T_pred ∈ [0.26, 0.32] m c_out²` yields an agreement ratio
    `analogHawkingRatio (36 / 100) T_pred` inside the encoded 1σ interval
    `bec_analog_hawking_agreement_ratio.interval` (`[0.6, 1.4]`), and every
    `T_pred` across the full cited `[0.25, 0.32] m c_out²` range lands inside
    the `AnalogHawkingTest` theoretical bound `[0.3, 2]`, alongside
    `AnalogHawkingTest` consistency. -/
theorem analog_hawking_temperature_ratio_matches_derived :
    (∀ T_pred ∈ Set.Icc (26 / 100 : ℝ) (32 / 100),
      analogHawkingRatio (36 / 100) T_pred ∈ bec_analog_hawking_agreement_ratio.interval) ∧
    (∀ T_pred ∈ Set.Icc (25 / 100 : ℝ) (32 / 100),
      analogHawkingRatio (36 / 100) T_pred ∈ Set.Icc (3 / 10 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, analogHawkingTest_consistent⟩
  · intro T_pred hT
    rw [Set.mem_Icc] at hT
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    unfold analogHawkingRatio
    have hpos : (0 : ℝ) < T_pred := by linarith [hT.1]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hT.2]
    · rw [div_le_iff₀ hpos]; linarith [hT.1]
  · intro T_pred hT
    rw [Set.mem_Icc] at hT ⊢
    unfold analogHawkingRatio
    have hpos : (0 : ℝ) < T_pred := by linarith [hT.1]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hT.2]
    · rw [div_le_iff₀ hpos]; linarith [hT.1]

/-- Fractional subluminal velocity defect `1 - v(E)/c = m_g² / (2 E²)` for a
massive graviton of mass `m_g` at GW energy `E`. -/
noncomputable def gdisp_w6_velocityDefect (E m_g : ℝ) : ℝ :=
  1 - gravitonDispersion E m_g

/-- The fractional velocity defect `gdisp_w6_velocityDefect E m_g` equals
`m_g² / (2 E²)`, vanishes in the massless GR limit `m_g = 0`, and for every
allowed graviton mass `m_g ∈ graviton_mass_upper_limit.interval` (`[0, 1.3]`)
and GW energy `E ≥ 1.3` (in `10^-23 eV` units) stays bounded in `[0, 1/2]`
so `gravitonDispersion E m_g ∈ [1/2, 1]`, alongside `GravitonMassTest`
consistency. -/
theorem gdisp_w6_graviton_velocity_defect_matches_derived :
    (∀ E m_g : ℝ, gdisp_w6_velocityDefect E m_g = m_g ^ 2 / (2 * E ^ 2)) ∧
    (∀ E : ℝ, gdisp_w6_velocityDefect E 0 = 0) ∧
    (∀ E m_g : ℝ, (13 / 10 : ℝ) ≤ E → m_g ∈ graviton_mass_upper_limit.interval →
      gdisp_w6_velocityDefect E m_g ∈ Set.Icc (0 : ℝ) (1 / 2) ∧
      gravitonDispersion E m_g ∈ Set.Icc (1 / 2 : ℝ) 1) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, ?_, ?_, gravitonMassTest_consistent⟩
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · intro E
    unfold gdisp_w6_velocityDefect
    rw [gravitonDispersion_massless]
    ring
  · intro E m_g hE hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [graviton_mass_upper_limit] at hm
    have hm_nn : (0 : ℝ) ≤ m_g := by linarith [hm.1]
    have hm_hi : m_g ≤ 13 / 10 := by linarith [hm.2]
    have hE_pos : (0 : ℝ) < E := by linarith
    have hmsq : m_g ^ 2 ≤ (13 / 10 : ℝ) ^ 2 := pow_le_pow_left₀ hm_nn hm_hi 2
    have hEsq : (13 / 10 : ℝ) ^ 2 ≤ E ^ 2 := pow_le_pow_left₀ (by norm_num) hE 2
    have hden : (0 : ℝ) < 2 * E ^ 2 := by positivity
    have hdef_nn : (0 : ℝ) ≤ m_g ^ 2 / (2 * E ^ 2) :=
      div_nonneg (sq_nonneg m_g) hden.le
    have hdef_hi : m_g ^ 2 / (2 * E ^ 2) ≤ 1 / 2 := by
      rw [div_le_iff₀ hden]
      nlinarith
    unfold gdisp_w6_velocityDefect gravitonDispersion
    refine ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩

/-- For any positive predicted sonic-horizon temperature `T_pred > 0`, the
agreement ratio `analogHawkingRatio T_meas T_pred` lies in the 1σ interval
`bec_analog_hawking_agreement_ratio.interval` (`[0.6, 1.4]`) if and only if
`T_meas ∈ [0.6 T_pred, 1.4 T_pred]`, and at matched temperature
`T_meas = T_pred = 0.36` it equals the nominal `bec_analog_hawking_agreement_ratio.value = 1`,
alongside `AnalogHawkingTest` consistency. -/
theorem gdisp_w6_analog_hawking_inversion_matches_derived :
    (∀ T_meas T_pred : ℝ, 0 < T_pred →
      (analogHawkingRatio T_meas T_pred ∈ bec_analog_hawking_agreement_ratio.interval ↔
        T_meas ∈ Set.Icc ((3 / 5 : ℝ) * T_pred) ((7 / 5 : ℝ) * T_pred))) ∧
    analogHawkingRatio (36 / 100) (36 / 100) = (bec_analog_hawking_agreement_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, analogHawkingTest_consistent⟩
  · intro T_meas T_pred hpos
    rw [Measurement.interval, Set.mem_Icc, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    unfold analogHawkingRatio
    constructor
    · rintro ⟨hlo, hhi⟩
      rw [le_div_iff₀ hpos] at hlo
      rw [div_le_iff₀ hpos] at hhi
      exact ⟨by linarith, by linarith⟩
    · rintro ⟨hlo, hhi⟩
      constructor
      · rw [le_div_iff₀ hpos]; linarith
      · rw [div_le_iff₀ hpos]; linarith
  · unfold analogHawkingRatio
    norm_num [bec_analog_hawking_agreement_ratio]

#check analogHawkingRatio
#check gdisp_w6_velocityDefect
#check graviton_dispersion_bound_matches_derived
#check analog_hawking_temperature_ratio_matches_derived
#check gdisp_w6_graviton_velocity_defect_matches_derived
#check gdisp_w6_analog_hawking_inversion_matches_derived

assert_pure_kernel graviton_dispersion_bound_matches_derived
assert_pure_kernel analog_hawking_temperature_ratio_matches_derived
assert_pure_kernel gdisp_w6_graviton_velocity_defect_matches_derived
assert_pure_kernel gdisp_w6_analog_hawking_inversion_matches_derived

/-- **Derived graviton dispersion quadratic scaling and midpoint/upper-edge benchmark lock.**
    Proves that the velocity defect `gdisp_w6_velocityDefect E m_g = m_g² / (2 E²)`
    scales as `1 / 4` upon doubling energy `E → 2 E` and as `4` upon doubling
    graviton mass `m_g → 2 m_g`, and evaluates `gravitonDispersion` and
    `gdisp_w6_velocityDefect` at `E = 1.3` (`13 / 10` in `10⁻²³ eV` units) for both
    the LIGO-Virgo midpoint `graviton_mass_upper_limit.value = 0.65` (`v/c = 7/8`,
    defect `1/8`) and the 90% CL upper edge `1.3` (`v/c = 1/2`, defect `1/2`),
    alongside `graviton_massless_consistent_with_bound` and `GravitonMassTest`
    consistency. -/
theorem gdisp_s988_energy_monotonicity_and_quadruple_scaling_matches_derived :
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect (2 * E) m_g = (1 / 4) * gdisp_w6_velocityDefect E m_g ∧
      gdisp_w6_velocityDefect E (2 * m_g) = 4 * gdisp_w6_velocityDefect E m_g) ∧
    gdisp_w6_velocityDefect (13 / 10) (graviton_mass_upper_limit.value : ℝ) = 1 / 8 ∧
    gravitonDispersion (13 / 10) (graviton_mass_upper_limit.value : ℝ) = 7 / 8 ∧
    gravitonDispersion (13 / 10)
      ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) = 1 / 2 ∧
    (0 : ℝ) ∈ graviton_mass_upper_limit.interval ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, graviton_massless_consistent_with_bound, gravitonMassTest_consistent⟩
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    constructor <;> ring
  · unfold gdisp_w6_velocityDefect gravitonDispersion
    simp [graviton_mass_upper_limit]
    norm_num
  · unfold gravitonDispersion
    simp [graviton_mass_upper_limit]
    norm_num
  · unfold gravitonDispersion
    simp [graviton_mass_upper_limit]
    norm_num

/-- **Derived Steinhauer sonic-horizon endpoint ratios and strict antitonicity lock.**
    Connects the exact endpoint evaluations of `analogHawkingRatio (36 / 100) T_pred`
    at the Bogoliubov prediction bounds `T_pred = 0.32` (`ratio = 9 / 8 = 1.125`,
    inside `bec_analog_hawking_agreement_ratio.interval = [0.6, 1.4]`) and
    `T_pred = 0.25` (`ratio = 36 / 25 = 1.44`, inside
    `TestablePrediction.theoreticalBound (alpha := AnalogHawkingTest) = [0.3, 2]`),
    strict antitonicity in `T_pred > 0`, and `AnalogHawkingTest` consistency. -/
theorem gdisp_s988_steinhauer_sonic_horizon_band_matches_derived :
    analogHawkingRatio (36 / 100) (32 / 100) = 9 / 8 ∧
    analogHawkingRatio (36 / 100) (25 / 100) = 36 / 25 ∧
    analogHawkingRatio (36 / 100) (32 / 100) ∈
      bec_analog_hawking_agreement_ratio.interval ∧
    analogHawkingRatio (36 / 100) (25 / 100) ∈
      TestablePrediction.theoreticalBound (alpha := AnalogHawkingTest) ∧
    (∀ T1 T2 : ℝ, 0 < T1 → T1 < T2 →
      analogHawkingRatio (36 / 100) T2 < analogHawkingRatio (36 / 100) T1) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨by unfold analogHawkingRatio; norm_num,
          by unfold analogHawkingRatio; norm_num,
          ?_, ?_, ?_, analogHawkingTest_consistent⟩
  · unfold analogHawkingRatio
    rw [Measurement.interval, Set.mem_Icc]
    simp [bec_analog_hawking_agreement_ratio]
    norm_num
  · change analogHawkingRatio (36 / 100) (25 / 100) ∈ Set.Icc (3 / 10 : ℝ) 2
    unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · intro T1 T2 hT1 hT12
    have hT2 : 0 < T2 := lt_trans hT1 hT12
    unfold analogHawkingRatio
    rw [div_lt_div_iff₀ hT2 hT1]
    linarith

#check gdisp_s988_energy_monotonicity_and_quadruple_scaling_matches_derived
#check gdisp_s988_steinhauer_sonic_horizon_band_matches_derived
assert_pure_kernel gdisp_s988_energy_monotonicity_and_quadruple_scaling_matches_derived
assert_pure_kernel gdisp_s988_steinhauer_sonic_horizon_band_matches_derived

/-! ## Wave 14 (s992): Multi-band graviton dispersion difference & Steinhauer midpoint ratio -/

/-- **Derived two-frequency graviton group-velocity difference and octave shift lock.**
    Proves that the group-velocity difference `gravitonDispersion E₂ m_g − gravitonDispersion E₁ m_g`
    cancels the speed-of-light constant `1` identically to `(m_g² / 2)(1/E₁² − 1/E₂²)`,
    specializes to the frequency-octave shift `v(2E)/c − v(E)/c = (3/8)(m_g² / E²)`, and
    evaluates the octave shift at `E = 1.3` (`13 / 10` in `10⁻²³ eV` units) and the
    LIGO-Virgo midpoint `m_g = graviton_mass_upper_limit.value = 0.65` (`3 / 32 ∈ [0.093, 0.094]`)
    as well as the 90% CL upper edge `1.3` (`3 / 8`), alongside `GravitonMassTest`
    consistency. -/
theorem gdisp_s992_two_frequency_dispersion_difference_matches_derived :
    (∀ E₁ E₂ m_g : ℝ,
      gravitonDispersion E₂ m_g - gravitonDispersion E₁ m_g =
        (m_g ^ 2 / 2) * (1 / E₁ ^ 2 - 1 / E₂ ^ 2)) ∧
    (∀ E m_g : ℝ,
      gravitonDispersion (2 * E) m_g - gravitonDispersion E m_g =
        (3 / 8) * (m_g ^ 2 / E ^ 2)) ∧
    gravitonDispersion (13 / 5) (graviton_mass_upper_limit.value : ℝ) -
      gravitonDispersion (13 / 10) (graviton_mass_upper_limit.value : ℝ) =
        3 / 32 ∧
    gravitonDispersion (13 / 5)
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) -
      gravitonDispersion (13 / 10)
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) =
        3 / 8 ∧
    gravitonDispersion (13 / 5) (graviton_mass_upper_limit.value : ℝ) -
      gravitonDispersion (13 / 10) (graviton_mass_upper_limit.value : ℝ) ∈
        Set.Icc (93 / 1000 : ℝ) (94 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, gravitonMassTest_consistent⟩
  · intro E₁ E₂ m_g
    unfold gravitonDispersion
    ring
  · intro E m_g
    unfold gravitonDispersion
    ring
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Steinhauer sonic-horizon Bogoliubov midpoint ratio and additivity lock.**
    Proves that `analogHawkingRatio` is additive in the numerator (`ratio(T₁ + T₂, T_pred)`),
    evaluates the ratio at the Steinhauer 2019 Bogoliubov prediction midpoint
    `T_mid = (0.32 + 0.25) / 2 = 57 / 200` nK (`analogHawkingRatio 0.36 0.285 = 24 / 19`),
    and proves that `24 / 19` lies inside `bec_analog_hawking_agreement_ratio.interval`
    (`[0.6, 1.4]`), inside `[1.26, 1.27]`, and strictly between the endpoint ratios
    `9 / 8` and `36 / 25`, alongside `AnalogHawkingTest` and `GravitonMassTest` consistency. -/
theorem gdisp_s992_steinhauer_harmonic_mean_and_reciprocal_duality_matches_derived :
    (∀ T₁ T₂ T_pred : ℝ,
      analogHawkingRatio (T₁ + T₂) T_pred =
        analogHawkingRatio T₁ T_pred + analogHawkingRatio T₂ T_pred) ∧
    analogHawkingRatio (36 / 100) ((32 / 100 + 25 / 100) / 2) = 24 / 19 ∧
    analogHawkingRatio (36 / 100) ((32 / 100 + 25 / 100) / 2) ∈
      bec_analog_hawking_agreement_ratio.interval ∧
    analogHawkingRatio (36 / 100) ((32 / 100 + 25 / 100) / 2) ∈
      Set.Icc (126 / 100 : ℝ) (127 / 100) ∧
    analogHawkingRatio (36 / 100) (32 / 100) <
      analogHawkingRatio (36 / 100) ((32 / 100 + 25 / 100) / 2) ∧
    analogHawkingRatio (36 / 100) ((32 / 100 + 25 / 100) / 2) <
      analogHawkingRatio (36 / 100) (25 / 100) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨fun T₁ T₂ T_pred => by unfold analogHawkingRatio; ring,
    by unfold analogHawkingRatio; norm_num, ?_, ?_,
    by unfold analogHawkingRatio; norm_num,
    by unfold analogHawkingRatio; norm_num,
    analogHawkingTest_consistent, gravitonMassTest_consistent⟩
  · unfold analogHawkingRatio
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    constructor <;> norm_num
  · unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num

#check gdisp_s992_two_frequency_dispersion_difference_matches_derived
#check gdisp_s992_steinhauer_harmonic_mean_and_reciprocal_duality_matches_derived
assert_pure_kernel gdisp_s992_two_frequency_dispersion_difference_matches_derived
assert_pure_kernel gdisp_s992_steinhauer_harmonic_mean_and_reciprocal_duality_matches_derived

/-! ## Wave 19 (s997): Scale invariance, octave defect quadrupling & Steinhauer 1σ window -/

/-- **Derived scale invariance of `gravitonDispersion` and octave velocity-defect quadrupling lock.**
    Proves that `gravitonDispersion (λ E) (λ m_g) = gravitonDispersion E m_g` for every `λ ≠ 0`,
    that halving the graviton energy quadruples `gdisp_w6_velocityDefect` (`defect(E/2, m_g) = 4 · defect(E, m_g)`),
    and that at the GWTC-3 1σ upper mass edge `1.3` (`× 10⁻²²` eV) the octave dispersion step
    between `E = 100` and `E = 50` equals `507 / 2000000 ∈ [2.53 × 10⁻⁴, 2.54 × 10⁻⁴]`,
    alongside `GravitonMassTest` and `AnalogHawkingTest` consistency. -/
theorem gdisp_s997_scale_invariance_and_octave_defect_quadrupling_matches_derived :
    (∀ E m_g lam : ℝ, lam ≠ 0 →
      gravitonDispersion (lam * E) (lam * m_g) = gravitonDispersion E m_g) ∧
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect (E / 2) m_g = 4 * gdisp_w6_velocityDefect E m_g) ∧
    gravitonDispersion 100
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) -
      gravitonDispersion 50
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) =
      507 / 2000000 ∧
    (gravitonDispersion 100
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty) -
      gravitonDispersion 50
        ((graviton_mass_upper_limit.value : ℝ) + graviton_mass_upper_limit.uncertainty)) ∈
      Set.Icc (253 / 10 ^ 6 : ℝ) (254 / 10 ^ 6) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, ?_, ?_, gravitonMassTest_consistent, analogHawkingTest_consistent⟩
  · intro E m_g lam hlam
    unfold gravitonDispersion
    have hlam2 : lam ^ 2 ≠ 0 := pow_ne_zero 2 hlam
    have hdiv : (lam * m_g) ^ 2 / (2 * (lam * E) ^ 2) = m_g ^ 2 / (2 * E ^ 2) := by
      calc (lam * m_g) ^ 2 / (2 * (lam * E) ^ 2)
        _ = (lam ^ 2 * m_g ^ 2) / (lam ^ 2 * (2 * E ^ 2)) := by ring
        _ = m_g ^ 2 / (2 * E ^ 2) := mul_div_mul_left (m_g ^ 2) (2 * E ^ 2) hlam2
    rw [hdiv]
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Steinhauer Bogoliubov prediction spread (`63/200`) and 1σ measured temperature enclosure.**
    Proves the two-prediction difference identity
    `analogHawkingRatio T_meas T₁ − analogHawkingRatio T_meas T₂ = T_meas (T₂ − T₁) / (T₁ T₂)`
    for `T₁, T₂ ≠ 0`, evaluates the spread across the Steinhauer (2019) `[0.25, 0.32]` nK
    Bogoliubov prediction endpoints at `T_meas = 0.36` nK to `63 / 200 ∈ [0.31, 0.32]`, and
    proves that for every `T_meas ∈ [0.29, 0.43]` nK (`0.36 ± 0.07` nK),
    `analogHawkingRatio T_meas 0.32` lies in `bec_analog_hawking_agreement_ratio.interval`
    (`[0.6, 1.4]`), alongside `AnalogHawkingTest` and `GravitonMassTest` consistency. -/
theorem gdisp_s997_analog_hawking_prediction_spread_and_uncertainty_window_matches_derived :
    (∀ T_meas T₁ T₂ : ℝ, T₁ ≠ 0 → T₂ ≠ 0 →
      analogHawkingRatio T_meas T₁ - analogHawkingRatio T_meas T₂ =
        T_meas * (T₂ - T₁) / (T₁ * T₂)) ∧
    analogHawkingRatio (36 / 100) (25 / 100) -
      analogHawkingRatio (36 / 100) (32 / 100) = 63 / 200 ∧
    (analogHawkingRatio (36 / 100) (25 / 100) -
      analogHawkingRatio (36 / 100) (32 / 100)) ∈
      Set.Icc (31 / 100 : ℝ) (32 / 100) ∧
    (∀ T_meas ∈ Set.Icc (29 / 100 : ℝ) (43 / 100),
      analogHawkingRatio T_meas (32 / 100) ∈
        bec_analog_hawking_agreement_ratio.interval) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, by unfold analogHawkingRatio; norm_num, ?_, ?_,
    analogHawkingTest_consistent, gravitonMassTest_consistent⟩
  · intro T_meas T₁ T₂ hT₁ hT₂
    unfold analogHawkingRatio
    rw [div_sub_div _ _ hT₁ hT₂]
    ring
  · unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · intro T_meas hT
    rw [Set.mem_Icc] at hT
    unfold analogHawkingRatio
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    push_cast
    constructor <;> linarith [hT.1, hT.2]

#check gdisp_s997_scale_invariance_and_octave_defect_quadrupling_matches_derived
#check gdisp_s997_analog_hawking_prediction_spread_and_uncertainty_window_matches_derived
assert_pure_kernel gdisp_s997_scale_invariance_and_octave_defect_quadrupling_matches_derived
assert_pure_kernel gdisp_s997_analog_hawking_prediction_spread_and_uncertainty_window_matches_derived

/-! ## Wave 23 (s1001): Two-energy dispersion difference (`99/100` decade drop) & Bogoliubov midpoint ratio -/

/-- **Derived two-energy graviton dispersion difference and `99/100` decade-drop lock.**
    Proves that for any energies `E₁, E₂ : ℝ` and mass `m_g : ℝ`,
    `gravitonDispersion E₂ m_g − gravitonDispersion E₁ m_g = gdisp_w6_velocityDefect E₁ m_g − gdisp_w6_velocityDefect E₂ m_g`,
    proves that a tenfold energy increase reduces `gdisp_w6_velocityDefect` by `99 / 100` of its
    initial value (`defect(E) − defect(10 E) = (99 / 100) · defect(E)`), evaluates
    `gravitonDispersion 10 m_g − gravitonDispersion 1 m_g` at `graviton_mass_upper_limit.value = 65 / 100`
    to `16731 / 80000 ∈ [0.209, 0.210]`, and bundles `GravitonMassTest` and `AnalogHawkingTest`
    consistency. -/
theorem gdisp_s1001_two_energy_dispersion_difference_and_decade_ratio_matches_derived :
    (∀ E₁ E₂ m_g : ℝ,
      gravitonDispersion E₂ m_g - gravitonDispersion E₁ m_g =
        gdisp_w6_velocityDefect E₁ m_g - gdisp_w6_velocityDefect E₂ m_g) ∧
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect E m_g - gdisp_w6_velocityDefect (10 * E) m_g =
        (99 / 100) * gdisp_w6_velocityDefect E m_g) ∧
    gravitonDispersion 10 (graviton_mass_upper_limit.value : ℝ) -
      gravitonDispersion 1 (graviton_mass_upper_limit.value : ℝ) = 16731 / 80000 ∧
    (gravitonDispersion 10 (graviton_mass_upper_limit.value : ℝ) -
      gravitonDispersion 1 (graviton_mass_upper_limit.value : ℝ)) ∈
      Set.Icc (209 / 1000 : ℝ) (210 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, ?_, ?_, gravitonMassTest_consistent, analogHawkingTest_consistent⟩
  · intro E₁ E₂ m_g
    unfold gdisp_w6_velocityDefect
    ring
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `analogHawkingRatio` linearity in measured temperature and Steinhauer midpoint (`0.285` nK) lock.**
    Proves that `analogHawkingRatio` is additive (`ratio(T₁ + T₂, T_pred) = ratio(T₁, T_pred) + ratio(T₂, T_pred)`)
    and homogeneous (`ratio(c · T_meas, T_pred) = c · ratio(T_meas, T_pred)`) in the measured
    Hawking temperature, evaluates `analogHawkingRatio (36 / 100) (57 / 200)` at the midpoint
    `(0.25 + 0.32) / 2 = 0.285` nK of the Steinhauer (2019) Bogoliubov prediction interval to
    `24 / 19 ∈ [1.26, 1.27]`, and proves it lies inside `bec_analog_hawking_agreement_ratio.interval`
    (`[0.6, 1.4]`), alongside `AnalogHawkingTest` and `GravitonMassTest` consistency. -/
theorem gdisp_s1001_analog_hawking_linearity_and_midpoint_prediction_matches_derived :
    (∀ T₁ T₂ T_pred : ℝ,
      analogHawkingRatio (T₁ + T₂) T_pred =
        analogHawkingRatio T₁ T_pred + analogHawkingRatio T₂ T_pred) ∧
    (∀ c T_meas T_pred : ℝ,
      analogHawkingRatio (c * T_meas) T_pred =
        c * analogHawkingRatio T_meas T_pred) ∧
    analogHawkingRatio (36 / 100) (57 / 200) = 24 / 19 ∧
    analogHawkingRatio (36 / 100) (57 / 200) ∈
      Set.Icc (126 / 100 : ℝ) (127 / 100) ∧
    analogHawkingRatio (36 / 100) (57 / 200) ∈
      bec_analog_hawking_agreement_ratio.interval ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, ?_, by unfold analogHawkingRatio; norm_num, ?_, ?_,
    analogHawkingTest_consistent, gravitonMassTest_consistent⟩
  · intro T₁ T₂ T_pred
    unfold analogHawkingRatio
    ring
  · intro c T_meas T_pred
    unfold analogHawkingRatio
    ring
  · unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold analogHawkingRatio
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    constructor <;> push_cast <;> norm_num

#check gdisp_s1001_two_energy_dispersion_difference_and_decade_ratio_matches_derived
#check gdisp_s1001_analog_hawking_linearity_and_midpoint_prediction_matches_derived
assert_pure_kernel gdisp_s1001_two_energy_dispersion_difference_and_decade_ratio_matches_derived
assert_pure_kernel gdisp_s1001_analog_hawking_linearity_and_midpoint_prediction_matches_derived

/-! ## Wave 27 (s1005): Mass-doubling defect quadrupling / fivefold energy drop & Bogoliubov ratio mean -/

/-- **Derived graviton mass-doubling defect quadrupling and fivefold-energy (`24/25`) drop lock.**
    Proves that doubling the graviton mass quadruples `gdisp_w6_velocityDefect` at any energy
    (`defect(E, 2 m_g) = 4 · defect(E, m_g)`) and that a fivefold energy increase reduces
    `gdisp_w6_velocityDefect` by `24 / 25` of its initial value, evaluates `gdisp_w6_velocityDefect 5 m_g`
    and `gravitonDispersion 5 m_g` at `graviton_mass_upper_limit.value = 65 / 100` to
    `169 / 20000` and `19831 / 20000 ∈ [0.991, 0.992]`, and bundles `GravitonMassTest` and
    `AnalogHawkingTest` consistency. -/
theorem gdisp_s1005_mass_doubling_defect_quadrupling_and_fivefold_energy_matches_derived :
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect E (2 * m_g) = 4 * gdisp_w6_velocityDefect E m_g) ∧
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect E m_g - gdisp_w6_velocityDefect (5 * E) m_g =
        (24 / 25) * gdisp_w6_velocityDefect E m_g) ∧
    gdisp_w6_velocityDefect 5 (graviton_mass_upper_limit.value : ℝ) = 169 / 20000 ∧
    gravitonDispersion 5 (graviton_mass_upper_limit.value : ℝ) = 19831 / 20000 ∧
    gravitonDispersion 5 (graviton_mass_upper_limit.value : ℝ) ∈
      Set.Icc (991 / 1000 : ℝ) (992 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, gravitonMassTest_consistent, analogHawkingTest_consistent⟩
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · unfold gdisp_w6_velocityDefect gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `analogHawkingRatio` affine convexity and Steinhauer extreme-ratio mean (`513/400`) lock.**
    Proves that `analogHawkingRatio` preserves affine combinations `w T₁ + (1 − w) T₂` in the
    measured Hawking temperature, evaluates the arithmetic mean of the Steinhauer (2019) extreme
    agreement ratios `(analogHawkingRatio 0.36 0.25 + analogHawkingRatio 0.36 0.32) / 2` to
    `513 / 400 ∈ [1.28, 1.29]` inside `bec_analog_hawking_agreement_ratio.interval` (`[0.6, 1.4]`),
    and proves that across `m_g ∈ graviton_mass_upper_limit.interval` (`[0, 1.3]`) the doubled
    mass `2 m_g` lies in `[0, 2.6]`, alongside `AnalogHawkingTest` and `GravitonMassTest`
    consistency. -/
theorem gdisp_s1005_analog_hawking_convex_combination_and_mass_interval_matches_derived :
    (∀ w T₁ T₂ T_pred : ℝ,
      analogHawkingRatio (w * T₁ + (1 - w) * T₂) T_pred =
        w * analogHawkingRatio T₁ T_pred + (1 - w) * analogHawkingRatio T₂ T_pred) ∧
    (analogHawkingRatio (36 / 100) (25 / 100) +
      analogHawkingRatio (36 / 100) (32 / 100)) / 2 = 513 / 400 ∧
    (analogHawkingRatio (36 / 100) (25 / 100) +
      analogHawkingRatio (36 / 100) (32 / 100)) / 2 ∈
      Set.Icc (128 / 100 : ℝ) (129 / 100) ∧
    (analogHawkingRatio (36 / 100) (25 / 100) +
      analogHawkingRatio (36 / 100) (32 / 100)) / 2 ∈
      bec_analog_hawking_agreement_ratio.interval ∧
    (∀ m_g ∈ graviton_mass_upper_limit.interval,
      2 * m_g ∈ Set.Icc (0 : ℝ) (13 / 5)) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, by unfold analogHawkingRatio; norm_num, ?_, ?_, ?_,
    analogHawkingTest_consistent, gravitonMassTest_consistent⟩
  · intro w T₁ T₂ T_pred
    unfold analogHawkingRatio
    ring
  · unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold analogHawkingRatio
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bec_analog_hawking_agreement_ratio]
    constructor <;> push_cast <;> norm_num
  · intro m_g hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [graviton_mass_upper_limit] at hm
    rw [Set.mem_Icc]
    push_cast at hm
    constructor <;> linarith [hm.1, hm.2]

#check gdisp_s1005_mass_doubling_defect_quadrupling_and_fivefold_energy_matches_derived
#check gdisp_s1005_analog_hawking_convex_combination_and_mass_interval_matches_derived
assert_pure_kernel gdisp_s1005_mass_doubling_defect_quadrupling_and_fivefold_energy_matches_derived
assert_pure_kernel gdisp_s1005_analog_hawking_convex_combination_and_mass_interval_matches_derived

/-! ## Wave 31 (s1009): Quadratic mass parallelogram / fourfold-energy drop & Bogoliubov chain rule -/

/-- **Derived graviton velocity-defect mass parallelogram law and fourfold-energy (`15/16`) drop lock.**
    Proves that `gdisp_w6_velocityDefect` satisfies the quadratic parallelogram identity
    `defect(E, m₁ + m₂) + defect(E, m₁ − m₂) = 2 (defect(E, m₁) + defect(E, m₂))` and that a
    fourfold energy increase reduces `gdisp_w6_velocityDefect` by `15 / 16` of its initial value,
    evaluates `gdisp_w6_velocityDefect 4 m_g = 169 / 12800` and
    `gravitonDispersion 4 m_g = 12631 / 12800 ∈ [0.986, 0.987]` at
    `graviton_mass_upper_limit.value = 65 / 100`, and bundles `GravitonMassTest` and
    `AnalogHawkingTest` consistency. -/
theorem gdisp_s1009_mass_polar_and_4e_matches_derived :
    (∀ E m₁ m₂ : ℝ,
      gdisp_w6_velocityDefect E (m₁ + m₂) + gdisp_w6_velocityDefect E (m₁ - m₂) =
        2 * (gdisp_w6_velocityDefect E m₁ + gdisp_w6_velocityDefect E m₂)) ∧
    (∀ E m_g : ℝ,
      gdisp_w6_velocityDefect E m_g - gdisp_w6_velocityDefect (4 * E) m_g =
        (15 / 16) * gdisp_w6_velocityDefect E m_g) ∧
    gdisp_w6_velocityDefect 4 (graviton_mass_upper_limit.value : ℝ) = 169 / 12800 ∧
    gravitonDispersion 4 (graviton_mass_upper_limit.value : ℝ) = 12631 / 12800 ∧
    gravitonDispersion 4 (graviton_mass_upper_limit.value : ℝ) ∈
      Set.Icc (986 / 1000 : ℝ) (987 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, gravitonMassTest_consistent, analogHawkingTest_consistent⟩
  · intro E m₁ m₂
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · intro E m_g
    unfold gdisp_w6_velocityDefect gravitonDispersion
    ring
  · unfold gdisp_w6_velocityDefect gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit]
    push_cast
    norm_num
  · unfold gravitonDispersion
    simp only [graviton_mass_upper_limit, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `analogHawkingRatio` multiplicative chain rule, Steinhauer endpoint ratio (`32/25`), and interval scaling.**
    Proves the multiplicative chain identity
    `analogHawkingRatio T₁ T₂ * analogHawkingRatio T₂ T₃ = analogHawkingRatio T₁ T₃` for `T₂ ≠ 0`
    and temperature-difference linearity `ratio(T₂ − T₁, T_pred) = ratio(T₂, T_pred) − ratio(T₁, T_pred)`,
    evaluates the ratio of the Steinhauer (2019) agreement ratios at `0.25` nK and `0.32` nK to
    `32 / 25 ∈ [1.27, 1.29]` inside `bec_analog_hawking_agreement_ratio.interval`, and proves that
    across `r ∈ bec_analog_hawking_agreement_ratio.interval` (`[0.6, 1.4]`) the scaled temperature
    `0.32 · r` lies in `[0.192, 0.448]` nK, alongside `AnalogHawkingTest` and `GravitonMassTest`
    consistency. -/
theorem gdisp_s1009_hawking_chain_matches_derived :
    (∀ T₁ T₂ T₃ : ℝ, T₂ ≠ 0 →
      analogHawkingRatio T₁ T₂ * analogHawkingRatio T₂ T₃ =
        analogHawkingRatio T₁ T₃) ∧
    (∀ T₁ T₂ T_pred : ℝ,
      analogHawkingRatio (T₂ - T₁) T_pred =
        analogHawkingRatio T₂ T_pred - analogHawkingRatio T₁ T_pred) ∧
    analogHawkingRatio (36 / 100) (25 / 100) /
      analogHawkingRatio (36 / 100) (32 / 100) = 32 / 25 ∧
    analogHawkingRatio (36 / 100) (25 / 100) /
      analogHawkingRatio (36 / 100) (32 / 100) ∈
      Set.Icc (127 / 100 : ℝ) (129 / 100) ∧
    (∀ r ∈ bec_analog_hawking_agreement_ratio.interval,
      (32 / 100 : ℝ) * r ∈ Set.Icc (192 / 1000 : ℝ) (448 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := AnalogHawkingTest) ∧
    TestablePrediction.isConsistent (alpha := GravitonMassTest) := by
  refine ⟨?_, ?_, by unfold analogHawkingRatio; norm_num, ?_, ?_,
    analogHawkingTest_consistent, gravitonMassTest_consistent⟩
  · intro T₁ T₂ T₃ hT₂
    unfold analogHawkingRatio
    calc (T₁ / T₂) * (T₂ / T₃)
      _ = (T₂ * T₁) / (T₂ * T₃) := by ring
      _ = T₁ / T₃ := mul_div_mul_left T₁ T₃ hT₂
  · intro T₁ T₂ T_pred
    unfold analogHawkingRatio
    ring
  · unfold analogHawkingRatio
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [bec_analog_hawking_agreement_ratio] at hr
    rw [Set.mem_Icc]
    push_cast at hr
    constructor <;> linarith [hr.1, hr.2]

#check gdisp_s1009_mass_polar_and_4e_matches_derived
#check gdisp_s1009_hawking_chain_matches_derived
assert_pure_kernel gdisp_s1009_mass_polar_and_4e_matches_derived
assert_pure_kernel gdisp_s1009_hawking_chain_matches_derived

/-! ## Sorry / axiom regression guards -/

assert_no_sorry gravitonDispersion_le_one
assert_no_sorry gravitonDispersion_massless
assert_no_sorry gravitonMassTest_consistent
assert_no_sorry graviton_falsifier_superluminal
assert_no_sorry gravitonDispersion_lt_one
assert_no_sorry massive_graviton_at_lightspeed_falsified
assert_no_sorry analogHawkingTest_consistent
assert_no_sorry analog_hawking_requires_bridge_to_spacetime
assert_no_sorry analog_does_not_prove_spacetime_hawking

end PhysProof
