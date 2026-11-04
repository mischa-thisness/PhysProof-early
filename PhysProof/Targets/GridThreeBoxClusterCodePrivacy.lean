import PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification

/-!
# Exact regional privacy of the fixed two-dimensional cluster span

For every complex linear combination of the actual coherent plus/minus vectors,
the reduced matrix on a region omitting F, G and at least one of H or K is the
same fixed marginal multiplied by the squared coefficient norm. Conversely,
this identity for all complex coefficients forces exactly that region condition.
The normalized specialization therefore covers every pure vector in the span
of the original cluster and partner, not only two chosen preparation ensembles.

Both ordered cross terms vanish because F is outside the region. The full
region criterion also earns equality of the diagonal marginals; omitting F
alone does not suffice, as the HK control shows. The short private branch
expansion follows GridThreeBoxClusterCoherentRegionClassification. This is an
exact finite code-privacy statement, not a constructed erasure decoder, a
quantum recovery theorem, or an approximate/asymptotic claim.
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
private def six (t : Vertex 3) : Finset (Vertex 3) := {(1, 2), (1, 1), t}ᶜ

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

private theorem cross_terms_zero {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A) (hF : (1, 2) ∉ A) :
    inner ℂ p (asMap T m) = 0 ∧ inner ℂ m (asMap T p) = 0 := by
  have hz (i j : Fin 4) (hij : c i (1, 2) ≠ c j (1, 2)) : T (c i) (c j) = 0 := by
    obtain ⟨a, rfl⟩ := hT
    apply ite_eq_right
    intro hext
    exact hij (hext (1, 2) hF)
  rw [coherent_superposition.1, coherent_superposition.2]
  constructor <;>
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy,
      hz 0 2 (by decide), hz 0 3 (by decide), hz 1 2 (by decide), hz 1 3 (by decide),
      hz 2 0 (by decide), hz 2 1 (by decide), hz 3 0 (by decide), hz 3 1 (by decide),
      sub_zero, add_zero, mul_zero]

private theorem coefficient_scalar (α β : ℂ) :
    starRingEnd ℂ α * α + starRingEnd ℂ β * β =
      ((‖α‖ ^ 2 + ‖β‖ ^ 2 : ℝ) : ℂ) := by
  rw [Complex.conj_mul', Complex.conj_mul', Complex.ofReal_add, Complex.ofReal_pow,
    Complex.ofReal_pow]

/-- Every complex code vector has the fixed regional marginal with its exact norm scale. -/
theorem threeBoxClusterCoherent_reducedDensity_linearCombination
    (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)))
    (α β : ℂ) :
    reducedDensity (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) A =
      ((‖α‖ ^ 2 + ‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentPlus A := by
  have hd : reducedDensity p A = reducedDensity m A := by
    by_contra hn
    exact hA ((threeBoxClusterCoherent_reducedDensity_ne_iff A).mp hn)
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  have hz := cross_terms_zero (show SupportedOn (liftLocal A a) A from ⟨a, rfl⟩)
    (fun hF => hA (Or.inl hF))
  have he : inner ℂ p (asMap (liftLocal A a) p) =
      inner ℂ m (asMap (liftLocal A a) m) := by
    rw [inner_liftLocal_eq_trace_reducedDensity, inner_liftLocal_eq_trace_reducedDensity, hd]
  rw [Matrix.mul_smul, Matrix.trace_smul,
    ← inner_liftLocal_eq_trace_reducedDensity, ← inner_liftLocal_eq_trace_reducedDensity]
  simp only [map_add, map_smul, inner_add_left, inner_add_right,
    inner_smul_left, inner_smul_right, hz.1, hz.2, mul_zero, add_zero, zero_add,
    ← he, smul_eq_mul]
  rw [← coefficient_scalar]
  ring

/-- All complex code vectors have the fixed scaled marginal exactly on the private regions. -/
theorem threeBoxClusterCoherent_code_private_iff (A : Finset (Vertex 3)) :
    (∀ α β : ℂ,
      reducedDensity (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) A =
        ((‖α‖ ^ 2 + ‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentPlus A) ↔
      ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) := by
  constructor
  · intro h hA
    have he : reducedDensity m A = reducedDensity p A := by simpa using h 0 1
    exact ((threeBoxClusterCoherent_reducedDensity_ne_iff A).mpr hA) he.symm
  · intro hA α β
    exact threeBoxClusterCoherent_reducedDensity_linearCombination A hA α β

-- Normalized coefficients give an actually normalized vector and the same fixed marginal.
example (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)))
    (α β : ℂ) (hαβ : ‖α‖ ^ 2 + ‖β‖ ^ 2 = 1) :
    ‖α • p + β • m‖ = 1 ∧ reducedDensity (α • p + β • m) A = reducedDensity p A := by
  have hz : inner ℂ (α • p) (β • m) = 0 := by
    simp [threeBoxClusterCoherent_norm_orthogonal.2.2]
  have hn : ‖α • p + β • m‖ ^ 2 = 1 := by
    rw [norm_add_sq (𝕜 := ℂ), hz]
    simpa [norm_smul, threeBoxClusterCoherent_norm_orthogonal.1,
      threeBoxClusterCoherent_norm_orthogonal.2.1] using hαβ
  refine ⟨by nlinarith [norm_nonneg (α • p + β • m)], ?_⟩
  simpa only [hαβ, Complex.ofReal_one, one_smul] using
    threeBoxClusterCoherent_reducedDensity_linearCombination A hA α β

-- A nonreal, unnormalized coefficient choice tests both maximal private six-site regions.
example :
    (six (0, 1)).card = 6 ∧ (six (0, 0)).card = 6 ∧
    reducedDensity ((2 : ℂ) • p + Complex.I • m) (six (0, 1)) =
      (5 : ℂ) • reducedDensity p (six (0, 1)) ∧
    reducedDensity ((2 : ℂ) • p + Complex.I • m) (six (0, 0)) =
      (5 : ℂ) • reducedDensity p (six (0, 0)) := by
  refine ⟨by decide, by decide, ?_, ?_⟩
  · have h := threeBoxClusterCoherent_reducedDensity_linearCombination
      (six (0, 1)) (by decide) 2 Complex.I
    norm_num at h
    exact h
  · have h := threeBoxClusterCoherent_reducedDensity_linearCombination
      (six (0, 0)) (by decide) 2 Complex.I
    norm_num at h
    exact h

-- Missing F and G alone is insufficient: the HK region still separates the two code vectors.
example :
    (1, 2) ∉ ({(0, 1), (0, 0)} : Finset (Vertex 3)) ∧
    (1, 1) ∉ ({(0, 1), (0, 0)} : Finset (Vertex 3)) ∧
    reducedDensity p {(0, 1), (0, 0)} ≠ reducedDensity m {(0, 1), (0, 0)} := by
  exact ⟨by decide, by decide,
    (threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by decide)⟩

-- The original two vectors are in this same span; this is a vector identity, not a decoder.
example (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A))) :
    reducedDensity threeBoxClusterState A = reducedDensity p A ∧
      reducedDensity threeBoxClusterPartner A = reducedDensity p A := by
  have hr : r * r = (1 / 2 : ℂ) := by
    rw [← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
    norm_num
  have hn : ‖r‖ ^ 2 = (1 / 2 : ℝ) := by
    simp [r, Complex.norm_real, abs_of_nonneg (Real.sqrt_nonneg _), Real.sq_sqrt]
  have hp : r • p + r • m = threeBoxClusterState := by
    unfold p m threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus
    simp only [smul_add, smul_sub, smul_smul, hr]
    module
  have hm : r • p + (-r) • m = threeBoxClusterPartner := by
    unfold p m threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus
    simp only [smul_add, smul_sub, smul_smul, neg_mul, hr]
    module
  constructor
  · have h := threeBoxClusterCoherent_reducedDensity_linearCombination A hA r r
    rw [hp, hn] at h
    norm_num at h
    exact h
  · have h := threeBoxClusterCoherent_reducedDensity_linearCombination A hA r (-r)
    rw [hm, norm_neg, hn] at h
    norm_num at h
    exact h

#check threeBoxClusterCoherent_reducedDensity_linearCombination
#check threeBoxClusterCoherent_code_private_iff
assert_pure_kernel threeBoxClusterCoherent_reducedDensity_linearCombination
assert_pure_kernel threeBoxClusterCoherent_code_private_iff
#print axioms threeBoxClusterCoherent_reducedDensity_linearCombination
#print axioms threeBoxClusterCoherent_code_private_iff
end PhysProof.GridAreaLaw
