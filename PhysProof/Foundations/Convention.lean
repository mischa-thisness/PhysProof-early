/- @dashboard
id: convention
label: Conventions
phase: 1
difficulty: easy
blocks: wightman, ym_action
blockedBy:
desc: Metric signature, index conventions, and Levi-Civita symbol for spacetime
relevance: Consistent conventions (mostly-minus vs mostly-plus metric) affect every formula. The Yang-Mills action requires a specific metric signature choice.
diffRationale: 0 sorrys. Pure bookkeeping -- matrix definitions and sign conventions. All theorems are proved (minkowskiMetric_symm, minkowskiMetric_signature, minkowskiMetric_sq_eq_one).
ref: Peskin & Schroeder, Appendix
url: https://en.wikipedia.org/wiki/Sign_convention
links:
  - Metric signature (Wikipedia) | https://en.wikipedia.org/wiki/Metric_signature | wiki
  - Sign convention (Wikipedia) | https://en.wikipedia.org/wiki/Sign_convention | wiki
  - Minkowski space (Wikipedia) | https://en.wikipedia.org/wiki/Minkowski_space | wiki
  - Levi-Civita symbol (Wikipedia) | https://en.wikipedia.org/wiki/Levi-Civita_symbol | wiki
  - Einstein notation (Wikipedia) | https://en.wikipedia.org/wiki/Einstein_notation | wiki
  - Mathlib: Matrix | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Matrix/Basic.html | mathlib
  - Peskin & Schroeder, Intro to QFT | https://doi.org/10.1201/9780429503559 | book
  - Weinberg, The Quantum Theory of Fields Vol. I | https://doi.org/10.1017/CBO9781139644167 | book
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Conventions

This file fixes global conventions used throughout PhysProof:

- **Metric signature** : (-, +, +, +) -- the "mostly-plus" or
  "particle-physics" convention.
- **Index conventions** : Greek letters mu, nu run over {0,1,2,3};
  Latin letters i, j run over spatial {1,2,3}.
- **Inner product** : Mathlib's `inner` is linear in the *first* slot
  (mathematicians' convention). Physics bra-ket notation <phi|psi> is
  linear in |psi> (second slot). We use Mathlib's convention and
  document the physics convention with comments.
- **Natural units** : Unless otherwise stated, formulas are written
  with hbar and c explicit. Use `NaturalUnits` instance to specialise.

## Main definitions

- `SpacetimeIndex` : `Fin 4` with `0` = time, `1,2,3` = space
- `SpatialIndex` : `Fin 3`
- `minkowskiMetric` : the (-,+,+,+) metric tensor as a bilinear form on R^4
- `lorentzInner` : the Lorentzian inner product on R^4
- `leviCivita4` : the totally antisymmetric 4D Levi-Civita symbol

## Connection to Yang-Mills

The metric signature choice (-,+,+,+) determines the sign of the
Yang-Mills action S[A] = (1/4g^2) integral Tr(F wedge *F). The Hodge
star and the trace over the Lie algebra both depend on the metric, so
a consistent convention is essential for the correct sign of the mass
gap and the positivity of the Hamiltonian.
-/

/- PLAIN
This file is like agreeing, before a group builds a model together, on which way is "up" and which way is "down" — a choice that doesn't change the building but must be made once so every later piece fits. It picks one of two standard ways physicists write **spacetime distances**: along the metric's diagonal the time direction's entry gets a single **minus** sign while the three space directions each get a **plus**, so that no two parts of the library accidentally measure with flipped rulers.
confidence: 86
breaks: The up/down picture understates that the choice is between two metric signatures and hides why the sign propagates into the Yang-Mills action and mass-shell signs.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="12" y="12" width="56" height="56" rx="3" stroke="var(--text2)"/>
  <circle cx="19" cy="19" r="8" stroke="var(--green)"/>
  <line x1="14" y1="19" x2="24" y2="19" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="28" y1="33" x2="38" y2="33" stroke="var(--text2)"/>
  <line x1="33" y1="28" x2="33" y2="38" stroke="var(--text2)"/>
  <line x1="42" y1="47" x2="52" y2="47" stroke="var(--text2)"/>
  <line x1="47" y1="42" x2="47" y2="52" stroke="var(--text2)"/>
  <line x1="56" y1="61" x2="66" y2="61" stroke="var(--text2)"/>
  <line x1="61" y1="56" x2="61" y2="66" stroke="var(--text2)"/>
</svg>
-/

import Mathlib.Analysis.CStarAlgebra.Module.Constructions
import Mathlib.Analysis.LocallyConvex.AbsConvexOpen
import Mathlib.Tactic

/- REFERENCES
TEXTBOOK: Peskin & Schroeder, An Introduction to Quantum Field Theory (1995)
  url: https://doi.org/10.1201/9780429503559
  doi: 10.1201/9780429503559
  cited_by: 359
  "Appendix: Conventions and Feynman Rules. Uses the (+,-,-,-) ('mostly-minus') signature; our choice of (-,+,+,+) requires sign awareness when translating. (Attribution corrected s797 — the 2026-08-06 audit found the P&S/Weinberg signature attributions exactly swapped.)"

TEXTBOOK: Weinberg, The Quantum Theory of Fields, Vol. I (1995)
  url: https://doi.org/10.1017/CBO9781139644167
  doi: 10.1017/CBO9781139644167
  "Chapter 2: Relativistic Quantum Mechanics. Uses the (-,+,+,+) ('mostly-plus') signature adopted here — Weinberg's eta = diag(-1,+1,+1,+1). (Attribution corrected s797.)"

TEXTBOOK: Misner, Thorne & Wheeler, Gravitation (1973)
  url: https://doi.org/10.1515/9781400889099
  doi: 10.1515/9781400889099
  "Section 2.4: Metric tensor and signature conventions. Discusses the two major conventions and their impact on signs throughout physics."
-/

/- NARRATIVE
This file formalizes the sign conventions and index machinery that every equation in
relativistic physics depends on, ensuring that a single consistent choice propagates
through all downstream definitions from the Wightman axioms to the Yang-Mills action. The
central object is the Minkowski metric tensor in the (-,+,+,+) "mostly-plus" or
"particle-physics" signature, following Peskin and Schroeder's conventions rather than
the (+,-,-,-) signature used by Weinberg and much of the general relativity literature;
the file documents this choice explicitly so that signs can be traced when translating
results between conventions. Built on Mathlib's matrix library, the metric is defined as
a diagonal matrix on Fin 4 with entries diag(-1,+1,+1,+1), and the file provides the
Lorentzian inner product, index raising and lowering operations, and a determinant-based
4D Levi-Civita symbol. The metric signature choice is not merely notational: it
determines the sign of the Yang-Mills action S[A] = (1/4g^2) integral Tr(F wedge *F), the
positivity of the Hamiltonian, and ultimately whether the mass gap is a positive or
negative quantity. In experimental terms, the (-,+,+,+) convention means timelike
four-momenta satisfy p^2 < 0, matching the convention where the invariant mass relation
reads p^2 = -m^2 rather than +m^2. This module is fully proved with zero sorries: the
three theorems establishing metric symmetry, the (1,3) signature, and the involution
property (eta squared equals the identity) are all closed by fin_cases and simp, making
this a clean, verified foundation on which the rest of the library builds.
-/

namespace PhysProof

/-! ### Convention: Natural Units

Throughout PhysProof, we work in natural units where ℏ = c = 1.
This is standard in QFT formalization (Reed & Simon, Streater-Wightman).
The `Units.lean` file provides the typed unit system for when explicit
units are needed (e.g., `Validation/` tests against experimental data). -/

/-! ### Convention: Inner Product

We use Mathlib's inner product convention, which is conjugate-linear
in the FIRST argument and linear in the SECOND:

  `@inner ℂ H _ x y = conj(x) · y`

This matches the mathematics convention (Reed & Simon) but differs
from the physics convention (Peskin & Schroeder) where `⟨φ|ψ⟩` is
linear in the second (ket) argument.

The bra-ket translation: `⟨φ|A|ψ⟩ = @inner ℂ H _ φ (A ψ)`.

Note: Mathlib's `inner` is `inner_product_space.inner` which is
sesquilinear: `inner (a • x) y = conj a * inner x y` and
`inner x (a • y) = a * inner x y`. -/

/-! ### Index types -/

/-- Spacetime indices μ, ν ∈ {0, 1, 2, 3}.
    Convention: 0 = time; 1, 2, 3 = spatial. -/
abbrev SpacetimeIndex := Fin 4

/-- Spatial indices i, j ∈ {1, 2, 3} embedded into SpacetimeIndex
    by the canonical inclusion Fin 3 → Fin 4. -/
abbrev SpatialIndex := Fin 3

/-! ### Minkowski metric -/

/-- The Minkowski metric tensor η_μν in the (−, +, +, +) signature.

    η = diag(−1, +1, +1, +1).

    This is a non-degenerate symmetric bilinear form on ℝ⁴ of
    signature (1, 3).  It is *not* an inner product in Mathlib's
    sense because it is not positive-definite. -/
def minkowskiMetric : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.diagonal (fun i =>
    if i = 0 then -1 else 1)

/-- The Minkowski metric is symmetric. -/
theorem minkowskiMetric_symm (μ ν : Fin 4) :
    minkowskiMetric μ ν = minkowskiMetric ν μ := by
  simp only [minkowskiMetric, Matrix.diagonal_apply]
  split <;> split <;> simp_all

/-- The signature of the Minkowski metric is (1, 3):
    one negative eigenvalue (time) and three positive (space). -/
theorem minkowskiMetric_signature :
    (minkowskiMetric 0 0 = -1) ∧
    (∀ i : Fin 3, minkowskiMetric i.succ i.succ = 1) := by
  constructor
  · simp [minkowskiMetric, Matrix.diagonal]
  · intro i
    simp [minkowskiMetric, Matrix.diagonal]

/-- The Lorentzian inner product on ℝ⁴:
    ⟪x, y⟫_L = −x₀y₀ + x₁y₁ + x₂y₂ + x₃y₃. -/
def lorentzInner (x y : Fin 4 → ℝ) : ℝ :=
  dotProduct (minkowskiMetric.mulVec x) y

/-- Raising and lowering indices via the metric.

    For a covariant tensor T_μ, the contravariant version is
    T^μ = η^{μν} T_ν where η^{μν} = (η_{μν})^{-1} = η_{μν}
    (the Minkowski metric is its own inverse). -/
def raiseIndex (T : Fin 4 → ℝ) : Fin 4 → ℝ :=
  minkowskiMetric.mulVec T

def lowerIndex (T : Fin 4 → ℝ) : Fin 4 → ℝ :=
  minkowskiMetric.mulVec T

/-- The Minkowski metric squares to the identity:
    η^{μρ} η_{ρν} = δ^μ_ν. -/
theorem minkowskiMetric_sq_eq_one :
    minkowskiMetric * minkowskiMetric = 1 := by
  ext i j
  simp only [minkowskiMetric, Matrix.mul_apply,
    Matrix.diagonal_apply, Matrix.one_apply]
  fin_cases i <;> fin_cases j <;> simp

/-! ### Levi-Civita symbol -/

/-- The totally antisymmetric Levi-Civita symbol ε_μνρσ in 4D.

    ε_{0123} = +1; sign changes under any transposition of indices.

    Defined as the determinant of the matrix whose rows are standard
    basis vectors e_μ, e_ν, e_ρ, e_σ. Gives +1 for even permutations
    of (0,1,2,3), −1 for odd, 0 if any indices repeat. -/
def leviCivita4 :
    Fin 4 → Fin 4 → Fin 4 → Fin 4 → ℝ :=
  fun μ ν ρ σ =>
    let row : Fin 4 → Fin 4 := ![μ, ν, ρ, σ]
    (Matrix.of fun (i : Fin 4) (j : Fin 4) =>
      if row i = j then (1 : ℝ) else 0).det

/-! ### Notation reminders (comments only, no macros yet) -/

/-
Convention notes for PhysProof contributors:

1.  INNER PRODUCT
    In all Lean code, ⟪x, y⟫ means Mathlib's `inner x y`, which is
    conjugate-linear in x (first arg) and linear in y (second arg).
    In physics docstrings we write ⟨φ|ψ⟩ (Dirac) which is linear in
    |ψ⟩; the translation is ⟪φ, ψ⟫ = ⟨φ|ψ⟩.

2.  METRIC SIGNATURE
    We use (−, +, +, +).  The alternative (+, −, −, −) appears in
    general-relativity literature; if you need it, apply an overall
    sign flip.

3.  LORENTZ INDICES
    Greek μ, ν ∈ {0,1,2,3}; Latin i,j ∈ {1,2,3}.
    Einstein summation is explicit via `Finset.sum` or matrix products.

4.  ℏ AND c
    Keep them explicit unless inside a `NaturalUnits` section.
-/

end PhysProof
