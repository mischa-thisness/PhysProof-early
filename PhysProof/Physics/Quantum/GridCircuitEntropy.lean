import PhysProof.Physics.Quantum.GridCrossingEntropy
import PhysProof.Physics.Quantum.GridBellGate

/-!
# Entropy accounting along an actual local circuit

A finite list of supported unitary gates acts on the grid vector itself.
Summing the one-gate bounds controls the total entropy change. From a product
reference this bounds the final entropy. Gates contained on one side of the
cut cost zero. No small circuit for an arbitrary gapped ground state is assumed
to exist, so the general area-law target remains separate.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

structure LocalGate (L q : ℕ) where
  support : Finset (Vertex L)
  unitary : Matrix.unitaryGroup (RegionConfiguration q support) ℂ

variable {L q : ℕ}

def LocalGate.apply (g : LocalGate L q) (Ω : State L q) : State L q :=
  asMap (liftLocal g.support g.unitary.val) Ω

def LocalGate.entropyCost (g : LocalGate L q) (A : Finset (Vertex L)) : ℝ :=
  min (2 * ((A ∩ g.support).card * Real.log q))
    (2 * ((Aᶜ ∩ g.support).card * Real.log q))

theorem LocalGate.norm_apply (g : LocalGate L q) (Ω : State L q) :
    ‖g.apply Ω‖ = ‖Ω‖ := norm_liftLocal_unitary _ _ _

theorem LocalGate.entropyCost_nonneg (g : LocalGate L q) (A : Finset (Vertex L)) :
    0 ≤ g.entropyCost A := by
  unfold LocalGate.entropyCost
  positivity

theorem LocalGate.abs_entropy_change (g : LocalGate L q) (A : Finset (Vertex L))
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    |vonNeumannEntropy (g.apply Ω) A - vonNeumannEntropy Ω A| ≤ g.entropyCost A :=
  le_min (abs_entropy_change_local_gate A g.support g.unitary Ω hΩ)
    (abs_entropy_change_local_gate_compl A g.support g.unitary Ω hΩ)

theorem LocalGate.entropyCost_eq_zero_of_subset (g : LocalGate L q)
    (A : Finset (Vertex L)) (h : g.support ⊆ A) : g.entropyCost A = 0 := by
  have he : Aᶜ ∩ g.support = ∅ := by
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro v hv
    exact Finset.mem_compl.mp (Finset.mem_inter.mp hv).1 (h (Finset.mem_inter.mp hv).2)
  apply le_antisymm _ (g.entropyCost_nonneg A)
  exact (min_le_right _ _).trans_eq (by simp [he])

theorem LocalGate.entropyCost_eq_zero_of_disjoint (g : LocalGate L q)
    (A : Finset (Vertex L)) (h : Disjoint A g.support) : g.entropyCost A = 0 := by
  apply le_antisymm _ (g.entropyCost_nonneg A)
  exact (min_le_left _ _).trans_eq (by simp [Finset.disjoint_iff_inter_eq_empty.mp h])

/-- Execute the list in order, from its head to its tail. -/
def runLocalGates : List (LocalGate L q) → State L q → State L q
  | [], Ω => Ω
  | g :: gs, Ω => runLocalGates gs (g.apply Ω)

theorem runLocalGates_norm (gs : List (LocalGate L q)) (Ω : State L q) :
    ‖runLocalGates gs Ω‖ = ‖Ω‖ := by
  induction gs generalizing Ω with
  | nil => rfl
  | cons g gs ih => exact (ih _).trans (g.norm_apply Ω)

/-- The sum of support-sensitive gate costs bounds the actual final entropy change. -/
theorem abs_entropy_change_circuit (gs : List (LocalGate L q))
    (A : Finset (Vertex L)) (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    |vonNeumannEntropy (runLocalGates gs Ω) A - vonNeumannEntropy Ω A| ≤
      (gs.map (fun g => g.entropyCost A)).sum := by
  induction gs generalizing Ω with
  | nil => simp [runLocalGates]
  | cons g gs ih =>
    have hn : ‖g.apply Ω‖ = 1 := (g.norm_apply Ω).trans hΩ
    calc
      _ ≤ |vonNeumannEntropy (runLocalGates gs (g.apply Ω)) A -
            vonNeumannEntropy (g.apply Ω) A| +
          |vonNeumannEntropy (g.apply Ω) A - vonNeumannEntropy Ω A| :=
        abs_sub_le _ _ _
      _ ≤ (gs.map (fun g => g.entropyCost A)).sum + g.entropyCost A :=
        add_le_add (ih _ hn) (g.abs_entropy_change A Ω hΩ)
      _ = _ := by simp [add_comm]

/-- A circuit preparing from a product reference has entropy at most its summed cut costs. -/
theorem entropy_circuit_product_le (gs : List (LocalGate L q))
    (A : Finset (Vertex L)) (c : Configuration L q) :
    vonNeumannEntropy (runLocalGates gs (productGround c)) A ≤
      (gs.map (fun g => g.entropyCost A)).sum := by
  have h := abs_entropy_change_circuit gs A (productGround c) (productGround_norm c)
  rw [vonNeumannEntropy_productGround, sub_zero] at h
  exact (le_abs_self _).trans h

example (c : Configuration 2 2) (A : Finset (Vertex 2)) :
    vonNeumannEntropy (runLocalGates [] (productGround c)) A = 0 := by
  simp [runLocalGates]

/-- The already checked Bell preparation, as one executable circuit gate. -/
def bellLocalGate : LocalGate 2 2 := ⟨bellEdge, bellEdgeGate⟩

example : vonNeumannEntropy
    (runLocalGates [bellLocalGate] (productGround (fun _ => 0))) {(0, 1)} =
      Real.log 2 := by
  change vonNeumannEntropy
    (asMap (liftLocal bellEdge bellEdgeGate.val) (productGround (fun _ => 0))) _ = _
  rw [bellEdgeGate_prepares, bellGridState_entropy]

example : bellLocalGate.entropyCost {(0, 1)} = 2 * Real.log 2 := by
  have h₁ : (({(0, 1)} : Finset (Vertex 2)) ∩ bellEdge).card = 1 := by decide
  have h₂ : (({(0, 1)} : Finset (Vertex 2))ᶜ ∩ bellEdge).card = 1 := by decide
  simp only [LocalGate.entropyCost, bellLocalGate, h₁, h₂]
  simp

#check LocalGate
#check runLocalGates
assert_pure_kernel LocalGate.norm_apply
assert_pure_kernel LocalGate.entropyCost_nonneg
assert_pure_kernel LocalGate.abs_entropy_change
assert_pure_kernel LocalGate.entropyCost_eq_zero_of_subset
assert_pure_kernel LocalGate.entropyCost_eq_zero_of_disjoint
assert_pure_kernel runLocalGates_norm
assert_pure_kernel abs_entropy_change_circuit
assert_pure_kernel entropy_circuit_product_le
end PhysProof.GridQuantumState
