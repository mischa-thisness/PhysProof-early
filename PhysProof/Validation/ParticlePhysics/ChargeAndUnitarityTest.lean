/- @dashboard
id: charge_and_unitarity_test
label: Charge Quantisation & CKM First-Row Unitarity — derived points 0 and 1
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, empirical_discharge, sm_gauge_group, cp_violation_test, neutrino_test
witness_level: intended
desc: Four Standard-Model predictions whose theory side is an exact derived point, tested against the sharpest data. (1) The free-neutron charge, PDG 2024 average q_n = (−0.2 ± 0.8)×10⁻²¹ e, and (2) the neutrality of matter, Bressi 2011 q_p + q_e = (−0.1 ± 1.1)×10⁻²¹ e, both against the point 0 that Q = T₃ + Y computes from the hypercharge assignment in StandardModelGroup.lean (udd and uud + e both sum to exactly 0, kernel-checked, and the derived 0 lies inside each 1σ interval). (3) The CKM first-row sum from DIRECT determinations, PDG 2024 Sec. 12.4, 0.9984 ± 0.0007, against the unitarity fixed point 1 of unitary_row1_normsq_sum — a kernel-checked MISS: 1 lies outside the 1σ and the 2σ interval and inside the 3σ one, the pull is exactly 16/7 ≈ 2.29σ (PDG's "2.3σ tension", the Cabibbo-angle anomaly), and the direct-determination interval is disjoint from the global-fit interval the existing cp_violation_test node uses (a fit on which unitarity was imposed, so that node could never have failed). (4) N_ν with the corrected LEP luminosity, Janot–Jadach 2020, 2.9963 ± 0.0074, against the "rounds to 3" window (2.5, 3.5), with the discrete-spectrum discharge certificate of NeutrinoTest re-instantiated on the new datum, and a companion lock that 3 now lies INSIDE the 1σ interval, which it did not for the 2006 combination.
relevance: These are the two cleanest shapes a benchmark can take. For (1), (2) and (4) the Standard Model predicts an exact number — 0, 0 and the integer 3 — so the measurement can only ever fail; the file proves it does not, at the 10⁻²¹ e level and at 0.25 %. For (3) the derived point 1 is MISSED at the quoted precision, and the file records the miss instead of widening the band until it passes. The anomaly is not a refutation of the Standard Model — the direct |V_ud| from superallowed β decay carries radiative-correction model dependence and the Kℓ3-versus-Kℓ2 |V_us| determinations disagree (PDG Sec. 12.4) — but a Validation file that tests unitarity must use inputs on which unitarity was not imposed, and once it does the 2.3σ pull is what the kernel sees.
diffRationale: Four Measurements with exact rationals; two derived charges computed by norm_num from electricCharge/hypercharge; a chirality-blindness lemma (the left-handed doublet and the right-handed singlet assignments give the same charges, which is what makes "the neutron's charge" well defined from the field content); the U(3) row-sum theorem reused from CPViolationTest plus a new U(4) partial-row inequality (a fourth generation can only push the 3×3 block's row sum BELOW 1, which is the side the datum sits on); three sigma-level locks and an exact-pull lock for the CKM miss; one disjointness theorem; one empirical-discharge certificate with slack factor 14; four falsifiers. Zero sorrys, zero project axioms — every theorem is assert_pure_kernel-guarded.
ref: PDG 2024 (Navas et al., Phys. Rev. D 110, 030001); Baumann et al. 1988; Bressi et al. 2011; Janot & Jadach 2020; Lyttleton & Bondi 1959
url: https://pdg.lbl.gov/2024/reviews/rpp2024-rev-ckm-matrix.pdf
links:
  - PDG 2024, Review of Particle Physics (CKM review Sec. 12.4; n and p listings; EW review Sec. 10.5) | https://doi.org/10.1103/PhysRevD.110.030001 | paper
  - Baumann et al. 1988, Experimental limit for the charge of the free neutron | https://doi.org/10.1103/PhysRevD.37.3107 | paper
  - Bressi et al. 2011, Testing the neutrality of matter by acoustic means in a spherical resonator | https://doi.org/10.1103/PhysRevA.83.052101 | paper
  - Janot & Jadach 2020, Improved Bhabha cross section at LEP and the number of light neutrino species | https://doi.org/10.1016/j.physletb.2020.135319 | paper
  - Lyttleton & Bondi 1959, Physical consequences of a general excess of charge | https://doi.org/10.1098/rspa.1959.0155 | paper
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
integrity: 100
findings: 0
contagion: 0
-/

/- @experiment
- name: neutron_charge_pdg2024
  display_name: "Free-neutron electric charge q_n (PDG 2024 average of Bressi 2011 and Baumann 1988)"
  lean_def: neutron_charge
  value: -0.2
  uncertainty: 0.8
  unit: "1e-21 e"
  theory_bound: "[-5, 5]"
  theory_bound_name: "neutron_charge_matches_derived — Q(udd) = 2/3 − 1/3 − 1/3 = 0 exactly from electricCharge/hypercharge (StandardModelGroup); the derived 0 lies inside the 1σ interval; the ±5 band width is a pre-registered tolerance (about 6σ)"
  pass: true
  reference: "PDG 2024 (S. Navas et al., Phys. Rev. D 110, 030001), n listing 'n CHARGE': OUR AVERAGE −0.2 ± 0.8 of Bressi 2011 (−0.1 ± 1.1, neutrality of SF6) and Baumann 1988 (−0.4 ± 1.1, cold-n deflection)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG (average of Bressi 2011 and Baumann 1988)"
  witness_level: intended
- name: matter_neutrality_bressi2011
  display_name: "Neutrality of matter q_p + q_e (SF6 acoustic resonator, Bressi 2011; two-sided form from the PDG n listing)"
  lean_def: matter_neutrality
  value: -0.1
  uncertainty: 1.1
  unit: "1e-21 e"
  theory_bound: "[-5, 5]"
  theory_bound_name: "matter_neutrality_matches_derived — Q(uud) + Q(e) = (2/3 + 2/3 − 1/3) + (−1) = 0 exactly from electricCharge/hypercharge; the derived 0 lies inside the 1σ interval; the ±5 band width is a pre-registered tolerance (about 4.5σ)"
  pass: true
  reference: "G. Bressi, G. Carugno, F. Della Valle, G. Galeazzi, G. Ruoso, G. Sartori, Phys. Rev. A 83, 052101 (2011); the two-sided (−0.1 ± 1.1)×10⁻²¹ e is the PDG 2024 n-listing transcription of the paper's one-sided limit |q_p + q_e|/e < 1×10⁻²¹"
  doi: "10.1103/PhysRevA.83.052101"
  year: 2011
  lab: "Bressi et al. (INFN Legnaro / Padova)"
  witness_level: intended
- name: ckm_row1_direct_sum_pdg2024
  display_name: "CKM first-row sum |V_ud|² + |V_us|² + |V_ub|² from DIRECT determinations (PDG 2024 Sec. 12.4)"
  lean_def: ckm_row1_direct_sum
  value: 0.9984
  uncertainty: 0.0007
  unit: "dimensionless"
  theory_bound: "[0.99, 1]"
  theory_bound_name: "ckm_row1_direct_sum_matches_derived — upper edge 1 is the unitarity fixed point unitary_row1_normsq_sum (and the U(4) ceiling unitary4_row1_partial_normsq_le_one); the derived point 1 is a kernel-checked MISS: ckm_direct_row1_not_consistent_with_unitarity, unitarity_point_not_mem_ckm_direct_1sigma, unitarity_point_not_mem_ckm_direct_2sigma, unitarity_point_mem_ckm_direct_3sigma, ckm_direct_row1_pull_eq (pull = 16/7 ≈ 2.29σ). pass: true refers to the wide band only; the lower edge 0.99 is a pre-registered tolerance"
  pass: true
  reference: "PDG 2024 CKM review Sec. 12.4: '|V_ud|² + |V_us|² + |V_ub|² = 0.9984 ± 0.0007 (1st row) ... there is a 2.3σ tension with unitarity in the 1st row'; inputs eq. (12.7) |V_ud| = 0.97367 ± 0.00032, eq. (12.8) |V_us| = 0.22431 ± 0.00085, eq. (12.12) |V_ub| = (3.82 ± 0.20)×10⁻³"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
  witness_level: intended
- name: neutrino_generations_lep_corrected_2020
  display_name: "Number of light neutrino species N_ν with the corrected LEP luminosity (Janot & Jadach 2020)"
  lean_def: neutrino_generations_lep_corrected
  value: 2.9963
  uncertainty: 0.0074
  unit: "dimensionless"
  theory_bound: "(2.5, 3.5)"
  theory_bound_name: "neutrino_count_corrected_matches_derived — the window of reals whose unique nearest integer is 3; lepCorrectedNeutrinoCountDischarge re-instantiates NeutrinoTest's discrete-spectrum certificate (uniquelyThreeLightSpecies, window [2.9, 3.1], slack factor 14) on the corrected datum; three_mem_lep_corrected_1sigma records that 3 now lies inside the 1σ interval"
  pass: true
  reference: "P. Janot, S. Jadach, Phys. Lett. B 803, 135319 (2020); quoted in PDG 2024 EW review Sec. 10.5: 'the prediction for the Bhabha cross-section was recently found to be overestimated ... with the result, N_ν = 2.9963 ± 0.0074'"
  doi: "10.1016/j.physletb.2020.135319"
  year: 2020
  lab: "Janot & Jadach (LEP luminosity re-analysis)"
  witness_level: intended
-/

/- NARRATIVE
Four Standard-Model predictions whose theory side is an exact derived point, tested
against the sharpest data available. The free-neutron charge (PDG 2024 average,
(−0.2 ± 0.8)×10⁻²¹ e) and the neutrality of matter (Bressi 2011, (−0.1 ± 1.1)×10⁻²¹ e)
are tested against the point 0 that the electric-charge formula Q = T₃ + Y computes
from the hypercharge assignment of StandardModelGroup.lean: udd and uud + e both sum to
exactly 0, by norm_num on the definitions, and the derived 0 lies inside each 1σ
interval. A chirality-blindness lemma records why "the neutron's charge" is well
defined from the field content at all (the doublet and singlet assignments agree). The
CKM first-row sum from DIRECT determinations (PDG 2024 Sec. 12.4, 0.9984 ± 0.0007) is
tested against the unitarity fixed point 1 of unitary_row1_normsq_sum and MISSES it: 1
lies outside the 1σ and 2σ intervals and inside the 3σ one, the pull is exactly 16/7,
and the direct interval is disjoint from the global-fit interval the existing
CPViolationTest node uses — a fit on which unitarity was imposed, so that node tested
the fit's self-consistency rather than unitarity. A U(4) partial-row inequality shows a
fourth generation can only push the 3×3 block's row sum below 1, the side the datum
sits on. The file does NOT claim the Standard Model is refuted: the direct inputs carry
radiative-correction model dependence (PDG's own caveat), which is why the band is
[0.99, 1] with the miss recorded beside it rather than a point band that fails. N_ν with
the corrected LEP luminosity (Janot–Jadach 2020, 2.9963 ± 0.0074) is tested against the
"rounds to 3" window, with NeutrinoTest's discrete-spectrum discharge certificate
re-instantiated on the new datum and a lock that 3 now lies inside the 1σ interval. Four
falsifiers refute the Lyttleton–Bondi charge-excess cosmology (twice), a fourth light
neutrino species, and any theory that predicts an exact first-row sum of 1 at this
datum's precision. Zero sorrys, zero project axioms.
-/

/- PLAIN
Four audits of the same kind of claim: the theory names an exact number, and the
measurement either lands on it or does not. The first two are bank accounts that must
read exactly zero — the charge of a neutron, and the net charge of a hydrogen atom — and
the ledger reads zero to twenty-one decimal places; this file shows that "exactly zero"
is what the Standard Model's charge bookkeeping adds up to (two-thirds, minus a third,
minus a third), so the zero on the ledger is a prediction met, not a coincidence. The
third is a sum that must come to exactly 1.0000; the auditor's independent recount of the
three entries comes to 0.9984 with an error bar of 0.0007 — short by 2.3 times its own
error bar. The file stamps that as "short" and keeps the stamp next to the pass mark,
rather than widening the tolerance until the recount fits; it also notes that the
recount's method is itself under review (the radiative corrections), so this is a flagged
discrepancy, not a finding of fraud against the theory. The fourth is a headcount that
must be a whole number: the refined count 2.9963 ± 0.0074 now has 3 inside its error
bar, where the old count had 3 just outside, and the file proves that 3 is the only
whole number the count could be.
confidence: 72
breaks: the ledger picture hides that the "exact zero" follows from a hypercharge ASSIGNMENT this file tests but does not derive from anomaly cancellation; "short" means the derived point lies outside the 1σ and 2σ intervals and inside the 3σ one, not that anything is missing; and the headcount's whole-number property is what the discharge certificate proves from the window, not something assumed.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="22" x2="70" y2="22" stroke="var(--text2)"/>
  <line x1="40" y1="16" x2="40" y2="28" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="33" y1="22" x2="47" y2="22" stroke="var(--amber)" stroke-width="2.4"/>
  <circle cx="39" cy="22" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="10" y1="42" x2="70" y2="42" stroke="var(--text2)"/>
  <line x1="40" y1="36" x2="40" y2="48" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="31" y1="42" x2="49" y2="42" stroke="var(--amber)" stroke-width="2.4"/>
  <circle cx="39" cy="42" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="10" y1="62" x2="70" y2="62" stroke="var(--text2)"/>
  <line x1="62" y1="56" x2="62" y2="68" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="36" y1="62" x2="52" y2="62" stroke="var(--red)" stroke-width="2.4"/>
  <circle cx="44" cy="62" r="2.2" fill="var(--red)" stroke="var(--red)"/>
  <line x1="55" y1="59" x2="59" y2="65" stroke="var(--red)"/>
  <line x1="59" y1="59" x2="55" y2="65" stroke="var(--red)"/>
</svg>
-/

/- REFERENCES
PAPER: S. Navas et al. (Particle Data Group), "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://pdg.lbl.gov/2024/
  doi: 10.1103/PhysRevD.110.030001
  "n listing 'n CHARGE' average (−0.2 ± 0.8)×10⁻²¹ e; CKM review Sec. 12.4 direct first-row sum 0.9984 ± 0.0007 with the 2.3σ tension statement; EW review Sec. 10.5 quoting N_ν = 2.9963 ± 0.0074"

PAPER: J. Baumann, R. Gähler, J. Kalus, W. Mampe, "Experimental limit for the charge of the free neutron", Phys. Rev. D 37, 3107 (1988)
  url: https://doi.org/10.1103/PhysRevD.37.3107
  doi: 10.1103/PhysRevD.37.3107
  "Cold-neutron deflection: q_n = (−0.4 ± 1.1)×10⁻²¹ e, one of the two inputs to the PDG average"

PAPER: G. Bressi, G. Carugno, F. Della Valle, G. Galeazzi, G. Ruoso, G. Sartori, "Testing the neutrality of matter by acoustic means in a spherical resonator", Phys. Rev. A 83, 052101 (2011)
  url: https://doi.org/10.1103/PhysRevA.83.052101
  doi: 10.1103/PhysRevA.83.052101
  "SF6 acoustic resonator: limit |q_p + q_e|/e of order 1×10⁻²¹; the PDG n listing records the two-sided form (−0.1 ± 1.1)×10⁻²¹ e assuming charge conservation in β decay"

PAPER: P. Janot, S. Jadach, "Improved Bhabha cross section at LEP and the number of light neutrino species", Phys. Lett. B 803, 135319 (2020)
  url: https://doi.org/10.1016/j.physletb.2020.135319
  doi: 10.1016/j.physletb.2020.135319
  "Corrected LEP luminosity: N_ν = 2.9963 ± 0.0074, resolving the historic 2006 deficit"

PAPER: R. A. Lyttleton, H. Bondi, "Physical consequences of a general excess of charge", Proc. R. Soc. A 252, 313 (1959)
  url: https://doi.org/10.1098/rspa.1959.0155
  doi: 10.1098/rspa.1959.0155
  "The rival both charge measurements refute: a proton–electron charge excess of order 10⁻¹⁸ e proposed as the driver of cosmic expansion"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.EmpiricalDischarge
import PhysProof.Validation.ParticlePhysics.CPViolationTest
import PhysProof.Validation.ParticlePhysics.NeutrinoTest
import PhysProof.Physics.GUT.StandardModelGroup
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # Charge quantisation and CKM first-row unitarity

Four `Measurement`s, each tested against a point the library *derives* rather than
asserts.

* **Charge quantisation (derived point `0`).** `electricCharge f t₃ = t₃ + hypercharge f`
  in `Physics/GUT/StandardModelGroup.lean` gives `Q(u) = 2/3`, `Q(d) = −1/3`, `Q(e) = −1`.
  The neutron `udd` and the hydrogen atom `uud + e` therefore carry charge exactly `0`,
  and `0` is a scale-free number — it is `0` in units of `e` and `0` in units of
  `10⁻²¹ e` alike, which is why the two charge records can be stored in units of
  `10⁻²¹ e` (so the rationals stay readable) without any conversion on the theory side.
  **Honest scope (construction-tautology disclosure).** The derivation tests the
  hypercharge *assignment* — that the values in `hypercharge` make these two
  combinations vanish. It does not prove that anomaly cancellation *forces* that
  assignment; that forcing argument is not in the repository.

* **First-row unitarity (derived point `1`).** `unitary_row1_normsq_sum` (CPViolationTest)
  proves `∑ⱼ |U₀ⱼ|² = 1` for every `U ∈ U(3)`. The existing `ckm_row1_sum_sq` node tests
  this against the PDG *global-fit* magnitudes, which PDG obtains "imposing the SM
  constraints (i.e., three generation unitarity)" — so that node tests the fit's
  self-consistency, not unitarity. This file uses the *direct* determinations (PDG 2024
  eqs. 12.7, 12.8, 12.12) whose sum is `0.9984 ± 0.0007`, and records what the kernel
  then sees: `1` is outside the 1σ and 2σ intervals and inside the 3σ one, a pull of
  exactly `16/7 ≈ 2.29σ` (PDG: "a 2.3σ tension with unitarity in the 1st row", the
  Cabibbo-angle anomaly). The band is `[0.99, 1]` — upper edge the derived `1`, lower
  edge a pre-registered tolerance — and the miss theorems sit beside the pass.
  **Not a refutation of the Standard Model.** The direct `|V_ud|` from superallowed
  `0⁺ → 0⁺` β decay depends on nucleus-dependent radiative corrections, and the `Kℓ3`
  and `Kℓ2` determinations of `|V_us|` disagree with each other (PDG Sec. 12.4). A
  theory that predicts the sum to be exactly `1` *at this datum's precision* is refuted
  (`ckm_direct_row1_not_consistent_with_unitarity`); the Standard Model with honest
  input uncertainties is not that theory.

* **Light-neutrino count (derived point: the integer `3`).** The LEP luminosity
  correction (Janot & Jadach 2020) moved `N_ν` from `2.9840 ± 0.0082` to
  `2.9963 ± 0.0074`. NeutrinoTest's `three_outside_lep_one_sigma` and
  `lep_nnu_two_sigma_tension_lock` deliberately pin the 2006 literals, so this file ADDS
  a record rather than editing that one, re-instantiates the discrete-spectrum
  discharge certificate on the new datum, and locks that `3` now lies inside the 1σ
  interval.

## Theorems

- `*Test_consistent` — each record lies in its band.
- `*_matches_derived` — the band edge / point is a theorem of the library.
- `unitarity_point_not_mem_ckm_direct_{1,2}sigma`, `unitarity_point_mem_ckm_direct_3sigma`,
  `ckm_direct_row1_pull_eq` — the CKM miss, at every sigma level, exactly.
- `ckm_direct_disjoint_from_fit` — direct and fit intervals share no value.
- `unitary4_row1_partial_normsq_le_one` — a fourth generation lowers, never raises, the sum.
- `lepCorrectedNeutrinoCountDischarge`, `lep_corrected_nnu_uniquely_three` — the discharge.
- `*_falsified` — the Popper companions.
-/

/-! ## The four Measurements -/

/-- Free-neutron electric charge, **PDG 2024 average**, stored in units of `10⁻²¹ e`:
    `q_n = (−0.2 ± 0.8) × 10⁻²¹ e`. The PDG n listing's `n CHARGE` block reads
    `−0.2 ± 0.8 OUR AVERAGE; −0.1 ± 1.1 BRESSI 11 (neutrality of SF6);
    −0.4 ± 1.1 BAUMANN 88 (cold n deflection)`. The Bressi input is the neutrality-of-
    matter result (`matter_neutrality` below) carried over to the neutron under charge
    conservation in β decay; the Baumann input is a direct cold-neutron deflection
    experiment (Phys. Rev. D 37, 3107). The record's `doi` is the PDG review because
    the *value* is PDG's average, not either input; both inputs are cited in the
    REFERENCES block. The Standard Model predicts exactly `0`
    (`neutronChargeSM_eq_zero`). -/
-- hygiene-ok: a NULL-TEST datum — the theory predicts exactly 0, so |value| < uncertainty
-- (an interval containing 0) is the successful outcome, not an encoding slip.
def neutron_charge : Measurement where
  experimentName := "Free-neutron electric charge q_n (PDG 2024 average, units of 1e-21 e)"
  source := "PDG 2024 (S. Navas et al., Phys. Rev. D 110, 030001), n listing 'n CHARGE': OUR AVERAGE of Bressi 2011 and Baumann 1988"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := -(2 / 10) -- −0.2 × 10⁻²¹ e
  uncertainty := 8 / 10 -- ± 0.8 × 10⁻²¹ e
  uncertainty_nonneg := by norm_num
  dimension := Dimension.charge

/-- Neutrality of matter, **Bressi et al. 2011** (SF6 gas in a spherical acoustic
    resonator), stored in units of `10⁻²¹ e`: `q_p + q_e = (−0.1 ± 1.1) × 10⁻²¹ e`.
    **Provenance of the two-sided form.** The primary paper states a one-sided limit,
    `|q_p + q_e|/e ≲ 1 × 10⁻²¹`; the two-sided `(−0.1 ± 1.1) × 10⁻²¹` is the PDG 2024
    n-listing transcription (where it enters the neutron average under charge
    conservation in β decay). The two-sided form is what a containment proof needs and
    is recorded here with that provenance stated. The Standard Model predicts exactly
    `0` (`hydrogenChargeSM_eq_zero`). -/
-- hygiene-ok: a NULL-TEST datum — the theory predicts exactly 0, so |value| < uncertainty
-- (an interval containing 0) is the successful outcome, not an encoding slip.
def matter_neutrality : Measurement where
  experimentName := "Neutrality of matter q_p + q_e (Bressi 2011 SF6 resonator, units of 1e-21 e)"
  source := "G. Bressi et al., Phys. Rev. A 83, 052101 (2011); two-sided form from the PDG 2024 n listing"
  doi := "10.1103/PhysRevA.83.052101"
  year := 2011
  value := -(1 / 10) -- −0.1 × 10⁻²¹ e
  uncertainty := 11 / 10 -- ± 1.1 × 10⁻²¹ e
  uncertainty_nonneg := by norm_num
  dimension := Dimension.charge

/-- CKM first-row sum from **direct determinations**, PDG 2024 CKM review Sec. 12.4:
    `|V_ud|² + |V_us|² + |V_ub|² = 0.9984 ± 0.0007`, from eq. (12.7) `|V_ud| = 0.97367 ±
    0.00032` (superallowed β decay), eq. (12.8) `|V_us| = 0.22431 ± 0.00085` (kaon
    decays), eq. (12.12) `|V_ub| = (3.82 ± 0.20) × 10⁻³`. PDG: "Due to the recent
    reduction of the value of |V_ud|, there is a 2.3σ tension with unitarity in the 1st
    row." Unlike `ckm_row1_sum_sq` (CPViolationTest), which is built from the global-fit
    magnitudes on which unitarity was *imposed*, this record can fail — and at 1σ and 2σ
    it does (`unitarity_point_not_mem_ckm_direct_1sigma`, `..._2sigma`). The pull is
    exactly `16/7` (`ckm_direct_row1_pull_eq`). -/
-- dimensionless-by-design: a sum of squared mixing-matrix magnitudes, a pure number;
-- the convention is the CKM review's own.
def ckm_row1_direct_sum : Measurement where
  experimentName := "CKM first-row sum |V_ud|² + |V_us|² + |V_ub|² from direct determinations (PDG 2024)"
  source := "PDG 2024 CKM review Sec. 12.4 (S. Navas et al., Phys. Rev. D 110, 030001), direct determinations eqs. (12.7), (12.8), (12.12)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 9984 / 10000 -- 0.9984
  uncertainty := 7 / 10000 -- ± 0.0007
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Number of light neutrino species with the **corrected LEP luminosity**:
    `N_ν = 2.9963 ± 0.0074` (Janot & Jadach, Phys. Lett. B 803, 135319 (2020)), quoted
    in the PDG 2024 EW review Sec. 10.5: "the prediction for the Bhabha cross-section was
    recently found to be overestimated ... with the result, N_ν = 2.9963 ± 0.0074". This
    is a NEW record beside NeutrinoTest's `neutrino_generations_lep` (2006, `2.9840 ±
    0.0082`), whose docstring and the theorems `three_outside_lep_one_sigma` /
    `lep_nnu_two_sigma_tension_lock` deliberately pin the 2006 literals. The number was
    read from the PDG review; the PLB paper's DOI resolves to the title quoted in the
    REFERENCES block. -/
-- dimensionless-by-design: a species count, a pure number; "invisible width" names the
-- observable it is extracted from, not the quantity recorded.
def neutrino_generations_lep_corrected : Measurement where
  experimentName := "Number of light neutrino species N_ν (corrected LEP luminosity, Janot-Jadach 2020)"
  source := "P. Janot, S. Jadach, Phys. Lett. B 803, 135319 (2020); quoted in PDG 2024 EW review Sec. 10.5"
  doi := "10.1016/j.physletb.2020.135319"
  year := 2020
  value := 29963 / 10000 -- 2.9963
  uncertainty := 74 / 10000 -- ± 0.0074
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

#check neutron_charge
#check matter_neutrality
#check ckm_row1_direct_sum
#check neutrino_generations_lep_corrected

/-! ## The derived points -/

/-- The neutron's electric charge computed from the Standard Model field content:
    one up quark and two down quarks, each read as a component of the left-handed
    doublet `quarkDoubletL` with `T₃ = +1/2` (up) and `T₃ = −1/2` (down), through
    `electricCharge f t₃ = t₃ + hypercharge f`. In units of `e`. -/
def neutronChargeSM : ℚ :=
  electricCharge .quarkDoubletL (1 / 2) + 2 * electricCharge .quarkDoubletL (-(1 / 2))

/-- The hydrogen atom's electric charge from the field content: two up quarks, one
    down quark (the proton) and one electron (`electronR`, an `SU(2)` singlet with
    `T₃ = 0`). In units of `e`. -/
def hydrogenChargeSM : ℚ :=
  2 * electricCharge .quarkDoubletL (1 / 2) + electricCharge .quarkDoubletL (-(1 / 2))
    + electricCharge .electronR 0

#check neutronChargeSM
#check hydrogenChargeSM

/-- **Electric charge is chirality-blind** under the `hypercharge` assignment: the
    doublet components and the right-handed singlets of the same flavour carry the same
    `Q`. This is what makes "the charge of the neutron" a well-defined number computed
    from the field content — it does not matter whether the quarks are read off the
    left-handed doublet or the right-handed singlets. (It is also the statement that
    `U(1)_em` is vector-like, which is why QED is parity-conserving.) -/
theorem electricCharge_chirality_blind :
    electricCharge .quarkDoubletL (1 / 2) = electricCharge .upQuarkR 0 ∧
    electricCharge .quarkDoubletL (-(1 / 2)) = electricCharge .downQuarkR 0 ∧
    electricCharge .leptonDoubletL (-(1 / 2)) = electricCharge .electronR 0 := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [electricCharge, hypercharge]

/-- **The neutron is exactly neutral** in the Standard Model:
    `Q(udd) = 2/3 − 1/3 − 1/3 = 0`. By `norm_num` on the definitions. -/
theorem neutronChargeSM_eq_zero : neutronChargeSM = 0 := by
  norm_num [neutronChargeSM, electricCharge, hypercharge]

/-- **Hydrogen is exactly neutral** in the Standard Model:
    `Q(uud) + Q(e) = (2/3 + 2/3 − 1/3) + (−1) = 0`. By `norm_num` on the definitions. -/
theorem hydrogenChargeSM_eq_zero : hydrogenChargeSM = 0 := by
  norm_num [hydrogenChargeSM, electricCharge, hypercharge]

/-- The two neutrality statements are the two independent linear combinations of
    `(Q_u, Q_d, Q_e)` that the hypercharge assignment fixes to zero; read off
    concretely, the singlet route gives the same neutron charge. -/
example : electricCharge .upQuarkR 0 + 2 * electricCharge .downQuarkR 0 = 0 := by
  norm_num [electricCharge, hypercharge]

/-! ## TestablePrediction instances -/

inductive NeutronChargeTest : Type
inductive MatterNeutralityTest : Type
inductive CKMDirectRow1Test : Type
inductive NeutrinoCountCorrectedTest : Type

/-- Band `[−5, 5]` in units of `10⁻²¹ e`, centred on the derived `0`; the width is a
    pre-registered tolerance of about `6σ`. -/
noncomputable instance : TestablePrediction NeutronChargeTest where
  theoreticalBound := Set.Icc (-5 : ℝ) 5
  measurement := neutron_charge

/-- Band `[−5, 5]` in units of `10⁻²¹ e`, centred on the derived `0`; the width is a
    pre-registered tolerance of about `4.5σ`. -/
noncomputable instance : TestablePrediction MatterNeutralityTest where
  theoreticalBound := Set.Icc (-5 : ℝ) 5
  measurement := matter_neutrality

/-- Band `[0.99, 1]`: the upper edge is the derived unitarity fixed point
    (`unitary_row1_normsq_sum`), and also the ceiling a fourth generation cannot exceed
    (`unitary4_row1_partial_normsq_le_one`); the lower edge is a pre-registered
    tolerance. The derived point `1` itself is a kernel-checked miss at 1σ and 2σ — see
    the locks below. -/
noncomputable instance : TestablePrediction CKMDirectRow1Test where
  theoreticalBound := Set.Icc (99 / 100 : ℝ) 1
  measurement := ckm_row1_direct_sum

/-- Band `(2.5, 3.5)`: the open window of reals whose unique nearest integer is `3`.
    This is exactly the claim `uniquelyThreeLightSpecies` discharged below. -/
noncomputable instance : TestablePrediction NeutrinoCountCorrectedTest where
  theoreticalBound := Set.Ioo (5 / 2 : ℝ) (7 / 2)
  measurement := neutrino_generations_lep_corrected

/-! ## Consistency theorems -/

/-- `[−1.0, 0.6] ⊆ [−5, 5]` (units of `10⁻²¹ e`). -/
theorem neutronChargeTest_consistent :
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) := by
  change neutron_charge.consistentWith (Set.Icc (-5 : ℝ) 5)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [neutron_charge]

/-- `[−1.2, 1.0] ⊆ [−5, 5]` (units of `10⁻²¹ e`). -/
theorem matterNeutralityTest_consistent :
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) := by
  change matter_neutrality.consistentWith (Set.Icc (-5 : ℝ) 5)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [matter_neutrality]

/-- `[0.9977, 0.9991] ⊆ [0.99, 1]`. **This is the wide-band pass only.** The derived
    point `1` is NOT in the datum's 1σ interval (`unitarity_point_not_mem_ckm_direct_1sigma`);
    the Cabibbo-angle anomaly is recorded beside this theorem, not hidden by it. -/
theorem ckmDirectRow1Test_consistent :
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) := by
  change ckm_row1_direct_sum.consistentWith (Set.Icc (99 / 100 : ℝ) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [ckm_row1_direct_sum]

/-- `[2.9889, 3.0037] ⊆ (2.5, 3.5)`: every value in the corrected 1σ interval rounds
    to `3`. -/
theorem neutrinoCountCorrectedTest_consistent :
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) := by
  change neutrino_generations_lep_corrected.consistentWith (Set.Ioo (5 / 2 : ℝ) (7 / 2))
  intro x hx
  rw [Measurement.interval, Set.mem_Icc] at hx
  norm_num [neutrino_generations_lep_corrected] at hx
  obtain ⟨h1, h2⟩ := hx
  rw [Set.mem_Ioo]
  constructor <;> linarith

/-! ## Derived points inside the data -/

/-- The derived neutron charge `0` lies inside the PDG 1σ interval `[−1.0, 0.6]`
    (units of `10⁻²¹ e`). -/
theorem neutron_charge_interval_contains_zero :
    (0 : ℝ) ∈ neutron_charge.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  constructor <;> norm_num [neutron_charge]

/-- The derived hydrogen charge `0` lies inside the Bressi 1σ interval `[−1.2, 1.0]`
    (units of `10⁻²¹ e`). -/
theorem matter_neutrality_interval_contains_zero :
    (0 : ℝ) ∈ matter_neutrality.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  constructor <;> norm_num [matter_neutrality]

/-- **The neutron-charge band is derived, not asserted** (constant-in-band idiom,
    `docs/WITNESS-DEPTH.md`). Three kernel-checked facts: (1) the Standard Model field
    content gives the neutron charge exactly `0` (`neutronChargeSM_eq_zero`); (2) that
    `0` lies in the node's band `[−5, 5]`; (3) that `0` lies inside the datum's own 1σ
    interval — the sharper statement, which the band could not express. The scale is
    immaterial: `0 e = 0 × 10⁻²¹ e`.

    **Honest scope.** This derives the charge from the hypercharge *assignment*; it does
    not derive the assignment from anomaly cancellation (that forcing argument is not
    in the repository), so the node tests the assignment, not the forcing. -/
theorem neutron_charge_matches_derived :
    neutronChargeSM = 0 ∧
    ((neutronChargeSM : ℚ) : ℝ) ∈ Set.Icc (-5 : ℝ) 5 ∧
    ((neutronChargeSM : ℚ) : ℝ) ∈ neutron_charge.interval := by
  refine ⟨neutronChargeSM_eq_zero, ?_, ?_⟩
  · rw [neutronChargeSM_eq_zero, Set.mem_Icc]; norm_num
  · rw [neutronChargeSM_eq_zero]; simpa using neutron_charge_interval_contains_zero

/-- **The neutrality-of-matter band is derived, not asserted.** As for the neutron:
    (1) `Q(uud) + Q(e) = 0` (`hydrogenChargeSM_eq_zero`); (2) `0 ∈ [−5, 5]`; (3) `0`
    lies inside the Bressi 1σ interval. Together with `neutron_charge_matches_derived`
    this tests the two independent linear combinations of `(Q_u, Q_d, Q_e)` that the
    hypercharge assignment fixes. Same honest scope: assignment, not forcing. -/
theorem matter_neutrality_matches_derived :
    hydrogenChargeSM = 0 ∧
    ((hydrogenChargeSM : ℚ) : ℝ) ∈ Set.Icc (-5 : ℝ) 5 ∧
    ((hydrogenChargeSM : ℚ) : ℝ) ∈ matter_neutrality.interval := by
  refine ⟨hydrogenChargeSM_eq_zero, ?_, ?_⟩
  · rw [hydrogenChargeSM_eq_zero, Set.mem_Icc]; norm_num
  · rw [hydrogenChargeSM_eq_zero]; simpa using matter_neutrality_interval_contains_zero

/-! ## The CKM miss, at every sigma level -/

/-- **ℚ-level lock: the direct first-row sum sits strictly below `1` even at its upper
    1σ edge** — `0.9984 + 0.0007 = 0.9991 < 1`. Derived: the inequality, from the
    committed rationals. Asserted/cited: the PDG central value and uncertainty.
    Flip test: a future direct `|V_ud|` that lifts the sum's upper edge to `1` breaks
    this theorem and forces the anomaly prose to be re-reviewed. -/
theorem ckm_direct_row1_upper_edge_lt_one :
    ckm_row1_direct_sum.value + ckm_row1_direct_sum.uncertainty < 1 := by
  norm_num [ckm_row1_direct_sum]

/-- **The pull is exactly `16/7`**: `(1 − 0.9984) / 0.0007 = 16/7 ≈ 2.2857`. This is
    PDG's "2.3σ tension", kernel-locked as an exact rational. -/
theorem ckm_direct_row1_pull_eq :
    (1 - ckm_row1_direct_sum.value) / ckm_row1_direct_sum.uncertainty = 16 / 7 := by
  norm_num [ckm_row1_direct_sum]

/-- **The derived point `1` is OUTSIDE the 1σ interval** `[0.9977, 0.9991]` of the
    direct determinations. This is the content of the Cabibbo-angle anomaly as the
    kernel sees it: the unitarity fixed point of `unitary_row1_normsq_sum` is not a
    value the direct data admit at one sigma. -/
theorem unitarity_point_not_mem_ckm_direct_1sigma :
    (1 : ℝ) ∉ ckm_row1_direct_sum.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  rintro ⟨_, h⟩
  norm_num [ckm_row1_direct_sum] at h

/-- **The derived point `1` is OUTSIDE the 2σ interval too**: upper edge
    `0.9984 + 2 × 0.0007 = 0.9998 < 1`. -/
theorem unitarity_point_not_mem_ckm_direct_2sigma :
    (1 : ℝ) ∉ Set.Icc
      ((ckm_row1_direct_sum.value : ℝ) - 2 * ckm_row1_direct_sum.uncertainty)
      ((ckm_row1_direct_sum.value : ℝ) + 2 * ckm_row1_direct_sum.uncertainty) := by
  rw [Set.mem_Icc]
  rintro ⟨_, h⟩
  norm_num [ckm_row1_direct_sum] at h

/-- **The derived point `1` is INSIDE the 3σ interval**: upper edge
    `0.9984 + 3 × 0.0007 = 1.0005 ≥ 1`, by a margin of `0.0005`. Excluded at 1σ and
    2σ, contained at 3σ: the honest statement of "a 2.3σ tension", in the same
    pair-lock shape as NeutrinoTest's `lep_nnu_two_sigma_tension_lock`. -/
theorem unitarity_point_mem_ckm_direct_3sigma :
    (1 : ℝ) ∈ Set.Icc
      ((ckm_row1_direct_sum.value : ℝ) - 3 * ckm_row1_direct_sum.uncertainty)
      ((ckm_row1_direct_sum.value : ℝ) + 3 * ckm_row1_direct_sum.uncertainty) := by
  rw [Set.mem_Icc]
  constructor <;> norm_num [ckm_row1_direct_sum]

/-- **The mandated refutation shape**: the direct first-row sum is not consistent with
    the point band `{1}`. Registered by the validation omnibus as a refutation.

    **Read this honestly.** `consistentWith (Set.Icc 1 1)` unfolds to
    `1 ≤ v − σ ∧ v + σ ≤ 1`, which no datum with `σ > 0` can satisfy — so this theorem
    holds for *any* measurement with a nonzero error bar, and on its own it carries no
    information about the anomaly. The informative statements are
    `unitarity_point_not_mem_ckm_direct_1sigma` and `..._2sigma` (the derived point is
    not in the datum's interval), together with `unitarity_point_mem_ckm_direct_3sigma`
    (it is, at 3σ). What this theorem refutes is the *theory* "the direct inputs are
    exact and sum to `1`", i.e. a claim of unitarity at this datum's precision — see
    `exact_unitarity_at_direct_precision_falsified`. -/
theorem ckm_direct_row1_not_consistent_with_unitarity :
    ¬ ckm_row1_direct_sum.consistentWith (Set.Icc 1 1) := by
  rw [Measurement.consistentWith_Icc_iff]
  rintro ⟨h, _⟩
  norm_num [ckm_row1_direct_sum] at h

/-- **The direct-determination interval and the global-fit interval share no value.**
    Direct: `[0.9977, 0.9991]`; fit (`ckm_row1_sum_sq`, CPViolationTest, two-term sum
    from the unitarity-imposed magnitudes): `[0.99958, 1.00038]`. `0.9991 < 0.99958`,
    so the two nodes are disjoint at 1σ. This is the ledger's "circular as a test"
    finding made kernel-checkable: the existing node's band pass and this file's miss
    are statements about *different* data, and the two data sets do not overlap. -/
theorem ckm_direct_disjoint_from_fit :
    ckm_row1_direct_sum.disjointFrom ckm_row1_sum_sq := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  norm_num [ckm_row1_direct_sum, ckm_row1_sum_sq]

/-! ## The unitarity ceiling under a fourth generation -/

/-- **For every `4×4` unitary matrix, the first three squared magnitudes of row `0`
    sum to at most `1`.** The full row sums to exactly `1` (the `Fin 4` form of
    `unitary_row1_normsq_sum`, read off the `(0,0)` entry of `U · Uᴴ = 1`), and the
    omitted fourth term `|U₀₃|²` is non-negative.

    This is why the band's upper edge `1` is a theorem on *both* sides of the
    anomaly: in the Standard Model the `3×3` row sums to exactly `1`; with a fourth
    generation the measured `3×3` block sums to `1 − |V_{ub'}|² ≤ 1`. A direct sum
    *above* `1` would be incompatible with unitarity of any size; the datum sits below
    `1`, on the side a fourth generation (or any non-unitary `3×3` block) permits. The
    file makes no claim that a fourth generation exists — only that the deficit has the
    sign such a rival predicts. -/
theorem unitary4_row1_partial_normsq_le_one (U : Matrix.unitaryGroup (Fin 4) ℂ) :
    (∑ j : Fin 3, ‖(U : Matrix (Fin 4) (Fin 4) ℂ) 0 (Fin.castSucc j)‖ ^ 2) ≤ 1 := by
  have hfull : (∑ j, ‖(U : Matrix (Fin 4) (Fin 4) ℂ) 0 j‖ ^ 2) = 1 := by
    have h : (U : Matrix (Fin 4) (Fin 4) ℂ) * star (U : Matrix (Fin 4) (Fin 4) ℂ) = 1 :=
      Matrix.mem_unitaryGroup_iff.mp U.2
    have h00 := congrFun (congrFun h 0) 0
    rw [Matrix.mul_apply, Matrix.one_apply_eq] at h00
    have key : (((∑ j, ‖(U : Matrix (Fin 4) (Fin 4) ℂ) 0 j‖ ^ 2 : ℝ)) : ℂ) = 1 := by
      rw [Complex.ofReal_sum, ← h00]
      refine Finset.sum_congr rfl (fun k _ => ?_)
      rw [Matrix.star_apply, Complex.ofReal_pow]
      exact (Complex.mul_conj' ((U : Matrix (Fin 4) (Fin 4) ℂ) 0 k)).symm
    exact_mod_cast key
  rw [Fin.sum_univ_castSucc] at hfull
  have hlast : 0 ≤ ‖(U : Matrix (Fin 4) (Fin 4) ℂ) 0 (Fin.last 3)‖ ^ 2 := by positivity
  linarith

/-- **The CKM band edge is derived, not asserted — and the derived point is a miss.**
    (1) *Structure*: the first-row squared-magnitude sum of every `U ∈ U(3)` is exactly
    `1` (`unitary_row1_normsq_sum`, CPViolationTest). (2) *Edge*: that `1` is the upper
    edge of the node's band `[0.99, 1]`. (3) *Miss*: the derived `1` is NOT inside the
    direct datum's 1σ interval (`unitarity_point_not_mem_ckm_direct_1sigma`).

    Contrast `ckm_unitarity_row1_matches_derived` (CPViolationTest), whose third
    conjunct is a *pass* against the unitarity-imposed fit values. Same derived
    structure, different data, opposite verdict at 1σ — and
    `ckm_direct_disjoint_from_fit` proves the two data sets cannot both be right. -/
theorem ckm_row1_direct_sum_matches_derived :
    (∀ U : Matrix.unitaryGroup (Fin 3) ℂ,
        (∑ j, ‖(U : Matrix (Fin 3) (Fin 3) ℂ) 0 j‖ ^ 2) = 1) ∧
      (1 : ℝ) ∈ Set.Icc (99 / 100 : ℝ) 1 ∧
      (1 : ℝ) ∉ ckm_row1_direct_sum.interval :=
  ⟨unitary_row1_normsq_sum, by rw [Set.mem_Icc]; norm_num,
    unitarity_point_not_mem_ckm_direct_1sigma⟩

/-! ## The light-neutrino count: discharge certificate on the corrected datum -/

/-- **The discrete-spectrum certificate, re-instantiated on the corrected datum.**
    The theory side (`lo`, `hi`, `derivation`, `refutable`, `notTheWindow`) is reused
    *verbatim* from NeutrinoTest's `lepNeutrinoCountDischarge` — the window `[2.9, 3.1]`
    and the proofs that every rational in it uniquely rounds to `3` were fixed before
    this datum existed, which is exactly the pre-registration the certificate structure
    enforces. Only the data side changes:

    * `evidence` — `[2.9889, 3.0037] ⊆ [2.9, 3.1]`, closed by `norm_num`.
    * `discriminating` — `0.2 ≤ 14 × (2 × 0.0074) = 0.2072`. **Slack factor 14 is the
      honest weak point** (the 2006 datum needed 13): the SM band is wide relative to
      the error bar, because the integrality claim is coarse by nature — any `N_ν` in
      `(2.5, 3.5)` would discharge it. -/
def lepCorrectedNeutrinoCountDischarge : EmpiricalDischarge uniquelyThreeLightSpecies where
  lo := 29 / 10
  hi := 31 / 10
  derivation := lepNeutrinoCountDischarge.derivation
  refutable := lepNeutrinoCountDischarge.refutable
  notTheWindow := lepNeutrinoCountDischarge.notTheWindow
  datum := neutrino_generations_lep_corrected
  cited := by unfold neutrino_generations_lep_corrected; simp
  resolved := by unfold neutrino_generations_lep_corrected; norm_num
  evidence := by unfold Measurement.withinBandQ neutrino_generations_lep_corrected; norm_num
  slackFactor := 14
  discriminating := by unfold neutrino_generations_lep_corrected; norm_num

/-- **The discharge.** Unconditional, hypothesis-free, axiom-free: the corrected LEP
    invisible-width count admits exactly one integer light-neutrino species count, and
    it is `3`. -/
theorem lep_corrected_nnu_uniquely_three :
    uniquelyThreeLightSpecies neutrino_generations_lep_corrected.value :=
  lepCorrectedNeutrinoCountDischarge.discharge

/-- Read off concretely: no natural number other than `3` lies within half a unit of
    the corrected value. -/
example : ∀ n : ℕ, (n : ℚ) - 1 / 2 < neutrino_generations_lep_corrected.value →
    neutrino_generations_lep_corrected.value < (n : ℚ) + 1 / 2 → n = 3 :=
  lep_corrected_nnu_uniquely_three.2

/-- **`3` lies INSIDE the corrected 1σ interval** `[2.9889, 3.0037]` — by a margin of
    `0.0037` at the upper edge. For the 2006 combination NeutrinoTest proves the
    opposite (`lep_nnu_three_not_mem_1sigma`: `2.9922 < 3`); the luminosity correction
    is what moved `3` inside. -/
theorem three_mem_lep_corrected_1sigma :
    (3 : ℝ) ∈ neutrino_generations_lep_corrected.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  constructor <;> norm_num [neutrino_generations_lep_corrected]

/-- **The historic LEP `N_ν` deficit, resolved — as a cross-file pair.** `3` is outside
    the 2006 1σ interval (NeutrinoTest, `lep_nnu_three_not_mem_1sigma`) and inside the
    2020 one (`three_mem_lep_corrected_1sigma`). Both halves are kernel-checked on their
    own committed literals; neither file edits the other's record. -/
theorem lep_nnu_deficit_resolved_by_luminosity_correction :
    (3 : ℝ) ∉ neutrino_generations_lep.interval ∧
    (3 : ℝ) ∈ neutrino_generations_lep_corrected.interval :=
  ⟨lep_nnu_three_not_mem_1sigma, three_mem_lep_corrected_1sigma⟩

/-- **The `N_ν` band is derived, not asserted.** (1) The discharge: the corrected value
    uniquely rounds to the integer `3` (`lep_corrected_nnu_uniquely_three`, from the
    certificate). (2) `3` lies inside the datum's own 1σ interval. (3) The whole 1σ
    interval lies in the "rounds to 3" window `(2.5, 3.5)`
    (`neutrinoCountCorrectedTest_consistent`). The derived object here is the
    *integer*, not a continuous prediction: the Standard Model with complete generations
    (anomaly cancellation, `AnomalyCancellation.lean`) makes `N_ν` a natural number, and
    the data pick out which one. -/
theorem neutrino_count_corrected_matches_derived :
    uniquelyThreeLightSpecies neutrino_generations_lep_corrected.value ∧
    (3 : ℝ) ∈ neutrino_generations_lep_corrected.interval ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨lep_corrected_nnu_uniquely_three, three_mem_lep_corrected_1sigma,
    neutrinoCountCorrectedTest_consistent⟩

/-! ## Falsifiers

Each refutation below is a proved `¬ m.consistentWith B` against a *rival* band —
the shape the validation omnibus registers — followed by the Popper companion in the
`TestablePrediction.falsify` shape. -/

/-- **Rival: a general excess of charge (Lyttleton & Bondi 1959).** Lyttleton and Bondi
    proposed that the proton and electron charges differ by a positive excess of order
    `10⁻¹⁸ e` per hydrogen atom (about `2 × 10⁻¹⁸ e` by their estimate from the Hubble
    rate then measured), whose electrostatic repulsion would drive the expansion of the
    universe. Bressi et al. 2011 name this as one of the two hypotheses their experiment
    addresses ("a small deviation from the neutrality of matter could explain the
    expansion of the universe ... By now, both hypotheses have been ruled out by
    experiment"). In this file's units the rival is an excess of at least
    `1000 × 10⁻²¹ e`. The Bressi interval `[−1.2, 1.0] × 10⁻²¹ e` is not contained in
    `[1000, ∞)`: refuted by three orders of magnitude. -/
theorem matter_neutrality_not_consistent_with_charge_excess :
    ¬ matter_neutrality.consistentWith (Set.Ici (1000 : ℝ)) := by
  intro h
  have hv := h (Measurement.value_mem_interval _)
  rw [Set.mem_Ici] at hv
  norm_num [matter_neutrality] at hv

/-- **Popper companion.** Any theory `T` that predicts a proton–electron charge excess
    of at least `10⁻¹⁸ e` (the Lyttleton–Bondi cosmology) is refuted by the Bressi
    neutrality measurement. -/
theorem lyttleton_bondi_charge_excess_falsified (T : Prop)
    (hT : T → matter_neutrality.consistentWith (Set.Ici (1000 : ℝ))) : ¬ T :=
  Measurement.falsifies hT matter_neutrality_not_consistent_with_charge_excess

/-- **The same rival, seen by the neutron.** Under charge conservation in β decay
    (`n → p + e⁻ + ν̄`, with a neutral antineutrino) a proton–electron excess `q_p + q_e`
    is also the neutron's charge, so the Lyttleton–Bondi hypothesis predicts
    `q_n ≥ 1000 × 10⁻²¹ e`. The PDG interval `[−1.0, 0.6] × 10⁻²¹ e` refutes it
    independently of the SF6 experiment (the Baumann 1988 deflection input is a
    direct neutron measurement). -/
theorem neutron_charge_not_consistent_with_charge_excess :
    ¬ neutron_charge.consistentWith (Set.Ici (1000 : ℝ)) := by
  intro h
  have hv := h (Measurement.value_mem_interval _)
  rw [Set.mem_Ici] at hv
  norm_num [neutron_charge] at hv

/-- **Popper companion.** Any theory `T` that predicts a neutron charge of at least
    `10⁻¹⁸ e` is refuted by the PDG neutron-charge average. -/
theorem charged_neutron_falsified (T : Prop)
    (hT : T → neutron_charge.consistentWith (Set.Ici (1000 : ℝ))) : ¬ T :=
  Measurement.falsifies hT neutron_charge_not_consistent_with_charge_excess

/-- **Rival: a fourth light active neutrino species.** Its band is the "rounds to 4"
    window `(3.5, 4.5)`, the integer-dual of this file's `(2.5, 3.5)`. The corrected
    interval `[2.9889, 3.0037]` is not contained in it. -/
theorem neutrino_count_corrected_not_consistent_with_four :
    ¬ neutrino_generations_lep_corrected.consistentWith (Set.Ioo (7 / 2 : ℝ) (9 / 2)) := by
  intro h
  have hv := h (Measurement.value_mem_interval _)
  rw [Set.mem_Ioo] at hv
  norm_num [neutrino_generations_lep_corrected] at hv

/-- **Popper companion.** Any theory `T` with a fourth light active neutrino species
    (one coupling to the `Z` with full strength) is refuted by the corrected LEP count. -/
theorem fourth_light_neutrino_falsified (T : Prop)
    (hT : T → neutrino_generations_lep_corrected.consistentWith (Set.Ioo (7 / 2 : ℝ) (9 / 2))) :
    ¬ T :=
  Measurement.falsifies hT neutrino_count_corrected_not_consistent_with_four

/-- **Popper companion for the CKM miss.** Any theory `T` that predicts the direct
    first-row sum to be *exactly* `1` at the direct determinations' precision — i.e.
    that the direct inputs are exact and unitarity holds on them — is refuted. This is
    deliberately NOT a theorem about the Standard Model, whose prediction is `1` for the
    *true* magnitudes, not for determinations carrying radiative-correction model
    dependence; see the module docstring. -/
theorem exact_unitarity_at_direct_precision_falsified (T : Prop)
    (hT : T → ckm_row1_direct_sum.consistentWith (Set.Icc 1 1)) : ¬ T :=
  Measurement.falsifies hT ckm_direct_row1_not_consistent_with_unitarity

/-! ## Dimension locks -/

/-- The two charge records are tagged as charges (not dimensionless), and the two
    counts are pure numbers; a unit slip in any record is kernel-caught. -/
theorem charge_and_unitarity_dimensions :
    neutron_charge.dimension = Dimension.charge ∧
    matter_neutrality.dimension = Dimension.charge ∧
    ckm_row1_direct_sum.dimension = Dimension.dimensionless ∧
    neutrino_generations_lep_corrected.dimension = Dimension.dimensionless :=
  ⟨rfl, rfl, rfl, rfl⟩

/-! ## Type checks -/

#check electricCharge_chirality_blind
#check neutronChargeSM_eq_zero
#check hydrogenChargeSM_eq_zero
#check NeutronChargeTest
#check MatterNeutralityTest
#check CKMDirectRow1Test
#check NeutrinoCountCorrectedTest
#check neutronChargeTest_consistent
#check matterNeutralityTest_consistent
#check ckmDirectRow1Test_consistent
#check neutrinoCountCorrectedTest_consistent
#check neutron_charge_interval_contains_zero
#check matter_neutrality_interval_contains_zero
#check neutron_charge_matches_derived
#check matter_neutrality_matches_derived
#check ckm_direct_row1_upper_edge_lt_one
#check ckm_direct_row1_pull_eq
#check unitarity_point_not_mem_ckm_direct_1sigma
#check unitarity_point_not_mem_ckm_direct_2sigma
#check unitarity_point_mem_ckm_direct_3sigma
#check ckm_direct_row1_not_consistent_with_unitarity
#check ckm_direct_disjoint_from_fit
#check unitary4_row1_partial_normsq_le_one
#check ckm_row1_direct_sum_matches_derived
#check lepCorrectedNeutrinoCountDischarge
#check lep_corrected_nnu_uniquely_three
#check three_mem_lep_corrected_1sigma
#check lep_nnu_deficit_resolved_by_luminosity_correction
#check neutrino_count_corrected_matches_derived
#check matter_neutrality_not_consistent_with_charge_excess
#check lyttleton_bondi_charge_excess_falsified
#check neutron_charge_not_consistent_with_charge_excess
#check charged_neutron_falsified
#check neutrino_count_corrected_not_consistent_with_four
#check fourth_light_neutrino_falsified
#check exact_unitarity_at_direct_precision_falsified
#check charge_and_unitarity_dimensions

/-- **Derived Standard Model β-decay charge conservation, chirality-blind charge assignments, and Lyttleton–Bondi refutation lock.**
    Connects the chirality-blindness of `electricCharge` (`electricCharge_chirality_blind`),
    the exact proton charge `Q(uud) = +1`, electron charge `Q(e) = −1`, and neutrino
    charge `Q(ν_L) = 0`, and the exact β-decay charge-balance identity
    `neutronChargeSM = hydrogenChargeSM + Q(ν_L)` to the consistency certificates of
    `NeutronChargeTest` and `MatterNeutralityTest` and the refutations of the
    Lyttleton–Bondi charge-excess cosmology. -/
theorem charge_unitarity_w6_beta_decay_charge_conservation_matches_derived :
    (electricCharge .quarkDoubletL (1 / 2) = electricCharge .upQuarkR 0 ∧
     electricCharge .quarkDoubletL (-(1 / 2)) = electricCharge .downQuarkR 0 ∧
     electricCharge .leptonDoubletL (-(1 / 2)) = electricCharge .electronR 0) ∧
    2 * electricCharge .quarkDoubletL (1 / 2) + electricCharge .quarkDoubletL (-(1 / 2)) = 1 ∧
    electricCharge .electronR 0 = -1 ∧
    electricCharge .leptonDoubletL (1 / 2) = 0 ∧
    neutronChargeSM = hydrogenChargeSM + electricCharge .leptonDoubletL (1 / 2) ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) ∧
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) ∧
    ¬ matter_neutrality.consistentWith (Set.Ici (1000 : ℝ)) ∧
    ¬ neutron_charge.consistentWith (Set.Ici (1000 : ℝ)) :=
  ⟨electricCharge_chirality_blind,
   by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by norm_num [neutronChargeSM, hydrogenChargeSM, electricCharge, hypercharge],
   neutronChargeTest_consistent,
   matterNeutralityTest_consistent,
   matter_neutrality_not_consistent_with_charge_excess,
   neutron_charge_not_consistent_with_charge_excess⟩

/-- **Derived `U(4)` partial-row ceiling, `16/7` Cabibbo-angle anomaly pull, and LEP luminosity resolution lock.**
    Connects the four-generation partial-row ceiling `∑_{j<3} ‖U₀ⱼ‖² ≤ 1`
    (`unitary4_row1_partial_normsq_le_one`), the exact `16/7` pull of the direct
    CKM first-row sum (`ckm_direct_row1_pull_eq`), its 2σ exclusion and 3σ inclusion of `1`,
    its 1σ disjointness from the unitarity-imposed global fit (`ckm_direct_disjoint_from_fit`),
    and the resolution of the historic LEP `N_ν` deficit (`lep_nnu_deficit_resolved_by_luminosity_correction`)
    alongside the refutation of a fourth light neutrino species. -/
theorem charge_unitarity_w6_ckm_anomaly_and_lep_resolution_matches_derived :
    (∀ U : Matrix.unitaryGroup (Fin 4) ℂ,
      (∑ j : Fin 3, ‖(U : Matrix (Fin 4) (Fin 4) ℂ) 0 (Fin.castSucc j)‖ ^ 2) ≤ 1) ∧
    (1 - ckm_row1_direct_sum.value) / ckm_row1_direct_sum.uncertainty = 16 / 7 ∧
    (1 : ℝ) ∉ Set.Icc
      ((ckm_row1_direct_sum.value : ℝ) - 2 * ckm_row1_direct_sum.uncertainty)
      ((ckm_row1_direct_sum.value : ℝ) + 2 * ckm_row1_direct_sum.uncertainty) ∧
    (1 : ℝ) ∈ Set.Icc
      ((ckm_row1_direct_sum.value : ℝ) - 3 * ckm_row1_direct_sum.uncertainty)
      ((ckm_row1_direct_sum.value : ℝ) + 3 * ckm_row1_direct_sum.uncertainty) ∧
    ckm_row1_direct_sum.disjointFrom ckm_row1_sum_sq ∧
    ((3 : ℝ) ∉ neutrino_generations_lep.interval ∧
     (3 : ℝ) ∈ neutrino_generations_lep_corrected.interval) ∧
    ¬ neutrino_generations_lep_corrected.consistentWith (Set.Ioo (7 / 2 : ℝ) (9 / 2)) :=
  ⟨unitary4_row1_partial_normsq_le_one,
   ckm_direct_row1_pull_eq,
   unitarity_point_not_mem_ckm_direct_2sigma,
   unitarity_point_mem_ckm_direct_3sigma,
   ckm_direct_disjoint_from_fit,
   lep_nnu_deficit_resolved_by_luminosity_correction,
   neutrino_count_corrected_not_consistent_with_four⟩

/-- **Derived single-generation chiral electric-charge cancellation (`3 Q(Q_L) + Q(L_L) = 0`), right-handed charge balance, and exact neutrality windows.**
    Proves that the sum of electric charges across a complete three-colour left-handed
    quark doublet plus lepton doublet vanishes identically (`3 (Q(u_L) + Q(d_L)) + (Q(ν_L) + Q(e_L)) = 0`),
    as does the right-handed singlet sum (`3 (Q(u_R) + Q(d_R)) + Q(e_R) = 0`), and
    certifies the exact rational 1σ intervals of `neutron_charge` (`[-1, 3/5]`) and
    `matter_neutrality` (`[-6/5, 1]`) containing the derived SM zero charges. -/
theorem charge_unitarity_w14_generation_anomaly_cancellation_and_neutrality_window_matches_derived :
    3 * (electricCharge .quarkDoubletL (1 / 2) + electricCharge .quarkDoubletL (-(1 / 2))) +
      (electricCharge .leptonDoubletL (1 / 2) + electricCharge .leptonDoubletL (-(1 / 2))) = 0 ∧
    3 * (electricCharge .upQuarkR 0 + electricCharge .downQuarkR 0) +
      electricCharge .electronR 0 = 0 ∧
    neutron_charge.interval = Set.Icc (-1 : ℝ) (3 / 5) ∧
    matter_neutrality.interval = Set.Icc (-6 / 5 : ℝ) 1 ∧
    ((neutronChargeSM : ℚ) : ℝ) ∈ neutron_charge.interval ∧
    ((hydrogenChargeSM : ℚ) : ℝ) ∈ matter_neutrality.interval :=
  ⟨by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by unfold Measurement.interval; simp [neutron_charge]; norm_num,
   by unfold Measurement.interval; simp [matter_neutrality]; norm_num,
   neutron_charge_matches_derived.2.2,
   matter_neutrality_matches_derived.2.2⟩

/-- **Derived Bhabha luminosity shift `+123/10000`, fourfold `N_ν = 3` residual reduction, and direct CKM unitarity deficit `16/10000`.**
    Proves that the Janot–Jadach Bhabha luminosity correction shifts `N_ν` upward by
    `123/10000` (`+0.0123`) while shrinking its 1σ uncertainty by `8/10000`, reduces the
    deficit `3 − N_ν` from `160/10000` to `37/10000` (by more than a factor of 4), and
    locks the direct first-row CKM deficit `1 − |V_ud|² − |V_us|² = 16/10000` alongside
    `CKMDirectRow1Test` and `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_unitarity_w14_lep_luminosity_shift_and_unitarity_deficit_matches_derived :
    (neutrino_generations_lep_corrected.value : ℝ) - neutrino_generations_lep.value = 123 / 10000 ∧
    (neutrino_generations_lep.uncertainty : ℝ) -
      neutrino_generations_lep_corrected.uncertainty = 8 / 10000 ∧
    3 - (neutrino_generations_lep_corrected.value : ℝ) = 37 / 10000 ∧
    3 - (neutrino_generations_lep.value : ℝ) = 160 / 10000 ∧
    4 * (3 - (neutrino_generations_lep_corrected.value : ℝ)) <
      3 - (neutrino_generations_lep.value : ℝ) ∧
    1 - (ckm_row1_direct_sum.value : ℝ) = 16 / 10000 ∧
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [neutrino_generations_lep_corrected, neutrino_generations_lep]; norm_num,
   by simp [neutrino_generations_lep_corrected, neutrino_generations_lep]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep]; norm_num,
   by simp [neutrino_generations_lep_corrected, neutrino_generations_lep]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   ckmDirectRow1Test_consistent,
   neutrinoCountCorrectedTest_consistent⟩

/-- **Derived fractional quark charges (`+2/3`, `−1/3`), weak-isospin unit charge step, and exact `1/4σ` and `1/11σ` neutrality pulls.**
    Proves that `Q(u_L) = 2/3`, `Q(d_L) = −1/3`, and the weak-isospin doublet step satisfies
    `Q(u_L) − Q(d_L) = 1`, and computes the exact rational neutrality pulls
    `|q_n − Q_SM(n)| / σ_n = 1/4` and `|q_H − Q_SM(H)| / σ_H = 1/11` alongside
    `NeutronChargeTest` and `MatterNeutralityTest` consistency. -/
theorem charge_unitarity_w18_fractional_quark_charges_and_sub_quarter_sigma_neutrality_pulls_matches_derived :
    electricCharge .quarkDoubletL (1 / 2) = 2 / 3 ∧
    electricCharge .quarkDoubletL (-(1 / 2)) = -(1 / 3) ∧
    electricCharge .quarkDoubletL (1 / 2) - electricCharge .quarkDoubletL (-(1 / 2)) = 1 ∧
    |(neutron_charge.value : ℝ) - neutronChargeSM| / neutron_charge.uncertainty = 1 / 4 ∧
    |(matter_neutrality.value : ℝ) - hydrogenChargeSM| / matter_neutrality.uncertainty = 1 / 11 ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) ∧
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) :=
  ⟨by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by simp [neutron_charge, neutronChargeSM_eq_zero]; norm_num,
   by simp [matter_neutrality, hydrogenChargeSM_eq_zero]; norm_num,
   neutronChargeTest_consistent,
   matterNeutralityTest_consistent⟩

/-- **Derived exact `1/2σ` corrected LEP neutrino-species pull, 1σ intervals for `N_ν^corr` and direct CKM row-1 sum, and global-vs-direct CKM shift.**
    Proves that `(3 − N_ν^corr) / σ_corr = 1/2` (`37/74`), locks the exact rational 1σ intervals
    `neutrino_generations_lep_corrected.interval = [29889/10000, 30037/10000]` and
    `ckm_row1_direct_sum.interval = [9977/10000, 9991/10000]`, computes the exact rational
    shift `633169 / 400000000` between the global-fit and direct first-row CKM sums, and
    bundles `CKMDirectRow1Test` and `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_unitarity_w18_lep_corrected_half_sigma_pull_and_direct_ckm_intervals_matches_derived :
    (3 - (neutrino_generations_lep_corrected.value : ℝ)) /
      neutrino_generations_lep_corrected.uncertainty = 1 / 2 ∧
    neutrino_generations_lep_corrected.interval = Set.Icc (29889 / 10000 : ℝ) (30037 / 10000) ∧
    ckm_row1_direct_sum.interval = Set.Icc (9977 / 10000 : ℝ) (9991 / 10000) ∧
    (ckm_row1_sum_sq.value : ℝ) - ckm_row1_direct_sum.value = 633169 / 400000000 ∧
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [neutrino_generations_lep_corrected]; norm_num,
   by unfold Measurement.interval; simp [neutrino_generations_lep_corrected]; norm_num,
   by unfold Measurement.interval; simp [ckm_row1_direct_sum]; norm_num,
   by simp [ckm_row1_sum_sq, ckm_row1_direct_sum]; norm_num,
   ckmDirectRow1Test_consistent,
   neutrinoCountCorrectedTest_consistent⟩

/-- **Derived `U(1)_Y` hypercharge assignments (`1/6`, `2/3`, `−1/3`, `−1/2`, `−1`), chiral hypercharge cancellation, and neutrality central-value membership.**
    Proves the exact rational weak hypercharges across all five SM representation types,
    establishes left-handed (`3 Y(Q_L) + Y(L_L) = 0`) and right-handed (`3 (Y(u_R) + Y(d_R)) + Y(e_R) = 0`)
    per-generation hypercharge cancellation, and verifies that the measured central values of
    `neutron_charge` and `matter_neutrality` lie inside `[-1, 3/5]` and `[-6/5, 1]` respectively. -/
theorem charge_unitarity_w22_hypercharge_cancellation_and_neutrality_bounds_matches_derived :
    hypercharge .quarkDoubletL = 1 / 6 ∧
    hypercharge .upQuarkR = 2 / 3 ∧
    hypercharge .downQuarkR = -(1 / 3) ∧
    hypercharge .leptonDoubletL = -(1 / 2) ∧
    hypercharge .electronR = -1 ∧
    3 * hypercharge .quarkDoubletL + hypercharge .leptonDoubletL = 0 ∧
    3 * (hypercharge .upQuarkR + hypercharge .downQuarkR) + hypercharge .electronR = 0 ∧
    (neutron_charge.value : ℝ) ∈ Set.Icc (-1 : ℝ) (3 / 5) ∧
    (matter_neutrality.value : ℝ) ∈ Set.Icc (-6 / 5 : ℝ) 1 ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) :=
  ⟨by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by rw [Set.mem_Icc]; simp [neutron_charge]; norm_num,
   by rw [Set.mem_Icc]; simp [matter_neutrality]; norm_num,
   neutronChargeTest_consistent⟩

/-- **Derived `10037 / 74 > 135σ` four-species and `9963 / 74 > 134σ` two-species exclusion pulls for corrected LEP `N_ν`, and refutation of `[1.9, 2.1]`.**
    Proves that the luminosity-corrected LEP neutrino count `N_ν = 2.9963 ± 0.0074` excludes
    `N_ν = 4` by `10037 / 74 > 135` standard deviations and `N_ν = 2` by `9963 / 74 > 134`
    standard deviations, refutes the two-generation band `[19/10, 21/10]`, and conjoins
    `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_unitarity_w22_lep_corrected_two_and_four_species_pulls_matches_derived :
    (4 - (neutrino_generations_lep_corrected.value : ℝ)) /
      neutrino_generations_lep_corrected.uncertainty = 10037 / 74 ∧
    (135 : ℝ) < (4 - (neutrino_generations_lep_corrected.value : ℝ)) /
      neutrino_generations_lep_corrected.uncertainty ∧
    ((neutrino_generations_lep_corrected.value : ℝ) - 2) /
      neutrino_generations_lep_corrected.uncertainty = 9963 / 74 ∧
    (134 : ℝ) < ((neutrino_generations_lep_corrected.value : ℝ) - 2) /
      neutrino_generations_lep_corrected.uncertainty ∧
    ¬ neutrino_generations_lep_corrected.consistentWith (Set.Icc (19 / 10 : ℝ) (21 / 10)) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by
     intro h
     have hv := (Measurement.consistentWith_Icc_iff
       neutrino_generations_lep_corrected (19 / 10) (21 / 10)).mp h
     simp [neutrino_generations_lep_corrected] at hv
     linarith [hv.2],
   neutrinoCountCorrectedTest_consistent⟩

/-- **Derived nucleon isospin charge step `Q(p) − Q(n) = 1`, exact neutrality central-value sum and difference (`−3/10` and `1/10`), and uncertainty ratio `11/8`.**
    Proves that the proton–neutron quark-composite charge difference `(2 Q(u_L) + Q(d_L)) − neutronChargeSM`
    equals `1` with `neutronChargeSM = 0` and `hydrogenChargeSM = 0`, computes the exact rational
    difference (`1/10`), sum (`−3/10`), and 1σ uncertainty ratio (`11/8`) of `matter_neutrality` and
    `neutron_charge`, and bundles `NeutronChargeTest` and `MatterNeutralityTest` consistency. -/
theorem charge_unitarity_w26_nucleon_isospin_charge_step_and_combined_neutrality_window_matches_derived :
    (2 * electricCharge .quarkDoubletL (1 / 2) + electricCharge .quarkDoubletL (-(1 / 2))) -
      neutronChargeSM = 1 ∧
    neutronChargeSM = 0 ∧
    hydrogenChargeSM = 0 ∧
    (matter_neutrality.value : ℝ) - neutron_charge.value = 1 / 10 ∧
    (matter_neutrality.value : ℝ) + neutron_charge.value = -(3 / 10) ∧
    (matter_neutrality.uncertainty : ℝ) / neutron_charge.uncertainty = 11 / 8 ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) ∧
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) :=
  ⟨by norm_num [neutronChargeSM, electricCharge, hypercharge],
   neutronChargeSM_eq_zero,
   hydrogenChargeSM_eq_zero,
   by simp [matter_neutrality, neutron_charge]; norm_num,
   by simp [matter_neutrality, neutron_charge]; norm_num,
   by simp [matter_neutrality, neutron_charge]; norm_num,
   neutronChargeTest_consistent,
   matterNeutralityTest_consistent⟩

/-- **Derived exact 2σ (`[9970/10000, 9998/10000]`) and 3σ (`[9963/10000, 10005/10000]`) edges of the direct CKM row-1 sum and common `299/100` LEP 1σ overlap witness.**
    Computes the exact rational 2σ and 3σ interval endpoints of `ckm_row1_direct_sum` witnessing the
    Cabibbo-angle anomaly transition across `1`, proves that `299/100` (`2.99`) lies in both the
    legacy (`neutrino_generations_lep`) and luminosity-corrected (`neutrino_generations_lep_corrected`)
    1σ intervals, and bundles `CKMDirectRow1Test` and `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_unitarity_w26_ckm_direct_3sigma_window_and_lep_overlap_witness_matches_derived :
    (ckm_row1_direct_sum.value : ℝ) - 2 * ckm_row1_direct_sum.uncertainty = 9970 / 10000 ∧
    (ckm_row1_direct_sum.value : ℝ) + 2 * ckm_row1_direct_sum.uncertainty = 9998 / 10000 ∧
    (ckm_row1_direct_sum.value : ℝ) - 3 * ckm_row1_direct_sum.uncertainty = 9963 / 10000 ∧
    (ckm_row1_direct_sum.value : ℝ) + 3 * ckm_row1_direct_sum.uncertainty = 10005 / 10000 ∧
    (299 / 100 : ℝ) ∈ neutrino_generations_lep.interval ∧
    (299 / 100 : ℝ) ∈ neutrino_generations_lep_corrected.interval ∧
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [ckm_row1_direct_sum]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   by unfold Measurement.interval; rw [Set.mem_Icc]; simp [neutrino_generations_lep]; norm_num,
   by unfold Measurement.interval; rw [Set.mem_Icc]; simp [neutrino_generations_lep_corrected]; norm_num,
   ckmDirectRow1Test_consistent,
   neutrinoCountCorrectedTest_consistent⟩

/-- **Derived per-generation `[U(1)_Y]³` cubic (`-2/9` left and right) and `[SU(3)_c]² U(1)_Y` mixed gauge anomaly cancellation and exact 2σ neutrality intervals.**
    Proves that both the left-handed (`3 × 2 Y(Q_L)³ + 2 Y(L_L)³`) and right-handed
    (`3 Y(u_R)³ + 3 Y(d_R)³ + Y(e_R)³`) cubic hypercharge sums equal `-2/9` so their chiral
    difference vanishes, that the mixed colour-hypercharge anomaly `2 Y(Q_L) - (Y(u_R) + Y(d_R))`
    vanishes, and locks the exact 2σ endpoints of `neutron_charge` (`[-9/5, 7/5]`) and
    `matter_neutrality` (`[-23/10, 21/10]`) alongside `NeutronChargeTest` and `MatterNeutralityTest` consistency. -/
theorem charge_unitarity_w30_cubic_hypercharge_anomaly_and_neutrality_2sigma_windows_matches_derived :
    3 * 2 * (hypercharge .quarkDoubletL) ^ 3 + 2 * (hypercharge .leptonDoubletL) ^ 3 = -(2 / 9) ∧
    3 * (hypercharge .upQuarkR) ^ 3 + 3 * (hypercharge .downQuarkR) ^ 3 +
      (hypercharge .electronR) ^ 3 = -(2 / 9) ∧
    (3 * 2 * (hypercharge .quarkDoubletL) ^ 3 + 2 * (hypercharge .leptonDoubletL) ^ 3) -
      (3 * (hypercharge .upQuarkR) ^ 3 + 3 * (hypercharge .downQuarkR) ^ 3 +
        (hypercharge .electronR) ^ 3) = 0 ∧
    2 * hypercharge .quarkDoubletL - (hypercharge .upQuarkR + hypercharge .downQuarkR) = 0 ∧
    (neutron_charge.value : ℝ) - 2 * neutron_charge.uncertainty = -(9 / 5) ∧
    (neutron_charge.value : ℝ) + 2 * neutron_charge.uncertainty = 7 / 5 ∧
    (matter_neutrality.value : ℝ) - 2 * matter_neutrality.uncertainty = -(23 / 10) ∧
    (matter_neutrality.value : ℝ) + 2 * matter_neutrality.uncertainty = 21 / 10 ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) ∧
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) :=
  ⟨by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by norm_num [hypercharge],
   by simp [neutron_charge]; norm_num,
   by simp [neutron_charge]; norm_num,
   by simp [matter_neutrality]; norm_num,
   by simp [matter_neutrality]; norm_num,
   neutronChargeTest_consistent,
   matterNeutralityTest_consistent⟩

/-- **Derived direct-to-global CKM row-1 deficit ratio `640000 / 6831 ∈ [93, 94]`, corrected LEP 2σ window `[5963/2000, 30111/10000]`, and refutation of `[12/5, 13/5]`.**
    Proves that the ratio of the direct CKM row-1 deficit `1 - ckm_row1_direct_sum.value` to the
    unitarity-fit deficit `1 - ckm_row1_sum_sq.value` equals `640000 / 6831 ∈ [93, 94]`, computes
    the exact 2σ endpoints of `neutrino_generations_lep_corrected`, and refutes `Set.Icc (12 / 5) (13 / 5)`
    alongside `CKMDirectRow1Test` and `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_unitarity_w30_ckm_direct_vs_fit_deficit_ratio_and_lep_corrected_2sigma_window_matches_derived :
    (1 - (ckm_row1_direct_sum.value : ℝ)) / (1 - (ckm_row1_sum_sq.value : ℝ)) =
      640000 / 6831 ∧
    (1 - (ckm_row1_direct_sum.value : ℝ)) / (1 - (ckm_row1_sum_sq.value : ℝ)) ∈
      Set.Icc (93 : ℝ) 94 ∧
    (neutrino_generations_lep_corrected.value : ℝ) -
      2 * neutrino_generations_lep_corrected.uncertainty = 5963 / 2000 ∧
    (neutrino_generations_lep_corrected.value : ℝ) +
      2 * neutrino_generations_lep_corrected.uncertainty = 30111 / 10000 ∧
    ¬ neutrino_generations_lep_corrected.consistentWith (Set.Icc (12 / 5 : ℝ) (13 / 5)) ∧
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [ckm_row1_direct_sum, ckm_row1_sum_sq]; norm_num,
   by rw [Set.mem_Icc]; simp [ckm_row1_direct_sum, ckm_row1_sum_sq]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by
     intro h
     have hv := (Measurement.consistentWith_Icc_iff
       neutrino_generations_lep_corrected (12 / 5) (13 / 5)).mp h
     simp [neutrino_generations_lep_corrected] at hv
     linarith [hv.2],
   ckmDirectRow1Test_consistent,
   neutrinoCountCorrectedTest_consistent⟩

/-- **Derived per-generation chiral `∑ Q² = 8/3` QED trace equality and 3σ neutrality windows (`[-13/5, 11/5]`, `[-17/5, 16/5]`).**
    Proves that the sum of squared electric charges across a complete single-generation left-handed
    multiplet (`3 (Q(u_L)² + Q(d_L)²) + (Q(ν_L)² + Q(e_L)²)`) and right-handed multiplet
    (`3 (Q(u_R)² + Q(d_R)²) + Q(e_R)²`) both equal `8/3` with zero chiral difference, and locks
    the exact 3σ endpoints of `neutron_charge` (`[-13/5, 11/5]`) and `matter_neutrality` (`[-17/5, 16/5]`)
    alongside `NeutronChargeTest` and `MatterNeutralityTest` consistency. -/
theorem charge_w34_q_sq_sum_matches_derived :
    3 * ((electricCharge .quarkDoubletL (1 / 2)) ^ 2 +
      (electricCharge .quarkDoubletL (-(1 / 2))) ^ 2) +
      ((electricCharge .leptonDoubletL (1 / 2)) ^ 2 +
        (electricCharge .leptonDoubletL (-(1 / 2))) ^ 2) = 8 / 3 ∧
    3 * ((electricCharge .upQuarkR 0) ^ 2 + (electricCharge .downQuarkR 0) ^ 2) +
      (electricCharge .electronR 0) ^ 2 = 8 / 3 ∧
    (3 * ((electricCharge .quarkDoubletL (1 / 2)) ^ 2 +
      (electricCharge .quarkDoubletL (-(1 / 2))) ^ 2) +
      ((electricCharge .leptonDoubletL (1 / 2)) ^ 2 +
        (electricCharge .leptonDoubletL (-(1 / 2))) ^ 2)) -
      (3 * ((electricCharge .upQuarkR 0) ^ 2 + (electricCharge .downQuarkR 0) ^ 2) +
        (electricCharge .electronR 0) ^ 2) = 0 ∧
    (neutron_charge.value : ℝ) - 3 * neutron_charge.uncertainty = -(13 / 5) ∧
    (neutron_charge.value : ℝ) + 3 * neutron_charge.uncertainty = 11 / 5 ∧
    (matter_neutrality.value : ℝ) - 3 * matter_neutrality.uncertainty = -(17 / 5) ∧
    (matter_neutrality.value : ℝ) + 3 * matter_neutrality.uncertainty = 16 / 5 ∧
    TestablePrediction.isConsistent (alpha := NeutronChargeTest) ∧
    TestablePrediction.isConsistent (alpha := MatterNeutralityTest) :=
  ⟨by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by norm_num [electricCharge, hypercharge],
   by simp [neutron_charge]; norm_num,
   by simp [neutron_charge]; norm_num,
   by simp [matter_neutrality]; norm_num,
   by simp [matter_neutrality]; norm_num,
   neutronChargeTest_consistent,
   matterNeutralityTest_consistent⟩

/-- **Derived corrected LEP 5σ window `[29593/10000, 30333/10000]`, direct CKM 5σ window `[9949/10000, 10019/10000]`, and refutation of `[31/10, 32/10]`.**
    Computes the exact 5σ endpoints of `neutrino_generations_lep_corrected` (`29593/10000` and `30333/10000`)
    and `ckm_row1_direct_sum` (`9949/10000` and `10019/10000`), proves that `3` lies in the 5σ
    corrected LEP window while `[31/10, 32/10]` is refuted, and bundles `CKMDirectRow1Test` and
    `NeutrinoCountCorrectedTest` consistency. -/
theorem charge_w34_lep_5sig_matches_derived :
    (neutrino_generations_lep_corrected.value : ℝ) -
      5 * neutrino_generations_lep_corrected.uncertainty = 29593 / 10000 ∧
    (neutrino_generations_lep_corrected.value : ℝ) +
      5 * neutrino_generations_lep_corrected.uncertainty = 30333 / 10000 ∧
    (3 : ℝ) ∈ Set.Icc
      ((neutrino_generations_lep_corrected.value : ℝ) -
        5 * neutrino_generations_lep_corrected.uncertainty)
      ((neutrino_generations_lep_corrected.value : ℝ) +
        5 * neutrino_generations_lep_corrected.uncertainty) ∧
    (ckm_row1_direct_sum.value : ℝ) - 5 * ckm_row1_direct_sum.uncertainty = 9949 / 10000 ∧
    (ckm_row1_direct_sum.value : ℝ) + 5 * ckm_row1_direct_sum.uncertainty = 10019 / 10000 ∧
    ¬ neutrino_generations_lep_corrected.consistentWith (Set.Icc (31 / 10 : ℝ) (32 / 10)) ∧
    TestablePrediction.isConsistent (alpha := CKMDirectRow1Test) ∧
    TestablePrediction.isConsistent (alpha := NeutrinoCountCorrectedTest) :=
  ⟨by simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [neutrino_generations_lep_corrected]; norm_num,
   by rw [Set.mem_Icc]; simp [neutrino_generations_lep_corrected]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   by simp [ckm_row1_direct_sum]; norm_num,
   by
     intro h
     have hv := (Measurement.consistentWith_Icc_iff
       neutrino_generations_lep_corrected (31 / 10) (32 / 10)).mp h
     simp [neutrino_generations_lep_corrected] at hv
     linarith [hv.1],
   ckmDirectRow1Test_consistent,
   neutrinoCountCorrectedTest_consistent⟩

#check charge_unitarity_w6_beta_decay_charge_conservation_matches_derived
#check charge_unitarity_w6_ckm_anomaly_and_lep_resolution_matches_derived
#check charge_unitarity_w14_generation_anomaly_cancellation_and_neutrality_window_matches_derived
#check charge_unitarity_w14_lep_luminosity_shift_and_unitarity_deficit_matches_derived
#check charge_unitarity_w18_fractional_quark_charges_and_sub_quarter_sigma_neutrality_pulls_matches_derived
#check charge_unitarity_w18_lep_corrected_half_sigma_pull_and_direct_ckm_intervals_matches_derived
#check charge_unitarity_w22_hypercharge_cancellation_and_neutrality_bounds_matches_derived
#check charge_unitarity_w22_lep_corrected_two_and_four_species_pulls_matches_derived
#check charge_unitarity_w26_nucleon_isospin_charge_step_and_combined_neutrality_window_matches_derived
#check charge_unitarity_w26_ckm_direct_3sigma_window_and_lep_overlap_witness_matches_derived
#check charge_unitarity_w30_cubic_hypercharge_anomaly_and_neutrality_2sigma_windows_matches_derived
#check charge_unitarity_w30_ckm_direct_vs_fit_deficit_ratio_and_lep_corrected_2sigma_window_matches_derived
#check charge_w34_q_sq_sum_matches_derived
#check charge_w34_lep_5sig_matches_derived

/-- Concrete instance (Core Principle 6): the derived neutron charge, cast to `ℝ`, is
    the real number `0`, and it sits in the PDG interval. -/
example : ((neutronChargeSM : ℚ) : ℝ) ∈ neutron_charge.interval :=
  neutron_charge_matches_derived.2.2

/-- Concrete instance: the 1σ miss is a strict inequality on the committed rationals,
    `9991 / 10000 < 1`. -/
example : (9991 / 10000 : ℚ) < 1 := by norm_num

end PhysProof

-- ============================================================
-- Mechanical-honesty guards. Every theorem in this file is sorry-free and rests on
-- nothing but Lean's three standard axioms (verified by #print axioms on the wiring:
-- unitary_row1_normsq_sum, lepNeutrinoCountDischarge, electricCharge, hypercharge are
-- all pure-kernel).
namespace PhysProof
assert_no_sorry electricCharge_chirality_blind
assert_no_sorry neutronChargeSM_eq_zero
assert_no_sorry hydrogenChargeSM_eq_zero
assert_no_sorry neutronChargeTest_consistent
assert_no_sorry matterNeutralityTest_consistent
assert_no_sorry ckmDirectRow1Test_consistent
assert_no_sorry neutrinoCountCorrectedTest_consistent
assert_no_sorry neutron_charge_interval_contains_zero
assert_no_sorry matter_neutrality_interval_contains_zero
assert_no_sorry neutron_charge_matches_derived
assert_no_sorry matter_neutrality_matches_derived
assert_no_sorry ckm_direct_row1_upper_edge_lt_one
assert_no_sorry ckm_direct_row1_pull_eq
assert_no_sorry unitarity_point_not_mem_ckm_direct_1sigma
assert_no_sorry unitarity_point_not_mem_ckm_direct_2sigma
assert_no_sorry unitarity_point_mem_ckm_direct_3sigma
assert_no_sorry ckm_direct_row1_not_consistent_with_unitarity
assert_no_sorry ckm_direct_disjoint_from_fit
assert_no_sorry unitary4_row1_partial_normsq_le_one
assert_no_sorry ckm_row1_direct_sum_matches_derived
assert_no_sorry lepCorrectedNeutrinoCountDischarge
assert_no_sorry lep_corrected_nnu_uniquely_three
assert_no_sorry three_mem_lep_corrected_1sigma
assert_no_sorry lep_nnu_deficit_resolved_by_luminosity_correction
assert_no_sorry neutrino_count_corrected_matches_derived
assert_no_sorry matter_neutrality_not_consistent_with_charge_excess
assert_no_sorry lyttleton_bondi_charge_excess_falsified
assert_no_sorry neutron_charge_not_consistent_with_charge_excess
assert_no_sorry charged_neutron_falsified
assert_no_sorry neutrino_count_corrected_not_consistent_with_four
assert_no_sorry fourth_light_neutrino_falsified
assert_no_sorry exact_unitarity_at_direct_precision_falsified
assert_no_sorry charge_and_unitarity_dimensions
assert_no_sorry charge_unitarity_w6_beta_decay_charge_conservation_matches_derived
assert_no_sorry charge_unitarity_w6_ckm_anomaly_and_lep_resolution_matches_derived
assert_no_sorry charge_unitarity_w14_generation_anomaly_cancellation_and_neutrality_window_matches_derived
assert_no_sorry charge_unitarity_w14_lep_luminosity_shift_and_unitarity_deficit_matches_derived
assert_no_sorry charge_unitarity_w18_fractional_quark_charges_and_sub_quarter_sigma_neutrality_pulls_matches_derived
assert_no_sorry charge_unitarity_w18_lep_corrected_half_sigma_pull_and_direct_ckm_intervals_matches_derived
assert_no_sorry charge_unitarity_w22_hypercharge_cancellation_and_neutrality_bounds_matches_derived
assert_no_sorry charge_unitarity_w22_lep_corrected_two_and_four_species_pulls_matches_derived
assert_no_sorry charge_unitarity_w26_nucleon_isospin_charge_step_and_combined_neutrality_window_matches_derived
assert_no_sorry charge_unitarity_w26_ckm_direct_3sigma_window_and_lep_overlap_witness_matches_derived
assert_no_sorry charge_unitarity_w30_cubic_hypercharge_anomaly_and_neutrality_2sigma_windows_matches_derived
assert_no_sorry charge_unitarity_w30_ckm_direct_vs_fit_deficit_ratio_and_lep_corrected_2sigma_window_matches_derived
assert_no_sorry charge_w34_q_sq_sum_matches_derived
assert_no_sorry charge_w34_lep_5sig_matches_derived
assert_pure_kernel electricCharge_chirality_blind
assert_pure_kernel neutronChargeSM_eq_zero
assert_pure_kernel hydrogenChargeSM_eq_zero
assert_pure_kernel neutronChargeTest_consistent
assert_pure_kernel matterNeutralityTest_consistent
assert_pure_kernel ckmDirectRow1Test_consistent
assert_pure_kernel neutrinoCountCorrectedTest_consistent
assert_pure_kernel neutron_charge_interval_contains_zero
assert_pure_kernel matter_neutrality_interval_contains_zero
assert_pure_kernel neutron_charge_matches_derived
assert_pure_kernel matter_neutrality_matches_derived
assert_pure_kernel ckm_direct_row1_upper_edge_lt_one
assert_pure_kernel ckm_direct_row1_pull_eq
assert_pure_kernel unitarity_point_not_mem_ckm_direct_1sigma
assert_pure_kernel unitarity_point_not_mem_ckm_direct_2sigma
assert_pure_kernel unitarity_point_mem_ckm_direct_3sigma
assert_pure_kernel ckm_direct_row1_not_consistent_with_unitarity
assert_pure_kernel ckm_direct_disjoint_from_fit
assert_pure_kernel unitary4_row1_partial_normsq_le_one
assert_pure_kernel ckm_row1_direct_sum_matches_derived
assert_pure_kernel lepCorrectedNeutrinoCountDischarge
assert_pure_kernel lep_corrected_nnu_uniquely_three
assert_pure_kernel three_mem_lep_corrected_1sigma
assert_pure_kernel lep_nnu_deficit_resolved_by_luminosity_correction
assert_pure_kernel neutrino_count_corrected_matches_derived
assert_pure_kernel matter_neutrality_not_consistent_with_charge_excess
assert_pure_kernel lyttleton_bondi_charge_excess_falsified
assert_pure_kernel neutron_charge_not_consistent_with_charge_excess
assert_pure_kernel charged_neutron_falsified
assert_pure_kernel neutrino_count_corrected_not_consistent_with_four
assert_pure_kernel fourth_light_neutrino_falsified
assert_pure_kernel exact_unitarity_at_direct_precision_falsified
assert_pure_kernel charge_and_unitarity_dimensions
assert_pure_kernel charge_unitarity_w6_beta_decay_charge_conservation_matches_derived
assert_pure_kernel charge_unitarity_w6_ckm_anomaly_and_lep_resolution_matches_derived
assert_pure_kernel charge_unitarity_w14_generation_anomaly_cancellation_and_neutrality_window_matches_derived
assert_pure_kernel charge_unitarity_w14_lep_luminosity_shift_and_unitarity_deficit_matches_derived
assert_pure_kernel charge_unitarity_w18_fractional_quark_charges_and_sub_quarter_sigma_neutrality_pulls_matches_derived
assert_pure_kernel charge_unitarity_w18_lep_corrected_half_sigma_pull_and_direct_ckm_intervals_matches_derived
assert_pure_kernel charge_unitarity_w22_hypercharge_cancellation_and_neutrality_bounds_matches_derived
assert_pure_kernel charge_unitarity_w22_lep_corrected_two_and_four_species_pulls_matches_derived
assert_pure_kernel charge_unitarity_w26_nucleon_isospin_charge_step_and_combined_neutrality_window_matches_derived
assert_pure_kernel charge_unitarity_w26_ckm_direct_3sigma_window_and_lep_overlap_witness_matches_derived
assert_pure_kernel charge_unitarity_w30_cubic_hypercharge_anomaly_and_neutrality_2sigma_windows_matches_derived
assert_pure_kernel charge_unitarity_w30_ckm_direct_vs_fit_deficit_ratio_and_lep_corrected_2sigma_window_matches_derived
assert_pure_kernel charge_w34_q_sq_sum_matches_derived
assert_pure_kernel charge_w34_lep_5sig_matches_derived
end PhysProof
-- ============================================================


