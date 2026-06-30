/- @dashboard
id: schwartz
label: Schwartz Space
phase: 1
difficulty: medium
blocks: tempered_dist
blockedBy:
desc: Rapidly decreasing smooth functions; natural domain for Fourier transforms
relevance: Schwartz space S(R^n) is the test function space for tempered distributions. Quantum fields in the Wightman axioms are operator-valued tempered distributions taking Schwartz functions as inputs.
diffRationale: 0 sorrys. Mathlib ALREADY HAS SchwartzSpace with seminorms and locally convex topology. This file provides thin type aliases and density results on existing foundations.
ref: Rudin, Functional Analysis Ch. 7
url: https://en.wikipedia.org/wiki/Schwartz_space
links:
  - Schwartz space (Wikipedia) | https://en.wikipedia.org/wiki/Schwartz_space | wiki
  - Schwartz space (nLab) | https://ncatlab.org/nlab/show/Schwartz+space | nlab
  - Mathlib: SchwartzMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Basic.html | mathlib
  - Mathlib: SchwartzMap.Deriv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Deriv.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Hormander, Analysis of Linear PDOs | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Rudin, Functional Analysis | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Distribution (mathematics) (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics) | wiki
  - Doll 2025: Formalizing Schwartz Functions and Tempered Distributions | https://arxiv.org/abs/2510.24060 | paper
  - Bahouri-Fermanian-Gallagher: Tempered distributions and Fourier transform on the Heisenberg group | https://www.numdam.org/articles/10.5802/ahl.1/ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Schwartz Space Utilities for Physics

This file provides convenience definitions around Mathlib's `SchwartzMap`
for use in quantum field theory. The key definition is `SchwartzSpace n`
for the Schwartz space on ℝⁿ, and `SchwartzSpaceC` for complex-valued
Schwartz functions needed in the Wightman axioms.

## Main definitions

* `PhysProof.SchwartzSpace` -- S(ℝⁿ) as a type alias for `SchwartzMap`
* `PhysProof.SchwartzSpaceC` -- S(ℝⁿ, ℂ), complex-valued Schwartz functions
* `PhysProof.schwartzSpace_denseRange_toLp` -- Schwartz functions are dense in Lp

## Connection to Yang-Mills

The Schwartz space is the first link in the chain:
  S(ℝ⁴) --> tempered distributions S'(ℝ⁴) --> operator-valued distributions
  --> Wightman axioms --> Yang-Mills existence and mass gap.
Every quantum field in the Wightman framework is tested against Schwartz
functions, making S(ℝ⁴) the universal test function space for QFT.
-/

/- PLAIN
Think of Schwartz functions as a collection of perfectly smooth, gently fading bumps — shapes that taper off so quickly toward the edges that they essentially vanish at infinity. This file proves the simplest housekeeping fact about that collection: if you **add** two such fading bumps together, you always get another fading bump back (shown in green), and the addition behaves as tidily as ordinary arithmetic — order doesn't matter, there's a "zero," and every bump has an opposite.
confidence: 74
breaks: The drawing shows only closure under addition; it omits the defining faster-than-any-polynomial decay of all derivatives, and the file's actual central result is density in Lp, not the additive-group fact pictured.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="4" y1="44" x2="22" y2="44" stroke="var(--text2)"/>
  <path d="M4 44 C8 44 9 26 13 26 C17 26 18 44 22 44" stroke="var(--text2)"/>
  <line x1="25" y1="38" x2="31" y2="38" stroke="var(--text2)"/>
  <line x1="28" y1="35" x2="28" y2="41" stroke="var(--text2)"/>
  <line x1="34" y1="44" x2="52" y2="44" stroke="var(--text2)"/>
  <path d="M34 44 C38 44 39 26 43 26 C47 26 48 44 52 44" stroke="var(--text2)"/>
  <line x1="56" y1="36" x2="62" y2="36" stroke="var(--text2)"/>
  <line x1="56" y1="41" x2="62" y2="41" stroke="var(--text2)"/>
  <line x1="62" y1="46" x2="78" y2="46" stroke="var(--green)"/>
  <path d="M62 46 C66 46 67 22 70 22 C73 22 74 46 78 46" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Rudin, Functional Analysis (2nd ed.), McGraw-Hill 1991
  url: https://doi.org/10.1017/s002555720005333x
  doi: 10.1017/s002555720005333x
  "Ch. 7: Schwartz space S(R^n), seminorm topology, density in L^p, Fourier transform as automorphism of S"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. V.3: Schwartz space and tempered distributions; density of S in L^p"

TEXTBOOK: Hormander, The Analysis of Linear Partial Differential Operators I (2nd ed.), Springer 1990
  url: https://doi.org/10.1007/978-3-642-61497-2
  doi: 10.2307/2323245
  cited_by: 1
  "Ch. 7: Schwartz space, seminorms, and the locally convex topology"

PAPER: Schwartz, Theorie des distributions, Hermann 1950-1951
  url: https://doi.org/10.1515/9783110948325.59
  doi: 10.1515/9783110948325.59
  cited_by: 1
  "Original systematic development of distribution theory and the Schwartz space"

PAPER: [Reed & Simon Vol. I, Thm V.13](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes the Schwartz space of rapidly decreasing smooth functions, the
mathematical arena where quantum field theory begins: every quantum field in the standard
Wightman framework acts on Schwartz functions as its test inputs, so getting this space
right is a prerequisite for everything downstream. The formalization follows the standard
treatment in Rudin's Functional Analysis (Ch. 7) and Reed and Simon Vol. I (Ch. V.3),
defining both real-valued S(R^n) and complex-valued S(R^n, C) variants as thin type
aliases over Mathlib's existing SchwartzMap infrastructure, then inheriting the locally
convex topology generated by the Schwartz seminorms p_{k,alpha}(f) = sup_x (1 + |x|)^k
|D^alpha f(x)| along with the additive group and module structures. The central result,
schwartzSpace_denseRange_toLp, establishes that Schwartz functions are dense in L^p(R^n)
for 1 <= p < infinity, which follows in one line from Mathlib's denseRange_toLpCLM; this
density is physically essential because it guarantees that the L^2 Hilbert space of
quantum mechanics can be approximated arbitrarily well by the smooth, well-behaved test
functions on which distributions act. In experimental terms, Schwartz space captures the
idealization that physical test configurations (detector response profiles, source
distributions) are smooth and decay faster than any polynomial, a condition amply
satisfied by realistic laboratory setups. The file is fully proved with zero open sorries
and passes assert_no_sorry regression guards, making it a clean foundation for the
tempered distribution and Wightman axiom modules that depend on it.
-/

namespace PhysProof

/-- The Schwartz space S(ℝⁿ) of rapidly decreasing smooth functions.
    This is a type alias for Mathlib's `SchwartzMap`. -/
abbrev SchwartzSpace (n : ℕ) : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin n)) ℝ

-- gemini-suggest: since Wightman QFT and operator-valued distributions typically require complex-valued test functions for Fourier analysis, consider making `SchwartzSpaceC` the primary type or providing more seamless conversions between the real and complex versions.
-- STATUS: ACCEPTED — correct for Wightman QFT.

/-- The complex-valued Schwartz space S(ℝⁿ, ℂ). -/
abbrev SchwartzSpaceC (n : ℕ) : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin n)) ℂ

/-- Schwartz functions on ℝⁿ form a topological space.

The topology is the locally convex topology generated by the Schwartz
seminorms p_{k,α}(f) = sup_x (1 + |x|)^k |D^α f(x)|. A sequence fₙ → f
in this topology iff all derivatives converge uniformly with polynomial
weights. This is strictly finer than any single Lp topology.

This instance is inherited from Mathlib's `SchwartzMap` topology. -/
noncomputable instance (n : ℕ) : TopologicalSpace (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions on ℝⁿ form an additive commutative group.

Pointwise addition and negation preserve rapid decrease and smoothness,
so S(ℝⁿ) is closed under these operations. This instance is inherited
from Mathlib's `SchwartzMap`. -/
noncomputable instance (n : ℕ) : AddCommGroup (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions on ℝⁿ form a module over ℝ.

Scalar multiplication (c * f)(x) = c * f(x) preserves rapid decrease and
smoothness. Combined with the additive group structure, this makes S(ℝⁿ)
a real topological vector space. This instance is inherited from Mathlib's
`SchwartzMap`. -/
noncomputable instance (n : ℕ) : Module ℝ (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions are dense in Lp(ℝⁿ) for 1 ≤ p < ∞.
    In particular, this covers L²(ℝⁿ) (p = 2), which is fundamental
    for defining tempered distributions as the dual of Schwartz space. -/
theorem schwartzSpace_denseRange_toLp (n : ℕ)
    {p : ENNReal} (hp : p ≠ ⊤) [Fact (1 ≤ p)] :
    DenseRange (SchwartzMap.toLpCLM ℝ ℝ p
      (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin n)))) :=
  SchwartzMap.denseRange_toLpCLM hp

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry schwartzSpace_denseRange_toLp
end PhysProof
-- ============================================================
