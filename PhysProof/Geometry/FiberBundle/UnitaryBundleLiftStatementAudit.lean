/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: unitarybundlelift_statement_audit_unitarybundlelift
label: The −ε²·F identification, statement-audited
phase: 4
difficulty: medium
blocks:
blockedBy:
desc: Executes the statement audit for the road-002 target claim — "rectangleHolonomy(ε,ε) = 1 − ε²·F + O(ε³)" — before any proof attempt soaks sessions (s852/s855 pattern, road-002 U1). Four obligations, all kernel-checked. (1) RUNG — with F existentially quantified the identification is EXACTLY SOLVABLE for any holonomy value at any nonzero ε, so the ∃F form says nothing; the honest rung-2 form pins F as a parameter (ConstIdentification), and rung 3 for the general connection needs the C1 structure (road-002 U2). (2) The ε³ remainder regime is what makes F WELL-DEFINED — constIdentification_F_unique proves any two F satisfying the pinned form are equal, so the identification determines F. (3) The sign choice is REAL — constF quatI quatJ ≠ its own negation, so by uniqueness at most one of the two commutator orderings can ever satisfy the identification (sign_dichotomy); and the derivative-half sign is pinned against the tower's own proved object — rampShear_firstOrderTerm computes firstOrderTerm = (S·T)•∂₂A₁ for a shear connection, POSITIVE transverse derivative of A₁. (4) The rich model constPlanar quatI quatJ is non-degenerate (curvature ≠ 0, holonomy ≠ 1, both cited), the flat instance satisfies the pinned form (satisfiability), and the demand on the tower is stated as ThirdOrderDemand — a def, deliberately unproved (that theorem is road-002 U6).
relevance: The arc's HARD ratings dissolve when the statement is found (hb 605/612); this module is the statement-finding for the −ε²·F identification, packaged as a shippable unit generating only obligations. Headline finding: the ε³ remainder rate is not decoration — it is exactly what makes the second-order coefficient unique, hence what makes the sign convention (the FIFTH independent sign choice of the arc, s881) a genuine dichotomy rather than a bookkeeping preference. The target identification itself is deliberately NOT closed here.
diffRationale: Medium — the uniqueness argument is a clean ε→0 rate separation; the value is identifying that the remainder regime carries the well-definedness, and proving both arms (gameable ∃-form, unique pinned form) rather than only the flattering one.
ref: UnitaryBundleLift.lean s865-s886 arc; LatticeLimitStatementAudit.lean (s855); RenormalizationGroupStatementAudit.lean (s852); road-2026-08-26-002 U1
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# The −ε²·F identification, statement-audited

Road-002's target claim: for a C1 planar connection,
`‖rectangleHolonomy(ε,ε) − (1 − ε²•F(0,0))‖ ≤ K·ε³` with
`F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂]`. Before that claim soaks proof attempts, this
module executes its own never-run statement questions (the s852/s855
discipline). All declarations pure kernel; the target is NOT closed here.

## The ladder

| Rung | What is quantified | Verdict |
|------|--------------------|---------|
| 1 — `∃ F` free | any `F : 𝔸` | exactly solvable at every `ε ≠ 0` for ANY holonomy value — no content (`identification_existential_gameable`) |
| 2 — `F` pinned as a parameter | `ConstIdentification a b F K` | **falsifiable**, and the ε³ rate makes `F` unique (`constIdentification_F_unique`) |
| 3 — `F` defined from the connection | needs the C1 structure | road-002 U2 (`PlanarConnectionC1`); for constants, `constF a b = a*b − b*a` is definable today |

## The two sign findings

* **Commutator half.** `constF quatI quatJ ≠ −constF quatI quatJ`, so by
  uniqueness at most ONE of the two orderings `a*b − b*a` vs `b*a − a*b` can
  satisfy the identification at the quaternion instance (`sign_dichotomy`).
  The s881 worry ("Both orderings typecheck. Only one is true") is now a
  kernel-checked dichotomy, not prose.
* **Derivative half.** For the shear connection `A₁(σ,t) = ramp(t)•c`,
  `A₂ = 0`, the tower's own proved first-order object computes to
  `firstOrderTerm S T = (S·T)•c` — i.e. `+S·T•(∂₂A₁ − ∂₁A₂)` — so with
  `H ≈ 1 + firstOrderTerm + …` the derivative half of the identification
  enters as `−S·T•(∂₁A₂ − ∂₂A₁)`, CONSISTENT with the road's
  `F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂]` under `H ≈ 1 − ε²F`. The commutator half of
  that consistency (the BCH check `e^{Tb}e^{Sa}e^{−Tb}e^{−Sa} ≈ 1 + ST[b,a]
  = 1 − ST[a,b]`) is a paper computation here, NOT kernel-checked — it is
  exactly road-002 U3's exact-expansion brick.

## What is NOT done here

The identification itself (`ThirdOrderDemand`) is stated as a `def : Prop`
and deliberately carries no proof and no sorry. Proving it is road-002
U3–U6; proving it here from nothing would be impossible, and closing it
degenerately would be the fraud this audit exists to catch. -/

import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

open Set
open scoped NNReal

namespace PhysProof
namespace UnitaryBundleLift

namespace StatementAudit

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-! ## Obligation 1 — the rung ladder -/

/-- **Rung 2 — the pinned identification for a constant connection.** `F` is a
*parameter*: the claim that the constant-connection square holonomy is
`1 − ε²•F` up to a `K·ε³` remainder, on the asymptotic window `ε ∈ [0,1]`
(where `ε³ ≤ ε²`, the regime `squareBound_le` already inhabits).

For constants the closed form `rectHolonomy` (s865/s867: forced by
uniqueness, not convention) stands in for the four-edge composite, so this
Prop is statable today; the general-connection rung-3 form needs the C1
structure of road-002 U2. -/
def ConstIdentification (a b F : 𝔸) (K : ℝ) : Prop :=
  ∀ ε : ℝ, 0 ≤ ε → ε ≤ 1 →
    ‖rectHolonomy a b ε ε - (1 - (ε ^ 2) • F)‖ ≤ K * ε ^ 3

/-- **Rung 3 for constants — the defined second-order coefficient.** For a
constant connection the derivative terms of
`F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂]` vanish and `F` is the ring commutator. This is
the object the identification is ABOUT at the constant instance — defined,
not existentially quantified. -/
def constF (a b : 𝔸) : 𝔸 := a * b - b * a

/-! ## Obligation 2 — the gameability probe -/

/-- **Rung 1, executed: with `F` existentially quantified the identification
is exactly solvable — for ANY element in place of the holonomy.**

At any `ε > 0`, `F := ε⁻²•(1 − H)` gives `H = 1 − ε²•F` exactly, so the
remainder is zero and every `K ≥ 0` works. The quantifier order is the whole
finding: an `∃ F` identification constrains nothing about the holonomy, the
connection, or the curvature — the same shape, one level up, as the s855
`latticeGap` rung-1 collapse. `F` must arrive pinned (rung 2) or defined
(rung 3). -/
theorem identification_existential_gameable (H : 𝔸) {ε : ℝ} (hε : 0 < ε)
    {K : ℝ} (hK : 0 ≤ K) :
    ∃ F : 𝔸, ‖H - (1 - (ε ^ 2) • F)‖ ≤ K * ε ^ 3 := by
  refine ⟨(ε ^ 2)⁻¹ • ((1 : 𝔸) - H), ?_⟩
  have hε2 : (ε : ℝ) ^ 2 ≠ 0 := by positivity
  have hsolve : (ε ^ 2) • ((ε ^ 2)⁻¹ • ((1 : 𝔸) - H)) = (1 : 𝔸) - H := by
    rw [smul_smul, mul_inv_cancel₀ hε2, one_smul]
  rw [hsolve, sub_sub_cancel, sub_self, norm_zero]
  positivity

/-! ## Obligation 3 — the remainder regime makes `F` unique, and the sign
choice is therefore real -/

/-- Any `K` witnessing the pinned identification is nonnegative (read off at
`ε = 1`). Extracted so the uniqueness proof can scale by it. -/
theorem constIdentification_K_nonneg {a b F : 𝔸} {K : ℝ}
    (h : ConstIdentification a b F K) : 0 ≤ K := by
  have h1 := h 1 zero_le_one le_rfl
  have h0 : (0 : ℝ) ≤ ‖rectHolonomy a b 1 1 - (1 - ((1 : ℝ) ^ 2) • F)‖ :=
    norm_nonneg _
  nlinarith

/-- **The ε³ remainder regime is what makes the second-order coefficient
well-defined.** If `F` and `F'` both satisfy the pinned identification (with
any constants), then `F = F'`.

The mechanism: the two remainders differ by exactly `ε²•(F − F')`, so
`ε²‖F − F'‖ ≤ (K + K')·ε³`, i.e. `‖F − F'‖ ≤ (K + K')·ε` for every
`ε ∈ (0,1]` — and a nonnegative number below every positive multiple of `ε`
is zero. An `O(ε²)` remainder would NOT separate the coefficients; the ε³
rate is precisely the content of "the second-order term IS `−F`". -/
theorem constIdentification_F_unique {a b F F' : 𝔸} {K K' : ℝ}
    (h : ConstIdentification a b F K) (h' : ConstIdentification a b F' K') :
    F = F' := by
  have hK : 0 ≤ K := constIdentification_K_nonneg h
  have hK' : 0 ≤ K' := constIdentification_K_nonneg h'
  -- the rate separation: ‖F' − F‖ ≤ (K + K')·ε on (0, 1]
  have key : ∀ ε : ℝ, 0 < ε → ε ≤ 1 → ‖F' - F‖ ≤ (K + K') * ε := by
    intro ε hε hε1
    have h1 := h ε hε.le hε1
    have h2 := h' ε hε.le hε1
    have hdiff : (ε ^ 2) • (F' - F)
        = (rectHolonomy a b ε ε - (1 - (ε ^ 2) • F'))
          - (rectHolonomy a b ε ε - (1 - (ε ^ 2) • F)) := by
      rw [smul_sub]; abel
    have hnorm : ‖(ε ^ 2) • (F' - F)‖ ≤ K' * ε ^ 3 + K * ε ^ 3 := by
      rw [hdiff]
      exact (norm_sub_le _ _).trans (add_le_add h2 h1)
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (by positivity : (0:ℝ) < ε ^ 2)]
      at hnorm
    have hε2 : (0 : ℝ) < ε ^ 2 := by positivity
    have hmul : ‖F' - F‖ * ε ^ 2 ≤ ((K + K') * ε) * ε ^ 2 := by nlinarith
    exact le_of_mul_le_mul_right hmul hε2
  -- ‖F' − F‖ ≤ δ for every δ > 0, hence ≤ 0, hence F' = F
  have hle : ‖F' - F‖ ≤ 0 := by
    refine le_of_forall_pos_le_add (fun δ hδ => ?_)
    by_cases hC : (K + K') ≤ 0
    · have := key 1 one_pos le_rfl
      nlinarith
    · push_neg at hC
      set ε : ℝ := min 1 (δ / (K + K')) with hεdef
      have hεpos : 0 < ε := lt_min one_pos (div_pos hδ hC)
      have hε1 : ε ≤ 1 := min_le_left _ _
      have hstep := key ε hεpos hε1
      have hbound : (K + K') * ε ≤ δ := by
        have hεδ : ε ≤ δ / (K + K') := min_le_right _ _
        calc (K + K') * ε ≤ (K + K') * (δ / (K + K')) :=
              mul_le_mul_of_nonneg_left hεδ hC.le
          _ = δ := by field_simp
      linarith
  exact (sub_eq_zero.mp (norm_le_zero_iff.mp hle)).symm

/-- **The commutator-half sign choice is real: the two candidate coefficients
are distinct elements.** `constF quatI quatJ = ij − ji = 2k ≠ −2k`. Rides
`quat_curvature_ne_zero` (s865) plus characteristic zero. -/
theorem constF_quat_ne_neg :
    constF quatI quatJ ≠ -constF quatI quatJ := by
  intro h
  apply quat_curvature_ne_zero
  have h2 : (2 : ℝ) • constF quatI quatJ = 0 := by
    rw [two_smul]
    calc constF quatI quatJ + constF quatI quatJ
        = constF quatI quatJ + -constF quatI quatJ := by rw [← h]
      _ = 0 := add_neg_cancel _
  have := smul_eq_zero.mp h2
  rcases this with h20 | hF0
  · norm_num at h20
  · exact hF0

/-- **The sign dichotomy, kernel-checked.** At the quaternion instance, the
two commutator orderings cannot BOTH satisfy the pinned identification, with
any constants whatsoever: uniqueness would force `constF = −constF`, refuted
above. The s881 "Both orderings typecheck. Only one is true" is now a
theorem — at most one is true; which one is road-002 U5's numeric check /
U6's identification theorem. -/
theorem sign_dichotomy :
    ¬ (∃ K K' : ℝ,
        ConstIdentification quatI quatJ (constF quatI quatJ) K
          ∧ ConstIdentification quatI quatJ (-constF quatI quatJ) K') := by
  rintro ⟨K, K', h, h'⟩
  exact constF_quat_ne_neg (constIdentification_F_unique h h')

/-! ### The derivative-half sign, pinned against the tower's own object -/

/-- **The shear connection**: `A₁(σ,t) = ramp(t)•c` with
`ramp t = max (min t 1) 0` (a bounded ramp, identity on `[0,1]`), `A₂ = 0`.
On the working window its transverse derivative is `∂₂A₁ = c`, `∂₁A₂ = 0` —
the minimal connection whose first-order term isolates the derivative half
of `F`. -/
noncomputable def rampShear (c : 𝔸) (hc : star c = -c) : PlanarConnection 𝔸 where
  A₁ := fun _ t => (max (min t 1) 0) • c
  A₂ := fun _ _ => 0
  bd := ‖c‖₊
  bd₁ := by
    intro s t
    rw [nnnorm_smul]
    apply mul_le_of_le_one_left (zero_le _)
    rw [← NNReal.coe_le_coe, coe_nnnorm, Real.norm_eq_abs, NNReal.coe_one,
      abs_of_nonneg (le_max_right _ _)]
    exact max_le (min_le_right t 1) zero_le_one
  bd₂ := by intro _ _; simp
  cont₁ := by
    have : Continuous fun p : ℝ × ℝ => (max (min p.2 1) 0) • c :=
      ((continuous_snd.min continuous_const).max continuous_const).smul
        continuous_const
    simpa [Function.uncurry] using this
  cont₂ := continuous_const
  anti₁ := by
    intro s t
    rw [star_smul, star_trivial, hc, smul_neg]
  anti₂ := by intro _ _; simp

/-- **The tower's own first-order object, computed on the shear: it is
`+(S·T)•∂₂A₁`.**

For `0 ≤ T ≤ 1` the ramp is the identity, so the transverse difference of
`A₁` across the rectangle is exactly `T•c`, and
`firstOrderTerm S T = (S·T)•c` — the transverse derivative of `A₁` entering
with the **positive** sign. Under `H ≈ 1 + firstOrderTerm + …` this fixes
the derivative half of the identification as `−S·T•(∂₁A₂ − ∂₂A₁)`,
consistent with `F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂]` in `H ≈ 1 − ε²•F`. This is a
computation against the PROVED `firstOrderTerm` (s877's object, whose sum
identity `edge_firstOrder_sum` was itself the sign-sensitive step, s881) —
not against a convention. -/
theorem rampShear_firstOrderTerm (c : 𝔸) (hc : star c = -c)
    {S T : ℝ} (hT0 : 0 ≤ T) (hT1 : T ≤ 1) :
    (rampShear c hc).firstOrderTerm S T = (S * T) • c := by
  have hrampT : max (min T 1) 0 = T := by
    rw [min_eq_left hT1, max_eq_left hT0]
  have hramp0 : max (min (0 : ℝ) 1) 0 = (0 : ℝ) := by norm_num
  simp only [PlanarConnection.firstOrderTerm, rampShear, hrampT, hramp0,
    zero_smul, sub_zero, sub_self]
  rw [intervalIntegral.integral_const, intervalIntegral.integral_zero,
    sub_zero, sub_zero, smul_smul]

/-! ## Obligation 4 — the rich model, the satisfiability arm, and the demand -/

/-- **The rich model is non-degenerate** (obligation 4's model-instantiation
half, both facts already kernel-checked upstream and re-stated here as the
audit's named members): the constant quaternion connection has nonzero
curvature coefficient and holonomy ≠ 1 at the quarter turn. -/
theorem richModel_nondegenerate :
    constF quatI quatJ ≠ 0
      ∧ rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) ≠ 1 :=
  ⟨quat_curvature_ne_zero, rectHolonomy_quatI_quatJ_ne_one⟩

/-- **The satisfiability arm: the flat instance satisfies the pinned
identification** with `F = 0`, `K = 0` — commuting constants have holonomy
exactly `1` (s865), so the remainder is identically zero. The Prop is not
self-contradictory; what is open is the CURVED instance. -/
theorem constIdentification_flat {a b : 𝔸} (h : Commute a b) :
    ConstIdentification a b 0 0 := by
  intro ε hε0 hε1
  rw [rectHolonomy_eq_one_of_commute h, smul_zero, sub_zero, sub_self,
    norm_zero, zero_mul]

/-- **The demand on the tower, stated.** The identification at the rich model
with the DEFINED coefficient — road-002's summit for the constant family.
A `def : Prop`, deliberately carrying no proof and no `sorry`: proving it
needs the exact second-order expansion (U3) and the one-order-deeper
remainder (U6), and by `constIdentification_F_unique` proving it would also
settle the sign for good. The existing `squareBound` tower is an `O(ε²)`
MAGNITUDE bound (‖H − 1‖ ≤ K·ε²) and cannot serve as this ε³ remainder — the
regime gap is the road's remaining mathematics, not bookkeeping. -/
def ThirdOrderDemand : Prop :=
  ∃ K : ℝ, ConstIdentification quatI quatJ (constF quatI quatJ) K

/-- **The one exact instance is outside the asymptotic window** — s886's
finding, carried into the audit: the quaternion square with the exact answer
`−1` has side `π/2 > 1`, so no comparison between the exact value and any
`ε ≤ 1` estimate exists yet. The in-range numeric check is road-002 U5. -/
theorem regime_excludes_exact_instance :
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) = -1
      ∧ (1 : ℝ) < Real.pi / 2 :=
  quatSquare_exact_but_out_of_range

/-! ## The audit in one statement -/

/-- **Summary.** (1) the ∃F form is gameable (shown at `H := 1`, `ε := 1/2`,
`K := 1`); (2) the sign dichotomy the ε³-rate uniqueness implies at the rich
model; (3) the rich model is non-degenerate; (4) the flat arm is satisfiable
(the commuting pair `(1,1)` with `F = 0`, `K = 0`). -/
theorem statement_audit_summary :
    (∃ F : Quaternion ℝ, ‖(1 : Quaternion ℝ) - (1 - (((1:ℝ)/2) ^ 2) • F)‖
        ≤ 1 * ((1:ℝ)/2) ^ 3)
      ∧ (¬ ∃ K K' : ℝ,
          ConstIdentification quatI quatJ (constF quatI quatJ) K
            ∧ ConstIdentification quatI quatJ (-constF quatI quatJ) K')
      ∧ (constF quatI quatJ ≠ 0)
      ∧ ConstIdentification (1 : Quaternion ℝ) 1 0 0 :=
  ⟨identification_existential_gameable (1 : Quaternion ℝ) (by norm_num)
      (by norm_num),
    sign_dichotomy, quat_curvature_ne_zero,
    constIdentification_flat (Commute.refl 1)⟩

-- Type-check verification (Core Principle 6)
#check @ConstIdentification
#check @constF
#check @identification_existential_gameable
#check @constIdentification_F_unique
#check @constF_quat_ne_neg
#check @sign_dichotomy
#check @rampShear
#check @rampShear_firstOrderTerm
#check @richModel_nondegenerate
#check @constIdentification_flat
#check @ThirdOrderDemand
#check @regime_excludes_exact_instance

-- Inline probe (Core Principle 6): the ramp really is the identity on the
-- working window and zero at the origin.
example : max (min (0.7 : ℝ) 1) 0 = 0.7 := by norm_num
example : max (min (0 : ℝ) 1) 0 = 0 := by norm_num

end StatementAudit

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift
assert_no_sorry StatementAudit.identification_existential_gameable
assert_no_sorry StatementAudit.constIdentification_F_unique
assert_no_sorry StatementAudit.sign_dichotomy
assert_no_sorry StatementAudit.rampShear_firstOrderTerm
assert_no_sorry StatementAudit.constIdentification_flat
assert_no_sorry StatementAudit.statement_audit_summary
end PhysProof.UnitaryBundleLift
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the audit rides Mathlib analysis plus the s865-s886
-- arc — no project axiom, no sorry, no native_decide.
namespace PhysProof.UnitaryBundleLift.StatementAudit
assert_pure_kernel identification_existential_gameable
assert_pure_kernel constIdentification_F_unique
assert_pure_kernel sign_dichotomy
assert_pure_kernel rampShear_firstOrderTerm
assert_pure_kernel constIdentification_flat
assert_pure_kernel statement_audit_summary
end PhysProof.UnitaryBundleLift.StatementAudit
-- ============================================================
