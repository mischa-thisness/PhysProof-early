/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import PhysProof.Util.AssertPureKernel

/-!
# Actual base velocity in planar unitary transport

A proposed interface for the horizontal-lift statement repair. A bounded C1
path supplies its *proved* velocity to A(γ(t))γ'(t). The existing nonabelian
solver then gives existence and uniqueness on the same closed interval, with
unitarity at every point. No chosen topological velocity or ODE axiom is used.

Scope: a single global trivialization, bounded continuous planar gauge fields,
globally bounded C1 velocities, and initial fibre value 1. The circle example
uses constant (hence smooth) quaternion-valued fields. This is not yet a smooth
principal-connection interface, a change-of-chart theorem, arbitrary initial
fibre transport, or a replacement for Connection.lean's inconsistent pair.
Those public statements and their regression remain unchanged.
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
  bound_vx := fun t => by simpa using Real.abs_cos_le_one t
  bound_vy := fun t => by simpa using Real.abs_sin_le_one t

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
end PhysProof.UnitaryBundleLift
