import PhysProof.Combinatorics.PlaneColoring.Seven
import PhysProof.Combinatorics.MoserSpindle

/-!
# The same Euclidean plane for both bounds

The imported seven-color construction and PhysProof's Moser spindle use
different coordinate types. This bridge identifies squared Euclidean distance
and proves both bounds for `PlaneColoring.ProperColoring` itself.

The pinned OpenAI release also states a six-color lower bound in
`lean/ComparatorChallenges/EuclideanFiveColor.lean`. That larger proof has been
source-inspected, not imported or independently replayed here. The local
kernel-checked bracket below remains four to seven.
-/

noncomputable section
namespace PhysProof.PlaneColoring
open PhysProof.Combinatorics

/-- Cartesian coordinates equipped with the Euclidean, not the product sup, metric. -/
def cartesianToPlane (p : ℝ × ℝ) : Plane := WithLp.toLp 2 ![p.1, p.2]

theorem cartesianToPlane_dist_sq (p q : ℝ × ℝ) :
    dist (cartesianToPlane p) (cartesianToPlane q) ^ 2 = sqDist p q := by
  rw [dist_eq_norm, EuclideanSpace.real_norm_sq_eq]
  simp [Fin.sum_univ_two, cartesianToPlane, sqDist]

/-- The spindle obstruction applies to every coloring of the whole plane. -/
theorem not_properColoring_three : ¬ ProperColoring 3 := by
  rintro ⟨c, hc⟩
  apply moser_spindle_not_3_colorable
  refine ⟨fun i => c (cartesianToPlane (moserPoints i)), ?_⟩
  intro e he
  apply hc
  have hs := moser_edges_are_unit_distance e he
  rw [← cartesianToPlane_dist_sq] at hs
  nlinarith [dist_nonneg (x := cartesianToPlane (moserPoints e.1))
    (y := cartesianToPlane (moserPoints e.2))]

/-- These are geometric coloring statements, not arithmetic labels for a bracket. -/
theorem local_plane_coloring_bounds : ¬ ProperColoring 3 ∧ ProperColoring 7 :=
  ⟨not_properColoring_three, properColoring_seven⟩

#check local_plane_coloring_bounds
example : dist (cartesianToPlane (0, 0)) (cartesianToPlane (1, 0)) = 1 := by
  have h := cartesianToPlane_dist_sq (0, 0) (1, 0)
  simp only [sqDist, sub_zero, zero_sub, even_two, Even.neg_pow] at h
  norm_num only [zero_pow, one_pow, zero_add, add_zero] at h
  nlinarith [dist_nonneg (x := cartesianToPlane (0, 0)) (y := cartesianToPlane (1, 0))]

assert_pure_kernel cartesianToPlane_dist_sq
assert_pure_kernel not_properColoring_three
assert_pure_kernel local_plane_coloring_bounds
end PhysProof.PlaneColoring
