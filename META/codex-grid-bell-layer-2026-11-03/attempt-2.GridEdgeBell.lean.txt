import PhysProof.Physics.Quantum.GridBellGate

/-!
# A Bell pair on any actual grid edge

The same Hadamard/CNOT gate prepares a Bell pair on either orientation of
any forward edge of a qubit grid. The exterior is the zero product state.
The actual whole-edge reduction is pure, while either endpoint has entropy
`log 2`. No sum of entropies across a many-edge cut is asserted here.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L : ℕ}

private theorem edge_endpoints_ne (e : Edge L) : e.val.1 ≠ e.val.2 := by
  intro h
  have hp := e.property
  rcases hp with ⟨h₁, _⟩ | ⟨_, h₂⟩
  · have := congrArg (fun v : Vertex L => v.1.val) h
    omega
  · have := congrArg (fun v : Vertex L => v.2.val) h
    omega

private def pairCoordinates (A : Finset (Vertex L)) (a b : Vertex L)
    (hab : a ≠ b) (hA : A = {a, b}) : RegionConfiguration 2 A ≃ Fin 2 × Fin 2 where
  toFun x := (x ⟨a, by simp [hA]⟩, x ⟨b, by simp [hA]⟩)
  invFun p v := if v.val = a then p.1 else p.2
  left_inv x := by
    funext ⟨v, hvA⟩
    have hv : v = a ∨ v = b := by simpa [hA] using hvA
    rcases hv with rfl | rfl <;> simp [Ne.symm hab]
  right_inv p := by simp [Ne.symm hab]

/-- Ordered endpoint values are coordinates for configurations of an actual edge. -/
def edgeBellCoordinates (e : Edge L) : RegionConfiguration 2 (EdgeSites e) ≃ Fin 2 × Fin 2 :=
  pairCoordinates (EdgeSites e) e.val.1 e.val.2 (edge_endpoints_ne e) rfl

/-- The canonical Bell ket on the two endpoints. -/
def edgeBellKet (e : Edge L) : Ket (RegionConfiguration 2 (EdgeSites e)) :=
  reindexKet (edgeBellCoordinates e) (Ket.MES (Fin 2))

/-- Hadamard/CNOT in the actual edge's local configuration coordinates. -/
def edgeBellGate (e : Edge L) : Matrix.unitaryGroup (RegionConfiguration 2 (EdgeSites e)) ℂ :=
  reindexUnitary (edgeBellCoordinates e) bellPairGate

/-- The actual grid Bell vector, with every exterior site in its zero basis state. -/
def edgeBellState (e : Edge L) : State L 2 :=
  regionProductState (EdgeSites e) (edgeBellKet e) (Ket.basis (fun _ => 0))

theorem edgeBellState_norm (e : Edge L) : ‖edgeBellState e‖ = 1 :=
  regionProductState_norm _ _ _

/-- The named local unitary prepares this exact grid vector from the zero product state. -/
theorem edgeBellGate_prepares (e : Edge L) :
    asMap (liftLocal (EdgeSites e) (edgeBellGate e).val)
      (productGround (fun _ => 0)) = edgeBellState e := by
  apply liftLocal_productGround_of_column
  intro x
  change bellPairGate.val (edgeBellCoordinates e x)
    (edgeBellCoordinates e (fun _ => 0)) = (Ket.MES (Fin 2)).vec (edgeBellCoordinates e x)
  change bellPairGate.val (edgeBellCoordinates e x) (0, 0) = _
  exact bellPairGate_zero_column _

/-- The full two-site marginal is the actual pure Bell ket. -/
theorem edgeBellState_reduction (e : Edge L) :
    reducedMState (edgeBellState e) (edgeBellState_norm e) (EdgeSites e) =
      MState.pure (edgeBellKet e) := reducedMState_regionProductState _ _ _

private theorem pair_endpoint_entropy (A : Finset (Vertex L)) (a b : Vertex L)
    (hab : a ≠ b) (hA : A = {a, b}) (ψ : Ket (RegionConfiguration 2 A))
    (hψ : ∀ x, ψ.vec x = (Ket.MES (Fin 2)).vec
      (x ⟨a, by simp [hA]⟩, x ⟨b, by simp [hA]⟩)) :
    vonNeumannEntropy (regionProductState A ψ (Ket.basis (fun _ => 0))) {b} =
      Real.log 2 := by
  have hsub : ({a} : Finset (Vertex L)) ⊆ A := by simp [hA]
  have hrem : A \ {a} = {b} := by
    ext v
    simp only [hA, Finset.mem_sdiff, Finset.mem_insert, Finset.mem_singleton]
    aesop
  let η : Ket (RegionConfiguration 2 {a} × RegionConfiguration 2 (A \ {a})) :=
    reindexKet ((singletonConfigurationEquiv {a} a rfl).prodCongr
      (singletonConfigurationEquiv (A \ {a}) b hrem)) (Ket.MES (Fin 2))
  have hp : ψ = reindexKet (regionSplitEquiv hsub).symm η := by
    apply Ket.ext
    intro x
    change ψ.vec x = _
    rw [hψ]
    rfl
  rw [hp]
  have hn := regionProductState_norm A (reindexKet (regionSplitEquiv hsub).symm η)
    (Ket.basis (fun _ => (0 : Fin 2)))
  rw [← hrem, vonNeumannEntropy_eq_library _ hn,
    ← nestedReducedMState_traceLeft _ _ hsub,
    nestedReducedMState_regionProductState]
  dsimp only [η]
  rw [traceLeft_pure_reindexKet, Sᵥₙ_relabel, Sᵥₙ_of_partial_eq,
    traceRight_pure_MES, MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ]
  norm_num

/-- The second endpoint has a maximally mixed qubit marginal. -/
theorem edgeBellState_entropy_right (e : Edge L) :
    vonNeumannEntropy (edgeBellState e) {e.val.2} = Real.log 2 := by
  apply pair_endpoint_entropy (EdgeSites e) e.val.1 e.val.2 (edge_endpoints_ne e) rfl
  intro x
  rfl

/-- Reversing the singleton split proves the same entropy at the first endpoint. -/
theorem edgeBellState_entropy_left (e : Edge L) :
    vonNeumannEntropy (edgeBellState e) {e.val.1} = Real.log 2 := by
  apply pair_endpoint_entropy (EdgeSites e) e.val.2 e.val.1 (Ne.symm (edge_endpoints_ne e))
    (by simp [EdgeSites, Finset.pair_comm])
  intro x
  simp [edgeBellKet, edgeBellCoordinates, pairCoordinates, reindexKet, Ket.MES, eq_comm]

-- A vertical edge away from the old fixed 2×2 example has both positive endpoint entropies.
example : ∃ e : Edge 3, ‖edgeBellState e‖ = 1 ∧
    vonNeumannEntropy (edgeBellState e) {e.val.1} = Real.log 2 ∧
    vonNeumannEntropy (edgeBellState e) {e.val.2} = Real.log 2 ∧ 0 < Real.log 2 := by
  let e : Edge 3 := ⟨((1, 2), (2, 2)), Or.inl ⟨rfl, rfl⟩⟩
  exact ⟨e, edgeBellState_norm e, edgeBellState_entropy_left e,
    edgeBellState_entropy_right e, Real.log_pos (by norm_num)⟩

#check edgeBellGate_prepares
#check edgeBellState_reduction
assert_pure_kernel edgeBellCoordinates
assert_pure_kernel edgeBellKet
assert_pure_kernel edgeBellGate
assert_pure_kernel edgeBellState
assert_pure_kernel edgeBellState_norm
assert_pure_kernel edgeBellGate_prepares
assert_pure_kernel edgeBellState_reduction
assert_pure_kernel edgeBellState_entropy_right
assert_pure_kernel edgeBellState_entropy_left
#print axioms edgeBellGate_prepares
#print axioms edgeBellState_entropy_left
#print axioms edgeBellState_entropy_right
end PhysProof.GridQuantumState
