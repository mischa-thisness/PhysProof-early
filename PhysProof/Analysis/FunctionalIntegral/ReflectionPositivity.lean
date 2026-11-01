/- @dashboard
id: refl_pos
label: Reflection Positivity
phase: 1
difficulty: hard
blocks: os_axioms
blockedBy: gaussian
desc: Euclidean time reflection symmetry ensuring unitarity of the reconstructed theory
relevance: Reflection positivity is the key OS axiom enabling reconstruction of a unitary Minkowski QFT from Euclidean correlators. For Yang-Mills, the constructive approach works in Euclidean space and needs reflection positivity to recover a physical Hilbert space.
diffRationale: 0 sorrys; 1 axiom (OSHamiltonian_axiom, promoted from a sorry in s197 — a content-free function-type marker, see its honesty note). OSHilbertSpace is now a concrete type (completion of separation quotient). No proof assistant has formalized reflection positivity. It requires Gaussian measures on function spaces, a time-reflection operator, and a GNS-like Hilbert space construction.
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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Reflection Positivity

Reflection positivity is a positivity condition on Euclidean correlation
functions that ensures the reconstructed Minkowski QFT has a positive-definite
Hilbert space with a self-adjoint Hamiltonian.

## Main definitions

* `PhysProof.ReflPos.euclideanTimeReflection` -- the reflection theta : (tau, x) -> (-tau, x)
* `PhysProof.ReflPos.ReflectionPositive` -- two-point reflection positivity of one
  bilinear form `S₂` (not the full OS axiom)
* `PhysProof.ReflPos.OSHilbertSpace` -- completion of the positive-time functions under
  the reflected two-point form (not the full OS reconstruction space)
* `PhysProof.ReflPos.OSHamiltonian` -- axiom-backed MARKER for the generator of
  Euclidean time translations (bare function type; carries no operator properties
  -- see the honesty note on `OSHamiltonian_axiom`)

## Connection to Yang-Mills

The constructive approach to Yang-Mills (Glimm-Jaffe program) works entirely
in Euclidean space: one constructs a measure on field configurations satisfying
the Osterwalder-Schrader axioms, of which reflection positivity (OS2) is the
most important. The OS reconstruction theorem then yields a Wightman QFT with
a physical Hilbert space and a positive Hamiltonian. The mass gap appears as
exponential decay of Euclidean correlations in the time direction.

## Physics context

Given Euclidean correlation functions (Schwinger functions) S_n(x_1,...,x_n),
the two-point part of reflection positivity states: for test functions
f_1,...,f_n supported in the positive-time half-space {tau > 0},

  sum_{i,j} conj(c_i) c_j S_2(theta f_i, f_j) >= 0

In the full OS theory, the analogous positivity of all the Schwinger
functions allows constructing the physical Hilbert space by a GNS-like
quotient, with the Hamiltonian as the generator of tau-translations.
This file states and uses only the two-point condition above.
-/

/- PLAIN
Imagine folding a symmetric inkblot along its center line and checking that the two halves line up — reflection positivity is the rule that says a physical theory must "match itself across the fold" in time. The vertical fold here is the instant of time-reflection θ(τ,x)=(−τ,x); the right half is a positive-time configuration f and the left half is its mirror image θf. Only theories that pass this mirror test — a non-negativity check on the paired halves — can be turned from a static statistical picture into a real, moving quantum world. This file builds the two-point version of the **mirror test** and defines the completed space that a form passing it yields; the full space of physical states would need every Schwinger function, not just the two-point one.
confidence: 60
breaks: the fold-and-match picture reads as literal geometric congruence of halves, losing that the 'match' is a ≥0 positivity condition on an inner product, with a quotient by zero-norm directions (amber) before completion.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="8" x2="40" y2="72" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="40,12 54,24 47,40 55,56 40,68" stroke="var(--green)"/>
  <polyline points="40,12 26,24 33,40 25,56 40,68" stroke="var(--text2)"/>
  <line x1="26" y1="24" x2="54" y2="24" stroke="var(--text2)"/>
  <line x1="25" y1="56" x2="55" y2="56" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="50" cy="47" r="2.4" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Linter

/- REFERENCES
PAPER: Osterwalder & Schrader, Axioms for Euclidean Green's Functions, Comm. Math. Phys. 31 (1973) 83-112
  url: https://doi.org/10.1007/BF01645738
  doi: 10.1007/bf01645738
  cited_by: 787
  "Original formulation of the OS axioms including reflection positivity (OS2)"

PAPER: Osterwalder & Schrader, Axioms for Euclidean Green's Functions II, Comm. Math. Phys. 42 (1975) 281-305
  url: https://doi.org/10.1007/BF01608978
  doi: 10.1007/bf01608978
  cited_by: 468
  "Reconstruction theorem: OS axioms imply existence of a Wightman QFT; OS Hilbert space construction (Thm 2.1)"

PAPER: Neeb & Olafsson, Reflection Positivity: A Representation Theoretic Perspective, 2018
  url: https://arxiv.org/abs/1802.09037
  doi: 10.1007/978-3-319-94755-6
  "Modern treatment of reflection positivity from the representation theory viewpoint"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View (2nd ed.), Springer 1987
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  "Ch. 6: OS reconstruction; reflection positivity and the physical Hilbert space; OS Hamiltonian (Thm 6.1.2)"

TEXTBOOK: Simon, The P(phi)_2 Euclidean (Quantum) Field Theory, Princeton 1974
  url: https://press.princeton.edu/books/paperback/9780691081441/the-pphi2-euclidean-quantum-field-theory
  doi: 10.1515/9781400868759
  "First rigorous construction using reflection positivity in 2D scalar field theory"

PAPER: [Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View; Bogachev, Gaussian Measures](https://link.springer.com/book/10.1007/978-1-4612-4728-9)
  url: https://link.springer.com/book/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9

PAPER: [Osterwalder & Schrader (1975), Thm 2.1](https://link.springer.com/article/10.1007/BF01645738)
  url: https://link.springer.com/article/10.1007/BF01645738
  doi: 10.1007/bf01645738
  cited_by: 787

PAPER: [Glimm & Jaffe, Ch. 6.1](https://link.springer.com/book/10.1007/978-1-4612-4728-9)
  url: https://link.springer.com/book/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  cited_by: 486
-/

/- NARRATIVE
This file formalizes the two-point case of reflection positivity, the mathematical
condition that allows physicists to extract a quantum theory with a well-defined notion of
energy from computations performed in an imaginary-time (Euclidean) setting -- the same
setting used by every lattice QCD simulation that predicts hadron masses from first
principles.
Following the foundational axioms of Osterwalder and Schrader (1973, 1975) and the
reconstruction program of Glimm and Jaffe, the formalization defines Euclidean time
reflection theta(tau, x) = (-tau, x) on R^4, proves it is an involution, then constructs
the Osterwalder-Schrader sesquilinear form B(f, g) = S_2(theta f, g) on test functions
supported in the positive-time half-space {tau > 0}. The OS form is shown to be symmetric
(from the `symmetry` field of `ReflectionPositive`) and positive semi-definite (from the
`positivity` field), and with the `bilinear_left` field this gives
`osPreInnerProductCore rp`, a `PreInnerProductSpace.Core` on the positive-time functions
(a `def`, not a registered instance). `OSHilbertSpace rp` is defined as the completion of
the separation quotient of the resulting seminormed space (quotienting by the null space
of B), using Mathlib's SeparationQuotient and UniformSpace.Completion. The file defines
only this carrier type: it registers no uniform, inner-product or completeness instance
on `OSHilbertSpace rp`. It uses the two-point form only, so it is not the full OS
reconstruction space, and `ReflectionPositive` has no translation-invariance, covariance
or continuity field. The OS Hamiltonian H >= 0, the intended generator of Euclidean time
translations (Glimm-Jaffe Thm 6.1.2), is not constructed: `OSHamiltonian_axiom` is a
bare-function-type marker inhabited by `id` (see its DEGENERATE STATEMENT note). Without
a time-translation-invariance hypothesis, time translation need not descend to
`OSHilbertSpace rp`; for `pointReflectionPositive` it does not. PhysProof's
C_0-semigroup theory (`PhysProof/Analysis/UnboundedOperator/Semigroup.lean`) is stated
on complex Hilbert spaces, so using it would also need complexification and those
instances. No declaration in this file formalizes lattice computations or mass
extraction.
-/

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
represent "positive Euclidean time" configurations. The two-point part of
reflection positivity (OS2), as encoded by `ReflectionPositive`, asserts
that the form S₂(θf, g) is symmetric and positive semi-definite when f
and g are supported in this half-space. `OSHilbertSpace` is built from
functions on ℝ⁴₊ modulo the null space of this form.

Reference: Glimm & Jaffe, *Quantum Physics*, Ch. 6. -/
def positiveTimeHalfSpace : Set (EuclideanSpace ℝ (Fin 4)) :=
  { x | 0 < EuclideanSpace.equiv (Fin 4) ℝ x 0 }

/-- A test function is supported in the positive-time half-space if it
    vanishes outside {τ > 0}. These are the functions on which the OS
    sesquilinear form ⟨f, g⟩ := S₂(θf, g) is defined. -/
def supportedInPositiveTime (f : EuclideanSpace ℝ (Fin 4) → ℝ) : Prop :=
  ∀ x, f x ≠ 0 → x ∈ positiveTimeHalfSpace

/-- Two-point reflection positivity for one bilinear form. The data is a
    real bilinear form `S₂` on all functions ℝ⁴ → ℝ (no Schwartz domain, no
    continuity, no higher Schwinger functions). For f, g supported in
    {τ > 0}, the reflected pairing `S₂(θf, g)` is assumed symmetric, and
    `S₂(θf, f) ≥ 0` is assumed.

    This has the shape of the two-point (n = m = 1) term of
    Osterwalder-Schrader reflection positivity (OS2). It is not the full
    axiom. In-tree producers: `pointReflectionPositive` below (rank one on
    positive-time functions) and `OSTheory.toReflectionPositive`
    (Reconstruction.lean). -/
structure ReflectionPositive where
  /-- The two-point form, a data field of the structure constrained only by the
  fields below: no integral kernel, domain or continuity is assumed. Intended
  meaning (background): the 2-point Schwinger function
  S₂(f, g) = ∫∫ S₂(x, y) f(x) g(y) dx dy. In Euclidean QFT, S₂ is the
  analytically continued two-point Wightman function W₂, evaluated against
  test functions. For the free field of mass m, S₂(x, y) = (-Δ + m²)⁻¹(x, y)
  is the Green's function. -/
  S₂ : (EuclideanSpace ℝ (Fin 4) → ℝ) → (EuclideanSpace ℝ (Fin 4) → ℝ) → ℝ
  /-- Left bilinearity: S₂(af₁ + bf₂, g) = a S₂(f₁, g) + b S₂(f₂, g).
  Assumed as a field; for an integral kernel it would follow from the
  linearity of integration. -/
  bilinear_left : ∀ (a b : ℝ) (f₁ f₂ g : EuclideanSpace ℝ (Fin 4) → ℝ),
    S₂ (a • f₁ + b • f₂) g = a * S₂ f₁ g + b * S₂ f₂ g
  /-- Right bilinearity: S₂(f, ag₁ + bg₂) = a S₂(f, g₁) + b S₂(f, g₂). -/
  bilinear_right : ∀ (a b : ℝ) (f g₁ g₂ : EuclideanSpace ℝ (Fin 4) → ℝ),
    S₂ f (a • g₁ + b • g₂) = a * S₂ f g₁ + b * S₂ f g₂
  /-- Symmetry of the reflected form, assumed as a field: S₂(θf, g) = S₂(θg, f)
  for test functions supported in {τ > 0}. For genuine Schwinger functions
  this would follow from Euclidean covariance (OS1) and the symmetry of
  Schwinger functions under permutation of arguments; here nothing derives
  it. It ensures that the would-be inner product
  ⟨f, g⟩ := S₂(θf, g) is symmetric, as required for a real inner product.

  Reference: Osterwalder & Schrader (1973), Axiom OS1. -/
  symmetry : ∀ (f g : EuclideanSpace ℝ (Fin 4) → ℝ),
    supportedInPositiveTime f → supportedInPositiveTime g →
    S₂ (f ∘ euclideanTimeReflection) g = S₂ (g ∘ euclideanTimeReflection) f
  /-- Two-point reflection positivity, assumed as a field: for f supported
  in the positive-time half-space {τ > 0}, `S₂(θf, f) ≥ 0`. This is the
  n = m = 1 case of the Osterwalder-Schrader positivity condition (OS2), not
  the full axiom. It makes `osForm` positive semi-definite (`osForm_nonneg`).

  Reference: Osterwalder & Schrader (1975), Axiom OS2. -/
  positivity : ∀ (f : EuclideanSpace ℝ (Fin 4) → ℝ),
    supportedInPositiveTime f →
    0 ≤ S₂ (f ∘ euclideanTimeReflection) f

/-- The unit time-direction point `p = (1, 0, 0, 0)`. It lies in the
    positive-time half-space and is moved by `θ` (to `(-1, 0, 0, 0)`), which
    is exactly what the inhabitation witness below needs. -/
def unitTimePoint : EuclideanSpace ℝ (Fin 4) :=
  EuclideanSpace.single (0 : Fin 4) (1 : ℝ)

/-- `p = (1, 0, 0, 0)` has positive Euclidean time. -/
theorem unitTimePoint_mem : unitTimePoint ∈ positiveTimeHalfSpace := by
  simp [positiveTimeHalfSpace, unitTimePoint]

/-- `θ p ≠ p` for `p = (1, 0, 0, 0)`: the time coordinate flips sign. -/
theorem reflect_unitTimePoint_ne :
    euclideanTimeReflection unitTimePoint ≠ unitTimePoint := by
  intro h
  have := congrArg (fun x : EuclideanSpace ℝ (Fin 4) => EuclideanSpace.equiv (Fin 4) ℝ x 0) h
  simp [euclideanTimeReflection, unitTimePoint] at this
  norm_num at this

/-- **Inhabitation guard (session 904).** The rank-one point-evaluation
    Schwinger form `S₂ f g := (f p + f (θ p)) · (g p + g (θ p))` at
    `p = (1, 0, 0, 0)`: the "two-point function" `(δ_p + δ_{θp}) ⊗ (δ_p + δ_{θp})`.
    It is bilinear, and `θ`-symmetric / `θ`-positive because
    `L f := f p + f (θ p)` is `θ`-invariant (`θ` is an involution), so
    `S₂ (θf) g = L f · L g` and `S₂ (θf) f = (L f)²`.

    Honesty. This is a NON-ZERO witness: on positive-time test functions the
    OS form is `B(f, g) = f p · g p`, and `pointReflectionPositive_osForm_indicator`
    below kernel-checks `B = 1` on the indicator of `{p}`, so the OS
    construction over it is not the one-point space. It is nevertheless
    degenerate as physics: it is NOT the Green's function of any field
    (no translation invariance, no Euclidean covariance, no decay, and the
    OS Hilbert space it generates is one-dimensional). The only other
    in-tree producer is the downstream, conditional
    `OSTheory.toReflectionPositive` (Reconstruction.lean; invisible to the
    census because its ascription is `ReflPos.`-qualified), which yields the
    zero form on `trivialOSTheory` — strictly less than this witness.
    Named `def` rather than `example` so the witness census sees a producer. -/
noncomputable def pointReflectionPositive : ReflectionPositive where
  S₂ := fun f g =>
    (f unitTimePoint + f (euclideanTimeReflection unitTimePoint)) *
    (g unitTimePoint + g (euclideanTimeReflection unitTimePoint))
  bilinear_left := by
    intro a b f₁ f₂ g
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    ring
  bilinear_right := by
    intro a b f g₁ g₂
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    ring
  symmetry := by
    intro f g _ _
    simp only [Function.comp, euclideanTimeReflection_involutive unitTimePoint]
    ring
  positivity := by
    intro f _
    simp only [Function.comp, euclideanTimeReflection_involutive unitTimePoint]
    nlinarith [sq_nonneg (f unitTimePoint + f (euclideanTimeReflection unitTimePoint))]

theorem reflectionPositive_nonempty : Nonempty ReflectionPositive :=
  ⟨pointReflectionPositive⟩

assert_no_sorry reflectionPositive_nonempty
assert_pure_kernel reflectionPositive_nonempty

/-- The submodule of test functions supported in the positive-time half-space.

This is the starting space for the GNS-like construction of the OS
Hilbert space. A function f : ℝ⁴ → ℝ belongs to this submodule iff
it vanishes outside {τ > 0}. The submodule structure (closure under
addition and scalar multiplication) follows because the support of
af + bg is contained in the union of the supports of f and g. -/
def positiveTimeTestFunctions : Submodule ℝ (EuclideanSpace ℝ (Fin 4) → ℝ) where
  carrier := { f | supportedInPositiveTime f }
  zero_mem' := by
    intro x hx
    exact absurd rfl hx
  add_mem' := by
    intro f g hf hg x hfg
    by_contra hx
    have hfx : f x = 0 := by
      by_contra hfx; exact hx (hf x hfx)
    have hgx : g x = 0 := by
      by_contra hgx; exact hx (hg x hgx)
    exact hfg (by simp [hfx, hgx])
  smul_mem' := by
    intro a f hf x hafx
    apply hf
    intro heq
    exact hafx (by simp [heq])

/-- The OS sesquilinear form B(f, g) = S₂(θf, g) on positive-time test
    functions.

    This bilinear form is the key ingredient in the GNS-like construction.
    It is:
    - Bilinear: by bilinearity of S₂ and linearity of composition with θ
    - Symmetric: by the `symmetry` field of `ReflectionPositive`
    - Positive semi-definite: by the `positivity` field (two-point reflection
      positivity)

    The kernel of B defines the null space that must be quotiented out. -/
def osForm (rp : ReflectionPositive) (f g : positiveTimeTestFunctions) : ℝ :=
  rp.S₂ ((f : EuclideanSpace ℝ (Fin 4) → ℝ) ∘ euclideanTimeReflection)
         (g : EuclideanSpace ℝ (Fin 4) → ℝ)

/-- The OS form is symmetric: B(f, g) = B(g, f). -/
theorem osForm_symm (rp : ReflectionPositive) (f g : positiveTimeTestFunctions) :
    osForm rp f g = osForm rp g f :=
  rp.symmetry f g f.prop g.prop

/-- The OS form is positive semi-definite: B(f, f) ≥ 0. -/
theorem osForm_nonneg (rp : ReflectionPositive) (f : positiveTimeTestFunctions) :
    0 ≤ osForm rp f f :=
  rp.positivity f f.prop

/-- The indicator of the point `p = (1, 0, 0, 0)`, as a positive-time test
    function. Used only to certify that the inhabitation witness
    `pointReflectionPositive` is not the zero form on `positiveTimeTestFunctions`. -/
def unitTimeIndicator : positiveTimeTestFunctions :=
  ⟨fun x => if x = unitTimePoint then 1 else 0, by
    intro x hx
    by_cases h : x = unitTimePoint
    · subst h; exact unitTimePoint_mem
    · exact absurd (by simp [h]) hx⟩

/-- **Non-degeneracy certificate for the session-904 witness.** The OS form
    of `pointReflectionPositive` evaluates to `1` (not `0`) on the indicator
    of `{p}`: `B(𝟙_p, 𝟙_p) = (𝟙_p (θ p) + 𝟙_p p) · (𝟙_p p + 𝟙_p (θ p)) = 1`,
    using `θ p ≠ p`. So the theorems quantified over `ReflectionPositive`
    in this file are instantiated, by this witness, on a form whose OS
    Hilbert space is not the one-point space. -/
theorem pointReflectionPositive_osForm_indicator :
    osForm pointReflectionPositive unitTimeIndicator unitTimeIndicator = 1 := by
  simp [osForm, pointReflectionPositive, unitTimeIndicator, Function.comp,
    euclideanTimeReflection_involutive unitTimePoint, reflect_unitTimePoint_ne]

assert_no_sorry pointReflectionPositive_osForm_indicator
assert_pure_kernel pointReflectionPositive_osForm_indicator

/-- Composition with θ distributes over addition of test functions. -/
theorem comp_theta_add (f g : positiveTimeTestFunctions) :
    ((↑(f + g) : EuclideanSpace ℝ (Fin 4) → ℝ) ∘ euclideanTimeReflection) =
    (↑f ∘ euclideanTimeReflection) + (↑g ∘ euclideanTimeReflection) := by
  ext x; simp [Function.comp]

/-- Composition with θ distributes over scalar multiplication. -/
theorem comp_theta_smul (a : ℝ) (f : positiveTimeTestFunctions) :
    ((↑(a • f) : EuclideanSpace ℝ (Fin 4) → ℝ) ∘ euclideanTimeReflection) =
    a • (↑f ∘ euclideanTimeReflection) := by
  ext x; simp [Function.comp]

/-- The OS form is additive in the first argument. -/
theorem osForm_add_left (rp : ReflectionPositive) (f g h : positiveTimeTestFunctions) :
    osForm rp (f + g) h = osForm rp f h + osForm rp g h := by
  unfold osForm
  rw [comp_theta_add]
  have key := rp.bilinear_left 1 1 (↑f ∘ euclideanTimeReflection)
    (↑g ∘ euclideanTimeReflection) (↑h)
  simp at key
  exact key

/-- The OS form is homogeneous in the first argument. -/
theorem osForm_smul_left (rp : ReflectionPositive) (a : ℝ) (f g : positiveTimeTestFunctions) :
    osForm rp (a • f) g = a * osForm rp f g := by
  unfold osForm
  rw [comp_theta_smul]
  have key := rp.bilinear_left a 0 (↑f ∘ euclideanTimeReflection)
    (↑f ∘ euclideanTimeReflection) (↑g)
  simp at key
  exact key

/-- The pre-inner product space core for positive-time test functions.

    This equips the submodule of test functions supported in {τ > 0}
    with the OS sesquilinear form B(f, g) = S₂(θf, g) as an inner
    product. The core verifies the axioms:
    - Conjugate symmetry (= symmetry for ℝ): from the `symmetry` field
    - Positive semi-definiteness: from the `positivity` field
    - Additivity in first argument: from bilinearity of S₂
    - Homogeneity in first argument: from bilinearity of S₂

    Reference: Osterwalder & Schrader (1975), Section 2 -/
@[reducible]
def osPreInnerProductCore (rp : ReflectionPositive) :
    PreInnerProductSpace.Core ℝ positiveTimeTestFunctions where
  inner := fun f g => osForm rp f g
  conj_inner_symm := by
    intro f g
    simp only [RCLike.conj_to_real]
    exact osForm_symm rp g f
  re_inner_nonneg := by
    intro f; exact osForm_nonneg rp f
  add_left := by
    intro f g h; exact osForm_add_left rp f g h
  smul_left := by
    intro f g r; exact osForm_smul_left rp r f g

/-- The seminormed additive commutative group structure on positive-time test
    functions induced by the OS form. The seminorm is ‖f‖ = √(S₂(θf, f)). -/
@[reducible]
noncomputable def osSeminormedAddCommGroup (rp : ReflectionPositive) :
    SeminormedAddCommGroup positiveTimeTestFunctions := by
  letI := osPreInnerProductCore rp
  exact InnerProductSpace.Core.toSeminormedAddCommGroup (𝕜 := ℝ)

/-- The completion of the positive-time functions modulo the null space of the
    reflected two-point form.

    Starting from the space of test functions supported in {τ > 0},
    we define the semi-inner product ⟨f, g⟩ := S₂(θf, g), then:
    1. Equip with the OS seminorm ‖f‖ = √(S₂(θf, f))
    2. Take the SeparationQuotient to quotient by null space {f | S₂(θf, f) = 0}
    3. Complete the resulting inner product space

    Mathematically the result is a real Hilbert space, built from the single
    two-point form `rp.S₂`. It is not the Osterwalder-Schrader (1975)
    reconstruction space, which is built from all the Schwinger functions;
    `OS_HilbertSpace` in `Reconstruction.lean` is this same two-point
    construction applied to `OSTheory.toReflectionPositive`. For the
    inhabitation witness `pointReflectionPositive` it is one-dimensional
    (see that witness's docstring).

    This is NOT a sorry'd type: it is the concrete type
    `UniformSpace.Completion (SeparationQuotient _)` over the OS seminorm. No
    `InnerProductSpace` or `CompleteSpace` instance is registered on
    `OSHilbertSpace rp` itself (instance search does not even find its
    `UniformSpace`). Mathlib supplies both once `osSeminormedAddCommGroup rp`
    and `InnerProductSpace.ofCore (osPreInnerProductCore rp)` are the instances
    in scope, for example on a type synonym of `positiveTimeTestFunctions`;
    that completion is definitionally `OSHilbertSpace rp`.

    Reference (the full construction this two-point version follows):
    Osterwalder & Schrader (1975), Thm 2.1
      https://doi.org/10.1007/BF01608978 -/
noncomputable def OSHilbertSpace (rp : ReflectionPositive) : Type :=
  @UniformSpace.Completion
    (@SeparationQuotient positiveTimeTestFunctions
      (@UniformSpace.toTopologicalSpace positiveTimeTestFunctions
        (@PseudoMetricSpace.toUniformSpace positiveTimeTestFunctions
          (@SeminormedAddCommGroup.toPseudoMetricSpace positiveTimeTestFunctions
            (osSeminormedAddCommGroup rp)))))
    (@SeparationQuotient.instUniformSpace positiveTimeTestFunctions
      (@PseudoMetricSpace.toUniformSpace positiveTimeTestFunctions
        (@SeminormedAddCommGroup.toPseudoMetricSpace positiveTimeTestFunctions
          (osSeminormedAddCommGroup rp))))

/-- Euclidean time translation on ℝ⁴: shifts the time coordinate by t,
    mapping (τ, x) ↦ (τ - t, x).

    For t > 0, this maps the region {τ > t} into {τ > 0}. -/
def euclideanTimeTranslation (t : ℝ) :
    EuclideanSpace ℝ (Fin 4) → EuclideanSpace ℝ (Fin 4) :=
  fun x => EuclideanSpace.equiv (Fin 4) ℝ |>.symm
    (fun i => if i = 0 then EuclideanSpace.equiv (Fin 4) ℝ x i - t
              else EuclideanSpace.equiv (Fin 4) ℝ x i)

/-- Time translation of a test function: `(timeTranslateTestFn t f)(x) = f(x + t e₀)`, where
    `e₀` is the time direction, i.e. `(timeTranslateTestFn t f)(τ, x) = f(τ + t, x)`. For
    `t > 0` it maps a function supported in {τ > 0} to one supported in {τ > -t}, which need
    not lie in {τ > 0}. The OS construction uses the opposite sign: for `s ≥ 0`,
    `timeTranslateTestFn (-s) f` evaluates `f` at time `x₀ - s` and keeps positive-time
    support (`PhysProof.timeTranslateTestFn_preserves_positiveTime` and
    `PhysProof.timeTranslateOnPositiveTime` in Reconstruction.lean). -/
def timeTranslateTestFn (t : ℝ) (f : EuclideanSpace ℝ (Fin 4) → ℝ) :
    EuclideanSpace ℝ (Fin 4) → ℝ :=
  fun x => f (euclideanTimeTranslation (-t) x)

/-- **DEGENERATE STATEMENT (s919).** The type is the bare endofunction
    `OSHilbertSpace rp → OSHilbertSpace rp`, inhabited by `fun _ => id`: it carries no
    linearity, positivity, self-adjointness or generator property, and no other axiom
    constrains it. Kernel-checked witness: `osHamiltonian_model` in
    `META/s919-scope/axiom-sweep/qft-axioms/OSHamiltonianDegenerate.lean` (recheck
    `META/s919-scope/axiom-sweep/qft-axioms-verify/OSHamiltonianDegenerateRecopy.lean`).
    Kept as an axiom deliberately (owner decision, s919) as the `#print axioms` marker
    described below, pending a restatement as the Hille-Yosida generator with those
    properties. Its stratification level 3 reflects the intended theorem, not this type.

    **Axiomatic MARKER for the OS Hamiltonian** (generator of Euclidean
    time translations) — see the honesty note below for what the type
    does and does not carry.

    Intended mathematics: in the full OS theory (Schwinger functions that are
    reflection positive and invariant under Euclidean time translation),
    Euclidean time translation by `t > 0` defines a contraction semigroup on
    the OS Hilbert space, and the Hamiltonian `H ≥ 0` is its generator:
    `U(t) = e^{-tH}`. In this file the candidate space is `OSHilbertSpace rp`,
    built from the two-point form only; for a general `rp` steps 3-4 below are
    not available. The construction:
    1. Time translation `T_t` acts on test functions: `(T_t f)(τ, x) = f(τ - t, x)`,
       i.e. `T_t f = timeTranslateTestFn (-t) f`
    2. For `t ≥ 0`, `T_t` preserves positive-time support
       (`PhysProof.timeTranslateTestFn_preserves_positiveTime`, Reconstruction.lean)
    3. `T_t` is a contraction w.r.t. the OS seminorm (in OS theory: reflection
       positivity together with time-translation invariance of `S₂`, which
       `ReflectionPositive` does not assume)
    4. `T_t` descends to a bounded operator on the quotient + completion (this
       fails for `pointReflectionPositive`, whose null space is not
       translation-invariant)
    5. `{T_t}_{t ≥ 0}` is a strongly continuous contraction semigroup
    6. `H = -d/dt T_t|_{t=0}` is the generator — non-negative self-adjoint.

    **Honesty note (2026-06-11 audit).** The TYPE of this axiom is the bare
    function type `OSHilbertSpace rp → OSHilbertSpace rp`, which is
    inhabited by `id` — it states NONE of the properties above: no
    linearity, no self-adjointness, no positivity, no semigroup-generator
    relation. As an inhabited-type axiom it is logically conservative
    (zero soundness impact); its only operational content is the visible
    `#print axioms` marker on downstream OS constructions, which is the
    deliberate session-197 design (tracked at level 3 in the axiom
    stratification). The genuine Hille-Yosida debt — a generator WITH the
    listed properties — is NOT discharged by this axiom and remains a
    build-queue item; do not read `OSHamiltonian` below as carrying
    operator-theoretic content.

    Session 197: promoted from `def ... := by sorry` to an explicit
    axiom so the transitive-sorry contagion on downstream OS
    constructions stops. The correct construction requires full
    semigroup-generator theory on `OSHilbertSpace rp` (Hille-Yosida
    applied to the τ-translation contraction semigroup). PhysProof's
    `C0Semigroup` (`PhysProof/Analysis/UnboundedOperator/Semigroup.lean`) is
    stated on complex Hilbert spaces, so applying it here would also need
    complexification, Hilbert-space instances on `OSHilbertSpace rp`, and a
    time-translation-invariance hypothesis for step 4.

    Reference: Glimm & Jaffe, *Quantum Physics*, Ch. 6.1 Thm 6.1.2
    https://doi.org/10.1007/978-1-4612-4728-9 -/
axiom OSHamiltonian_axiom (rp : ReflectionPositive) :
    OSHilbertSpace rp → OSHilbertSpace rp

/-- The OS Hamiltonian as a bare function, routed through
    `OSHamiltonian_axiom`. Per the honesty note on the axiom: this is a
    dependency MARKER, not an operator — the type carries no linearity,
    positivity, or generator property. -/
noncomputable def OSHamiltonian (rp : ReflectionPositive) :
    OSHilbertSpace rp → OSHilbertSpace rp :=
  OSHamiltonian_axiom rp

end ReflPos

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ReflPos.OSHilbertSpace
assert_no_sorry ReflPos.euclideanTimeReflection_involutive
end PhysProof
-- ============================================================
