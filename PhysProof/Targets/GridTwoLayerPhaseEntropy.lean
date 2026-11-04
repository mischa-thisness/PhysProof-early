import PhysProof.Targets.GridTwoLayerGapObstruction
import PhysProof.Physics.Quantum.GridCircuitEntropy

/-!
# Orthogonal phase partners with identical entropy across every region

The actual two-layer output and its orthogonal phase partner differ by a single
onsite unitary at (0,0). That gate lies entirely on one side of every region cut,
so its entropy cost vanishes. Both actual states therefore have the same entropy
for every region, and entropy eight times log two across the left-half cut.

This supplies a concrete control: maximal infidelity can coexist with zero
entropy difference. A lower bound on infidelity alone does not force an entropy
gap through a continuity upper bound. The result concerns entropy, not equality
of arbitrary reduced density matrices; an inside phase can conjugate a reduced
matrix. It asserts no local positive-gapped parent or general area law.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

private def cornerPhase : RegionConfiguration 2 ({(0, 0)} : Finset (Vertex 4)) → ℂ :=
  fun x => if x ⟨(0, 0), Finset.mem_singleton_self _⟩ = 0 then 1 else -1

private theorem cornerPhase_unitary :
    Matrix.diagonal cornerPhase ∈
      Matrix.unitaryGroup (RegionConfiguration 2 ({(0, 0)} : Finset (Vertex 4))) ℂ := by
  classical
  rw [Matrix.mem_unitaryGroup_iff', Matrix.star_eq_conjTranspose,
    Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext x y
  by_cases hxy : x = y
  · subst y
    by_cases hx : x ⟨(0, 0), Finset.mem_singleton_self _⟩ = 0 <;>
      simp [cornerPhase, hx]
  · simp [hxy]

/-- The actual onsite phase gate at the corner (0,0). -/
def twoLayerPhaseGate : LocalGate 4 2 where
  support := {(0, 0)}
  unitary := ⟨Matrix.diagonal cornerPhase, cornerPhase_unitary⟩

#check twoLayerPhaseGate

/-- The phase gate multiplies each actual amplitude by its corner sign. -/
theorem twoLayerPhaseGate_apply (Ω : State 4 2) (x : Configuration 4 2) :
    twoLayerPhaseGate.apply Ω x =
      (if x (0, 0) = 0 then (1 : ℂ) else -1) * Ω x := by
  change asMap (liftLocal {(0, 0)} (Matrix.diagonal cornerPhase)) Ω x = _
  rw [liftLocal_diagonal]
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ Ω) x |>.trans
    (by simp [Matrix.mulVec_diagonal, cornerPhase])

/-- The existing phase partner is obtained by this actual singleton gate. -/
theorem twoLayerPhaseGate_prepares :
    twoLayerPhaseGate.apply twoLayerOutput = twoLayerPhasePartner := by
  ext x
  rw [twoLayerPhaseGate_apply]
  rfl

/-- A singleton phase preserves entropy for every region, including either side
of the corner and cuts that contain only some of the Bell pairs. -/
theorem twoLayerPhasePartner_entropy (A : Finset (Vertex 4)) :
    vonNeumannEntropy twoLayerPhasePartner A = vonNeumannEntropy twoLayerOutput A := by
  classical
  have hc : twoLayerPhaseGate.entropyCost A = 0 := by
    by_cases ha : (0, 0) ∈ A
    · exact twoLayerPhaseGate.entropyCost_eq_zero_of_subset A
        (by simpa [twoLayerPhaseGate] using ha)
    · exact twoLayerPhaseGate.entropyCost_eq_zero_of_disjoint A
        (by simpa [twoLayerPhaseGate] using ha)
  have h := twoLayerPhaseGate.abs_entropy_change A twoLayerOutput twoLayerOutput_norm
  rw [hc, twoLayerPhaseGate_prepares] at h
  exact sub_eq_zero.mp (abs_eq_zero.mp (le_antisymm h (abs_nonneg _)))

/-- The orthogonal partner has the same maximal entropy across the left-half cut. -/
theorem twoLayerPhasePartner_cut_entropy :
    vonNeumannEntropy twoLayerPhasePartner swapBoundaryCut = 8 * Real.log 2 := by
  rw [twoLayerPhasePartner_entropy]
  exact twoLayerCircuit_entropy

#check twoLayerPhaseGate_apply
#check twoLayerPhaseGate_prepares
#check twoLayerPhasePartner_entropy
#check twoLayerPhasePartner_cut_entropy

-- Both actual normalized states have zero overlap and maximal cut entropy.
example : ‖twoLayerOutput‖ = 1 ∧ ‖twoLayerPhasePartner‖ = 1 ∧
    inner ℂ twoLayerOutput twoLayerPhasePartner = 0 ∧
    vonNeumannEntropy twoLayerOutput swapBoundaryCut = 8 * Real.log 2 ∧
    vonNeumannEntropy twoLayerPhasePartner swapBoundaryCut = 8 * Real.log 2 := by
  exact ⟨twoLayerOutput_norm, twoLayerPhasePartner_norm,
    twoLayerOutput_inner_phasePartner, twoLayerCircuit_entropy,
    twoLayerPhasePartner_cut_entropy⟩

-- Infidelity one coexists with zero entropy difference at every region.
example (A : Finset (Vertex 4)) :
    1 - ‖inner ℂ twoLayerOutput twoLayerPhasePartner‖ ^ 2 = (1 : ℝ) ∧
    |vonNeumannEntropy twoLayerPhasePartner A - vonNeumannEntropy twoLayerOutput A| = 0 := by
  simp [twoLayerOutput_inner_phasePartner, twoLayerPhasePartner_entropy]

-- The actual action has both signs, even on ordinary product basis vectors.
example : twoLayerPhaseGate.apply (productGround (fun _ => 0)) =
    productGround (fun _ => 0) := by
  ext x
  rw [twoLayerPhaseGate_apply]
  by_cases hx : x = fun _ => 0
  · subst x
    simp
  · simp [productGround, hx]

example : twoLayerPhaseGate.apply (productGround (fun _ => 1)) =
    -(productGround (fun _ => 1)) := by
  ext x
  rw [twoLayerPhaseGate_apply]
  by_cases hx : x = fun _ => 1
  · subst x
    simp
  · simp [productGround, hx]

assert_pure_kernel twoLayerPhaseGate
assert_pure_kernel twoLayerPhaseGate_apply
assert_pure_kernel twoLayerPhaseGate_prepares
assert_pure_kernel twoLayerPhasePartner_entropy
assert_pure_kernel twoLayerPhasePartner_cut_entropy
#print axioms twoLayerPhaseGate_prepares
#print axioms twoLayerPhasePartner_entropy
#print axioms twoLayerPhasePartner_cut_entropy

end PhysProof.GridAreaLaw
