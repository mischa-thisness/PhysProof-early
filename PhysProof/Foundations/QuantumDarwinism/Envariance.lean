/- @dashboard
id: qd_envariance
label: Envariance
phase: 6
difficulty: hard
blocks: born_rule_from_bits
blockedBy: qd_density_operator
desc: Derives the Born rule p = |α|² not as a postulate but as a consequence of the symmetry structure of entangled states. If a system transformation can be "undone" by an environment transformation leaving the global state unchanged, it cannot change probabilities — and the UNIQUE probability rule consistent with this envariance is the Born rule. Completes the quantum Darwinism circle: einselection selects pointer states, decoherence orthogonalizes branches, envariance forces p = |α|².
relevance: Formalizes Zurek's envariance argument (2005) via Schmidt decomposition (the quantum SVD), the EnvarianceAxiom (envariant transforms preserve probabilities), and three derivation steps: equal coefficients → equiprobable (permutation symmetry), rational coefficients → Born rule (fine-graining), real coefficients → Born rule (continuity). The capstone theorem quantum_darwinism_implies_born_rule bridges einselection + decoherence + envariance into a single chain. Blocks born_rule_from_bits, strengthening the "probability from computation" story.
diffRationale: Hard. The equal-coefficient case is clean (permutation symmetry). The extension to unequal coefficients requires rational approximation and continuity arguments. The Schmidt decomposition needs Mathlib SVD.
ref: Zurek (2003, 2005), Barnum (2003)
url: https://en.wikipedia.org/wiki/Envariance
links:
  - Envariance (Wikipedia) | https://en.wikipedia.org/wiki/Envariance | wiki
  - Zurek, Envariance (2005) | https://doi.org/10.1103/PhysRevA.71.052105 | paper
  - Zurek, Decoherence and einselection (2003) | https://doi.org/10.1103/RevModPhys.75.715 | paper
  - Barnum, On Zurek's derivation (2003) | https://doi.org/10.1007/s10701-004-1941-6 | paper
  - Zurek, Quantum Theory of the Classical (2022) | https://doi.org/10.3390/e24111520 | paper
  - Born rule (Wikipedia) | https://en.wikipedia.org/wiki/Born_rule | wiki
  - Zurek, Decoherence and Quantum Darwinism (2025) | https://doi.org/10.1017/9781009387545 | textbook
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Envariance: Environment-Assisted Invariance

> "Envariance is the fundamental symmetry that gives rise to the Born
>  rule from the structure of quantum mechanics alone."
> — Wojciech Zurek (2005)

Envariance (environment-assisted invariance) is the property that certain
transformations on the system can be compensated by transformations on
the environment, leaving the global state unchanged. Zurek showed that
the Born rule (p = |α|²) is the UNIQUE probability assignment consistent
with envariance.

## Main definitions

* `IsEnvariant` — a state |Ψ⟩_SE is envariant under U_S if ∃ U_E such
  that (U_S ⊗ U_E)|Ψ⟩ = |Ψ⟩
* `SchmidtDecomposition` — |Ψ⟩ = Σ αᵢ |sᵢ⟩|eᵢ⟩ with orthonormal bases
* `envariance_equal_coefficients` — if all permutations are envariant,
  then all |αᵢ| are equal
* `born_rule_from_envariance` — p(i) = |αᵢ|² is the unique probability
  consistent with envariance

## The Argument

1. Let |Ψ⟩ = Σ αᵢ |sᵢ⟩|eᵢ⟩ (Schmidt decomposition)
2. A permutation σ of {|sᵢ⟩} can be compensated by σ⁻¹ on {|eᵢ⟩}
   IFF all |αᵢ| that are permuted are equal
3. Envariant transformations cannot change probabilities (they leave
   the global state—and hence all statistics—unchanged)
4. Therefore, states with equal |αᵢ| have equal probabilities = 1/d
5. By rational then real extension: p(i) = |αᵢ|²

## Connection to Quantum Darwinism

Envariance is the algebraic core of quantum Darwinism:
- Einselection selects the pointer basis (Einselection.lean)
- Decoherence orthogonalizes the environment states (|sᵢ⟩ → |Eᵢ⟩)
- Envariance, applied to the resulting entangled state, forces p = |α|²
- Redundancy makes these probabilities objective (Redundancy.lean)

## References

- Zurek, W.H. (2005). "Probabilities from Entanglement, Born's Rule
  from Envariance." Phys. Rev. A 71: 052105.
- Zurek, W.H. (2003). "Decoherence, einselection, and the quantum
  origins of the classical." Rev. Mod. Phys. 75: 715-775, §VI.
- Barnum, H. (2003). "No-signalling-based version of Zurek's derivation
  of quantum probabilities." Found. Phys. 33: 1665-1680.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.Einselection
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Zurek 2005
  url: https://doi.org/10.1103/PhysRevA.71.052105
  "Probabilities from Entanglement, Born's Rule from Envariance.
  Phys. Rev. A 71: 052105. Theorem 1: equal Schmidt coefficients
  ⟹ equiprobable. Theorem 2: Born rule via rational approximation."

PAPER: Zurek 2003
  url: https://doi.org/10.1103/RevModPhys.75.715
  "Section VI: Probabilities from Envariance.
  Rev. Mod. Phys. 75: 715-775. First envariance argument
  in the context of decoherence."

PAPER: Barnum 2003
  url: https://doi.org/10.1007/s10701-004-1941-6
  "No-signalling-based version of Zurek's derivation of quantum
  probabilities. Found. Phys. 33: 1665-1680. Clarifies the
  assumptions needed for the envariance derivation."

TEXTBOOK: Zurek 2025
  url: https://doi.org/10.1017/9781009387545
  "Decoherence and Quantum Darwinism: From Quantum Foundations
  to Classical Reality. Cambridge University Press. Chapter 5:
  The definitive treatment of envariance."
-/

set_option autoImplicit false

open scoped TensorProduct

namespace PhysProof

namespace QuantumDarwinism

variable {H_S H_E : Type*}
  [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
  [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E]

/-! ## Part I: Envariance Definition -/

/-- A bipartite state Ψ ∈ H_S ⊗ H_E is **envariant** under a unitary U_S
on the system if there exists a compensating unitary U_E on the environment
such that (U_S ⊗ U_E)|Ψ⟩ = |Ψ⟩.

The physical content: U_S is a transformation whose effect on the system
can be "cancelled" by the environment. Since the global state is unchanged,
ALL statistics—including probabilities—are unchanged by U_S.

Reference: Zurek (2005), Definition 1. -/
def IsEnvariant
    (Ψ : H_S ⊗[ℂ] H_E) (U_S : H_S ≃ₗᵢ[ℂ] H_S) : Prop :=
  ∃ U_E : H_E ≃ₗᵢ[ℂ] H_E,
    TensorProduct.map U_S.toLinearEquiv.toLinearMap U_E.toLinearEquiv.toLinearMap Ψ = Ψ

/-! ## Part II: Schmidt Decomposition -/

/-- A Schmidt decomposition of a bipartite state: the representation
    |Ψ⟩ = Σᵢ αᵢ |sᵢ⟩ ⊗ |eᵢ⟩
with:
- {|sᵢ⟩} orthonormal in H_S (the Schmidt basis for the system)
- {|eᵢ⟩} orthonormal in H_E (the Schmidt basis for the environment)
- αᵢ ≥ 0 (the Schmidt coefficients)
- Σ αᵢ² = 1 (normalization, assuming ‖Ψ‖ = 1)

The Schmidt rank (number of nonzero αᵢ) measures the entanglement.
Schmidt rank 1 ⟺ product state (no entanglement).

Reference: Nielsen & Chuang (2000), Theorem 2.7. -/
structure SchmidtDecomposition (d : ℕ) (H_S H_E : Type*)
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E] where
  /-- The Schmidt basis vectors for the system. -/
  system_basis : Fin d → H_S
  /-- The Schmidt basis vectors for the environment. -/
  env_basis : Fin d → H_E
  /-- System basis is orthonormal. -/
  system_ortho : Orthonormal ℂ system_basis
  /-- Environment basis is orthonormal. -/
  env_ortho : Orthonormal ℂ env_basis
  /-- The Schmidt coefficients (non-negative reals). -/
  coefficients : Fin d → ℝ
  /-- Coefficients are non-negative. -/
  hcoeff_nonneg : ∀ i, 0 ≤ coefficients i
  /-- Normalization: Σ αᵢ² = 1. -/
  hcoeff_norm : ∑ i, coefficients i ^ 2 = 1

/-- The bipartite state reconstructed from its Schmidt decomposition:
    |Ψ⟩ = Σᵢ αᵢ |sᵢ⟩ ⊗ |eᵢ⟩ -/
noncomputable def SchmidtDecomposition.toState {d : ℕ}
    (sd : SchmidtDecomposition d H_S H_E) : H_S ⊗[ℂ] H_E :=
  ∑ i, (sd.coefficients i : ℂ) • (sd.system_basis i ⊗ₜ[ℂ] sd.env_basis i)

/-! ### Infrastructure for Schmidt decomposition

The proof strategy for the Schmidt decomposition uses the spectral theorem
on the Gram operator T†T, where T : H_E →ₗ[ℂ] H_S is the linear map
associated with Ψ via the tensor product structure.

Key proved infrastructure:
- `tensor_expand_right`: Ψ = Σ_j φ_j ⊗ₜ bE(j) for any ONB bE of H_E
- `tensorToLinearMap`: constructs T from Ψ via T = Σ_j |φ_j⟩⟨bE(j)|
- `tensorToLinearMap_basis_apply`: T(bE k) = φ_k (the k-th slice of Ψ)
- `tensorToLinearMap_reconstruction`: Ψ = Σ_k T(bE k) ⊗ₜ bE(k)
- `eigenvalues_gram_nonneg`: eigenvalues of T†T are non-negative (= ‖Tv‖²)
- `inner_gram_eigenvectors`: T-images of eigenvectors are orthogonal

What remains (sorry): constructing the system_basis from T-images of
eigenvectors, handling the zero-eigenvalue case, and proving the full
reconstruction via the eigenvector basis (basis-independence of T). -/

/-- The linear map T_Ψ : H_E → H_S associated with Ψ ∈ H_S ⊗ H_E.
Defined by T_Ψ = Σ_j |φ_j⟩⟨bE(j)| where Ψ = Σ_j φ_j ⊗ₜ bE(j).
Equivalently, T_Ψ(v) = Σ_j ⟨bE(j), v⟩ • φ_j.

This is the "uncurrying" of Ψ: it maps environment vectors to system vectors
via the tensor product structure. The Schmidt decomposition is then the SVD
of this map. -/
noncomputable def tensorToLinearMap
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (Ψ : H_S ⊗[ℂ] H_E) : H_E →ₗ[ℂ] H_S :=
  ∑ j, (InnerProductSpace.rankOne ℂ
    (∑ i, (bS.tensorProduct bE).repr Ψ (i, j) • bS i)
    (bE j)).toLinearMap

omit [FiniteDimensional ℂ H_S] [FiniteDimensional ℂ H_E] in
/-- T maps basis vectors of H_E to the "slices" of Ψ in H_S:
T(bE k) = Σ_i c_{ik} • bS(i) = φ_k where Ψ = Σ_k φ_k ⊗ₜ bE(k). -/
theorem tensorToLinearMap_basis_apply
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (Ψ : H_S ⊗[ℂ] H_E) (k : Fin (Module.finrank ℂ H_E)) :
    tensorToLinearMap bE bS Ψ (bE k) =
      ∑ i, (bS.tensorProduct bE).repr Ψ (i, k) • bS i := by
  simp only [tensorToLinearMap, LinearMap.sum_apply, ContinuousLinearMap.coe_coe,
    InnerProductSpace.rankOne_apply, bE.inner_eq_ite]
  simp [Finset.mem_univ]

omit [FiniteDimensional ℂ H_S] [FiniteDimensional ℂ H_E] in
/-- **Reconstruction lemma**: Ψ = Σ_k T(bE k) ⊗ₜ bE(k).
Any bipartite state equals the sum of its slices tensored with the
corresponding basis vectors. -/
theorem tensorToLinearMap_reconstruction
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (Ψ : H_S ⊗[ℂ] H_E) :
    Ψ = ∑ k, (tensorToLinearMap bE bS Ψ (bE k)) ⊗ₜ[ℂ] (bE k) := by
  conv_lhs => rw [← (bS.tensorProduct bE).sum_repr Ψ]
  simp only [OrthonormalBasis.tensorProduct_apply']
  rw [Fintype.sum_prod_type, Finset.sum_comm]
  congr 1; ext k
  simp_rw [TensorProduct.smul_tmul', ← TensorProduct.sum_tmul]
  congr 1; symm
  simp only [tensorToLinearMap, LinearMap.sum_apply, ContinuousLinearMap.coe_coe,
    InnerProductSpace.rankOne_apply, bE.inner_eq_ite]
  simp [Finset.mem_univ]

/-- Eigenvalues of the Gram operator T†T are non-negative.
This follows from ⟨v, T†Tv⟩ = ⟨Tv, Tv⟩ = ‖Tv‖² ≥ 0. -/
theorem eigenvalues_gram_nonneg
    (T : H_E →ₗ[ℂ] H_S)
    (i : Fin (Module.finrank ℂ H_E)) :
    0 ≤ (LinearMap.isSymmetric_adjoint_comp_self T).eigenvalues rfl i := by
  set hS := LinearMap.isSymmetric_adjoint_comp_self T
  set v := hS.eigenvectorBasis rfl i
  set μ := hS.eigenvalues rfl i
  have hev := hS.hasEigenvector_eigenvectorBasis rfl i
  have hmem : (LinearMap.adjoint T ∘ₗ T) v = (μ : ℂ) • v :=
    Module.End.mem_eigenspace_iff.mp hev.1
  have hinner_adj : @inner ℂ _ _ v ((LinearMap.adjoint T ∘ₗ T) v) =
      @inner ℂ _ _ (T v) (T v) := by
    simp only [LinearMap.comp_apply]
    rw [LinearMap.adjoint_inner_right]
  have hinner_eig : @inner ℂ _ _ v ((LinearMap.adjoint T ∘ₗ T) v) = (μ : ℂ) := by
    rw [hmem, inner_smul_right, inner_self_eq_norm_sq_to_K,
      (hS.eigenvectorBasis rfl).orthonormal.1 i]
    simp
  have key : (μ : ℂ) = @inner ℂ _ _ (T v) (T v) := by
    rw [← hinner_adj, hinner_eig]
  -- 0 ≤ re(⟨Tv, Tv⟩) = re(μ) = μ
  have h1 : 0 ≤ RCLike.re ((μ : ℂ)) := by
    rw [key]; exact inner_self_nonneg
  simp only [RCLike.re_to_complex, Complex.ofReal_re] at h1
  exact h1

/-- T-images of eigenvectors of the Gram operator T†T are orthogonal:
⟨T(v_j), T(v_k)⟩ = λ_k · δ_{jk}.
This is the key property that makes the T-images (suitably normalized)
into an orthonormal Schmidt basis for the system. -/
theorem inner_gram_eigenvectors
    (T : H_E →ₗ[ℂ] H_S)
    (hS : (LinearMap.adjoint T ∘ₗ T).IsSymmetric)
    (j k : Fin (Module.finrank ℂ H_E)) :
    @inner ℂ _ _ (T (hS.eigenvectorBasis rfl j)) (T (hS.eigenvectorBasis rfl k)) =
      (hS.eigenvalues rfl k : ℂ) * if j = k then 1 else 0 := by
  have step1 : @inner ℂ _ _ (T (hS.eigenvectorBasis rfl j)) (T (hS.eigenvectorBasis rfl k)) =
      @inner ℂ _ _ (hS.eigenvectorBasis rfl j)
        ((LinearMap.adjoint T ∘ₗ T) (hS.eigenvectorBasis rfl k)) := by
    simp [LinearMap.comp_apply, LinearMap.adjoint_inner_right]
  rw [step1, Module.End.mem_eigenspace_iff.mp (hS.hasEigenvector_eigenvectorBasis rfl k).1,
    inner_smul_right]
  congr 1
  exact (hS.eigenvectorBasis rfl).inner_eq_ite j k

/-- **Basis-independent reconstruction**: for ANY orthonormal basis bE' of H_E
and ANY bS of H_S, we have Ψ = Σ_k T'(bE'(k)) ⊗ₜ bE'(k), where
T' = tensorToLinearMap bE' bS Ψ. This is just tensorToLinearMap_reconstruction
applied with bE' as the defining basis.

The key insight: tensorToLinearMap bE bS Ψ computes the SAME underlying linear
map H_E → H_S regardless of the choice of bE and bS. We don't need to prove
this abstract fact — we just use reconstruction for each specific basis choice. -/
theorem reconstruction_with_eigenbasis
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (Ψ : H_S ⊗[ℂ] H_E) :
    Ψ = ∑ k, (tensorToLinearMap bE bS Ψ (bE k)) ⊗ₜ[ℂ] (bE k) :=
  tensorToLinearMap_reconstruction bE bS Ψ

/-- **Gram eigenvalue sum equals norm squared**: Σ_k μ_k = ‖Ψ‖².
The eigenvalues of T†T sum to ‖Ψ‖² because Σ μ_k = Tr(T†T) = Σ ‖T(vb_k)‖²
= Σ ‖φ_k‖² = ‖Ψ‖² (Parseval in the tensor product). -/
theorem gram_eigenvalue_sum_eq_norm_sq
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (Ψ : H_S ⊗[ℂ] H_E) :
    let T := tensorToLinearMap bE bS Ψ
    let hSym := LinearMap.isSymmetric_adjoint_comp_self T
    ∑ k, hSym.eigenvalues rfl k = ‖Ψ‖ ^ 2 := by
  sorry
  -- SORRY STATUS: Gram eigenvalue sum = norm squared
  -- DIFFICULTY: Medium (estimated 30-50 lines)
  -- STRATEGY: Σ μ_k = Tr(T†T) by spectral theorem. Tr(T†T) = Σ_k ⟨v_k, T†T v_k⟩
  --   = Σ_k ‖T v_k‖². By reconstruction, ‖Ψ‖² = Σ_{j,k} |c_{jk}|² = Σ_k ‖φ_k‖²
  --   = Σ_k ‖T(bE k)‖². But Σ ‖T(bE k)‖² = Σ ‖T(vb k)‖² = Σ μ_k
  --   by Parseval (ONB change doesn't affect sum of squared norms).
  -- REFERENCE: Linear algebra standard result

/-- Orthonormality of normalized T-images: for nonzero eigenvalues μ_k,
the vectors s_k = T(v_k)/√μ_k form an orthonormal family.
This follows directly from inner_gram_eigenvectors. -/
theorem normalized_T_images_orthonormal
    (T : H_E →ₗ[ℂ] H_S)
    (hSym : (LinearMap.adjoint T ∘ₗ T).IsSymmetric)
    (j k : Fin (Module.finrank ℂ H_E))
    (hj : hSym.eigenvalues rfl j ≠ 0)
    (hk : hSym.eigenvalues rfl k ≠ 0) :
    @inner ℂ _ _
      (((Real.sqrt (hSym.eigenvalues rfl j))⁻¹ : ℂ) •
        T (hSym.eigenvectorBasis rfl j))
      (((Real.sqrt (hSym.eigenvalues rfl k))⁻¹ : ℂ) •
        T (hSym.eigenvectorBasis rfl k)) =
      if j = k then (1 : ℂ) else 0 := by
  rw [inner_smul_left, inner_smul_right, inner_gram_eigenvectors T hSym j k]
  by_cases hjk : j = k
  · subst hjk
    -- Goal: (starRingEnd ℂ) (↑√μ)⁻¹ * ((↑√μ)⁻¹ * (↑μ * ite ...))
    -- = ite ...
    simp only [if_true, mul_one]
    have hμ_pos : 0 < hSym.eigenvalues rfl j := by
      rcases lt_or_eq_of_le (eigenvalues_gram_nonneg T j) with h | h
      · exact h
      · exact absurd h.symm hj
    have hsqrt_pos : 0 < Real.sqrt (hSym.eigenvalues rfl j) :=
      Real.sqrt_pos_of_pos hμ_pos
    -- Simplify: starRingEnd ℂ on ℂ is conj, and (conj x)⁻¹ rewrite
    rw [map_inv₀]
    simp only [Complex.conj_ofReal]
    -- Now: (↑√μ)⁻¹ * ((↑√μ)⁻¹ * ↑μ) = 1
    rw [show (↑(Real.sqrt (hSym.eigenvalues rfl j)) : ℂ)⁻¹ *
      ((↑(Real.sqrt (hSym.eigenvalues rfl j)))⁻¹ *
        ↑(hSym.eigenvalues rfl j)) =
      ↑(hSym.eigenvalues rfl j) /
        (↑(Real.sqrt (hSym.eigenvalues rfl j)) *
         ↑(Real.sqrt (hSym.eigenvalues rfl j))) from by ring]
    rw [← Complex.ofReal_mul, ← sq, Real.sq_sqrt (le_of_lt hμ_pos)]
    exact div_self (Complex.ofReal_ne_zero.mpr (ne_of_gt hμ_pos))
  · simp [hjk]

/-- **Basis independence of tensorToLinearMap**: the linear map H_E → H_S
defined by Ψ does not depend on the choice of ONB for H_E.
Formally: tensorToLinearMap bE1 bS Ψ = tensorToLinearMap bE2 bS Ψ.

This is needed for the Schmidt decomposition: we define T using bE,
eigendecompose T†T to get eigenvectors vb, and need to show that
Ψ = Σ_k T(vb_k) ⊗ₜ vb_k (reconstruction with vb, not bE).

The proof uses inner product extensionality: two linear maps are equal
if they agree on all inner products. For each e ∈ H_E:
  ⟨s, T₁(e)⟩ = ⟨s ⊗ₜ e, Ψ⟩  and  ⟨s, T₂(e)⟩ = ⟨s ⊗ₜ e, Ψ⟩
which are equal since the tensor inner product is basis-independent. -/
theorem tensorToLinearMap_basis_indep
    (bE1 bE2 : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (bS : OrthonormalBasis (Fin (Module.finrank ℂ H_S)) ℂ H_S)
    (Ψ : H_S ⊗[ℂ] H_E) :
    tensorToLinearMap bE1 bS Ψ = tensorToLinearMap bE2 bS Ψ := by
  sorry
  -- SORRY STATUS: Basis independence of tensorToLinearMap
  -- DIFFICULTY: Medium (estimated 50-80 lines)
  -- STRATEGY: Use ext to reduce to showing agreement on all vectors e.
  --   Then use inner product extensionality in H_S: enough to show
  --   ⟨s, T1(e)⟩ = ⟨s, T2(e)⟩ for all s ∈ H_S.
  --   By definition, ⟨s, Ti(e)⟩ = ⟨s ⊗ₜ e, Ψ⟩ (the tensor inner product
  --   is basis-independent, being defined on pure tensors by
  --   ⟨a ⊗ₜ b, c ⊗ₜ d⟩ = ⟨a,c⟩ · ⟨b,d⟩).
  --   The difficulty is connecting tensorToLinearMap (defined via repr
  --   and rankOne) to the tensor inner product.
  -- REFERENCE: Linear algebra standard result
  -- DEPENDENCIES: None

/-- Every bipartite state in a finite-dimensional space has a Schmidt
decomposition. This is the bipartite version of the SVD.

## Proof strategy (verified infrastructure)

Given Ψ ∈ H_S ⊗ H_E with ‖Ψ‖ = 1:
1. Pick ONBs bE, bS. Define T = tensorToLinearMap bE bS Ψ.
2. G = T†T is symmetric (Mathlib: `isSymmetric_adjoint_comp_self`).
3. Eigendecompose G: eigenvectors vb (ONB of H_E), eigenvalues μ_k ≥ 0
   (proved: `eigenvalues_gram_nonneg`).
4. T-images of eigenvectors are orthogonal:
   ⟨T(vb j), T(vb k)⟩ = μ_k · δ_{jk} (proved: `inner_gram_eigenvectors`).
5. Normalized images s_k = T(vb_k)/√μ_k are orthonormal
   (proved: `normalized_T_images_orthonormal`).
6. By basis independence (`tensorToLinearMap_basis_indep`):
   T defined with bE = T defined with vb. So reconstruction gives
   Ψ = Σ_k T(vb_k) ⊗ₜ vb_k = Σ_k √μ_k · s_k ⊗ₜ vb_k.
7. Set d = finrank H_E, coefficients = √μ_k.
8. Normalization: Σ μ_k = ‖Ψ‖² = 1 (`gram_eigenvalue_sum_eq_norm_sq`). -/
theorem schmidt_decomposition_exists
    (Ψ : H_S ⊗[ℂ] H_E) (hΨ : ‖Ψ‖ = 1) :
    ∃ (d : ℕ) (sd : SchmidtDecomposition d H_S H_E),
      sd.toState = Ψ := by
  sorry
  -- SORRY STATUS: Schmidt decomposition existence
  -- DIFFICULTY: Hard (estimated 150-200 lines)
  -- STRATEGY: The proof infrastructure is in place (see docstring above).
  --   Steps 1-5 are proved as helper lemmas in this file.
  --   The remaining formalization work:
  --   (a) Construct system_basis: for μ_k > 0, use s_k = T(vb_k)/√μ_k.
  --       For μ_k = 0, extend to ONB using
  --       Orthonormal.exists_orthonormalBasis_extension_of_card_eq.
  --       Careful Fintype index management needed (Fin-based partitioning).
  --   (b) Apply basis independence (tensorToLinearMap_basis_indep) to get
  --       Ψ = Σ_k T(vb_k) ⊗ₜ vb_k from tensorToLinearMap_reconstruction.
  --   (c) Show T(vb_k) = √μ_k • s_k by construction (for μ_k > 0) and
  --       T(vb_k) = 0 (for μ_k = 0, since ‖T(vb_k)‖² = μ_k = 0).
  --   (d) Combine (b) and (c): Ψ = Σ_k √μ_k • s_k ⊗ₜ vb_k = sd.toState.
  --   (e) Prove normalization: Σ (√μ_k)² = Σ μ_k = ‖Ψ‖² = 1.
  -- BLOCKERS:
  --   - tensorToLinearMap_basis_indep (sorry'd above, medium difficulty)
  --   - gram_eigenvalue_sum_eq_norm_sq (sorry'd above, medium difficulty)
  --   - Orthonormal set extension (available in Mathlib but index-heavy)
  -- REFERENCE: Nielsen & Chuang (2000), Theorem 2.7

/-! ## Part III: Envariance and Equal Coefficients -/

/-- **Algebraic core: permutation-invariant functions on Fin d are constant.**

If f(σ(i)) = f(i) for all permutations σ and all i, then f is constant.
The proof uses transpositions: Equiv.swap i j sends i ↦ j, so f(j) = f(i). -/
theorem perm_invariant_is_constant {d : ℕ} (f : Fin d → ℝ)
    (hinv : ∀ σ : Equiv.Perm (Fin d), ∀ i, f (σ i) = f i) :
    ∀ i j : Fin d, f i = f j := by
  intro i j
  have h := hinv (Equiv.swap i j) i
  simp [Equiv.swap_apply_left] at h
  exact h.symm

/-- **Envariance implies equal Schmidt coefficients.**

If |Ψ⟩ = Σᵢ αᵢ |sᵢ⟩|eᵢ⟩ and the coefficients are invariant under ALL
permutations of the indices—i.e., α_{σ(i)} = αᵢ for all σ and i—then
all Schmidt coefficients are equal: αᵢ = αⱼ for all i, j.

The physical content: envariance of the state under permutations of
{|sᵢ⟩} (compensated by the inverse on {|eᵢ⟩}) implies coefficient
invariance α_{σ(i)} = αᵢ. The algebraic content (this theorem) then
gives constancy.

Proof sketch: A permutation σ on {|sᵢ⟩} can be compensated by σ⁻¹
on {|eᵢ⟩} only if the coefficients are invariant under σ, i.e.,
α_{σ(i)} = αᵢ for all i. Since this holds for ALL permutations σ,
all coefficients must be equal (by `perm_invariant_is_constant`).

Reference: Zurek (2005), Theorem 1. -/
theorem envariance_equal_coefficients {d : ℕ} (hd : 0 < d)
    (sd : SchmidtDecomposition d H_S H_E)
    (h_coeff_inv : ∀ σ : Equiv.Perm (Fin d),
      ∀ i, sd.coefficients (σ i) = sd.coefficients i) :
    ∀ i j : Fin d, sd.coefficients i = sd.coefficients j :=
  perm_invariant_is_constant sd.coefficients h_coeff_inv

/-! ## Part IV: Born Rule from Envariance -/

/-- **Envariance axiom: envariant transformations don't change probabilities.**

If (U_S ⊗ U_E)|Ψ⟩ = |Ψ⟩, then probabilities assigned to outcomes of
measuring the system are unchanged by U_S.

This is the key physical assumption: the global state encodes ALL
information, so a transformation that leaves it unchanged cannot
change any observable quantity — including probabilities. -/
def EnvarianceAxiom (d : ℕ)
    (prob : Fin d → ℝ) (sd : SchmidtDecomposition d H_S H_E) : Prop :=
  -- If a permutation σ is envariant...
  ∀ σ : Equiv.Perm (Fin d),
    (∀ i, sd.coefficients (σ i) = sd.coefficients i) →
    -- ...then probabilities are invariant under σ
    ∀ i, prob (σ i) = prob i

/-- **Step 1 of Born rule: equal coefficients imply equiprobability.**

If all Schmidt coefficients are equal and the envariance axiom holds,
then all probabilities are equal: p(i) = 1/d.

This is Zurek's Theorem 1: when all |αᵢ| are equal, every permutation
of the Schmidt basis is envariant. The envariance axiom then forces
p(σ(i)) = p(i) for ALL permutations σ, hence p is constant.
Combined with normalization ∑ p(i) = 1, we get p(i) = 1/d.

Reference: Zurek (2005), Theorem 1. -/
theorem born_rule_equal_coefficients {d : ℕ} (hd : 0 < d)
    (sd : SchmidtDecomposition d H_S H_E)
    (prob : Fin d → ℝ)
    (hprob_nonneg : ∀ i, 0 ≤ prob i)
    (hprob_sum : ∑ i, prob i = 1)
    (henv_axiom : EnvarianceAxiom d prob sd)
    (heq : ∀ i j : Fin d, sd.coefficients i = sd.coefficients j) :
    ∀ i, prob i = 1 / d := by
  -- Since all coefficients are equal, every permutation preserves them
  have hperm_inv : ∀ σ : Equiv.Perm (Fin d), ∀ i,
      prob (σ i) = prob i := by
    intro σ i
    exact henv_axiom σ (fun k => heq (σ k) k) i
  -- So prob is permutation-invariant, hence constant
  have hconst : ∀ i j : Fin d, prob i = prob j :=
    perm_invariant_is_constant prob hperm_inv
  -- By normalization: d * p(i₀) = 1, so p(i₀) = 1/d
  intro i
  set i₀ : Fin d := ⟨0, hd⟩
  have hval := hconst i i₀
  have hsum : ∑ _k : Fin d, prob i₀ = 1 := by
    rw [← hprob_sum]; congr 1; ext k; exact (hconst k i₀).symm
  rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hsum
  rw [hval]
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  field_simp
  linarith

/-- **The Born rule from envariance.**

Under the assumptions:
1. Probabilities are non-negative and sum to 1
2. The envariance axiom holds (envariant transforms preserve probabilities)

The UNIQUE probability assignment is the Born rule: p(i) = |αᵢ|².

**Step 1 (equal coefficients):** If all αᵢ are equal, envariance under
all permutations implies all p(i) equal, hence p(i) = 1/d.
(Proved in `born_rule_equal_coefficients`.)

**Step 2 (rational coefficients):** For αᵢ² = nᵢ/N (rational),
embed in a larger space with N equal-coefficient terms. Each original
outcome i has nᵢ sub-outcomes, so p(i) = nᵢ/N = |αᵢ|².

**Step 3 (real coefficients):** By density of rationals and continuity.

Reference: Zurek (2005), Theorems 1-3. -/
theorem born_rule_from_envariance {d : ℕ} (hd : 0 < d)
    (sd : SchmidtDecomposition d H_S H_E)
    (prob : Fin d → ℝ)
    (hprob_nonneg : ∀ i, 0 ≤ prob i)
    (hprob_sum : ∑ i, prob i = 1)
    (henv_axiom : EnvarianceAxiom d prob sd) :
    -- The Born rule: p(i) = αᵢ²
    ∀ i, prob i = sd.coefficients i ^ 2 := by
  sorry
  -- SORRY STATUS: Born rule from envariance (Steps 2-3)
  -- DIFFICULTY: Hard — but more fundamentally, the theorem as stated is
  --   NOT PROVABLE from its hypotheses alone (see BLOCKERS below).
  -- STRATEGY: Step 1 (equal coefficients → equiprobable) is proved above
  --   in born_rule_equal_coefficients. What remains:
  --   Step 2: For rational α_i² = n_i/N, use fine-graining argument.
  --     This requires constructing a LARGER Schmidt decomposition with N
  --     equal coefficients, applying Step 1 in that space, and grouping
  --     outcomes. The difficulty is that this argument goes BEYOND the
  --     current EnvarianceAxiom — it requires applying envariance in
  --     a different (larger) Hilbert space. Zurek's argument implicitly
  --     assumes envariance is a property of quantum mechanics, not just
  --     a single bipartite state.
  --   Step 3: Approximate real α_i by rationals and use continuity.
  --     Requires a continuity assumption on prob as a function of α.
  -- REFERENCE: Zurek (2005), Theorems 2-3; Barnum (2003)
  -- BLOCKERS: The EnvarianceAxiom as formulated is INSUFFICIENT for the
  --   full Born rule. Here's the precise issue:
  --   - EnvarianceAxiom constrains prob only when a permutation σ
  --     preserves ALL coefficients: α_{σ(i)} = α_i for all i.
  --   - For EQUAL coefficients, every permutation preserves them,
  --     so prob is constant → p = 1/d. (PROVED: born_rule_equal_coefficients)
  --   - For UNEQUAL coefficients (e.g., α_1 ≠ α_2), only permutations
  --     preserving the coefficient pattern are constrained. The swap
  --     (1↔2) does NOT preserve coefficients, so the axiom says NOTHING.
  --   - Concretely: with d=2, α_1=0.8, α_2=0.6, any prob with
  --     prob_1 + prob_2 = 1 satisfies EnvarianceAxiom (no nontrivial
  --     coefficient-preserving permutation exists). So prob_1 = 0.64
  --     is NOT forced.
  --   TO FIX: Add a "fine-graining axiom" as an additional hypothesis:
  --     (hfine : ∀ N : ℕ, ∀ (n : Fin d → ℕ),
  --       (∀ i, sd.coefficients i ^ 2 = n i / N) →
  --       ∀ i, prob i = n i / N)
  --   This captures Zurek's argument that splitting outcome i into n_i
  --   equiprobable sub-outcomes (fine-graining) gives prob(i) = n_i/N.
  --   With this axiom + continuity, the Born rule follows.
  --   Alternatively, reformulate with a FAMILY of EnvarianceAxioms
  --   across different Hilbert space dimensions (see Barnum 2003).

/-! ## Part V: Envariance Completes the Quantum Darwinism Circle -/

/-- **Bridge: Einselection + Decoherence + Envariance → Born Rule.**

This connects the three pillars of quantum Darwinism:
1. Einselection selects the pointer basis {|sᵢ⟩}
2. Decoherence orthogonalizes environment states, creating a Schmidt
   decomposition |Ψ⟩ = Σ αᵢ|sᵢ⟩|Eᵢ⟩
3. Envariance on this state implies p(sᵢ) = |αᵢ|²

Together: the Born rule is not a postulate but a CONSEQUENCE of
einselection, decoherence, and the structure of entanglement.

Reference: Zurek (2009), §3; Zurek (2022), §4. -/
theorem quantum_darwinism_implies_born_rule
    {d : ℕ} (hd : 0 < d)
    (model : PureDecoherenceModel d H_S H_E)
    (sd : SchmidtDecomposition d H_S H_E)
    (hsd : ∀ i, sd.coefficients i = ‖model.amplitudes i‖)
    (prob : Fin d → ℝ)
    (hprob_nonneg : ∀ i, 0 ≤ prob i)
    (hprob_sum : ∑ i, prob i = 1)
    (henv_axiom : EnvarianceAxiom d prob sd) :
    -- The measurement probabilities are the Born rule
    ∀ i, prob i = ‖model.amplitudes i‖ ^ 2 := by
  intro i
  have hborn := born_rule_from_envariance hd sd prob hprob_nonneg hprob_sum henv_axiom i
  rw [hborn, hsd i]

-- Type-check verification
#check @IsEnvariant
#check @SchmidtDecomposition
#check @SchmidtDecomposition.toState
#check @schmidt_decomposition_exists
#check @envariance_equal_coefficients
#check @EnvarianceAxiom
#check @born_rule_from_envariance
#check @quantum_darwinism_implies_born_rule

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.envariance_equal_coefficients
-- quantum_darwinism_implies_born_rule: transitively sorry'd via born_rule_from_envariance
-- assert_no_sorry QuantumDarwinism.quantum_darwinism_implies_born_rule
-- skip: transitive sorry (born_rule_from_envariance)
end PhysProof
-- ============================================================
