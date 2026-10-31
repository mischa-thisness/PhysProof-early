import PhysProof.Physics.QFT.Constructive.WilsonReflectionPositivity
import PhysProof.Physics.QFT.Constructive.WilsonReflectedRectangle
import PhysProof.Physics.QFT.Constructive.WilsonReflectionPairing

/-!
# Dyadic rectangle bounds from site reflection

The extents zero, one, two and four are the finite set reached by the
site-reflection doubling argument on the side-four torus. This file assembles
the geometric and measure-theoretic results into bounds for the existing
`wilsonW`. The arithmetic helper below isolates the final doubling step.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonReflectionBounds

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection WilsonRectangleAudit WilsonReflectedRectangle
open WilsonReflectionPositivity WilsonReflectionPairing

variable {N : ℕ}

/-- The geometric staple support is exactly the analytic closed half. -/
theorem closedPositiveLinks_eq (ν : Fin 4) : ClosedPositiveLinks ν = ClosedPositive ν := by
  ext e
  exact (closedPositive_iff ν e).symm

/-- The scalar premise in the matrix reduction is discharged by the actual
side-four Wilson measure construction, for every real coupling. -/
theorem actual_scalar_RP (ν : Fin 4) (β : ℝ) :
    ScalarReflectionPositive (N := N) ν β (ClosedPositive ν) :=
  scalar_reflection_positive ν β

/-- Matrix self-pairings under the actual law are nonnegative. -/
theorem actual_matrix_self_nonneg (ν : Fin 4) (β : ℝ)
    (F : ConfigSpace N (Edge 4 4) → GaugeGroup N) (hF : Measurable F)
    (hFl : DependsOn F (ClosedPositive ν)) : 0 ≤ matrixPairing ν β F F :=
  matrixPairing_self_nonneg_of_scalar_RP ν β _ (actual_scalar_RP ν β) F hF hFl

/-- Cauchy–Schwarz for the actual Wilson law, with no assumed RP premise. -/
theorem actual_matrix_sq_le (ν : Fin 4) (β : ℝ)
    (F G : ConfigSpace N (Edge 4 4) → GaugeGroup N)
    (hF : Measurable F) (hG : Measurable G)
    (hFl : DependsOn F (ClosedPositive ν)) (hGl : DependsOn G (ClosedPositive ν)) :
    matrixPairing ν β F G ^ 2 ≤ matrixPairing ν β F F * matrixPairing ν β G G :=
  matrixPairing_sq_le_of_scalar_RP ν β _ (actual_scalar_RP ν β) F G hF hG hFl hGl

/-- A staple based on plane zero has the exact locality required by actual RP. -/
theorem staple_dependsOn (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) (ha : a ≤ 2) :
    DependsOn (stapleHolonomy (N := N) x μ ν I a) (ClosedPositive ν) := by
  intro U V h
  apply stapleHolonomy_eq_of_eqOn x μ ν hμν hx I a ha U V
  intro e he
  exact h e (by simpa only [closedPositiveLinks_eq] using he)

/-- The actual rectangular Cauchy–Schwarz inequality. The reflected heights
are at most two; the tangential width may wind around the torus arbitrarily. -/
theorem wilsonW_reflection_sq_le (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) (I a b : ℕ) (ha : a ≤ 2) (hb : b ≤ 2) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + b) ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + a) *
        wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (b + b) := by
  have h := actual_matrix_sq_le ν β
    (stapleHolonomy (N := N) (0 : Site 4 4) μ ν I a)
    (stapleHolonomy (N := N) (0 : Site 4 4) μ ν I b)
    (measurable_stapleHolonomy _ _ _ _ _) (measurable_stapleHolonomy _ _ _ _ _)
    (staple_dependsOn _ μ ν hμν rfl I a ha) (staple_dependsOn _ μ ν hμν rfl I b hb)
  simp only [matrixPairing, integral_staple_pair_torus β (0 : Site 4 4) μ ν hμν rfl] at h
  simpa only [wilsonW_base_eq β (0 : Site 4 4) x] using h

/-- Even reflected strips have nonnegative expectation for every real beta. -/
theorem wilsonW_even_strip_nonneg (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) (I a : ℕ) (ha : a ≤ 2) :
    0 ≤ wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + a) := by
  have h := actual_matrix_self_nonneg ν β
    (stapleHolonomy (N := N) (0 : Site 4 4) μ ν I a)
    (measurable_stapleHolonomy _ _ _ _ _)
    (staple_dependsOn _ μ ν hμν rfl I a ha)
  simp only [matrixPairing, integral_staple_pair_torus β (0 : Site 4 4) μ ν hμν rfl] at h
  simpa only [wilsonW_base_eq β (0 : Site 4 4) x] using h

/-- The same all-coupling strip nonnegativity in the other direction. -/
theorem wilsonW_even_strip_swap_nonneg (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) (J a : ℕ) (ha : a ≤ 2) :
    0 ≤ wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν (a + a) J := by
  rw [wilsonW_swap]
  exact wilsonW_even_strip_nonneg β x ν μ hμν.symm J a ha

/-- Zero-height normalization turns Cauchy–Schwarz into doubling. -/
theorem wilsonW_doubling (hN : 0 < N) (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) (I a : ℕ) (ha : a ≤ 2) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I a ^ 2 ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I (a + a) := by
  have h := wilsonW_reflection_sq_le (N := N) β x μ ν hμν I a 0 ha (by omega)
  simpa only [Nat.add_zero, wilsonW_I_zero hN, mul_one] using h

/-- The extents covered by two site-reflection doublings. -/
def DyadicExtent (n : ℕ) : Prop := n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 4

#check DyadicExtent

/-- Arithmetic consequence of two proved doubling inequalities. This helper
does not supply those inequalities for a gauge model. -/
theorem dyadic_pow_lower (w : ℕ → ℝ) (h0 : w 0 = 1)
    (h2 : w 1 ^ 2 ≤ w 2) (h4 : w 2 ^ 2 ≤ w 4)
    {n : ℕ} (hn : DyadicExtent n) : w 1 ^ n ≤ w n := by
  rcases hn with rfl | rfl | rfl | rfl
  · simp [h0]
  · simp
  · exact h2
  · have hsq : (w 1 ^ 2) ^ 2 ≤ w 2 ^ 2 :=
      pow_le_pow_left₀ (sq_nonneg (w 1)) h2 2
    calc
      w 1 ^ 4 = (w 1 ^ 2) ^ 2 := by ring
      _ ≤ w 2 ^ 2 := hsq
      _ ≤ w 4 := h4

/-- Two doublings give the finite dyadic lower bound in one direction. -/
theorem wilsonW_dyadic_lower (hN : 0 < N) (β : ℝ) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) (I J : ℕ) (hJ : DyadicExtent J) :
    wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I 1 ^ J ≤
      wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I J := by
  apply dyadic_pow_lower (fun j => wilsonW (N := N) (torusPlaquettes 4 4) β x μ ν I j)
    (wilsonW_I_zero hN _ _ _ _ _ _) _ _ hJ
  · exact wilsonW_doubling hN β x μ ν hμν I 1 (by omega)
  · exact wilsonW_doubling hN β x μ ν hμν I 2 (by omega)

/-- The SU(2) side-four dyadic box has the unit-square area lower bound
at strictly positive coupling. This theorem refers to the existing `wilsonW`
and makes no reflection-positivity or area-law assumption. -/
theorem wilsonW_dyadic_box_lower {β : ℝ} (hβ : 0 < β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : DyadicExtent I) (hJ : DyadicExtent J) :
    wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ (I * J) ≤
      wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J := by
  have hp := wilsonW_one_one_pos hβ x μ ν hμν
  have hi : wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ I ≤
      wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 1 := by
    have h := wilsonW_dyadic_lower (N := 2) (by omega) β x ν μ hμν.symm 1 I hI
    simpa only [wilsonW_swap (torusPlaquettes 4 4) β x ν μ] using h
  calc
    _ = (wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 ^ I) ^ J := pow_mul _ _ _
    _ ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 1 ^ J :=
      pow_le_pow_left₀ (pow_nonneg (le_of_lt hp) I) hi J
    _ ≤ _ := wilsonW_dyadic_lower (by omega) β x μ ν hμν I J hJ

/-- Every rectangle in the specified finite box is strictly positive. -/
theorem wilsonW_dyadic_box_pos {β : ℝ} (hβ : 0 < β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : DyadicExtent I) (hJ : DyadicExtent J) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J :=
  lt_of_lt_of_le (pow_pos (wilsonW_one_one_pos hβ x μ ν hμν) _)
    (wilsonW_dyadic_box_lower hβ x μ ν hμν I J hI hJ)

example : DyadicExtent 4 := Or.inr (Or.inr (Or.inr rfl))
example : ¬ DyadicExtent 3 := by norm_num [DyadicExtent]

example : 0 < wilsonW (N := 2) (torusPlaquettes 4 4) (1 / 320) 0 0 1 4 2 :=
  wilsonW_dyadic_box_pos (by norm_num) _ _ _ (by decide) _ _
    (by norm_num [DyadicExtent]) (by norm_num [DyadicExtent])

example (β : ℝ) : 0 ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 5 4 :=
  wilsonW_even_strip_nonneg β _ _ _ (by decide) 5 2 (by omega)

example (β : ℝ) : 0 ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β 0 1 0 2 5 :=
  wilsonW_even_strip_swap_nonneg β _ _ _ (by decide) 5 1 (by omega)

-- Omitting the strict-coupling proof does not elaborate to the rectangle claim.
example (β : ℝ) (hβ : 0 < β) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 1 1 := by
  fail_if_success
    exact wilsonW_dyadic_box_pos (β := β) (x := 0) (μ := 0) (ν := 1)
      (hμν := by decide) (I := 1) (J := 1)
      (hI := by norm_num [DyadicExtent]) (hJ := by norm_num [DyadicExtent])
  exact wilsonW_dyadic_box_pos hβ _ _ _ (by decide) _ _
    (by norm_num [DyadicExtent]) (by norm_num [DyadicExtent])

/-- The strict-coupling boundary is real: Haar has zero unit-square expectation. -/
theorem zero_coupling_not_strict :
    ¬ 0 < wilsonW (N := 2) (torusPlaquettes 4 4) 0 (0 : Site 4 4) 0 1 1 1 := by
  rw [unit_square_haar_control]
  exact lt_irrefl 0

#check @wilsonW_reflection_sq_le
#check @wilsonW_even_strip_nonneg
#check @wilsonW_dyadic_box_lower
#check @wilsonW_dyadic_box_pos

assert_pure_kernel closedPositiveLinks_eq
assert_pure_kernel actual_scalar_RP
assert_pure_kernel actual_matrix_self_nonneg
assert_pure_kernel actual_matrix_sq_le
assert_pure_kernel staple_dependsOn
assert_pure_kernel wilsonW_reflection_sq_le
assert_pure_kernel wilsonW_even_strip_nonneg
assert_pure_kernel wilsonW_even_strip_swap_nonneg
assert_pure_kernel wilsonW_doubling

assert_pure_kernel DyadicExtent
assert_pure_kernel dyadic_pow_lower
assert_pure_kernel wilsonW_dyadic_lower
assert_pure_kernel wilsonW_dyadic_box_lower
assert_pure_kernel wilsonW_dyadic_box_pos
assert_pure_kernel zero_coupling_not_strict

assert_no_sorry wilsonW_reflection_sq_le
assert_no_sorry wilsonW_dyadic_box_lower
assert_no_sorry wilsonW_dyadic_box_pos

#print axioms wilsonW_reflection_sq_le
#print axioms wilsonW_dyadic_box_lower
#print axioms wilsonW_dyadic_box_pos

end PhysProof.WilsonReflectionBounds
