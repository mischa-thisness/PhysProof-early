import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Fin
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# The arithmetic profile inequality for finite square grids

For `L` row counts in `{0, …, L}`, the smaller of the total count and its
complement is at most `⌊L/2⌋` times (the number of mixed rows plus the range of
row counts). Both the coefficient and the subtraction in this statement are
natural-number operations. In particular, the coefficient retains odd-size
parity information.

This leaf is arithmetic only. The conversion from row profiles to the actual
edge boundary of a grid is a separate geometric theorem. There is no
size-independent area bound, Hamiltonian, or ground-state assumption here.
-/

set_option autoImplicit false

open scoped BigOperators
open Finset

namespace PhysProof.GridAreaLaw

/-- Number of rows whose count is strictly between empty and full. -/
def profileMixedCount (L : ℕ) (a : Fin L → ℕ) : ℕ :=
  (univ.filter (fun i => 0 < a i ∧ a i < L)).card

#check profileMixedCount

private theorem product_le_half_sum (c x y : ℕ) (hx : x ≤ 2 * c)
    (hy : y ≤ 2 * c) : x * y ≤ c * (x + y) := by
  nlinarith [Nat.mul_le_mul_left y hx, Nat.mul_le_mul_left x hy]

private theorem half_square_cap (L S : ℕ) :
    min S (L ^ 2 - S) ≤ (L / 2) * (L + 1) := by
  have hmin : 2 * min S (L ^ 2 - S) ≤ L ^ 2 := by
    have := min_le_left S (L ^ 2 - S)
    have := min_le_right S (L ^ 2 - S)
    omega
  have hp : L = 2 * (L / 2) ∨ L = 2 * (L / 2) + 1 := by omega
  rcases hp with hp | hp <;> nlinarith

private theorem multiple_square_cap (L k : ℕ) (hk : k ≤ L) :
    min (k * L) (L ^ 2 - k * L) ≤ (L / 2) * L := by
  by_cases h : k ≤ L / 2
  · exact (min_le_left _ _).trans (Nat.mul_le_mul_right L h)
  · have h' : L - k ≤ L / 2 := by omega
    have heq : L ^ 2 - k * L = (L - k) * L := by
      rw [Nat.sub_mul, pow_two]
    rw [heq]
    exact (min_le_right _ _).trans (Nat.mul_le_mul_right L h')

private theorem profile_sum_le (L : ℕ) (a : Fin L → ℕ) (ha : ∀ i, a i ≤ L) :
    (∑ i, a i) ≤ L ^ 2 := by
  calc
    (∑ i, a i) ≤ ∑ _i : Fin L, L := sum_le_sum (fun i _ => ha i)
    _ = L ^ 2 := by simp [pow_two]

private theorem profile_complement_sum (L : ℕ) (a : Fin L → ℕ)
    (ha : ∀ i, a i ≤ L) : (∑ i, (L - a i)) = L ^ 2 - ∑ i, a i := by
  rw [sum_tsub_distrib univ (fun i _ => ha i)]
  simp [pow_two]

private theorem profile_complement_mixed (L : ℕ) (a : Fin L → ℕ)
    (ha : ∀ i, a i ≤ L) :
    profileMixedCount L (fun i => L - a i) = profileMixedCount L a := by
  unfold profileMixedCount
  congr 1
  apply filter_congr
  intro i _
  dsimp only
  have := ha i
  omega

/-- If the profile has an empty row and no full rows, its own volume suffices. -/
private theorem profile_no_full (L M : ℕ) (a : Fin L → ℕ)
    (hM : M < L) (ha : ∀ i, a i ≤ M) (hz : ∃ i, a i = 0) :
    (∑ i, a i) ≤ (L / 2) * (profileMixedCount L a + M) := by
  let R := univ.filter (fun i => 0 < a i ∧ a i < L)
  have hs : (∑ i, a i) = ∑ i ∈ R, a i := by
    symm
    apply sum_subset (filter_subset _ _)
    intro i _ hi
    have hb := ha i
    have hn : ¬(0 < a i ∧ a i < L) := by simpa [R] using hi
    omega
  have hr : R.card < L := by
    obtain ⟨i, hi⟩ := hz
    have ht : R ⊂ univ := filter_ssubset.mpr ⟨i, mem_univ i, by simp [hi]⟩
    simpa using card_lt_card ht
  have hp : (∑ i, a i) ≤ R.card * M := calc
    _ = ∑ i ∈ R, a i := hs
    _ ≤ ∑ _i ∈ R, M := sum_le_sum (fun i _ => ha i)
    _ = R.card * M := by simp
  exact hp.trans (product_le_half_sum (L / 2) R.card M (by omega) (by omega))

private theorem profile_zero_or_full (L : ℕ) (a : Fin L → ℕ)
    (ha : ∀ i, a i ≤ L) (hr : profileMixedCount L a = 0) :
    ∃ k ≤ L, (∑ i, a i) = k * L := by
  have hv : ∀ i, a i = 0 ∨ a i = L := by
    intro i
    have hn : ¬(0 < a i ∧ a i < L) := by
      intro hi
      have hp : 0 < profileMixedCount L a :=
        card_pos.mpr ⟨i, by simpa [profileMixedCount] using hi⟩
      omega
    have := ha i
    omega
  refine ⟨(univ.filter (fun i => a i = L)).card, ?_, ?_⟩
  · simpa using card_le_card (filter_subset (fun i => a i = L) univ)
  · calc
      (∑ i, a i) = ∑ i : Fin L, if a i = L then L else 0 := by
        apply sum_congr rfl
        intro i _
        rcases hv i with h | h <;> simp [h]
      _ = _ := by simp [sum_ite]

/-- Exact finite-profile Cheeger bound, with attained minimum and maximum.
The division `L / 2` is natural-number division. -/
theorem profile_cheeger (L : ℕ) (hL : 0 < L) (a : Fin L → ℕ) (m M : ℕ)
    (hlo : ∀ i, m ≤ a i) (hhi : ∀ i, a i ≤ M) (hML : M ≤ L)
    (hmin : ∃ i, a i = m) (hmax : ∃ i, a i = M) :
    min (∑ i, a i) (L ^ 2 - ∑ i, a i) ≤
      (L / 2) * (profileMixedCount L a + (M - m)) := by
  have ha : ∀ i, a i ≤ L := fun i => (hhi i).trans hML
  have hmM : m ≤ M := (hlo ⟨0, hL⟩).trans (hhi ⟨0, hL⟩)
  by_cases hm : m = 0
  · subst m
    by_cases hM : M < L
    · simpa only [Nat.sub_zero] using
        (min_le_left (∑ i, a i) (L ^ 2 - ∑ i, a i)).trans
          (profile_no_full L M a hM hhi hmin)
    · have hM : M = L := by omega
      subst M
      by_cases hr : profileMixedCount L a = 0
      · obtain ⟨k, hk, hs⟩ := profile_zero_or_full L a ha hr
        simpa [hr, hs] using multiple_square_cap L k hk
      · exact (half_square_cap L (∑ i, a i)).trans
          (Nat.mul_le_mul_left (L / 2) (by omega))
  · by_cases hM : M = L
    · subst M
      have hb : ∀ i, L - a i ≤ L - m := fun i => Nat.sub_le_sub_left (hlo i) L
      have hz : ∃ i, L - a i = 0 := by
        obtain ⟨i, hi⟩ := hmax
        exact ⟨i, by simp [hi]⟩
      have hc := profile_no_full L (L - m) (fun i => L - a i) (by omega) hb hz
      rw [profile_complement_sum L a ha, profile_complement_mixed L a ha] at hc
      exact (min_le_right _ _).trans hc
    · have hr : profileMixedCount L a = L := by
        unfold profileMixedCount
        have hf : univ.filter (fun i => 0 < a i ∧ a i < L) = univ := by
          apply filter_eq_self.mpr
          intro i _
          have := hlo i
          have := hhi i
          constructor <;> omega
        rw [hf]
        simp
      by_cases heq : M = m
      · have hs : (∑ i, a i) = m * L := by
          have hv : ∀ i, a i = m := by intro i; have := hlo i; have := hhi i; omega
          simp [hv, Nat.mul_comm]
        simpa [hs, hr, heq] using multiple_square_cap L m (by omega)
      · exact (half_square_cap L (∑ i, a i)).trans
          (Nat.mul_le_mul_left (L / 2) (by omega))

#check profile_cheeger

-- Empty and full profiles, including odd grid side.
example : profileMixedCount 5 (fun _ => 0) = 0 := by decide
example : profileMixedCount 5 (fun _ => 5) = 0 := by decide
example : min (∑ _i : Fin 5, 0) (5 ^ 2 - ∑ _i : Fin 5, 0) ≤
    (5 / 2) * (profileMixedCount 5 (fun _ => 0) + (0 - 0)) :=
  profile_cheeger 5 (by decide) (fun _ => 0) 0 0 (by simp) (by simp)
    (by decide) ⟨0, rfl⟩ ⟨0, rfl⟩

-- Odd constant mixed profile is sharp: volume 10, coefficient 2, five mixed rows.
example : min (∑ _i : Fin 5, 2) (5 ^ 2 - ∑ _i : Fin 5, 2) =
    (5 / 2) * (profileMixedCount 5 (fun _ => 2) + (2 - 2)) := by decide

example : min (∑ _i : Fin 5, 2) (5 ^ 2 - ∑ _i : Fin 5, 2) ≤
    (5 / 2) * (profileMixedCount 5 (fun _ => 2) + (2 - 2)) :=
  profile_cheeger 5 (by decide) (fun _ => 2) 2 2 (by simp) (by simp)
    (by decide) ⟨0, rfl⟩ ⟨0, rfl⟩

-- Entirely full/empty rows give the separate integer-multiple case.
example : min (∑ i : Fin 3, ![0, 0, 3] i) (3 ^ 2 - ∑ i : Fin 3, ![0, 0, 3] i) =
    (3 / 2) * (profileMixedCount 3 ![0, 0, 3] + (3 - 0)) := by decide

-- No full rows and its complementary profile; both saturate at odd side 3.
example : min (∑ i : Fin 3, ![0, 2, 2] i) (3 ^ 2 - ∑ i : Fin 3, ![0, 2, 2] i) =
    (3 / 2) * (profileMixedCount 3 ![0, 2, 2] + (2 - 0)) := by decide
example : min (∑ i : Fin 3, ![3, 1, 1] i) (3 ^ 2 - ∑ i : Fin 3, ![3, 1, 1] i) =
    (3 / 2) * (profileMixedCount 3 ![3, 1, 1] + (3 - 1)) := by decide

-- Full/empty with a mixed row, and an all-mixed nonconstant profile.
example : min (∑ i : Fin 5, ![0, 0, 2, 5, 5] i)
    (5 ^ 2 - ∑ i : Fin 5, ![0, 0, 2, 5, 5] i) =
    (5 / 2) * (profileMixedCount 5 ![0, 0, 2, 5, 5] + (5 - 0)) := by decide
example : min (∑ i : Fin 3, ![1, 1, 2] i) (3 ^ 2 - ∑ i : Fin 3, ![1, 1, 2] i) ≤
    (3 / 2) * (profileMixedCount 3 ![1, 1, 2] + (2 - 1)) := by decide

assert_pure_kernel profileMixedCount
assert_pure_kernel profile_cheeger
#print axioms profile_cheeger

end PhysProof.GridAreaLaw
