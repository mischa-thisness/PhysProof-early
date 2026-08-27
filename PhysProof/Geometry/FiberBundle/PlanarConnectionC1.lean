/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: planar_connection_c1
label: The C1 planar connection and the field strength F
phase: 4
difficulty: medium
blocks:
blockedBy:
desc: road-002 U2 — PlanarConnectionC1, the differentiability-carrying extension of PlanarConnection (the s868 refusal now realized because a theorem needs it) — two partial-derivative fields with HasDerivAt witnesses — plus the FIELD STRENGTH definition F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂], the object the −ε²·F identification is about, defined for the first time in the tree. Degenerate check — constPlanar lifts to C1 with F = [a,b] (the commutator, kernel-checked, and ≠ 0 at the quaternion witness). Non-degeneracy witness — sinShear, a NON-constant C1 connection whose F at the origin is −c, entirely from the DERIVATIVE half (the commutator half vanishes) — the anti-trap the road demands: an arc proved only on constants would be blind to the ∂ half of F.
relevance: With F defined, the road-002 target claim reaches rung 3 for the C1 family — the statement audit (UnitaryBundleLiftStatementAudit.lean, U1) proved the ε³ remainder makes F unique and the sign choice a dichotomy; this module supplies the defined F those results were waiting to be ABOUT. U4 (derivative extraction) and U6 (the identification) both quantify over this structure.
diffRationale: Medium — the structure and instances are direct; the value is the definition being the honest one (HasDerivAt witnesses, not asserted-derivative fields) and both arms of the witness roster (commutator-only and derivative-only).
ref: UnitaryBundleLift.lean s865-s886 arc; UnitaryBundleLiftStatementAudit.lean (s888 U1); road-2026-08-26-002 U2
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# The C1 planar connection, and `F` defined

`PlanarConnection` (s868) carries bounded continuous anti-Hermitian
components — enough for transports and the `O(ε²)` magnitude bound, blind to
derivatives. The `−ε²·F` identification needs the derivative half of

    F = ∂₁A₂ − ∂₂A₁ + [A₁, A₂]

so this module adds the C1 grade: two partial-derivative fields, each
carried as a `HasDerivAt` witness (a PROOF the field is the derivative, not
an asserted companion function), and defines `F`. The two instances are the
two arms of the road's non-degeneracy roster: `constPlanarC1` (commutator
half only — `F = [a,b]`, nonzero at the quaternions) and `sinShear`
(derivative half only — `F(0,0) = −c`, commutator identically zero).
-/

import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

open Set
open scoped NNReal

namespace PhysProof
namespace UnitaryBundleLift

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- **A C1 planar connection**: a `PlanarConnection` together with the two
partial derivatives the field strength needs, each carried as a `HasDerivAt`
witness. Only the two partials `F` consumes are demanded — `∂₁A₂` (the
`s`-derivative of the second component) and `∂₂A₁` (the `t`-derivative of
the first) — so the structure is the smallest honest C1 grade, not a full
jet. The s868 development refused this structure until a theorem needed it;
the s888 statement audit (`ConstIdentification` + `constIdentification_F_unique`)
is that theorem's statement, and this is the object it quantifies over at
rung 3. -/
structure PlanarConnectionC1 (𝔸 : Type*) [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
    [CompleteSpace 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]
    extends PlanarConnection 𝔸 where
  /-- The partial derivative `∂₁A₂` — of the second component in its FIRST
  argument. -/
  d₁A₂ : ℝ → ℝ → 𝔸
  /-- The partial derivative `∂₂A₁` — of the first component in its SECOND
  argument. -/
  d₂A₁ : ℝ → ℝ → 𝔸
  /-- `d₁A₂` really is that derivative, at every point. -/
  hd₁A₂ : ∀ s t : ℝ,
    HasDerivAt (fun s' => toPlanarConnection.A₂ s' t) (d₁A₂ s t) s
  /-- `d₂A₁` really is that derivative, at every point. -/
  hd₂A₁ : ∀ s t : ℝ,
    HasDerivAt (fun t' => toPlanarConnection.A₁ s t') (d₂A₁ s t) t
  /-- `d₁A₂` is JOINTLY continuous — the "C" of C1. s888 U4 amendment: as
  first landed (same session, U2) the structure carried only the
  differentiability witnesses, i.e. it said "differentiable", not "C1";
  the derivative extraction needs the modulus of continuity at the corner
  and per-slice FTC integrability, both of which live here. -/
  contd₁A₂ : Continuous (Function.uncurry d₁A₂)
  /-- `d₂A₁` is jointly continuous — see `contd₁A₂`. -/
  contd₂A₁ : Continuous (Function.uncurry d₂A₁)

namespace PlanarConnectionC1

variable (P : PlanarConnectionC1 𝔸)

/-- **The field strength.** `F = ∂₁A₂ − ∂₂A₁ + [A₁, A₂]`, pointwise — the
second-order coefficient the road-002 identification claim is about, defined
in the tree for the first time. The sign convention is the one the s888
statement audit pinned: the derivative half enters the identification
`H ≈ 1 − ε²•F` as `−(∂₁A₂ − ∂₂A₁)`, matching the tower's own
`firstOrderTerm = +S·T•∂₂A₁` on a shear (`rampShear_firstOrderTerm`), and
the commutator half's ordering is the one `sign_dichotomy` shows can at most
singly hold. -/
def F (s t : ℝ) : 𝔸 :=
  P.d₁A₂ s t - P.d₂A₁ s t
    + (P.toPlanarConnection.A₁ s t * P.toPlanarConnection.A₂ s t
        - P.toPlanarConnection.A₂ s t * P.toPlanarConnection.A₁ s t)

end PlanarConnectionC1

/-! ## Arm 1 — the constant lift: commutator half only -/

/-- **`constPlanar` lifts to the C1 grade** with both partials zero. -/
noncomputable def constPlanarC1 (a b : 𝔸) (ha : star a = -a)
    (hb : star b = -b) : PlanarConnectionC1 𝔸 where
  toPlanarConnection := PlanarConnection.constPlanar a b ha hb
  d₁A₂ := fun _ _ => 0
  d₂A₁ := fun _ _ => 0
  hd₁A₂ := fun s t => by
    simpa [PlanarConnection.constPlanar] using hasDerivAt_const s b
  hd₂A₁ := fun s t => by
    simpa [PlanarConnection.constPlanar] using hasDerivAt_const t a
  contd₁A₂ := continuous_const
  contd₂A₁ := continuous_const

/-- **The degenerate check: for a constant connection `F` is the commutator**
`[a, b] = a*b − b*a` — the derivative half vanishes, everywhere. This is the
rung-3 coefficient the statement audit's `constF` names, now produced by the
general definition rather than written by hand. -/
theorem constPlanarC1_F (a b : 𝔸) (ha : star a = -a) (hb : star b = -b)
    (s t : ℝ) :
    (constPlanarC1 a b ha hb).F s t = a * b - b * a := by
  simp [constPlanarC1, PlanarConnectionC1.F, PlanarConnection.constPlanar]

/-- **The quaternion witness rides this unit too** (the s866 discipline): the
constant C1 connection at `(quatI, quatJ)` has `F ≠ 0` — the commutator half
is genuinely nonzero. -/
theorem constPlanarC1_quat_F_ne_zero (s t : ℝ) :
    (constPlanarC1 quatI quatJ star_quatI star_quatJ).F s t ≠ 0 := by
  rw [constPlanarC1_F]
  exact quat_curvature_ne_zero

/-! ## Arm 2 — the non-constant witness: derivative half only -/

/-- **The sine shear**: `A₁(σ,t) = sin(t)•c`, `A₂ = 0` — a genuinely
non-constant C1 connection. Bounded by `‖c‖` (|sin| ≤ 1), anti-Hermitian
when `c` is, and C1 with `∂₂A₁ = cos(t)•c`. Its commutator vanishes
identically (`A₂ = 0`), so its field strength lives ENTIRELY in the
derivative half — the arm a constants-only development would be blind to
(the s866 abelian-blindness trap, one level up). -/
noncomputable def sinShear (c : 𝔸) (hc : star c = -c) : PlanarConnectionC1 𝔸 where
  A₁ := fun _ t => Real.sin t • c
  A₂ := fun _ _ => 0
  bd := ‖c‖₊
  bd₁ := by
    intro s t
    rw [nnnorm_smul]
    apply mul_le_of_le_one_left (zero_le _)
    rw [← NNReal.coe_le_coe, coe_nnnorm, Real.norm_eq_abs, NNReal.coe_one]
    exact Real.abs_sin_le_one t
  bd₂ := by intro _ _; simp
  cont₁ := by
    have : Continuous fun p : ℝ × ℝ => Real.sin p.2 • c :=
      (Real.continuous_sin.comp continuous_snd).smul continuous_const
    simpa [Function.uncurry] using this
  cont₂ := continuous_const
  anti₁ := by
    intro s t
    rw [star_smul, star_trivial, hc, smul_neg]
  anti₂ := by intro _ _; simp
  d₁A₂ := fun _ _ => 0
  d₂A₁ := fun _ t => Real.cos t • c
  hd₁A₂ := fun s t => hasDerivAt_const s (0 : 𝔸)
  hd₂A₁ := fun s t => (Real.hasDerivAt_sin t).smul_const c
  contd₁A₂ := continuous_const
  contd₂A₁ := by
    have : Continuous fun p : ℝ × ℝ => Real.cos p.2 • c :=
      (Real.continuous_cos.comp continuous_snd).smul continuous_const
    simpa [Function.uncurry] using this

/-- **The non-degeneracy witness: the sine shear's field strength at the
origin is `−c`** — nonzero for `c ≠ 0`, and produced entirely by the
`−∂₂A₁` term (`∂₁A₂ = 0` and the commutator vanishes since `A₂ = 0`). With
this and `constPlanarC1_quat_F_ne_zero`, both halves of `F` are separately
exercised by an instance, so no later theorem about `PlanarConnectionC1` can
be vacuously about one half. -/
theorem sinShear_F_zero (c : 𝔸) (hc : star c = -c) :
    (sinShear c hc).F 0 0 = -c := by
  simp [sinShear, PlanarConnectionC1.F, Real.cos_zero]

/-- The witness is genuinely nonzero at the quaternion instance. -/
theorem sinShear_quat_F_ne_zero :
    (sinShear quatI star_quatI).F 0 0 ≠ 0 := by
  rw [sinShear_F_zero]
  intro h
  have : quatI = 0 := by
    have := neg_eq_zero.mp h
    exact this
  have hnorm := norm_quatI
  rw [this, norm_zero] at hnorm
  norm_num at hnorm

-- Type-check verification (Core Principle 6)
#check @PlanarConnectionC1
#check @PlanarConnectionC1.F
#check @constPlanarC1
#check @constPlanarC1_F
#check @constPlanarC1_quat_F_ne_zero
#check @sinShear
#check @sinShear_F_zero
#check @sinShear_quat_F_ne_zero

-- Inline probe (Core Principle 6): the C1 lift really does extend the s868
-- structure — the underlying PlanarConnection of the constant lift is
-- constPlanar itself.
example (a b : 𝔸) (ha : star a = -a) (hb : star b = -b) :
    (constPlanarC1 a b ha hb).toPlanarConnection
      = PlanarConnection.constPlanar a b ha hb := rfl

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift
assert_no_sorry constPlanarC1_F
assert_no_sorry constPlanarC1_quat_F_ne_zero
assert_no_sorry sinShear_F_zero
assert_no_sorry sinShear_quat_F_ne_zero
end PhysProof.UnitaryBundleLift
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift
assert_pure_kernel constPlanarC1_F
assert_pure_kernel constPlanarC1_quat_F_ne_zero
assert_pure_kernel sinShear_F_zero
assert_pure_kernel sinShear_quat_F_ne_zero
end PhysProof.UnitaryBundleLift
-- ============================================================
