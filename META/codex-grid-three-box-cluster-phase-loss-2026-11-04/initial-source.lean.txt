import PhysProof.Targets.GridThreeBoxClusterCodePrivacy
import PhysProof.Targets.GridThreeBoxClusterRegionClassification

/-!
# Exact loss of coherent phase on the nonrecoverable cluster regions

The two ordered partial traces of the actual coherent cross terms vanish
exactly when the region does not contain F, G and at least one of H or K.
Consequently every complex superposition has the exact diagonal mixture of
the two coherent marginals on such a region, without a normalization premise.
This includes regions that retain the coherent classical label: phase loss
does not assert equality of the two diagonal marginals.

Missing F or G kills each cross entry. When H and K are both omitted, the
two exterior sectors cancel separately in each ordered cross term. The
branch expansions follow CodePrivacy and the paired-entry calculation in
RegionClassification; the polarized trace bridge follows LocalExpectations.
Equal original plus/minus marginals alone would not justify this conclusion
for arbitrary states. No generic QEC or mixed/reference recovery is asserted.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev p := threeBoxClusterCoherentPlus
private abbrev m := threeBoxClusterCoherentMinus
private abbrev r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private abbrev seven : Finset (Vertex 3) := ({(0, 1), (0, 0)} : Finset (Vertex 3))ᶜ

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem coherent_superposition :
    p = r • (b 0 + b 1) ∧ m = r • (b 2 - b 3) := by
  dsimp only [p, m]
  rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    cluster_superposition, threeBoxClusterPartner]
  constructor <;> module

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem missing_cross_terms_zero {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A) (t : Vertex 3) (ht : t = (1, 2) ∨ t = (1, 1))
    (hnot : t ∉ A) : inner ℂ p (asMap T m) = 0 ∧ inner ℂ m (asMap T p) = 0 := by
  have hz (i j : Fin 4) (hij : c i t ≠ c j t) : T (c i) (c j) = 0 := by
    obtain ⟨a, rfl⟩ := hT
    apply ite_eq_right
    intro hext
    exact hij (hext t hnot)
  rw [coherent_superposition.1, coherent_superposition.2]
  constructor <;>
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy,
      hz 0 2 (by rcases ht with rfl | rfl <;> decide),
      hz 0 3 (by rcases ht with rfl | rfl <;> decide),
      hz 1 2 (by rcases ht with rfl | rfl <;> decide),
      hz 1 3 (by rcases ht with rfl | rfl <;> decide),
      hz 2 0 (by rcases ht with rfl | rfl <;> decide),
      hz 2 1 (by rcases ht with rfl | rfl <;> decide),
      hz 3 0 (by rcases ht with rfl | rfl <;> decide),
      hz 3 1 (by rcases ht with rfl | rfl <;> decide),
      sub_zero, add_zero, mul_zero]

private theorem seven_cross_terms_zero {T : Operator 3 2} (hT : SupportedOn T seven) :
    inner ℂ p (asMap T m) = 0 ∧ inner ℂ m (asMap T p) = 0 := by
  have hz (i j : Fin 4) (hij : c i (0, 1) ≠ c j (0, 1)) : T (c i) (c j) = 0 := by
    obtain ⟨a, rfl⟩ := hT
    apply ite_eq_right
    intro hext
    exact hij (hext (0, 1) (by decide))
  have hp : T (c 0) (c 2) = T (c 1) (c 3) ∧
      T (c 2) (c 0) = T (c 3) (c 1) := by
    obtain ⟨a, rfl⟩ := hT
    have h02 : ∀ v, v ∉ seven → c 0 v = c 2 v := by decide
    have h13 : ∀ v, v ∉ seven → c 1 v = c 3 v := by decide
    have h01 : (fun v : {v // v ∈ seven} => c 0 v.val) =
        (fun v => c 1 v.val) := by decide
    have h23 : (fun v : {v // v ∈ seven} => c 2 v.val) =
        (fun v => c 3 v.val) := by decide
    constructor <;> simp only [liftLocal, ite_eq_left h02, ite_eq_left h13,
      ite_eq_left (fun v hv => (h02 v hv).symm),
      ite_eq_left (fun v hv => (h13 v hv).symm), h01, h23]
  rw [coherent_superposition.1, coherent_superposition.2]
  constructor <;>
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy,
      hz 0 3 (by decide), hz 1 2 (by decide), hz 2 1 (by decide), hz 3 0 (by decide),
      hp.1, hp.2] <;> ring

private theorem cross_terms_zero {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A)
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A))) :
    inner ℂ p (asMap T m) = 0 ∧ inner ℂ m (asMap T p) = 0 := by
  classical
  by_cases hF : (1, 2) ∈ A
  · by_cases hG : (1, 1) ∈ A
    · have hsub : A ⊆ seven := by
        intro v hv
        simp only [seven, Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton]
        rintro (rfl | rfl)
        · exact hA ⟨hF, hG, Or.inl hv⟩
        · exact hA ⟨hF, hG, Or.inr hv⟩
      exact seven_cross_terms_zero (hT.mono hsub)
    · exact missing_cross_terms_zero hT (1, 1) (Or.inr rfl) hG
  · exact missing_cross_terms_zero hT (1, 2) (Or.inl rfl) hF

private theorem inner_eq_trace_coefficientMatrix (Ω Ψ : State 3 2)
    (A : Finset (Vertex 3)) :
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
  rw [inner_eq_trace_coefficientMatrix Ω _ A, coefficientMatrix_liftLocal, Matrix.mul_assoc]

private theorem cross_matrices_zero (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A))) :
    coefficientMatrix p A * (coefficientMatrix m A).conjTranspose = 0 ∧
      coefficientMatrix m A * (coefficientMatrix p A).conjTranspose = 0 := by
  constructor
  · apply Matrix.ext_iff_trace_mul_left.mpr
    intro a
    rw [← inner_liftLocal_eq_trace_cross, Matrix.mul_zero, Matrix.trace_zero]
    exact (cross_terms_zero (show SupportedOn (liftLocal A a) A from ⟨a, rfl⟩) hA).2
  · apply Matrix.ext_iff_trace_mul_left.mpr
    intro a
    rw [← inner_liftLocal_eq_trace_cross, Matrix.mul_zero, Matrix.trace_zero]
    exact (cross_terms_zero (show SupportedOn (liftLocal A a) A from ⟨a, rfl⟩) hA).1

private theorem dephased_of_cross_zero (A : Finset (Vertex 3))
    (hz : coefficientMatrix p A * (coefficientMatrix m A).conjTranspose = 0 ∧
      coefficientMatrix m A * (coefficientMatrix p A).conjTranspose = 0) (α β : ℂ) :
    reducedDensity (α • p + β • m) A =
      ((‖α‖ ^ 2 : ℝ) : ℂ) • reducedDensity p A +
      ((‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity m A := by
  have hs (z : ℂ) : starRingEnd ℂ z * z = ((‖z‖ ^ 2 : ℝ) : ℂ) := by
    rw [Complex.conj_mul', Complex.ofReal_pow]
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  have hpm : inner ℂ p (asMap (liftLocal A a) m) = 0 := by
    rw [inner_liftLocal_eq_trace_cross, hz.2, Matrix.mul_zero, Matrix.trace_zero]
  have hmp : inner ℂ m (asMap (liftLocal A a) p) = 0 := by
    rw [inner_liftLocal_eq_trace_cross, hz.1, Matrix.mul_zero, Matrix.trace_zero]
  rw [Matrix.mul_add, Matrix.mul_smul, Matrix.mul_smul, Matrix.trace_add,
    Matrix.trace_smul, Matrix.trace_smul,
    ← inner_liftLocal_eq_trace_reducedDensity, ← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  simp only [map_add, map_smul, inner_add_left, inner_add_right,
    inner_smul_left, inner_smul_right, hpm, hmp, mul_zero, add_zero, zero_add, smul_eq_mul]
  rw [← hs α, ← hs β]
  ring

private theorem original_reconstruction :
    r • p + r • m = threeBoxClusterState ∧
      r • p + (-r) • m = threeBoxClusterPartner := by
  have hr : r * r = (1 / 2 : ℂ) := by
    rw [← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
    norm_num
  constructor
  · unfold p m threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus
    simp only [smul_add, smul_sub, smul_smul, hr]
    module
  · unfold p m threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus
    simp only [smul_add, smul_sub, smul_smul, neg_mul, hr]
    module

/-- Both ordered cross partial traces vanish exactly outside the recovery region criterion. -/
theorem threeBoxClusterCoherent_cross_reducedDensity_zero_iff (A : Finset (Vertex 3)) :
    (coefficientMatrix threeBoxClusterCoherentPlus A *
        (coefficientMatrix threeBoxClusterCoherentMinus A).conjTranspose = 0 ∧
      coefficientMatrix threeBoxClusterCoherentMinus A *
        (coefficientMatrix threeBoxClusterCoherentPlus A).conjTranspose = 0) ↔
      ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) := by
  constructor
  · intro hz hA
    have hp := dephased_of_cross_zero A hz r r
    have hm := dephased_of_cross_zero A hz r (-r)
    rw [original_reconstruction.1] at hp
    rw [original_reconstruction.2, norm_neg] at hm
    exact ((threeBoxCluster_reducedDensity_ne_iff A).mpr hA) (hp.trans hm.symm)
  · exact cross_matrices_zero A

/-- No relative phase survives in these marginals, for arbitrary complex coefficients. -/
theorem threeBoxClusterCoherent_reducedDensity_dephased
    (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (α β : ℂ) :
    reducedDensity (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) A =
      ((‖α‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentPlus A +
      ((‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentMinus A :=
  dephased_of_cross_zero A
    ((threeBoxClusterCoherent_cross_reducedDensity_zero_iff A).mpr hA) α β

-- Both eight-site complements lose phase, with no bound on the retained region size.
example (α β : ℂ) :
    ({(1, 2)}ᶜ : Finset (Vertex 3)).card = 8 ∧
      ({(1, 1)}ᶜ : Finset (Vertex 3)).card = 8 ∧
      ∀ t ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3)),
        reducedDensity (α • p + β • m) {t}ᶜ =
          ((‖α‖ ^ 2 : ℝ) : ℂ) • reducedDensity p {t}ᶜ +
          ((‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity m {t}ᶜ := by
  refine ⟨by decide, by decide, ?_⟩
  intro t ht
  simp only [Finset.mem_insert, Finset.mem_singleton] at ht
  rcases ht with rfl | rfl <;>
    exact threeBoxClusterCoherent_reducedDensity_dephased _ (by decide) α β

-- Seven retained sites test signed cancellation while the diagonal labels remain different.
example : seven.card = 7 ∧ reducedDensity p seven ≠ reducedDensity m seven ∧
    reducedDensity ((2 : ℂ) • p + Complex.I • m) seven =
      (4 : ℂ) • reducedDensity p seven + reducedDensity m seven := by
  refine ⟨by decide,
    (threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by decide), ?_⟩
  have h := threeBoxClusterCoherent_reducedDensity_dephased seven (by decide) 2 Complex.I
  norm_num at h
  exact h

-- HK retains the coherent Bell-phase label but no coherence between the two code vectors.
example (α β : ℂ) :
    reducedDensity p {(0, 1), (0, 0)} ≠ reducedDensity m {(0, 1), (0, 0)} ∧
      reducedDensity (α • p + β • m) {(0, 1), (0, 0)} =
        ((‖α‖ ^ 2 : ℝ) : ℂ) • reducedDensity p {(0, 1), (0, 0)} +
        ((‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity m {(0, 1), (0, 0)} := by
  exact ⟨(threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by decide),
    threeBoxClusterCoherent_reducedDensity_dephased _ (by decide) α β⟩

-- The recovery triple has genuine surviving cross coherence; the zero claim cannot extend to it.
example :
    ¬ (coefficientMatrix p {(1, 2), (1, 1), (0, 1)} *
          (coefficientMatrix m {(1, 2), (1, 1), (0, 1)}).conjTranspose = 0 ∧
        coefficientMatrix m {(1, 2), (1, 1), (0, 1)} *
          (coefficientMatrix p {(1, 2), (1, 1), (0, 1)}).conjTranspose = 0) := by
  intro h
  exact (threeBoxClusterCoherent_cross_reducedDensity_zero_iff _).mp h (by decide)

#check threeBoxClusterCoherent_cross_reducedDensity_zero_iff
#check threeBoxClusterCoherent_reducedDensity_dephased
assert_pure_kernel threeBoxClusterCoherent_cross_reducedDensity_zero_iff
assert_pure_kernel threeBoxClusterCoherent_reducedDensity_dephased
#print axioms threeBoxClusterCoherent_cross_reducedDensity_zero_iff
#print axioms threeBoxClusterCoherent_reducedDensity_dephased
end PhysProof.GridAreaLaw
