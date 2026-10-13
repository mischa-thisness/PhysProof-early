import PhysProof.Physics.QFT.Constructive.WilsonReflectionBounds
import PhysProof.Physics.QFT.Constructive.WilsonLinkReflectionPositivity
import PhysProof.Physics.QFT.Constructive.WilsonLinkRectangle

/-!
# Odd rectangle bounds from link reflection

The arithmetic step combines the even doubling bound with the link-reflection
Cauchy–Schwarz inequality. The Wilson statements concern the finite
side-four torus and extents at most four.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkReflectionBounds

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonReflectionBounds WilsonRectangleAudit WilsonReflectedRectangle
open WilsonLinkHaar WilsonLinkRectangle

variable {N : ℕ}

/-- Arithmetic step for an odd strip. The hypotheses here are numerical
inequalities; their realization by the Wilson law is proved separately. -/
theorem cubic_lower_of_reflection {w₁ w₂ w₃ : ℝ}
    (h₁ : 0 ≤ w₁) (h₃ : 0 ≤ w₃)
    (heven : w₁ ^ 2 ≤ w₂) (hlink : w₂ ^ 2 ≤ w₁ * w₃) :
    w₁ ^ 3 ≤ w₃ := by
  rcases eq_or_lt_of_le h₁ with hzero | hpos
  · simp [← hzero, h₃]
  · apply (mul_le_mul_iff_right₀ hpos).mp
    calc
      w₁ * w₁ ^ 3 = (w₁ ^ 2) ^ 2 := by ring
      _ ≤ w₂ ^ 2 := pow_le_pow_left₀ (sq_nonneg w₁) heven 2
      _ ≤ w₁ * w₃ := hlink

/-- The two doubling bounds and the odd-strip bound cover every extent at
most four. This helper makes no claim about an unproved model inequality. -/
theorem four_extent_pow_lower (w : ℕ → ℝ) (h0 : w 0 = 1)
    (h2 : w 1 ^ 2 ≤ w 2) (h3 : w 1 ^ 3 ≤ w 3) (h4 : w 2 ^ 2 ≤ w 4)
    {n : ℕ} (hn : n ≤ 4) : w 1 ^ n ≤ w n := by
  interval_cases n
  · simp [h0]
  · simp
  · exact h2
  · exact h3
  · calc
      w 1 ^ 4 = (w 1 ^ 2) ^ 2 := by ring
      _ ≤ w 2 ^ 2 := pow_le_pow_left₀ (sq_nonneg _) h2 2
      _ ≤ w 4 := h4

/-- The doubled matrix pairing is exactly the existing Wilson rectangle
expectation, with the original normalized measure and original loop. -/
theorem matrixPairing_extendedStaples (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    WilsonLinkReflectionPositivity.matrixPairing ν β
      (extendedStaple (N := N) x μ ν hμ hx I a)
      (extendedStaple x μ ν hμ hx I b) =
        wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + b + 1) := by
  unfold WilsonLinkReflectionPositivity.matrixPairing WilsonPositivePairing.matrixPairing
  simp_rw [extendedStaple_pair_observable x μ ν hμ hx I a b ha hb]
  rw [WilsonLinkReflectionPositivity.integral_doubledWeight ν β _
    (continuous_loopObservable _).measurable]
  exact wilsonW_base_eq β (backBy x ν (b + 1)) x μ ν I (a + b + 1)

/-- Link reflection gives the odd-height Cauchy–Schwarz inequality for the
actual Wilson law. The tangential width may wind arbitrarily. -/
theorem wilsonW_link_reflection_sq_le {β : ℝ} (hβ : 0 ≤ β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + b + 1) ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + a + 1) *
        wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (b + b + 1) := by
  let z : Site 4 4 := shift 0 ν
  have hz : z ν = 1 := by simp [z, shiftBy]
  have h := WilsonLinkReflectionPositivity.actual_matrix_sq_le ν hβ
    (extendedStaple (N := N) z μ ν hμν hz I a)
    (extendedStaple z μ ν hμν hz I b)
    (measurable_extendedStaple _ _ _ _ _ _ _)
    (measurable_extendedStaple _ _ _ _ _ _ _)
  simp only [matrixPairing_extendedStaples β z μ ν hμν hz I a b ha hb,
    matrixPairing_extendedStaples β z μ ν hμν hz I a a ha ha,
    matrixPairing_extendedStaples β z μ ν hμν hz I b b hb hb] at h
  simpa only [wilsonW_base_eq β z x] using h

/-- Heights one and three have nonnegative expectation for nonnegative beta. -/
theorem wilsonW_odd_strip_nonneg {β : ℝ} (hβ : 0 ≤ β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν) (I a : ℕ) (ha : a ≤ 1) :
    0 ≤ wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + a + 1) := by
  let z : Site 4 4 := shift 0 ν
  have hz : z ν = 1 := by simp [z, shiftBy]
  have h := WilsonLinkReflectionPositivity.actual_matrix_self_nonneg ν hβ
    (extendedStaple (N := N) z μ ν hμν hz I a)
    (measurable_extendedStaple _ _ _ _ _ _ _)
  rw [matrixPairing_extendedStaples β z μ ν hμν hz I a a ha ha] at h
  simpa only [wilsonW_base_eq β z x] using h

/-- Combining site and link reflection supplies the missing cubic bound. -/
theorem wilsonW_cubic_lower (hN : 0 < N) {β : ℝ} (hβ : 0 ≤ β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν) (I : ℕ) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I 1 ^ 3 ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I 3 := by
  apply cubic_lower_of_reflection
    (w₂ := wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I 2)
  · simpa using wilsonW_odd_strip_nonneg (N := N) hβ x μ ν hμν I 0 (by omega)
  · simpa using wilsonW_odd_strip_nonneg (N := N) hβ x μ ν hμν I 1 (by omega)
  · exact wilsonW_doubling hN β x μ ν hμν I 1 (by omega)
  · simpa using wilsonW_link_reflection_sq_le (N := N) hβ x μ ν hμν I 0 1
      (by omega) (by omega)

/-- All extents from zero through four satisfy the single-direction power bound. -/
theorem wilsonW_four_extent_lower (hN : 0 < N) {β : ℝ} (hβ : 0 ≤ β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν) (I J : ℕ) (hJ : J ≤ 4) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I 1 ^ J ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I J := by
  exact four_extent_pow_lower
    (fun j => wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I j)
    (wilsonW_I_zero hN _ _ _ _ _ _)
    (wilsonW_doubling hN β x μ ν hμν I 1 (by omega))
    (wilsonW_cubic_lower hN hβ x μ ν hμν I)
    (wilsonW_doubling hN β x μ ν hμν I 2 (by omega)) hJ

/-- SU(2), side four, positive coupling: the entire specified box has the
unit-square area lower bound, including the previously missing extent three. -/
theorem wilsonW_four_box_lower {β : ℝ} (hβ : 0 < β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 4) (hJ : J ≤ 4) :
    wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ (I * J) ≤
      wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J := by
  have hp := wilsonW_one_one_pos hβ x μ ν hμν
  have hi : wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ I ≤
      wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 1 := by
    have h := wilsonW_four_extent_lower (N := 2) (by omega) (le_of_lt hβ)
      x ν μ hμν.symm 1 I hI
    simpa only [wilsonW_swap (torusPlaquettes 4 4) β x ν μ] using h
  calc
    _ = (wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ I) ^ J := pow_mul _ _ _
    _ ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 1 ^ J :=
      pow_le_pow_left₀ (pow_nonneg (le_of_lt hp) I) hi J
    _ ≤ _ := wilsonW_four_extent_lower (by omega) (le_of_lt hβ) x μ ν hμν I J hJ

/-- Every SU(2) rectangle with both extents at most four is strictly positive
on the side-four torus at positive coupling, under the unchanged Wilson law. -/
theorem wilsonW_four_box_pos {β : ℝ} (hβ : 0 < β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : I ≤ 4) (hJ : J ≤ 4) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J :=
  lt_of_lt_of_le (pow_pos (wilsonW_one_one_pos hβ x μ ν hμν) _)
    (wilsonW_four_box_lower hβ x μ ν hμν I J hI hJ)

example : 0 < wilsonW (N := 2) (torusPlaquettes 4 4) (1 / 320) 0 0 1 3 3 :=
  wilsonW_four_box_pos (by norm_num) _ _ _ (by decide) 3 3 (by omega) (by omega)

example {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β 0 1 0 5 3 :=
  wilsonW_odd_strip_nonneg hβ _ _ _ (by decide) 5 1 (by omega)

example : ¬ 0 < wilsonW (N := 2) (torusPlaquettes 4 4) 0 (0 : Site 4 4) 0 1 1 1 :=
  zero_coupling_not_strict

-- Dropping the strict-coupling premise cannot produce the strict rectangle claim.
example {β : ℝ} (hβ : 0 < β) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 3 3 := by
  fail_if_success
    exact wilsonW_four_box_pos (β := β) (x := 0) (μ := 0) (ν := 1)
      (hμν := by decide) (I := 3) (J := 3) (hI := by omega) (hJ := by omega)
  exact wilsonW_four_box_pos hβ _ _ _ (by decide) 3 3 (by omega) (by omega)

#check @wilsonW_four_box_lower
#check @wilsonW_four_box_pos
#print axioms wilsonW_link_reflection_sq_le
#print axioms wilsonW_four_box_lower
#print axioms wilsonW_four_box_pos

example : (2 : ℝ) ^ 3 ≤ 9 :=
  cubic_lower_of_reflection (w₂ := 4) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num)

assert_pure_kernel cubic_lower_of_reflection
assert_pure_kernel four_extent_pow_lower

assert_pure_kernel matrixPairing_extendedStaples
assert_pure_kernel wilsonW_link_reflection_sq_le
assert_pure_kernel wilsonW_odd_strip_nonneg
assert_pure_kernel wilsonW_cubic_lower
assert_pure_kernel wilsonW_four_extent_lower
assert_pure_kernel wilsonW_four_box_lower
assert_pure_kernel wilsonW_four_box_pos

end PhysProof.WilsonLinkReflectionBounds
