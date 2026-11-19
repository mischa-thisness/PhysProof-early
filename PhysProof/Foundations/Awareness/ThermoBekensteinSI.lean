/- @dashboard
id: awareness_thermo_bekenstein_si
label: AWARENESS · rich A2 — the Bekenstein bracket checked against exact SI c and h
phase: 10
difficulty: easy
blocks:
blockedBy: awareness_thermo
witness_level: intended
desc: Kernel proof that the stored Bekenstein coefficient 2.5×10⁴³ bit·kg⁻¹·m⁻¹ of Thermo.lean is a lower bracket of the real coefficient 2πc/(ħ ln 2), with c and h the exact SI values and ħ = h/(2π) the in-tree reducedPlanckJouleSeconds. Brackets the real coefficient two-sidedly in (2.5767×10⁴³, 2.577×10⁴³), so the stored value is under 3.1% below it. Lifts WithinBekenstein to the real-valued Bekenstein bound in bits, storedBits ≤ 2πR(Mc²)/(ħc ln 2), and instantiates it on the 295 K dossier bfThermo.
relevance: Thermo.lean derived its Bekenstein coefficient only in a docstring, so the claim "fitting under the stored bracket means fitting under the physical formula" rested on prose. Here the kernel checks it, as LandauerAccounted.real_bound already did for the Landauer half. Controls show the bracket direction matters (a coefficient rounded up to 2.6×10⁴³ is not a lower bracket), the lift needs exactly M·R ≥ 0 (an iff; the positivity of M and R is one route to it and a nonnegative bit count is another, and the one concrete counterexample to the variant with no sign hypothesis has a negative bit count), the real bound rejects an over-capacity dossier, and the implication is one-way (a dossier in the 3% slack band passes the real bound but fails WithinBekenstein).
diffRationale: Two exact ℚ constants (c, h), one bridge to the in-tree ħ, one noncomputable real coefficient, its closed form 4π²c/(h ln 2), a formula-to-coefficient identity, a two-sided numeric bracket from Mathlib's π and ln 2 brackets, the lower-bracket theorem, the lift of WithinBekenstein, the 295 K corollary, the exact condition for the lift (M·R ≥ 0, an iff), the lift for nonnegative bit counts with no sign hypotheses on M or R (generic and dossier forms), and four negative controls. Zero axioms beyond propext/Classical.choice/Quot.sound, zero sorrys, no native_decide.
ref: Bekenstein, Phys. Rev. D 23, 287 (1981) (bound S ≤ 2πkRE/(ħc), as cited in Physics/Quantum/BekensteinBound.lean); BIPM SI Brochure, 9th ed. (2019) (h and c exact); Mathlib Real.pi_gt_d4, Real.pi_lt_d6, Real.log_two_lt_d9, Real.log_two_gt_d9
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Bekenstein bound | https://en.wikipedia.org/wiki/Bekenstein_bound | wiki
-/

/- NARRATIVE
Thermo.lean gives the rich A2 two halves. The Landauer half came with a real-form
corollary (LandauerAccounted.real_bound) showing that clearing the rational floor
implies clearing k_B·T·Real.log 2. The Bekenstein half did not: its coefficient
bekensteinCoef_lb_bits_per_kg_m = 2.5×10⁴³ was a stored literal whose derivation,
2πc/(ħ ln 2) ≈ 2.577×10⁴³, lived only in a docstring, quoted with a rounded
decimal ħ. This module closes that gap with no measured constant. It takes c and
h at their exact SI values and ħ = h/(2π), reusing the in-tree
PhysProof.Axioms.reducedPlanckJouleSeconds (the same ħ the Margolus-Levitin module
uses) and proving it equals h_SI/(2π). The 2π in the numerator then squares into
4π²c/(h ln 2), so the only irrationals left are π² and ln 2. Mathlib's brackets
3.1415 < π < 3.141593 and 0.6931471803 < ln 2 < 0.6931471808 place the real
coefficient in (2.5767×10⁴³, 2.577×10⁴³); the stored 2.5×10⁴³ is therefore a lower
bracket, under 3.1% below the true value. WithinBekenstein.real_bound then lifts the
rational check to the real Bekenstein bound in bits with E = Mc²: storedBits ≤
2πR(Mc²)/(ħc ln 2). The proof uses WithinBekenstein's 0 < M and 0 < R only to get
M·R ≥ 0, and that is exactly the condition: for fixed M and R the lift holds for
every bit count iff M·R ≥ 0. A nonnegative bit count gives M·R ≥ 0 by itself, so
the sign hypotheses exclude only sign-degenerate dossiers; the counterexample to
the variant with no sign hypothesis (M = -1, R = 1) needs a negative bit count.
The precision of the π bracket matters, though less than one might fear: Mathlib's
3 < π cannot certify the 2.5×10⁴³ bracket, while any lower bracket above 3.0944
(already 3.1 < π) can. The real bound
rejects a 3×10⁴² bit claim for the 1 kg, 0.1 m device, and a 2.575×10⁴² bit claim
passes the real bound while failing the bracket, so the implication is one-way. What
the kernel does not prove: that any physical system obeys Bekenstein's bound (that is
Bekenstein's 1981 physics, cited, not derived), or that the declared dossier
describes the real machine (an empirical matter, as in Thermo.lean).
-/

/- PLAIN
The rule says a box of a given size and weight can hold only so many bits. The old
check compared the machine's storage against a number written on the box — 2.5
followed by 43 zeros — and a note in the margin claimed that number was a safe
underestimate of the true physical ceiling. Now the note is checked: using the
exact defined values of the speed of light and Planck's constant, the kernel shows
the true ceiling coefficient lies between 2.5767 and 2.577 (times 10⁴³), so the
written number really is a safe underestimate, by about 3%. Anything that fits
under the written number therefore fits under the true ceiling.
confidence: 85
breaks: the box image suggests the kernel proves physics caps storage; it proves only arithmetic — that the declared numbers fit under Bekenstein's formula evaluated with exact SI constants. That nature obeys the formula is Bekenstein's physics, cited, not proved here.
-/

import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Axioms.MathLibDebt
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.ThermoBekensteinSI

**The Bekenstein half of rich A2, checked against exact SI constants.**
`Thermo.lean` stores the Bekenstein capacity coefficient `2πc/(ħ ln 2)` as the
rational lower bracket `bekensteinCoef_lb_bits_per_kg_m = 2.5 × 10⁴³` bit·kg⁻¹·m⁻¹,
with its derivation only in a docstring. This module proves the bracket in the
kernel and lifts `WithinBekenstein` to the real-valued Bekenstein bound in bits.

## Constants

* `c_SI = 299792458` m/s, exact by the definition of the metre.
* `h_SI = 662607015 / 10⁴²` J·s, exact by the 2019 SI redefinition.
* `ħ` is the in-tree `PhysProof.Axioms.reducedPlanckJouleSeconds`;
  `reducedPlanckJouleSeconds_eq_h_SI` proves it equals `h_SI / (2π)`.
  No measured constant enters: π and ln 2 are handled by Mathlib's brackets
  `Real.pi_gt_d4`, `Real.pi_lt_d6`, `Real.log_two_lt_d9`, `Real.log_two_gt_d9`.

## Main results

* `bekensteinCoefReal := 2πc/(ħ ln 2)`, and `bekensteinCoefReal_eq`: it equals
  `4π²c/(h ln 2)`.
* `bekensteinCoefReal_gt`, `bekensteinCoefReal_lt`: `2.5767 × 10⁴³ <` coefficient
  `< 2.577 × 10⁴³`.
* `bekensteinCoef_lb_le_real`: the stored `2.5 × 10⁴³ ≤ 2πc/(ħ ln 2)`.
* `bekensteinCoefReal_lt_lb_mul`: the coefficient is below `1.031 ×` the stored
  value, so the bracket gives away under 3.1%.
* `WithinBekenstein.real_bound`: `WithinBekenstein T` implies
  `storedBits ≤ 2π·R·(M c²)/(ħ c ln 2)`, the Bekenstein bound in bits with `E = Mc²`.
* `bfThermo_bekenstein_real`: the 295 K dossier's `10¹²` bits fit under the real
  bound for its 1 kg, 0.1 m enclosure.
* `real_lift_iff`: for fixed `M`, `R`, the rational check implies the real one for
  every bit count iff `M · R ≥ 0`.
* `real_bound_of_nonneg_bits`, `ThermoAccounting.real_bound_of_nonneg_storedBits`:
  a nonnegative bit count lifts with no sign hypotheses on `M` or `R`.

## Negative controls

* `bekensteinCoef_roundedUp_not_lb`: `2.6 × 10⁴³` is not a lower bracket.
* `real_bound_false_without_sign_hypotheses`: with no sign hypothesis at all (no
  `0 < M`, no `0 < R`, bit count of either sign) the lift is false (one concrete
  counterexample, `M = -1`, `R = 1`, `storedBits = -2.55 × 10⁴³`; it needs the
  negative bit count, by `real_bound_of_nonneg_bits`).
* `superBekenstein_fails_real`: a dossier claiming `3 × 10⁴²` bits in 1 kg, 0.1 m
  violates the real bound.
* `slackBand_real_not_bracket`: a dossier claiming `2.575 × 10⁴²` bits in 1 kg,
  0.1 m satisfies the real bound but not `WithinBekenstein`, so the implication
  of `WithinBekenstein.real_bound` does not reverse.

## Scope

The kernel proves arithmetic about declared numbers and exact constants. It does
not prove that physical systems obey Bekenstein's bound `S ≤ 2πkRE/(ħc)` (cited
from Bekenstein 1981, not derived), that `E = Mc²` is the right energy for a given
substrate beyond the `mass_kg` field's stated meaning (total mass-energy), or that
the declared dossier describes the real machine. The bound here is the formula in
bits (entropy divided by `k_B ln 2`); the natural-units form `2πRE` is
`bekensteinBound` in `Physics/Quantum/BekensteinBound.lean`, which this module does
not import (no formal bridge to it is stated here).
-/

namespace PhysProof.Awareness

open PhysProof.Axioms (reducedPlanckJouleSeconds reducedPlanckJouleSeconds_pos)

/-! ## Exact SI constants -/

/-- Speed of light in vacuum, `c = 299 792 458 m/s`, **exact**: the metre has been
    defined from it since 1983, retained in the 2019 SI. Not a measurement. -/
def c_SI : ℚ := 299792458

/-- Planck constant, `h = 6.626 070 15 × 10⁻³⁴ J·s`, **exact** by the 2019 SI
    redefinition. Not a measurement. -/
def h_SI : ℚ := 662607015 / 10 ^ 42

/-- The in-tree reduced Planck constant (`PhysProof.Axioms.reducedPlanckJouleSeconds`,
    used by the Margolus-Levitin module) is exactly `h_SI / (2π)`. This module uses
    that constant as `ħ`, so no rounded decimal `ħ` enters. -/
theorem reducedPlanckJouleSeconds_eq_h_SI :
    reducedPlanckJouleSeconds = (h_SI : ℝ) / (2 * Real.pi) := by
  unfold reducedPlanckJouleSeconds h_SI
  norm_num

/-! ## The real Bekenstein coefficient -/

/-- **The real Bekenstein capacity coefficient** `2πc/(ħ ln 2)` in bit·kg⁻¹·m⁻¹:
    Bekenstein's entropy bound `S ≤ 2πkRE/(ħc)` with `E = Mc²`, divided by
    `k ln 2` to count bits, is `coefficient · M · R`. Built from exact `c`, the
    in-tree `ħ = h/(2π)`, and `Real.log 2`. -/
noncomputable def bekensteinCoefReal : ℝ :=
  2 * Real.pi * (c_SI : ℝ) / (reducedPlanckJouleSeconds * Real.log 2)

/-- **Closed form.** With `ħ = h/(2π)`, `2πc/(ħ ln 2) = 4π²c/(h ln 2)`. -/
theorem bekensteinCoefReal_eq :
    bekensteinCoefReal = 4 * Real.pi ^ 2 * (c_SI : ℝ) / ((h_SI : ℝ) * Real.log 2) := by
  rw [bekensteinCoefReal, reducedPlanckJouleSeconds_eq_h_SI]
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have hl : Real.log 2 ≠ 0 := (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne'
  have hh : (h_SI : ℝ) ≠ 0 := by norm_num [h_SI]
  field_simp
  ring

/-- **The Bekenstein formula in bits is the coefficient times `M · R`**, for every
    real `R` and `M` (no sign hypotheses: this is an identity of real expressions):
    `2π·R·(M c²)/(ħ c ln 2) = (2πc/(ħ ln 2)) · M · R`. -/
theorem bekenstein_bits_eq_coef (R M : ℝ) :
    2 * Real.pi * R * (M * (c_SI : ℝ) ^ 2)
        / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2)
      = bekensteinCoefReal * M * R := by
  unfold bekensteinCoefReal
  have hc : (c_SI : ℝ) ≠ 0 := by norm_num [c_SI]
  have hl : Real.log 2 ≠ 0 := (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne'
  have hb : reducedPlanckJouleSeconds ≠ 0 := reducedPlanckJouleSeconds_pos.ne'
  field_simp

/-- **Lower numeric bracket**: `2.5767 × 10⁴³ < 2πc/(ħ ln 2)`. From `3.1415 < π`
    (`Real.pi_gt_d4`) and `ln 2 < 0.6931471808` (`Real.log_two_lt_d9`). -/
theorem bekensteinCoefReal_gt : (25767 * 10 ^ 39 : ℝ) < bekensteinCoefReal := by
  rw [bekensteinCoefReal_eq]
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hh : (0 : ℝ) < (h_SI : ℝ) := by norm_num [h_SI]
  rw [lt_div_iff₀ (mul_pos hh hl0)]
  have hl := Real.log_two_lt_d9
  have hpi2 : (3.1415 : ℝ) ^ 2 < Real.pi ^ 2 := by
    have := Real.pi_gt_d4
    nlinarith
  simp only [c_SI, h_SI]
  push_cast
  nlinarith

/-- **Upper numeric bracket**: `2πc/(ħ ln 2) < 2.577 × 10⁴³`. From `π < 3.141593`
    (`Real.pi_lt_d6`) and `0.6931471803 < ln 2` (`Real.log_two_gt_d9`). Together
    with `bekensteinCoefReal_gt` this is the kernel form of the docstring value
    "≈ 2.577 × 10⁴³" on `bekensteinCoef_lb_bits_per_kg_m`. -/
theorem bekensteinCoefReal_lt : bekensteinCoefReal < (2577 * 10 ^ 40 : ℝ) := by
  rw [bekensteinCoefReal_eq]
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hh : (0 : ℝ) < (h_SI : ℝ) := by norm_num [h_SI]
  rw [div_lt_iff₀ (mul_pos hh hl0)]
  have hl := Real.log_two_gt_d9
  have hpi2 : Real.pi ^ 2 < (3.141593 : ℝ) ^ 2 := by
    have := Real.pi_lt_d6
    have := Real.pi_pos
    nlinarith
  simp only [c_SI, h_SI]
  push_cast
  nlinarith

/-- **The stored coefficient is a lower bracket of the real one**:
    `(2.5 × 10⁴³ : ℝ) ≤ 2πc/(ħ ln 2)`, with exact SI `c`, `ħ = h/(2π)` and exact
    SI `h`. This is the fact the docstring of `bekensteinCoef_lb_bits_per_kg_m`
    asserted; it is now a theorem. -/
theorem bekensteinCoef_lb_le_real :
    ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) ≤ bekensteinCoefReal := by
  have h := bekensteinCoefReal_gt
  have he : ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) = 25 * 10 ^ 42 := by
    norm_num [bekensteinCoef_lb_bits_per_kg_m]
  rw [he]
  linarith

/-- **The bracket gives away under 3.1%**: the real coefficient is below
    `1.031 ×` the stored value (`2.577 × 10⁴³ < 2.5775 × 10⁴³`). -/
theorem bekensteinCoefReal_lt_lb_mul :
    bekensteinCoefReal < ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) * (1031 / 1000) := by
  have h := bekensteinCoefReal_lt
  have he : ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) = 25 * 10 ^ 42 := by
    norm_num [bekensteinCoef_lb_bits_per_kg_m]
  rw [he]
  linarith

/-! ## The real-valued Bekenstein bound -/

/-- **Real-form corollary (Bekenstein half).** `WithinBekenstein T` — positive
    radius, positive mass, and `storedBits ≤ 2.5×10⁴³ · M · R` over ℚ — implies
    the Bekenstein bound in bits with `E = Mc²` and exact SI constants:
    `storedBits ≤ 2π·R·(M c²)/(ħ c ln 2)`.

    The proof uses the hypotheses `0 < R` and `0 < M` carried by
    `WithinBekenstein` to get `M · R ≥ 0`, so raising the coefficient to its real
    value raises the right-hand side. `M · R ≥ 0` is exactly what the lift needs
    (`real_lift_iff`), and the sign hypotheses are not the only route to it: for a
    nonnegative bit count the rational inequality already forces it
    (`ThermoAccounting.real_bound_of_nonneg_storedBits`). The sign hypotheses
    therefore exclude only sign-degenerate dossiers; the counterexample in
    `real_bound_false_without_sign_hypotheses` has a negative bit count. The
    theorem says the declared numbers fit under Bekenstein's formula; it does not
    prove that physics obeys that formula. -/
theorem WithinBekenstein.real_bound {P : PhysicalSystem} {T : ThermoAccounting P}
    (h : WithinBekenstein T) :
    (T.storedBits : ℝ) ≤ 2 * Real.pi * (T.radius_m : ℝ) * ((T.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
        / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2) := by
  rw [bekenstein_bits_eq_coef]
  have hq : ((T.storedBits : ℚ) : ℝ) ≤ ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ)
      * ((T.mass_kg : ℚ) : ℝ) * ((T.radius_m : ℚ) : ℝ) := by
    exact_mod_cast h.2.2
  have hR : (0 : ℝ) < ((T.radius_m : ℚ) : ℝ) := by exact_mod_cast h.1
  have hM : (0 : ℝ) < ((T.mass_kg : ℚ) : ℝ) := by exact_mod_cast h.2.1
  have hMR : (0 : ℝ) ≤ ((T.mass_kg : ℚ) : ℝ) * ((T.radius_m : ℚ) : ℝ) := (mul_pos hM hR).le
  have hc := mul_le_mul_of_nonneg_right bekensteinCoef_lb_le_real hMR
  calc ((T.storedBits : ℚ) : ℝ)
      ≤ ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) * ((T.mass_kg : ℚ) : ℝ)
          * ((T.radius_m : ℚ) : ℝ) := hq
    _ = ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ)
          * (((T.mass_kg : ℚ) : ℝ) * ((T.radius_m : ℚ) : ℝ)) := by ring
    _ ≤ bekensteinCoefReal * (((T.mass_kg : ℚ) : ℝ) * ((T.radius_m : ℚ) : ℝ)) := hc
    _ = bekensteinCoefReal * ((T.mass_kg : ℚ) : ℝ) * ((T.radius_m : ℚ) : ℝ) := by ring

/-- **The 295 K dossier fits under the real Bekenstein bound**: `bfThermo`'s
    declared `10¹²` bits in its declared 1 kg, 0.1 m enclosure satisfy
    `10¹² ≤ 2π·0.1·(1·c²)/(ħ c ln 2)` (the right side is about `2.58 × 10⁴²`).
    Obtained from `bfThermo_bekenstein` through `WithinBekenstein.real_bound`.
    The declared numbers are Thermo.lean's design commitments; the kernel does
    not check them against a physical device. -/
theorem bfThermo_bekenstein_real :
    (10 : ℝ) ^ 12 ≤ 2 * Real.pi * (1 / 10) * (1 * (c_SI : ℝ) ^ 2)
        / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2) := by
  have h := WithinBekenstein.real_bound bfThermo_bekenstein
  have e1 : ((bfThermo.storedBits : ℚ) : ℝ) = (10 : ℝ) ^ 12 := by norm_num [bfThermo]
  have e2 : ((bfThermo.radius_m : ℚ) : ℝ) = 1 / 10 := by norm_num [bfThermo]
  have e3 : ((bfThermo.mass_kg : ℚ) : ℝ) = 1 := by norm_num [bfThermo]
  rw [e1, e2, e3] at h
  exact h

/-! ## What the lift needs: `M · R ≥ 0`, and nothing more -/

/-- **The exact condition for the lift.** For fixed rationals `M` and `R`, the
    rational check `s ≤ 2.5×10⁴³ · M · R` implies the real one
    `s ≤ (2πc/(ħ ln 2)) · M · R` for **every** rational bit count `s` if and only if
    `M · R ≥ 0`. Forward direction: if `M · R < 0`, the bit count
    `s = 2.5×10⁴³ · M · R` passes the rational check and fails the real one,
    because the real coefficient is strictly larger than the stored one. Backward
    direction: with `M · R ≥ 0`, raising the coefficient raises the right side.
    So `0 < M ∧ 0 < R` (carried by `WithinBekenstein`) is one sufficient route to
    the lift, not a necessary one. -/
theorem real_lift_iff (M R : ℚ) :
    (∀ s : ℚ, s ≤ bekensteinCoef_lb_bits_per_kg_m * M * R →
        (s : ℝ) ≤ bekensteinCoefReal * (M : ℝ) * (R : ℝ)) ↔ 0 ≤ M * R := by
  have hlb := bekensteinCoef_lb_le_real
  have hgt := bekensteinCoefReal_gt
  have he : ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) = 25 * 10 ^ 42 := by
    norm_num [bekensteinCoef_lb_bits_per_kg_m]
  constructor
  · intro hall
    by_contra hneg
    have hneg' : M * R < 0 := lt_of_not_ge hneg
    have hMR : (M : ℝ) * (R : ℝ) < 0 := by exact_mod_cast hneg'
    have h := hall (bekensteinCoef_lb_bits_per_kg_m * M * R) le_rfl
    push_cast at h
    rw [he] at h
    nlinarith [mul_pos (sub_pos.mpr hgt) (neg_pos.mpr hMR)]
  · intro hMR s hs
    have hMR' : (0 : ℝ) ≤ (M : ℝ) * (R : ℝ) := by exact_mod_cast hMR
    have hq : (s : ℝ) ≤ ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) * (M : ℝ) * (R : ℝ) := by
      exact_mod_cast hs
    have hc := mul_le_mul_of_nonneg_right hlb hMR'
    calc (s : ℝ) ≤ ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) * (M : ℝ) * (R : ℝ) := hq
      _ = ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) * ((M : ℝ) * (R : ℝ)) := by ring
      _ ≤ bekensteinCoefReal * ((M : ℝ) * (R : ℝ)) := hc
      _ = bekensteinCoefReal * (M : ℝ) * (R : ℝ) := by ring

/-- **A nonnegative bit count needs no sign hypotheses on `M` and `R`.** For
    rationals `s, M, R` with `0 ≤ s`, the rational check `s ≤ 2.5×10⁴³ · M · R`
    implies the real one `s ≤ (2πc/(ħ ln 2)) · M · R`. The stored coefficient is
    positive, so `0 ≤ s ≤ 2.5×10⁴³ · M · R` already forces `M · R ≥ 0`, and
    `real_lift_iff` finishes. -/
theorem real_bound_of_nonneg_bits (s M R : ℚ) (hs : 0 ≤ s)
    (h : s ≤ bekensteinCoef_lb_bits_per_kg_m * M * R) :
    (s : ℝ) ≤ bekensteinCoefReal * (M : ℝ) * (R : ℝ) := by
  have hMR : 0 ≤ M * R := by
    have h' : s ≤ 25 * 10 ^ 42 * (M * R) := by
      rw [← mul_assoc]; simpa [bekensteinCoef_lb_bits_per_kg_m] using h
    by_contra hneg
    have hneg' : M * R < 0 := lt_of_not_ge hneg
    linarith
  exact (real_lift_iff M R).mpr hMR s h

/-- **Dossier form of the nonnegative-bits lift.** A `ThermoAccounting` whose
    declared bit count is nonnegative and fits under the stored bracket,
    `0 ≤ storedBits ≤ 2.5×10⁴³ · M · R`, satisfies the real Bekenstein bound in
    bits, `storedBits ≤ 2π·R·(M c²)/(ħ c ln 2)`, with no hypothesis on the signs
    of `M` or `R`. Compare `WithinBekenstein.real_bound`, which reaches the same
    conclusion from `0 < R ∧ 0 < M` instead of `0 ≤ storedBits`. -/
theorem ThermoAccounting.real_bound_of_nonneg_storedBits {P : PhysicalSystem}
    {T : ThermoAccounting P} (hs : 0 ≤ T.storedBits)
    (h : T.storedBits ≤ bekensteinCoef_lb_bits_per_kg_m * T.mass_kg * T.radius_m) :
    (T.storedBits : ℝ) ≤ 2 * Real.pi * (T.radius_m : ℝ) * ((T.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
        / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2) := by
  rw [bekenstein_bits_eq_coef]
  exact real_bound_of_nonneg_bits _ _ _ hs h

/-! ## Negative controls -/

/-- **Control: the bracket direction matters.** A coefficient rounded *up* to
    `2.6 × 10⁴³` is not a lower bracket of `2πc/(ħ ln 2)`, so storing it would
    have broken `bekensteinCoef_lb_le_real` and the real-form lift. -/
theorem bekensteinCoef_roundedUp_not_lb :
    ¬ ((26 * 10 ^ 42 : ℝ) ≤ bekensteinCoefReal) := by
  have h := bekensteinCoefReal_lt
  intro h'
  linarith

/-- **Control: the lift is false with no sign hypothesis at all.** The variant of
    `WithinBekenstein.real_bound` that drops `0 < M` and `0 < R` **and** allows a
    negative bit count is false. One counterexample: `M = -1`, `R = 1`,
    `storedBits = -2.55 × 10⁴³` satisfies the rational inequality
    (`-2.55 × 10⁴³ ≤ -2.5 × 10⁴³`) but not the real one (the real right side is
    below `-2.5767 × 10⁴³`).

    The counterexample needs `storedBits < 0`: by `real_bound_of_nonneg_bits`, a
    nonnegative bit count lifts with no sign hypotheses on `M` or `R`. So the
    positivity of `M` and `R` in `WithinBekenstein` rules out only sign-degenerate
    dossiers (negative bits with `M · R < 0`); `real_lift_iff` gives the exact
    condition, `M · R ≥ 0`. -/
theorem real_bound_false_without_sign_hypotheses :
    ¬ ∀ s M R : ℚ, s ≤ bekensteinCoef_lb_bits_per_kg_m * M * R →
        (s : ℝ) ≤ bekensteinCoefReal * (M : ℝ) * (R : ℝ) := by
  intro hall
  have h := hall (-(255 * 10 ^ 41)) (-1) 1
    (by norm_num [bekensteinCoef_lb_bits_per_kg_m])
  have hgt := bekensteinCoefReal_gt
  push_cast at h
  linarith

/-- A dossier claiming `3 × 10⁴²` stored bits in the 1 kg, 0.1 m enclosure:
    above the real Bekenstein bound (about `2.58 × 10⁴²` bits). -/
def superBekensteinAccounting : ThermoAccounting bfSubstrate where
  temperature_K := 295
  energyPerErasure_J := 1 / 10 ^ 15
  erasuresPerStep := 1
  storedBits := 3 * 10 ^ 42
  radius_m := 1 / 10
  mass_kg := 1
  temp_matches := by norm_num [bfSubstrate]

/-- **Control: the real bound has teeth.** `superBekensteinAccounting` violates
    `storedBits ≤ 2π·R·(M c²)/(ħ c ln 2)`, using `bekensteinCoefReal_lt`. -/
theorem superBekenstein_fails_real :
    ¬ ((superBekensteinAccounting.storedBits : ℝ) ≤
        2 * Real.pi * (superBekensteinAccounting.radius_m : ℝ)
          * ((superBekensteinAccounting.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
          / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2)) := by
  rw [bekenstein_bits_eq_coef]
  have h := bekensteinCoefReal_lt
  have e1 : ((superBekensteinAccounting.storedBits : ℚ) : ℝ) = 3 * 10 ^ 42 := by
    norm_num [superBekensteinAccounting]
  have e2 : ((superBekensteinAccounting.radius_m : ℚ) : ℝ) = 1 / 10 := by
    norm_num [superBekensteinAccounting]
  have e3 : ((superBekensteinAccounting.mass_kg : ℚ) : ℝ) = 1 := by
    norm_num [superBekensteinAccounting]
  rw [e1, e2, e3]
  intro h'
  linarith

/-- A dossier claiming `2.575 × 10⁴²` stored bits in the 1 kg, 0.1 m enclosure:
    inside the 3% slack band between the stored bracket (`2.5 × 10⁴²` bits) and
    the real bound (above `2.5767 × 10⁴²` bits). -/
def slackBandAccounting : ThermoAccounting bfSubstrate where
  temperature_K := 295
  energyPerErasure_J := 1 / 10 ^ 15
  erasuresPerStep := 1
  storedBits := 2575 * 10 ^ 39
  radius_m := 1 / 10
  mass_kg := 1
  temp_matches := by norm_num [bfSubstrate]

/-- **Control: the implication is one-way.** `slackBandAccounting` satisfies the
    real Bekenstein bound but fails `WithinBekenstein`, so the converse of
    `WithinBekenstein.real_bound` is false (shown on this one dossier). The bracket
    is conservative: it rejects some claims that satisfy the real bound (this one),
    and by `WithinBekenstein.real_bound` it accepts no claim above the real bound. -/
theorem slackBand_real_not_bracket :
    ((slackBandAccounting.storedBits : ℝ) ≤
        2 * Real.pi * (slackBandAccounting.radius_m : ℝ)
          * ((slackBandAccounting.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
          / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2)) ∧
      ¬ WithinBekenstein slackBandAccounting := by
  refine ⟨?_, ?_⟩
  · rw [bekenstein_bits_eq_coef]
    have h := bekensteinCoefReal_gt
    have e1 : ((slackBandAccounting.storedBits : ℚ) : ℝ) = 2575 * 10 ^ 39 := by
      norm_num [slackBandAccounting]
    have e2 : ((slackBandAccounting.radius_m : ℚ) : ℝ) = 1 / 10 := by
      norm_num [slackBandAccounting]
    have e3 : ((slackBandAccounting.mass_kg : ℚ) : ℝ) = 1 := by
      norm_num [slackBandAccounting]
    rw [e1, e2, e3]
    linarith
  · rintro ⟨-, -, h⟩
    rw [show slackBandAccounting.storedBits = 2575 * 10 ^ 39 from rfl,
      show slackBandAccounting.mass_kg = 1 from rfl,
      show slackBandAccounting.radius_m = 1 / 10 from rfl] at h
    norm_num [bekensteinCoef_lb_bits_per_kg_m] at h

-- Inline probes (CLAUDE.md Core Principle 6).
#check bekensteinCoef_lb_le_real
#check WithinBekenstein.real_bound bfThermo_bekenstein
#check bfThermo_bekenstein_real
example : ((bekensteinCoef_lb_bits_per_kg_m : ℚ) : ℝ) < bekensteinCoefReal :=
  lt_of_lt_of_le (by norm_num [bekensteinCoef_lb_bits_per_kg_m]) bekensteinCoefReal_gt.le
example : (h_SI : ℝ) = 662607015 / 10 ^ 42 := by norm_num [h_SI]
-- The π bracket's precision is load-bearing: Mathlib's coarse `3 < π` yields only
-- `4·3²·c/(h·0.6931471808) ≈ 2.35 × 10⁴³`, below the stored `2.5 × 10⁴³`, so it
-- cannot certify `bekensteinCoef_lb_le_real`; a lower bracket `3.0944 < π` would
-- (second example: `2.5 × 10⁴³ ≤ 4·3.0944²·c/(h·0.6931471808)`), so one decimal,
-- `3.1 < π`, already suffices (third example, `≈ 2.509 × 10⁴³`). The two-sided
-- bracket `(2.5767 × 10⁴³, 2.577 × 10⁴³)` is what needs `3.1415 < π < 3.141593`.
example : 4 * 3 ^ 2 * c_SI / (h_SI * ln2_ub) < bekensteinCoef_lb_bits_per_kg_m := by
  norm_num [c_SI, h_SI, ln2_ub, bekensteinCoef_lb_bits_per_kg_m]
example : bekensteinCoef_lb_bits_per_kg_m ≤ 4 * (30944 / 10000) ^ 2 * c_SI / (h_SI * ln2_ub) := by
  norm_num [c_SI, h_SI, ln2_ub, bekensteinCoef_lb_bits_per_kg_m]
example : bekensteinCoef_lb_bits_per_kg_m ≤ 4 * (31 / 10) ^ 2 * c_SI / (h_SI * ln2_ub) := by
  norm_num [c_SI, h_SI, ln2_ub, bekensteinCoef_lb_bits_per_kg_m]
-- The sign-free lift applies to the 295 K dossier too (10¹² ≥ 0 bits).
example : (bfThermo.storedBits : ℝ) ≤ 2 * Real.pi * (bfThermo.radius_m : ℝ)
    * ((bfThermo.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
    / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2) :=
  ThermoAccounting.real_bound_of_nonneg_storedBits (by norm_num [bfThermo])
    bfThermo_bekenstein.2.2
-- At `M · R = 0` the lift holds for every bit count (the boundary case of `real_lift_iff`).
example : ∀ s : ℚ, s ≤ bekensteinCoef_lb_bits_per_kg_m * 0 * 1 →
    (s : ℝ) ≤ bekensteinCoefReal * ((0 : ℚ) : ℝ) * ((1 : ℚ) : ℝ) :=
  (real_lift_iff 0 1).mpr (by norm_num)
-- The real bound applies to the rich A2 dossier through A2Rich's second conjunct.
example : (bfThermo.storedBits : ℝ) ≤ 2 * Real.pi * (bfThermo.radius_m : ℝ)
    * ((bfThermo.mass_kg : ℝ) * (c_SI : ℝ) ^ 2)
    / (reducedPlanckJouleSeconds * (c_SI : ℝ) * Real.log 2) :=
  WithinBekenstein.real_bound bfThermo_A2Rich.2

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (no native_decide anywhere in this module — full pure-kernel).
namespace PhysProof.Awareness
assert_no_sorry reducedPlanckJouleSeconds_eq_h_SI
assert_no_sorry bekensteinCoefReal_eq
assert_no_sorry bekenstein_bits_eq_coef
assert_no_sorry bekensteinCoefReal_gt
assert_no_sorry bekensteinCoefReal_lt
assert_no_sorry bekensteinCoef_lb_le_real
assert_no_sorry bekensteinCoefReal_lt_lb_mul
assert_no_sorry WithinBekenstein.real_bound
assert_no_sorry bfThermo_bekenstein_real
assert_no_sorry real_lift_iff
assert_no_sorry real_bound_of_nonneg_bits
assert_no_sorry ThermoAccounting.real_bound_of_nonneg_storedBits
assert_no_sorry bekensteinCoef_roundedUp_not_lb
assert_no_sorry real_bound_false_without_sign_hypotheses
assert_no_sorry superBekenstein_fails_real
assert_no_sorry slackBand_real_not_bracket
assert_pure_kernel reducedPlanckJouleSeconds_eq_h_SI
assert_pure_kernel bekensteinCoefReal_eq
assert_pure_kernel bekenstein_bits_eq_coef
assert_pure_kernel bekensteinCoefReal_gt
assert_pure_kernel bekensteinCoefReal_lt
assert_pure_kernel bekensteinCoef_lb_le_real
assert_pure_kernel bekensteinCoefReal_lt_lb_mul
assert_pure_kernel WithinBekenstein.real_bound
assert_pure_kernel bfThermo_bekenstein_real
assert_pure_kernel real_lift_iff
assert_pure_kernel real_bound_of_nonneg_bits
assert_pure_kernel ThermoAccounting.real_bound_of_nonneg_storedBits
assert_pure_kernel bekensteinCoef_roundedUp_not_lb
assert_pure_kernel real_bound_false_without_sign_hypotheses
assert_pure_kernel superBekenstein_fails_real
assert_pure_kernel slackBand_real_not_bracket
end PhysProof.Awareness
-- ============================================================

#print axioms PhysProof.Awareness.reducedPlanckJouleSeconds_eq_h_SI
#print axioms PhysProof.Awareness.bekensteinCoefReal_eq
#print axioms PhysProof.Awareness.bekenstein_bits_eq_coef
#print axioms PhysProof.Awareness.bekensteinCoefReal_gt
#print axioms PhysProof.Awareness.bekensteinCoefReal_lt
#print axioms PhysProof.Awareness.bekensteinCoef_lb_le_real
#print axioms PhysProof.Awareness.bekensteinCoefReal_lt_lb_mul
#print axioms PhysProof.Awareness.WithinBekenstein.real_bound
#print axioms PhysProof.Awareness.bfThermo_bekenstein_real
#print axioms PhysProof.Awareness.real_lift_iff
#print axioms PhysProof.Awareness.real_bound_of_nonneg_bits
#print axioms PhysProof.Awareness.ThermoAccounting.real_bound_of_nonneg_storedBits
#print axioms PhysProof.Awareness.bekensteinCoef_roundedUp_not_lb
#print axioms PhysProof.Awareness.real_bound_false_without_sign_hypotheses
#print axioms PhysProof.Awareness.superBekenstein_fails_real
#print axioms PhysProof.Awareness.slackBand_real_not_bracket
