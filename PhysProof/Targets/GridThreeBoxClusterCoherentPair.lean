import PhysProof.Targets.GridThreeBoxClusterGapObstruction

/-!
# A local phase distinguishes coherent combinations of the cluster pair

The actual cluster vector and its orthogonal partner have equal expectations
for every operator supported on at most two sites. Their coherent span does not
inherit that indistinguishability: the singleton phase at F=(1,2) exchanges the
two vectors, has cross matrix element one, and gives opposite expectations on
their normalized plus and minus combinations.

These are concrete vector and operator statements. They do not invoke a general
quantum error-correction criterion or assert that a known deterministic phase
error is uncorrectable: applying this same involution reverses it.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

private def localPhase : RegionConfiguration 2 ({(1, 2)} : Finset (Vertex 3)) → ℂ :=
  fun x => if x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 then 1 else -1

private theorem localPhase_unitary :
    Matrix.diagonal localPhase ∈
      Matrix.unitaryGroup (RegionConfiguration 2 ({(1, 2)} : Finset (Vertex 3))) ℂ := by
  classical
  rw [Matrix.mem_unitaryGroup_iff', Matrix.star_eq_conjTranspose,
    Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext x y
  by_cases hxy : x = y
  · subst y
    by_cases hx : x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 <;>
      simp [localPhase, hx]
  · simp [hxy]

/-- The actual onsite phase gate at F=(1,2). -/
def threeBoxClusterPhaseGate : LocalGate 3 2 where
  support := {(1, 2)}
  unitary := ⟨Matrix.diagonal localPhase, localPhase_unitary⟩

private theorem phase_apply (ψ : State 3 2) (x : Configuration 3 2) :
    threeBoxClusterPhaseGate.apply ψ x =
      (if x (1, 2) = 0 then (1 : ℂ) else -1) * ψ x := by
  change asMap (liftLocal {(1, 2)} (Matrix.diagonal localPhase)) ψ x = _
  rw [liftLocal_diagonal]
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ ψ) x |>.trans
    (by simp [Matrix.mulVec_diagonal, localPhase])

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem phase_basis (i : Fin 4) :
    threeBoxClusterPhaseGate.apply (b i) =
      (if i < 2 then (1 : ℂ) else -1) • b i := by
  ext x
  change threeBoxClusterPhaseGate.apply (b i) x =
    (if i < 2 then (1 : ℂ) else -1) * b i x
  rw [phase_apply]
  have hbit : c i (1, 2) = if i < 2 then 0 else 1 := by
    fin_cases i <;> rfl
  by_cases hx : x = c i
  · subst x
    rw [hbit]
    by_cases hi : i < 2 <;> simp [hi]
  · simp [b, productGround, hx]

/-- A genuine singleton unitary exchanges the two actual orthogonal vectors. -/
theorem threeBoxClusterPhaseGate_exchanges :
    threeBoxClusterPhaseGate.apply threeBoxClusterState = threeBoxClusterPartner ∧
      threeBoxClusterPhaseGate.apply threeBoxClusterPartner = threeBoxClusterState := by
  have h0 := phase_basis 0
  have h1 := phase_basis 1
  have h2 := phase_basis 2
  have h3 := phase_basis 3
  norm_num at h0 h1 h2 h3
  rw [cluster_superposition]
  change asMap _ ((1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3)) = _ ∧
    asMap _ threeBoxClusterPartner = _
  simp only [threeBoxClusterPartner, map_smul, map_add, map_sub]
  change asMap _ (b 0) = _ at h0
  change asMap _ (b 1) = _ at h1
  change asMap _ (b 2) = _ at h2
  change asMap _ (b 3) = _ at h3
  rw [h0, h1, h2, h3]
  constructor <;> module

private theorem reverse_overlap :
    inner ℂ threeBoxClusterPartner threeBoxClusterState = 0 := by
  rw [← inner_conj_symm, threeBoxClusterPartner_norm_orthogonal.2]
  simp

/-- Diagonal expectations agree at zero, while both cross matrix elements are one. -/
theorem threeBoxClusterPhaseGate_matrix_elements :
    inner ℂ threeBoxClusterState
        (threeBoxClusterPhaseGate.apply threeBoxClusterState) = 0 ∧
      inner ℂ threeBoxClusterPartner
        (threeBoxClusterPhaseGate.apply threeBoxClusterPartner) = 0 ∧
      inner ℂ threeBoxClusterState
        (threeBoxClusterPhaseGate.apply threeBoxClusterPartner) = 1 ∧
      inner ℂ threeBoxClusterPartner
        (threeBoxClusterPhaseGate.apply threeBoxClusterState) = 1 := by
  simp [threeBoxClusterPhaseGate_exchanges.1, threeBoxClusterPhaseGate_exchanges.2,
    threeBoxClusterPartner_norm_orthogonal.2, reverse_overlap,
    inner_self_eq_norm_sq_to_K, threeBoxClusterState_norm,
    threeBoxClusterPartner_norm_orthogonal.1]

/-- The actual normalized plus combination of the cluster and partner. -/
def threeBoxClusterCoherentPlus : State 3 2 :=
  (Real.sqrt (1 / 2 : ℝ) : ℂ) • (threeBoxClusterState + threeBoxClusterPartner)

/-- The actual normalized minus combination of the cluster and partner. -/
def threeBoxClusterCoherentMinus : State 3 2 :=
  (Real.sqrt (1 / 2 : ℝ) : ℂ) • (threeBoxClusterState - threeBoxClusterPartner)

/-- Both coherent combinations have norm one and are orthogonal. -/
theorem threeBoxClusterCoherent_norm_orthogonal :
    ‖threeBoxClusterCoherentPlus‖ = 1 ∧
      ‖threeBoxClusterCoherentMinus‖ = 1 ∧
      inner ℂ threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus = 0 := by
  have hp : ‖threeBoxClusterState + threeBoxClusterPartner‖ ^ 2 = 2 := by
    norm_num [norm_add_sq (𝕜 := ℂ), threeBoxClusterState_norm,
      threeBoxClusterPartner_norm_orthogonal.1, threeBoxClusterPartner_norm_orthogonal.2]
  have hm : ‖threeBoxClusterState - threeBoxClusterPartner‖ ^ 2 = 2 := by
    norm_num [norm_sub_sq (𝕜 := ℂ), threeBoxClusterState_norm,
      threeBoxClusterPartner_norm_orthogonal.1, threeBoxClusterPartner_norm_orthogonal.2]
  have hr : ‖(Real.sqrt (1 / 2 : ℝ) : ℂ)‖ ^ 2 = (1 / 2 : ℝ) := by
    simp [Complex.norm_real, abs_of_nonneg (Real.sqrt_nonneg _), Real.sq_sqrt]
  have hpn : ‖threeBoxClusterCoherentPlus‖ ^ 2 = 1 := by
    rw [threeBoxClusterCoherentPlus, norm_smul, mul_pow, hr, hp]
    norm_num
  have hmn : ‖threeBoxClusterCoherentMinus‖ ^ 2 = 1 := by
    rw [threeBoxClusterCoherentMinus, norm_smul, mul_pow, hr, hm]
    norm_num
  refine ⟨by nlinarith [norm_nonneg threeBoxClusterCoherentPlus],
    by nlinarith [norm_nonneg threeBoxClusterCoherentMinus], ?_⟩
  simp [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    threeBoxClusterPartner_norm_orthogonal.2, reverse_overlap,
    inner_self_eq_norm_sq_to_K, threeBoxClusterState_norm,
    threeBoxClusterPartner_norm_orthogonal.1]

/-- The coherent combinations have opposite onsite eigenvalues and expectations. -/
theorem threeBoxClusterCoherent_phase_eigen_expectation :
    threeBoxClusterPhaseGate.apply threeBoxClusterCoherentPlus =
        threeBoxClusterCoherentPlus ∧
      threeBoxClusterPhaseGate.apply threeBoxClusterCoherentMinus =
        -threeBoxClusterCoherentMinus ∧
      inner ℂ threeBoxClusterCoherentPlus
        (threeBoxClusterPhaseGate.apply threeBoxClusterCoherentPlus) = 1 ∧
      inner ℂ threeBoxClusterCoherentMinus
        (threeBoxClusterPhaseGate.apply threeBoxClusterCoherentMinus) = -1 := by
  have hx := threeBoxClusterPhaseGate_exchanges
  have hp : threeBoxClusterPhaseGate.apply threeBoxClusterCoherentPlus =
      threeBoxClusterCoherentPlus := by
    change asMap _ ((Real.sqrt (1 / 2 : ℝ) : ℂ) •
      (threeBoxClusterState + threeBoxClusterPartner)) = _
    rw [map_smul, map_add]
    change _ • (threeBoxClusterPhaseGate.apply threeBoxClusterState +
      threeBoxClusterPhaseGate.apply threeBoxClusterPartner) = _
    rw [hx.1, hx.2]
    simp [threeBoxClusterCoherentPlus, add_comm]
  have hm : threeBoxClusterPhaseGate.apply threeBoxClusterCoherentMinus =
      -threeBoxClusterCoherentMinus := by
    change asMap _ ((Real.sqrt (1 / 2 : ℝ) : ℂ) •
      (threeBoxClusterState - threeBoxClusterPartner)) = _
    rw [map_smul, map_sub]
    change _ • (threeBoxClusterPhaseGate.apply threeBoxClusterState -
      threeBoxClusterPhaseGate.apply threeBoxClusterPartner) = _
    rw [hx.1, hx.2]
    simp only [threeBoxClusterCoherentMinus, smul_sub]
    module
  refine ⟨hp, hm, ?_, ?_⟩
  · rw [hp, inner_self_eq_norm_sq_to_K, threeBoxClusterCoherent_norm_orthogonal.1]
    norm_num
  · rw [hm, inner_neg_right, inner_self_eq_norm_sq_to_K,
      threeBoxClusterCoherent_norm_orthogonal.2.1]
    norm_num

-- The advertised support is one actual site.
example : threeBoxClusterPhaseGate.support = ({(1, 2)} : Finset (Vertex 3)) ∧
    threeBoxClusterPhaseGate.support.card = 1 := by
  simp [threeBoxClusterPhaseGate]

-- A known application of this phase is reversed on every vector by applying it again.
example (ψ : State 3 2) :
    threeBoxClusterPhaseGate.apply (threeBoxClusterPhaseGate.apply ψ) = ψ := by
  ext x
  rw [phase_apply, phase_apply]
  split_ifs <;> ring

-- Both computational signs occur, without an entropy or indistinguishability premise.
example : threeBoxClusterPhaseGate.apply (b 0) = b 0 ∧
    threeBoxClusterPhaseGate.apply (b 2) = -b 2 := by
  simpa using And.intro (phase_basis 0) (phase_basis 2)

-- Equal basis-state expectations coexist with an actual expectation difference of two.
example : inner ℂ threeBoxClusterState
      (threeBoxClusterPhaseGate.apply threeBoxClusterState) =
      inner ℂ threeBoxClusterPartner
        (threeBoxClusterPhaseGate.apply threeBoxClusterPartner) ∧
    inner ℂ threeBoxClusterCoherentPlus
        (threeBoxClusterPhaseGate.apply threeBoxClusterCoherentPlus) -
      inner ℂ threeBoxClusterCoherentMinus
        (threeBoxClusterPhaseGate.apply threeBoxClusterCoherentMinus) = 2 := by
  rw [threeBoxClusterPhaseGate_matrix_elements.1,
    threeBoxClusterPhaseGate_matrix_elements.2.1,
    threeBoxClusterCoherent_phase_eigen_expectation.2.2.1,
    threeBoxClusterCoherent_phase_eigen_expectation.2.2.2]
  norm_num

#check threeBoxClusterPhaseGate
#check threeBoxClusterPhaseGate_exchanges
#check threeBoxClusterPhaseGate_matrix_elements
#check threeBoxClusterCoherentPlus
#check threeBoxClusterCoherentMinus
#check threeBoxClusterCoherent_norm_orthogonal
#check threeBoxClusterCoherent_phase_eigen_expectation
assert_pure_kernel threeBoxClusterPhaseGate
assert_pure_kernel threeBoxClusterPhaseGate_exchanges
assert_pure_kernel threeBoxClusterPhaseGate_matrix_elements
assert_pure_kernel threeBoxClusterCoherentPlus
assert_pure_kernel threeBoxClusterCoherentMinus
assert_pure_kernel threeBoxClusterCoherent_norm_orthogonal
assert_pure_kernel threeBoxClusterCoherent_phase_eigen_expectation
#print axioms threeBoxClusterPhaseGate
#print axioms threeBoxClusterPhaseGate_exchanges
#print axioms threeBoxClusterPhaseGate_matrix_elements
#print axioms threeBoxClusterCoherentPlus
#print axioms threeBoxClusterCoherentMinus
#print axioms threeBoxClusterCoherent_norm_orthogonal
#print axioms threeBoxClusterCoherent_phase_eigen_expectation

end PhysProof.GridAreaLaw
