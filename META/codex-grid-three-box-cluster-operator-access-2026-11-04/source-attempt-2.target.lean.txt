import PhysProof.Targets.GridThreeBoxClusterLogicalSupport
import PhysProof.Targets.GridThreeBoxClusterLogicalZSupport

/-!
# Exact regional access to logical operators

For the actual coherent cluster code, arbitrary supported complex operators have
vanishing off-diagonal compression outside the X-eligible regions, and equal
compression diagonals outside the Z-eligible regions. These constraints exactly
characterize matrices that admit a supported representative with the stated
full action on both code columns. The construction uses the earned full local
X and Z gates, sums, complex scalar multiples and products on the same support.

Compression alone does not assert that a physical operator preserves the code.
The actual one-site Z_H has zero compression, while its square compresses to the
identity. Thus compression is not claimed to preserve arbitrary multiplication.
The finite branch calculation and polarized trace helper adapt the proved
CoherentRegionClassification and GridLocalExpectations arguments. This is a
fixed-code operator classification, not a gate-depth or general code-distance claim.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev p := threeBoxClusterCoherentPlus
private abbrev m := threeBoxClusterCoherentMinus

/-- The actual two-column compression; no code-preservation premise is imposed. -/
def threeBoxClusterCodeCompression (T : Operator 3 2) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![inner ℂ threeBoxClusterCoherentPlus (asMap T threeBoxClusterCoherentPlus),
     inner ℂ threeBoxClusterCoherentPlus (asMap T threeBoxClusterCoherentMinus);
     inner ℂ threeBoxClusterCoherentMinus (asMap T threeBoxClusterCoherentPlus),
     inner ℂ threeBoxClusterCoherentMinus (asMap T threeBoxClusterCoherentMinus)]

private theorem inner_eq_trace_coefficients (Ω Ψ : State 3 2) (A : Finset (Vertex 3)) :
    inner ℂ Ω Ψ = Matrix.trace
      (coefficientMatrix Ψ A * (coefficientMatrix Ω A).conjTranspose) := by
  classical
  change (∑ x : Configuration 3 2, Ψ x * star (Ω x)) = _
  rw [← (configurationEquiv A).sum_comp
    (fun x : Configuration 3 2 => Ψ x * star (Ω x))]
  simp only [Fintype.sum_prod_type, Matrix.trace]
  rfl

private theorem inner_liftLocal_eq_trace_cross (Ω Ψ : State 3 2)
    (A : Finset (Vertex 3))
    (a : Matrix (RegionConfiguration 2 A) (RegionConfiguration 2 A) ℂ) :
    inner ℂ Ω (asMap (liftLocal A a) Ψ) =
      Matrix.trace (a * (coefficientMatrix Ψ A * (coefficientMatrix Ω A).conjTranspose)) := by
  rw [inner_eq_trace_coefficients Ω _ A, coefficientMatrix_liftLocal, Matrix.mul_assoc]

/-- Necessary compression constraints hold for every complex supported operator. -/
theorem threeBoxCluster_supported_compression_constraints
    {T : Operator 3 2} {A : Finset (Vertex 3)} (hT : SupportedOn T A) :
    (¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) →
      threeBoxClusterCodeCompression T 0 1 = 0 ∧
      threeBoxClusterCodeCompression T 1 0 = 0) ∧
    (¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) →
      threeBoxClusterCodeCompression T 0 0 =
      threeBoxClusterCodeCompression T 1 1) := by
  obtain ⟨a, rfl⟩ := hT
  constructor
  · intro hn
    obtain ⟨hpm, hmp⟩ := (threeBoxClusterCoherent_cross_reducedDensity_zero_iff A).mpr hn
    change inner ℂ p (asMap (liftLocal A a) m) = 0 ∧
      inner ℂ m (asMap (liftLocal A a) p) = 0
    rw [inner_liftLocal_eq_trace_cross, inner_liftLocal_eq_trace_cross,
      hpm, hmp, Matrix.mul_zero, Matrix.trace_zero]
    exact ⟨rfl, rfl⟩
  · intro hn
    have he : reducedDensity p A = reducedDensity m A := by
      by_contra hne
      exact hn ((threeBoxClusterCoherent_reducedDensity_ne_iff A).mp hne)
    change inner ℂ p (asMap (liftLocal A a) p) = inner ℂ m (asMap (liftLocal A a) m)
    rw [inner_liftLocal_eq_trace_reducedDensity, inner_liftLocal_eq_trace_reducedDensity, he]

private theorem inner_pm : inner ℂ p m = 0 := threeBoxClusterCoherent_norm_orthogonal.2.2
private theorem inner_mp : inner ℂ m p = 0 := by
  rw [← inner_conj_symm, inner_pm]
  simp
private theorem inner_pp : inner ℂ p p = 1 := by
  simp [inner_self_eq_norm_sq_to_K, p, threeBoxClusterCoherent_norm_orthogonal.1]
private theorem inner_mm : inner ℂ m m = 1 := by
  simp [inner_self_eq_norm_sq_to_K, m, threeBoxClusterCoherent_norm_orthogonal.2.1]

private theorem compression_of_action (T : Operator 3 2) (M : Matrix (Fin 2) (Fin 2) ℂ)
    (hp : asMap T p = M 0 0 • p + M 1 0 • m)
    (hm : asMap T m = M 0 1 • p + M 1 1 • m) :
    threeBoxClusterCodeCompression T = M := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [threeBoxClusterCodeCompression, hp, hm, inner_pm, inner_mp,
      threeBoxClusterCoherent_norm_orthogonal.1, threeBoxClusterCoherent_norm_orthogonal.2.1]

private theorem supported_one (A : Finset (Vertex 3)) : SupportedOn (1 : Operator 3 2) A :=
  ⟨1, (liftLocal_one A).symm⟩
private theorem supported_smul {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A) (z : ℂ) : SupportedOn (z • T) A := by
  obtain ⟨a, rfl⟩ := hT
  exact ⟨z • a, (liftLocal_smul A z a).symm⟩

private theorem op_add (T U : Operator 3 2) (ψ : State 3 2) :
    asMap (T + U) ψ = asMap T ψ + asMap U ψ := by simp [asMap]
private theorem op_smul (z : ℂ) (T : Operator 3 2) (ψ : State 3 2) :
    asMap (z • T) ψ = z • asMap T ψ := by simp [asMap]
private theorem op_mul (T U : Operator 3 2) (ψ : State 3 2) :
    asMap (T * U) ψ = asMap T (asMap U ψ) := by simp [asMap]
private theorem op_one (ψ : State 3 2) : asMap (1 : Operator 3 2) ψ = ψ := by simp [asMap]

/-- These constraints exactly characterize supported actions preserving both code columns. -/
theorem threeBoxCluster_supported_code_action_iff
    (A : Finset (Vertex 3)) (M : Matrix (Fin 2) (Fin 2) ℂ) :
    (∃ T : Operator 3 2, SupportedOn T A ∧
      asMap T threeBoxClusterCoherentPlus =
        M 0 0 • threeBoxClusterCoherentPlus + M 1 0 • threeBoxClusterCoherentMinus ∧
      asMap T threeBoxClusterCoherentMinus =
        M 0 1 • threeBoxClusterCoherentPlus + M 1 1 • threeBoxClusterCoherentMinus) ↔
    (¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) →
      M 0 1 = 0 ∧ M 1 0 = 0) ∧
    (¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) →
      M 0 0 = M 1 1) := by
  classical
  constructor
  · rintro ⟨T, hT, hp, hm⟩
    have hc := threeBoxCluster_supported_compression_constraints hT
    rwa [compression_of_action T M hp hm] at hc
  · rintro ⟨hoff, hdiag⟩
    by_cases hE : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)
    · obtain ⟨x, hxA, hxp, hxm⟩ := (threeBoxClusterLogicalXGate_exists_iff A).mpr hE
      obtain ⟨z, hzA, hzp, hzm⟩ :=
        (threeBoxClusterLogicalZGate_exists_iff A).mpr (Or.inl hE.1)
      let X : Operator 3 2 := liftLocal x.support x.unitary.val
      let Z : Operator 3 2 := liftLocal z.support z.unitary.val
      have hx : SupportedOn X A := (show SupportedOn X x.support from ⟨_, rfl⟩).mono hxA
      have hz : SupportedOn Z A := (show SupportedOn Z z.support from ⟨_, rfl⟩).mono hzA
      change asMap X p = m at hxp
      change asMap X m = p at hxm
      change asMap Z p = p at hzp
      change asMap Z m = -m at hzm
      refine ⟨((M 0 0 + M 1 1) / 2) • 1 + ((M 0 0 - M 1 1) / 2) • Z +
        ((M 0 1 + M 1 0) / 2) • X + ((M 0 1 - M 1 0) / 2) • (Z * X),
        (((supported_smul (supported_one A) _).add (supported_smul hz _)).add
          (supported_smul hx _)).add (supported_smul (hz.mul hx) _), ?_, ?_⟩ <;>
        simp only [op_add, op_smul, op_mul, op_one, hxp, hxm, hzp, hzm] <;> module
    · obtain ⟨h01, h10⟩ := hoff hE
      by_cases hC : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)
      · obtain ⟨z, hzA, hzp, hzm⟩ := (threeBoxClusterLogicalZGate_exists_iff A).mpr hC
        let Z : Operator 3 2 := liftLocal z.support z.unitary.val
        have hz : SupportedOn Z A := (show SupportedOn Z z.support from ⟨_, rfl⟩).mono hzA
        change asMap Z p = p at hzp
        change asMap Z m = -m at hzm
        refine ⟨((M 0 0 + M 1 1) / 2) • 1 + ((M 0 0 - M 1 1) / 2) • Z,
          (supported_smul (supported_one A) _).add (supported_smul hz _), ?_, ?_⟩ <;>
          simp only [op_add, op_smul, op_one, hzp, hzm, h01, h10, zero_smul, add_zero,
            zero_add] <;> module
      · have hd := hdiag hC
        refine ⟨M 0 0 • 1, supported_smul (supported_one A) _, ?_, ?_⟩ <;>
          simp only [op_smul, op_one, h01, h10, hd, zero_smul, add_zero, zero_add]

-- The empty region admits every scalar action but not distinct diagonal actions.
example :
    (∀ a : ℂ, ∃ T : Operator 3 2, SupportedOn T ∅ ∧
      asMap T p = a • p ∧ asMap T m = a • m) ∧
    ¬ (∃ T : Operator 3 2, SupportedOn T ∅ ∧ asMap T p = p ∧ asMap T m = -m) := by
  constructor
  · intro a
    exact ⟨a • 1, supported_smul (supported_one ∅) a,
      by rw [op_smul, op_one], by rw [op_smul, op_one]⟩
  · rintro ⟨T, hT, hp, hm⟩
    have hc := (threeBoxCluster_supported_compression_constraints hT).2 (by simp)
    change inner ℂ p (asMap T p) = inner ℂ m (asMap T m) at hc
    rw [hp, hm, inner_neg_right, inner_pp, inner_mm] at hc
    norm_num at hc

-- F attains a distinct diagonal action, but cannot realize the non-Hermitian matrix unit E01.
example :
    (∃ T : Operator 3 2, SupportedOn T {(1, 2)} ∧ asMap T p = p ∧ asMap T m = -m) ∧
    ¬ (∃ T : Operator 3 2, SupportedOn T {(1, 2)} ∧ asMap T p = 0 ∧ asMap T m = p) := by
  constructor
  · obtain ⟨g, hA, hp, hm⟩ := (threeBoxClusterLogicalZGate_exists_iff {(1, 2)}).mpr (by simp)
    exact ⟨liftLocal g.support g.unitary.val,
      (show SupportedOn (liftLocal g.support g.unitary.val) g.support from ⟨_, rfl⟩).mono hA,
      hp, hm⟩
  · rintro ⟨T, hT, _, hm⟩
    have hc := ((threeBoxCluster_supported_compression_constraints hT).1 (by simp)).1
    change inner ℂ p (asMap T m) = 0 at hc
    rw [hm, inner_pp] at hc
    norm_num at hc

-- Both minimal eligible triples realize E01 exactly, by an actual non-Hermitian operator.
example : ∀ t ∈ ({(0, 1), (0, 0)} : Finset (Vertex 3)),
    ∃ T : Operator 3 2, SupportedOn T {(1, 2), (1, 1), t} ∧
      asMap T p = 0 ∧ asMap T m = p ∧ ¬ T.IsHermitian := by
  intro t ht
  have hE : (1, 2) ∈ ({(1, 2), (1, 1), t} : Finset (Vertex 3)) ∧
      (1, 1) ∈ ({(1, 2), (1, 1), t} : Finset (Vertex 3)) ∧
      ((0, 1) ∈ ({(1, 2), (1, 1), t} : Finset (Vertex 3)) ∨
        (0, 0) ∈ ({(1, 2), (1, 1), t} : Finset (Vertex 3))) := by
    simp only [Finset.mem_insert, Finset.mem_singleton] at ht
    rcases ht with rfl | rfl <;> simp
  obtain ⟨T, hT, hp, hm⟩ :=
    (threeBoxCluster_supported_code_action_iff {(1, 2), (1, 1), t} !![0, 1; 0, 0]).mpr
      ⟨fun hn => (hn hE).elim, fun hn => (hn (Or.inl hE.1)).elim⟩
  norm_num at hp hm
  refine ⟨T, hT, hp, hm, ?_⟩
  intro hH
  have hs : (asMap T).toLinearMap.IsSymmetric := by
    simpa only [asMap, Matrix.coe_toEuclideanCLM_eq_toEuclideanLin] using
      (Matrix.isSymmetric_toEuclideanLin_iff.mpr hH)
  have h := hs p m
  change inner ℂ (asMap T p) m = inner ℂ p (asMap T m) at h
  rw [hp, hm, inner_zero_left, inner_pp] at h
  norm_num at h

private abbrev H : Finset (Vertex 3) := {(0, 1)}
private def hPhase (u : RegionConfiguration 2 H) : ℂ :=
  if u ⟨(0, 1), by decide⟩ = 0 then 1 else -1
private def zH : Operator 3 2 := liftLocal H (Matrix.diagonal hPhase)
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem plus_superposition : p = r • (b 0 + b 1) := by
  rw [p, threeBoxClusterCoherentPlus, cluster_superposition, threeBoxClusterPartner]
  module

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem zH_pp : inner ℂ p (asMap zH p) = 0 := by
  have h01 : c 0 ≠ c 1 := by decide
  have h10 : c 1 ≠ c 0 := Ne.symm h01
  have hb0 : c 0 (0, 1) = 0 := rfl
  have hb1 : c 1 (0, 1) = 1 := rfl
  rw [plus_superposition]
  simp only [map_smul, map_add, inner_smul_left, inner_smul_right, inner_add_left,
    inner_add_right, basis_energy]
  norm_num [zH, liftLocal_diagonal, Matrix.diagonal_apply, hPhase, h01, h10, hb0, hb1]

private theorem zH_sq : zH * zH = 1 := by
  rw [zH, ← liftLocal_mul, Matrix.diagonal_mul_diagonal]
  have hd : Matrix.diagonal (fun i : RegionConfiguration 2 H => hPhase i * hPhase i) = 1 := by
    ext i j
    by_cases hij : i = j
    · subst j
      simp only [Matrix.diagonal_apply_eq, Matrix.one_apply_eq]
      unfold hPhase
      split_ifs <;> norm_num
    · simp [hij]
  rw [hd, liftLocal_one]

-- Actual Z_H leaks out of the code: zero compression, but its square compresses to identity.
example : SupportedOn zH H ∧ threeBoxClusterCodeCompression zH = 0 ∧
    threeBoxClusterCodeCompression (zH * zH) = 1 := by
  have hs : SupportedOn zH H := ⟨_, rfl⟩
  have hc := threeBoxCluster_supported_compression_constraints hs
  have ho := hc.1 (by simp [H])
  have hd := hc.2 (by simp [H])
  refine ⟨hs, ?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j
    · exact zH_pp
    · exact ho.1
    · exact ho.2
    · exact hd.symm.trans zH_pp
  · rw [zH_sq]
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [threeBoxClusterCodeCompression, op_one, inner_pm, inner_mp,
        threeBoxClusterCoherent_norm_orthogonal.1, threeBoxClusterCoherent_norm_orthogonal.2.1]

#check threeBoxClusterCodeCompression
#check threeBoxCluster_supported_compression_constraints
#check threeBoxCluster_supported_code_action_iff
assert_pure_kernel threeBoxClusterCodeCompression
assert_pure_kernel threeBoxCluster_supported_compression_constraints
assert_pure_kernel threeBoxCluster_supported_code_action_iff
#print axioms threeBoxClusterCodeCompression
#print axioms threeBoxCluster_supported_compression_constraints
#print axioms threeBoxCluster_supported_code_action_iff
end PhysProof.GridAreaLaw
