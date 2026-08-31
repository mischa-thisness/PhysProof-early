/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: holonomy_identification
label: The −ε²·F identification for the constant connection
phase: 2
difficulty: hard
blocks:
blockedBy: unitary_bundle_lift_statement_audit, planar_connection_c1
desc: road-002 U6a — the identification theorem, proved. For a constant planar connection the rectangle holonomy satisfies ‖rectHolonomy a b ε ε − (1 − ε²•(a*b − b*a))‖ ≤ K·ε³ on ε ∈ [0,1] with K an EXPLICIT function of ‖1‖ and the component bound, so ThirdOrderDemand — the def : Prop the s888 statement audit deliberately left unproved — is now a theorem. Because constIdentification_F_unique makes the coefficient unique, this also DECIDES the open half of sign_dichotomy: the ordering a*b − b*a is the true one and its negation is refuted. The route is the exact commutator identity H − 1 = (e^X e^Y − e^Y e^X)·e^(−X)·e^(−Y), which needs only the FIRST-order exponential remainder — no BCH, no second-order Taylor bound — and that remainder is itself derived in-house from the road's own transport tower (norm_transport_sub_first_order_le at window 1) rather than from Mathlib, which has no such bound for NormedSpace.exp.
relevance: road-002's summit for the constant family, and the object CLAUDE.md Next Priority #1 names. The commutator half of F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂] is now pinned by a proved theorem rather than conjectured; with U4's derivative extraction (the ∂ half) both halves of the field strength are extracted from proved objects. It is also the plaquette bridge: rectHolonomy IS the lattice plaquette-holonomy shape, and 1 − ε²F is where the Wilson action's a² comes from.
diffRationale: Hard — the mathematics is an exact algebraic identity plus a first-order remainder, but the identity had to be found (the naive route is BCH, which the tree has no machinery for) and the exponential remainder had to be built in-house.
ref: road-2026-08-26-002 U6; UnitaryBundleLiftStatementAudit.lean (s888 U1); SecondOrderExpansion.lean (s888 U3); UnitaryBundleLift.lean norm_transport_sub_first_order_le (s876)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The `−ε²·F` identification, proved for the constant family

The s888 statement audit stated `ThirdOrderDemand` as a `def : Prop`
carrying no proof and no `sorry`, and named what closing it would need.
This module closes it.

## The route

The obvious route is Baker–Campbell–Hausdorff, and the tree has no BCH.
The route taken instead is an **exact** identity. Writing
`X = T•b`, `Y = S•a` and `H = e^X e^Y e^(−X) e^(−Y)`,

    H − 1 = (e^X e^Y − e^Y e^X) · (e^(−X) e^(−Y))

holds with no approximation at all — the second product collapses to `1`
because `e^Y e^X e^(−X) e^(−Y) = e^Y e^(−Y) = 1`. The left factor is a
*difference of two orderings of the same product*, in which everything
symmetric in `X` and `Y` cancels before any estimate is made. Expanding
each exponential only to **first** order, `e^X = 1 + X + U`, gives

    e^X e^Y − e^Y e^X − ⁅X,Y⁆ = (X·V − Y·U) + (U·Y − V·X) + (U·V − V·U)

exactly (`prod_swap_sub_bracket`), and every term on the right carries at
least three factors of size `O(ε)`. So the whole identification needs the
first-order exponential remainder and nothing deeper.

## The remainder is in-house

Mathlib has no bound on `‖NormedSpace.exp x − 1 − x‖`. The road's own
transport tower does: `norm_transport_sub_first_order_le` (s876) bounds a
transport against its first-order model, and for a *constant* coefficient
the transport IS the exponential (`transport_const_eq_exp`, s867). Reading
that theorem at window `T = 1` with coefficient `−x` gives

    ‖exp x − (1 + x)‖ ≤ ‖x‖² · (‖1‖ · exp ‖x‖)

— the charter posture applied to a small gap: build it here, from what the
road already proved.

## What U3 turned out not to be for

The road priced U6 as U3's exact four-factor expansion
(`mul4_second_order_exact`, s888) carried one order deeper. **This module
imports nothing from U3 and uses nothing from it.** The constant case does
not need a four-factor expansion at all, because the exact identity above
reduces it to a *two*-factor ordering difference before any expansion
happens. The first draft of this module imported `SecondOrderExpansion`
anyway — as a path to `StatementAudit` — which would have left a
dependency edge in the import graph and a `blockedBy` line in the
dashboard both asserting a consumption that does not exist. Both were
corrected to name what is actually consumed.

U3 is not wasted: the general C1 case (§7) has no exact identity available,
because its four edges are transports rather than exponentials, and there
the four-factor expansion is the route. U3 is a prerequisite of U6b, not of
U6a — which is a fact about the road's pricing that only executing it could
have shown.

## What it decides

`constIdentification_F_unique` (s888) proves the `ε³` rate makes the
coefficient unique, and `sign_dichotomy` turns that into: **at most one**
of `a*b − b*a` and its negation can satisfy the identification. Which one
was open. The theorem below exhibits the first, so
`identification_sign_resolved` refutes the second — the fifth independent
sign choice of this arc, now settled by a proof rather than a convention.
-/

import PhysProof.Geometry.FiberBundle.UnitaryBundleLiftStatementAudit
import PhysProof.Geometry.FiberBundle.PlanarConnectionC1
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace Identification

open Set

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-! ## §1 — the exponential's first-order remainder, built in-house

Mathlib bounds `Real.exp` and `Complex.exp` near `0` but carries no
remainder bound for the Banach-algebra `NormedSpace.exp`. The road's own
transport tower supplies all three estimates below: a constant-coefficient
transport is the exponential, so the s873/s876 transport bounds read at
window `1` with coefficient `−x` are exponential bounds. -/

/-- The constant-coefficient transport at window `1` **is** `t ↦ exp (t•x)`,
packaged as the derivative fact the transport bounds consume. -/
private theorem expCurve_hasDeriv (x : 𝔸) :
    ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt (fun u : ℝ => NormedSpace.exp (-(u • (-x))))
        (-((-x) * NormedSpace.exp (-(t • (-x))))) (Icc (0 : ℝ) 1) t :=
  hasDerivWithinAt_exp_neg_smul (-x) 1

private theorem expCurve_start (x : 𝔸) :
    (fun u : ℝ => NormedSpace.exp (-(u • (-x)))) 0 = 1 := by simp

private theorem expCurve_coeff (x : 𝔸) :
    ∀ t ∈ Icc (0 : ℝ) 1, ‖(-x)‖ ≤ ‖x‖ := by
  intro _ _; rw [norm_neg]

/-- **Growth**: `‖exp x‖ ≤ ‖1‖ · exp ‖x‖`. Grönwall on the transport tower
(`norm_transport_le_exp`, s873), read at window `1`. -/
theorem norm_exp_le (x : 𝔸) :
    ‖NormedSpace.exp x‖ ≤ ‖(1 : 𝔸)‖ * Real.exp ‖x‖ := by
  have h := norm_transport_le_exp (T := 1) (C := ‖x‖) (A := fun _ => (-x))
    (g := fun u : ℝ => NormedSpace.exp (-(u • (-x))))
    (expCurve_coeff x) (expCurve_hasDeriv x) 1 ⟨zero_le_one, le_rfl⟩
  simp only [one_smul, neg_neg, mul_one] at h
  simpa [expCurve_start x] using h

/-- **First order, crude**: `‖exp x − 1‖ ≤ ‖x‖ · (‖1‖ · exp ‖x‖)`. -/
theorem norm_exp_sub_one_le (x : 𝔸) :
    ‖NormedSpace.exp x - 1‖ ≤ ‖x‖ * (‖(1 : 𝔸)‖ * Real.exp ‖x‖) := by
  have h := norm_transport_sub_one_le_of_coefficient (T := 1) (C := ‖x‖)
    zero_le_one (norm_nonneg x) (A := fun _ => (-x))
    (g := fun u : ℝ => NormedSpace.exp (-(u • (-x))))
    (expCurve_coeff x) (expCurve_start x) (expCurve_hasDeriv x)
  simp only [one_smul, neg_neg, mul_one] at h
  exact h

/-- **The first-order remainder** — the estimate this module is built on, and
the one Mathlib does not carry for `NormedSpace.exp`:

    ‖exp x − (1 + x)‖ ≤ ‖x‖² · (‖1‖ · exp ‖x‖).

`norm_transport_sub_first_order_le` (s876) bounds a transport against
`1 − ∫A`; at the constant coefficient `−x` on `[0,1]` the integral is `−x`
and the transport is `exp x`. -/
theorem norm_exp_sub_one_add_le (x : 𝔸) :
    ‖NormedSpace.exp x - (1 + x)‖ ≤ ‖x‖ ^ 2 * (‖(1 : 𝔸)‖ * Real.exp ‖x‖) := by
  have h := norm_transport_sub_first_order_le (T := 1) (C := ‖x‖) zero_le_one
    (norm_nonneg x) (A := fun _ => (-x))
    (g := fun u : ℝ => NormedSpace.exp (-(u • (-x))))
    continuousOn_const (expCurve_coeff x) (expCurve_start x)
    (expCurve_hasDeriv x)
  have hint : (∫ _t in (0 : ℝ)..1, (-x)) = -x := by
    rw [intervalIntegral.integral_const]; simp
  rw [hint] at h
  simp only [one_smul, neg_neg, sub_neg_eq_add, mul_one] at h
  calc ‖NormedSpace.exp x - (1 + x)‖
      ≤ ‖x‖ * (‖x‖ * (‖(1 : 𝔸)‖ * Real.exp ‖x‖)) := h
    _ = ‖x‖ ^ 2 * (‖(1 : 𝔸)‖ * Real.exp ‖x‖) := by ring

/-! ## §2 — the exact identity

No approximation here: the rectangle holonomy's deviation from `1` **is**
the ordering-difference of a two-factor product, times a unit. -/

/-- **The exact commutator identity.**

`H − 1 = (e^X e^Y − e^Y e^X) · (e^(−X) e^(−Y))` with `X = T•b`, `Y = S•a`.

The second half of the distributed product is `e^Y e^X e^(−X) e^(−Y)`,
which collapses to `1` by two applications of `exp_mul_exp_neg` — so the
whole first-order content of `H` is carried by a difference in which the
symmetric part has already cancelled. This is the step that makes the
identification reachable without Baker–Campbell–Hausdorff. -/
theorem rectHolonomy_sub_one_eq (a b : 𝔸) (S T : ℝ) :
    rectHolonomy a b S T - 1
      = (NormedSpace.exp (T • b) * NormedSpace.exp (S • a)
          - NormedSpace.exp (S • a) * NormedSpace.exp (T • b))
        * (NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a))) := by
  have hX : NormedSpace.exp (T • b) * NormedSpace.exp (-(T • b)) = 1 :=
    exp_mul_exp_neg (T • b)
  have hY : NormedSpace.exp (S • a) * NormedSpace.exp (-(S • a)) = 1 :=
    exp_mul_exp_neg (S • a)
  have hcollapse : NormedSpace.exp (S • a) * NormedSpace.exp (T • b)
      * (NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a))) = 1 := by
    calc NormedSpace.exp (S • a) * NormedSpace.exp (T • b)
          * (NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a)))
        = NormedSpace.exp (S • a)
            * (NormedSpace.exp (T • b) * NormedSpace.exp (-(T • b)))
            * NormedSpace.exp (-(S • a)) := by noncomm_ring
      _ = NormedSpace.exp (S • a) * 1 * NormedSpace.exp (-(S • a)) := by rw [hX]
      _ = 1 := by rw [mul_one]; exact hY
  rw [sub_mul, hcollapse]
  unfold rectHolonomy
  noncomm_ring

/-! ## §3 — the ordering difference, expanded to first order

An exact ring identity: substituting `e^X = 1 + X + U` and `e^Y = 1 + Y + V`
into the ordering difference, everything of order `≤ 2` cancels except the
bracket, and the six surviving terms each carry a remainder factor. -/

/-- **The expansion.** For any `X Y U V`,

    (1+X+U)(1+Y+V) − (1+Y+V)(1+X+U) − (XY − YX)
      = (X·V − Y·U) + (U·Y − V·X) + (U·V − V·U).

Instantiated with `U = exp X − (1 + X)`, every term on the right carries at
least one remainder factor, hence at least three powers of the side length. -/
theorem prod_swap_sub_bracket (X Y U V : 𝔸) :
    (1 + X + U) * (1 + Y + V) - (1 + Y + V) * (1 + X + U) - (X * Y - Y * X)
      = (X * V - Y * U) + (U * Y - V * X) + (U * V - V * U) := by
  noncomm_ring

/-- The remainder-substituted form: the ordering difference of the two
exponentials, minus the bracket, written in the six-term shape. -/
theorem exp_swap_sub_bracket_eq (X Y : 𝔸) :
    NormedSpace.exp X * NormedSpace.exp Y - NormedSpace.exp Y * NormedSpace.exp X
        - (X * Y - Y * X)
      = (X * (NormedSpace.exp Y - (1 + Y)) - Y * (NormedSpace.exp X - (1 + X)))
        + ((NormedSpace.exp X - (1 + X)) * Y
            - (NormedSpace.exp Y - (1 + Y)) * X)
        + ((NormedSpace.exp X - (1 + X)) * (NormedSpace.exp Y - (1 + Y))
            - (NormedSpace.exp Y - (1 + Y)) * (NormedSpace.exp X - (1 + X))) := by
  have hX : 1 + X + (NormedSpace.exp X - (1 + X)) = NormedSpace.exp X := by abel
  have hY : 1 + Y + (NormedSpace.exp Y - (1 + Y)) = NormedSpace.exp Y := by abel
  have := prod_swap_sub_bracket X Y (NormedSpace.exp X - (1 + X))
    (NormedSpace.exp Y - (1 + Y))
  rwa [hX, hY] at this

/-! ## §4 — the estimate -/

/-- The bound on the ordering difference: cubic in the common size `c`, with
`E` the exponential growth budget. -/
theorem norm_exp_swap_sub_bracket_le {X Y : 𝔸} {cX cY E : ℝ}
    (hcX : 0 ≤ cX) (hcY : 0 ≤ cY) (hXc : ‖X‖ ≤ cX) (hYc : ‖Y‖ ≤ cY)
    (hXE : ‖NormedSpace.exp X - (1 + X)‖ ≤ cX ^ 2 * E)
    (hYE : ‖NormedSpace.exp Y - (1 + Y)‖ ≤ cY ^ 2 * E) (hE : 0 ≤ E) :
    ‖NormedSpace.exp X * NormedSpace.exp Y
        - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)‖
      ≤ 2 * cX * cY * (cX + cY) * E + 2 * cX ^ 2 * cY ^ 2 * E ^ 2 := by
  set U : 𝔸 := NormedSpace.exp X - (1 + X) with hU
  set V : 𝔸 := NormedSpace.exp Y - (1 + Y) with hV
  have hX2E : 0 ≤ cX ^ 2 * E := by positivity
  have hY2E : 0 ≤ cY ^ 2 * E := by positivity
  have hmul : ∀ (p q : 𝔸) (mp mq : ℝ), ‖p‖ ≤ mp → ‖q‖ ≤ mq → 0 ≤ mq →
      ‖p * q‖ ≤ mp * mq := by
    intro p q mp mq hp hq hmq
    exact (norm_mul_le p q).trans
      (mul_le_mul hp hq (norm_nonneg q) ((norm_nonneg p).trans hp))
  have h1 : ‖X * V‖ ≤ cX * (cY ^ 2 * E) := hmul X V cX (cY ^ 2 * E) hXc hYE hY2E
  have h2 : ‖Y * U‖ ≤ cY * (cX ^ 2 * E) := hmul Y U cY (cX ^ 2 * E) hYc hXE hX2E
  have h3 : ‖U * Y‖ ≤ (cX ^ 2 * E) * cY := hmul U Y (cX ^ 2 * E) cY hXE hYc hcY
  have h4 : ‖V * X‖ ≤ (cY ^ 2 * E) * cX := hmul V X (cY ^ 2 * E) cX hYE hXc hcX
  have h5 : ‖U * V‖ ≤ (cX ^ 2 * E) * (cY ^ 2 * E) :=
    hmul U V (cX ^ 2 * E) (cY ^ 2 * E) hXE hYE hY2E
  have h6 : ‖V * U‖ ≤ (cY ^ 2 * E) * (cX ^ 2 * E) :=
    hmul V U (cY ^ 2 * E) (cX ^ 2 * E) hYE hXE hX2E
  rw [exp_swap_sub_bracket_eq X Y, ← hU, ← hV]
  calc ‖X * V - Y * U + (U * Y - V * X) + (U * V - V * U)‖
      ≤ ‖X * V - Y * U + (U * Y - V * X)‖ + ‖U * V - V * U‖ := norm_add_le _ _
    _ ≤ (‖X * V - Y * U‖ + ‖U * Y - V * X‖) + ‖U * V - V * U‖ := by
        gcongr; exact norm_add_le _ _
    _ ≤ ((‖X * V‖ + ‖Y * U‖) + (‖U * Y‖ + ‖V * X‖)) + (‖U * V‖ + ‖V * U‖) := by
        gcongr <;> exact norm_sub_le _ _
    _ ≤ ((cX * (cY ^ 2 * E) + cY * (cX ^ 2 * E))
          + ((cX ^ 2 * E) * cY + (cY ^ 2 * E) * cX))
        + ((cX ^ 2 * E) * (cY ^ 2 * E) + (cY ^ 2 * E) * (cX ^ 2 * E)) := by gcongr
    _ = 2 * cX * cY * (cX + cY) * E + 2 * cX ^ 2 * cY ^ 2 * E ^ 2 := by ring

/-- **The explicit third-order constant.** `N` is `‖(1 : 𝔸)‖` and `m` bounds
both components; `E = N · exp m` is the exponential growth budget. -/
noncomputable def thirdOrderConst (N m : ℝ) : ℝ :=
  (4 * m ^ 3 * (N * Real.exp m) + 2 * m ^ 4 * (N * Real.exp m) ^ 2)
      * (N * Real.exp m) ^ 2
    + 2 * m ^ 3 * ((N * Real.exp m) ^ 2 + N * Real.exp m)

/-- **The identification, for an arbitrary constant connection.**

`‖rectHolonomy a b ε ε − (1 − ε²•(a*b − b*a))‖ ≤ thirdOrderConst ‖1‖ m · ε³`
for `0 ≤ ε ≤ 1` and both components bounded by `m`.

This is the `−ε²·F` identification of road-002 at the constant grade, with
`F` the *defined* coefficient `constF a b` rather than an existential — the
rung the s888 audit's `identification_existential_gameable` showed is the
only non-vacuous one. -/
theorem norm_rectHolonomy_sub_identification_le {a b : 𝔸} {m ε : ℝ}
    (hm : 0 ≤ m) (ha : ‖a‖ ≤ m) (hb : ‖b‖ ≤ m)
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) :
    ‖rectHolonomy a b ε ε - (1 - (ε ^ 2) • (a * b - b * a))‖
      ≤ thirdOrderConst ‖(1 : 𝔸)‖ m * ε ^ 3 := by
  set N : ℝ := ‖(1 : 𝔸)‖ with hN
  set E : ℝ := N * Real.exp m with hEdef
  have hNnn : 0 ≤ N := by rw [hN]; exact norm_nonneg _
  have hEnn : 0 ≤ E := by positivity
  set X : 𝔸 := ε • b with hXdef
  set Y : 𝔸 := ε • a with hYdef
  -- sizes
  have hXc : ‖X‖ ≤ ε * m := by
    rw [hXdef, norm_smul, Real.norm_eq_abs, abs_of_nonneg hε0]
    exact mul_le_mul_of_nonneg_left hb hε0
  have hYc : ‖Y‖ ≤ ε * m := by
    rw [hYdef, norm_smul, Real.norm_eq_abs, abs_of_nonneg hε0]
    exact mul_le_mul_of_nonneg_left ha hε0
  have hεm : 0 ≤ ε * m := mul_nonneg hε0 hm
  have hXm : ‖X‖ ≤ m := hXc.trans (by nlinarith)
  have hYm : ‖Y‖ ≤ m := hYc.trans (by nlinarith)
  -- exponential budgets, uniform on the window
  have hexpX : ‖NormedSpace.exp X‖ ≤ E := by
    refine (norm_exp_le X).trans ?_
    rw [hEdef]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hXm) hNnn
  have hexpnX : ‖NormedSpace.exp (-X)‖ ≤ E := by
    refine (norm_exp_le (-X)).trans ?_
    rw [hEdef, norm_neg]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hXm) hNnn
  have hexpnY : ‖NormedSpace.exp (-Y)‖ ≤ E := by
    refine (norm_exp_le (-Y)).trans ?_
    rw [hEdef, norm_neg]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hYm) hNnn
  have hremX : ‖NormedSpace.exp X - (1 + X)‖ ≤ (ε * m) ^ 2 * E := by
    refine (norm_exp_sub_one_add_le X).trans ?_
    have h1 : ‖X‖ ^ 2 ≤ (ε * m) ^ 2 := by
      nlinarith [norm_nonneg X, hXc]
    have h2 : N * Real.exp ‖X‖ ≤ E := by
      rw [hEdef]; exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hXm) hNnn
    have hpos : (0 : ℝ) ≤ N * Real.exp ‖X‖ := by positivity
    calc ‖X‖ ^ 2 * (N * Real.exp ‖X‖) ≤ (ε * m) ^ 2 * (N * Real.exp ‖X‖) := by
          gcongr
      _ ≤ (ε * m) ^ 2 * E := by gcongr
  have hremY : ‖NormedSpace.exp Y - (1 + Y)‖ ≤ (ε * m) ^ 2 * E := by
    refine (norm_exp_sub_one_add_le Y).trans ?_
    have h1 : ‖Y‖ ^ 2 ≤ (ε * m) ^ 2 := by
      nlinarith [norm_nonneg Y, hYc]
    have h2 : N * Real.exp ‖Y‖ ≤ E := by
      rw [hEdef]; exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hYm) hNnn
    calc ‖Y‖ ^ 2 * (N * Real.exp ‖Y‖) ≤ (ε * m) ^ 2 * (N * Real.exp ‖Y‖) := by
          gcongr
      _ ≤ (ε * m) ^ 2 * E := by gcongr
  -- the ordering difference
  have hD : ‖NormedSpace.exp X * NormedSpace.exp Y
      - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)‖
      ≤ 4 * (ε * m) ^ 3 * E + 2 * (ε * m) ^ 4 * E ^ 2 := by
    have h := norm_exp_swap_sub_bracket_le hεm hεm hXc hYc hremX hremY hEnn
    calc ‖NormedSpace.exp X * NormedSpace.exp Y
          - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)‖
        ≤ 2 * (ε * m) * (ε * m) * ((ε * m) + (ε * m)) * E
            + 2 * (ε * m) ^ 2 * (ε * m) ^ 2 * E ^ 2 := h
      _ = 4 * (ε * m) ^ 3 * E + 2 * (ε * m) ^ 4 * E ^ 2 := by ring
  -- the trailing unit and its distance from 1
  set W : 𝔸 := NormedSpace.exp (-X) * NormedSpace.exp (-Y) with hWdef
  have hWnorm : ‖W‖ ≤ E ^ 2 := by
    refine (norm_mul_le _ _).trans ?_
    calc ‖NormedSpace.exp (-X)‖ * ‖NormedSpace.exp (-Y)‖ ≤ E * E := by
          gcongr
      _ = E ^ 2 := by ring
  have hWsub : ‖W - 1‖ ≤ ε * m * (E ^ 2 + E) := by
    have hsplit : W - 1
        = (NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)
          + (NormedSpace.exp (-Y) - 1) := by
      rw [hWdef]; noncomm_ring
    have hnX : ‖NormedSpace.exp (-X) - 1‖ ≤ ε * m * E := by
      refine (norm_exp_sub_one_le (-X)).trans ?_
      rw [norm_neg]
      have h2 : N * Real.exp ‖X‖ ≤ E := by
        rw [hEdef]; exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hXm) hNnn
      calc ‖X‖ * (N * Real.exp ‖X‖) ≤ (ε * m) * (N * Real.exp ‖X‖) := by gcongr
        _ ≤ (ε * m) * E := by gcongr
    have hnY : ‖NormedSpace.exp (-Y) - 1‖ ≤ ε * m * E := by
      refine (norm_exp_sub_one_le (-Y)).trans ?_
      rw [norm_neg]
      have h2 : N * Real.exp ‖Y‖ ≤ E := by
        rw [hEdef]; exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hYm) hNnn
      calc ‖Y‖ * (N * Real.exp ‖Y‖) ≤ (ε * m) * (N * Real.exp ‖Y‖) := by gcongr
        _ ≤ (ε * m) * E := by gcongr
    rw [hsplit]
    calc ‖(NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)
            + (NormedSpace.exp (-Y) - 1)‖
        ≤ ‖(NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)‖
          + ‖NormedSpace.exp (-Y) - 1‖ := norm_add_le _ _
      _ ≤ (ε * m * E) * E + ε * m * E := by
          gcongr
          exact (norm_mul_le _ _).trans
            (mul_le_mul hnX hexpnY (norm_nonneg _)
              (le_trans (norm_nonneg _) hnX))
      _ = ε * m * (E ^ 2 + E) := by ring
  -- the bracket
  have hbr : ‖X * Y - Y * X‖ ≤ 2 * (ε * m) ^ 2 := by
    have h1 : ‖X * Y‖ ≤ (ε * m) * (ε * m) :=
      (norm_mul_le _ _).trans (mul_le_mul hXc hYc (norm_nonneg _) hεm)
    have h2 : ‖Y * X‖ ≤ (ε * m) * (ε * m) :=
      (norm_mul_le _ _).trans (mul_le_mul hYc hXc (norm_nonneg _) hεm)
    calc ‖X * Y - Y * X‖ ≤ ‖X * Y‖ + ‖Y * X‖ := norm_sub_le _ _
      _ ≤ (ε * m) * (ε * m) + (ε * m) * (ε * m) := add_le_add h1 h2
      _ = 2 * (ε * m) ^ 2 := by ring
  -- the bracket IS the target's second-order term
  have hbracket : X * Y - Y * X = -((ε ^ 2) • (a * b - b * a)) := by
    have h1 : X * Y = (ε ^ 2) • (b * a) := by
      rw [hXdef, hYdef, smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_two]
    have h2 : Y * X = (ε ^ 2) • (a * b) := by
      rw [hXdef, hYdef, smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_two]
    rw [h1, h2, ← smul_sub, ← neg_sub (a * b) (b * a), smul_neg]
  -- assembly
  have hsplit : rectHolonomy a b ε ε - (1 - (ε ^ 2) • (a * b - b * a))
      = (NormedSpace.exp X * NormedSpace.exp Y
            - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)) * W
        + (X * Y - Y * X) * (W - 1) := by
    have hbase := rectHolonomy_sub_one_eq a b ε ε
    rw [← hXdef, ← hYdef, ← hWdef] at hbase
    have hgoal : rectHolonomy a b ε ε - (1 - (ε ^ 2) • (a * b - b * a))
        = (rectHolonomy a b ε ε - 1) - (X * Y - Y * X) := by
      rw [hbracket]; abel
    rw [hgoal, hbase]
    noncomm_ring
  rw [hsplit]
  have hstep : ‖(NormedSpace.exp X * NormedSpace.exp Y
        - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)) * W
      + (X * Y - Y * X) * (W - 1)‖
      ≤ (4 * (ε * m) ^ 3 * E + 2 * (ε * m) ^ 4 * E ^ 2) * E ^ 2
        + 2 * (ε * m) ^ 2 * (ε * m * (E ^ 2 + E)) := by
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · refine (norm_mul_le _ _).trans ?_
      have hDnn : (0 : ℝ) ≤ 4 * (ε * m) ^ 3 * E + 2 * (ε * m) ^ 4 * E ^ 2 := by
        positivity
      exact mul_le_mul hD hWnorm (norm_nonneg _) hDnn
    · refine (norm_mul_le _ _).trans ?_
      have hbrnn : (0 : ℝ) ≤ 2 * (ε * m) ^ 2 := by positivity
      exact mul_le_mul hbr hWsub (norm_nonneg _) hbrnn
  refine hstep.trans ?_
  rw [thirdOrderConst, ← hEdef]
  -- the only inequality left is ε⁴ ≤ ε³ on [0,1]; everything else is an identity
  have hdiff : ((4 * m ^ 3 * E + 2 * m ^ 4 * E ^ 2) * E ^ 2
          + 2 * m ^ 3 * (E ^ 2 + E)) * ε ^ 3
        - ((4 * (ε * m) ^ 3 * E + 2 * (ε * m) ^ 4 * E ^ 2) * E ^ 2
          + 2 * (ε * m) ^ 2 * (ε * m * (E ^ 2 + E)))
      = 2 * m ^ 4 * E ^ 4 * (ε ^ 3 - ε ^ 4) := by ring
  have hcoef : (0 : ℝ) ≤ 2 * m ^ 4 * E ^ 4 := by positivity
  have hgap : (0 : ℝ) ≤ ε ^ 3 - ε ^ 4 := by nlinarith [pow_nonneg hε0 3]
  have hprod : (0 : ℝ) ≤ 2 * m ^ 4 * E ^ 4 * (ε ^ 3 - ε ^ 4) :=
    mul_nonneg hcoef hgap
  linarith [hdiff, hprod]

/-! ## §5 — the pinned identification, and the coefficient as a defined object -/

/-- **The pinned identification holds**, for any constant connection whose
components are bounded by `m`. This is `StatementAudit.ConstIdentification`
— the rung-2 form the audit showed is the first non-gameable one — with the
witnessing constant supplied. -/
theorem constIdentification_holds {a b : 𝔸} {m : ℝ} (hm : 0 ≤ m)
    (ha : ‖a‖ ≤ m) (hb : ‖b‖ ≤ m) :
    StatementAudit.ConstIdentification a b (StatementAudit.constF a b)
      (thirdOrderConst ‖(1 : 𝔸)‖ m) := by
  intro ε hε0 hε1
  rw [StatementAudit.constF]
  exact norm_rectHolonomy_sub_identification_le hm ha hb hε0 hε1

/-- **Rung 3 for the constant family**: the coefficient is not a parameter but
the *defined* field strength of `PlanarConnectionC1` (road-002 U2) evaluated at
the origin. For a constant connection `F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂]` collapses to
the commutator (`constPlanarC1_F`), so the identification below is literally
about the object road-002's target claim names. -/
theorem norm_rectHolonomy_sub_fieldStrength_le {a b : 𝔸}
    (ha : star a = -a) (hb : star b = -b) {m ε : ℝ}
    (hm : 0 ≤ m) (ha' : ‖a‖ ≤ m) (hb' : ‖b‖ ≤ m)
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) :
    ‖rectHolonomy a b ε ε
        - (1 - (ε ^ 2) • (constPlanarC1 a b ha hb).F 0 0)‖
      ≤ thirdOrderConst ‖(1 : 𝔸)‖ m * ε ^ 3 := by
  rw [constPlanarC1_F]
  exact norm_rectHolonomy_sub_identification_le hm ha' hb' hε0 hε1

/-! ## §6 — `ThirdOrderDemand`, and the sign decided -/

/-- **The demand on the tower, met.** `StatementAudit.ThirdOrderDemand` was
stated in s888 as a `def : Prop` carrying no proof and no `sorry`, with the
note that closing it "needs the exact second-order expansion (U3) and the
one-order-deeper remainder (U6)". Here it is, at the rich (non-flat)
quaternion model whose curvature `quat_curvature_ne_zero` shows is nonzero —
so this is not the flat arm satisfied by `constIdentification_flat`. -/
theorem thirdOrderDemand_holds : StatementAudit.ThirdOrderDemand :=
  ⟨thirdOrderConst ‖(1 : Quaternion ℝ)‖ 1,
    constIdentification_holds zero_le_one (le_of_eq norm_quatI)
      (le_of_eq norm_quatJ)⟩

/-- **The sign is decided.** `sign_dichotomy` (s888) proves at most one of the
two commutator orderings can satisfy the identification; `thirdOrderDemand_holds`
exhibits `a*b − b*a`. Therefore the negation is *refuted* — no constant
whatsoever witnesses it. This is the kernel-checked control: the theorem above
is not a bound that any coefficient would satisfy, because its own mirror image
is impossible. -/
theorem identification_sign_refuted :
    ¬ ∃ K : ℝ, StatementAudit.ConstIdentification quatI quatJ
        (-(StatementAudit.constF quatI quatJ)) K := by
  rintro ⟨K', hK'⟩
  obtain ⟨K, hK⟩ := thirdOrderDemand_holds
  exact StatementAudit.sign_dichotomy ⟨K, K', hK, hK'⟩

/-- **Non-degeneracy**: the coefficient the identification pins at the rich
model is nonzero, so the statement is not the flat one in disguise. -/
theorem identification_coefficient_ne_zero :
    StatementAudit.constF quatI quatJ ≠ 0 := quat_curvature_ne_zero

/-! ## §7 — what is still open (road-002 U6b)

The theorem above is the identification for a **constant** connection. The
general `PlanarConnectionC1` statement — where `F` genuinely carries its
derivative half — is the remaining sub-unit. It is stated here as a
`def : Prop` in the s888 idiom: no proof, no `sorry`, so nothing counts it as
done and nothing hides it.

What it needs that the constant case did not: the four edge transports are no
longer exponentials, so the exact identity of §2 has no analogue — the route
is U3's exact four-factor expansion (`mul4_second_order_exact`) with U4's
derivative extraction (`firstOrderTerm_extraction`) supplying the `∂` half,
and a remainder one order deeper than the `prodErr` tower currently carries. -/

/-- **The general C1 identification — OPEN (road-002 U6b).** For a C1 planar
connection with all data bounded by `m`, the square holonomy is
`1 − ε²•F(0,0)` to third order, with `F` the *full* field strength
(`PlanarConnectionC1.F`), derivative half included. Deliberately a
`def : Prop` with no proof and no `sorry`. -/
def GeneralC1Identification (P : PlanarConnectionC1 𝔸) (m : ℝ) : Prop :=
  ∃ K : ℝ, ∀ ε : ℝ, 0 ≤ ε → ε ≤ 1 →
    ∀ gb gr gt gl : ℝ → 𝔸,
      (∀ u : ℝ, ‖gb u‖ ≤ m) → (∀ u : ℝ, ‖gr u‖ ≤ m) →
      (∀ u : ℝ, ‖gt u‖ ≤ m) → (∀ u : ℝ, ‖gl u‖ ≤ m) →
      ‖star (gl ε) * star (gt ε) * gr ε * gb ε
          - (1 - (ε ^ 2) • P.F 0 0)‖ ≤ K * ε ^ 3

/-! ## §8 — the rectangle: the coefficient is the AREA

The square statement says the deviation is `ε²·F`. The rectangle statement
says what that `ε²` *is*: the **area** `S·T`. That is the form the lattice
plaquette needs — a Wilson plaquette is a coordinate rectangle, and the
`a²` of the Wilson action is the area of one cell, not a squared side.

Nothing new is required: the same three lemmas, read with the two side
lengths kept apart. Every term of the ordering-difference estimate already
carries one `S` and one `T` and one more factor of a side, which is exactly
why the bound below is `S·T·(S+T)` rather than `max(S,T)³`. -/

/-- The rectangle constant. `N = ‖(1 : 𝔸)‖`, `m` bounds both components,
`E = N · exp m`. -/
noncomputable def areaConst (N m : ℝ) : ℝ :=
  2 * m ^ 3 * (N * Real.exp m) ^ 3 + 2 * m ^ 4 * (N * Real.exp m) ^ 4
    + 2 * m ^ 3 * (N * Real.exp m) * ((N * Real.exp m) + 1)

/-- **The identification on a general rectangle: the second-order coefficient
is the area times the field strength.**

    ‖rectHolonomy a b S T − (1 − (S·T)•(a*b − b*a))‖ ≤ areaConst ‖1‖ m · S·T·(S+T)

for `0 ≤ S, T ≤ 1`. The remainder is third order in the sides *and* carries
the area as a factor, so it is genuinely small compared with the `S·T` term
it corrects — a `max(S,T)³` bound would not have said that.

This is the plaquette statement: `rectHolonomy` is the shape of a Wilson
plaquette holonomy, and this theorem says the plaquette is `1 − (area)·F`
to leading order. It specialises at `S = T = ε` to the square form above
(with a slightly larger constant — the square proof keeps `4c³` where this
one keeps `2cXcY(cX+cY)`). -/
theorem norm_rectHolonomy_sub_area_le {a b : 𝔸} {m S T : ℝ}
    (hm : 0 ≤ m) (ha : ‖a‖ ≤ m) (hb : ‖b‖ ≤ m)
    (hS0 : 0 ≤ S) (hS1 : S ≤ 1) (hT0 : 0 ≤ T) (hT1 : T ≤ 1) :
    ‖rectHolonomy a b S T - (1 - (S * T) • (a * b - b * a))‖
      ≤ areaConst ‖(1 : 𝔸)‖ m * (S * T * (S + T)) := by
  set N : ℝ := ‖(1 : 𝔸)‖ with hN
  set E : ℝ := N * Real.exp m with hEdef
  have hNnn : 0 ≤ N := by rw [hN]; exact norm_nonneg _
  have hEnn : 0 ≤ E := by positivity
  set X : 𝔸 := T • b with hXdef
  set Y : 𝔸 := S • a with hYdef
  have hTm : 0 ≤ T * m := mul_nonneg hT0 hm
  have hSm : 0 ≤ S * m := mul_nonneg hS0 hm
  have hXc : ‖X‖ ≤ T * m := by
    rw [hXdef, norm_smul, Real.norm_eq_abs, abs_of_nonneg hT0]
    exact mul_le_mul_of_nonneg_left hb hT0
  have hYc : ‖Y‖ ≤ S * m := by
    rw [hYdef, norm_smul, Real.norm_eq_abs, abs_of_nonneg hS0]
    exact mul_le_mul_of_nonneg_left ha hS0
  have hXm : ‖X‖ ≤ m := hXc.trans (by nlinarith)
  have hYm : ‖Y‖ ≤ m := hYc.trans (by nlinarith)
  have hbudget : ∀ Z : 𝔸, ‖Z‖ ≤ m → N * Real.exp ‖Z‖ ≤ E := by
    intro Z hZ
    rw [hEdef]; exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hZ) hNnn
  have hexpnX : ‖NormedSpace.exp (-X)‖ ≤ E := by
    refine (norm_exp_le (-X)).trans ?_
    rw [hEdef, norm_neg]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hXm) hNnn
  have hexpnY : ‖NormedSpace.exp (-Y)‖ ≤ E := by
    refine (norm_exp_le (-Y)).trans ?_
    rw [hEdef, norm_neg]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hYm) hNnn
  have hremX : ‖NormedSpace.exp X - (1 + X)‖ ≤ (T * m) ^ 2 * E := by
    refine (norm_exp_sub_one_add_le X).trans ?_
    have h1 : ‖X‖ ^ 2 ≤ (T * m) ^ 2 := by nlinarith [norm_nonneg X, hXc]
    calc ‖X‖ ^ 2 * (N * Real.exp ‖X‖) ≤ (T * m) ^ 2 * (N * Real.exp ‖X‖) := by
          gcongr
      _ ≤ (T * m) ^ 2 * E := by gcongr; exact hbudget X hXm
  have hremY : ‖NormedSpace.exp Y - (1 + Y)‖ ≤ (S * m) ^ 2 * E := by
    refine (norm_exp_sub_one_add_le Y).trans ?_
    have h1 : ‖Y‖ ^ 2 ≤ (S * m) ^ 2 := by nlinarith [norm_nonneg Y, hYc]
    calc ‖Y‖ ^ 2 * (N * Real.exp ‖Y‖) ≤ (S * m) ^ 2 * (N * Real.exp ‖Y‖) := by
          gcongr
      _ ≤ (S * m) ^ 2 * E := by gcongr; exact hbudget Y hYm
  have hD : ‖NormedSpace.exp X * NormedSpace.exp Y
      - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)‖
      ≤ 2 * (T * m) * (S * m) * ((T * m) + (S * m)) * E
        + 2 * (T * m) ^ 2 * (S * m) ^ 2 * E ^ 2 :=
    norm_exp_swap_sub_bracket_le hTm hSm hXc hYc hremX hremY hEnn
  set W : 𝔸 := NormedSpace.exp (-X) * NormedSpace.exp (-Y) with hWdef
  have hWnorm : ‖W‖ ≤ E ^ 2 := by
    refine (norm_mul_le _ _).trans ?_
    calc ‖NormedSpace.exp (-X)‖ * ‖NormedSpace.exp (-Y)‖ ≤ E * E := by gcongr
      _ = E ^ 2 := by ring
  have hWsub : ‖W - 1‖ ≤ (T * m) * E * E + (S * m) * E := by
    have hsplit : W - 1
        = (NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)
          + (NormedSpace.exp (-Y) - 1) := by
      rw [hWdef]; noncomm_ring
    have hnX : ‖NormedSpace.exp (-X) - 1‖ ≤ (T * m) * E := by
      refine (norm_exp_sub_one_le (-X)).trans ?_
      rw [norm_neg]
      calc ‖X‖ * (N * Real.exp ‖X‖) ≤ (T * m) * (N * Real.exp ‖X‖) := by gcongr
        _ ≤ (T * m) * E := by gcongr; exact hbudget X hXm
    have hnY : ‖NormedSpace.exp (-Y) - 1‖ ≤ (S * m) * E := by
      refine (norm_exp_sub_one_le (-Y)).trans ?_
      rw [norm_neg]
      calc ‖Y‖ * (N * Real.exp ‖Y‖) ≤ (S * m) * (N * Real.exp ‖Y‖) := by gcongr
        _ ≤ (S * m) * E := by gcongr; exact hbudget Y hYm
    rw [hsplit]
    calc ‖(NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)
            + (NormedSpace.exp (-Y) - 1)‖
        ≤ ‖(NormedSpace.exp (-X) - 1) * NormedSpace.exp (-Y)‖
          + ‖NormedSpace.exp (-Y) - 1‖ := norm_add_le _ _
      _ ≤ ((T * m) * E) * E + (S * m) * E := by
          gcongr
          exact (norm_mul_le _ _).trans
            (mul_le_mul hnX hexpnY (norm_nonneg _)
              (le_trans (norm_nonneg _) hnX))
  have hbr : ‖X * Y - Y * X‖ ≤ 2 * ((T * m) * (S * m)) := by
    have h1 : ‖X * Y‖ ≤ (T * m) * (S * m) :=
      (norm_mul_le _ _).trans (mul_le_mul hXc hYc (norm_nonneg _) hTm)
    have h2 : ‖Y * X‖ ≤ (T * m) * (S * m) := by
      refine (norm_mul_le _ _).trans ?_
      calc ‖Y‖ * ‖X‖ ≤ (S * m) * (T * m) :=
            mul_le_mul hYc hXc (norm_nonneg _) hSm
        _ = (T * m) * (S * m) := by ring
    calc ‖X * Y - Y * X‖ ≤ ‖X * Y‖ + ‖Y * X‖ := norm_sub_le _ _
      _ ≤ (T * m) * (S * m) + (T * m) * (S * m) := add_le_add h1 h2
      _ = 2 * ((T * m) * (S * m)) := by ring
  have hbracket : X * Y - Y * X = -((S * T) • (a * b - b * a)) := by
    have h1 : X * Y = (S * T) • (b * a) := by
      rw [hXdef, hYdef, smul_mul_assoc, mul_smul_comm, smul_smul, mul_comm T S]
    have h2 : Y * X = (S * T) • (a * b) := by
      rw [hXdef, hYdef, smul_mul_assoc, mul_smul_comm, smul_smul]
    rw [h1, h2, ← smul_sub, ← neg_sub (a * b) (b * a), smul_neg]
  have hsplit : rectHolonomy a b S T - (1 - (S * T) • (a * b - b * a))
      = (NormedSpace.exp X * NormedSpace.exp Y
            - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)) * W
        + (X * Y - Y * X) * (W - 1) := by
    have hbase := rectHolonomy_sub_one_eq a b S T
    rw [← hXdef, ← hYdef, ← hWdef] at hbase
    have hgoal : rectHolonomy a b S T - (1 - (S * T) • (a * b - b * a))
        = (rectHolonomy a b S T - 1) - (X * Y - Y * X) := by
      rw [hbracket]; abel
    rw [hgoal, hbase]
    noncomm_ring
  rw [hsplit]
  have hstep : ‖(NormedSpace.exp X * NormedSpace.exp Y
        - NormedSpace.exp Y * NormedSpace.exp X - (X * Y - Y * X)) * W
      + (X * Y - Y * X) * (W - 1)‖
      ≤ (2 * (T * m) * (S * m) * ((T * m) + (S * m)) * E
          + 2 * (T * m) ^ 2 * (S * m) ^ 2 * E ^ 2) * E ^ 2
        + 2 * ((T * m) * (S * m)) * ((T * m) * E * E + (S * m) * E) := by
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · refine (norm_mul_le _ _).trans ?_
      have hDnn : (0 : ℝ) ≤ 2 * (T * m) * (S * m) * ((T * m) + (S * m)) * E
          + 2 * (T * m) ^ 2 * (S * m) ^ 2 * E ^ 2 := by positivity
      exact mul_le_mul hD hWnorm (norm_nonneg _) hDnn
    · refine (norm_mul_le _ _).trans ?_
      have hbrnn : (0 : ℝ) ≤ 2 * ((T * m) * (S * m)) := by positivity
      exact mul_le_mul hbr hWsub (norm_nonneg _) hbrnn
  refine hstep.trans ?_
  rw [areaConst, ← hEdef]
  -- The area-proportional part matches TERM BY TERM; the whole slack is two
  -- nonnegative leftovers, so the closing step is an identity plus positivity
  -- rather than a search.
  have hSTnn : (0 : ℝ) ≤ S * T := mul_nonneg hS0 hT0
  have hST : S * T ≤ S + T := by nlinarith
  have hgap : (2 * m ^ 3 * E ^ 3 + 2 * m ^ 4 * E ^ 4 + 2 * m ^ 3 * E * (E + 1))
        * (S * T * (S + T))
      - ((2 * (T * m) * (S * m) * ((T * m) + (S * m)) * E
          + 2 * (T * m) ^ 2 * (S * m) ^ 2 * E ^ 2) * E ^ 2
        + 2 * ((T * m) * (S * m)) * ((T * m) * E * E + (S * m) * E))
      = 2 * m ^ 4 * E ^ 4 * (S * T * ((S + T) - S * T))
        + 2 * m ^ 3 * (S * T) * (S * E ^ 2 + T * E) := by ring
  have hm3 : (0 : ℝ) ≤ m ^ 3 := pow_nonneg hm 3
  have hm4 : (0 : ℝ) ≤ m ^ 4 := pow_nonneg hm 4
  have hE2 : (0 : ℝ) ≤ E ^ 2 := pow_nonneg hEnn 2
  have hE4 : (0 : ℝ) ≤ E ^ 4 := pow_nonneg hEnn 4
  have hp1 : (0 : ℝ) ≤ 2 * m ^ 4 * E ^ 4 * (S * T * ((S + T) - S * T)) :=
    mul_nonneg (by nlinarith) (mul_nonneg hSTnn (by linarith))
  have hp2 : (0 : ℝ) ≤ 2 * m ^ 3 * (S * T) * (S * E ^ 2 + T * E) :=
    mul_nonneg (mul_nonneg (by linarith) hSTnn)
      (add_nonneg (mul_nonneg hS0 hE2) (mul_nonneg hT0 hEnn))
  linarith [hgap, hp1, hp2]

-- Type-check verification (Core Principle 6)
#check @norm_exp_le
#check @norm_exp_sub_one_le
#check @norm_exp_sub_one_add_le
#check @rectHolonomy_sub_one_eq
#check @prod_swap_sub_bracket
#check @norm_exp_swap_sub_bracket_le
#check @norm_rectHolonomy_sub_identification_le
#check @constIdentification_holds
#check @norm_rectHolonomy_sub_fieldStrength_le
#check @thirdOrderDemand_holds
#check @identification_sign_refuted
#check @norm_rectHolonomy_sub_area_le
#check @GeneralC1Identification

-- Inline probe (Core Principle 6): the flat arm is consistent — a commuting
-- pair has zero coefficient and the identification degenerates to `0 ≤ K·ε³`,
-- which is s888's `constIdentification_flat`, not this module's content.
example : StatementAudit.ConstIdentification (1 : Quaternion ℝ) 1 0 0 :=
  StatementAudit.constIdentification_flat (Commute.refl 1)

end Identification
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_no_sorry norm_exp_le
assert_no_sorry norm_exp_sub_one_le
assert_no_sorry norm_exp_sub_one_add_le
assert_no_sorry rectHolonomy_sub_one_eq
assert_no_sorry prod_swap_sub_bracket
assert_no_sorry exp_swap_sub_bracket_eq
assert_no_sorry norm_exp_swap_sub_bracket_le
assert_no_sorry norm_rectHolonomy_sub_identification_le
assert_no_sorry constIdentification_holds
assert_no_sorry norm_rectHolonomy_sub_fieldStrength_le
assert_no_sorry thirdOrderDemand_holds
assert_no_sorry identification_sign_refuted
assert_no_sorry identification_coefficient_ne_zero
assert_no_sorry norm_rectHolonomy_sub_area_le
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_pure_kernel norm_exp_le
assert_pure_kernel norm_exp_sub_one_le
assert_pure_kernel norm_exp_sub_one_add_le
assert_pure_kernel rectHolonomy_sub_one_eq
assert_pure_kernel prod_swap_sub_bracket
assert_pure_kernel exp_swap_sub_bracket_eq
assert_pure_kernel norm_exp_swap_sub_bracket_le
assert_pure_kernel norm_rectHolonomy_sub_identification_le
assert_pure_kernel constIdentification_holds
assert_pure_kernel norm_rectHolonomy_sub_fieldStrength_le
assert_pure_kernel thirdOrderDemand_holds
assert_pure_kernel identification_sign_refuted
assert_pure_kernel identification_coefficient_ne_zero
assert_pure_kernel norm_rectHolonomy_sub_area_le
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================
