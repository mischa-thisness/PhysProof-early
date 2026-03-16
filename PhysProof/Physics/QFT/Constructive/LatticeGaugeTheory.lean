/- @dashboard
id: lattice
label: Lattice Gauge Theory
phase: 4
difficulty: hard
blocks: wilson
blockedBy:
desc: Regularize gauge theory on a discrete spacetime lattice; preserves gauge invariance exactly
relevance: The primary regularization scheme for non-perturbative Yang-Mills. Discretizing spacetime with spacing a provides a well-defined finite-dimensional approximation where the functional integral becomes an ordinary integral over compact group variables.
diffRationale: Requires a lattice structure with link variables in compact Lie group G, parallel transport via path-ordered products, gauge transformations at vertices, and Wilson loops.
ref: Wilson (1974)
url: https://en.wikipedia.org/wiki/Lattice_gauge_theory
links:
  - Lattice gauge theory (Wikipedia) | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Wilson loop (Wikipedia) | https://en.wikipedia.org/wiki/Wilson_loop | wiki
  - Kenneth G. Wilson (Wikipedia) | https://en.wikipedia.org/wiki/Kenneth_G._Wilson | wiki
  - Confinement (Wikipedia) | https://en.wikipedia.org/wiki/Color_confinement | wiki
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - CompactSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Compactness/Compact.html | mathlib
  - Haar measure (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/Haar/Basic.html | mathlib
---
# Lattice Gauge Theory

Lattice gauge theory is the primary non-perturbative approach to quantum
field theory. Introduced by Kenneth Wilson in 1974, the key insight is that
gauge theories can be discretized on a spacetime lattice while preserving
exact gauge invariance at every stage -- unlike most other regularizations
which break gauge symmetry and must restore it in the limit.

The continuous spacetime R^d is replaced by a finite lattice Lambda = Z_L^d.
The gauge field, which in the continuum is a Lie-algebra-valued 1-form A_mu(x),
becomes a group element U_{x,mu} in G assigned to each oriented link
(x, x + mu_hat). This is the parallel transporter along that link:
U_{x,mu} ~ exp(i a g A_mu(x)) where a is the lattice spacing.

The Wilson action is built from plaquettes -- elementary square faces of the
lattice. The plaquette variable U_p = U_{x,mu} U_{x+mu,nu} U_{x+nu,mu}^{-1}
U_{x,nu}^{-1} approximates the field strength, and the action
S_W = beta sum_p (1 - (1/N) Re Tr U_p) reproduces the continuum Yang-Mills
action S = (1/4g^2) integral |F|^2 as a -> 0.

Wilson's area law criterion: if <W(C)> ~ exp(-sigma * Area(C)) for large
loops C, the theory exhibits confinement with string tension sigma.

## Main definitions

* `LatticeSites` -- finite hypercubic lattice Lambda in Z^d
* `LatticeLinkVar` -- oriented link (site, direction)
* `GaugeConfig` -- assignment of group elements to links
* `Plaquette` -- elementary square face of the lattice
* `plaquetteVariable` -- ordered product U_p around a plaquette
* `wilsonAction` -- S_W = beta sum_p (1 - (1/N) Re Tr U_p)
* `wilsonLoop` -- Tr(product_{l in C} U_l) for a closed loop C
* `LatticeMassGap` -- spectral gap of the transfer matrix

## References

* Wilson, [Phys. Rev. D 10, 2445 (1974)](https://doi.org/10.1103/PhysRevD.10.2445)
* Creutz, *Quarks, Gluons and Lattices*
* Kogut, [Rev. Mod. Phys. 51, 659 (1979)](https://doi.org/10.1103/RevModPhys.51.659)
* [Montvay & Munster, *Quantum Fields on a Lattice*](https://doi.org/10.1017/CBO9780511470783)
-/

/- @dashboard
id: wilson
label: Wilson Action
phase: 4
difficulty: medium
blocks: transfer
blockedBy: lattice
desc: Wilson lattice action using path-ordered exponentials around plaquettes
relevance: The standard lattice discretization of Yang-Mills: S_W = beta sum (1 - (1/N) Re Tr U_p). Converges to the continuum Yang-Mills action as a -> 0.
diffRationale: A finite sum of traces of products of group elements. Medium from proving the correct classical limit.
ref: Wilson (1974), Phys. Rev. D 10
url: https://en.wikipedia.org/wiki/Wilson_loop
links:
  - Wilson loop (Wikipedia) | https://en.wikipedia.org/wiki/Wilson_loop | wiki
  - Lattice gauge theory (Wikipedia) | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
-/

/- @dashboard
id: lattice_gap
label: Lattice Mass Gap
phase: 4
difficulty: hard
blocks: continuum
blockedBy: transfer, corr_decay
milestone: true
desc: Mass gap on finite lattice: spectral gap of the transfer matrix
relevance: Proving a spectral gap for the transfer matrix on a finite lattice is a concrete stepping stone. Even on a finite lattice the Hilbert space is infinite-dimensional, so the gap is not automatic.
diffRationale: Requires cluster expansion methods (Glimm-Jaffe-Spencer) or Balaban's RG to control the gap uniformly in lattice volume.
ref: Balaban (1984-1989) series
url: https://en.wikipedia.org/wiki/Lattice_gauge_theory
links:
  - Lattice gauge theory (Wikipedia) | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Transfer matrix method (Wikipedia) | https://en.wikipedia.org/wiki/Transfer-matrix_method_(statistical_mechanics) | wiki
  - Cluster expansion (Wikipedia) | https://en.wikipedia.org/wiki/Cluster_expansion | wiki
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Spectrum (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/NormedSpace/Spectrum.html | mathlib
  - Bochner integral (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/Bochner/Basic.html | mathlib
-/

import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.Topology.Algebra.Group.Compact
import Mathlib.MeasureTheory.Integral.Bochner.Basic

noncomputable section

namespace PhysProof.Constructive

variable (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G]

/-- A finite hypercubic lattice Λ = {0, 1, ..., L-1}ᵈ in d dimensions. -/
def LatticeSites (d : ℕ) (L : ℕ) : Type := Fin L → Fin d → ℤ

/-- An oriented link on the lattice: a pair (site, direction). -/
structure LatticeLinkVar (d : ℕ) (L : ℕ) where
  site : Fin L → Fin d → ℤ
  direction : Fin d

/-- A lattice gauge configuration: assignment of group elements to links. -/
def GaugeConfig (d : ℕ) (L : ℕ) (G : Type*) := LatticeLinkVar d L → G

/-- A plaquette: the elementary square face bounded by 4 links
    in the μ-ν plane at site x. -/
structure Plaquette (d : ℕ) (L : ℕ) where
  site : Fin L → Fin d → ℤ
  dir1 : Fin d
  dir2 : Fin d
  distinct : dir1 ≠ dir2

/-- The plaquette variable: the ordered product of link variables
    around a plaquette U_p = U_{x,μ} U_{x+μ̂,ν} U_{x+ν̂,μ}⁻¹ U_{x,ν}⁻¹. -/
def plaquetteVariable {L : ℕ}
    (config : GaugeConfig d L G)
    (p : Plaquette d L) : G := by
  sorry
  -- SORRY STATUS: Product of 4 link variables around plaquette
  -- DIFFICULTY: easy
  -- STRATEGY: Direct product of link variables in the correct order:
  --   U_p = U_{x,mu} * U_{x+mu,nu} * U_{x+nu,mu}^{-1} * U_{x,nu}^{-1}
  -- REFERENCE: Wilson, Phys. Rev. D 10, 2445 (1974)

/-- The Wilson action for a lattice gauge theory with gauge group G.

    S_W[U] = β Σ_p (1 - (1/dim_rep) Re Tr(U_p))

    where β = 2N/g² is the inverse coupling, the sum is over all
    plaquettes p, and Tr is the trace in the fundamental representation. -/
def wilsonAction {L : ℕ}
    (β : ℝ)
    (tr : G → ℂ) -- trace in fundamental representation
    (dimRep : ℕ)
    (config : GaugeConfig d L G) : ℝ := by
  sorry
  -- SORRY STATUS: Wilson action functional
  -- DIFFICULTY: medium
  -- STRATEGY: Sum over all plaquettes of beta * (1 - (1/N) Re Tr(U_p)).
  --   Requires enumerating plaquettes and computing traces.
  -- REFERENCE: Wilson, Phys. Rev. D 10, 2445 (1974), Eq. (2)

/-- A gauge transformation on the lattice: assignment of group elements
    to lattice sites. Under a gauge transformation g, the link variable
    transforms as U_{x,μ} ↦ g(x) U_{x,μ} g(x+μ̂)⁻¹. -/
def GaugeTransformLattice (d : ℕ) (L : ℕ) (G : Type*) :=
  (Fin L → Fin d → ℤ) → G

/-- The Wilson action is gauge invariant:
    S_W[U^g] = S_W[U] for any gauge transformation g. -/
theorem wilsonAction_gauge_invariant {L : ℕ}
    (β : ℝ) (tr : G → ℂ) (dimRep : ℕ)
    (config config' : GaugeConfig d L G) (g : GaugeTransformLattice d L G)
    (hconfig' : ∀ ℓ : LatticeLinkVar d L,
      config' ℓ = g ℓ.site * config ℓ * (g (sorry : Fin L → Fin d → ℤ))⁻¹) :
    wilsonAction d G β tr dimRep config' = wilsonAction d G β tr dimRep config := by
  sorry
  -- SORRY STATUS: Gauge invariance of Wilson action
  -- DIFFICULTY: easy
  -- STRATEGY: Plaquette variable U_p transforms as g(x) U_p g(x)^{-1},
  --   so Tr(U_p) is invariant by cyclic property of trace.
  -- REFERENCE: Creutz, Quarks, Gluons and Lattices, Ch. 6

/-- The Wilson loop: trace of the path-ordered product of link
    variables around a closed loop C on the lattice.

    W(C) = Tr(∏_{ℓ ∈ C} U_ℓ)

    The area law ⟨W(C)⟩ ~ exp(-σ·Area(C)) signals confinement. -/
def wilsonLoop {L : ℕ}
    (tr : G → ℂ)
    (config : GaugeConfig d L G)
    (loop : List (LatticeLinkVar d L)) : ℂ := by
  sorry
  -- SORRY STATUS: Wilson loop observable
  -- DIFFICULTY: easy
  -- STRATEGY: Product of link variables along the loop, then trace:
  --   W(C) = Tr(product_{l in loop} config(l))
  -- REFERENCE: Wilson, Phys. Rev. D 10, 2445 (1974)

/-- The lattice mass gap: spectral gap of the transfer matrix.
    The mass gap on a lattice of spacing a is defined as
    Δ_lattice = -log(λ₁/λ₀) / a
    where λ₀, λ₁ are the two largest eigenvalues of the transfer matrix. -/
def LatticeMassGap {L : ℕ}
    (transferMatrix : sorry) -- from TransferMatrix.lean
    (a : ℝ) -- lattice spacing
    : ℝ := by
  sorry
  -- SORRY STATUS: Lattice mass gap from transfer matrix eigenvalues
  -- DIFFICULTY: hard
  -- STRATEGY: Define as -log(lambda_1/lambda_0)/a where lambda_0 > lambda_1 > 0
  --   are the two largest eigenvalues of the transfer matrix
  -- REFERENCE: Kogut, Rev. Mod. Phys. 51, 659 (1979)

end PhysProof.Constructive
