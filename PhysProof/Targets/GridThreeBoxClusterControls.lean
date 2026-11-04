import PhysProof.Targets.GridThreeBoxGHZControls

/-!
# A four-site phase-entangled control with negative tripartite information

In party order F,G,H,K the actual vector is
(0000 + 0011 + 1100 - 1111)/2, with active sites (1,2),(1,1),(0,1),(0,0)
and all spectator bits zero. Earned finite-column isometries identify its
actual reduced states with embedded uniform states of dimension two or four.
The seven entropies give I₃(F:G:H) = -log 2, complementing the positive GHZ
and zero two-Bell controls on the same nonempty four-region partition.

This is an explicit vector and marginal calculation. No circuit preparation,
local Hamiltonian, spectral gap, general bound or sharpness claim is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState QuantumDarwinism.FiniteQuantumPOVMInformation

private def bitA (i : Fin 4) : Fin 2 := ((finProdFinEquiv (m := 2) (n := 2)).symm i).1
private def bitB (i : Fin 4) : Fin 2 := ((finProdFinEquiv (m := 2) (n := 2)).symm i).2

/-- The four computational branches, with one repeated bit in each active pair. -/
def threeBoxClusterConfiguration (i : Fin 4) : Configuration 3 2 := fun v =>
  if v = (1, 2) ∨ v = (1, 1) then bitA i
  else if v = (0, 1) ∨ v = (0, 0) then bitB i else 0

private def amplitude (i : Fin 4) : ℂ := if i = 3 then -(1 / 2) else 1 / 2

private def columns {α ι : Type*} [DecidableEq α] (f : ι → α) : Matrix α ι ℂ :=
  fun x i => if x = f i then 1 else 0

private theorem columns_isometry {α ι : Type*} [Fintype α] [DecidableEq α]
    [DecidableEq ι] (f : ι → α) (hf : Function.Injective f) :
    (columns f)ᴴ * columns f = 1 := by
  ext i j
  simp [columns, Matrix.mul_apply, Matrix.conjTranspose_apply, hf.eq_iff,
    Matrix.one_apply, eq_comm]

private theorem columns_comp {α ι κ : Type*} [Fintype ι] [DecidableEq α]
    [DecidableEq ι] (f : ι → α) (g : κ → ι) :
    columns f * columns g = columns (f ∘ g) := by
  ext x j
  simp [columns, Matrix.mul_apply, mul_ite]

private theorem configuration_injective : Function.Injective threeBoxClusterConfiguration := by
  intro i j h
  apply (finProdFinEquiv (m := 2) (n := 2)).symm.injective
  apply Prod.ext
  · simpa [threeBoxClusterConfiguration, bitA] using congrFun h (1, 2)
  · simpa [threeBoxClusterConfiguration, bitB] using congrFun h (0, 1)

/-- The signed four-branch superposition as an actual grid vector. -/
def threeBoxClusterState : State 3 2 :=
  Matrix.toEuclideanLin (columns threeBoxClusterConfiguration) (WithLp.toLp 2 amplitude)

private theorem state_apply (x : Configuration 3 2) :
    threeBoxClusterState x = ∑ i : Fin 4,
      amplitude i * (if x = threeBoxClusterConfiguration i then (1 : ℂ) else 0) := by
  change (∑ i : Fin 4, columns threeBoxClusterConfiguration x i * amplitude i) = _
  apply Finset.sum_congr rfl
  intro i _
  exact mul_comm _ _

/-- The four amplitudes have squared norm one, and the actual columns are orthonormal. -/
theorem threeBoxClusterState_norm : ‖threeBoxClusterState‖ = 1 := by
  rw [threeBoxClusterState, Matrix.isometry_preserves_norm _
    (columns_isometry _ configuration_injective)]
  have hs : ‖(WithLp.toLp 2 amplitude : EuclideanSpace ℂ (Fin 4))‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq]
    norm_num [Fin.sum_univ_four, amplitude]
  nlinarith [norm_nonneg (WithLp.toLp 2 amplitude : EuclideanSpace ℂ (Fin 4))]

private def regionBranch (A : Finset (Vertex 3)) (i : Fin 4) : RegionConfiguration 2 A :=
  fun v => threeBoxClusterConfiguration i v.val

private def firstBranch (A : Finset (Vertex 3)) (a : Fin 2) : RegionConfiguration 2 A :=
  regionBranch A ((finProdFinEquiv (m := 2) (n := 2)) (a, 0))

private def secondBranch (A : Finset (Vertex 3)) (b : Fin 2) : RegionConfiguration 2 A :=
  regionBranch A ((finProdFinEquiv (m := 2) (n := 2)) (0, b))

private theorem branch_eq_bits (A : Finset (Vertex 3)) (i j : Fin 4)
    (h : regionBranch A i = regionBranch A j)
    (ha : (1, 2) ∈ A ∨ (1, 1) ∈ A) (hb : (0, 1) ∈ A ∨ (0, 0) ∈ A) : i = j := by
  apply (finProdFinEquiv (m := 2) (n := 2)).symm.injective
  apply Prod.ext
  · rcases ha with ha | ha
    · simpa [regionBranch, threeBoxClusterConfiguration, bitA] using congrFun h ⟨(1, 2), ha⟩
    · simpa [regionBranch, threeBoxClusterConfiguration, bitA] using congrFun h ⟨(1, 1), ha⟩
  · rcases hb with hb | hb
    · simpa [regionBranch, threeBoxClusterConfiguration, bitB] using congrFun h ⟨(0, 1), hb⟩
    · simpa [regionBranch, threeBoxClusterConfiguration, bitB] using congrFun h ⟨(0, 0), hb⟩

private theorem firstBranch_injective (A : Finset (Vertex 3))
    (ha : (1, 2) ∈ A ∨ (1, 1) ∈ A) : Function.Injective (firstBranch A) := by
  intro i j h
  rcases ha with ha | ha
  · simpa [firstBranch, regionBranch, threeBoxClusterConfiguration, bitA] using
      congrFun h ⟨(1, 2), ha⟩
  · simpa [firstBranch, regionBranch, threeBoxClusterConfiguration, bitA] using
      congrFun h ⟨(1, 1), ha⟩

private theorem secondBranch_injective (A : Finset (Vertex 3))
    (hb : (0, 1) ∈ A ∨ (0, 0) ∈ A) : Function.Injective (secondBranch A) := by
  intro i j h
  rcases hb with hb | hb
  · simpa [secondBranch, regionBranch, threeBoxClusterConfiguration, bitB] using
      congrFun h ⟨(0, 1), hb⟩
  · simpa [secondBranch, regionBranch, threeBoxClusterConfiguration, bitB] using
      congrFun h ⟨(0, 0), hb⟩

private theorem coefficient_factorization (A : Finset (Vertex 3)) :
    coefficientMatrix threeBoxClusterState A =
      columns (regionBranch A) * Matrix.diagonal amplitude * (columns (regionBranch Aᶜ))ᴴ := by
  ext x z
  have hj (i : Fin 4) : joinConfigurations A x z = threeBoxClusterConfiguration i ↔
      x = regionBranch A i ∧ z = regionBranch Aᶜ i := by
    change configurationEquiv A (x, z) = threeBoxClusterConfiguration i ↔ _
    rw [← (configurationEquiv A).eq_symm_apply]
    exact ⟨fun h => ⟨congrArg Prod.fst h, congrArg Prod.snd h⟩,
      fun h => Prod.ext h.1 h.2⟩
  change threeBoxClusterState (joinConfigurations A x z) = _
  rw [state_apply]
  rw [Matrix.mul_apply]
  simp only [Matrix.mul_diagonal, Matrix.conjTranspose_apply, hj]
  apply Finset.sum_congr rfl
  intro i _
  by_cases hx : x = regionBranch A i <;> by_cases hz : z = regionBranch Aᶜ i <;>
    simp [columns, hx, hz]

private def smallCoefficient {n m : ℕ} (l : Fin 4 → Fin n) (r : Fin 4 → Fin m) :
    Matrix (Fin n) (Fin m) ℂ := columns l * Matrix.diagonal amplitude * (columns r)ᴴ

private theorem compressed_coefficient {n m : ℕ} (A : Finset (Vertex 3))
    (f : Fin n → RegionConfiguration 2 A) (g : Fin m → RegionConfiguration 2 Aᶜ)
    (l : Fin 4 → Fin n) (r : Fin 4 → Fin m)
    (hf : ∀ i, regionBranch A i = f (l i))
    (hg : ∀ i, regionBranch Aᶜ i = g (r i)) :
    coefficientMatrix threeBoxClusterState A = columns f * smallCoefficient l r * (columns g)ᴴ := by
  have hfl : columns (regionBranch A) = columns f * columns l := by
    rw [columns_comp]
    congr 1
    funext i
    exact hf i
  have hgr : columns (regionBranch Aᶜ) = columns g * columns r := by
    rw [columns_comp]
    congr 1
    funext i
    exact hg i
  rw [coefficient_factorization, hfl, hgr, Matrix.conjTranspose_mul]
  simp only [smallCoefficient, Matrix.mul_assoc]

private theorem uniform_matrix (n : ℕ) [NeZero n] :
    (MState.uniform : MState (Fin n)).m =
      (1 / n : ℂ) • (1 : Matrix (Fin n) (Fin n) ℂ) := by
  ext i j
  by_cases h : i = j <;>
    simp [MState.uniform, MState.ofClassical, MState.m, HermitianMat.diagonal,
      ProbDistribution.uniform_def, h]

private theorem small_gram_first :
    smallCoefficient bitA id * (smallCoefficient bitA id)ᴴ =
      (MState.uniform : MState (Fin 2)).m := by
  rw [uniform_matrix]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [smallCoefficient, columns, amplitude, bitA, bitB, Fin.divNat, Fin.modNat,
      Matrix.mul_apply,
      Matrix.mul_diagonal, Matrix.conjTranspose_apply, Matrix.diagonal_apply,
      Matrix.one_apply, map_ofNat, Fin.sum_univ_two, Fin.sum_univ_four]

private theorem small_gram_second :
    smallCoefficient bitB id * (smallCoefficient bitB id)ᴴ =
      (MState.uniform : MState (Fin 2)).m := by
  rw [uniform_matrix]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [smallCoefficient, columns, amplitude, bitA, bitB, Fin.divNat, Fin.modNat,
      Matrix.mul_apply,
      Matrix.mul_diagonal, Matrix.conjTranspose_apply, Matrix.diagonal_apply,
      Matrix.one_apply, map_ofNat, Fin.sum_univ_two, Fin.sum_univ_four]

private theorem small_gram_pair :
    smallCoefficient bitA bitB * (smallCoefficient bitA bitB)ᴴ =
      (MState.uniform : MState (Fin 2)).m := by
  rw [uniform_matrix]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [smallCoefficient, columns, amplitude, bitA, bitB, Fin.divNat, Fin.modNat,
      Matrix.mul_apply,
      Matrix.mul_diagonal, Matrix.conjTranspose_apply, Matrix.diagonal_apply,
      Matrix.one_apply, map_ofNat, Fin.sum_univ_two, Fin.sum_univ_four]

private theorem small_gram_cross :
    smallCoefficient id id * (smallCoefficient id id)ᴴ =
      (MState.uniform : MState (Fin 4)).m := by
  rw [uniform_matrix]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [smallCoefficient, columns, amplitude, Matrix.mul_apply,
      Matrix.mul_diagonal, Matrix.conjTranspose_apply, Matrix.diagonal_apply,
      Matrix.one_apply, map_ofNat, Fin.sum_univ_four]

private def UniformReduction (A : Finset (Vertex 3)) (n : ℕ) [NeZero n] : Prop :=
  ∃ V : Matrix (RegionConfiguration 2 A) (Fin n) ℂ,
    ∃ hV : Vᴴ * V = 1,
      reducedMState threeBoxClusterState threeBoxClusterState_norm A =
        embedState V hV (MState.uniform : MState (Fin n))

private theorem reduction_of_small {n m : ℕ} [NeZero n] (A : Finset (Vertex 3))
    (f : Fin n → RegionConfiguration 2 A) (g : Fin m → RegionConfiguration 2 Aᶜ)
    (l : Fin 4 → Fin n) (r : Fin 4 → Fin m)
    (hfi : Function.Injective f) (hgi : Function.Injective g)
    (hf : ∀ i, regionBranch A i = f (l i))
    (hg : ∀ i, regionBranch Aᶜ i = g (r i))
    (hsmall : smallCoefficient l r * (smallCoefficient l r)ᴴ =
      (MState.uniform : MState (Fin n)).m) : UniformReduction A n := by
  refine ⟨columns f, columns_isometry f hfi, ?_⟩
  apply MState.ext_m
  change coefficientMatrix threeBoxClusterState A * (coefficientMatrix threeBoxClusterState A)ᴴ = _
  rw [compressed_coefficient A f g l r hf hg, Matrix.conjTranspose_mul,
    Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
  change columns f * smallCoefficient l r * (columns g)ᴴ *
    (columns g * ((smallCoefficient l r)ᴴ * (columns f)ᴴ)) =
      columns f * (MState.uniform : MState (Fin n)).m * (columns f)ᴴ
  calc
    _ = columns f * smallCoefficient l r * ((columns g)ᴴ * columns g) *
        (smallCoefficient l r)ᴴ * (columns f)ᴴ := by simp only [Matrix.mul_assoc]
    _ = columns f * (smallCoefficient l r * (smallCoefficient l r)ᴴ) *
        (columns f)ᴴ := by
      rw [columns_isometry g hgi, Matrix.mul_one]
      simp only [Matrix.mul_assoc]
    _ = _ := by rw [hsmall]

private theorem restrict_first (A : Finset (Vertex 3))
    (hb : (0, 1) ∉ A ∧ (0, 0) ∉ A) (i : Fin 4) :
    regionBranch A i = firstBranch A (bitA i) := by
  funext ⟨v, hv⟩
  have h₁ : v ≠ (0, 1) := fun h => hb.1 (h ▸ hv)
  have h₀ : v ≠ (0, 0) := fun h => hb.2 (h ▸ hv)
  simp [regionBranch, firstBranch, threeBoxClusterConfiguration, bitA, h₁, h₀]

private theorem restrict_second (A : Finset (Vertex 3))
    (ha : (1, 2) ∉ A ∧ (1, 1) ∉ A) (i : Fin 4) :
    regionBranch A i = secondBranch A (bitB i) := by
  funext ⟨v, hv⟩
  have h₂ : v ≠ (1, 2) := fun h => ha.1 (h ▸ hv)
  have h₁ : v ≠ (1, 1) := fun h => ha.2 (h ▸ hv)
  simp [regionBranch, secondBranch, threeBoxClusterConfiguration, bitB, h₂, h₁]

private theorem reduction_first (A : Finset (Vertex 3))
    (ha : (1, 2) ∈ A ∨ (1, 1) ∈ A) (hb : (0, 1) ∉ A ∧ (0, 0) ∉ A)
    (hca : (1, 2) ∈ Aᶜ ∨ (1, 1) ∈ Aᶜ)
    (hcb : (0, 1) ∈ Aᶜ ∨ (0, 0) ∈ Aᶜ) : UniformReduction A 2 :=
  reduction_of_small A (firstBranch A) (regionBranch Aᶜ) bitA id
    (firstBranch_injective A ha) (fun i j h => branch_eq_bits Aᶜ i j h hca hcb)
    (restrict_first A hb) (fun _ => rfl) small_gram_first

private theorem reduction_second (A : Finset (Vertex 3))
    (hb : (0, 1) ∈ A ∨ (0, 0) ∈ A) (ha : (1, 2) ∉ A ∧ (1, 1) ∉ A)
    (hca : (1, 2) ∈ Aᶜ ∨ (1, 1) ∈ Aᶜ)
    (hcb : (0, 1) ∈ Aᶜ ∨ (0, 0) ∈ Aᶜ) : UniformReduction A 2 :=
  reduction_of_small A (secondBranch A) (regionBranch Aᶜ) bitB id
    (secondBranch_injective A hb) (fun i j h => branch_eq_bits Aᶜ i j h hca hcb)
    (restrict_second A ha) (fun _ => rfl) small_gram_second

private theorem reduction_FG : UniformReduction (threeBoxBellF ∪ threeBoxBellG) 2 := by
  apply reduction_of_small _ (firstBranch _) (secondBranch _) bitA bitB
  · exact firstBranch_injective _ (by decide)
  · exact secondBranch_injective _ (by decide)
  · exact restrict_first _ (by decide)
  · exact restrict_second _ (by decide)
  · exact small_gram_pair

private theorem reduction_cross (A : Finset (Vertex 3))
    (ha : (1, 2) ∈ A ∨ (1, 1) ∈ A) (hb : (0, 1) ∈ A ∨ (0, 0) ∈ A)
    (hca : (1, 2) ∈ Aᶜ ∨ (1, 1) ∈ Aᶜ)
    (hcb : (0, 1) ∈ Aᶜ ∨ (0, 0) ∈ Aᶜ) : UniformReduction A 4 :=
  reduction_of_small A (regionBranch A) (regionBranch Aᶜ) id id
    (fun i j h => branch_eq_bits A i j h ha hb)
    (fun i j h => branch_eq_bits Aᶜ i j h hca hcb)
    (fun _ => rfl) (fun _ => rfl) small_gram_cross

/-- Each single party and the FG pair has an actual embedded uniform-qubit marginal. -/
theorem threeBoxCluster_reduced_two (A : Finset (Vertex 3))
    (hA : A = threeBoxBellF ∨ A = threeBoxBellG ∨ A = threeBoxBellH ∨
      A = threeBoxBellK ∨ A = threeBoxBellF ∪ threeBoxBellG) :
    ∃ V : Matrix (RegionConfiguration 2 A) (Fin 2) ℂ,
      ∃ hV : Vᴴ * V = 1,
        reducedMState threeBoxClusterState threeBoxClusterState_norm A =
          embedState V hV (MState.uniform : MState (Fin 2)) := by
  change UniformReduction A 2
  rcases hA with rfl | rfl | rfl | rfl | rfl
  · exact reduction_first _ (by decide) (by decide) (by decide) (by decide)
  · exact reduction_first _ (by decide) (by decide) (by decide) (by decide)
  · exact reduction_second _ (by decide) (by decide) (by decide) (by decide)
  · exact reduction_second _ (by decide) (by decide) (by decide) (by decide)
  · exact reduction_FG

/-- The FH and GH pairs have actual embedded uniform four-dimensional marginals. -/
theorem threeBoxCluster_reduced_four (A : Finset (Vertex 3))
    (hA : A = threeBoxBellF ∪ threeBoxBellH ∨ A = threeBoxBellG ∪ threeBoxBellH) :
    ∃ V : Matrix (RegionConfiguration 2 A) (Fin 4) ℂ,
      ∃ hV : Vᴴ * V = 1,
        reducedMState threeBoxClusterState threeBoxClusterState_norm A =
          embedState V hV (MState.uniform : MState (Fin 4)) := by
  change UniformReduction A 4
  rcases hA with rfl | rfl <;>
    exact reduction_cross _ (by decide) (by decide) (by decide) (by decide)

private theorem entropy_of_uniform (A : Finset (Vertex 3)) (n : ℕ) [NeZero n]
    (h : UniformReduction A n) : vonNeumannEntropy threeBoxClusterState A = Real.log n := by
  obtain ⟨V, hV, hρ⟩ := h
  rw [vonNeumannEntropy_eq_library _ threeBoxClusterState_norm, hρ, embedState_entropy,
    MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ]
  simp

private theorem entropy_two (A : Finset (Vertex 3))
    (hA : A = threeBoxBellF ∨ A = threeBoxBellG ∨ A = threeBoxBellH ∨
      A = threeBoxBellK ∨ A = threeBoxBellF ∪ threeBoxBellG) :
    vonNeumannEntropy threeBoxClusterState A = Real.log 2 :=
  entropy_of_uniform A 2 (threeBoxCluster_reduced_two A hA)

private theorem entropy_four (A : Finset (Vertex 3))
    (hA : A = threeBoxBellF ∪ threeBoxBellH ∨ A = threeBoxBellG ∪ threeBoxBellH) :
    vonNeumannEntropy threeBoxClusterState A = 2 * Real.log 2 := by
  rw [entropy_of_uniform A 4 (threeBoxCluster_reduced_four A hA)]
  have h := Real.log_pow (2 : ℝ) 2
  norm_num at h ⊢
  exact h

/-- The seven actual entropies are (1,1,1,1,2,2,1) times log two.
The triple entropy is obtained from its genuine complementary K marginal. -/
theorem threeBoxCluster_entropies :
    vonNeumannEntropy threeBoxClusterState threeBoxBellF = Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState threeBoxBellG = Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState threeBoxBellH = Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState (threeBoxBellF ∪ threeBoxBellG) = Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState (threeBoxBellF ∪ threeBoxBellH) = 2 * Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState (threeBoxBellG ∪ threeBoxBellH) = 2 * Real.log 2 ∧
    vonNeumannEntropy threeBoxClusterState (threeBoxBellF ∪ threeBoxBellG ∪ threeBoxBellH) =
      Real.log 2 := by
  refine ⟨entropy_two _ (by tauto), entropy_two _ (by tauto), entropy_two _ (by tauto),
    entropy_two _ (by tauto), entropy_four _ (by tauto), entropy_four _ (by tauto), ?_⟩
  have h := entropy_two threeBoxBellK (by tauto)
  rw [threeBoxBellK, ← Finset.union_assoc,
    vonNeumannEntropy_compl _ threeBoxClusterState_norm] at h
  exact h

/-- The actual phase-entangled state has tripartite information minus log two. -/
theorem threeBoxCluster_tripartiteInformation :
    tripartiteInformation threeBoxClusterState threeBoxBellF threeBoxBellG threeBoxBellH =
      -Real.log 2 := by
  obtain ⟨hF, hG, hH, hFG, hFH, hGH, hFGH⟩ := threeBoxCluster_entropies
  rw [tripartiteInformation_eq_vonNeumannEntropy, hF, hG, hH, hFG, hFH, hGH, hFGH]
  ring

theorem threeBoxCluster_tripartiteInformation_neg :
    tripartiteInformation threeBoxClusterState threeBoxBellF threeBoxBellG threeBoxBellH < 0 := by
  rw [threeBoxCluster_tripartiteInformation]
  exact neg_neg_of_pos (Real.log_pos (by norm_num))

-- The nonempty conditioner has entropy log two, rather than being a pure spectator.
example : threeBoxBellK.Nonempty ∧
    vonNeumannEntropy threeBoxClusterState threeBoxBellK = Real.log 2 :=
  ⟨by decide, entropy_two _ (by tauto)⟩

-- Full and empty cuts remain pure.
example : vonNeumannEntropy threeBoxClusterState ∅ = 0 ∧
    vonNeumannEntropy threeBoxClusterState Finset.univ = 0 :=
  ⟨vonNeumannEntropy_empty _ threeBoxClusterState_norm,
    vonNeumannEntropy_univ _ threeBoxClusterState_norm⟩

-- The other earned controls on exactly these regions have the two other signs.
example : 0 < tripartiteInformation threeBoxGHZState threeBoxBellF threeBoxBellG threeBoxBellH :=
  threeBoxGHZ_tripartiteInformation_pos

example : tripartiteInformation threeBoxBellState threeBoxBellF threeBoxBellG threeBoxBellH =
    0 := by
  obtain ⟨hG, hH⟩ := threeBoxBell_each_family_information
  rw [tripartiteInformation, hG, hH, threeBoxBell_mutualInformation]
  ring

#check threeBoxClusterState
#check threeBoxCluster_reduced_two
#check threeBoxCluster_reduced_four
#check threeBoxCluster_tripartiteInformation
assert_pure_kernel threeBoxClusterConfiguration
assert_pure_kernel threeBoxClusterState
assert_pure_kernel threeBoxClusterState_norm
assert_pure_kernel threeBoxCluster_reduced_two
assert_pure_kernel threeBoxCluster_reduced_four
assert_pure_kernel threeBoxCluster_entropies
assert_pure_kernel threeBoxCluster_tripartiteInformation
assert_pure_kernel threeBoxCluster_tripartiteInformation_neg
#print axioms threeBoxCluster_reduced_four
#print axioms threeBoxCluster_entropies
#print axioms threeBoxCluster_tripartiteInformation
end PhysProof.GridAreaLaw
