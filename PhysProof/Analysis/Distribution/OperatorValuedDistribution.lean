/- @dashboard
id: ovd
label: Op-Valued Distributions
phase: 1
difficulty: very-hard
blocks: wightman
blockedBy: stones_thm, tempered_dist
desc: Maps from test functions to operators on Hilbert space; quantum fields are these
relevance: Quantum fields ARE operator-valued distributions: for each test function f in S(R^4), the quantum field phi(f) is an unbounded operator on Hilbert space. This is Wightman Axiom W3 and is the mathematical object the entire Yang-Mills problem is about.
diffRationale: 2 sorrys (wightmanFunction, adjoint). Requires combining three independently hard formalizations: tempered distributions, unbounded operators, and strong operator topology on unbounded operators. No proof assistant has formalized OVDs.
ref: Streater & Wightman, Ch. 3
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Operator-valued distribution (Wikipedia) | https://en.wikipedia.org/wiki/Operator-valued_distribution | wiki
  - Operator-valued distribution (nLab) | https://ncatlab.org/nlab/show/operator-valued+distribution | nlab
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Mathlib: ContinuousLinearMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Streater & Wightman, PCT Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | book
  - Reed & Simon Vol. II | https://doi.org/10.1016/B978-0-12-585002-5.X5001-8 | book
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
---
# Operator-Valued Tempered Distributions

An operator-valued tempered distribution on a Hilbert space H is a
linear map from the Schwartz space S(ℝⁿ) to (unbounded) operators on H,
subject to continuity and domain conditions.

## Main definitions

* `PhysProof.OperatorValuedDistribution` -- maps from S(ℝⁿ) to unbounded operators
* `PhysProof.OperatorValuedDistribution.wightmanFunction` -- the n-point function
* `PhysProof.OperatorValuedDistribution.adjoint` -- adjoint OVD
* `PhysProof.OperatorValuedDistribution.IsHermitian` -- hermiticity condition

## Connection to Yang-Mills

Operator-valued distributions are the mathematical type of quantum fields.
The Yang-Mills millennium problem asks for the *existence* of an OVD
phi : S(ℝ⁴) --> operators on H satisfying the Wightman axioms, whose
classical limit is the Yang-Mills Lagrangian, and whose Hamiltonian
(extracted from the OVD via the reconstruction theorem) has a mass gap.

## Physics context

In the Wightman axioms, quantum fields are operator-valued tempered
distributions. For each test function f in S(ℝ⁴), the field operator
phi(f) is an unbounded operator on the Hilbert space of states.

The key subtlety is the common dense invariant domain D contained in H:
- All operators phi(f) are defined on D
- Products phi(f_1) phi(f_2) ... phi(f_n) are defined on D
- D is dense in H
- The vacuum vector Omega is in D

This domain requirement is essential for defining Wightman functions
<Omega, phi(f_1) ... phi(f_n) Omega>.

## References

* [Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II, Ch. X](https://doi.org/10.1016/B978-0-12-585002-5.X5001-8)
* [Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of View*](https://doi.org/10.1007/978-1-4612-4728-9)
-/

import PhysProof.Analysis.Distribution.TemperedDistribution
import PhysProof.Analysis.UnboundedOperator.Basic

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
  --   https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that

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
  --   https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that

/-- Hermiticity: φ = φ* (real scalar field). -/
def IsHermitian (φ : OperatorValuedDistribution n H) : Prop :=
  ∀ (f : SchwartzSpace n) (x y : φ.commonDomain),
    @inner ℂ H _ (x : H) (φ.fieldMap f y) =
    @inner ℂ H _ (φ.fieldMap f x) (y : H)

end OperatorValuedDistribution

end PhysProof
