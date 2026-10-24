/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import PhysProof.Util.AssertPureKernel

/-!
# Actual base velocity in planar unitary transport

A proposed interface for the horizontal-lift statement repair. A C1 path
supplies its *proved* velocity to A(γ(t))γ'(t). The nonabelian solver gives
existence and uniqueness on the same closed interval, with unitarity throughout.
No chosen topological velocity or ODE axiom is used.

The original bounded interface and circle example remain available. The
finite-interval interface below requires no global velocity or field bound:
compactness derives the bound needed by the solver, and every unitary initial
fibre value is allowed. A parabolic path and unbounded smooth quaternion-valued
fields witness the broader scope.

Scope: one global planar trivialization in a complete real normed star algebra.
A smooth principal-connection interface and change-of-chart theorem remain open.
Connection.lean's legacy statements and their regression remain unchanged.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped NNReal

namespace PhysProof.UnitaryBundleLift

/-- A C1 planar path with an explicit global bound on its actual velocity.
The bound supplies the global extension hypothesis used on each finite interval. -/
structure BoundedC1Path where
  x : ℝ → ℝ
  y : ℝ → ℝ
  vx : ℝ → ℝ
  vy : ℝ → ℝ
  dx : ∀ t, HasDerivAt x (vx t) t
  dy : ∀ t, HasDerivAt y (vy t) t
  cont_vx : Continuous vx
  cont_vy : Continuous vy
  bound : ℝ≥0
  bound_vx : ∀ t, ‖vx t‖₊ ≤ bound
  bound_vy : ∀ t, ‖vy t‖₊ ≤ bound

namespace BoundedC1Path

/-- The advertised velocity is the actual derivative of the base path. -/
theorem hasDerivAt (γ : BoundedC1Path) (t : ℝ) :
    HasDerivAt (fun s => (γ.x s, γ.y s)) (γ.vx t, γ.vy t) t :=
  (γ.dx t).prodMk (γ.dy t)

/-- A curved, nonconstant path; both speed components have bound 1. -/
def circle : BoundedC1Path where
  x := Real.sin
  y := Real.cos
  vx := Real.cos
  vy := fun t => -Real.sin t
  dx := Real.hasDerivAt_sin
  dy := Real.hasDerivAt_cos
  cont_vx := Real.continuous_cos
  cont_vy := Real.continuous_sin.neg
  bound := 1
  bound_vx := fun t => by
    rw [← NNReal.coe_le_coe, coe_nnnorm, Real.norm_eq_abs, NNReal.coe_one]
    exact Real.abs_cos_le_one t
  bound_vy := fun t => by
    rw [nnnorm_neg, ← NNReal.coe_le_coe, coe_nnnorm, Real.norm_eq_abs, NNReal.coe_one]
    exact Real.abs_sin_le_one t

/-- The curve actually changes its base point. -/
theorem circle_nonconstant :
    (circle.x 0, circle.y 0) ≠ (circle.x Real.pi, circle.y Real.pi) := by
  norm_num [circle]

end BoundedC1Path

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

namespace PlanarConnection

/-- Pull back the connection along the *actual tangent* of the base path. -/
def along (P : PlanarConnection 𝔸) (γ : BoundedC1Path) (t : ℝ) : 𝔸 :=
  γ.vx t • P.A₁ (γ.x t) (γ.y t) + γ.vy t • P.A₂ (γ.x t) (γ.y t)

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
theorem along_bound (P : PlanarConnection 𝔸) (γ : BoundedC1Path) (t : ℝ) :
    ‖P.along γ t‖₊ ≤ 2 * γ.bound * P.bd := by
  calc
    ‖P.along γ t‖₊ ≤ ‖γ.vx t • P.A₁ (γ.x t) (γ.y t)‖₊ +
        ‖γ.vy t • P.A₂ (γ.x t) (γ.y t)‖₊ := nnnorm_add_le _ _
    _ = ‖γ.vx t‖₊ * ‖P.A₁ (γ.x t) (γ.y t)‖₊ +
        ‖γ.vy t‖₊ * ‖P.A₂ (γ.x t) (γ.y t)‖₊ := by simp only [nnnorm_smul]
    _ ≤ γ.bound * P.bd + γ.bound * P.bd :=
      add_le_add (mul_le_mul' (γ.bound_vx t) (P.bd₁ _ _))
        (mul_le_mul' (γ.bound_vy t) (P.bd₂ _ _))
    _ = 2 * γ.bound * P.bd := by ring

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
theorem along_continuous (P : PlanarConnection 𝔸) (γ : BoundedC1Path) :
    Continuous (P.along γ) := by
  have hc : Continuous (fun t => (γ.x t, γ.y t)) :=
    (Differentiable.continuous (fun t => (γ.dx t).differentiableAt)).prodMk
      (Differentiable.continuous (fun t => (γ.dy t).differentiableAt))
  exact (γ.cont_vx.smul (P.cont₁.comp hc)).add
    (γ.cont_vy.smul (P.cont₂.comp hc))

omit [CompleteSpace 𝔸] [ContinuousStar 𝔸] in
theorem along_anti (P : PlanarConnection 𝔸) (γ : BoundedC1Path) (t : ℝ) :
    star (P.along γ t) = -(P.along γ t) := by
  simp [along, P.anti₁, P.anti₂, add_comm]

/-- The horizontal equation in the global trivialization, on the stated interval. -/
def HorizontalAlong (P : PlanarConnection 𝔸) (γ : BoundedC1Path)
    (T : ℝ) (g : ℝ → 𝔸) : Prop :=
  ∀ t ∈ Icc (0 : ℝ) T,
    HasDerivWithinAt g (-(P.along γ t * g t)) (Icc (0 : ℝ) T) t

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The total-space curve covers γ and has the stated genuine tangent. -/
theorem total_hasDerivWithinAt (P : PlanarConnection 𝔸) (γ : BoundedC1Path)
    {T : ℝ} {g : ℝ → 𝔸} (hg : P.HorizontalAlong γ T g)
    {t : ℝ} (ht : t ∈ Icc (0 : ℝ) T) :
    HasDerivWithinAt (fun s => ((γ.x s, γ.y s), g s))
      ((γ.vx t, γ.vy t), -(P.along γ t * g t)) (Icc (0 : ℝ) T) t :=
  (γ.hasDerivAt t).hasDerivWithinAt.prodMk (hg t ht)

/-- A lift exists and stays unitary on the entire chosen interval. -/
theorem exists_horizontalAlong (P : PlanarConnection 𝔸) (γ : BoundedC1Path)
    {T : ℝ} (hT : 0 < T) :
    ∃ g : ℝ → 𝔸, g 0 = 1 ∧ P.HorizontalAlong γ T g ∧
      ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary 𝔸 := by
  obtain ⟨g, hg0, hgd, _⟩ := exists_transport_of_coefficient hT
    (P.along_bound γ) (P.along_continuous γ) (P.along_anti γ)
  refine ⟨g, hg0, hgd, ?_⟩
  exact matrixLift_mem_unitary_Icc _ _ _ (fun t _ => P.along_bound γ t)
    (fun t _ => P.along_anti γ t) hgd (by rw [hg0]; exact one_mem _)

/-- Two lifts with the same initial value agree on the same interval.
Off-interval values are deliberately unrestricted. -/
theorem horizontalAlong_unique (P : PlanarConnection 𝔸) (γ : BoundedC1Path)
    {T : ℝ} {g h : ℝ → 𝔸} (hg : P.HorizontalAlong γ T g)
    (hh : P.HorizontalAlong γ T h) (h0 : g 0 = h 0) :
    EqOn g h (Icc (0 : ℝ) T) :=
  transport_unique (fun t _ => P.along_bound γ t) hg hh h0

/-- A changed interior value cannot be another horizontal lift from the same start.
This is the mathematical obstruction to the legacy jumping-path argument. -/
theorem not_horizontalAlong_of_ne (P : PlanarConnection 𝔸) (γ : BoundedC1Path)
    {T t : ℝ} {g h : ℝ → 𝔸} (hg : P.HorizontalAlong γ T g)
    (h0 : g 0 = h 0) (ht : t ∈ Icc (0 : ℝ) T) (hne : g t ≠ h t) :
    ¬ P.HorizontalAlong γ T h := fun hh =>
  hne (P.horizontalAlong_unique γ hg hh h0 ht)

end PlanarConnection

/-- A nonabelian coefficient example: its constant component fields are smooth,
and the two components do not commute (proved in UnitaryBundleLift). -/
def circleConnection : PlanarConnection (Quaternion ℝ) :=
  PlanarConnection.constPlanar quatI quatJ star_quatI star_quatJ

theorem circleConnection_smooth :
    ContDiff ℝ ⊤ (Function.uncurry circleConnection.A₁) ∧
    ContDiff ℝ ⊤ (Function.uncurry circleConnection.A₂) :=
  ⟨contDiff_const, contDiff_const⟩

/-- The velocity matters: along the circle the coefficient is cos(t)i - sin(t)j. -/
theorem circleConnection_along (t : ℝ) :
    circleConnection.along BoundedC1Path.circle t =
      Real.cos t • quatI - Real.sin t • quatJ := by
  simp [circleConnection, PlanarConnection.along, PlanarConnection.constPlanar,
    BoundedC1Path.circle, sub_eq_add_neg]

/-- Inhabited example over the nonconstant curved base path, on a nonempty interval. -/
example : ∃ g : ℝ → Quaternion ℝ, g 0 = 1 ∧
    circleConnection.HorizontalAlong BoundedC1Path.circle Real.pi g ∧
    ∀ t ∈ Icc (0 : ℝ) Real.pi, g t ∈ unitary (Quaternion ℝ) :=
  circleConnection.exists_horizontalAlong BoundedC1Path.circle Real.pi_pos

#check PlanarConnection.exists_horizontalAlong
#check PlanarConnection.horizontalAlong_unique
assert_pure_kernel BoundedC1Path.circle
assert_pure_kernel BoundedC1Path.circle_nonconstant
assert_pure_kernel PlanarConnection.total_hasDerivWithinAt
assert_pure_kernel PlanarConnection.exists_horizontalAlong
assert_pure_kernel PlanarConnection.horizontalAlong_unique
assert_pure_kernel PlanarConnection.not_horizontalAlong_of_ne
assert_pure_kernel circleConnection_smooth
assert_pure_kernel circleConnection_along

/-! ## Finite-interval paths and continuous, potentially unbounded fields

The hypotheses below only constrain the path and its velocity on `[0,T]`.
Compactness supplies a bound on the pulled-back coefficient; no global velocity
bound or global field bound is an input. The initial fibre value is arbitrary.
-/

/-- A planar C1 path on a specified closed time interval. Values away from the
interval are representatives only: neither derivatives nor bounds there are required. -/
structure C1PathOn (T : ℝ) where
  x : ℝ → ℝ
  y : ℝ → ℝ
  vx : ℝ → ℝ
  vy : ℝ → ℝ
  dx : ∀ t ∈ Icc (0 : ℝ) T, HasDerivWithinAt x (vx t) (Icc (0 : ℝ) T) t
  dy : ∀ t ∈ Icc (0 : ℝ) T, HasDerivWithinAt y (vy t) (Icc (0 : ℝ) T) t
  cont_vx : ContinuousOn vx (Icc (0 : ℝ) T)
  cont_vy : ContinuousOn vy (Icc (0 : ℝ) T)

namespace C1PathOn

/-- The velocity is the actual within-interval derivative of the base curve. -/
theorem hasDerivWithinAt {T : ℝ} (γ : C1PathOn T) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T) :
    HasDerivWithinAt (fun s => (γ.x s, γ.y s)) (γ.vx t, γ.vy t)
      (Icc (0 : ℝ) T) t :=
  (γ.dx t ht).prodMk (γ.dy t ht)

/-- Actual differentiability implies continuity of the base curve on the interval. -/
theorem continuousOn {T : ℝ} (γ : C1PathOn T) :
    ContinuousOn (fun t => (γ.x t, γ.y t)) (Icc (0 : ℝ) T) :=
  (HasDerivWithinAt.continuousOn γ.dx).prodMk
    (HasDerivWithinAt.continuousOn γ.dy)

end C1PathOn

/-- Restrict the original globally bounded path to any finite interval. -/
def BoundedC1Path.onInterval (γ : BoundedC1Path) (T : ℝ) : C1PathOn T where
  x := γ.x
  y := γ.y
  vx := γ.vx
  vy := γ.vy
  dx := fun t _ => (γ.dx t).hasDerivWithinAt
  dy := fun t _ => (γ.dy t).hasDerivWithinAt
  cont_vx := γ.cont_vx.continuousOn
  cont_vy := γ.cont_vy.continuousOn

/-- Continuous anti-Hermitian component fields in one planar trivialization.
There is no global norm bound. This is not yet a smooth principal connection. -/
structure ContinuousPlanarConnection (𝔸 : Type*) [NormedRing 𝔸] [StarRing 𝔸] where
  A₁ : ℝ → ℝ → 𝔸
  A₂ : ℝ → ℝ → 𝔸
  cont₁ : Continuous (Function.uncurry A₁)
  cont₂ : Continuous (Function.uncurry A₂)
  anti₁ : ∀ x y, star (A₁ x y) = -A₁ x y
  anti₂ : ∀ x y, star (A₂ x y) = -A₂ x y

/-- Forget the old global field bound without changing the component fields. -/
def PlanarConnection.toContinuous (P : PlanarConnection 𝔸) :
    ContinuousPlanarConnection 𝔸 where
  A₁ := P.A₁
  A₂ := P.A₂
  cont₁ := P.cont₁
  cont₂ := P.cont₂
  anti₁ := P.anti₁
  anti₂ := P.anti₂

namespace ContinuousPlanarConnection

/-- Pull back the component fields along the actual tangent of a finite path. -/
def along (P : ContinuousPlanarConnection 𝔸) {T : ℝ} (γ : C1PathOn T) (t : ℝ) : 𝔸 :=
  γ.vx t • P.A₁ (γ.x t) (γ.y t) + γ.vy t • P.A₂ (γ.x t) (γ.y t)

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Continuity is needed only along the chosen compact time interval. -/
theorem along_continuousOn (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) : ContinuousOn (P.along γ) (Icc (0 : ℝ) T) :=
  (γ.cont_vx.smul (P.cont₁.comp_continuousOn γ.continuousOn)).add
    (γ.cont_vy.smul (P.cont₂.comp_continuousOn γ.continuousOn))

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Compactness derives the solver's bound; callers need not supply one. -/
theorem along_bounded (P : ContinuousPlanarConnection 𝔸) {T : ℝ} (γ : C1PathOn T) :
    ∃ C : ℝ≥0, ∀ t ∈ Icc (0 : ℝ) T, ‖P.along γ t‖₊ ≤ C := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn (P.along_continuousOn γ)
  refine ⟨⟨max C 0, le_max_right _ _⟩, fun t ht => ?_⟩
  exact_mod_cast (hC t ht).trans (le_max_left C 0)

omit [CompleteSpace 𝔸] [ContinuousStar 𝔸] in
/-- Real tangent components preserve anti-Hermitian coefficients. -/
theorem along_anti (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) (t : ℝ) : star (P.along γ t) = -(P.along γ t) := by
  simp [along, P.anti₁, P.anti₂, add_comm]

/-- The horizontal equation on the same interval as the base path's derivative. -/
def HorizontalAlong (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) (g : ℝ → 𝔸) : Prop :=
  ∀ t ∈ Icc (0 : ℝ) T,
    HasDerivWithinAt g (-(P.along γ t * g t)) (Icc (0 : ℝ) T) t

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The total-space curve has the genuine base and fibre derivatives together. -/
theorem total_hasDerivWithinAt (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) {g : ℝ → 𝔸} (hg : P.HorizontalAlong γ g)
    {t : ℝ} (ht : t ∈ Icc (0 : ℝ) T) :
    HasDerivWithinAt (fun s => ((γ.x s, γ.y s), g s))
      ((γ.vx t, γ.vy t), -(P.along γ t * g t)) (Icc (0 : ℝ) T) t :=
  (γ.hasDerivWithinAt ht).prodMk (hg t ht)

/-- Every finite path lifts from every unitary starting point, including a
zero-length interval. The bound is derived from continuity, not assumed globally. -/
theorem exists_horizontalAlong_from (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) (hT : 0 ≤ T) (a : unitary 𝔸) :
    ∃ g : ℝ → 𝔸, g 0 = (a : 𝔸) ∧ P.HorizontalAlong γ g ∧
      ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary 𝔸 := by
  obtain ⟨C, hC⟩ := P.along_bounded γ
  have hA : ∀ t ∈ Icc (0 : ℝ) T,
      ‖ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)‖ ≤ (C : ℝ) := by
    intro t ht
    exact (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 _).trans (by exact_mod_cast hC t ht)
  have hc : ∀ x : 𝔸, ContinuousOn
      (fun t => -(ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t) x)) (Icc (0 : ℝ) T) := by
    intro x
    convert ((P.along_continuousOn γ).mul continuousOn_const).neg using 1 <;> rfl
  obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)) hT C hA hc (a : 𝔸)
  have hg : P.HorizontalAlong γ g := fun t ht => by
    simpa only [ContinuousLinearMap.mul_apply'] using hgd t ht
  exact ⟨g, hg0, hg, matrixLift_mem_unitary_Icc _ g C hC
    (fun t _ => P.along_anti γ t) hg (by rw [hg0]; exact a.2)⟩

/-- Uniqueness uses the same finite interval and allows any common initial value. -/
theorem horizontalAlong_unique (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) {g h : ℝ → 𝔸} (hg : P.HorizontalAlong γ g)
    (hh : P.HorizontalAlong γ h) (h0 : g 0 = h 0) :
    EqOn g h (Icc (0 : ℝ) T) := by
  obtain ⟨C, hC⟩ := P.along_bounded γ
  exact transport_unique hC hg hh h0

/-- A competing curve with a changed value cannot solve the same initial-value problem. -/
theorem not_horizontalAlong_of_ne (P : ContinuousPlanarConnection 𝔸) {T t : ℝ}
    (γ : C1PathOn T) {g h : ℝ → 𝔸} (hg : P.HorizontalAlong γ g)
    (h0 : g 0 = h 0) (ht : t ∈ Icc (0 : ℝ) T) (hne : g t ≠ h t) :
    ¬ P.HorizontalAlong γ h := fun hh => hne (P.horizontalAlong_unique γ hg hh h0 ht)

end ContinuousPlanarConnection

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Restriction of the original data preserves the horizontal equation exactly. -/
theorem PlanarConnection.horizontalAlong_onInterval_iff (P : PlanarConnection 𝔸)
    (γ : BoundedC1Path) (T : ℝ) (g : ℝ → 𝔸) :
    P.toContinuous.HorizontalAlong (γ.onInterval T) g ↔ P.HorizontalAlong γ T g :=
  Iff.rfl

/-- The original bounded interface now also transports from any unitary initial value. -/
theorem PlanarConnection.exists_horizontalAlong_from (P : PlanarConnection 𝔸)
    (γ : BoundedC1Path) {T : ℝ} (hT : 0 ≤ T) (a : unitary 𝔸) :
    ∃ g : ℝ → 𝔸, g 0 = (a : 𝔸) ∧ P.HorizontalAlong γ T g ∧
      ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary 𝔸 :=
  P.toContinuous.exists_horizontalAlong_from (γ.onInterval T) hT a

/-- The parabola `(t²,t)` restricted to a chosen time interval. Its first velocity
component has no global bound, so it cannot inhabit the old bounded interface. -/
def C1PathOn.parabola (T : ℝ) : C1PathOn T where
  x := fun t => t ^ 2
  y := id
  vx := fun t => 2 * t
  vy := fun _ => 1
  dx := fun t _ => by
    convert ((hasDerivAt_id t).pow 2).hasDerivWithinAt using 1 <;> try rfl
    norm_num [id]
  dy := fun t _ => (hasDerivAt_id t).hasDerivWithinAt
  cont_vx := (continuous_const.mul continuous_id).continuousOn
  cont_vy := continuousOn_const

/-- This example genuinely exceeds the globally bounded-velocity hypothesis. -/
theorem C1PathOn.parabola_velocity_unbounded (T : ℝ) :
    ¬ ∃ C : ℝ, ∀ t, ‖(parabola T).vx t‖ ≤ C := by
  rintro ⟨C, hC⟩
  have h := hC (|C| + 1)
  change |2 * (|C| + 1)| ≤ C at h
  have h' := (le_abs_self (2 * (|C| + 1))).trans h
  linarith [le_abs_self C, abs_nonneg C]

/-- Smooth, unbounded anti-Hermitian fields, with noncommuting components at `(1,1)`. -/
def linearConnection : ContinuousPlanarConnection (Quaternion ℝ) where
  A₁ := fun x _ => x • quatI
  A₂ := fun _ y => y • quatJ
  cont₁ := continuous_fst.smul continuous_const
  cont₂ := continuous_snd.smul continuous_const
  anti₁ := fun x _ => by simp [star_quatI]
  anti₂ := fun _ y => by simp [star_quatJ]

/-- The unbounded example uses actual smooth fields. -/
theorem linearConnection_smooth :
    ContDiff ℝ ⊤ (Function.uncurry linearConnection.A₁) ∧
    ContDiff ℝ ⊤ (Function.uncurry linearConnection.A₂) :=
  ⟨contDiff_fst.smul contDiff_const, contDiff_snd.smul contDiff_const⟩

/-- No global bound on the first component field can be supplied to the old interface. -/
theorem linearConnection_unbounded :
    ¬ ∃ C : ℝ, ∀ x y, ‖linearConnection.A₁ x y‖ ≤ C := by
  rintro ⟨C, hC⟩
  have h := hC (|C| + 1) 0
  have hp : 0 ≤ |C| + 1 := by positivity
  simp only [linearConnection, norm_smul, norm_quatI, mul_one, Real.norm_eq_abs,
    abs_of_nonneg hp] at h
  linarith [le_abs_self C]

/-- The construction does not narrow the structure group to an abelian one. -/
theorem linearConnection_noncommuting :
    ¬ Commute (linearConnection.A₁ 1 1) (linearConnection.A₂ 1 1) := by
  simpa [linearConnection] using quatI_not_commute_quatJ

/-- The coefficient includes the growing base velocity, rather than a chosen zero tangent. -/
theorem linearConnection_along_parabola (T t : ℝ) :
    linearConnection.along (C1PathOn.parabola T) t =
      (2 * t ^ 3) • quatI + t • quatJ := by
  simp only [ContinuousPlanarConnection.along, linearConnection, C1PathOn.parabola,
    smul_smul, one_mul, id_eq]
  congr 2
  ring

/-- An inhabited nonabelian lift from a nonidentity starting point, with both
unbounded fields and an unbounded velocity. All finite nonnegative horizons work. -/
theorem exists_parabola_lift {T : ℝ} (hT : 0 ≤ T) :
    ∃ g : ℝ → Quaternion ℝ, g 0 = quatI ∧
      linearConnection.HorizontalAlong (C1PathOn.parabola T) g ∧
      ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary (Quaternion ℝ) :=
  linearConnection.exists_horizontalAlong_from (C1PathOn.parabola T) hT
    ⟨quatI, quatI_mem_unitary⟩

example : ∃ g : ℝ → Quaternion ℝ, g 0 = quatI ∧
    linearConnection.HorizontalAlong (C1PathOn.parabola 1) g ∧
    ∀ t ∈ Icc (0 : ℝ) 1, g t ∈ unitary (Quaternion ℝ) :=
  exists_parabola_lift (by norm_num)

-- The closed-interval theorem includes the singleton interval; no strict-positivity escape.
example : ∃ g : ℝ → Quaternion ℝ, g 0 = quatI ∧
    linearConnection.HorizontalAlong (C1PathOn.parabola 0) g ∧
    ∀ t ∈ Icc (0 : ℝ) 0, g t ∈ unitary (Quaternion ℝ) :=
  exists_parabola_lift le_rfl

-- Regression: the old curved example works from a nonidentity quaternion too.
example : ∃ g : ℝ → Quaternion ℝ, g 0 = quatJ ∧
    circleConnection.HorizontalAlong BoundedC1Path.circle Real.pi g ∧
    ∀ t ∈ Icc (0 : ℝ) Real.pi, g t ∈ unitary (Quaternion ℝ) :=
  circleConnection.exists_horizontalAlong_from BoundedC1Path.circle Real.pi_pos.le
    ⟨quatJ, quatJ_mem_unitary⟩

example : quatI ≠ (1 : Quaternion ℝ) := by
  intro h
  have hi := congrArg (fun q : Quaternion ℝ => q.re) h
  change (0 : ℝ) = 1 at hi
  norm_num at hi

assert_pure_kernel PlanarConnection.exists_horizontalAlong_from
assert_pure_kernel C1PathOn.parabola
assert_pure_kernel C1PathOn.parabola_velocity_unbounded
assert_pure_kernel linearConnection_smooth
assert_pure_kernel linearConnection_unbounded
assert_pure_kernel linearConnection_noncommuting
assert_pure_kernel linearConnection_along_parabola
assert_pure_kernel exists_parabola_lift

/-! ## Right-multiplication equivariance, constant base paths, and flat connection

In a principal bundle, horizontal lifts are right-equivariant under the structure
group: if `g` is a horizontal lift along `γ`, then for any constant `c : 𝔸`,
`t ↦ g t * c` is also a horizontal lift along `γ`. Consequently, every horizontal
lift `h` on `[0, T]` factors uniquely through the unit-initial lift `g` (`g 0 = 1`)
as `h t = g t * h 0`.

Furthermore, over a constant base path `C1PathOn.const T x₀ y₀` (or under the flat
zero connection `ContinuousPlanarConnection.zero`), every constant fibre curve is
horizontal and every horizontal lift is constant on `[0, T]`, directly resolving the
`HorizontalLiftChoice.live_pair_unsat` obstruction once the velocity is a genuine
derivative.
-/

namespace ContinuousPlanarConnection

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- **Right-action equivariance of horizontal lifts.** Right multiplication by a
constant `c : 𝔸` preserves `HorizontalAlong`. -/
theorem HorizontalAlong.mul_const {P : ContinuousPlanarConnection 𝔸} {T : ℝ}
    {γ : C1PathOn T} {g : ℝ → 𝔸} (hg : P.HorizontalAlong γ g) (c : 𝔸) :
    P.HorizontalAlong γ (fun t => g t * c) := by
  intro t ht
  have h1 := (hg t ht).mul (hasDerivWithinAt_const t (Icc (0 : ℝ) T) c)
  simp only [mul_zero, add_zero, neg_mul, mul_assoc] at h1
  convert h1 using 1 <;> rfl

/-- **Fundamental-solution factorization.** Any horizontal lift `h` along `γ`
agrees on `[0, T]` with the unit-initial horizontal lift `g` (`g 0 = 1`) right-multiplied
by `h 0`. -/
theorem horizontalAlong_eqOn_mul_init (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (γ : C1PathOn T) {g h : ℝ → 𝔸} (hg : P.HorizontalAlong γ g) (hg0 : g 0 = 1)
    (hh : P.HorizontalAlong γ h) :
    EqOn h (fun t => g t * h 0) (Icc (0 : ℝ) T) :=
  P.horizontalAlong_unique γ hh
    (ContinuousPlanarConnection.HorizontalAlong.mul_const hg (h 0)) (by simp [hg0])

end ContinuousPlanarConnection

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Right-multiplication equivariance for the globally bounded `PlanarConnection` interface. -/
theorem PlanarConnection.HorizontalAlong.mul_const {P : PlanarConnection 𝔸}
    {γ : BoundedC1Path} {T : ℝ} {g : ℝ → 𝔸} (hg : P.HorizontalAlong γ T g) (c : 𝔸) :
    P.HorizontalAlong γ T (fun t => g t * c) :=
  (P.horizontalAlong_onInterval_iff γ T (fun t => g t * c)).mp
    (ContinuousPlanarConnection.HorizontalAlong.mul_const
      ((P.horizontalAlong_onInterval_iff γ T g).mpr hg) c)

/-- A constant planar path `(x₀, y₀)` on `[0, T]` with proved zero velocity. -/
def C1PathOn.const (T x₀ y₀ : ℝ) : C1PathOn T where
  x := fun _ => x₀
  y := fun _ => y₀
  vx := fun _ => 0
  vy := fun _ => 0
  dx := fun t _ => hasDerivWithinAt_const t (Icc (0 : ℝ) T) x₀
  dy := fun t _ => hasDerivWithinAt_const t (Icc (0 : ℝ) T) y₀
  cont_vx := continuousOn_const
  cont_vy := continuousOn_const

namespace ContinuousPlanarConnection

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Pulling back any connection along a constant base path gives `0`. -/
@[simp] theorem along_const (P : ContinuousPlanarConnection 𝔸) (T x₀ y₀ t : ℝ) :
    P.along (C1PathOn.const T x₀ y₀) t = 0 := by
  simp [along, C1PathOn.const]

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Every constant fibre curve `fun _ => a` is a horizontal lift over a constant base path. -/
theorem horizontalAlong_const (P : ContinuousPlanarConnection 𝔸) (T x₀ y₀ : ℝ) (a : 𝔸) :
    P.HorizontalAlong (C1PathOn.const T x₀ y₀) (fun _ => a) := by
  intro t _
  simpa [along_const] using hasDerivWithinAt_const t (Icc (0 : ℝ) T) a

/-- Every horizontal lift over a constant base path is constant on `[0, T]`. -/
theorem eqOn_const_of_horizontalAlong_const (P : ContinuousPlanarConnection 𝔸) {T : ℝ}
    (x₀ y₀ : ℝ) {g : ℝ → 𝔸} (hg : P.HorizontalAlong (C1PathOn.const T x₀ y₀) g) :
    EqOn g (fun _ => g 0) (Icc (0 : ℝ) T) :=
  P.horizontalAlong_unique (C1PathOn.const T x₀ y₀) hg
    (P.horizontalAlong_const T x₀ y₀ (g 0)) rfl

/-- The flat zero connection on the plane (`A₁ = 0`, `A₂ = 0`). -/
def zero : ContinuousPlanarConnection 𝔸 where
  A₁ := fun _ _ => 0
  A₂ := fun _ _ => 0
  cont₁ := continuous_const
  cont₂ := continuous_const
  anti₁ := fun _ _ => by simp
  anti₂ := fun _ _ => by simp

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Pulling back the flat zero connection along any $C^1$ path gives `0`. -/
@[simp] theorem along_zero {T : ℝ} (γ : C1PathOn T) (t : ℝ) :
    (zero : ContinuousPlanarConnection 𝔸).along γ t = 0 := by
  simp [along, zero]

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Over the flat zero connection, every constant fibre curve is horizontal along any $C^1$ path. -/
theorem horizontalAlong_zero_const {T : ℝ} (γ : C1PathOn T) (a : 𝔸) :
    (zero : ContinuousPlanarConnection 𝔸).HorizontalAlong γ (fun _ => a) := by
  intro t _
  simpa [along_zero] using hasDerivWithinAt_const t (Icc (0 : ℝ) T) a

/-- Over the flat zero connection, every horizontal lift along any $C^1$ path is
constant on `[0, T]`. -/
theorem eqOn_const_of_horizontalAlong_zero {T : ℝ} (γ : C1PathOn T) {g : ℝ → 𝔸}
    (hg : (zero : ContinuousPlanarConnection 𝔸).HorizontalAlong γ g) :
    EqOn g (fun _ => g 0) (Icc (0 : ℝ) T) :=
  (zero : ContinuousPlanarConnection 𝔸).horizontalAlong_unique γ hg
    (horizontalAlong_zero_const γ (g 0)) rfl

end ContinuousPlanarConnection

example : EqOn (fun _ : ℝ => quatI) (fun _ : ℝ => quatI) (Icc (0 : ℝ) 1) :=
  linearConnection.eqOn_const_of_horizontalAlong_const 0 0
    (linearConnection.horizontalAlong_const 1 0 0 quatI)

#check C1PathOn
#check ContinuousPlanarConnection.exists_horizontalAlong_from
#check ContinuousPlanarConnection.horizontalAlong_unique
#check ContinuousPlanarConnection.horizontalAlong_eqOn_mul_init
#check ContinuousPlanarConnection.eqOn_const_of_horizontalAlong_const
assert_pure_kernel C1PathOn.hasDerivWithinAt
assert_pure_kernel C1PathOn.continuousOn
assert_pure_kernel BoundedC1Path.onInterval
assert_pure_kernel PlanarConnection.toContinuous
assert_pure_kernel ContinuousPlanarConnection.along_bounded
assert_pure_kernel ContinuousPlanarConnection.total_hasDerivWithinAt
assert_pure_kernel ContinuousPlanarConnection.exists_horizontalAlong_from
assert_pure_kernel ContinuousPlanarConnection.horizontalAlong_unique
assert_pure_kernel ContinuousPlanarConnection.not_horizontalAlong_of_ne
assert_pure_kernel PlanarConnection.horizontalAlong_onInterval_iff
assert_pure_kernel ContinuousPlanarConnection.HorizontalAlong.mul_const
assert_pure_kernel ContinuousPlanarConnection.horizontalAlong_eqOn_mul_init
assert_pure_kernel PlanarConnection.HorizontalAlong.mul_const
assert_pure_kernel C1PathOn.const
assert_pure_kernel ContinuousPlanarConnection.along_const
assert_pure_kernel ContinuousPlanarConnection.horizontalAlong_const
assert_pure_kernel ContinuousPlanarConnection.eqOn_const_of_horizontalAlong_const
assert_pure_kernel ContinuousPlanarConnection.zero
assert_pure_kernel ContinuousPlanarConnection.along_zero
assert_pure_kernel ContinuousPlanarConnection.horizontalAlong_zero_const
assert_pure_kernel ContinuousPlanarConnection.eqOn_const_of_horizontalAlong_zero

end PhysProof.UnitaryBundleLift
