/- @dashboard
id: positronium_order_alpha_four
label: Positronium 1³S₁–2³S₁ at O(mα⁴) — the Bohr residual shrinks 55-fold, from −83.5 GHz to −1.51 GHz
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: hydrogen_like_ladder_test, spectral_test, fundamental_constants_test
witness_level: intended
desc: HydrogenLikeLadderTest meets the Fee 1993 positronium 1³S₁–2³S₁ interval with the naive Bohr value (3/8)R∞c and finds it 83.5 GHz (−6.77×10⁻⁵) too high, refuted at the hydrogen tolerance 3×10⁻⁵. This module adds the closed-form next order. The O(mα⁴) energy of a positronium nS level is (mα⁴/n³)(11/(64n) − 1/2 + (7/12)δ_{s1}) — cited from Czarnecki, Melnikov & Yelkhovsky 1999 eqs. (91)–(93) and checked against that text in this run; the kernel proves this closed form equals CMY's spin-averaged-plus-hyperfine parameterisation for every n, and that six named Breit–Pauli and annihilation contributions (whose S-state expectation values were computed outside the kernel) add up to it. For the triplet the 1S→2S coefficient is −719/3072; with mα⁴c²/h = 2R∞cα² = 350.377 GHz the shift is −82.006 GHz and the O(mα⁴) prediction is 1 233 608 729.52 MHz. The Fee datum sits −1513.12 MHz (−1.2266×10⁻⁶) from it: 55 times closer than Bohr, and 0.59 mα⁵/h, the size of the first omitted order. The datum passes ν₄(1 ± 2×10⁻⁶) (the registry test, tolerance just below mα⁵/(hν₄) = 2.07×10⁻⁶) and therefore the hydrogen tolerance 3×10⁻⁵ that the naive formula fails; it is REFUTED at 1×10⁻⁶, so the O(mα⁵) terms are load-bearing. Dropping the one-photon virtual annihilation term — which hydrogen lacks — moves the prediction 76.6 GHz and is refuted at 3×10⁻⁵. Against the cited full CMY theory 1 233 607 222.18 MHz the datum differs by −5.78 MHz (1.8σ).
relevance: The in-tree positronium node said its O(α²) structure was "cited, not derived" and showed only that the Bohr miss is larger than hydrogen's. This module evaluates that structure in closed form, cross-checks its coefficients by two independent routes, and shows the residual drops from 6.8×10⁻⁵ to 1.2×10⁻⁶, with a kernel-checked refutation proving the next order is visible in the datum. It also isolates virtual annihilation, an e⁺e⁻-only effect, as load-bearing at the hydrogen tolerance.
diffRationale: Exact rational arithmetic in ℚ closed by norm_num, field_simp and ring; real-valued bands reached through the exact ℚ-to-ℝ bridge Measurement.withinBandQ_one_iff and band monotonicity. One TestablePrediction instance with a literal band locked inside the derived tolerance band, one refutation with modus-tollens wrapper, one control refutation (no annihilation), and one cited-theory comparison. Zero sorrys; every theorem is pure-kernel guarded.
ref: Czarnecki, Melnikov & Yelkhovsky, Phys. Rev. A 59, 4316 (1999), arXiv:hep-ph/9901394; Fee et al., Phys. Rev. Lett. 70, 1397 (1993)
url: https://doi.org/10.1103/PhysRevA.59.4316
links:
  - Czarnecki, Melnikov & Yelkhovsky 1999: Positronium S state spectrum, analytic results at O(mα⁶) (eqs. 91–93, 97) | https://arxiv.org/abs/hep-ph/9901394 | paper
  - Fee et al. 1993: Measurement of the positronium 1³S₁–2³S₁ interval by continuous-wave two-photon excitation | https://doi.org/10.1103/PhysRevLett.70.1397 | paper
  - Fulton & Martin 1954: Two-Body System in Quantum Electrodynamics. Energy Levels of Positronium (the α³Ry, i.e. O(mα⁵), n = 2 levels; not used for the O(mα⁴) formula) | https://doi.org/10.1103/PhysRev.95.811 | paper
-/

/- @experiment
- name: positronium_1s_2s_fee1993_order_alpha4
  display_name: "Positronium 1³S₁-2³S₁ interval (Fee 1993) vs the O(mα⁴) prediction"
  lean_def: positronium_1s_2s_fee1993
  value: 1233607216400000
  uncertainty: 3200000
  unit: "Hz"
  theory_bound: "[1233606262400000, 1233611196700000]"
  theory_bound_name: "positroniumOrderAlpha4Test_consistent — the O(mα⁴) prediction (3/8)R∞c − (719/3072)·2R∞cα² (positroniumPrediction_1s_2s_alpha4_matches_derived) at tolerance 2e-6, literal band locked inside ν₄(1 ± 2e-6) by positronium_alpha4_band_lock; the same prediction at 1e-6 is refuted by positronium_alpha4_not_consistent_at_1e6"
  pass: true
  reference: "Fee et al., Phys. Rev. Lett. 70, 1397 (1993)"
  doi: "10.1103/PhysRevLett.70.1397"
  year: 1993
  lab: "Bell Labs / University of Michigan"
  witness_level: intended
  note: "Same datum as the positronium_1s_2s_fee1993 row of HydrogenLikeLadderTest, which tests the naive Bohr value; this row tests the O(mα⁴) prediction. The O(mα⁴) level formula is cited (CMY 1999 eqs. 91-93), not derived from QED."
-/

/- NARRATIVE
Positronium is hydrogen with the proton replaced by a positron: the two particles have
equal mass, so the reduced mass is exactly half the electron mass and the Bohr formula
gives the 1S–2S interval as (3/8)R∞c with no new constant. HydrogenLikeLadderTest showed
that this misses the Fee 1993 measurement by 83.5 GHz, far outside the tolerance that the
Bohr formula earns in hydrogen. The reason is that at the next order, mα⁴, positronium has
three effects of comparable size where hydrogen has one dominant one: the relativistic
motion of BOTH particles, the magnetic interaction of two equal magnetic moments, and an
effect hydrogen does not have at all — the electron and positron can briefly annihilate
into a virtual photon and reappear. The closed form of the S-state levels at this order is
a standard result; this module takes it from Czarnecki, Melnikov and Yelkhovsky (1999),
checks it against an independent term-by-term evaluation of the Breit–Pauli operators in
exact Coulomb wavefunctions for n = 1 to 6 (outside the kernel), and lets the kernel do
the bookkeeping: the
two quoted forms of the formula agree for every n, the six terms add up to it, the 1S→2S
triplet coefficient is −719/3072, and with mα⁴c²/h = 2R∞cα² the shift is −82.0 GHz. The
gap to the datum drops to −1.51 GHz, about 0.6 of the next order's natural size mα⁵/h.
The kernel proves the datum lies inside a band of ±2 parts per million around the new
prediction, and NOT inside ±1 ppm — the next order is visible. Removing the annihilation
term alone makes the prediction fail even the hydrogen tolerance. The cited full theory
(through mα⁶, plus the leading mα⁷ ln²α term) sits 5.8 MHz from the datum, 1.8 standard
errors.
-/

/- PLAIN
A tuning fork made of two identical prongs is harder to tune than one with a heavy prong
and a light one, because both prongs wobble and they also tug on each other. The simple
pitch rule, borrowed from the lopsided fork, comes out 68 parts per million sharp. Adding
the three next-order effects — both prongs' extra wobble, their magnetic tug, and a brief
moment in which the two prongs merge into a flash of light and separate again — brings
the computed pitch to within about one part per million of the measured one. The file also
proves the remaining one part per million is real: a band half that wide misses the
measurement, so the effects at the following order are audible. Take away only the
merge-into-light effect and the computed pitch misses even the generous hydrogen band.
confidence: 70
breaks: The fork hides that the three effects are a cited formula, not derived here; the kernel checks only the arithmetic and the bookkeeping of the terms. "Merging into light" is a virtual process, not an observed annihilation, and the analogy's single pitch stands for an energy difference of two levels.
-/

/- REFERENCES
PAPER: Czarnecki, Melnikov & Yelkhovsky, "Positronium S state spectrum: analytic results at O(mα⁶)", Phys. Rev. A 59, 4316 (1999)
  url: https://arxiv.org/abs/hep-ph/9901394
  doi: 10.1103/PhysRevA.59.4316
  "Eqs. (91)-(93): E(J,n) = E_aver(n) + (1/4 − δ_J0) E_hfs(n), with the mα⁴ terms (mα⁴/16n³)(11/4n − 1) and (7/12)mα⁴/n³; eq. (97): E(2³S₁) − E(1³S₁) = 1 233 607 222.18(58) MHz"

PAPER: Fee, Chu, Mills, Chichester, Zuckerman, Shaw & Danzmann, "Measurement of the positronium 1³S₁-2³S₁ interval by continuous-wave two-photon excitation", Phys. Rev. Lett. 70, 1397 (1993)
  url: https://doi.org/10.1103/PhysRevLett.70.1397
  doi: 10.1103/PhysRevLett.70.1397
  "Positronium 1³S₁-2³S₁ interval 1 233 607 216.4(3.2) MHz (repo record positronium_1s_2s_fee1993)"

PAPER: Fulton & Martin, "Two-Body System in Quantum Electrodynamics. Energy Levels of Positronium", Phys. Rev. 95, 811 (1954)
  url: https://doi.org/10.1103/PhysRev.95.811
  doi: 10.1103/PhysRev.95.811
  "Per its abstract: the α³Ry (order mα⁵) contributions to the n = 2 levels. Listed because the work item named it; it is NOT the source of the O(mα⁴) formula used here, and its full text was not read."
-/

import PhysProof.Validation.ParticlePhysics.HydrogenLikeLadderTest
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.EmpiricalDischarge
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # Positronium `1³S₁–2³S₁` at `O(mα⁴)`

`HydrogenLikeLadderTest` predicts the positronium `1S–2S` interval from the Bohr ladder,
`positroniumPrediction_1s_2s = (3/8)·R∞c = 1 233 690 735.094 MHz`, and proves that the Fee 1993
datum `1 233 607 216.4 ± 3.2 MHz` misses it by `−6.77×10⁻⁵`: refuted at the hydrogen tolerance
`bohrTolerance = 3×10⁻⁵` (`positronium_naive_not_consistent_at_3e5`). Its docstrings call
positronium's `O(α²)` structure "cited, not derived". This module evaluates that structure.

## The formula (cited) and its two cross-checks

The `O(mα⁴)` energy of a positronium `nS` level, in units of `mα⁴` (`m` the electron mass), is

  `E⁽⁴⁾(n, S) = (1/n³)·(11/(64n) − 1/2 + (7/12)·δ_{S1})`.

**Source.** Czarnecki, Melnikov & Yelkhovsky (CMY), Phys. Rev. A 59, 4316 (1999),
arXiv:hep-ph/9901394v2, eqs. (91)–(93), read in this run: `E(J,n) = E_aver(n) + (1/4 − δ_{J0})
E_hfs(n)` with the `mα⁴` terms `E_aver = (mα⁴/16n³)(11/(4n) − 1)` and `E_hfs = (7/12) mα⁴/n³`.
The work item attributed the formula to Fulton & Martin, Phys. Rev. 95, 811 (1954); that
paper's abstract describes the `α³Ry` (order `mα⁵`) corrections to the `n = 2` levels, its full
text was not read here, and it is not used as the source.

1. **Kernel: the two forms agree for every `n` and both spins** (`positroniumSAlpha4_closed_form`).
2. **Kernel bookkeeping of an independent route** (`positroniumSAlpha4_breit_decomposition`):
   six named contributions — the kinetic term `−p⁴/(4m³)`, the Darwin term, the orbit–orbit
   (Breit retardation) term, the spin-independent part of the one-photon annihilation term, the
   Fermi contact spin–spin term and the spin part of the annihilation term — add up to `E_aver`
   and `E_hfs` for every `n`. Their values as rational functions of `n` are the S-state
   expectation values of the Breit–Pauli and annihilation operators written in each
   definition's docstring, with reduced mass `m/2`. Those rational functions were checked
   OUTSIDE the kernel against exact rational integrals of the Coulomb `nS` wavefunctions for
   `n = 1, …, 6` only (script `META/claude-positronium-1s2s-order-alpha4-2026-11-19/breit_crosscheck.py`);
   the operator forms themselves are standard physics, neither derived nor source-checked here.
   The kernel does not evaluate any integral; it checks that the two sources agree for all `n`.
   A by-product: the annihilation term vanishes in the singlet and is `1/(4n³)` in the triplet
   (`positronium_annihilation_triplet_only`), as a one-photon intermediate state requires.

## What the kernel proves about the datum

* `positroniumAlpha4_coefficient_1s_2s` — the `1³S₁ → 2³S₁` coefficient is `−719/3072`.
* `positroniumPrediction_1s_2s_alpha4_matches_derived` — with `mα⁴c²/h = 2R∞cα² = 350.377 GHz`
  the shift is `−82 005.573 MHz` and `ν₄ = 1 233 608 729.52 MHz`.
* `positronium_alpha4_residual_bracket` — `datum − ν₄ ∈ (−1513.121, −1513.120) MHz`, relative
  `(−1.227, −1.226)×10⁻⁶`; the naive residual is `55`–`56` times larger; and the residual is
  `(0.5, 0.6)·mα⁵/h`, the natural size of the first omitted order.
* `positroniumOrderAlpha4Test_consistent` — the datum lies in `ν₄·(1 ± 2×10⁻⁶)`
  (literal band locked inside by `positronium_alpha4_band_lock`); the tolerance sits just below
  `mα⁵/(hν₄) ∈ (2.0, 2.1)×10⁻⁶` (`positronium_alpha4_tolerance_below_next_order`).
* `positronium_alpha4_consistent_at_hydrogen_tolerance` — hence also in `ν₄·(1 ± bohrTolerance)`,
  and `positronium_alpha4_rescues_hydrogen_tolerance` sets this beside the in-tree refutation of
  the naive formula at the same tolerance.
* `positronium_alpha4_not_consistent_at_1e6` — NOT in `ν₄·(1 ± 10⁻⁶)`: the next order is resolved.
* `positronium_alpha4_without_annihilation_refuted` (control) — the same prediction with the
  annihilation term dropped is `76.6 GHz` higher and fails `bohrTolerance`.
* `positronium_alpha4_gap_vs_cited_higher_orders` — the cited CMY total theory (to `mα⁶` plus the
  leading `mα⁷ ln²α`) is `1507`–`1508` MHz below `ν₄` and `5.78 MHz` (`1.8σ`) above the datum.
* `positronium_ground_hfs_alpha4_matches_derived` — by-product: `(7/12)mα⁴/h = 204.387 GHz`,
  the leading ground-state hyperfine splitting (no measurement record is added).

## Where it breaks

* The level formula and its six-term decomposition are cited physics; nothing here derives the
  Breit Hamiltonian, the annihilation operator or their expectation values inside the kernel.
* Inputs: `R∞c` is the repo's CODATA-2018 `rydbergFrequency`, `α` the CODATA-2022
  `alpha_inverse_codata2022`; using the CODATA-2022 `R∞c` (`818 Hz` lower) instead would lower
  `ν₄` by about `0.3 kHz` (`2.5×10⁻¹³` relative). No input uncertainty is propagated (the `α`
  uncertainty moves the shift by about `25 Hz`).
* The CMY total theory value is cited and was computed with older inputs
  (`R∞c = 3 289 841 960.394 MHz`, `α⁻¹ = 137.035 999 59`); against this module's inputs that
  mismatch is about `0.05 MHz`, inside the `(−1508, −1507)` MHz bracket.
-/

/-! ## (1) The cited `O(mα⁴)` S-state level formula -/

/-- Spin-averaged `O(mα⁴)` part of a positronium `nS` level, in units of `mα⁴` (`m` the electron
    mass): `(1/(16n³))·(11/(4n) − 1)`. Cited: CMY 1999, eq. (92), its `mα⁴` term. -/
def positroniumSAlpha4Aver (n : ℕ) : ℚ := 1 / (16 * (n : ℚ) ^ 3) * (11 / (4 * (n : ℚ)) - 1)

/-- Hyperfine `O(mα⁴)` part of a positronium `nS` level, in units of `mα⁴`: `7/(12n³)`.
    Cited: CMY 1999, eq. (93), its `mα⁴` term. -/
def positroniumSAlpha4Hfs (n : ℕ) : ℚ := 7 / (12 * (n : ℚ) ^ 3)

/-- The `O(mα⁴)` energy of the positronium `n³S₁` (`triplet = true`) or `n¹S₀`
    (`triplet = false`) level, in units of `mα⁴`, assembled as in CMY 1999 eq. (91):
    `E_aver + (s₊·s₋)·E_hfs` with `s₊·s₋ = 1/4` in the triplet and `−3/4` in the singlet. -/
def positroniumSAlpha4 (n : ℕ) (triplet : Bool) : ℚ :=
  positroniumSAlpha4Aver n + (if triplet then 1 / 4 else -3 / 4) * positroniumSAlpha4Hfs n

/-- **The two quoted forms of the formula agree, for every `n` and both spins:**
    `E_aver + (s₊·s₋)·E_hfs = (1/n³)·(11/(64n) − 1/2 + (7/12)·δ_{S1})`. (At `n = 0`, where
    both sides divide by zero, Lean's `x/0 = 0` makes both sides `0`; no hypothesis is needed.) -/
theorem positroniumSAlpha4_closed_form (n : ℕ) (triplet : Bool) :
    positroniumSAlpha4 n triplet =
      1 / (n : ℚ) ^ 3 * (11 / (64 * (n : ℚ)) - 1 / 2 + if triplet then 7 / 12 else 0) := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · cases triplet <;> simp [positroniumSAlpha4, positroniumSAlpha4Aver, positroniumSAlpha4Hfs]
  · have hn' : (n : ℚ) ≠ 0 := by exact_mod_cast hn.ne'
    cases triplet <;>
      simp only [positroniumSAlpha4, positroniumSAlpha4Aver, positroniumSAlpha4Hfs,
        Bool.false_eq_true, ite_true, ite_false] <;>
      field_simp <;> ring

/-! ### An independent route: the six contributions -/

/-- Kinetic (relativistic mass) term `−p⁴/(4m³)` of the two equal-mass particles in a Coulomb
    `nS` state of reduced mass `m/2`, units of `mα⁴`: `3/(64n⁴) − 1/(8n³)`. Expectation value
    checked outside the kernel against the exact integral for `n = 1, …, 6`
    (`breit_crosscheck.py`), not derived here; the same holds for the five terms below. -/
def positroniumBreitKinetic (n : ℕ) : ℚ := 3 / (64 * (n : ℚ) ^ 4) - 1 / (8 * (n : ℚ) ^ 3)

/-- Darwin term `(πα/m²)δ³(r)` (both particles), units of `mα⁴`: `1/(8n³)`. Outside the kernel. -/
def positroniumBreitDarwin (n : ℕ) : ℚ := 1 / (8 * (n : ℚ) ^ 3)

/-- Orbit–orbit (Breit retardation) term `−(α/2m²) pᵢ(δᵢⱼ/r + rᵢrⱼ/r³)pⱼ`, units of `mα⁴`:
    `1/(8n⁴) − 1/(4n³)`. Outside the kernel (the integral `∫R'²r dr` for `n = 1, …, 6`). -/
def positroniumBreitOrbitOrbit (n : ℕ) : ℚ := 1 / (8 * (n : ℚ) ^ 4) - 1 / (4 * (n : ℚ) ^ 3)

/-- Spin-independent part of the one-photon annihilation term `(2πα/m²)(3/4 + s₊·s₋)δ³(r)`,
    units of `mα⁴`: `3/(16n³)`. Outside the kernel (`|ψ_n(0)|²`). -/
def positroniumAnnihilationAver (n : ℕ) : ℚ := 3 / (16 * (n : ℚ) ^ 3)

/-- Coefficient of `s₊·s₋` from the Fermi contact (magnetic spin–spin) term
    `(8πα/3m²)(s₊·s₋)δ³(r)`, units of `mα⁴`: `1/(3n³)`. Outside the kernel. -/
def positroniumFermiContactHfs (n : ℕ) : ℚ := 1 / (3 * (n : ℚ) ^ 3)

/-- Coefficient of `s₊·s₋` from the annihilation term, units of `mα⁴`: `1/(4n³)`. Outside the
    kernel. -/
def positroniumAnnihilationHfs (n : ℕ) : ℚ := 1 / (4 * (n : ℚ) ^ 3)

/-- **Bookkeeping lock: the six contributions add up to the cited formula, for every `n`.**
    Kinetic + Darwin + orbit–orbit + annihilation (spin-averaged) `= E_aver`, and Fermi contact +
    annihilation (spin part) `= E_hfs`. The six inputs are expectation values computed outside the
    kernel; what is checked here is that they and the cited CMY formula agree identically in `n`,
    so a transcription slip in `11/64`, `1/2` or `7/12` would break this theorem. -/
theorem positroniumSAlpha4_breit_decomposition (n : ℕ) :
    positroniumBreitKinetic n + positroniumBreitDarwin n + positroniumBreitOrbitOrbit n +
        positroniumAnnihilationAver n = positroniumSAlpha4Aver n ∧
    positroniumFermiContactHfs n + positroniumAnnihilationHfs n = positroniumSAlpha4Hfs n := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [positroniumBreitKinetic, positroniumBreitDarwin, positroniumBreitOrbitOrbit,
      positroniumAnnihilationAver, positroniumSAlpha4Aver, positroniumFermiContactHfs,
      positroniumAnnihilationHfs, positroniumSAlpha4Hfs]
  · have hn' : (n : ℚ) ≠ 0 := by exact_mod_cast hn.ne'
    constructor
    · simp only [positroniumBreitKinetic, positroniumBreitDarwin, positroniumBreitOrbitOrbit,
        positroniumAnnihilationAver, positroniumSAlpha4Aver]
      field_simp
      ring
    · simp only [positroniumFermiContactHfs, positroniumAnnihilationHfs, positroniumSAlpha4Hfs]
      field_simp
      ring

/-- The one-photon annihilation shift of an `nS` level, `E_ann,aver + (s₊·s₋)·E_ann,hfs`, in
    units of `mα⁴`. -/
def positroniumAnnihilationLevel (n : ℕ) (triplet : Bool) : ℚ :=
  positroniumAnnihilationAver n + (if triplet then 1 / 4 else -3 / 4) * positroniumAnnihilationHfs n

/-- **Annihilation acts only in the triplet.** The singlet annihilation shift is exactly `0` and
    the triplet one is `1/(4n³)`, for every `n`: a single virtual photon carries `J = 1`, so only
    `³S₁` can annihilate into it. This is a consistency check of the cited operator's spin
    structure `(3/4 + s₊·s₋)`, not a derivation of it. -/
theorem positronium_annihilation_triplet_only (n : ℕ) :
    positroniumAnnihilationLevel n false = 0 ∧
    positroniumAnnihilationLevel n true = 1 / (4 * (n : ℚ) ^ 3) := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [positroniumAnnihilationLevel, positroniumAnnihilationAver, positroniumAnnihilationHfs]
  · have hn' : (n : ℚ) ≠ 0 := by exact_mod_cast hn.ne'
    simp only [positroniumAnnihilationLevel, positroniumAnnihilationAver,
      positroniumAnnihilationHfs, Bool.false_eq_true, ite_true, ite_false]
    constructor
    · field_simp
      ring
    · field_simp
      ring

/-! ## (2) The scale `mα⁴c²/h` and the `1³S₁ → 2³S₁` shift -/

/-- `mα⁴c²/h = 2·R∞c·α²` in Hz — the definition `R∞c = mα²c²/(2h)` of the Rydberg frequency —
    from the repo's `rydbergFrequency` (CODATA 2018) and `alpha_inverse_codata2022`:
    `350.377 080 607 GHz`. -/
def positroniumMAlpha4_Hz : ℚ :=
  2 * rydbergFrequency.value / alpha_inverse_codata2022.value ^ 2

/-- `mα⁵c²/h = (mα⁴c²/h)·α = 2.556 825 GHz`: the natural size of the first order this module
    omits. -/
def positroniumMAlpha5_Hz : ℚ := positroniumMAlpha4_Hz / alpha_inverse_codata2022.value

/-- The `O(mα⁴)` shift of the `1³S₁–2³S₁` interval in Hz:
    `(E⁽⁴⁾(2, ³S₁) − E⁽⁴⁾(1, ³S₁))·mα⁴c²/h`. -/
def positroniumAlpha4Shift_1s_2s : ℚ :=
  (positroniumSAlpha4 2 true - positroniumSAlpha4 1 true) * positroniumMAlpha4_Hz

/-- The `O(mα⁴)` positronium `1³S₁–2³S₁` prediction in Hz: the in-tree Bohr value
    `positroniumPrediction_1s_2s = (3/8)·R∞c` plus `positroniumAlpha4Shift_1s_2s`. -/
def positroniumPrediction_1s_2s_alpha4 : ℚ :=
  positroniumPrediction_1s_2s + positroniumAlpha4Shift_1s_2s

/-- **The `1³S₁ → 2³S₁` coefficient is `−719/3072`.** The two triplet levels are
    `E⁽⁴⁾(1, ³S₁) = 49/192` and `E⁽⁴⁾(2, ³S₁) = 65/3072` (units of `mα⁴`). -/
theorem positroniumAlpha4_coefficient_1s_2s :
    positroniumSAlpha4 1 true = 49 / 192 ∧
    positroniumSAlpha4 2 true = 65 / 3072 ∧
    positroniumSAlpha4 2 true - positroniumSAlpha4 1 true = -719 / 3072 := by
  simp only [positroniumSAlpha4, positroniumSAlpha4Aver, positroniumSAlpha4Hfs, ite_true]
  refine ⟨?_, ?_, ?_⟩ <;> norm_num

/-- **The scales.** `mα⁴c²/h ∈ (350 377 080 607, 350 377 080 608) Hz` and
    `mα⁵c²/h ∈ (2 556 825 087, 2 556 825 088) Hz`. -/
theorem positroniumMAlpha_scales :
    (350377080607 : ℚ) < positroniumMAlpha4_Hz ∧ positroniumMAlpha4_Hz < 350377080608 ∧
    (2556825087 : ℚ) < positroniumMAlpha5_Hz ∧ positroniumMAlpha5_Hz < 2556825088 := by
  unfold positroniumMAlpha5_Hz positroniumMAlpha4_Hz
  simp only [rydbergFrequency, alpha_inverse_codata2022]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Lock: the `O(mα⁴)` prediction.** It IS `(3/8)·R∞c − (719/3072)·2R∞cα²`; the shift lies in
    `(−82 005 573 229, −82 005 573 228) Hz` (`−82 005.573 MHz`); and the prediction lies in
    `(1 233 608 729 520, 1 233 608 729 521) kHz`, i.e. `1 233 608 729.52 MHz`. -/
theorem positroniumPrediction_1s_2s_alpha4_matches_derived :
    positroniumPrediction_1s_2s_alpha4 =
      3 / 8 * rydbergFrequency.value -
        719 / 3072 * (2 * rydbergFrequency.value / alpha_inverse_codata2022.value ^ 2) ∧
    (-82005573229 : ℚ) < positroniumAlpha4Shift_1s_2s ∧
    positroniumAlpha4Shift_1s_2s < -82005573228 ∧
    (1233608729520 : ℚ) * 10 ^ 3 < positroniumPrediction_1s_2s_alpha4 ∧
    positroniumPrediction_1s_2s_alpha4 < 1233608729521 * 10 ^ 3 := by
  have hc := positroniumAlpha4_coefficient_1s_2s.2.2
  have hp := positroniumPrediction_1s_2s_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold positroniumPrediction_1s_2s_alpha4 positroniumAlpha4Shift_1s_2s positroniumMAlpha4_Hz
    rw [hc, hp]
    ring
  · unfold positroniumAlpha4Shift_1s_2s positroniumMAlpha4_Hz
    rw [hc]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num
  · unfold positroniumAlpha4Shift_1s_2s positroniumMAlpha4_Hz
    rw [hc]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num
  · unfold positroniumPrediction_1s_2s_alpha4 positroniumAlpha4Shift_1s_2s positroniumMAlpha4_Hz
    rw [hc, hp]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num
  · unfold positroniumPrediction_1s_2s_alpha4 positroniumAlpha4Shift_1s_2s positroniumMAlpha4_Hz
    rw [hc, hp]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num

/-- Closed form of the prediction used by the numerical locks below. -/
theorem positroniumPrediction_1s_2s_alpha4_eq :
    positroniumPrediction_1s_2s_alpha4 =
      3 / 8 * 3289841960250800 -
        719 / 3072 * (2 * 3289841960250800 / (137035999177 / 1000000000) ^ 2) := by
  rw [positroniumPrediction_1s_2s_alpha4_matches_derived.1]
  simp only [rydbergFrequency, alpha_inverse_codata2022]

/-! ## (3) The residual against Fee 1993 -/

/-- **The `O(mα⁴)` residual at datum precision.**
    Conjuncts 1–2: `datum − ν₄ ∈ (−1513.121, −1513.120) MHz` (exact `−1513.1208 MHz`).
    Conjuncts 3–4: relative `datum/ν₄ − 1 ∈ (−1.227, −1.226)×10⁻⁶`.
    Conjuncts 5–6: the naive Bohr residual `datum − (3/8)R∞c` is between `55` and `56` times the
    `O(mα⁴)` residual (exact `55.20`).
    Conjuncts 7–8: the residual is between `0.6` and `0.5` of `−mα⁵c²/h` (exact `−0.592`) — the
    size of the first omitted order. That the omitted `O(mα⁵)` terms account for it is cited
    physics (see `positronium_alpha4_gap_vs_cited_higher_orders`), not proved here. -/
theorem positronium_alpha4_residual_bracket :
    (-1513121000 : ℚ) < positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4 ∧
    positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4 < -1513120000 ∧
    (-1227 : ℚ) / 10 ^ 9 < positronium_1s_2s_fee1993.value / positroniumPrediction_1s_2s_alpha4 - 1 ∧
    positronium_1s_2s_fee1993.value / positroniumPrediction_1s_2s_alpha4 - 1 < -1226 / 10 ^ 9 ∧
    (55 : ℚ) < (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s) /
      (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4) ∧
    (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s) /
      (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4) < 56 ∧
    -(6 / 10 : ℚ) * positroniumMAlpha5_Hz <
      positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4 ∧
    positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4 <
      -(5 / 10 : ℚ) * positroniumMAlpha5_Hz := by
  rw [positroniumPrediction_1s_2s_alpha4_eq, positroniumPrediction_1s_2s_matches_derived.2.2]
  unfold positroniumMAlpha5_Hz positroniumMAlpha4_Hz
  simp only [positronium_1s_2s_fee1993, rydbergFrequency, alpha_inverse_codata2022]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

/-! ## (4) The registry test, and the hydrogen tolerance -/

/-- **The tolerance `2×10⁻⁶` sits just below the next order.** `mα⁵c²/(h·ν₄)` lies in
    `(2.0, 2.1)×10⁻⁶` (exact `2.073×10⁻⁶`): the band below is as wide as the natural size of the
    first omitted order, not wider. -/
theorem positronium_alpha4_tolerance_below_next_order :
    (2 : ℚ) / 10 ^ 6 < positroniumMAlpha5_Hz / positroniumPrediction_1s_2s_alpha4 ∧
    positroniumMAlpha5_Hz / positroniumPrediction_1s_2s_alpha4 < 21 / 10 ^ 7 := by
  rw [positroniumPrediction_1s_2s_alpha4_eq]
  unfold positroniumMAlpha5_Hz positroniumMAlpha4_Hz
  simp only [rydbergFrequency, alpha_inverse_codata2022]
  constructor <;> norm_num

/-- **Band lock (`2×10⁻⁶`).** The literal band `[1 233 606 262.4, 1 233 611 196.7] MHz` sits
    inside `ν₄·(1 ± 2×10⁻⁶) = [1 233 606 262.303, 1 233 611 196.738] MHz` (inner `0.1 MHz`
    rounding, so the test is strictly stronger than the exact band) and contains `ν₄`. -/
theorem positronium_alpha4_band_lock :
    positroniumPrediction_1s_2s_alpha4 * (1 - 2 / 10 ^ 6) < 1233606262400000 ∧
    (1233611196700000 : ℚ) < positroniumPrediction_1s_2s_alpha4 * (1 + 2 / 10 ^ 6) ∧
    (1233606262400000 : ℚ) < positroniumPrediction_1s_2s_alpha4 ∧
    positroniumPrediction_1s_2s_alpha4 < 1233611196700000 := by
  rw [positroniumPrediction_1s_2s_alpha4_eq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- Phantom type: the positronium `1³S₁–2³S₁` interval against the `O(mα⁴)` prediction. -/
inductive PositroniumOrderAlpha4Test : Type

/-- The `O(mα⁴)` prediction at tolerance `2×10⁻⁶`: `[1 233 606 262.4, 1 233 611 196.7] MHz`,
    locked inside `ν₄·(1 ± 2×10⁻⁶)` by `positronium_alpha4_band_lock`. -/
-- slack-by-design: the band half-width (2e-6, ±2.5 GHz) is the size of the omitted O(mα⁵)
-- order (`positronium_alpha4_tolerance_below_next_order`); the datum is precise to 3.2 MHz,
-- ~2.9 decades by construction. The datum-precision statements are
-- `positronium_alpha4_residual_bracket` and `positronium_alpha4_not_consistent_at_1e6`.
noncomputable instance : TestablePrediction PositroniumOrderAlpha4Test where
  theoreticalBound := Set.Icc (1233606262400000 : ℝ) 1233611196700000
  measurement := positronium_1s_2s_fee1993

/-- **Could have failed, did not:** the Fee 1993 interval lies inside the `O(mα⁴)` band; the
    datum sits `1513 MHz` below `ν₄`, with `951 MHz` of band to spare below it. -/
theorem positroniumOrderAlpha4Test_consistent :
    TestablePrediction.isConsistent (alpha := PositroniumOrderAlpha4Test) := by
  change positronium_1s_2s_fee1993.consistentWith
    (Set.Icc (1233606262400000 : ℝ) 1233611196700000)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [positronium_1s_2s_fee1993]

/-- **The `O(mα⁴)` prediction passes the hydrogen tolerance.** The Fee interval lies inside
    `ν₄·(1 ± bohrTolerance)`, the exact derived band (no literal), because the registry band is
    a subset of it. This is the tolerance at which `positronium_naive_not_consistent_at_3e5`
    refutes the Bohr value. -/
theorem positronium_alpha4_consistent_at_hydrogen_tolerance :
    positronium_1s_2s_fee1993.consistentWith
      (Set.Icc ((positroniumPrediction_1s_2s_alpha4 * (1 - bohrTolerance) : ℚ) : ℝ)
        ((positroniumPrediction_1s_2s_alpha4 * (1 + bohrTolerance) : ℚ) : ℝ)) := by
  have hlo : positroniumPrediction_1s_2s_alpha4 * (1 - bohrTolerance) ≤ 1233606262400000 := by
    rw [positroniumPrediction_1s_2s_alpha4_eq]; unfold bohrTolerance; norm_num
  have hhi : (1233611196700000 : ℚ) ≤ positroniumPrediction_1s_2s_alpha4 * (1 + bohrTolerance) := by
    rw [positroniumPrediction_1s_2s_alpha4_eq]; unfold bohrTolerance; norm_num
  refine Measurement.consistentWith_mono positroniumOrderAlpha4Test_consistent ?_
  apply Set.Icc_subset_Icc
  · exact_mod_cast hlo
  · exact_mod_cast hhi

/-- **Same tolerance, opposite verdicts.** At the hydrogen tolerance `3×10⁻⁵` the naive Bohr
    value `(3/8)R∞c` is refuted by the Fee datum (in-tree,
    `positronium_naive_not_consistent_at_3e5`) and the `O(mα⁴)` value is not; the residual
    shrinks by a factor between `55` and `56`. -/
theorem positronium_alpha4_rescues_hydrogen_tolerance :
    ¬ positronium_1s_2s_fee1993.consistentWith
      (Set.Icc (12336537243719971785 / 10000 : ℝ) (12337277458161028215 / 10000)) ∧
    positronium_1s_2s_fee1993.consistentWith
      (Set.Icc ((positroniumPrediction_1s_2s_alpha4 * (1 - bohrTolerance) : ℚ) : ℝ)
        ((positroniumPrediction_1s_2s_alpha4 * (1 + bohrTolerance) : ℚ) : ℝ)) ∧
    (55 : ℚ) < (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s) /
      (positronium_1s_2s_fee1993.value - positroniumPrediction_1s_2s_alpha4) :=
  ⟨positronium_naive_not_consistent_at_3e5, positronium_alpha4_consistent_at_hydrogen_tolerance,
    positronium_alpha4_residual_bracket.2.2.2.2.1⟩

/-! ## (5) The next order is resolved: refutation at `10⁻⁶` -/

/-- **Refutation (`10⁻⁶`).** The `O(mα⁴)` prediction granted a tolerance of one part per million,
    the exact band `ν₄·(1 ± 10⁻⁶)`, is inconsistent with the Fee datum: the band's lower edge
    `1 233 607 495.91 MHz` exceeds the datum's upper edge `1 233 607 219.6 MHz` by `276 MHz`,
    `86σ`. The `O(mα⁵)` and higher terms are visible in the datum. -/
theorem positronium_alpha4_not_consistent_at_1e6 :
    ¬ positronium_1s_2s_fee1993.consistentWith
      (Set.Icc ((positroniumPrediction_1s_2s_alpha4 * (1 - 1 / 10 ^ 6) : ℚ) : ℝ)
        ((positroniumPrediction_1s_2s_alpha4 * (1 + 1 / 10 ^ 6) : ℚ) : ℝ)) := by
  rw [← Measurement.withinBandQ_one_iff]
  unfold Measurement.withinBandQ
  rw [positroniumPrediction_1s_2s_alpha4_eq]
  simp only [positronium_1s_2s_fee1993]
  norm_num

/-- **Modus tollens.** Any theory `T` that entails the `O(mα⁴)` prediction at one-part-per-
    million tolerance — positronium with nothing beyond `mα⁴` at that level — is refuted by the
    Fee 1993 interval. -/
theorem positronium_alpha4_at_1e6_refuted (T : Prop)
    (hT : T → positronium_1s_2s_fee1993.consistentWith
      (Set.Icc ((positroniumPrediction_1s_2s_alpha4 * (1 - 1 / 10 ^ 6) : ℚ) : ℝ)
        ((positroniumPrediction_1s_2s_alpha4 * (1 + 1 / 10 ^ 6) : ℚ) : ℝ))) : ¬ T :=
  Measurement.falsifies hT positronium_alpha4_not_consistent_at_1e6

/-! ## (6) Control: virtual annihilation is load-bearing -/

/-- The `O(mα⁴)` prediction with the one-photon annihilation term removed from both triplet
    levels: `ν₄ − (E_ann(2, ³S₁) − E_ann(1, ³S₁))·mα⁴c²/h`. Hydrogen has no such term; this is
    "positronium as hydrogen with equal masses". -/
def positroniumPrediction_1s_2s_alpha4_noAnnihilation : ℚ :=
  positroniumPrediction_1s_2s_alpha4 -
    (positroniumAnnihilationLevel 2 true - positroniumAnnihilationLevel 1 true) *
      positroniumMAlpha4_Hz

/-- **Control refutation.** Without the annihilation term the prediction is
    `ν₄ + (7/32)·mα⁴c²/h` (`76.6 GHz` higher), and the band
    `ν_noann·(1 ± bohrTolerance)` is inconsistent with the Fee datum: its lower edge exceeds the
    datum's upper edge by `41.1 GHz`. The virtual annihilation, an `e⁺e⁻`-only effect, is
    load-bearing even at the hydrogen tolerance. -/
theorem positronium_alpha4_without_annihilation_refuted :
    positroniumPrediction_1s_2s_alpha4_noAnnihilation =
      positroniumPrediction_1s_2s_alpha4 + 7 / 32 * positroniumMAlpha4_Hz ∧
    ¬ positronium_1s_2s_fee1993.consistentWith
      (Set.Icc ((positroniumPrediction_1s_2s_alpha4_noAnnihilation * (1 - bohrTolerance) : ℚ) : ℝ)
        ((positroniumPrediction_1s_2s_alpha4_noAnnihilation * (1 + bohrTolerance) : ℚ) : ℝ)) := by
  have hann : positroniumAnnihilationLevel 2 true - positroniumAnnihilationLevel 1 true =
      -7 / 32 := by
    rw [(positronium_annihilation_triplet_only 2).2, (positronium_annihilation_triplet_only 1).2]
    norm_num
  have heq : positroniumPrediction_1s_2s_alpha4_noAnnihilation =
      positroniumPrediction_1s_2s_alpha4 + 7 / 32 * positroniumMAlpha4_Hz := by
    unfold positroniumPrediction_1s_2s_alpha4_noAnnihilation
    rw [hann]
    ring
  refine ⟨heq, ?_⟩
  rw [← Measurement.withinBandQ_one_iff]
  unfold Measurement.withinBandQ
  rw [heq, positroniumPrediction_1s_2s_alpha4_eq]
  unfold positroniumMAlpha4_Hz bohrTolerance
  simp only [positronium_1s_2s_fee1993, rydbergFrequency, alpha_inverse_codata2022]
  norm_num

/-! ## (7) Against the cited higher-order theory -/

/-- The cited theory value of the positronium `1³S₁–2³S₁` interval through `O(mα⁶)` plus the
    leading `O(mα⁷ ln²α)` term, `1 233 607 222.18(58) MHz` (CMY 1999, eq. (97)), in Hz. Cited,
    not derived; computed by CMY with `R∞c = 3 289 841 960.394 MHz`, `α⁻¹ = 137.035 999 59`. -/
def positronium_1s_2s_theory_cmy1999_Hz : ℚ := 1233607222180000

/-- **The `1.5 GHz` gap is the size of the cited higher orders.** Conjuncts 1–2: the cited CMY
    total lies `1507`–`1508 MHz` below `ν₄` (exact `−1507.34 MHz`; about `0.05 MHz` of this is the
    input mismatch named in the module header). Conjunct 3: the datum lies exactly `5.78 MHz`
    below the cited total. Conjunct 4: that is less than `2σ` of the datum (`6.4 MHz`). The
    kernel proves the arithmetic; the higher-order theory is cited. -/
theorem positronium_alpha4_gap_vs_cited_higher_orders :
    (-1508000000 : ℚ) < positronium_1s_2s_theory_cmy1999_Hz - positroniumPrediction_1s_2s_alpha4 ∧
    positronium_1s_2s_theory_cmy1999_Hz - positroniumPrediction_1s_2s_alpha4 < -1507000000 ∧
    positronium_1s_2s_fee1993.value - positronium_1s_2s_theory_cmy1999_Hz = -5780000 ∧
    |positronium_1s_2s_fee1993.value - positronium_1s_2s_theory_cmy1999_Hz| <
      2 * positronium_1s_2s_fee1993.uncertainty := by
  rw [positroniumPrediction_1s_2s_alpha4_eq]
  simp only [positronium_1s_2s_theory_cmy1999_Hz, positronium_1s_2s_fee1993]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [abs_of_neg]

/-! ## (8) By-product: the leading ground-state hyperfine splitting -/

/-- The leading positronium ground-state hyperfine splitting `E(1³S₁) − E(1¹S₀)` at `O(mα⁴)`,
    in Hz. No measurement record is attached. -/
def positroniumGroundHfsAlpha4_Hz : ℚ :=
  (positroniumSAlpha4 1 true - positroniumSAlpha4 1 false) * positroniumMAlpha4_Hz

/-- **`(7/12)·mα⁴c²/h = 204.387 GHz`.** The triplet–singlet difference is exactly `E_hfs(1) = 7/12`
    (`1/3` Fermi contact + `1/4` annihilation, `positroniumSAlpha4_breit_decomposition`), and the
    splitting lies in `(204 386 630 354, 204 386 630 355) Hz`. -/
theorem positronium_ground_hfs_alpha4_matches_derived :
    positroniumSAlpha4 1 true - positroniumSAlpha4 1 false = 7 / 12 ∧
    positroniumGroundHfsAlpha4_Hz = 7 / 12 * positroniumMAlpha4_Hz ∧
    (204386630354 : ℚ) < positroniumGroundHfsAlpha4_Hz ∧
    positroniumGroundHfsAlpha4_Hz < 204386630355 := by
  have h : positroniumSAlpha4 1 true - positroniumSAlpha4 1 false = 7 / 12 := by
    simp only [positroniumSAlpha4, positroniumSAlpha4Aver, positroniumSAlpha4Hfs,
      Bool.false_eq_true, ite_true, ite_false]
    norm_num
  refine ⟨h, ?_, ?_, ?_⟩
  · unfold positroniumGroundHfsAlpha4_Hz; rw [h]
  · unfold positroniumGroundHfsAlpha4_Hz positroniumMAlpha4_Hz; rw [h]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num
  · unfold positroniumGroundHfsAlpha4_Hz positroniumMAlpha4_Hz; rw [h]
    simp only [rydbergFrequency, alpha_inverse_codata2022]
    norm_num

/-! ## Type checks, concrete instances and guards -/

#check positroniumSAlpha4_closed_form
#check positroniumSAlpha4_breit_decomposition
#check positronium_annihilation_triplet_only
#check positroniumAlpha4_coefficient_1s_2s
#check positroniumMAlpha_scales
#check positroniumPrediction_1s_2s_alpha4_matches_derived
#check positroniumPrediction_1s_2s_alpha4_eq
#check positronium_alpha4_residual_bracket
#check positronium_alpha4_tolerance_below_next_order
#check positronium_alpha4_band_lock
#check positroniumOrderAlpha4Test_consistent
#check positronium_alpha4_consistent_at_hydrogen_tolerance
#check positronium_alpha4_rescues_hydrogen_tolerance
#check positronium_alpha4_not_consistent_at_1e6
#check positronium_alpha4_at_1e6_refuted
#check positronium_alpha4_without_annihilation_refuted
#check positronium_alpha4_gap_vs_cited_higher_orders
#check positronium_ground_hfs_alpha4_matches_derived

/-- Concrete instance of the closed form: the ground singlet `1¹S₀` sits at `−21/64` (units of
    `mα⁴`), the `3³S₁` level at `1/192`. -/
example : positroniumSAlpha4 1 false = -21 / 64 ∧ positroniumSAlpha4 3 true = 1 / 192 := by
  rw [positroniumSAlpha4_closed_form, positroniumSAlpha4_closed_form]
  constructor <;> norm_num

/-- Concrete instance of the decomposition at `n = 2`: kinetic `−13/1024`, Darwin `1/64`,
    orbit–orbit `−3/128`, annihilation (spin-averaged) `3/128`, summing to `E_aver(2) = 3/1024`. -/
example : positroniumBreitKinetic 2 = -13 / 1024 ∧ positroniumBreitDarwin 2 = 1 / 64 ∧
    positroniumBreitOrbitOrbit 2 = -3 / 128 ∧ positroniumAnnihilationAver 2 = 3 / 128 ∧
    positroniumSAlpha4Aver 2 = 3 / 1024 := by
  simp only [positroniumBreitKinetic, positroniumBreitDarwin, positroniumBreitOrbitOrbit,
    positroniumAnnihilationAver, positroniumSAlpha4Aver]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

assert_no_sorry positroniumSAlpha4_closed_form
assert_no_sorry positroniumSAlpha4_breit_decomposition
assert_no_sorry positronium_annihilation_triplet_only
assert_no_sorry positroniumAlpha4_coefficient_1s_2s
assert_no_sorry positroniumMAlpha_scales
assert_no_sorry positroniumPrediction_1s_2s_alpha4_matches_derived
assert_no_sorry positroniumPrediction_1s_2s_alpha4_eq
assert_no_sorry positronium_alpha4_residual_bracket
assert_no_sorry positronium_alpha4_tolerance_below_next_order
assert_no_sorry positronium_alpha4_band_lock
assert_no_sorry positroniumOrderAlpha4Test_consistent
assert_no_sorry positronium_alpha4_consistent_at_hydrogen_tolerance
assert_no_sorry positronium_alpha4_rescues_hydrogen_tolerance
assert_no_sorry positronium_alpha4_not_consistent_at_1e6
assert_no_sorry positronium_alpha4_at_1e6_refuted
assert_no_sorry positronium_alpha4_without_annihilation_refuted
assert_no_sorry positronium_alpha4_gap_vs_cited_higher_orders
assert_no_sorry positronium_ground_hfs_alpha4_matches_derived

assert_pure_kernel positroniumSAlpha4_closed_form
assert_pure_kernel positroniumSAlpha4_breit_decomposition
assert_pure_kernel positronium_annihilation_triplet_only
assert_pure_kernel positroniumAlpha4_coefficient_1s_2s
assert_pure_kernel positroniumMAlpha_scales
assert_pure_kernel positroniumPrediction_1s_2s_alpha4_matches_derived
assert_pure_kernel positroniumPrediction_1s_2s_alpha4_eq
assert_pure_kernel positronium_alpha4_residual_bracket
assert_pure_kernel positronium_alpha4_tolerance_below_next_order
assert_pure_kernel positronium_alpha4_band_lock
assert_pure_kernel positroniumOrderAlpha4Test_consistent
assert_pure_kernel positronium_alpha4_consistent_at_hydrogen_tolerance
assert_pure_kernel positronium_alpha4_rescues_hydrogen_tolerance
assert_pure_kernel positronium_alpha4_not_consistent_at_1e6
assert_pure_kernel positronium_alpha4_at_1e6_refuted
assert_pure_kernel positronium_alpha4_without_annihilation_refuted
assert_pure_kernel positronium_alpha4_gap_vs_cited_higher_orders
assert_pure_kernel positronium_ground_hfs_alpha4_matches_derived

#print axioms positronium_alpha4_residual_bracket
#print axioms positroniumOrderAlpha4Test_consistent
#print axioms positronium_alpha4_not_consistent_at_1e6

end PhysProof
