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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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

/- REFERENCES
PAPER: Wilson 1974
  url: https://doi.org/10.1103/PhysRevD.10.2445
  "Confinement of quarks — introduction of lattice gauge theory, Wilson action, and the area law criterion for confinement"

TEXTBOOK: Montvay & Munster, Quantum Fields on a Lattice
  url: https://doi.org/10.1017/CBO9780511470783
  "Ch. 3-5: lattice gauge theory foundations, plaquette action, Wilson loops, and gauge invariance"

TEXTBOOK: Creutz, Quarks, Gluons and Lattices
  "Ch. 4-6: lattice formulation, link variables, plaquettes, and the Wilson action"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View
  url: https://doi.org/10.1007/978-1-4612-4728-9
  "Ch. 18: lattice approximations to quantum field theories"

PAPER: Jaffe & Witten 2000
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  "Clay Millennium Prize — lattice gauge theory as the primary non-perturbative regularization for the mass gap problem"

PAPER: Kogut 1979
  url: https://doi.org/10.1103/RevModPhys.51.659
  "An introduction to lattice gauge theory and spin systems — comprehensive review of lattice methods"
-/

import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.Topology.Algebra.Group.Compact
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry

namespace PhysProof.Constructive

variable (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G]

/-- A finite hypercubic lattice Lambda = {0, 1, ..., L-1}^d in d dimensions.

Lattice sites are identified by their integer coordinates in each of the d
spatial directions. In lattice gauge theory, the continuous spacetime ℝ^d
is replaced by this discrete lattice, with the lattice spacing a providing
a UV cutoff. The gauge field lives on the links (edges) connecting
neighboring sites, not on the sites themselves.

Reference: Wilson, Phys. Rev. D 10 (1974); Montvay & Munster, Quantum
Fields on a Lattice, Ch. 3. -/
def LatticeSites (d : ℕ) (L : ℕ) : Type := Fin L → Fin d → ℤ

/-- An oriented link on the lattice: a pair (site, direction).

A link connects site x to site x + mu_hat, where mu_hat is the unit
vector in direction mu. The gauge field in lattice gauge theory is
represented by group elements U_{x,mu} in G assigned to each link,
approximating the continuum parallel transporter
U_{x,mu} ~ P exp(i g integral_x^{x+a mu_hat} A_mu dx^mu) ~ exp(i a g A_mu(x)).

Reference: Wilson, Phys. Rev. D 10 (1974). -/
structure LatticeLinkVar (d : ℕ) (L : ℕ) where
  site : Fin L → Fin d → ℤ
  direction : Fin d

/-- A lattice gauge configuration: an assignment of group elements to links.

A gauge configuration is a function that assigns to each oriented link
(x, mu) an element U_{x,mu} of the compact gauge group G. This is the
fundamental dynamical variable of lattice gauge theory, replacing the
continuum gauge connection A_mu(x). The space of all configurations,
equipped with the product Haar measure, is the domain of the lattice
functional integral (partition function).

Reference: Montvay & Munster, Quantum Fields on a Lattice, Ch. 3. -/
def GaugeConfig (d : ℕ) (L : ℕ) (G : Type*) := LatticeLinkVar d L → G

/-- A plaquette: the elementary square face bounded by 4 links in the
mu-nu plane at base site x.

The plaquette is the smallest closed loop on the lattice, tracing the
path x -> x+mu_hat -> x+mu_hat+nu_hat -> x+nu_hat -> x. The plaquette
variable (ordered product of link variables around this loop) approximates
the continuum field strength: U_p ~ 1 + i a^2 g F_{mu nu}(x) + O(a^3).
The Wilson action is built as a sum over all plaquettes.

Reference: Wilson, Phys. Rev. D 10 (1974). -/
structure Plaquette (d : ℕ) (L : ℕ) where
  site : Fin L → Fin d → ℤ
  dir1 : Fin d
  dir2 : Fin d
  distinct : dir1 ≠ dir2

/-- The plaquette variable: the ordered product of link variables around
a plaquette.

U_p = U_{x,mu} * U_{x+mu_hat,nu} * U_{x+nu_hat,mu}^{-1} * U_{x,nu}^{-1}

This is the lattice analogue of the holonomy (Wilson loop) around the
smallest possible closed path. For the continuum limit, expanding
U_{x,mu} ~ exp(i a g A_mu(x)) gives U_p ~ 1 + i a^2 g F_{mu nu} + O(a^3),
so (1 - Re Tr U_p / N) ~ a^4 g^2 Tr(F_{mu nu}^2) / 2N, recovering the
Yang-Mills action density.

Under a gauge transformation g, the plaquette variable transforms by
conjugation: U_p -> g(x) U_p g(x)^{-1}, so Tr(U_p) is gauge-invariant.

Reference: Wilson, Phys. Rev. D 10 (1974);
Montvay & Munster, Quantum Fields on a Lattice, Ch. 3.2. -/
def plaquetteVariable {L : ℕ}
    (config : GaugeConfig d L G)
    (p : Plaquette d L) : G :=
  let shift (s : Fin L → Fin d → ℤ) (dir : Fin d) : Fin L → Fin d → ℤ :=
    fun l dim => s l dim + if dim = dir then 1 else 0
  config ⟨p.site, p.dir1⟩ *
    config ⟨shift p.site p.dir1, p.dir2⟩ *
    (config ⟨shift p.site p.dir2, p.dir1⟩)⁻¹ *
    (config ⟨p.site, p.dir2⟩)⁻¹

/-- The Wilson action for a lattice gauge theory with gauge group G.

    S_W[U] = β Σ_p (1 - (1/dim_rep) Re Tr(U_p))

    where β = 2N/g² is the inverse coupling, the sum is over all
    plaquettes p, and Tr is the trace in the fundamental representation.

    The plaquette set is passed explicitly since our lattice site type
    uses ℤ coordinates (not necessarily finite without periodic identification). -/
noncomputable def wilsonAction {L : ℕ}
    (β : ℝ)
    (tr : G → ℂ) -- trace in fundamental representation
    (dimRep : ℕ)
    (plaquettes : Finset (Plaquette d L))
    (config : GaugeConfig d L G) : ℝ :=
  β * ∑ p ∈ plaquettes,
    (1 - (1 / (dimRep : ℝ)) * (tr (plaquetteVariable d G config p)).re)

/-- A gauge transformation on the lattice: an assignment of group elements
to lattice sites.

Under a gauge transformation g : sites -> G, each link variable transforms as
U_{x,mu} |-> g(x) U_{x,mu} g(x + mu_hat)^{-1}. This is the lattice analogue
of the continuum gauge transformation A_mu |-> g A_mu g^{-1} - (d_mu g) g^{-1}.
Crucially, lattice gauge invariance is exact (not approximate) at every
lattice spacing -- this is Wilson's key insight and the reason lattice gauge
theory is the preferred non-perturbative regularization.

Reference: Wilson, Phys. Rev. D 10 (1974). -/
def GaugeTransformLattice (d : ℕ) (L : ℕ) (G : Type*) :=
  (Fin L → Fin d → ℤ) → G

/-- The plaquette variable transforms by conjugation under gauge transformations:
U_p^g = g(x) U_p g(x)^{-1} where x is the base site of the plaquette.

This is the key algebraic fact underlying gauge invariance of the Wilson
action. The proof uses the telescoping property: in the product of
gauge-transformed links around the plaquette, adjacent factors g(y)^{-1}
and g(y) cancel at each intermediate vertex, leaving only the conjugation
by g at the base site.

Reference: Montvay & Munster, Quantum Fields on a Lattice, Prop. 3.1. -/
theorem plaquetteVariable_gauge_transform {L : ℕ}
    (config config' : GaugeConfig d L G) (g : GaugeTransformLattice d L G)
    (hconfig' : ∀ ℓ : LatticeLinkVar d L,
      config' ℓ = g ℓ.site * config ℓ *
        (g (fun l dim => ℓ.site l dim + if dim = ℓ.direction then 1 else 0))⁻¹)
    (p : Plaquette d L) :
    plaquetteVariable d G config' p = g p.site * plaquetteVariable d G config p * (g p.site)⁻¹ := by
  -- Expand plaquetteVariable definition on both sides
  simp only [plaquetteVariable]
  -- Substitute gauge-transformed links using hconfig'
  simp only [hconfig']
  -- The key insight: the double-shifted sites commute:
  -- shift (shift s μ) ν = shift (shift s ν) μ
  -- This is needed because the plaquette goes around a square, and
  -- the corner diagonally opposite can be reached via either path.
  have hshift_comm :
    (fun l dim => (fun l' dim' => p.site l' dim' + if dim' = p.dir1 then 1 else 0) l dim +
      if dim = p.dir2 then 1 else 0) =
    (fun l dim => (fun l' dim' => p.site l' dim' + if dim' = p.dir2 then 1 else 0) l dim +
      if dim = p.dir1 then 1 else 0) := by
    ext l dim
    ring
  -- Expand inverses of products: (a * b * c)⁻¹ = c⁻¹ * b⁻¹ * a⁻¹
  simp only [mul_inv_rev, inv_inv]
  -- Use shift commutativity to align the diagonal corner terms
  rw [hshift_comm]
  -- Now the telescoping cancellations of g⁻¹g pairs are pure group algebra
  group

/-- The Wilson action is gauge invariant:
    S_W[U^g] = S_W[U] for any gauge transformation g.

    This follows from the fact that the plaquette variable transforms by
    conjugation U_p ↦ g(x) U_p g(x)⁻¹, and the trace is conjugation-invariant:
    Tr(g U_p g⁻¹) = Tr(U_p). -/
theorem wilsonAction_gauge_invariant {L : ℕ}
    (β : ℝ) (tr : G → ℂ) (dimRep : ℕ)
    (plaquettes : Finset (Plaquette d L))
    (config config' : GaugeConfig d L G) (g : GaugeTransformLattice d L G)
    (hconfig' : ∀ ℓ : LatticeLinkVar d L,
      config' ℓ = g ℓ.site * config ℓ *
        (g (fun l dim => ℓ.site l dim + if dim = ℓ.direction then 1 else 0))⁻¹)
    (htr_conj : ∀ (a b : G), tr (a * b * a⁻¹) = tr b) :
    wilsonAction d G β tr dimRep plaquettes config' =
      wilsonAction d G β tr dimRep plaquettes config := by
  unfold wilsonAction
  congr 1
  apply Finset.sum_congr rfl
  intro p _
  congr 1
  congr 1
  have h := plaquetteVariable_gauge_transform d G config config' g hconfig' p
  rw [h, htr_conj]

/-- The Wilson loop: trace of the path-ordered product of link
    variables around a closed loop C on the lattice.

    W(C) = Tr(∏_{ℓ ∈ C} U_ℓ)

    The area law ⟨W(C)⟩ ~ exp(-σ·Area(C)) signals confinement. -/
def wilsonLoop {L : ℕ}
    (tr : G → ℂ)
    (config : GaugeConfig d L G)
    (loop : List (LatticeLinkVar d L)) : ℂ :=
  tr (loop.foldl (fun acc l => acc * config l) 1)

/-- The lattice mass gap: spectral gap of the transfer matrix.

    The mass gap on a lattice of spacing a is defined as
    Δ_lattice = -log(λ₁/λ₀) / a
    where λ₀ > λ₁ > 0 are the two largest eigenvalues of the transfer matrix T.

    Since T eigenvalues satisfy λ_n = exp(-E_n · a), the energy gap is
    E₁ - E₀ = -log(λ₁/λ₀)/a. We parametrize by the eigenvalues directly
    until the transfer matrix construction (TransferMatrix.lean) provides them.

    ## Physics context
    - For pure Yang-Mills with gauge group SU(N), establishing λ₁/λ₀ < 1
      uniformly in lattice volume is a key step toward the mass gap.
    - The ratio λ₁/λ₀ controls the exponential decay of correlations:
      ⟨O(t) O(0)⟩ ~ (λ₁/λ₀)^t for large t. -/
noncomputable def LatticeMassGap
    (ev₀ ev₁ : ℝ) -- two largest eigenvalues of the transfer matrix (λ₀ > λ₁ > 0)
    (a : ℝ) -- lattice spacing
    : ℝ :=
  -Real.log (ev₁ / ev₀) / a

/-- The plaquette variable of the trivial (identity) configuration is 1.

When all link variables are set to the identity element of G, the
ordered product around any plaquette is 1 * 1 * 1⁻¹ * 1⁻¹ = 1.
This corresponds to the zero field-strength configuration (pure gauge
or flat connection). -/
theorem plaquetteVariable_trivialConfig {L : ℕ}
    (p : Plaquette d L) :
    plaquetteVariable d G (fun _ => (1 : G)) p = 1 := by
  simp [plaquetteVariable]

/-- The Wilson action of the trivial (identity) configuration is zero
(assuming the trace is normalized so that tr(1) = dimRep).

The trivial configuration has all plaquette variables equal to 1,
so each summand is β(1 - (1/N) Re Tr(1)) = β(1 - 1) = 0.
This is the vacuum configuration -- the absolute minimum of the Wilson action. -/
theorem wilsonAction_trivialConfig {L : ℕ}
    (β : ℝ) (tr : G → ℂ) (dimRep : ℕ) (hdim : 0 < dimRep)
    (plaquettes : Finset (Plaquette d L))
    (htr_id : tr 1 = (dimRep : ℂ)) :
    wilsonAction d G β tr dimRep plaquettes (fun _ => (1 : G)) = 0 := by
  simp only [wilsonAction, plaquetteVariable_trivialConfig, htr_id]
  have hdimR : (dimRep : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  simp [hdimR]

/-- The Wilson loop of an empty path is the trace of the identity.

The empty loop product is the identity group element (the fold of an
empty list starting from 1). This is the base case for inductive
Wilson loop computations. -/
theorem wilsonLoop_nil {L : ℕ}
    (tr : G → ℂ) (config : GaugeConfig d L G) :
    wilsonLoop d G tr config [] = tr 1 := by
  simp [wilsonLoop]

/-- The Wilson loop of a single-link path is the trace of that link variable.

For a path consisting of a single link ℓ, the Wilson loop is
W = Tr(U_ℓ). This is the simplest nontrivial Wilson loop. -/
theorem wilsonLoop_singleton {L : ℕ}
    (tr : G → ℂ) (config : GaugeConfig d L G)
    (ℓ : LatticeLinkVar d L) :
    wilsonLoop d G tr config [ℓ] = tr (config ℓ) := by
  simp [wilsonLoop]

/-- The lattice mass gap is positive when the eigenvalue ratio λ₁/λ₀ < 1
and the lattice spacing is positive.

Since λ₁ < λ₀ implies λ₁/λ₀ < 1, we have log(λ₁/λ₀) < 0, so
-log(λ₁/λ₀)/a > 0. This is the finite-lattice statement that the
transfer matrix has a gap. -/
theorem latticeMassGap_pos
    (ev₀ ev₁ a : ℝ) (hev₀ : 0 < ev₀) (hev₁ : 0 < ev₁)
    (ha : 0 < a) (hratio : ev₁ < ev₀) :
    0 < LatticeMassGap ev₀ ev₁ a := by
  unfold LatticeMassGap
  rw [neg_div, neg_pos]
  apply div_neg_of_neg_of_pos
  · exact Real.log_neg (by positivity) ((div_lt_one hev₀).mpr hratio)
  · exact ha

/-- Scaling the Wilson action by a constant factor scales the coupling.

S_W[U; α·β] = α · S_W[U; β]. This linearity in β is used when relating
the coupling to the temperature in statistical-mechanical analogies. -/
theorem wilsonAction_scale {L : ℕ}
    (α β : ℝ) (tr : G → ℂ) (dimRep : ℕ)
    (plaquettes : Finset (Plaquette d L))
    (config : GaugeConfig d L G) :
    wilsonAction d G (α * β) tr dimRep plaquettes config =
      α * wilsonAction d G β tr dimRep plaquettes config := by
  simp [wilsonAction, mul_assoc]

/-- The Wilson action with β = 0 vanishes, regardless of configuration.

At zero coupling (β = 0 corresponds to g → ∞, i.e., strong coupling),
all configurations contribute equally to the partition function. -/
theorem wilsonAction_zero_coupling {L : ℕ}
    (tr : G → ℂ) (dimRep : ℕ)
    (plaquettes : Finset (Plaquette d L))
    (config : GaugeConfig d L G) :
    wilsonAction d G 0 tr dimRep plaquettes config = 0 := by
  simp [wilsonAction]

/-- The Wilson loop of a concatenated path factors through the trace.

For paths γ₁ and γ₂, the fold of their concatenation equals the
fold of γ₂ starting from the fold of γ₁. This is the basic
multiplicativity property of path-ordered products. -/
theorem wilsonLoop_foldl_append {L : ℕ}
    (config : GaugeConfig d L G)
    (γ₁ γ₂ : List (LatticeLinkVar d L)) :
    (γ₁ ++ γ₂).foldl (fun acc l => acc * config l) (1 : G) =
      γ₂.foldl (fun acc l => acc * config l)
        (γ₁.foldl (fun acc l => acc * config l) 1) := by
  rw [List.foldl_append]

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Constructive
assert_no_sorry LatticeMassGap
assert_no_sorry plaquetteVariable
assert_no_sorry plaquetteVariable_gauge_transform
assert_no_sorry wilsonAction
assert_no_sorry wilsonAction_gauge_invariant
assert_no_sorry wilsonLoop
end PhysProof.Constructive
-- ============================================================
