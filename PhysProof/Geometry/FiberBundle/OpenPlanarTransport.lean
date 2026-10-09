/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.SmoothPlanarConnection

/-!
# Transport on genuinely open planar chart domains

Coefficients and frames need only be smooth on their stated open domain.
The velocity is the actual derivative on a closed time interval. Compactness
supplies the coefficient bound, and the existing linear solver supplies both
existence and uniqueness. Values outside a domain are unconstrained representatives.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped NNReal

namespace PhysProof.UnitaryBundleLift

/-- A planar path with its actual continuous velocity on `[a,b]`. -/
structure IntervalPath (a b : ℝ) where
  pos : ℝ → ℝ × ℝ
  vel : ℝ → ℝ × ℝ
  deriv : ∀ t ∈ Icc a b, HasDerivWithinAt pos (vel t) (Icc a b) t
  cont_vel : ContinuousOn vel (Icc a b)

namespace IntervalPath
variable {a b c d : ℝ}

/-- Differentiability supplies continuity of the path itself. -/
theorem continuousOn (γ : IntervalPath a b) : ContinuousOn γ.pos (Icc a b) :=
  HasDerivWithinAt.continuousOn γ.deriv

/-- Restrict time without extending either the path or its derivative. -/
def restrict (γ : IntervalPath a b) (h : Icc c d ⊆ Icc a b) : IntervalPath c d where
  pos := γ.pos
  vel := γ.vel
  deriv := fun t ht => (γ.deriv t (h ht)).mono h
  cont_vel := γ.cont_vel.mono h

/-- The previously constructed finite paths inhabit the new interval interface. -/
def ofC1Path {T : ℝ} (γ : C1PathOn T) : IntervalPath 0 T where
  pos := fun t => (γ.x t, γ.y t)
  vel := fun t => (γ.vx t, γ.vy t)
  deriv := fun _ ht => γ.hasDerivWithinAt ht
  cont_vel := γ.cont_vx.prodMk γ.cont_vy
end IntervalPath

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- A smooth anti-Hermitian connection one-form on an open planar domain.
No global bound or smooth extension is an input. -/
structure OpenPlanarConnection (𝔸 : Type*) [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
    [StarRing 𝔸] where
  domain : Set (ℝ × ℝ)
  isOpen_domain : IsOpen domain
  form : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] 𝔸
  smooth : ContDiffOn ℝ ⊤ form domain
  anti : ∀ x ∈ domain, ∀ v, star (form x v) = -form x v

namespace OpenPlanarConnection
variable {a b c d : ℝ}

/-- Pullback along the proved velocity, not a selected topological tangent. -/
def along (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b) (t : ℝ) : 𝔸 :=
  P.form (γ.pos t) (γ.vel t)

/-- The path lies in this chart throughout its closed time window. -/
def Contains (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b) : Prop :=
  MapsTo γ.pos (Icc a b) P.domain

/-- The actual horizontal ODE, on the same interval as the base derivative. -/
def Horizontal (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b) (g : ℝ → 𝔸) : Prop :=
  ∀ t ∈ Icc a b, HasDerivWithinAt g (-(P.along γ t * g t)) (Icc a b) t

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Local smoothness and the base path give a continuous pulled-back coefficient. -/
theorem along_continuousOn (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (h : P.Contains γ) : ContinuousOn (P.along γ) (Icc a b) :=
  (P.smooth.continuousOn.comp γ.continuousOn h).clm_apply γ.cont_vel

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The solver's finite bound follows from compactness of the time window. -/
theorem along_bounded (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (h : P.Contains γ) : ∃ C : ℝ≥0, ∀ t ∈ Icc a b, ‖P.along γ t‖₊ ≤ C := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn (P.along_continuousOn γ h)
  refine ⟨⟨max C 0, le_max_right _ _⟩, fun t ht => ?_⟩
  exact_mod_cast (hC t ht).trans (le_max_left C 0)

/-- Every contained path window has a unitary lift from every unitary start. -/
theorem exists_horizontal [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸)
    (γ : IntervalPath a b) (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) :
    ∃ g : ℝ → 𝔸, g a = (z : 𝔸) ∧ P.Horizontal γ g ∧
      ∀ t ∈ Icc a b, g t ∈ unitary 𝔸 := by
  obtain ⟨C, hC⟩ := P.along_bounded γ h
  obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)) hab C
    (fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 _).trans
      (by exact_mod_cast hC t ht))
    (fun x => by simpa only [ContinuousLinearMap.mul_apply'] using
      ((P.along_continuousOn γ h).mul continuousOn_const).neg) (z : 𝔸)
  have hg : P.Horizontal γ g := fun t ht => by
    simpa only [ContinuousLinearMap.mul_apply'] using hgd t ht
  exact ⟨g, hg0, hg, matrixLift_mem_unitary_Icc _ g C hC
    (fun t ht => P.anti _ (h ht) _) hg (by rw [hg0]; exact z.2)⟩

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Gronwall uniqueness is equality throughout the window, including endpoints. -/
theorem horizontal_unique (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (h : P.Contains γ) {g k : ℝ → 𝔸} (hg : P.Horizontal γ g)
    (hk : P.Horizontal γ k) (h0 : g a = k a) : EqOn g k (Icc a b) := by
  obtain ⟨C, hC⟩ := P.along_bounded γ h
  exact horizontalLift_Icc_unique_of_linear
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)) C
    (fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 _).trans
      (by exact_mod_cast hC t (Ico_subset_Icc_self ht))) hg hk h0

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Restricting a solution retains the genuine derivative equation. -/
theorem Horizontal.restrict {P : OpenPlanarConnection 𝔸} {γ : IntervalPath a b}
    {g : ℝ → 𝔸} (hg : P.Horizontal γ g) (h : Icc c d ⊆ Icc a b) :
    P.Horizontal (γ.restrict h) g := fun t ht => (hg t (h ht)).mono h

/-- A selected solution, with no significance attached to values off the interval. -/
def lift [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) : ℝ → 𝔸 :=
  (P.exists_horizontal γ hab h z).choose

theorem lift_spec [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) :
    P.lift γ hab h z a = (z : 𝔸) ∧ P.Horizontal γ (P.lift γ hab h z) ∧
      ∀ t ∈ Icc a b, P.lift γ hab h z t ∈ unitary 𝔸 :=
  (P.exists_horizontal γ hab h z).choose_spec

/-- Endpoint transport is independent of the selected ODE solution by uniqueness. -/
def transport [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) : unitary 𝔸 :=
  ⟨P.lift γ hab h z b, (P.lift_spec γ hab h z).2.2 b ⟨hab, le_rfl⟩⟩

/-- Any solution computes the same endpoint; this is the choice-independence theorem. -/
theorem transport_eq [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸) (γ : IntervalPath a b)
    (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) {g : ℝ → 𝔸}
    (hg : P.Horizontal γ g) (h0 : g a = (z : 𝔸)) :
    (P.transport γ hab h z : 𝔸) = g b :=
  P.horizontal_unique γ h (P.lift_spec γ hab h z).2.1 hg
    ((P.lift_spec γ hab h z).1.trans h0.symm) ⟨hab, le_rfl⟩

/-- A zero-length path segment transports by the identity. -/
theorem transport_refl [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸)
    (γ : IntervalPath a a) (h : P.Contains γ) (z : unitary 𝔸) :
    P.transport γ le_rfl h z = z :=
  Subtype.ext (P.lift_spec γ le_rfl h z).1

/-- Splitting a chart-contained window at any point preserves its transport.
The proof restricts an actual solution and uses uniqueness on both pieces. -/
theorem transport_split [CompleteSpace 𝔸] (P : OpenPlanarConnection 𝔸)
    (γ : IntervalPath a b) (h : P.Contains γ) (hac : a ≤ c) (hcb : c ≤ b)
    (z : unitary 𝔸) :
    P.transport (γ.restrict (Icc_subset_Icc hac le_rfl)) hcb
      (fun _ ht => h ((Icc_subset_Icc hac le_rfl) ht))
      (P.transport (γ.restrict (Icc_subset_Icc le_rfl hcb)) hac
        (fun _ ht => h ((Icc_subset_Icc le_rfl hcb) ht)) z) =
      P.transport γ (hac.trans hcb) h z := by
  let g := P.lift γ (hac.trans hcb) h z
  have hg := P.lift_spec γ (hac.trans hcb) h z
  have hleft := P.transport_eq (γ.restrict (Icc_subset_Icc le_rfl hcb)) hac
    (fun _ ht => h ((Icc_subset_Icc le_rfl hcb) ht)) z
    (hg.2.1.restrict (Icc_subset_Icc le_rfl hcb)) hg.1
  apply Subtype.ext
  exact P.transport_eq (γ.restrict (Icc_subset_Icc hac le_rfl)) hcb
    (fun _ ht => h ((Icc_subset_Icc hac le_rfl) ht)) _
    (hg.2.1.restrict (Icc_subset_Icc hac le_rfl)) hleft.symm

#check exists_horizontal
#check transport_split
assert_pure_kernel exists_horizontal
assert_pure_kernel horizontal_unique
assert_pure_kernel transport_split
end OpenPlanarConnection
end PhysProof.UnitaryBundleLift
