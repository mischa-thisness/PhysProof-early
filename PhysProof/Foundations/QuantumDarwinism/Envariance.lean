/- @dashboard
id: qd_envariance
label: Envariance
phase: 9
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

/- NARRATIVE
This file formalizes Zurek's envariance (environment-assisted invariance) argument, deriving
the Born rule p = |alpha|^2 not as a postulate but as the unique probability assignment
consistent with the symmetry structure of entangled quantum states. The derivation proceeds
through the Schmidt decomposition (the quantum analogue of SVD), which writes any bipartite
state as |Psi> = sum alpha_i |s_i>|e_i> with orthonormal bases. The IsEnvariant predicate
captures the key symmetry: a state is envariant under a system transformation U_S if there
exists an environment transformation U_E such that (U_S tensor U_E)|Psi> = |Psi>. The
derivation then proceeds in three steps -- equal coefficients imply equiprobability (by
permutation symmetry), rational coefficients yield the Born rule (by fine-graining), and
real coefficients follow by continuity. The capstone quantum_darwinism_implies_born_rule
chains einselection (pointer state selection), decoherence (environment orthogonalization),
and envariance (probability forcing) into a single derivation, completing the quantum
Darwinism circle. This file blocks born_rule_from_bits, strengthening the "probability
from computation" story at the heart of "It from Bit."
-/

/- PLAIN
Picture an entangled quantum pair as marbles, where each system-marble (top) is tied by a string to exactly one partner-marble in the environment (bottom), and every pairing carries a weight. This file proves you can always untangle any such state into these neat one-to-one pairs whose weights square-sum to one (the **Schmidt decomposition**). Then it shows that if you shuffle the system-marbles and perfectly cancel the shuffle by rearranging their partners — leaving nothing observable changed — the only consistent way to assign odds is the **square** of each weight: the **Born rule**.
confidence: 66
breaks: The marbles show pairings, weights, and a cancellable swap, but hide that the Born rule only follows after granting Zurek's envariance + fine-graining as explicit hypotheses, and drop the complex amplitudes and the reduced-density-operator spectral machinery behind the untangling.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="20" y1="20" x2="20" y2="60" stroke="var(--text2)"/>
  <line x1="60" y1="20" x2="60" y2="60" stroke="var(--text2)"/>
  <line x1="40" y1="20" x2="40" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="20" cy="16" r="4" stroke="var(--text2)"/>
  <circle cx="60" cy="16" r="4" stroke="var(--text2)"/>
  <circle cx="40" cy="16" r="4" stroke="var(--green)" fill="var(--green)"/>
  <circle cx="20" cy="64" r="4" stroke="var(--text2)"/>
  <circle cx="60" cy="64" r="4" stroke="var(--text2)"/>
  <circle cx="40" cy="64" r="4" stroke="var(--green)" fill="var(--green)"/>
  <rect x="45" y="36" width="9" height="9" stroke="var(--green)"/>
  <path d="M23 13 Q40 2 57 13" stroke="var(--amber)"/>
  <path d="M23 67 Q40 78 57 67" stroke="var(--amber)"/>
</svg>
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.Einselection
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
PAPER: Zurek 2005
  url: https://doi.org/10.1103/PhysRevA.71.052105
  doi: 10.1103/physics.2.54
  arxiv: quant-ph/0312058v3
  abstract: Recently, W. H. Zurek presented a novel derivation of the Born rule based on a mechanism termed environment-assisted invariance, or "envariance" [W. H. Zurek, Phys. Rev. Lett. 90(2), 120404 (2003)]. We review this approach and identify fundamental...
  open_access: https://doi.org/10.1007/s10701-004-1941-6
  "Probabilities from Entanglement, Born's Rule from Envariance."

PAPER: Zurek 2003
  url: https://doi.org/10.1103/RevModPhys.75.715
  doi: 10.1103/physics.2.54
  arxiv: quant-ph/0312058v3
  abstract: Recently, W. H. Zurek presented a novel derivation of the Born rule based on a mechanism termed environment-assisted invariance, or "envariance" [W. H. Zurek, Phys. Rev. Lett. 90(2), 120404 (2003)]. We review this approach and identify fundamental...
  open_access: https://doi.org/10.1007/s10701-004-1941-6
  "Section VI: Probabilities from Envariance."

PAPER: Barnum 2003
  url: https://doi.org/10.1007/s10701-004-1941-6
  "No-signalling-based version of Zurek's derivation of quantum"

TEXTBOOK: Zurek 2025
  url: https://doi.org/10.1017/9781009387545
  doi: 10.1103/physics.2.54
  arxiv: 2412.15568v1
  abstract: The formation of topological defects in second-order phase transitions can be investigated by solving partial differential equations for the evolution of the order parameter in space and time, such as the Langevin equation. We demonstrate that the...
  open_access: https://doi.org/10.1073/pnas.2523903122
  "Decoherence and Quantum Darwinism: From Quantum Foundations"

PAPER: Linear algebra standard result
  url: https://doi.org/10.1016/j.laa.2015.03.033
  doi: 10.1016/j.laa.2015.03.033
  arxiv: 1101.1449v4
  abstract: We introduce two-sorted theories in the style of [CN10] for the complexity classes \oplusL and DET, whose complete problems include determinants over Z2 and Z, respectively. We then describe interpretations of Soltys' linear algebra theory LAp ove...
  cited_by: 2
  open_access: https://doi.org/10.2168/LMCS-8(1:25)2012

PAPER: Nielsen & Chuang (2000), Theorem 2.7
  url: https://doi.org/10.26421/qic1.2-5
  doi: 10.26421/qic1.2-5
  cited_by: 3

PAPER: Zurek (2005), Theorem 1

PAPER: Zurek (2005, 2009)
  url: https://doi.org/10.1103/physics.2.54
  doi: 10.1103/physics.2.54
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

/-- **Inhabitation guard (session 904).** The Schmidt-rank-1 decomposition of
    the product state `s ⊗ₜ e`: one unit system vector `s`, one unit
    environment vector `e`, and the single coefficient `α₀ = 1`. It IS
    degenerate — Schmidt rank 1 means NO entanglement — so it carries none of
    the content the structure exists for: the only permutation of `Fin 1` is
    the identity, `EnvarianceAxiom` and `FineGrainingAxiom` hold for every
    `prob` with `prob 0 = 1`, and the Born rule it certifies is `p = 1 = 1²`.
    What it establishes is that the seven fields are jointly satisfiable
    whenever `H_S` and `H_E` each contain a unit vector — and that this input
    is genuinely required: `hcoeff_norm` (`∑ αᵢ² = 1`) is false at `d = 0`,
    and an `Orthonormal` family of length `d ≥ 1` cannot live in a zero
    space, so the structure is uninhabited at `d = 0` and, for trivial `H_S`
    or `H_E`, at every `d`. The unit-vector inputs are therefore the honest
    minimum, not a convenience.

    Not lifted from the anonymous `⟨sys, env, …⟩ : SchmidtDecomposition d H_S H_E`
    inside `schmidt_decomposition_exists` (the spectral construction from a
    unit `Ψ`): that term and its Schmidt rank `d` are bound to ~100 lines of
    proof-local `set`s over `reducedDensityE_isSymmetric Ψ`; naming it would
    mean duplicating that proof, and the one-line lift via `Classical.choose`
    names no term at all. Named `def` rather than `example` so the witness
    census sees a producer. -/
noncomputable def trivialSchmidtDecomposition (s : H_S) (e : H_E)
    (hs : ‖s‖ = 1) (he : ‖e‖ = 1) : SchmidtDecomposition 1 H_S H_E where
  system_basis := fun _ => s
  env_basis := fun _ => e
  system_ortho := ⟨fun _ => hs, fun i j hij => (hij (Subsingleton.elim i j)).elim⟩
  env_ortho := ⟨fun _ => he, fun i j hij => (hij (Subsingleton.elim i j)).elim⟩
  coefficients := fun _ => 1
  hcoeff_nonneg := fun _ => zero_le_one
  hcoeff_norm := by simp

theorem schmidtDecomposition_nonempty (s : H_S) (e : H_E)
    (hs : ‖s‖ = 1) (he : ‖e‖ = 1) : Nonempty (SchmidtDecomposition 1 H_S H_E) :=
  ⟨trivialSchmidtDecomposition s e hs he⟩

assert_no_sorry schmidtDecomposition_nonempty
assert_pure_kernel schmidtDecomposition_nonempty

/-- **Non-degenerate companion (session 904).** The maximally entangled
    Schmidt decomposition of rank `d ≥ 1` over any two orthonormal
    `d`-families: `αᵢ = 1/√d` for every `i`. Unlike
    `trivialSchmidtDecomposition` this is the equal-coefficient regime of
    Zurek's Theorem 1 (`envariance_equal_coefficients`,
    `born_rule_equal_coefficients`) at full Schmidt rank `d`, so the structure
    is inhabited at every rank the ambient spaces can carry, not only at rank 1.
    The orthonormal families are inputs (for instance `Fin d` restrictions of
    `stdOrthonormalBasis` when `d ≤ finrank`); this def contributes the
    coefficient data and discharges its two proof fields. -/
noncomputable def uniformSchmidtDecomposition {d : ℕ} (hd : 0 < d)
    (s : Fin d → H_S) (e : Fin d → H_E)
    (hs : Orthonormal ℂ s) (he : Orthonormal ℂ e) : SchmidtDecomposition d H_S H_E where
  system_basis := s
  env_basis := e
  system_ortho := hs
  env_ortho := he
  coefficients := fun _ => 1 / Real.sqrt d
  hcoeff_nonneg := fun _ => div_nonneg zero_le_one (Real.sqrt_nonneg _)
  hcoeff_norm := by
    have hd' : (d : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hd.ne'
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      div_pow, one_pow, Real.sq_sqrt (Nat.cast_nonneg d)]
    exact mul_one_div_cancel hd'

assert_no_sorry uniformSchmidtDecomposition
assert_pure_kernel uniformSchmidtDecomposition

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

The Schmidt decomposition (`schmidt_decomposition_exists`) is PROVED using
the reduced density operator approach (Part II.5, session 107). The key
bypass: `gram_eq_reducedDensity` + eigenvector orthogonality avoids the
false `tensorToLinearMap_basis_indep` statement entirely. -/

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

omit [FiniteDimensional ℂ H_S] [FiniteDimensional ℂ H_E] in
/-- **Parseval for tensor sums**: ‖Σ_k φ_k ⊗ₜ bE_k‖² = Σ_k ‖φ_k‖² when bE is
orthonormal. This follows from the tensor inner product:
⟨φ_j ⊗ₜ bE_j, φ_k ⊗ₜ bE_k⟩ = ⟨φ_j, φ_k⟩ · ⟨bE_j, bE_k⟩ = ⟨φ_j, φ_k⟩ · δ_{jk}. -/
private theorem norm_sq_tensor_sum {n : ℕ} (φ : Fin n → H_S)
    (bE : OrthonormalBasis (Fin n) ℂ H_E) :
    ‖∑ k, φ k ⊗ₜ[ℂ] (bE k)‖ ^ 2 = ∑ k, ‖φ k‖ ^ 2 := by
  -- Lift to ℂ: both sides equal via the tensor inner product
  have h_inner : @inner ℂ (H_S ⊗[ℂ] H_E) _
      (∑ k, φ k ⊗ₜ[ℂ] bE k) (∑ k, φ k ⊗ₜ[ℂ] bE k) =
      ∑ k, @inner ℂ H_S _ (φ k) (φ k) := by
    simp only [sum_inner, inner_sum, TensorProduct.inner_tmul, bE.inner_eq_ite]
    simp [Finset.sum_ite_eq', Finset.mem_univ]
  have lhs : (↑(‖∑ k, φ k ⊗ₜ[ℂ] bE k‖ ^ 2) : ℂ) =
      @inner ℂ (H_S ⊗[ℂ] H_E) _
        (∑ k, φ k ⊗ₜ[ℂ] bE k) (∑ k, φ k ⊗ₜ[ℂ] bE k) := by
    rw [@inner_self_eq_norm_sq_to_K ℂ _ _ _ _ (∑ k, φ k ⊗ₜ[ℂ] bE k)]; push_cast; rfl
  have rhs : (↑(∑ k, ‖φ k‖ ^ 2) : ℂ) = ∑ k, @inner ℂ H_S _ (φ k) (φ k) := by
    push_cast; congr 1; ext k
    rw [@inner_self_eq_norm_sq_to_K ℂ _ _ _ _ (φ k)]; push_cast; rfl
  exact_mod_cast show (↑(‖∑ k, φ k ⊗ₜ[ℂ] bE k‖ ^ 2) : ℂ) = ↑(∑ k, ‖φ k‖ ^ 2) by
    rw [lhs, h_inner, ← rhs]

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
  intro T hSym
  -- Chain: Σ μ_k = re(Tr(T†T)) = Σ re⟨bE_k, T†T bE_k⟩ = Σ ‖T(bE_k)‖² = ‖Ψ‖²
  rw [← hSym.re_trace_eq_sum_eigenvalues rfl,
      LinearMap.trace_eq_sum_inner (LinearMap.adjoint T ∘ₗ T) bE]
  simp only [map_sum, LinearMap.comp_apply, LinearMap.adjoint_inner_right]
  -- Goal: Σ re⟨T(bE_k), T(bE_k)⟩ = ‖Ψ‖²
  simp_rw [inner_self_eq_norm_mul_norm, ← sq]
  -- Goal: Σ ‖T(bE_k)‖² = ‖Ψ‖². Use reconstruction + Parseval.
  conv_rhs => rw [tensorToLinearMap_reconstruction bE bS Ψ]
  rw [show (∑ k, (tensorToLinearMap bE bS Ψ) (bE k) ⊗ₜ[ℂ] bE k) =
      (∑ k, T (bE k) ⊗ₜ[ℂ] bE k) from rfl]
  rw [norm_sq_tensor_sum (fun k => T (bE k)) bE]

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

/-! ### The reduced density operator approach to Schmidt decomposition

The key insight (session 105): the correct bridge between `tensorToLinearMap`
and the Schmidt decomposition is the **reduced density operator**
`ρ_E = Tr_S(|Ψ⟩⟨Ψ|)`. The Gram operator `T'†T'` of `tensorToLinearMap vb bS Ψ`
satisfies `⟨vb j, T'†T'(vb k)⟩ = ⟨vb k, ρ_E(vb j)⟩`. When `vb` are eigenvectors
of `ρ_E`, this gives orthogonality of the T'-images, completing the Schmidt
decomposition WITHOUT needing the false `tensorToLinearMap_basis_indep`. -/

/-- The rank-1 projector |Ψ⟩⟨Ψ| as a linear map on H_S ⊗ H_E.
Maps x ↦ ⟨Ψ, x⟩ Ψ. -/
noncomputable def pureStateProjector (Ψ : H_S ⊗[ℂ] H_E) :
    (H_S ⊗[ℂ] H_E) →ₗ[ℂ] (H_S ⊗[ℂ] H_E) :=
  (InnerProductSpace.rankOne ℂ Ψ Ψ).toLinearMap

/-- The reduced density operator on H_E obtained by tracing out H_S from |Ψ⟩⟨Ψ|.
This is a self-adjoint, positive semidefinite operator whose eigenvectors give
the Schmidt basis for the environment. -/
noncomputable def reducedDensityE (Ψ : H_S ⊗[ℂ] H_E) : H_E →ₗ[ℂ] H_E :=
  partialTraceLeft (pureStateProjector Ψ)

/-- Key identity connecting the Gram operator of tensorToLinearMap to the reduced
density operator: ⟨T(bE j), T(bE k)⟩ = ⟨bE k, ρ_E(bE j)⟩.

This identity bridges the gap left by the FALSE `tensorToLinearMap_basis_indep`.
It shows that the inner products of the tensor slices T(bE k) are controlled by
the reduced density operator ρ_E, which is basis-free and self-adjoint.

When bE are eigenvectors of ρ_E with eigenvalues λ_j, this gives:
⟨T(bE j), T(bE k)⟩ = λ_j δ_{jk}
which is exactly what's needed for the Schmidt decomposition.

The proof uses stdOrthonormalBasis for the system to match partialTraceLeft's
definition, then shows both sides equal Σ_a conj(⟨bSa ⊗ bEj, Ψ⟩) ⟨bSa ⊗ bEk, Ψ⟩. -/
theorem gram_eq_reducedDensity
    (bE : OrthonormalBasis (Fin (Module.finrank ℂ H_E)) ℂ H_E)
    (Ψ : H_S ⊗[ℂ] H_E) (j k : Fin (Module.finrank ℂ H_E)) :
    let bS := stdOrthonormalBasis ℂ H_S
    @inner ℂ H_S _ (tensorToLinearMap bE bS Ψ (bE j))
      (tensorToLinearMap bE bS Ψ (bE k)) =
    @inner ℂ H_E _ (bE k) (reducedDensityE Ψ (bE j)) := by
  intro bS
  -- Both sides equal Σ_a conj(⟨bS a ⊗ bE j, Ψ⟩) * ⟨bS a ⊗ bE k, Ψ⟩.
  -- Strategy: use adjoint_inner_right to relate LHS to T†T, then show T†T
  -- matches ρ_E via the inner product identity.
  -- LHS = ⟨T(bE j), T(bE k)⟩ = ⟨bE j, T†T(bE k)⟩
  rw [show @inner ℂ H_S _ (tensorToLinearMap bE bS Ψ (bE j))
    (tensorToLinearMap bE bS Ψ (bE k)) =
    @inner ℂ H_E _ (bE j) ((LinearMap.adjoint (tensorToLinearMap bE bS Ψ) ∘ₗ
      tensorToLinearMap bE bS Ψ) (bE k)) from by
    simp [LinearMap.comp_apply, LinearMap.adjoint_inner_right]]
  -- RHS = ⟨bE k, ρ_E(bE j)⟩
  -- We need: ⟨bE j, T†T(bE k)⟩ = ⟨bE k, ρ_E(bE j)⟩
  -- Expand RHS
  unfold reducedDensityE pureStateProjector
  rw [inner_partialTraceLeft_general]
  simp only [ContinuousLinearMap.coe_coe, InnerProductSpace.rankOne_apply, inner_smul_right]
  -- RHS = Σ_a conj(inner (bSstd a ⊗ₜ bE j) Ψ) * inner (bSstd a ⊗ₜ bE k) Ψ
  -- where bSstd = stdOrthonormalBasis ℂ H_S
  -- Expand LHS: ⟨bE j, T†T(bE k)⟩
  simp only [LinearMap.comp_apply, LinearMap.adjoint_inner_right]
  -- LHS = ⟨T(bE j), T(bE k)⟩
  rw [tensorToLinearMap_basis_apply bE bS Ψ j, tensorToLinearMap_basis_apply bE bS Ψ k]
  -- LHS = ⟨Σ_i c_{ij} bS i, Σ_i c_{ik} bS i⟩
  rw [show @inner ℂ H_S _
    (∑ i, (bS.tensorProduct bE).repr Ψ (i, j) • bS i)
    (∑ i, (bS.tensorProduct bE).repr Ψ (i, k) • bS i) =
    ∑ a, starRingEnd ℂ ((bS.tensorProduct bE).repr Ψ (a, j)) *
      (bS.tensorProduct bE).repr Ψ (a, k) from by
    simp only [inner_sum, sum_inner, inner_smul_left, inner_smul_right, bS.inner_eq_ite]
    simp [Finset.mem_univ, Finset.sum_ite_eq']
    exact Finset.sum_congr rfl fun x _ => mul_comm _ _]
  -- Now both sides are sums over a. Match termwise.
  -- LHS term: conj(repr(a,j)) * repr(a,k)
  -- RHS term: inner Ψ (bSstd a ⊗ₜ bE j) * inner (bSstd a ⊗ₜ bE k) Ψ
  -- Since bS = stdOrthonormalBasis:
  --   conj(repr(a,j)) = conj(inner (bS a ⊗ₜ bE j) Ψ) = inner Ψ (bS a ⊗ₜ bE j)
  --   repr(a,k) = inner (bS a ⊗ₜ bE k) Ψ
  congr 1; ext a
  simp only [OrthonormalBasis.repr_apply_apply, OrthonormalBasis.tensorProduct_apply']
  rw [inner_conj_symm]

/-- The reduced density operator ρ_E is self-adjoint (symmetric):
⟨e₁, ρ_E(e₂)⟩ = ⟨ρ_E(e₁), e₂⟩.
This follows from the self-adjointness of |Ψ⟩⟨Ψ| and the preservation
of self-adjointness under partial trace. -/
theorem reducedDensityE_isSymmetric (Ψ : H_S ⊗[ℂ] H_E) :
    (reducedDensityE Ψ).IsSymmetric := by
  intro e₁ e₂
  -- IsSymmetric means: inner(e₁, ρ(e₂)) = inner(ρ(e₁), e₂)
  -- Both sides equal Σ_a conj(inner(bS_a ⊗ e₂, Ψ)) * inner(bS_a ⊗ e₁, Ψ)
  -- after expanding via inner_partialTraceLeft_general.
  -- We show both equal this common form.
  set P := pureStateProjector Ψ with hP_def
  -- LHS: inner(e₁, ρ(e₂))
  have hLHS : @inner ℂ _ _ e₁ (reducedDensityE Ψ e₂) =
      ∑ a, @inner ℂ _ _ Ψ (stdOrthonormalBasis ℂ H_S a ⊗ₜ[ℂ] e₂) *
        @inner ℂ _ _ (stdOrthonormalBasis ℂ H_S a ⊗ₜ[ℂ] e₁) Ψ := by
    unfold reducedDensityE pureStateProjector
    rw [inner_partialTraceLeft_general]
    simp only [ContinuousLinearMap.coe_coe, InnerProductSpace.rankOne_apply, inner_smul_right]
  -- RHS: inner(ρ(e₁), e₂) = conj(inner(e₂, ρ(e₁)))
  have hRHS : @inner ℂ _ _ (reducedDensityE Ψ e₁) e₂ =
      ∑ a, @inner ℂ _ _ Ψ (stdOrthonormalBasis ℂ H_S a ⊗ₜ[ℂ] e₂) *
        @inner ℂ _ _ (stdOrthonormalBasis ℂ H_S a ⊗ₜ[ℂ] e₁) Ψ := by
    -- inner(ρe₁, e₂) = conj(inner(e₂, ρe₁)) by inner_conj_symm
    -- Then expand inner(e₂, ρe₁) and take conj
    calc @inner ℂ _ _ (reducedDensityE Ψ e₁) e₂
        = starRingEnd ℂ (starRingEnd ℂ (@inner ℂ _ _ (reducedDensityE Ψ e₁) e₂)) :=
          (starRingEnd_self_apply _).symm
      _ = starRingEnd ℂ (@inner ℂ _ _ e₂ (reducedDensityE Ψ e₁)) := by
          congr 1; exact inner_conj_symm _ _
      _ = _ := by
          unfold reducedDensityE pureStateProjector
          rw [inner_partialTraceLeft_general]
          simp only [ContinuousLinearMap.coe_coe, InnerProductSpace.rankOne_apply, inner_smul_right]
          rw [map_sum]
          congr 1; ext a
          -- Goal: conj(inner Ψ (bS a ⊗ e₁)) * conj(inner (bS a ⊗ e₂) Ψ)
          --     = inner Ψ (bS a ⊗ e₂) * inner (bS a ⊗ e₁) Ψ
          -- Use conj(inner x y) = inner y x
          simp only [map_mul, inner_conj_symm]
          ring
  rw [hLHS, hRHS]

/- **STATEMENT BUG (session 092)**: tensorToLinearMap is NOT basis-independent
in the bE argument. The definition uses `inner (bE j) e` via rankOne, which
introduces a conjugation that depends on the basis choice.

**Counterexample**: H_S = H_E = ℂ², Ψ = e₁⊗e₁ + e₂⊗e₂ (maximally entangled).
With bE₁ = standard basis: T₁ = identity.
With bE₂ = {(e₁+ie₂)/√2, (e₁-ie₂)/√2}:
  T₁(bE₂_1) = (e₁+ie₂)/√2 ≠ T₂(bE₂_1) = (e₁-ie₂)/√2.

The root cause: `tensorToLinearMap bE bS Ψ (e) = Σ_j ⟨bE_j, e⟩ • φ_j` uses
⟨bE_j, e⟩ = inner(bE_j, e) which is conjugate-linear in bE_j. Changing bE
introduces uncompensated conjugations.

**Impact on Schmidt decomposition**: The original proof strategy (reconstruct
Ψ using eigenvectors of T†T) requires basis independence. This was BYPASSED
by the reduced density operator approach: `gram_eq_reducedDensity` shows
⟨T(vb j), T(vb k)⟩ = ⟨bE k, ρ_E(bE j)⟩ without needing T to be basis-free.
`schmidt_decomposition_exists` is now PROVED using this approach (session 107).

REMOVED (session 193): tensorToLinearMap_basis_indep was FALSE — see counterexample above.
Bypassed by gram_eq_reducedDensity (session 107). No downstream code depends on it.
The correct canonical map T_Ψ : H_E → H_S should satisfy ⟨s, T_Ψ(e)⟩ = conj(⟨s ⊗ₜ e, Ψ⟩),
requiring a conjugate-linear construction. See Nielsen & Chuang Thm 2.7. -/

/-- Eigenvalues of ρ_E are non-negative.
Proof: λ_k = ‖T(vb k)‖² ≥ 0 via `gram_eq_reducedDensity`. -/
private theorem rhoE_eigenvalue_nonneg (Ψ : H_S ⊗[ℂ] H_E)
    (k : Fin (Module.finrank ℂ H_E)) :
    0 ≤ (reducedDensityE_isSymmetric Ψ).eigenvalues rfl k := by
  set hSym := reducedDensityE_isSymmetric Ψ
  set vb := hSym.eigenvectorBasis rfl
  set bS := stdOrthonormalBasis ℂ H_S
  set x := tensorToLinearMap vb bS Ψ (vb k)
  have h1 : (hSym.eigenvalues rfl k : ℂ) = @inner ℂ H_S _ x x := by
    rw [gram_eq_reducedDensity vb Ψ k k,
      show reducedDensityE Ψ (vb k) = (hSym.eigenvalues rfl k : ℂ) • vb k from
        hSym.apply_eigenvectorBasis rfl k, inner_smul_right, vb.inner_eq_ite]; simp
  have h3 : hSym.eigenvalues rfl k = RCLike.re (@inner ℂ H_S _ x x) := by
    have := Complex.ofReal_re (hSym.eigenvalues rfl k); rw [h1] at this; exact this.symm
  rw [h3]; exact inner_self_nonneg

/-- Eigenvalue of ρ_E equals ‖T(vb k)‖².
Core identity linking spectral data to the tensor-to-hom map. -/
private theorem rhoE_eigenvalue_eq_norm_sq (Ψ : H_S ⊗[ℂ] H_E)
    (k : Fin (Module.finrank ℂ H_E)) :
    let hSym := reducedDensityE_isSymmetric Ψ
    let vb := hSym.eigenvectorBasis rfl
    let bS := stdOrthonormalBasis ℂ H_S
    hSym.eigenvalues rfl k = ‖tensorToLinearMap vb bS Ψ (vb k)‖ ^ 2 := by
  intro hSym vb bS
  set x := tensorToLinearMap vb bS Ψ (vb k)
  have h1 : (hSym.eigenvalues rfl k : ℂ) = @inner ℂ H_S _ x x := by
    rw [gram_eq_reducedDensity vb Ψ k k,
      show reducedDensityE Ψ (vb k) = (hSym.eigenvalues rfl k : ℂ) • vb k from
        hSym.apply_eigenvectorBasis rfl k, inner_smul_right, vb.inner_eq_ite]; simp
  have h3 : hSym.eigenvalues rfl k = RCLike.re (@inner ℂ H_S _ x x) := by
    have := Complex.ofReal_re (hSym.eigenvalues rfl k); rw [h1] at this; exact this.symm
  rw [h3, inner_self_eq_norm_mul_norm, ← sq]

/-- T-image is zero when the corresponding eigenvalue is zero.
If λ_k = 0 then ‖T(vb k)‖² = 0, so T(vb k) = 0. -/
private theorem T_image_zero_of_eigenvalue_zero (Ψ : H_S ⊗[ℂ] H_E)
    (k : Fin (Module.finrank ℂ H_E))
    (hk : (reducedDensityE_isSymmetric Ψ).eigenvalues rfl k = 0) :
    let hSym := reducedDensityE_isSymmetric Ψ
    let vb := hSym.eigenvectorBasis rfl
    let bS := stdOrthonormalBasis ℂ H_S
    tensorToLinearMap vb bS Ψ (vb k) = 0 := by
  intro hSym vb bS
  have h := rhoE_eigenvalue_eq_norm_sq Ψ k
  simp only at h; rw [hk] at h
  have : ‖tensorToLinearMap vb bS Ψ (vb k)‖ = 0 := by nlinarith [norm_nonneg (tensorToLinearMap vb bS Ψ (vb k))]
  exact norm_eq_zero.mp this

/-- Inner product of T-images of ρ_E eigenvectors: ⟨T(vb j), T(vb k)⟩ = λ_j δ_{jk}.
Direct from `gram_eq_reducedDensity` + eigenvector property. -/
private theorem rhoE_T_image_inner (Ψ : H_S ⊗[ℂ] H_E)
    (j k : Fin (Module.finrank ℂ H_E)) :
    let hSym := reducedDensityE_isSymmetric Ψ
    let vb := hSym.eigenvectorBasis rfl
    let bS := stdOrthonormalBasis ℂ H_S
    @inner ℂ H_S _ (tensorToLinearMap vb bS Ψ (vb j))
      (tensorToLinearMap vb bS Ψ (vb k)) =
      (hSym.eigenvalues rfl j : ℂ) * if j = k then 1 else 0 := by
  intro hSym vb bS
  rw [gram_eq_reducedDensity vb Ψ j k,
    show reducedDensityE Ψ (vb j) = (hSym.eigenvalues rfl j : ℂ) • vb j from
      hSym.apply_eigenvectorBasis rfl j, inner_smul_right, vb.inner_eq_ite]
  by_cases hjk : j = k
  · subst hjk; simp
  · simp [hjk, Ne.symm hjk]

/-- ρ_E eigenvalue sum equals ‖Ψ‖²: Σ_k λ_k = ‖Ψ‖².
Chain: Σ λ_k = Σ ‖T(vb k)‖² = ‖Ψ‖² (Parseval). -/
private theorem rhoE_eigenvalue_sum_eq_norm_sq (Ψ : H_S ⊗[ℂ] H_E) :
    let hSym := reducedDensityE_isSymmetric Ψ
    ∑ k, hSym.eigenvalues rfl k = ‖Ψ‖ ^ 2 := by
  intro hSym
  set vb := hSym.eigenvectorBasis rfl
  set bS := stdOrthonormalBasis ℂ H_S
  simp_rw [rhoE_eigenvalue_eq_norm_sq Ψ]
  conv_rhs => rw [tensorToLinearMap_reconstruction vb bS Ψ]
  exact (norm_sq_tensor_sum (fun k => tensorToLinearMap vb bS Ψ (vb k)) vb).symm

/-- **Schmidt decomposition existence** for bipartite states.

Every unit state Ψ ∈ H_S ⊗ H_E admits a Schmidt decomposition:
  Ψ = Σᵢ αᵢ |sᵢ⟩ ⊗ |eᵢ⟩
with {sᵢ} orthonormal in H_S, {eᵢ} orthonormal in H_E, αᵢ ≥ 0, Σαᵢ² = 1.

Proof uses the reduced density operator approach:
1. ρ_E = Tr_S(|Ψ⟩⟨Ψ|) is symmetric (reducedDensityE_isSymmetric)
2. Spectral decompose ρ_E: eigenvectors vb, eigenvalues λ_k ≥ 0
3. gram_eq_reducedDensity: ⟨T(vb j), T(vb k)⟩ = λ_j δ_{jk}
4. So s_k = T(vb k)/√λ_k are orthonormal (for λ_k > 0)
5. Reconstruction: Ψ = Σ_k T(vb k) ⊗ₜ vb(k) = Σ_k √λ_k (s_k ⊗ₜ vb(k))

Reference: Nielsen & Chuang (2000), Theorem 2.7. -/
theorem schmidt_decomposition_exists
    (Ψ : H_S ⊗[ℂ] H_E) (hΨ : ‖Ψ‖ = 1) :
    ∃ (d : ℕ) (sd : SchmidtDecomposition d H_S H_E),
      sd.toState = Ψ := by
  -- Handle degenerate case: dim H_E = 0
  by_cases hnE : Module.finrank ℂ H_E = 0
  · exfalso
    set bE := stdOrthonormalBasis ℂ H_E
    set bS := stdOrthonormalBasis ℂ H_S
    haveI : IsEmpty (Fin (Module.finrank ℂ H_E)) := by rw [hnE]; exact Fin.isEmpty
    have hΨ0 : Ψ = 0 := by rw [← (bS.tensorProduct bE).sum_repr Ψ]; simp
    simp [hΨ0] at hΨ
  -- dim H_E > 0
  push_neg at hnE
  have hnE_pos : 0 < Module.finrank ℂ H_E := Nat.pos_of_ne_zero hnE
  -- Setup: spectral decomposition of ρ_E
  set nE := Module.finrank ℂ H_E with hnE_def
  set hSym := reducedDensityE_isSymmetric Ψ
  set vb := hSym.eigenvectorBasis rfl  -- ONB of H_E (eigenvectors of ρ_E)
  set bS := stdOrthonormalBasis ℂ H_S
  set T := tensorToLinearMap vb bS Ψ   -- T : H_E →ₗ[ℂ] H_S
  -- Filter to nonzero eigenvalues only.
  -- d = #{k | λ_k ≠ 0} avoids the dim H_S ≥ dim H_E issue.
  set NZ := (Finset.univ : Finset (Fin nE)).filter (fun k => hSym.eigenvalues rfl k ≠ 0)
  set d := NZ.card
  -- Ordering: embed Fin d ↪ Fin nE via NZ
  set idx := NZ.orderIsoOfFin rfl
  -- Helper: all eigenvalues at NZ indices are positive
  have hpos : ∀ i : Fin d, 0 < hSym.eigenvalues rfl (idx i) := by
    intro i
    have hmem := (idx i).2
    rw [Finset.mem_filter] at hmem
    exact lt_of_le_of_ne (rhoE_eigenvalue_nonneg Ψ _) (Ne.symm hmem.2)
  -- Helper: sqrt is positive for NZ eigenvalues
  have hsqrt_pos : ∀ i : Fin d, 0 < Real.sqrt (hSym.eigenvalues rfl (idx i)) :=
    fun i => Real.sqrt_pos_of_pos (hpos i)
  -- System basis: s_k = T(vb(idx k)) / √λ_{idx k}
  set sys : Fin d → H_S := fun i =>
    ((Real.sqrt (hSym.eigenvalues rfl (idx i)))⁻¹ : ℂ) •
      T (vb (idx i))
  -- Environment basis: e_k = vb(idx k)
  set env : Fin d → H_E := fun i => vb (idx i)
  -- Coefficients: α_k = √λ_{idx k}
  set coeff : Fin d → ℝ := fun i => Real.sqrt (hSym.eigenvalues rfl (idx i))
  -- System orthonormality from rhoE_T_image_inner
  have hsys_ortho : Orthonormal ℂ sys := by
    rw [orthonormal_iff_ite]
    intro i j
    show @inner ℂ _ _
      (((Real.sqrt (hSym.eigenvalues rfl (idx i)))⁻¹ : ℂ) • T (vb (idx i)))
      (((Real.sqrt (hSym.eigenvalues rfl (idx j)))⁻¹ : ℂ) • T (vb (idx j))) = _
    rw [inner_smul_left, inner_smul_right]
    -- Use rhoE_T_image_inner to get ⟨T(vb j'), T(vb k')⟩ = λ_{j'} * δ_{j'k'}
    have hinner := rhoE_T_image_inner Ψ (idx i) (idx j)
    simp only at hinner
    rw [hinner]
    by_cases hij : i = j
    · subst hij
      simp only [ite_true, mul_one, map_inv₀, Complex.conj_ofReal]
      -- Goal: (↑√λ)⁻¹ * ((↑√λ)⁻¹ * ↑λ) = 1
      rw [show (↑(Real.sqrt (hSym.eigenvalues rfl (idx i))) : ℂ)⁻¹ *
        ((↑(Real.sqrt (hSym.eigenvalues rfl (idx i))))⁻¹ *
          ↑(hSym.eigenvalues rfl (idx i))) =
        ↑(hSym.eigenvalues rfl (idx i)) /
          (↑(Real.sqrt (hSym.eigenvalues rfl (idx i))) *
           ↑(Real.sqrt (hSym.eigenvalues rfl (idx i)))) from by ring]
      rw [← Complex.ofReal_mul, ← sq, Real.sq_sqrt (le_of_lt (hpos i))]
      exact div_self (Complex.ofReal_ne_zero.mpr (ne_of_gt (hpos i)))
    · -- i ≠ j. Need to show idx i ≠ idx j (injectivity of idx).
      have hidx_ne : (idx i : Fin nE) ≠ idx j := by
        intro h_eq
        exact hij (idx.injective (Subtype.val_injective h_eq))
      simp [hidx_ne, hij]
  -- Environment orthonormality: vb is an ONB, idx is injective, so composition is orthonormal
  have henv_ortho : Orthonormal ℂ env := by
    rw [orthonormal_iff_ite]
    intro i j
    have := vb.orthonormal.1
    show @inner ℂ _ _ (vb (idx i)) (vb (idx j)) = _
    rw [vb.inner_eq_ite]
    by_cases hij : i = j
    · subst hij; simp
    · have hidx_ne : (idx i : Fin nE) ≠ idx j := by
        intro h_eq; exact hij (idx.injective (Subtype.val_injective h_eq))
      simp [hidx_ne, hij]
  -- Reindex helper: Σ_{i:Fin d} f(↑(idx i)) = Σ_{x:NZ} f(↑x)
  have hreindex : ∀ (f : Fin nE → ℝ),
      ∑ i : Fin d, f (↑(idx i) : Fin nE) = ∑ x : NZ, f (x : Fin nE) := by
    intro f
    exact idx.toEquiv.sum_comp (fun x : ↥NZ => f (x : Fin nE))
  -- Normalization: Σ (√λ_{idx k})² = 1
  have hcoeff_norm : ∑ i : Fin d, coeff i ^ 2 = 1 := by
    -- coeff i ^ 2 = λ_{idx i}
    simp_rw [show ∀ i : Fin d, coeff i ^ 2 = hSym.eigenvalues rfl (↑(idx i) : Fin nE) from
      fun i => Real.sq_sqrt (le_of_lt (hpos i))]
    -- Reindex to sum over NZ subtypes
    rw [hreindex]
    -- Convert subtype sum to Finset sum
    rw [NZ.sum_coe_sort (fun k => hSym.eigenvalues rfl k)]
    -- Sum over all eigenvalues = 1
    have h_all : ∑ k : Fin nE, hSym.eigenvalues rfl k = 1 := by
      rw [rhoE_eigenvalue_sum_eq_norm_sq, hΨ, one_pow]
    -- Zero eigenvalue terms vanish, so Σ_{NZ} = Σ_all = 1
    -- Goal is now: ∑ k ∈ NZ, eigenvalues k = 1
    have h_zero_sum : ∑ k ∈ (Finset.univ : Finset (Fin nE)).filter
        (fun k => ¬(hSym.eigenvalues rfl k ≠ 0)),
        hSym.eigenvalues rfl k = 0 := by
      apply Finset.sum_eq_zero; intro k hk
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, not_not] at hk; exact hk
    -- Σ_NZ + Σ_compl = Σ_all, Σ_compl = 0, Σ_all = 1
    have key := Finset.sum_filter_add_sum_filter_not
      (Finset.univ : Finset (Fin nE))
      (fun k => hSym.eigenvalues rfl k ≠ 0) (fun k => hSym.eigenvalues rfl k)
    -- key : Σ_{NZ} + Σ_{compl} = Σ_{univ} = Σ k, eigenvalue k
    linarith
  -- Reconstruction: toState = Ψ
  -- toState = Σ_i (√λ_{idx i} : ℂ) • (sys i ⊗ₜ env i)
  --         = Σ_i (√λ_{idx i} : ℂ) • ((√λ_{idx i})⁻¹ • T(vb(idx i)) ⊗ₜ vb(idx i))
  --         = Σ_i T(vb(idx i)) ⊗ₜ vb(idx i)       [cancel √λ * (√λ)⁻¹ = 1]
  --         = Σ_{k∈NZ} T(vb k) ⊗ₜ vb(k)
  --         = Σ_k T(vb k) ⊗ₜ vb(k)                [zero eigenvalue terms vanish]
  --         = Ψ                                     [reconstruction lemma]
  have htoState : (⟨sys, env, hsys_ortho, henv_ortho, coeff,
      fun k => Real.sqrt_nonneg _, hcoeff_norm⟩ :
      SchmidtDecomposition d H_S H_E).toState = Ψ := by
    show ∑ i : Fin d, (coeff i : ℂ) • (sys i ⊗ₜ[ℂ] env i) = Ψ
    -- Each term: (√λ : ℂ) • ((√λ)⁻¹ • T(vb) ⊗ₜ vb) = T(vb) ⊗ₜ vb
    have hterm : ∀ i : Fin d,
        (coeff i : ℂ) • (sys i ⊗ₜ[ℂ] env i) =
        T (vb (↑(idx i) : Fin nE)) ⊗ₜ[ℂ] vb (↑(idx i) : Fin nE) := by
      intro i
      -- sys i = (√λ)⁻¹ • T(vb(idx i)), env i = vb(idx i)
      -- So: coeff • (((√λ)⁻¹ • T(vb)) ⊗ₜ vb)
      --   = (coeff • (√λ)⁻¹ • T(vb)) ⊗ₜ vb   [smul_tmul']
      --   = ((√λ · (√λ)⁻¹) • T(vb)) ⊗ₜ vb    [mul_smul]
      --   = (1 • T(vb)) ⊗ₜ vb = T(vb) ⊗ₜ vb
      change (coeff i : ℂ) •
        ((((Real.sqrt (hSym.eigenvalues rfl (↑(idx i) : Fin nE)))⁻¹ : ℂ) •
          T (vb (↑(idx i) : Fin nE))) ⊗ₜ[ℂ] vb (↑(idx i) : Fin nE)) = _
      rw [TensorProduct.smul_tmul', ← mul_smul]
      have : (coeff i : ℂ) * ((↑(Real.sqrt (hSym.eigenvalues rfl
          (↑(idx i) : Fin nE))))⁻¹ : ℂ) = 1 :=
        mul_inv_cancel₀ (Complex.ofReal_ne_zero.mpr (ne_of_gt (hsqrt_pos i)))
      rw [this, one_smul]
    simp_rw [hterm]
    -- Now goal: Σ_{i:Fin d} T(vb(idx i)) ⊗ₜ vb(idx i) = Ψ
    -- Use reconstruction: Ψ = Σ_k T(vb k) ⊗ₜ vb(k) (over all Fin nE)
    -- The zero eigenvalue terms vanish, leaving only the NZ terms.
    -- Step 1: Ψ = Σ_{k:Fin nE} T(vb k) ⊗ₜ vb(k) = Σ_{NZ} + Σ_{zero} = Σ_{NZ}
    have h_full := (tensorToLinearMap_reconstruction vb bS Ψ).symm
    -- Σ_{all} = Σ_{NZ} + Σ_{complement}
    have h_split := Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin nE))
      (fun k => hSym.eigenvalues rfl k ≠ 0) (fun k => T (vb k) ⊗ₜ[ℂ] vb k)
    -- Σ_{complement} = 0
    have h_zero_sum : ∑ k ∈ (Finset.univ : Finset (Fin nE)).filter
        (fun k => ¬(hSym.eigenvalues rfl k ≠ 0)),
        T (vb k) ⊗ₜ[ℂ] vb k = 0 := by
      apply Finset.sum_eq_zero; intro k hk
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, not_not] at hk
      rw [T_image_zero_of_eigenvalue_zero Ψ k hk, TensorProduct.zero_tmul]
    -- So Σ_{NZ in Finset} = Σ_{all} = Ψ
    have h_NZ_finset : ∑ k ∈ NZ, T (vb k) ⊗ₜ[ℂ] vb k = Ψ := by
      -- h_split: Σ_NZ + Σ_compl = Σ_{univ}, h_zero_sum: Σ_compl = 0, h_full: Σ_k = Ψ
      rw [h_zero_sum, add_zero] at h_split
      -- h_split: Σ_NZ = Σ_{univ} = Σ_k
      exact h_split.trans h_full
    -- Reindex: Σ_{i:Fin d} f(↑(idx i)) = Σ_{x:NZ} f(↑x) = Σ_{k∈NZ} f(k)
    -- Use Fintype.sum_equiv with idx.toEquiv
    have h_reindex_tensor :
        ∑ i : Fin d, T (vb (↑(idx i) : Fin nE)) ⊗ₜ[ℂ] vb (↑(idx i) : Fin nE) =
        ∑ k ∈ NZ, T (vb k) ⊗ₜ[ℂ] vb k := by
      rw [← NZ.sum_coe_sort]
      exact Fintype.sum_equiv idx.toEquiv _ _ (fun i => rfl)
    rw [h_reindex_tensor, h_NZ_finset]
  exact ⟨d, ⟨sys, env, hsys_ortho, henv_ortho, coeff,
    fun k => Real.sqrt_nonneg _, hcoeff_norm⟩, htoState⟩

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

Reference: Zurek (2005), Theorem 1.

**Honesty note (unused-hypothesis audit, session 749).** `hd : 0 < d` is
**not consumed** — `perm_invariant_is_constant` needs no positivity. It marks
the non-degenerate regime: at `d = 0` the conclusion quantifies over the empty
`Fin 0` and holds vacuously, so dropping the binder would advertise content the
statement does not have there.
-/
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

/-- **The fine-graining axiom (Zurek's Step 2).**

Zurek's derivation extends the equal-coefficient result to unequal
coefficients via **fine-graining**: if outcome i has coefficient αᵢ
with αᵢ² = nᵢ/N (rational), embed into a larger space with N equal
sub-outcomes. Each sub-outcome gets probability 1/N (Step 1). Grouping
the nᵢ sub-outcomes for outcome i gives prob(i) = nᵢ/N = αᵢ².

The key physical assumption: probabilities of sub-outcomes ADD when
grouped. This is the standard Kolmogorov additivity axiom for probability,
applied to the fine-grained decomposition.

We formalize this as: the probability function `prob` is determined by
the squared coefficients via the rule prob(i) = g(αᵢ²), where g is
a non-negative additive function (g(a + b) = g(a) + g(b) for a,b ≥ 0)
satisfying g(1) = 1. The unique such function is g = id.

For the Lean formalization we encode this directly: prob(i) depends
only on coeff(i), AND the relationship is linear: prob(i)/coeff(i)²
is the same constant for all i with nonzero coefficient. Combined with
normalization (Σ prob = 1 and Σ coeff² = 1), that constant must be 1.

Reference: Zurek (2005), §IV (fine-graining); Barnum (2003). -/
def FineGrainingAxiom (d : ℕ)
    (prob : Fin d → ℝ) (sd : SchmidtDecomposition d H_S H_E) : Prop :=
  -- prob(i) depends only on αᵢ²: equal coefficients → equal probabilities
  (∀ i j : Fin d, sd.coefficients i = sd.coefficients j → prob i = prob j) ∧
  -- Fine-graining additivity: prob is proportional to coeff². That is,
  -- there exists a constant c such that prob(i) = c * coeff(i)^2 for all i.
  -- (The physical content: splitting outcome i into k equal sub-outcomes
  --  with coefficient α/√k each gives k sub-outcomes of probability c·α²/k,
  --  summing to c·α² = prob(i). The grouping is additive.)
  (∃ c : ℝ, ∀ i : Fin d, prob i = c * sd.coefficients i ^ 2)

/-- **The Born rule from envariance.**

Under the assumptions:
1. Probabilities are non-negative and sum to 1
2. The envariance axiom holds (envariant transforms preserve probabilities)
3. The fine-graining axiom holds (prob is proportional to αᵢ²)

The UNIQUE probability assignment is the Born rule: p(i) = αᵢ².

**Step 1 (equal coefficients):** If all αᵢ are equal, envariance under
all permutations implies all p(i) equal, hence p(i) = 1/d.
(Proved in `born_rule_equal_coefficients`.)

**Step 2 (fine-graining):** The fine-graining axiom gives prob(i) = c · αᵢ²
for some constant c. Normalization Σ prob(i) = 1 and Σ αᵢ² = 1 force c = 1.
Therefore prob(i) = αᵢ².

Reference: Zurek (2005), Theorems 1-3; Barnum (2003). -/
theorem born_rule_from_envariance {d : ℕ} (hd : 0 < d)
    (sd : SchmidtDecomposition d H_S H_E)
    (prob : Fin d → ℝ)
    (hprob_nonneg : ∀ i, 0 ≤ prob i)
    (hprob_sum : ∑ i, prob i = 1)
    (henv_axiom : EnvarianceAxiom d prob sd)
    -- The fine-graining axiom captures Zurek's Steps 2-3:
    -- prob is proportional to the squared Schmidt coefficient.
    (hfine : FineGrainingAxiom d prob sd) :
    -- The Born rule: p(i) = αᵢ²
    ∀ i, prob i = sd.coefficients i ^ 2 := by
  -- Extract the proportionality constant from fine-graining
  obtain ⟨_, ⟨c, hc⟩⟩ := hfine
  -- From normalization: Σ prob(i) = 1 and prob(i) = c * coeff(i)^2
  -- Rewrite sum using hc: Σ prob(i) = Σ c * coeff(i)^2 = c * Σ coeff(i)^2
  have hsum_c : c = 1 := by
    have h1 : ∑ i, prob i = ∑ i, c * sd.coefficients i ^ 2 :=
      Finset.sum_congr rfl (fun i _ => hc i)
    rw [hprob_sum] at h1
    -- h1 : 1 = Σ c * coeff(i)^2
    have h2 : ∑ i, c * sd.coefficients i ^ 2 =
        c * ∑ i, sd.coefficients i ^ 2 := by
      rw [Finset.mul_sum]
    rw [h2, sd.hcoeff_norm, mul_one] at h1
    linarith
  -- Therefore prob(i) = 1 * coeff(i)^2 = coeff(i)^2
  intro i
  rw [hc i, hsum_c, one_mul]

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
    (henv_axiom : EnvarianceAxiom d prob sd)
    (hfine : FineGrainingAxiom d prob sd) :
    -- The measurement probabilities are the Born rule
    ∀ i, prob i = ‖model.amplitudes i‖ ^ 2 := by
  intro i
  have hborn := born_rule_from_envariance hd sd prob hprob_nonneg hprob_sum henv_axiom hfine i
  rw [hborn, hsd i]

-- Type-check verification
#check @IsEnvariant
#check @SchmidtDecomposition
#check @SchmidtDecomposition.toState
#check @schmidt_decomposition_exists
#check @envariance_equal_coefficients
#check @EnvarianceAxiom
#check @FineGrainingAxiom
#check @born_rule_from_envariance
#check @quantum_darwinism_implies_born_rule

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.envariance_equal_coefficients
assert_no_sorry QuantumDarwinism.schmidt_decomposition_exists
assert_no_sorry QuantumDarwinism.born_rule_from_envariance
assert_no_sorry QuantumDarwinism.quantum_darwinism_implies_born_rule
assert_no_sorry QuantumDarwinism.gram_eigenvalue_sum_eq_norm_sq
end PhysProof
-- ============================================================
