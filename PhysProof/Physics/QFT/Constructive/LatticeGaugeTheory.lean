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

/- PLAIN
Picture spacetime as a wire mesh of tiny squares, with a little adjustable dial on every edge. Walk the four edges around one square **in order** and combine the dials to read the field strength there; the **Wilson action** adds up how far each square sits from 'perfectly untwisted.' The file proves that re-labeling every corner of the mesh (a gauge change) leaves all these square-readings untouched — that is the solid green square, with arrows marking the ordered walk. Watching how the readings shrink as the loops grow tests whether quarks are permanently trapped, while the true mass-gap reading (the dashed amber square) is set up here but deferred to the transfer-matrix step.
confidence: 72
breaks: Edge dials look independent, but the link elements do not commute — the order of the four-edge walk genuinely matters (the arrows only hint at it); the area-law confinement test is described in words, not drawn.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="14" x2="14" y2="66" stroke="var(--text2)"/>
  <line x1="40" y1="14" x2="40" y2="66" stroke="var(--text2)"/>
  <line x1="66" y1="14" x2="66" y2="66" stroke="var(--text2)"/>
  <line x1="14" y1="14" x2="66" y2="14" stroke="var(--text2)"/>
  <line x1="14" y1="40" x2="66" y2="40" stroke="var(--text2)"/>
  <line x1="14" y1="66" x2="66" y2="66" stroke="var(--text2)"/>
  <rect x="14" y="14" width="26" height="26" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="30,11.4 34,14 30,16.6" stroke="var(--green)"/>
  <polyline points="37.4,30 40,34 42.6,30" stroke="var(--green)"/>
  <circle cx="27" cy="14" r="2.3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="27" r="2.3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="27" cy="40" r="2.3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="14" cy="27" r="2.3" fill="var(--green)" stroke="var(--green)"/>
  <rect x="40" y="40" width="26" height="26" stroke="var(--amber)" stroke-width="1.6" stroke-dasharray="3 3"/>
</svg>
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
PAPER: Wilson 1974, "Confinement of Quarks", Phys. Rev. D 10, 2445
  url: https://doi.org/10.1103/PhysRevD.10.2445
  doi: 10.1103/PhysRevD.10.2445
  open_access: https://doi.org/10.1093/mnras/stu2572
  "Confinement of quarks — introduction of lattice gauge theory, Wilson action, and the area law criterion for confinement"

TEXTBOOK: Montvay & Munster, Quantum Fields on a Lattice
  url: https://doi.org/10.1017/CBO9780511470783
  doi: 10.1017/cbo9780511470783
  cited_by: 448
  "Ch. 3-5: lattice gauge theory foundations, plaquette action, Wilson loops, and gauge invariance"

TEXTBOOK: Creutz, Quarks, Gluons and Lattices
  url: https://doi.org/10.1017/9781009290395
  doi: 10.1017/9781009290395
  cited_by: 13
  "Ch. 4-6: lattice formulation, link variables, plaquettes, and the Wilson action"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1063/1.2914804
  cited_by: 1
  "Ch. 18: lattice approximations to quantum field theories"

PAPER: Jaffe & Witten 2000
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  doi: 10.1142/9789814350198_0018
  "Clay Millennium Prize — lattice gauge theory as the primary non-perturbative regularization for the mass gap problem"

PAPER: Kogut 1979
  url: https://doi.org/10.1103/RevModPhys.51.659
  "An introduction to lattice gauge theory and spin systems — comprehensive review of lattice methods"

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Wilson (1974), Eq. (2)](https://scholar.google.com/scholar?q=Wilson%20%281974%29%2C%20Eq.%20%282%29)
  url: https://scholar.google.com/scholar?q=Wilson%20%281974%29%2C%20Eq.%20%282%29

PAPER: Wilson (1974), standard lattice gauge theory textbooks
  url: https://doi.org/10.1007/978-1-4684-7571-5_20
  doi: 10.1007/978-1-4684-7571-5_20
  abstract: The main focus of this talk is an anecdotal account of the history underlying my 1974 article entitled 'Confinement of Quarks.' In preparing this talk, I will draw on a historical interview conducted by the project for History of Recent Science an...
  cited_by: 87

PAPER: [Creutz, Quarks Gluons and Lattices, Ch. 6](https://doi.org/10.1017/CBO9780511564048)
  url: https://doi.org/10.1017/CBO9780511564048
  doi: 10.1017/CBO9780511564048

PAPER: [Kogut, Rev. Mod. Phys. 51, 659 (1979)](https://scholar.google.com/scholar?q=Kogut%2C%20Rev.%20Mod.%20Phys.%2051%2C%20659%20%281979%29)
  url: https://scholar.google.com/scholar?q=Kogut%2C%20Rev.%20Mod.%20Phys.%2051%2C%20659%20%281979%29
  doi: 10.1103/revmodphys.51.659
  cited_by: 1703

PAPER: Creutz, Quarks, Gluons and Lattices (1983), Ch. 5
  url: https://doi.org/10.1017/9781009290395
  doi: 10.1017/9781009290395
  cited_by: 13
-/

/- NARRATIVE
This file formalizes lattice gauge theory -- the framework physicists actually use to
compute the strong nuclear force from first principles, and the starting point for any
rigorous approach to the Yang-Mills mass gap Millennium Prize problem. Following Wilson's
1974 construction, the formalization builds the complete lattice scaffolding: sites on a
hypercubic lattice, oriented link variables valued in a compact gauge group G, plaquette
variables as ordered products around elementary square faces, and the Wilson action as a
sum over plaquettes of trace deficits from the identity, all parametrized over arbitrary
dimension d and group G as in Montvay and Munster's textbook treatment. The central
result is a fully mechanized proof that the Wilson action is gauge invariant -- the
telescoping cancellation where intermediate group elements annihilate pairwise around the
plaquette, leaving only conjugation at the base site, is carried out by Lean's group
tactic after establishing that lattice shifts in orthogonal directions commute. Beyond
the action, the file formalizes three confinement diagnostics: the Polyakov loop
(deconfinement order parameter), the Creutz ratio, and the string tension, with proved
theorems showing that area-law Wilson loops yield positive Creutz ratio (confinement)
while perimeter-law loops yield zero (deconfinement) -- the algebraic identities
underlying how lattice Monte Carlo practitioners extract the string tension from
numerical simulations of QCD. All seven previously sorry'd declarations are now fully
proved, making this module completely sorry-free; the remaining task is connecting these
finite-lattice structures to the transfer matrix formalism and ultimately to the
continuum limit where the mass gap must survive the removal of the lattice cutoff.
-/

import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Basic
import Mathlib.Topology.Algebra.Group.Compact
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Linter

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

/-- **Inhabitation guard (session 905).** The link at the origin pointing in
    direction `0` — a genuine lattice link, not a degenerate one: the structure
    carries only the combinatorial label (site, direction), so there is no
    field content here to be zero or constant; the gauge field lives in
    `GaugeConfig`, not in the link. What the witness does NOT carry: any
    statement about the link's group element, and any inhabitation at `d = 0`
    (the hypothesis `0 < d` is necessary — see `latticeLinkVar_isEmpty_zero`).
    This lifts the anonymous `{ site := …, direction := temporalDir }`
    constructor that `polyakovLoop` builds under a `temporalDir : Fin d`
    binder into a named producer the witness census can see; `plaquetteVariable`
    also builds anonymous links `⟨p.site, p.dir1⟩`, but only from a `Plaquette`. -/
def trivialLatticeLinkVar (d L : ℕ) (hd : 0 < d) : LatticeLinkVar d L where
  site := fun _ _ => 0
  direction := ⟨0, hd⟩

theorem latticeLinkVar_nonempty (d L : ℕ) (hd : 0 < d) :
    Nonempty (LatticeLinkVar d L) :=
  ⟨trivialLatticeLinkVar d L hd⟩

assert_no_sorry latticeLinkVar_nonempty
assert_pure_kernel latticeLinkVar_nonempty

/-- The boundary of the witness: in zero dimensions there are no directions,
    so there are no links. Every theorem quantifying over `LatticeLinkVar 0 L`
    is vacuous — the witness above needs `0 < d` and this lemma says why. -/
theorem latticeLinkVar_isEmpty_zero (L : ℕ) : IsEmpty (LatticeLinkVar 0 L) :=
  ⟨fun ℓ => ℓ.direction.elim0⟩

assert_no_sorry latticeLinkVar_isEmpty_zero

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

/-- **Inhabitation guard (session 905).** The plaquette at the origin in the
    `0`–`1` plane — a genuine elementary face, not a degenerate one: the only
    Prop field is `distinct`, and `0 ≠ 1` in `Fin d` is discharged by an honest
    value comparison, not vacuously. The structure carries only the
    combinatorial label (base site, two directions); the field strength
    `U_p` is `plaquetteVariable` of a `GaugeConfig`, which this witness says
    nothing about. The hypothesis `2 ≤ d` is necessary — a plaquette needs two
    distinct directions, and `plaquette_isEmpty_of_le_one` records that the
    structure is empty below that. No anonymous `Plaquette` constructor existed
    anywhere in the tree before this def; every consumer took `p : Plaquette`
    or `Finset (Plaquette d L)` as a binder. -/
def trivialPlaquette (d L : ℕ) (hd : 2 ≤ d) : Plaquette d L where
  site := fun _ _ => 0
  dir1 := ⟨0, Nat.lt_of_lt_of_le Nat.zero_lt_two hd⟩
  dir2 := ⟨1, hd⟩
  distinct := fun h => Nat.zero_ne_one (congrArg Fin.val h)

theorem plaquette_nonempty (d L : ℕ) (hd : 2 ≤ d) : Nonempty (Plaquette d L) :=
  ⟨trivialPlaquette d L hd⟩

assert_no_sorry plaquette_nonempty
assert_pure_kernel plaquette_nonempty

/-- The boundary of the witness: with at most one direction, `Fin d` is a
    subsingleton and `distinct` cannot be satisfied, so there are no
    plaquettes. Every theorem quantifying over `Plaquette d L` with `d ≤ 1`
    is vacuous — in particular every `Finset (Plaquette d L)` there is empty
    and the Wilson action is identically zero. -/
theorem plaquette_isEmpty_of_le_one (d L : ℕ) (hd : d ≤ 1) : IsEmpty (Plaquette d L) :=
  ⟨fun p => p.distinct (Fin.ext (by have := p.dir1.isLt; have := p.dir2.isLt; omega))⟩

assert_no_sorry plaquette_isEmpty_of_le_one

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

/-! ## Confinement Diagnostics

Three observables that diagnose confinement in lattice gauge theory:
1. The Polyakov loop — order parameter for the deconfinement transition
2. The Creutz ratio — extracts string tension from rectangular Wilson loops
3. The string tension — positive iff the theory confines

These are NOT part of the mass gap proof per se, but they provide the
physical interpretation: mass gap ↔ confinement ↔ area law ↔ σ > 0.

Reference: Creutz, Quarks, Gluons and Lattices (1983);
Wilson, Phys. Rev. D 10 (1974);
Eriksson, Master Map audit, Section 13. -/

/-- The Polyakov loop: trace of the path-ordered product of temporal link
    variables wrapping the lattice in the time direction.

    P(x) = Tr(∏_{t=0}^{N_t-1} U_{(t,x),0})

    where U_{(t,x),0} is the temporal link variable at spatial position x
    and time slice t. The Polyakov loop is the order parameter for the
    deconfinement phase transition:
    - Confined phase: ⟨P⟩ = 0 (center symmetry unbroken)
    - Deconfined phase: ⟨P⟩ ≠ 0 (center symmetry broken)

    For SU(N), the center symmetry is Z_N, and the Polyakov loop transforms
    as P → z·P under z ∈ Z_N. In the confined phase, this symmetry is
    unbroken, forcing ⟨P⟩ = 0.

    ## Implementation

    The Polyakov loop is defined as a `wilsonLoop` over the list of temporal
    links at fixed spatial position `spatialPos`, with temporal coordinates
    running from 0 to `Nt - 1`. The `temporalDir` parameter specifies which
    lattice direction is the Euclidean time direction.

    Reference: Polyakov, Phys. Lett. B 72 (1978);
    Susskind, Phys. Rev. D 20 (1979). -/
noncomputable def polyakovLoop {L : ℕ}
    (Nt : ℕ)
    (tr : G → ℂ)
    (config : GaugeConfig d L G)
    (spatialPos : Fin d → ℤ)
    (temporalDir : Fin d) : ℂ :=
  -- Construct the list of temporal links at the given spatial position
  let temporalLinks : List (LatticeLinkVar d L) :=
    (List.range Nt).map fun t =>
      { site := fun _ dim => if dim = temporalDir then (t : ℤ) else spatialPos dim
        direction := temporalDir }
  wilsonLoop d G tr config temporalLinks

/-- The Polyakov loop of the trivial configuration is Nt copies of tr(1).

For the identity gauge configuration, each temporal link variable is 1,
so the path-ordered product is 1^{N_t} = 1, and P = tr(1). -/
theorem polyakovLoop_trivialConfig {L : ℕ}
    (Nt : ℕ) (tr : G → ℂ)
    (spatialPos : Fin d → ℤ) (temporalDir : Fin d) :
    polyakovLoop d G Nt tr
      (fun (_ : LatticeLinkVar d L) => (1 : G))
      spatialPos temporalDir = tr 1 := by
  simp [polyakovLoop, wilsonLoop]

/-- The Creutz ratio extracts the string tension from rectangular Wilson loops.

    χ(I,J) = -log(W(I,J) · W(I-1,J-1) / (W(I,J-1) · W(I-1,J)))

    where W(I,J) is the expectation value of a rectangular I×J Wilson loop.
    In the confined phase with area law W ~ exp(-σ·I·J):
      χ(I,J) = -log(exp(-σ·IJ) · exp(-σ·(I-1)(J-1)) / (exp(-σ·I(J-1)) · exp(-σ·(I-1)J)))
             = -log(exp(-σ·[IJ + (I-1)(J-1) - I(J-1) - (I-1)J]))
             = -log(exp(-σ))
             = σ

    So the Creutz ratio converges to the string tension in the confined phase.
    The algebraic identity IJ + (I-1)(J-1) - I(J-1) - (I-1)J = 1 is the key.

    Reference: Creutz, Phys. Rev. D 21 (1980);
    Eriksson, Master Map audit, Section 13.3. -/
noncomputable def creutzRatio (W : ℕ → ℕ → ℝ) (I J : ℕ) : ℝ :=
  -Real.log (W I J * W (I - 1) (J - 1) / (W I (J - 1) * W (I - 1) J))

/-- The string tension σ: the asymptotic value of the Creutz ratio.

    σ = lim_{I,J → ∞} χ(I,J) = lim -log(W(I,J)·W(I-1,J-1) / W(I,J-1)·W(I-1,J))

    Properties:
    - σ > 0 ↔ confinement (area law: ⟨W(C)⟩ ~ exp(-σ·Area))
    - σ = 0 ↔ deconfinement (perimeter law: ⟨W(C)⟩ ~ exp(-μ·Perim))

    For SU(N) Yang-Mills in d=4, σ > 0 at strong coupling (large g, small β).
    The mass gap Δ and string tension σ are related but distinct:
    Δ is the lightest glueball mass, while σ is the energy per unit length
    of the confining flux tube. Both are consequences of confinement.

    Here we define it via `Filter.Tendsto` along the diagonal I = J → ∞,
    which is the standard convention. -/
noncomputable def stringTension (W : ℕ → ℕ → ℝ) : ℝ :=
  Filter.limUnder Filter.atTop (fun n => creutzRatio W n n)

/-- The expectation value of rectangular Wilson loops on the lattice.

    In the strong-coupling expansion (large g, small β = 2N/g²):
    ⟨W(I×J)⟩ ≈ (β/2N)^{IJ} for SU(N) in d=4

    This gives an area law with σ ≈ -log(β/2N), confirming confinement
    at strong coupling. The fields below ask for strict positivity and
    for the bound 1 (normalized trace of a unitary). The positivity
    justification once given here is invalid (s888), and on the side-4
    torus all-rectangle positivity fails at evidence grade; see the
    `expectation_pos` docstring.

    Reference: Wilson, Phys. Rev. D 10 (1974), eq. (6);
    Creutz, Quarks, Gluons and Lattices, Ch. 5. -/
structure WilsonLoopExpectation where
  /-- The expectation value W(I,J) = ⟨Tr U(C_{I×J})⟩ / dim(rep) of the
      rectangular I×J Wilson loop, normalized to [0,1]. -/
  expectation : ℕ → ℕ → ℝ
  /-- Wilson loop expectations are strictly positive.

      s888 statement audit (road-003 U4): the justification this docstring
      used to give — "the integrand is continuous and the measure is
      strictly positive on opens" — is INVALID: the integrand
      `(1/N)·Re tr U_C` is sign-indefinite (the `SU(2)` center gives `−1`),
      and at `β = 0` the expectation of a nontrivial loop is exactly `0` by
      character orthogonality, so strict positivity fails at the Haar point
      and needs `β > 0` plus a genuine argument (single-plaquette route:
      `g(β) = E[f·exp(βf)]` has `g(0) = 0` and `g' = E[f²·exp(βf)] > 0`).
      What unitarity alone gives is `|⟨W⟩| ≤ 1` — proved for the
      constructed measure in `PlaquetteExpectation.lean`.

      2026-10-13 (road-2026-08-26-003 U4b-iii superseded, Mischa's decision
      "reflect"): for SU(2) on the side-4, d = 4 torus with the full
      action, no honest instance with `expectation := wilsonW … x μ ν` and
      `μ ≠ ν` exists, at evidence grade, not kernel-checked:
      `W(5,5) = −β⁷/65536 + O(β⁹)` is negative for small `β > 0`
      (`META/claude-project/m1-route-options-2026-10-12.md`). The `μ = ν`
      case does give an instance (kernel-checked in scratch), but only the
      vacuous `W ≡ 1`. SU(N ≥ 3) and other sides were not examined. Read
      this structure as an infinite-volume interface (`stringTension` is an
      `n → ∞` limit): every instance is spec-level data, and none is
      scheduled. Finite-box positivity for the constructed measure is
      road-2026-10-13-001. -/
  expectation_pos : ∀ I J, 0 < expectation I J
  /-- Wilson loop expectations are bounded by 1 (normalized trace of
      unitary matrices satisfies |Tr(U)/N| ≤ 1). -/
  expectation_le_one : ∀ I J, expectation I J ≤ 1

/-- Creutz ratio for exact area law: W(I,J) = exp(-σ·I·J) gives χ = σ.

This is the key algebraic identity underlying the Creutz ratio method.
The identity IJ + (I-1)(J-1) - I(J-1) - (I-1)J = 1 ensures exact
cancellation in the log, leaving χ = σ regardless of I, J (as long as
both are ≥ 1).

Reference: Creutz, Phys. Rev. D 21 (1980). -/
theorem creutzRatio_areaLaw (σ : ℝ) (I J : ℕ)
    (hI : 1 ≤ I) (hJ : 1 ≤ J) :
    creutzRatio (fun i j => Real.exp (-σ * ↑i * ↑j)) I J = σ := by
  unfold creutzRatio
  -- Beta-reduce the lambda applications so rewrite tactics can match
  dsimp only []
  -- All exp values are nonzero
  have he1 : Real.exp (-σ * ↑I * ↑J) ≠ 0 := ne_of_gt (Real.exp_pos _)
  have he2 : Real.exp (-σ * ↑(I - 1) * ↑(J - 1)) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  have he3 : Real.exp (-σ * ↑I * ↑(J - 1)) ≠ 0 := ne_of_gt (Real.exp_pos _)
  have he4 : Real.exp (-σ * ↑(I - 1) * ↑J) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  rw [Real.log_div (mul_ne_zero he1 he2) (mul_ne_zero he3 he4)]
  rw [Real.log_mul he1 he2, Real.log_mul he3 he4]
  simp only [Real.log_exp]
  -- Goal has ↑(I-1) and ↑(J-1) as ℕ→ℝ casts. Convert to ↑I - 1.
  have hIR : (↑(I - 1) : ℝ) = (↑I : ℝ) - 1 := by
    rw [Nat.cast_sub hI]; simp
  have hJR : (↑(J - 1) : ℝ) = (↑J : ℝ) - 1 := by
    rw [Nat.cast_sub hJ]; simp
  rw [hIR, hJR]
  ring

/-- Area law implies positive Creutz ratio (confinement diagnostic).

If Wilson loops obey an area law W(I,J) = exp(-σ·I·J) with σ > 0,
then the Creutz ratio is positive for all I ≥ 1, J ≥ 1. This is
the basic confinement criterion: positive string tension.

Reference: Wilson, Phys. Rev. D 10 (1974). -/
theorem areaLaw_implies_confinement (σ : ℝ) (hσ : 0 < σ)
    (I J : ℕ) (hI : 1 ≤ I) (hJ : 1 ≤ J) :
    0 < creutzRatio (fun i j => Real.exp (-σ * ↑i * ↑j)) I J := by
  rw [creutzRatio_areaLaw σ I J hI hJ]
  exact hσ

/-- Perimeter law gives zero Creutz ratio (deconfinement diagnostic).

If Wilson loops obey a perimeter law W(I,J) = exp(-μ·(2I+2J)) with μ > 0,
then the Creutz ratio vanishes. This is because the perimeter law encodes
Coulombic (not confining) behavior — free quarks, σ = 0.

The algebraic reason: 2I+2J + 2(I-1)+2(J-1) - (2I+2(J-1)) - (2(I-1)+2J)
= 2I+2J + 2I+2J-4 - 2I-2J+2 - 2I-2J+2 = 0.

Reference: Creutz, Quarks, Gluons and Lattices (1983), Ch. 5.3. -/
theorem perimeterLaw_creutzRatio_zero (μ : ℝ) (I J : ℕ)
    (hI : 1 ≤ I) (hJ : 1 ≤ J) :
    creutzRatio (fun i j => Real.exp (-μ * (2 * ↑i + 2 * ↑j))) I J = 0 := by
  unfold creutzRatio
  dsimp only []
  have he1 : Real.exp (-μ * (2 * ↑I + 2 * ↑J)) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  have he2 : Real.exp (-μ * (2 * ↑(I - 1) + 2 * ↑(J - 1))) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  have he3 : Real.exp (-μ * (2 * ↑I + 2 * ↑(J - 1))) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  have he4 : Real.exp (-μ * (2 * ↑(I - 1) + 2 * ↑J)) ≠ 0 :=
    ne_of_gt (Real.exp_pos _)
  rw [Real.log_div (mul_ne_zero he1 he2) (mul_ne_zero he3 he4)]
  rw [Real.log_mul he1 he2, Real.log_mul he3 he4]
  simp only [Real.log_exp]
  have hIR : (↑(I - 1) : ℝ) = (↑I : ℝ) - 1 := by
    rw [Nat.cast_sub hI]; simp
  have hJR : (↑(J - 1) : ℝ) = (↑J : ℝ) - 1 := by
    rw [Nat.cast_sub hJ]; simp
  rw [hIR, hJR]
  ring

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
assert_no_sorry creutzRatio
assert_no_sorry polyakovLoop
assert_no_sorry polyakovLoop_trivialConfig
assert_no_sorry creutzRatio_areaLaw
assert_no_sorry areaLaw_implies_confinement
assert_no_sorry perimeterLaw_creutzRatio_zero
end PhysProof.Constructive
-- ============================================================
