import PhysProof.Physics.QFT.FreeField.PauliJordanFinitePropagation

/-!
# Testwise causal support of the actual Pauli–Jordan distribution

The actual spatial time kernel annihilates every real Schwartz test vanishing
on its closed causal ball. Time slicing then proves that the four-dimensional
distribution annihilates every real Schwartz test whose nonzero points are
spacelike. Applied to the actual correlation of separated tests, this gives the
imaginary mass-shell inner-product identity needed for free-field locality.

No compact-support restriction or density/tail premise is added to these
endpoints. The finite-propagation theorem, reflection bridge and actual
Lorentz-coordinate calculation supply the support argument. Because the
Pauli–Jordan chain imports only the acyclic mass-shell base `ScalarMassShell`,
`ScalarField` imports this module and discharges spacelike locality directly
from `im_massShell_inner_eq_zero_of_spacelike` in the pure kernel.
-/

noncomputable section

open MeasureTheory
open scoped Topology ContDiff

namespace PhysProof.PauliJordan

/-- Reflection at the spatial origin is an actual involution on real Schwartz tests. -/
theorem reflectedTranslation_zero_involutive (h : SpatialSchwartz) :
    reflectedTranslation 0 (reflectedTranslation 0 h) = h := by
  ext y
  simp only [reflectedTranslation_apply, zero_sub, neg_neg]

/-- Actual spatial causal support, for arbitrary real Schwartz tests. -/
theorem timeKernel_eq_zero_of_closedBall (m : ℝ) (hm : 0 < m)
    (t : ℝ) (h : SpatialSchwartz)
    (hzero : ∀ y ∈ Metric.closedBall (0 : Momentum) |t|, h y = 0) :
    timeKernel m hm t h = 0 := by
  have hz := classicalSolution_eq_zero_of_initial_closedBall m hm
    (reflectedTranslation 0 h) t 0 (by
      intro y hy
      rw [reflectedTranslation_apply, zero_sub]
      apply hzero (-y)
      simpa only [Metric.mem_closedBall, dist_zero_right, norm_neg] using hy)
  rw [classicalSolution_eq_timeKernel, reflectedTranslation_zero_involutive] at hz
  exact hz

/-- The actual Lorentz form has signature `(-,+,+,+)` in position coordinates. -/
theorem lorentzSquare_coordinates (z : Position) :
    lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) =
      -(z 0) ^ 2 + (z 1) ^ 2 + (z 2) ^ 2 + (z 3) ^ 2 := by
  simp [lorentzInner, minkowskiMetric, Matrix.mulVec, dotProduct, Fin.sum_univ_four]
  ring

/-- The actual split coordinates identify the closed causal ball exactly. -/
theorem lorentzSquare_split (t : ℝ) (y : Momentum) :
    lorentzInner (WithLp.ofLp (massShellCoordinates.symm (t, y)))
      (WithLp.ofLp (massShellCoordinates.symm (t, y))) = ‖y‖ ^ 2 - t ^ 2 := by
  rw [lorentzSquare_coordinates]
  change -t ^ 2 + (y 0) ^ 2 + (y 1) ^ 2 + (y 2) ^ 2 = ‖y‖ ^ 2 - t ^ 2
  rw [PiLp.norm_sq_eq_of_L2]
  simp only [Real.norm_eq_abs, sq_abs, Fin.sum_univ_three]
  ring

/-- A test whose nonzero points are spacelike vanishes on every spatial
slice's closed causal ball, including its lightlike boundary. -/
theorem spatialSlice_eq_zero_on_causalBall (f : SchwartzSpace4)
    (hspace : ∀ z : Position, f z ≠ 0 →
      lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0)
    (t : ℝ) (y : Momentum) (hy : y ∈ Metric.closedBall (0 : Momentum) |t|) :
    spatialSlice f t y = 0 := by
  rw [spatialSlice_apply]
  by_contra hn
  have hl := hspace (massShellCoordinates.symm (t, y)) hn
  rw [lorentzSquare_split] at hl
  have hb : ‖y‖ ≤ |t| := by simpa only [Metric.mem_closedBall, dist_zero_right] using hy
  have hs := (sq_le_sq₀ (norm_nonneg y) (abs_nonneg t)).2 hb
  rw [sq_abs] at hs
  linarith

/-- Testwise causal support of the actual four-dimensional distribution on
arbitrary real Schwartz tests. Pointwise spacelike support is sufficient. -/
theorem distribution_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hspace : ∀ z : Position, f z ≠ 0 →
      lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0) :
    distribution m hm f = 0 := by
  rw [distribution_eq_integral_timeKernel]
  apply integral_eq_zero_of_ae
  filter_upwards [] with t
  change timeKernel m hm t (spatialSlice f t) = 0
  exact timeKernel_eq_zero_of_closedBall m hm t (spatialSlice f t)
    (spatialSlice_eq_zero_on_causalBall f hspace t)

/-- The exact separated-test imaginary inner-product identity, now obtained
from the constructed distribution and finite propagation. -/
theorem im_massShell_inner_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f g : SchwartzSpace4)
    (hsep : ∀ x y : Position, f x ≠ 0 → g y ≠ 0 →
      lorentzInner (WithLp.ofLp x - WithLp.ofLp y)
        (WithLp.ofLp x - WithLp.ofLp y) > 0) :
    (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm g)).im = 0 := by
  have hz := distribution_eq_zero_of_spacelike m hm (correlation f g)
    (correlation_spacelike f g hsep)
  rw [distribution_correlation] at hz
  linarith

/-- A nonzero compact spacetime bump, centered at `(0,4,0,0)`, satisfies the
spacelike-support hypothesis and is annihilated by the actual distribution. -/
theorem distribution_spacelike_compact_control (m : ℝ) (hm : 0 < m) :
    ∃ f : SchwartzSpace4, HasCompactSupport (f : Position → ℝ) ∧
      f (EuclideanSpace.single (1 : Fin 4) (4 : ℝ)) = 1 ∧
      (∀ z : Position, f z ≠ 0 →
        lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0) ∧
      distribution m hm f = 0 := by
  let c : Position := EuclideanSpace.single (1 : Fin 4) (4 : ℝ)
  let b : ContDiffBump c := ⟨1 / 2, 1, by norm_num, by norm_num⟩
  let f : SchwartzSpace4 := b.hasCompactSupport.toSchwartzMap b.contDiff
  have hc : f c = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  have hs (z : Position) (hz : f z ≠ 0) :
      lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0 := by
    have hdist : dist z c < 1 := by
      have hmem : z ∈ Function.support b := hz
      rw [b.support_eq] at hmem
      exact hmem
    rw [dist_eq_norm] at hdist
    have h0 : |z 0| < 1 := by
      have hb := (PiLp.norm_apply_le (z - c) (0 : Fin 4)).trans_lt hdist
      simpa [c, Real.norm_eq_abs] using hb
    have h1 : |z 1 - 4| < 1 := by
      have hb := (PiLp.norm_apply_le (z - c) (1 : Fin 4)).trans_lt hdist
      simpa [c, Real.norm_eq_abs] using hb
    have ht : (z 0) ^ 2 < 1 := by
      have hsq := (sq_lt_sq₀ (abs_nonneg (z 0)) (by norm_num : (0 : ℝ) ≤ 1)).2 h0
      simpa only [sq_abs, one_pow] using hsq
    have hx : 3 < z 1 := by linarith [(abs_lt.mp h1).1]
    have hx2 : 9 < (z 1) ^ 2 := by nlinarith [sq_nonneg (z 1 - 3)]
    rw [lorentzSquare_coordinates]
    nlinarith [sq_nonneg (z 2), sq_nonneg (z 3)]
  exact ⟨f, b.hasCompactSupport, hc, hs, distribution_eq_zero_of_spacelike m hm f hs⟩

#check timeKernel_eq_zero_of_closedBall
#check distribution_eq_zero_of_spacelike
#check im_massShell_inner_eq_zero_of_spacelike

/-- The support result coexists with an actual nonzero time kernel, whose
normalization is fixed by its independently constructed initial velocity. -/
example (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, ∃ t : ℝ, timeKernel m hm t h ≠ 0 :=
  timeKernel_nonzero m hm

example : ∃ f : SchwartzSpace4, HasCompactSupport (f : Position → ℝ) ∧
    f (EuclideanSpace.single (1 : Fin 4) (4 : ℝ)) = 1 ∧
    (∀ z : Position, f z ≠ 0 → lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0) ∧
    distribution 1 one_pos f = 0 := distribution_spacelike_compact_control 1 one_pos

assert_pure_kernel reflectedTranslation_zero_involutive
assert_pure_kernel timeKernel_eq_zero_of_closedBall
assert_pure_kernel lorentzSquare_coordinates
assert_pure_kernel lorentzSquare_split
assert_pure_kernel spatialSlice_eq_zero_on_causalBall
assert_pure_kernel distribution_eq_zero_of_spacelike
assert_pure_kernel im_massShell_inner_eq_zero_of_spacelike
assert_pure_kernel distribution_spacelike_compact_control
assert_pure_kernel timeKernel_nonzero

#print axioms timeKernel_eq_zero_of_closedBall
#print axioms distribution_eq_zero_of_spacelike
#print axioms im_massShell_inner_eq_zero_of_spacelike
#print axioms distribution_spacelike_compact_control

end PhysProof.PauliJordan
