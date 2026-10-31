import PhysProof.Physics.QFT.Constructive.WilsonTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonReflectionPositivity
import PhysProof.Physics.QFT.Constructive.WilsonReflectionKernel
import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
import Mathlib.Logic.Function.DependsOn

/-!
# Reflection Positivity of the General Even-Torus Wilson Law

`WilsonTorusReflection.lean` defines the site reflection `reflectSite`, link reflection
`reflectEdge`, configuration reflection `reflectConfig`, and plaquette reflection
`reflectPlaquette` for arbitrary dimension `d` and arbitrary periodic side length `L`,
and proves that `reflectConfig` preserves both product Haar measure and the normalized
Wilson Gibbs measure `wilsonGibbs (torusPlaquettes d L) β`.

`WilsonReflectionPositivity.lean` specialized the three-way link/plaquette partition
and scalar reflection positivity to `d = 4, L = 4` by using finite `decide` lemmas on
`ZMod 4`.

This module lifts the entire site-reflection positivity architecture to **arbitrary
spacetime dimension `d` and arbitrary even torus side length `L = 2 * m` (`[NeZero m]`)**,
corresponding to Stage C (`C0-even-torus-site-RP`) of `road-2026-10-13-001`:

1. **General Even-Torus Modular Reflection Arithmetic (`ZMod (2 * m)`):**
   - `val_neg_even`: explicit value of `(-z).val` on `ZMod (2 * m)`.
   - `val_neg_sub_one_even`: for all `z : ZMod (2 * m)`, `(-z - 1).val = 2 * m - 1 - z.val`.
   - `val_add_one_of_lt_half`: for `z.val < m`, `(z + 1).val = z.val + 1`.
   - `reflectSite_fixed_even_iff`: a site `x : Site d (2 * m)` is fixed by `reflectSite ν`
     if and only if `(x ν).val = 0 ∨ (x ν).val = m` (the two reflection hyperplanes
     $x_\nu = 0$ and $x_\nu = m$).

2. **General Even-Torus Link and Plaquette Tripartition:**
   - `BoundaryEven m ν`, `PositiveEven m ν`, `ClosedPositiveEven m ν`: tangential fixed-plane
     links, open positive-half links (including normal links with $0 \le x_\nu < m$ and
     tangential links with $0 < x_\nu < m$), and closed positive-half support.
   - `positiveEven_reflect_iff` and `link_partition_even`: every link on `Edge d (2 * m)`
     belongs to `BoundaryEven`, `PositiveEven`, or `PositiveEven ∘ reflectEdge` disjointly.
   - `splitEdgeEquiv_even`: bijection `SplitEdgeEven d m ν ≃ Edge d (2 * m)`.
   - `BoundaryPlaqEven m ν`, `PositivePlaqEven m ν`, `positivePlaqEven_reflect_iff`,
     `boundaryPlaqEven_support`, `positivePlaqEven_support`, and `wilsonAction_split_even`:
     the genuine Wilson action on `TorusPlaq d (2 * m)` decomposes into
     `boundaryActionEven m ν U + positiveActionEven m ν U +`
     `positiveActionEven m ν (reflectConfig ν U)`
     with zero plaquettes crossing between the two open halves.

3. **General Even-Torus Haar Disintegration and Scalar Reflection Positivity:**
   - `splitConfigEquiv_even` and `measurePreserving_splitConfig_even`: product Haar measure
     on `ConfigSpace N (Edge d (2 * m))` disintegrates into boundary Haar and two independent
     copies of positive-half Haar.
   - `scalar_reflection_positive_even`: for every gauge group rank `N`, every spacetime
     dimension `d`, every half-period `m` (`[NeZero m]`), every reflection axis `ν : Fin d`,
     every real coupling `β : ℝ`, and every bounded measurable observable
     `F : ConfigSpace N (Edge d (2 * m)) → ℝ` supported on `ClosedPositiveEven m ν`,
     $$0 \le \int F(U)\, F(\Theta_\nu U)\, d\mu^{\mathrm{Wilson}}_{d, 2m, \beta}(U).$$
   - `linkTraceEven` and `linkTraceEven_reflected_nonneg`: explicit nonconstant $SU(2)$
     closed-half observable valid on any even torus `Edge d (2 * m)` (`[NeZero m]`),
     instantiated at `d = 4, m = 3` (`L = 6` torus).

4. **Link-Predicate Compatibility at `d = 4, L = 4` and Odd-$L$ (`L = 2 * m + 1`) Obstruction:**
   - `boundaryEven_two_iff`, `positiveEven_two_iff`, `closedPositiveEven_two_eq`: at
     `d = 4, m = 2`, `BoundaryEven 2 ν`, `PositiveEven 2 ν` and `ClosedPositiveEven 2 ν` coincide
     with the link predicates `Boundary ν`, `Positive ν` and `ClosedPositive ν` of
     `WilsonReflectionPositivity.lean`. The plaquette predicates `BoundaryPlaq` and `PositivePlaq`
     are not compared with `BoundaryPlaqEven 2` and `PositivePlaqEven 2`. The side-4 theorem
     `WilsonReflectionPositivity.scalar_reflection_positive` keeps its own parallel proof; it is
     not derived here, although it follows in one step from `scalar_reflection_positive_even` by
     rewriting with `closedPositiveEven_two_eq`.
   - `reflectEdge_antipodalNormalEdgeOdd`, `reflectConfig_antipodalNormalEdgeOdd`, and
     `no_disjoint_normal_link_partition_odd`: on any odd torus `Edge d (2 * m + 1)`, the
     antipodal normal link at $x_\nu = m$ satisfies `-m - 1 = m \pmod{2m+1}`, so `reflectEdge ν`
     fixes its stored link label while `reflectConfig ν` inverts its gauge variable, proving
     that site reflection cannot admit a disjoint positive/negative normal-link partition on
     an odd torus.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonEvenTorusReflection

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection WilsonReflectionPositivity
open scoped ENNReal

variable {N d m : ℕ}

/-! ## Section 1: Modular Reflection Arithmetic on `ZMod (2 * m)` -/

instance instNeZeroTwoMul [NeZero m] : NeZero (2 * m) :=
  ⟨by have := NeZero.ne m; omega⟩

instance instNeZeroTwoMulAddOne (m : ℕ) : NeZero (2 * m + 1) :=
  ⟨by omega⟩

/-- Explicit value of `(-z).val` in `ZMod (2 * m)`: either `z.val = 0` and `(-z).val = 0`,
or `0 < z.val < 2 * m` and `(-z).val = 2 * m - z.val`. -/
theorem val_neg_even [NeZero m] (z : ZMod (2 * m)) :
    (z.val = 0 ∧ (-z).val = 0) ∨
      (0 < z.val ∧ z.val < 2 * m ∧ (-z).val = 2 * m - z.val) := by
  have hlt : z.val < 2 * m := ZMod.val_lt z
  by_cases hz : z = 0
  · subst hz
    exact Or.inl ⟨ZMod.val_zero, by simp⟩
  · have hzv : z.val ≠ 0 := fun h =>
      hz (by rw [← ZMod.natCast_zmod_val z, h, Nat.cast_zero])
    refine Or.inr ⟨Nat.pos_of_ne_zero hzv, hlt, ?_⟩
    have hlt' : 2 * m - z.val < 2 * m := by omega
    have hcast : ((2 * m - z.val : ℕ) : ZMod (2 * m)) = -z := by
      apply eq_neg_of_add_eq_zero_left
      calc
        ((2 * m - z.val : ℕ) : ZMod (2 * m)) + z
            = ((2 * m - z.val : ℕ) : ZMod (2 * m)) + (z.val : ZMod (2 * m)) := by
              rw [ZMod.natCast_zmod_val]
        _ = ((2 * m - z.val + z.val : ℕ) : ZMod (2 * m)) := by push_cast; ring
        _ = ((2 * m : ℕ) : ZMod (2 * m)) := by congr 1; omega
        _ = 0 := ZMod.natCast_self (2 * m)
    rw [← hcast, ZMod.val_natCast_of_lt hlt']

/-- For every `z : ZMod (2 * m)`, shifting the reflected coordinate by `-1` yields
`(-z - 1).val = 2 * m - 1 - z.val`. -/
theorem val_neg_sub_one_even [NeZero m] (z : ZMod (2 * m)) :
    (-z - 1).val = 2 * m - 1 - z.val := by
  have hlt : z.val < 2 * m := ZMod.val_lt z
  have hlt' : 2 * m - 1 - z.val < 2 * m := by omega
  have hcast : ((2 * m - 1 - z.val : ℕ) : ZMod (2 * m)) = -z - 1 := by
    calc
      ((2 * m - 1 - z.val : ℕ) : ZMod (2 * m))
          = ((2 * m - 1 - z.val : ℕ) : ZMod (2 * m)) + (z + 1) - (z + 1) := by ring
      _ = (((2 * m - 1 - z.val : ℕ) : ZMod (2 * m)) +
            ((z.val : ZMod (2 * m)) + 1)) - (z + 1) := by
            rw [ZMod.natCast_zmod_val]
      _ = ((2 * m - 1 - z.val + z.val + 1 : ℕ) : ZMod (2 * m)) - (z + 1) := by
            push_cast; ring
      _ = ((2 * m : ℕ) : ZMod (2 * m)) - (z + 1) := by
            congr 2; omega
      _ = 0 - (z + 1) := by rw [ZMod.natCast_self (2 * m)]
      _ = -z - 1 := by ring
  rw [← hcast, ZMod.val_natCast_of_lt hlt']

/-- For `z : ZMod (2 * m)` in the positive half `z.val < m`, incrementing by `1` does not
wrap around `2 * m`: `(z + 1).val = z.val + 1`. -/
theorem val_add_one_of_lt_half [NeZero m] {z : ZMod (2 * m)} (hz : z.val < m) :
    (z + 1).val = z.val + 1 := by
  have hlt : z.val + 1 < 2 * m := by omega
  have hcast : ((z.val + 1 : ℕ) : ZMod (2 * m)) = z + 1 := by
    push_cast
    rw [ZMod.natCast_zmod_val]
  rw [← hcast, ZMod.val_natCast_of_lt hlt]

/-- On `ZMod (2 * m)`, negation fixes `z` if and only if `z.val = 0` or `z.val = m`. -/
theorem neg_eq_self_even_iff [NeZero m] (z : ZMod (2 * m)) :
    -z = z ↔ z.val = 0 ∨ z.val = m := by
  constructor
  · intro h
    have hval : (-z).val = z.val := congrArg ZMod.val h
    rcases val_neg_even z with ⟨hz0, _⟩ | ⟨_, _, hneg⟩
    · exact Or.inl hz0
    · right; omega
  · intro h
    apply ZMod.val_injective
    rcases val_neg_even z with ⟨hz0, hneg0⟩ | ⟨_, _, hneg⟩ <;> omega

/-- A site on `Site d (2 * m)` is fixed by `reflectSite ν` if and only if its `ν`-coordinate
lies on one of the two reflection hyperplanes `(x ν).val = 0` or `(x ν).val = m`. -/
theorem reflectSite_fixed_even_iff [NeZero m] (ν : Fin d) (x : Site d (2 * m)) :
    reflectSite ν x = x ↔ (x ν).val = 0 ∨ (x ν).val = m := by
  constructor
  · intro h
    have hν := congrFun h ν
    simp only [reflectSite, Function.update_self] at hν
    exact (neg_eq_self_even_iff (x ν)).mp hν
  · intro h
    ext μ
    by_cases hμ : μ = ν
    · subst hμ
      simp [reflectSite, (neg_eq_self_even_iff (x μ)).mpr h]
    · simp [reflectSite, hμ]

private theorem even_boundary [NeZero m] (z : ZMod (2 * m)) :
    (z.val = 0 ∨ z.val = m) → ¬ (0 < z.val ∧ z.val < m) := by
  omega

private theorem even_normal [NeZero m] (z : ZMod (2 * m)) :
    (-z - 1).val < m ↔ ¬ (z.val < m) := by
  have hlt : z.val < 2 * m := ZMod.val_lt z
  rw [val_neg_sub_one_even]
  omega

private theorem even_tangent [NeZero m] (z : ZMod (2 * m)) :
    (0 < (-z).val ∧ (-z).val < m) ↔
      ¬ (z.val = 0 ∨ z.val = m) ∧ ¬ (0 < z.val ∧ z.val < m) := by
  rcases val_neg_even z with ⟨hz0, hneg0⟩ | ⟨hpos, hlt, hneg⟩ <;> omega

/-! ## Section 2: General Even-Torus Link Partition (`Edge d (2 * m)`) -/

/-- Tangential links lying in either fixed hyperplane $x_\nu = 0$ or $x_\nu = m$
on `Edge d (2 * m)`. -/
def BoundaryEven (m : ℕ) (ν : Fin d) (e : Edge d (2 * m)) : Prop :=
  e.2 ≠ ν ∧ ((e.1 ν).val = 0 ∨ (e.1 ν).val = m)

/-- Links in the open positive half of `Edge d (2 * m)`: normal links at $0 \le x_\nu < m$
and tangential links at $0 < x_\nu < m$. -/
def PositiveEven (m : ℕ) (ν : Fin d) (e : Edge d (2 * m)) : Prop :=
  if e.2 = ν then (e.1 ν).val < m else 0 < (e.1 ν).val ∧ (e.1 ν).val < m

/-- Closed positive-half link support on `Edge d (2 * m)`, including both fixed hyperplanes. -/
def ClosedPositiveEven (m : ℕ) (ν : Fin d) : Set (Edge d (2 * m)) :=
  {e | BoundaryEven m ν e ∨ PositiveEven m ν e}

instance (m : ℕ) (ν : Fin d) : DecidablePred (BoundaryEven m ν) := fun _ =>
  inferInstanceAs (Decidable (_ ≠ _ ∧ (_ = _ ∨ _ = _)))

instance (m : ℕ) (ν : Fin d) : DecidablePred (PositiveEven m ν) := fun _ => by
  unfold PositiveEven; infer_instance

/-- Explicit coordinate characterization of `ClosedPositiveEven m ν`: normal links have
`(e.1 ν).val < m` and tangential links have `(e.1 ν).val ≤ m`. -/
theorem closedPositiveEven_iff (m : ℕ) (ν : Fin d) (e : Edge d (2 * m)) :
    e ∈ ClosedPositiveEven m ν ↔
      if e.2 = ν then (e.1 ν).val < m else (e.1 ν).val ≤ m := by
  by_cases h : e.2 = ν
  · simp [ClosedPositiveEven, BoundaryEven, PositiveEven, h]
  · simp only [ClosedPositiveEven, Set.mem_setOf_eq, BoundaryEven, PositiveEven, h, if_false,
      ne_eq, not_false_eq_true, true_and]
    omega

/-- Boundary links on `Edge d (2 * m)` are fixed as stored link labels by `reflectEdge ν`. -/
theorem reflectEdge_boundary_even [NeZero m] (ν : Fin d) (e : Edge d (2 * m))
    (h : BoundaryEven m ν e) :
    reflectEdge ν e = e := by
  have hx := (reflectSite_fixed_even_iff ν e.1).2 h.2
  simp [reflectEdge, h.1, hx]

/-- Boundary links on `Edge d (2 * m)` are disjoint from open positive-half links. -/
theorem boundaryEven_not_positiveEven [NeZero m] (ν : Fin d) (e : Edge d (2 * m))
    (h : BoundaryEven m ν e) :
    ¬ PositiveEven m ν e := by
  simpa only [PositiveEven, if_neg h.1] using even_boundary (e.1 ν) h.2

/-- A reflected link lies in `PositiveEven m ν` if and only if the original link lies in
neither `BoundaryEven m ν` nor `PositiveEven m ν`. -/
theorem positiveEven_reflect_iff [NeZero m] (ν : Fin d) (e : Edge d (2 * m)) :
    PositiveEven m ν (reflectEdge ν e) ↔
      ¬ BoundaryEven m ν e ∧ ¬ PositiveEven m ν e := by
  by_cases hd : e.2 = ν
  · simpa [PositiveEven, BoundaryEven, reflectEdge, hd, back] using even_normal (e.1 ν)
  · simpa [PositiveEven, BoundaryEven, reflectEdge, hd] using even_tangent (e.1 ν)

/-- Every link on `Edge d (2 * m)` belongs to the boundary, the open positive half,
or the reflected open positive half. -/
theorem link_partition_even [NeZero m] (ν : Fin d) (e : Edge d (2 * m)) :
    BoundaryEven m ν e ∨ PositiveEven m ν e ∨ PositiveEven m ν (reflectEdge ν e) := by
  rw [positiveEven_reflect_iff]
  tauto

abbrev BoundaryEdgeEven (d m : ℕ) (ν : Fin d) := {e : Edge d (2 * m) // BoundaryEven m ν e}
abbrev PositiveEdgeEven (d m : ℕ) (ν : Fin d) := {e : Edge d (2 * m) // PositiveEven m ν e}
abbrev SplitEdgeEven (d m : ℕ) (ν : Fin d) :=
  BoundaryEdgeEven d m ν ⊕ (PositiveEdgeEven d m ν ⊕ PositiveEdgeEven d m ν)

/-- Map from the split link index type `SplitEdgeEven d m ν` to `Edge d (2 * m)`. -/
def splitEdgeEven (ν : Fin d) : SplitEdgeEven d m ν → Edge d (2 * m)
  | .inl e => e.1
  | .inr (.inl e) => e.1
  | .inr (.inr e) => reflectEdge ν e.1

theorem splitEdgeEven_bijective [NeZero m] (ν : Fin d) :
    Function.Bijective (splitEdgeEven (d := d) (m := m) ν) := by
  constructor
  · intro a b hab
    rcases a with a | a <;> rcases b with b | b
    · exact congrArg Sum.inl (Subtype.ext hab)
    · rcases b with b | b
      · simp only [splitEdgeEven] at hab
        have hbp : PositiveEven m ν a.1 := hab.symm ▸ b.2
        exact False.elim (boundaryEven_not_positiveEven (m := m) ν a.1 a.2 hbp)
      · simp only [splitEdgeEven] at hab
        have hb := (positiveEven_reflect_iff (m := m) ν (reflectEdge ν b.1)).1
          (by simpa using b.2)
        exact False.elim (hb.1 (hab ▸ a.2))
    · rcases a with a | a
      · simp only [splitEdgeEven] at hab
        have hap : PositiveEven m ν b.1 := hab ▸ a.2
        exact False.elim (boundaryEven_not_positiveEven (m := m) ν b.1 b.2 hap)
      · simp only [splitEdgeEven] at hab
        have ha := (positiveEven_reflect_iff (m := m) ν (reflectEdge ν a.1)).1
          (by simpa using a.2)
        exact False.elim (ha.1 (hab.symm ▸ b.2))
    · rcases a with a | a <;> rcases b with b | b
      · exact congrArg (Sum.inr ∘ Sum.inl) (Subtype.ext hab)
      · simp only [splitEdgeEven] at hab
        have hb := (positiveEven_reflect_iff (m := m) ν (reflectEdge ν b.1)).1
          (by simpa using b.2)
        exact False.elim (hb.2 (hab ▸ a.2))
      · simp only [splitEdgeEven] at hab
        have ha := (positiveEven_reflect_iff (m := m) ν (reflectEdge ν a.1)).1
          (by simpa using a.2)
        exact False.elim (ha.2 (hab.symm ▸ b.2))
      · have h := congrArg (reflectEdge ν) hab
        simp only [splitEdgeEven, reflectEdge_involutive] at h
        exact congrArg (Sum.inr ∘ Sum.inr) (Subtype.ext h)
  · intro e
    rcases link_partition_even (m := m) ν e with hb | hp | hn
    · exact ⟨.inl ⟨e, hb⟩, rfl⟩
    · exact ⟨.inr (.inl ⟨e, hp⟩), rfl⟩
    · exact ⟨.inr (.inr ⟨reflectEdge ν e, hn⟩), reflectEdge_involutive ν e⟩

/-- Equivalence reindexing `Edge d (2 * m)` into boundary links and two copies of
open positive-half links. -/
def splitEdgeEquiv_even [NeZero m] (ν : Fin d) : SplitEdgeEven d m ν ≃ Edge d (2 * m) :=
  Equiv.ofBijective (splitEdgeEven ν) (splitEdgeEven_bijective ν)

/-! ## Section 3: General Even-Torus Plaquette Partition and Action Decomposition -/

/-- Plaquettes on `TorusPlaq d (2 * m)` whose plane contains the reflection direction `ν`. -/
def CrossesEven (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  p.2.1.1 = ν ∨ p.2.1.2 = ν

instance (ν : Fin d) : DecidablePred (CrossesEven (m := m) ν) := fun _ => by
  unfold CrossesEven; infer_instance

/-- Tangential plaquettes lying in either reflection hyperplane $x_\nu = 0$ or $x_\nu = m$. -/
def BoundaryPlaqEven (m : ℕ) (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  ¬ CrossesEven ν p ∧ ((p.1 ν).val = 0 ∨ (p.1 ν).val = m)

/-- Open positive-half plaquettes on `TorusPlaq d (2 * m)`. -/
def PositivePlaqEven (m : ℕ) (ν : Fin d) (p : TorusPlaq d (2 * m)) : Prop :=
  if CrossesEven ν p then (p.1 ν).val < m else 0 < (p.1 ν).val ∧ (p.1 ν).val < m

instance (m : ℕ) (ν : Fin d) : DecidablePred (BoundaryPlaqEven m ν) := fun _ => by
  unfold BoundaryPlaqEven; infer_instance

instance (m : ℕ) (ν : Fin d) : DecidablePred (PositivePlaqEven m ν) := fun _ => by
  unfold PositivePlaqEven; infer_instance

/-- A reflected plaquette lies in `PositivePlaqEven m ν` if and only if the original plaquette
lies in neither `BoundaryPlaqEven m ν` nor `PositivePlaqEven m ν`. -/
theorem positivePlaqEven_reflect_iff [NeZero m] (ν : Fin d) (p : TorusPlaq d (2 * m)) :
    PositivePlaqEven m ν (reflectPlaquette ν p) ↔
      ¬ BoundaryPlaqEven m ν p ∧ ¬ PositivePlaqEven m ν p := by
  by_cases hd : CrossesEven ν p
  · have hd' : p.2.1.1 = ν ∨ p.2.1.2 = ν := hd
    simpa [PositivePlaqEven, BoundaryPlaqEven, CrossesEven, reflectPlaquette, hd', back]
      using even_normal (p.1 ν)
  · have hd' : ¬ (p.2.1.1 = ν ∨ p.2.1.2 = ν) := hd
    simpa [PositivePlaqEven, BoundaryPlaqEven, CrossesEven, reflectPlaquette, hd']
      using even_tangent (p.1 ν)

/-- Boundary plaquettes on `TorusPlaq d (2 * m)` use only boundary links. -/
theorem boundaryPlaqEven_support (ν : Fin d) (p : TorusPlaq d (2 * m))
    (hp : BoundaryPlaqEven m ν p) (i : Fin 4) :
    BoundaryEven m ν (plaqTuple p i).1 := by
  rcases hp with ⟨hd, hx⟩
  have hd1 : p.2.1.1 ≠ ν := fun h => hd (Or.inl h)
  have hd2 : p.2.1.2 ≠ ν := fun h => hd (Or.inr h)
  fin_cases i <;>
    simpa [plaqTuple, BoundaryEven, shift, shiftBy, hd1, hd2, Ne.symm hd1, Ne.symm hd2] using hx

/-- Positive plaquettes on `TorusPlaq d (2 * m)` use only links in `ClosedPositiveEven m ν`. -/
theorem positivePlaqEven_support [NeZero m] (ν : Fin d) (p : TorusPlaq d (2 * m))
    (hp : PositivePlaqEven m ν p) (i : Fin 4) :
    (plaqTuple p i).1 ∈ ClosedPositiveEven m ν := by
  rw [closedPositiveEven_iff]
  have hne : p.2.1.1 ≠ p.2.1.2 := ne_of_lt p.2.2
  by_cases h1 : p.2.1.1 = ν <;> by_cases h2 : p.2.1.2 = ν
  · exact False.elim (hne (h1.trans h2.symm))
  · simp only [PositivePlaqEven, CrossesEven, h1, true_or, if_true] at hp
    have hstep : (p.1 ν + 1).val ≤ m := by
      rw [val_add_one_of_lt_half hp]
      omega
    have hle : (p.1 ν).val ≤ m := le_of_lt hp
    fin_cases i <;> simp [plaqTuple, shift, shiftBy, h1, h2, Ne.symm h2, hp, hstep, hle]
  · simp only [PositivePlaqEven, CrossesEven, h2, or_true, if_true] at hp
    have hstep : (p.1 ν + 1).val ≤ m := by
      rw [val_add_one_of_lt_half hp]
      omega
    have hle : (p.1 ν).val ≤ m := le_of_lt hp
    fin_cases i <;> simp [plaqTuple, shift, shiftBy, h1, h2, Ne.symm h1, hp, hstep, hle]
  · simp only [PositivePlaqEven, CrossesEven, h1, h2, or_self, if_false] at hp
    have hle : (p.1 ν).val ≤ m := le_of_lt hp.2
    fin_cases i <;> simp [plaqTuple, shift, shiftBy, h1, h2, Ne.symm h1, Ne.symm h2, hle]

/-- Boundary contribution to the genuine Wilson action on `Edge d (2 * m)`. -/
def boundaryActionEven (m : ℕ) [NeZero m] (ν : Fin d)
    (U : ConfigSpace N (Edge d (2 * m))) : ℝ :=
  ∑ p : TorusPlaq d (2 * m), if BoundaryPlaqEven m ν p then plaqAction (plaqTuple p) U else 0

/-- Open positive-half contribution to the genuine Wilson action on `Edge d (2 * m)`. -/
def positiveActionEven (m : ℕ) [NeZero m] (ν : Fin d)
    (U : ConfigSpace N (Edge d (2 * m))) : ℝ :=
  ∑ p : TorusPlaq d (2 * m), if PositivePlaqEven m ν p then plaqAction (plaqTuple p) U else 0

theorem continuous_boundaryActionEven [NeZero m] (ν : Fin d) :
    Continuous (boundaryActionEven (N := N) m ν) := by
  unfold boundaryActionEven
  apply continuous_finsetSum
  intro p _
  by_cases h : BoundaryPlaqEven m ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using
      (continuous_const : Continuous (fun _ : ConfigSpace N (Edge d (2 * m)) => (0 : ℝ)))

theorem continuous_positiveActionEven [NeZero m] (ν : Fin d) :
    Continuous (positiveActionEven (N := N) m ν) := by
  unfold positiveActionEven
  apply continuous_finsetSum
  intro p _
  by_cases h : PositivePlaqEven m ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using
      (continuous_const : Continuous (fun _ : ConfigSpace N (Edge d (2 * m)) => (0 : ℝ)))

theorem boundaryActionEven_dependsOn [NeZero m] (ν : Fin d) :
    DependsOn (boundaryActionEven (N := N) m ν) {e | BoundaryEven m ν e} := by
  intro U V h
  apply Finset.sum_congr rfl
  intro p _
  split_ifs with hp
  · exact plaqAction_congr_tuple _ _ _ fun i => h _ (boundaryPlaqEven_support ν p hp i)
  · rfl

theorem positiveActionEven_dependsOn [NeZero m] (ν : Fin d) :
    DependsOn (positiveActionEven (N := N) m ν) (ClosedPositiveEven m ν) := by
  intro U V h
  apply Finset.sum_congr rfl
  intro p _
  split_ifs with hp
  · exact plaqAction_congr_tuple _ _ _ fun i => h _ (positivePlaqEven_support ν p hp i)
  · rfl

/-- The full Wilson action on `TorusPlaq d (2 * m)` splits into the boundary action plus
the positive-half action and its site reflection, with no plaquettes crossing between
the two open halves. -/
theorem wilsonAction_split_even [NeZero m] (ν : Fin d) (U : ConfigSpace N (Edge d (2 * m))) :
    wilsonGibbsAction (torusPlaquettes d (2 * m)) U =
      boundaryActionEven m ν U + positiveActionEven m ν U +
        positiveActionEven m ν (reflectConfig ν U) := by
  have hre : positiveActionEven m ν (reflectConfig ν U) =
      ∑ p : TorusPlaq d (2 * m),
        if PositivePlaqEven m ν (reflectPlaquette ν p) then plaqAction (plaqTuple p) U else 0 := by
    unfold positiveActionEven
    simp only [plaqAction, plaqObservable_reflectConfig]
    simpa only [reflectPlaquetteEquiv, Equiv.coe_fn_mk, reflectPlaquette_involutive] using
      (reflectPlaquetteEquiv ν).sum_comp
        (fun p => if PositivePlaqEven m ν (reflectPlaquette ν p)
          then 1 - plaqObservable (plaqTuple p) U else 0)
  rw [hre, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq d (2 * m), plaqAction (plaqTuple p) U) = _
  unfold boundaryActionEven positiveActionEven
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hb : BoundaryPlaqEven m ν p
  · have hp : ¬ PositivePlaqEven m ν p := by
      simpa only [PositivePlaqEven, if_neg hb.1] using even_boundary (p.1 ν) hb.2
    simp [hb, hp, positivePlaqEven_reflect_iff]
  · by_cases hp : PositivePlaqEven m ν p <;> simp [hb, hp, positivePlaqEven_reflect_iff]

/-! ## Section 4: Product Haar Disintegration and General Even-Torus Reflection Positivity -/

/-- Boundary configuration and two copies of open positive-half configurations
on `Edge d (2 * m)`. -/
abbrev SplitConfigEven (N d m : ℕ) (ν : Fin d) :=
  ConfigSpace N (BoundaryEdgeEven d m ν) ×
    (ConfigSpace N (PositiveEdgeEven d m ν) × ConfigSpace N (PositiveEdgeEven d m ν))

/-- Orientation convention on `SplitEdgeEven d m ν`: invert reflected normal links. -/
def orientEven (ν : Fin d) (i : SplitEdgeEven d m ν) (g : GaugeGroup N) : GaugeGroup N :=
  match i with
  | .inr (.inr e) => if e.1.2 = ν then g⁻¹ else g
  | _ => g

theorem orientEven_involutive (ν : Fin d) (i : SplitEdgeEven d m ν) (g : GaugeGroup N) :
    orientEven ν i (orientEven ν i g) = g := by
  rcases i with i | (i | i) <;> simp [orientEven]
  split_ifs <;> simp

def orientEquiv_even (ν : Fin d) (i : SplitEdgeEven d m ν) : GaugeGroup N ≃ᵐ GaugeGroup N where
  toFun := orientEven ν i
  invFun := orientEven ν i
  left_inv := orientEven_involutive ν i
  right_inv := orientEven_involutive ν i
  measurable_toFun := by
    rcases i with i | (i | i)
    · exact measurable_id
    · exact measurable_id
    · change Measurable (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using (measurable_inv : Measurable (Inv.inv : GaugeGroup N → _))
      · simp only [if_neg h]
        change Measurable (id : GaugeGroup N → _)
        exact measurable_id
  measurable_invFun := by
    rcases i with i | (i | i)
    · exact measurable_id
    · exact measurable_id
    · change Measurable (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using (measurable_inv : Measurable (Inv.inv : GaugeGroup N → _))
      · simp only [if_neg h]
        change Measurable (id : GaugeGroup N → _)
        exact measurable_id

/-- Measurable equivalence splitting `ConfigSpace N (Edge d (2 * m))` into boundary links
and two oriented copies of the open positive half. -/
def splitConfigEquiv_even [NeZero m] (ν : Fin d) :
    ConfigSpace N (Edge d (2 * m)) ≃ᵐ SplitConfigEven N d m ν :=
  (MeasurableEquiv.piCongrLeft (fun _ => GaugeGroup N) (splitEdgeEquiv_even ν)).symm |>.trans
    ((MeasurableEquiv.piCongrRight (orientEquiv_even ν)).trans
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : SplitEdgeEven d m ν => GaugeGroup N)).trans
        (MeasurableEquiv.prodCongr (MeasurableEquiv.refl _)
          (MeasurableEquiv.sumPiEquivProdPi
            (fun _ : PositiveEdgeEven d m ν ⊕ PositiveEdgeEven d m ν => GaugeGroup N)))))

theorem splitConfigEquiv_even_apply [NeZero m] (ν : Fin d) (U : ConfigSpace N (Edge d (2 * m))) :
    splitConfigEquiv_even ν U =
      (fun b : BoundaryEdgeEven d m ν => U b,
        (fun p : PositiveEdgeEven d m ν => U p,
          fun p : PositiveEdgeEven d m ν => reflectConfig ν U p)) := by
  rfl

/-- Product Haar measure on `Edge d (2 * m)` disintegrates into boundary Haar and two
independent identical positive-half Haar measures. -/
theorem measurePreserving_splitConfig_even [NeZero m] (ν : Fin d) :
    MeasurePreserving (splitConfigEquiv_even (N := N) (d := d) (m := m) ν)
      (configMeasure N (Edge d (2 * m)))
      ((configMeasure N (BoundaryEdgeEven d m ν)).prod
        ((configMeasure N (PositiveEdgeEven d m ν)).prod
          (configMeasure N (PositiveEdgeEven d m ν)))) := by
  letI := suHaar_inv_invariant N
  have hi : ∀ i : SplitEdgeEven d m ν,
      MeasurePreserving (orientEquiv_even (N := N) ν i) (suHaar N) (suHaar N) := by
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
    (fun _ : Edge d (2 * m) => suHaar N) (splitEdgeEquiv_even ν)).symm
  have h2 := measurePreserving_pi (fun _ : SplitEdgeEven d m ν => suHaar N)
    (fun _ : SplitEdgeEven d m ν => suHaar N) hi
  have h3 := measurePreserving_sumPiEquivProdPi (fun _ : SplitEdgeEven d m ν => suHaar N)
  have h4 := (MeasurePreserving.id (configMeasure N (BoundaryEdgeEven d m ν))).prod
    (measurePreserving_sumPiEquivProdPi
      (fun _ : PositiveEdgeEven d m ν ⊕ PositiveEdgeEven d m ν => suHaar N))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Reassemble a full configuration on `Edge d (2 * m)` from boundary and half data. -/
def glueEven [NeZero m] (ν : Fin d) :
    SplitConfigEven N d m ν → ConfigSpace N (Edge d (2 * m)) :=
  (splitConfigEquiv_even ν).symm

@[simp] theorem glueEven_boundary [NeZero m] (ν : Fin d) (t : SplitConfigEven N d m ν)
    (b : BoundaryEdgeEven d m ν) :
    glueEven ν t b = t.1 b := by
  exact congrArg (fun s : SplitConfigEven N d m ν => s.1 b)
    ((splitConfigEquiv_even ν).apply_symm_apply t)

@[simp] theorem glueEven_positive [NeZero m] (ν : Fin d) (t : SplitConfigEven N d m ν)
    (p : PositiveEdgeEven d m ν) :
    glueEven ν t p = t.2.1 p := by
  exact congrArg (fun s : SplitConfigEven N d m ν => s.2.1 p)
    ((splitConfigEquiv_even ν).apply_symm_apply t)

@[simp] theorem reflect_glueEven_positive [NeZero m] (ν : Fin d) (t : SplitConfigEven N d m ν)
    (p : PositiveEdgeEven d m ν) :
    reflectConfig ν (glueEven ν t) p = t.2.2 p := by
  exact congrArg (fun s : SplitConfigEven N d m ν => s.2.2 p)
    ((splitConfigEquiv_even ν).apply_symm_apply t)

@[simp] theorem reflectConfig_boundary_even [NeZero m] (ν : Fin d)
    (U : ConfigSpace N (Edge d (2 * m))) (b : BoundaryEdgeEven d m ν) :
    reflectConfig ν U b = U b := by
  have hb := reflectEdge_boundary_even (m := m) ν b.1 b.2
  simp [reflectConfig, b.2.1, hb]

theorem dependsOn_glueEven [NeZero m] {Y : Type*} (ν : Fin d)
    {F : ConfigSpace N (Edge d (2 * m)) → Y} (hF : DependsOn F (ClosedPositiveEven m ν))
    (t : SplitConfigEven N d m ν) :
    F (glueEven ν t) = F (glueEven ν (t.1, t.2.1, 1)) := by
  apply hF
  intro e he
  rcases he with hb | hp
  · exact (glueEven_boundary ν t ⟨e, hb⟩).trans
      (glueEven_boundary ν (t.1, t.2.1, 1) ⟨e, hb⟩).symm
  · exact (glueEven_positive ν t ⟨e, hp⟩).trans
      (glueEven_positive ν (t.1, t.2.1, 1) ⟨e, hp⟩).symm

theorem dependsOn_reflect_glueEven [NeZero m] {Y : Type*} (ν : Fin d)
    {F : ConfigSpace N (Edge d (2 * m)) → Y} (hF : DependsOn F (ClosedPositiveEven m ν))
    (t : SplitConfigEven N d m ν) :
    F (reflectConfig ν (glueEven ν t)) = F (glueEven ν (t.1, t.2.2, 1)) := by
  apply hF
  intro e he
  rcases he with hb | hp
  · change reflectConfig ν (glueEven ν t) (⟨e, hb⟩ : BoundaryEdgeEven d m ν) = _
    rw [reflectConfig_boundary_even, glueEven_boundary]
    exact (glueEven_boundary ν (t.1, t.2.2, 1) ⟨e, hb⟩).symm
  · exact (reflect_glueEven_positive ν t ⟨e, hp⟩).trans
      (glueEven_positive ν (t.1, t.2.2, 1) ⟨e, hp⟩).symm

theorem boundaryActionEven_glue [NeZero m] (ν : Fin d) (t : SplitConfigEven N d m ν) :
    boundaryActionEven m ν (glueEven ν t) =
      boundaryActionEven m ν (glueEven ν (t.1, 1, 1)) := by
  apply boundaryActionEven_dependsOn ν
  intro e he
  exact (glueEven_boundary ν t ⟨e, he⟩).trans
    (glueEven_boundary ν (t.1, 1, 1) ⟨e, he⟩).symm

set_option maxRecDepth 10000 in
/-- **General Even-Torus Scalar Reflection Positivity:**
For any gauge rank `N`, spacetime dimension `d`, positive half-period `m` (`[NeZero m]`),
reflection direction `ν : Fin d`, real coupling `β : ℝ`, and bounded measurable observable
`F : ConfigSpace N (Edge d (2 * m)) → ℝ` depending only on `ClosedPositiveEven m ν`,
the Wilson Gibbs expectation of `F U * F (reflectConfig ν U)` is nonnegative. -/
theorem scalar_reflection_positive_even [NeZero m] (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) (hFl : DependsOn F (ClosedPositiveEven m ν)) :
    0 ≤ ∫ U, F U * F (reflectConfig ν U) ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  let B := ConfigSpace N (BoundaryEdgeEven d m ν)
  let H := ConfigSpace N (PositiveEdgeEven d m ν)
  let μ := configMeasure N (BoundaryEdgeEven d m ν)
  let η := configMeasure N (PositiveEdgeEven d m ν)
  let c : B → ℝ := fun z => Real.exp (-β * boundaryActionEven m ν (glueEven ν (z, 1, 1)))
  let f : B → H → ℝ := fun z x =>
    Real.exp (-β * positiveActionEven m ν (glueEven ν (z, x, 1))) * F (glueEven ν (z, x, 1))
  have hgm : Measurable (glueEven (N := N) (d := d) (m := m) ν) :=
    (splitConfigEquiv_even ν).symm.measurable
  have hzm : Measurable (fun z : B => glueEven ν (z, (1 : H), (1 : H))) :=
    hgm.comp (measurable_id.prodMk (measurable_const.prodMk measurable_const))
  have hxm : Measurable (fun p : B × H => glueEven ν (p.1, p.2, (1 : H))) :=
    hgm.comp (measurable_fst.prodMk (measurable_snd.prodMk measurable_const))
  have hba : Measurable (boundaryActionEven (N := N) m ν) :=
    (continuous_boundaryActionEven ν).measurable
  have hpa : Measurable (positiveActionEven (N := N) m ν) :=
    (continuous_positiveActionEven ν).measurable
  have hcm : Measurable c := by
    change Measurable (fun z : B => Real.exp (-β * boundaryActionEven m ν (glueEven ν (z, 1, 1))))
    exact ((hba.comp hzm).const_mul (-β)).exp
  have hfm : Measurable (Function.uncurry f) := by
    change Measurable (fun p : B × H =>
      Real.exp (-β * positiveActionEven m ν (glueEven ν (p.1, p.2, 1))) *
        F (glueEven ν (p.1, p.2, 1)))
    exact (((hpa.comp hxm).const_mul (-β)).exp).mul (hF.comp hxm)
  obtain ⟨A, _, hA⟩ := exists_abs_le (boundaryActionEven (N := N) m ν)
    (continuous_boundaryActionEven (N := N) ν)
  obtain ⟨D, _, hD⟩ := exists_abs_le (positiveActionEven (N := N) m ν)
    (continuous_positiveActionEven (N := N) ν)
  obtain ⟨M, hM⟩ := hFb
  have hexp {a C : ℝ} (ha : |a| ≤ C) : |Real.exp (-β * a)| ≤ Real.exp (|β| * C) := by
    rw [abs_of_pos (Real.exp_pos _)]
    apply Real.exp_le_exp.mpr
    calc
      -β * a ≤ |-β * a| := le_abs_self _
      _ = |β| * |a| := by rw [abs_mul, abs_neg]
      _ ≤ |β| * C := mul_le_mul_of_nonneg_left ha (abs_nonneg _)
  have hc : ∀ z, |c z| ≤ Real.exp (|β| * A) := fun z => hexp (hA _)
  have hf : ∀ z x, |f z x| ≤ Real.exp (|β| * D) * |M| := by
    intro z x
    dsimp [f]
    rw [abs_mul]
    exact mul_le_mul (hexp (hD _)) ((hM _).trans (le_abs_self M))
      (abs_nonneg _) (le_of_lt (Real.exp_pos _))
  have hpos := WilsonReflectionKernel.bounded_self_pairing_nonneg μ η hcm hfm
    (fun z => le_of_lt (Real.exp_pos _)) hc hf
  have hid (t : SplitConfigEven N d m ν) :
      Real.exp (-β * wilsonGibbsAction (torusPlaquettes d (2 * m)) (glueEven ν t)) *
        (F (glueEven ν t) * F (reflectConfig ν (glueEven ν t))) =
      c t.1 * (f t.1 t.2.1 * f t.1 t.2.2) := by
    rw [wilsonAction_split_even, boundaryActionEven_glue,
      dependsOn_glueEven ν (positiveActionEven_dependsOn ν),
      dependsOn_reflect_glueEven ν (positiveActionEven_dependsOn ν),
      dependsOn_glueEven ν hFl, dependsOn_reflect_glueEven ν hFl]
    dsimp only [c, f]
    rw [mul_add, mul_add, Real.exp_add, Real.exp_add]
    ring
  rw [integral_wilsonGibbs]
  apply mul_nonneg (inv_nonneg.mpr (le_of_lt (wilsonPartitionZ_pos _ _)))
  have hmp := (measurePreserving_splitConfig_even (N := N) (d := d) (m := m) ν).symm
  have htransport := hmp.integral_comp
    (splitConfigEquiv_even ν).symm.measurableEmbedding
    (fun U => Real.exp (-β * wilsonGibbsAction (torusPlaquettes d (2 * m)) U) *
      (F U * F (reflectConfig ν U)))
  rw [← htransport]
  simpa only [← hid, glueEven, μ, η] using hpos

/-- Integrability of the reflected pairing on `Edge d (2 * m)` under the Wilson Gibbs law. -/
theorem integrable_reflected_pairing_even [NeZero m] (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d (2 * m)) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) :
    Integrable (fun U => F U * F (reflectConfig ν U))
      (wilsonGibbs (torusPlaquettes d (2 * m)) β) := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d (2 * m)) β
  obtain ⟨M, hM⟩ := hFb
  apply Integrable.mono' (integrable_const (|M| * |M|))
    (hF.mul (hF.comp (measurable_reflectConfig ν))).aestronglyMeasurable
  exact Filter.Eventually.of_forall fun U => by
    simp only [Pi.mul_apply, Function.comp_apply, Real.norm_eq_abs, abs_mul]
    exact mul_le_mul ((hM _).trans (le_abs_self M)) ((hM _).trans (le_abs_self M))
      (abs_nonneg _) (abs_nonneg _)

/-! ## Section 5: Nonconstant Closed-Half Control on Any Even Torus (`L = 2 * m`) -/

/-- Normalized trace of the origin normal link `((0 : Site d (2 * m)), ν)` in $SU(2)$. -/
def linkTraceEven (ν : Fin d) (U : ConfigSpace 2 (Edge d (2 * m))) : ℝ :=
  WilsonTorusSymmetry.normalizedTrace (U ((0 : Site d (2 * m)), ν))

theorem continuous_linkTraceEven (ν : Fin d) :
    Continuous (linkTraceEven (d := d) (m := m) ν) := by
  unfold linkTraceEven WilsonTorusSymmetry.normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_apply ((0 : Site d (2 * m)), ν))).matrix_trace))

theorem linkTraceEven_dependsOn [NeZero m] (ν : Fin d) :
    DependsOn (linkTraceEven (d := d) (m := m) ν) (ClosedPositiveEven m ν) := by
  intro U V h
  unfold linkTraceEven
  have hpos : PositiveEven m ν ((0 : Site d (2 * m)), ν) := by
    have hm : 0 < m := Nat.pos_of_ne_zero (NeZero.ne m)
    simp [PositiveEven, hm]
  rw [h ((0 : Site d (2 * m)), ν) (Or.inr hpos)]

theorem linkTraceEven_one (ν : Fin d) :
    linkTraceEven (d := d) (m := m) ν 1 = 1 := by
  norm_num [linkTraceEven, WilsonTorusSymmetry.normalizedTrace, Matrix.trace, Fin.sum_univ_two]

theorem linkTraceEven_centerFlip (ν : Fin d) :
    linkTraceEven (d := d) (m := m) ν (centerFlip ((0 : Site d (2 * m)), ν)) = -1 := by
  norm_num [linkTraceEven, WilsonTorusSymmetry.normalizedTrace, centerFlip, coe_negOneSU2,
    Matrix.trace, Fin.sum_univ_two]

/-- Reflection positivity for `linkTraceEven` on any even torus `Edge d (2 * m)` (`[NeZero m]`). -/
theorem linkTraceEven_reflected_nonneg [NeZero m] (ν : Fin d) (β : ℝ) :
    0 ≤ ∫ U, linkTraceEven ν U * linkTraceEven ν (reflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes d (2 * m)) β := by
  obtain ⟨M, _, hM⟩ := exists_abs_le (linkTraceEven (d := d) (m := m) ν)
    (continuous_linkTraceEven ν)
  exact scalar_reflection_positive_even ν β _ (continuous_linkTraceEven ν).measurable
    ⟨M, hM⟩ (linkTraceEven_dependsOn ν)

/-! ## Section 6: Link-Predicate Compatibility with `L = 4` (`d = 4, m = 2`) -/

/-- At `d = 4, m = 2` (`2 * 2 = 4`), `BoundaryEven 2` coincides with `Boundary`. -/
theorem boundaryEven_two_iff (ν : Fin 4) (e : Edge 4 4) :
    BoundaryEven 2 ν e ↔ Boundary ν e := by
  unfold BoundaryEven Boundary
  apply and_congr_right'
  generalize e.1 ν = z
  revert z
  decide

/-- At `d = 4, m = 2` (`2 * 2 = 4`), `PositiveEven 2` coincides with `Positive`. -/
theorem positiveEven_two_iff (ν : Fin 4) (e : Edge 4 4) :
    PositiveEven 2 ν e ↔ Positive ν e := by
  unfold PositiveEven Positive
  by_cases h : e.2 = ν <;> simp only [h, ↓reduceIte]
  · generalize e.1 ν = z; revert z; decide
  · generalize e.1 ν = z; revert z; decide

/-- At `d = 4, m = 2` (`2 * 2 = 4`), `ClosedPositiveEven 2` coincides with `ClosedPositive`. -/
theorem closedPositiveEven_two_eq (ν : Fin 4) :
    ClosedPositiveEven 2 ν = ClosedPositive ν := by
  ext e
  simp only [ClosedPositiveEven, ClosedPositive, Set.mem_setOf_eq,
    boundaryEven_two_iff, positiveEven_two_iff]

/-! ## Section 7: Odd-Torus (`L = 2 * m + 1`) Antipodal Normal-Link Obstruction -/

/-- The antipodal site `(m, m, ..., m)` on the odd torus `Site d (2 * m + 1)`. -/
def antipodalSiteOdd (d m : ℕ) : Site d (2 * m + 1) :=
  fun _ => (m : ZMod (2 * m + 1))

/-- The normal link at the antipodal site in direction `ν` on the odd torus `Edge d (2 * m + 1)`. -/
def antipodalNormalEdgeOdd (d m : ℕ) (ν : Fin d) : Edge d (2 * m + 1) :=
  (antipodalSiteOdd d m, ν)

/-- In `ZMod (2 * m + 1)`, the half-integer reflection shift fixes `m`:
`- (m : ZMod (2 * m + 1)) - 1 = (m : ZMod (2 * m + 1))`. -/
theorem neg_sub_one_half_odd (m : ℕ) :
    -(m : ZMod (2 * m + 1)) - 1 = (m : ZMod (2 * m + 1)) := by
  have hzero : ((2 * m + 1 : ℕ) : ZMod (2 * m + 1)) = 0 := ZMod.natCast_self (2 * m + 1)
  have hsum : (m : ZMod (2 * m + 1)) + (m : ZMod (2 * m + 1)) + 1 = 0 := by
    calc
      (m : ZMod (2 * m + 1)) + (m : ZMod (2 * m + 1)) + 1
          = ((2 * m + 1 : ℕ) : ZMod (2 * m + 1)) := by push_cast; ring
      _ = 0 := hzero
  linear_combination -hsum

/-- On any odd torus `Edge d (2 * m + 1)`, site reflection `reflectEdge ν` fixes the
antipodal normal link `(antipodalSiteOdd d m, ν)` as a stored link label. -/
theorem reflectEdge_antipodalNormalEdgeOdd (d m : ℕ) (ν : Fin d) :
    reflectEdge ν (antipodalNormalEdgeOdd d m ν) = antipodalNormalEdgeOdd d m ν := by
  ext μ
  · by_cases hμ : μ = ν
    · subst hμ
      simp [reflectEdge, antipodalNormalEdgeOdd, antipodalSiteOdd, back, reflectSite,
        neg_sub_one_half_odd]
    · simp [reflectEdge, antipodalNormalEdgeOdd, antipodalSiteOdd, back, reflectSite, hμ]
  · rfl

/-- On any odd torus `Edge d (2 * m + 1)`, `reflectConfig ν` inverts the group variable on
the antipodal normal link while keeping its stored link label fixed. -/
theorem reflectConfig_antipodalNormalEdgeOdd (d m : ℕ) (ν : Fin d)
    (U : ConfigSpace N (Edge d (2 * m + 1))) :
    reflectConfig ν U (antipodalNormalEdgeOdd d m ν) =
      (U (antipodalNormalEdgeOdd d m ν))⁻¹ := by
  unfold reflectConfig
  have hd : (antipodalNormalEdgeOdd d m ν).2 = ν := rfl
  rw [if_pos hd, reflectEdge_antipodalNormalEdgeOdd]

/-- **Odd-Torus Normal-Link Partition Obstruction:**
On `Edge d (2 * m + 1)`, no tangential boundary predicate `Bdry` (`∀ e, Bdry e → e.2 ≠ ν`)
and positive-half predicate `Pos` can satisfy the disjoint reflection partition
`∀ e, Pos (reflectEdge ν e) ↔ ¬ Bdry e ∧ ¬ Pos e`, because the antipodal normal link
is fixed by `reflectEdge ν` and is not tangential. -/
theorem no_disjoint_normal_link_partition_odd (d m : ℕ) (ν : Fin d)
    (Bdry Pos : Edge d (2 * m + 1) → Prop)
    (hBdry_tangential : ∀ e, Bdry e → e.2 ≠ ν)
    (hPart : ∀ e, Pos (reflectEdge ν e) ↔ ¬ Bdry e ∧ ¬ Pos e) :
    False := by
  have he := hPart (antipodalNormalEdgeOdd d m ν)
  rw [reflectEdge_antipodalNormalEdgeOdd] at he
  have hnb : ¬ Bdry (antipodalNormalEdgeOdd d m ν) := fun hb =>
    hBdry_tangential _ hb rfl
  tauto

/-! ## Section 8: Concrete Instantiations (`L = 6` Torus) and Verification -/

/-- Nonconstant control on the 4D `L = 6` (`m = 3`) torus. -/
example : linkTraceEven (d := 4) (m := 3) (0 : Fin 4) 1 ≠
    linkTraceEven (d := 4) (m := 3) 0 (centerFlip ((0 : Site 4 6), 0)) := by
  rw [linkTraceEven_one, linkTraceEven_centerFlip]
  norm_num

/-- Scalar reflection positivity on the 4D `L = 6` (`m = 3`) torus at coupling `β = 2`. -/
example : 0 ≤ ∫ U, linkTraceEven (d := 4) (m := 3) 0 U *
      linkTraceEven (d := 4) (m := 3) 0 (reflectConfig 0 U)
    ∂wilsonGibbs (torusPlaquettes 4 6) 2 :=
  linkTraceEven_reflected_nonneg (d := 4) (m := 3) 0 2

#check @reflectSite_fixed_even_iff
#check @splitEdgeEquiv_even
#check @wilsonAction_split_even
#check @measurePreserving_splitConfig_even
#check @scalar_reflection_positive_even
#check @linkTraceEven_reflected_nonneg
#check @reflectEdge_antipodalNormalEdgeOdd
#check @no_disjoint_normal_link_partition_odd

assert_no_sorry reflectSite_fixed_even_iff
assert_no_sorry splitEdgeEquiv_even
assert_no_sorry wilsonAction_split_even
assert_no_sorry measurePreserving_splitConfig_even
assert_no_sorry scalar_reflection_positive_even
assert_no_sorry linkTraceEven_reflected_nonneg
assert_no_sorry reflectEdge_antipodalNormalEdgeOdd
assert_no_sorry no_disjoint_normal_link_partition_odd

assert_pure_kernel val_neg_even
assert_pure_kernel val_neg_sub_one_even
assert_pure_kernel val_add_one_of_lt_half
assert_pure_kernel reflectSite_fixed_even_iff
assert_pure_kernel positiveEven_reflect_iff
assert_pure_kernel link_partition_even
assert_pure_kernel splitEdgeEquiv_even
assert_pure_kernel positivePlaqEven_reflect_iff
assert_pure_kernel boundaryPlaqEven_support
assert_pure_kernel positivePlaqEven_support
assert_pure_kernel wilsonAction_split_even
assert_pure_kernel splitConfigEquiv_even
assert_pure_kernel measurePreserving_splitConfig_even
assert_pure_kernel scalar_reflection_positive_even
assert_pure_kernel linkTraceEven_reflected_nonneg
assert_pure_kernel closedPositiveEven_two_eq
assert_pure_kernel reflectEdge_antipodalNormalEdgeOdd
assert_pure_kernel reflectConfig_antipodalNormalEdgeOdd
assert_pure_kernel no_disjoint_normal_link_partition_odd

end PhysProof.WilsonEvenTorusReflection
