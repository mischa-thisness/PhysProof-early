import PhysProof.Algebra.LieGroup.E8SimpleRootGeometry

/-!
# The explicit finite E8 root configuration

Integer coordinates below are twice the real coordinates. This makes every
finite computation exact. The two families are the112 roots with two signed
unit coordinates and the128 half-coordinate roots with even sign parity.
No Lie algebra dimension or compact group identification is assumed.
-/

namespace PhysProof.E8FiniteRoots
open Matrix

def sign (b : Bool) : ℤ := if b then -1 else 1

/-- Ordered coordinate pair, with independent signs. -/
abbrev PairCode := {p : Fin 8 × Fin 8 // p.1 < p.2} × (Bool × Bool)

def pairVector (p : PairCode) (i : Fin 8) : ℤ :=
  (if i = p.1.val.1 then 2 * sign p.2.1 else 0) +
    (if i = p.1.val.2 then 2 * sign p.2.2 else 0)

/-- The final sign is chosen so the product of all eight signs is positive. -/
def halfVector (b : Fin 7 → Bool) : Fin 8 → ℤ :=
  Fin.snoc (fun i => sign (b i)) (∏ i, sign (b i))

def pairRoots : Finset (Fin 8 → ℤ) := Finset.univ.image pairVector
def halfRoots : Finset (Fin 8 → ℤ) := Finset.univ.image halfVector
def doubledRoots : Finset (Fin 8 → ℤ) := pairRoots ∪ halfRoots

#check doubledRoots

theorem pair_count : pairRoots.card = 112 := by decide +kernel
theorem half_count : halfRoots.card = 128 := by decide +kernel
theorem families_disjoint : Disjoint pairRoots halfRoots := by decide +kernel

theorem root_count : doubledRoots.card = 240 := by
  rw [doubledRoots, Finset.card_union_of_disjoint families_disjoint, pair_count, half_count]

theorem doubled_square : ∀ x ∈ doubledRoots, x ⬝ᵥ x = 8 := by decide +kernel

/-- Twice the same simple-root coordinates as the previously earned geometry. -/
def simple : Matrix (Fin 8) (Fin 8) ℤ :=
  !![1, -1, -1, -1, -1, -1, -1, 1;
     2, 2, 0, 0, 0, 0, 0, 0;
     -2, 2, 0, 0, 0, 0, 0, 0;
     0, -2, 2, 0, 0, 0, 0, 0;
     0, 0, -2, 2, 0, 0, 0, 0;
     0, 0, 0, -2, 2, 0, 0, 0;
     0, 0, 0, 0, -2, 2, 0, 0;
     0, 0, 0, 0, 0, -2, 2, 0]

theorem simple_mem : ∀ i, simple i ∈ doubledRoots := by decide +kernel

/-- Integral form of reflection on doubled root coordinates. -/
def reflect (i : Fin 8) (x : Fin 8 → ℤ) : Fin 8 → ℤ :=
  x - ((simple i ⬝ᵥ x) / 4) • simple i

theorem reflection_integral : ∀ i, ∀ x ∈ doubledRoots, 4 ∣ simple i ⬝ᵥ x := by decide +kernel

theorem reflection_closed : ∀ i, ∀ x ∈ doubledRoots, reflect i x ∈ doubledRoots := by decide +kernel

assert_pure_kernel pair_count
assert_pure_kernel half_count
assert_pure_kernel families_disjoint
assert_pure_kernel root_count
assert_pure_kernel doubled_square
assert_pure_kernel simple_mem
assert_pure_kernel reflection_integral
assert_pure_kernel reflection_closed

end PhysProof.E8FiniteRoots
