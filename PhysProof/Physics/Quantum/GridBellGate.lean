import PhysProof.Physics.Quantum.GridBellControl
import PhysProof.Physics.Quantum.GridEdgeGround
import QuantumInfo.Finite.Qubit.Basic

/-!
# A concrete entangling gate on a grid edge

Hadamard followed by controlled-NOT prepares the embedded Bell pair from the
all-zero product state. This connects a nonzero actual grid entropy change
to a supported unitary, rather than only comparing two unrelated vectors.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
open Kronecker
namespace PhysProof.GridQuantumState

def reindexUnitary {α β : Type*} [Fintype α] [Fintype β]
    [DecidableEq α] [DecidableEq β] (e : α ≃ β)
    (U : Matrix.unitaryGroup β ℂ) : Matrix.unitaryGroup α ℂ := by
  refine ⟨U.val.submatrix e e, Matrix.mem_unitaryGroup_iff'.mpr ?_⟩
  change U.val.conjTranspose.submatrix e e * U.val.submatrix e e = 1
  rw [Matrix.submatrix_mul_equiv]
  have hu : U.val.conjTranspose * U.val = 1 := U.property.1
  rw [hu, Matrix.submatrix_one_equiv]

def bellPairGate : Matrix.unitaryGroup (Fin 2 × Fin 2) ℂ :=
  Qubit.CNOT * ⟨Qubit.H.val ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ),
    Matrix.kronecker_mem_unitary Qubit.H.property (by simp)⟩

/-- The zero-input column is the normalized Bell ket, computed from the named gates. -/
theorem bellPairGate_zero_column (p : Fin 2 × Fin 2) :
    bellPairGate.val p (0, 0) = (Ket.MES (Fin 2)).vec p := by
  rcases p with ⟨i, j⟩
  fin_cases i <;> fin_cases j <;>
    simp [bellPairGate, Qubit.CNOT, Qubit.controllize, Qubit.X, Qubit.H,
      Matrix.mul_apply, Fintype.sum_prod_type, Matrix.kroneckerMap,
      Matrix.one_apply, Ket.MES]

def bellEdgeCoordinates : RegionConfiguration 2 bellEdge ≃ Fin 2 × Fin 2 :=
  (regionSplitEquiv bellFirst_subset).symm.trans
    ((singletonConfigurationEquiv bellFirst (0, 0) rfl).prodCongr
      (singletonConfigurationEquiv (bellEdge \ bellFirst) (0, 1) (by decide)))

def bellEdgeGate : Matrix.unitaryGroup (RegionConfiguration 2 bellEdge) ℂ :=
  reindexUnitary bellEdgeCoordinates bellPairGate

/-- A prescribed reference column prepares the corresponding region ket. -/
theorem liftLocal_productGround_of_column {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (c : Configuration L q) (ψ : Ket (RegionConfiguration q A))
    (hc : ∀ x, a x (fun v => c v.val) = ψ.vec x) :
    asMap (liftLocal A a) (productGround c) =
      regionProductState A ψ (Ket.basis (fun v => c v.val)) := by
  classical
  ext x
  rw [asMap_apply]
  simp only [productGround, PiLp.single_apply, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true]
  have he : (∀ v, v ∉ A → x v = c v) ↔
      (fun v : {v // v ∈ Aᶜ} => c v.val) = (fun v => x v.val) := by
    constructor
    · intro h
      funext v
      exact (h v.val (Finset.mem_compl.mp v.property)).symm
    · intro h v hv
      exact (congrFun h ⟨v, Finset.mem_compl.mpr hv⟩).symm
  simp only [regionProductState, reindexKet, configurationEquiv, Ket.prod,
    Ket.basis, Ket.apply, WithLp.ofLp_toLp]
  simp only [liftLocal, he, hc]
  dsimp only [Equiv.symm]
  split_ifs <;> simp_all

/-- A gate on the edge prepares the actual normalized Bell grid vector. -/
theorem bellEdgeGate_prepares :
    asMap (liftLocal bellEdge bellEdgeGate.val)
      (productGround (fun _ : Vertex 2 => (0 : Fin 2))) = bellGridState := by
  apply liftLocal_productGround_of_column
  intro x
  change bellPairGate.val (bellEdgeCoordinates x)
    (bellEdgeCoordinates (fun _ => 0)) = _
  have hz : bellEdgeCoordinates (fun _ => 0) = (0, 0) := rfl
  rw [hz, bellPairGate_zero_column]
  rfl

theorem bellEdgeGate_entropy_change :
    vonNeumannEntropy
      (asMap (liftLocal bellEdge bellEdgeGate.val)
        (productGround (fun _ : Vertex 2 => (0 : Fin 2)))) {(0, 1)} -
      vonNeumannEntropy (productGround (fun _ : Vertex 2 => (0 : Fin 2))) {(0, 1)} =
        Real.log 2 ∧ 0 < Real.log 2 := by
  rw [bellEdgeGate_prepares]
  exact bellGridState_nonzero_change

/-- The adjacent edge supporting the Bell gate. -/
def bellGridEdge : Edge 2 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩

def bellGlobalGate : Matrix.unitaryGroup (Configuration 2 2) ℂ :=
  liftLocalUnitary bellEdge bellEdgeGate

def bellOnsite : Vertex 2 → Operator 2 2 :=
  edgeDressedOnsite (fun _ => 0) bellGridEdge

def bellInteraction : Edge 2 → Operator 2 2 :=
  edgeDressedInteraction (fun _ => 0) bellGridEdge bellGlobalGate

/-- This bounded nearest-neighbor model has a unique entangled ground state and gap one. -/
theorem bellGrid_ground_gap :
    IsGridHamiltonian 2 bellOnsite bellInteraction ∧
    UniqueGround (Hamiltonian bellOnsite bellInteraction) bellGridState 0 ∧
    FullSystemGap (Hamiltonian bellOnsite bellInteraction) bellGridState 0 1 := by
  have hs : SupportedOn bellGlobalGate.val (EdgeSites bellGridEdge) :=
    ⟨bellEdgeGate.val, rfl⟩
  have hp : unitaryStateEquiv bellGlobalGate
      (productGround (fun _ => 0)) = bellGridState := bellEdgeGate_prepares
  have hg := edgeDressed_ground_gap (fun _ => 0) bellGridEdge bellGlobalGate hs
  rw [hp] at hg
  exact ⟨edgeDressed_isGrid (fun _ => 0) bellGridEdge bellGlobalGate hs, hg⟩

example : IsGridHamiltonian 2 bellOnsite bellInteraction ∧
    0 < vonNeumannEntropy bellGridState {(0, 1)} := by
  rw [bellGridState_entropy]
  exact ⟨bellGrid_ground_gap.1, Real.log_pos (by norm_num)⟩

#check bellEdgeGate
assert_pure_kernel bellGrid_ground_gap
assert_pure_kernel reindexUnitary
assert_pure_kernel bellPairGate_zero_column
assert_pure_kernel liftLocal_productGround_of_column
assert_pure_kernel bellEdgeGate_prepares
assert_pure_kernel bellEdgeGate_entropy_change
end PhysProof.GridQuantumState
