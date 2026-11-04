import PhysProof.Targets.GridThreeBoxClusterGround

/-!
# Two-site energy indistinguishability of the actual cluster control

The actual cluster vector (0000 + 0011 + 1100 - 1111)/2 has the normalized
orthogonal partner (0000 + 0011 - 1100 + 1111)/2, in F,G,H,K order. Every
operator supported on at most two sites has equal complex expectation in the
two vectors. This statement allows arbitrary complex operators, not only
Hermitian terms or nearest-neighbor pairs.

Consequently an onsite/edge Hamiltonian having this exact cluster eigenvector
cannot satisfy a positive full-system gap inequality. More strongly, it cannot
have this vector as a unique ground ray: its genuine global lower-energy bound
makes the shifted Hermitian matrix positive semidefinite, and the partner's
zero excess energy forces it into the same eigenspace. The accepted three-site
parent remains a unique-ground model with gap lower bound one. These are finite
support obstructions, with no general area-law or approximate-state claim.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)

private theorem configuration_injective : Function.Injective c := by decide

private theorem basis_inner (i j : Fin 4) :
    inner ℂ (b i) (b j) = if i = j then 1 else 0 := by
  simp [b, productGround, EuclideanSpace.inner_single_left, PiLp.single_apply,
    configuration_injective.eq_iff]

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

/-- Flip the logical F/G bit's phase in the actual four-branch cluster vector. -/
def threeBoxClusterPartner : State 3 2 :=
  (1 / 2 : ℂ) • (b 0 + b 1 - b 2 + b 3)

/-- The partner is an actual normalized vector orthogonal to the cluster state. -/
theorem threeBoxClusterPartner_norm_orthogonal :
    ‖threeBoxClusterPartner‖ = 1 ∧
      inner ℂ threeBoxClusterState threeBoxClusterPartner = 0 := by
  have hself : inner ℂ threeBoxClusterPartner threeBoxClusterPartner = 1 := by
    simp only [threeBoxClusterPartner, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_inner]
    norm_num [map_ofNat]
  refine ⟨?_, ?_⟩
  · have hs := congrArg Complex.re hself
    rw [inner_self_eq_norm_sq_to_K] at hs
    change ((‖threeBoxClusterPartner‖ : ℂ) ^ 2).re = 1 at hs
    norm_cast at hs
    nlinarith [norm_nonneg threeBoxClusterPartner]
  · rw [cluster_superposition, threeBoxClusterPartner]
    simp only [inner_smul_left, inner_smul_right, inner_add_left, inner_add_right,
      inner_sub_left, inner_sub_right, basis_inner]
    norm_num

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply,
    PiLp.single_apply]

private theorem entry_zero {T : Operator 3 2} {S : Finset (Vertex 3)}
    (hT : SupportedOn T S) (v : Vertex 3) (hv : v ∉ S)
    (i j : Fin 4) (hij : c i v ≠ c j v) : T (c i) (c j) = 0 := by
  obtain ⟨a, rfl⟩ := hT
  apply ite_eq_right
  intro hext
  exact hij (hext v hv)

private theorem pair_entry_eq {T : Operator 3 2}
    (hT : SupportedOn T {(1, 2), (1, 1)}) :
    T (c 0) (c 2) = T (c 1) (c 3) ∧
      T (c 2) (c 0) = T (c 3) (c 1) := by
  obtain ⟨a, rfl⟩ := hT
  have h02 : ∀ v, v ∉ ({(1, 2), (1, 1)} : Finset (Vertex 3)) → c 0 v = c 2 v := by decide
  have h13 : ∀ v, v ∉ ({(1, 2), (1, 1)} : Finset (Vertex 3)) → c 1 v = c 3 v := by decide
  have h01 : (fun v : {v // v ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3))} => c 0 v.val) =
      (fun v => c 1 v.val) := by decide
  have h23 : (fun v : {v // v ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3))} => c 2 v.val) =
      (fun v => c 3 v.val) := by decide
  constructor <;> simp only [liftLocal, ite_eq_left h02, ite_eq_left h13,
    ite_eq_left (fun v hv => (h02 v hv).symm), ite_eq_left (fun v hv => (h13 v hv).symm), h01, h23]

private theorem cross_entries_zero {T : Operator 3 2} {S : Finset (Vertex 3)}
    (hT : SupportedOn T S) (hS : S.card ≤ 2) :
    T (c 0) (c 2) - T (c 0) (c 3) + T (c 1) (c 2) - T (c 1) (c 3) +
      T (c 2) (c 0) + T (c 2) (c 1) - T (c 3) (c 0) - T (c 3) (c 1) = 0 := by
  by_cases hF : (1, 2) ∈ S
  · by_cases hG : (1, 1) ∈ S
    · have hsub : ({(1, 2), (1, 1)} : Finset (Vertex 3)) ⊆ S := by
        simpa only [Finset.insert_subset_iff, Finset.singleton_subset_iff] using And.intro hF hG
      have hEq : S = {(1, 2), (1, 1)} :=
        (Finset.eq_of_subset_of_card_le hsub (by simpa using hS)).symm
      subst S
      obtain ⟨h02, h20⟩ := pair_entry_eq hT
      have hz := entry_zero hT (0, 1) (by decide)
      rw [hz 0 3 (by decide), hz 1 2 (by decide), hz 2 1 (by decide),
        hz 3 0 (by decide), h02, h20]
      ring
    · have hz := entry_zero hT (1, 1) hG
      rw [hz 0 2 (by decide), hz 0 3 (by decide), hz 1 2 (by decide), hz 1 3 (by decide),
        hz 2 0 (by decide), hz 2 1 (by decide), hz 3 0 (by decide), hz 3 1 (by decide)]
      ring
  · have hz := entry_zero hT (1, 2) hF
    rw [hz 0 2 (by decide), hz 0 3 (by decide), hz 1 2 (by decide), hz 1 3 (by decide),
      hz 2 0 (by decide), hz 2 1 (by decide), hz 3 0 (by decide), hz 3 1 (by decide)]
    ring

/-- Every at-most-two-site operator has exactly the same complex expectation.
Neither Hermiticity nor a term-norm bound is assumed. -/
theorem threeBoxCluster_supported_energy_eq {T : Operator 3 2} {S : Finset (Vertex 3)}
    (hT : SupportedOn T S) (hS : S.card ≤ 2) :
    inner ℂ threeBoxClusterState (asMap T threeBoxClusterState) =
      inner ℂ threeBoxClusterPartner (asMap T threeBoxClusterPartner) := by
  have hc := cross_entries_zero hT hS
  rw [cluster_superposition, threeBoxClusterPartner]
  simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
    inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy]
  norm_num only [map_div₀, map_one, map_ofNat]
  linear_combination (1 / 2 : ℂ) * hc

/-- Onsite/edge sums inherit the actual two-site complex expectation equality. -/
theorem threeBoxCluster_local_energy_eq {J : ℝ}
    {hv : Vertex 3 → Operator 3 2} {he : Edge 3 → Operator 3 2}
    (hlocal : IsGridHamiltonian J hv he) :
    inner ℂ threeBoxClusterState (asMap (Hamiltonian hv he) threeBoxClusterState) =
      inner ℂ threeBoxClusterPartner (asMap (Hamiltonian hv he) threeBoxClusterPartner) := by
  simp only [Hamiltonian, asMap, map_add, map_sum, add_apply,
    sum_apply, inner_add_right, inner_sum]
  congr 1
  · apply Finset.sum_congr rfl
    intro v _
    exact threeBoxCluster_supported_energy_eq (hlocal.1 v).1 (by simp)
  · apply Finset.sum_congr rfl
    intro e _
    exact threeBoxCluster_supported_energy_eq (hlocal.2.1 e).1
      (show (EdgeSites e).card ≤ 2 from Finset.card_le_two)

/-- The actual local eigenvector and full-system gap inequality force Δ ≤ 0. -/
theorem threeBoxCluster_local_gap_nonpos {J E₀ Δ : ℝ}
    {hv : Vertex 3 → Operator 3 2} {he : Edge 3 → Operator 3 2}
    (hlocal : IsGridHamiltonian J hv he)
    (heigen : asMap (Hamiltonian hv he) threeBoxClusterState =
      (E₀ : ℂ) • threeBoxClusterState)
    (hgap : FullSystemGap (Hamiltonian hv he) threeBoxClusterState E₀ Δ) : Δ ≤ 0 := by
  have henergy : (inner ℂ threeBoxClusterState
      (asMap (Hamiltonian hv he) threeBoxClusterState)).re = E₀ := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, threeBoxClusterState_norm]
    simp
  have h := hgap threeBoxClusterPartner
  rw [threeBoxClusterPartner_norm_orthogonal.1, threeBoxClusterPartner_norm_orthogonal.2,
    ← threeBoxCluster_local_energy_eq hlocal, henergy] at h
  simpa using h

private theorem minimizing_vector_eigen {L q : ℕ} (H : Operator L q) (E : ℝ)
    (hH : H.IsHermitian)
    (hlower : ∀ ψ : State L q, E * ‖ψ‖ ^ 2 ≤ (inner ℂ ψ (asMap H ψ)).re)
    (ψ : State L q) (heq : (inner ℂ ψ (asMap H ψ)).re = E * ‖ψ‖ ^ 2) :
    asMap H ψ = (E : ℂ) • ψ := by
  classical
  let K : Operator L q := H - (E : ℂ) • 1
  have hk : K.IsHermitian := hH.sub (Matrix.isHermitian_one.smul (by simp [IsSelfAdjoint]))
  have hsym : (asMap K).toLinearMap.IsSymmetric := by
    simpa only [asMap, Matrix.coe_toEuclideanCLM_eq_toEuclideanLin] using
      (Matrix.isSymmetric_toEuclideanLin_iff.mpr hk)
  have happ (v : State L q) : asMap K v = asMap H v - (E : ℂ) • v := by
    apply WithLp.ofLp_injective
    change K *ᵥ v.ofLp = H *ᵥ v.ofLp - (E : ℂ) • v.ofLp
    simp [K, Matrix.sub_mulVec, Matrix.smul_mulVec]
  have henergy (v : State L q) :
      (inner ℂ v (asMap K v)).re = (inner ℂ v (asMap H v)).re - E * ‖v‖ ^ 2 := by
    rw [happ, inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K]
    change (inner ℂ v (asMap H v)).re - ((E : ℂ) * (‖v‖ : ℂ) ^ 2).re = _
    norm_cast
  have hmatrix (x : Configuration L q → ℂ) :
      star x ⬝ᵥ (K *ᵥ x) = inner ℂ (WithLp.toLp 2 x) (asMap K (WithLp.toLp 2 x)) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, asMap, Matrix.ofLp_toEuclideanCLM]
    exact dotProduct_comm _ _
  have hpos : K.PosSemidef := by
    apply Matrix.PosSemidef.of_dotProduct_mulVec_nonneg hk
    intro x
    rw [hmatrix, Complex.nonneg_iff]
    refine ⟨?_, (hsym.im_inner_self_apply _).symm⟩
    rw [henergy]
    exact sub_nonneg.mpr (hlower _)
  have hz : inner ℂ ψ (asMap K ψ) = 0 := by
    apply Complex.ext
    · simp [henergy, heq]
    · exact hsym.im_inner_self_apply ψ
  have hz' : K *ᵥ ψ.ofLp = 0 := hpos.dotProduct_mulVec_zero_iff.mp (by
    rw [hmatrix]
    simpa using hz)
  have hzmap : asMap K ψ = 0 := by
    apply WithLp.ofLp_injective
    simpa only [asMap, Matrix.ofLp_toEuclideanCLM, WithLp.ofLp_zero] using hz'
  exact sub_eq_zero.mp ((happ ψ).symm.trans hzmap)

/-- No positive gap assumption is needed: the actual cluster state is never
a unique ground ray of an onsite/nearest-neighbor Hamiltonian. -/
theorem threeBoxCluster_not_uniqueGround {J E₀ : ℝ}
    {hv : Vertex 3 → Operator 3 2} {he : Edge 3 → Operator 3 2}
    (hlocal : IsGridHamiltonian J hv he) :
    ¬ UniqueGround (Hamiltonian hv he) threeBoxClusterState E₀ := by
  intro hg
  have henergy : (inner ℂ threeBoxClusterState
      (asMap (Hamiltonian hv he) threeBoxClusterState)).re = E₀ := by
    rw [hg.2.1, inner_smul_right, inner_self_eq_norm_sq_to_K, hg.1]
    simp
  have hp := minimizing_vector_eigen (Hamiltonian hv he) E₀ hlocal.2.2 hg.2.2.1
    threeBoxClusterPartner (by
      rw [← threeBoxCluster_local_energy_eq hlocal, henergy,
        threeBoxClusterPartner_norm_orthogonal.1]
      simp)
  obtain ⟨θ, hθ⟩ := hg.2.2.2 _ threeBoxClusterPartner_norm_orthogonal.1 hp
  have ho := threeBoxClusterPartner_norm_orthogonal.2
  rw [hθ, inner_smul_right, inner_self_eq_norm_sq_to_K, hg.1] at ho
  have hz : phase θ = 0 := by simpa using ho
  have hn := threeBoxClusterPartner_norm_orthogonal.1
  rw [hθ, hz, zero_smul, norm_zero] at hn
  norm_num at hn

-- Zero energy and zero gap remain possible for this actual eigenvector.
example : IsGridHamiltonian 0 (fun _ : Vertex 3 => (0 : Operator 3 2)) (fun _ => 0) ∧
    asMap (Hamiltonian (fun _ : Vertex 3 => (0 : Operator 3 2)) (fun _ => 0))
      threeBoxClusterState = 0 ∧
    FullSystemGap (Hamiltonian (fun _ : Vertex 3 => (0 : Operator 3 2)) (fun _ => 0))
      threeBoxClusterState 0 0 := by
  refine ⟨⟨fun v => ⟨⟨0, liftLocal_zero _ |>.symm⟩, by simp [opNorm, asMap]⟩,
    fun e => ⟨⟨0, liftLocal_zero _ |>.symm⟩, by simp [opNorm, asMap]⟩,
    by simp [Hamiltonian]⟩, ?_, ?_⟩
  · simp [Hamiltonian, asMap]
  · intro ψ
    simp [Hamiltonian, asMap]

-- The earned three-site parent shows why the two-site restriction matters.
example : UniqueGround threeBoxClusterGroundHamiltonian threeBoxClusterState 0 ∧
    FullSystemGap threeBoxClusterGroundHamiltonian threeBoxClusterState 0 1 :=
  threeBoxClusterGround_ground_gap.2

-- In particular that accepted parent has no onsite/edge decomposition at any J.
example : ¬ ∃ (J : ℝ) (hv : Vertex 3 → Operator 3 2) (he : Edge 3 → Operator 3 2),
    IsGridHamiltonian J hv he ∧ Hamiltonian hv he = threeBoxClusterGroundHamiltonian := by
  rintro ⟨J, hv, he, hl, hH⟩
  exact threeBoxCluster_not_uniqueGround hl (hH.symm ▸ threeBoxClusterGround_ground_gap.2.1)

#check threeBoxClusterPartner
#check threeBoxClusterPartner_norm_orthogonal
#check threeBoxCluster_supported_energy_eq
#check threeBoxCluster_local_energy_eq
#check threeBoxCluster_local_gap_nonpos
#check threeBoxCluster_not_uniqueGround
assert_pure_kernel threeBoxClusterPartner
assert_pure_kernel threeBoxClusterPartner_norm_orthogonal
assert_pure_kernel threeBoxCluster_supported_energy_eq
assert_pure_kernel threeBoxCluster_local_energy_eq
assert_pure_kernel threeBoxCluster_local_gap_nonpos
assert_pure_kernel threeBoxCluster_not_uniqueGround
#print axioms threeBoxCluster_supported_energy_eq
#print axioms threeBoxCluster_local_gap_nonpos
#print axioms threeBoxCluster_not_uniqueGround
end PhysProof.GridAreaLaw
