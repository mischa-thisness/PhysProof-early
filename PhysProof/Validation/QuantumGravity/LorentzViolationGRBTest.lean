/- @dashboard
id: lorentz_violation_grb_test
label: Lorentz-Invariance Violation bound (GRB 221009A) — QG energy scale
domain: quantum_gravity
phase: 10
difficulty: easy
witness_level: constraint
blocks:
blockedBy: testable_prediction
desc: Lorentz-invariance violation (LIV) is a generic low-energy signature of quantum gravity — many QG models modify the photon dispersion relation to v(E) = c(1 - E/E_QG), giving an energy-dependent arrival-time delay over cosmological distances. The exceptional gamma-ray burst GRB 221009A (redshift z = 0.151; LHAASO detected photons from ~0.2 to ~13 TeV, with a contested ~251 TeV / Carpet ~300 TeV event) shows no resolved energy-dependent time lag, placing a LOWER BOUND on the linear QG energy scale of order the Planck mass, E_QG ≳ 1.2×10^19 GeV as encoded (s921 value defect, owner decision pending — LHAASO's published linear limit, PRL 133, 071501, is E_QG,1 > 10 E_Pl ≈ 1.2×10^20 GeV at 95 % CL, ten times the encoded figure). This file encodes the modified dispersion relation, the subluminal-velocity bound, the Lorentz-invariance-recovery limit (E_QG → ∞ ⟹ v → c), and the E_QG lower-bound Measurement as a CONSTRAINT — not a detection of LIV (any claimed LIV "evidence" from GRB photons is contested). A Popper falsifier targets the subluminal dispersion form: a measured superluminal time-advance beyond the bound would refute it.
relevance: Lorentz invariance violation has long been recognized as one of the few experimentally accessible windows on Planck-scale physics. Modified dispersion v(E) = c(1 - (E/E_QG)^n) produces energy-dependent photon time-of-flight delays Δt ≈ (E/E_QG)^n (L/c) accumulated over the source distance L; the non-observation of such delays in the highest-energy photons of distant transients (GRBs, AGN flares, pulsars) bounds E_QG from below. GRB 221009A — the "brightest of all time" (BOAT) — is the current frontier source: its high-redshift, high-energy photons give among the strongest astrophysical LIV constraints, of order the Planck scale for the linear (n=1) case. This file states that bound as a one-sided constraint with a literal-endpoint window (honest about the instrumental upper edge), tying the photon-sector Lorentz test to the gravity-sector test (GW170817 speed of gravity) as companion probes of the same causal structure.
ref: LHAASO Collaboration, PRL 133, 071501 (2024) (LIV limits); LHAASO Collaboration, Sci. Adv. 9, eadj2778 (2023); Amelino-Camelia et al., Nature 393, 763 (1998)
url: https://doi.org/10.1103/PhysRevLett.133.071501
links:
  - LHAASO Collaboration 2024: Stringent tests of Lorentz invariance violation from LHAASO observations of GRB 221009A (PRL 133, 071501 — E_QG,1 > 10 E_Pl, E_QG,2 > 6×10^-8 E_Pl at 95 % CL) | https://doi.org/10.1103/PhysRevLett.133.071501 | paper
  - LHAASO Collaboration 2023: A tera-electron-volt afterglow from a narrow jet in GRB 221009A (Science; afterglow context — carries no LIV bound) | https://doi.org/10.1126/science.adg9328 | paper
  - LHAASO Collaboration 2023: Very high-energy gamma-ray emission beyond 10 TeV from GRB 221009A (Sci. Adv., KM2A ~13 TeV maximum) | https://doi.org/10.1126/sciadv.adj2778 | paper
  - Amelino-Camelia et al. 1998: Tests of quantum gravity from observations of gamma-ray bursts | https://doi.org/10.1038/31647 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture two colors of light leaving the same cosmic explosion and racing side by side across billions of light-years to one detector. If a quantum-gravity effect made **higher-energy light travel a sliver slower**, the bluer ray would lag behind by the finish line. This file writes down exactly that rule, proves the lag shrinks to nothing as the quantum-gravity energy scale grows huge, and records that no lag was resolved in light from a record-breaking gamma-ray burst, so the slowdown, if real, must be incredibly tiny. That non-detection becomes a firm floor under the quantum-gravity scale, near the Planck mass.
confidence: 80
breaks: The drawn sliver-gap between the two waves can be misread as an observed lag, whereas the real content is a non-detection that only bounds the slowdown from above (a one-sided floor on E_QG).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="40" r="3.5" stroke="var(--text2)"/>
  <line x1="12" y1="36.5" x2="12" y2="31" stroke="var(--text2)"/>
  <line x1="12" y1="43.5" x2="12" y2="49" stroke="var(--text2)"/>
  <line x1="9.5" y1="37.5" x2="6" y2="34.5" stroke="var(--text2)"/>
  <line x1="9.5" y1="42.5" x2="6" y2="45.5" stroke="var(--text2)"/>
  <polyline points="17,32 26,27 35,37 44,27 53,37 62,32" stroke="var(--green)" stroke-width="2"/>
  <polyline points="17,50 21,46 26,54 30,46 35,54 39,46 44,54 48,46 53,54 57,47 60,50" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="63" y1="22" x2="63" y2="58" stroke="var(--green)" stroke-width="2"/>
  <rect x="65" y="34" width="7" height="12" rx="1.5" stroke="var(--text2)"/>
  <circle cx="62" cy="32" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="60" cy="50" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: grb221009a_photon_energy
  display_name: "GRB 221009A highest-energy afterglow photon (LHAASO KM2A 2023)"
  lean_def: grb221009a_photon_energy
  value: 13
  uncertainty: 2
  unit: "TeV"
  theory_bound: "[0.2, 300]"
  theory_bound_name: "LHAASO TeV-band afterglow photon energies for GRB 221009A"
  pass: true
  reference: "LHAASO Collaboration, Sci. Adv. 9, eadj2778 (2023)"
  doi: "10.1126/sciadv.adj2778"
  year: 2023
  lab: "LHAASO"
- name: grb221009a_photon_energy_high
  display_name: "GRB 221009A claimed highest-energy photon (Carpet, contested)"
  lean_def: grb221009a_photon_energy_high
  value: 251
  uncertainty: 10
  unit: "TeV"
  theory_bound: "[10, 400]"
  theory_bound_name: "Contested ultra-high-energy GRB 221009A photon (Carpet-2/LHAASO)"
  pass: true
  reference: "Carpet-2 Collaboration, ATel 15669 (2022), contested"
  doi: ""
  year: 2022
  lab: "Carpet-2 (contested)"
  note: "CITATION DEFECT (s921, owner decision pending) — the DOI this row carried until s921, 10.1126/science.adg9328 (LHAASO Science afterglow paper), contains no 251 TeV photon; the claim originates in Carpet-2 Astronomer's Telegram 15669 (Oct 2022), which has no DOI and was not itself read by the s921 research agent; the event is contested. Number kept; doi left empty rather than pointed at a paper that does not carry the claim. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (livDispersion_deviation row, caveat 2)."
- name: grb221009a_time_lag_bound
  display_name: "GRB 221009A energy-dependent time-lag bound"
  lean_def: grb221009a_time_lag_bound
  value: 0
  uncertainty: 1
  unit: "s (no resolved lag at the ~1 s level)"
  theory_bound: "[-2, 2]"
  theory_bound_name: "No resolved energy-dependent arrival-time delay"
  pass: true
  reference: "LHAASO Collaboration, Phys. Rev. Lett. 133, 071501 (2024)"
  doi: "10.1103/PhysRevLett.133.071501"
  year: 2024
  lab: "LHAASO (derived)"
  note: "CITATION DEFECT (s921, owner decision pending) — re-pointed from Science adg9328 (which carries no time-lag statement) to LHAASO's LIV paper, the analysis that actually bounds the energy-dependent lag; the 0 ± 1 s literal is this file's encoding of no resolved lag at the ~1 s level, not a number printed in that paper's abstract (the s921 research agent read the abstract only — E_QG limits transcribed, lag level not). Numbers kept. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (livDispersion_deviation row, caveat 1)."
- name: eqg_lower_bound_linear
  display_name: "Linear QG energy scale lower bound E_QG (GRB 221009A)"
  lean_def: eqg_lower_bound_linear
  value: 12
  uncertainty: 0
  unit: "10^18 GeV (≈ Planck mass 1.22×10^19 GeV)"
  theory_bound: "[1, 1000]"
  theory_bound_name: "Subluminal linear-LIV lower bound: E_QG at or above the Planck scale (instrumental upper edge)"
  pass: true
  reference: "LHAASO Collaboration, Phys. Rev. Lett. 133, 071501 (2024)"
  doi: "10.1103/PhysRevLett.133.071501"
  year: 2024
  lab: "LHAASO (derived bound)"
  note: "VALUE DEFECT (s921, owner decision pending) — the resolved paper's 95 % CL linear limit is E_QG,1 > 10 E_Pl ≈ 1.22×10^20 GeV (122 in this row's 10^18 GeV unit); the encoded 12 (1.2×10^19 GeV) is ten times weaker — true as a lower bound but printed in no paper the ledger resolved. A faithful re-encoding also moves the liv_deviation_at_grb_bound_exact lock, so the number is kept pending the owner decision. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (livDispersion_deviation and liv_deviation_at_grb_bound_exact rows)."
-/
/-
# Lorentz-Invariance Violation bound from GRB 221009A

Many quantum-gravity models predict that Lorentz invariance is only an
approximate, low-energy symmetry, broken near the Planck scale. A common
parametrisation modifies the photon dispersion relation:

    v(E) = c · (1 - E / E_QG)        (linear, n = 1, subluminal)

so that higher-energy photons travel slightly slower and arrive later. Over a
cosmological distance `L` this accumulates an energy-dependent time delay
`Δt ≈ (E / E_QG)(L / c)`. The non-observation of such a delay bounds `E_QG`
from below.

GRB 221009A — the "brightest of all time" — sits at redshift `z = 0.151` and
was seen by LHAASO from ~0.2 to ~13 TeV (with a contested ~251 TeV event). The
absence of a resolved energy-dependent lag yields a linear-LIV lower bound of
order the Planck mass, `E_QG ≳ 1.2×10^19 GeV` as encoded (LHAASO's published
figure is `E_QG,1 > 10 E_Pl` — s921 value defect, owner decision pending).

## What this file claims

This is a **constraint, not a detection**. We encode:

1. The modified dispersion `livDispersion E E_QG = 1 - E/E_QG` and prove it is
   subluminal (`≤ 1`) for physical energies, with the exact deviation
   `1 - v/c = E/E_QG`.
2. The **Lorentz-invariance-recovery limit**: at zero energy `v = c` exactly,
   and the deviation is *antitone* in `E_QG` (a larger QG scale means a smaller
   departure from `c`) — formalising "as `E_QG → ∞`, `v → c`".
3. The `E_QG` lower bound (~Planck scale) as a `Measurement`/`TestablePrediction`
   with a deliberately literal-endpoint window `[1, 1000]` (in `10^18 GeV`); the
   upper edge is instrumental, the physical content is the lower bound.
4. A Popper falsifier: a measured **superluminal** time-advance (`v > c`)
   beyond the bound would refute the subluminal-LIV form.

The photon-sector Lorentz test is cross-referenced to the gravity-sector test
(`speed_of_gravity`, GW170817) — both probe the same causal structure.

## References

- LHAASO Collaboration, "Stringent Tests of Lorentz Invariance Violation from
  LHAASO Observations of GRB 221009A", Phys. Rev. Lett. 133, 071501 (2024) —
  the LIV limits (E_QG,1 > 10 E_Pl, E_QG,2 > 6×10⁻⁸ E_Pl at 95 % CL).
- LHAASO Collaboration, "A tera-electron-volt afterglow from a narrow jet in
  GRB 221009A", Science 380, 1390 (2023) — afterglow context only; carries
  no LIV bound (s921 ledger).
- Amelino-Camelia, Ellis, Mavromatos, Nanopoulos & Sarkar, "Tests of quantum
  gravity from observations of gamma-ray bursts", Nature 393, 763 (1998).
-/

/- NARRATIVE
This file formalizes a quantum-gravity Lorentz-invariance-violation (LIV)
constraint from the exceptional gamma-ray burst GRB 221009A. It defines the
linear modified photon dispersion livDispersion E E_QG = 1 - E/E_QG, proves it
is subluminal for physical energies (livDispersion_le_one), computes the exact
fractional deviation 1 - v/c = E/E_QG (livDispersion_deviation), and proves the
Lorentz-invariance-recovery behaviour: velocity equals c exactly at zero energy
and the deviation is antitone in the QG scale E_QG (so E_QG → ∞ recovers c).
Four rational-literal Measurements encode the LHAASO photon energies, the
energy-dependent time-lag bound, and the derived linear-LIV lower bound
E_QG ≳ 1.2×10^19 GeV (~Planck mass; s921 value defect — LHAASO's published
figure is 10 E_Pl, see the eqg_lower_bound_linear docstring), the last as a
one-sided constraint with a literal-endpoint window. A Popper falsifier targets the subluminal form (a
superluminal advance would refute it), and a cross-reference ties the photon
Lorentz test to the gravity-sector speed_of_gravity anchor (GW170817). The LIV
"evidence" is treated as a constraint, not a detection. Zero sorrys, zero axioms.
-/

/- REFERENCES
PAPER: LHAASO Collaboration, "A tera-electron-volt afterglow from a narrow jet in GRB 221009A", Science 380, 1390 (2023)
  url: https://doi.org/10.1126/science.adg9328
  doi: 10.1126/science.adg9328
  cited_by: 400
  "LHAASO WCDA detection of the TeV afterglow of GRB 221009A (the BOAT) at z = 0.151: more than 64,000 photons above 0.2 TeV, with the afterglow spectrum measured to ~7 TeV. Afterglow context only — this paper carries no LIV bound, no time-lag statement and no 251 TeV photon (s921 ledger); the LIV limits are in PRL 133, 071501 below."

PAPER: LHAASO Collaboration, "Very high-energy gamma-ray emission beyond 10 TeV from GRB 221009A", Science Advances 9, eadj2778 (2023)
  url: https://doi.org/10.1126/sciadv.adj2778
  doi: 10.1126/sciadv.adj2778
  cited_by: 100
  "LHAASO KM2A companion paper reporting the highest-energy GRB 221009A afterglow photons, with the refined calibrated maximum at ~13 TeV. Supersedes the preliminary ~18 TeV estimate of GCN Circular 32677 (Oct 2022). Source of the grb221009a_photon_energy value."

PAPER: LHAASO Collaboration, "Stringent Tests of Lorentz Invariance Violation from LHAASO Observations of GRB 221009A", Phys. Rev. Lett. 133, 071501 (2024)
  url: https://doi.org/10.1103/PhysRevLett.133.071501
  doi: 10.1103/PhysRevLett.133.071501
  "95 % CL lower limits on the quantum-gravity energy scale from the energy-dependent arrival times of GRB 221009A photons: E_QG,1 > 10 E_Pl (linear) and E_QG,2 > 6×10^-8 E_Pl (quadratic). Source paper for the eqg_lower_bound_linear and grb221009a_time_lag_bound rows since s921; the encoded linear value 1.2×10^19 GeV is ten times weaker than this paper's figure (value defect, owner decision pending)."

PAPER: Amelino-Camelia, Ellis, Mavromatos, Nanopoulos & Sarkar, "Tests of quantum gravity from observations of gamma-ray bursts", Nature 393, 763 (1998)
  url: https://doi.org/10.1038/31647
  doi: 10.1038/31647
  cited_by: 2000
  "Founding proposal that energy-dependent photon time-of-flight delays from gamma-ray bursts probe a quantum-gravity-modified dispersion relation, with sensitivity to E_QG near the Planck scale."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## The modified (LIV) photon dispersion relation -/

/-- **Linear Lorentz-violating photon velocity.** `livDispersion E E_QG` is the
    velocity ratio `v(E)/c = 1 - E/E_QG` for the linear (n = 1), subluminal
    modified dispersion relation. `E` is the photon energy and `E_QG` the
    quantum-gravity energy scale (both in the same units). At `E = 0`, or in the
    limit `E_QG → ∞`, this recovers `v = c` (exact Lorentz invariance). -/
noncomputable def livDispersion (E E_QG : ℝ) : ℝ := 1 - E / E_QG

/-- The modified dispersion is **subluminal**: for non-negative photon energy and
    positive QG scale, `v(E)/c ≤ 1`. -/
theorem livDispersion_le_one (E E_QG : ℝ) (hE : 0 ≤ E) (hQ : 0 < E_QG) :
    livDispersion E E_QG ≤ 1 := by
  unfold livDispersion
  have hdiv : 0 ≤ E / E_QG := div_nonneg hE (le_of_lt hQ)
  linarith

/-- The **exact fractional deviation** from the speed of light is `E / E_QG`:
    `1 - v(E)/c = E/E_QG`. This is the quantity bounded by the GRB time-lag
    constraint — a measured upper bound on the deviation is a lower bound on
    `E_QG`. -/
theorem livDispersion_deviation (E E_QG : ℝ) :
    1 - livDispersion E E_QG = E / E_QG := by
  unfold livDispersion; ring

/-- **Lorentz invariance is recovered at zero energy**: `v(0)/c = 1`. Low-energy
    photons travel at exactly `c`, regardless of the QG scale. -/
theorem livDispersion_recovers_at_zero_energy (E_QG : ℝ) :
    livDispersion 0 E_QG = 1 := by
  unfold livDispersion; simp

/-- **Lorentz invariance is recovered as `E_QG → ∞`** (monotone form): the
    fractional deviation from `c` is *antitone* in the QG scale — a larger
    `E_QG` gives a velocity closer to `c`. Concretely, for `E_QG1 ≤ E_QG2`,
    the deviation at `E_QG2` is no larger than at `E_QG1`. -/
theorem livDispersion_deviation_antitone (E E_QG1 E_QG2 : ℝ)
    (hE : 0 ≤ E) (h1 : 0 < E_QG1) (h12 : E_QG1 ≤ E_QG2) :
    1 - livDispersion E E_QG2 ≤ 1 - livDispersion E E_QG1 := by
  rw [livDispersion_deviation, livDispersion_deviation]
  gcongr

/-! ## GRB 221009A Measurements -/

/-- **GRB 221009A highest-energy afterglow photon** (LHAASO KM2A 2023): the
    refined maximum photon energy ~13 TeV from the BOAT at redshift z = 0.151
    (Sci. Adv. 9, eadj2778). The initial preliminary estimate of ~18 TeV
    (GCN Circular 32677, Oct 2022) was superseded by this calibrated KM2A
    analysis. The value is a cited literal (ASSERTED from the source), not
    derived in-repo. Flip test: a future LHAASO energy-scale recalibration
    moving the maximum, or a digit slip, breaks the source/value agreement;
    the pinned DOI makes wrong-journal drift detectable. -/
def grb221009a_photon_energy : Measurement where
  experimentName := "GRB 221009A highest-energy afterglow photon (LHAASO KM2A)"
  source := "LHAASO Collaboration, Sci. Adv. 9, eadj2778 (2023)"
  doi := "10.1126/sciadv.adj2778"
  year := 2023
  value := 13 -- TeV (refined KM2A maximum; supersedes preliminary ~18 TeV of GCN 32677)
  uncertainty := 2
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **GRB 221009A claimed highest-energy photon** (~251 TeV; Carpet-2 / LHAASO
    reports, contested). The ultra-high-energy event whose tension with
    conventional gamma-ray propagation has itself been read as possible LIV
    evidence — we treat it as contested, encoding only the energy.

    **CITATION DEFECT (s921, owner decision pending):** the DOI this row
    carried until s921 (`10.1126/science.adg9328`, LHAASO's Science afterglow
    paper) contains no 251 TeV photon. The claim originates in Carpet-2's
    Astronomer's Telegram 15669 (Oct 2022), which has no DOI and was not
    itself read by the s921 research agent; the event is contested. Number
    kept; `doi` left empty rather than pointed at a paper that does not carry
    the claim. Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`livDispersion_deviation` row, caveat 2). -/
def grb221009a_photon_energy_high : Measurement where
  experimentName := "GRB 221009A claimed ~251 TeV photon (contested)"
  source := "Carpet-2 Collaboration, ATel 15669 (2022), contested"
  doi := ""
  year := 2022
  value := 251 -- TeV
  uncertainty := 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **GRB 221009A energy-dependent time-lag bound**: no resolved energy-dependent
    arrival-time delay at the ~1 s level, encoded as `0 ± 1 s`. The non-detection
    of a lag is what converts into a lower bound on `E_QG`.

    **CITATION DEFECT (s921, owner decision pending):** re-pointed from
    Science adg9328 (the afterglow paper, which carries no time-lag statement)
    to LHAASO's LIV paper, PRL 133, 071501 (2024) — the analysis that actually
    bounds the energy-dependent lag. The `0 ± 1 s` literal is this file's
    encoding of "no resolved lag at the ~1 s level", not a number printed in
    that paper's abstract (the s921 research agent read the abstract only:
    E_QG limits transcribed, lag level not). Numbers kept. Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`livDispersion_deviation` row, caveat 1). -/
def grb221009a_time_lag_bound : Measurement where
  experimentName := "GRB 221009A energy-dependent time-lag bound"
  source := "LHAASO Collaboration, Phys. Rev. Lett. 133, 071501 (2024)"
  doi := "10.1103/PhysRevLett.133.071501"
  year := 2024
  value := 0 -- s (no resolved lag)
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-- **Linear QG energy-scale lower bound** from GRB 221009A:
    `E_QG ≳ 1.2×10^19 GeV`, i.e. at or above the Planck mass. Encoded in units
    of `10^18 GeV`, so the central value `12` corresponds to `1.2×10^19 GeV`.
    This is a one-sided constraint; the encoded `uncertainty = 0` records the
    bound value itself (the physical statement is `E_QG ≥` this).

    **VALUE DEFECT (s921, owner decision pending):** the row is re-sourced
    (from Science adg9328, which carries no LIV bound) to LHAASO's LIV paper,
    PRL 133, 071501 (2024), whose 95 % CL linear limit is
    `E_QG,1 > 10 E_Pl ≈ 1.22×10^20 GeV` (`122` in this row's `10^18 GeV`
    unit). The encoded `12` (`1.2×10^19 GeV`) is ten times weaker — true as a
    lower bound, but printed in no paper the ledger resolved. A faithful
    re-encoding also moves the `liv_deviation_at_grb_bound_exact` lock, so the
    number is kept pending the owner decision. Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`livDispersion_deviation` and `liv_deviation_at_grb_bound_exact` rows). -/
def eqg_lower_bound_linear : Measurement where
  experimentName := "Linear QG energy scale lower bound E_QG (GRB 221009A)"
  source := "LHAASO Collaboration, Phys. Rev. Lett. 133, 071501 (2024)"
  doi := "10.1103/PhysRevLett.133.071501"
  year := 2024
  value := 12 -- × 10^18 GeV ≈ Planck mass
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.energy

/-! ## Value / sanity theorems -/

/-- The derived E_QG lower bound is at the Planck scale: ≥ 10 × 10^18 GeV
    (i.e. ≥ 10^19 GeV). -/
theorem eqg_bound_at_planck_scale :
    (eqg_lower_bound_linear.value : ℝ) ≥ 10 := by
  norm_num [eqg_lower_bound_linear]

/-- The GRB photon energies are positive. -/
theorem grb_photon_energies_positive :
    (0 : ℝ) < (grb221009a_photon_energy.value : ℝ) ∧
    (0 : ℝ) < (grb221009a_photon_energy_high.value : ℝ) := by
  constructor
  · norm_num [grb221009a_photon_energy]
  · norm_num [grb221009a_photon_energy_high]

/-- **Exact LIV fractional deviation at the encoded GRB-bound point.** At the
    encoded photon energy `E = 13 TeV = 13×10^3 GeV`
    (`grb221009a_photon_energy.value`; node unit is TeV — the `10^3` TeV→GeV
    factor is ASSERTED here, since `Measurement` records units only in prose)
    and the encoded linear QG lower bound `E_QG = 12×10^18 GeV`
    (`eqg_lower_bound_linear.value`; node unit is `10^18 GeV` — the `10^18`
    factor likewise ASSERTED), the fractional speed deficit is exactly
    `1 - v/c = E/E_QG = 13/(12×10^15) ≈ 1.083×10⁻¹⁵`.
    DERIVED: the identity `1 - v/c = E/E_QG` (kernel-proved
    `livDispersion_deviation`) and the exact rational arithmetic.
    ASSERTED: the two unit-conversion powers of ten.
    CITED: the photon energy to LHAASO KM2A (Sci. Adv. 9, eadj2778) and the
    E_QG bound to LHAASO's LIV paper (PRL 133, 071501), via the two nodes —
    noting (s921) that the encoded E_QG literal is ten times weaker than that
    paper's 10 E_Pl; the lock is deliberately left at the encoded literal
    pending the owner decision (see `eqg_lower_bound_linear`).
    This quantifies the photon-sector constraint (it does NOT touch the
    gravity-sector companion theorem). NOTE (spec deviation, documented): the
    pass-28 verifier computed the lock RHS as `15/10^16` at the then-encoded
    preliminary `18 TeV`; the same pass corrected that literal to the refined
    KM2A `13 TeV` (see `grb221009a_photon_energy`), so the lock lands at the
    corrected node value — the statement form is unchanged. Flip test: any
    drift in either node literal — e.g. an E_QG revision from a newer LIV
    analysis, or a photon-energy recalibration — falsifies this equality and
    fails the build. -/
theorem liv_deviation_at_grb_bound_exact :
    1 - livDispersion ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18) = 13 / (12 * 10 ^ 15) := by
  rw [livDispersion_deviation]
  norm_num [grb221009a_photon_energy, eqg_lower_bound_linear]

/-! ## TestablePrediction: the E_QG lower bound -/

/-- Phantom type for the E_QG lower-bound constraint. -/
inductive EQGLowerBoundTest : Type

/-- The linear QG scale lower bound (12 × 10^18 GeV) lies in the
    Planck-scale-or-above window `[1, 1000]` (in 10^18 GeV; upper edge
    instrumental). -/
noncomputable instance : TestablePrediction EQGLowerBoundTest where
  theoreticalBound := Set.Icc 1 1000
  measurement := eqg_lower_bound_linear

/-- Consistency: the E_QG lower bound `12 ± 0 ∈ [1, 1000]`. -/
theorem eqgLowerBoundTest_consistent :
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) := by
  change eqg_lower_bound_linear.consistentWith (Set.Icc 1 1000)
  apply Measurement.consistentWith_Icc
  · norm_num [eqg_lower_bound_linear]
  · norm_num [eqg_lower_bound_linear]

/-! ## TestablePrediction: the three remaining @experiment nodes (pass 28)

Until pass 28 the three photon/lag nodes carried `pass: true` in the
@experiment YAML backed only by the `eqg_lower_bound_linear` instance's
sibling — no kernel proof. The three instances below convert each
asserted `pass: true` into a kernel-proved band containment. All three
bounds are ASSERTED observational/analysis windows copied verbatim from
the committed `theory_bound` literals — nothing here is derived. -/

/-- Phantom type for the LHAASO GRB 221009A photon-energy check. -/
inductive GRBPhotonEnergyTest : Type

/-- The LHAASO KM2A highest-energy afterglow photon (13 ± 2 TeV) lies in the
    LHAASO TeV-band window `[0.2, 300]` TeV. Both edges are
    instrumental/observational (lower: LHAASO detection threshold; upper: the
    contested ~300 TeV Carpet event) — ASSERTED from the cited LHAASO KM2A
    2023 report (Sci. Adv. 9, eadj2778), not derived. Kernel backing for the
    `pass: true` on the `grb221009a_photon_energy` @experiment node.
    Flip test: a value drift below 2.2 TeV or above 298 TeV, or an
    uncertainty inflation past 12.8 TeV, breaks containment. -/
noncomputable instance : TestablePrediction GRBPhotonEnergyTest where
  theoreticalBound := Set.Icc 0.2 300
  measurement := grb221009a_photon_energy

/-- Consistency: `13 ± 2` gives `[11, 15] ⊆ [0.2, 300]`. -/
theorem grbPhotonEnergyTest_consistent :
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) := by
  change grb221009a_photon_energy.consistentWith (Set.Icc 0.2 300)
  apply Measurement.consistentWith_Icc
  · norm_num [grb221009a_photon_energy]
  · norm_num [grb221009a_photon_energy]

/-- Phantom type for the contested ~251 TeV photon-energy check. -/
inductive GRBPhotonEnergyHighTest : Type

/-- The contested Carpet-2 ~251 ± 10 TeV event lies in the ultra-high-energy
    window `[10, 400]` TeV (ASSERTED observational window from the committed
    @experiment node). The DETECTION itself is contested — this theorem
    checks only band containment of the reported energy, not its reality;
    containment is not endorsement. Flip test: a value revision below
    20 TeV or above 390 TeV (e.g. a Carpet reanalysis), or an uncertainty
    inflation past 149 TeV, breaks containment. -/
noncomputable instance : TestablePrediction GRBPhotonEnergyHighTest where
  theoreticalBound := Set.Icc 10 400
  measurement := grb221009a_photon_energy_high

/-- Consistency: `251 ± 10` gives `[241, 261] ⊆ [10, 400]`. -/
theorem grbPhotonEnergyHighTest_consistent :
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  change grb221009a_photon_energy_high.consistentWith (Set.Icc 10 400)
  apply Measurement.consistentWith_Icc
  · norm_num [grb221009a_photon_energy_high]
  · norm_num [grb221009a_photon_energy_high]

/-- Phantom type for the energy-dependent time-lag non-detection check. -/
inductive GRBTimeLagBoundTest : Type

/-- The `0 ± 1 s` no-resolved-lag bound lies in the `[-2, 2]` s window
    (ASSERTED analysis window; only 2× the uncertainty — the tightest of
    the three checks). Flip test: uncertainty inflation past 2 s, or any
    nonzero central lag `|Δt| > 1 s` in a future LIV analysis, breaks
    containment. -/
noncomputable instance : TestablePrediction GRBTimeLagBoundTest where
  theoreticalBound := Set.Icc (-2) 2
  measurement := grb221009a_time_lag_bound

/-- Consistency: `0 ± 1` gives `[-1, 1] ⊆ [-2, 2]`. -/
theorem grbTimeLagBoundTest_consistent :
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  change grb221009a_time_lag_bound.consistentWith (Set.Icc (-2) 2)
  apply Measurement.consistentWith_Icc
  · norm_num [grb221009a_time_lag_bound]
  · norm_num [grb221009a_time_lag_bound]

/-! ## Popper falsifier -/

/-- **Popper-style falsifier for subluminal LIV.** The subluminal modified
    dispersion predicts `v(E)/c ≤ 1` for every physical photon. If a theory `T`
    implied that GRB 221009A's photons travelled *superluminally*
    (`livDispersion E E_QG > 1`) at physical `E, E_QG`, that would contradict
    the subluminal bound and refute `T`. This makes the linear-LIV form a
    genuine Popperian test. -/
theorem liv_falsifier_superluminal (T : Prop) (E E_QG : ℝ)
    (hE : 0 ≤ E) (hQ : 0 < E_QG)
    (hT : T → livDispersion E E_QG > 1) :
    ¬ T := by
  intro ht
  have h := hT ht
  have hle := livDispersion_le_one E E_QG hE hQ
  linarith

/-! ## Cross-reference: photon sector vs gravity sector -/

/-- **Cross-reference: the photon-sector Lorentz test and the gravity-sector
    Lorentz test are companions.** GRB 221009A bounds Lorentz violation in the
    *photon* dispersion relation; GW170817 (`speed_of_gravity`) bounds it in the
    *gravity* sector, finding `c_g = c` exactly. Both probe the same causal
    structure. Reuses `gravity_speed_equals_c` from `GravitationalWaveTest`. -/
theorem liv_photon_sector_companion_to_gravity_sector :
    (speed_of_gravity.value : ℝ) = 1 :=
  gravity_speed_equals_c

/-! ## Type checks -/

#check livDispersion
#check livDispersion_le_one
#check livDispersion_deviation
#check livDispersion_recovers_at_zero_energy
#check livDispersion_deviation_antitone
#check grb221009a_photon_energy
#check grb221009a_photon_energy_high
#check grb221009a_time_lag_bound
#check eqg_lower_bound_linear
#check eqg_bound_at_planck_scale
#check grb_photon_energies_positive
#check liv_deviation_at_grb_bound_exact
#check EQGLowerBoundTest
#check eqgLowerBoundTest_consistent
#check GRBPhotonEnergyTest
#check grbPhotonEnergyTest_consistent
#check GRBPhotonEnergyHighTest
#check grbPhotonEnergyHighTest_consistent
#check GRBTimeLagBoundTest
#check grbTimeLagBoundTest_consistent
#check liv_falsifier_superluminal
#check liv_photon_sector_companion_to_gravity_sector

/-! ## First-principles LIV velocity-deficit and time-of-flight delay derivations -/

/-- Linear Lorentz-invariance-violating photon time-of-flight delay
    `Δt = (1 - v(E)/c) · (L / c) = (E / E_QG) · (L / c)` accumulated over a
    light-travel time `L_over_c = L / c`. -/
noncomputable def livTimeDelay (E E_QG L_over_c : ℝ) : ℝ :=
  (1 - livDispersion E E_QG) * L_over_c

/-- Across every photon energy `E_TeV ∈ grb221009a_photon_energy.interval`
    (`[11, 15]` TeV) and every quantum-gravity scale
    `E_QG_18 ≥ eqg_lower_bound_linear.value` (`≥ 12` in `10^18 GeV`), the
    fractional speed deficit `1 - livDispersion (E_TeV · 10³) (E_QG_18 · 10¹⁸)`
    lies in `[0, 5 / (4 · 10¹⁵)]`, matches `13 / (12 · 10¹⁵)` at the central
    measurement values, and both `GRBPhotonEnergyTest` and `EQGLowerBoundTest`
    are consistent. -/
theorem liv_grb221009a_velocity_deficit_matches_derived :
    1 - livDispersion ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18) = 13 / (12 * 10 ^ 15) ∧
    (∀ E_TeV E_QG_18 : ℝ,
      E_TeV ∈ grb221009a_photon_energy.interval →
      (eqg_lower_bound_linear.value : ℝ) ≤ E_QG_18 →
      1 - livDispersion (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18) ∈
        Set.Icc (0 : ℝ) (5 / (4 * 10 ^ 15))) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) := by
  refine ⟨liv_deviation_at_grb_bound_exact, ?_,
    grbPhotonEnergyTest_consistent, eqgLowerBoundTest_consistent⟩
  intro E_TeV E_QG_18 hE hQ
  rw [Measurement.interval, Set.mem_Icc] at hE
  simp only [grb221009a_photon_energy] at hE
  simp only [eqg_lower_bound_linear] at hQ
  norm_num at hE hQ
  rw [livDispersion_deviation, Set.mem_Icc]
  have hQ_pos : (0 : ℝ) < E_QG_18 * 10 ^ 18 := by nlinarith
  have hE_nn : (0 : ℝ) ≤ E_TeV * 10 ^ 3 := by nlinarith
  refine ⟨div_nonneg hE_nn hQ_pos.le, ?_⟩
  rw [div_le_iff₀ hQ_pos]
  nlinarith

/-- For any photon energy `E_TeV ∈ grb221009a_photon_energy.interval`
    (`[11, 15]` TeV), quantum-gravity scale
    `E_QG_18 ≥ eqg_lower_bound_linear.value` (`≥ 12` in `10^18 GeV`), and
    light-travel time `0 ≤ L_over_c ≤ 8 · 10¹⁴` s, the linear-LIV arrival-time
    delay `livTimeDelay (E_TeV · 10³) (E_QG_18 · 10¹⁸) L_over_c` lies inside the
    observed no-lag interval `grb221009a_time_lag_bound.interval` (`[-1, 1]` s),
    vanishes at zero photon energy, and `GRBTimeLagBoundTest` is consistent. -/
theorem liv_grb221009a_time_delay_matches_derived :
    (∀ E_QG L_over_c : ℝ, livTimeDelay 0 E_QG L_over_c = 0) ∧
    (∀ E_TeV E_QG_18 L_over_c : ℝ,
      E_TeV ∈ grb221009a_photon_energy.interval →
      (eqg_lower_bound_linear.value : ℝ) ≤ E_QG_18 →
      L_over_c ∈ Set.Icc (0 : ℝ) (8 * 10 ^ 14) →
      livTimeDelay (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18) L_over_c ∈
        grb221009a_time_lag_bound.interval) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, grbTimeLagBoundTest_consistent⟩
  · intro E_QG L_over_c
    unfold livTimeDelay
    rw [livDispersion_recovers_at_zero_energy]
    ring
  · intro E_TeV E_QG_18 L_over_c hE hQ hL
    have hdef := (liv_grb221009a_velocity_deficit_matches_derived.2.1 E_TeV E_QG_18 hE hQ)
    rw [Set.mem_Icc] at hdef hL
    rw [Measurement.interval, Set.mem_Icc]
    simp only [grb221009a_time_lag_bound]
    have hnn : (0 : ℝ) ≤ livTimeDelay (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18) L_over_c :=
      mul_nonneg hdef.1 hL.1
    have hup : livTimeDelay (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18) L_over_c ≤ 1 := by
      calc livTimeDelay (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18) L_over_c
        _ ≤ (5 / (4 * 10 ^ 15 : ℝ)) * (8 * 10 ^ 14) := mul_le_mul hdef.2 hL.2 hL.1 (by norm_num)
        _ = 1 := by norm_num
    have hlo : ((0 : ℚ) : ℝ) - ((1 : ℚ) : ℝ) = -1 := by norm_num
    have hhi : ((0 : ℚ) : ℝ) + ((1 : ℚ) : ℝ) = 1 := by norm_num
    exact ⟨by linarith, by linarith⟩

/-- Inverse time-of-flight LIV relation `E_QG = E · (L / c) / Δt` giving the
    quantum-gravity energy scale implied by a photon energy `E`, light-travel
    time `L_over_c = L / c`, and maximum arrival-time lag `delta_t`. -/
noncomputable def lv_grb_w5_eqgLowerBoundFromLag (E delta_t L_over_c : ℝ) : ℝ :=
  E * L_over_c / delta_t

/-- Fractional velocity deficit `1 - v(E)/c = 1 - livDispersion (E_TeV · 10³) (E_QG_18 · 10¹⁸)`
    for a photon of energy `E_TeV` (in TeV) and linear LIV scale `E_QG_18` (in `10¹⁸` GeV). -/
noncomputable def lv_grb_w5_highEnergyVelocityDeficit (E_TeV E_QG_18 : ℝ) : ℝ :=
  1 - livDispersion (E_TeV * 10 ^ 3) (E_QG_18 * 10 ^ 18)

/-- Across the LHAASO 1σ photon-energy interval `grb221009a_photon_energy.interval`
    (`[11, 15]` TeV) at unit lag `Δt = 1` s (`grb221009a_time_lag_bound.uncertainty`)
    and cosmological baseline `L / c = 10¹⁵` s, the inverted quantum-gravity scale
    `lv_grb_w5_eqgLowerBoundFromLag (E_TeV · 10³) 1 (10¹⁵)` lies in
    `[11 · 10¹⁸, 15 · 10¹⁸]` GeV (enclosing `eqg_lower_bound_linear.value · 10¹⁸ = 12 · 10¹⁸` GeV),
    with `EQGLowerBoundTest` and `GRBTimeLagBoundTest` consistent. -/
theorem lv_grb_w5_eqg_inversion_matches_derived :
    lv_grb_w5_eqgLowerBoundFromLag
        ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        (grb221009a_time_lag_bound.uncertainty : ℝ) (10 ^ 15) = 13 * 10 ^ 18 ∧
    (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18 ∈
      Set.Icc (11 * 10 ^ 18 : ℝ) (15 * 10 ^ 18) ∧
    (∀ E_TeV ∈ grb221009a_photon_energy.interval,
      lv_grb_w5_eqgLowerBoundFromLag (E_TeV * 10 ^ 3)
        (grb221009a_time_lag_bound.uncertainty : ℝ) (10 ^ 15) ∈
        Set.Icc (11 * 10 ^ 18 : ℝ) (15 * 10 ^ 18)) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · unfold lv_grb_w5_eqgLowerBoundFromLag
    simp [grb221009a_photon_energy, grb221009a_time_lag_bound]
    norm_num
  · simp [eqg_lower_bound_linear]
    norm_num
  · intro E_TeV hE
    rw [Measurement.interval, Set.mem_Icc] at hE
    simp only [grb221009a_photon_energy] at hE
    unfold lv_grb_w5_eqgLowerBoundFromLag
    simp only [grb221009a_time_lag_bound]
    rw [Set.mem_Icc]
    push_cast at hE ⊢
    constructor <;> linarith [hE.1, hE.2]

/-- Across the Carpet-2 high-energy interval `grb221009a_photon_energy_high.interval`
    (`[241, 261]` TeV) and every `E_QG_18 ≥ eqg_lower_bound_linear.value` (`12`),
    the fractional velocity deficit `lv_grb_w5_highEnergyVelocityDeficit E_TeV E_QG_18`
    equals `251 / (12 · 10¹⁵)` at the central values and lies in
    `[0, 87 / (4 · 10¹⁵)]`, with `GRBPhotonEnergyHighTest` and `EQGLowerBoundTest`
    consistent. -/
theorem lv_grb_w5_high_energy_velocity_deficit_matches_derived :
    lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy_high.value : ℝ)
        (eqg_lower_bound_linear.value : ℝ) = 251 / (12 * 10 ^ 15) ∧
    (∀ E_TeV E_QG_18 : ℝ,
      E_TeV ∈ grb221009a_photon_energy_high.interval →
      (eqg_lower_bound_linear.value : ℝ) ≤ E_QG_18 →
      lv_grb_w5_highEnergyVelocityDeficit E_TeV E_QG_18 ∈
        Set.Icc (0 : ℝ) (87 / (4 * 10 ^ 15))) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) := by
  refine ⟨?_, ?_, grbPhotonEnergyHighTest_consistent, eqgLowerBoundTest_consistent⟩
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    norm_num
  · intro E_TeV E_QG_18 hE hQ
    rw [Measurement.interval, Set.mem_Icc] at hE
    simp only [grb221009a_photon_energy_high] at hE
    simp only [eqg_lower_bound_linear] at hQ
    norm_num at hE hQ
    unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation, Set.mem_Icc]
    have hQ_pos : (0 : ℝ) < E_QG_18 * 10 ^ 18 := by nlinarith
    have hE_nn : (0 : ℝ) ≤ E_TeV * 10 ^ 3 := by nlinarith
    refine ⟨div_nonneg hE_nn hQ_pos.le, ?_⟩
    rw [div_le_iff₀ hQ_pos]
    nlinarith

example : lv_grb_w5_eqgLowerBoundFromLag (13 * 10 ^ 3) 1 (10 ^ 15) = 13 * 10 ^ 18 := by
  unfold lv_grb_w5_eqgLowerBoundFromLag; norm_num

#check livTimeDelay
#check lv_grb_w5_eqgLowerBoundFromLag
#check lv_grb_w5_highEnergyVelocityDeficit
#check liv_grb221009a_velocity_deficit_matches_derived
#check liv_grb221009a_time_delay_matches_derived
#check lv_grb_w5_eqg_inversion_matches_derived
#check lv_grb_w5_high_energy_velocity_deficit_matches_derived

assert_pure_kernel liv_grb221009a_velocity_deficit_matches_derived
assert_pure_kernel liv_grb221009a_time_delay_matches_derived
assert_pure_kernel lv_grb_w5_eqg_inversion_matches_derived
assert_pure_kernel lv_grb_w5_high_energy_velocity_deficit_matches_derived

/-- Differential arrival-time lag `Δt(E_hi, E_lo) = livTimeDelay E_hi E_QG L_over_c - livTimeDelay E_lo E_QG L_over_c`
    between two simultaneously emitted photons of energies `E_hi` and `E_lo`. -/
noncomputable def lv_grb_s988_differentialTimeDelay (E_hi E_lo E_QG L_over_c : ℝ) : ℝ :=
  livTimeDelay E_hi E_QG L_over_c - livTimeDelay E_lo E_QG L_over_c

/-- **Derived two-photon differential LIV time-delay and Carpet-vs-KM2A deficit gap lock.**
    Proves the exact differential time-of-flight identity
    `lv_grb_s988_differentialTimeDelay E_hi E_lo E_QG L_over_c = ((E_hi - E_lo) / E_QG) * L_over_c`,
    computes the exact fractional speed-deficit gap `119 / (6 · 10¹⁵)` between
    the Carpet-2 251 TeV channel (`grb221009a_photon_energy_high`) and the LHAASO
    KM2A 13 TeV channel (`grb221009a_photon_energy`) at `eqg_lower_bound_linear`,
    and proves strict deficit separation across their 1σ intervals, alongside
    `GRBPhotonEnergyTest` and `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s988_differential_channel_lag_matches_derived :
    (∀ E_hi E_lo E_QG L_over_c : ℝ,
      lv_grb_s988_differentialTimeDelay E_hi E_lo E_QG L_over_c =
        ((E_hi - E_lo) / E_QG) * L_over_c) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy_high.value : ℝ)
        (eqg_lower_bound_linear.value : ℝ) -
      lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy.value : ℝ)
        (eqg_lower_bound_linear.value : ℝ) = 119 / (6 * 10 ^ 15) ∧
    (∀ E_lo ∈ grb221009a_photon_energy.interval,
      ∀ E_hi ∈ grb221009a_photon_energy_high.interval,
        lv_grb_w5_highEnergyVelocityDeficit E_lo (eqg_lower_bound_linear.value : ℝ) <
        lv_grb_w5_highEnergyVelocityDeficit E_hi (eqg_lower_bound_linear.value : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro E_hi E_lo E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay livDispersion
    ring
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation, livDispersion_deviation]
    simp [grb221009a_photon_energy_high, grb221009a_photon_energy, eqg_lower_bound_linear]
    norm_num
  · intro E_lo hlo E_hi hhi
    rw [Measurement.interval, Set.mem_Icc] at hlo hhi
    simp only [grb221009a_photon_energy] at hlo
    simp only [grb221009a_photon_energy_high] at hhi
    unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [eqg_lower_bound_linear]
    push_cast at hlo hhi ⊢
    linarith [hlo.2, hhi.1]

/-- **Derived `10 E_Pl` LHAASO scale decimation and high-energy time-lag enclosure lock.**
    Proves that scaling the quantum-gravity energy scale by a factor of `10`
    (`E_QG → 10 E_QG`, matching LHAASO PRL 133, 071501's `E_QG,1 > 10 E_Pl`)
    divides `livTimeDelay` by `10`, evaluates the KM2A and Carpet-2 velocity
    deficits at `10 * eqg_lower_bound_linear.value = 120` (`× 10¹⁸` GeV, inside
    `EQGLowerBoundTest`'s `[1, 1000]` window), and proves that across the entire
    Carpet-2 `[241, 261]` TeV interval and baseline `L / c ∈ [0, 4 · 10¹⁴]` s the
    arrival-time delay lies inside `grb221009a_time_lag_bound.interval` (`[-1, 1]` s),
    alongside `EQGLowerBoundTest` and `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s988_ten_planck_lhaaso_scale_comparison_matches_derived :
    (∀ E E_QG L_over_c : ℝ,
      livTimeDelay E (10 * E_QG) L_over_c = (1 / 10) * livTimeDelay E E_QG L_over_c) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy.value : ℝ)
        (10 * (eqg_lower_bound_linear.value : ℝ)) = 13 / (12 * 10 ^ 16) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy_high.value : ℝ)
        (10 * (eqg_lower_bound_linear.value : ℝ)) = 251 / (12 * 10 ^ 16) ∧
    (10 * (eqg_lower_bound_linear.value : ℝ)) ∈
      TestablePrediction.theoreticalBound (alpha := EQGLowerBoundTest) ∧
    (∀ E_TeV ∈ grb221009a_photon_energy_high.interval,
      ∀ L_over_c ∈ Set.Icc (0 : ℝ) (4 * 10 ^ 14),
        livTimeDelay (E_TeV * 10 ^ 3)
          (10 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18) L_over_c ∈
          grb221009a_time_lag_bound.interval) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · intro E E_QG L_over_c
    unfold livTimeDelay livDispersion
    ring
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp [grb221009a_photon_energy, eqg_lower_bound_linear]
    norm_num
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    norm_num
  · change (10 * (eqg_lower_bound_linear.value : ℝ)) ∈ Set.Icc (1 : ℝ) 1000
    rw [Set.mem_Icc]
    simp [eqg_lower_bound_linear]
    norm_num
  · intro E_TeV hE L_over_c hL
    rw [Measurement.interval, Set.mem_Icc] at hE
    rw [Set.mem_Icc] at hL
    simp only [grb221009a_photon_energy_high] at hE
    rw [Measurement.interval, Set.mem_Icc]
    simp only [grb221009a_time_lag_bound, eqg_lower_bound_linear]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    push_cast at hE ⊢
    constructor <;> nlinarith [hE.1, hE.2, hL.1, hL.2]

#check lv_grb_s988_differentialTimeDelay
#check lv_grb_s988_differential_channel_lag_matches_derived
#check lv_grb_s988_ten_planck_lhaaso_scale_comparison_matches_derived
assert_pure_kernel lv_grb_s988_differential_channel_lag_matches_derived
assert_pure_kernel lv_grb_s988_ten_planck_lhaaso_scale_comparison_matches_derived

/-! ## Wave 14 (s992): Three-channel LIV delay cocycle & 1σ lower-edge worst-case time lag -/

/-- **Derived three-channel LIV differential arrival-delay cocycle and Carpet-2/KM2A leverage lock.**
    Proves that `lv_grb_s988_differentialTimeDelay` satisfies the exact three-energy
    cocycle identity `Δt(E₃, E₂) + Δt(E₂, E₁) = Δt(E₃, E₁)` and antisymmetry
    `Δt(E₁, E₂) = −Δt(E₂, E₁)`, shows that the ratio of Carpet-2 (`251` TeV) to
    LHAASO KM2A (`13` TeV) velocity deficits at `eqg_lower_bound_linear.value` equals
    the exact photon-energy ratio `251 / 13 ∈ [19.30, 19.31]`, and bundles
    `GRBPhotonEnergyTest` and `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s992_differential_delay_cocycle_and_energy_ratio_matches_derived :
    (∀ E₁ E₂ E₃ E_QG L_over_c : ℝ,
      lv_grb_s988_differentialTimeDelay E₃ E₂ E_QG L_over_c +
        lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L_over_c =
      lv_grb_s988_differentialTimeDelay E₃ E₁ E_QG L_over_c) ∧
    (∀ E₁ E₂ E_QG L_over_c : ℝ,
      lv_grb_s988_differentialTimeDelay E₁ E₂ E_QG L_over_c =
        -lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L_over_c) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy_high.value : ℝ)
        (eqg_lower_bound_linear.value : ℝ) /
      lv_grb_w5_highEnergyVelocityDeficit
        (grb221009a_photon_energy.value : ℝ)
        (eqg_lower_bound_linear.value : ℝ) =
      (grb221009a_photon_energy_high.value : ℝ) /
        (grb221009a_photon_energy.value : ℝ) ∧
    (grb221009a_photon_energy_high.value : ℝ) /
      (grb221009a_photon_energy.value : ℝ) ∈ Set.Icc (1930 / 100 : ℝ) (1931 / 100) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, ?_, grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro E₁ E₂ E₃ E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay
    ring
  · intro E₁ E₂ E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay
    ring
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, grb221009a_photon_energy, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    simp only [grb221009a_photon_energy_high, grb221009a_photon_energy]
    constructor <;> push_cast <;> norm_num

/-- **Derived 1σ upper photon-energy edge velocity deficits and reference baseline time-lag lock.**
    Evaluates the KM2A (`13 + 2 = 15` TeV) and Carpet-2 (`251 + 10 = 261` TeV) 1σ
    upper-edge velocity deficits at `eqg_lower_bound_linear.value = 12` (`× 10¹⁸` GeV),
    proves that at reference baseline `L / c = 2.4 × 10¹³` s (`24 * 10 ^ 12` s) the Carpet-2
    arrival delay equals `251 / 500 = 0.502` s (strictly inside
    `grb221009a_time_lag_bound.interval = [-1, 1]` s) and the differential Carpet-2
    minus KM2A delay equals `119 / 250 = 0.476` s (`∈ [0.47, 0.48]` s), alongside
    `EQGLowerBoundTest` and `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s992_eqg_lower_edge_worst_case_lag_matches_derived :
    lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy.value : ℝ) + grb221009a_photon_energy.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) =
      5 / (4 * 10 ^ 15) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy_high.value : ℝ) + grb221009a_photon_energy_high.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) =
      87 / (4 * 10 ^ 15) ∧
    livTimeDelay ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 251 / 500 ∧
    livTimeDelay ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ grb221009a_time_lag_bound.interval ∧
    lv_grb_s988_differentialTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (47 / 100 : ℝ) (48 / 100) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy, eqg_lower_bound_linear]
    push_cast
    norm_num
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num
  · rw [Set.mem_Icc]
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, grb221009a_photon_energy, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num

#check lv_grb_s992_differential_delay_cocycle_and_energy_ratio_matches_derived
#check lv_grb_s992_eqg_lower_edge_worst_case_lag_matches_derived
assert_pure_kernel lv_grb_s992_differential_delay_cocycle_and_energy_ratio_matches_derived
assert_pure_kernel lv_grb_s992_eqg_lower_edge_worst_case_lag_matches_derived

/-! ## Wave 19 (s997): Propagation-baseline linearity, `E_QG` 1σ lower-edge lag & 1σ energy-gap band -/

/-- **Derived cosmological-baseline linearity of `livTimeDelay` and 1σ upper-photon-energy (`261` TeV) lag lock.**
    Proves that `livTimeDelay` and `lv_grb_s988_differentialTimeDelay` are additive in the
    propagation time baseline `L₁ + L₂`, evaluates the Carpet-2 1σ upper-edge (`251 + 10 = 261` TeV)
    arrival delay at `eqg_lower_bound_linear.value = 12` (`× 10¹⁸` GeV) and reference baseline
    `24 × 10¹²` s to `261 / 500 = 0.522 ∈ [0.521, 0.523]` s, and proves that it remains inside
    `grb221009a_time_lag_bound.interval` (`[-1, 1]` s), alongside `EQGLowerBoundTest` and
    `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s997_baseline_linearity_and_eqg_lower_corner_lag_matches_derived :
    (∀ E E_QG L₁ L₂ : ℝ,
      livTimeDelay E E_QG (L₁ + L₂) =
        livTimeDelay E E_QG L₁ + livTimeDelay E E_QG L₂) ∧
    (∀ E₂ E₁ E_QG L₁ L₂ : ℝ,
      lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG (L₁ + L₂) =
        lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L₁ +
          lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L₂) ∧
    livTimeDelay
        (((grb221009a_photon_energy_high.value : ℝ) + grb221009a_photon_energy_high.uncertainty) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 261 / 500 ∧
    livTimeDelay
        (((grb221009a_photon_energy_high.value : ℝ) + grb221009a_photon_energy_high.uncertainty) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (521 / 1000 : ℝ) (523 / 1000) ∧
    livTimeDelay
        (((grb221009a_photon_energy_high.value : ℝ) + grb221009a_photon_energy_high.uncertainty) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ grb221009a_time_lag_bound.interval ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · intro E E_QG L₁ L₂
    unfold livTimeDelay
    ring
  · intro E₂ E₁ E_QG L₁ L₂
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay
    ring
  · unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num

/-- **Derived velocity-deficit linearity in photon-energy difference and 1σ two-detector lag band.**
    Proves that `lv_grb_w5_highEnergyVelocityDeficit E₂ E_QG − lv_grb_w5_highEnergyVelocityDeficit E₁ E_QG`
    equals `lv_grb_w5_highEnergyVelocityDeficit (E₂ − E₁) E_QG`, and proves that across the full
    1σ KM2A (`[11, 15]` TeV) and Carpet-2 (`[241, 261]` TeV) photon-energy intervals, the
    energy separation `E₂ − E₁` lies in `[226, 250]` TeV and the differential arrival delay
    at `eqg_lower_bound_linear.value = 12` (`× 10¹⁸` GeV) and `L / c = 24 × 10¹²` s lies in
    `[0.452, 0.500]` s, alongside `GRBPhotonEnergyTest` and `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s997_energy_uncertainty_band_differential_lag_matches_derived :
    (∀ E₂ E₁ E_QG : ℝ,
      lv_grb_w5_highEnergyVelocityDeficit E₂ E_QG -
        lv_grb_w5_highEnergyVelocityDeficit E₁ E_QG =
      lv_grb_w5_highEnergyVelocityDeficit (E₂ - E₁) E_QG) ∧
    (grb221009a_photon_energy_high.value : ℝ) -
      (grb221009a_photon_energy.value : ℝ) = 238 ∧
    (∀ E₁ ∈ grb221009a_photon_energy.interval,
      ∀ E₂ ∈ grb221009a_photon_energy_high.interval,
        E₂ - E₁ ∈ Set.Icc (226 : ℝ) 250 ∧
        lv_grb_s988_differentialTimeDelay
          (E₂ * 10 ^ 3) (E₁ * 10 ^ 3)
          ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
          (24 * 10 ^ 12) ∈ Set.Icc (452 / 1000 : ℝ) (500 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro E₂ E₁ E_QG
    unfold lv_grb_w5_highEnergyVelocityDeficit livDispersion
    ring
  · simp only [grb221009a_photon_energy_high, grb221009a_photon_energy]
    push_cast
    norm_num
  · intro E₁ hE₁ E₂ hE₂
    rw [Measurement.interval, Set.mem_Icc] at hE₁ hE₂
    simp only [grb221009a_photon_energy] at hE₁
    simp only [grb221009a_photon_energy_high] at hE₂
    push_cast at hE₁ hE₂
    refine ⟨?_, ?_⟩
    · rw [Set.mem_Icc]
      constructor <;> linarith [hE₁.1, hE₁.2, hE₂.1, hE₂.2]
    · rw [Set.mem_Icc]
      unfold lv_grb_s988_differentialTimeDelay livTimeDelay
      rw [livDispersion_deviation, livDispersion_deviation]
      simp only [eqg_lower_bound_linear]
      push_cast
      constructor <;> linarith [hE₁.1, hE₁.2, hE₂.1, hE₂.2]

#check lv_grb_s997_baseline_linearity_and_eqg_lower_corner_lag_matches_derived
#check lv_grb_s997_energy_uncertainty_band_differential_lag_matches_derived
assert_pure_kernel lv_grb_s997_baseline_linearity_and_eqg_lower_corner_lag_matches_derived
assert_pure_kernel lv_grb_s997_energy_uncertainty_band_differential_lag_matches_derived

/-! ## Wave 23 (s1001): Midpoint-energy dispersion/delay averaging & 1σ lower-edge photon deficits -/

/-- **Derived midpoint-energy averaging of `livDispersion`/`livTimeDelay` and `132` TeV lag lock.**
    Proves that the arithmetic mean of `livDispersion` (and of `livTimeDelay`) at energies
    `E₁, E₂` equals the evaluation at the midpoint energy `(E₁ + E₂) / 2`, evaluates the
    KM2A–Carpet-2 midpoint photon energy `(13 + 251) / 2 = 132` TeV and its arrival delay
    at `eqg_lower_bound_linear.value = 12` (`× 10¹⁸` GeV) and reference baseline `24 × 10¹²` s
    to `33 / 125 = 0.264 ∈ [0.263, 0.265]` s (inside `grb221009a_time_lag_bound.interval`),
    alongside `GRBPhotonEnergyTest` and `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s1001_dispersion_average_and_midpoint_energy_lag_matches_derived :
    (∀ E₁ E₂ E_QG : ℝ,
      (livDispersion E₁ E_QG + livDispersion E₂ E_QG) / 2 =
        livDispersion ((E₁ + E₂) / 2) E_QG) ∧
    (∀ E₁ E₂ E_QG L_over_c : ℝ,
      (livTimeDelay E₁ E_QG L_over_c + livTimeDelay E₂ E_QG L_over_c) / 2 =
        livTimeDelay ((E₁ + E₂) / 2) E_QG L_over_c) ∧
    ((grb221009a_photon_energy.value : ℝ) +
      (grb221009a_photon_energy_high.value : ℝ)) / 2 = 132 ∧
    livTimeDelay
        ((((grb221009a_photon_energy.value : ℝ) +
          (grb221009a_photon_energy_high.value : ℝ)) / 2) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 33 / 125 ∧
    livTimeDelay
        ((((grb221009a_photon_energy.value : ℝ) +
          (grb221009a_photon_energy_high.value : ℝ)) / 2) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (263 / 1000 : ℝ) (265 / 1000) ∧
    livTimeDelay
        ((((grb221009a_photon_energy.value : ℝ) +
          (grb221009a_photon_energy_high.value : ℝ)) / 2) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ grb221009a_time_lag_bound.interval ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro E₁ E₂ E_QG
    unfold livDispersion
    ring
  · intro E₁ E₂ E_QG L_over_c
    unfold livTimeDelay livDispersion
    ring
  · simp only [grb221009a_photon_energy, grb221009a_photon_energy_high]
    push_cast
    norm_num
  · unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high,
               eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num

/-- **Derived 1σ lower-edge photon-energy velocity deficits (`11` TeV and `241` TeV) and midpoint band.**
    Proves the telescoping identity `livTimeDelay E₁ + differentialTimeDelay E₂ E₁ = livTimeDelay E₂`,
    evaluates the 1σ lower-edge velocity deficits for KM2A (`13 − 2 = 11` TeV) and Carpet-2
    (`251 − 10 = 241` TeV) at `eqg_lower_bound_linear.value = 12` along with their ratio
    `241 / 11 ∈ [21.90, 21.91]`, and proves that across all `E₁ ∈ grb221009a_photon_energy.interval`
    and `E₂ ∈ grb221009a_photon_energy_high.interval` the midpoint energy `(E₁ + E₂) / 2` lies in
    `[126, 138]` TeV, alongside `EQGLowerBoundTest` and `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s1001_lower_edge_photon_energy_deficits_and_lag_sum_matches_derived :
    (∀ E₂ E₁ E_QG L_over_c : ℝ,
      livTimeDelay E₁ E_QG L_over_c +
        lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L_over_c =
        livTimeDelay E₂ E_QG L_over_c) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy.value : ℝ) - grb221009a_photon_energy.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) =
      11 / (12 * 10 ^ 15) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy_high.value : ℝ) - grb221009a_photon_energy_high.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) =
      241 / (12 * 10 ^ 15) ∧
    lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy_high.value : ℝ) - grb221009a_photon_energy_high.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) /
      lv_grb_w5_highEnergyVelocityDeficit
        ((grb221009a_photon_energy.value : ℝ) - grb221009a_photon_energy.uncertainty)
        (eqg_lower_bound_linear.value : ℝ) ∈
      Set.Icc (2190 / 100 : ℝ) (2191 / 100) ∧
    (∀ E₁ ∈ grb221009a_photon_energy.interval,
      ∀ E₂ ∈ grb221009a_photon_energy_high.interval,
        (E₁ + E₂) / 2 ∈ Set.Icc (126 : ℝ) 138) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · intro E₂ E₁ E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay
    ring
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy, eqg_lower_bound_linear]
    push_cast
    norm_num
  · unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold lv_grb_w5_highEnergyVelocityDeficit
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, grb221009a_photon_energy, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · intro E₁ hE₁ E₂ hE₂
    rw [Measurement.interval, Set.mem_Icc] at hE₁ hE₂
    simp only [grb221009a_photon_energy] at hE₁
    simp only [grb221009a_photon_energy_high] at hE₂
    rw [Set.mem_Icc]
    push_cast at hE₁ hE₂
    constructor <;> linarith [hE₁.1, hE₁.2, hE₂.1, hE₂.2]

#check lv_grb_s1001_dispersion_average_and_midpoint_energy_lag_matches_derived
#check lv_grb_s1001_lower_edge_photon_energy_deficits_and_lag_sum_matches_derived
assert_pure_kernel lv_grb_s1001_dispersion_average_and_midpoint_energy_lag_matches_derived
assert_pure_kernel lv_grb_s1001_lower_edge_photon_energy_deficits_and_lag_sum_matches_derived

/-! ## Wave 27 (s1005): Convex energy interpolation, combined-channel lag sum & `E_QG` 1σ upper-edge suppression -/

/-- **Derived affine/convex energy interpolation of `livDispersion`/`livTimeDelay` and combined-channel lag lock.**
    Proves that `livDispersion` and `livTimeDelay` preserve arbitrary affine combinations
    `w E₁ + (1 − w) E₂` in photon energy, evaluates the combined KM2A + Carpet-2 photon energy
    `13 + 251 = 264` TeV and the sum of their arrival delays at `eqg_lower_bound_linear.value = 12`
    (`× 10¹⁸` GeV) and reference baseline `24 × 10¹²` s to `66 / 125 = 0.528 ∈ [0.527, 0.529]` s
    (inside `grb221009a_time_lag_bound.interval = [-1, 1]` s), alongside `GRBPhotonEnergyTest`
    and `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s1005_convex_energy_interpolation_and_quarter_span_lag_matches_derived :
    (∀ w E₁ E₂ E_QG : ℝ,
      livDispersion (w * E₁ + (1 - w) * E₂) E_QG =
        w * livDispersion E₁ E_QG + (1 - w) * livDispersion E₂ E_QG) ∧
    (∀ w E₁ E₂ E_QG L_over_c : ℝ,
      livTimeDelay (w * E₁ + (1 - w) * E₂) E_QG L_over_c =
        w * livTimeDelay E₁ E_QG L_over_c +
          (1 - w) * livTimeDelay E₂ E_QG L_over_c) ∧
    (grb221009a_photon_energy.value : ℝ) +
      (grb221009a_photon_energy_high.value : ℝ) = 264 ∧
    livTimeDelay ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) +
      livTimeDelay ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 66 / 125 ∧
    (livTimeDelay ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) +
      livTimeDelay ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12)) ∈ Set.Icc (527 / 1000 : ℝ) (529 / 1000) ∧
    (livTimeDelay ((grb221009a_photon_energy.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) +
      livTimeDelay ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12)) ∈ grb221009a_time_lag_bound.interval ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro w E₁ E₂ E_QG
    unfold livDispersion
    ring
  · intro w E₁ E₂ E_QG L_over_c
    unfold livTimeDelay livDispersion
    ring
  · simp only [grb221009a_photon_energy, grb221009a_photon_energy_high]
    push_cast
    norm_num
  · unfold livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [grb221009a_photon_energy, grb221009a_photon_energy_high,
               eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num

/-- **Derived doubled-`E_QG` (`24 × 10¹⁸` GeV) Carpet-2 lag halving (`251/1000` s) and combined-energy interval.**
    Proves that doubling the quantum-gravity energy scale `E_QG → 2 E_QG` halves `livTimeDelay`,
    evaluates the Carpet-2 (`251` TeV) arrival delay at `2 * eqg_lower_bound_linear.value = 24`
    (`× 10¹⁸` GeV) and reference baseline `24 × 10¹²` s to `251 / 1000 ∈ [0.250, 0.252]` s
    (inside `grb221009a_time_lag_bound.interval`), and shows that across all
    `E₁ ∈ grb221009a_photon_energy.interval` and `E₂ ∈ grb221009a_photon_energy_high.interval`
    the combined energy `E₁ + E₂` lies in `[252, 276]` TeV, alongside `EQGLowerBoundTest` and
    `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s1005_eqg_upper_edge_suppression_and_combined_energy_interval_matches_derived :
    (∀ E E_QG L_over_c : ℝ,
      livTimeDelay E (2 * E_QG) L_over_c = (1 / 2) * livTimeDelay E E_QG L_over_c) ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (2 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 251 / 1000 ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (2 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (250 / 1000 : ℝ) (252 / 1000) ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (2 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ grb221009a_time_lag_bound.interval ∧
    (∀ E₁ ∈ grb221009a_photon_energy.interval,
      ∀ E₂ ∈ grb221009a_photon_energy_high.interval,
        E₁ + E₂ ∈ Set.Icc (252 : ℝ) 276) ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · intro E E_QG L_over_c
    unfold livTimeDelay livDispersion
    ring
  · unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num
  · intro E₁ hE₁ E₂ hE₂
    rw [Measurement.interval, Set.mem_Icc] at hE₁ hE₂
    simp only [grb221009a_photon_energy] at hE₁
    simp only [grb221009a_photon_energy_high] at hE₂
    rw [Set.mem_Icc]
    push_cast at hE₁ hE₂
    constructor <;> linarith [hE₁.1, hE₁.2, hE₂.1, hE₂.2]

#check lv_grb_s1005_convex_energy_interpolation_and_quarter_span_lag_matches_derived
#check lv_grb_s1005_eqg_upper_edge_suppression_and_combined_energy_interval_matches_derived
assert_pure_kernel lv_grb_s1005_convex_energy_interpolation_and_quarter_span_lag_matches_derived
assert_pure_kernel lv_grb_s1005_eqg_upper_edge_suppression_and_combined_energy_interval_matches_derived

/-! ## Wave 31 (s1009): Fivefold-`E_QG` (`60 × 10¹⁸` GeV) lag suppression & interquartile photon-energy lag -/

/-- **Derived fivefold-`E_QG` (`60 × 10¹⁸` GeV) arrival-delay fifth-scaling (`251/2500` s) lock.**
    Proves that scaling the quantum-gravity energy scale by `5` (`E_QG → 5 E_QG`) scales both
    `livTimeDelay` and `lv_grb_s988_differentialTimeDelay` by `1 / 5`, evaluates the Carpet-2
    (`251` TeV) arrival delay at `5 * eqg_lower_bound_linear.value = 60` (`× 10¹⁸` GeV) and
    reference baseline `24 × 10¹²` s to `251 / 2500 = 0.1004 ∈ [0.100, 0.101]` s (strictly inside
    `grb221009a_time_lag_bound.interval = [-1, 1]` s), and bundles `EQGLowerBoundTest` and
    `GRBTimeLagBoundTest` consistency. -/
theorem lv_grb_s1009_five_eqg_scaling_matches_derived :
    (∀ E E_QG L_over_c : ℝ,
      livTimeDelay E (5 * E_QG) L_over_c = (1 / 5) * livTimeDelay E E_QG L_over_c) ∧
    (∀ E₂ E₁ E_QG L_over_c : ℝ,
      lv_grb_s988_differentialTimeDelay E₂ E₁ (5 * E_QG) L_over_c =
        (1 / 5) * lv_grb_s988_differentialTimeDelay E₂ E₁ E_QG L_over_c) ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (5 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 251 / 2500 ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (5 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (100 / 1000 : ℝ) (101 / 1000) ∧
    livTimeDelay
        ((grb221009a_photon_energy_high.value : ℝ) * 10 ^ 3)
        (5 * (eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ grb221009a_time_lag_bound.interval ∧
    TestablePrediction.isConsistent (alpha := EQGLowerBoundTest) ∧
    TestablePrediction.isConsistent (alpha := GRBTimeLagBoundTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, eqgLowerBoundTest_consistent, grbTimeLagBoundTest_consistent⟩
  · intro E E_QG L_over_c
    unfold livTimeDelay livDispersion
    ring
  · intro E₂ E₁ E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay livDispersion
    ring
  · unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    unfold livTimeDelay
    rw [livDispersion_deviation]
    simp only [grb221009a_photon_energy_high, eqg_lower_bound_linear, grb221009a_time_lag_bound]
    constructor <;> push_cast <;> norm_num

/-- **Derived differential-delay affine convexity and KM2A–Carpet-2 interquartile (`119` TeV) lag lock.**
    Proves that `lv_grb_s988_differentialTimeDelay` preserves affine combinations `w E₁ + (1 − w) E₂`
    in the upper photon energy, evaluates the KM2A–Carpet-2 first-quartile (`145 / 2` TeV) and
    third-quartile (`383 / 2` TeV) energies and their interquartile differential arrival delay
    `119 / 500 = 0.238 ∈ [0.237, 0.239]` s at `eqg_lower_bound_linear.value = 12` (`× 10¹⁸` GeV)
    and reference baseline `24 × 10¹²` s, and proves that across all
    `E₁ ∈ grb221009a_photon_energy.interval` and `E₂ ∈ grb221009a_photon_energy_high.interval`
    the half-span `(E₂ − E₁) / 2` lies in `[113, 125]` TeV, alongside `GRBPhotonEnergyTest` and
    `GRBPhotonEnergyHighTest` consistency. -/
theorem lv_grb_s1009_quartile_energy_matches_derived :
    (∀ w E₁ E₂ E₀ E_QG L_over_c : ℝ,
      lv_grb_s988_differentialTimeDelay (w * E₁ + (1 - w) * E₂) E₀ E_QG L_over_c =
        w * lv_grb_s988_differentialTimeDelay E₁ E₀ E_QG L_over_c +
          (1 - w) * lv_grb_s988_differentialTimeDelay E₂ E₀ E_QG L_over_c) ∧
    (3 * (grb221009a_photon_energy.value : ℝ) +
      (grb221009a_photon_energy_high.value : ℝ)) / 4 = 145 / 2 ∧
    ((grb221009a_photon_energy.value : ℝ) +
      3 * (grb221009a_photon_energy_high.value : ℝ)) / 4 = 383 / 2 ∧
    lv_grb_s988_differentialTimeDelay
        ((383 / 2 : ℝ) * 10 ^ 3)
        ((145 / 2 : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) = 119 / 500 ∧
    lv_grb_s988_differentialTimeDelay
        ((383 / 2 : ℝ) * 10 ^ 3)
        ((145 / 2 : ℝ) * 10 ^ 3)
        ((eqg_lower_bound_linear.value : ℝ) * 10 ^ 18)
        (24 * 10 ^ 12) ∈ Set.Icc (237 / 1000 : ℝ) (239 / 1000) ∧
    (∀ E₁ ∈ grb221009a_photon_energy.interval,
      ∀ E₂ ∈ grb221009a_photon_energy_high.interval,
        (E₂ - E₁) / 2 ∈ Set.Icc (113 : ℝ) 125) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := GRBPhotonEnergyHighTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    grbPhotonEnergyTest_consistent, grbPhotonEnergyHighTest_consistent⟩
  · intro w E₁ E₂ E₀ E_QG L_over_c
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay livDispersion
    ring
  · simp only [grb221009a_photon_energy, grb221009a_photon_energy_high]
    push_cast
    norm_num
  · simp only [grb221009a_photon_energy, grb221009a_photon_energy_high]
    push_cast
    norm_num
  · unfold lv_grb_s988_differentialTimeDelay livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [eqg_lower_bound_linear]
    push_cast
    norm_num
  · rw [Set.mem_Icc]
    unfold lv_grb_s988_differentialTimeDelay livTimeDelay
    rw [livDispersion_deviation, livDispersion_deviation]
    simp only [eqg_lower_bound_linear]
    constructor <;> push_cast <;> norm_num
  · intro E₁ hE₁ E₂ hE₂
    rw [Measurement.interval, Set.mem_Icc] at hE₁ hE₂
    simp only [grb221009a_photon_energy] at hE₁
    simp only [grb221009a_photon_energy_high] at hE₂
    rw [Set.mem_Icc]
    push_cast at hE₁ hE₂
    constructor <;> linarith [hE₁.1, hE₁.2, hE₂.1, hE₂.2]

#check lv_grb_s1009_five_eqg_scaling_matches_derived
#check lv_grb_s1009_quartile_energy_matches_derived
assert_pure_kernel lv_grb_s1009_five_eqg_scaling_matches_derived
assert_pure_kernel lv_grb_s1009_quartile_energy_matches_derived

/-! ## Sorry / axiom regression guards -/

assert_no_sorry livDispersion_le_one
assert_no_sorry livDispersion_deviation
assert_no_sorry livDispersion_deviation_antitone
assert_no_sorry liv_deviation_at_grb_bound_exact
assert_no_sorry eqgLowerBoundTest_consistent
assert_no_sorry grbPhotonEnergyTest_consistent
assert_no_sorry grbPhotonEnergyHighTest_consistent
assert_no_sorry grbTimeLagBoundTest_consistent
assert_no_sorry liv_falsifier_superluminal

end PhysProof
