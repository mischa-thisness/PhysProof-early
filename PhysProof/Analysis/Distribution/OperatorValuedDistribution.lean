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
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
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

/-- Apply a sequence of field operators to a vector in the common domain,
    returning a vector in the common domain. Uses `domain_invariant` to
    ensure each intermediate result remains in D.
    applyFields φ [f₁, f₂, ..., fₙ] ψ = φ(f₁)(φ(f₂)(...(φ(fₙ)ψ)...))
    This is well-defined because D is invariant under all φ(f). -/
noncomputable def applyFields (φ : OperatorValuedDistribution n H)
    (fs : List (SchwartzSpace n)) (ψ : φ.commonDomain) : φ.commonDomain :=
  match fs with
  | [] => ψ
  | f :: rest =>
    let ψ' := applyFields φ rest ψ
    ⟨φ.fieldMap f ψ', φ.domain_invariant f ψ'⟩

/-- The n-point Wightman function: W_n(f₁,...,fₙ) = ⟨Ω, φ(f₁)...φ(fₙ)Ω⟩.
    Requires the vacuum vector to be in the common domain. -/
noncomputable def wightmanFunction (φ : OperatorValuedDistribution n H)
    (Ω : φ.commonDomain) (fs : List (SchwartzSpace n)) : ℂ :=
  @inner ℂ H _ (Ω : H) (↑(φ.applyFields fs Ω) : H)

/-- The adjoint field map: for each test function f and domain vector y,
    φ*(f)y is the unique vector satisfying ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩
    for all x ∈ D. This exists by Riesz representation when the functional
    x ↦ ⟨φ(f)x, y⟩ is bounded on the common domain.

    Since SchwartzSpace n is real-valued (S(ℝⁿ) → ℝ), complex conjugation
    of test functions is trivial, so the adjoint relation simplifies. -/
noncomputable def adjointFieldMap (φ : OperatorValuedDistribution n H)
    (f : SchwartzSpace n) : φ.commonDomain →ₗ[ℂ] H where
  toFun := fun y =>
    -- For each y ∈ D, φ*(f)y is characterized by:
    --   ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩ for all x ∈ D
    -- Existence via Riesz representation on the closure of D = H
    sorry
    -- SORRY STATUS: Riesz representation for adjoint field operator
    -- DIFFICULTY: Hard
    -- STRATEGY: The functional x ↦ ⟨φ(f)x, y⟩ on D extends to a bounded
    --   functional on H (using weak continuity). By Riesz, this gives a
    --   unique vector in H.
    -- REFERENCE: Reed & Simon Vol. I, Thm II.4
  map_add' := sorry
    -- SORRY STATUS: Linearity of adjoint field map (additivity)
    -- DIFFICULTY: Easy (follows from sesquilinearity of inner product)
  map_smul' := sorry
    -- SORRY STATUS: Linearity of adjoint field map (scalar multiplication)
    -- DIFFICULTY: Easy (follows from sesquilinearity of inner product)

/-- The adjoint of an OVD: φ*(f) is defined by ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩
    for all x, y ∈ D. For real-valued test functions (SchwartzSpace n → ℝ),
    complex conjugation f̄ = f is trivial.

    The adjoint OVD shares the same common domain D as the original OVD.
    Domain invariance and weak continuity of the adjoint follow from those
    of the original distribution. -/
noncomputable def adjoint (φ : OperatorValuedDistribution n H) :
    OperatorValuedDistribution n H where
  commonDomain := φ.commonDomain
  domain_dense := φ.domain_dense
  fieldMap := φ.adjointFieldMap
  map_add := by
    intro f g
    ext y
    simp only [adjointFieldMap, LinearMap.coe_mk, AddHom.coe_mk, LinearMap.add_apply]
    sorry
    -- SORRY STATUS: Adjoint field map respects addition in test function
    -- DIFFICULTY: Medium
    -- STRATEGY: Uses φ.map_add and linearity of inner product
  map_smul := by
    intro c f
    ext y
    simp only [adjointFieldMap, LinearMap.coe_mk, AddHom.coe_mk, LinearMap.smul_apply]
    sorry
    -- SORRY STATUS: Adjoint field map respects scalar multiplication
    -- DIFFICULTY: Medium
    -- STRATEGY: Uses φ.map_smul and sesquilinearity of inner product
  domain_invariant := by
    intro f x
    sorry
    -- SORRY STATUS: Adjoint field operators preserve common domain
    -- DIFFICULTY: Hard
    -- STRATEGY: Requires showing φ*(f)(D) ⊆ D. In Wightman QFT this is
    --   part of the axioms for the adjoint. For a general OVD, this needs
    --   additional regularity on the sesquilinear forms.
    -- REFERENCE: Streater & Wightman, Ch. 3
  weakly_continuous := by
    intro x y
    -- For φ*, we need: f ↦ ⟨x, φ*(f)y⟩ is a tempered distribution.
    -- By definition, ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩.
    -- The map f ↦ ⟨φ(f)x, y⟩ = conj(⟨y, φ(f)x⟩) is the conjugate
    -- of a tempered distribution (by φ.weakly_continuous y x).
    sorry
    -- SORRY STATUS: Weak continuity of adjoint OVD
    -- DIFFICULTY: Medium
    -- STRATEGY: The map f ↦ ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩ = conj(⟨y, φ(f)x⟩)
    --   is the conjugate of T_{y,x}(f) where T_{y,x} is the tempered
    --   distribution from φ.weakly_continuous. Conjugation preserves
    --   continuity of linear functionals.
    -- REFERENCE: Streater & Wightman, Ch. 3

/-- Hermiticity: φ = φ* (real scalar field). -/
def IsHermitian (φ : OperatorValuedDistribution n H) : Prop :=
  ∀ (f : SchwartzSpace n) (x y : φ.commonDomain),
    @inner ℂ H _ (x : H) (φ.fieldMap f y) =
    @inner ℂ H _ (φ.fieldMap f x) (y : H)

end OperatorValuedDistribution

end PhysProof
