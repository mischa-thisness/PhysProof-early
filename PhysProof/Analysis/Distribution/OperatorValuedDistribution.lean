/- @dashboard
id: ovd
label: Op-Valued Distributions
phase: 1
difficulty: very-hard
blocks: wightman
blockedBy: stones_thm, tempered_dist
desc: Maps from test functions to operators on Hilbert space; quantum fields are these
relevance: Quantum fields ARE operator-valued distributions: for each test function f in S(R^4), the quantum field phi(f) is an unbounded operator on Hilbert space. This is Wightman Axiom W3 and is the mathematical object the entire Yang-Mills problem is about.
diffRationale: Requires combining three independently hard formalizations: tempered distributions, unbounded operators, and strong operator topology on unbounded operators. No proof assistant has formalized OVDs.
ref: Streater & Wightman, Ch. 3
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
-/

import PhysProof.Analysis.Distribution.TemperedDistribution
import PhysProof.Analysis.UnboundedOperator.Basic

/-!
# Operator-Valued Tempered Distributions

An operator-valued tempered distribution on a Hilbert space H is a
linear map from the Schwartz space S(ℝⁿ) to (unbounded) operators on H,
subject to continuity and domain conditions.

## Main definitions

* `PhysProof.OperatorValuedDistribution` — maps from S(ℝⁿ) to unbounded operators
* `PhysProof.OperatorValuedDistribution.wightmanFunction` — the n-point function
* `PhysProof.OperatorValuedDistribution.adjoint` — adjoint OVD
* `PhysProof.OperatorValuedDistribution.IsHermitian` — hermiticity condition

## Physics context

In the Wightman axioms, quantum fields are operator-valued tempered
distributions. For each test function f ∈ S(ℝ⁴), the field operator
φ(f) is an unbounded operator on the Hilbert space of states.

The key subtlety is the common dense invariant domain D ⊂ H:
- All operators φ(f) are defined on D
- Products φ(f₁)φ(f₂)...φ(fₙ) are defined on D
- D is dense in H
- The vacuum Ω ∈ D

This domain requirement is essential for defining Wightman functions
⟨Ω, φ(f₁)...φ(fₙ)Ω⟩.

## References

* Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II, Ch. X
-/

noncomputable section

namespace PhysProof

/-- An operator-valued tempered distribution on a Hilbert space H.

This consists of:
1. A dense subspace D ⊂ H (the common domain)
2. A linear map from S(ℝⁿ) to operators on D
3. Continuity in the sense that for each x, y ∈ D, the map
   f ↦ ⟨x, φ(f)y⟩ is a tempered distribution

Physical fields additionally require:
- D is invariant: φ(f)(D) ⊆ D for all f
- The vacuum vector lies in D -/
structure OperatorValuedDistribution (n : ℕ)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The common dense invariant domain -/
  commonDomain : Submodule ℂ H
  /-- The domain is dense in H -/
  domain_dense : Dense (commonDomain : Set H)
  /-- The field operator maps test functions to linear maps on the domain -/
  fieldMap : SchwartzSpace n → (commonDomain →ₗ[ℂ] H)
  /-- Linearity in the test function: φ(af + bg) = aφ(f) + bφ(g) -/
  map_add : ∀ (f g : SchwartzSpace n), fieldMap (f + g) = fieldMap f + fieldMap g
  map_smul : ∀ (c : ℝ) (f : SchwartzSpace n),
    fieldMap (c • f) = (c : ℂ) • fieldMap f
  /-- Invariance: φ(f) maps D to D -/
  domain_invariant : ∀ (f : SchwartzSpace n) (x : commonDomain),
    fieldMap f x ∈ commonDomain
  /-- Continuity: for x, y ∈ D, f ↦ ⟨x, φ(f)y⟩ is a tempered distribution -/
  weakly_continuous : ∀ (x y : commonDomain),
    ∃ (T : TemperedDistributionC n),
      ∀ (f : SchwartzSpace n), T f = @inner ℂ H _ (x : H) (fieldMap f y)

namespace OperatorValuedDistribution

variable {n : ℕ} {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The n-point Wightman function: W_n(f₁,...,fₙ) = ⟨Ω, φ(f₁)...φ(fₙ)Ω⟩.
    Requires the vacuum vector to be in the common domain. -/
def wightmanFunction (φ : OperatorValuedDistribution n H)
    (Ω : φ.commonDomain) (fs : List (SchwartzSpace n)) : ℂ := by
  sorry
  -- SORRY STATUS: Wightman n-point function
  -- DIFFICULTY: Medium
  -- STRATEGY: Induction on the list length, applying field operators
  --   one by one using domain_invariant to stay in the common domain.
  -- REFERENCE: Streater & Wightman, Ch. 3

/-- The adjoint of an OVD: φ*(f) is defined by ⟨x, φ*(f)y⟩ = ⟨φ(f̄)x, y⟩
    where f̄ is the complex conjugate of f. -/
def adjoint (φ : OperatorValuedDistribution n H) :
    OperatorValuedDistribution n H := by
  sorry
  -- SORRY STATUS: Adjoint OVD
  -- DIFFICULTY: Hard
  -- STRATEGY: Define φ*(f) on D using the inner product identity.
  --   Domain invariance and weak continuity must be re-established.
  -- REFERENCE: Streater & Wightman, Ch. 3

/-- Hermiticity: φ = φ* (real scalar field). -/
def IsHermitian (φ : OperatorValuedDistribution n H) : Prop :=
  ∀ (f : SchwartzSpace n) (x y : φ.commonDomain),
    @inner ℂ H _ (x : H) (φ.fieldMap f y) =
    @inner ℂ H _ (φ.fieldMap f x) (y : H)

end OperatorValuedDistribution

end PhysProof
