import PhysProof.Physics.Quantum.GridRegionState
import QuantumInfo.Finite.Entanglement

/-!
# A grid state saturating the volume entropy bound

A cut with equally many sites on either side admits a normalized grid vector
whose actual reduced density matrix is maximally mixed. Its entropy is exactly
`|A| * log q`, for every positive on-site dimension `q`.

The construction embeds a maximally entangled ket using the grid's existing
configuration splitting equivalence. It is a kinematic example: no locality,
Hamiltonian, ground-state, or gap property is asserted for this vector. In
particular, this example does not refute the gapped ground-state area-law target.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

/-- Reindexing both factors commutes with tracing out the second factor. -/
theorem traceRight_pure_reindexKet {α β γ δ : Type*}
    [Fintype α] [Fintype β] [Fintype γ] [Fintype δ]
    [DecidableEq α] [DecidableEq β] [DecidableEq γ] [DecidableEq δ]
    (e : α ≃ γ) (f : β ≃ δ) (ψ : Ket (γ × δ)) :
    (MState.pure (reindexKet (e.prodCongr f) ψ)).traceRight =
      (MState.pure ψ).traceRight.relabel e := by
  apply MState.ext_m
  ext x y
  change (∑ b : β, ψ.vec (e x, f b) * star (ψ.vec (e y, f b))) =
    ∑ d : δ, ψ.vec (e x, d) * star (ψ.vec (e y, d))
  exact f.sum_comp (fun d => ψ.vec (e x, d) * star (ψ.vec (e y, d)))

/-- Equal site cardinalities give equally many basis configurations on the cut.
The chosen equivalence is used only to pair basis labels, not to identify sites
geometrically or assert a local preparation circuit. -/
def balancedCutConfigurationEquiv (A : Finset (Vertex L))
    (hA : A.card = Aᶜ.card) : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A :=
  Fintype.equivOfCardEq (by simp only [RegionConfiguration, Fintype.card_fun,
    Fintype.card_fin, Fintype.card_coe]; rw [hA])

/-- Pair each region configuration with one exterior configuration in a uniform
coherent superposition, then regard that ket as a vector on the whole grid. -/
def maximalCutState [NeZero q] (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) : State L q :=
  WithLp.toLp 2 (reindexKet
    ((configurationEquiv A).symm.trans ((Equiv.refl _).prodCongr e))
    (Ket.MES (RegionConfiguration q A))).vec

/-- The constructed entangled grid vector has unit norm. -/
@[simp] theorem maximalCutState_norm [NeZero q] (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) :
    ‖maximalCutState A e‖ = 1 := by
  have h : ‖maximalCutState A e‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq]
    exact (reindexKet
      ((configurationEquiv A).symm.trans ((Equiv.refl _).prodCongr e))
      (Ket.MES (RegionConfiguration q A))).normalized'
  nlinarith [norm_nonneg (maximalCutState A e)]

/-- Splitting the grid vector recovers the paired maximally entangled ket. -/
theorem splitKet_maximalCutState [NeZero q] (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) :
    splitKet (maximalCutState A e) (maximalCutState_norm A e) A =
      reindexKet ((Equiv.refl _).prodCongr e) (Ket.MES (RegionConfiguration q A)) := by
  apply Ket.ext
  intro p
  change (Ket.MES (RegionConfiguration q A)).vec
    (((Equiv.refl _).prodCongr e) ((configurationEquiv A).symm
      (configurationEquiv A p))) = _
  simp [Ket.apply, reindexKet]

/-- The actual reduced density matrix of the constructed grid vector is uniform. -/
theorem reducedMState_maximalCutState [NeZero q] (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) :
    reducedMState (maximalCutState A e) (maximalCutState_norm A e) A =
      MState.uniform := by
  rw [reducedMState_eq_traceRight, splitKet_maximalCutState,
    traceRight_pure_reindexKet, traceRight_pure_MES]
  rfl

/-- The volume entropy bound is attained by a grid vector on a balanced cut. -/
theorem vonNeumannEntropy_maximalCutState [NeZero q] (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) :
    vonNeumannEntropy (maximalCutState A e) A = (A.card : ℝ) * Real.log q := by
  rw [vonNeumannEntropy_eq_library _ (maximalCutState_norm A e),
    reducedMState_maximalCutState, MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform,
    Finset.card_univ]
  simp [RegionConfiguration, Real.log_pow]

/-- Every equal-size cut has an actual normalized state saturating the volume
entropy bound. The only physical parameter assumption is `q > 0`; this is not
a theorem about local gapped Hamiltonian ground states. -/
theorem exists_maximalCut_state (hq : 0 < q) (A : Finset (Vertex L))
    (hA : A.card = Aᶜ.card) :
    ∃ Ω : State L q, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω A = (A.card : ℝ) * Real.log q := by
  let : NeZero q := ⟨Nat.ne_of_gt hq⟩
  exact ⟨maximalCutState A (balancedCutConfigurationEquiv A hA),
    maximalCutState_norm A _, vonNeumannEntropy_maximalCutState A _⟩

/-- A balanced four-qubit cut attains entropy `2 log 2`. The arbitrary
basis pairing does not assert a factorization into sitewise Bell pairs. -/
example : ∃ Ω : State 2 2, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω ({(0, 0), (0, 1)} : Finset (Vertex 2)) = 2 * Real.log 2 ∧
    0 < vonNeumannEntropy Ω ({(0, 0), (0, 1)} : Finset (Vertex 2)) := by
  obtain ⟨Ω, hΩ, hS⟩ := exists_maximalCut_state (by norm_num : 0 < 2)
    ({(0, 0), (0, 1)} : Finset (Vertex 2)) (by decide)
  have hS' : vonNeumannEntropy Ω ({(0, 0), (0, 1)} : Finset (Vertex 2)) =
      2 * Real.log 2 := by simpa using hS
  refine ⟨Ω, hΩ, hS', ?_⟩
  rw [hS']
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

example : ∃ Ω : State 0 1, ‖Ω‖ = 1 ∧ vonNeumannEntropy Ω ∅ = 0 := by
  simpa using exists_maximalCut_state (by norm_num : 0 < 1)
    (∅ : Finset (Vertex 0)) (by decide)

#check balancedCutConfigurationEquiv
#check maximalCutState
#check exists_maximalCut_state
assert_pure_kernel traceRight_pure_reindexKet
assert_pure_kernel balancedCutConfigurationEquiv
assert_pure_kernel maximalCutState
assert_pure_kernel maximalCutState_norm
assert_pure_kernel splitKet_maximalCutState
assert_pure_kernel reducedMState_maximalCutState
assert_pure_kernel vonNeumannEntropy_maximalCutState
assert_pure_kernel exists_maximalCut_state
end PhysProof.GridQuantumState
