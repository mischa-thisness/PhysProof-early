/- @dashboard
id: awareness_thermo
label: AWARENESS · rich A2 — real Landauer accounting (CODATA k_B)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone, awareness_rich_witness
witness_level: intended
desc: A2 at the rich witness grade — not `0 < T` but a genuine Landauer inequality over real constants: declared energy-per-erasure clears k_B·T·ln 2 with CODATA-2018 exact k_B and Mathlib's 9-digit ln 2 brackets, plus a conservative Bekenstein capacity check. Includes the real-form corollary against Real.log 2 and a sub-Landauer countermodel proving the inequality has teeth.
relevance: Core A2 is bare positivity; the paper's stated A2 (Landauer + Bekenstein) "never had a Lean encoding" (PhysProof.lean s340 retirement note). This module gives it one, as a side-structure (ThermoAccounting) so PhysicalSystem and every existing consumer stay untouched. The declared instance clears the 295 K floor (≈2.82×10⁻²¹ J) by ~6 orders of magnitude; the countermodel shows a sub-Landauer claim is REJECTED, so the predicate is falsifiable, not decorative.
diffRationale: Two exact ℚ constants (CODATA k_B; ln 2 upper/lower brackets tied to Real.log_two_lt_d9/gt_d9), one side-structure, two predicates, real-form corollary, grounding bridge to Core A2, satisfied instance + refuted countermodel. Zero axioms, zero sorrys, no native_decide — fully pure-kernel guarded.
ref: CODATA 2018 (k_B exact 1.380649e-23 J/K); Landauer 1961; Bekenstein 1981; Bérut et al., Nature 483, 187 (2012) (experimental verification, see Validation/LandauerTest.lean); Mathlib Real.log_two_lt_d9/gt_d9
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Landauer's principle | https://en.wikipedia.org/wiki/Landauer%27s_principle | wiki
  - Bérut et al. 2012 | https://doi.org/10.1038/nature10872 | paper
-/

/- NARRATIVE
Core A2 (ThermodynamicGrounding) is the bare positivity 0 < T — the s340
retirement note concedes the paper's full condition (Landauer lower bound +
Bekenstein upper bound) "never had a Lean encoding." This module supplies one at
the rich witness grade, additively: a ThermoAccounting side-structure carries the
declared thermodynamic dossier of a substrate (ℚ temperature matching the ℝ field,
declared energy per irreversible bit erasure, erasure count, stored bits, and the
enclosing radius/mass for the Bekenstein check), so PhysicalSystem itself is
untouched and no existing consumer changes. LandauerAccounted demands the declared
budget clear the floor k_B·T·ln 2 computed from the CODATA-2018 exact
k_B = 1.380649×10⁻²³ J/K and a rational UPPER bracket of ln 2 — bracketing on the
safe side, so the real-form corollary (kB·T·Real.log 2 ≤ E, via Mathlib's
log_two_lt_d9) follows by monotonicity rather than trust. WithinBekenstein uses a
conservative rational LOWER bracket of the capacity coefficient 2πc/(ħ ln 2)
(2.5×10⁴³ < true ≈2.577×10⁴³ bit/(kg·m)), again erring against the claim. The
declared instance bfThermo (295 K silicon, 1 fJ per erasure — a stated design
commitment, ~6 OOM above the 2.82×10⁻²¹ J floor and consistent with any real CMOS
switching figure; Bérut 2012 in Validation/LandauerTest.lean is the experimental
verification that physical erasures pay ≈1 kT ln 2) satisfies both. Honesty notes:
(1) A2Rich is a genuine-inequality upgrade, NOT a stub-excluder — any honestly
described warm computer passes with margin; the stub/rich separation lives in
A1/A3/A4, and this is stated rather than implied. (2) The countermodel
subLandauerAccounting — a declared budget of 10⁻²² J, below the floor — is
PROVABLY rejected, so the predicate can fail and is not decorative. (3) The
declared numbers (1 fJ, 10¹² stored bits, 1 kg, 0.1 m) are order-of-magnitude
design commitments in the ε = 3% tradition, named as such in their docstrings.
Zero axioms, zero sorrys, no native_decide; every theorem is pure-kernel guarded.
-/

/- PLAIN
The old rule said only "the fridge is above absolute zero" — true of every fridge
that exists. The new rule reads the machine's actual energy ledger: every time it
erases a bit, it must pay at least the physics-mandated minimum fee (Boltzmann's
constant × temperature × ln 2 — about three billionths of a trillionth of a joule
at room temperature), and its total filing cabinet must fit inside the hard
storage ceiling physics assigns to its size and weight. Our machine pays about a
million times the minimum fee per erasure — comfortably legal — and we also show
the rule has **teeth**: a hypothetical machine claiming to erase bits for less
than the minimum fee is provably rejected by the ledger check.
confidence: 88
breaks: "fee" suggests someone collects it; the Landauer cost is dissipated heat, and the ledger checks a DECLARED budget against the floor — the declaration's truthfulness about the physical machine is an empirical matter outside the kernel.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="18" width="28" height="40" rx="2" stroke="var(--text2)"/>
  <line x1="15" y1="28" x2="33" y2="28" stroke="var(--text2)"/>
  <line x1="15" y1="36" x2="33" y2="36" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="15" y1="44" x2="28" y2="44" stroke="var(--text2)"/>
  <text x="24" y="70" font-size="7" fill="var(--text2)" stroke="none" text-anchor="middle">kT ln 2</text>
  <path d="M48 58 v-26" stroke="var(--green)" stroke-width="2"/>
  <path d="M45 35 l3 -3 l3 3" stroke="var(--green)" stroke-width="2"/>
  <line x1="42" y1="58" x2="72" y2="58" stroke="var(--red)" stroke-dasharray="3 2"/>
  <circle cx="62" cy="66" r="5" stroke="var(--red)"/>
  <line x1="58" y1="70" x2="66" y2="62" stroke="var(--red)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.RichWitness
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Thermo

**Rich A2 — Landauer accounting with real constants.** Core A2 is `0 < T`;
this module states and instantiates the paper's actual A2: every irreversible
symbol transition pays at least `k_B · T · ln 2`, and the stored information
fits the Bekenstein capacity of the enclosing region.

**Bracket discipline.** All constants are exact rationals bracketed AGAINST the
claim: the Landauer floor uses an ln 2 *upper* bracket (so clearing it implies
clearing the true floor — `LandauerAccounted.real_bound`), the Bekenstein
capacity uses a coefficient *lower* bracket (so fitting under it implies
fitting under the true capacity).

**What A2Rich does and does not separate.** The countermodel
`subLandauer_fails` shows the inequality rejects sub-Landauer claims. But any
honestly-described warm computer passes with orders of magnitude to spare —
A2Rich upgrades *content* (a real inequality instead of positivity), not
*selectivity*. The stub-vs-rich selectivity lives in A1/A3/A4.
-/

namespace PhysProof.Awareness

/-! ## Exact rational constants (CODATA 2018 + Mathlib ln 2 brackets) -/

/-- Boltzmann constant, CODATA 2018 / SI-2019 **exact** definitional value:
    `k_B = 1.380649 × 10⁻²³ J/K`. Exact by the 2019 SI redefinition — this is
    not a measurement bracket. -/
def kB_J_per_K : ℚ := 1380649 / 10 ^ 29

/-- Rational lower bracket of `ln 2`, matching Mathlib's
    `Real.log_two_gt_d9 : 0.6931471803 < Real.log 2`. -/
def ln2_lb : ℚ := 6931471803 / 10 ^ 10

/-- Rational upper bracket of `ln 2`, matching Mathlib's
    `Real.log_two_lt_d9 : Real.log 2 < 0.6931471808`. Used in the Landauer
    floor so that clearing the ℚ floor implies clearing the true ℝ floor. -/
def ln2_ub : ℚ := 6931471808 / 10 ^ 10

/-- The lower bracket really is below `ln 2`. -/
theorem ln2_lb_lt_log_two : ((ln2_lb : ℚ) : ℝ) < Real.log 2 := by
  have h := Real.log_two_gt_d9
  have he : ((ln2_lb : ℚ) : ℝ) = 0.6931471803 := by norm_num [ln2_lb]
  rw [he]; exact h

/-- `ln 2` really is below the upper bracket. -/
theorem log_two_lt_ln2_ub : Real.log 2 < ((ln2_ub : ℚ) : ℝ) := by
  have h := Real.log_two_lt_d9
  have he : ((ln2_ub : ℚ) : ℝ) = 0.6931471808 := by norm_num [ln2_ub]
  rw [he]; exact h

/-- Conservative rational **lower** bracket of the Bekenstein capacity
    coefficient `2πc/(ħ ln 2) ≈ 2.577 × 10⁴³ bit·kg⁻¹·m⁻¹`
    (with `c = 299792458 m/s` exact, `ħ = 1.054571817×10⁻³⁴ J·s`,
    capacity = coefficient · M · R). Truncated DOWN to `2.5 × 10⁴³` so that
    `WithinBekenstein` under-states the true capacity — fitting under the
    bracket implies fitting under the physical bound. Stored-literal idiom per
    `SolarComputeSubstrate.lean`; derivation in this docstring. -/
def bekensteinCoef_lb_bits_per_kg_m : ℚ := 25 * 10 ^ 42

/-! ## The thermodynamic dossier (side-structure — `PhysicalSystem` untouched) -/

/-- **Declared thermodynamic accounting for a physical substrate.** Carried
    *alongside* `PhysicalSystem` (not as new fields) so the whole existing
    consumer graph compiles unchanged. The `temp_matches` field pins the
    ℚ-valued ledger temperature to the substrate's ℝ-valued field, so the
    rich A2 genuinely speaks about the same system Core A2 does.

    The declared quantities are design commitments in the ε = 3% tradition
    (named openly; cf. the fuel policy in `RichWitness.lean`): the kernel
    checks the *inequalities between declarations and physical constants*;
    the declarations' fidelity to the physical machine is an empirical
    matter the kernel cannot reach (same boundary as A3's live pipeline). -/
structure ThermoAccounting (P : PhysicalSystem) where
  /-- Ledger temperature (K), ℚ-valued for computable comparisons. -/
  temperature_K : ℚ
  /-- Declared energy dissipated per irreversible bit erasure (J). -/
  energyPerErasure_J : ℚ
  /-- Declared irreversible bit erasures per evolution step (≥ 1 for any
      system that actually overwrites state). -/
  erasuresPerStep : ℕ
  /-- Declared information content of the symbolic state (bits). -/
  storedBits : ℚ
  /-- Radius of the smallest enclosing sphere (m), for the Bekenstein check. -/
  radius_m : ℚ
  /-- Total mass-energy's mass (kg), for the Bekenstein check. -/
  mass_kg : ℚ
  /-- The ledger temperature IS the substrate's temperature. -/
  temp_matches : (temperature_K : ℝ) = P.temperature

/-! ## The rich A2 predicates -/

/-- **Landauer accounting** (rich A2, lower-bound half): positive temperature,
    at least one genuine irreversible erasure per step, and the declared
    per-erasure budget clears the floor `k_B · T · ln 2` — computed with exact
    CODATA `k_B` and the ln 2 *upper* bracket, so this ℚ inequality implies
    the true ℝ inequality (`LandauerAccounted.real_bound`). -/
def LandauerAccounted {P : PhysicalSystem} (T : ThermoAccounting P) : Prop :=
  0 < T.temperature_K ∧ 0 < T.erasuresPerStep ∧
  kB_J_per_K * T.temperature_K * ln2_ub ≤ T.energyPerErasure_J

/-- **Bekenstein capacity check** (rich A2, upper-bound half): the declared
    stored information fits under the conservative lower bracket of the
    Bekenstein capacity `2πc/(ħ ln 2) · M · R` of the enclosing region. -/
def WithinBekenstein {P : PhysicalSystem} (T : ThermoAccounting P) : Prop :=
  0 < T.radius_m ∧ 0 < T.mass_kg ∧
  T.storedBits ≤ bekensteinCoef_lb_bits_per_kg_m * T.mass_kg * T.radius_m

/-- **A2 at the rich witness grade**: Landauer floor + Bekenstein ceiling. -/
def A2Rich {P : PhysicalSystem} (T : ThermoAccounting P) : Prop :=
  LandauerAccounted T ∧ WithinBekenstein T

/-- Rich A2 implies Core A2 (`ThermodynamicGrounding`) for the underlying
    substrate — the grade ladder points downward, through `temp_matches`. -/
theorem LandauerAccounted.toGrounding {P : PhysicalSystem}
    {T : ThermoAccounting P} (h : LandauerAccounted T) : 0 < P.temperature := by
  rw [← T.temp_matches]
  exact_mod_cast h.1

/-- **Real-form corollary.** The ℚ-bracket inequality implies the true
    Landauer bound against `Real.log 2` — the bracket direction pays off:
    no trust in the decimal is needed beyond Mathlib's `log_two_lt_d9`. -/
theorem LandauerAccounted.real_bound {P : PhysicalSystem}
    {T : ThermoAccounting P} (h : LandauerAccounted T) :
    (kB_J_per_K : ℝ) * (T.temperature_K : ℝ) * Real.log 2
      ≤ (T.energyPerErasure_J : ℝ) := by
  have hq : ((kB_J_per_K : ℚ) : ℝ) * ((T.temperature_K : ℚ) : ℝ)
      * ((ln2_ub : ℚ) : ℝ) ≤ ((T.energyPerErasure_J : ℚ) : ℝ) := by
    exact_mod_cast h.2.2
  have hkT : (0 : ℝ) ≤ ((kB_J_per_K : ℚ) : ℝ) * ((T.temperature_K : ℚ) : ℝ) := by
    have h1 : (0 : ℝ) < ((kB_J_per_K : ℚ) : ℝ) := by norm_num [kB_J_per_K]
    have h2 : (0 : ℝ) < ((T.temperature_K : ℚ) : ℝ) := by exact_mod_cast h.1
    exact (mul_pos h1 h2).le
  calc (kB_J_per_K : ℝ) * (T.temperature_K : ℝ) * Real.log 2
      ≤ (kB_J_per_K : ℝ) * (T.temperature_K : ℝ) * ((ln2_ub : ℚ) : ℝ) :=
        mul_le_mul_of_nonneg_left log_two_lt_ln2_ub.le hkT
    _ ≤ (T.energyPerErasure_J : ℝ) := hq

/-! ## The declared instance: the 295 K silicon substrate -/

/-- **The rich substrate's thermodynamic dossier.** 295 K (matching
    `bfSubstrate.temperature`); 1 fJ declared per-erasure budget (design
    commitment: a conservative order-of-magnitude bracket for contemporary
    CMOS switching energy, ~6 OOM above the 295 K Landauer floor of
    ≈2.82×10⁻²¹ J; Bérut 2012 — `Validation/LandauerTest.lean` — is the
    experimental verification that real erasures pay ≈1 kT ln 2); 10¹² stored
    bits (TB-scale upper bracket of the repo + build artifacts); a 1 kg,
    0.1 m enclosing device (laptop-scale brackets). -/
def bfThermo : ThermoAccounting bfSubstrate where
  temperature_K := 295
  energyPerErasure_J := 1 / 10 ^ 15
  erasuresPerStep := 1
  storedBits := 10 ^ 12
  radius_m := 1 / 10
  mass_kg := 1
  temp_matches := by norm_num [bfSubstrate]

/-- The declared dossier clears the Landauer floor:
    `1.380649e-23 · 295 · 0.6931471808 ≈ 2.823e-21 ≤ 1e-15`. -/
theorem bfThermo_landauer : LandauerAccounted bfThermo := by
  refine ⟨by norm_num [bfThermo], by norm_num [bfThermo], ?_⟩
  show kB_J_per_K * (295 : ℚ) * ln2_ub ≤ 1 / 10 ^ 15
  norm_num [kB_J_per_K, ln2_ub]

/-- The declared dossier fits the Bekenstein bracket:
    `10¹² ≤ 2.5×10⁴³ · 1 · 0.1 = 2.5×10⁴²`. -/
theorem bfThermo_bekenstein : WithinBekenstein bfThermo := by
  refine ⟨by norm_num [bfThermo], by norm_num [bfThermo], ?_⟩
  show (10 ^ 12 : ℚ) ≤ bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 10)
  norm_num [bekensteinCoef_lb_bits_per_kg_m]

/-- **The rich A2, satisfied.** Consumed by `Rich.lean`'s capstone. -/
theorem bfThermo_A2Rich : A2Rich bfThermo :=
  ⟨bfThermo_landauer, bfThermo_bekenstein⟩

/-! ## Falsifiability probe: the predicate has teeth -/

/-- A dossier declaring a **sub-Landauer** erasure budget: 10⁻²² J per
    erasure at 295 K — below the ≈2.82×10⁻²¹ J floor. Physically this is the
    claim Bérut 2012 refuted experimentally; here it is refuted by kernel
    arithmetic. -/
def subLandauerAccounting : ThermoAccounting bfSubstrate where
  temperature_K := 295
  energyPerErasure_J := 1 / 10 ^ 22
  erasuresPerStep := 1
  storedBits := 10 ^ 12
  radius_m := 1 / 10
  mass_kg := 1
  temp_matches := by norm_num [bfSubstrate]

/-- **The Landauer check rejects sub-Landauer claims** — `A2Rich` is a real
    constraint, not decoration: `2.823e-21 ≰ 1e-22`. -/
theorem subLandauer_fails : ¬ LandauerAccounted subLandauerAccounting := by
  rintro ⟨-, -, h⟩
  rw [show subLandauerAccounting.energyPerErasure_J = 1 / 10 ^ 22 from rfl,
    show subLandauerAccounting.temperature_K = 295 from rfl] at h
  norm_num [kB_J_per_K, ln2_ub] at h

-- Inline probes (CLAUDE.md Core Principle 6).
#check bfThermo_A2Rich
#check LandauerAccounted.real_bound bfThermo_landauer
example : (0 : ℝ) < bfSubstrate.temperature := bfThermo_landauer.toGrounding
example : kB_J_per_K * 295 * ln2_lb ≤ kB_J_per_K * 295 * ln2_ub := by
  norm_num [kB_J_per_K, ln2_lb, ln2_ub]

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (no native_decide anywhere in this module — full pure-kernel).
namespace PhysProof.Awareness
assert_no_sorry ln2_lb_lt_log_two
assert_no_sorry log_two_lt_ln2_ub
assert_no_sorry LandauerAccounted.toGrounding
assert_no_sorry LandauerAccounted.real_bound
assert_no_sorry bfThermo_landauer
assert_no_sorry bfThermo_bekenstein
assert_no_sorry bfThermo_A2Rich
assert_no_sorry subLandauer_fails
assert_pure_kernel ln2_lb_lt_log_two
assert_pure_kernel log_two_lt_ln2_ub
assert_pure_kernel LandauerAccounted.toGrounding
assert_pure_kernel LandauerAccounted.real_bound
assert_pure_kernel bfThermo_landauer
assert_pure_kernel bfThermo_bekenstein
assert_pure_kernel bfThermo_A2Rich
assert_pure_kernel subLandauer_fails
end PhysProof.Awareness
-- ============================================================
