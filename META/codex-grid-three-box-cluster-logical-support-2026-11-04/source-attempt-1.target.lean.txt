import PhysProof.Targets.GridThreeBoxClusterLogicalPauli
import PhysProof.Targets.GridThreeBoxClusterPhaseLoss

/-!
# Exact regions supporting a coherent logical transition

Even a one-way exact transition from coherent-plus to coherent-minus by an
arbitrary complex supported operator requires F, G, and either H or K.
Conversely, every such region contains an actual full local unitary exchanging
both code columns. The H representative is the existing X_F X_G Z_H; the
private K representative is the full eight-dimensional X_F X_G Z_K.

The coefficient-matrix proof uses the actual vanished cross partial trace;
there is no Hermiticity, unitarity, reverse-action or cardinality premise on
the competing operator. The K columns and exterior gluing adapt the proved
LogicalPauli construction. No sparse witness is identified with a full Pauli.
Support containment is not elementary gate arity, circuit depth, or a generic
quantum code-distance claim. The singleton logical Z remains nontrivial.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
open Kronecker
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev S : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 0)}
private abbrev Triple := Fin 2 × (Fin 2 × Fin 2)
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev p := threeBoxClusterCoherentPlus
private abbrev m := threeBoxClusterCoherentMinus
private def r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private def restriction (x : Configuration 3 2) : RegionConfiguration 2 S := fun v => x v.val

private def coordinates : RegionConfiguration 2 S ≃ Triple where
  toFun x := (x ⟨(1, 2), by decide⟩,
    (x ⟨(1, 1), by decide⟩, x ⟨(0, 0), by decide⟩))
  invFun x := fun v => if v.val = (1, 2) then x.1
    else if v.val = (1, 1) then x.2.1 else x.2.2
  left_inv x := by
    funext ⟨v, hv⟩
    simp only [S, Finset.mem_insert, Finset.mem_singleton] at hv
    rcases hv with rfl | rfl | rfl <;> simp
  right_inv x := by simp

private def pauliUnitary : Matrix.unitaryGroup Triple ℂ :=
  ⟨Qubit.X.val ⊗ₖ (Qubit.X.val ⊗ₖ Qubit.Z.val),
    Matrix.kronecker_mem_unitary Qubit.X.property
      (Matrix.kronecker_mem_unitary Qubit.X.property Qubit.Z.property)⟩

private def kGate : LocalGate 3 2 where
  support := {(1, 2), (1, 1), (0, 0)}
  unitary := reindexUnitary coordinates pauliUnitary

private def permuted (i : Fin 4) : Fin 4 := ![2, 3, 0, 1] i
private def sign (i : Fin 4) : ℂ := if i = 1 ∨ i = 3 then -1 else 1

private theorem local_column (i : Fin 4) (u : RegionConfiguration 2 S) :
    (reindexUnitary coordinates pauliUnitary).val u (restriction (c i)) =
      if u = restriction (c (permuted i)) then sign i else 0 := by
  have hc (j : Fin 4) : coordinates (restriction (c j)) =
      ![(0, (0, 0)), (0, (0, 1)), (1, (1, 0)), (1, (1, 1))] j := by
    fin_cases j <;> rfl
  simp only [← coordinates.injective.eq_iff, reindexUnitary, Matrix.submatrix_apply]
  rw [hc, hc]
  rcases h : coordinates u with ⟨a, g, kbit⟩
  fin_cases i <;> fin_cases a <;> fin_cases g <;> fin_cases kbit <;>
    norm_num [pauliUnitary, Qubit.X, Qubit.Z, Matrix.kroneckerMap_apply, h, permuted, sign]

private theorem exterior_unchanged (i : Fin 4) :
    ∀ v, v ∉ S → c i v = c (permuted i) v := by
  fin_cases i <;> decide

private theorem basis_action (i : Fin 4) :
    asMap (liftLocal S (reindexUnitary coordinates pauliUnitary).val) (b i) =
      sign i • b (permuted i) := by
  ext x
  change asMap (liftLocal S (reindexUnitary coordinates pauliUnitary).val) (b i) x =
    sign i * b (permuted i) x
  rw [asMap_apply]
  simp only [b, productGround, PiLp.single_apply, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  change (if ∀ v, v ∉ S → x v = c i v then
    (reindexUnitary coordinates pauliUnitary).val (restriction x) (restriction (c i))
    else 0) = if x = c (permuted i) then sign i else 0
  rw [local_column]
  have heq : (∀ v, v ∉ S → x v = c i v) ∧
      restriction x = restriction (c (permuted i)) ↔ x = c (permuted i) := by
    constructor
    · rintro ⟨he, hl⟩
      funext v
      by_cases hv : v ∈ S
      · exact congrFun hl ⟨v, hv⟩
      · exact (he v hv).trans (exterior_unchanged i v hv)
    · rintro rfl
      exact ⟨fun v hv => (exterior_unchanged i v hv).symm, rfl⟩
  simp only [← heq, ite_and]

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem coherent_superposition : p = r • (b 0 + b 1) ∧ m = r • (b 2 - b 3) := by
  rw [p, m, threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    cluster_superposition, threeBoxClusterPartner]
  unfold r
  constructor <;> module

private theorem k_exchanges : kGate.apply p = m ∧ kGate.apply m = p := by
  change asMap (liftLocal S (reindexUnitary coordinates pauliUnitary).val) p = m ∧
    asMap (liftLocal S (reindexUnitary coordinates pauliUnitary).val) m = p
  rw [coherent_superposition.1, coherent_superposition.2]
  simp only [map_smul, map_add, map_sub]
  have h0 := basis_action 0
  have h1 := basis_action 1
  have h2 := basis_action 2
  have h3 := basis_action 3
  norm_num [sign, permuted] at h0 h1 h2 h3
  rw [h0, h1, h2, h3]
  constructor <;> module

private theorem h_exchanges : threeBoxClusterLogicalXGate.apply p = m ∧
    threeBoxClusterLogicalXGate.apply m = p := by
  constructor
  · simpa only [one_smul, zero_smul, add_zero, zero_add] using
      (threeBoxClusterLogicalPauli_action 1 0).2.1
  · simpa only [one_smul, zero_smul, add_zero, zero_add] using
      (threeBoxClusterLogicalPauli_action 0 1).2.1

/-- A single exact coherent transition already requires the full eligible support criterion. -/
theorem threeBoxClusterLogicalX_support_eligible {T : Operator 3 2}
    {A : Finset (Vertex 3)} (hT : SupportedOn T A)
    (hp : asMap T threeBoxClusterCoherentPlus = threeBoxClusterCoherentMinus) :
    (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  by_contra hn
  obtain ⟨a, rfl⟩ := hT
  have hk := congrArg (fun v => coefficientMatrix v A) hp
  rw [coefficientMatrix_liftLocal] at hk
  have hz := ((threeBoxClusterCoherent_cross_reducedDensity_zero_iff A).mpr hn).1
  have hm : reducedDensity threeBoxClusterCoherentMinus A = 0 := by
    change coefficientMatrix m A * (coefficientMatrix m A).conjTranspose = 0
    calc
      _ = (a * coefficientMatrix p A) * (coefficientMatrix m A).conjTranspose :=
        congrArg (fun X => X * (coefficientMatrix m A).conjTranspose) hk.symm
      _ = a * (coefficientMatrix p A * (coefficientMatrix m A).conjTranspose) :=
        Matrix.mul_assoc _ _ _
      _ = 0 := by rw [hz, Matrix.mul_zero]
  have ht := reducedDensity_trace_re threeBoxClusterCoherentMinus A
  rw [hm, Matrix.trace_zero, Complex.zero_re,
    threeBoxClusterCoherent_norm_orthogonal.2.1] at ht
  norm_num at ht

/-- An actual full local unitary exchanges both columns exactly on the eligible regions. -/
theorem threeBoxClusterLogicalXGate_exists_iff (A : Finset (Vertex 3)) :
    (∃ g : LocalGate 3 2, g.support ⊆ A ∧
      g.apply threeBoxClusterCoherentPlus = threeBoxClusterCoherentMinus ∧
      g.apply threeBoxClusterCoherentMinus = threeBoxClusterCoherentPlus) ↔
      (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  constructor
  · rintro ⟨g, hsub, hp, _⟩
    have hg : SupportedOn (liftLocal g.support g.unitary.val) g.support := ⟨_, rfl⟩
    exact threeBoxClusterLogicalX_support_eligible (hg.mono hsub) hp
  · rintro ⟨hF, hG, hH | hK⟩
    · refine ⟨threeBoxClusterLogicalXGate, ?_, h_exchanges⟩
      simpa only [threeBoxClusterLogicalXGate, Finset.insert_subset_iff,
        Finset.singleton_subset_iff] using And.intro hF (And.intro hG hH)
    · refine ⟨kGate, ?_, k_exchanges⟩
      simpa only [kGate, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
        And.intro hF (And.intro hG hK)

-- Both minimal branches are attained by full unitaries, not only transition expectations.
example :
    (∃ g : LocalGate 3 2, g.support = {(1, 2), (1, 1), (0, 1)} ∧
      g.apply p = m ∧ g.apply m = p) ∧
    (∃ g : LocalGate 3 2, g.support = {(1, 2), (1, 1), (0, 0)} ∧
      g.apply p = m ∧ g.apply m = p) := by
  exact ⟨⟨threeBoxClusterLogicalXGate, rfl, h_exchanges⟩, ⟨kGate, rfl, k_exchanges⟩⟩

-- Keeping F, G and every spectator still cannot replace the missing H/K support.
example : (({(0, 1), (0, 0)}ᶜ : Finset (Vertex 3)).card = 7) ∧
    ∀ T : Operator 3 2, SupportedOn T ({(0, 1), (0, 0)}ᶜ) → asMap T p ≠ m := by
  refine ⟨by decide, ?_⟩
  intro T hT hp
  exact (by decide : ¬ ((1, 2) ∈ ({(0, 1), (0, 0)}ᶜ : Finset (Vertex 3)) ∧
    (1, 1) ∈ ({(0, 1), (0, 0)}ᶜ : Finset (Vertex 3)) ∧
    ((0, 1) ∈ ({(0, 1), (0, 0)}ᶜ : Finset (Vertex 3)) ∨
      (0, 0) ∈ ({(0, 1), (0, 0)}ᶜ : Finset (Vertex 3)))))
    (threeBoxClusterLogicalX_support_eligible hT hp)

-- Either omitted logical-copy site prevents even one-way action on eight retained sites.
example : ∀ t ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3)),
    ({t}ᶜ : Finset (Vertex 3)).card = 8 ∧
    ∀ T : Operator 3 2, SupportedOn T ({t}ᶜ) → asMap T p ≠ m := by
  intro t ht
  simp only [Finset.mem_insert, Finset.mem_singleton] at ht
  rcases ht with rfl | rfl <;> refine ⟨by decide, ?_⟩
  · intro T hT hp
    exact (Finset.mem_compl.mp (threeBoxClusterLogicalX_support_eligible hT hp).1)
      (Finset.mem_singleton_self _)
  · intro T hT hp
    exact (Finset.mem_compl.mp (threeBoxClusterLogicalX_support_eligible hT hp).2.1)
      (Finset.mem_singleton_self _)

-- Singleton logical Z is nontrivial; the X support theorem is not a distance-three claim.
example : threeBoxClusterPhaseGate.support.card = 1 ∧
    threeBoxClusterPhaseGate.apply p = p ∧ threeBoxClusterPhaseGate.apply m = -m :=
  ⟨by decide, threeBoxClusterCoherent_phase_eigen_expectation.1,
    threeBoxClusterCoherent_phase_eigen_expectation.2.1⟩

#check threeBoxClusterLogicalX_support_eligible
#check threeBoxClusterLogicalXGate_exists_iff
assert_pure_kernel threeBoxClusterLogicalX_support_eligible
assert_pure_kernel threeBoxClusterLogicalXGate_exists_iff
#print axioms threeBoxClusterLogicalX_support_eligible
#print axioms threeBoxClusterLogicalXGate_exists_iff
end PhysProof.GridAreaLaw
