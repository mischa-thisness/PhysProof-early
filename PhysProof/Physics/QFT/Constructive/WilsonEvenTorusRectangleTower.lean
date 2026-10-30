/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusLinkReflection
import PhysProof.Physics.QFT.Constructive.WilsonLinkRectangle
import PhysProof.Physics.QFT.Constructive.WilsonFiniteTorusSign

/-!
# Even-torus Wilson rectangle tower (`d ≥ 2`, `L = 2m`)

This module combines general even-torus site reflection positivity (`C0`,
`WilsonEvenTorusReflection`) and link reflection positivity (`C1`,
`WilsonEvenTorusLinkReflection`) to derive the dyadic and odd-extent Wilson
rectangle inequalities, and from them the rectangle tower
$$W(1,1)^{I \cdot J} \le W(I,J)$$
and strict positivity $0 < W(I,J)$ for $\mathrm{SU}(2)$ on `TorusPlaq d (2 * m)`
(`[NeZero m]`) at $\beta > 0$ and $\mu \ne \nu$ for all $I, J \le m$ (and, more
generally, across the full torus box $I, J \le 2m$). Strict positivity of $W(1,1)$
itself comes from `WilsonFiniteTorusSign`, not from reflection positivity. At
$I = 2m$ or $J = 2m$ the corresponding legs of `rectangleLoop` wind once around
the torus.

The tower and positivity results are lower bounds on $W(I,J)$. Nothing here
bounds $W$ above by a quantity decaying with area, so no area law, confinement
statement or string tension is proved (see Section 5).

## Main results

1. `wilsonW_site_reflection_sq_le_even` / `wilsonW_doubling_even`:
   Site-reflection Cauchy–Schwarz $W(I, a+b)^2 \le W(I, 2a) W(I, 2b)$ and
   even-extent doubling $W(I, a)^2 \le W(I, 2a)$ for $a, b \le m$, $\mu \ne \nu$, at
   any real $\beta$ (doubling also needs $0 < N$).
2. `wilsonW_link_reflection_sq_le_even` / `wilsonW_odd_strip_nonneg_even`:
   Link-reflection Cauchy–Schwarz $W(I, a+b+1)^2 \le W(I, 2a+1) W(I, 2b+1)$ and
   odd-strip nonnegativity $0 \le W(I, 2a+1)$ for $a + 1 \le m, b + 1 \le m$,
   $\mu \ne \nu$, at $\beta \ge 0$.
3. `even_torus_extent_pow_lower` / `wilsonW_extent_lower_even`:
   Strong induction combining even doubling $w(a)^2 \le w(2a)$ ($a \le m$) with
   the $(a, 0)$ link-reflection inequality $w(a+1)^2 \le w(2a+1) w(1)$
   ($a + 1 \le m$) to establish $W(I, 1)^J \le W(I, J)$ for every $J \le 2m$
   (and in particular every $J \le m$) at $\beta \ge 0$, $0 < N$, $\mu \ne \nu$.
4. `wilsonW_half_box_lower` / `wilsonW_half_box_pos` / `wilsonW_even_box_lower` /
   `wilsonW_even_box_pos`:
   Two-directional rectangle tower $W(1,1)^{I \cdot J} \le W(I,J)$ and strict
   positivity $0 < W(I,J)$ for $\mathrm{SU}(2)$ at $\beta > 0$ and $\mu \ne \nu$
   for all $I, J \le m$ (and all $I, J \le 2m$), instantiated at $m = 3$, $d = 4$
   (`TorusPlaq 4 6`) for the $3 \times 3$ rectangle (`wilsonW_six_three_three_lower` /
   `wilsonW_six_three_three_pos`).
5. `wilsonW_even_box_le_one` / `log_wilsonW_even_box_nonpos` /
   `log_wilsonW_even_box_lower` / `neg_log_wilsonW_even_box_div_IJ_bounds`:
   the trivial upper bound $W(I,J) \le 1$, which follows from $|W| \le 1$, holds for
   every $\beta$, $N$, $\mu$, $\nu$, $I$, $J$ and uses no reflection positivity; and, for
   $\mathrm{SU}(2)$ at $\beta > 0$ and $\mu \ne \nu$, its combination with the item 4
   tower in logarithmic form, $I J \log W(1,1) \le \log W(I,J) \le 0$ for
   $I, J \le 2m$, equivalently $0 \le -\log W(I,J)/(IJ) \le -\log W(1,1)$ for
   $1 \le I, J \le 2m$. The upper bound $W(I,J) \le 1$ does not decay with area and
   the tower is a lower bound on $W$, so none of these is an area law or a string
   tension.
-/

set_option autoImplicit false
set_option maxRecDepth 10000
noncomputable section

namespace PhysProof.WilsonEvenTorusRectangleTower

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonRectangleAudit WilsonReflectedRectangle
open WilsonReflectionPairing WilsonLinkReflection WilsonLinkRectangle
open WilsonEvenTorusReflection WilsonEvenTorusLinkReflection

variable {N d m : ℕ} [NeZero m]

/-! ## Section 1: Site-reflection staple locality and even-extent bounds on `Edge d (2 * m)` -/

omit [NeZero m] in
/-- A forward normal leg of height `a ≤ m` starting at `x ν = 0` uses only links
in `ClosedPositiveEven m ν`. -/
theorem normal_leg_mem_closedPositiveEven (ν : Fin d) (x : Site d (2 * m))
    (hx : x ν = 0) (a : ℕ) (ha : a ≤ m)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ forwardLeg x ν a) :
    eb.1 ∈ ClosedPositiveEven m ν := by
  obtain ⟨k, hk, rfl⟩ := List.mem_map.mp heb
  have hk' : k < a := List.mem_range.mp hk
  have hlt : k < 2 * m := by omega
  rw [closedPositiveEven_iff]
  simp only [if_true, shiftBy, Function.update_self, hx, zero_add,
    ZMod.val_natCast_of_lt hlt]
  omega

/-- A tangential leg in direction `μ ≠ ν` at normal height `a ≤ m` above `x ν = 0`
uses only links in `ClosedPositiveEven m ν`, for any tangential width `I`. -/
theorem tangent_leg_mem_closedPositiveEven (ν μ : Fin d) (hμ : μ ≠ ν)
    (x : Site d (2 * m)) (hx : x ν = 0) (a : ℕ) (ha : a ≤ m) (I : ℕ)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ forwardLeg (shiftBy x ν a) μ I) :
    eb.1 ∈ ClosedPositiveEven m ν := by
  obtain ⟨k, _, rfl⟩ := List.mem_map.mp heb
  have hlt : a < 2 * m := by
    have := NeZero.pos m
    omega
  rw [closedPositiveEven_iff]
  simp only [if_neg hμ, shiftBy, Function.update_of_ne (Ne.symm hμ), Function.update_self,
    hx, zero_add, ZMod.val_natCast_of_lt hlt]
  exact ha

/-- Every link of an open staple (`μ ≠ ν`) of height `a ≤ m` based at `x ν = 0` lies in
`ClosedPositiveEven m ν`. -/
theorem staple_mem_closedPositiveEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) (ha : a ≤ m)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ staple x μ ν I a) :
    eb.1 ∈ ClosedPositiveEven m ν := by
  have hy : (shiftBy x μ I) ν = 0 := by simp [shiftBy, Ne.symm hμ, hx]
  simp only [staple, List.mem_append] at heb
  rcases heb with (h | h) | h
  · exact normal_leg_mem_closedPositiveEven ν x hx a ha h
  · exact tangent_leg_mem_closedPositiveEven ν μ hμ x hx a ha I h
  · exact reverseWalk_mem_labels
      (fun _ h => normal_leg_mem_closedPositiveEven ν _ hy a ha h) h

/-- A staple (`μ ≠ ν`) of height `a ≤ m` based at `x ν = 0` depends only on
`ClosedPositiveEven m ν`. -/
theorem staple_dependsOn_even (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) (ha : a ≤ m) :
    DependsOn (stapleHolonomy (N := N) x μ ν I a) (ClosedPositiveEven m ν) := by
  intro U V h
  exact loopHolonomy_eq_of_eqOn _ U V h _
    (fun _ heb => staple_mem_closedPositiveEven x μ ν hμν hx I a ha heb)

/-- Scalar site reflection positivity on `ClosedPositiveEven m ν` for every real `β`. -/
theorem actual_site_scalar_RP_even (ν : Fin d) (β : ℝ) :
    ScalarReflectionPositive (N := N) ν β (ClosedPositiveEven m ν) :=
  scalar_reflection_positive_even ν β

theorem actual_site_matrix_self_nonneg_even (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → GaugeGroup N) (hF : Measurable F)
    (hFl : DependsOn F (ClosedPositiveEven m ν)) :
    0 ≤ WilsonReflectionPairing.matrixPairing ν β F F :=
  matrixPairing_self_nonneg_of_scalar_RP ν β _ (actual_site_scalar_RP_even ν β) F hF hFl

theorem actual_site_matrix_sq_le_even (ν : Fin d) (β : ℝ)
    (F G : ConfigSpace N (Edge d (2 * m)) → GaugeGroup N)
    (hF : Measurable F) (hG : Measurable G)
    (hFl : DependsOn F (ClosedPositiveEven m ν))
    (hGl : DependsOn G (ClosedPositiveEven m ν)) :
    WilsonReflectionPairing.matrixPairing ν β F G ^ 2 ≤
      WilsonReflectionPairing.matrixPairing ν β F F *
        WilsonReflectionPairing.matrixPairing ν β G G :=
  matrixPairing_sq_le_of_scalar_RP ν β _ (actual_site_scalar_RP_even ν β) F G hF hG hFl hGl

/-- Site-reflection Cauchy–Schwarz for Wilson rectangles on `TorusPlaq d (2 * m)`:
for `μ ≠ ν`, `a, b ≤ m` and any real coupling `β`,
`W(I, a + b)^2 ≤ W(I, 2a) * W(I, 2b)`. -/
theorem wilsonW_site_reflection_sq_le_even (β : ℝ) (x : Site d (2 * m)) (μ ν : Fin d)
    (hμν : μ ≠ ν) (I a b : ℕ) (ha : a ≤ m) (hb : b ≤ m) :
    wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + b) ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + a) *
        wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (b + b) := by
  have h := actual_site_matrix_sq_le_even ν β
    (stapleHolonomy (N := N) (0 : Site d (2 * m)) μ ν I a)
    (stapleHolonomy (N := N) (0 : Site d (2 * m)) μ ν I b)
    (measurable_stapleHolonomy _ _ _ _ _) (measurable_stapleHolonomy _ _ _ _ _)
    (staple_dependsOn_even _ μ ν hμν rfl I a ha)
    (staple_dependsOn_even _ μ ν hμν rfl I b hb)
  simp only [WilsonReflectionPairing.matrixPairing,
    integral_staple_pair_torus β (0 : Site d (2 * m)) μ ν hμν rfl] at h
  simpa only [wilsonW_base_eq β (0 : Site d (2 * m)) x] using h

/-- Even-height strips `2a` (`a ≤ m`, `μ ≠ ν`) have nonnegative expectation for every
real `β`. -/
theorem wilsonW_even_strip_nonneg_even (β : ℝ) (x : Site d (2 * m)) (μ ν : Fin d)
    (hμν : μ ≠ ν) (I a : ℕ) (ha : a ≤ m) :
    0 ≤ wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + a) := by
  have h := actual_site_matrix_self_nonneg_even ν β
    (stapleHolonomy (N := N) (0 : Site d (2 * m)) μ ν I a)
    (measurable_stapleHolonomy _ _ _ _ _)
    (staple_dependsOn_even _ μ ν hμν rfl I a ha)
  simp only [WilsonReflectionPairing.matrixPairing,
    integral_staple_pair_torus β (0 : Site d (2 * m)) μ ν hμν rfl] at h
  simpa only [wilsonW_base_eq β (0 : Site d (2 * m)) x] using h

/-- Even-extent doubling inequality on `TorusPlaq d (2 * m)`: for `0 < N`, `μ ≠ ν`,
`a ≤ m`, and any real `β`, `W(I, a)^2 ≤ W(I, 2a)`. -/
theorem wilsonW_doubling_even (hN : 0 < N) (β : ℝ) (x : Site d (2 * m)) (μ ν : Fin d)
    (hμν : μ ≠ ν) (I a : ℕ) (ha : a ≤ m) :
    wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I a ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + a) := by
  have h := wilsonW_site_reflection_sq_le_even (N := N) β x μ ν hμν I a 0 ha (by omega)
  simpa only [Nat.add_zero, wilsonW_I_zero hN, mul_one] using h

/-! ## Section 2: Link-reflection extended staples and odd-extent bounds on `Edge d (2 * m)` -/

omit [NeZero m] in
/-- A forward normal leg of height `a` with `a + 1 ≤ m` based at `x ν = 1` uses
only `InternalEven m ν` links. -/
theorem normal_leg_internalEven (ν : Fin d) (x : Site d (2 * m)) (hx : x ν = 1)
    (a : ℕ) (ha : a + 1 ≤ m)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ forwardLeg x ν a) :
    InternalEven m ν eb.1 := by
  obtain ⟨k, hk, rfl⟩ := List.mem_map.mp heb
  have hk' : k < a := List.mem_range.mp hk
  have hlt : 1 + k < 2 * m := by omega
  have hcast : (1 : ZMod (2 * m)) + (k : ZMod (2 * m)) = ((1 + k : ℕ) : ZMod (2 * m)) := by
    push_cast; rfl
  simp only [InternalEven, if_true, shiftBy, Function.update_self, hx, hcast,
    ZMod.val_natCast_of_lt hlt]
  omega

omit [NeZero m] in
/-- A tangential leg in direction `μ ≠ ν` at height `a` (`a + 1 ≤ m`) above `x ν = 1`
uses only `InternalEven m ν` links. -/
theorem tangent_leg_internalEven (ν μ : Fin d) (hμ : μ ≠ ν)
    (x : Site d (2 * m)) (hx : x ν = 1) (a : ℕ) (ha : a + 1 ≤ m) (I : ℕ)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ forwardLeg (shiftBy x ν a) μ I) :
    InternalEven m ν eb.1 := by
  obtain ⟨k, _, rfl⟩ := List.mem_map.mp heb
  have hlt : 1 + a < 2 * m := by omega
  have hcast : (1 : ZMod (2 * m)) + (a : ZMod (2 * m)) = ((1 + a : ℕ) : ZMod (2 * m)) := by
    push_cast; rfl
  simp only [InternalEven, if_neg hμ, shiftBy, Function.update_of_ne (Ne.symm hμ),
    Function.update_self, hx, hcast, ZMod.val_natCast_of_lt hlt]
  omega

omit [NeZero m] in
/-- Every link of an open staple (`μ ≠ ν`) of height `a` (`a + 1 ≤ m`) based at
`x ν = 1` lies in `InternalEven m ν`. -/
theorem staple_internalEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a + 1 ≤ m)
    {eb : Edge d (2 * m) × Bool} (heb : eb ∈ staple x μ ν I a) :
    InternalEven m ν eb.1 := by
  have hy : (shiftBy x μ I) ν = 1 := by simp [shiftBy, hμ.symm, hx]
  simp only [staple, List.mem_append] at heb
  rcases heb with (h | h) | h
  · exact normal_leg_internalEven ν x hx a ha h
  · exact tangent_leg_internalEven ν μ hμ x hx a ha I h
  · exact reverseWalk_mem_labels (S := {e | InternalEven m ν e})
      (fun _ h => normal_leg_internalEven ν _ hy a ha h) h

omit [NeZero m] in
theorem stapleHolonomy_eq_of_internalEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a + 1 ≤ m)
    (U V : ConfigSpace N (Edge d (2 * m)))
    (hUV : ∀ e, InternalEven m ν e → U e = V e) :
    stapleHolonomy x μ ν I a U = stapleHolonomy x μ ν I a V :=
  loopHolonomy_eq_of_eqOn {e | InternalEven m ν e} U V (fun e he => hUV e he) _
    (fun _ h => staple_internalEven x μ ν hμ hx I a ha h)

theorem stapleHolonomy_glueEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a + 1 ≤ m)
    (X Y : HalfConfigEven N m ν) :
    stapleHolonomy x μ ν I a (glueEven ν X Y) =
      stapleHolonomy x μ ν I a (completionEven ν X) := by
  apply stapleHolonomy_eq_of_internalEven x μ ν hμ hx I a ha
  intro e he
  rw [glueEven_internal ν X Y ⟨e, he⟩, completionEven_internal ν X ⟨e, he⟩]

theorem stapleHolonomy_linkReflect_glueEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I b : ℕ) (hb : b + 1 ≤ m)
    (X Y : HalfConfigEven N m ν) :
    stapleHolonomy x μ ν I b (linkReflectConfig ν (glueEven ν X Y)) =
      stapleHolonomy x μ ν I b (completionEven ν Y) := by
  rw [linkReflectConfig_glueEven]
  exact stapleHolonomy_glueEven x μ ν hμ hx I b hb Y X

/-- Lower cut site `back x ν` associated to a positive boundary site `x ν = 1`. -/
def lowerCutOfOne (x : Site d (2 * m)) (ν : Fin d) (hx : x ν = 1) :
    CutSiteEven m ν :=
  ⟨back x ν, Or.inl (by simp [back, hx])⟩

/-- Midpoint-extended staple in one half-configuration on `Edge d (2 * m)`. -/
def extendedStapleEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (X : HalfConfigEven N m ν) : GaugeGroup N :=
  boundaryEven X (lowerCutOfOne x ν hx) *
    stapleHolonomy x μ ν I a (completionEven ν X) *
    (boundaryEven X (lowerCutOfOne (shiftBy x μ I) ν
      (by simp [shiftBy, hμ.symm, hx])))⁻¹

theorem continuous_extendedStapleEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) :
    Continuous (extendedStapleEven (N := N) x μ ν hμ hx I a) := by
  have hs : Continuous (fun X : HalfConfigEven N m ν =>
      stapleHolonomy x μ ν I a (completionEven ν X)) :=
    (continuous_stapleHolonomy (N := N) x μ ν I a).comp
      (continuous_completionEven (N := N) (m := m) ν)
  unfold extendedStapleEven boundaryEven
  exact ((continuous_apply (Sum.inr (lowerCutOfOne x ν hx) : HalfEdgeEven m ν)).mul hs).mul
    (continuous_apply (Sum.inr (lowerCutOfOne (shiftBy x μ I) ν
      (by simp [shiftBy, hμ.symm, hx])) : HalfEdgeEven m ν)).inv

theorem measurable_extendedStapleEven (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) :
    Measurable (extendedStapleEven (N := N) x μ ν hμ hx I a) :=
  (continuous_extendedStapleEven x μ ν hμ hx I a).measurable

/-- Pairing two midpoint-extended staples in doubled coordinates produces the
rectangle observable of height `a + b + 1` in the glued configuration. -/
theorem extendedStapleEven_pair_observable (x : Site d (2 * m)) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a b : ℕ) (ha : a + 1 ≤ m) (hb : b + 1 ≤ m)
    (X Y : HalfConfigEven N m ν) :
    normalizedTrace
      (extendedStapleEven x μ ν hμ hx I a X *
        (extendedStapleEven x μ ν hμ hx I b Y)⁻¹) =
      loopObservable (rectangleLoop (backBy x ν (b + 1)) μ ν I (a + b + 1))
        (glueEven ν X Y) := by
  have hxy : (shiftBy x μ I) ν = 1 := by simp [shiftBy, hμ.symm, hx]
  let c0 : CutSiteEven m ν := lowerCutOfOne x ν hx
  let c1 : CutSiteEven m ν := lowerCutOfOne (shiftBy x μ I) ν hxy
  have hc0 : (c0.1 ν).val = 0 := by simp [c0, lowerCutOfOne, back, hx]
  have hc1 : (c1.1 ν).val = 0 := by simp [c1, lowerCutOfOne, back, hxy]
  calc
    _ = normalizedTrace ((boundaryEven Y c0)⁻¹ *
        (extendedStapleEven x μ ν hμ hx I a X *
          (extendedStapleEven x μ ν hμ hx I b Y)⁻¹) *
        boundaryEven Y c0) := by
      simpa only [inv_inv] using
        (normalizedTrace_conj ((boundaryEven Y c0)⁻¹)
          (extendedStapleEven x μ ν hμ hx I a X *
            (extendedStapleEven x μ ν hμ hx I b Y)⁻¹)).symm
    _ = normalizedTrace
        (glueEven ν X Y (back x ν, ν) * stapleHolonomy x μ ν I a (glueEven ν X Y) *
          (glueEven ν X Y (back (shiftBy x μ I) ν, ν))⁻¹ *
          (stapleHolonomy x μ ν I b (linkReflectConfig ν (glueEven ν X Y)))⁻¹) := by
      rw [show glueEven ν X Y (back x ν, ν) = (boundaryEven Y c0)⁻¹ * boundaryEven X c0 from
          glueEven_cross_zero ν X Y c0 hc0,
        show glueEven ν X Y (back (shiftBy x μ I) ν, ν) =
          (boundaryEven Y c1)⁻¹ * boundaryEven X c1 from
          glueEven_cross_zero ν X Y c1 hc1,
        stapleHolonomy_glueEven x μ ν hμ hx I a ha,
        stapleHolonomy_linkReflect_glueEven x μ ν hμ hx I b hb]
      congr 1
      dsimp [extendedStapleEven, c0, c1]
      group
    _ = _ := connector_pair_observable x μ ν hμ hx I a b (glueEven ν X Y)

/-- Matrix pairing of two extended staples equals the odd-height Wilson rectangle
expectation `W(I, a + b + 1)` on `TorusPlaq d (2 * m)`. -/
theorem matrixPairingEven_extendedStaples (β : ℝ) (x : Site d (2 * m)) (μ ν : Fin d)
    (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) (ha : a + 1 ≤ m) (hb : b + 1 ≤ m) :
    matrixPairingEven ν β
      (extendedStapleEven (N := N) x μ ν hμ hx I a)
      (extendedStapleEven x μ ν hμ hx I b) =
        wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + b + 1) := by
  unfold matrixPairingEven WilsonPositivePairing.matrixPairing
  simp_rw [extendedStapleEven_pair_observable x μ ν hμ hx I a b ha hb]
  rw [integral_doubledWeightEven ν β _ (continuous_loopObservable _).measurable]
  exact wilsonW_base_eq β (backBy x ν (b + 1)) x μ ν I (a + b + 1)

/-- Link-reflection Cauchy–Schwarz on `TorusPlaq d (2 * m)`: for `β ≥ 0`, `μ ≠ ν`,
and `a + 1 ≤ m`, `b + 1 ≤ m`,
`W(I, a + b + 1)^2 ≤ W(I, 2a + 1) * W(I, 2b + 1)`. -/
theorem wilsonW_link_reflection_sq_le_even {β : ℝ} (hβ : 0 ≤ β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I a b : ℕ) (ha : a + 1 ≤ m) (hb : b + 1 ≤ m) :
    wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + b + 1) ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + a + 1) *
        wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (b + b + 1) := by
  let z : Site d (2 * m) := shift 0 ν
  have hz : z ν = 1 := by simp [z, shiftBy]
  have h := actual_matrix_sq_le_even ν hβ
    (extendedStapleEven (N := N) z μ ν hμν hz I a)
    (extendedStapleEven z μ ν hμν hz I b)
    (measurable_extendedStapleEven _ _ _ _ _ _ _)
    (measurable_extendedStapleEven _ _ _ _ _ _ _)
  simp only [matrixPairingEven_extendedStaples β z μ ν hμν hz I a b ha hb,
    matrixPairingEven_extendedStaples β z μ ν hμν hz I a a ha ha,
    matrixPairingEven_extendedStaples β z μ ν hμν hz I b b hb hb] at h
  simpa only [wilsonW_base_eq β z x] using h

/-- Odd-height strips `2a + 1` (`a + 1 ≤ m`, `μ ≠ ν`) have nonnegative expectation for
`β ≥ 0`. -/
theorem wilsonW_odd_strip_nonneg_even {β : ℝ} (hβ : 0 ≤ β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I a : ℕ) (ha : a + 1 ≤ m) :
    0 ≤ wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I (a + a + 1) := by
  let z : Site d (2 * m) := shift 0 ν
  have hz : z ν = 1 := by simp [z, shiftBy]
  have h := actual_matrix_self_nonneg_even ν hβ
    (extendedStapleEven (N := N) z μ ν hμν hz I a)
    (measurable_extendedStapleEven _ _ _ _ _ _ _)
  rw [matrixPairingEven_extendedStaples β z μ ν hμν hz I a a ha ha] at h
  simpa only [wilsonW_base_eq β z x] using h

/-! ## Section 3: Strong-induction rectangle tower on `TorusPlaq d (2 * m)` -/

omit [NeZero m] in
/-- Arithmetic step for any odd extent `2a + 1`: given `0 ≤ w(1)` and
`0 ≤ w(2a + 1)`, combining `w(1)^(a + 1) ≤ w(a + 1)`
with the `(a, 0)` link-reflection inequality `w(a + 1)^2 ≤ w(2a + 1) * w(1)`
yields `w(1)^(2a + 1) ≤ w(2a + 1)`. -/
theorem odd_extent_step {w₁ wa₁ w_odd : ℝ} {a : ℕ}
    (h₁ : 0 ≤ w₁) (hodd : 0 ≤ w_odd)
    (hih : w₁ ^ (a + 1) ≤ wa₁)
    (hlink : wa₁ ^ 2 ≤ w_odd * w₁) :
    w₁ ^ (a + a + 1) ≤ w_odd := by
  rcases eq_or_lt_of_le h₁ with hzero | hpos
  · have hpow : (0 : ℝ) ^ (a + a + 1) = 0 := zero_pow (by omega)
    linarith [hpow ▸ (show w₁ ^ (a + a + 1) = 0 ^ (a + a + 1) by rw [hzero])]
  · apply (mul_le_mul_iff_left₀ hpos).mp
    calc
      w₁ ^ (a + a + 1) * w₁ = (w₁ ^ (a + 1)) ^ 2 := by
        rw [← pow_succ, ← pow_mul]
        congr 1
        omega
      _ ≤ wa₁ ^ 2 := pow_le_pow_left₀ (pow_nonneg h₁ (a + 1)) hih 2
      _ ≤ w_odd * w₁ := hlink

omit [NeZero m] in
/-- **Even-Torus Strong-Induction Extent Tower:**
From `w 0 = 1`, `0 ≤ w 1`, `0 ≤ w (2a + 1)` (`a + 1 ≤ m`), even doubling `w a ^ 2 ≤ w (2a)`
(`a ≤ m`), and `(a, 0)` link reflection `w (a + 1) ^ 2 ≤ w (2a + 1) * w 1`
(`a + 1 ≤ m`), strong induction establishes `w 1 ^ n ≤ w n` for every `n ≤ 2 * m`. -/
theorem even_torus_extent_pow_lower (w : ℕ → ℝ) (h0 : w 0 = 1)
    (h1_nonneg : 0 ≤ w 1)
    (hodd_nonneg : ∀ a, a + 1 ≤ m → 0 ≤ w (a + a + 1))
    (heven : ∀ a, a ≤ m → w a ^ 2 ≤ w (a + a))
    (hlink : ∀ a, a + 1 ≤ m → w (a + 1) ^ 2 ≤ w (a + a + 1) * w 1) :
    ∀ n, n ≤ 2 * m → w 1 ^ n ≤ w n := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    rcases n with _ | _ | k
    · simp [h0]
    · simp
    · set n' := k + 2
      by_cases hpar : n' % 2 = 0
      · let a := n' / 2
        have hna : n' = a + a := by omega
        have ha_lt : a < n' := by omega
        have ha_le : a ≤ m := by omega
        have hih := ih a ha_lt (by omega)
        rw [hna]
        calc
          w 1 ^ (a + a) = (w 1 ^ a) ^ 2 := by
            rw [← pow_mul]
            congr 1
            omega
          _ ≤ w a ^ 2 := pow_le_pow_left₀ (pow_nonneg h1_nonneg a) hih 2
          _ ≤ w (a + a) := heven a ha_le
      · let a := n' / 2
        have hna : n' = a + a + 1 := by omega
        have ha1_lt : a + 1 < n' := by omega
        have ha1_le : a + 1 ≤ m := by omega
        have hih := ih (a + 1) ha1_lt (by omega)
        rw [hna]
        exact odd_extent_step h1_nonneg (hodd_nonneg a ha1_le) hih (hlink a ha1_le)

/-- Single-direction rectangle power bound on `TorusPlaq d (2 * m)`: for `0 < N`,
`β ≥ 0`, `μ ≠ ν`, any width `I`, and any height `J ≤ 2 * m`,
`W(I, 1)^J ≤ W(I, J)`. -/
theorem wilsonW_extent_lower_even (hN : 0 < N) {β : ℝ} (hβ : 0 ≤ β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hJ : J ≤ 2 * m) :
    wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I 1 ^ J ≤
      wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I J := by
  have hm := NeZero.pos m
  apply even_torus_extent_pow_lower
    (fun j => wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I j)
    (wilsonW_I_zero hN _ _ _ _ _ _)
  · simpa using wilsonW_odd_strip_nonneg_even (N := N) hβ x μ ν hμν I 0 (by omega)
  · intro a ha
    exact wilsonW_odd_strip_nonneg_even (N := N) hβ x μ ν hμν I a ha
  · intro a ha
    exact wilsonW_doubling_even hN β x μ ν hμν I a ha
  · intro a ha
    simpa [Nat.add_zero] using
      wilsonW_link_reflection_sq_le_even (N := N) hβ x μ ν hμν I a 0 ha (by omega)
  · exact hJ

/-- Unit-square expectation `W(1, 1)` on `TorusPlaq d (2 * m)` is strictly positive
for `SU(2)` whenever `β > 0` and `μ ≠ ν`. -/
theorem wilsonW_one_one_pos_even {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν) :
    0 < wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1 := by
  have hd : 2 ≤ d := by
    have h1 := μ.isLt
    have h2 := ν.isLt
    have hne : μ.val ≠ ν.val := Fin.val_ne_of_ne hμν
    omega
  have hL : 2 ≤ 2 * m := by
    have hm := NeZero.pos m
    omega
  rw [wilsonW_one_one]
  rcases lt_or_gt_of_ne hμν with h | h
  · exact WilsonFiniteTorusSign.plaqExpectation_pos hd hL hβ (x, ⟨(μ, ν), h⟩)
  · have heq : plaqExpectation (N := 2) (torusPlaquettes d (2 * m)) β
        ![((x, μ), true), ((shift x μ, ν), true),
          ((shift x ν, μ), false), ((x, ν), false)] =
        plaqExpectation (N := 2) (torusPlaquettes d (2 * m)) β
          (plaqTuple (x, ⟨(ν, μ), h⟩)) := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun U => by
        change normalizedTrace (squareHolonomy U x μ ν) =
          normalizedTrace (squareHolonomy U x ν μ)
        rw [squareHolonomy_swap U x μ ν, normalizedTrace_inv]
    rw [heq]
    exact WilsonFiniteTorusSign.plaqExpectation_pos hd hL hβ (x, ⟨(ν, μ), h⟩)

/-- **Full Even-Torus Rectangle Tower (`I, J ≤ 2 * m`):**
For `SU(2)` on `TorusPlaq d (2 * m)` (`[NeZero m]`) at coupling `β > 0` and
distinct directions `μ ≠ ν`, every rectangle with `I, J ≤ 2 * m` satisfies
`W(1, 1)^(I * J) ≤ W(I, J)`. This is a lower bound on `W(I, J)`. At `I = 2 * m` or
`J = 2 * m` the corresponding legs of `rectangleLoop` wind once around the torus. -/
theorem wilsonW_even_box_lower {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 2 * m) (hJ : J ≤ 2 * m) :
    wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1 ^ (I * J) ≤
      wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J := by
  have hp := wilsonW_one_one_pos_even hβ x μ ν hμν
  have hi : wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1 ^ I ≤
      wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I 1 := by
    have h := wilsonW_extent_lower_even (N := 2) (by omega) (le_of_lt hβ)
      x ν μ hμν.symm 1 I hI
    simpa only [wilsonW_swap (torusPlaquettes d (2 * m)) β x ν μ] using h
  calc
    _ = (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1 ^ I) ^ J :=
      pow_mul _ _ _
    _ ≤ wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I 1 ^ J :=
      pow_le_pow_left₀ (pow_nonneg (le_of_lt hp) I) hi J
    _ ≤ _ := wilsonW_extent_lower_even (by omega) (le_of_lt hβ) x μ ν hμν I J hJ

/-- Every `SU(2)` rectangle with `I, J ≤ 2 * m` on `TorusPlaq d (2 * m)` is
strictly positive for `β > 0` and `μ ≠ ν`. -/
theorem wilsonW_even_box_pos {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 2 * m) (hJ : J ≤ 2 * m) :
    0 < wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J :=
  lt_of_lt_of_le (pow_pos (wilsonW_one_one_pos_even hβ x μ ν hμν) _)
    (wilsonW_even_box_lower hβ x μ ν hμν I J hI hJ)

/-- **Half-Torus Rectangle Tower (`I, J ≤ m`):**
For `SU(2)` on `TorusPlaq d (2 * m)` (`[NeZero m]`) at `β > 0` and `μ ≠ ν`,
every rectangle with `I, J ≤ m` satisfies `W(1, 1)^(I * J) ≤ W(I, J)`. -/
theorem wilsonW_half_box_lower {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ m) (hJ : J ≤ m) :
    wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1 ^ (I * J) ≤
      wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J :=
  wilsonW_even_box_lower hβ x μ ν hμν I J (by omega) (by omega)

/-- Strict positivity `0 < W(I, J)` for all `I, J ≤ m` on `TorusPlaq d (2 * m)`
at `β > 0` and `μ ≠ ν`. -/
theorem wilsonW_half_box_pos {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ m) (hJ : J ≤ m) :
    0 < wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J :=
  wilsonW_even_box_pos hβ x μ ν hμν I J (by omega) (by omega)

/-! ## Section 4: Concrete `m = 3` (`L = 6`) instantiations covering `3 × 3` -/

/-- At `m = 3` (`L = 6`), the `3 × 3` Wilson rectangle on `TorusPlaq 4 6` satisfies
`W(1, 1)^9 ≤ W(3, 3)` via the site/link reflection-positivity tower, with
`0 < W(1, 1)` from `WilsonFiniteTorusSign` (`wilsonW_one_one_pos_even`). -/
theorem wilsonW_six_three_three_lower {β : ℝ} (hβ : 0 < β)
    (x : Site 4 (2 * 3)) (μ ν : Fin 4) (hμν : μ ≠ ν) :
    wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) β x μ ν 1 1 ^ 9 ≤
      wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) β x μ ν 3 3 :=
  wilsonW_half_box_lower (m := 3) hβ x μ ν hμν 3 3 (by omega) (by omega)

/-- At `m = 3` (`L = 6`), the `3 × 3` Wilson rectangle on `TorusPlaq 4 6` is
strictly positive for every `β > 0` and `μ ≠ ν`. -/
theorem wilsonW_six_three_three_pos {β : ℝ} (hβ : 0 < β)
    (x : Site 4 (2 * 3)) (μ ν : Fin 4) (hμν : μ ≠ ν) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) β x μ ν 3 3 :=
  wilsonW_half_box_pos (m := 3) hβ x μ ν hμν 3 3 (by omega) (by omega)

example : 0 < wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 3 3 :=
  wilsonW_six_three_three_pos (by norm_num) 0 0 1 (by decide)

example :
    wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 1 1 ^ 9 ≤
      wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 3 3 :=
  wilsonW_six_three_three_lower (by norm_num) 0 0 1 (by decide)

-- Zero-coupling boundary control on TorusPlaq d (2 * m)
theorem wilsonW_one_one_zero_even (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν) :
    wilsonW (N := 2) (torusPlaquettes d (2 * m)) 0 x μ ν 1 1 = 0 := by
  have hL : 2 ≤ 2 * m := by
    have hm := NeZero.pos m
    omega
  rw [wilsonW_one_one]
  rcases lt_or_gt_of_ne hμν with h | h
  · exact WilsonFiniteTorusSign.plaqExpectation_zero hL _ (x, ⟨(μ, ν), h⟩)
  · have heq : plaqExpectation (N := 2) (torusPlaquettes d (2 * m)) 0
        ![((x, μ), true), ((shift x μ, ν), true),
          ((shift x ν, μ), false), ((x, ν), false)] =
        plaqExpectation (N := 2) (torusPlaquettes d (2 * m)) 0
          (plaqTuple (x, ⟨(ν, μ), h⟩)) := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun U => by
        change normalizedTrace (squareHolonomy U x μ ν) =
          normalizedTrace (squareHolonomy U x ν μ)
        rw [squareHolonomy_swap U x μ ν, normalizedTrace_inv]
    rw [heq]
    exact WilsonFiniteTorusSign.plaqExpectation_zero hL _ (x, ⟨(ν, μ), h⟩)

/-! ## Section 5: Logarithmic form of the rectangle tower (`I, J ≤ 2 * m`; no area law)

Everything in this section is the trivial bound `W(I, J) ≤ 1` or the rectangle tower
`W(1, 1)^(I * J) ≤ W(I, J)` rewritten with logarithms. The tower is the opposite
direction from an area law `W(I, J) ≤ C * exp (-σ * I * J)`, and `W(I, J) ≤ 1` does not
decay with area: no confinement statement is proved and no string tension
(`PhysProof.Constructive.stringTension`, an `n → ∞` limit of Creutz ratios) is
bounded. The range includes `I = 2 * m` or `J = 2 * m`, where the
corresponding legs of `rectangleLoop` wind once around the torus. -/

/-- Upper bound `W(I, J) ≤ 1` for every rectangle on `TorusPlaq d (2 * m)`. It follows
from `abs_wilsonW_le_one` (`|W(I, J)| ≤ 1`), holds for every `β`, `N`, `μ`, `ν`, `I`, `J`,
uses no reflection positivity, and does not decay with area. -/
theorem wilsonW_even_box_le_one (β : ℝ)
    (x : Site d (2 * m)) (μ ν : Fin d) (I J : ℕ) :
    wilsonW (N := N) (torusPlaquettes d (2 * m)) β x μ ν I J ≤ 1 :=
  (le_abs_self _).trans (abs_wilsonW_le_one (N := N) (torusPlaquettes d (2 * m)) β x μ ν I J)

/-- Nonpositivity `log W(I, J) ≤ 0` for `SU(2)` rectangles with `I, J ≤ 2 * m` on
`TorusPlaq d (2 * m)` at `β > 0` and `μ ≠ ν`. -/
theorem log_wilsonW_even_box_nonpos {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 2 * m) (hJ : J ≤ 2 * m) :
    Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J) ≤ 0 :=
  Real.log_nonpos (le_of_lt (wilsonW_even_box_pos hβ x μ ν hμν I J hI hJ))
    (wilsonW_even_box_le_one β x μ ν I J)

/-- **Logarithmic Rectangle Tower Bound (`I, J ≤ 2 * m`):**
For `SU(2)` on `TorusPlaq d (2 * m)` (`[NeZero m]`) at `β > 0` and `μ ≠ ν`,
`(I * J : ℝ) * log W(1, 1) ≤ log W(I, J)` across the full `2m × 2m` rectangle family.
This is `wilsonW_even_box_lower` after taking logarithms, a lower bound on `W(I, J)`. -/
theorem log_wilsonW_even_box_lower {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 2 * m) (hJ : J ≤ 2 * m) :
    ((I : ℝ) * (J : ℝ)) *
        Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1) ≤
      Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J) := by
  have hp1 := wilsonW_one_one_pos_even hβ x μ ν hμν
  have hlog := Real.log_le_log (pow_pos hp1 (I * J))
    (wilsonW_even_box_lower hβ x μ ν hμν I J hI hJ)
  rwa [Real.log_pow, Nat.cast_mul] at hlog

/-- **Finite-volume bounds on `-log W(I, J) / (I * J)` (`1 ≤ I, J ≤ 2 * m`):**
For `SU(2)` on `TorusPlaq d (2 * m)` (`[NeZero m]`) at `β > 0` and `μ ≠ ν`, the
normalized negative logarithm `-log W(I, J) / (I * J)` is nonnegative and bounded above
by the `1 × 1` value `-log W(1, 1)`. The first conjunct reduces to `W(I, J) ≤ 1`
(`wilsonW_even_box_le_one`, true at every coupling); the second is
`wilsonW_even_box_lower` in log form, a lower bound on `W(I, J)`. Neither is an area
law. At `I = 2 * m` or `J = 2 * m` a pair of legs of `rectangleLoop` winds once around
the torus, so `I * J` is only a normalization there. No string
tension is bounded: nothing here concerns `PhysProof.Constructive.stringTension`, an
`n → ∞` limit. -/
theorem neg_log_wilsonW_even_box_div_IJ_bounds {β : ℝ} (hβ : 0 < β)
    (x : Site d (2 * m)) (μ ν : Fin d) (hμν : μ ≠ ν)
    (I J : ℕ) (hI1 : 1 ≤ I) (hI : I ≤ 2 * m) (hJ1 : 1 ≤ J) (hJ : J ≤ 2 * m) :
    0 ≤ -Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J) /
          ((I : ℝ) * (J : ℝ)) ∧
      -Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν I J) /
          ((I : ℝ) * (J : ℝ)) ≤
        -Real.log (wilsonW (N := 2) (torusPlaquettes d (2 * m)) β x μ ν 1 1) := by
  have hIpos : (0 : ℝ) < (I : ℝ) := by exact_mod_cast (show 0 < I by omega)
  have hJpos : (0 : ℝ) < (J : ℝ) := by exact_mod_cast (show 0 < J by omega)
  have hIJpos : (0 : ℝ) < (I : ℝ) * (J : ℝ) := mul_pos hIpos hJpos
  refine ⟨?_, ?_⟩
  · apply div_nonneg _ (le_of_lt hIJpos)
    linarith [log_wilsonW_even_box_nonpos hβ x μ ν hμν I J hI hJ]
  · rw [div_le_iff₀ hIJpos]
    have hlow := log_wilsonW_even_box_lower hβ x μ ν hμν I J hI hJ
    linarith

example :
    0 ≤ -Real.log (wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 3 3) /
          ((3 : ℝ) * (3 : ℝ)) ∧
      -Real.log (wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 3 3) /
          ((3 : ℝ) * (3 : ℝ)) ≤
        -Real.log (wilsonW (N := 2) (torusPlaquettes 4 (2 * 3)) (1 / 320) 0 0 1 1 1) :=
  neg_log_wilsonW_even_box_div_IJ_bounds (m := 3) (by norm_num) 0 0 1 (by decide)
    3 3 (by omega) (by omega) (by omega) (by omega)

#check @wilsonW_site_reflection_sq_le_even
#check @wilsonW_link_reflection_sq_le_even
#check @even_torus_extent_pow_lower
#check @wilsonW_extent_lower_even
#check @wilsonW_half_box_lower
#check @wilsonW_half_box_pos
#check @wilsonW_even_box_lower
#check @wilsonW_even_box_pos
#check @wilsonW_six_three_three_lower
#check @wilsonW_six_three_three_pos
#check @wilsonW_even_box_le_one
#check @log_wilsonW_even_box_nonpos
#check @log_wilsonW_even_box_lower
#check @neg_log_wilsonW_even_box_div_IJ_bounds

assert_pure_kernel normal_leg_mem_closedPositiveEven
assert_pure_kernel tangent_leg_mem_closedPositiveEven
assert_pure_kernel staple_mem_closedPositiveEven
assert_pure_kernel staple_dependsOn_even
assert_pure_kernel actual_site_scalar_RP_even
assert_pure_kernel actual_site_matrix_self_nonneg_even
assert_pure_kernel actual_site_matrix_sq_le_even
assert_pure_kernel wilsonW_site_reflection_sq_le_even
assert_pure_kernel wilsonW_even_strip_nonneg_even
assert_pure_kernel wilsonW_doubling_even
assert_pure_kernel normal_leg_internalEven
assert_pure_kernel tangent_leg_internalEven
assert_pure_kernel staple_internalEven
assert_pure_kernel stapleHolonomy_eq_of_internalEven
assert_pure_kernel stapleHolonomy_glueEven
assert_pure_kernel stapleHolonomy_linkReflect_glueEven
assert_pure_kernel lowerCutOfOne
assert_pure_kernel extendedStapleEven
assert_pure_kernel continuous_extendedStapleEven
assert_pure_kernel measurable_extendedStapleEven
assert_pure_kernel extendedStapleEven_pair_observable
assert_pure_kernel matrixPairingEven_extendedStaples
assert_pure_kernel wilsonW_link_reflection_sq_le_even
assert_pure_kernel wilsonW_odd_strip_nonneg_even
assert_pure_kernel odd_extent_step
assert_pure_kernel even_torus_extent_pow_lower
assert_pure_kernel wilsonW_extent_lower_even
assert_pure_kernel wilsonW_one_one_pos_even
assert_pure_kernel wilsonW_even_box_lower
assert_pure_kernel wilsonW_even_box_pos
assert_pure_kernel wilsonW_half_box_lower
assert_pure_kernel wilsonW_half_box_pos
assert_pure_kernel wilsonW_six_three_three_lower
assert_pure_kernel wilsonW_six_three_three_pos
assert_pure_kernel wilsonW_one_one_zero_even
assert_pure_kernel wilsonW_even_box_le_one
assert_pure_kernel log_wilsonW_even_box_nonpos
assert_pure_kernel log_wilsonW_even_box_lower
assert_pure_kernel neg_log_wilsonW_even_box_div_IJ_bounds

assert_no_sorry wilsonW_site_reflection_sq_le_even
assert_no_sorry wilsonW_link_reflection_sq_le_even
assert_no_sorry even_torus_extent_pow_lower
assert_no_sorry wilsonW_extent_lower_even
assert_no_sorry wilsonW_half_box_lower
assert_no_sorry wilsonW_half_box_pos
assert_no_sorry wilsonW_even_box_lower
assert_no_sorry wilsonW_even_box_pos
assert_no_sorry wilsonW_six_three_three_lower
assert_no_sorry wilsonW_six_three_three_pos
assert_no_sorry wilsonW_one_one_zero_even
assert_no_sorry wilsonW_even_box_le_one
assert_no_sorry log_wilsonW_even_box_nonpos
assert_no_sorry log_wilsonW_even_box_lower
assert_no_sorry neg_log_wilsonW_even_box_div_IJ_bounds

#print axioms wilsonW_site_reflection_sq_le_even
#print axioms wilsonW_link_reflection_sq_le_even
#print axioms even_torus_extent_pow_lower
#print axioms wilsonW_half_box_lower
#print axioms wilsonW_half_box_pos
#print axioms wilsonW_even_box_lower
#print axioms wilsonW_six_three_three_lower
#print axioms wilsonW_six_three_three_pos
#print axioms log_wilsonW_even_box_lower
#print axioms neg_log_wilsonW_even_box_div_IJ_bounds

/-! ### Deprecated names

Renamed on 2026-10-17 because the old name described bounds on `-log W(I, J) / (I * J)` as
string-tension bounds. The old name remains as a deprecated alias for existing callers. -/

@[deprecated neg_log_wilsonW_even_box_div_IJ_bounds (since := "2026-10-17")]
alias effective_stringTension_even_box_bounds := neg_log_wilsonW_even_box_div_IJ_bounds

end PhysProof.WilsonEvenTorusRectangleTower
