/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedBaseAtlas
import PhysProof.Geometry.FiberBundle.NormedBaseGeometry

/-!
# Manifold-tangent glued lifts and non-abelian transition cocycles over a normed base

This module completes the normed-base principal-bundle and parallel-transport stack in
two directions:

1. **Manifold-tangent horizontality of glued atlas lifts over any real normed space `E`:**
   Generalizing `QuaternionAtlasLift` from the plane `ℝ × ℝ` to an arbitrary real normed
   space `E` (including four-dimensional spacetime `Fin 4 → ℝ`), we prove that the
   glued multi-chart transport curve `QuaternionBase.atlasCurve` constructed from
   `NormedTransportAtlas.ofFrames` is a genuine curve in the manifold `E × S³` whose
   manifold tangent lies in the kernel of `QuaternionBase.totalConnectionForm` on the
   entire interval `[a, b]` (`QuaternionBase.atlasCurve_horizontal`, including seams and
   endpoints) as well as in every local chart frame
   (`QuaternionBase.atlasCurve_chart_horizontal`). We instantiate this on the two-chart
   four-dimensional spacetime example `FourDimAtlasExample.atlas`
   (`FourDimAtlasExample.atlasCurve_horizontal`).

2. **Non-abelian Čech transition cocycles and gauge coboundary equivalence (`NormedBundleCocycle`):**
   We formalize smooth `unitary 𝔸`-valued transition cocycles $g_{ij} : E \to \mathbb{A}$
   over an open cover $\{U_i\}_{i \in \iota}$ of a real normed space $E$, satisfying the
   reflexive identity $g_{ii}(x) = 1$ on $U_i$, Hermitian inversion
   $g_{ji}(x) = g_{ij}(x)^*$ on $U_i \cap U_j$, and the non-abelian triple-overlap
   Čech cocycle condition $g_{jk}(x)\,g_{ij}(x) = g_{ik}(x)$ on $U_i \cap U_j \cap U_k$.
   We prove that local unitary gauge transformations $h_i : E \to \mathrm{U}(\mathbb{A})$
   act on cocycles by coboundary conjugation $g'_{ij}(x) = h_j(x)\,g_{ij}(x)\,h_i(x)^*$
   preserving all cocycle axioms, that frame families induce canonical cocycles
   (`NormedBundleCocycle.ofFrames`) gauge-equivalent to the trivial cocycle, and that the
   four-dimensional quaternion spacetime atlas carries a non-constant overlap transition
   (`FourDimAtlasExample.cocycle_nonconstant_on_overlap`).
-/
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
noncomputable section
open Set Metric
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift

/-! ## Part 1: Manifold-tangent horizontality of glued atlas lifts over a normed space -/

namespace QuaternionBase
open QuaternionSphere (unitaryEquiv mem_unitary_iff sphereExtend coe_sphereExtend
  sphereExtend_derivative)

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Changing exterior representatives preserves manifold horizontality on `[a, b]`. -/
theorem IsHorizontal.congr {a b : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g k : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (hab : a < b) (heq : EqOn k g (Icc a b)) :
    IsHorizontal P γ k := by
  intro t ht
  have hd := (hg.ode hab t ht).congr
    (fun r hr => congrArg Subtype.val (heq hr)) (congrArg Subtype.val (heq ht))
  have hk : HasDerivWithinAt (fun r => (k r : Quaternion ℝ))
      (-(P.form (γ.pos t) (γ.vel t) * (k t : Quaternion ℝ))) (Icc a b) t := by
    simpa only [heq ht] using hd
  exact ⟨totalCurve_mdifferentiableWithinAt γ k ht hk.differentiableWithinAt,
    totalCurve_horizontal P γ k hab ht hk⟩

/-- Restricting a manifold-horizontal curve to a chronological subwindow `[c, d] ⊆ [a, b]`
preserves manifold horizontality. -/
theorem IsHorizontal.restrict {a b c d : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (hab : a < b) (hcd : c < d) (hsub : Icc c d ⊆ Icc a b) :
    IsHorizontal P (γ.restrict hsub) g := by
  rw [horizontal_iff_ode _ _ _ hcd]
  exact fun t ht => (hg.ode hab t (hsub ht)).mono hsub

/-- Changing the open domain of an `OpenBaseConnection` without changing its one-form
preserves manifold horizontality. -/
theorem IsHorizontal.onDomain {a b : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (U : Set E) (hU : IsOpen U) (hsub : U ⊆ P.domain) :
    IsHorizontal (P.onDomain U hU hsub) γ g :=
  hg

variable {ι : Type*}
  (P : OpenBaseConnection E (Quaternion ℝ)) (hP : P.domain = univ)
  (u : ι → BaseUnitaryFrame E (Quaternion ℝ)) (U : ι → Set E) (hU : ∀ i, IsOpen (U i))
  {a b : ℝ} (γ : BaseIntervalPath E a b)

/-- A genuine manifold horizontal curve in `E × S³` solves every framed chart ODE in
`NormedTransportAtlas.ofFrames P hP u U hU`. -/
theorem IsHorizontal.in_atlas {g : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (hab : a < b) :
    (NormedTransportAtlas.ofFrames P hP u U hU).IsHorizontal γ
      (fun t => unitaryEquiv.symm (g t)) := by
  intro c d p
  have ho : P.Horizontal γ (fun t => (g t : Quaternion ℝ)) := hg.ode hab
  have hgauged := (u p.chart).horizontal_gauge P (γ.restrict p.subset) (ho.restrict p.subset)
  refine ⟨fun t => (u p.chart).val (γ.pos t) * (g t : Quaternion ℝ), hgauged, ?_⟩
  intro t ht
  rfl

/-- The assembled sphere curve over a real normed space `E`, represented on the real line
by `1` outside its prescribed interval `[a, b]`. -/
def atlasCurve (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) (t : ℝ) : QuaternionSphere := by
  classical
  exact if ht : t ∈ Icc a b then
    unitaryEquiv ((NormedTransportAtlas.ofFrames P hP u U hU).gluedLift γ q z ⟨t, ht⟩)
  else ⟨1, by simp⟩

@[simp]
theorem atlasCurve_eq (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) {t : ℝ} (ht : t ∈ Icc a b) :
    atlasCurve P hP u U hU γ q z t =
      unitaryEquiv ((NormedTransportAtlas.ofFrames P hP u U hU).gluedLift γ q z ⟨t, ht⟩) := by
  simp [atlasCurve, ht]

/-- `atlasCurve` starts at `unitaryEquiv z` at `t = a`. -/
@[simp]
theorem atlasCurve_initial (hab : a ≤ b)
    (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) :
    atlasCurve P hP u U hU γ q z a = unitaryEquiv z := by
  rw [atlasCurve_eq P hP u U hU γ q z ⟨le_rfl, hab⟩,
    (NormedTransportAtlas.ofFrames P hP u U hU).gluedLift_initial γ q z]

/-- At `t = b`, `atlasCurve` evaluates to `unitaryEquiv (q.eval z)`. -/
theorem atlasCurve_final (hab : a ≤ b)
    (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) :
    atlasCurve P hP u U hU γ q z b = unitaryEquiv (q.eval z) := by
  rw [atlasCurve_eq P hP u U hU γ q z ⟨hab, le_rfl⟩,
    (NormedTransportAtlas.ofFrames P hP u U hU).gluedLift_final γ q z]

/-- The chart-assembled lift over a real normed space `E` has the genuine manifold derivative
in `E × S³` and lies in the kernel of `totalConnectionForm P` across the entire interval
`[a, b]`, including at itinerary seams and endpoints. -/
theorem atlasCurve_horizontal (hab : a < b)
    (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) :
    IsHorizontal P γ (atlasCurve P hP u U hU γ q z) := by
  have hcontains : P.Contains γ := by
    intro t _
    rw [hP]
    exact mem_univ _
  obtain ⟨g, h0, hg⟩ := exists_horizontal P γ hab hcontains (unitaryEquiv z)
  have ha : (NormedTransportAtlas.ofFrames P hP u U hU).IsHorizontal γ
      (fun t => unitaryEquiv.symm (g t)) :=
    hg.in_atlas P hP u U hU γ hab
  have heq := (NormedTransportAtlas.ofFrames P hP u U hU).horizontal_unique γ q z
    (f := fun t => unitaryEquiv.symm (g t)) ha (by
      change unitaryEquiv.symm (g a) = z
      rw [h0]
      exact unitaryEquiv.symm_apply_apply z)
  apply hg.congr hab
  intro t ht
  rw [atlasCurve_eq P hP u U hU γ q z ht, ← congrFun heq ⟨t, ht⟩]
  exact unitaryEquiv.apply_symm_apply (g t)

/-- On every chart-contained subwindow `[c, d]` (including subwindows that cross itinerary seams),
the local frame coordinates `frameFiber (u p.chart)` of `atlasCurve` satisfy the genuine
manifold-tangent horizontal equation for the local chart connection `(atlas.connection p.chart)`. -/
theorem atlasCurve_chart_horizontal (hab : a < b)
    (q : (NormedTransportAtlas.ofFrames P hP u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) {c d : ℝ} (hcd : c < d)
    (p : (NormedTransportAtlas.ofFrames P hP u U hU).Piece γ c d) :
    IsHorizontal ((NormedTransportAtlas.ofFrames P hP u U hU).connection p.chart)
      (γ.restrict p.subset)
      (fun t => frameFiber (u p.chart) (γ.pos t, atlasCurve P hP u U hU γ q z t)) := by
  have hbase := (atlasCurve_horizontal P hP u U hU γ hab q z).restrict hab hcd p.subset
  have hframed := (horizontal_frame_iff (u p.chart) P (γ.restrict p.subset)
    (atlasCurve P hP u U hU γ q z) hcd).mpr hbase
  exact hframed.onDomain (U p.chart) (hU p.chart)
    (by rw [BaseUnitaryFrame.gauge, hP]; exact subset_univ _)

end QuaternionBase

/-! ## Part 2: Non-abelian Čech transition cocycles and gauge coboundary equivalence -/

universe u v

/-- A smooth non-abelian `unitary 𝔸`-valued Čech transition cocycle over an open cover
`{domain i}_{i ∈ ι}` of a real normed space `E`.

Here `trans i j x` transforms local fiber coordinates from chart `i` to chart `j`
(`coord_j = trans i j x * coord_i`), so on triple overlaps `domain i ∩ domain j ∩ domain k`
the composition law reads `trans j k x * trans i j x = trans i k x`. -/
structure NormedBundleCocycle (E : Type u) [NormedAddCommGroup E] [NormedSpace ℝ E]
    (𝔸 : Type v) [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] (ι : Type*) where
  domain : ι → Set E
  isOpen_domain : ∀ i, IsOpen (domain i)
  trans : ι → ι → E → 𝔸
  smooth : ∀ i j, ContDiffOn ℝ ⊤ (trans i j) (domain i ∩ domain j)
  mem_unitary : ∀ i j x, x ∈ domain i ∩ domain j → trans i j x ∈ unitary 𝔸
  self_eq_one : ∀ i x, x ∈ domain i → trans i i x = 1
  symm_eq_star : ∀ i j x, x ∈ domain i ∩ domain j → trans j i x = star (trans i j x)
  cocycle_law : ∀ i j k x, x ∈ domain i ∩ (domain j ∩ domain k) →
    trans j k x * trans i j x = trans i k x

namespace NormedBundleCocycle
variable {E : Type u} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {𝔸 : Type v} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸]
  {ι : Type*}

@[ext]
theorem ext {C₁ C₂ : NormedBundleCocycle E 𝔸 ι}
    (hdom : C₁.domain = C₂.domain)
    (htrans : C₁.trans = C₂.trans) : C₁ = C₂ := by
  rcases C₁ with ⟨d₁, _, t₁, _, _, _, _, _⟩
  rcases C₂ with ⟨d₂, _, t₂, _, _, _, _, _⟩
  subst hdom htrans
  rfl

/-- On a two-chart overlap `domain i ∩ domain j`, `trans j i x * trans i j x = 1`. -/
theorem symm_mul_self (C : NormedBundleCocycle E 𝔸 ι) (i j : ι) {x : E}
    (hx : x ∈ C.domain i ∩ C.domain j) :
    C.trans j i x * C.trans i j x = 1 := by
  rw [C.symm_eq_star i j x hx]
  exact Unitary.star_mul_self_of_mem (C.mem_unitary i j x hx)

/-- On a two-chart overlap `domain i ∩ domain j`, `trans i j x * trans j i x = 1`. -/
theorem mul_symm_self (C : NormedBundleCocycle E 𝔸 ι) (i j : ι) {x : E}
    (hx : x ∈ C.domain i ∩ C.domain j) :
    C.trans i j x * C.trans j i x = 1 := by
  rw [C.symm_eq_star i j x hx]
  exact Unitary.mul_star_self_of_mem (C.mem_unitary i j x hx)

/-- Evaluate the overlap transition function as an element of the unitary group `unitary 𝔸`. -/
def unitaryTrans (C : NormedBundleCocycle E 𝔸 ι) (i j : ι) {x : E}
    (hx : x ∈ C.domain i ∩ C.domain j) : unitary 𝔸 :=
  ⟨C.trans i j x, C.mem_unitary i j x hx⟩

@[simp]
theorem coe_unitaryTrans (C : NormedBundleCocycle E 𝔸 ι) (i j : ι) {x : E}
    (hx : x ∈ C.domain i ∩ C.domain j) :
    (C.unitaryTrans i j hx : 𝔸) = C.trans i j x := rfl

@[simp]
theorem unitaryTrans_self (C : NormedBundleCocycle E 𝔸 ι) (i : ι) {x : E}
    (hx : x ∈ C.domain i) :
    C.unitaryTrans i i ⟨hx, hx⟩ = 1 := by
  apply Subtype.ext
  exact C.self_eq_one i x hx

theorem unitaryTrans_symm (C : NormedBundleCocycle E 𝔸 ι) (i j : ι) {x : E}
    (hx : x ∈ C.domain i ∩ C.domain j) :
    C.unitaryTrans j i ⟨hx.2, hx.1⟩ = (C.unitaryTrans i j hx)⁻¹ := by
  apply Subtype.ext
  exact C.symm_eq_star i j x hx

theorem unitaryTrans_cocycle (C : NormedBundleCocycle E 𝔸 ι) (i j k : ι) {x : E}
    (hx : x ∈ C.domain i ∩ (C.domain j ∩ C.domain k)) :
    C.unitaryTrans j k ⟨hx.2.1, hx.2.2⟩ * C.unitaryTrans i j ⟨hx.1, hx.2.1⟩ =
      C.unitaryTrans i k ⟨hx.1, hx.2.2⟩ := by
  apply Subtype.ext
  exact C.cocycle_law i j k x hx

/-- The trivial cocycle `g_{ij}(x) = 1` over an open cover `U : ι → Set E`. -/
def trivial (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) : NormedBundleCocycle E 𝔸 ι where
  domain := U
  isOpen_domain := hU
  trans := fun _ _ _ => 1
  smooth := fun _ _ => contDiffOn_const
  mem_unitary := fun _ _ _ _ => (unitary 𝔸).one_mem
  self_eq_one := fun _ _ _ => rfl
  symm_eq_star := fun _ _ _ _ => by simp
  cocycle_law := fun _ _ _ _ _ => mul_one 1

section GaugeAction
variable [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- Act on a transition cocycle by a family of local unitary gauge frames
`h : ι → BaseUnitaryFrame E 𝔸`, replacing `g_{ij}(x)` by the coboundary-conjugated
transition `h_j(x) * g_{ij}(x) * star (h_i(x))`. -/
def gaugeTransform (C : NormedBundleCocycle E 𝔸 ι)
    (h : ι → BaseUnitaryFrame E 𝔸) : NormedBundleCocycle E 𝔸 ι where
  domain := C.domain
  isOpen_domain := C.isOpen_domain
  trans := fun i j x => (h j).val x * C.trans i j x * star ((h i).val x)
  smooth := fun i j =>
    (((h j).smooth.contDiffOn.mul (C.smooth i j)).mul
      (h i).inv.smooth.contDiffOn)
  mem_unitary := fun i j x hx =>
    (unitary 𝔸).mul_mem
      ((unitary 𝔸).mul_mem ((h j).mem_unitary x) (C.mem_unitary i j x hx))
      ((h i).inv.mem_unitary x)
  self_eq_one := fun i x hx => by
    rw [C.self_eq_one i x hx, mul_one]
    exact Unitary.mul_star_self_of_mem ((h i).mem_unitary x)
  symm_eq_star := fun i j x hx => by
    rw [C.symm_eq_star i j x hx]
    simp only [star_mul, star_star, mul_assoc]
  cocycle_law := fun i j k x hx => by
    have cancel (w : 𝔸) : star ((h j).val x) * ((h j).val x * w) = w := by
      rw [← mul_assoc, Unitary.star_mul_self_of_mem ((h j).mem_unitary x), one_mul]
    calc
      ((h k).val x * C.trans j k x * star ((h j).val x)) *
          ((h j).val x * C.trans i j x * star ((h i).val x))
        = (h k).val x * C.trans j k x *
            (star ((h j).val x) * ((h j).val x * (C.trans i j x * star ((h i).val x)))) := by
          simp only [mul_assoc]
      _ = (h k).val x * (C.trans j k x * C.trans i j x) * star ((h i).val x) := by
          rw [cancel]; simp only [mul_assoc]
      _ = (h k).val x * C.trans i k x * star ((h i).val x) := by
          rw [C.cocycle_law i j k x hx]

/-- Gauge transformation by the identity frame leaves every cocycle unchanged. -/
@[simp]
theorem gaugeTransform_identity (C : NormedBundleCocycle E 𝔸 ι) :
    C.gaugeTransform (fun _ => BaseUnitaryFrame.identity) = C := by
  refine ext rfl ?_
  funext i j x
  simp [gaugeTransform, BaseUnitaryFrame.identity]

/-- Successive gauge transformations compose in the non-abelian order `(h₂ i).comp (h₁ i)`. -/
theorem gaugeTransform_comp (C : NormedBundleCocycle E 𝔸 ι)
    (h₁ h₂ : ι → BaseUnitaryFrame E 𝔸) :
    (C.gaugeTransform h₁).gaugeTransform h₂ =
      C.gaugeTransform (fun i => (h₂ i).comp (h₁ i)) := by
  refine ext rfl ?_
  funext i j x
  simp only [gaugeTransform, BaseUnitaryFrame.comp, star_mul, mul_assoc]

/-- Gauge transformation by the inverse frame `fun i => (h i).inv` undoes `gaugeTransform h`. -/
@[simp]
theorem gaugeTransform_inv (C : NormedBundleCocycle E 𝔸 ι)
    (h : ι → BaseUnitaryFrame E 𝔸) :
    (C.gaugeTransform h).gaugeTransform (fun i => (h i).inv) = C := by
  rw [gaugeTransform_comp]
  refine ext rfl ?_
  funext i j x
  simp only [gaugeTransform, BaseUnitaryFrame.comp, BaseUnitaryFrame.inv]
  have hleft : star ((h j).val x) * (h j).val x = 1 :=
    Unitary.star_mul_self_of_mem ((h j).mem_unitary x)
  have hright : star (star ((h i).val x) * (h i).val x) = 1 := by
    rw [Unitary.star_mul_self_of_mem ((h i).mem_unitary x), star_one]
  rw [hleft, hright, one_mul, mul_one]

/-- Construct the canonical transition cocycle $g_{ij}(x) = u_j(x)\,u_i(x)^*$ induced by
a family of smooth unitary frames `u : ι → BaseUnitaryFrame E 𝔸` on open sets `U i`. -/
def ofFrames (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) :
    NormedBundleCocycle E 𝔸 ι :=
  (trivial U hU).gaugeTransform u

@[simp]
theorem ofFrames_domain (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E)
    (hU : ∀ i, IsOpen (U i)) :
    (ofFrames u U hU).domain = U := rfl

@[simp]
theorem ofFrames_trans (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E)
    (hU : ∀ i, IsOpen (U i)) (i j : ι) (x : E) :
    (ofFrames u U hU).trans i j x = (u j).val x * star ((u i).val x) := by
  simp [ofFrames, gaugeTransform, trivial]

/-- The transition functions of `NormedBundleCocycle.ofFrames` coincide identically with
the overlap frame changes of `NormedTransportAtlas.ofFrames`. -/
theorem ofFrames_trans_eq_atlas_change (P : OpenBaseConnection E 𝔸) (hP : P.domain = univ)
    (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E) (hU : ∀ i, IsOpen (U i))
    (i j : ι) (x : E) :
    (ofFrames u U hU).trans i j x =
      ((NormedTransportAtlas.ofFrames P hP u U hU).change i j).val x := by
  simp [ofFrames_trans, NormedTransportAtlas.ofFrames, BaseUnitaryFrame.comp, BaseUnitaryFrame.inv]

/-- Transforming `ofFrames u U hU` by `(u i).inv` recovers the trivial cocycle. -/
theorem ofFrames_gaugeTransform_inv (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E)
    (hU : ∀ i, IsOpen (U i)) :
    (ofFrames u U hU).gaugeTransform (fun i => (u i).inv) = trivial U hU :=
  gaugeTransform_inv (trivial U hU) u

end GaugeAction
end NormedBundleCocycle

/-! ## Part 3: Four-dimensional quaternion spacetime manifold lift & cocycle witness -/

namespace FourDimAtlasExample
open QuaternionBase

/-- An explicit chart piece on `[0, 1/2]` in the lower chart `false` of the 4D spacetime atlas. -/
def lowerHalfPiece : atlas.Piece NormedBaseExample.path 0 (1 / 2) where
  lower := le_rfl
  upper := by norm_num
  ordered := by norm_num
  chart := false
  contains := by
    intro t ht
    change t ^ 1 < 3 / 4
    linarith [ht.2]

/-- An explicit chart piece on `[1/3, 2/3]` in the upper chart `true` crossing the seam `1/2`. -/
def seamCrossingPiece : atlas.Piece NormedBaseExample.path (1 / 3) (2 / 3) where
  lower := by norm_num
  upper := by norm_num
  ordered := by norm_num
  chart := true
  contains := by
    intro t ht
    change 1 / 4 < t ^ 1
    linarith [ht.1]

/-- The glued 4D spacetime curve `atlasCurve` is manifold-horizontal in `ℝ⁴ × S³` across the
entire interval `[0, 1]`, including at the seam `c ∈ (1/4, 3/4)` and both endpoints. -/
theorem atlasCurve_horizontal (z : unitary (Quaternion ℝ)) :
    QuaternionBase.IsHorizontal NormedBaseExample.connection NormedBaseExample.path
      (QuaternionBase.atlasCurve NormedBaseExample.connection rfl frames domain domain_open
        NormedBaseExample.path (itinerary (1 / 2) (by norm_num) (by norm_num)) z) :=
  QuaternionBase.atlasCurve_horizontal NormedBaseExample.connection rfl frames domain domain_open
    NormedBaseExample.path zero_lt_one (itinerary (1 / 2) (by norm_num) (by norm_num)) z

/-- On the seam-crossing window `[1/3, 2/3]` in the upper rotating chart `true`, the local
frame coordinates of the glued 4D lift satisfy the genuine manifold-tangent horizontal
equation for `atlas.connection true`. -/
theorem atlasCurve_horizontal_across_seam (z : unitary (Quaternion ℝ)) :
    QuaternionBase.IsHorizontal (atlas.connection true)
      (NormedBaseExample.path.restrict seamCrossingPiece.subset)
      (fun t => frameFiber (frames true)
        (NormedBaseExample.path.pos t,
          QuaternionBase.atlasCurve NormedBaseExample.connection rfl frames domain domain_open
            NormedBaseExample.path (itinerary (1 / 2) (by norm_num) (by norm_num)) z t)) :=
  QuaternionBase.atlasCurve_chart_horizontal NormedBaseExample.connection rfl frames domain
    domain_open NormedBaseExample.path zero_lt_one
    (itinerary (1 / 2) (by norm_num) (by norm_num)) z (by norm_num) seamCrossingPiece

/-- The non-abelian `SU(2) ≅ S³` Čech transition cocycle of the four-dimensional two-chart
spacetime bundle. -/
def cocycle : NormedBundleCocycle Base (Quaternion ℝ) Bool :=
  NormedBundleCocycle.ofFrames frames domain domain_open

/-- On the four-dimensional overlap `domain false ∩ domain true = {x ∈ ℝ⁴ | 1/4 < x₀ < 3/4}`,
the transition function `cocycle.trans false true x` equals the rotating quaternion
`cos(x₀) + sin(x₀)i`. -/
theorem cocycle_trans_false_true (x : Base) :
    cocycle.trans false true x = QuaternionBase.movingFourFrame.val x := by
  simp [cocycle, NormedBundleCocycle.ofFrames_trans, frames, BaseUnitaryFrame.identity]

/-- The 4D overlap transition function is genuinely non-constant on the overlap
`domain false ∩ domain true`: its values at `x₀ = 1/3` and `x₀ = 1/2` are distinct. -/
theorem cocycle_nonconstant_on_overlap :
    ∃ x y : Base,
      x ∈ cocycle.domain false ∩ cocycle.domain true ∧
      y ∈ cocycle.domain false ∩ cocycle.domain true ∧
      cocycle.trans false true x ≠ cocycle.trans false true y := by
  refine ⟨fun _ => 1 / 3, fun _ => 1 / 2, ?_, ?_, ?_⟩
  · simp only [cocycle, NormedBundleCocycle.ofFrames_domain, domain, mem_inter_iff, mem_setOf_eq]
    norm_num
  · simp only [cocycle, NormedBundleCocycle.ofFrames_domain, domain, mem_inter_iff, mem_setOf_eq]
    norm_num
  · rw [cocycle_trans_false_true, cocycle_trans_false_true]
    intro h
    have hre := congrArg (fun q : Quaternion ℝ => q.re) h
    simp [QuaternionBase.movingFourFrame, SmoothUnitaryFrame.rotating, quatI] at hre
    have hstrict : Real.cos (1 / 2) < Real.cos (1 / 3) :=
      Real.strictAntiOn_cos
        ⟨by positivity, by linarith [Real.two_le_pi]⟩
        ⟨by positivity, by linarith [Real.two_le_pi]⟩
        (by norm_num)
    linarith

example (z : unitary (Quaternion ℝ)) :
    QuaternionBase.IsHorizontal NormedBaseExample.connection NormedBaseExample.path
      (QuaternionBase.atlasCurve NormedBaseExample.connection rfl frames domain domain_open
        NormedBaseExample.path (itinerary (1 / 2) (by norm_num) (by norm_num)) z) :=
  atlasCurve_horizontal z

end FourDimAtlasExample

#check @QuaternionBase.IsHorizontal.in_atlas
#check @QuaternionBase.atlasCurve
#check @QuaternionBase.atlasCurve_horizontal
#check @QuaternionBase.atlasCurve_chart_horizontal
#check @NormedBundleCocycle
#check @NormedBundleCocycle.gaugeTransform
#check @NormedBundleCocycle.gaugeTransform_comp
#check @NormedBundleCocycle.gaugeTransform_inv
#check @NormedBundleCocycle.ofFrames
#check @FourDimAtlasExample.atlasCurve_horizontal
#check @FourDimAtlasExample.atlasCurve_horizontal_across_seam
#check @FourDimAtlasExample.cocycle_nonconstant_on_overlap

assert_no_sorry QuaternionBase.IsHorizontal.congr
assert_no_sorry QuaternionBase.IsHorizontal.restrict
assert_no_sorry QuaternionBase.IsHorizontal.in_atlas
assert_no_sorry QuaternionBase.atlasCurve
assert_no_sorry QuaternionBase.atlasCurve_initial
assert_no_sorry QuaternionBase.atlasCurve_final
assert_no_sorry QuaternionBase.atlasCurve_horizontal
assert_no_sorry QuaternionBase.atlasCurve_chart_horizontal
assert_no_sorry NormedBundleCocycle.symm_mul_self
assert_no_sorry NormedBundleCocycle.mul_symm_self
assert_no_sorry NormedBundleCocycle.unitaryTrans_self
assert_no_sorry NormedBundleCocycle.unitaryTrans_symm
assert_no_sorry NormedBundleCocycle.unitaryTrans_cocycle
assert_no_sorry NormedBundleCocycle.gaugeTransform
assert_no_sorry NormedBundleCocycle.gaugeTransform_identity
assert_no_sorry NormedBundleCocycle.gaugeTransform_comp
assert_no_sorry NormedBundleCocycle.gaugeTransform_inv
assert_no_sorry NormedBundleCocycle.ofFrames
assert_no_sorry NormedBundleCocycle.ofFrames_trans_eq_atlas_change
assert_no_sorry NormedBundleCocycle.ofFrames_gaugeTransform_inv
assert_no_sorry FourDimAtlasExample.atlasCurve_horizontal
assert_no_sorry FourDimAtlasExample.atlasCurve_horizontal_across_seam
assert_no_sorry FourDimAtlasExample.cocycle
assert_no_sorry FourDimAtlasExample.cocycle_nonconstant_on_overlap

assert_pure_kernel QuaternionBase.IsHorizontal.congr
assert_pure_kernel QuaternionBase.IsHorizontal.restrict
assert_pure_kernel QuaternionBase.IsHorizontal.in_atlas
assert_pure_kernel QuaternionBase.atlasCurve
assert_pure_kernel QuaternionBase.atlasCurve_initial
assert_pure_kernel QuaternionBase.atlasCurve_final
assert_pure_kernel QuaternionBase.atlasCurve_horizontal
assert_pure_kernel QuaternionBase.atlasCurve_chart_horizontal
assert_pure_kernel NormedBundleCocycle.symm_mul_self
assert_pure_kernel NormedBundleCocycle.mul_symm_self
assert_pure_kernel NormedBundleCocycle.unitaryTrans_self
assert_pure_kernel NormedBundleCocycle.unitaryTrans_symm
assert_pure_kernel NormedBundleCocycle.unitaryTrans_cocycle
assert_pure_kernel NormedBundleCocycle.gaugeTransform
assert_pure_kernel NormedBundleCocycle.gaugeTransform_identity
assert_pure_kernel NormedBundleCocycle.gaugeTransform_comp
assert_pure_kernel NormedBundleCocycle.gaugeTransform_inv
assert_pure_kernel NormedBundleCocycle.ofFrames
assert_pure_kernel NormedBundleCocycle.ofFrames_trans_eq_atlas_change
assert_pure_kernel NormedBundleCocycle.ofFrames_gaugeTransform_inv
assert_pure_kernel FourDimAtlasExample.atlasCurve_horizontal
assert_pure_kernel FourDimAtlasExample.atlasCurve_horizontal_across_seam
assert_pure_kernel FourDimAtlasExample.cocycle
assert_pure_kernel FourDimAtlasExample.cocycle_nonconstant_on_overlap

end PhysProof.UnitaryBundleLift
