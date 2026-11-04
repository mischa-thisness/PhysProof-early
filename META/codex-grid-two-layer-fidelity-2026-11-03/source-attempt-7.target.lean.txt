import PhysProof.Physics.Quantum.GridOrthogonalGapFidelity
import PhysProof.Targets.GridTwoLayerGapStability

/-!
# Phase-insensitive local-gap separation from the two-layer output

The actual normalized circuit output has a proved normalized orthogonal partner
with equal energy for every onsite/nearest-neighbor Hamiltonian. Hermiticity and
the sixteen-site plus twenty-four-edge norm bound strengthen its separation
from normalized exact eigenvectors to an infidelity floor `Δ / (80 * J + Δ)`.
The same floor bounds squared distance from every complex multiple of the target,
including every global phase.

The gap is positive for divided bounds; the undivided bound includes zero gap.
This is a finite-grid statement at fixed parameters, not an eigenvector-residual,
optimal-constant, dimension-uniform or general gapped area-law theorem.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The actual phase partner and actual local Hermiticity supply all generic premises. -/
theorem twoLayerOutput_gap_mul_overlap_sq_le {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 ≤ Δ) (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ * ‖inner ℂ Ψ twoLayerOutput‖ ^ 2 ≤
      2 * opNorm (Hamiltonian hv he) * (1 - ‖inner ℂ Ψ twoLayerOutput‖ ^ 2) :=
  gap_mul_overlap_sq_le_of_orthogonal_equal_energy (Hamiltonian hv he) hlocal.2.2
    twoLayerOutput twoLayerPhasePartner Ψ twoLayerOutput_norm twoLayerPhasePartner_norm hΨ
    twoLayerOutput_inner_phasePartner
    (congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)) hΔ heigen hgap

private theorem grid_floor_le_global_floor {J Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (hΔ : 0 < Δ) :
    Δ / (80 * J + Δ) ≤ Δ / (2 * opNorm (Hamiltonian hv he) + Δ) := by
  have hM : 0 ≤ opNorm (Hamiltonian hv he) := norm_nonneg _
  exact div_le_div_of_nonneg_left hΔ.le (by positivity)
    (by linarith [hlocal.opNorm_le_forty_mul])

/-- Positive local gap imposes a squared-overlap deficit. J needs no separate
sign premise: its consistency follows from the actual local operator bounds. -/
theorem twoLayerOutput_infidelity_lower_bound_of_grid {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ) (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ / (80 * J + Δ) ≤ 1 - ‖inner ℂ Ψ twoLayerOutput‖ ^ 2 :=
  (grid_floor_le_global_floor hlocal hΔ).trans
    (infidelity_lower_bound_of_orthogonal_equal_energy (Hamiltonian hv he) hlocal.2.2
      twoLayerOutput twoLayerPhasePartner Ψ twoLayerOutput_norm twoLayerPhasePartner_norm hΨ
      twoLayerOutput_inner_phasePartner
      (congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)) hΔ heigen hgap)

/-- Every complex scalar, and hence every unit phase, obeys the squared-distance floor. -/
theorem twoLayerOutput_sq_distance_smul_lower_bound_of_grid {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ) (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) (z : ℂ) :
    Δ / (80 * J + Δ) ≤ ‖Ψ - z • twoLayerOutput‖ ^ 2 :=
  (grid_floor_le_global_floor hlocal hΔ).trans
    (sq_distance_smul_lower_bound_of_orthogonal_equal_energy (Hamiltonian hv he) hlocal.2.2
      twoLayerOutput twoLayerPhasePartner Ψ twoLayerOutput_norm twoLayerPhasePartner_norm hΨ
      twoLayerOutput_inner_phasePartner
      (congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)) hΔ heigen hgap z)

private theorem product_ground_infidelity_bound (c : Configuration 4 2) :
    (1 : ℝ) / 81 ≤ 1 - ‖inner ℂ (productGround c) twoLayerOutput‖ ^ 2 := by
  have h := twoLayerOutput_infidelity_lower_bound_of_grid (E₀ := 0)
    (productHamiltonian_isGrid c) (productGround c) (productGround_norm c)
    (by norm_num : (0 : ℝ) < 1)
    (by simpa [productHamiltonian] using productHamiltonian_ground c)
    (by simpa [productHamiltonian] using productHamiltonian_gap c)
  norm_num at h
  exact h

private theorem cut_configuration_card :
    Fintype.card (RegionConfiguration 2 swapBoundaryCut) = 256 := by
  simp only [RegionConfiguration, Fintype.card_fun, Fintype.card_fin, Fintype.card_coe]
  rw [swapBoundary_geometry.2.1]
  norm_num

-- The actual zero-configuration ground state has nonzero overlap squared 1/256.
example : ‖inner ℂ (productGround (fun _ : Vertex 4 => (0 : Fin 2))) twoLayerOutput‖ ^ 2 =
      (1 : ℝ) / 256 ∧
    (1 : ℝ) / 81 ≤ 1 -
      ‖inner ℂ (productGround (fun _ : Vertex 4 => (0 : Fin 2))) twoLayerOutput‖ ^ 2 := by
  refine ⟨?_, product_ground_infidelity_bound _⟩
  have he : (fun _ : {v // v ∈ swapBoundaryCut} => (0 : Fin 2)) =
      swapBoundaryPairing (fun _ => 0) := by
    funext ⟨⟨r, j⟩, hv⟩
    have hj : j.val < 2 := by simpa [swapBoundaryCut] using hv
    fin_cases j
    · rfl
    · rfl
    · norm_num at hj
    · norm_num at hj
  have ha : twoLayerOutput (fun _ => 0) = (1 / 16 : ℂ) := by
    rw [twoLayerOutput_eq_maximalCut]
    change (Ket.MES (RegionConfiguration 2 swapBoundaryCut)).vec
      ((fun _ => 0), swapBoundaryPairing (fun _ => 0)) = _
    simp only [Ket.MES, cut_configuration_card, he, ite_true]
    norm_num
  simp only [productGround, EuclideanSpace.inner_single_left, map_one, one_mul, ha]
  norm_num

private def singleFlipConfiguration : Configuration 4 2 :=
  fun v => if v = (0, 0) then 1 else 0

-- A true J=1, Δ=1 product ground state can be exactly orthogonal to the target.
example : inner ℂ (productGround singleFlipConfiguration) twoLayerOutput = 0 ∧
    (1 : ℝ) / 81 ≤ 1 - ‖inner ℂ (productGround singleFlipConfiguration) twoLayerOutput‖ ^ 2 := by
  refine ⟨?_, product_ground_infidelity_bound _⟩
  have he : (fun v : {v // v ∈ swapBoundaryCut} => singleFlipConfiguration v.val) ≠
      swapBoundaryPairing (fun v => singleFlipConfiguration v.val) := by
    intro h
    have hv := congrFun h ⟨(0, 0), by simp [swapBoundaryCut]⟩
    change singleFlipConfiguration (0, 0) = singleFlipConfiguration (0, 2) at hv
    norm_num [singleFlipConfiguration] at hv
  simp only [productGround, EuclideanSpace.inner_single_left, map_one, one_mul]
  rw [twoLayerOutput_eq_maximalCut]
  change (Ket.MES (RegionConfiguration 2 swapBoundaryCut)).vec
    ((fun v => singleFlipConfiguration v.val),
      swapBoundaryPairing (fun v => singleFlipConfiguration v.val)) = _
  simp only [Ket.MES, he, ite_false]

-- The squared-distance conclusion is instantiated for every scalar in an actual local model.
example (z : ℂ) : (1 : ℝ) / 81 ≤
    ‖productGround (fun _ : Vertex 4 => (0 : Fin 2)) - z • twoLayerOutput‖ ^ 2 := by
  let c : Configuration 4 2 := fun _ => 0
  have h := twoLayerOutput_sq_distance_smul_lower_bound_of_grid (E₀ := 0)
    (productHamiltonian_isGrid c) (productGround c) (productGround_norm c)
    (by norm_num : (0 : ℝ) < 1)
    (by simpa [productHamiltonian] using productHamiltonian_ground c)
    (by simpa [productHamiltonian] using productHamiltonian_gap c) z
  norm_num at h
  exact h

-- Zero gap permits overlap one with the target for the actual zero local Hamiltonian.
example : (0 : ℝ) * ‖inner ℂ twoLayerOutput twoLayerOutput‖ ^ 2 ≤
    2 * opNorm (0 : Operator 4 2) * (1 - ‖inner ℂ twoLayerOutput twoLayerOutput‖ ^ 2) := by
  have hlocal : IsGridHamiltonian 1
      (fun _ : Vertex 4 => (0 : Operator 4 2)) (fun _ => 0) := by
    refine ⟨fun _ => ⟨SupportedOn.zero _, ?_⟩, fun _ => ⟨SupportedOn.zero _, ?_⟩, ?_⟩
    · norm_num [opNorm, asMap]
    · norm_num [opNorm, asMap]
    · simp [Hamiltonian]
  have heigen : asMap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2))
      (fun _ => 0)) twoLayerOutput = (0 : ℂ) • twoLayerOutput := by simp [Hamiltonian, asMap]
  have hgap : FullSystemGap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2))
      (fun _ => 0)) twoLayerOutput 0 0 := by
    intro ψ
    simp [Hamiltonian, asMap]
  have h := twoLayerOutput_gap_mul_overlap_sq_le hlocal twoLayerOutput twoLayerOutput_norm
    (le_refl (0 : ℝ)) heigen hgap
  simpa only [Hamiltonian, Finset.sum_const_zero, add_zero] using h

#check twoLayerOutput_infidelity_lower_bound_of_grid
#check twoLayerOutput_sq_distance_smul_lower_bound_of_grid
assert_pure_kernel twoLayerOutput_gap_mul_overlap_sq_le
assert_pure_kernel twoLayerOutput_infidelity_lower_bound_of_grid
assert_pure_kernel twoLayerOutput_sq_distance_smul_lower_bound_of_grid
#print axioms twoLayerOutput_infidelity_lower_bound_of_grid
#print axioms twoLayerOutput_sq_distance_smul_lower_bound_of_grid
end PhysProof.GridAreaLaw
