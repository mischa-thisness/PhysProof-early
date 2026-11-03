import PhysProof.Physics.Quantum.GridMaximalCut
import PhysProof.Physics.Quantum.GridComplementEntropy

/-!
# Maximal entanglement across an arbitrary grid cut

Every cut of a finite grid admits a normalized pure state whose entropy is
`min |A| |Aᶜ| * log q`, for every positive on-site dimension `q`. The smaller
side is paired with an equal-size subset of the larger side through a basis
configuration equivalence. All remaining sites are placed in a pure state.

The entropy is computed from the actual reduced grid state. The construction
does not assert a sitewise Bell-pair factorization, local preparation circuit,
Hamiltonian, ground-state property, or spectral gap.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

/-- A region no larger than its exterior has a normalized grid state attaining
its full volume entropy. The unused exterior sites carry a pure factor. -/
theorem exists_state_entropy_eq_volume_of_card_le_compl
    (hq : 0 < q) (A : Finset (Vertex L)) (hA : A.card ≤ Aᶜ.card) :
    ∃ Ω : State L q, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω A = (A.card : ℝ) * Real.log q := by
  classical
  let : NeZero q := ⟨Nat.ne_of_gt hq⟩
  obtain ⟨B, hBA, hB⟩ := Finset.exists_subset_card_eq hA
  let U := B ∪ A
  have hBU : B ⊆ U := Finset.subset_union_left
  have hdisj : Disjoint A B := Finset.subset_compl_iff_disjoint_left.mp hBA
  have hrem : U \ B = A := by
    dsimp [U]
    rw [Finset.union_sdiff_left, sdiff_eq_left.mpr hdisj]
  let e : RegionConfiguration q (U \ B) ≃ RegionConfiguration q B :=
    Fintype.equivOfCardEq (by
      simp only [RegionConfiguration, Fintype.card_fun, Fintype.card_fin,
        Fintype.card_coe]
      rw [hrem, hB])
  let ψ : Ket (RegionConfiguration q B × RegionConfiguration q (U \ B)) :=
    reindexKet ((Equiv.refl _).prodCongr e) (Ket.MES (RegionConfiguration q B))
  let ξ : Ket (RegionConfiguration q Uᶜ) := Ket.basis (fun _ => 0)
  let Ω : State L q :=
    regionProductState U (reindexKet (regionSplitEquiv hBU).symm ψ) ξ
  have hΩ : ‖Ω‖ = 1 := regionProductState_norm U _ ξ
  have hred : reducedMState Ω hΩ (U \ B) = (MState.pure ψ).traceLeft := by
    rw [← nestedReducedMState_traceLeft Ω hΩ hBU]
    exact congrArg MState.traceLeft (nestedReducedMState_regionProductState hBU ψ ξ)
  refine ⟨Ω, hΩ, ?_⟩
  have hS : vonNeumannEntropy Ω (U \ B) = (B.card : ℝ) * Real.log q := by
    rw [vonNeumannEntropy_eq_library Ω hΩ, hred, Sᵥₙ_of_partial_eq]
    unfold ψ
    rw [traceRight_pure_reindexKet, MState.relabel_refl, traceRight_pure_MES,
      MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ]
    simp [RegionConfiguration, Real.log_pow]
  simpa only [hrem, hB] using hS

/-- Every grid cut has an actual normalized state attaining the smaller-side
volume bound. This includes unbalanced cuts and the empty or full region. -/
theorem exists_state_entropy_eq_min_volume (hq : 0 < q)
    (A : Finset (Vertex L)) :
    ∃ Ω : State L q, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω A = ((min A.card Aᶜ.card : ℕ) : ℝ) * Real.log q := by
  by_cases hA : A.card ≤ Aᶜ.card
  · simpa only [min_eq_left hA] using
      exists_state_entropy_eq_volume_of_card_le_compl hq A hA
  · have hAc : Aᶜ.card ≤ A.card := Nat.le_of_lt (Nat.lt_of_not_ge hA)
    obtain ⟨Ω, hΩ, hS⟩ := exists_state_entropy_eq_volume_of_card_le_compl hq Aᶜ
      (by simpa only [compl_compl] using hAc)
    refine ⟨Ω, hΩ, ?_⟩
    rw [vonNeumannEntropy_compl Ω hΩ] at hS
    simpa only [min_eq_right hAc] using hS

/-- A one-site cut and its three-site complement in a four-qutrit grid have
the same positive entropy in a single constructed state. -/
example : ∃ Ω : State 2 3, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2)) = Real.log 3 ∧
    vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2))ᶜ = Real.log 3 ∧
    0 < vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2)) := by
  obtain ⟨Ω, hΩ, hS⟩ := exists_state_entropy_eq_min_volume
    (by norm_num : 0 < 3) ({(0, 0)} : Finset (Vertex 2))
  have hS' : vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2)) = Real.log 3 := by
    simpa [Finset.card_compl, Vertex] using hS
  refine ⟨Ω, hΩ, hS', ?_, ?_⟩
  · rw [vonNeumannEntropy_compl Ω hΩ, hS']
  · rw [hS']
    exact Real.log_pos (by norm_num)

/-- The larger-side branch also gives the smaller-side entropy directly. -/
example : ∃ Ω : State 2 3, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2))ᶜ = Real.log 3 := by
  simpa [Finset.card_compl, Vertex] using exists_state_entropy_eq_min_volume
    (by norm_num : 0 < 3) ({(0, 0)} : Finset (Vertex 2))ᶜ

/-- The general construction retains the balanced-cut value. -/
example : ∃ Ω : State 2 3, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω ({(0, 0), (0, 1)} : Finset (Vertex 2)) =
      2 * Real.log 3 := by
  simpa [Finset.card_compl, Vertex] using exists_state_entropy_eq_min_volume
    (by norm_num : 0 < 3) ({(0, 0), (0, 1)} : Finset (Vertex 2))

/-- Empty and full cuts carry zero entropy for the same normalized state. -/
example (hq : 0 < q) : ∃ Ω : State L q, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω ∅ = 0 ∧ vonNeumannEntropy Ω Finset.univ = 0 := by
  obtain ⟨Ω, hΩ, hS⟩ := exists_state_entropy_eq_min_volume (L := L) hq ∅
  exact ⟨Ω, hΩ, by simpa using hS, vonNeumannEntropy_univ Ω hΩ⟩

/-- Positive dimension includes the trivial dimension-one endpoint. -/
example (A : Finset (Vertex L)) : ∃ Ω : State L 1, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω A = 0 := by
  simpa using exists_state_entropy_eq_min_volume (by norm_num : 0 < 1) A

#check exists_state_entropy_eq_volume_of_card_le_compl
#check exists_state_entropy_eq_min_volume
assert_pure_kernel exists_state_entropy_eq_volume_of_card_le_compl
assert_pure_kernel exists_state_entropy_eq_min_volume

#print axioms exists_state_entropy_eq_volume_of_card_le_compl
#print axioms exists_state_entropy_eq_min_volume
end PhysProof.GridQuantumState
