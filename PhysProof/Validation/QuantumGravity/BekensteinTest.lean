/- @dashboard
id: bekenstein_test
label: Bekenstein Test
domain: quantum_gravity
phase: 10
difficulty: easy
blocks: pregeometry_target, digital_physics
blockedBy: measurement, consistency, falsifiability, bekenstein_bound
desc: Bekenstein bound validation with Sgr A* and M87* black hole entropy data
relevance: Black holes are the most information-dense objects in nature -- they exactly saturate the Bekenstein bound S = 2*pi*R*E. This file encodes EHT mass measurements for Sgr A* and M87*, defines the Bekenstein-Hawking entropy formula S_BH = 4*pi*M^2, and proves that Schwarzschild black holes saturate the bound (equality, not just inequality). The saturation proof is pure algebra: bekensteinBound(2M, M) = 2*pi*(2M)*M = 4*pi*M^2 = S_BH. Pi cancels on both sides, so `unfold; ring` suffices.
diffRationale: Easy. Saturation proof is pure ring arithmetic. Per-measurement proofs are mechanical norm_num. Zero sorrys expected.
ref: Bekenstein (1973), Hawking (1975), EHT Collaboration (2019, 2022)
url: https://en.wikipedia.org/wiki/Black_hole_thermodynamics
links:
  - Bekenstein 1973: Black Holes and Entropy | https://doi.org/10.1103/PhysRevD.7.2333 | paper
  - Hawking 1975: Particle creation by black holes | https://doi.org/10.1007/BF02345020 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: sgrA_mass
  display_name: "Sgr A* mass (EHT 2022)"
  lean_def: sgrA_mass
  value: 4.15
  uncertainty: 0.13
  unit: "1e6 M_sun"
  theory_bound: "[0, 100]"
  theory_bound_name: "Positive mass range"
  pass: true
  reference: "EHT Collaboration, ApJL 930, L12 (2022)"
  doi: "10.3847/2041-8213/ac6674"
  year: 2022
  lab: "EHT"
- name: m87_mass
  display_name: "M87* mass (EHT 2019)"
  lean_def: m87_mass
  value: 6.5
  uncertainty: 0.7
  unit: "1e9 M_sun"
  theory_bound: "[0, 100]"
  theory_bound_name: "Positive mass range"
  pass: true
  reference: "EHT Collaboration, ApJL 875, L1 (2019)"
  doi: "10.3847/2041-8213/ab0ec7"
  year: 2019
  lab: "EHT"
-/

/- PLAIN
A water glass has a maximum it can hold, and a black hole is the one object in the universe that fills its glass to the exact brim, not a drop under. This file does the bookkeeping that proves it: it shows the formula for a black hole's stored information, the **Bekenstein-Hawking entropy** 4*pi*M^2, lands precisely on the theoretical maximum (the rim), with the messy pi factor cancelling cleanly on both sides, and ties that arithmetic to the real measured masses of the black holes at the center of our galaxy (Sgr A*) and galaxy M87.
confidence: 77
breaks: The brim-full glass shows exact saturation but hides that the capacity is horizon entropy in Planck units, and the two green dots stand for masses the EHT measured, not an experimental check of the saturation, which is a universal algebraic identity.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="12" r="5.5" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="17.5" x2="40" y2="24" stroke="var(--text2)"/>
  <line x1="23" y1="24" x2="28" y2="62" stroke="var(--text2)"/>
  <line x1="57" y1="24" x2="52" y2="62" stroke="var(--text2)"/>
  <line x1="28" y1="62" x2="52" y2="62" stroke="var(--text2)"/>
  <line x1="22" y1="24" x2="58" y2="24" stroke="var(--text2)"/>
  <polygon points="24.5,24 55.5,24 52,61 28,61" fill="var(--green)" fill-opacity="0.2" stroke="none"/>
  <line x1="24" y1="24" x2="56" y2="24" stroke="var(--green)" stroke-width="2.6"/>
  <circle cx="35" cy="54" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="45" cy="54" r="2.4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# Bekenstein Bound Validation: Black Hole Entropy

This file connects the Bekenstein bound from `BekensteinBound.lean` to real astrophysical
observations from the Event Horizon Telescope (EHT). It proves that Schwarzschild black
holes *exactly saturate* the Bekenstein bound -- they are the most information-dense
objects allowed by physics.

## Main definitions

- `bekensteinHawkingEntropy`          : S_BH = 4*pi*M^2 (Bekenstein-Hawking entropy in Planck units)
- `schwarzschildRadius`               : R_s = 2*M (Schwarzschild radius in Planck units, G=c=1)
- `sgrA_mass`                         : Sgr A* mass measurement from EHT 2022
- `m87_mass`                          : M87* mass measurement from EHT 2019

## Main results

- `bekenstein_saturation`             : bekensteinBound(2M, M) = 4*pi*M^2 (pure algebra)
- `bh_entropy_le_bekenstein`          : S_BH <= bekensteinBound(2M, M) (from equality)
- `bh_entropy_saturates_bekenstein`   : S_BH = bekensteinBound(R_s, M) (via named helpers)
- `sgrA_entropy_saturates`            : Sgr A* specific saturation instance
- `m87_entropy_saturates`             : M87* specific saturation instance
- `bekenstein_falsifies_supersaturation` : any theory claiming entropy > bound is falsified

## Key technique

The saturation proof is pure algebra: `bekensteinBound (2*M) M = 2*pi*(2*M)*M = 4*pi*M^2`.
After unfolding `bekensteinBound`, this is exactly `ring`. No pi bounds, no norm_num on
irrational quantities -- pi cancels on both sides of the equality.

## Physics context

The Bekenstein-Hawking entropy S_BH = A/(4*l_P^2) = 4*pi*M^2 (in Planck units) tells us
that a black hole of mass M stores exactly 4*pi*M^2 nats of information on its horizon.
The Bekenstein bound S <= 2*pi*R*E gives the maximum entropy for ANY object of radius R
and energy E. For a Schwarzschild black hole, R = 2*M (Schwarzschild radius) and E = M
(total mass-energy), so the bound gives S <= 2*pi*(2*M)*M = 4*pi*M^2 = S_BH. The bound
is exactly saturated: black holes are maximally entropic.

## Connection to Yang-Mills

The Bekenstein bound constrains the information content of any physical region. In the
context of Yang-Mills theory, the mass gap determines the minimum energy of excitations.
Combined with the Bekenstein bound, this constrains the maximum number of distinguishable
states (and hence spectrum levels) in a bounded region -- connecting to the spectral gap
hierarchy in `SpectralGapHierarchy.lean`.

## References

- Bekenstein, J.D. (1973). "Black holes and entropy." Phys. Rev. D 7: 2333.
- Hawking, S.W. (1975). "Particle creation by black holes." Comm. Math. Phys. 43: 199.
- EHT Collaboration (2019). "First M87 Event Horizon Telescope Results." ApJL 875, L1.
- EHT Collaboration (2022). "First Sagittarius A* Event Horizon Telescope Results." ApJL 930, L12.
-/

/- NARRATIVE
This file validates the Bekenstein bound -- the theoretical maximum entropy of any
physical system -- against real astrophysical data from the Event Horizon Telescope.
It proves algebraically that Schwarzschild black holes exactly saturate the Bekenstein
bound: S_BH = bekensteinBound(2M, M) = 4*pi*M^2, a pure ring identity where pi cancels
on both sides. The EHT mass measurements for Sgr A* (4.15 x 10^6 M_sun, 2022) and
M87* (6.5 x 10^9 M_sun, 2019) are encoded as Measurement definitions, and per-object
saturation theorems are instantiated from the universal result. The file also proves
that any theory claiming entropy exceeds the Bekenstein bound is falsified by this
algebraic equality, connecting black hole thermodynamics to Wheeler's information-
theoretic foundations and the spectral gap hierarchy in the broader PhysProof architecture.
-/

/- REFERENCES
PAPER: Bekenstein, "Black holes and entropy", Phys. Rev. D 7, 2333 (1973)
  url: https://doi.org/10.1103/PhysRevD.7.2333
  doi: 10.1103/PhysRevD.7.2333
  cited_by: 7200
  "Original derivation of the entropy bound S <= 2*pi*R*E for any physical system"

PAPER: Hawking, "Particle creation by black holes", Commun. Math. Phys. 43, 199 (1975)
  url: https://doi.org/10.1007/BF02345020
  doi: 10.1007/BF02345020
  cited_by: 14000
  "Derivation of S_BH = A/(4*l_P^2) from quantum fields in curved spacetime"

PAPER: EHT Collaboration, "First M87 Event Horizon Telescope Results. I.", ApJL 875, L1 (2019)
  url: https://doi.org/10.3847/2041-8213/ab0ec7
  doi: 10.3847/2041-8213/ab0ec7
  cited_by: 3800
  "First image of a black hole shadow; M87* mass = (6.5 +- 0.7) x 10^9 M_sun"

PAPER: EHT Collaboration, "First Sagittarius A* Event Horizon Telescope Results. I.", ApJL 930, L12 (2022)
  url: https://doi.org/10.3847/2041-8213/ac6674
  doi: 10.3847/2041-8213/ac6674
  cited_by: 1200
  "First image of Sgr A*; mass = (4.15 +- 0.13) x 10^6 M_sun"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.BekensteinBound
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Helper definitions -/

/-- The Bekenstein-Hawking entropy of a Schwarzschild black hole of mass M
    in Planck units (G = c = hbar = k_B = 1).

    S_BH = A / (4 * l_P^2) where A = 4*pi*R_s^2 = 4*pi*(2M)^2 = 16*pi*M^2,
    and l_P = 1 in Planck units. So S_BH = 16*pi*M^2 / 4 = 4*pi*M^2.

    This is the entropy of the black hole as derived by Bekenstein (1973) and
    Hawking (1975) from the area of the event horizon. -/
noncomputable def bekensteinHawkingEntropy (M : ℝ) : ℝ := 4 * Real.pi * M ^ 2

/-- The Schwarzschild radius of a black hole of mass M in Planck units (G = c = 1).

    R_s = 2*G*M/c^2 = 2*M in natural units.

    This is the radius of the event horizon: the surface from within which
    not even light can escape. -/
noncomputable def schwarzschildRadius (M : ℝ) : ℝ := 2 * M

/-- The **horizon area** of a Schwarzschild black hole of mass `M`: the area
    of the event-horizon sphere of radius `R_s = 2M`,
    `A = 4π R_s² = 4π(2M)² = 16π M²` (natural units `G = c = 1`).

    Built from `schwarzschildRadius` so the `A/4 = S_BH` saturation collapse
    is a genuine geometric identity, not a coincidence of two hand-typed
    coefficients. Used by `schwarzschild_bousso_saturation_ratio_matches_derived`
    in `BoussoBoundTest.lean`. -/
noncomputable def schwarzschildHorizonArea (M : ℝ) : ℝ :=
  4 * Real.pi * (schwarzschildRadius M) ^ 2

/-- **The holographic 1/4, derived.** A Schwarzschild horizon's area over four
    equals its Bekenstein-Hawking entropy: `A/4 = 16πM²/4 = 4πM² = S_BH`. The
    three independent Schwarzschild quantities — sphere area `16πM²`, entropy
    `4πM²`, and the Bekenstein bound `2π R_s M` (`bekenstein_saturation`) — all
    collapse to `4πM²`; that coincidence *is* the Bousso/Bekenstein-Hawking
    coefficient `1/4`. Pure `unfold; ring`. -/
theorem bekensteinHawking_eq_area_div_four (M : ℝ) :
    bekensteinHawkingEntropy M = schwarzschildHorizonArea M / 4 := by
  unfold bekensteinHawkingEntropy schwarzschildHorizonArea schwarzschildRadius; ring

/-! ## Generic reusable lemmas: Bekenstein saturation -/

/-- **Core saturation theorem:** The Bekenstein bound at Schwarzschild radius equals
    the Bekenstein-Hawking entropy.

    bekensteinBound(2M, M) = 2*pi*(2M)*M = 4*pi*M^2

    This is pure algebra -- pi cancels on both sides. The proof is just `unfold; ring`.
    This is physically deep: it says black holes are the MOST information-dense objects
    in nature, saturating the theoretical maximum. -/
theorem bekenstein_saturation (M : ℝ) :
    bekensteinBound (2 * M) M = 4 * Real.pi * M ^ 2 :=
  calc
    bekensteinBound (2 * M) M
      = 2 * Real.pi * (2 * M) * M := by unfold bekensteinBound; rfl
    _ = 2 * Real.pi * 2 * (M * M) := by ring
    _ = 4 * Real.pi * M^2        := by ring

/-- The Bekenstein-Hawking entropy is at most the Bekenstein bound at Schwarzschild radius.

    This follows trivially from saturation (equality implies <=). Stated separately
    because the inequality form is often what's needed in applications. -/
theorem bh_entropy_le_bekenstein (M : ℝ) :
    bekensteinHawkingEntropy M ≤ bekensteinBound (2 * M) M := by
  unfold bekensteinHawkingEntropy
  rw [bekenstein_saturation]

/-- **Saturation with named helpers:** The Bekenstein-Hawking entropy exactly equals
    the Bekenstein bound evaluated at the Schwarzschild radius.

    S_BH(M) = bekensteinBound(R_s(M), M)

    This is the most readable form of the saturation result, using the named
    `schwarzschildRadius` and `bekensteinHawkingEntropy` definitions. -/
theorem bh_entropy_saturates_bekenstein (M : ℝ) :
    bekensteinHawkingEntropy M = bekensteinBound (schwarzschildRadius M) M := by
  unfold bekensteinHawkingEntropy schwarzschildRadius bekensteinBound; ring

/-- The Bekenstein-Hawking entropy is non-negative for any mass. -/
theorem bekensteinHawkingEntropy_nonneg (M : ℝ) :
    0 ≤ bekensteinHawkingEntropy M := by
  unfold bekensteinHawkingEntropy
  apply mul_nonneg
  apply mul_nonneg
  · linarith [Real.pi_pos]
  · exact Real.pi_pos.le
  · exact sq_nonneg M

/-- The Bekenstein-Hawking entropy is strictly positive for positive mass. -/
theorem bekensteinHawkingEntropy_pos (M : ℝ) (hM : 0 < M) :
    0 < bekensteinHawkingEntropy M := by
  unfold bekensteinHawkingEntropy
  have hpi : (0 : ℝ) < Real.pi := Real.pi_pos
  positivity

/-! ## Experimental data: EHT black hole mass measurements -/

/-- **Sgr A* mass measurement (EHT 2022).**

    The Event Horizon Telescope collaboration measured the mass of the
    supermassive black hole at the center of the Milky Way:
    M = (4.15 ± 0.13) x 10^6 solar masses.

    We encode the mass in units of 10^6 solar masses (the natural scale for
    Sgr A*). Since the saturation proof is universal (works for ALL M > 0),
    the specific units don't affect the mathematical content. -/
def sgrA_mass : Measurement where
  experimentName := "Sgr A* mass (EHT 2022)"
  source := "EHT Collaboration, ApJL 930, L12 (2022)"
  doi := "10.3847/2041-8213/ac6674"
  year := 2022
  value := 415 / 100        -- 4.15 (in units of 10^6 M_sun)
  uncertainty := 13 / 100   -- ± 0.13
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- **M87* mass measurement (EHT 2019).**

    The Event Horizon Telescope collaboration measured the mass of the
    supermassive black hole at the center of M87:
    M = (6.5 ± 0.7) x 10^9 solar masses.

    We encode the mass in units of 10^9 solar masses (the natural scale for
    M87*). This was the first direct image of a black hole's shadow. -/
def m87_mass : Measurement where
  experimentName := "M87* mass (EHT 2019)"
  source := "EHT Collaboration, ApJL 875, L1 (2019)"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 65 / 10          -- 6.5 (in units of 10^9 M_sun)
  uncertainty := 7 / 10     -- ± 0.7
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-! ## Per-black-hole named theorems -/

/-- The lower bound of the Sgr A* mass measurement is positive.
    This ensures the Bekenstein bound is well-defined and positive for Sgr A*. -/
theorem sgrA_mass_positive : (0 : ℝ) < (sgrA_mass.value : ℝ) - sgrA_mass.uncertainty := by
  simp [sgrA_mass]; norm_num

/-- The lower bound of the M87* mass measurement is positive.
    This ensures the Bekenstein bound is well-defined and positive for M87*. -/
theorem m87_mass_positive : (0 : ℝ) < (m87_mass.value : ℝ) - m87_mass.uncertainty := by
  simp [m87_mass]; norm_num

/-- **Sgr A* saturates the Bekenstein bound.**

    The Bekenstein-Hawking entropy of a black hole with Sgr A*'s measured mass
    exactly equals the Bekenstein bound at its Schwarzschild radius. This is
    an instance of the universal saturation theorem. -/
theorem sgrA_entropy_saturates :
    bekensteinHawkingEntropy (sgrA_mass.value : ℝ) =
    bekensteinBound (schwarzschildRadius (sgrA_mass.value : ℝ)) (sgrA_mass.value : ℝ) :=
  bh_entropy_saturates_bekenstein _

/-- **M87* saturates the Bekenstein bound.**

    The Bekenstein-Hawking entropy of a black hole with M87*'s measured mass
    exactly equals the Bekenstein bound at its Schwarzschild radius. This is
    an instance of the universal saturation theorem. -/
theorem m87_entropy_saturates :
    bekensteinHawkingEntropy (m87_mass.value : ℝ) =
    bekensteinBound (schwarzschildRadius (m87_mass.value : ℝ)) (m87_mass.value : ℝ) :=
  bh_entropy_saturates_bekenstein _

/-- The Bekenstein bound at Sgr A*'s Schwarzschild radius is strictly positive. -/
theorem sgrA_bekenstein_pos :
    0 < bekensteinBound (schwarzschildRadius (sgrA_mass.value : ℝ)) (sgrA_mass.value : ℝ) := by
  rw [← sgrA_entropy_saturates]
  exact bekensteinHawkingEntropy_pos _ (by simp [sgrA_mass])

/-- The Bekenstein bound at M87*'s Schwarzschild radius is strictly positive. -/
theorem m87_bekenstein_pos :
    0 < bekensteinBound (schwarzschildRadius (m87_mass.value : ℝ)) (m87_mass.value : ℝ) := by
  rw [← m87_entropy_saturates]
  exact bekensteinHawkingEntropy_pos _ (by simp [m87_mass])

/-! ## Falsification chain -/

/-- **Falsification of super-saturation claims.**

    Any theory T that claims a Schwarzschild black hole's entropy EXCEEDS the
    Bekenstein bound is falsified by the algebraic equality. Since S_BH = bound
    exactly, no theory can consistently claim S > bound.

    This is Popper's falsifiability criterion applied to black hole thermodynamics:
    the algebraic saturation proof serves as the "experimental" refutation. -/
theorem bekenstein_falsifies_supersaturation (T : Prop) (M : ℝ)
    (hT : T → bekensteinBound (schwarzschildRadius M) M < bekensteinHawkingEntropy M) :
    ¬ T := by
  intro hT_true
  have hsat := bh_entropy_saturates_bekenstein M
  linarith [hT hT_true]

/-- **Falsification variant using the direct Bekenstein bound form.**

    Any theory claiming that a black hole with Schwarzschild radius 2M and
    energy M has entropy exceeding 4*pi*M^2 is falsified, because the
    Bekenstein bound at (2M, M) equals exactly 4*pi*M^2. -/
theorem bekenstein_falsifies_excess_entropy (T : Prop) (M : ℝ)
    (hT : T → bekensteinBound (2 * M) M < 4 * Real.pi * M ^ 2) :
    ¬ T := by
  intro hT_true
  have hsat := bekenstein_saturation M
  linarith [hT hT_true]

/-! ## Type checks -/

#check bekensteinHawkingEntropy
#check schwarzschildRadius
#check schwarzschildHorizonArea
#check bekensteinHawking_eq_area_div_four
#check bekenstein_saturation
#check bh_entropy_le_bekenstein
#check bh_entropy_saturates_bekenstein
#check bekensteinHawkingEntropy_nonneg
#check bekensteinHawkingEntropy_pos
#check sgrA_mass
#check m87_mass
#check sgrA_mass_positive
#check m87_mass_positive
#check sgrA_entropy_saturates
#check m87_entropy_saturates
#check sgrA_bekenstein_pos
#check m87_bekenstein_pos
#check bekenstein_falsifies_supersaturation
#check bekenstein_falsifies_excess_entropy

/-! ## TestablePrediction instances -/

/-- Phantom type identifying the Sgr A* mass measurement as a testable prediction.

    The `TestablePrediction` instance captures the interval containment aspect:
    the measured mass (4.15 +- 0.13, in 10^6 solar masses) lies within the
    physically reasonable mass range [0, 100]. The deeper algebraic saturation
    theorems (e.g., `bekenstein_saturation`) remain as separate, stronger results. -/
inductive SgrABekensteinTest : Type

/-- Sgr A* mass measurement as a testable prediction: the EHT 2022 mass
    measurement is compared against a physically reasonable positive mass
    interval [0, 100] (in 10^6 solar masses). The measurement interval
    [4.02, 4.28] is trivially contained in [0, 100]. -/
noncomputable instance : TestablePrediction SgrABekensteinTest where
  theoreticalBound := Set.Icc 0 100
  measurement := sgrA_mass

/-- The Sgr A* Bekenstein test prediction is consistent: the mass measurement
    [4.02, 4.28] lies within the positive mass range [0, 100]. -/
theorem sgrABekensteinTest_consistent :
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) := by
  show sgrA_mass.consistentWith (Set.Icc 0 100)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> push_cast <;> norm_num [sgrA_mass]

#check SgrABekensteinTest
#check @TestablePrediction.isConsistent (alpha := SgrABekensteinTest)
#check sgrABekensteinTest_consistent

/-- Phantom type identifying the M87* mass measurement as a testable prediction
    (s711 pass 27, missing-instance — the file's other load-bearing mass node).

    Captures the interval-containment aspect: the EHT 2019 measured mass
    (6.5 ± 0.7, in **10⁹ solar masses** — EHT Collaboration, ApJL 875, L1)
    lies within the physically reasonable mass range [0, 100]. The deeper
    algebraic saturation theorems (e.g., `m87_entropy_saturates`) remain as
    separate, stronger results. -/
inductive M87BekensteinTest : Type

/-- M87* mass measurement as a testable prediction: the EHT 2019 mass
    measurement is compared against a physically reasonable positive mass
    interval [0, 100] (in 10⁹ solar masses). The measurement interval
    [5.8, 7.2] is trivially contained in [0, 100]. -/
noncomputable instance : TestablePrediction M87BekensteinTest where
  theoreticalBound := Set.Icc 0 100
  measurement := m87_mass

/-- The M87* Bekenstein test prediction is consistent: the mass measurement
    [5.8, 7.2] lies within the positive mass range [0, 100]. -/
theorem m87BekensteinTest_consistent :
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  show m87_mass.consistentWith (Set.Icc 0 100)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> push_cast <;> norm_num [m87_mass]

#check M87BekensteinTest
#check @TestablePrediction.isConsistent (alpha := M87BekensteinTest)
#check m87BekensteinTest_consistent

/-! ## Long-chain reasoning: measurement bracketed through saturation -/

/-- **Long-chain reasoning theorem** linking the EHT 2019 M87* mass
    measurement to the universal Bekenstein-Hawking saturation theorem.

    ### The chain

    1. **Core theorem (this file):** `bh_entropy_saturates_bekenstein` gives
       the universal equality `S_BH(M) = bekensteinBound(R_s(M), M)` for
       every Schwarzschild mass `M`.

    2. **Experimental fact:** EHT 2019 measures `M87* = 6.5 ± 0.7 × 10⁹ M_sun`.
       The 1σ lower edge `M_lo = 5.8` is strictly positive (`m87_mass_positive`).

    3. **Monotonicity:** the saturation entropy `S_BH(M) = 4πM²` is monotone
       non-decreasing on `M ≥ 0`. Therefore `S_BH(M_lo) ≤ S_BH(M_central)`.

    4. **Composition:** the EHT 1σ lower edge of M87* entropy is at most the
       central-value entropy. The chain runs *measurement → saturation
       theorem → monotonicity → bracketing*.

    ### Why the long chain matters

    The TestablePrediction scaffold (docs/VALIDATION-AS-PROOF.md, part 5)
    asks for a cross-reference theorem linking the measurement back to a
    named core-library theorem. `m87_entropy_saturates` covers the
    *central-value* statement; this theorem extends it to a *measurement-
    bracket* statement: the experimental uncertainty cone of M87* mass
    propagates monotonically through the saturation equality.

    Compare:
    - `m87_entropy_saturates` — central-value identity (no measurement uncertainty).
    - `m87_entropy_long_chain_via_saturation` (this theorem) — quantified
      lower-bracket inequality using the EHT 1σ band. -/
theorem m87_entropy_long_chain_via_saturation :
    bekensteinHawkingEntropy ((m87_mass.value : ℝ) - m87_mass.uncertainty)
    ≤ bekensteinHawkingEntropy (m87_mass.value : ℝ) := by
  -- Chain step 1: unfold to ring form 4π·M²
  unfold bekensteinHawkingEntropy
  -- Chain step 2: 4π ≥ 0 (Real.pi_pos)
  have hpi : (0 : ℝ) ≤ 4 * Real.pi := by linarith [Real.pi_pos]
  -- Chain step 3: M_lo ≥ 0 (from EHT measurement: m87_mass_positive)
  have hM_lo_nn : (0 : ℝ) ≤ (m87_mass.value : ℝ) - m87_mass.uncertainty :=
    le_of_lt m87_mass_positive
  -- Chain step 4: M_lo ≤ M_central (from non-negative uncertainty)
  have hM_le : (m87_mass.value : ℝ) - m87_mass.uncertainty ≤ (m87_mass.value : ℝ) := by
    have hu := m87_mass.uncertainty_nonneg
    have : (0 : ℝ) ≤ (m87_mass.uncertainty : ℝ) := by exact_mod_cast hu
    linarith
  -- Chain step 5: M_lo² ≤ M_central² (monotone squaring on M ≥ 0)
  have hsq : ((m87_mass.value : ℝ) - m87_mass.uncertainty) ^ 2
           ≤ (m87_mass.value : ℝ) ^ 2 :=
    pow_le_pow_left₀ hM_lo_nn hM_le 2
  -- Chain step 6: 4π·M_lo² ≤ 4π·M_central² (multiplication by 4π preserves ≤)
  exact mul_le_mul_of_nonneg_left hsq hpi

#check m87_entropy_long_chain_via_saturation

/-- For any Schwarzschild black hole of mass `M`, both its Bekenstein-Hawking
entropy and the Bekenstein bound evaluated at `(schwarzschildRadius M, M)`
equal one-quarter of its horizon area `schwarzschildHorizonArea M / 4`. -/
theorem bekenstein_area_quarter_matches_derived (M : ℝ) :
    bekensteinHawkingEntropy M = schwarzschildHorizonArea M / 4 ∧
    bekensteinBound (schwarzschildRadius M) M = bekensteinHawkingEntropy M :=
  ⟨bekensteinHawking_eq_area_div_four M, (bh_entropy_saturates_bekenstein M).symm⟩

/-- Both EHT black-hole mass anchors (`sgrA_mass` and `m87_mass`) saturate the
Bekenstein bound at their respective Schwarzschild radii and pass their
`TestablePrediction` consistency checks. -/
theorem sgrA_m87_saturation_matches_derived :
    bekensteinHawkingEntropy (sgrA_mass.value : ℝ) =
      bekensteinBound (schwarzschildRadius (sgrA_mass.value : ℝ)) (sgrA_mass.value : ℝ) ∧
    bekensteinHawkingEntropy (m87_mass.value : ℝ) =
      bekensteinBound (schwarzschildRadius (m87_mass.value : ℝ)) (m87_mass.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) :=
  ⟨sgrA_entropy_saturates,
   m87_entropy_saturates,
   sgrABekensteinTest_consistent,
   m87BekensteinTest_consistent⟩

/-- Every mass `M` in the EHT 2022 Sgr A* 1σ interval `sgrA_mass.interval`
(`[4.02, 4.28]` in `10^6 M_sun`) saturates the Bekenstein bound at its
Schwarzschild radius and has its Bekenstein-Hawking entropy bracketed by the
interval endpoints `[bekensteinHawkingEntropy 4.02, bekensteinHawkingEntropy 4.28]`,
alongside `SgrABekensteinTest` consistency. -/
theorem bek_w6_sgrA_interval_saturation_matches_derived :
    (∀ M ∈ sgrA_mass.interval,
      bekensteinHawkingEntropy M = bekensteinBound (schwarzschildRadius M) M ∧
      bekensteinHawkingEntropy (402 / 100 : ℝ) ≤ bekensteinHawkingEntropy M ∧
      bekensteinHawkingEntropy M ≤ bekensteinHawkingEntropy (428 / 100 : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) := by
  refine ⟨?_, sgrABekensteinTest_consistent⟩
  intro M hM
  rw [Measurement.interval, Set.mem_Icc] at hM
  simp only [sgrA_mass] at hM
  have hpi : (0 : ℝ) ≤ 4 * Real.pi := by linarith [Real.pi_pos]
  have hlo : (402 / 100 : ℝ) ≤ M := by linarith [hM.1]
  have hhi : M ≤ (428 / 100 : ℝ) := by linarith [hM.2]
  have hM_nn : (0 : ℝ) ≤ M := by linarith [hlo]
  refine ⟨bh_entropy_saturates_bekenstein M, ?_, ?_⟩
  · unfold bekensteinHawkingEntropy
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hlo 2) hpi
  · unfold bekensteinHawkingEntropy
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hM_nn hhi 2) hpi

/-- Every mass `M` in the EHT 2019 M87* 1σ interval `m87_mass.interval`
(`[5.8, 7.2]` in `10^9 M_sun`) saturates the Bekenstein bound and has its
horizon area and Bekenstein-Hawking entropy bracketed by `[5.8, 7.2]`,
with strict separation above the Sgr A* dimensionless upper endpoint,
alongside `M87BekensteinTest` consistency. -/
theorem bek_w6_m87_interval_saturation_matches_derived :
    (∀ M ∈ m87_mass.interval,
      bekensteinHawkingEntropy M = schwarzschildHorizonArea M / 4 ∧
      bekensteinHawkingEntropy (58 / 10 : ℝ) ≤ bekensteinHawkingEntropy M ∧
      bekensteinHawkingEntropy M ≤ bekensteinHawkingEntropy (72 / 10 : ℝ)) ∧
    bekensteinHawkingEntropy (428 / 100 : ℝ) < bekensteinHawkingEntropy (58 / 10 : ℝ) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, m87BekensteinTest_consistent⟩
  · intro M hM
    rw [Measurement.interval, Set.mem_Icc] at hM
    simp only [m87_mass] at hM
    have hpi : (0 : ℝ) ≤ 4 * Real.pi := by linarith [Real.pi_pos]
    have hlo : (58 / 10 : ℝ) ≤ M := by linarith [hM.1]
    have hhi : M ≤ (72 / 10 : ℝ) := by linarith [hM.2]
    have hM_nn : (0 : ℝ) ≤ M := by linarith [hlo]
    refine ⟨bekensteinHawking_eq_area_div_four M, ?_, ?_⟩
    · unfold bekensteinHawkingEntropy
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hlo 2) hpi
    · unfold bekensteinHawkingEntropy
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hM_nn hhi 2) hpi
  · unfold bekensteinHawkingEntropy
    have hpi : (0 : ℝ) < 4 * Real.pi := by linarith [Real.pi_pos]
    have hsq : ((428 / 100 : ℝ) ^ 2) < (58 / 10 : ℝ) ^ 2 := by norm_num
    exact mul_lt_mul_of_pos_left hsq hpi

#check bekenstein_area_quarter_matches_derived
#check sgrA_m87_saturation_matches_derived
#check bek_w6_sgrA_interval_saturation_matches_derived
#check bek_w6_m87_interval_saturation_matches_derived

assert_pure_kernel bekenstein_area_quarter_matches_derived
assert_pure_kernel sgrA_m87_saturation_matches_derived
assert_pure_kernel bek_w6_sgrA_interval_saturation_matches_derived
assert_pure_kernel bek_w6_m87_interval_saturation_matches_derived

/-- Hawking temperature `T_H(M) = 1 / (8πM)` of a Schwarzschild black hole of
    mass `M` in Planck units (`G = c = ħ = k_B = 1`). -/
noncomputable def bek_s988_hawkingTemperature (M : ℝ) : ℝ :=
  1 / (8 * Real.pi * M)

/-- **Derived quadratic mass-scaling law and EHT M87*-to-Sgr A* ratio lock.**
    Proves that `bekensteinHawkingEntropy (c * M) = c² * bekensteinHawkingEntropy M`
    and `schwarzschildHorizonArea (c * M) = c² * schwarzschildHorizonArea M` for all
    `c, M : ℝ`, and connects the dimensionless EHT central-value ratio
    `m87_mass.value / sgrA_mass.value = 130 / 83` to the exact entropy ratio
    `bekensteinHawkingEntropy m87_mass.value = (130 / 83)² * bekensteinHawkingEntropy sgrA_mass.value`
    with `(130 / 83)² ∈ [2.45, 2.46]`, alongside `sgrA_bekenstein_pos`,
    `m87_bekenstein_pos`, and both `TestablePrediction` consistency proofs. -/
theorem bek_s988_quadratic_mass_scaling_and_eht_ratio_matches_derived :
    (∀ c M : ℝ,
      bekensteinHawkingEntropy (c * M) = c ^ 2 * bekensteinHawkingEntropy M ∧
      schwarzschildHorizonArea (c * M) = c ^ 2 * schwarzschildHorizonArea M) ∧
    (m87_mass.value : ℝ) / (sgrA_mass.value : ℝ) = 130 / 83 ∧
    bekensteinHawkingEntropy (m87_mass.value : ℝ) =
      (130 / 83 : ℝ) ^ 2 * bekensteinHawkingEntropy (sgrA_mass.value : ℝ) ∧
    (130 / 83 : ℝ) ^ 2 ∈ Set.Icc (245 / 100 : ℝ) (246 / 100) ∧
    0 < bekensteinBound (schwarzschildRadius (sgrA_mass.value : ℝ)) (sgrA_mass.value : ℝ) ∧
    0 < bekensteinBound (schwarzschildRadius (m87_mass.value : ℝ)) (m87_mass.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrA_bekenstein_pos, m87_bekenstein_pos,
    sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro c M
    constructor
    · unfold bekensteinHawkingEntropy; ring
    · unfold schwarzschildHorizonArea schwarzschildRadius; ring
  · simp [m87_mass, sgrA_mass]; norm_num
  · unfold bekensteinHawkingEntropy
    simp only [m87_mass, sgrA_mass]
    push_cast
    ring
  · rw [Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived Schwarzschild Smarr thermodynamic identity `2 T_H(M) S_BH(M) = M` lock.**
    Proves that for every non-zero mass `M ≠ 0`, twice the product of the Hawking
    temperature `bek_s988_hawkingTemperature M = 1 / (8πM)` and the
    Bekenstein-Hawking entropy `bekensteinHawkingEntropy M = 4πM²` (or the
    saturated Bekenstein bound) recovers the mass-energy `M` identically,
    instantiates this Smarr relation at both EHT benchmark masses `sgrA_mass.value`
    and `m87_mass.value`, and bundles `m87_entropy_long_chain_via_saturation`
    and both `TestablePrediction` consistency certificates. -/
theorem bek_s988_hawking_temperature_smarr_identity_matches_derived :
    (∀ M : ℝ, M ≠ 0 →
      2 * bek_s988_hawkingTemperature M * bekensteinHawkingEntropy M = M ∧
      2 * bek_s988_hawkingTemperature M * bekensteinBound (schwarzschildRadius M) M = M) ∧
    2 * bek_s988_hawkingTemperature (sgrA_mass.value : ℝ) *
      bekensteinHawkingEntropy (sgrA_mass.value : ℝ) = (sgrA_mass.value : ℝ) ∧
    2 * bek_s988_hawkingTemperature (m87_mass.value : ℝ) *
      bekensteinHawkingEntropy (m87_mass.value : ℝ) = (m87_mass.value : ℝ) ∧
    bekensteinHawkingEntropy ((m87_mass.value : ℝ) - m87_mass.uncertainty) ≤
      bekensteinHawkingEntropy (m87_mass.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  have hsmarr : ∀ M : ℝ, M ≠ 0 →
      2 * bek_s988_hawkingTemperature M * bekensteinHawkingEntropy M = M := by
    intro M hM
    unfold bek_s988_hawkingTemperature bekensteinHawkingEntropy
    have hden : 8 * Real.pi * M ≠ 0 :=
      mul_ne_zero (mul_ne_zero (by norm_num) Real.pi_ne_zero) hM
    calc 2 * (1 / (8 * Real.pi * M)) * (4 * Real.pi * M ^ 2)
      _ = (8 * Real.pi * M) / (8 * Real.pi * M) * M := by ring
      _ = 1 * M := by rw [div_self hden]
      _ = M := one_mul M
  refine ⟨?_, ?_, ?_, m87_entropy_long_chain_via_saturation,
    sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M hM
    refine ⟨hsmarr M hM, ?_⟩
    rw [← bh_entropy_saturates_bekenstein M]
    exact hsmarr M hM
  · exact hsmarr (sgrA_mass.value : ℝ) (by simp [sgrA_mass])
  · exact hsmarr (m87_mass.value : ℝ) (by simp [m87_mass])

#check bek_s988_hawkingTemperature
#check bek_s988_quadratic_mass_scaling_and_eht_ratio_matches_derived
#check bek_s988_hawking_temperature_smarr_identity_matches_derived
assert_pure_kernel bek_s988_quadratic_mass_scaling_and_eht_ratio_matches_derived
assert_pure_kernel bek_s988_hawking_temperature_smarr_identity_matches_derived

/-! ## Wave 14 (s992): Schwarzschild surface gravity, compaction & sub-Schwarzschild entropy deficit -/

/-- Dimensionless Schwarzschild surface gravity `κ(M) = 1 / (4M)` in Planck units
    (`G = c = ħ = k_B = 1`), related to Hawking temperature by `T_H = κ / (2π)`. -/
noncomputable def bek_s992_surfaceGravity (M : ℝ) : ℝ :=
  1 / (4 * M)

/-- **Derived Schwarzschild surface gravity `κ = 2π T_H`, area Smarr law, and EHT ratio lock.**
    Proves that for every mass `M`, `2π · T_H(M) = κ(M) = 1/(4M)`, that for every
    `M ≠ 0` the gravitational compaction ratio `M / R_s(M) = 1 / 2` and the surface-gravity
    area product `κ(M) A(M) / (8π) = M / 2` hold identically, and that the Sgr A* to M87*
    dimensionless surface-gravity ratio `κ(sgrA_mass.value) / κ(m87_mass.value) = 130 / 83`
    lies in `[1.56, 1.57]`, alongside `SgrABekensteinTest` and `M87BekensteinTest`
    consistency. -/
theorem bek_s992_schwarzschild_surface_gravity_and_compaction_matches_derived :
    (∀ M : ℝ, 2 * Real.pi * bek_s988_hawkingTemperature M = bek_s992_surfaceGravity M) ∧
    (∀ M : ℝ, M ≠ 0 →
      M / schwarzschildRadius M = 1 / 2 ∧
      bek_s992_surfaceGravity M * schwarzschildHorizonArea M / (8 * Real.pi) = M / 2) ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) /
      bek_s992_surfaceGravity (m87_mass.value : ℝ) =
        (m87_mass.value : ℝ) / (sgrA_mass.value : ℝ) ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) /
      bek_s992_surfaceGravity (m87_mass.value : ℝ) ∈ Set.Icc (156 / 100 : ℝ) (157 / 100) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M
    unfold bek_s988_hawkingTemperature bek_s992_surfaceGravity
    have h2pi : 2 * Real.pi ≠ 0 := mul_ne_zero (by norm_num) Real.pi_ne_zero
    calc 2 * Real.pi * (1 / (8 * Real.pi * M))
      _ = ((2 * Real.pi) * 1) / ((2 * Real.pi) * (4 * M)) := by ring
      _ = 1 / (4 * M) := mul_div_mul_left 1 (4 * M) h2pi
  · intro M hM
    refine ⟨?_, ?_⟩
    · unfold schwarzschildRadius
      calc M / (2 * M)
        _ = (M * 1) / (M * 2) := by ring
        _ = 1 / 2 := mul_div_mul_left 1 2 hM
    · unfold bek_s992_surfaceGravity schwarzschildHorizonArea schwarzschildRadius
      have hfac : 32 * Real.pi * M ≠ 0 :=
        mul_ne_zero (mul_ne_zero (by norm_num) Real.pi_ne_zero) hM
      calc 1 / (4 * M) * (4 * Real.pi * (2 * M) ^ 2) / (8 * Real.pi)
        _ = ((32 * Real.pi * M) * M) / ((32 * Real.pi * M) * 2) := by ring
        _ = M / 2 := mul_div_mul_left M 2 hfac
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Bekenstein-Hawking entropy difference factorization and sub-Schwarzschild deficit lock.**
    Proves the algebraic entropy difference identity
    `S_BH(M₁) − S_BH(M₂) = 4π (M₁ − M₂)(M₁ + M₂)` and the sub-Schwarzschild
    compaction deficit identity `S_BH(M) − S_Bek(η R_s(M), M) = (1 − η) S_BH(M)`,
    and shows that the relative entropy excess `(S_BH(m87_mass.value) − S_BH(sgrA_mass.value)) / S_BH(sgrA_mass.value)`
    equals `(m87_mass.value² − sgrA_mass.value²) / sgrA_mass.value² = 10011 / 6889`
    and lies in `[1.45, 1.46]`, alongside `SgrABekensteinTest` and `M87BekensteinTest`
    consistency. -/
theorem bek_s992_hawking_entropy_difference_and_sub_schwarzschild_deficit_matches_derived :
    (∀ M₁ M₂ : ℝ,
      bekensteinHawkingEntropy M₁ - bekensteinHawkingEntropy M₂ =
        4 * Real.pi * (M₁ - M₂) * (M₁ + M₂)) ∧
    (∀ M η : ℝ,
      bekensteinHawkingEntropy M - bekensteinBound (η * schwarzschildRadius M) M =
        (1 - η) * bekensteinHawkingEntropy M) ∧
    (bekensteinHawkingEntropy (m87_mass.value : ℝ) -
      bekensteinHawkingEntropy (sgrA_mass.value : ℝ)) /
      bekensteinHawkingEntropy (sgrA_mass.value : ℝ) =
        ((m87_mass.value : ℝ) ^ 2 - (sgrA_mass.value : ℝ) ^ 2) /
          (sgrA_mass.value : ℝ) ^ 2 ∧
    ((m87_mass.value : ℝ) ^ 2 - (sgrA_mass.value : ℝ) ^ 2) /
      (sgrA_mass.value : ℝ) ^ 2 ∈ Set.Icc (145 / 100 : ℝ) (146 / 100) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold bekensteinHawkingEntropy
    ring
  · intro M η
    unfold bekensteinHawkingEntropy bekensteinBound schwarzschildRadius
    ring
  · unfold bekensteinHawkingEntropy
    have h4pi : 4 * Real.pi ≠ 0 := mul_ne_zero (by norm_num) Real.pi_ne_zero
    calc (4 * Real.pi * (m87_mass.value : ℝ) ^ 2 - 4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2) /
          (4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2)
      _ = ((4 * Real.pi) * ((m87_mass.value : ℝ) ^ 2 - (sgrA_mass.value : ℝ) ^ 2)) /
          ((4 * Real.pi) * (sgrA_mass.value : ℝ) ^ 2) := by ring
      _ = ((m87_mass.value : ℝ) ^ 2 - (sgrA_mass.value : ℝ) ^ 2) /
          (sgrA_mass.value : ℝ) ^ 2 := mul_div_mul_left _ _ h4pi
  · simp only [m87_mass, sgrA_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

#check bek_s992_surfaceGravity
#check bek_s992_schwarzschild_surface_gravity_and_compaction_matches_derived
#check bek_s992_hawking_entropy_difference_and_sub_schwarzschild_deficit_matches_derived
assert_pure_kernel bek_s992_schwarzschild_surface_gravity_and_compaction_matches_derived
assert_pure_kernel bek_s992_hawking_entropy_difference_and_sub_schwarzschild_deficit_matches_derived

/-! ## Wave 19 (s997): Hawking area-theorem merger excess & Smarr surface-gravity–area lock -/

/-- **Derived Hawking area-theorem merger entropy excess and EHT dual-mass coalescence ratio lock.**
    Proves that for any two Schwarzschild masses `M₁, M₂ : ℝ`, the post-merger entropy
    `S_BH(M₁ + M₂)` exceeds `S_BH(M₁) + S_BH(M₂)` by `8π M₁ M₂` (and the horizon area
    exceeds the sum of areas by `32π M₁ M₂`), evaluates the dimensionless merger entropy
    excess ratio `(S_BH(M_sgr + M_m87) − (S_BH(M_sgr) + S_BH(M_m87))) / (S_BH(M_sgr) + S_BH(M_m87))`
    at the EHT central masses to `21580 / 23789 ∈ [0.907, 0.908]`, and bundles
    `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s997_irreducible_mass_quadrature_and_merger_excess_matches_derived :
    (∀ M₁ M₂ : ℝ,
      bekensteinHawkingEntropy (M₁ + M₂) -
        (bekensteinHawkingEntropy M₁ + bekensteinHawkingEntropy M₂) =
        8 * Real.pi * M₁ * M₂) ∧
    (∀ M₁ M₂ : ℝ,
      schwarzschildHorizonArea (M₁ + M₂) -
        (schwarzschildHorizonArea M₁ + schwarzschildHorizonArea M₂) =
        32 * Real.pi * M₁ * M₂) ∧
    (bekensteinHawkingEntropy ((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) -
      (bekensteinHawkingEntropy (sgrA_mass.value : ℝ) +
        bekensteinHawkingEntropy (m87_mass.value : ℝ))) /
      (bekensteinHawkingEntropy (sgrA_mass.value : ℝ) +
        bekensteinHawkingEntropy (m87_mass.value : ℝ)) = 21580 / 23789 ∧
    (2 * (sgrA_mass.value : ℝ) * (m87_mass.value : ℝ)) /
      ((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2) ∈
      Set.Icc (907 / 1000 : ℝ) (908 / 1000) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold bekensteinHawkingEntropy
    ring
  · intro M₁ M₂
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold bekensteinHawkingEntropy
    have h4pi : 4 * Real.pi ≠ 0 := mul_ne_zero (by norm_num) Real.pi_ne_zero
    have h :
        (4 * Real.pi * ((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) ^ 2 -
          (4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2 +
            4 * Real.pi * (m87_mass.value : ℝ) ^ 2)) /
        (4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2 +
          4 * Real.pi * (m87_mass.value : ℝ) ^ 2) =
        (2 * (sgrA_mass.value : ℝ) * (m87_mass.value : ℝ)) /
          ((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2) := by
      calc (4 * Real.pi * ((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) ^ 2 -
            (4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2 +
              4 * Real.pi * (m87_mass.value : ℝ) ^ 2)) /
          (4 * Real.pi * (sgrA_mass.value : ℝ) ^ 2 +
            4 * Real.pi * (m87_mass.value : ℝ) ^ 2)
        _ = ((4 * Real.pi) * (2 * (sgrA_mass.value : ℝ) * (m87_mass.value : ℝ))) /
            ((4 * Real.pi) * ((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2)) := by ring
        _ = (2 * (sgrA_mass.value : ℝ) * (m87_mass.value : ℝ)) /
            ((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2) :=
          mul_div_mul_left _ _ h4pi
    rw [h]
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Hawking–Unruh–Smarr surface-gravity–temperature law and EHT 1σ horizon-radius enclosure.**
    Proves the exact Hawking–Unruh relation `2π T_H(M) = κ(M)` for every `M : ℝ`,
    the Smarr horizon-area product `κ(M) · A(M) = 4π M` for every `M ≠ 0`, and proves
    that across the full 1σ intervals `m ∈ sgrA_mass.interval` and `m ∈ m87_mass.interval`
    the Schwarzschild radius `R_s(m) = 2 m` lies inside `[8.04, 8.56]` and `[11.6, 14.4]`
    respectively, alongside `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s997_smarr_temperature_surface_gravity_and_interval_ratio_matches_derived :
    (∀ M : ℝ, 2 * Real.pi * bek_s988_hawkingTemperature M = bek_s992_surfaceGravity M) ∧
    (∀ M : ℝ, M ≠ 0 → bek_s992_surfaceGravity M * schwarzschildHorizonArea M = 4 * Real.pi * M) ∧
    (∀ m ∈ sgrA_mass.interval,
      schwarzschildRadius m ∈ Set.Icc (804 / 100 : ℝ) (856 / 100)) ∧
    (∀ m ∈ m87_mass.interval,
      schwarzschildRadius m ∈ Set.Icc (116 / 10 : ℝ) (144 / 10)) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M
    have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
    unfold bek_s988_hawkingTemperature bek_s992_surfaceGravity
    calc 2 * Real.pi * (1 / (8 * Real.pi * M))
      _ = Real.pi * 1 / (Real.pi * (4 * M)) := by ring
      _ = 1 / (4 * M) := mul_div_mul_left 1 (4 * M) hpi
  · intro M hM
    unfold bek_s992_surfaceGravity schwarzschildHorizonArea schwarzschildRadius
    calc 1 / (4 * M) * (4 * Real.pi * (2 * M) ^ 2)
      _ = M * (4 * Real.pi * M) / M := by ring
      _ = 4 * Real.pi * M := mul_div_cancel_left₀ (4 * Real.pi * M) hM
  · intro m hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [sgrA_mass] at hm
    unfold schwarzschildRadius
    rw [Set.mem_Icc]
    push_cast at hm
    constructor <;> linarith [hm.1, hm.2]
  · intro m hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [m87_mass] at hm
    unfold schwarzschildRadius
    rw [Set.mem_Icc]
    push_cast at hm
    constructor <;> linarith [hm.1, hm.2]

#check bek_s997_irreducible_mass_quadrature_and_merger_excess_matches_derived
#check bek_s997_smarr_temperature_surface_gravity_and_interval_ratio_matches_derived
assert_pure_kernel bek_s997_irreducible_mass_quadrature_and_merger_excess_matches_derived
assert_pure_kernel bek_s997_smarr_temperature_surface_gravity_and_interval_ratio_matches_derived

/-! ## Wave 23 (s1001): Two-mass entropy/area difference factorization & surface-gravity contrast lock -/

/-- **Derived two-mass Bekenstein–Hawking entropy difference factorization and EHT radius contrast.**
    Proves that for any two Schwarzschild masses `M₁, M₂ : ℝ`, the entropy difference
    `S_BH(M₂) − S_BH(M₁)` factors as `2π (R_s(M₂) − R_s(M₁)) (M₂ + M₁)` and the horizon
    area difference factors as `4π (R_s(M₂) − R_s(M₁)) (R_s(M₂) + R_s(M₁))`, evaluates the
    dimensionless EHT Schwarzschild-radius contrast
    `(R_s(M_m87) − R_s(M_sgr)) / (R_s(M_m87) + R_s(M_sgr))` to `47 / 213 ∈ [0.220, 0.221]`,
    and bundles `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s1001_entropy_difference_factorization_and_eht_contrast_matches_derived :
    (∀ M₁ M₂ : ℝ,
      bekensteinHawkingEntropy M₂ - bekensteinHawkingEntropy M₁ =
        2 * Real.pi * (schwarzschildRadius M₂ - schwarzschildRadius M₁) * (M₂ + M₁)) ∧
    (∀ M₁ M₂ : ℝ,
      schwarzschildHorizonArea M₂ - schwarzschildHorizonArea M₁ =
        4 * Real.pi * (schwarzschildRadius M₂ - schwarzschildRadius M₁) *
          (schwarzschildRadius M₂ + schwarzschildRadius M₁)) ∧
    (schwarzschildRadius (m87_mass.value : ℝ) - schwarzschildRadius (sgrA_mass.value : ℝ)) /
      (schwarzschildRadius (m87_mass.value : ℝ) + schwarzschildRadius (sgrA_mass.value : ℝ)) =
      47 / 213 ∧
    (schwarzschildRadius (m87_mass.value : ℝ) - schwarzschildRadius (sgrA_mass.value : ℝ)) /
      (schwarzschildRadius (m87_mass.value : ℝ) + schwarzschildRadius (sgrA_mass.value : ℝ)) ∈
      Set.Icc (220 / 1000 : ℝ) (221 / 1000) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold bekensteinHawkingEntropy schwarzschildRadius
    ring
  · intro M₁ M₂
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold schwarzschildRadius
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · unfold schwarzschildRadius
    simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived two-mass surface-gravity difference identity and EHT combined-horizon 1σ enclosure.**
    Proves that for any nonzero masses `M₁, M₂ ≠ 0`,
    `κ(M₁) − κ(M₂) = (M₂ − M₁) / (4 M₁ M₂)`, evaluates `κ(M_sgr) − κ(M_m87)` at the EHT
    central masses to `47 / 2158 ∈ [0.0217, 0.0218]`, and proves that across all
    `m₁ ∈ sgrA_mass.interval` and `m₂ ∈ m87_mass.interval` the post-coalescence
    Schwarzschild radius `R_s(m₁ + m₂)` lies inside `[19.64, 22.96]`, alongside
    `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s1001_surface_gravity_difference_and_mass_sum_interval_matches_derived :
    (∀ M₁ M₂ : ℝ, M₁ ≠ 0 → M₂ ≠ 0 →
      bek_s992_surfaceGravity M₁ - bek_s992_surfaceGravity M₂ =
        (M₂ - M₁) / (4 * M₁ * M₂)) ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) -
      bek_s992_surfaceGravity (m87_mass.value : ℝ) = 47 / 2158 ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) -
      bek_s992_surfaceGravity (m87_mass.value : ℝ) ∈
      Set.Icc (217 / 10000 : ℝ) (218 / 10000) ∧
    (∀ m₁ ∈ sgrA_mass.interval, ∀ m₂ ∈ m87_mass.interval,
      schwarzschildRadius (m₁ + m₂) ∈ Set.Icc (1964 / 100 : ℝ) (2296 / 100)) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂ hM₁ hM₂
    unfold bek_s992_surfaceGravity
    have h4M₁ : 4 * M₁ ≠ 0 := mul_ne_zero (by norm_num) hM₁
    have h4M₂ : 4 * M₂ ≠ 0 := mul_ne_zero (by norm_num) hM₂
    rw [div_sub_div _ _ h4M₁ h4M₂]
    calc (1 * (4 * M₂) - (4 * M₁) * 1) / (4 * M₁ * (4 * M₂))
      _ = 4 * (M₂ - M₁) / (4 * (4 * M₁ * M₂)) := by ring
      _ = (M₂ - M₁) / (4 * M₁ * M₂) := mul_div_mul_left (M₂ - M₁) (4 * M₁ * M₂) (by norm_num)
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · intro m₁ hm₁ m₂ hm₂
    rw [Measurement.interval, Set.mem_Icc] at hm₁ hm₂
    simp only [sgrA_mass] at hm₁
    simp only [m87_mass] at hm₂
    unfold schwarzschildRadius
    rw [Set.mem_Icc]
    push_cast at hm₁ hm₂
    constructor <;> linarith [hm₁.1, hm₁.2, hm₂.1, hm₂.2]

#check bek_s1001_entropy_difference_factorization_and_eht_contrast_matches_derived
#check bek_s1001_surface_gravity_difference_and_mass_sum_interval_matches_derived
assert_pure_kernel bek_s1001_entropy_difference_factorization_and_eht_contrast_matches_derived
assert_pure_kernel bek_s1001_surface_gravity_difference_and_mass_sum_interval_matches_derived

/-! ## Wave 27 (s1005): Parallelogram entropy/area law & surface-gravity sum / radius-difference lock -/

/-- **Derived Bekenstein–Hawking parallelogram identity and EHT midpoint-to-mean entropy ratio lock.**
    Proves that for any two Schwarzschild masses `M₁, M₂ : ℝ`, the Bekenstein–Hawking entropy
    and Schwarzschild horizon area satisfy the exact quadratic parallelogram identities
    `S_BH(M₁ + M₂) + S_BH(M₁ − M₂) = 2 (S_BH(M₁) + S_BH(M₂))` and
    `A(M₁ + M₂) + A(M₁ − M₂) = 2 (A(M₁) + A(M₂))`, evaluates the midpoint Schwarzschild radius
    `R_s((M_sgr + M_m87) / 2) = 213 / 20`, and proves that the midpoint-to-mean squared-mass
    ratio `((M_sgr + M_m87) / 2)² / ((M_sgr² + M_m87²) / 2)` equals `45369 / 47578 ∈ [0.953, 0.954]`,
    alongside `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s1005_parallelogram_entropy_identity_and_eht_midpoint_matches_derived :
    (∀ M₁ M₂ : ℝ,
      bekensteinHawkingEntropy (M₁ + M₂) + bekensteinHawkingEntropy (M₁ - M₂) =
        2 * (bekensteinHawkingEntropy M₁ + bekensteinHawkingEntropy M₂)) ∧
    (∀ M₁ M₂ : ℝ,
      schwarzschildHorizonArea (M₁ + M₂) + schwarzschildHorizonArea (M₁ - M₂) =
        2 * (schwarzschildHorizonArea M₁ + schwarzschildHorizonArea M₂)) ∧
    schwarzschildRadius (((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) / 2) = 213 / 20 ∧
    (((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) / 2) ^ 2 /
      (((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2) / 2) = 45369 / 47578 ∧
    (((sgrA_mass.value : ℝ) + (m87_mass.value : ℝ)) / 2) ^ 2 /
      (((sgrA_mass.value : ℝ) ^ 2 + (m87_mass.value : ℝ) ^ 2) / 2) ∈
      Set.Icc (953 / 1000 : ℝ) (954 / 1000) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold bekensteinHawkingEntropy
    ring
  · intro M₁ M₂
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold schwarzschildRadius
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Schwarzschild radius–surface-gravity cross-product and EHT 1σ radius-difference enclosure.**
    Proves that `schwarzschildRadius M₁ * bek_s992_surfaceGravity M₂ = M₁ / (2 * M₂)` for all
    `M₁, M₂ : ℝ` (so `R_s(M) · κ(M) = 1 / 2` for `M ≠ 0`), evaluates the sum of EHT central
    surface gravities `κ(M_sgr) + κ(M_m87) = 213 / 2158 ∈ [0.0987, 0.0988]`, and proves that
    across all `m₁ ∈ sgrA_mass.interval` and `m₂ ∈ m87_mass.interval` the Schwarzschild radius
    difference `R_s(m₂) − R_s(m₁)` lies inside `[3.04, 6.36]`, alongside `SgrABekensteinTest`
    and `M87BekensteinTest` consistency. -/
theorem bek_s1005_surface_gravity_harmonic_mean_and_mass_difference_interval_matches_derived :
    (∀ M₁ M₂ : ℝ,
      schwarzschildRadius M₁ * bek_s992_surfaceGravity M₂ = M₁ / (2 * M₂)) ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) +
      bek_s992_surfaceGravity (m87_mass.value : ℝ) = 213 / 2158 ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) +
      bek_s992_surfaceGravity (m87_mass.value : ℝ) ∈
      Set.Icc (987 / 10000 : ℝ) (988 / 10000) ∧
    (∀ m₁ ∈ sgrA_mass.interval, ∀ m₂ ∈ m87_mass.interval,
      schwarzschildRadius m₂ - schwarzschildRadius m₁ ∈
        Set.Icc (304 / 100 : ℝ) (636 / 100)) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold schwarzschildRadius bek_s992_surfaceGravity
    ring
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · intro m₁ hm₁ m₂ hm₂
    rw [Measurement.interval, Set.mem_Icc] at hm₁ hm₂
    simp only [sgrA_mass] at hm₁
    simp only [m87_mass] at hm₂
    unfold schwarzschildRadius
    rw [Set.mem_Icc]
    push_cast at hm₁ hm₂
    constructor <;> linarith [hm₁.1, hm₁.2, hm₂.1, hm₂.2]

#check bek_s1005_parallelogram_entropy_identity_and_eht_midpoint_matches_derived
#check bek_s1005_surface_gravity_harmonic_mean_and_mass_difference_interval_matches_derived
assert_pure_kernel bek_s1005_parallelogram_entropy_identity_and_eht_midpoint_matches_derived
assert_pure_kernel bek_s1005_surface_gravity_harmonic_mean_and_mass_difference_interval_matches_derived

/-! ## Wave 31 (s1009): Entropy/area polarization identities & Hawking-temperature difference / weighted span -/

/-- **Derived Bekenstein–Hawking entropy/area polarization identities and EHT radius-product lock.**
    Proves that for any two Schwarzschild masses `M₁, M₂ : ℝ`, the polarization difference
    `S_BH(M₁ + M₂) − S_BH(M₁ − M₂)` equals `4 · S_Bek(R_s(M₁), M₂)` (`= 16π M₁ M₂`) and
    `A(M₁ + M₂) − A(M₁ − M₂)` equals `16π R_s(M₁) R_s(M₂)`, evaluates the EHT central
    Schwarzschild-radius product `R_s(M_sgr) · R_s(M_m87) = 1079 / 10` and squared contrast
    `((M_m87 − M_sgr) / (M_m87 + M_sgr))² = 2209 / 45369 ∈ [0.048, 0.049]`, and bundles
    `SgrABekensteinTest` and `M87BekensteinTest` consistency. -/
theorem bek_s1009_entropy_polar_matches_derived :
    (∀ M₁ M₂ : ℝ,
      bekensteinHawkingEntropy (M₁ + M₂) - bekensteinHawkingEntropy (M₁ - M₂) =
        4 * bekensteinBound (schwarzschildRadius M₁) M₂) ∧
    (∀ M₁ M₂ : ℝ,
      schwarzschildHorizonArea (M₁ + M₂) - schwarzschildHorizonArea (M₁ - M₂) =
        16 * Real.pi * schwarzschildRadius M₁ * schwarzschildRadius M₂) ∧
    schwarzschildRadius (sgrA_mass.value : ℝ) *
      schwarzschildRadius (m87_mass.value : ℝ) = 1079 / 10 ∧
    ((m87_mass.value : ℝ) - (sgrA_mass.value : ℝ)) ^ 2 /
      ((m87_mass.value : ℝ) + (sgrA_mass.value : ℝ)) ^ 2 = 2209 / 45369 ∧
    ((m87_mass.value : ℝ) - (sgrA_mass.value : ℝ)) ^ 2 /
      ((m87_mass.value : ℝ) + (sgrA_mass.value : ℝ)) ^ 2 ∈
      Set.Icc (48 / 1000 : ℝ) (49 / 1000) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    unfold bekensteinHawkingEntropy bekensteinBound schwarzschildRadius
    ring
  · intro M₁ M₂
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold schwarzschildRadius
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Hawking-temperature difference relation, surface-gravity ratio (`130/83`), and weighted 1σ span.**
    Proves that `2π (T_H(M₁) − T_H(M₂)) = κ(M₁) − κ(M₂)` for all `M₁, M₂ : ℝ` and that
    `bekensteinBound R` is additive in energy, evaluates the EHT central surface-gravity ratio
    `κ(M_sgr) / κ(M_m87) = 130 / 83 ∈ [1.56, 1.57]`, and proves that across all
    `m₁ ∈ sgrA_mass.interval` and `m₂ ∈ m87_mass.interval` the weighted horizon combination
    `2 R_s(m₁) + R_s(m₂)` lies in `[27.68, 31.52]`, alongside `SgrABekensteinTest` and
    `M87BekensteinTest` consistency. -/
theorem bek_s1009_temp_diff_and_span_matches_derived :
    (∀ M₁ M₂ : ℝ,
      2 * Real.pi * (bek_s988_hawkingTemperature M₁ - bek_s988_hawkingTemperature M₂) =
        bek_s992_surfaceGravity M₁ - bek_s992_surfaceGravity M₂) ∧
    (∀ R E₁ E₂ : ℝ,
      bekensteinBound R (E₁ + E₂) = bekensteinBound R E₁ + bekensteinBound R E₂) ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) /
      bek_s992_surfaceGravity (m87_mass.value : ℝ) = 130 / 83 ∧
    bek_s992_surfaceGravity (sgrA_mass.value : ℝ) /
      bek_s992_surfaceGravity (m87_mass.value : ℝ) ∈
      Set.Icc (156 / 100 : ℝ) (157 / 100) ∧
    (∀ m₁ ∈ sgrA_mass.interval, ∀ m₂ ∈ m87_mass.interval,
      2 * schwarzschildRadius m₁ + schwarzschildRadius m₂ ∈
        Set.Icc (2768 / 100 : ℝ) (3152 / 100)) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) := by
  have hsmarr := bek_s997_smarr_temperature_surface_gravity_and_interval_ratio_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, sgrABekensteinTest_consistent, m87BekensteinTest_consistent⟩
  · intro M₁ M₂
    calc 2 * Real.pi * (bek_s988_hawkingTemperature M₁ - bek_s988_hawkingTemperature M₂)
      _ = 2 * Real.pi * bek_s988_hawkingTemperature M₁ -
          2 * Real.pi * bek_s988_hawkingTemperature M₂ := by ring
      _ = bek_s992_surfaceGravity M₁ - bek_s992_surfaceGravity M₂ := by
          rw [hsmarr M₁, hsmarr M₂]
  · intro R E₁ E₂
    unfold bekensteinBound
    ring
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass]
    push_cast
    norm_num
  · unfold bek_s992_surfaceGravity
    simp only [sgrA_mass, m87_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · intro m₁ hm₁ m₂ hm₂
    rw [Measurement.interval, Set.mem_Icc] at hm₁ hm₂
    simp only [sgrA_mass] at hm₁
    simp only [m87_mass] at hm₂
    unfold schwarzschildRadius
    rw [Set.mem_Icc]
    push_cast at hm₁ hm₂
    constructor <;> linarith [hm₁.1, hm₁.2, hm₂.1, hm₂.2]

#check bek_s1009_entropy_polar_matches_derived
#check bek_s1009_temp_diff_and_span_matches_derived
assert_pure_kernel bek_s1009_entropy_polar_matches_derived
assert_pure_kernel bek_s1009_temp_diff_and_span_matches_derived

end PhysProof
