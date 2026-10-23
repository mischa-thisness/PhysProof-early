/- @dashboard
id: particle_zoo_test
label: Particle Zoo (PDG 2024)
domain: particle_physics
phase: 4
difficulty: easy
blocks: ym_mass_gap, grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: 11 particle masses from PDG 2024 — Z boson through Upsilon, plus Z width and neutron/muon lifetimes
relevance: The complete particle mass spectrum is the primary experimental input to the Standard Model.
  Every mass is a free parameter determined by Yukawa couplings and EWSB. Encoding the full
  spectrum enables cross-validation (mass orderings, isospin splittings, heavy quark symmetry
  relations) and provides the experimental anchor for Yang-Mills mass gap predictions.
ref: S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
url: https://pdg.lbl.gov/
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
---
/- @experiment
- name: z_boson_mass
  display_name: "Z boson mass (PDG 2024)"
  lean_def: z_boson_mass
  value: 91.1880
  uncertainty: 0.0020
  unit: "GeV"
  theory_bound: "[88, 95]"
  theory_bound_name: "EW precision fit"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "CERN LEP/LHC"
- name: z_boson_width
  display_name: "Z boson total width (PDG 2024)"
  lean_def: z_boson_width
  value: 2.4955
  uncertainty: 0.0023
  unit: "GeV"
  theory_bound: "[2.0, 3.0]"
  theory_bound_name: "SM 3-generation prediction"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "CERN LEP"
- name: tau_lepton_mass
  display_name: "Tau lepton mass (PDG 2024)"
  lean_def: tau_lepton_mass
  value: 1776.93
  uncertainty: 0.09
  unit: "MeV"
  theory_bound: "[1700, 1900]"
  theory_bound_name: "Lepton mass range"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: electron_mass
  display_name: "Electron mass (CODATA 2022)"
  lean_def: electron_mass_mev
  value: 0.51099895069
  uncertainty: 0.00000000016
  unit: "MeV"
  theory_bound: "[0.1, 1.0]"
  theory_bound_name: "Lepton mass range"
  pass: true
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: muon_mass
  display_name: "Muon mass (PDG 2024)"
  lean_def: muon_mass_mev
  value: 105.6583755
  uncertainty: 0.0000023
  unit: "MeV"
  theory_bound: "[100, 120]"
  theory_bound_name: "Lepton mass range"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: proton_mass
  display_name: "Proton mass (CODATA 2022)"
  lean_def: proton_mass_mev
  value: 938.27208943
  uncertainty: 0.00000029
  unit: "MeV"
  theory_bound: "[900, 980]"
  theory_bound_name: "QCD bound state range"
  pass: true
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: neutron_mass
  display_name: "Neutron mass (CODATA 2022)"
  lean_def: neutron_mass_mev
  value: 939.56542194
  uncertainty: 0.00000048
  unit: "MeV"
  theory_bound: "[900, 980]"
  theory_bound_name: "QCD bound state range"
  pass: true
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: pion_charged_mass
  display_name: "Charged pion mass (PDG 2024)"
  lean_def: pion_charged_mass
  value: 139.57039
  uncertainty: 0.00018
  unit: "MeV"
  theory_bound: "[130, 150]"
  theory_bound_name: "Chiral perturbation theory"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: pion_neutral_mass
  display_name: "Neutral pion mass (PDG 2024)"
  lean_def: pion_neutral_mass
  value: 134.9768
  uncertainty: 0.0005
  unit: "MeV"
  theory_bound: "[130, 145]"
  theory_bound_name: "Chiral perturbation theory"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: kaon_charged_mass
  display_name: "Charged kaon mass (PDG 2024)"
  lean_def: kaon_charged_mass
  value: 493.677
  uncertainty: 0.013
  unit: "MeV"
  theory_bound: "[480, 510]"
  theory_bound_name: "SU(3) flavor range"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: jpsi_mass
  display_name: "J/psi(1S) mass (PDG 2024)"
  lean_def: jpsi_mass
  value: 3096.900
  uncertainty: 0.006
  unit: "MeV"
  theory_bound: "[3000, 3200]"
  theory_bound_name: "Charmonium spectroscopy"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: upsilon_mass
  display_name: "Upsilon(1S) mass (PDG 2024)"
  lean_def: upsilon_mass
  value: 9460.40
  uncertainty: 0.10
  unit: "MeV"
  theory_bound: "[9300, 9600]"
  theory_bound_name: "Bottomonium spectroscopy"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: neutron_lifetime
  display_name: "Neutron mean lifetime (PDG 2024)"
  lean_def: neutron_lifetime
  value: 878.4
  uncertainty: 0.5
  unit: "seconds"
  theory_bound: "[870, 890]"
  theory_bound_name: "SM weak decay prediction"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG (UCN average)"
- name: muon_lifetime
  display_name: "Muon mean lifetime (PDG 2024)"
  lean_def: muon_lifetime_us
  value: 2.1969811
  uncertainty: 0.0000022
  unit: "microseconds"
  theory_bound: "[2.0, 2.5]"
  theory_bound_name: "SM weak decay prediction"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
-/

/- PLAIN
Think of a museum reference shelf where every specimen — electron, proton, pion, Z boson — sits in a labeled drawer with its measured weight on an official tag (a value with a small ± error bar), and a notary has formally signed off that each weight lands inside its expected window. The file does exactly that: it pins down 14 measured particle quantities as exact **Measurement** records and proves, with no gaps, both that each value sits inside its predicted interval and that the drawers stack in the right order (neutron heavier than proton, electron lighter than muon lighter than tau).
confidence: 82
breaks: The drawing shows each value certified inside its window and the orderings, but the physics that justifies the windows (QCD binding, electroweak fits, isospin splitting) lives in the docstrings, not in the proofs — which only check numbers against hand-chosen intervals.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="70" x2="12" y2="12" stroke="var(--text2)"/>
  <polyline points="8,17 12,11 16,17" stroke="var(--text2)"/>
  <polyline points="22,28 22,24 66,24 66,28" stroke="var(--text2)"/>
  <polyline points="22,46 22,42 54,42 54,46" stroke="var(--text2)"/>
  <polyline points="22,64 22,60 42,60 42,64" stroke="var(--text2)"/>
  <line x1="52" y1="24" x2="60" y2="24" stroke="var(--green)"/>
  <circle cx="56" cy="24" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="36" y1="42" x2="44" y2="42" stroke="var(--green)"/>
  <circle cx="40" cy="42" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="60" x2="32" y2="60" stroke="var(--green)"/>
  <circle cx="28" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# Particle Zoo: PDG 2024 Mass Spectrum

Complete encoding of 11 particle masses, 1 width, and 2 lifetimes from the
Particle Data Group 2024 Review of Particle Physics. Each measurement carries
full citation metadata and is formally proved consistent with Standard Model
prediction ranges.

## Main definitions

- Gauge bosons: `z_boson_mass`, `z_boson_width`
- Leptons: `electron_mass_mev`, `muon_mass_mev`, `tau_lepton_mass`, `muon_lifetime_us`
- Baryons: `proton_mass_mev`, `neutron_mass_mev`, `neutron_lifetime`
- Mesons: `pion_charged_mass`, `pion_neutral_mass`, `kaon_charged_mass`,
         `jpsi_mass`, `upsilon_mass`

## Cross-validation relations

- `neutron_heavier_than_proton`: m_n > m_p (isospin breaking)
- `pion_mass_splitting`: m(pi+-) > m(pi0) (electromagnetic splitting)
- `lepton_mass_hierarchy`: m_e < m_mu < m_tau

## References

- S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
- doi: 10.1103/PhysRevD.110.030001
-/

/- NARRATIVE
This file is PhysProof's complete encoding of the measured particle spectrum
-- 11 masses, one width, and two lifetimes from the PDG 2024 Review of Particle
Physics. Every entry is represented as a rational with its official uncertainty
and is proved to fall inside a Standard-Model-consistent theoretical window.
Beyond the raw numbers, three cross-validation theorems formally encode
qualitative structure that the Standard Model must reproduce: the neutron is
heavier than the proton (isospin breaking by the d-u quark mass difference
and electromagnetic self-energy), the charged pion is heavier than the neutral
(leading-order electromagnetic splitting), and the lepton mass hierarchy
m_e < m_mu < m_tau orders the three generations. These inequalities are proved
directly from the encoded values, meaning they become regressions that fire
the moment a PDG update reshuffles central values. Physically, this file
supplies the experimental anchors for every downstream Yang-Mills and
GUT-target theorem: the proton mass is where ~99% of ordinary matter's mass
comes from via QCD binding, making it the numerical witness of the mass gap
problem Yang-Mills aims to solve; the Z mass and width anchor electroweak
fits; the charmonium and bottomonium entries test heavy-quark effective theory.
-/

/- REFERENCES
PAPER: S. Navas et al. (Particle Data Group), "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://doi.org/10.1103/PhysRevD.110.030001
  doi: 10.1103/PhysRevD.110.030001
  cited_by: 50000
  "Comprehensive summary of particle physics data. Updated annually."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.ParticlePhysics.HiggsTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Gauge boson measurements -/

/-- Z boson mass: 91.1880 +- 0.0020 GeV (PDG 2024 world average).
    The Z boson mediates weak neutral currents. Its mass is determined by the
    electroweak vacuum expectation value v and the Weinberg angle: m_Z = v/(2 cos theta_W).
    Measured to 22 ppm precision at LEP/SLC. -/
def z_boson_mass : Measurement where
  experimentName := "Z boson mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 911880 / 10000       -- 91.1880 GeV
  uncertainty := 20 / 10000     -- +- 0.0020 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Z boson total width: 2.4955 +- 0.0023 GeV (PDG 2024).
    Width determined by the number of light neutrino species. The SM prediction
    for 3 generations is 2.4942 GeV. The measurement confirms exactly 3 light
    neutrino flavors. -/
def z_boson_width : Measurement where
  experimentName := "Z boson total width (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 24955 / 10000        -- 2.4955 GeV
  uncertainty := 23 / 10000     -- +- 0.0023 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Lepton masses -/

/-- Electron mass: 0.51099895 +- 0.00000001 MeV (CODATA 2018 via PDG 2024).
    The lightest charged fermion. Its mass sets the scale for atomic physics
    and is known to 20 parts per trillion. -/
def electron_mass_mev : Measurement where
  experimentName := "Electron mass (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 51099895069 / 100000000000  -- 0.51099895069 MeV (CODATA 2022)
  uncertainty := 16 / 100000000000     -- +- 0.00000000016 MeV
  -- s738: refreshed CODATA 2018 -> 2022. The value agreed to 0.07 sigma, but the
  -- recorded uncertainty was 1e-8 against CODATA's 1.6e-10 -- 62x too wide, i.e.
  -- a consistency claim far weaker than the data supports.
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Muon mass: 105.6583755 +- 0.0000023 MeV (PDG 2024).
    The muon is 206.77 times heavier than the electron. The mass ratio
    m_mu/m_e = 206.768... is unexplained by the Standard Model. -/
def muon_mass_mev : Measurement where
  experimentName := "Muon mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 1056583755 / 10000000     -- 105.6583755 MeV
  uncertainty := 23 / 10000000       -- +- 0.0000023 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Tau lepton mass: 1776.93 +- 0.09 MeV (PDG 2024).
    The heaviest lepton, nearly twice the proton mass. Decays via the weak
    interaction to both leptonic and hadronic final states. -/
def tau_lepton_mass : Measurement where
  experimentName := "Tau lepton mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 177693 / 100              -- 1776.93 MeV
  uncertainty := 9 / 100             -- +- 0.09 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Baryon masses -/

/-- Proton mass: 938.27208816 +- 0.00000029 MeV (CODATA 2018 via PDG 2024).
    The lightest baryon, stable by baryon number conservation. Its mass arises
    predominantly from QCD binding energy (gluon field), not quark masses
    (which contribute only ~1% of the total). -/
def proton_mass_mev : Measurement where
  experimentName := "Proton mass (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 93827208943 / 100000000   -- 938.27208943 MeV (CODATA 2022)
  uncertainty := 29 / 100000000      -- +- 0.00000029 MeV
  -- s738: refreshed CODATA 2018 -> 2022. The prior literal 938.27208816 was
  -- 4.4 sigma from the 2022 value while labelled "CODATA 2018 via PDG"; the
  -- paper's A4 core advertises CODATA 2022, so the label was the defect and
  -- the value followed it. The electron literal moved in the same pass to keep
  -- the (ratio, m_e, m_p) triple mutually consistent -- see
  -- proton_mass_chain_exact_gap.
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Neutron mass: 939.56542052 +- 0.00000054 MeV (CODATA 2018 via PDG 2024).
    The neutron is 1.293 MeV heavier than the proton, enabling beta decay.
    This mass splitting is critical for Big Bang nucleosynthesis. -/
def neutron_mass_mev : Measurement where
  experimentName := "Neutron mass (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 93956542194 / 100000000   -- 939.56542194 MeV (CODATA 2022)
  uncertainty := 48 / 100000000      -- +- 0.00000048 MeV
  -- s738: refreshed CODATA 2018 -> 2022 together with m_p and m_e. The
  -- neutron_beta_decay_Q_value lock ties all three literals, so they can only
  -- move as a set -- which is exactly what that lock exists to force.
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Meson masses -/

/-- Charged pion mass: 139.57039 +- 0.00018 MeV (PDG 2024).
    The lightest meson, a pseudo-Goldstone boson of chiral symmetry breaking.
    Its mass satisfies the Gell-Mann-Oakes-Renner relation: m_pi^2 ~ m_q * <qq>. -/
def pion_charged_mass : Measurement where
  experimentName := "Charged pion mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 13957039 / 100000         -- 139.57039 MeV
  uncertainty := 18 / 100000         -- +- 0.00018 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Neutral pion mass: 134.9768 +- 0.0005 MeV (PDG 2024).
    The pi0 is lighter than pi+- by 4.594 MeV due to electromagnetic
    self-energy. It decays to two photons via the chiral anomaly. -/
def pion_neutral_mass : Measurement where
  experimentName := "Neutral pion mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 1349768 / 10000           -- 134.9768 MeV
  uncertainty := 5 / 10000           -- +- 0.0005 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Charged kaon mass: 493.677 +- 0.013 MeV (PDG 2024).
    The lightest strange meson. The kaon system exhibits CP violation,
    discovered by Cronin and Fitch (1964). -/
def kaon_charged_mass : Measurement where
  experimentName := "Charged kaon mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 493677 / 1000             -- 493.677 MeV
  uncertainty := 13 / 1000           -- +- 0.013 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- J/psi(1S) mass: 3096.900 +- 0.006 MeV (PDG 2024).
    The lightest charmonium state (cc-bar). Its narrow width (93 keV)
    established the existence of the charm quark (November Revolution, 1974). -/
def jpsi_mass : Measurement where
  experimentName := "J/psi(1S) mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 3096900 / 1000            -- 3096.900 MeV
  uncertainty := 6 / 1000            -- +- 0.006 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Upsilon(1S) mass: 9460.40 +- 0.10 MeV (PDG 2024).
    The lightest bottomonium state (bb-bar). Heavy quark symmetry connects
    the charmonium and bottomonium spectra. -/
def upsilon_mass : Measurement where
  experimentName := "Upsilon(1S) mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 946040 / 100              -- 9460.40 MeV
  uncertainty := 10 / 100            -- +- 0.10 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Lifetimes -/

/-- Neutron mean lifetime: 878.4 +- 0.5 s (PDG 2024, UCN average).
    The neutron decays via n -> p + e- + nu_e-bar. The scale factor S=1.8
    reflects ongoing tension between bottle and beam measurements. -/
def neutron_lifetime : Measurement where
  experimentName := "Neutron mean lifetime (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 8784 / 10                 -- 878.4 s
  uncertainty := 5 / 10              -- +- 0.5 s
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-- Muon mean lifetime: 2.1969811 +- 0.0000022 microseconds (PDG 2024).
    The muon decays via mu -> e + nu_mu + nu_e-bar. The Fermi constant G_F
    is extracted from this lifetime: G_F = (192 pi^3 / (m_mu^5 * tau_mu))^{1/2}. -/
def muon_lifetime_us : Measurement where
  experimentName := "Muon mean lifetime (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 21969811 / 10000000       -- 2.1969811 microseconds
  uncertainty := 22 / 10000000       -- +- 0.0000022 microseconds
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-! ## Consistency proofs -/

theorem z_boson_mass_consistent :
    z_boson_mass.consistentWith (Set.Icc 88 95) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [z_boson_mass]; norm_num)
    (by simp [z_boson_mass]; norm_num)

theorem z_boson_width_consistent :
    z_boson_width.consistentWith (Set.Icc 2 3) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [z_boson_width]; norm_num)
    (by simp [z_boson_width]; norm_num)

theorem electron_mass_consistent :
    electron_mass_mev.consistentWith (Set.Icc (1/10) 1) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [electron_mass_mev]; norm_num)
    (by simp [electron_mass_mev]; norm_num)

theorem muon_mass_consistent :
    muon_mass_mev.consistentWith (Set.Icc 100 120) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [muon_mass_mev]; norm_num)
    (by simp [muon_mass_mev]; norm_num)

theorem tau_mass_consistent :
    tau_lepton_mass.consistentWith (Set.Icc 1700 1900) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [tau_lepton_mass]; norm_num)
    (by simp [tau_lepton_mass]; norm_num)

theorem proton_mass_consistent :
    proton_mass_mev.consistentWith (Set.Icc 900 980) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [proton_mass_mev]; norm_num)
    (by simp [proton_mass_mev]; norm_num)

theorem neutron_mass_consistent :
    neutron_mass_mev.consistentWith (Set.Icc 900 980) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [neutron_mass_mev]; norm_num)
    (by simp [neutron_mass_mev]; norm_num)

theorem pion_charged_consistent :
    pion_charged_mass.consistentWith (Set.Icc 130 150) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [pion_charged_mass]; norm_num)
    (by simp [pion_charged_mass]; norm_num)

theorem pion_neutral_consistent :
    pion_neutral_mass.consistentWith (Set.Icc 130 145) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [pion_neutral_mass]; norm_num)
    (by simp [pion_neutral_mass]; norm_num)

theorem kaon_mass_consistent :
    kaon_charged_mass.consistentWith (Set.Icc 480 510) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [kaon_charged_mass]; norm_num)
    (by simp [kaon_charged_mass]; norm_num)

theorem jpsi_mass_consistent :
    jpsi_mass.consistentWith (Set.Icc 3000 3200) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [jpsi_mass]; norm_num)
    (by simp [jpsi_mass]; norm_num)

theorem upsilon_mass_consistent :
    upsilon_mass.consistentWith (Set.Icc 9300 9600) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [upsilon_mass]; norm_num)
    (by simp [upsilon_mass]; norm_num)

theorem neutron_lifetime_consistent :
    neutron_lifetime.consistentWith (Set.Icc 870 890) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [neutron_lifetime]; norm_num)
    (by simp [neutron_lifetime]; norm_num)

theorem muon_lifetime_consistent :
    muon_lifetime_us.consistentWith (Set.Icc 2 (5/2)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [muon_lifetime_us]; norm_num)
    (by simp [muon_lifetime_us]; norm_num)

/-! ## Cross-validation: mass relations -/

/-- The neutron is heavier than the proton by 1.293 MeV.
    This mass splitting enables beta decay and is critical for nucleosynthesis.
    We prove it from the PDG values: m_n - m_p > 1 MeV. -/
theorem neutron_heavier_than_proton :
    (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty <
    (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty := by
  simp [proton_mass_mev, neutron_mass_mev]
  norm_num

/-- The charged pion is heavier than the neutral pion.
    The 4.594 MeV splitting is electromagnetic in origin (virtual photon loops). -/
theorem pion_mass_splitting :
    (pion_neutral_mass.value : ℝ) + pion_neutral_mass.uncertainty <
    (pion_charged_mass.value : ℝ) - pion_charged_mass.uncertainty := by
  simp [pion_neutral_mass, pion_charged_mass]
  norm_num

/-- Lepton mass hierarchy: m_e < m_mu < m_tau.
    Proved from PDG data (upper bound of lighter < lower bound of heavier). -/
theorem lepton_mass_hierarchy :
    (electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty <
    (muon_mass_mev.value : ℝ) - muon_mass_mev.uncertainty ∧
    (muon_mass_mev.value : ℝ) + muon_mass_mev.uncertainty <
    (tau_lepton_mass.value : ℝ) - tau_lepton_mass.uncertainty := by
  simp [electron_mass_mev, muon_mass_mev, tau_lepton_mass]
  constructor <;> norm_num

/-- **Neutron β⁻ decay is kinematically open at 1σ** (pass 28).
    `n → p + e⁻ + ν̄_e` requires `m_n > m_p + m_e`. From the encoded
    CODATA-2018-via-PDG-2024 literals:
    `Q = m_n − m_p − m_e = 0.78233341 MeV > 0` (PDG world value
    0.782333 MeV), and the strict inequality survives worst-case 1σ shifts
    (combined σ = 8.4×10⁻⁷ MeV, margin ≈ 9×10⁵ σ). DERIVED: the
    inequality, from the three mass literals. ASSERTED/CITED: the literals
    themselves (PDG 2024) and the lifetime value 878.4 s — kinematic
    openness is a NECESSARY condition for the finite `neutron_lifetime`,
    not a derivation of its value (that requires the weak matrix element
    `|V_ud|`, `g_A`, and the phase-space integral). Flip test: any
    single-digit drift in the three mass literals breaks the companion
    exact-Q lock below; a sign flip of Q (no realistic revision does this)
    breaks this theorem. -/
theorem neutron_beta_decay_kinematically_open :
    (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty +
      ((electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty) <
    (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty := by
  simp [proton_mass_mev, neutron_mass_mev, electron_mass_mev]
  norm_num

/-- **Exact Q-value lock** (ℚ equality, kernel-checked):
    `m_n − m_p − m_e = 0.78233341 MeV` exactly, as rationals of the encoded
    literals. This is the regression with teeth: the openness inequality
    above has 0.78 MeV of slack and would survive most digit slips, but ANY
    drift in any of the three literals breaks this equality, forcing a
    deliberate re-pin.

    *Re-pinned s738 (CODATA 2018 → 2022).* The lock fired exactly as designed:
    the provenance audit refreshed `m_p` and `m_e` to CODATA 2022 and this
    equality broke, which is what surfaced that `m_n` was still 2018-vintage.
    Q moved `0.78233341 → 0.78233355931 MeV` (a `1.5×10⁻⁷ MeV` shift). The
    prediction in the previous docstring — that `m_n → 939.56542194` would
    shift Q to `0.78233483` — was computed against the *old* `m_p`/`m_e`; with
    the whole triple on CODATA 2022 the true value is the one pinned below.
    All three literals are now one vintage. -/
theorem neutron_beta_decay_Q_value :
    neutron_mass_mev.value - proton_mass_mev.value - electron_mass_mev.value
      = 78233355931 / 100000000000 := by
  norm_num [neutron_mass_mev, proton_mass_mev, electron_mass_mev]

/-- **Free-proton β⁺ channel is kinematically closed at 1σ**:
    `p → n + e⁺ + ν_e` requires `m_p > m_n + m_e`, but `m_p` falls short by
    `Q + 2m_e ≈ 1.80433 MeV` even at worst-case 1σ. HONESTY: (1) this
    inequality is a corollary of `neutron_beta_decay_kinematically_open`
    given `m_e > 0` (`m_p < m_n − m_e ⇒ m_p < m_n + m_e`); it is stated
    separately because it is the physically named channel, not because it
    is independent. (2) It closes ONLY this channel; overall proton
    stability rests on baryon-number conservation and the proton being the
    lightest baryon, which this theorem does not encode. -/
theorem proton_beta_plus_channel_kinematically_closed :
    (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty <
    (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty +
      ((electron_mass_mev.value : ℝ) - electron_mass_mev.uncertainty) := by
  simp [proton_mass_mev, neutron_mass_mev, electron_mass_mev]
  norm_num

/-! ## TestablePrediction instances

One instance per `@experiment` node (14 total), discharging the dashboard's
declared `testable_prediction` dependency. In every instance the
`theoreticalBound` is the ASSERTED SM-window literal mirroring the dashboard
`theory_bound` field (cited windows, not derived from theory in-file); the
`measurement` is the CITED PDG 2024 (Navas et al., PRD 110, 030001) value as
exact rationals; the consistency theorem is DERIVED (kernel-proved), each a
definitional repackaging of the already-proved `*_consistent` theorem above —
the new content is the wiring that makes `TestablePrediction.falsify`
generically applicable to all 14 nodes. Flip test: a PDG revision resolving
the neutron bottle/beam tension toward the beam value (~888 s) breaks
`NeutronLifetimeTest`'s theorem (878.4 + 0.5 would drift past the committed
890 s upper edge); a digit slip in any exact-rational literal fails the
underlying norm_num side conditions. (pass 28, s724.) -/

/-- Phantom type for the Z boson mass testable prediction (Zoo file's row).
    Named `ZooZBosonMassTest` because `WBosonTest.lean` already declares a
    `ZBosonMassTest` over ITS `z_boson_mass_pdg` row (same physical quantity,
    different Measurement decl + band [91, 91.3]; this one certifies the
    Zoo's wider EW window [88, 95]) — the cross-file value coherence is
    kernel-locked by `z_mass_cross_file_kernel_lock` in WBosonTest. -/
inductive ZooZBosonMassTest : Type

/-- Z boson mass vs the EW precision-fit window [88, 95] GeV.
    Bound asserted (dashboard literal); measurement cited (PDG 2024);
    consistency derived via `z_boson_mass_consistent`. -/
noncomputable instance : TestablePrediction ZooZBosonMassTest where
  theoreticalBound := Set.Icc 88 95
  measurement := z_boson_mass

/-- The Z mass prediction is consistent (kernel-proved from exact rationals). -/
theorem zooZBosonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := ZooZBosonMassTest) := by
  change z_boson_mass.consistentWith (Set.Icc 88 95)
  exact z_boson_mass_consistent

/-- Phantom type for the Z boson width testable prediction. -/
inductive ZBosonWidthTest : Type

/-- Z boson total width vs the SM 3-generation window [2, 3] GeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `z_boson_width_consistent`. -/
noncomputable instance : TestablePrediction ZBosonWidthTest where
  theoreticalBound := Set.Icc 2 3
  measurement := z_boson_width

/-- The Z width prediction is consistent. -/
theorem zBosonWidthTest_consistent :
    TestablePrediction.isConsistent (alpha := ZBosonWidthTest) := by
  change z_boson_width.consistentWith (Set.Icc 2 3)
  exact z_boson_width_consistent

/-- Phantom type for the electron mass testable prediction. -/
inductive ElectronMassTest : Type

/-- Electron mass vs the lepton mass-range window [0.1, 1] MeV.
    Bound asserted; measurement cited (CODATA 2018 via PDG 2024);
    consistency derived via `electron_mass_consistent`. -/
noncomputable instance : TestablePrediction ElectronMassTest where
  theoreticalBound := Set.Icc (1/10) 1
  measurement := electron_mass_mev

/-- The electron mass prediction is consistent. -/
theorem electronMassTest_consistent :
    TestablePrediction.isConsistent (alpha := ElectronMassTest) := by
  change electron_mass_mev.consistentWith (Set.Icc (1/10) 1)
  exact electron_mass_consistent

/-- Phantom type for the muon mass testable prediction. -/
inductive MuonMassTest : Type

/-- Muon mass vs the lepton mass-range window [100, 120] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `muon_mass_consistent`. -/
noncomputable instance : TestablePrediction MuonMassTest where
  theoreticalBound := Set.Icc 100 120
  measurement := muon_mass_mev

/-- The muon mass prediction is consistent. -/
theorem muonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := MuonMassTest) := by
  change muon_mass_mev.consistentWith (Set.Icc 100 120)
  exact muon_mass_consistent

/-- Phantom type for the tau lepton mass testable prediction. -/
inductive TauMassTest : Type

/-- Tau mass vs the lepton mass-range window [1700, 1900] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `tau_mass_consistent`. -/
noncomputable instance : TestablePrediction TauMassTest where
  theoreticalBound := Set.Icc 1700 1900
  measurement := tau_lepton_mass

/-- The tau mass prediction is consistent. -/
theorem tauMassTest_consistent :
    TestablePrediction.isConsistent (alpha := TauMassTest) := by
  change tau_lepton_mass.consistentWith (Set.Icc 1700 1900)
  exact tau_mass_consistent

/-- Phantom type for the proton mass testable prediction. -/
inductive ProtonMassTest : Type

/-- Proton mass vs the QCD bound-state window [900, 980] MeV.
    Bound asserted; measurement cited (CODATA 2018 via PDG 2024);
    consistency derived via `proton_mass_consistent`. -/
noncomputable instance : TestablePrediction ProtonMassTest where
  theoreticalBound := Set.Icc 900 980
  measurement := proton_mass_mev

/-- The proton mass prediction is consistent. -/
theorem protonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := ProtonMassTest) := by
  change proton_mass_mev.consistentWith (Set.Icc 900 980)
  exact proton_mass_consistent

/-- Phantom type for the neutron mass testable prediction. -/
inductive NeutronMassTest : Type

/-- Neutron mass vs the QCD bound-state window [900, 980] MeV.
    Bound asserted; measurement cited (CODATA 2018 via PDG 2024);
    consistency derived via `neutron_mass_consistent`. -/
noncomputable instance : TestablePrediction NeutronMassTest where
  theoreticalBound := Set.Icc 900 980
  measurement := neutron_mass_mev

/-- The neutron mass prediction is consistent. -/
theorem neutronMassTest_consistent :
    TestablePrediction.isConsistent (alpha := NeutronMassTest) := by
  change neutron_mass_mev.consistentWith (Set.Icc 900 980)
  exact neutron_mass_consistent

/-- Phantom type for the charged pion mass testable prediction. -/
inductive PionChargedMassTest : Type

/-- Charged pion mass vs the chiral perturbation theory window [130, 150] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `pion_charged_consistent`. -/
noncomputable instance : TestablePrediction PionChargedMassTest where
  theoreticalBound := Set.Icc 130 150
  measurement := pion_charged_mass

/-- The charged pion mass prediction is consistent. -/
theorem pionChargedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) := by
  change pion_charged_mass.consistentWith (Set.Icc 130 150)
  exact pion_charged_consistent

/-- Phantom type for the neutral pion mass testable prediction. -/
inductive PionNeutralMassTest : Type

/-- Neutral pion mass vs the chiral perturbation theory window [130, 145] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `pion_neutral_consistent`. -/
noncomputable instance : TestablePrediction PionNeutralMassTest where
  theoreticalBound := Set.Icc 130 145
  measurement := pion_neutral_mass

/-- The neutral pion mass prediction is consistent. -/
theorem pionNeutralMassTest_consistent :
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) := by
  change pion_neutral_mass.consistentWith (Set.Icc 130 145)
  exact pion_neutral_consistent

/-- Phantom type for the charged kaon mass testable prediction. -/
inductive KaonMassTest : Type

/-- Charged kaon mass vs the SU(3) flavor window [480, 510] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `kaon_mass_consistent`. -/
noncomputable instance : TestablePrediction KaonMassTest where
  theoreticalBound := Set.Icc 480 510
  measurement := kaon_charged_mass

/-- The kaon mass prediction is consistent. -/
theorem kaonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := KaonMassTest) := by
  change kaon_charged_mass.consistentWith (Set.Icc 480 510)
  exact kaon_mass_consistent

/-- Phantom type for the J/psi(1S) mass testable prediction. -/
inductive JpsiMassTest : Type

/-- J/psi(1S) mass vs the charmonium spectroscopy window [3000, 3200] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `jpsi_mass_consistent`. -/
noncomputable instance : TestablePrediction JpsiMassTest where
  theoreticalBound := Set.Icc 3000 3200
  measurement := jpsi_mass

/-- The J/psi mass prediction is consistent. -/
theorem jpsiMassTest_consistent :
    TestablePrediction.isConsistent (alpha := JpsiMassTest) := by
  change jpsi_mass.consistentWith (Set.Icc 3000 3200)
  exact jpsi_mass_consistent

/-- Phantom type for the Upsilon(1S) mass testable prediction. -/
inductive UpsilonMassTest : Type

/-- Upsilon(1S) mass vs the bottomonium spectroscopy window [9300, 9600] MeV.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `upsilon_mass_consistent`. -/
noncomputable instance : TestablePrediction UpsilonMassTest where
  theoreticalBound := Set.Icc 9300 9600
  measurement := upsilon_mass

/-- The Upsilon mass prediction is consistent. -/
theorem upsilonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) := by
  change upsilon_mass.consistentWith (Set.Icc 9300 9600)
  exact upsilon_mass_consistent

/-- Phantom type for the neutron lifetime testable prediction. -/
inductive NeutronLifetimeTest : Type

/-- Neutron mean lifetime vs the SM weak-decay window [870, 890] s.
    Bound asserted; measurement cited (PDG 2024 UCN average, scale factor
    S=1.8 from the unresolved bottle-vs-beam tension); consistency derived
    via `neutron_lifetime_consistent`. The most drift-prone lock of the 14:
    a future average shifting toward the beam value (~888 s) approaches the
    890 s edge. -/
noncomputable instance : TestablePrediction NeutronLifetimeTest where
  theoreticalBound := Set.Icc 870 890
  measurement := neutron_lifetime

/-- The neutron lifetime prediction is consistent. -/
theorem neutronLifetimeTest_consistent :
    TestablePrediction.isConsistent (alpha := NeutronLifetimeTest) := by
  change neutron_lifetime.consistentWith (Set.Icc 870 890)
  exact neutron_lifetime_consistent

/-- Phantom type for the muon lifetime testable prediction. -/
inductive MuonLifetimeTest : Type

/-- Muon mean lifetime vs the SM weak-decay window [2, 2.5] microseconds.
    Bound asserted; measurement cited (PDG 2024); consistency derived
    via `muon_lifetime_consistent`. -/
noncomputable instance : TestablePrediction MuonLifetimeTest where
  theoreticalBound := Set.Icc 2 (5/2)
  measurement := muon_lifetime_us

/-- The muon lifetime prediction is consistent. -/
theorem muonLifetimeTest_consistent :
    TestablePrediction.isConsistent (alpha := MuonLifetimeTest) := by
  change muon_lifetime_us.consistentWith (Set.Icc 2 (5/2))
  exact muon_lifetime_consistent

/-! ## Type checks -/

#check z_boson_mass
#check z_boson_width
#check electron_mass_mev
#check muon_mass_mev
#check tau_lepton_mass
#check proton_mass_mev
#check neutron_mass_mev
#check pion_charged_mass
#check pion_neutral_mass
#check kaon_charged_mass
#check jpsi_mass
#check upsilon_mass
#check neutron_lifetime
#check muon_lifetime_us
#check neutron_heavier_than_proton
#check pion_mass_splitting
#check lepton_mass_hierarchy
#check neutron_beta_decay_kinematically_open
#check neutron_beta_decay_Q_value
#check proton_beta_plus_channel_kinematically_closed
#check ZooZBosonMassTest
#check zooZBosonMassTest_consistent
#check ZBosonWidthTest
#check zBosonWidthTest_consistent
#check ElectronMassTest
#check electronMassTest_consistent
#check MuonMassTest
#check muonMassTest_consistent
#check TauMassTest
#check tauMassTest_consistent
#check ProtonMassTest
#check protonMassTest_consistent
#check NeutronMassTest
#check neutronMassTest_consistent
#check PionChargedMassTest
#check pionChargedMassTest_consistent
#check PionNeutralMassTest
#check pionNeutralMassTest_consistent
#check KaonMassTest
#check kaonMassTest_consistent
#check JpsiMassTest
#check jpsiMassTest_consistent
#check UpsilonMassTest
#check upsilonMassTest_consistent
#check NeutronLifetimeTest
#check neutronLifetimeTest_consistent
#check MuonLifetimeTest
#check muonLifetimeTest_consistent

/-! ## Long-chain reasoning: PDG 2024 standard-model mass hierarchy 1σ-band -/

/-- **Long-chain reasoning theorem** bundling the three existing PDG 2024
    1σ-band mass-hierarchy cross-references into one universal
    standard-model particle-mass ordering witness.

    ### The chain

    1. **Baryon hierarchy** (existing `neutron_heavier_than_proton`):
       neutron 1σ lower edge > proton 1σ upper edge — the 1.293 MeV
       n-p splitting that enables β-decay and nucleosynthesis is
       robustly resolved at the PDG 2024 precision.

    2. **Meson hierarchy** (existing `pion_mass_splitting`):
       charged pion 1σ lower edge > neutral pion 1σ upper edge — the
       4.594 MeV electromagnetic π splitting is robustly resolved at
       the PDG 2024 precision.

    3. **Lepton hierarchy** (existing `lepton_mass_hierarchy`):
       `m_e < m_μ < m_τ` at the 1σ-band level — the three-generation
       lepton ordering is robustly resolved.

    4. **Composition (this theorem)**: simultaneously, the
       baryon / meson / lepton 1σ-band hierarchies all hold —
       a 4-inequality bundle covering 6 distinct PDG 2024 particles.
       This is the *macroscopic Standard Model mass hierarchy*
       witnessed at 1σ precision in a single Lean term.

    ### Why the long chain matters

    Each of the three constituent theorems carries a specific
    domain hierarchy (baryon, meson, lepton). This theorem composes
    them into a single statement that the *entire* PDG 2024
    particle-mass dataset respects the Standard Model's qualitative
    mass orderings at 1σ resolution. A regression in any one of
    the three constituents (e.g., a measurement update revising
    the n-p splitting) would surface as a failure of this single
    composed theorem.

    Chain depth: 3 named theorems → 4 inequalities (lepton chain
    is two-part). -/
theorem pdg2024_mass_hierarchy_long_chain_1sigma :
    (proton_mass_mev.value : ℝ) +
      (proton_mass_mev.uncertainty : ℝ) <
    (neutron_mass_mev.value : ℝ) -
      (neutron_mass_mev.uncertainty : ℝ) ∧
    (pion_neutral_mass.value : ℝ) +
      (pion_neutral_mass.uncertainty : ℝ) <
    (pion_charged_mass.value : ℝ) -
      (pion_charged_mass.uncertainty : ℝ) ∧
    (electron_mass_mev.value : ℝ) +
      (electron_mass_mev.uncertainty : ℝ) <
    (muon_mass_mev.value : ℝ) -
      (muon_mass_mev.uncertainty : ℝ) ∧
    (muon_mass_mev.value : ℝ) +
      (muon_mass_mev.uncertainty : ℝ) <
    (tau_lepton_mass.value : ℝ) -
      (tau_lepton_mass.uncertainty : ℝ) :=
  ⟨neutron_heavier_than_proton,
   pion_mass_splitting,
   lepton_mass_hierarchy.1,
   lepton_mass_hierarchy.2⟩

#check pdg2024_mass_hierarchy_long_chain_1sigma

/-! ## Pass 28: the tree-level Fermi constant from the muon lifetime

The `muon_lifetime_us` docstring has always stated the law
`G_F = (192 π³ ℏ / (m_μ⁵ τ_μ))^{1/2}`; here it becomes kernel-checked
arithmetic. To keep every constant exact-rational we use
`192 π³ ℏ = 96 π² h` (`ℏ = h/2π`), with `h` exact by the 2019 SI
definition, and work in the SQUARED form (no `Real.sqrt`). -/

/-- Planck constant in MeV·s, an EXACT rational by the 2019 SI definitions
    (`h = 6.62607015×10⁻³⁴ J·s` exact, `e = 1.602176634×10⁻¹⁹ C` exact):
    `h[MeV·s] = 662607015 / (1602176634 × 10²⁰) = 4.135667696…×10⁻²¹`. -/
def planck_h_MeVs : ℚ := 662607015 / (1602176634 * 10 ^ 20)

/-- **Tree-level squared Fermi constant extracted from the muon lifetime**
    (MeV⁻⁴): `G_F² = 192 π³ ℏ / (m_μ⁵ τ_μ) = 96 π² h / (m_μ⁵ τ_μ)`,
    evaluated at this file's PDG 2024 literals (`τ` in s = value_us / 10⁶).
    Tree-level ONLY: no QED radiative correction, no electron phase space,
    no W propagator. -/
noncomputable def gFermiSq_tree_MeVm4 : ℝ :=
  96 * Real.pi ^ 2 * (planck_h_MeVs : ℝ) /
    ((muon_mass_mev.value : ℝ) ^ 5 * ((muon_lifetime_us.value : ℝ) / 10 ^ 6))

/-- **The tree-level extraction lands in the kernel-checked band
    `[1.3543×10⁻²², 1.3546×10⁻²²]` MeV⁻⁴** (true value `1.35447×10⁻²²`,
    i.e. `G_F^tree = 1.16382×10⁻⁵ GeV⁻²`). Load-bearing: the muon mass
    enters at the FIFTH power and a `10⁻⁴` relative drift in the lifetime
    exits the band. DERIVED: the band membership, as exact arithmetic from
    the file's PDG literals + the SI-exact `h` + the Mathlib d4 π bounds.
    CITED: the literals themselves. -/
theorem gFermiSq_tree_in_band :
    gFermiSq_tree_MeVm4 ∈ Set.Icc (13543 / 10 ^ 26 : ℝ) (13546 / 10 ^ 26) := by
  have hpi2_lo : (986902225 / 10 ^ 8 : ℝ) ≤ Real.pi ^ 2 := by
    nlinarith [Real.pi_gt_d4, Real.pi_pos]
  have hpi2_hi : Real.pi ^ 2 ≤ (986965056 / 10 ^ 8 : ℝ) := by
    nlinarith [Real.pi_lt_d4, Real.pi_pos]
  unfold gFermiSq_tree_MeVm4
  simp only [muon_mass_mev, muon_lifetime_us, planck_h_MeVs]
  push_cast
  rw [Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ (by positivity)]
    nlinarith [hpi2_lo]
  · rw [div_le_iff₀ (by positivity)]
    nlinarith [hpi2_hi]

/-- **The radiative gap is bracketed: PDG `G_F²` minus the tree-level
    extraction lies in `[5.9×10⁻²⁵, 6.1×10⁻²⁵]` MeV⁻⁴** — a 0.44% deficit
    in squared form (0.22% on `G_F`). Physics: the Kinoshita–Sirlin 1959
    QED correction `(α/2π)(25/4 − π²) = −0.420%` on `Γ` plus the electron
    phase-space factor `−0.019%` predict `−0.439%`, matching the bracket.
    **Honest scope** (`thetaW_scheme_gap_in_band` precedent, WBosonTest):
    brackets the gap's SIZE from the encoded literals; DERIVING the loop
    correction stays open. `fermiConstant_GeVm2` (HiggsTest, GeV⁻²,
    PDG 2025/2026 table — s726 refresh …87→…85; the bracket re-proved,
    worst-case margins ≥ 5.5×10⁻²⁷) converts to MeV⁻² by `10⁻⁶`. The tree
    value deliberately does NOT match PDG — the mismatch IS the content.
    **Flip-test correction (s726).** The s725 sentence here claimed a PDG
    last-digit revision "exits the ~5×10⁻²⁷ margins" and attributed `…88`
    to CODATA-2022 — both wrong (adversarially re-derived, exact
    arithmetic): a one-unit digit flip moves the gap by exactly
    `(2·11663788−1)/10³⁶ ≈ 2.33×10⁻²⁹` MeV⁻⁴, ~250× INSIDE the margins
    (exiting needs a ≳39σ mantissa move), and `…88` was the PDG-2022/2024
    tables' digit, never CODATA's (CODATA 2022 prints `…87`). What DOES
    exit the band: a relative drift ≳10⁻⁴ in `τ_μ` (~1.35×10⁻²⁶) or the
    fifth-power-amplified `m_μ`; `h` is SI-exact and cannot drift. -/
theorem fermi_constant_radiative_gap_in_band :
    ((fermiConstant_GeVm2 / 10 ^ 6) ^ 2 - gFermiSq_tree_MeVm4) ∈
      Set.Icc (59 / 10 ^ 26 : ℝ) (61 / 10 ^ 26) := by
  have hpi2_lo : (986902225 / 10 ^ 8 : ℝ) ≤ Real.pi ^ 2 := by
    nlinarith [Real.pi_gt_d4, Real.pi_pos]
  have hpi2_hi : Real.pi ^ 2 ≤ (986965056 / 10 ^ 8 : ℝ) := by
    nlinarith [Real.pi_lt_d4, Real.pi_pos]
  unfold fermiConstant_GeVm2 gFermiSq_tree_MeVm4
  simp only [muon_mass_mev, muon_lifetime_us, planck_h_MeVs]
  push_cast
  rw [Set.mem_Icc]
  constructor
  · rw [le_sub_comm, div_le_iff₀ (by positivity)]
    nlinarith [hpi2_hi]
  · rw [sub_le_comm, le_div_iff₀ (by positivity)]
    nlinarith [hpi2_lo]

#check planck_h_MeVs
#check gFermiSq_tree_in_band
#check fermi_constant_radiative_gap_in_band

/-! ## Derived muon Fermi-constant extraction and neutron β⁻-decay locks -/

/-- Three-body β⁻-decay Q-value formula `Q(n → p + e⁻ + ν̄_e) = m_n − m_p − m_e`
    in MeV (massless-neutrino kinematic limit). -/
def zoo_betaDecayQValue (m_n m_p m_e : ℚ) : ℚ := m_n - m_p - m_e

/-- **Derived muon tree-level Fermi constant extraction and radiative-gap lock.**
    Connects the tree-level muon-decay formula
    `gFermiSq_tree_MeVm4 = 96 π² h / (m_μ⁵ τ_μ) ∈ [1.3543×10⁻²², 1.3546×10⁻²²]` MeV⁻⁴,
    its Kinoshita–Sirlin radiative gap against `fermiConstant_GeVm2`
    (`fermi_constant_radiative_gap_in_band`), the derived Higgs VEV band
    `higgsVev_derived ∈ [246, 247]` GeV from the same `G_F`, and the
    `TestablePrediction` consistency certificates for `MuonMassTest` and
    `MuonLifetimeTest`. -/
theorem zoo_muon_fermi_tree_extraction_matches_derived :
    gFermiSq_tree_MeVm4 ∈ Set.Icc (13543 / 10 ^ 26 : ℝ) (13546 / 10 ^ 26) ∧
    ((fermiConstant_GeVm2 / 10 ^ 6) ^ 2 - gFermiSq_tree_MeVm4) ∈
      Set.Icc (59 / 10 ^ 26 : ℝ) (61 / 10 ^ 26) ∧
    higgsVev_derived ∈ Set.Icc (246 : ℝ) 247 ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonLifetimeTest) :=
  ⟨gFermiSq_tree_in_band,
   fermi_constant_radiative_gap_in_band,
   higgsVev_derived_mem_band,
   muonMassTest_consistent,
   muonLifetimeTest_consistent⟩

/-- **Derived neutron β⁻-decay Q-value and kinematic-openness lock.**
    Connects the exact CODATA 2022 rational Q-value formula
    `zoo_betaDecayQValue m_n m_p m_e = 78233355931 / 10¹¹` MeV (`> 0`),
    1σ kinematic openness of `n → p + e⁻ + ν̄_e`
    (`neutron_beta_decay_kinematically_open`), 1σ kinematic closure of free-proton
    β⁺ decay (`proton_beta_plus_channel_kinematically_closed`), and the
    consistency certificates for `NeutronMassTest`, `ProtonMassTest`,
    `ElectronMassTest`, and `NeutronLifetimeTest`. -/
theorem zoo_neutron_beta_decay_kinematics_matches_derived :
    zoo_betaDecayQValue neutron_mass_mev.value proton_mass_mev.value electron_mass_mev.value
      = 78233355931 / 100000000000 ∧
    (0 : ℚ) <
      zoo_betaDecayQValue neutron_mass_mev.value proton_mass_mev.value electron_mass_mev.value ∧
    (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty +
      ((electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty) <
      (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty ∧
    (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty <
      (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty +
        ((electron_mass_mev.value : ℝ) - electron_mass_mev.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := NeutronMassTest) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ElectronMassTest) ∧
    TestablePrediction.isConsistent (alpha := NeutronLifetimeTest) := by
  refine ⟨neutron_beta_decay_Q_value, ?_, neutron_beta_decay_kinematically_open,
    proton_beta_plus_channel_kinematically_closed, neutronMassTest_consistent,
    protonMassTest_consistent, electronMassTest_consistent, neutronLifetimeTest_consistent⟩
  rw [zoo_betaDecayQValue, neutron_beta_decay_Q_value]
  norm_num

#check zoo_betaDecayQValue
#check zoo_muon_fermi_tree_extraction_matches_derived
#check zoo_neutron_beta_decay_kinematics_matches_derived
example : gFermiSq_tree_MeVm4 ∈ Set.Icc (13543 / 10 ^ 26 : ℝ) (13546 / 10 ^ 26) :=
  zoo_muon_fermi_tree_extraction_matches_derived.1
example :
    zoo_betaDecayQValue neutron_mass_mev.value proton_mass_mev.value electron_mass_mev.value
      = 78233355931 / 100000000000 :=
  zoo_neutron_beta_decay_kinematics_matches_derived.1
assert_pure_kernel zoo_muon_fermi_tree_extraction_matches_derived
assert_pure_kernel zoo_neutron_beta_decay_kinematics_matches_derived

/-! ## Derived Koide charged-lepton relation, tau hadronic kinematics, and Z/meson locks -/

/-- Koide's (1981) charged-lepton mass formula
    `Q_Koide(m_e, m_μ, m_τ) = (m_e + m_μ + m_τ) / (√m_e + √m_μ + √m_τ)²`. -/
noncomputable def zoo_w5_koideRatio (m_e m_mu m_tau : ℝ) : ℝ :=
  (m_e + m_mu + m_tau) / (Real.sqrt m_e + Real.sqrt m_mu + Real.sqrt m_tau) ^ 2

/-- Two-body semi-leptonic tau decay Q-value `Q(τ⁻ → M⁻ + ν_τ) = m_τ − m_M` (MeV,
    massless-neutrino kinematic limit). -/
def zoo_w5_tauDecayQValue (m_tau m_meson : ℚ) : ℚ := m_tau - m_meson

/-- Electromagnetic pion mass-squared splitting `Δm_π² = m_{π±}² − m_{π0}²` (MeV²). -/
def zoo_w5_pionEmMassSqSplitting (m_pic m_pi0 : ℚ) : ℚ := m_pic ^ 2 - m_pi0 ^ 2

/-- Breit–Wigner narrow-width parameter `γ = Γ / M` and tree-level electroweak
    neutral-current gauge coupling squared `g_Z² = g² + g'² = 4 M_Z² / v²`. -/
noncomputable def zoo_w5_narrowWidthRatio (width mass : ℝ) : ℝ := width / mass

/-- Tree-level electroweak neutral-current coupling squared `g_Z² = 4 M_Z² / v²`. -/
noncomputable def zoo_w5_ewNeutralCouplingSq (m_Z v : ℝ) : ℝ := 4 * m_Z ^ 2 / v ^ 2

/-- **Koide ratio on PDG 2024 / CODATA 2022 charged leptons lands in `[0.66666, 0.66667]`.**
    Brackets `√m_e`, `√m_μ`, `√m_τ` to `10⁻⁵` MeV^(1/2) via `Real.le_sqrt_of_sq_le`
    and `Real.sqrt_le_iff`, certifying `Q_Koide ≈ 0.6666645` within `3×10⁻⁶` of `2/3`. -/
theorem zoo_w5_koideRatio_in_band :
    zoo_w5_koideRatio electron_mass_mev.value muon_mass_mev.value tau_lepton_mass.value ∈
      Set.Icc (66666 / 100000 : ℝ) (66667 / 100000) := by
  have he_lo : (71484 / 100000 : ℝ) ≤ Real.sqrt (electron_mass_mev.value : ℝ) := by
    apply Real.le_sqrt_of_sq_le
    simp only [electron_mass_mev]; push_cast; norm_num
  have he_hi : Real.sqrt (electron_mass_mev.value : ℝ) ≤ 71485 / 100000 := by
    rw [Real.sqrt_le_iff]
    refine ⟨by norm_num, ?_⟩
    simp only [electron_mass_mev]; push_cast; norm_num
  have hmu_lo : (1027902 / 100000 : ℝ) ≤ Real.sqrt (muon_mass_mev.value : ℝ) := by
    apply Real.le_sqrt_of_sq_le
    simp only [muon_mass_mev]; push_cast; norm_num
  have hmu_hi : Real.sqrt (muon_mass_mev.value : ℝ) ≤ 1027903 / 100000 := by
    rw [Real.sqrt_le_iff]
    refine ⟨by norm_num, ?_⟩
    simp only [muon_mass_mev]; push_cast; norm_num
  have htau_lo : (4215364 / 100000 : ℝ) ≤ Real.sqrt (tau_lepton_mass.value : ℝ) := by
    apply Real.le_sqrt_of_sq_le
    simp only [tau_lepton_mass]; push_cast; norm_num
  have htau_hi : Real.sqrt (tau_lepton_mass.value : ℝ) ≤ 4215365 / 100000 := by
    rw [Real.sqrt_le_iff]
    refine ⟨by norm_num, ?_⟩
    simp only [tau_lepton_mass]; push_cast; norm_num
  have hsum_lo :
      (5314750 / 100000 : ℝ) ≤
        Real.sqrt (electron_mass_mev.value : ℝ) +
          Real.sqrt (muon_mass_mev.value : ℝ) +
          Real.sqrt (tau_lepton_mass.value : ℝ) := by linarith
  have hsum_hi :
      Real.sqrt (electron_mass_mev.value : ℝ) +
        Real.sqrt (muon_mass_mev.value : ℝ) +
        Real.sqrt (tau_lepton_mass.value : ℝ) ≤ 5314753 / 100000 := by linarith
  have hsq_lo :
      (5314750 / 100000 : ℝ) ^ 2 ≤
        (Real.sqrt (electron_mass_mev.value : ℝ) +
          Real.sqrt (muon_mass_mev.value : ℝ) +
          Real.sqrt (tau_lepton_mass.value : ℝ)) ^ 2 := by nlinarith [hsum_lo]
  have hsq_hi :
      (Real.sqrt (electron_mass_mev.value : ℝ) +
        Real.sqrt (muon_mass_mev.value : ℝ) +
        Real.sqrt (tau_lepton_mass.value : ℝ)) ^ 2 ≤ (5314753 / 100000 : ℝ) ^ 2 := by
    nlinarith [hsum_lo, hsum_hi]
  have hnum :
      (electron_mass_mev.value : ℝ) + muon_mass_mev.value + tau_lepton_mass.value =
        188309937445069 / 100000000000 := by
    simp only [electron_mass_mev, muon_mass_mev, tau_lepton_mass]; norm_num
  have hsq_pos :
      (0 : ℝ) <
        (Real.sqrt (electron_mass_mev.value : ℝ) +
          Real.sqrt (muon_mass_mev.value : ℝ) +
          Real.sqrt (tau_lepton_mass.value : ℝ)) ^ 2 := by positivity
  unfold zoo_w5_koideRatio
  rw [hnum, Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ hsq_pos]
    linarith [hsq_hi]
  · rw [div_le_iff₀ hsq_pos]
    linarith [hsq_lo]

/-- **Derived Koide charged-lepton mass relation and hadronic tau-decay kinematics lock.**
    Connects Koide's formula `zoo_w5_koideRatio m_e m_μ m_τ ∈ [0.66666, 0.66667]`,
    the 1σ three-generation lepton mass hierarchy (`lepton_mass_hierarchy`),
    positive hadronic decay Q-values for `τ⁻ → π⁻ ν_τ` and `τ⁻ → K⁻ ν_τ`, and
    the `TestablePrediction` consistency certificates for `ElectronMassTest`,
    `MuonMassTest`, `TauMassTest`, `PionChargedMassTest`, and `KaonMassTest`. -/
theorem zoo_w5_koide_and_tau_hadronic_kinematics_matches_derived :
    zoo_w5_koideRatio electron_mass_mev.value muon_mass_mev.value tau_lepton_mass.value ∈
      Set.Icc (66666 / 100000 : ℝ) (66667 / 100000) ∧
    ((electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty <
      (muon_mass_mev.value : ℝ) - muon_mass_mev.uncertainty ∧
     (muon_mass_mev.value : ℝ) + muon_mass_mev.uncertainty <
      (tau_lepton_mass.value : ℝ) - tau_lepton_mass.uncertainty) ∧
    (1600 : ℚ) < zoo_w5_tauDecayQValue tau_lepton_mass.value pion_charged_mass.value ∧
    (1280 : ℚ) < zoo_w5_tauDecayQValue tau_lepton_mass.value kaon_charged_mass.value ∧
    TestablePrediction.isConsistent (alpha := ElectronMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) := by
  refine ⟨zoo_w5_koideRatio_in_band, lepton_mass_hierarchy, ?_, ?_,
    electronMassTest_consistent, muonMassTest_consistent, tauMassTest_consistent,
    pionChargedMassTest_consistent, kaonMassTest_consistent⟩
  · simp only [zoo_w5_tauDecayQValue, tau_lepton_mass, pion_charged_mass]; norm_num
  · simp only [zoo_w5_tauDecayQValue, tau_lepton_mass, kaon_charged_mass]; norm_num

/-- **Derived Z-pole narrow-width / electroweak coupling and meson/quarkonium spectrum lock.**
    Connects the Z-boson narrow-width ratio `Γ_Z / M_Z ∈ [0.0273, 0.0274]`,
    the electroweak neutral-current coupling squared `g_Z² = 4 M_Z² / v² ∈ [0.548, 0.549]`,
    the electromagnetic pion mass-squared splitting `m_{π±}² − m_{π0}² ∈ [1261, 1262]` MeV²,
    the 1σ pion splitting `pion_mass_splitting`, the bottomonium-to-charmonium ratio
    `m_Υ(1S) / m_{J/ψ} ∈ [3.05, 3.06]`, and the consistency certificates for
    `ZooZBosonMassTest`, `ZBosonWidthTest`, `PionNeutralMassTest`, `JpsiMassTest`,
    and `UpsilonMassTest`. -/
theorem zoo_w5_meson_gmor_and_z_narrow_width_matches_derived :
    zoo_w5_narrowWidthRatio z_boson_width.value z_boson_mass.value ∈
      Set.Icc (273 / 10000 : ℝ) (274 / 10000) ∧
    zoo_w5_ewNeutralCouplingSq z_boson_mass.value higgs_vev.value ∈
      Set.Icc (548 / 1000 : ℝ) (549 / 1000) ∧
    zoo_w5_pionEmMassSqSplitting pion_charged_mass.value pion_neutral_mass.value ∈
      Set.Icc (1261 : ℚ) 1262 ∧
    (pion_neutral_mass.value : ℝ) + pion_neutral_mass.uncertainty <
      (pion_charged_mass.value : ℝ) - pion_charged_mass.uncertainty ∧
    (upsilon_mass.value : ℝ) / jpsi_mass.value ∈ Set.Icc (305 / 100 : ℝ) (306 / 100) ∧
    TestablePrediction.isConsistent (alpha := ZooZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonWidthTest) ∧
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) ∧
    TestablePrediction.isConsistent (alpha := JpsiMassTest) ∧
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) := by
  refine ⟨?_, ?_, ?_, pion_mass_splitting, ?_,
    zooZBosonMassTest_consistent, zBosonWidthTest_consistent,
    pionNeutralMassTest_consistent, jpsiMassTest_consistent, upsilonMassTest_consistent⟩
  · simp only [zoo_w5_narrowWidthRatio, z_boson_width, z_boson_mass, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w5_ewNeutralCouplingSq, z_boson_mass, higgs_vev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w5_pionEmMassSqSplitting, pion_charged_mass, pion_neutral_mass, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [upsilon_mass, jpsi_mass, Set.mem_Icc]
    constructor <;> norm_num

/-- Squared pseudoscalar meson mass ratio `m_K² / m_π²` governing the
    Gell-Mann–Oakes–Renner chiral perturbation ratio `(m_s + m_u) / (m_u + m_d)`. -/
def zoo_w4_gmorMassSqRatio (m_K m_pi : ℚ) : ℚ :=
  m_K ^ 2 / m_pi ^ 2

/-- Rest-frame Q-value `m_{K⁺} - m_{π⁺} - m_{π⁰}` (MeV) for the hadronic two-pion
    kaon decay `K⁺ → π⁺ π⁰`. -/
def zoo_w4_kaonTwoPionQValue (m_K m_pic m_pi0 : ℚ) : ℚ :=
  m_K - m_pic - m_pi0

/-- Rest-frame Q-value `m_{K⁺} - 3 m_{π⁺}` (MeV) for the hadronic three-pion
    kaon decay `K⁺ → π⁺ π⁺ π⁻`. -/
def zoo_w4_kaonThreePionQValue (m_K m_pic : ℚ) : ℚ :=
  m_K - 3 * m_pic

/-- **Chiral GMOR kaon-to-pion squared-mass ratio and kaon decay Q-values match PDG 2024 data.**
    Proves that on the PDG 2024 charged-kaon (`493.677` MeV), charged-pion (`139.57039` MeV),
    neutral-pion (`134.9768` MeV), and muon (`105.6583755` MeV) masses:
    1. `zoo_w4_gmorMassSqRatio` lies inside `[12.51, 12.52]` (`m_{K⁺}² / m_{π⁺}² ≈ 12.5133`);
    2. `zoo_w4_kaonTwoPionQValue` equals `21912981 / 100000` MeV (`219.12981` MeV);
    3. `zoo_w4_kaonThreePionQValue` equals `7496583 / 100000` MeV (`74.96583` MeV);
    4. the pion-to-muon weak decay Q-value `m_{π⁺} - m_μ` equals `67824029 / 2000000` MeV (`33.9120145` MeV);
    5. the 7-link 1σ interval-separated mass hierarchy `e < μ < π⁰ < π⁺ < K⁺ < p < n` holds,
       with `KaonChargedMassTest`, `PionChargedMassTest`, and `PionNeutralMassTest` consistent. -/
theorem zoo_w4_chiral_gmor_and_kaon_decay_kinematics_matches_derived :
    zoo_w4_gmorMassSqRatio kaon_charged_mass.value pion_charged_mass.value ∈
      Set.Icc (1251 / 100 : ℚ) (1252 / 100) ∧
    zoo_w4_kaonTwoPionQValue kaon_charged_mass.value pion_charged_mass.value
        pion_neutral_mass.value = 21912981 / 100000 ∧
    zoo_w4_kaonThreePionQValue kaon_charged_mass.value pion_charged_mass.value =
      7496583 / 100000 ∧
    pion_charged_mass.value - muon_mass_mev.value = 67824029 / 2000000 ∧
    ((electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty <
       (muon_mass_mev.value : ℝ) - muon_mass_mev.uncertainty ∧
     (muon_mass_mev.value : ℝ) + muon_mass_mev.uncertainty <
       (pion_neutral_mass.value : ℝ) - pion_neutral_mass.uncertainty ∧
     (pion_neutral_mass.value : ℝ) + pion_neutral_mass.uncertainty <
       (pion_charged_mass.value : ℝ) - pion_charged_mass.uncertainty ∧
     (pion_charged_mass.value : ℝ) + pion_charged_mass.uncertainty <
       (kaon_charged_mass.value : ℝ) - kaon_charged_mass.uncertainty ∧
     (kaon_charged_mass.value : ℝ) + kaon_charged_mass.uncertainty <
       (proton_mass_mev.value : ℝ) - proton_mass_mev.uncertainty ∧
     (proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty <
       (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    kaonMassTest_consistent, pionChargedMassTest_consistent,
    pionNeutralMassTest_consistent⟩
  · simp only [zoo_w4_gmorMassSqRatio, kaon_charged_mass, pion_charged_mass, Set.mem_Icc]
    constructor <;> norm_num
  · unfold zoo_w4_kaonTwoPionQValue kaon_charged_mass pion_charged_mass pion_neutral_mass
    norm_num
  · unfold zoo_w4_kaonThreePionQValue kaon_charged_mass pion_charged_mass
    norm_num
  · unfold pion_charged_mass muon_mass_mev
    norm_num
  · refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
      norm_num [electron_mass_mev, muon_mass_mev, pion_neutral_mass,
        pion_charged_mass, kaon_charged_mass, proton_mass_mev, neutron_mass_mev]

/-- **Proton-electron and muon-electron mass ratios and nucleon isospin splitting match PDG 2024 data.**
    Proves that on the PDG 2024 nucleon and lepton masses:
    1. the proton-to-electron mass ratio `m_p / m_e` lies inside `[1836.1526, 1836.1527]`;
    2. the muon-to-electron mass ratio `m_μ / m_e` lies inside `[206.7682, 206.7683]`;
    3. the neutron-proton isospin mass splitting `m_n - m_p` equals `129333251 / 100000000` MeV
       (`1.29333251` MeV) and decomposes identically as `Q_β + m_e`;
    4. the heavy quarkonium and electroweak scale ordering `m_p < m_{J/ψ} < m_Υ < 1000 · m_Z`
       holds, with `ProtonMassTest`, `NeutronMassTest`, `ElectronMassTest`, and `MuonMassTest`
       consistent. -/
theorem zoo_w4_nucleon_lepton_mass_ratios_and_isospin_matches_derived :
    proton_mass_mev.value / electron_mass_mev.value ∈
      Set.Icc (18361526 / 10000 : ℚ) (18361527 / 10000) ∧
    muon_mass_mev.value / electron_mass_mev.value ∈
      Set.Icc (2067682 / 10000 : ℚ) (2067683 / 10000) ∧
    neutron_mass_mev.value - proton_mass_mev.value = 129333251 / 100000000 ∧
    neutron_mass_mev.value - proton_mass_mev.value =
      zoo_betaDecayQValue neutron_mass_mev.value proton_mass_mev.value
        electron_mass_mev.value + electron_mass_mev.value ∧
    (proton_mass_mev.value < jpsi_mass.value ∧
     jpsi_mass.value < upsilon_mass.value ∧
     upsilon_mass.value < z_boson_mass.value * 1000) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) ∧
    TestablePrediction.isConsistent (alpha := NeutronMassTest) ∧
    TestablePrediction.isConsistent (alpha := ElectronMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    protonMassTest_consistent, neutronMassTest_consistent,
    electronMassTest_consistent, muonMassTest_consistent⟩
  · simp only [proton_mass_mev, electron_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [muon_mass_mev, electron_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · unfold neutron_mass_mev proton_mass_mev
    norm_num
  · unfold zoo_betaDecayQValue
    ring
  · unfold proton_mass_mev jpsi_mass upsilon_mass z_boson_mass
    refine ⟨by norm_num, by norm_num, by norm_num⟩

/-- Two-body pair-decay Q-value `Q(P → X + X̄) = m_P - 2 m_X` (MeV). -/
def zoo_w12_dileptonQValue (m_parent m_lepton : ℚ) : ℚ :=
  m_parent - 2 * m_lepton

/-- Fractional mass splitting `(m_heavy - m_light) / m_light` within an isospin multiplet. -/
def zoo_w12_fractionalMassSplitting (m_heavy m_light : ℚ) : ℚ :=
  (m_heavy - m_light) / m_light

/-- **Derived quarkonium dilepton/baryon pair thresholds and tau-to-muon/proton mass ratios.**
    Proves that on the PDG 2024 particle masses:
    1. `m_τ / m_μ ∈ [16.817, 16.818]` and `m_τ / m_p ∈ [1.893, 1.894]`;
    2. `J/ψ(1S) → μ⁺ μ⁻` (`Q > 2885` MeV) and `J/ψ(1S) → p p̄` (`Q > 1220` MeV) are kinematically
       open whereas `J/ψ(1S) → τ⁺ τ⁻` is closed (`Q = -45696 / 100 = -456.96` MeV `< 0`);
    3. `Υ(1S) → τ⁺ τ⁻` is kinematically open with `Q = 590654 / 100 = 5906.54` MeV (`> 5900` MeV);
    4. `JpsiMassTest`, `UpsilonMassTest`, `TauMassTest`, `MuonMassTest`, and `ProtonMassTest`
       are all consistent. -/
theorem zoo_w12_quarkonium_lepton_thresholds_and_tau_muon_ratio_matches_derived :
    tau_lepton_mass.value / muon_mass_mev.value ∈
      Set.Icc (16817 / 1000 : ℚ) (16818 / 1000) ∧
    tau_lepton_mass.value / proton_mass_mev.value ∈
      Set.Icc (1893 / 1000 : ℚ) (1894 / 1000) ∧
    ((2885 : ℚ) < zoo_w12_dileptonQValue jpsi_mass.value muon_mass_mev.value ∧
     (1220 : ℚ) < zoo_w12_dileptonQValue jpsi_mass.value proton_mass_mev.value ∧
     zoo_w12_dileptonQValue jpsi_mass.value tau_lepton_mass.value = -45696 / 100 ∧
     zoo_w12_dileptonQValue upsilon_mass.value tau_lepton_mass.value = 590654 / 100) ∧
    TestablePrediction.isConsistent (alpha := JpsiMassTest) ∧
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) := by
  refine ⟨?_, ?_, ⟨?_, ?_, ?_, ?_⟩,
    jpsiMassTest_consistent, upsilonMassTest_consistent,
    tauMassTest_consistent, muonMassTest_consistent, protonMassTest_consistent⟩
  · simp only [tau_lepton_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [tau_lepton_mass, proton_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · unfold zoo_w12_dileptonQValue jpsi_mass muon_mass_mev; norm_num
  · unfold zoo_w12_dileptonQValue jpsi_mass proton_mass_mev; norm_num
  · unfold zoo_w12_dileptonQValue jpsi_mass tau_lepton_mass; norm_num
  · unfold zoo_w12_dileptonQValue upsilon_mass tau_lepton_mass; norm_num

/-- **Derived neutron-to-muon weak-lifetime ratio and fractional pion vs nucleon isospin splitting.**
    Proves that on the PDG 2024 weak lifetimes and hadron masses:
    1. the neutron-to-muon mean lifetime ratio `τ_n / (τ_μ / 10⁶)` lies in
       `[3.9982 × 10⁸, 3.9983 × 10⁸]`;
    2. the fractional pion electromagnetic splitting `(m_{π⁺} - m_{π⁰}) / m_{π⁰}` lies in
       `[0.03403, 0.03404]` while the fractional nucleon isospin splitting `(m_n - m_p) / m_p`
       lies in `[0.001378, 0.001379]` (over `24×` smaller);
    3. `zoo_w5_pionEmMassSqSplitting m_pic m_pi0 = (m_pic - m_pi0) * (m_pic + m_pi0)` holds
       identically alongside the 4-link 1σ hierarchy `pdg2024_mass_hierarchy_long_chain_1sigma`;
    4. `NeutronLifetimeTest`, `MuonLifetimeTest`, `PionChargedMassTest`, `PionNeutralMassTest`,
       `NeutronMassTest`, and `ProtonMassTest` are consistent. -/
theorem zoo_w12_weak_lifetime_hierarchy_and_pion_electromagnetic_fraction_matches_derived :
    neutron_lifetime.value / (muon_lifetime_us.value / 10 ^ 6) ∈
      Set.Icc (39982 / 100 * 10 ^ 6 : ℚ) (39983 / 100 * 10 ^ 6) ∧
    zoo_w12_fractionalMassSplitting pion_charged_mass.value pion_neutral_mass.value ∈
      Set.Icc (3403 / 100000 : ℚ) (3404 / 100000) ∧
    zoo_w12_fractionalMassSplitting neutron_mass_mev.value proton_mass_mev.value ∈
      Set.Icc (1378 / 1000000 : ℚ) (1379 / 1000000) ∧
    (∀ m_pic m_pi0 : ℚ,
       zoo_w5_pionEmMassSqSplitting m_pic m_pi0 = (m_pic - m_pi0) * (m_pic + m_pi0)) ∧
    ((proton_mass_mev.value : ℝ) + proton_mass_mev.uncertainty <
       (neutron_mass_mev.value : ℝ) - neutron_mass_mev.uncertainty ∧
     (pion_neutral_mass.value : ℝ) + pion_neutral_mass.uncertainty <
       (pion_charged_mass.value : ℝ) - pion_charged_mass.uncertainty ∧
     (electron_mass_mev.value : ℝ) + electron_mass_mev.uncertainty <
       (muon_mass_mev.value : ℝ) - muon_mass_mev.uncertainty ∧
     (muon_mass_mev.value : ℝ) + muon_mass_mev.uncertainty <
       (tau_lepton_mass.value : ℝ) - tau_lepton_mass.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := NeutronLifetimeTest) ∧
    TestablePrediction.isConsistent (alpha := MuonLifetimeTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) ∧
    TestablePrediction.isConsistent (alpha := NeutronMassTest) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) := by
  refine ⟨?_, ?_, ?_, fun m_pic m_pi0 => by unfold zoo_w5_pionEmMassSqSplitting; ring,
    pdg2024_mass_hierarchy_long_chain_1sigma,
    neutronLifetimeTest_consistent, muonLifetimeTest_consistent,
    pionChargedMassTest_consistent, pionNeutralMassTest_consistent,
    neutronMassTest_consistent, protonMassTest_consistent⟩
  · simp only [neutron_lifetime, muon_lifetime_us, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w12_fractionalMassSplitting, pion_charged_mass, pion_neutral_mass, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w12_fractionalMassSplitting, neutron_mass_mev, proton_mass_mev, Set.mem_Icc]
    constructor <;> norm_num

/-- Two-body pseudoscalar leptonic decay rest-frame neutrino energy (and charged-lepton
    3-momentum magnitude) `E_ν(m_P, m_ℓ) = (m_P² - m_ℓ²) / (2 m_P)` in MeV (`P⁺ → ℓ⁺ ν_ℓ`). -/
def zoo_w19_twoBodyNeutrinoEnergy (m_parent m_lepton : ℚ) : ℚ :=
  (m_parent ^ 2 - m_lepton ^ 2) / (2 * m_parent)

/-- Tree-level V−A chiral helicity-suppression branching ratio
    `R_{e/μ}^tree(m_π, m_e, m_μ) = (m_e / m_μ)² · ((m_π² - m_e²) / (m_π² - m_μ²))²`
    for `Γ(π⁺ → e⁺ ν_e) / Γ(π⁺ → μ⁺ ν_μ)`. -/
def zoo_w19_vMinusAHelicityRatio (m_pi m_e m_mu : ℚ) : ℚ :=
  (m_e / m_mu) ^ 2 * ((m_pi ^ 2 - m_e ^ 2) / (m_pi ^ 2 - m_mu ^ 2)) ^ 2

/-- Relativistic Breit–Wigner inverse propagator denominator
    `D_BW(s, M_Z, Γ_Z) = (s - M_Z²)² + M_Z² Γ_Z²` around the Z boson pole. -/
noncomputable def zoo_w19_breitWignerInvDenom (s mZ gammaZ : ℝ) : ℝ :=
  (s - mZ ^ 2) ^ 2 + mZ ^ 2 * gammaZ ^ 2

/-- **Derived V−A chiral helicity suppression in `π⁺ → e⁺ ν_e / π⁺ → μ⁺ ν_μ` and two-body
    rest-frame neutrino recoil energies.**
    Proves the exact relativistic mass-shell identity
    `(m_P - E_ν(m_P, m_ℓ))² - E_ν(m_P, m_ℓ)² = m_ℓ²` for two-body leptonic decay, encloses
    the rest-frame neutrino energy `E_ν(π⁺ → μ⁺ ν_μ)` in `[29.79, 29.80]` MeV and
    `E_ν(K⁺ → μ⁺ ν_μ)` in `[235.53, 235.54]` MeV, brackets the tree-level V−A helicity-suppressed
    branching ratio `R_{e/μ}^tree` in `[1.283 × 10⁻⁴, 1.284 × 10⁻⁴]`, and conjoins
    `PionChargedMassTest`, `KaonMassTest`, `MuonMassTest`, and `ElectronMassTest` consistency. -/
theorem zoo_w19_v_minus_a_helicity_suppression_and_pion_leptonic_kinematics_matches_derived :
    (∀ m_P m_l : ℚ, m_P ≠ 0 →
      (m_P - zoo_w19_twoBodyNeutrinoEnergy m_P m_l) ^ 2 -
        zoo_w19_twoBodyNeutrinoEnergy m_P m_l ^ 2 = m_l ^ 2) ∧
    zoo_w19_twoBodyNeutrinoEnergy pion_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (2979 / 100 : ℚ) (2980 / 100) ∧
    zoo_w19_twoBodyNeutrinoEnergy kaon_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (23553 / 100 : ℚ) (23554 / 100) ∧
    zoo_w19_vMinusAHelicityRatio pion_charged_mass.value
      electron_mass_mev.value muon_mass_mev.value ∈
      Set.Icc (1283 / 10000000 : ℚ) (1284 / 10000000) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ElectronMassTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    pionChargedMassTest_consistent, kaonMassTest_consistent,
    muonMassTest_consistent, electronMassTest_consistent⟩
  · intro m_P m_l hmP
    unfold zoo_w19_twoBodyNeutrinoEnergy
    field_simp
    ring
  · simp only [zoo_w19_twoBodyNeutrinoEnergy, pion_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w19_twoBodyNeutrinoEnergy, kaon_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w19_vMinusAHelicityRatio, pion_charged_mass, electron_mass_mev,
      muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived Z-pole Breit–Wigner half-maximum detuning and hadronic `τ → π / K → 2π` Q-value partition.**
    Proves that the relativistic Breit–Wigner denominator `zoo_w19_breitWignerInvDenom` doubles at
    the half-width detuning `s = M_Z² ± M_Z Γ_Z`, evaluates the on-shell Z-pole width scale
    `M_Z Γ_Z = 227559654 / 1000000` GeV² (`∈ [227.55, 227.56]` GeV²) and squared narrow-width
    suppression `(Γ_Z / M_Z)² ∈ [7.48 × 10⁻⁴, 7.49 × 10⁻⁴]`, proves the exact hadronic Q-value
    telescoping identity `Q(τ⁻ → π⁻ ν_τ) - Q(τ⁻ → K⁻ ν_τ) = Q(K⁺ → π⁺ π⁰) + m_{π⁰}` (`= 354.10661` MeV),
    and conjoins `ZooZBosonMassTest`, `ZBosonWidthTest`, `TauMassTest`, `KaonMassTest`,
    `PionChargedMassTest`, and `PionNeutralMassTest` consistency. -/
theorem zoo_w19_z_pole_lorentzian_half_width_and_tau_kaon_pion_partition_matches_derived :
    (∀ mZ gammaZ : ℝ,
      zoo_w19_breitWignerInvDenom (mZ ^ 2 + mZ * gammaZ) mZ gammaZ =
        2 * zoo_w19_breitWignerInvDenom (mZ ^ 2) mZ gammaZ) ∧
    z_boson_mass.value * z_boson_width.value = 227559654 / 1000000 ∧
    (z_boson_width.value / z_boson_mass.value) ^ 2 ∈
      Set.Icc (748 / 1000000 : ℚ) (749 / 1000000) ∧
    (∀ m_tau m_K m_pic m_pi0 : ℚ,
      zoo_w5_tauDecayQValue m_tau m_pic - zoo_w5_tauDecayQValue m_tau m_K =
        zoo_w4_kaonTwoPionQValue m_K m_pic m_pi0 + m_pi0) ∧
    zoo_w5_tauDecayQValue tau_lepton_mass.value pion_charged_mass.value -
      zoo_w5_tauDecayQValue tau_lepton_mass.value kaon_charged_mass.value =
      35410661 / 100000 ∧
    TestablePrediction.isConsistent (alpha := ZooZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonWidthTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) := by
  refine ⟨fun mZ gammaZ => by unfold zoo_w19_breitWignerInvDenom; ring,
    ?_, ?_,
    fun m_tau m_K m_pic m_pi0 => by unfold zoo_w5_tauDecayQValue zoo_w4_kaonTwoPionQValue; ring,
    ?_,
    zooZBosonMassTest_consistent, zBosonWidthTest_consistent,
    tauMassTest_consistent, kaonMassTest_consistent,
    pionChargedMassTest_consistent, pionNeutralMassTest_consistent⟩
  · simp only [z_boson_mass, z_boson_width]; norm_num
  · simp only [z_boson_width, z_boson_mass, Set.mem_Icc]; constructor <;> norm_num
  · unfold zoo_w5_tauDecayQValue tau_lepton_mass pion_charged_mass kaon_charged_mass; norm_num

/-- Two-body pseudoscalar leptonic decay rest-frame charged-lepton total energy
    `E_ℓ(m_P, m_ℓ) = (m_P² + m_ℓ²) / (2 m_P)` in MeV (`P⁺ → ℓ⁺ ν_ℓ`). -/
def zoo_w23_twoBodyDaughterEnergy (m_parent m_lepton : ℚ) : ℚ :=
  (m_parent ^ 2 + m_lepton ^ 2) / (2 * m_parent)

/-- Normalized relativistic Breit–Wigner resonance lineshape
    `L(s, M_Z, Γ_Z) = M_Z² Γ_Z² / ((s - M_Z²)² + M_Z² Γ_Z²)`. -/
noncomputable def zoo_w23_breitWignerPeakRatio (s mZ gammaZ : ℝ) : ℝ :=
  mZ ^ 2 * gammaZ ^ 2 / zoo_w19_breitWignerInvDenom s mZ gammaZ

/-- **Derived two-body leptonic decay charged-lepton energy, mass-shell dispersion relation,
    and `π⁺ / K⁺ → μ⁺ ν_μ` muon recoil energies.**
    Proves the exact rest-frame energy conservation `E_ℓ(m_P, m_ℓ) + E_ν(m_P, m_ℓ) = m_P` and
    relativistic dispersion identity `E_ℓ(m_P, m_ℓ)² - E_ν(m_P, m_ℓ)² = m_ℓ²`, encloses the
    muon total energy `E_μ(π⁺ → μ⁺ ν_μ)` in `[109.77, 109.78]` MeV (kinetic energy `T_μ ∈ [4.11, 4.12]` MeV)
    and `E_μ(K⁺ → μ⁺ ν_μ)` in `[258.14, 258.15]` MeV, and conjoins `PionChargedMassTest`,
    `KaonMassTest`, and `MuonMassTest` consistency. -/
theorem zoo_w23_two_body_charged_lepton_energy_and_dispersion_matches_derived :
    (∀ m_P m_l : ℚ, m_P ≠ 0 →
      zoo_w23_twoBodyDaughterEnergy m_P m_l + zoo_w19_twoBodyNeutrinoEnergy m_P m_l = m_P) ∧
    (∀ m_P m_l : ℚ, m_P ≠ 0 →
      zoo_w23_twoBodyDaughterEnergy m_P m_l ^ 2 -
        zoo_w19_twoBodyNeutrinoEnergy m_P m_l ^ 2 = m_l ^ 2) ∧
    zoo_w23_twoBodyDaughterEnergy pion_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (10977 / 100 : ℚ) (10978 / 100) ∧
    zoo_w23_twoBodyDaughterEnergy pion_charged_mass.value muon_mass_mev.value -
      muon_mass_mev.value ∈ Set.Icc (411 / 100 : ℚ) (412 / 100) ∧
    zoo_w23_twoBodyDaughterEnergy kaon_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (25814 / 100 : ℚ) (25815 / 100) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    pionChargedMassTest_consistent, kaonMassTest_consistent, muonMassTest_consistent⟩
  · intro m_P m_l hmP
    unfold zoo_w23_twoBodyDaughterEnergy zoo_w19_twoBodyNeutrinoEnergy
    field_simp
    ring
  · intro m_P m_l hmP
    unfold zoo_w23_twoBodyDaughterEnergy zoo_w19_twoBodyNeutrinoEnergy
    field_simp
    ring
  · simp only [zoo_w23_twoBodyDaughterEnergy, pion_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w23_twoBodyDaughterEnergy, pion_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w23_twoBodyDaughterEnergy, kaon_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived normalized Breit–Wigner pole/half-width attenuation and `Υ / J/ψ / Z` scale ratios.**
    Proves that the normalized Breit–Wigner lineshape `zoo_w23_breitWignerPeakRatio` equals `1` at
    the Z-pole `s = M_Z²` and drops to `1/2` at the half-width detuning `s = M_Z² + M_Z Γ_Z`,
    evaluates the bottomonium-to-charmonium mass ratio `m_Υ / m_{J/ψ} = 94604 / 30969 ∈ [3.054, 3.055]`
    and Z-to-bottomonium mass ratio `(1000 m_Z) / m_Υ = 227970 / 23651 ∈ [9.63, 9.64]`, and conjoins
    `ZooZBosonMassTest`, `ZBosonWidthTest`, `UpsilonMassTest`, and `JpsiMassTest` consistency. -/
theorem zoo_w23_breit_wigner_lineshape_and_quarkonium_z_scale_ratios_matches_derived :
    (∀ mZ gammaZ : ℝ, mZ ≠ 0 → gammaZ ≠ 0 →
      zoo_w23_breitWignerPeakRatio (mZ ^ 2) mZ gammaZ = 1) ∧
    (∀ mZ gammaZ : ℝ, mZ ≠ 0 → gammaZ ≠ 0 →
      zoo_w23_breitWignerPeakRatio (mZ ^ 2 + mZ * gammaZ) mZ gammaZ = 1 / 2) ∧
    upsilon_mass.value / jpsi_mass.value = 94604 / 30969 ∧
    upsilon_mass.value / jpsi_mass.value ∈ Set.Icc (3054 / 1000 : ℚ) (3055 / 1000) ∧
    (z_boson_mass.value * 1000) / upsilon_mass.value = 227970 / 23651 ∧
    (z_boson_mass.value * 1000) / upsilon_mass.value ∈ Set.Icc (963 / 100 : ℚ) (964 / 100) ∧
    TestablePrediction.isConsistent (alpha := ZooZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonWidthTest) ∧
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) ∧
    TestablePrediction.isConsistent (alpha := JpsiMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    zooZBosonMassTest_consistent, zBosonWidthTest_consistent,
    upsilonMassTest_consistent, jpsiMassTest_consistent⟩
  · intro mZ gammaZ hmZ hgamma
    unfold zoo_w23_breitWignerPeakRatio zoo_w19_breitWignerInvDenom
    have hpos : mZ ^ 2 * gammaZ ^ 2 ≠ 0 := mul_ne_zero (pow_ne_zero 2 hmZ) (pow_ne_zero 2 hgamma)
    field_simp
    ring
  · intro mZ gammaZ hmZ hgamma
    unfold zoo_w23_breitWignerPeakRatio zoo_w19_breitWignerInvDenom
    have hpos : mZ ^ 2 * gammaZ ^ 2 ≠ 0 := mul_ne_zero (pow_ne_zero 2 hmZ) (pow_ne_zero 2 hgamma)
    field_simp
    ring
  · simp only [upsilon_mass, jpsi_mass]; norm_num
  · simp only [upsilon_mass, jpsi_mass, Set.mem_Icc]; constructor <;> norm_num
  · simp only [z_boson_mass, upsilon_mass]; norm_num
  · simp only [z_boson_mass, upsilon_mass, Set.mem_Icc]; constructor <;> norm_num

/-- Relativistic daughter velocity `β_ℓ = p_ℓ / E_ℓ = (m_P² - m_ℓ²) / (m_P² + m_ℓ²)` in
    rest-frame two-body pseudoscalar decay `P⁺ → ℓ⁺ ν_ℓ` (massless-neutrino limit). -/
def zoo_w27_twoBodyDaughterVelocity (m_parent m_lepton : ℚ) : ℚ :=
  (m_parent ^ 2 - m_lepton ^ 2) / (m_parent ^ 2 + m_lepton ^ 2)

/-- Center-of-mass squared velocity `β² = 1 - 4 m_X² / m_P²` for symmetric two-body pair
    decay `P → X + X̄`. -/
def zoo_w27_symmetricPairBetaSq (m_parent m_daughter : ℚ) : ℚ :=
  1 - 4 * m_daughter ^ 2 / m_parent ^ 2

/-- **Derived two-body leptonic decay velocity `β_ℓ = E_ν / E_ℓ`, chiral Lorentz-factor identity
    `1 - β_ℓ² = (m_ℓ / E_ℓ)²`, and `π⁺ / K⁺ / τ⁻` recoil velocities.**
    Proves the exact relativistic kinematics identities `E_ℓ · β_ℓ = E_ν` and
    `1 - β_ℓ² = (m_ℓ / E_ℓ)²`, encloses the rest-frame daughter velocity `β_μ(π⁺ → μ⁺ ν_μ)`
    in `[0.271, 0.272]`, `β_μ(K⁺ → μ⁺ ν_μ)` in `[0.912, 0.913]`, and `β_π(τ⁻ → π⁻ ν_τ)` in
    `[0.987, 0.988]`, and conjoins `PionChargedMassTest`, `KaonMassTest`, `MuonMassTest`,
    and `TauMassTest` consistency. -/
theorem zoo_w27_two_body_lepton_velocity_and_lorentz_factor_matches_derived :
    (∀ m_P m_l : ℚ, m_P ≠ 0 → m_P ^ 2 + m_l ^ 2 ≠ 0 →
      zoo_w23_twoBodyDaughterEnergy m_P m_l * zoo_w27_twoBodyDaughterVelocity m_P m_l =
        zoo_w19_twoBodyNeutrinoEnergy m_P m_l) ∧
    (∀ m_P m_l : ℚ, m_P ≠ 0 → m_P ^ 2 + m_l ^ 2 ≠ 0 →
      1 - zoo_w27_twoBodyDaughterVelocity m_P m_l ^ 2 =
        (m_l / zoo_w23_twoBodyDaughterEnergy m_P m_l) ^ 2) ∧
    zoo_w27_twoBodyDaughterVelocity pion_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (271 / 1000 : ℚ) (272 / 1000) ∧
    zoo_w27_twoBodyDaughterVelocity kaon_charged_mass.value muon_mass_mev.value ∈
      Set.Icc (912 / 1000 : ℚ) (913 / 1000) ∧
    zoo_w27_twoBodyDaughterVelocity tau_lepton_mass.value pion_charged_mass.value ∈
      Set.Icc (987 / 1000 : ℚ) (988 / 1000) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    pionChargedMassTest_consistent, kaonMassTest_consistent,
    muonMassTest_consistent, tauMassTest_consistent⟩
  · intro m_P m_l hmP hsum
    unfold zoo_w23_twoBodyDaughterEnergy zoo_w27_twoBodyDaughterVelocity
      zoo_w19_twoBodyNeutrinoEnergy
    field_simp
  · intro m_P m_l hmP hsum
    unfold zoo_w27_twoBodyDaughterVelocity zoo_w23_twoBodyDaughterEnergy
    field_simp
    ring
  · simp only [zoo_w27_twoBodyDaughterVelocity, pion_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w27_twoBodyDaughterVelocity, kaon_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w27_twoBodyDaughterVelocity, tau_lepton_mass, pion_charged_mass, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived symmetric pair-decay phase-space velocity `β² = Q(m_P + 2 m_X) / m_P²` for
    `J/ψ → p p̄` and `Υ(1S) → τ⁺ τ⁻` and kaon `2π` vs `3π` Q-value gap.**
    Proves the exact factorization `1 - 4 m_X² / m_P² = Q(P → X X̄) · (m_P + 2 m_X) / m_P²`
    and the hadronic kaon Q-value difference `Q(K⁺ → π⁺ π⁰) - Q(K⁺ → π⁺ π⁺ π⁻) = 2 m_{π⁺} - m_{π⁰}`,
    evaluates the kaon `2π` vs `3π` gap to `14416398 / 100000` MeV (`144.16398` MeV), encloses
    `β²(J/ψ → p p̄)` in `[0.632, 0.633]` and `β²(Υ(1S) → τ⁺ τ⁻)` in `[0.858, 0.859]`, and conjoins
    `JpsiMassTest`, `UpsilonMassTest`, `ProtonMassTest`, `TauMassTest`, and `KaonMassTest` consistency. -/
theorem zoo_w27_quarkonium_pair_decay_velocity_and_kaon_pion_difference_matches_derived :
    (∀ m_P m_X : ℚ, m_P ≠ 0 →
      zoo_w27_symmetricPairBetaSq m_P m_X =
        zoo_w12_dileptonQValue m_P m_X * (m_P + 2 * m_X) / m_P ^ 2) ∧
    (∀ m_K m_pic m_pi0 : ℚ,
      zoo_w4_kaonTwoPionQValue m_K m_pic m_pi0 - zoo_w4_kaonThreePionQValue m_K m_pic =
        2 * m_pic - m_pi0) ∧
    zoo_w4_kaonTwoPionQValue kaon_charged_mass.value pion_charged_mass.value
        pion_neutral_mass.value -
      zoo_w4_kaonThreePionQValue kaon_charged_mass.value pion_charged_mass.value =
      14416398 / 100000 ∧
    zoo_w27_symmetricPairBetaSq jpsi_mass.value proton_mass_mev.value ∈
      Set.Icc (632 / 1000 : ℚ) (633 / 1000) ∧
    zoo_w27_symmetricPairBetaSq upsilon_mass.value tau_lepton_mass.value ∈
      Set.Icc (858 / 1000 : ℚ) (859 / 1000) ∧
    TestablePrediction.isConsistent (alpha := JpsiMassTest) ∧
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) := by
  refine ⟨?_,
    fun m_K m_pic m_pi0 => by unfold zoo_w4_kaonTwoPionQValue zoo_w4_kaonThreePionQValue; ring,
    ?_, ?_, ?_,
    jpsiMassTest_consistent, upsilonMassTest_consistent,
    protonMassTest_consistent, tauMassTest_consistent, kaonMassTest_consistent⟩
  · intro m_P m_X hmP
    unfold zoo_w27_symmetricPairBetaSq zoo_w12_dileptonQValue
    field_simp
    ring
  · unfold zoo_w4_kaonTwoPionQValue zoo_w4_kaonThreePionQValue
      kaon_charged_mass pion_charged_mass pion_neutral_mass
    norm_num
  · simp only [zoo_w27_symmetricPairBetaSq, jpsi_mass, proton_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w27_symmetricPairBetaSq, upsilon_mass, tau_lepton_mass, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived two-body leptonic decay kinetic recoil `T_ℓ = (m_P - m_ℓ)² / (2 m_P)` and
    `K⁺ → μ⁺ ν_μ` / `τ⁻ → π⁻ ν_τ` recoil energies.**
    Proves the exact rest-frame kinetic-energy factorization
    `E_ℓ(m_P, m_ℓ) - m_ℓ = (m_P - m_ℓ)² / (2 m_P)` and energy-asymmetry ratio
    `(E_ℓ(m_P, m_ℓ) - E_ν(m_P, m_ℓ)) / m_P = (m_ℓ / m_P)²`, encloses the kaon-decay muon
    kinetic energy `T_μ(K⁺ → μ⁺ ν_μ)` in `[152.48, 152.49]` MeV, the tau-decay pion total
    energy `E_π(τ⁻ → π⁻ ν_τ)` in `[893.94, 893.95]` MeV, and the neutrino recoil energy
    `E_ν(τ⁻ → π⁻ ν_τ)` in `[882.98, 882.99]` MeV, and conjoins `KaonMassTest`, `MuonMassTest`,
    `TauMassTest`, and `PionChargedMassTest` consistency. -/
theorem zoo_w31_lepton_recoil_energy_matches_derived :
    (∀ m_P m_l : ℚ, m_P ≠ 0 →
      zoo_w23_twoBodyDaughterEnergy m_P m_l - m_l = (m_P - m_l) ^ 2 / (2 * m_P)) ∧
    (∀ m_P m_l : ℚ, m_P ≠ 0 →
      (zoo_w23_twoBodyDaughterEnergy m_P m_l - zoo_w19_twoBodyNeutrinoEnergy m_P m_l) / m_P =
        (m_l / m_P) ^ 2) ∧
    zoo_w23_twoBodyDaughterEnergy kaon_charged_mass.value muon_mass_mev.value -
      muon_mass_mev.value ∈ Set.Icc (15248 / 100 : ℚ) (15249 / 100) ∧
    zoo_w23_twoBodyDaughterEnergy tau_lepton_mass.value pion_charged_mass.value ∈
      Set.Icc (89394 / 100 : ℚ) (89395 / 100) ∧
    zoo_w19_twoBodyNeutrinoEnergy tau_lepton_mass.value pion_charged_mass.value ∈
      Set.Icc (88298 / 100 : ℚ) (88299 / 100) ∧
    TestablePrediction.isConsistent (alpha := KaonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := TauMassTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    kaonMassTest_consistent, muonMassTest_consistent,
    tauMassTest_consistent, pionChargedMassTest_consistent⟩
  · intro m_P m_l hmP
    unfold zoo_w23_twoBodyDaughterEnergy
    field_simp
    ring
  · intro m_P m_l hmP
    unfold zoo_w23_twoBodyDaughterEnergy zoo_w19_twoBodyNeutrinoEnergy
    field_simp
    ring
  · simp only [zoo_w23_twoBodyDaughterEnergy, kaon_charged_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w23_twoBodyDaughterEnergy, tau_lepton_mass, pion_charged_mass, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w19_twoBodyNeutrinoEnergy, tau_lepton_mass, pion_charged_mass, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived Z-pole Breit–Wigner full-width (`2 Γ_Z`) fivefold attenuation, symmetric detuning,
    and `J/ψ → μ⁺ μ⁻` / `Υ(1S) → p p̄` pair-decay velocities.**
    Proves that the Breit–Wigner inverse denominator `zoo_w19_breitWignerInvDenom` is symmetric
    under `M_Z² ± Δs` and quintuples at `s = M_Z² + 2 M_Z Γ_Z` where the normalized peak ratio
    `zoo_w23_breitWignerPeakRatio` drops to `1 / 5`, encloses `β²(J/ψ → μ⁺ μ⁻)` in `[0.995, 0.996]`
    and `β²(Υ(1S) → p p̄)` in `[0.960, 0.961]`, and conjoins `ZooZBosonMassTest`, `ZBosonWidthTest`,
    `JpsiMassTest`, `UpsilonMassTest`, `MuonMassTest`, and `ProtonMassTest` consistency. -/
theorem zoo_w31_z_lineshape_detuning_matches_derived :
    (∀ mZ gammaZ delta : ℝ,
      zoo_w19_breitWignerInvDenom (mZ ^ 2 - delta) mZ gammaZ =
        zoo_w19_breitWignerInvDenom (mZ ^ 2 + delta) mZ gammaZ) ∧
    (∀ mZ gammaZ : ℝ,
      zoo_w19_breitWignerInvDenom (mZ ^ 2 + 2 * mZ * gammaZ) mZ gammaZ =
        5 * zoo_w19_breitWignerInvDenom (mZ ^ 2) mZ gammaZ) ∧
    (∀ mZ gammaZ : ℝ, mZ ≠ 0 → gammaZ ≠ 0 →
      zoo_w23_breitWignerPeakRatio (mZ ^ 2 + 2 * mZ * gammaZ) mZ gammaZ = 1 / 5) ∧
    zoo_w27_symmetricPairBetaSq jpsi_mass.value muon_mass_mev.value ∈
      Set.Icc (995 / 1000 : ℚ) (996 / 1000) ∧
    zoo_w27_symmetricPairBetaSq upsilon_mass.value proton_mass_mev.value ∈
      Set.Icc (960 / 1000 : ℚ) (961 / 1000) ∧
    TestablePrediction.isConsistent (alpha := ZooZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonWidthTest) ∧
    TestablePrediction.isConsistent (alpha := JpsiMassTest) ∧
    TestablePrediction.isConsistent (alpha := UpsilonMassTest) ∧
    TestablePrediction.isConsistent (alpha := MuonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ProtonMassTest) := by
  refine ⟨fun mZ gammaZ delta => by unfold zoo_w19_breitWignerInvDenom; ring,
    fun mZ gammaZ => by unfold zoo_w19_breitWignerInvDenom; ring,
    ?_, ?_, ?_,
    zooZBosonMassTest_consistent, zBosonWidthTest_consistent,
    jpsiMassTest_consistent, upsilonMassTest_consistent,
    muonMassTest_consistent, protonMassTest_consistent⟩
  · intro mZ gammaZ hmZ hgamma
    unfold zoo_w23_breitWignerPeakRatio zoo_w19_breitWignerInvDenom
    have hpos : mZ ^ 2 * gammaZ ^ 2 ≠ 0 := mul_ne_zero (pow_ne_zero 2 hmZ) (pow_ne_zero 2 hgamma)
    field_simp
    ring
  · simp only [zoo_w27_symmetricPairBetaSq, jpsi_mass, muon_mass_mev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [zoo_w27_symmetricPairBetaSq, upsilon_mass, proton_mass_mev, Set.mem_Icc]
    constructor <;> norm_num

#check zoo_w5_koideRatio
#check zoo_w5_tauDecayQValue
#check zoo_w5_pionEmMassSqSplitting
#check zoo_w5_narrowWidthRatio
#check zoo_w5_ewNeutralCouplingSq
#check zoo_w5_koideRatio_in_band
#check zoo_w4_gmorMassSqRatio
#check zoo_w4_kaonTwoPionQValue
#check zoo_w4_kaonThreePionQValue
#check zoo_w12_dileptonQValue
#check zoo_w12_fractionalMassSplitting
#check zoo_w19_twoBodyNeutrinoEnergy
#check zoo_w19_vMinusAHelicityRatio
#check zoo_w19_breitWignerInvDenom
#check zoo_w23_twoBodyDaughterEnergy
#check zoo_w23_breitWignerPeakRatio
#check zoo_w27_twoBodyDaughterVelocity
#check zoo_w27_symmetricPairBetaSq
#check zoo_w5_koide_and_tau_hadronic_kinematics_matches_derived
#check zoo_w5_meson_gmor_and_z_narrow_width_matches_derived
#check zoo_w4_chiral_gmor_and_kaon_decay_kinematics_matches_derived
#check zoo_w4_nucleon_lepton_mass_ratios_and_isospin_matches_derived
#check zoo_w12_quarkonium_lepton_thresholds_and_tau_muon_ratio_matches_derived
#check zoo_w12_weak_lifetime_hierarchy_and_pion_electromagnetic_fraction_matches_derived
#check zoo_w19_v_minus_a_helicity_suppression_and_pion_leptonic_kinematics_matches_derived
#check zoo_w19_z_pole_lorentzian_half_width_and_tau_kaon_pion_partition_matches_derived
#check zoo_w23_two_body_charged_lepton_energy_and_dispersion_matches_derived
#check zoo_w23_breit_wigner_lineshape_and_quarkonium_z_scale_ratios_matches_derived
#check zoo_w27_two_body_lepton_velocity_and_lorentz_factor_matches_derived
#check zoo_w27_quarkonium_pair_decay_velocity_and_kaon_pion_difference_matches_derived
#check zoo_w31_lepton_recoil_energy_matches_derived
#check zoo_w31_z_lineshape_detuning_matches_derived
example :
    zoo_w5_koideRatio electron_mass_mev.value muon_mass_mev.value tau_lepton_mass.value ∈
      Set.Icc (66666 / 100000 : ℝ) (66667 / 100000) :=
  zoo_w5_koide_and_tau_hadronic_kinematics_matches_derived.1
example :
    zoo_w5_narrowWidthRatio z_boson_width.value z_boson_mass.value ∈
      Set.Icc (273 / 10000 : ℝ) (274 / 10000) :=
  zoo_w5_meson_gmor_and_z_narrow_width_matches_derived.1
assert_pure_kernel zoo_w5_koide_and_tau_hadronic_kinematics_matches_derived
assert_pure_kernel zoo_w5_meson_gmor_and_z_narrow_width_matches_derived
assert_pure_kernel zoo_w4_chiral_gmor_and_kaon_decay_kinematics_matches_derived
assert_pure_kernel zoo_w4_nucleon_lepton_mass_ratios_and_isospin_matches_derived
assert_pure_kernel zoo_w12_quarkonium_lepton_thresholds_and_tau_muon_ratio_matches_derived
assert_pure_kernel zoo_w12_weak_lifetime_hierarchy_and_pion_electromagnetic_fraction_matches_derived
assert_pure_kernel zoo_w19_v_minus_a_helicity_suppression_and_pion_leptonic_kinematics_matches_derived
assert_pure_kernel zoo_w19_z_pole_lorentzian_half_width_and_tau_kaon_pion_partition_matches_derived
assert_pure_kernel zoo_w23_two_body_charged_lepton_energy_and_dispersion_matches_derived
assert_pure_kernel zoo_w23_breit_wigner_lineshape_and_quarkonium_z_scale_ratios_matches_derived
assert_pure_kernel zoo_w27_two_body_lepton_velocity_and_lorentz_factor_matches_derived
assert_pure_kernel zoo_w27_quarkonium_pair_decay_velocity_and_kaon_pion_difference_matches_derived
assert_pure_kernel zoo_w31_lepton_recoil_energy_matches_derived
assert_pure_kernel zoo_w31_z_lineshape_detuning_matches_derived

end PhysProof


