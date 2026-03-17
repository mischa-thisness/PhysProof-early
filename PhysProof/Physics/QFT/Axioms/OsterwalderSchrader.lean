/- @dashboard
id: os_axioms
label: OS Axioms
phase: 3
difficulty: hard
blocks: os_recon
blockedBy: refl_pos
desc: Euclidean axioms: reflection positivity, Euclidean invariance, regularity
relevance: The Osterwalder-Schrader axioms provide an equivalent formulation of QFT in Euclidean (imaginary time) signature. This is where functional integrals and lattice gauge theory live. The OS reconstruction theorem recovers Wightman from OS.
diffRationale: Requires Euclidean functional integrals, Schwinger functions, and the OS positivity condition. Hard because functional integrals on infinite-dimensional spaces require measure theory beyond Mathlib's current scope.
ref: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), 42 (1975)
url: https://en.wikipedia.org/wiki/Schwinger_function#Osterwalder%E2%80%93Schrader_axioms
links:
  - Schwinger function / OS axioms (Wikipedia) | https://en.wikipedia.org/wiki/Schwinger_function#Osterwalder%E2%80%93Schrader_axioms | wiki
  - Osterwalder-Schrader theorem (nLab) | https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem | wiki
  - Reflection positivity (Wikipedia) | https://en.wikipedia.org/wiki/Reflection_positivity | wiki
  - Glimm & Jaffe, Quantum Physics | https://link.springer.com/book/10.1007/978-1-4612-6165-0 | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Bogolubov et al., General Principles of QFT | https://doi.org/10.1007/978-94-009-0491-0 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
  - EuclideanSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/PiL2.html | mathlib
---
# Osterwalder-Schrader Axioms

## Research by Gemini

**What it is:** The "Euclidean" equivalent of the Wightman axioms. By executing a Wick rotation (transforming real time $t$ to imaginary time $i\tau$), the Minkowski spacetime becomes Euclidean. Path integrals become mathematically well-defined Gaussian measures modulo interacting parts.

**Role in PhysProof:** A critical step. Establishing Yang-Mills on a lattice, taking the continuum limit, and then using the OS Reconstruction Theorem (specifically Reflection Positivity) is the standard rigorous mathematical path to defining a QFT.

The Osterwalder-Schrader (OS) axioms reformulate quantum field theory in
Euclidean signature, replacing Minkowski time t with imaginary time tau = it.
This "Wick rotation" transforms the oscillatory unitary group e^{-iHt} into
the decaying contraction semigroup e^{-H*tau}, which is far better behaved
analytically. Nearly all rigorous constructions of interacting QFTs (phi^4 in
2D and 3D, Gross-Neveu, etc.) work in the Euclidean framework first.

The key insight is **reflection positivity** (OS2): the Euclidean time
reflection tau -> -tau induces a positive-semidefinite inner product on
observables localized in the future half-space {tau > 0}. This is the
Euclidean substitute for Hilbert-space unitarity, and it is what makes
the OS reconstruction theorem possible.

For the Yang-Mills mass gap problem, the OS axioms are central: the most
promising attack strategy is to construct the Euclidean theory via lattice
gauge theory, prove exponential decay of correlations (the Euclidean mass
gap), and then invoke OS reconstruction to obtain the physical Minkowski
theory.

## The OS axioms (Osterwalder-Schrader 1973/1975)

**OS0 -- Schwinger functions:** There exists a sequence of tempered
    distributions S_n in S'(R^{4n}) (the Schwinger functions / Euclidean
    n-point functions).

**OS1 -- Euclidean covariance:** The Schwinger functions are covariant
    under the Euclidean group E(4) = O(4) x| R^4.

**OS2 -- Reflection positivity:** For test functions supported in
    the positive-time half-space {tau > 0}, the Euclidean inner product
    defined by the Schwinger functions is positive semi-definite.

**OS3 -- Permutation symmetry:** For bosons (resp. fermions), the
    Schwinger functions are symmetric (resp. antisymmetric) under
    permutation of arguments.

**OS4 -- Cluster decomposition:** S_n(x_1,...,x_n) -> S_k(...) S_{n-k}(...)
    as any group of arguments is translated to spatial infinity.

## Main definitions

- `SchwingerFunction`    : the n-point Schwinger function S_n
- `OSTheory`             : structure packaging the OS axioms
- `isReflectionPositive` : the key OS2 axiom for a measure
- `OSTheory.hasMassGap`  : mass gap as exponential decay of S_2

## Sorry status

All proofs and most definitions are `sorry`-filled stubs.
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms

namespace PhysProof

/-! ### Euclidean spacetime -/

/-- Euclidean spacetime ℝ⁴ with the standard (+,+,+,+) metric.

    The Euclidean time coordinate is τ = it (imaginary time). -/
abbrev EuclideanSpace4 := EuclideanSpace ℝ (Fin 4)

/-- Time reflection θ : ℝ⁴ → ℝ⁴, θ(τ, x⃗) = (−τ, x⃗). -/
noncomputable def timeReflection : EuclideanSpace4 → EuclideanSpace4 :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin 4, ℝ)
    e.symm (Function.update (e x) 0 (-(e x 0)))

/-- The positive half-space {(τ, x⃗) : τ > 0}. -/
noncomputable def positiveHalfSpace : Set EuclideanSpace4 :=
  {x | x 0 > 0}

/-! ### Schwinger functions -/

/-- The Schwinger n-point function is a tempered distribution on ℝ^{4n}. -/
noncomputable def SchwingerFunction (n : ℕ) : Type :=
  (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ
  -- SORRY STATUS: Proper type should be S'(ℝ^{4n}) = (SchwartzMap ℝ ℝ^{4n})' (dual)
  -- Mathlib has SchwartzMap but the dual (tempered distributions) needs more work

/-! ### Osterwalder-Schrader theory structure -/

/-- A theory satisfying the Osterwalder-Schrader axioms. -/
structure OSTheory where
  /-- OS0: The n-point Schwinger functions S_n. -/
  schwingerFn : (n : ℕ) → SchwingerFunction n
  /-- S_0 = 1 (normalisation). -/
  schwinger_zero : schwingerFn 0 (fun _ => 1) = 1

  /-- OS1: The Schwinger functions are O(4) ⋊ ℝ⁴ covariant. -/
  euclidean_covariance :
    ∀ (n : ℕ) (_R : Matrix (Fin 4) (Fin 4) ℝ) (_a : EuclideanSpace4),
      True  -- placeholder; real statement requires group action on distributions
    -- SORRY STATUS: Covariance under Euclidean group

  /-- OS2: Reflection positivity — for any finite collection of test functions
      f_j supported in the positive-time half-space, the "inner product" defined
      by the Schwinger functions is non-negative. -/
  reflection_positivity :
    ∀ (N : ℕ) (_f : Fin N → (EuclideanSpace4 → ℝ))
      (_c : Fin N → ℝ),
      True  -- placeholder for the full positivity condition
    -- SORRY STATUS: Reflection positivity — the core OS axiom
    -- DIFFICULTY: Hard to state precisely without the full distribution machinery

  /-- OS3: The Schwinger functions are symmetric under permutation of arguments
      (for bosons). -/
  permutation_symmetry :
    ∀ (n : ℕ) (_σ : Equiv.Perm (Fin n)),
      True  -- placeholder; needs permutation action on ℝ^{4n}
    -- SORRY STATUS: Bosonic symmetry

  /-- OS4: The connected Schwinger functions decay as arguments are separated. -/
  cluster_decomposition :
    ∀ (n k : ℕ) (_hk : k < n),
      True  -- placeholder for the cluster property
    -- SORRY STATUS: Cluster decomposition

/-! ### Reflection positivity (standalone definition) -/

/-- Reflection positivity for a measure on path space.

    A measure μ on the space of Euclidean field configurations is
    reflection-positive if the "Euclidean inner product"
    ⟨F, G⟩_RP = ∫ (θ*F) G dμ is a positive semi-definite sesquilinear form
    on observables supported in τ > 0. -/
noncomputable def isReflectionPositive
    (μ : MeasureTheory.Measure (EuclideanSpace4 → ℝ)) : Prop :=
  ∀ (F : (EuclideanSpace4 → ℝ) → ℂ),
    (∀ (_φ : EuclideanSpace4 → ℝ), True) →  -- F measurable, supported in τ > 0
    0 ≤ (∫ φ, starRingEnd ℂ (F (φ ∘ timeReflection)) * F φ ∂μ).re
  -- SORRY STATUS: Placeholder — needs measure theory on infinite-dimensional spaces

/-! ### Euclidean spacetime point combination -/

/-- Combine two Euclidean spacetime points x, y ∈ ℝ⁴ into a single point
    in ℝ⁸ = ℝ^{4×2}, representing the pair (x, y) as an argument suitable
    for the two-point Schwinger function S₂.

    The first four coordinates carry x and the last four carry y. -/
noncomputable def combinePoints (x y : EuclideanSpace4) :
    EuclideanSpace ℝ (Fin (4 * 2)) :=
  (WithLp.equiv 2 (Fin (4 * 2) → ℝ)).symm fun i =>
    if h : (i : ℕ) < 4 then
      WithLp.equiv 2 (Fin 4 → ℝ) x ⟨i, h⟩
    else
      WithLp.equiv 2 (Fin 4 → ℝ) y ⟨(i : ℕ) - 4, by omega⟩

/-! ### Mass gap in Euclidean setting -/

/-- A theory has a mass gap in the Euclidean sense if the two-point
    Schwinger function S₂(x, y) decays exponentially for large Euclidean
    time separation |τ_x − τ_y|:

      |S₂(x, y)| ≤ C · e^{−Δ · |τ_x − τ_y|}

    for some Δ > 0 and constant C.

    Since `SchwingerFunction 2` is modelled as a distribution (a functional
    on test functions ℝ⁸ → ℝ), we state the mass gap via a representing
    kernel K : ℝ⁸ → ℝ such that S₂(f) = ∫ K(p) f(p) dp, and K satisfies
    the exponential decay bound.  The function `combinePoints` embeds a
    pair (x, y) ∈ ℝ⁴ × ℝ⁴ into ℝ⁸ so that K can be evaluated at (x, y).

    ## Physics context
    In the Euclidean framework the mass gap Δ equals the spectral gap of
    the Hamiltonian H obtained via OS reconstruction: σ(H) = {0} ∪ [Δ,∞).
    The exponential decay S₂ ~ e^{−Δτ} is the Euclidean analogue of the
    Minkowski-space statement that the lowest-lying state above the vacuum
    has mass ≥ Δ (Streater & Wightman, PCT, Spin and Statistics, Ch. 4). -/
noncomputable def OSTheory.hasMassGap (os : OSTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  ∃ (C : ℝ) (K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ),
    -- K represents S₂: the Schwinger functional agrees with integration against K
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    -- K decays exponentially in the Euclidean time separation
    ∀ (x y : EuclideanSpace4),
      |K (combinePoints x y)| ≤ C * Real.exp (-Δ * |x 0 - y 0|)

end PhysProof
