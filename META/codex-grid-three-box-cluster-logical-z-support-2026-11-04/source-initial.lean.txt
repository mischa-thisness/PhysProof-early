import PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification

/-!
# Exact supports for a logical phase on the coherent cluster code

A supported complex operator assigning distinct eigenvalues to the actual
coherent-plus and coherent-minus vectors requires F, G, or both H and K.
Conversely, those regions contain a full local unitary with logical Z action:
the existing Z_F, the actual Z_G, or the full four-dimensional X_H tensor X_K.
The HK operator also exchanges the unused local patterns 01 and 10; it is not
the sparse two-pattern observable used to distinguish the marginals.

Necessity uses the full complex trace pairing, so no Hermiticity, real
spectrum, or unitary assumption is imposed on the competing operator. The
private diagonal and finite-column proofs adapt CoherentPair and LogicalPauli.
This classifies one fixed code action, not generic code distance, elementary
gate arity, circuit depth, or a recovery channel.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
open Kronecker
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev p := threeBoxClusterCoherentPlus
private abbrev m := threeBoxClusterCoherentMinus
private def r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private abbrev G : Finset (Vertex 3) := {(1, 1)}
private abbrev HK : Finset (Vertex 3) := {(0, 1), (0, 0)}

private def gPhase : RegionConfiguration 2 G → ℂ :=
  fun x => if x ⟨(1, 1), by decide⟩ = 0 then 1 else -1

private theorem gPhase_unitary : Matrix.diagonal gPhase ∈
    Matrix.unitaryGroup (RegionConfiguration 2 G) ℂ := by
  classical
  rw [Matrix.mem_unitaryGroup_iff', Matrix.star_eq_conjTranspose,
    Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext x y
  by_cases hxy : x = y
  · subst y
    by_cases hx : x ⟨(1, 1), by decide⟩ = 0 <;> simp [gPhase, hx]
  · simp [hxy]

private def gGate : LocalGate 3 2 where
  support := {(1, 1)}
  unitary := ⟨Matrix.diagonal gPhase, gPhase_unitary⟩

private theorem g_apply (ψ : State 3 2) (x : Configuration 3 2) :
    gGate.apply ψ x = (if x (1, 1) = 0 then (1 : ℂ) else -1) * ψ x := by
  change asMap (liftLocal G (Matrix.diagonal gPhase)) ψ x = _
  rw [liftLocal_diagonal]
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ ψ) x |>.trans
    (by simp [Matrix.mulVec_diagonal, gPhase])

private theorem g_basis (i : Fin 4) :
    gGate.apply (b i) = (if i < 2 then (1 : ℂ) else -1) • b i := by
  ext x
  change gGate.apply (b i) x = (if i < 2 then (1 : ℂ) else -1) * b i x
  rw [g_apply]
  have hbit : c i (1, 1) = if i < 2 then 0 else 1 := by fin_cases i <;> rfl
  by_cases hx : x = c i
  · subst x
    rw [hbit]
    by_cases hi : i < 2 <;> simp [hi]
  · simp [b, productGround, hx]

private def restriction (x : Configuration 3 2) : RegionConfiguration 2 HK := fun v => x v.val

private def coordinates : RegionConfiguration 2 HK ≃ Fin 2 × Fin 2 where
  toFun x := (x ⟨(0, 1), by decide⟩, x ⟨(0, 0), by decide⟩)
  invFun x := fun v => if v.val = (0, 1) then x.1 else x.2
  left_inv x := by
    funext ⟨v, hv⟩
    simp only [HK, Finset.mem_insert, Finset.mem_singleton] at hv
    rcases hv with rfl | rfl <;> simp
  right_inv x := by simp

private def xxUnitary : Matrix.unitaryGroup (Fin 2 × Fin 2) ℂ :=
  ⟨Qubit.X.val ⊗ₖ Qubit.X.val,
    Matrix.kronecker_mem_unitary Qubit.X.property Qubit.X.property⟩

private def hkGate : LocalGate 3 2 where
  support := {(0, 1), (0, 0)}
  unitary := reindexUnitary coordinates xxUnitary

private def permuted (i : Fin 4) : Fin 4 := ![1, 0, 3, 2] i

private theorem hk_column (i : Fin 4) (u : RegionConfiguration 2 HK) :
    (reindexUnitary coordinates xxUnitary).val u (restriction (c i)) =
      if u = restriction (c (permuted i)) then 1 else 0 := by
  have hc (j : Fin 4) : coordinates (restriction (c j)) =
      ![(0, 0), (1, 1), (0, 0), (1, 1)] j := by
    fin_cases j <;> rfl
  simp only [← coordinates.injective.eq_iff, reindexUnitary, Matrix.submatrix_apply]
  rw [hc, hc]
  rcases h : coordinates u with ⟨a, kbit⟩
  fin_cases i <;> fin_cases a <;> fin_cases kbit <;>
    norm_num [xxUnitary, Qubit.X, Matrix.kroneckerMap_apply, h, permuted]

private theorem hk_exterior (i : Fin 4) :
    ∀ v, v ∉ HK → c i v = c (permuted i) v := by
  fin_cases i <;> decide

private theorem hk_basis (i : Fin 4) : hkGate.apply (b i) = b (permuted i) := by
  ext x
  change asMap (liftLocal HK (reindexUnitary coordinates xxUnitary).val) (b i) x = _
  rw [asMap_apply]
  simp only [b, productGround, PiLp.single_apply, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  change (if ∀ v, v ∉ HK → x v = c i v then
    (reindexUnitary coordinates xxUnitary).val (restriction x) (restriction (c i))
    else 0) = if x = c (permuted i) then 1 else 0
  rw [hk_column]
  have heq : (∀ v, v ∉ HK → x v = c i v) ∧
      restriction x = restriction (c (permuted i)) ↔ x = c (permuted i) := by
    constructor
    · rintro ⟨he, hl⟩
      funext v
      by_cases hv : v ∈ HK
      · exact congrFun hl ⟨v, hv⟩
      · exact (he v hv).trans (hk_exterior i v hv)
    · rintro rfl
      exact ⟨fun v hv => (hk_exterior i v hv).symm, rfl⟩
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

private theorem g_signs : gGate.apply p = p ∧ gGate.apply m = -m := by
  have h0 := g_basis 0
  have h1 := g_basis 1
  have h2 := g_basis 2
  have h3 := g_basis 3
  norm_num at h0 h1 h2 h3
  change asMap _ p = p ∧ asMap _ m = -m
  rw [coherent_superposition.1, coherent_superposition.2]
  simp only [map_smul, map_add, map_sub]
  change _ • (gGate.apply (b 0) + gGate.apply (b 1)) = _ ∧
    _ • (gGate.apply (b 2) - gGate.apply (b 3)) = _
  rw [h0, h1, h2, h3]
  constructor <;> module

private theorem hk_signs : hkGate.apply p = p ∧ hkGate.apply m = -m := by
  have h0 := hk_basis 0
  have h1 := hk_basis 1
  have h2 := hk_basis 2
  have h3 := hk_basis 3
  norm_num [permuted] at h0 h1 h2 h3
  change asMap _ p = p ∧ asMap _ m = -m
  rw [coherent_superposition.1, coherent_superposition.2]
  simp only [map_smul, map_add, map_sub]
  change _ • (hkGate.apply (b 0) + hkGate.apply (b 1)) = _ ∧
    _ • (hkGate.apply (b 2) - hkGate.apply (b 3)) = _
  rw [h0, h1, h2, h3]
  constructor <;> module

/-- Distinct complex eigenvalues require actual local distinction of the two code columns. -/
theorem threeBoxCluster_supported_distinct_eigenvalues_eligible {T : Operator 3 2}
    {A : Finset (Vertex 3)} {α β : ℂ} (hT : SupportedOn T A)
    (hp : asMap T threeBoxClusterCoherentPlus = α • threeBoxClusterCoherentPlus)
    (hm : asMap T threeBoxClusterCoherentMinus = β • threeBoxClusterCoherentMinus)
    (hne : α ≠ β) :
    (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  apply (threeBoxClusterCoherent_reducedDensity_ne_iff A).mp
  intro hred
  obtain ⟨a, rfl⟩ := hT
  have he : inner ℂ p (asMap (liftLocal A a) p) =
      inner ℂ m (asMap (liftLocal A a) m) := by
    rw [inner_liftLocal_eq_trace_reducedDensity, inner_liftLocal_eq_trace_reducedDensity, hred]
  rw [hp, hm] at he
  apply hne
  simpa [inner_smul_right, inner_self_eq_norm_sq_to_K,
    threeBoxClusterCoherent_norm_orthogonal.1, threeBoxClusterCoherent_norm_orthogonal.2.1] using he

private theorem z_eligible {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A) (hp : asMap T p = p) (hm : asMap T m = -m) :
    (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  exact threeBoxCluster_supported_distinct_eigenvalues_eligible hT
    (α := 1) (β := -1) (by simpa using hp) (by simpa using hm) (by norm_num)

/-- Full local logical Z is attainable exactly on the distinguishing coherent regions. -/
theorem threeBoxClusterLogicalZGate_exists_iff (A : Finset (Vertex 3)) :
    (∃ g : LocalGate 3 2, g.support ⊆ A ∧
      g.apply threeBoxClusterCoherentPlus = threeBoxClusterCoherentPlus ∧
      g.apply threeBoxClusterCoherentMinus = -threeBoxClusterCoherentMinus) ↔
      (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  constructor
  · rintro ⟨g, hsub, hp, hm⟩
    have hg : SupportedOn (liftLocal g.support g.unitary.val) g.support := ⟨_, rfl⟩
    exact z_eligible (hg.mono hsub) hp hm
  · rintro (hF | hG | ⟨hH, hK⟩)
    · refine ⟨threeBoxClusterPhaseGate, ?_,
        threeBoxClusterCoherent_phase_eigen_expectation.1,
        threeBoxClusterCoherent_phase_eigen_expectation.2.1⟩
      simpa only [threeBoxClusterPhaseGate, Finset.singleton_subset_iff] using hF
    · refine ⟨gGate, ?_, g_signs⟩
      simpa only [gGate, Finset.singleton_subset_iff] using hG
    · refine ⟨hkGate, ?_, hk_signs⟩
      simpa only [hkGate, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
        And.intro hH hK

-- All three inclusion-minimal supports are inhabited by full local unitaries.
example :
    (∃ g : LocalGate 3 2, g.support = {(1, 2)} ∧ g.apply p = p ∧ g.apply m = -m) ∧
    (∃ g : LocalGate 3 2, g.support = {(1, 1)} ∧ g.apply p = p ∧ g.apply m = -m) ∧
    (∃ g : LocalGate 3 2, g.support = {(0, 1), (0, 0)} ∧ g.apply p = p ∧ g.apply m = -m) :=
  ⟨⟨threeBoxClusterPhaseGate, rfl, threeBoxClusterCoherent_phase_eigen_expectation.1,
      threeBoxClusterCoherent_phase_eigen_expectation.2.1⟩,
    ⟨gGate, rfl, g_signs⟩, ⟨hkGate, rfl, hk_signs⟩⟩

-- Both maximal private six-site regions forbid even arbitrary complex logical Z operators.
example : ∀ t ∈ ({(0, 1), (0, 0)} : Finset (Vertex 3)),
    ({(1, 2), (1, 1), t}ᶜ : Finset (Vertex 3)).card = 6 ∧
    ∀ T : Operator 3 2, SupportedOn T ({(1, 2), (1, 1), t}ᶜ) →
      ¬ (asMap T p = p ∧ asMap T m = -m) := by
  intro t ht
  simp only [Finset.mem_insert, Finset.mem_singleton] at ht
  rcases ht with rfl | rfl <;> refine ⟨by decide, ?_⟩
  · intro T hT ⟨hp, hm⟩
    simpa using z_eligible hT hp hm
  · intro T hT ⟨hp, hm⟩
    simpa using z_eligible hT hp hm

-- H and K alone fail, even though their pair supports the full XX representative.
example : ∀ t ∈ ({(0, 1), (0, 0)} : Finset (Vertex 3)),
    ∀ T : Operator 3 2, SupportedOn T {t} → ¬ (asMap T p = p ∧ asMap T m = -m) := by
  intro t ht
  simp only [Finset.mem_insert, Finset.mem_singleton] at ht
  rcases ht with rfl | rfl
  · intro T hT ⟨hp, hm⟩
    simpa using z_eligible hT hp hm
  · intro T hT ⟨hp, hm⟩
    simpa using z_eligible hT hp hm

-- The attained HK gate acts on all complex coefficients, including nonreal superpositions.
example (α β : ℂ) : hkGate.apply (α • p + β • m) = α • p - β • m := by
  change asMap _ (α • p + β • m) = _
  simp only [map_add, map_smul]
  change α • hkGate.apply p + β • hkGate.apply m = _
  rw [hk_signs.1, hk_signs.2]
  module

#check threeBoxCluster_supported_distinct_eigenvalues_eligible
#check threeBoxClusterLogicalZGate_exists_iff
assert_pure_kernel threeBoxCluster_supported_distinct_eigenvalues_eligible
assert_pure_kernel threeBoxClusterLogicalZGate_exists_iff
#print axioms threeBoxCluster_supported_distinct_eigenvalues_eligible
#print axioms threeBoxClusterLogicalZGate_exists_iff
end PhysProof.GridAreaLaw
