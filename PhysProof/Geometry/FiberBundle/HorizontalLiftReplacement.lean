/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedAtlasHolonomy
import PhysProof.Geometry.FiberBundle.MatrixHorizontalLift

/-!
# Legacy-shaped horizontal-lift pair on a normed-base atlas, and the `U(n)` carrier

The legacy markers `horizontalLift_exists_unconditional` and `horizontalLift_unique`
(`Connection.lean`) cannot be proved as typed: their velocity is a `Classical.choose`
and their connection form is the identity on coordinates (`HorizontalLiftChoice`).
On the corrected types of `NormedBaseAtlas.lean` the joint statement is already proved
as `NormedTransportAtlas.existsUnique_horizontal`.

This module states the pair in the legacy SHAPE (fix the bundle, quantify over every
path) on those corrected types, gives them a real use site, and instantiates the
structure-group carrier on matrices. Nothing here replaces, edits or closes any
declaration; the statements are counterparts and a proposed shape for the open
decision s920-horizontal-lift-restatement. The module path was fixed by the
coordination claim, from the original triage proposal, and is not a claim that
anything is replaced; a rename to a neutral path (for example
`NormedAtlasLegacyShape.lean`) is requested as a precondition of integration.

## The legacy-shaped pair (`NormedTransportAtlas` namespace)

* `CoversBase B`: every base point lies in some chart domain.
* `horizontal_exists_of_start`: from every start there is a horizontal section.
* `horizontal_eq_of_start`: two horizontal sections with the same start agree.
  Both are the halves of `existsUnique_horizontal` under the bundle-level cover; the
  path-level statement (`B.Covers γ`) is `existsUnique_horizontal` itself, which is
  strictly stronger. These add no new mathematics; they fix the shape.
* The constant-path consumer, the counterpart of the legacy
  `parallelTransport_const_loop` (whose only use of `horizontalLift_unique` is
  "a horizontal lift of a constant path is constant"):
  `horizontal_const_of_const` (routed through `horizontal_eq_of_start`),
  `horizontal_const_of_mem_chart` (needs a chart only at the one base point),
  `gluedLift_const` and `itinerary_eval_const` (no cover hypothesis at all).
  Transport along a constant path itself is `transport_const` in
  `NormedAtlasHolonomy.lean`.

## Controls

* `fourDim_coversBase`: the inhabited two-chart quaternion atlas over `ℝ⁴` satisfies
  `CoversBase`.
* Mutants: `uniqueness_fails_without_cover` and `const_fails_without_chart`. With an
  atlas whose only chart is empty, horizontality is vacuous and both uniqueness and
  the constant-path theorem are false. This shows the cover cannot be dropped; it
  does not show `CoversBase` is minimal (the path-level cover suffices).
* `flipped_not_horizontal` and `flipped_control_inhabited`: on the `ℝ⁴` atlas a
  section that equals a horizontal one at `t = 0` but is negated at `t = 1` is not
  horizontal, so horizontality discriminates between sections.
* `const_not_horizontal` (chart level) and `const_section_not_horizontal` (atlas
  level, on the two-chart `ℝ⁴` atlas, where `horizontal_const_of_const` lives): over
  the non-constant four-coordinate path a constant curve or section is not
  horizontal, so "horizontal over a constant path implies constant" is not "every
  horizontal curve is constant" in disguise. `horizontal_lift_not_const`: the unique
  horizontal section of `FourDimAtlasExample.unique_lift` from any start is not the
  constant section.

## The `U(n)` carrier (`UnitaryMatrixAtlas` namespace)

Under the scoped L2 operator norm, `Matrix n n ℂ` meets all six requirements on `𝔸`
for every finite `n` (`un_existsUnique`). At `n = 2` a nonzero, noncommuting,
traceless `su(2)` four-form over `ℝ⁴` gives `u2_existsUnique`, and its chart-level
lift stays in `SU(2)` (`su2_stay`, through the norm-free `matrixLift_det_one`).

## What this does not prove

* It does not prove, close, edit or re-point `horizontalLift_exists_unconditional`
  or `horizontalLift_unique`, and changes no count. Whether these shapes replace the
  legacy pair is the open decision s920-horizontal-lift-restatement.
* The base is a real normed space, not a manifold; the forms and frames are
  analytic (`ContDiffOn ℝ ⊤` is the order `ω` here), not merely `C^∞`.
* `SU(n)` is reached only at chart level for the one `su(2)` example. `SU(n)`-valued
  fibres, or `SU(n)` membership of the glued atlas lift, are not built. The unit
  quaternions already are `SU(2)`. `un_existsUnique` is `existsUnique_horizontal` at
  `𝔸 := Matrix n n ℂ`: its content is that the six instances resolve, so the carrier
  admits `n ≥ 3`; no atlas with `n ≥ 3` is built here.
-/
set_option autoImplicit false
noncomputable section
open Set

namespace PhysProof.UnitaryBundleLift

namespace NormedTransportAtlas
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] [CompleteSpace 𝔸]
  {F : E → Type*} {ι : Type*}

/-- The bundle-level cover: every base point lies in some chart domain. Every bundle
atlas satisfies this; it is stronger than the path-level `B.Covers γ`. -/
def CoversBase (B : NormedTransportAtlas E 𝔸 F ι) : Prop :=
  ∀ x : E, ∃ i, x ∈ (B.connection i).domain

/-- **Legacy-shaped existence** (shape of `horizontalLift_exists_unconditional`): over
a covering atlas, every `C¹` base path has a horizontal section from every start.
This is `.exists` of `existsUnique_horizontal`. -/
theorem horizontal_exists_of_start (B : NormedTransportAtlas E 𝔸 F ι) (hB : B.CoversBase)
    {a b : ℝ} (hab : a ≤ b) (γ : BaseIntervalPath E a b) (z : F (γ.pos a)) :
    ∃ f : (t : Icc a b) → F (γ.pos t), B.IsHorizontal γ f ∧ f ⟨a, le_rfl, hab⟩ = z :=
  (B.existsUnique_horizontal γ hab (fun t _ => hB (γ.pos t)) z).exists

/-- **Legacy-shaped uniqueness** (shape of `horizontalLift_unique`; K&N I,
Prop. II.3.1, uniqueness half, at this grade): two horizontal sections over the same
`C¹` base path with the same start agree at every time. This is the uniqueness half
of `existsUnique_horizontal` under the bundle-level cover. -/
theorem horizontal_eq_of_start (B : NormedTransportAtlas E 𝔸 F ι) (hB : B.CoversBase)
    {a b : ℝ} (hab : a ≤ b) (γ : BaseIntervalPath E a b)
    {f₁ f₂ : (t : Icc a b) → F (γ.pos t)}
    (h₁ : B.IsHorizontal γ f₁) (h₂ : B.IsHorizontal γ f₂)
    (h0 : f₁ ⟨a, le_rfl, hab⟩ = f₂ ⟨a, le_rfl, hab⟩) : ∀ t, f₁ t = f₂ t :=
  congrFun ((B.existsUnique_horizontal γ hab (fun t _ => hB (γ.pos t)) _).unique
    ⟨h₁, rfl⟩ ⟨h₂, h0.symm⟩)

/-- The `[0, 1]` form of `horizontal_exists_of_start`, on the legacy interval. -/
theorem horizontal_exists_of_start_unit (B : NormedTransportAtlas E 𝔸 F ι)
    (hB : B.CoversBase) (γ : BaseIntervalPath E 0 1) (z : F (γ.pos 0)) :
    ∃ f : (t : Icc (0 : ℝ) 1) → F (γ.pos t),
      B.IsHorizontal γ f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z :=
  B.horizontal_exists_of_start hB zero_le_one γ z

/-- The `[0, 1]` form of `horizontal_eq_of_start`, on the legacy interval. -/
theorem horizontal_eq_of_start_unit (B : NormedTransportAtlas E 𝔸 F ι)
    (hB : B.CoversBase) (γ : BaseIntervalPath E 0 1)
    {f₁ f₂ : (t : Icc (0 : ℝ) 1) → F (γ.pos t)}
    (h₁ : B.IsHorizontal γ f₁) (h₂ : B.IsHorizontal γ f₂)
    (h0 : f₁ ⟨0, le_rfl, zero_le_one⟩ = f₂ ⟨0, le_rfl, zero_le_one⟩) : ∀ t, f₁ t = f₂ t :=
  B.horizontal_eq_of_start hB zero_le_one γ h₁ h₂ h0

/-- **Constant-path consumer, through the legacy-shaped uniqueness.** Over a covering
atlas every horizontal section over a constant path is constant. The step that uses
uniqueness is exactly the one the legacy `parallelTransport_const_loop` takes from
`horizontalLift_unique`. -/
theorem horizontal_const_of_const (B : NormedTransportAtlas E 𝔸 F ι) (hB : B.CoversBase)
    (x : E) {a b : ℝ} (hab : a ≤ b)
    {f : (t : Icc a b) → F ((BaseIntervalPath.const x a b).pos t)}
    (hf : B.IsHorizontal (BaseIntervalPath.const x a b) f) : ∀ t, f t = f ⟨a, le_rfl, hab⟩ :=
  B.horizontal_eq_of_start hB hab (BaseIntervalPath.const x a b) hf
    (B.isHorizontal_const x (f ⟨a, le_rfl, hab⟩)) rfl

/-- Transport along a constant path is the identity for every itinerary. No cover
hypothesis is needed: an itinerary already supplies the charts. -/
theorem gluedLift_const (B : NormedTransportAtlas E 𝔸 F ι) (x : E) {a b : ℝ}
    (q : B.Itinerary (BaseIntervalPath.const x a b) a b) (z : F x) (t : Icc a b) :
    B.gluedLift (BaseIntervalPath.const x a b) q z t = z :=
  (congrFun (B.horizontal_unique (BaseIntervalPath.const x a b) q z (f := fun _ => z)
    (B.isHorizontal_const x z) rfl) t).symm

/-- The sharp form of `horizontal_const_of_const`: a chart at the single base point `x`
suffices. -/
theorem horizontal_const_of_mem_chart (B : NormedTransportAtlas E 𝔸 F ι)
    (x : E) (hx : ∃ i, x ∈ (B.connection i).domain) {a b : ℝ} (hab : a ≤ b)
    {f : (t : Icc a b) → F ((BaseIntervalPath.const x a b).pos t)}
    (hf : B.IsHorizontal (BaseIntervalPath.const x a b) f) :
    ∀ t, f t = f ⟨a, le_rfl, hab⟩ := by
  let q := Classical.choice (B.exists_itinerary (BaseIntervalPath.const x a b) hab
    (fun _ _ => hx))
  have h := B.horizontal_unique (BaseIntervalPath.const x a b) q (f ⟨a, le_rfl, hab⟩) hf rfl
  intro t
  rw [h]
  exact (B.gluedLift_const x q _ t).trans (B.gluedLift_const x q _ _).symm

/-- Itinerary evaluation along a constant path is the identity. -/
theorem itinerary_eval_const (B : NormedTransportAtlas E 𝔸 F ι) (x : E) {a b : ℝ}
    (q : B.Itinerary (BaseIntervalPath.const x a b) a b) (z : F x) : q.eval z = z :=
  (B.gluedLift_final (BaseIntervalPath.const x a b) q z).symm.trans (B.gluedLift_const x q z _)

end NormedTransportAtlas

/-! ## Controls on the inhabited two-chart `ℝ⁴` atlas, and the empty-chart mutant -/

namespace AtlasLegacyShapeExample
open NormedTransportAtlas

/-- Non-vacuity: the two-chart non-abelian `ℝ⁴` atlas covers the whole base. -/
theorem fourDim_coversBase : FourDimAtlasExample.atlas.CoversBase := by
  intro x
  by_cases h : x 0 < 3 / 4
  · exact ⟨false, h⟩
  · exact ⟨true, by change (1 : ℝ) / 4 < x 0; push Not at h; linarith⟩

/-- The legacy-shaped uniqueness instantiated on the inhabited atlas. -/
example (f₁ f₂ : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ))
    (h₁ : FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f₁)
    (h₂ : FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f₂)
    (h0 : f₁ ⟨0, le_rfl, zero_le_one⟩ = f₂ ⟨0, le_rfl, zero_le_one⟩) : f₁ = f₂ :=
  funext (FourDimAtlasExample.atlas.horizontal_eq_of_start_unit fourDim_coversBase _ h₁ h₂ h0)

/-- The legacy-shaped existence instantiated on the inhabited atlas. -/
example (z : unitary (Quaternion ℝ)) :
    ∃ f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f ∧
        f ⟨0, le_rfl, zero_le_one⟩ = z :=
  FourDimAtlasExample.atlas.horizontal_exists_of_start_unit fourDim_coversBase _ z

theorem unitary_ne_neg (u : unitary (Quaternion ℝ)) : u ≠ -u := by
  intro h
  have h1 : ((u : Quaternion ℝ)) = -(u : Quaternion ℝ) := congrArg Subtype.val h
  have h2 : (u : Quaternion ℝ) = 0 := by
    have : (2 : ℝ) • (u : Quaternion ℝ) = 0 := by rw [two_smul]; nth_rewrite 1 [h1]; simp
    exact (smul_eq_zero.mp this).resolve_left (by norm_num)
  have h3 := Unitary.star_mul_self_of_mem u.2
  rw [h2, mul_zero] at h3
  exact zero_ne_one h3

/-- The section that agrees with `f` except at `t = 1`, where it is negated. -/
def flipAtOne (f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ)) :
    (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ) :=
  fun t => if (t : ℝ) = 1 then -(f t) else f t

/-- **Discriminating control**: on the covering `ℝ⁴` atlas, flipping a horizontal
section at `t = 1` destroys horizontality. -/
theorem flipped_not_horizontal {f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ)}
    (hf : FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f) :
    ¬ FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path (flipAtOne f) := by
  intro hflip
  have h0 : f ⟨0, le_rfl, zero_le_one⟩ = flipAtOne f ⟨0, le_rfl, zero_le_one⟩ := by
    simp [flipAtOne]
  have h := FourDimAtlasExample.atlas.horizontal_eq_of_start fourDim_coversBase zero_le_one
    NormedBaseExample.path (f₁ := f) (f₂ := flipAtOne f) hf hflip h0 ⟨1, zero_le_one, le_rfl⟩
  have h1 : flipAtOne f ⟨1, zero_le_one, le_rfl⟩ = -(f ⟨1, zero_le_one, le_rfl⟩) := by
    simp [flipAtOne]
  rw [h1] at h
  exact unitary_ne_neg _ h

/-- Non-vacuity of the control: horizontal sections exist from every start, and each
one's flip is not horizontal. -/
theorem flipped_control_inhabited (z : unitary (Quaternion ℝ)) :
    ∃ f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f ∧
      f ⟨0, le_rfl, zero_le_one⟩ = z ∧
      ¬ FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path (flipAtOne f) := by
  obtain ⟨f, hf, h0⟩ := (FourDimAtlasExample.unique_lift z).exists
  exact ⟨f, hf, h0, flipped_not_horizontal hf⟩

/-- An atlas over `ℝ⁴` whose single chart has EMPTY domain. -/
def emptyAtlas : NormedTransportAtlas NormedBaseExample.Base (Quaternion ℝ)
    (fun _ => unitary (Quaternion ℝ)) Unit :=
  .ofFrames NormedBaseExample.connection rfl (fun _ => BaseUnitaryFrame.identity)
    (fun _ => ∅) (fun _ => isOpen_empty)

/-- With no chart around, horizontality is vacuous: every section is "horizontal". -/
theorem emptyAtlas_horizontal {a b : ℝ} (γ : BaseIntervalPath NormedBaseExample.Base a b)
    (f : (t : Icc a b) → unitary (Quaternion ℝ)) : emptyAtlas.IsHorizontal γ f := by
  intro c d p
  exact absurd (p.contains c ⟨le_rfl, p.ordered⟩) (notMem_empty _)

/-- A section that is `1` at `t = 0` and `-1` elsewhere. -/
def jump : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ) :=
  fun t => if (t : ℝ) = 0 then 1 else -1

theorem jump_zero : jump ⟨0, le_rfl, zero_le_one⟩ = 1 := by simp [jump]

theorem jump_one : jump ⟨1, zero_le_one, le_rfl⟩ = -1 := by simp [jump]

theorem one_ne_neg_one : (1 : unitary (Quaternion ℝ)) ≠ -1 := by
  simpa using unitary_ne_neg 1

/-- **Mutant**: without the cover, the legacy-shaped uniqueness is FALSE. -/
theorem uniqueness_fails_without_cover :
    ¬ ∀ f₁ f₂ : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      emptyAtlas.IsHorizontal NormedBaseExample.path f₁ →
      emptyAtlas.IsHorizontal NormedBaseExample.path f₂ →
      f₁ ⟨0, le_rfl, zero_le_one⟩ = f₂ ⟨0, le_rfl, zero_le_one⟩ → f₁ = f₂ := by
  intro h
  have hor₁ : emptyAtlas.IsHorizontal NormedBaseExample.path
      (fun _ => (1 : unitary (Quaternion ℝ))) := by
    intro c d p
    exact emptyAtlas_horizontal NormedBaseExample.path (fun _ => 1) p
  have hor₂ : emptyAtlas.IsHorizontal NormedBaseExample.path jump := by
    intro c d p
    exact emptyAtlas_horizontal NormedBaseExample.path jump p
  have heq := h (fun _ => 1) jump hor₁ hor₂ jump_zero.symm
  have h1 := congrFun heq ⟨1, zero_le_one, le_rfl⟩
  rw [jump_one] at h1
  exact one_ne_neg_one h1

/-- **Mutant**: without a chart at the base point, the constant-path theorem is FALSE. -/
theorem const_fails_without_chart :
    ¬ ∀ f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      emptyAtlas.IsHorizontal (BaseIntervalPath.const (0 : NormedBaseExample.Base) 0 1) f →
      ∀ t, f t = f ⟨0, le_rfl, zero_le_one⟩ := by
  intro h
  have h1 := h jump (emptyAtlas_horizontal _ _) ⟨1, zero_le_one, le_rfl⟩
  rw [jump_one, jump_zero] at h1
  exact one_ne_neg_one h1.symm

theorem along_one_imI :
    (NormedBaseExample.connection.along NormedBaseExample.path 1).imI = 8 := by
  simp [OpenBaseConnection.along, NormedBaseExample.connection, NormedBaseExample.path,
    NormedBaseExample.fourForm_apply, Fin.sum_univ_four, NormedBaseExample.generator,
    quatI, quatJ]
  norm_num

/-- **No-disguise control**: over the non-constant four-coordinate path, no constant
unitary curve is horizontal, so the constant-path consumer is not the degenerate
statement "every horizontal curve is constant". -/
theorem const_not_horizontal (z : unitary (Quaternion ℝ)) :
    ¬ NormedBaseExample.connection.Horizontal NormedBaseExample.path
      (fun _ => (z : Quaternion ℝ)) := by
  intro h
  have h1 := h 1 ⟨zero_le_one, le_rfl⟩
  have h2 : HasDerivWithinAt (fun _ : ℝ => (z : Quaternion ℝ)) 0 (Icc (0 : ℝ) 1) 1 :=
    hasDerivWithinAt_const _ _ _
  have hu : UniqueDiffWithinAt ℝ (Icc (0 : ℝ) 1) 1 :=
    uniqueDiffOn_Icc zero_lt_one 1 ⟨zero_le_one, le_rfl⟩
  have he := hu.eq_deriv _ h1 h2
  have hAz : NormedBaseExample.connection.along NormedBaseExample.path 1 * (z : Quaternion ℝ)
      = 0 := neg_eq_zero.mp he
  have hA : NormedBaseExample.connection.along NormedBaseExample.path 1 = 0 := by
    have := congrArg (· * star (z : Quaternion ℝ)) hAz
    simpa [mul_assoc, Unitary.mul_star_self_of_mem z.2] using this
  have := along_one_imI
  rw [hA] at this
  norm_num at this

/-- The lower chart of the `ℝ⁴` atlas uses the identity frame, so its form is the
global `fourForm`. -/
theorem form_false (x v : NormedBaseExample.Base) :
    (FourDimAtlasExample.atlas.connection false).form x v = NormedBaseExample.fourForm x v := by
  simp [FourDimAtlasExample.atlas, NormedTransportAtlas.ofFrames, OpenBaseConnection.onDomain,
    FourDimAtlasExample.frames, BaseUnitaryFrame.gauge, BaseUnitaryFrame.gaugeForm_apply,
    BaseUnitaryFrame.identity, NormedBaseExample.connection]

/-- The `i`-component of the pulled-back coefficient at `t = 1/2` is
`1/2 + 3/32 + 1/32 = 5/8`. -/
theorem along_half_imI :
    (NormedBaseExample.connection.along NormedBaseExample.path (1 / 2)).imI = 5 / 8 := by
  simp [OpenBaseConnection.along, NormedBaseExample.connection, NormedBaseExample.path,
    NormedBaseExample.fourForm_apply, Fin.sum_univ_four, NormedBaseExample.generator,
    quatI, quatJ]
  norm_num

/-- The lower chart (identity frame, domain `x₀ < 3/4`) on `[0, 1/2]` of the
four-coordinate path. -/
def lowerPiece : FourDimAtlasExample.atlas.Piece NormedBaseExample.path 0 (1 / 2) where
  lower := le_rfl
  upper := by norm_num
  ordered := by norm_num
  chart := false
  contains := fun t ht => by
    change t ^ 1 < 3 / 4
    have := ht.2
    rw [pow_one]
    linarith

/-- **Atlas-grade no-disguise control**: on the two-chart `ℝ⁴` atlas, over the
four-coordinate path (which no single chart contains), no constant section is
horizontal. Read in the lower chart on `[0, 1/2]` a constant section has zero
derivative, while the ODE forces `-A(γ(1/2))γ'(1/2) z`, and that coefficient has
`i`-component `5/8 ≠ 0`. So `horizontal_const_of_const` (constant path) is not the
degenerate "every horizontal section is constant" at atlas level. -/
theorem const_section_not_horizontal (z : unitary (Quaternion ℝ)) :
    ¬ FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path (fun _ => z) := by
  intro h
  obtain ⟨g, hg, hgz⟩ := h lowerPiece
  have hgz' : ∀ t ∈ Icc (0 : ℝ) (1 / 2), g t = (z : Quaternion ℝ) := by
    intro t ht
    rw [← hgz t ht]
    change (FourDimAtlasExample.frames false).val (NormedBaseExample.path.pos t) *
      (z : Quaternion ℝ) = _
    simp [FourDimAtlasExample.frames, BaseUnitaryFrame.identity]
  have hmem : (1 / 2 : ℝ) ∈ Icc (0 : ℝ) (1 / 2) := ⟨by norm_num, le_rfl⟩
  have h1 := hg (1 / 2) hmem
  have h2 : HasDerivWithinAt g 0 (Icc (0 : ℝ) (1 / 2)) (1 / 2) :=
    (hasDerivWithinAt_const (1 / 2 : ℝ) _ (z : Quaternion ℝ)).congr
      (fun t ht => hgz' t ht) (hgz' _ hmem)
  have hu : UniqueDiffWithinAt ℝ (Icc (0 : ℝ) (1 / 2)) (1 / 2) :=
    uniqueDiffOn_Icc (by norm_num) _ hmem
  have he := hu.eq_deriv _ h1 h2
  rw [hgz' _ hmem] at he
  have hal : (FourDimAtlasExample.atlas.connection lowerPiece.chart).along
      (NormedBaseExample.path.restrict lowerPiece.subset) (1 / 2) =
      NormedBaseExample.connection.along NormedBaseExample.path (1 / 2) := by
    change (FourDimAtlasExample.atlas.connection false).form _ _ = _
    rw [form_false]
    rfl
  rw [hal] at he
  have hAz : NormedBaseExample.connection.along NormedBaseExample.path (1 / 2) *
      (z : Quaternion ℝ) = 0 := neg_eq_zero.mp he
  have hA : NormedBaseExample.connection.along NormedBaseExample.path (1 / 2) = 0 := by
    have := congrArg (· * star (z : Quaternion ℝ)) hAz
    simpa [mul_assoc, Unitary.mul_star_self_of_mem z.2] using this
  have := along_half_imI
  rw [hA] at this
  norm_num at this

/-- Non-vacuity of the atlas-grade control: from every start the horizontal section
of `FourDimAtlasExample.unique_lift` exists and is not the constant section. -/
theorem horizontal_lift_not_const (z : unitary (Quaternion ℝ)) :
    ∃ f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      FourDimAtlasExample.atlas.IsHorizontal NormedBaseExample.path f ∧
      f ⟨0, le_rfl, zero_le_one⟩ = z ∧ f ≠ fun _ => z := by
  obtain ⟨f, hf, h0⟩ := (FourDimAtlasExample.unique_lift z).exists
  exact ⟨f, hf, h0, fun he => const_section_not_horizontal z (he ▸ hf)⟩

/-- Non-vacuity of the itinerary hypothesis over a constant path on the `ℝ⁴` atlas. -/
theorem fourDim_const_itinerary :
    Nonempty (FourDimAtlasExample.atlas.Itinerary
      (BaseIntervalPath.const (0 : NormedBaseExample.Base) 0 1) 0 1) :=
  FourDimAtlasExample.atlas.exists_itinerary _ zero_le_one
    (fun _ _ => ⟨false, by change (0 : ℝ) < 3 / 4; norm_num⟩)

example (z : unitary (Quaternion ℝ)) :
    (Classical.choice fourDim_const_itinerary).eval z = z :=
  FourDimAtlasExample.atlas.itinerary_eval_const _ _ z

end AtlasLegacyShapeExample

/-! ## The `U(n)` matrix carrier under the L2 operator norm -/

namespace UnitaryMatrixAtlas
open scoped Matrix.Norms.L2Operator

section Generic
variable {n : Type*} [Fintype n] [DecidableEq n]

example : NormedRing (Matrix n n ℂ) := inferInstance
example : NormedAlgebra ℝ (Matrix n n ℂ) := inferInstance
example : StarRing (Matrix n n ℂ) := inferInstance
example : StarModule ℝ (Matrix n n ℂ) := inferInstance
example : ContinuousStar (Matrix n n ℂ) := inferInstance
example : CompleteSpace (Matrix n n ℂ) := inferInstance

/-- **`U(n)` existence and uniqueness**: for every finite `n`, the atlas theorem holds
with structure group `unitary (Matrix n n ℂ) = U(n)`. This is
`existsUnique_horizontal` at `𝔸 := Matrix n n ℂ`; its content is that the instances
above resolve under the L2 operator norm. -/
theorem un_existsUnique {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {F : E → Type*} {ι : Type*}
    (B : NormedTransportAtlas E (Matrix n n ℂ) F ι) {a b : ℝ} (hab : a ≤ b)
    (γ : BaseIntervalPath E a b) (hcover : B.Covers γ) (z : F (γ.pos a)) :
    ∃! f : (t : Icc a b) → F (γ.pos t), B.IsHorizontal γ f ∧ f ⟨a, le_rfl, hab⟩ = z :=
  B.existsUnique_horizontal γ hab hcover z

end Generic

/-- `2 × 2` complex matrices. -/
abbrev M2 := Matrix (Fin 2) (Fin 2) ℂ

/-- `i σ_x`. -/
def X : M2 := !![0, Complex.I; Complex.I, 0]
/-- `i σ_y`. -/
def Y : M2 := !![0, 1; -1, 0]
/-- `i σ_z`. -/
def Z : M2 := !![Complex.I, 0; 0, -Complex.I]

/-- The four `su(2)` coefficients of the form, one per base direction of `ℝ⁴`. -/
def generator : Fin 4 → M2 := ![X, Y, Z, X + Y]

theorem X_anti : star X = -X := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [X, Matrix.star_apply]
theorem Y_anti : star Y = -Y := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [Y, Matrix.star_apply]
theorem Z_anti : star Z = -Z := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [Z, Matrix.star_apply]

theorem generator_anti (i : Fin 4) : star (generator i) = -generator i := by
  fin_cases i
  · simp [generator, X_anti]
  · simp [generator, Y_anti]
  · simp [generator, Z_anti]
  · simp only [generator, Fin.reduceFinMk, Matrix.cons_val, star_add, X_anti, Y_anti]
    abel

theorem generator_trace (i : Fin 4) : Matrix.trace (generator i) = 0 := by
  fin_cases i <;> simp [generator, X, Y, Z, Matrix.trace_fin_two_of]

theorem every_coefficient_nonzero (i : Fin 4) : generator i ≠ 0 := by
  intro h
  fin_cases i
  · have := congrArg (fun M : M2 => M 0 1) h; simp [generator, X] at this
  · have := congrArg (fun M : M2 => M 0 1) h; simp [generator, Y] at this
  · have := congrArg (fun M : M2 => M 0 0) h; simp [generator, Z] at this
  · have := congrArg (fun M : M2 => M 0 1) h
    simp [generator, X, Y, Complex.ext_iff] at this

/-- The coefficients do not commute, so the connection is genuinely non-abelian. -/
theorem coefficients_noncommute : ¬ Commute (generator 0) (generator 1) := by
  intro h
  have := congrArg (fun M : M2 => M 0 0) h.eq
  simp [generator, X, Y, Matrix.mul_apply, Fin.sum_univ_two, Complex.ext_iff] at this
  norm_num at this

/-- The `su(2)`-valued form `A_x(v) = Σᵢ xᵢ vᵢ Tᵢ` on `ℝ⁴`. -/
def fourForm (x : NormedBaseExample.Base) : NormedBaseExample.Base →L[ℝ] M2 :=
  ∑ i : Fin 4, x i • (ContinuousLinearMap.proj i).smulRight (generator i)

@[simp] theorem fourForm_apply (x v : NormedBaseExample.Base) :
    fourForm x v = ∑ i : Fin 4, (x i * v i) • generator i := by
  simp [fourForm, smul_smul]

/-- The global `U(2)` connection on `ℝ⁴` with form `fourForm`. -/
def connection : OpenBaseConnection NormedBaseExample.Base M2 where
  domain := univ
  isOpen_domain := isOpen_univ
  form := fourForm
  smooth := by unfold fourForm; fun_prop
  anti := by
    intro x _ v
    simp only [fourForm_apply, star_sum, star_smul, star_trivial, generator_anti,
      smul_neg, Finset.sum_neg_distrib]

/-- The one-chart `U(2)` atlas over `ℝ⁴` carrying `connection`. -/
def u2Atlas : NormedTransportAtlas NormedBaseExample.Base M2 (fun _ => unitary M2) Unit :=
  .ofFrames connection rfl (fun _ => BaseUnitaryFrame.identity) (fun _ => univ)
    (fun _ => isOpen_univ)

/-- **Nonzero, noncommuting `U(2)` control**: unique horizontal lift along the
four-coordinate polynomial path, for the traceless `su(2)` form above. -/
theorem u2_existsUnique (z : unitary M2) :
    ∃! f : (t : Icc (0 : ℝ) 1) → unitary M2,
      u2Atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z :=
  u2Atlas.existsUnique_horizontal NormedBaseExample.path zero_le_one
    (fun _ _ => ⟨(), mem_univ _⟩) z

/-- Entry extraction is continuous for the L2 operator norm (its topology is the
product topology). -/
def entryL2 (i j : Fin 2) : M2 →L[ℝ] ℂ :=
  ⟨Matrix.entryLinearMap ℝ ℂ i j, (continuous_apply j).comp (continuous_apply i)⟩

theorem along_trace (t : ℝ) :
    Matrix.trace (connection.along NormedBaseExample.path t) = 0 := by
  simp [OpenBaseConnection.along, connection, Matrix.trace_sum, Matrix.trace_smul,
    generator_trace]

/-- **`SU(2)`-stay at chart level**: the `U(2)` lift of the traceless form keeps
determinant one, through the norm-free in-tree `matrixLift_det_one`. This states
existence only; uniqueness of the chart-level lift is
`OpenBaseConnection.horizontal_unique` (not restated here). -/
theorem su2_stay (z : unitary M2) (hz : (z : M2).det = 1) :
    ∃ g : ℝ → M2, g 0 = (z : M2) ∧ connection.Horizontal NormedBaseExample.path g ∧
      ∀ t ∈ Icc (0 : ℝ) 1, g t ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  obtain ⟨g, hg0, hg, hu⟩ :=
    connection.exists_horizontal NormedBaseExample.path zero_le_one (fun _ _ => mem_univ _) z
  refine ⟨g, hg0, hg, fun t ht => Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hu t ht, ?_⟩⟩
  have hcont : ContinuousOn g (Icc 0 1) := HasDerivWithinAt.continuousOn hg
  refine PhysProof.MatrixHorizontalLift.matrixLift_det_one
    (fun s => connection.along NormedBaseExample.path s) 1 g
    (fun s _ => along_trace s)
    (PhysProof.MatrixDeterminantDerivative.continuousOn_det g (Icc 0 1)
      (fun i j => (entryL2 i j).continuous.comp_continuousOn hcont))
    (fun s hs i j => (entryL2 i j).hasFDerivAt.comp_hasDerivWithinAt s
      ((hg s (Ico_subset_Icc_self hs)).mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem hs)))
    (by rw [hg0]; exact hz) t ht

end UnitaryMatrixAtlas

#check @NormedTransportAtlas.horizontal_exists_of_start
#check @NormedTransportAtlas.horizontal_eq_of_start
#check @NormedTransportAtlas.horizontal_const_of_const
#check @NormedTransportAtlas.gluedLift_const
#check @AtlasLegacyShapeExample.uniqueness_fails_without_cover
#check @AtlasLegacyShapeExample.flipped_control_inhabited
#check @AtlasLegacyShapeExample.const_section_not_horizontal
#check @AtlasLegacyShapeExample.horizontal_lift_not_const
#check @UnitaryMatrixAtlas.un_existsUnique
#check @UnitaryMatrixAtlas.u2_existsUnique
#check @UnitaryMatrixAtlas.su2_stay

assert_pure_kernel NormedTransportAtlas.horizontal_exists_of_start
assert_pure_kernel NormedTransportAtlas.horizontal_eq_of_start
assert_pure_kernel NormedTransportAtlas.horizontal_exists_of_start_unit
assert_pure_kernel NormedTransportAtlas.horizontal_eq_of_start_unit
assert_pure_kernel NormedTransportAtlas.horizontal_const_of_const
assert_pure_kernel NormedTransportAtlas.gluedLift_const
assert_pure_kernel NormedTransportAtlas.horizontal_const_of_mem_chart
assert_pure_kernel NormedTransportAtlas.itinerary_eval_const
assert_pure_kernel AtlasLegacyShapeExample.fourDim_coversBase
assert_pure_kernel AtlasLegacyShapeExample.unitary_ne_neg
assert_pure_kernel AtlasLegacyShapeExample.flipped_not_horizontal
assert_pure_kernel AtlasLegacyShapeExample.flipped_control_inhabited
assert_pure_kernel AtlasLegacyShapeExample.emptyAtlas_horizontal
assert_pure_kernel AtlasLegacyShapeExample.uniqueness_fails_without_cover
assert_pure_kernel AtlasLegacyShapeExample.const_fails_without_chart
assert_pure_kernel AtlasLegacyShapeExample.const_not_horizontal
assert_pure_kernel AtlasLegacyShapeExample.const_section_not_horizontal
assert_pure_kernel AtlasLegacyShapeExample.horizontal_lift_not_const
assert_pure_kernel AtlasLegacyShapeExample.fourDim_const_itinerary
assert_pure_kernel UnitaryMatrixAtlas.un_existsUnique
assert_pure_kernel UnitaryMatrixAtlas.generator_anti
assert_pure_kernel UnitaryMatrixAtlas.generator_trace
assert_pure_kernel UnitaryMatrixAtlas.every_coefficient_nonzero
assert_pure_kernel UnitaryMatrixAtlas.coefficients_noncommute
assert_pure_kernel UnitaryMatrixAtlas.u2_existsUnique
assert_pure_kernel UnitaryMatrixAtlas.along_trace
assert_pure_kernel UnitaryMatrixAtlas.su2_stay

assert_pure_kernel AtlasLegacyShapeExample.jump_zero
assert_pure_kernel AtlasLegacyShapeExample.jump_one
assert_pure_kernel AtlasLegacyShapeExample.one_ne_neg_one
assert_pure_kernel AtlasLegacyShapeExample.along_one_imI
assert_pure_kernel AtlasLegacyShapeExample.form_false
assert_pure_kernel AtlasLegacyShapeExample.along_half_imI
assert_pure_kernel UnitaryMatrixAtlas.X_anti
assert_pure_kernel UnitaryMatrixAtlas.Y_anti
assert_pure_kernel UnitaryMatrixAtlas.Z_anti
assert_pure_kernel UnitaryMatrixAtlas.fourForm_apply

end PhysProof.UnitaryBundleLift
