import PhysProof.Targets.GridTwoLayerSharpness
import PhysProof.Physics.Quantum.GridBellGapObstruction
import PhysProof.Physics.Quantum.GridParentHamiltonian

/-!
# The actual two-layer output has no positive-gapped nearest-neighbor parent

The prepared four-by-four state pairs columns zero with two and one with three.
Flipping the phase at one endpoint gives a normalized orthogonal vector with
exactly the same complex energy under every onsite/nearest-neighbor Hamiltonian.
Nonzero amplitudes force the two distance-two paired bits to agree; any energy
matrix entry that could distinguish their phases therefore vanishes by locality.

If the actual output is an exact eigenvector and satisfies the full-system gap
inequality, the gap parameter is nonpositive. This is a finite exact-state
obstruction, not an area-law or approximate-ground-state claim. The zero local
Hamiltonian at gap zero and the global projector parent at gap one delimit the
result. Orthogonality uses a finite-sum involution, without enumerating the
configuration space or assuming a marginal or energy equality.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The actual previously constructed two-layer output from the zero basis input. -/
def twoLayerOutput : State 4 2 :=
  runEdgeLayers twoLayerCircuit (productGround (fun _ => 0))

theorem twoLayerOutput_eq_maximalCut :
    twoLayerOutput = maximalCutState swapBoundaryCut swapBoundaryPairing :=
  twoLayerCircuit_prepares

theorem twoLayerOutput_norm : ‖twoLayerOutput‖ = 1 := twoLayerCircuit_sharp.1

private theorem twoLayerOutput_apply (x : Configuration 4 2) :
    twoLayerOutput x =
      if (∀ r, x (r, 0) = x (r, 2)) ∧ (∀ r, x (r, 1) = x (r, 3))
      then (1 / 16 : ℂ) else 0 := by
  have he : (fun v : {v // v ∈ swapBoundaryCut} => x v.val) =
      swapBoundaryPairing (fun v => x v.val) ↔
      (∀ r, x (r, 0) = x (r, 2)) ∧ (∀ r, x (r, 1) = x (r, 3)) := by
    constructor
    · intro h
      constructor
      · intro r
        exact congrFun h ⟨(r, 0), by simp [swapBoundaryCut]⟩
      · intro r
        exact congrFun h ⟨(r, 1), by simp [swapBoundaryCut]⟩
    · rintro ⟨h₀, h₁⟩
      funext ⟨⟨r, j⟩, hv⟩
      have hj : j.val < 2 := by simpa [swapBoundaryCut] using hv
      fin_cases j
      · exact h₀ r
      · exact h₁ r
      · norm_num at hj
      · norm_num at hj
  have hc : Fintype.card (RegionConfiguration 2 swapBoundaryCut) = 256 := by
    simp only [RegionConfiguration, Fintype.card_fun, Fintype.card_fin, Fintype.card_coe]
    rw [swapBoundary_geometry.2.1]
    norm_num
  rw [twoLayerOutput_eq_maximalCut]
  change (Ket.MES (RegionConfiguration 2 swapBoundaryCut)).vec
    ((fun v => x v.val), swapBoundaryPairing (fun v => x v.val)) = _
  simp only [Ket.MES, hc, he]
  norm_num

private theorem twoLayerOutput_support (x : Configuration 4 2)
    (hx : twoLayerOutput x ≠ 0) : x (0, 0) = x (0, 2) := by
  rw [twoLayerOutput_apply] at hx
  split_ifs at hx with h
  · exact h.1 0
  · exact (hx rfl).elim

private def phaseSign (x : Configuration 4 2) : ℂ :=
  if x (0, 0) = 0 then 1 else -1

/-- Change the sign according to the qubit at (0,0), leaving all amplitudes' norms intact. -/
def twoLayerPhasePartner : State 4 2 :=
  WithLp.toLp 2 (fun x => phaseSign x * twoLayerOutput x)

/-- The phase partner is an actual normalized grid vector. -/
theorem twoLayerPhasePartner_norm : ‖twoLayerPhasePartner‖ = 1 := by
  have hs : ‖twoLayerPhasePartner‖ ^ 2 = ‖twoLayerOutput‖ ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
    apply Finset.sum_congr rfl
    intro x _
    by_cases h : x (0, 0) = 0 <;> simp [twoLayerPhasePartner, phaseSign, h]
  rw [twoLayerOutput_norm] at hs
  nlinarith [norm_nonneg twoLayerPhasePartner]

private def pairedBitFlip : Equiv.Perm (Configuration 4 2) :=
  Equiv.piCongrRight (fun v =>
    if v = (0, 0) ∨ v = (0, 2) then Equiv.swap (0 : Fin 2) 1 else Equiv.refl _)

private theorem twoLayerOutput_flip (x : Configuration 4 2) :
    twoLayerOutput (pairedBitFlip x) = twoLayerOutput x := by
  have h₀ (r : Fin 4) :
      pairedBitFlip x (r, 0) = pairedBitFlip x (r, 2) ↔ x (r, 0) = x (r, 2) := by
    by_cases hr : r = 0
    · subst r
      simp [pairedBitFlip, Equiv.piCongrRight, Pi.map_apply]
    · simp [pairedBitFlip, Equiv.piCongrRight, Pi.map_apply, hr]
  have h₁ (r : Fin 4) :
      pairedBitFlip x (r, 1) = pairedBitFlip x (r, 3) ↔ x (r, 1) = x (r, 3) := by
    simp [pairedBitFlip, Equiv.piCongrRight, Pi.map_apply]
  rw [twoLayerOutput_apply, twoLayerOutput_apply]
  simp only [h₀, h₁]

private theorem phaseSign_flip (x : Configuration 4 2) :
    phaseSign (pairedBitFlip x) = -phaseSign x := by
  generalize hx : x (0, 0) = i
  fin_cases i <;> simp [phaseSign, pairedBitFlip, Equiv.piCongrRight, Pi.map_apply, hx]

private theorem twoLayerPhasePartner_flip (x : Configuration 4 2) :
    twoLayerPhasePartner (pairedBitFlip x) = -twoLayerPhasePartner x := by
  change phaseSign (pairedBitFlip x) * twoLayerOutput (pairedBitFlip x) =
    -(phaseSign x * twoLayerOutput x)
  rw [phaseSign_flip, twoLayerOutput_flip, neg_mul]

/-- Flipping the paired bits cancels the overlap sum exactly. -/
theorem twoLayerOutput_inner_phasePartner : inner ℂ twoLayerOutput twoLayerPhasePartner = 0 := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  change (∑ x, twoLayerPhasePartner x * star (twoLayerOutput x)) = 0
  have hs : (∑ x, twoLayerPhasePartner x * star (twoLayerOutput x)) =
      -(∑ x, twoLayerPhasePartner x * star (twoLayerOutput x)) := by
    calc
      _ = ∑ x, twoLayerPhasePartner (pairedBitFlip x) *
          star (twoLayerOutput (pairedBitFlip x)) := (Equiv.sum_comp pairedBitFlip _).symm
      _ = _ := by
        simp only [twoLayerPhasePartner_flip, twoLayerOutput_flip, neg_mul,
          Finset.sum_neg_distrib]
  apply add_self_eq_zero.mp
  calc
    _ = -(∑ x, twoLayerPhasePartner x * star (twoLayerOutput x)) +
        (∑ x, twoLayerPhasePartner x * star (twoLayerOutput x)) := congrArg (fun z => z + _) hs
    _ = 0 := neg_add_cancel _

/-- Every actual onsite/nearest-neighbor Hamiltonian has equal complex expectations
on the two vectors. No eigenvector, ground-state or gap premise is used here. -/
theorem twoLayerOutput_energy_eq_phasePartner {J : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he) :
    inner ℂ twoLayerOutput (asMap (Hamiltonian hv he) twoLayerOutput) =
      inner ℂ twoLayerPhasePartner (asMap (Hamiltonian hv he) twoLayerPhasePartner) := by
  simp only [EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Pi.star_apply,
    asMap_apply, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro x _
  apply Finset.sum_congr rfl
  intro y _
  change (Hamiltonian hv he x y * twoLayerOutput y) * star (twoLayerOutput x) =
    (Hamiltonian hv he x y * (phaseSign y * twoLayerOutput y)) *
      star (phaseSign x * twoLayerOutput x)
  by_cases hx : twoLayerOutput x = 0
  · simp [hx]
  by_cases hy : twoLayerOutput y = 0
  · simp [hy]
  have hxp := twoLayerOutput_support x hx
  have hyp := twoLayerOutput_support y hy
  by_cases hxy : x (0, 0) = y (0, 0)
  · by_cases hy₀ : y (0, 0) = 0 <;> simp [phaseSign, hxy, hy₀]
  · have hb : x (0, 2) ≠ y (0, 2) := by simpa only [← hxp, ← hyp] using hxy
    have hz := hlocal.apply_eq_zero_of_nonadjacent_changes
      (x := x) (y := y) (a := (0, 0)) (b := (0, 2)) (by decide)
      (by norm_num [ForwardAdjacent]) (by norm_num [ForwardAdjacent]) hxy hb
    simp [hz]

/-- The exact eigenvector equation and full-system gap already force Δ ≤ 0.
Ground-state uniqueness and a separate lower-energy premise are unnecessary. -/
theorem twoLayerOutput_gap_nonpos {J E₀ Δ : ℝ}
    {hv : Vertex 4 → Operator 4 2} {he : Edge 4 → Operator 4 2}
    (hlocal : IsGridHamiltonian J hv he)
    (heigen : asMap (Hamiltonian hv he) twoLayerOutput = (E₀ : ℂ) • twoLayerOutput)
    (hgap : FullSystemGap (Hamiltonian hv he) twoLayerOutput E₀ Δ) : Δ ≤ 0 := by
  have henergy : (inner ℂ twoLayerOutput (asMap (Hamiltonian hv he) twoLayerOutput)).re = E₀ := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, twoLayerOutput_norm]
    simp
  have heq := congrArg Complex.re (twoLayerOutput_energy_eq_phasePartner hlocal)
  have h := hgap twoLayerPhasePartner
  rw [twoLayerPhasePartner_norm, twoLayerOutput_inner_phasePartner, ← heq, henergy] at h
  simpa using h

/-- No positive-gapped grid-local model has this exact prepared vector
as its unique ground state. -/
theorem twoLayerOutput_no_positive_gap_local_ground :
    ¬ ∃ (J E₀ Δ : ℝ) (hv : Vertex 4 → Operator 4 2) (he : Edge 4 → Operator 4 2),
      0 < Δ ∧ IsGridHamiltonian J hv he ∧
      UniqueGround (Hamiltonian hv he) twoLayerOutput E₀ ∧
      FullSystemGap (Hamiltonian hv he) twoLayerOutput E₀ Δ := by
  rintro ⟨J, E₀, Δ, hv, he, hΔ, hlocal, hground, hgap⟩
  exact (not_lt_of_ge (twoLayerOutput_gap_nonpos hlocal hground.2.1 hgap)) hΔ

-- The local zero Hamiltonian inhabits the core premises at the zero-gap endpoint.
example : IsGridHamiltonian 1 (fun _ : Vertex 4 => (0 : Operator 4 2)) (fun _ => 0) ∧
    asMap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2)) (fun _ => 0))
      twoLayerOutput = (0 : ℂ) • twoLayerOutput ∧
    FullSystemGap (Hamiltonian (fun _ : Vertex 4 => (0 : Operator 4 2)) (fun _ => 0))
      twoLayerOutput 0 0 := by
  refine ⟨?_, ?_, ?_⟩
  · refine ⟨fun _ => ⟨SupportedOn.zero _, ?_⟩, fun _ => ⟨SupportedOn.zero _, ?_⟩, ?_⟩
    · norm_num [opNorm, asMap]
    · norm_num [opNorm, asMap]
    · simp [Hamiltonian]
  · simp [Hamiltonian, asMap]
  · intro ψ
    simp [Hamiltonian, asMap]

-- The vectors are distinct actual normalized states, not a vacuous orthogonal complement.
example : ‖twoLayerOutput‖ = 1 ∧ ‖twoLayerPhasePartner‖ = 1 ∧
    inner ℂ twoLayerOutput twoLayerPhasePartner = 0 ∧ twoLayerOutput ≠ twoLayerPhasePartner := by
  refine ⟨twoLayerOutput_norm, twoLayerPhasePartner_norm, twoLayerOutput_inner_phasePartner, ?_⟩
  intro h
  have hz := twoLayerOutput_inner_phasePartner
  rw [← h, inner_self_eq_norm_sq_to_K, twoLayerOutput_norm] at hz
  norm_num at hz

-- Dropping locality permits a global gap-one parent, with this partner as an actual excitation.
example : (parentHamiltonian twoLayerOutput).IsHermitian ∧
    UniqueGround (parentHamiltonian twoLayerOutput) twoLayerOutput 0 ∧
    FullSystemGap (parentHamiltonian twoLayerOutput) twoLayerOutput 0 1 ∧
    asMap (parentHamiltonian twoLayerOutput) twoLayerPhasePartner = twoLayerPhasePartner :=
  ⟨parentHamiltonian_isHermitian _, parentHamiltonian_uniqueGround _ twoLayerOutput_norm,
    parentHamiltonian_gap _,
    parentHamiltonian_apply_of_orthogonal _ _ twoLayerOutput_inner_phasePartner⟩

#check twoLayerOutput_eq_maximalCut
#check twoLayerOutput_gap_nonpos
assert_pure_kernel twoLayerOutput
assert_pure_kernel twoLayerOutput_eq_maximalCut
assert_pure_kernel twoLayerOutput_norm
assert_pure_kernel twoLayerPhasePartner
assert_pure_kernel twoLayerPhasePartner_norm
assert_pure_kernel twoLayerOutput_inner_phasePartner
assert_pure_kernel twoLayerOutput_energy_eq_phasePartner
assert_pure_kernel twoLayerOutput_gap_nonpos
assert_pure_kernel twoLayerOutput_no_positive_gap_local_ground
#print axioms twoLayerOutput_inner_phasePartner
#print axioms twoLayerOutput_energy_eq_phasePartner
#print axioms twoLayerOutput_no_positive_gap_local_ground
end PhysProof.GridAreaLaw
