/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math, adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: lean/OAI/Geometry/PlaneColoring/Seven.lean
PhysProof changes: namespace and import paths; Lean 4.30 compatibility.
See LICENSES/Apache-2.0.txt.
-/
import PhysProof.Combinatorics.PlaneColoring.Assembly
import PhysProof.Combinatorics.PlaneColoring.Lattice
import PhysProof.Combinatorics.PlaneColoring.Metric
import PhysProof.Combinatorics.PlaneColoring.Covering
import PhysProof.Combinatorics.PlaneColoring.MeasurableAssembly
import PhysProof.Combinatorics.PlaneColoring.MeasurableProper

import PhysProof.Util.AssertPureKernel

namespace PhysProof

noncomputable section

namespace PlaneColoring

/-- The elementary covering-radius statement is the only geometric input
needed to turn the index-seven lattice coloring into a plane coloring. -/
theorem properColoring_seven_of_normalized_cover
    (hcover : ∀ x y : ℝ, ∃ a b : ℤ,
      (x - ((a : ℝ) + (b : ℝ) / 2)) ^ 2 +
        (y - Real.sqrt 3 * b / 2) ^ 2 ≤ (1 / 3 : ℝ)) :
    ProperColoring 7 := by
  apply exists_unit_distance_coloring_of_center_cover
    (fun p : ℤ × ℤ => triangularLattice p.1 p.2)
    (fun p : ℤ × ℤ => SevenLattice.colorFin p.1 p.2) (7 / 15 : ℝ)
  · intro x
    obtain ⟨a, b, hab⟩ := hcover ((5 / 4 : ℝ) * x 0) ((5 / 4 : ℝ) * x 1)
    exact ⟨(a, b), dist_triangularLattice_le_of_coordinates x a b hab⟩
  · norm_num
  · intro i j hij hc
    have hq := SevenLattice.same_color_separation
      (SevenLattice.colorFin_injective_value hc) hij
    have hsep := triangularLattice_dist_gt_two i.1 i.2 j.1 j.2 hq
    linarith

/-- The classical seven-color upper bound, with all boundary points assigned
using the closed triangular-lattice cover. -/
theorem properColoring_seven : ProperColoring 7 :=
  properColoring_seven_of_normalized_cover triangular_lattice_cover

/-- The seven-color construction admits a measurable choice on its boundary
points: select the first covering center in a countable enumeration. -/
theorem exists_measurable_proper_seven :
    ∃ c : Plane → Fin 7, Measurable c ∧
      ∀ x y : Plane, dist x y = 1 → c x ≠ c y := by
  apply exists_measurable_unit_distance_coloring_of_center_cover
    (fun p : ℤ × ℤ => triangularLattice p.1 p.2)
    (fun p : ℤ × ℤ => SevenLattice.colorFin p.1 p.2) (7 / 15 : ℝ)
  · intro x
    obtain ⟨a, b, hab⟩ := triangular_lattice_cover
      ((5 / 4 : ℝ) * x 0) ((5 / 4 : ℝ) * x 1)
    exact ⟨(a, b), dist_triangularLattice_le_of_coordinates x a b hab⟩
  · norm_num
  · intro i j hij hc
    have hq := SevenLattice.same_color_separation
      (SevenLattice.colorFin_injective_value hc) hij
    have hsep := triangularLattice_dist_gt_two i.1 i.2 j.1 j.2 hq
    linarith

/-- The classical measurable seven-color construction satisfies the exact
weak pair-measure condition. -/
theorem weakMeasurableColoring_seven : WeakMeasurableColoring 7 := by
  obtain ⟨c, hc, hproper⟩ := exists_measurable_proper_seven
  exact weakMeasurableColoring_of_aemeasurable_proper c hc.aemeasurable hproper


#check properColoring_seven
#check exists_measurable_proper_seven
assert_pure_kernel properColoring_seven
assert_pure_kernel exists_measurable_proper_seven
assert_pure_kernel weakMeasurableColoring_seven

end PlaneColoring

end

end PhysProof
