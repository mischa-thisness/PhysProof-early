import DensityEndToEnd
import L3_Rate
import PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction
import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialClustering

/-! Skeptic's cross-check. Everything here is compiled in ONE environment with the end-to-end theorem,
so if the chain contradicted a known-true theorem of the same net, `False` would follow here.

1. The collar gap of the same net at the sharp rate, `hasCollarMassGap_iff` from `L3_Rate.lean`.
2. The Wightman spectral gap, `freeScalarField_massGap_unconditional`.
3. Qualitative spatial clustering of the same net, `local_vacuum_factorization`.
4. The exact step at which the chain's mechanism cannot refute the causally completed predicate. -/

noncomputable section
open Filter Set
open scoped Topology

namespace PhysProof.DensityMutCross

open FreeScalarVacuumAlgebraNet FreeScalarFiniteTubeGeometry FreeScalarSeparatedCovarianceNonzero
open FreeScalarCompactLocalMode

variable (m : ℝ) (hm : 0 < m)

/-- The same net has the collar gap at the sharp rate and fails the invariant-separation gap there.
The two predicates differ on this net: the tube's collar is bounded, its invariant distance is not. -/
theorem collar_true_invariant_false :
    Lens3.HasCollarMassGap (theory m hm) (2 * Real.pi * m) ∧
      ¬ (theory m hm).hasMassGap (2 * Real.pi * m) :=
  ⟨(Lens3.hasCollarMassGap_iff m hm).mpr ⟨by positivity, le_refl _⟩,
    DensityRoute.free_scalar_not_hasMassGap m hm _⟩

/-- The Wightman spectral gap of the free model holds and the stored HK predicate of the public net
fails at the same number. So the transfer hypothesis of `wightman_to_haagKastler`, instantiated at this
pair, is false. `freeScalarField` and `theory` are not identified by any kernel theorem. -/
theorem wightman_true_hk_false :
    (freeScalarField m hm).hasMassGap m ∧ ¬ (theory m hm).hasMassGap m :=
  ⟨freeScalarField_massGap_unconditional m hm, DensityRoute.free_scalar_not_hasMassGap m hm m⟩

theorem transfer_hypothesis_false :
    ¬ ∀ Δ : ℝ, (freeScalarField m hm).hasMassGap Δ → (theory m hm).hasMassGap Δ :=
  fun h => (wightman_true_hk_false m hm).2 (h m (wightman_true_hk_false m hm).1)

/-- Qualitative spatial clustering holds alongside the refutation. -/
theorem clustering_true_invariant_false (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (Δ : ℝ) :
    Tendsto (fun a : PauliJordan.Momentum => vacuumState m hm
      (embed m hm O A * action m hm (FreeScalarSpatialClustering.spatialVector a, 1) (embed m hm V B)))
      (cocompact PauliJordan.Momentum)
      (𝓝 (vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B))) ∧
    ¬ (theory m hm).hasMassGap Δ :=
  ⟨FreeScalarSpatialClustering.local_vacuum_factorization m hm O V A B,
    DensityRoute.free_scalar_not_hasMassGap m hm Δ⟩

/-- The conditional bounded-region premise of `hasMassGap_of_bounded_estimate` is false at every
positive rate and every positive constant. -/
theorem no_bounded_estimate {Δ C : ℝ} (hΔ : 0 < Δ) (hC : 0 < C) :
    ¬ FreeScalarUniformCovarianceTransfer.BoundedCovarianceEstimate m hm Δ C :=
  fun h => DensityRoute.free_scalar_not_hasMassGap m hm Δ
    (FreeScalarUniformCovarianceTransfer.hasMassGap_of_bounded_estimate m hm Δ C hΔ hC h)

/-- **Where the mechanism stops for the completed predicate.** The refutation feeds `d = √T` into the
separation premise. For `hasCausallyCompleteMassGap` that premise has to hold between the causal
completions, and the completed tube contains the remote box, so no `d > 24` is admissible at any
tube index. The chain therefore gives no decay against the completed predicate. -/
theorem completed_separation_bounded {T : ℝ} (hT : 8 ≤ T) {d : ℝ} (hd : 0 < d)
    (h : ∀ x ∈ causalCompletion box, ∀ y ∈ causalCompletion (tube T),
      lorentzInner (x - y) (x - y) ≥ d ^ 2) : d ≤ 23 := by
  have hx : (0 : MinkowskiSpace) ∈ causalCompletion box :=
    subset_causalCompletion box zero_mem_box
  have hc : separatedCenter ∈ separatedBox := by
    intro i
    simp
  have hy : separatedCenter ∈ causalCompletion (tube T) :=
    FreeScalarFiniteTubeCovarianceReduction.separatedBox_subset_causalCompletion_tube hT hc
  have hi := h _ hx _ hy
  have he : lorentzInner ((0 : MinkowskiSpace) - separatedCenter) (0 - separatedCenter) = 576 := by
    rw [FreeScalarLocalityBoundaryMatching.lorentz_square]
    norm_num [separatedCenter, Matrix.cons_val_two, Matrix.cons_val_three]
  rw [he] at hi
  nlinarith

/-- The refutation's own premise for the uncompleted pair, for contrast: `d = √T` is admissible. -/
example (n : ℕ) : ∀ a ∈ box, ∀ q ∈ tubeSequence n,
    separation n ^ 2 ≤ lorentzInner (a - q) (a - q) := sequence_separation n

#print axioms collar_true_invariant_false
#print axioms wightman_true_hk_false
#print axioms transfer_hypothesis_false
#print axioms clustering_true_invariant_false
#print axioms no_bounded_estimate
#print axioms completed_separation_bounded

end PhysProof.DensitySkeptic
