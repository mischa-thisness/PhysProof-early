/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonLinkReflection
import PhysProof.Physics.QFT.Constructive.WilsonLinkAction
import PhysProof.Physics.QFT.Constructive.WilsonPositivePairing

/-!
# Even-torus link reflection positivity (`d ≥ 1`, `L = 2m`)

This module generalizes the Osterwalder–Seiler link-reflection action splitting,
crossing-link Haar doubling, and exponential-kernel link reflection positivity
($\beta \ge 0$) from $d = 4, L = 4$ to arbitrary spacetime dimension $d$ and
arbitrary even torus side length $L = 2m$ (`[NeZero m]`).

## Mathematical structure

For an even side length $L = 2m$ ($m \ge 1$), link reflection in direction
$\nu : \mathrm{Fin}\ d$ acts on coordinates in $\mathbb{Z}/2m\mathbb{Z}$ by
$z \mapsto 1 - z$ on sites (`linkReflectSite`) and $z \mapsto -z$ on the base
sites of normal links (`linkReflectEdge`):

1. **Crossing cuts (`CutSiteEven m ν` / `CrossingEven m ν`):**
   Normal links `(x, ν)` with `(x ν).val = 0 ∨ (x ν).val = m` are fixed as
   unoriented links and inverted by `linkReflectConfig`. They lie on the two
   reflection hyperplanes $x_\nu = 1/2$ (between $0$ and $1$) and
   $x_\nu = m + 1/2$ (between $m$ and $m+1$). Indexing half-links directly by
   `CutSiteEven m ν := {x : Site d (2 * m) // (x ν).val = 0 ∨ (x ν).val = m}`
   keeps the two cuts disjoint for every $m \ge 1$ (since $0 \ne m$), including
   the minimal even torus $m = 1$ ($L = 2$).
2. **Positive internal half (`InternalEven m ν`):**
   * Normal links `(x, ν)` with `1 ≤ (x ν).val ∧ (x ν).val < m`.
   * Tangential links `(x, μ)` ($\mu \ne \nu$) with
     `1 ≤ (x ν).val ∧ (x ν).val ≤ m`.
3. **Doubled Haar coordinates (`glueEven`):**
   Each crossing link is reconstructed as `(boundary Y c)⁻¹ * boundary X c` at
   the lower cut `(c.1 ν).val = 0` and `(boundary X c)⁻¹ * boundary Y c` at the
   upper cut `(c.1 ν).val = m`. This map pushes the product Haar measure on two
   independent half-configurations (`HalfConfigEven N m ν`) forward to the exact
   full-torus Haar measure and exchanges the two halves under `linkReflectConfig`.
4. **Action factorization and exponential-kernel positivity (`wilsonAction_glueEven`,
   `actual_scalar_positive_even`, `scalar_link_reflection_positive_even`):**
   Every crossing plaquette factors as the normalized trace pairing
   `normalizedTrace (crossingFeatureEven m ν p X * (crossingFeatureEven m ν p Y)⁻¹)`.
   Expanding the exponential of the crossing-plaquette sum via
   `WilsonPositiveKernel.integral_exp_sum_normalizedTrace_nonneg` yields scalar
   and matrix link reflection positivity for every $\beta \ge 0$.
-/

set_option autoImplicit false
set_option maxRecDepth 10000
noncomputable section

namespace PhysProof.WilsonEvenTorusLinkReflection

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonLinkReflection WilsonLinkAction
open WilsonEvenTorusReflection
open scoped ENNReal BigOperators

variable {N d m : ℕ} [NeZero m]

/-! ## Section 1: `ZMod (2 * m)` arithmetic for link reflection (`z ↦ 1 - z` and `z ↦ -z`) -/

instance fact_one_lt_two_mul : Fact (1 < 2 * m) :=
  ⟨by have := NeZero.pos m; omega⟩

theorem val_one_even : (1 : ZMod (2 * m)).val = 1 :=
  ZMod.val_one (2 * m)

theorem eq_zero_of_val_eq_zero {z : ZMod (2 * m)} (hz : z.val = 0) : z = 0 := by
  rw [← ZMod.natCast_zmod_val z, hz, Nat.cast_zero]

/-- Exact value of `(1 - z).val` in `ZMod (2 * m)` for `m ≥ 1`. -/
theorem val_one_sub_even (z : ZMod (2 * m)) :
    (1 - z).val =
      if z.val = 0 then 1
      else if z.val = 1 then 0
      else 2 * m + 1 - z.val := by
  have hlt : z.val < 2 * m := ZMod.val_lt z
  by_cases hz0 : z.val = 0
  · have hz : z = 0 := eq_zero_of_val_eq_zero hz0
    rw [if_pos hz0, hz, sub_zero, val_one_even]
  · by_cases hz1 : z.val = 1
    · have hz : z = 1 := by
        apply ZMod.val_injective
        rw [hz1, val_one_even]
      rw [if_neg hz0, if_pos hz1, hz, sub_self, ZMod.val_zero]
    · rw [if_neg hz0, if_neg hz1]
      have hlt' : 2 * m + 1 - z.val < 2 * m := by omega
      have hcast : ((2 * m + 1 - z.val : ℕ) : ZMod (2 * m)) = 1 - z := by
        apply eq_sub_of_add_eq
        calc
          ((2 * m + 1 - z.val : ℕ) : ZMod (2 * m)) + z
              = ((2 * m + 1 - z.val : ℕ) : ZMod (2 * m)) + (z.val : ZMod (2 * m)) := by
                rw [ZMod.natCast_zmod_val]
          _ = ((2 * m + 1 - z.val + z.val : ℕ) : ZMod (2 * m)) := by push_cast; ring
          _ = ((2 * m + 1 : ℕ) : ZMod (2 * m)) := by congr 1; omega
          _ = ((2 * m : ℕ) : ZMod (2 * m)) + 1 := by push_cast; ring
          _ = 1 := by rw [ZMod.natCast_self (2 * m), zero_add]
      rw [← hcast, ZMod.val_natCast_of_lt hlt']

/-- Normal-link partition arithmetic on `ZMod (2 * m)`: reflected internal normal
links are precisely those that are neither crossing (`0` or `m`) nor positive
internal (`1 ≤ z.val < m`). -/
theorem even_normal (z : ZMod (2 * m)) :
    (1 ≤ (-z).val ∧ (-z).val < m) ↔
      ¬ (z.val = 0 ∨ z.val = m) ∧ ¬ (1 ≤ z.val ∧ z.val < m) := by
  have hm := NeZero.pos m
  rcases val_neg_even z with ⟨hz0, hneg0⟩ | ⟨hpos, hlt, hneg⟩ <;> omega

/-- Tangential-link partition arithmetic on `ZMod (2 * m)`: `z ↦ 1 - z` exchanges
the positive half `1 ≤ z.val ≤ m` with its complement. -/
theorem even_tangent (z : ZMod (2 * m)) :
    (1 ≤ (1 - z).val ∧ (1 - z).val ≤ m) ↔ ¬ (1 ≤ z.val ∧ z.val ≤ m) := by
  rw [val_one_sub_even]
  have hlt := z.val_lt
  have hm := NeZero.pos m
  split_ifs <;> omega

omit [NeZero m] in
/-- Crossing normal links are disjoint from positive internal normal links. -/
theorem even_crossing_not_normal (z : ZMod (2 * m)) (h : z.val = 0 ∨ z.val = m) :
    ¬ (1 ≤ z.val ∧ z.val < m) := by
  omega

/-- At the upper midpoint cut `z.val = m`, `1 - z = z + 1` in `ZMod (2 * m)` because
`-z = z`. -/
theorem one_sub_eq_add_one_of_val_eq_half (z : ZMod (2 * m)) (hz : z.val = m) :
    1 - z = z + 1 := by
  have hneg : -z = z := (neg_eq_self_even_iff z).mpr (Or.inr hz)
  calc
    1 - z = 1 + (-z) := sub_eq_add_neg 1 z
    _ = 1 + z := by rw [hneg]
    _ = z + 1 := add_comm 1 z

/-- At the upper cut `(p ν).val = m`, `linkReflectSite ν p = shift p ν`. -/
theorem linkReflectSite_plane_half (ν : Fin d) (p : Site d (2 * m)) (hp : (p ν).val = m) :
    linkReflectSite ν p = shift p ν := by
  funext j
  by_cases hj : j = ν
  · subst j
    simp [linkReflectSite, shift, shiftBy, one_sub_eq_add_one_of_val_eq_half (p ν) hp]
  · simp [linkReflectSite, shift, shiftBy, hj]

/-- At the lower cut `(p ν).val = 0`, `linkReflectSite ν (shift p ν) = p`. -/
theorem linkReflectSite_shift_plane_zero (ν : Fin d) (p : Site d (2 * m))
    (hp : (p ν).val = 0) :
    linkReflectSite ν (shift p ν) = p := by
  have hp0 : p ν = 0 := eq_zero_of_val_eq_zero hp
  funext j
  by_cases hj : j = ν
  · subst j
    simp [linkReflectSite, shift, shiftBy, hp0]
  · simp [linkReflectSite, shift, shiftBy, hj]

/-! ## Section 2: Link-reflection edge partition and doubled Haar coordinates -/

/-- Stored links lying wholly in the positive half of `Edge d (2 * m)` under
link reflection across `ν`. -/
def InternalEven (m : ℕ) (ν : Fin d) (e : Edge d (2 * m)) : Prop :=
  if e.2 = ν then 1 ≤ (e.1 ν).val ∧ (e.1 ν).val < m
  else 1 ≤ (e.1 ν).val ∧ (e.1 ν).val ≤ m

instance (m : ℕ) (ν : Fin d) : DecidablePred (InternalEven m ν) := fun _ => by
  unfold InternalEven; infer_instance

abbrev InternalEdgeEven (m : ℕ) (ν : Fin d) := {e : Edge d (2 * m) // InternalEven m ν e}

/-- Sites indexing the two midpoint cuts `(x ν).val = 0` and `(x ν).val = m`.
Because `0 ≠ m` for `[NeZero m]`, the two cuts are disjoint for every `m ≥ 1`. -/
abbrev CutSiteEven (m : ℕ) (ν : Fin d) :=
  {x : Site d (2 * m) // (x ν).val = 0 ∨ (x ν).val = m}

abbrev HalfEdgeEven (m : ℕ) (ν : Fin d) := InternalEdgeEven m ν ⊕ CutSiteEven m ν
abbrev HalfConfigEven (N m : ℕ) (ν : Fin d) := ConfigSpace N (HalfEdgeEven m ν)

/-- Internal-link coordinate of a half configuration. -/
def internalEven {ν : Fin d} (X : HalfConfigEven N m ν) (e : InternalEdgeEven m ν) :
    GaugeGroup N :=
  X (.inl e)

/-- Half-link coordinate at a midpoint cut, oriented from the midpoint into the
positive half. -/
def boundaryEven {ν : Fin d} (X : HalfConfigEven N m ν) (c : CutSiteEven m ν) :
    GaugeGroup N :=
  X (.inr c)

/-- Product Haar measure on the independent coordinates of one half-torus. -/
def halfMeasureEven (N m : ℕ) [NeZero m] (ν : Fin d) : Measure (HalfConfigEven N m ν) :=
  configMeasure N (HalfEdgeEven m ν)

instance halfMeasureEven_isProbability (N m : ℕ) [NeZero m] (ν : Fin d) :
    IsProbabilityMeasure (halfMeasureEven N m ν) := by
  unfold halfMeasureEven; infer_instance

/-- Stored normal links crossing either of the two link-reflection cuts. -/
def CrossingEven (m : ℕ) (ν : Fin d) (e : Edge d (2 * m)) : Prop :=
  e.2 = ν ∧ ((e.1 ν).val = 0 ∨ (e.1 ν).val = m)

instance (m : ℕ) (ν : Fin d) : DecidablePred (CrossingEven m ν) := fun _ => by
  unfold CrossingEven; infer_instance

abbrev CrossingEdgeEven (m : ℕ) (ν : Fin d) := {e : Edge d (2 * m) // CrossingEven m ν e}

/-- Full crossing link associated to a cut site `c`. -/
def crossEdgeEven (m : ℕ) (ν : Fin d) (c : CutSiteEven m ν) : Edge d (2 * m) :=
  (c.1, ν)

omit [NeZero m] in
theorem crossEdgeEven_crossing (m : ℕ) (ν : Fin d) (c : CutSiteEven m ν) :
    CrossingEven m ν (crossEdgeEven m ν c) :=
  ⟨rfl, c.2⟩

/-- Cut site of a crossing edge. -/
def crossEndpointEven (m : ℕ) (ν : Fin d) (e : CrossingEdgeEven m ν) : CutSiteEven m ν :=
  ⟨e.1.1, e.2.2⟩

omit [NeZero m] in
theorem crossEndpointEven_crossEdgeEven (m : ℕ) (ν : Fin d) (c : CutSiteEven m ν) :
    crossEndpointEven m ν ⟨crossEdgeEven m ν c, crossEdgeEven_crossing m ν c⟩ = c :=
  rfl

omit [NeZero m] in
theorem crossEdgeEven_crossEndpointEven (m : ℕ) (ν : Fin d) (e : CrossingEdgeEven m ν) :
    crossEdgeEven m ν (crossEndpointEven m ν e) = e :=
  Prod.ext rfl e.2.1.symm

/-- Bijection between cut sites and crossing normal links. -/
def crossingEdgeEquivEven (m : ℕ) (ν : Fin d) : CutSiteEven m ν ≃ CrossingEdgeEven m ν where
  toFun c := ⟨crossEdgeEven m ν c, crossEdgeEven_crossing m ν c⟩
  invFun := crossEndpointEven m ν
  left_inv := crossEndpointEven_crossEdgeEven m ν
  right_inv e := Subtype.ext (crossEdgeEven_crossEndpointEven m ν e)

omit [NeZero m] in
theorem crossEdgeEven_injective (m : ℕ) (ν : Fin d) :
    Function.Injective (crossEdgeEven m ν) := by
  intro a b h
  exact (crossingEdgeEquivEven m ν).injective (Subtype.ext h)

omit [NeZero m] in
theorem crossingEven_not_internalEven (ν : Fin d) (e : Edge d (2 * m))
    (h : CrossingEven m ν e) : ¬ InternalEven m ν e := by
  simpa only [InternalEven, if_pos h.1] using even_crossing_not_normal (e.1 ν) h.2

/-- Reflected internal links are exactly the links that are neither crossing nor
positive internal. -/
theorem internalEven_reflect_iff (ν : Fin d) (e : Edge d (2 * m)) :
    InternalEven m ν (linkReflectEdge ν e) ↔
      ¬ CrossingEven m ν e ∧ ¬ InternalEven m ν e := by
  by_cases h : e.2 = ν
  · simpa [InternalEven, CrossingEven, linkReflectEdge, reflectSite, h]
      using even_normal (e.1 ν)
  · simpa [InternalEven, CrossingEven, linkReflectEdge, linkReflectSite, h]
      using even_tangent (e.1 ν)

/-- Tripartition of `Edge d (2 * m)` under link reflection. -/
theorem link_partition_even (ν : Fin d) (e : Edge d (2 * m)) :
    CrossingEven m ν e ∨ InternalEven m ν e ∨ InternalEven m ν (linkReflectEdge ν e) := by
  rw [internalEven_reflect_iff]
  tauto

/-- Every crossing edge is fixed by `linkReflectEdge`. -/
theorem linkReflectEdge_crossingEven (ν : Fin d) (e : Edge d (2 * m))
    (h : CrossingEven m ν e) : linkReflectEdge ν e = e := by
  have hx := (reflectSite_fixed_even_iff ν e.1).2 h.2
  simpa only [linkReflectEdge, if_pos h.1] using congrArg (fun x => (x, e.2)) hx

abbrev FullIndexEven (m : ℕ) (ν : Fin d) :=
  CutSiteEven m ν ⊕ (InternalEdgeEven m ν ⊕ InternalEdgeEven m ν)

/-- Map from decomposed link indices to `Edge d (2 * m)`. -/
def splitEdgeEven (ν : Fin d) : FullIndexEven m ν → Edge d (2 * m)
  | .inl c => crossEdgeEven m ν c
  | .inr (.inl e) => e.1
  | .inr (.inr e) => linkReflectEdge ν e.1

theorem splitEdgeEven_bijective (ν : Fin d) :
    Function.Bijective (splitEdgeEven (m := m) ν) := by
  constructor
  · intro a b hab
    rcases a with a | a <;> rcases b with b | b
    · exact congrArg Sum.inl (crossEdgeEven_injective m ν hab)
    · rcases b with b | b
      · simp only [splitEdgeEven] at hab
        exact False.elim (crossingEven_not_internalEven ν _
          (crossEdgeEven_crossing m ν a) (hab.symm ▸ b.2))
      · simp only [splitEdgeEven] at hab
        have hb := (internalEven_reflect_iff ν (linkReflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.1 (hab ▸ crossEdgeEven_crossing m ν a))
    · rcases a with a | a
      · simp only [splitEdgeEven] at hab
        exact False.elim (crossingEven_not_internalEven ν _
          (crossEdgeEven_crossing m ν b) (hab ▸ a.2))
      · simp only [splitEdgeEven] at hab
        have ha := (internalEven_reflect_iff ν (linkReflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.1 (hab.symm ▸ crossEdgeEven_crossing m ν b))
    · rcases a with a | a <;> rcases b with b | b
      · exact congrArg (Sum.inr ∘ Sum.inl) (Subtype.ext hab)
      · simp only [splitEdgeEven] at hab
        have hb := (internalEven_reflect_iff ν (linkReflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.2 (hab ▸ a.2))
      · simp only [splitEdgeEven] at hab
        have ha := (internalEven_reflect_iff ν (linkReflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.2 (hab.symm ▸ b.2))
      · have h := congrArg (linkReflectEdge ν) hab
        simp only [splitEdgeEven, linkReflectEdge_involutive] at h
        exact congrArg (Sum.inr ∘ Sum.inr) (Subtype.ext h)
  · intro e
    rcases link_partition_even ν e with hc | hp | hn
    · exact ⟨.inl (crossEndpointEven m ν ⟨e, hc⟩),
        crossEdgeEven_crossEndpointEven m ν ⟨e, hc⟩⟩
    · exact ⟨.inr (.inl ⟨e, hp⟩), rfl⟩
    · exact ⟨.inr (.inr ⟨linkReflectEdge ν e, hn⟩), linkReflectEdge_involutive ν e⟩

def splitEdgeEquiv_link_even (ν : Fin d) : FullIndexEven m ν ≃ Edge d (2 * m) :=
  Equiv.ofBijective (splitEdgeEven ν) (splitEdgeEven_bijective ν)

/-- Reconstruct a crossing link from its two half-links. At the lower cut
`(c.1 ν).val = 0`, the stored link goes from negative to positive (`y⁻¹ * x`);
at the upper cut `(c.1 ν).val = m`, it goes from positive to negative (`x⁻¹ * y`). -/
def crossingValueEven (ν : Fin d) (c : CutSiteEven m ν) (x y : GaugeGroup N) :
    GaugeGroup N :=
  if (c.1 ν).val = 0 then y⁻¹ * x else x⁻¹ * y

abbrev FullDataEven (N m : ℕ) (ν : Fin d) :=
  ConfigSpace N (CutSiteEven m ν) ×
    (ConfigSpace N (InternalEdgeEven m ν) × ConfigSpace N (InternalEdgeEven m ν))

def halfDataEven (ν : Fin d) (Z : HalfConfigEven N m ν × HalfConfigEven N m ν) :
    FullDataEven N m ν :=
  (fun c => crossingValueEven ν c (boundaryEven Z.1 c) (boundaryEven Z.2 c),
    internalEven Z.1, internalEven Z.2)

omit [NeZero m] in
theorem measurePreserving_crossingValueEven (ν : Fin d) (c : CutSiteEven m ν) :
    MeasurePreserving (fun z : GaugeGroup N × GaugeGroup N => crossingValueEven ν c z.1 z.2)
      ((suHaar N).prod (suHaar N)) (suHaar N) := by
  by_cases h : (c.1 ν).val = 0
  · simpa only [crossingValueEven, if_pos h, Function.comp_def] using
      (measurePreserving_snd (μ := suHaar N) (ν := suHaar N)).comp
        (measurePreserving_prod_inv_mul_swap (suHaar N) (suHaar N))
  · simpa only [crossingValueEven, if_neg h, Function.comp_def] using
      (measurePreserving_snd (μ := suHaar N) (ν := suHaar N)).comp
        (measurePreserving_prod_inv_mul (suHaar N) (suHaar N))

theorem measurePreserving_halfDataEven (ν : Fin d) :
    MeasurePreserving (halfDataEven (N := N) (m := m) ν)
      ((halfMeasureEven N m ν).prod (halfMeasureEven N m ν))
      ((configMeasure N (CutSiteEven m ν)).prod
        ((configMeasure N (InternalEdgeEven m ν)).prod
          (configMeasure N (InternalEdgeEven m ν)))) := by
  have h1 := (measurePreserving_arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N)
    (HalfEdgeEven m ν) (fun _ => suHaar N) (fun _ => suHaar N)).symm
  have h2 := measurePreserving_sumPiEquivProdPi
    (fun _ : HalfEdgeEven m ν => (suHaar N).prod (suHaar N))
  have hc := measurePreserving_pi
    (fun _ : CutSiteEven m ν => (suHaar N).prod (suHaar N))
    (fun _ : CutSiteEven m ν => suHaar N)
    (measurePreserving_crossingValueEven (N := N) ν)
  have h3 := (measurePreserving_arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N)
    (InternalEdgeEven m ν) (fun _ => suHaar N) (fun _ => suHaar N)).prod hc
  have h4 := Measure.measurePreserving_swap (μ :=
    (configMeasure N (InternalEdgeEven m ν)).prod
      (configMeasure N (InternalEdgeEven m ν)))
    (ν := configMeasure N (CutSiteEven m ν))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Orientation adjustment on negative internal normal links. -/
def orientEven (ν : Fin d) (i : FullIndexEven m ν) (g : GaugeGroup N) : GaugeGroup N :=
  match i with
  | .inr (.inr e) => if e.1.2 = ν then g⁻¹ else g
  | _ => g

omit [NeZero m] in
theorem orientEven_involutive (ν : Fin d) (i : FullIndexEven m ν) (g : GaugeGroup N) :
    orientEven ν i (orientEven ν i g) = g := by
  rcases i with i | (i | i) <;> simp [orientEven]
  split_ifs <;> simp

omit [NeZero m] in
theorem continuous_orientEven (ν : Fin d) (i : FullIndexEven m ν) :
    Continuous (orientEven (N := N) ν i) := by
  rcases i with i | (i | i)
  · exact continuous_id
  · exact continuous_id
  · change Continuous (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
    by_cases h : i.1.2 = ν
    · simpa only [if_pos h] using (continuous_inv : Continuous (Inv.inv : GaugeGroup N → _))
    · simp only [if_neg h]
      change Continuous (id : GaugeGroup N → _)
      exact continuous_id

def orientEquivEven (ν : Fin d) (i : FullIndexEven m ν) : GaugeGroup N ≃ᵐ GaugeGroup N where
  toFun := orientEven ν i
  invFun := orientEven ν i
  left_inv := orientEven_involutive ν i
  right_inv := orientEven_involutive ν i
  measurable_toFun := (continuous_orientEven ν i).measurable
  measurable_invFun := (continuous_orientEven ν i).measurable

/-- Measurable equivalence splitting `ConfigSpace N (Edge d (2 * m))` into
crossing, positive internal, and reflected-positive internal coordinates. -/
def splitConfigEquiv_link_even (ν : Fin d) :
    ConfigSpace N (Edge d (2 * m)) ≃ᵐ FullDataEven N m ν :=
  (MeasurableEquiv.piCongrLeft (fun _ => GaugeGroup N) (splitEdgeEquiv_link_even ν)).symm |>.trans
    ((MeasurableEquiv.piCongrRight (orientEquivEven ν)).trans
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : FullIndexEven m ν => GaugeGroup N)).trans
        (MeasurableEquiv.prodCongr (MeasurableEquiv.refl _)
          (MeasurableEquiv.sumPiEquivProdPi
            (fun _ : InternalEdgeEven m ν ⊕ InternalEdgeEven m ν => GaugeGroup N)))))

theorem splitConfigEquiv_link_even_apply (ν : Fin d)
    (U : ConfigSpace N (Edge d (2 * m))) :
    splitConfigEquiv_link_even ν U =
      (fun c => U (crossEdgeEven m ν c),
        (fun e : InternalEdgeEven m ν => U e,
          fun e : InternalEdgeEven m ν => linkReflectConfig ν U e)) :=
  rfl

theorem measurePreserving_splitConfig_link_even (ν : Fin d) :
    MeasurePreserving (splitConfigEquiv_link_even (N := N) (m := m) ν)
      (configMeasure N (Edge d (2 * m)))
      ((configMeasure N (CutSiteEven m ν)).prod
        ((configMeasure N (InternalEdgeEven m ν)).prod
          (configMeasure N (InternalEdgeEven m ν)))) := by
  letI := suHaar_inv_invariant N
  have hi : ∀ i : FullIndexEven m ν,
      MeasurePreserving (orientEquivEven (N := N) ν i) (suHaar N) (suHaar N) := by
    intro i
    rcases i with i | (i | i)
    · exact MeasurePreserving.id _
    · exact MeasurePreserving.id _
    · change MeasurePreserving (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g) _ _
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using Measure.measurePreserving_inv (suHaar N)
      · simp only [if_neg h]
        change MeasurePreserving (id : GaugeGroup N → _) (suHaar N) (suHaar N)
        exact MeasurePreserving.id (suHaar N)
  have h1 := (measurePreserving_piCongrLeft
    (fun _ : Edge d (2 * m) => suHaar N) (splitEdgeEquiv_link_even ν)).symm
  have h2 := measurePreserving_pi (fun _ : FullIndexEven m ν => suHaar N)
    (fun _ : FullIndexEven m ν => suHaar N) hi
  have h3 := measurePreserving_sumPiEquivProdPi (fun _ : FullIndexEven m ν => suHaar N)
  have h4 := (MeasurePreserving.id (configMeasure N (CutSiteEven m ν))).prod
    (measurePreserving_sumPiEquivProdPi
      (fun _ : InternalEdgeEven m ν ⊕ InternalEdgeEven m ν => suHaar N))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Reconstruct a full configuration on `Edge d (2 * m)` from two half-configurations. -/
def glueEven (ν : Fin d) (X Y : HalfConfigEven N m ν) : ConfigSpace N (Edge d (2 * m)) :=
  (splitConfigEquiv_link_even ν).symm (halfDataEven ν (X, Y))

theorem glueEven_cross (ν : Fin d) (X Y : HalfConfigEven N m ν) (c : CutSiteEven m ν) :
    glueEven ν X Y (crossEdgeEven m ν c) =
      crossingValueEven ν c (boundaryEven X c) (boundaryEven Y c) :=
  congrArg (fun Z : FullDataEven N m ν => Z.1 c)
    ((splitConfigEquiv_link_even ν).apply_symm_apply (halfDataEven ν (X, Y)))

theorem glueEven_internal (ν : Fin d) (X Y : HalfConfigEven N m ν)
    (e : InternalEdgeEven m ν) :
    glueEven ν X Y e = internalEven X e :=
  congrArg (fun Z : FullDataEven N m ν => Z.2.1 e)
    ((splitConfigEquiv_link_even ν).apply_symm_apply (halfDataEven ν (X, Y)))

theorem glueEven_reflected_internal (ν : Fin d) (X Y : HalfConfigEven N m ν)
    (e : InternalEdgeEven m ν) :
    linkReflectConfig ν (glueEven ν X Y) e = internalEven Y e :=
  congrArg (fun Z : FullDataEven N m ν => Z.2.2 e)
    ((splitConfigEquiv_link_even ν).apply_symm_apply (halfDataEven ν (X, Y)))

theorem glueEven_cross_zero (ν : Fin d) (X Y : HalfConfigEven N m ν)
    (c : CutSiteEven m ν) (hc : (c.1 ν).val = 0) :
    glueEven ν X Y (c.1, ν) = (boundaryEven Y c)⁻¹ * boundaryEven X c := by
  simpa only [crossEdgeEven, crossingValueEven, if_pos hc] using glueEven_cross ν X Y c

theorem glueEven_cross_half (ν : Fin d) (X Y : HalfConfigEven N m ν)
    (c : CutSiteEven m ν) (hc : (c.1 ν).val = m) :
    glueEven ν X Y (c.1, ν) = (boundaryEven X c)⁻¹ * boundaryEven Y c := by
  have hn : (c.1 ν).val ≠ 0 := by rw [hc]; exact NeZero.ne m
  simpa only [crossEdgeEven, crossingValueEven, if_neg hn] using glueEven_cross ν X Y c

theorem measurePreserving_glueEven (ν : Fin d) :
    MeasurePreserving (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν =>
        glueEven ν Z.1 Z.2)
      ((halfMeasureEven N m ν).prod (halfMeasureEven N m ν))
      (configMeasure N (Edge d (2 * m))) :=
  (measurePreserving_splitConfig_link_even ν).symm.comp (measurePreserving_halfDataEven ν)

theorem glueEven_negative_internal (ν : Fin d) (X Y : HalfConfigEven N m ν)
    (e : InternalEdgeEven m ν) :
    glueEven ν X Y (linkReflectEdge ν e) =
      if e.1.2 = ν then (internalEven Y e)⁻¹ else internalEven Y e := by
  have h := glueEven_reflected_internal ν X Y e
  by_cases hd : e.1.2 = ν
  · simpa only [linkReflectConfig, if_pos hd, inv_inv] using congrArg Inv.inv h
  · simpa only [linkReflectConfig, if_neg hd] using h

theorem continuous_glueEven (ν : Fin d) :
    Continuous (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν => glueEven ν Z.1 Z.2) := by
  apply continuous_pi
  intro e
  obtain ⟨i, rfl⟩ := (splitEdgeEven_bijective ν).2 e
  rcases i with c | (e | e)
  · change Continuous (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν =>
      glueEven ν Z.1 Z.2 (crossEdgeEven m ν c))
    simp_rw [glueEven_cross]
    by_cases hc : (c.1 ν).val = 0
    · simp only [crossingValueEven, if_pos hc, boundaryEven]
      fun_prop
    · simp only [crossingValueEven, if_neg hc, boundaryEven]
      fun_prop
  · change Continuous (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν =>
      glueEven ν Z.1 Z.2 e)
    simp_rw [glueEven_internal]
    exact (continuous_apply (Sum.inl e : HalfEdgeEven m ν)).comp continuous_fst
  · change Continuous (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν =>
      glueEven ν Z.1 Z.2 (linkReflectEdge ν e))
    simp_rw [glueEven_negative_internal]
    by_cases hd : e.1.2 = ν
    · simp only [if_pos hd, internalEven]
      fun_prop
    · simp only [if_neg hd, internalEven]
      fun_prop

theorem measurable_glueEven (ν : Fin d) :
    Measurable (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν => glueEven ν Z.1 Z.2) :=
  (continuous_glueEven ν).measurable

omit [NeZero m] in
theorem crossingValueEven_swap (ν : Fin d) (c : CutSiteEven m ν) (x y : GaugeGroup N) :
    crossingValueEven ν c y x = (crossingValueEven ν c x y)⁻¹ := by
  by_cases h : (c.1 ν).val = 0 <;> simp [crossingValueEven, h]

/-- Link reflection exchanges the two doubled half-configurations on `Edge d (2 * m)`. -/
theorem linkReflectConfig_glueEven (ν : Fin d) (X Y : HalfConfigEven N m ν) :
    linkReflectConfig ν (glueEven ν X Y) = glueEven ν Y X := by
  apply (splitConfigEquiv_link_even ν).injective
  rw [splitConfigEquiv_link_even_apply, splitConfigEquiv_link_even_apply]
  apply Prod.ext
  · funext c
    change linkReflectConfig ν (glueEven ν X Y) (crossEdgeEven m ν c) =
      glueEven ν Y X (crossEdgeEven m ν c)
    have hc := crossEdgeEven_crossing m ν c
    simp only [linkReflectConfig, if_pos hc.1, linkReflectEdge_crossingEven ν _ hc,
      glueEven_cross]
    exact (crossingValueEven_swap ν c (boundaryEven X c) (boundaryEven Y c)).symm
  · apply Prod.ext
    · funext e
      change linkReflectConfig ν (glueEven ν X Y) e = glueEven ν Y X e
      rw [glueEven_reflected_internal, glueEven_internal]
    · funext e
      change linkReflectConfig ν (linkReflectConfig ν (glueEven ν X Y)) e =
        linkReflectConfig ν (glueEven ν Y X) e
      rw [linkReflectConfig_involutive, glueEven_internal, glueEven_reflected_internal]

/-- Positive-half completion with identity on the reflected half. -/
def completionEven (ν : Fin d) (X : HalfConfigEven N m ν) : ConfigSpace N (Edge d (2 * m)) :=
  glueEven ν X 1

theorem completionEven_internal (ν : Fin d) (X : HalfConfigEven N m ν)
    (e : InternalEdgeEven m ν) :
    completionEven ν X e = internalEven X e :=
  glueEven_internal ν X 1 e

theorem continuous_completionEven (ν : Fin d) :
    Continuous (completionEven (N := N) (m := m) ν) := by
  have h : completionEven (N := N) (m := m) ν =
      (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν => glueEven ν Z.1 Z.2) ∘
        (fun X : HalfConfigEven N m ν => (X, (1 : HalfConfigEven N m ν))) := rfl
  rw [h]
  exact (continuous_glueEven (N := N) (m := m) ν).comp
    (continuous_id.prodMk continuous_const)

theorem integral_glueEven (ν : Fin d) (F : ConfigSpace N (Edge d (2 * m)) → ℝ)
    (hF : Measurable F) :
    (∫ Z, F (glueEven ν Z.1 Z.2) ∂((halfMeasureEven N m ν).prod (halfMeasureEven N m ν))) =
      ∫ U, F U ∂(configMeasure N (Edge d (2 * m))) := by
  have hm := measurePreserving_glueEven (N := N) (m := m) ν
  rw [← hm.map_eq]
  exact (integral_map hm.measurable.aemeasurable hF.aestronglyMeasurable).symm

theorem partitionZ_glueEven (ν : Fin d) (β : ℝ) :
    partitionZ ((halfMeasureEven N m ν).prod (halfMeasureEven N m ν))
      (fun Z => wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν Z.1 Z.2)) β =
      partitionZ (configMeasure N (Edge d (2 * m)))
        (wilsonGibbsAction (torusPlaquettes d (2 * m))) β :=
  integral_glueEven ν _
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp)

/-- Normalized Wilson Gibbs law in doubled half-link coordinates on `Edge d (2 * m)`. -/
def doubledGibbsEven (ν : Fin d) (β : ℝ) :
    Measure (HalfConfigEven N m ν × HalfConfigEven N m ν) :=
  gibbsMeasure ((halfMeasureEven N m ν).prod (halfMeasureEven N m ν))
    (fun Z => wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν Z.1 Z.2)) β

instance doubledGibbsEven_isProbability (ν : Fin d) (β : ℝ) :
    IsProbabilityMeasure (doubledGibbsEven (N := N) (m := m) ν β) :=
  gibbsMeasure_isProbability _ _
    ((continuous_wilsonGibbsAction _).comp (continuous_glueEven ν)) β

theorem measurePreserving_glueEven_wilsonGibbs (ν : Fin d) (β : ℝ) :
    MeasurePreserving (fun Z : HalfConfigEven N m ν × HalfConfigEven N m ν =>
        glueEven ν Z.1 Z.2)
      (doubledGibbsEven ν β) (wilsonGibbs (torusPlaquettes d (2 * m)) β) := by
  let ρ : ConfigSpace N (Edge d (2 * m)) → ℝ≥0∞ := fun U =>
    ENNReal.ofReal (Real.exp (-β * wilsonGibbsAction (torusPlaquettes d (2 * m)) U))
  have hρ : Measurable ρ :=
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).ennreal_ofReal
  have hmap : (((halfMeasureEven N m ν).prod (halfMeasureEven N m ν)).withDensity
      (fun Z => ρ (glueEven ν Z.1 Z.2))).map (fun Z => glueEven ν Z.1 Z.2) =
        (configMeasure N (Edge d (2 * m))).withDensity ρ := by
    apply Measure.ext
    intro s hs
    rw [Measure.map_apply (measurable_glueEven ν) hs,
      withDensity_apply _ (hs.preimage (measurable_glueEven ν)), withDensity_apply _ hs]
    exact (measurePreserving_glueEven ν).setLIntegral_comp_preimage hs hρ
  refine ⟨measurable_glueEven ν, ?_⟩
  unfold doubledGibbsEven wilsonGibbs gibbsMeasure
  rw [Measure.map_smul _ (measurable_glueEven ν).aemeasurable, partitionZ_glueEven]
  exact congrArg (fun μ => (ENNReal.ofReal (partitionZ (configMeasure N (Edge d (2 * m)))
    (wilsonGibbsAction (torusPlaquettes d (2 * m))) β))⁻¹ • μ) hmap

theorem integral_glueEven_wilsonGibbs (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F) :
    (∫ Z, F (glueEven ν Z.1 Z.2) ∂doubledGibbsEven ν β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  have hm := measurePreserving_glueEven_wilsonGibbs (N := N) (m := m) ν β
  rw [← hm.map_eq]
  exact (integral_map hm.measurable.aemeasurable hF.aestronglyMeasurable).symm

theorem integrable_glueEven_wilsonGibbs_iff (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F) :
    Integrable (fun Z => F (glueEven ν Z.1 Z.2)) (doubledGibbsEven ν β) ↔
      Integrable F (wilsonGibbs (torusPlaquettes d (2 * m)) β) :=
  (measurePreserving_glueEven_wilsonGibbs ν β).integrable_comp hF.aestronglyMeasurable

theorem integral_wilsonGibbs_glueEven_density (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F) :
    (∫ U, F U ∂wilsonGibbs (torusPlaquettes d (2 * m)) β) =
      (partitionZ (configMeasure N (Edge d (2 * m)))
        (wilsonGibbsAction (torusPlaquettes d (2 * m))) β)⁻¹ *
        ∫ Z, Real.exp (-β * wilsonGibbsAction (torusPlaquettes d (2 * m))
            (glueEven ν Z.1 Z.2)) *
          F (glueEven ν Z.1 Z.2)
          ∂((halfMeasureEven N m ν).prod (halfMeasureEven N m ν)) := by
  rw [integral_wilsonGibbs]
  congr 1
  exact (integral_glueEven ν _
    (((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).mul hF)).symm

/-! ## Section 3: Plaquette partition and crossing-interaction factorization -/

/-- A torus plaquette's plane contains the reflection normal `ν`. -/
def CrossesEven (m : ℕ) (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  p.2.1.1 = ν ∨ p.2.1.2 = ν

instance (ν : Fin d) : DecidablePred (CrossesEven m ν) := fun _ => by
  unfold CrossesEven; infer_instance

/-- Plaquettes crossing either of the two link-reflection cuts `(p.1 ν).val = 0` or `m`. -/
def CrossingPlaqEven (m : ℕ) (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  CrossesEven m ν p ∧ ((p.1 ν).val = 0 ∨ (p.1 ν).val = m)

/-- Plaquettes lying wholly within the positive internal half `{1, ..., m}`. -/
def PositivePlaqEven (m : ℕ) (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  if CrossesEven m ν p then 1 ≤ (p.1 ν).val ∧ (p.1 ν).val < m
  else 1 ≤ (p.1 ν).val ∧ (p.1 ν).val ≤ m

instance (ν : Fin d) : DecidablePred (CrossingPlaqEven m ν) := fun _ => by
  unfold CrossingPlaqEven; infer_instance

instance (ν : Fin d) : DecidablePred (PositivePlaqEven m ν) := fun _ => by
  unfold PositivePlaqEven; infer_instance

theorem positivePlaqEven_reflect_iff (ν : Fin d) (p : TorusPlaq d (2 * m)) :
    PositivePlaqEven m ν (linkReflectPlaquette ν p) ↔
      ¬ CrossingPlaqEven m ν p ∧ ¬ PositivePlaqEven m ν p := by
  by_cases hd : CrossesEven m ν p
  · have hd' : p.2.1.1 = ν ∨ p.2.1.2 = ν := hd
    simpa [PositivePlaqEven, CrossingPlaqEven, CrossesEven, linkReflectPlaquette,
      reflectSite, hd'] using even_normal (p.1 ν)
  · have hd' : ¬ (p.2.1.1 = ν ∨ p.2.1.2 = ν) := hd
    simpa [PositivePlaqEven, CrossingPlaqEven, CrossesEven, linkReflectPlaquette,
      linkReflectSite, hd'] using even_tangent (p.1 ν)

omit [NeZero m] in
theorem crossingPlaqEven_not_positive (ν : Fin d) (p : TorusPlaq d (2 * m))
    (hp : CrossingPlaqEven m ν p) : ¬ PositivePlaqEven m ν p := by
  simpa only [PositivePlaqEven, if_pos hp.1] using even_crossing_not_normal (p.1 ν) hp.2

theorem plaquette_partition_even (ν : Fin d) (p : TorusPlaq d (2 * m)) :
    CrossingPlaqEven m ν p ∨ PositivePlaqEven m ν p ∨
      PositivePlaqEven m ν (linkReflectPlaquette ν p) := by
  rw [positivePlaqEven_reflect_iff]
  tauto

/-- Every link of a positive internal plaquette belongs to `InternalEven m ν`. -/
theorem positivePlaqEven_support (ν : Fin d) (p : TorusPlaq d (2 * m))
    (hp : PositivePlaqEven m ν p) (i : Fin 4) :
    InternalEven m ν (plaqTuple p i).1 := by
  have hne : p.2.1.1 ≠ p.2.1.2 := ne_of_lt p.2.2
  by_cases h1 : p.2.1.1 = ν <;> by_cases h2 : p.2.1.2 = ν
  · exact False.elim (hne (h1.trans h2.symm))
  · simp only [PositivePlaqEven, CrossesEven, h1, true_or, if_true] at hp
    have hadd : (p.1 ν + 1).val = (p.1 ν).val + 1 := val_add_one_of_lt_half hp.2
    fin_cases i <;>
      (simp [InternalEven, plaqTuple, shift, shiftBy, h1, h2, Ne.symm h2, hp, hadd]; try omega)
  · simp only [PositivePlaqEven, CrossesEven, h2, or_true, if_true] at hp
    have hadd : (p.1 ν + 1).val = (p.1 ν).val + 1 := val_add_one_of_lt_half hp.2
    fin_cases i <;>
      (simp [InternalEven, plaqTuple, shift, shiftBy, h2, h1, Ne.symm h1, hp, hadd]; try omega)
  · simp only [PositivePlaqEven, CrossesEven, h1, h2, or_self, if_false] at hp
    fin_cases i <;>
      simp [InternalEven, plaqTuple, shift, shiftBy, h1, h2, Ne.symm h1, Ne.symm h2, hp]

/-- Action of the positive internal plaquettes on `TorusPlaq d (2 * m)`. -/
def positiveActionEven (ν : Fin d) (U : ConfigSpace N (Edge d (2 * m))) : ℝ :=
  ∑ p : TorusPlaq d (2 * m), if PositivePlaqEven m ν p then plaqAction (plaqTuple p) U else 0

/-- Action of the crossing plaquettes at both cuts on `TorusPlaq d (2 * m)`. -/
def crossingActionEven (ν : Fin d) (U : ConfigSpace N (Edge d (2 * m))) : ℝ :=
  ∑ p : TorusPlaq d (2 * m), if CrossingPlaqEven m ν p then plaqAction (plaqTuple p) U else 0

theorem continuous_positiveActionEven (ν : Fin d) :
    Continuous (positiveActionEven (N := N) (m := m) ν) := by
  unfold positiveActionEven
  apply continuous_finsetSum
  intro p _
  by_cases h : PositivePlaqEven m ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using
      (continuous_const : Continuous (fun _ : ConfigSpace N (Edge d (2 * m)) => (0 : ℝ)))

theorem continuous_crossingActionEven (ν : Fin d) :
    Continuous (crossingActionEven (N := N) (m := m) ν) := by
  unfold crossingActionEven
  apply continuous_finsetSum
  intro p _
  by_cases h : CrossingPlaqEven m ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using
      (continuous_const : Continuous (fun _ : ConfigSpace N (Edge d (2 * m)) => (0 : ℝ)))

/-- Exact link-reflection decomposition of the full Wilson action on `TorusPlaq d (2 * m)`. -/
theorem wilsonAction_link_split_even (ν : Fin d) (U : ConfigSpace N (Edge d (2 * m))) :
    wilsonGibbsAction (torusPlaquettes d (2 * m)) U =
      crossingActionEven ν U + positiveActionEven ν U +
        positiveActionEven ν (linkReflectConfig ν U) := by
  have hre : positiveActionEven ν (linkReflectConfig ν U) =
      ∑ p : TorusPlaq d (2 * m),
        if PositivePlaqEven m ν (linkReflectPlaquette ν p)
          then plaqAction (plaqTuple p) U else 0 := by
    unfold positiveActionEven
    simp only [plaqAction, plaqObservable_linkReflectConfig]
    simpa only [linkReflectPlaquetteEquiv, Equiv.coe_fn_mk, linkReflectPlaquette_involutive] using
      (linkReflectPlaquetteEquiv ν).sum_comp
        (fun p => if PositivePlaqEven m ν (linkReflectPlaquette ν p)
          then 1 - plaqObservable (plaqTuple p) U else 0)
  rw [hre, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq d (2 * m), plaqAction (plaqTuple p) U) = _
  unfold crossingActionEven positiveActionEven
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hc : CrossingPlaqEven m ν p
  · simp [hc, crossingPlaqEven_not_positive ν p hc, positivePlaqEven_reflect_iff]
  · by_cases hp : PositivePlaqEven m ν p <;>
      simp [hc, hp, positivePlaqEven_reflect_iff]

abbrev CrossingPlaquetteEven (m : ℕ) (ν : Fin d) :=
  {p : TorusPlaq d (2 * m) // CrossingPlaqEven m ν p}

/-- Tangential direction of a crossing plaquette on `TorusPlaq d (2 * m)`. -/
def crossingDirectionEven (ν : Fin d) (p : CrossingPlaquetteEven m ν) : Fin d :=
  if p.1.2.1.1 = ν then p.1.2.1.2 else p.1.2.1.1

omit [NeZero m] in
theorem crossingDirectionEven_ne (ν : Fin d) (p : CrossingPlaquetteEven m ν) :
    crossingDirectionEven ν p ≠ ν := by
  unfold crossingDirectionEven
  split_ifs with h
  · exact fun h' => (ne_of_lt p.1.2.2) (h.trans h'.symm)
  · exact h

/-- Cut site of a crossing plaquette. -/
def crossingCutSite (ν : Fin d) (p : CrossingPlaquetteEven m ν) : CutSiteEven m ν :=
  ⟨p.1.1, p.2.2⟩

/-- Tangential translation preserves `CutSiteEven m ν`. -/
def cutShiftEven (ν : Fin d) (c : CutSiteEven m ν) (μ : Fin d) (hμ : μ ≠ ν) :
    CutSiteEven m ν :=
  ⟨shift c.1 μ, by simpa [shift, shiftBy, Ne.symm hμ] using c.2⟩

/-- Positive-side endpoint of the normal link at cut site `c`. -/
def posEndpointEven (ν : Fin d) (c : CutSiteEven m ν) : Site d (2 * m) :=
  if (c.1 ν).val = 0 then shift c.1 ν else c.1

theorem posEndpointEven_mem (ν : Fin d) (c : CutSiteEven m ν) :
    1 ≤ (posEndpointEven ν c ν).val ∧ (posEndpointEven ν c ν).val ≤ m := by
  have hm := NeZero.pos m
  rcases c.2 with h0 | hm_eq
  · have hc0 : c.1 ν = 0 := eq_zero_of_val_eq_zero h0
    rw [posEndpointEven, if_pos h0]
    simp only [shift, shiftBy, Function.update_self, hc0, zero_add, Nat.cast_one, val_one_even]
    omega
  · have hne : (c.1 ν).val ≠ 0 := by omega
    rw [posEndpointEven, if_neg hne, hm_eq]
    omega

/-- Positive-side tangential edge of a crossing plaquette at cut `c` in direction `μ`. -/
def tangentEdgeEven (ν : Fin d) (c : CutSiteEven m ν) (μ : Fin d) (hμ : μ ≠ ν) :
    InternalEdgeEven m ν :=
  ⟨(posEndpointEven ν c, μ), by simpa [InternalEven, hμ] using posEndpointEven_mem ν c⟩

/-- Group-valued half-plaquette transport in one half-configuration. -/
def halfTransportEven (ν : Fin d) (c : CutSiteEven m ν) (μ : Fin d) (hμ : μ ≠ ν)
    (X : HalfConfigEven N m ν) : GaugeGroup N :=
  boundaryEven X c * internalEven X (tangentEdgeEven ν c μ hμ) *
    (boundaryEven X (cutShiftEven ν c μ hμ))⁻¹

theorem continuous_halfTransportEven (ν : Fin d) (c : CutSiteEven m ν)
    (μ : Fin d) (hμ : μ ≠ ν) : Continuous (halfTransportEven (N := N) (m := m) ν c μ hμ) := by
  unfold halfTransportEven boundaryEven internalEven
  fun_prop

/-- At the lower cut `(c.1 ν).val = 0`, the crossing square holonomy trace equals
the trace pairing of its two half transports. -/
theorem square_zero_even (ν : Fin d) (c : CutSiteEven m ν) (hc : (c.1 ν).val = 0)
    (μ : Fin d) (hμ : μ ≠ ν) (X Y : HalfConfigEven N m ν) :
    normalizedTrace (squareHolonomy (glueEven ν X Y) c.1 ν μ) =
      normalizedTrace
        (halfTransportEven ν c μ hμ X * (halfTransportEven ν c μ hμ Y)⁻¹) := by
  have hq : ((cutShiftEven ν c μ hμ).1 ν).val = 0 := by
    simpa [cutShiftEven, shift, shiftBy, Ne.symm hμ] using hc
  have hpos : posEndpointEven ν c = shift c.1 ν := by simp [posEndpointEven, hc]
  have hnegative : glueEven ν X Y (c.1, μ) =
      internalEven Y (tangentEdgeEven ν c μ hμ) := by
    simpa only [tangentEdgeEven, hpos, linkReflectEdge, if_neg hμ,
      linkReflectSite_shift_plane_zero ν c.1 hc] using
      glueEven_negative_internal ν X Y (tangentEdgeEven ν c μ hμ)
  have hinternal : glueEven ν X Y (shift c.1 ν, μ) =
      internalEven X (tangentEdgeEven ν c μ hμ) := by
    simpa only [tangentEdgeEven, hpos] using
      glueEven_internal ν X Y (tangentEdgeEven ν c μ hμ)
  unfold squareHolonomy
  rw [glueEven_cross_zero ν X Y c hc, hinternal,
    show glueEven ν X Y (shift c.1 μ, ν) =
      (boundaryEven Y (cutShiftEven ν c μ hμ))⁻¹ *
        boundaryEven X (cutShiftEven ν c μ hμ) from
      glueEven_cross_zero ν X Y (cutShiftEven ν c μ hμ) hq,
    hnegative]
  exact crossing_trace _ _ _ _ _ _

/-- At the upper cut `(c.1 ν).val = m`, the crossing square holonomy trace also equals
the trace pairing of its two half transports. -/
theorem square_half_even (ν : Fin d) (c : CutSiteEven m ν) (hc : (c.1 ν).val = m)
    (μ : Fin d) (hμ : μ ≠ ν) (X Y : HalfConfigEven N m ν) :
    normalizedTrace (squareHolonomy (glueEven ν X Y) c.1 ν μ) =
      normalizedTrace
        (halfTransportEven ν c μ hμ X * (halfTransportEven ν c μ hμ Y)⁻¹) := by
  have hq : ((cutShiftEven ν c μ hμ).1 ν).val = m := by
    simpa [cutShiftEven, shift, shiftBy, Ne.symm hμ] using hc
  have hne : (c.1 ν).val ≠ 0 := by rw [hc]; exact NeZero.ne m
  have hpos : posEndpointEven ν c = c.1 := by simp [posEndpointEven, hne]
  have hnegative : glueEven ν X Y (shift c.1 ν, μ) =
      internalEven Y (tangentEdgeEven ν c μ hμ) := by
    simpa only [tangentEdgeEven, hpos, linkReflectEdge, if_neg hμ,
      linkReflectSite_plane_half ν c.1 hc] using
      glueEven_negative_internal ν X Y (tangentEdgeEven ν c μ hμ)
  have hinternal : glueEven ν X Y (c.1, μ) =
      internalEven X (tangentEdgeEven ν c μ hμ) := by
    simpa only [tangentEdgeEven, hpos] using
      glueEven_internal ν X Y (tangentEdgeEven ν c μ hμ)
  unfold squareHolonomy
  rw [glueEven_cross_half ν X Y c hc, hnegative,
    show glueEven ν X Y (shift c.1 μ, ν) =
      (boundaryEven X (cutShiftEven ν c μ hμ))⁻¹ *
        boundaryEven Y (cutShiftEven ν c μ hμ) from
      glueEven_cross_half ν X Y (cutShiftEven ν c μ hμ) hq,
    hinternal, crossing_trace]
  exact trace_pair_symm _ _

/-- Group-valued half-plaquette feature of a crossing plaquette on `TorusPlaq d (2 * m)`. -/
def crossingFeatureEven (ν : Fin d) (p : CrossingPlaquetteEven m ν)
    (X : HalfConfigEven N m ν) : GaugeGroup N :=
  halfTransportEven ν (crossingCutSite ν p)
    (crossingDirectionEven ν p) (crossingDirectionEven_ne ν p) X

theorem continuous_crossingFeatureEven (ν : Fin d) (p : CrossingPlaquetteEven m ν) :
    Continuous (crossingFeatureEven (N := N) (m := m) ν p) :=
  continuous_halfTransportEven _ _ _ _

theorem measurable_crossingFeatureEven (ν : Fin d) (p : CrossingPlaquetteEven m ν) :
    Measurable (crossingFeatureEven (N := N) (m := m) ν p) :=
  (continuous_crossingFeatureEven ν p).measurable

omit [NeZero m] in
theorem crossing_observable_normal_first_even (ν : Fin d) (p : CrossingPlaquetteEven m ν)
    (U : ConfigSpace N (Edge d (2 * m))) :
    plaqObservable (plaqTuple p.1) U =
      normalizedTrace (squareHolonomy U p.1.1 ν (crossingDirectionEven ν p)) := by
  rw [plaqObservable_tuple]
  by_cases h1 : p.1.2.1.1 = ν
  · simp [crossingDirectionEven, h1]
  · have h2 : p.1.2.1.2 = ν := p.2.1.resolve_left h1
    simp only [crossingDirectionEven, if_neg h1, h2]
    rw [squareHolonomy_swap, normalizedTrace_inv]

/-- Every crossing plaquette on `TorusPlaq d (2 * m)` is the trace pairing of its
two half-configuration features. -/
theorem crossing_plaq_glueEven (ν : Fin d) (p : CrossingPlaquetteEven m ν)
    (X Y : HalfConfigEven N m ν) :
    plaqObservable (plaqTuple p.1) (glueEven ν X Y) =
      normalizedTrace (crossingFeatureEven ν p X * (crossingFeatureEven ν p Y)⁻¹) := by
  rw [crossing_observable_normal_first_even]
  unfold crossingFeatureEven
  rcases p.2.2 with hc0 | hcm
  · exact square_zero_even ν (crossingCutSite ν p) hc0
      (crossingDirectionEven ν p) (crossingDirectionEven_ne ν p) X Y
  · exact square_half_even ν (crossingCutSite ν p) hcm
      (crossingDirectionEven ν p) (crossingDirectionEven_ne ν p) X Y

/-- Internal action of a half-configuration on `Edge d (2 * m)`. -/
def halfActionEven (ν : Fin d) (X : HalfConfigEven N m ν) : ℝ :=
  positiveActionEven ν (completionEven ν X)

theorem continuous_halfActionEven (ν : Fin d) :
    Continuous (halfActionEven (N := N) (m := m) ν) :=
  (continuous_positiveActionEven (N := N) (m := m) ν).comp
    (continuous_completionEven (N := N) (m := m) ν)

theorem measurable_halfActionEven (ν : Fin d) :
    Measurable (halfActionEven (N := N) (m := m) ν) :=
  (continuous_halfActionEven ν).measurable

theorem positiveActionEven_glue (ν : Fin d) (X Y : HalfConfigEven N m ν) :
    positiveActionEven ν (glueEven ν X Y) = halfActionEven ν X := by
  unfold halfActionEven positiveActionEven
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : PositivePlaqEven m ν p
  · simp only [if_pos hp]
    apply plaqAction_congr_tuple
    intro i
    have hi : InternalEven m ν (plaqTuple p i).1 := positivePlaqEven_support ν p hp i
    rw [show glueEven ν X Y (plaqTuple p i).1 = internalEven X ⟨(plaqTuple p i).1, hi⟩ from
      glueEven_internal ν X Y ⟨(plaqTuple p i).1, hi⟩]
    exact (completionEven_internal ν X ⟨(plaqTuple p i).1, hi⟩).symm
  · simp only [if_neg hp]

theorem crossingActionEven_glue (ν : Fin d) (X Y : HalfConfigEven N m ν) :
    crossingActionEven ν (glueEven ν X Y) =
      (Fintype.card (CrossingPlaquetteEven m ν) : ℝ) -
        ∑ p : CrossingPlaquetteEven m ν,
          normalizedTrace (crossingFeatureEven ν p X * (crossingFeatureEven ν p Y)⁻¹) := by
  have hs : crossingActionEven ν (glueEven ν X Y) =
      ∑ p : CrossingPlaquetteEven m ν, plaqAction (plaqTuple p.1) (glueEven ν X Y) := by
    unfold crossingActionEven
    rw [← Finset.sum_filter]
    exact Finset.sum_subtype _ (by simp) _
  rw [hs]
  simp only [plaqAction, crossing_plaq_glueEven, Finset.sum_sub_distrib, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul, mul_one]

/-- Exact factorization of the full Wilson action on `TorusPlaq d (2 * m)` in
doubled Haar coordinates. -/
theorem wilsonAction_glueEven (ν : Fin d) (X Y : HalfConfigEven N m ν) :
    wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν X Y) =
      (Fintype.card (CrossingPlaquetteEven m ν) : ℝ) +
        halfActionEven ν X + halfActionEven ν Y -
        ∑ p : CrossingPlaquetteEven m ν,
          normalizedTrace (crossingFeatureEven ν p X * (crossingFeatureEven ν p Y)⁻¹) := by
  rw [wilsonAction_link_split_even, crossingActionEven_glue, positiveActionEven_glue,
    linkReflectConfig_glueEven, positiveActionEven_glue]
  ring

/-! ## Section 4: Exponential-kernel link reflection positivity (`β ≥ 0`) -/

/-- Normalized Wilson density pulled back to doubled Haar coordinates on `Edge d (2 * m)`. -/
def doubledWeightEven (ν : Fin d) (β : ℝ)
    (p : HalfConfigEven N m ν × HalfConfigEven N m ν) : ℝ :=
  (partitionZ (configMeasure N (Edge d (2 * m)))
    (wilsonGibbsAction (torusPlaquettes d (2 * m))) β)⁻¹ *
    Real.exp (-β * wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν p.1 p.2))

theorem continuous_doubledWeightEven (ν : Fin d) (β : ℝ) :
    Continuous (doubledWeightEven (N := N) (m := m) ν β) := by
  let C : ℝ := (partitionZ (configMeasure N (Edge d (2 * m)))
    (wilsonGibbsAction (torusPlaquettes d (2 * m))) β)⁻¹
  have hR : Continuous (fun r : ℝ => C * Real.exp (-β * r)) := by fun_prop
  have hD := hR.comp (continuous_wilsonGibbsAction (N := N) (torusPlaquettes d (2 * m)))
  exact hD.comp (continuous_glueEven (N := N) (m := m) ν)

theorem boundedMeasurable_doubledWeightEven (ν : Fin d) (β : ℝ) :
    WilsonPositivePairing.BoundedMeasurable (doubledWeightEven (N := N) (m := m) ν β) := by
  obtain ⟨M, _, hM⟩ := exists_abs_le _ (continuous_doubledWeightEven (N := N) (m := m) ν β)
  exact ⟨(continuous_doubledWeightEven ν β).measurable, ⟨M, hM⟩⟩

theorem doubledWeightEven_symm (ν : Fin d) (β : ℝ) (X Y : HalfConfigEven N m ν) :
    doubledWeightEven ν β (X, Y) = doubledWeightEven ν β (Y, X) := by
  have h : wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν Y X) =
      wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν X Y) := by
    rw [← linkReflectConfig_glueEven, linkReflectConfig_eq_comp, Function.comp_apply,
      wilsonGibbsAction_reflectConfig, wilsonGibbsAction_spatialConfig]
  simp only [doubledWeightEven, h]

theorem integral_doubledWeightEven (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F) :
    (∫ p, doubledWeightEven ν β p * F (glueEven ν p.1 p.2)
      ∂(halfMeasureEven N m ν).prod (halfMeasureEven N m ν)) =
        ∫ U, F U ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  simp only [doubledWeightEven, mul_assoc]
  rw [integral_const_mul]
  exact (integral_wilsonGibbs_glueEven_density ν β F hF).symm

theorem integral_doubledWeightEven_one (ν : Fin d) (β : ℝ) :
    (∫ p, doubledWeightEven (N := N) (m := m) ν β p
      ∂(halfMeasureEven N m ν).prod (halfMeasureEven N m ν)) = 1 := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d (2 * m)) β
  simpa using integral_doubledWeightEven (N := N) (m := m) ν β (fun _ => 1) measurable_const

/-- Scalar link reflection positivity in doubled coordinates on `Edge d (2 * m)`
for every `β ≥ 0`. -/
theorem actual_scalar_positive_even (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β) :
    WilsonPositivePairing.ScalarPositive (halfMeasureEven N m ν)
      (doubledWeightEven ν β) := by
  intro F hF
  let f : HalfConfigEven N m ν → ℝ := fun X => Real.exp (-β * halfActionEven ν X) * F X
  have hfm : Measurable f :=
    (((continuous_halfActionEven (N := N) (m := m) ν).measurable.const_mul (-β)).exp).mul hF.1
  obtain ⟨D, _, hD⟩ := exists_abs_le (halfActionEven (N := N) (m := m) ν)
    (continuous_halfActionEven ν)
  obtain ⟨M, hM⟩ := hF.2
  have hfb : ∃ B, ∀ X, |f X| ≤ B := by
    refine ⟨Real.exp (|β| * D) * |M|, fun X => ?_⟩
    dsimp only [f]
    rw [abs_mul, abs_of_pos (Real.exp_pos _)]
    apply mul_le_mul _ ((hM X).trans (le_abs_self M)) (abs_nonneg _)
      (le_of_lt (Real.exp_pos _))
    apply Real.exp_le_exp.mpr
    calc
      -β * halfActionEven ν X ≤ |-β * halfActionEven ν X| := le_abs_self _
      _ = |β| * |halfActionEven ν X| := by rw [abs_mul, abs_neg]
      _ ≤ |β| * D := mul_le_mul_of_nonneg_left (hD X) (abs_nonneg _)
  let C : ℝ :=
    (partitionZ (configMeasure N (Edge d (2 * m)))
      (wilsonGibbsAction (torusPlaquettes d (2 * m))) β)⁻¹ *
    Real.exp (-β * (Fintype.card (CrossingPlaquetteEven m ν) : ℝ))
  have hC : 0 ≤ C :=
    mul_nonneg (inv_nonneg.mpr (le_of_lt (wilsonPartitionZ_pos _ _)))
      (le_of_lt (Real.exp_pos _))
  have hid (p : HalfConfigEven N m ν × HalfConfigEven N m ν) :
      doubledWeightEven ν β p * F p.1 * F p.2 =
        C * (f p.1 * f p.2 * Real.exp (β * ∑ q : CrossingPlaquetteEven m ν,
          normalizedTrace (crossingFeatureEven ν q p.1 *
            (crossingFeatureEven ν q p.2)⁻¹))) := by
    dsimp only [doubledWeightEven, C, f]
    rw [wilsonAction_glueEven]
    rw [show -β * ((Fintype.card (CrossingPlaquetteEven m ν) : ℝ) +
          halfActionEven ν p.1 + halfActionEven ν p.2 -
          ∑ q : CrossingPlaquetteEven m ν,
            normalizedTrace (crossingFeatureEven ν q p.1 *
              (crossingFeatureEven ν q p.2)⁻¹)) =
        -β * (Fintype.card (CrossingPlaquetteEven m ν) : ℝ) +
          (-β * halfActionEven ν p.1) + (-β * halfActionEven ν p.2) +
          β * ∑ q : CrossingPlaquetteEven m ν,
            normalizedTrace (crossingFeatureEven ν q p.1 *
              (crossingFeatureEven ν q p.2)⁻¹) by ring]
    simp only [Real.exp_add]
    ring
  unfold WilsonPositivePairing.scalarPairing
  simp_rw [hid]
  rw [integral_const_mul]
  exact mul_nonneg hC
    (WilsonPositiveKernel.integral_exp_sum_normalizedTrace_nonneg
      (halfMeasureEven N m ν) hfm hfb (crossingFeatureEven ν)
      (fun q => (continuous_crossingFeatureEven ν q).measurable) hβ)

/-- Matrix pairing under the normalized Wilson density on `Edge d (2 * m)` in
doubled half-link coordinates. -/
def matrixPairingEven (ν : Fin d) (β : ℝ)
    (F G : HalfConfigEven N m ν → GaugeGroup N) : ℝ :=
  WilsonPositivePairing.matrixPairing (halfMeasureEven N m ν)
    (doubledWeightEven ν β) F G

theorem actual_matrix_self_nonneg_even (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β)
    (F : HalfConfigEven N m ν → GaugeGroup N) (hF : Measurable F) :
    0 ≤ matrixPairingEven ν β F F :=
  WilsonPositivePairing.matrixPairing_self_nonneg (halfMeasureEven N m ν)
    (boundedMeasurable_doubledWeightEven ν β) (actual_scalar_positive_even ν hβ) F hF

theorem actual_matrix_sq_le_even (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β)
    (F G : HalfConfigEven N m ν → GaugeGroup N)
    (hF : Measurable F) (hG : Measurable G) :
    matrixPairingEven ν β F G ^ 2 ≤
      matrixPairingEven ν β F F * matrixPairingEven ν β G G :=
  WilsonPositivePairing.matrixPairing_sq_le (halfMeasureEven N m ν)
    (boundedMeasurable_doubledWeightEven ν β) (doubledWeightEven_symm ν β)
    (actual_scalar_positive_even ν hβ) F G hF hG

theorem internal_observable_glueEven {Y : Type*} (ν : Fin d)
    (F : ConfigSpace N (Edge d (2 * m)) → Y)
    (hF : DependsOn F {e | InternalEven m ν e}) (X Y' : HalfConfigEven N m ν) :
    F (glueEven ν X Y') = F (completionEven ν X) := by
  apply hF
  intro e he
  rw [glueEven_internal ν X Y' ⟨e, he⟩, completionEven_internal ν X ⟨e, he⟩]

/-- **Even-Torus Scalar Link Reflection Positivity (`β ≥ 0`):**
For any gauge rank `N`, dimension `d`, even side length `L = 2 * m` (`[NeZero m]`),
direction `ν : Fin d`, coupling `β ≥ 0`, and bounded measurable observable `F`
supported on `InternalEven m ν`,
`0 ≤ ∫ U, F U * F (linkReflectConfig ν U) ∂wilsonGibbs (torusPlaquettes d (2 * m)) β`. -/
theorem scalar_link_reflection_positive_even (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) (hFl : DependsOn F {e | InternalEven m ν e}) :
    0 ≤ ∫ U, F U * F (linkReflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  let f : HalfConfigEven N m ν → ℝ := fun X => F (completionEven ν X)
  have hfm : Measurable f := hF.comp (continuous_completionEven ν).measurable
  have hfb : ∃ M, ∀ X, |f X| ≤ M := by
    obtain ⟨M, hM⟩ := hFb
    exact ⟨M, fun X => hM (completionEven ν X)⟩
  have hp := actual_scalar_positive_even (N := N) (m := m) ν hβ f ⟨hfm, hfb⟩
  rw [← integral_doubledWeightEven ν β (fun U => F U * F (linkReflectConfig ν U))
    (hF.mul (hF.comp (measurable_linkReflectConfig ν)))]
  have hid (p : HalfConfigEven N m ν × HalfConfigEven N m ν) :
      doubledWeightEven ν β p * (F (glueEven ν p.1 p.2) *
        F (linkReflectConfig ν (glueEven ν p.1 p.2))) =
      doubledWeightEven ν β p * f p.1 * f p.2 := by
    rw [linkReflectConfig_glueEven,
      internal_observable_glueEven ν F hFl p.1 p.2,
      internal_observable_glueEven ν F hFl p.2 p.1]
    dsimp [f]
    ring
  simpa only [hid, WilsonPositivePairing.scalarPairing] using hp

/-! ## Section 5: Nonconstant half-link and internal-link controls on `Edge d (2 * m)` -/

/-- A half-link observable reading the normalized trace of a boundary half-link at the
origin cut `0 : Site d (2 * m)`. -/
def originCutSite (ν : Fin d) : CutSiteEven m ν :=
  ⟨0, Or.inl (by simp)⟩

def halfLinkTraceEven (ν : Fin d) (X : HalfConfigEven 2 m ν) : ℝ :=
  normalizedTrace (boundaryEven X (originCutSite ν))

omit [NeZero m] in
theorem continuous_halfLinkTraceEven (ν : Fin d) :
    Continuous (halfLinkTraceEven (m := m) ν) := by
  unfold halfLinkTraceEven boundaryEven normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp
      (continuous_apply (Sum.inr (originCutSite ν) : HalfEdgeEven m ν))).matrix_trace))

omit [NeZero m] in
theorem halfLinkTraceEven_nonconstant (ν : Fin d) :
    halfLinkTraceEven (m := m) ν 1 ≠
      halfLinkTraceEven (m := m) ν (centerFlip (Sum.inr (originCutSite ν))) := by
  norm_num [halfLinkTraceEven, boundaryEven, normalizedTrace, centerFlip, coe_negOneSU2,
    Matrix.trace, Fin.sum_univ_two]

/-- Nonconstant half-link control on `HalfConfigEven 2 m ν`: the doubled-coordinate
reflection pairing of `halfLinkTraceEven` is nonnegative for every `β ≥ 0` and `m ≥ 1`. -/
theorem halfLinkTraceEven_pair_nonneg (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ WilsonPositivePairing.scalarPairing (halfMeasureEven 2 m ν)
      (doubledWeightEven ν β) (halfLinkTraceEven ν) (halfLinkTraceEven ν) := by
  obtain ⟨M, _, hM⟩ := exists_abs_le _ (continuous_halfLinkTraceEven (m := m) ν)
  exact actual_scalar_positive_even ν hβ (halfLinkTraceEven ν)
    ⟨(continuous_halfLinkTraceEven ν).measurable, ⟨M, hM⟩⟩

/-- Tangential link observable at level `1` on `Edge d (2 * m)`, which belongs to
`InternalEven m ν` for every `m ≥ 1` (`[NeZero m]`) whenever `μ ≠ ν`. -/
def internalTangentLinkTraceEven (ν μ : Fin d)
    (U : ConfigSpace 2 (Edge d (2 * m))) : ℝ :=
  normalizedTrace (U (shift (0 : Site d (2 * m)) ν, μ))

omit [NeZero m] in
theorem continuous_internalTangentLinkTraceEven (ν μ : Fin d) :
    Continuous (internalTangentLinkTraceEven (m := m) ν μ) := by
  unfold internalTangentLinkTraceEven normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp
      (continuous_apply (shift (0 : Site d (2 * m)) ν, μ))).matrix_trace))

theorem internalTangentLinkTraceEven_dependsOn (ν μ : Fin d) (hμ : μ ≠ ν) :
    DependsOn (internalTangentLinkTraceEven (m := m) ν μ) {e | InternalEven m ν e} := by
  intro U V h
  unfold internalTangentLinkTraceEven
  apply congrArg normalizedTrace
  apply h (shift (0 : Site d (2 * m)) ν, μ)
  have hm := NeZero.pos m
  simp only [Set.mem_setOf_eq, InternalEven, if_neg hμ, shift, shiftBy,
    Function.update_self, Pi.zero_apply, zero_add, Nat.cast_one, val_one_even]
  omega

omit [NeZero m] in
theorem internalTangentLinkTraceEven_nonconstant (ν μ : Fin d) :
    internalTangentLinkTraceEven (m := m) ν μ 1 ≠
      internalTangentLinkTraceEven (m := m) ν μ
        (centerFlip (shift (0 : Site d (2 * m)) ν, μ)) := by
  norm_num [internalTangentLinkTraceEven, normalizedTrace, centerFlip, coe_negOneSU2,
    Matrix.trace, Fin.sum_univ_two]

/-- Original-law link reflection positivity applied to the nonconstant tangential
internal link observable on `Edge d (2 * m)` for any `m ≥ 1` and `μ ≠ ν`. -/
theorem internalTangentLinkTraceEven_pair_nonneg (ν μ : Fin d) (hμ : μ ≠ ν)
    {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ ∫ U, internalTangentLinkTraceEven ν μ U *
        internalTangentLinkTraceEven ν μ (linkReflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  obtain ⟨M, _, hM⟩ := exists_abs_le _ (continuous_internalTangentLinkTraceEven (m := m) ν μ)
  exact scalar_link_reflection_positive_even ν hβ _
    (continuous_internalTangentLinkTraceEven ν μ).measurable
    ⟨M, hM⟩ (internalTangentLinkTraceEven_dependsOn ν μ hμ)

-- Concrete L = 6 (m = 3) instantiation on Edge 4 6
example (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ WilsonPositivePairing.scalarPairing (halfMeasureEven 2 3 ν)
      (doubledWeightEven (m := 3) ν β)
      (halfLinkTraceEven (m := 3) ν) (halfLinkTraceEven (m := 3) ν) :=
  halfLinkTraceEven_pair_nonneg ν hβ

example {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ ∫ U, internalTangentLinkTraceEven (d := 4) (m := 3) 0 1 U *
        internalTangentLinkTraceEven (d := 4) (m := 3) 0 1 (linkReflectConfig 0 U)
      ∂wilsonGibbs (torusPlaquettes 4 6) β :=
  internalTangentLinkTraceEven_pair_nonneg (m := 3) 0 1 (by decide) hβ

#check @wilsonAction_link_split_even
#check @measurePreserving_glueEven_wilsonGibbs
#check @wilsonAction_glueEven
#check @actual_scalar_positive_even
#check @actual_matrix_sq_le_even
#check @scalar_link_reflection_positive_even
#check @halfLinkTraceEven_nonconstant
#check @halfLinkTraceEven_pair_nonneg
#check @internalTangentLinkTraceEven_pair_nonneg

assert_pure_kernel val_one_even
assert_pure_kernel eq_zero_of_val_eq_zero
assert_pure_kernel val_one_sub_even
assert_pure_kernel even_normal
assert_pure_kernel even_tangent
assert_pure_kernel even_crossing_not_normal
assert_pure_kernel one_sub_eq_add_one_of_val_eq_half
assert_pure_kernel linkReflectSite_plane_half
assert_pure_kernel linkReflectSite_shift_plane_zero
assert_pure_kernel InternalEven
assert_pure_kernel InternalEdgeEven
assert_pure_kernel CutSiteEven
assert_pure_kernel HalfEdgeEven
assert_pure_kernel HalfConfigEven
assert_pure_kernel internalEven
assert_pure_kernel boundaryEven
assert_pure_kernel halfMeasureEven
assert_pure_kernel halfMeasureEven_isProbability
assert_pure_kernel CrossingEven
assert_pure_kernel CrossingEdgeEven
assert_pure_kernel crossEdgeEven
assert_pure_kernel crossEdgeEven_crossing
assert_pure_kernel crossEndpointEven
assert_pure_kernel crossEndpointEven_crossEdgeEven
assert_pure_kernel crossEdgeEven_crossEndpointEven
assert_pure_kernel crossingEdgeEquivEven
assert_pure_kernel crossEdgeEven_injective
assert_pure_kernel crossingEven_not_internalEven
assert_pure_kernel internalEven_reflect_iff
assert_pure_kernel link_partition_even
assert_pure_kernel linkReflectEdge_crossingEven
assert_pure_kernel FullIndexEven
assert_pure_kernel splitEdgeEven
assert_pure_kernel splitEdgeEven_bijective
assert_pure_kernel splitEdgeEquiv_link_even
assert_pure_kernel crossingValueEven
assert_pure_kernel FullDataEven
assert_pure_kernel halfDataEven
assert_pure_kernel measurePreserving_crossingValueEven
assert_pure_kernel measurePreserving_halfDataEven
assert_pure_kernel orientEven
assert_pure_kernel orientEven_involutive
assert_pure_kernel continuous_orientEven
assert_pure_kernel orientEquivEven
assert_pure_kernel splitConfigEquiv_link_even
assert_pure_kernel splitConfigEquiv_link_even_apply
assert_pure_kernel measurePreserving_splitConfig_link_even
assert_pure_kernel glueEven
assert_pure_kernel glueEven_cross
assert_pure_kernel glueEven_internal
assert_pure_kernel glueEven_reflected_internal
assert_pure_kernel glueEven_cross_zero
assert_pure_kernel glueEven_cross_half
assert_pure_kernel measurePreserving_glueEven
assert_pure_kernel glueEven_negative_internal
assert_pure_kernel continuous_glueEven
assert_pure_kernel measurable_glueEven
assert_pure_kernel crossingValueEven_swap
assert_pure_kernel linkReflectConfig_glueEven
assert_pure_kernel completionEven
assert_pure_kernel completionEven_internal
assert_pure_kernel continuous_completionEven
assert_pure_kernel integral_glueEven
assert_pure_kernel partitionZ_glueEven
assert_pure_kernel doubledGibbsEven
assert_pure_kernel doubledGibbsEven_isProbability
assert_pure_kernel measurePreserving_glueEven_wilsonGibbs
assert_pure_kernel integral_glueEven_wilsonGibbs
assert_pure_kernel integrable_glueEven_wilsonGibbs_iff
assert_pure_kernel integral_wilsonGibbs_glueEven_density
assert_pure_kernel CrossesEven
assert_pure_kernel CrossingPlaqEven
assert_pure_kernel PositivePlaqEven
assert_pure_kernel positivePlaqEven_reflect_iff
assert_pure_kernel crossingPlaqEven_not_positive
assert_pure_kernel plaquette_partition_even
assert_pure_kernel positivePlaqEven_support
assert_pure_kernel positiveActionEven
assert_pure_kernel crossingActionEven
assert_pure_kernel continuous_positiveActionEven
assert_pure_kernel continuous_crossingActionEven
assert_pure_kernel wilsonAction_link_split_even
assert_pure_kernel CrossingPlaquetteEven
assert_pure_kernel crossingDirectionEven
assert_pure_kernel crossingDirectionEven_ne
assert_pure_kernel crossingCutSite
assert_pure_kernel cutShiftEven
assert_pure_kernel posEndpointEven
assert_pure_kernel posEndpointEven_mem
assert_pure_kernel tangentEdgeEven
assert_pure_kernel halfTransportEven
assert_pure_kernel continuous_halfTransportEven
assert_pure_kernel square_zero_even
assert_pure_kernel square_half_even
assert_pure_kernel crossingFeatureEven
assert_pure_kernel continuous_crossingFeatureEven
assert_pure_kernel measurable_crossingFeatureEven
assert_pure_kernel crossing_observable_normal_first_even
assert_pure_kernel crossing_plaq_glueEven
assert_pure_kernel halfActionEven
assert_pure_kernel continuous_halfActionEven
assert_pure_kernel measurable_halfActionEven
assert_pure_kernel positiveActionEven_glue
assert_pure_kernel crossingActionEven_glue
assert_pure_kernel wilsonAction_glueEven
assert_pure_kernel doubledWeightEven
assert_pure_kernel continuous_doubledWeightEven
assert_pure_kernel boundedMeasurable_doubledWeightEven
assert_pure_kernel doubledWeightEven_symm
assert_pure_kernel integral_doubledWeightEven
assert_pure_kernel integral_doubledWeightEven_one
assert_pure_kernel actual_scalar_positive_even
assert_pure_kernel matrixPairingEven
assert_pure_kernel actual_matrix_self_nonneg_even
assert_pure_kernel actual_matrix_sq_le_even
assert_pure_kernel internal_observable_glueEven
assert_pure_kernel scalar_link_reflection_positive_even
assert_pure_kernel originCutSite
assert_pure_kernel halfLinkTraceEven
assert_pure_kernel continuous_halfLinkTraceEven
assert_pure_kernel halfLinkTraceEven_nonconstant
assert_pure_kernel halfLinkTraceEven_pair_nonneg
assert_pure_kernel internalTangentLinkTraceEven
assert_pure_kernel continuous_internalTangentLinkTraceEven
assert_pure_kernel internalTangentLinkTraceEven_dependsOn
assert_pure_kernel internalTangentLinkTraceEven_nonconstant
assert_pure_kernel internalTangentLinkTraceEven_pair_nonneg

assert_no_sorry wilsonAction_link_split_even
assert_no_sorry measurePreserving_glueEven_wilsonGibbs
assert_no_sorry wilsonAction_glueEven
assert_no_sorry actual_scalar_positive_even
assert_no_sorry actual_matrix_sq_le_even
assert_no_sorry scalar_link_reflection_positive_even
assert_no_sorry halfLinkTraceEven_nonconstant
assert_no_sorry halfLinkTraceEven_pair_nonneg
assert_no_sorry internalTangentLinkTraceEven_nonconstant
assert_no_sorry internalTangentLinkTraceEven_pair_nonneg

#print axioms wilsonAction_link_split_even
#print axioms measurePreserving_glueEven_wilsonGibbs
#print axioms wilsonAction_glueEven
#print axioms actual_scalar_positive_even
#print axioms scalar_link_reflection_positive_even
#print axioms halfLinkTraceEven_pair_nonneg
#print axioms internalTangentLinkTraceEven_pair_nonneg

end PhysProof.WilsonEvenTorusLinkReflection
