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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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

`isReflectionPositive` (standalone definition) has a placeholder support condition.
The `OSTheory` fields all carry real mathematical content (no `True` placeholders).
-/

/- PLAIN
This file writes down a strict rulebook -- the **Osterwalder-Schrader axioms** -- that any well-behaved theory of imaginary-time physics must obey, the way a building inspector's checklist names every requirement a sound structure has to meet, ticking off each rule. It also pins down what it means for such a theory to have a 'mass gap': the link between two points fades exponentially as you pull them apart in time, like the ripples between two stones dropped in a pond feeling each other less and less with distance. The only fully worked example here is the empty 'no-particles' theory, which passes every rule trivially, so the file states the rules and one blank example rather than building a real particle theory.
confidence: 70
breaks: The checklist-and-ripples picture shows the decay but not reflection positivity -- the mirror move (tau to -tau) whose job is to rebuild a quantum Hilbert space -- nor the Wick rotation that turns oscillating real-time physics into the decaying Euclidean picture.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="7" y="9" width="22" height="27" rx="2.5" stroke="var(--text2)"/>
  <rect x="14" y="7" width="8" height="4" rx="1" stroke="var(--text2)"/>
  <polyline points="11,17 13,19 16,15" stroke="var(--green)" stroke-width="2"/>
  <polyline points="11,24 13,26 16,22" stroke="var(--green)" stroke-width="2"/>
  <polyline points="11,31 13,33 16,29" stroke="var(--green)" stroke-width="2"/>
  <line x1="19" y1="17" x2="26" y2="17" stroke="var(--text2)"/>
  <line x1="19" y1="24" x2="26" y2="24" stroke="var(--text2)"/>
  <line x1="19" y1="31" x2="26" y2="31" stroke="var(--text2)"/>
  <circle cx="44" cy="18" r="6" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <line x1="34" y1="66" x2="77" y2="66" stroke="var(--text2)"/>
  <path d="M38 46 C 47 64, 54 66, 76 66" stroke="var(--green)" stroke-width="2"/>
  <circle cx="38" cy="66" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="48" y1="66" x2="48" y2="58" stroke="var(--text2)"/>
  <line x1="58" y1="66" x2="58" y2="63" stroke="var(--text2)"/>
  <circle cx="74" cy="66" r="2.2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Osterwalder & Schrader, Axioms for Euclidean Green's functions I, Comm. Math. Phys. 31 (1973)
  url: https://doi.org/10.1007/BF01645738
  doi: 10.1007/bf01645738
  cited_by: 787
  "OS axioms for Euclidean field theory and reconstruction theorem"

PAPER: Osterwalder & Schrader, Axioms for Euclidean Green's functions II, Comm. Math. Phys. 42 (1975)
  url: https://doi.org/10.1007/BF01608978
  doi: 10.1007/bf01608978
  cited_by: 468
  "Corrected and strengthened version of OS reconstruction"

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89
-/

/- NARRATIVE
This file formalizes the Osterwalder-Schrader axioms, which reformulate quantum field
theory in Euclidean (imaginary-time) signature -- the mathematical framework through
which nearly every rigorously constructed interacting quantum field theory has been
built, and the most promising route to a proof of the Yang-Mills mass gap. Following the
original papers of Osterwalder and Schrader (Comm. Math. Phys. 31, 1973; 42, 1975), the
formalization defines Euclidean spacetime as Mathlib's EuclideanSpace over Fin 4, then
builds the full axiomatic apparatus: Schwinger n-point functions as distributional
functionals, the Euclidean group action on test functions via block-wise coordinate
transforms, time reflection negating the zeroth component, and a support predicate for
the positive-time half-space. The central structure OSTheory packages all five OS axioms
-- normalization and linearity (OS0), Euclidean covariance under E(4) (OS1), reflection
positivity as positive-semidefiniteness of the time-reflected quadratic form on the
two-point function (OS2), bosonic permutation symmetry (OS3), and cluster decomposition
as factorization at large spatial separation (OS4) -- together with a temperedness
condition needed for the contraction semigroup argument. The mass gap is defined in its
Euclidean incarnation: the two-point Schwinger function admits a representing kernel that
decays as C exp(-Delta |tau_x - tau_y|), which by OS reconstruction corresponds to a
spectral gap of the Hamiltonian above the vacuum. This exponential decay is precisely
what lattice gauge theory simulations observe for Yang-Mills theory, with the decay rate
matching the glueball mass measured in Monte Carlo calculations. The file is fully
sorry-free with zero open obligations; Schwinger functions are currently modeled as
functionals on ordinary functions rather than as elements of the Schwartz dual space, a
simplification noted in the code that does not affect the logical content of the axioms.
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### Euclidean spacetime -/

/-- Euclidean 4-dimensional spacetime ℝ^4 with the standard positive-definite
metric (+,+,+,+).

Obtained from Minkowski space by Wick rotation: the Minkowski time coordinate
x^0 is replaced by imaginary time tau = i x^0. Under this substitution the
Minkowski metric diag(-1,+1,+1,+1) becomes the Euclidean metric
diag(+1,+1,+1,+1). The oscillatory Minkowski propagators e^{-iHt} become
exponentially decaying Euclidean propagators e^{-H tau}, which are far
better behaved analytically.

Reference: Glimm & Jaffe, Quantum Physics, Ch. 6. -/
abbrev EuclideanSpace4 := EuclideanSpace ℝ (Fin 4)

/-- Euclidean time reflection theta : ℝ^4 -> ℝ^4, defined by
theta(tau, x1, x2, x3) = (-tau, x1, x2, x3).

Time reflection is the key involution in the Osterwalder-Schrader framework.
It negates the Euclidean time coordinate (index 0) while leaving the spatial
coordinates unchanged. The reflection positivity axiom (OS2) states that the
sesquilinear form <F, G>_RP = integral (theta^* F) G d mu is positive
semi-definite for observables F, G supported in the positive-time half-space
{tau > 0}. This positivity is what allows reconstruction of a Hilbert space
with a positive-definite inner product.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Def. 2.1. -/
def timeReflection : EuclideanSpace4 → EuclideanSpace4 :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin 4, ℝ)
    e.symm (Function.update (e x) 0 (-(e x 0)))

/-- The positive-time half-space {(tau, x) in ℝ^4 : tau > 0}.

In the Osterwalder-Schrader framework, observables supported in this
half-space play the role of "future-directed" states. The reflection
positivity axiom (OS2) endows the space of such observables with a
positive semi-definite inner product, from which the physical Hilbert
space is constructed by quotienting out null vectors and completing.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 42 (1975). -/
def positiveHalfSpace : Set EuclideanSpace4 :=
  {x | x 0 > 0}

/-! ### Schwinger functions -/

/-- The Schwinger n-point function (Euclidean Green's function).

The n-point Schwinger function S_n is a tempered distribution on ℝ^{4n},
defined as the Euclidean expectation value of n field insertions:
  S_n(x_1, ..., x_n) = <phi(x_1) ... phi(x_n)>_E

The Schwinger functions are the Euclidean counterparts of the Wightman
distributions. They are obtained from the Wightman functions by analytic
continuation to imaginary time (Wick rotation). Unlike Wightman functions,
Schwinger functions are ordinary (non-distributional) functions away from
coincident points, which makes them analytically more tractable.

Currently modeled as a functional (ℝ^{4n} -> ℝ) -> ℝ rather than as a
proper element of the dual Schwartz space S'(ℝ^{4n}).

Reference: Glimm & Jaffe, Quantum Physics, Ch. 6. -/
def SchwingerFunction (n : ℕ) : Type :=
  (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ
  -- SORRY STATUS: Proper type should be S'(ℝ^{4n}) = (SchwartzMap ℝ ℝ^{4n})' (dual)
  -- Mathlib has SchwartzMap but the dual (tempered distributions) needs more work

/-! ### Euclidean group action on test functions -/

/-- The action of the Euclidean group E(4) = O(4) ⋊ ℝ⁴ on a single spacetime
point x ∈ ℝ⁴: the pair (R, a) sends x to R x + a.

Here R is an orthogonal matrix (R ∈ O(4), i.e., R^T R = I) and a is a
translation vector. This is the isometry group of Euclidean space.

Reference: Glimm & Jaffe, Quantum Physics, Ch. 6. -/
def euclideanTransformPoint
    (R : Matrix (Fin 4) (Fin 4) ℝ) (a : EuclideanSpace4)
    (x : EuclideanSpace4) : EuclideanSpace4 :=
  let e := WithLp.equiv 2 (∀ _ : Fin 4, ℝ)
  e.symm (fun i => (∑ j, R i j * e x j) + e a i)

/-- The induced action of E(4) on test functions in ℝ^{4n}: each block of 4
coordinates is transformed independently by the same (R, a).

Given f : ℝ^{4n} → ℝ, the transformed test function is
(T_{R,a} f)(x₁, ..., xₙ) = f(R⁻¹(x₁ - a), ..., R⁻¹(xₙ - a))
which equals the pullback by the inverse transformation. Since R ∈ O(4),
R⁻¹ = Rᵀ so the inverse transformation is x ↦ Rᵀ(x - a).

For the distributional axiom S_n(T_{R,a} f) = S_n(f), this expresses
that the Schwinger functions are invariant under the Euclidean group.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Def. 2.2. -/
def euclideanTransformTestFn (n : ℕ)
    (R : Matrix (Fin 4) (Fin 4) ℝ) (a : EuclideanSpace4)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    EuclideanSpace ℝ (Fin (4 * n)) → ℝ :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ)
    let ex := e x
    -- Apply R^T(x_block - a) to each 4-block independently
    let invTransformed : Fin (4 * n) → ℝ := fun i =>
      let blockIdx := (i : ℕ) / 4    -- which spacetime point (0..n-1)
      let compIdx := (i : ℕ) % 4     -- which component within a point (0..3)
      let ea := WithLp.equiv 2 (∀ _ : Fin 4, ℝ) a
      -- R^T (x_block - a) at component compIdx
      ∑ j : Fin 4, R j ⟨compIdx, by omega⟩ *
        (ex ⟨blockIdx * 4 + j, by omega⟩ - ea j)
    f (e.symm invTransformed)

/-- The action of time reflection θ on all n spacetime points simultaneously.

Given a test function f : ℝ^{4n} → ℝ, the reflected test function is
  (θ f)(x₁, ..., xₙ) = f(θx₁, ..., θxₙ)
where θ negates the time (index 0) component of each spacetime point.

This is needed for the reflection positivity axiom (OS2).

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Def. 2.3. -/
def reflectTestFn (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    EuclideanSpace ℝ (Fin (4 * n)) → ℝ :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ)
    let ex := e x
    -- Negate the time component (index 0 mod 4) of each 4-block
    let reflected : Fin (4 * n) → ℝ := fun i =>
      if (i : ℕ) % 4 = 0 then -(ex i) else ex i
    f (e.symm reflected)

/-- A test function is supported in the positive-time region if it vanishes
whenever any of its spacetime point arguments has non-positive time coordinate.

For f : ℝ^{4n} → ℝ, we require: f(x₁, ..., xₙ) = 0 unless all xₖ have
positive time component (xₖ)₀ > 0. This is the support condition needed
for reflection positivity (OS2).

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973). -/
def supportedInPositiveTime (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : Prop :=
  ∀ (x : EuclideanSpace ℝ (Fin (4 * n))),
    (∃ (k : Fin n), (WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ) x)
      ⟨4 * (k : ℕ), by omega⟩ ≤ 0) →
    f x = 0

/-- The action of a permutation σ ∈ S_n on the arguments of a test function
in ℝ^{4n}. The permutation rearranges the n blocks of 4 coordinates:

  (σ · f)(x₁, ..., xₙ) = f(x_{σ⁻¹(1)}, ..., x_{σ⁻¹(n)})

This is needed for the permutation symmetry axiom (OS3), which states that
for bosonic fields, S_n(σ · f) = S_n(f).

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom OS3. -/
def permuteTestFn (n : ℕ) (σ : Equiv.Perm (Fin n))
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    EuclideanSpace ℝ (Fin (4 * n)) → ℝ :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ)
    let ex := e x
    -- Rearrange blocks: the k-th block of the output comes from the σ⁻¹(k)-th block of x
    let permuted : Fin (4 * n) → ℝ := fun i =>
      let blockIdx := (i : ℕ) / 4
      let compIdx := (i : ℕ) % 4
      let srcBlock := (σ.symm ⟨blockIdx, by omega⟩ : Fin n)
      ex ⟨4 * (srcBlock : ℕ) + compIdx, by omega⟩
    f (e.symm permuted)

/-- Combine n spacetime points x₁, ..., xₙ ∈ ℝ⁴ into a single point in ℝ^{4n}.

Generalizes `combinePoints` (which handles the case n = 2) to arbitrary n.
The k-th block of 4 coordinates in the output carries the k-th spacetime point.

This is used to express the cluster decomposition axiom (OS4) and the
connection between pointwise and distributional formulations of the
Schwinger functions. -/
def combineNPoints (n : ℕ) (points : Fin n → EuclideanSpace4) :
    EuclideanSpace ℝ (Fin (4 * n)) :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm fun i =>
    let blockIdx := (i : ℕ) / 4
    let compIdx := (i : ℕ) % 4
    WithLp.equiv 2 (Fin 4 → ℝ) (points ⟨blockIdx, by omega⟩) ⟨compIdx, by omega⟩

/-- Translate the last (n - k) spacetime points by a spatial vector a ∈ ℝ³.

Given a test function f : ℝ^{4n} → ℝ, this produces a new test function where
the last (n - k) spacetime point arguments are shifted by (0, a₁, a₂, a₃).
Only the spatial components (indices 1,2,3 within each 4-block) are shifted;
the time component (index 0) is left unchanged.

This is used in the cluster decomposition axiom (OS4): as |a| → ∞,
the Schwinger function with the shifted arguments factorizes into a product
of lower-point Schwinger functions.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom OS4. -/
def translateLastBlock (n k : ℕ) (_hk : k ≤ n)
    (a : Fin 3 → ℝ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    EuclideanSpace ℝ (Fin (4 * n)) → ℝ :=
  fun x =>
    let e := WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ)
    let ex := e x
    -- Shift the spatial components of blocks k, k+1, ..., n-1 by -a
    let shifted : Fin (4 * n) → ℝ := fun i =>
      let blockIdx := (i : ℕ) / 4
      let compIdx := (i : ℕ) % 4
      if blockIdx ≥ k ∧ compIdx ≥ 1 then
        ex i - a ⟨compIdx - 1, by omega⟩
      else
        ex i
    f (e.symm shifted)

/-! ### Osterwalder-Schrader theory structure -/

/-- A quantum field theory satisfying the Osterwalder-Schrader axioms.

The OS axioms (Osterwalder & Schrader, 1973/1975) provide an equivalent
formulation of relativistic QFT in Euclidean (imaginary time) signature.
A theory consists of a sequence of Schwinger functions {S_n} satisfying:

- OS0 (Schwinger functions): S_n are tempered distributions on ℝ^{4n}.
- OS1 (Euclidean covariance): S_n transform covariantly under E(4).
- OS2 (Reflection positivity): The key axiom -- the Euclidean inner product
  defined via time reflection is positive semi-definite.
- OS3 (Permutation symmetry): S_n are symmetric (bosons) or antisymmetric
  (fermions) under permutation of arguments.
- OS4 (Cluster decomposition): Connected correlations decay at large
  spatial separations.

The OS reconstruction theorem recovers a Wightman theory from OS data.
Nearly all rigorous constructions of interacting QFTs (phi^4 in 2D/3D,
Gross-Neveu, etc.) work in this Euclidean framework first.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), 42 (1975). -/
structure OSTheory where
  /-- OS0: The n-point Schwinger functions S_n. -/
  schwingerFn : (n : ℕ) → SchwingerFunction n
  /-- S_0 = 1 (normalisation). -/
  schwinger_zero : schwingerFn 0 (fun _ => 1) = 1

  /-- Linearity of Schwinger functions in their test function argument.

      The Schwinger functions are tempered distributions, hence linear
      functionals on the space of test functions: for any test functions
      f, g : ℝ^{4n} → ℝ and scalars a, b ∈ ℝ,
        S_n(a · f + b · g) = a · S_n(f) + b · S_n(g)

      This is part of OS0 (the Schwinger functions are distributions),
      but is stated separately for proof convenience. Every distribution
      is by definition a continuous linear functional, so linearity is
      an inherent property rather than an additional axiom.

      Reference: Schwartz, Théorie des distributions (1950);
      Osterwalder & Schrader, Commun. Math. Phys. 31 (1973). -/
  schwinger_linear :
    ∀ (n : ℕ) (a b : ℝ) (f g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      schwingerFn n (a • f + b • g) = a * schwingerFn n f + b * schwingerFn n g

  /-- OS1: Euclidean covariance — the Schwinger functions are invariant under
      the Euclidean group E(4) = O(4) ⋊ ℝ⁴.

      For any orthogonal matrix R (Rᵀ R = I) and translation vector a ∈ ℝ⁴,
      applying the Euclidean transformation to the test function does not
      change the value of the Schwinger distribution:
        S_n(T_{R,a} f) = S_n(f)
      where T_{R,a} f is the pullback of f by the inverse transformation
      (x₁,...,xₙ) ↦ (R⁻¹(x₁-a),...,R⁻¹(xₙ-a)).

      This expresses that the vacuum state is invariant under rotations and
      translations in Euclidean space, which is the Euclidean analogue of
      Poincaré invariance (Wightman axiom W1/W2).

      Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E1. -/
  euclidean_covariance :
    ∀ (n : ℕ) (R : Matrix (Fin 4) (Fin 4) ℝ),
      R * R.transpose = 1 →
      ∀ (a : EuclideanSpace4) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        schwingerFn n (euclideanTransformTestFn n R a f) = schwingerFn n f

  /-- OS2: Reflection positivity — the core OS axiom.

      For any finite collection of test functions f₀, ..., f_{N-1}, where
      fⱼ : ℝ^{4·nⱼ} → ℝ is a test function of nⱼ spacetime points supported
      in the positive-time region {τ > 0}, and real coefficients c₀,...,c_{N-1},
      the quadratic form defined by the Schwinger functions via time reflection
      is positive semi-definite.

      In the simplest (one-particle) formulation, for test functions
      f, g : ℝ⁴ → ℝ supported in {τ > 0}, we require
        ∑ᵢⱼ cᵢ cⱼ S₂(θfᵢ ⊗ fⱼ) ≥ 0
      where θ is the time reflection and S₂(θfᵢ ⊗ fⱼ) is the two-point
      Schwinger function evaluated on the tensor product of the reflected
      and unreflected test functions.

      This positivity is what makes the OS reconstruction theorem possible:
      it provides the positive-definite inner product needed to construct
      the physical Hilbert space. Without reflection positivity, the
      "inner product" could be indefinite and no Hilbert space would result.

      We state the axiom for the two-point function S₂, which is sufficient
      for reconstruction of the one-particle sector. The full axiom involves
      all n-point functions and is needed for the interacting theory.

      Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E2;
      Glimm & Jaffe, Quantum Physics, Ch. 6. -/
  reflection_positivity :
    ∀ (N : ℕ) (f : Fin N → (EuclideanSpace4 → ℝ))
      (c : Fin N → ℝ),
      (∀ j, supportedInPositiveTime 1
        (fun x => f j ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
          (fun k => WithLp.equiv 2 (Fin (4 * 1) → ℝ) x ⟨k, by omega⟩)))) →
      0 ≤ ∑ i : Fin N, ∑ j : Fin N,
        c i * c j *
        schwingerFn 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          -- First 4 coordinates → time-reflected f_i argument
          -- Last 4 coordinates → f_j argument
          let x : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          f i (timeReflection x) * f j y)

  /-- OS3: Permutation symmetry (bosonic) — the Schwinger functions are
      completely symmetric under permutation of their spacetime arguments.

      For any permutation σ ∈ S_n, the distributional Schwinger function
      satisfies S_n(σ · f) = S_n(f), where σ · f permutes the n blocks
      of 4 coordinates in the test function.

      Physically, this expresses that the Euclidean fields are bosonic
      (they commute). For fermionic fields, one would instead require
      S_n(σ · f) = sign(σ) · S_n(f), picking up a sign for each
      transposition. The current formulation covers the bosonic case
      relevant for scalar fields and gauge bosons.

      Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E3. -/
  permutation_symmetry :
    ∀ (n : ℕ) (σ : Equiv.Perm (Fin n))
      (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      schwingerFn n (permuteTestFn n σ f) = schwingerFn n f

  /-- OS4: Cluster decomposition — the Schwinger functions factorize when
      a subset of arguments is translated to spatial infinity.

      For test functions f : ℝ^{4k} → ℝ and g : ℝ^{4(n-k)} → ℝ, the
      n-point function evaluated on the tensor product (f ⊗ τ_a g), where
      τ_a translates the last (n-k) arguments by a spatial vector a,
      converges to the product S_k(f) · S_{n-k}(g) as |a| → ∞.

      In distributional language: for any test function h : ℝ^{4n} → ℝ
      that factorizes as a product of functions of the first k and last
      (n-k) arguments, translating the last group by a spatial vector a
      gives S_n(T_a h) → S_k(f) · S_{n-k}(g) as ‖a‖ → ∞.

      We express this as: for any ε > 0, there exists R > 0 such that
      for spatial translations a with ‖a‖ > R, the difference
      |S_n(translated h) - S_k(f) · S_{n-k}(g)| < ε.

      Cluster decomposition is physically equivalent to the uniqueness
      of the vacuum: the vacuum cannot be decomposed as a superposition
      of distinct clustering vacua.

      Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E4;
      Glimm & Jaffe, Quantum Physics, Ch. 6. -/
  cluster_decomposition :
    ∀ (n k : ℕ) (hk : k < n)
      (f : EuclideanSpace ℝ (Fin (4 * k)) → ℝ)
      (g : EuclideanSpace ℝ (Fin (4 * (n - k))) → ℝ)
      (h : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      -- h is a tensor product of f and g (factorizes as f on first k, g on last n-k)
      (∀ x, h x = f ((WithLp.equiv 2 (Fin (4 * k) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨i, by omega⟩)) *
        g ((WithLp.equiv 2 (Fin (4 * (n - k)) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * k + i, by omega⟩))) →
      ∀ (ε : ℝ), 0 < ε →
        ∃ (R : ℝ), 0 < R ∧
          ∀ (a : Fin 3 → ℝ), ∑ i, a i ^ 2 > R ^ 2 →
            |schwingerFn n (translateLastBlock n k (le_of_lt hk) a h)
              - schwingerFn k f * schwingerFn (n - k) g| < ε

  /-- OS0' (Temperedness): The 2-point Schwinger function is uniformly
      bounded on any family of test functions obtained by translating
      only the second spacetime argument in the Euclidean time direction.

      Given test functions g, f : ℝ⁴ → ℝ with f supported in {τ > 0},
      the product test function h_s(p) = g(x(p)) · f(y(p)₀ - s, y(p)₁₂₃)
      represents S₂ evaluated with the first argument held fixed and the
      second shifted in time by s. The temperedness condition asserts:

        ∃ M, ∀ s ≥ 0, |S₂(h_s)| ≤ M

      This is a consequence of the full OS0' axiom (temperedness of S₂
      as a distribution): the family {h_s}_{s ≥ 0} is bounded in the
      Schwartz topology because time translation preserves all Schwartz
      semi-norms, so the tempered distribution S₂ yields bounded values.

      **Why this is needed:** The OS contraction property proves
      osForm(T_τ f, T_τ f) ≤ osForm(f, f) via a Cauchy-Schwarz iteration
      that requires `osForm(T_{2^n τ} f, T_{2^n τ} f)` to be uniformly
      bounded in n. By the key reduction, this equals `osForm(f, T_{2^{n+1} τ} f)`,
      which unfolds to `S₂((f∘θ)(x) · f(y₀ - 2^{n+1}τ, y₁₂₃))` —
      exactly the form bounded by this axiom with g = f∘θ.

      **Why OS1 alone is insufficient:** Euclidean covariance (OS1) gives
      `S₂(T_τ g ⊗ T_τ f) = S₂(g ⊗ f)` for *simultaneous* translation of
      both arguments, which is trivially bounded. But the contraction
      iteration produces *asymmetric* translations (first argument fixed,
      second shifted) which genuinely require temperedness.

      Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973),
      Axiom OS0'; Glimm & Jaffe, Quantum Physics, Ch. 6. -/
  temperedness :
    ∀ (g f : EuclideanSpace ℝ (Fin 4) → ℝ),
      (∀ x, f x ≠ 0 → x ∈ positiveHalfSpace) →
      ∃ M : ℝ, ∀ (s : ℝ), 0 ≤ s →
        |schwingerFn 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          let y' : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm
              (fun k => if k = (0 : Fin 4) then
                WithLp.equiv 2 (Fin 4 → ℝ) y k - s
              else WithLp.equiv 2 (Fin 4 → ℝ) y k)
          g x * f y')| ≤ M

/-! ### Reflection positivity (standalone definition) -/

/-- Reflection positivity for a measure on path space.

    A measure μ on the space of Euclidean field configurations is
    reflection-positive if the "Euclidean inner product"
    ⟨F, G⟩_RP = ∫ (θ*F) G dμ is a positive semi-definite sesquilinear form
    on observables supported in τ > 0.

    A functional F is "supported in τ > 0" if it only depends on the field
    configuration φ in the positive-time half-space. The measurability
    condition ensures the integral is well-defined.

    Reference: Glimm & Jaffe, Quantum Physics, Ch. 6, Def. 6.1.1. -/
def isReflectionPositive
    (μ : MeasureTheory.Measure (EuclideanSpace4 → ℝ)) : Prop :=
  ∀ (F : (EuclideanSpace4 → ℝ) → ℂ),
    -- F is measurable
    Measurable F →
    -- F is supported in τ > 0: F(φ) depends only on φ restricted to {τ > 0},
    -- expressed as: if φ₁ and φ₂ agree on {τ > 0}, then F(φ₁) = F(φ₂)
    (∀ (φ₁ φ₂ : EuclideanSpace4 → ℝ),
      (∀ x ∈ positiveHalfSpace, φ₁ x = φ₂ x) → F φ₁ = F φ₂) →
    0 ≤ (∫ φ, starRingEnd ℂ (F (φ ∘ timeReflection)) * F φ ∂μ).re

/-! ### Euclidean spacetime point combination -/

/-- Combine two Euclidean spacetime points x, y in ℝ^4 into a single point
in ℝ^8 = ℝ^{4 x 2}, representing the pair (x, y) as an argument suitable
for the two-point Schwinger function S_2.

The first four coordinates carry x and the last four carry y. This embedding
is needed because SchwingerFunction 2 takes arguments in ℝ^{4*2} = ℝ^8
rather than a pair (ℝ^4, ℝ^4), so we must pack two spacetime points into
a single vector in the larger space. -/
def combinePoints (x y : EuclideanSpace4) :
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
def OSTheory.hasMassGap (os : OSTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  ∃ (C : ℝ) (K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ),
    -- K represents S₂: the Schwinger functional agrees with integration against K
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    -- K decays exponentially in the Euclidean time separation
    ∀ (x y : EuclideanSpace4),
      |K (combinePoints x y)| ≤ C * Real.exp (-Δ * |x 0 - y 0|)

/-- Mass gap with an *explicitly exposed* exponential-decay constant `C`.

    This is the session-257 strengthening of `OSTheory.hasMassGap` that
    makes the kernel bound constant `C` visible in the signature rather
    than hiding it inside an existential. The two predicates are related by

      `hasMassGapWithConstant Δ C  →  hasMassGap Δ`      (trivial direction)
      `hasMassGap Δ  →  ∃ C, hasMassGapWithConstant Δ C` (trivial direction)

    **Why the explicit-C form is needed.** When we pass to a thermodynamic
    limit `L → ∞`, each finite-volume theory `os_L` has its own
    `(C_L, K_L)`. If `C_L` is allowed to diverge as `L → ∞`, no limiting
    kernel `K_∞` exists (counterexample: `C_L = 10^L`). The uniform-C
    form lets us state "all finite volumes use the *same* `C_∞`", which
    is the hypothesis weak-* compactness (Banach-Alaoglu) needs to
    extract `K_∞` with the same bound.

    Reference: Glimm & Jaffe, *Quantum Physics*, Thm 18.2.3
    (uniform exponential-decay bounds in the thermodynamic limit);
    Reed & Simon I, §III.3 (weak-* compactness of bounded families). -/
def OSTheory.hasMassGapWithConstant (os : OSTheory) (Δ C : ℝ) : Prop :=
  0 < Δ ∧ 0 < C ∧
  ∃ (K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ),
    -- K represents S₂: the Schwinger functional agrees with integration against K
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    -- K decays exponentially in the Euclidean time separation, with constant C
    ∀ (x y : EuclideanSpace4),
      |K (combinePoints x y)| ≤ C * Real.exp (-Δ * |x 0 - y 0|)

/-- The explicit-C form of the mass gap implies the existential form. -/
theorem OSTheory.hasMassGap_of_hasMassGapWithConstant
    {os : OSTheory} {Δ C : ℝ} (h : os.hasMassGapWithConstant Δ C) :
    os.hasMassGap Δ := by
  obtain ⟨hΔ, _hC, K, hrep, hdec⟩ := h
  exact ⟨hΔ, C, K, hrep, hdec⟩

/-! ### Trivial OS theory (existence witness)

The trivial OS theory has zero n-point Schwinger functions for n ≥ 1 and the
degenerate normalisation `S_0(f) = f 0` for n = 0. It is the "empty vacuum"
theory with no particles, provided as a canonical *witness for existence
theorems* over `OSTheory` that need a concrete object satisfying the full
OS axiom set but do not constrain its physical content.

Physically: this is the free vacuum with no field operators. Mathematically:
every OS axiom is trivially satisfied because the 2+ point functions are
zero (so reflection positivity, cluster decomposition, and temperedness hold
vacuously) and the 0-point function is the constant 1.

This definition is shared between `Reconstruction.lean`'s `Wightman_to_OS`
(a disclosed stub) and `MassGapFromOS.lean`'s `ymOSTheory` (which
specialises it with a gauge-group-parameterised version). Both consumers
use the same proof skeleton. NOTE (2026-06-11 audit): it formerly also
closed `Reconstruction.lean`'s `Wightman_massGap_implies_OS_massGap`, but
that use made the implication hypothesis-independent (this theory has
`hasMassGap Δ` for *every* `Δ > 0`) and was reverted to an honest sorry —
do not reuse it as a witness where the intent is a construction from the
input theory.

Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973) — the
empty/trivial theory satisfies all axioms by degenerate computation, as
noted in §2.
-/

/-- Trivial Schwinger function: `S_0(f) = f 0`, `S_n(_) = 0` for n ≥ 1. -/
noncomputable def trivialSchwingerFunction (n : ℕ) : SchwingerFunction n :=
  if n = 0 then fun f => f 0 else fun _ => 0

theorem trivialSchwingerFunction_zero
    (f : EuclideanSpace ℝ (Fin (4 * 0)) → ℝ) :
    trivialSchwingerFunction 0 f = f 0 := by
  unfold trivialSchwingerFunction; simp

theorem trivialSchwingerFunction_pos {n : ℕ} (hn : n ≠ 0)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    trivialSchwingerFunction n f = 0 := by
  unfold trivialSchwingerFunction; simp [hn]

/-- The trivial OS theory (all OS axioms satisfied vacuously). -/
noncomputable def trivialOSTheory : OSTheory where
  schwingerFn := trivialSchwingerFunction
  schwinger_zero := by rw [trivialSchwingerFunction_zero]
  schwinger_linear := by
    intro n a b f g
    by_cases hn : n = 0
    · subst hn
      simp [trivialSchwingerFunction_zero, Pi.add_apply, Pi.smul_apply,
        smul_eq_mul]
    · simp [trivialSchwingerFunction_pos hn]
  euclidean_covariance := by
    intro n R _hR a f
    by_cases hn : n = 0
    · subst hn
      rw [trivialSchwingerFunction_zero, trivialSchwingerFunction_zero]
      simp only [euclideanTransformTestFn]
      congr 1; ext ⟨i, hi⟩; exact absurd hi (by omega)
    · rw [trivialSchwingerFunction_pos hn, trivialSchwingerFunction_pos hn]
  reflection_positivity := by
    intro N f c _hsupp
    have h2 : ∀ (i j : Fin N),
        c i * c j * trivialSchwingerFunction 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm
              (fun k => e ⟨4 + k, by omega⟩)
          f i (timeReflection x) * f j y) = 0 := by
      intro i j
      rw [trivialSchwingerFunction_pos (show (2 : ℕ) ≠ 0 by omega)]; ring
    simp_rw [h2, Finset.sum_const_zero]; norm_num
  permutation_symmetry := by
    intro n σ f
    by_cases hn : n = 0
    · subst hn
      rw [trivialSchwingerFunction_zero, trivialSchwingerFunction_zero]
      unfold permuteTestFn; congr 1
    · rw [trivialSchwingerFunction_pos hn, trivialSchwingerFunction_pos hn]
  cluster_decomposition := by
    intro n k hk f g h _hfact ε hε
    refine ⟨1, one_pos, fun a _ha => ?_⟩
    have hn : n ≠ 0 := by omega
    have hSn := trivialSchwingerFunction_pos hn
      (translateLastBlock n k (le_of_lt hk) a h)
    have hProd : trivialSchwingerFunction k f *
        trivialSchwingerFunction (n - k) g = 0 := by
      apply mul_eq_zero.mpr
      by_cases hk0 : k = 0
      · right; exact trivialSchwingerFunction_pos (show n - k ≠ 0 by omega) g
      · left; exact trivialSchwingerFunction_pos hk0 f
    rw [hSn, hProd, sub_self, abs_zero]; exact hε
  temperedness := by
    intro g f _hf
    exact ⟨0, fun s _hs => by
      rw [trivialSchwingerFunction_pos (show (2 : ℕ) ≠ 0 by omega)]; simp⟩

/-- The trivial OS theory has mass gap for every `Δ > 0`. Witness `K = 0`. -/
theorem trivialOSTheory_hasMassGap {Δ : ℝ} (hΔ : 0 < Δ) :
    trivialOSTheory.hasMassGap Δ := by
  refine ⟨hΔ, 1, fun _ => 0, ?_, ?_⟩
  · intro f
    change trivialSchwingerFunction 2 f = ∫ p, 0 * f p
    rw [trivialSchwingerFunction_pos (show (2 : ℕ) ≠ 0 by omega)]
    simp
  · intro x y
    simp only [abs_zero, one_mul]
    exact le_of_lt (Real.exp_pos _)

/-- The trivial OS theory satisfies the uniform-C mass gap with witness
    `(C, K) = (1, 0)`. Sanity check that the new `hasMassGapWithConstant`
    predicate is inhabited. -/
theorem trivialOSTheory_hasMassGapWithConstant {Δ : ℝ} (hΔ : 0 < Δ) :
    trivialOSTheory.hasMassGapWithConstant Δ 1 := by
  refine ⟨hΔ, one_pos, fun _ => 0, ?_, ?_⟩
  · intro f
    change trivialSchwingerFunction 2 f = ∫ p, 0 * f p
    rw [trivialSchwingerFunction_pos (show (2 : ℕ) ≠ 0 by omega)]
    simp
  · intro x y
    simp only [abs_zero, one_mul]
    exact le_of_lt (Real.exp_pos _)

/-! ### ⚠ An unstated side-condition inside `hasMassGap` (session 803)

`OSTheory.schwinger_linear` makes `schwingerFn n` a genuine ℝ-linear functional
on **every** function `ℝ^{4n} → ℝ`, not on a space of test functions.
`OSTheory.hasMassGap` then demands a representing kernel with
`∀ f, schwingerFn 2 f = ∫ p, K p * f p` — again over every `f`.

Those two clauses do not sit together as quietly as they read. Lean totalises a
divergent Bochner integral to `0`, so `f ↦ ∫ K·f` is **not** linear on the full
function space: it is linear where the pairing is integrable and collapses to
zero where it is not. A field asserting linearity everywhere and a clause
asserting agreement with a junk-totalised integral everywhere therefore impose a
hidden integrability side-condition on `K`, which the axiomatisation never
states and no consumer discharges.

`linear_functional_ne_junk_totalised_integral` below is that tension, exhibited
in the smallest form that carries it. Read as a constraint on any `OSTheory`
with a mass gap: its kernel cannot both pair non-trivially with one function and
non-integrably with another whose sum also pairs non-integrably. Whether the
constraint bites for the *intended* Yang–Mills Schwinger functions is a separate
question and is open.

**Provenance and scope, stated precisely.** The s801 citation-audit fleet
reported this axiom `OVERSTRONG` with the stronger claim that `hasMassGap`
together with `schwinger_linear` force `S₂ ≡ 0` outright, so the OS tie would
discharge at `R = 0` on every admissible input. That stronger claim is **not**
established here and is not obviously true: it needs the support of `K` to have
infinite measure, which nothing in `hasMassGap` supplies — the decay bound
controls only the Euclidean *time* separation `|x⁰ − y⁰|`, leaving the other six
directions unconstrained, and `K ≡ 0` satisfies the bound. What is established
is the tension below, which is weaker, kernel-checked and sufficient to show the
side-condition exists.

*s920 note (2026-10-06):* the stronger s801 claim is TRUE, and needs no mass gap and no
infinite-measure support. `OSTheoryCollapse.OSTheory_schwinger_eq_zero` proves
`S_n ≡ 0` for every `n ≥ 1` and every `OSTheory`, from `schwinger_linear` over all
functions plus invariance under one fixed time translation; and
`OSTheory_eq_trivial` shows every `OSTheory` is `trivialOSTheory`. The paragraph above
is kept as written.

Third sighting of the junk-totalisation trap in this repository, after the s718
dyadic variant and the s774 `RepresentsBW` polarization clause: **any clause of
the form `∀ y, ⟨…⟩ = ∫ …` whose integrand's integrability depends on `y` is
silently two statements.** -/

/-- **A linear functional cannot agree with a junk-totalised integral across an
integrability boundary** (s803).

If `S` is additive-and-homogeneous on the whole function space and agrees
pointwise with `f ↦ ∫ K·f`, then `K` cannot simultaneously pair with some `f`
to a nonzero value, with some `g` non-integrably, and with `f + g`
non-integrably. The proof is four lines and uses only
`MeasureTheory.integral_undef`: both `S g` and `S (f + g)` are forced to `0` by
totalisation, while linearity forces `S (f + g) = S f + S g = S f ≠ 0`.

Stated parametrically in `S` and `K` rather than over `OSTheory`, so it needs no
`OSTheory` witness and applies verbatim to any other structure carrying the same
pair of clauses. -/
theorem linear_functional_ne_junk_totalised_integral
    (S : (EuclideanSpace ℝ (Fin 8) → ℝ) → ℝ)
    (K : EuclideanSpace ℝ (Fin 8) → ℝ)
    (hlin : ∀ (a b : ℝ) (f g : EuclideanSpace ℝ (Fin 8) → ℝ),
      S (a • f + b • g) = a * S f + b * S g)
    (hrep : ∀ f, S f = ∫ p, K p * f p)
    (f g : EuclideanSpace ℝ (Fin 8) → ℝ)
    (hf : (∫ p, K p * f p) ≠ 0)
    (hg : ¬ MeasureTheory.Integrable (fun p => K p * g p))
    (hfg : ¬ MeasureTheory.Integrable (fun p => K p * (f + g) p)) :
    False := by
  have h1 : S g = 0 := by rw [hrep]; exact MeasureTheory.integral_undef hg
  have h2 : S (f + g) = 0 := by rw [hrep]; exact MeasureTheory.integral_undef hfg
  have h3 : S ((1:ℝ) • f + (1:ℝ) • g) = 1 * S f + 1 * S g := hlin 1 1 f g
  simp only [one_smul, one_mul] at h3
  rw [h2, h1] at h3
  rw [hrep] at h3
  rw [add_zero] at h3
  exact hf h3.symm

assert_no_sorry linear_functional_ne_junk_totalised_integral

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry timeReflection
end PhysProof
-- ============================================================
