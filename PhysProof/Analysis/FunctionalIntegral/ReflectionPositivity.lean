/- @dashboard
id: refl_pos
label: Reflection Positivity
phase: 1
difficulty: hard
blocks: os_axioms
blockedBy: gaussian
desc: Euclidean time reflection symmetry ensuring unitarity of the reconstructed theory
relevance: Reflection positivity is the key OS axiom enabling reconstruction of a unitary Minkowski QFT from Euclidean correlators. For Yang-Mills, the constructive approach works in Euclidean space and needs reflection positivity to recover a physical Hilbert space.
diffRationale: 2 sorrys (OSHilbertSpace, OSHamiltonian). No proof assistant has formalized reflection positivity. It requires Gaussian measures on function spaces, a time-reflection operator, and a GNS-like Hilbert space construction.
ref: Osterwalder & Schrader (1973)
url: https://en.wikipedia.org/wiki/Schwinger_function
links:
  - Schwinger function / OS axioms (Wikipedia) | https://en.wikipedia.org/wiki/Schwinger_function#Osterwalder%E2%80%93Schrader_axioms | wiki
  - Reflection positivity (nLab) | https://ncatlab.org/nlab/show/reflection+positivity | nlab
  - Neeb & Olafsson: Reflection Positivity (arXiv) | https://arxiv.org/abs/1802.09037 | paper
  - Osterwalder & Schrader (1973) | https://doi.org/10.1007/BF01645738 | paper
  - Osterwalder & Schrader (1975) | https://doi.org/10.1007/BF01608978 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - GNS construction (Wikipedia) | https://en.wikipedia.org/wiki/Gelfand%E2%80%93Naimark%E2%80%93Segal_construction | wiki
  - Euclidean field theory (Wikipedia) | https://en.wikipedia.org/wiki/Schwinger_function | wiki
---
# Reflection Positivity

Reflection positivity is a positivity condition on Euclidean correlation
functions that ensures the reconstructed Minkowski QFT has a positive-definite
Hilbert space with a self-adjoint Hamiltonian.

## Main definitions

* `PhysProof.ReflPos.euclideanTimeReflection` -- the reflection theta : (tau, x) -> (-tau, x)
* `PhysProof.ReflPos.ReflectionPositive` -- the OS positivity condition
* `PhysProof.ReflPos.OSHilbertSpace` -- Hilbert space from reflection positivity
* `PhysProof.ReflPos.OSHamiltonian` -- Hamiltonian as generator of Euclidean time translations

## Connection to Yang-Mills

The constructive approach to Yang-Mills (Glimm-Jaffe program) works entirely
in Euclidean space: one constructs a measure on field configurations satisfying
the Osterwalder-Schrader axioms, of which reflection positivity (OS2) is the
most important. The OS reconstruction theorem then yields a Wightman QFT with
a physical Hilbert space and a positive Hamiltonian. The mass gap appears as
exponential decay of Euclidean correlations in the time direction.

## Physics context

Given Euclidean correlation functions (Schwinger functions) S_n(x_1,...,x_n),
reflection positivity states: for test functions f_1,...,f_n supported in
the positive-time half-space {tau > 0},

  sum_{i,j} conj(c_i) c_j S_2(theta f_i, f_j) >= 0

This positivity allows constructing a physical Hilbert space via
GNS-like quotient construction, and the Hamiltonian is the generator
of tau-translations on this space.
-/

import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

noncomputable section

namespace PhysProof

namespace ReflPos

/-- Euclidean time reflection θ : ℝ⁴ → ℝ⁴ defined by θ(τ, x₁, x₂, x₃) = (-τ, x₁, x₂, x₃).

This is the Euclidean counterpart of the Minkowski time-reversal operator.
In the Osterwalder-Schrader framework, reflection positivity with respect
to θ is the key axiom (OS2) that guarantees the reconstructed Minkowski
theory has a positive-definite Hilbert space and a self-adjoint Hamiltonian.

The operator θ is an isometric involution (θ² = id) that fixes the
hyperplane {τ = 0} and swaps the positive- and negative-time half-spaces.

Reference: Osterwalder & Schrader, *Axioms for Euclidean Green's Functions*,
Comm. Math. Phys. 31 (1973), 83--112. -/
def euclideanTimeReflection : EuclideanSpace ℝ (Fin 4) → EuclideanSpace ℝ (Fin 4) :=
  fun x => EuclideanSpace.equiv (Fin 4) ℝ |>.symm
    (fun i => if i = 0 then -(EuclideanSpace.equiv (Fin 4) ℝ x i)
              else EuclideanSpace.equiv (Fin 4) ℝ x i)

/-- Time reflection is an involution: θ² = id.

Reflecting twice returns to the original point: θ(θ(τ, x)) = θ(-τ, x) = (τ, x).
This is essential for the OS framework: the reflection positivity condition
involves composing test functions with θ, and involutivity ensures that
applying the reflection twice gives back the original function. -/
theorem euclideanTimeReflection_involutive : Function.Involutive (euclideanTimeReflection) := by
  intro x
  ext i
  simp [euclideanTimeReflection, EuclideanSpace.equiv]
  split_ifs with h <;> simp [neg_neg]

/-- The positive-time half-space ℝ⁴₊ = {x ∈ ℝ⁴ | x₀ > 0}.

In the Osterwalder-Schrader framework, test functions supported in ℝ⁴₊
represent "positive Euclidean time" configurations. Reflection positivity
(OS2) asserts that the sesquilinear form S₂(θf, g) is positive
semi-definite when f and g are supported in this half-space. The
physical Hilbert space is constructed from functions on ℝ⁴₊ modulo
the null space of this form.

Reference: Glimm & Jaffe, *Quantum Physics*, Ch. 6. -/
def positiveTimeHalfSpace : Set (EuclideanSpace ℝ (Fin 4)) :=
  { x | 0 < EuclideanSpace.equiv (Fin 4) ℝ x 0 }

/-- A Schwinger function system is reflection-positive if for all
    test functions supported in {τ > 0}, the sesquilinear form defined
    by S₂(θf, g) is positive semi-definite.

    This is the key axiom (OS2) of the Osterwalder-Schrader framework. -/
structure ReflectionPositive where
  /-- The 2-point Schwinger function S₂(f, g) = ∫∫ S₂(x, y) f(x) g(y) dx dy.
  In Euclidean QFT, S₂ is the analytically continued two-point Wightman
  function W₂, evaluated against test functions. For the free field of
  mass m, S₂(x, y) = (-Δ + m²)⁻¹(x, y) is the Green's function. -/
  S₂ : (EuclideanSpace ℝ (Fin 4) → ℝ) → (EuclideanSpace ℝ (Fin 4) → ℝ) → ℝ
  /-- Left bilinearity: S₂(af₁ + bf₂, g) = a S₂(f₁, g) + b S₂(f₂, g).
  This follows from the linearity of integration against the Schwinger
  function kernel. -/
  bilinear_left : ∀ (a b : ℝ) (f₁ f₂ g : EuclideanSpace ℝ (Fin 4) → ℝ),
    S₂ (a • f₁ + b • f₂) g = a * S₂ f₁ g + b * S₂ f₂ g
  /-- Right bilinearity: S₂(f, ag₁ + bg₂) = a S₂(f, g₁) + b S₂(f, g₂). -/
  bilinear_right : ∀ (a b : ℝ) (f g₁ g₂ : EuclideanSpace ℝ (Fin 4) → ℝ),
    S₂ f (a • g₁ + b • g₂) = a * S₂ f g₁ + b * S₂ f g₂
  /-- Reflection positivity (OS2): for test functions f supported in the
  positive-time half-space {τ > 0}, the reflected sesquilinear form
  satisfies S₂(θf, f) ≥ 0. This is the crucial axiom that enables
  construction of a positive-definite Hilbert space from Euclidean data.
  Without this condition, the would-be inner product ⟨f, g⟩ := S₂(θf, g)
  might fail to be positive semi-definite.

  Reference: Osterwalder & Schrader (1975), Axiom OS2. -/
  positivity : ∀ (f : EuclideanSpace ℝ (Fin 4) → ℝ),
    (∀ x, f x ≠ 0 → x ∈ positiveTimeHalfSpace) →
    0 ≤ S₂ (f ∘ euclideanTimeReflection) f
    -- SORRY STATUS: OS positivity condition stated
    -- This is the axiom, not a theorem to prove

/-- The physical Hilbert space constructed from reflection positivity.

    Starting from the space of test functions supported in {τ > 0},
    form the inner product ⟨f, g⟩ := S₂(θf, g), quotient by the
    null space {f | ⟨f, f⟩ = 0}, and complete. -/
def OSHilbertSpace (rp : ReflectionPositive) : Type := by
  sorry
  -- SORRY STATUS: OS Hilbert space construction
  -- DIFFICULTY: Hard
  -- STRATEGY: GNS-like construction:
  --   1. Define sesquilinear form B(f,g) = rp.S₂(θf, g)
  --   2. Quotient by null space N = {f | B(f,f) = 0}
  --   3. Complete the quotient to get a Hilbert space
  -- REFERENCE: Osterwalder & Schrader (1975), Thm 2.1
  --   https://doi.org/10.1007/BF01608978

/-- The Hamiltonian on the OS Hilbert space is the generator of
    Euclidean time translations.

    Given the physical Hilbert space constructed from reflection positivity,
    Euclidean time translation by τ > 0 defines a self-adjoint contraction
    semigroup. The Hamiltonian H ≥ 0 is its generator: U(τ) = e^{-τH}. -/
def OSHamiltonian (rp : ReflectionPositive) :
    OSHilbertSpace rp → OSHilbertSpace rp := by
  sorry
  -- SORRY STATUS: OS Hamiltonian as generator of time translations
  -- DIFFICULTY: Very hard
  -- STRATEGY: Define U(t) as the semigroup of τ-translations,
  --   show it extends to a self-adjoint contraction semigroup,
  --   define H = -log(U(1)).
  -- REFERENCE: Glimm & Jaffe, Ch. 6.1
  --   https://doi.org/10.1007/978-1-4612-4728-9

end ReflPos

end PhysProof
