import PhysProof.Physics.Quantum.GridOrthogonalGapStability
import PhysProof.Targets.GridTwoLayerGapObstruction

/-!
# Quantitative local-gap separation from the actual two-layer output

At fixed positive gap and bounded local-term norm, normalized exact eigenvectors
of onsite/nearest-neighbor Hamiltonians on the four-by-four grid have ordinary
vector distance at least `Δ / (80 * J + Δ)` from `twoLayerOutput`. The sixteen
onsite and twenty-four edge terms give the global bound `opNorm H ≤ 40 * J`.

The orthogonal partner and equal local energy are proved for the actual circuit
output in `GridTwoLayerGapObstruction`; neither is a new premise here. The
eigenvector equation remains exact. No residual, trace-distance, Fannes,
optimal-constant, dimension-uniform or general gapped area-law claim is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

private theorem card_edge_four : Fintype.card (Edge 4) = 24 := by
  classical
  change Fintype.card {e : Vertex 4 × Vertex 4 // ForwardAdjacent e.1 e.2} = 24
  rw [Fintype.card_subtype, Finset.card_filter]
  norm_num [ForwardAdjacent, Vertex, Fintype.sum_prod_type, Fin.sum_univ_four]

/-- Sixteen onsite and twenty-four forward-edge bounds control the global norm. -/
theorem IsGridHamiltonian.opNorm_le_forty_mul {q : ℕ} {J : ℝ}
    {hv : Vertex 4 → Operator 4 q} {he : Edge 4 → Operator 4 q}
    (hlocal : IsGridHamiltonian J hv he) : opNorm (Hamiltonian hv he) ≤ 40 * J := by
  have hsite : opNorm (∑ v, hv v) ≤ 16 * J := by
    calc
      _ ≤ ∑ v, opNorm (hv v) := by simpa using opNorm_sum_le Finset.univ hv
      _ ≤ ∑ _v : Vertex 4, J := Finset.sum_le_sum (fun v _ => (hlocal.1 v).2)
      _ = _ := by norm_num [Vertex]
  have hedge : opNorm (∑ e, he e) ≤ 24 * J := by
    calc
      _ ≤ ∑ e, opNorm (he e) := by simpa using opNorm_sum_le Finset.univ he
      _ ≤ ∑ _e : Edge 4, J := Finset.sum_le_sum (fun e _ => (hlocal.2.1 e).2)
      _ = _ := by simp [card_edge_four]
  calc
    _ ≤ opNorm (∑ v, hv v) + opNorm (∑ e, he e) := by
      simp only [Hamiltonian, opNorm, asMap, map_add]
      exact norm_add_le _ _
    _ ≤ 16 * J + 24 * J := add_le_add hsite hedge
    _ = _ := by ring

end PhysProof.GridQuantumState
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The undivided bound includes Δ=0 and uses the actual target's local obstruction. -/
theorem twoLayerOutput_gap_le_distance_mul {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 ≤ Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ ≤ (2 * opNorm (Hamiltonian hv he) + Δ) * ‖Ψ - twoLayerOutput‖ :=
  gap_le_distance_mul_of_orthogonal_equal_energy (Hamiltonian hv he)
    twoLayerOutput twoLayerPhasePartner Ψ twoLayerOutput_norm twoLayerPhasePartner_norm hΨ
    twoLayerOutput_inner_phasePartner
    (congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)) hΔ heigen hgap

/-- A positive gap gives an error floor measured using the actual global operator norm. -/
theorem twoLayerOutput_distance_lower_bound {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ / (2 * opNorm (Hamiltonian hv he) + Δ) ≤ ‖Ψ - twoLayerOutput‖ :=
  distance_lower_bound_of_orthogonal_equal_energy (Hamiltonian hv he)
    twoLayerOutput twoLayerPhasePartner Ψ twoLayerOutput_norm twoLayerPhasePartner_norm hΨ
    twoLayerOutput_inner_phasePartner
    (congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)) hΔ heigen hgap

/-- The local term bound gives the explicit finite-grid constant. Nonnegativity
of J is derived from an actual onsite bound, rather than added as a premise. -/
theorem twoLayerOutput_distance_lower_bound_of_grid {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ / (80 * J + Δ) ≤ ‖Ψ - twoLayerOutput‖ := by
  have hJ : 0 ≤ J := (norm_nonneg (asMap (hv (0, 0)))).trans (hlocal.1 (0, 0)).2
  have hden : 0 < 80 * J + Δ := by positivity
  apply (div_le_iff₀ hden).2
  calc
    Δ ≤ (2 * opNorm (Hamiltonian hv he) + Δ) * ‖Ψ - twoLayerOutput‖ :=
      twoLayerOutput_gap_le_distance_mul hlocal Ψ hΨ hΔ.le heigen hgap
    _ ≤ (80 * J + Δ) * ‖Ψ - twoLayerOutput‖ :=
      mul_le_mul_of_nonneg_right (by linarith [hlocal.opNorm_le_forty_mul]) (norm_nonneg _)
    _ = _ := mul_comm _ _

-- Unit gap with local term bound two gives the concrete constant 1/161.
example {E₀ : ℝ} {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian 2 hv he) (Ψ : State 4 2) (hΨ : ‖Ψ‖ = 1)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ 1) :
    (1 : ℝ) / 161 ≤ ‖Ψ - twoLayerOutput‖ := by
  have h := twoLayerOutput_distance_lower_bound_of_grid hlocal Ψ hΨ (by norm_num) heigen hgap
  norm_num at h
  exact h

-- The actual product Hamiltonian inhabits J=1, Δ=1 and yields a 1/81 error floor.
example : (1 : ℝ) / 81 ≤ ‖productGround (fun _ : Vertex 4 => (0 : Fin 2)) - twoLayerOutput‖ := by
  let c : Configuration 4 2 := fun _ => 0
  have h := twoLayerOutput_distance_lower_bound_of_grid (E₀ := 0) (productHamiltonian_isGrid c)
    (productGround c) (productGround_norm c) (by norm_num : (0 : ℝ) < 1)
    (by simpa [productHamiltonian] using productHamiltonian_ground c)
    (by simpa [productHamiltonian] using productHamiltonian_gap c)
  norm_num at h
  exact h

-- At zero gap the actual zero local Hamiltonian permits distance zero.
example : (0 : ℝ) ≤ (2 * opNorm (0 : Operator 4 2) + 0) *
    ‖twoLayerOutput - twoLayerOutput‖ := by
  have hlocal : IsGridHamiltonian 1
      (fun _ : Vertex 4 => (0 : Operator 4 2)) (fun _ => 0) := by
    refine ⟨fun _ => ⟨SupportedOn.zero _, ?_⟩, fun _ => ⟨SupportedOn.zero _, ?_⟩, ?_⟩
    · norm_num [opNorm, asMap]
    · norm_num [opNorm, asMap]
    · simp [Hamiltonian]
  have heigen : asMap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2))
      (fun _ => 0)) twoLayerOutput = (0 : ℂ) • twoLayerOutput := by
    simp [Hamiltonian, asMap]
  have hgap : FullSystemGap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2))
      (fun _ => 0)) twoLayerOutput 0 0 := by
    intro ψ
    simp [Hamiltonian, asMap]
  have h := twoLayerOutput_gap_le_distance_mul hlocal twoLayerOutput twoLayerOutput_norm
    (le_refl (0 : ℝ)) heigen hgap
  simp only [Hamiltonian, Finset.sum_const_zero, add_zero] at h
  simpa only [add_zero] using h

#check IsGridHamiltonian.opNorm_le_forty_mul
#check twoLayerOutput_distance_lower_bound_of_grid
assert_pure_kernel IsGridHamiltonian.opNorm_le_forty_mul
assert_pure_kernel twoLayerOutput_gap_le_distance_mul
assert_pure_kernel twoLayerOutput_distance_lower_bound
assert_pure_kernel twoLayerOutput_distance_lower_bound_of_grid
#print axioms IsGridHamiltonian.opNorm_le_forty_mul
#print axioms twoLayerOutput_distance_lower_bound_of_grid
end PhysProof.GridAreaLaw
