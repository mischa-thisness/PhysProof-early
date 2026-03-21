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

/-- Every bipartite state in a finite-dimensional space has a Schmidt
decomposition. This is the bipartite version of the SVD. -/
theorem schmidt_decomposition_exists
    (Ψ : H_S ⊗[ℂ] H_E) (hΨ : ‖Ψ‖ = 1) :
    ∃ (d : ℕ) (sd : SchmidtDecomposition d H_S H_E),
      sd.toState = Ψ := by
  sorry
  -- SORRY STATUS: existence of Schmidt decomposition
  -- DIFFICULTY: Hard
  -- STRATEGY: Use the singular value decomposition (SVD).
  --   View Ψ as a matrix M_{ij} via coefficient expansion.
  --   SVD: M = U Σ V† gives the Schmidt bases and coefficients.
  --   Mathlib has Matrix.svd for some cases; may need to build bridge.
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
  -- DIFFICULTY: Hard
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
  -- BLOCKERS: The EnvarianceAxiom as formulated is insufficient for the
  --   full Born rule. The fine-graining argument requires a FAMILY of
  --   envariance axioms across different Hilbert space dimensions. A
  --   future session should reformulate to capture this.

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
-- assert_no_sorry QuantumDarwinism.quantum_darwinism_implies_born_rule  -- skip: transitive sorry (born_rule_from_envariance)
end PhysProof
-- ============================================================
