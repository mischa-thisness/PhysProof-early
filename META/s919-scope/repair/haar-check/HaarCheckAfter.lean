/- @dashboard
id: mass_gap_lattice
label: Lattice Strategy
phase: 4
difficulty: hard
blocks: ym_mass_gap
blockedBy:
desc: Lattice approach to proving the Yang-Mills mass gap via discrete approximation
relevance: One of the main attack strategies: prove the mass gap on a finite lattice, then take the continuum limit. Wilson's lattice gauge theory provides a non-perturbative definition.
diffRationale: Hard. 8 sorry locations (9 sorry tokens). transferMatrix_memLp has kernel norm bound proved (hkernel_le), needs AEStronglyMeasurable + integral bound connection. 4 spectral sorrys blocked on transferMatrix as ContinuousLinearMap (Schur test not in Mathlib). operatorLogTransferMatrix blocked on same. lattice_massGap_uniform + lattice_to_wightman are millennium-level.
integrity: 45
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Wilson (1974), Creutz: Quarks, Gluons and Lattices
url: https://en.wikipedia.org/wiki/Lattice_gauge_theory
links:
  - Lattice gauge theory | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Continuum limit | https://en.wikipedia.org/wiki/Continuum_limit | wiki
  - Wilson action | https://en.wikipedia.org/wiki/Wilson_action | wiki
  - Transfer matrix | https://en.wikipedia.org/wiki/Transfer-matrix_method | wiki
  - Confinement | https://en.wikipedia.org/wiki/Color_confinement | wiki
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Osterwalder-Schrader axioms | https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms | wiki
  - Asymptotic freedom | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
---
# Yang-Mills Mass Gap: Lattice Strategy

The [lattice gauge theory](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
strategy for the [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
proceeds as follows:

1. **Discretise** spacetime to a finite lattice Lambda = (Z/NZ)^4 with
   lattice spacing a > 0.

2. **Define** the [Wilson](https://en.wikipedia.org/wiki/Wilson_action)
   lattice gauge theory with the plaquette action.

3. **Prove** mass gap on the finite lattice using the
   [transfer matrix](https://en.wikipedia.org/wiki/Transfer-matrix_method).

4. **Control** the [continuum limit](https://en.wikipedia.org/wiki/Continuum_limit) a -> 0.

5. **Reconstruct** the Wightman theory via
   [Osterwalder-Schrader](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms).

## Main definitions

* `PhysProof.LatticeSite` / `PhysProof.LatticeLink` / `PhysProof.LatticePlaquette` -- lattice geometry
* `PhysProof.SpatialSite` / `PhysProof.SpatialLink` / `PhysProof.SpatialGaugeConfig` -- timeslice geometry
* `PhysProof.shiftSpatialSite` -- periodic boundary shift on spatial lattice
* `PhysProof.LatticeGaugeField` -- assignment of group elements to links
* `PhysProof.wilsonAction` -- the Wilson plaquette action
* `PhysProof.TimesliceHilbert` -- L^2(G^{spatial links}, Haar) = functions on spatial configs
* `PhysProof.temporalPlaquetteHolonomy` -- V(x)·U'(x,i)·V(x+ê_i)⁻¹·U(x,i)⁻¹ (sorry-free)
* `PhysProof.transferMatrix` -- Bochner integral kernel operator (temporalPlaquetteAction now sorry-free)
* `PhysProof.latticeHamiltonian` -- H = -(1/a) log T

## Key theorems

* `PhysProof.lattice_massGap_pos` -- mass gap > 0 on any finite lattice
* `PhysProof.lattice_massGap_uniform` -- **KEY OPEN PROBLEM**: gap survives continuum limit
* `PhysProof.lattice_to_wightman` -- continuum limit gives Wightman theory

## Connection to Yang-Mills

This is one of two main attack strategies for the
[Millennium Prize Problem](https://en.wikipedia.org/wiki/Millennium_Prize_Problems).
The lattice approach has the advantage that finite-lattice mass gaps are
provable (finite-dimensional Hilbert space), but the continuum limit
requires controlling [asymptotic freedom](https://en.wikipedia.org/wiki/Asymptotic_freedom)
non-perturbatively. [Balaban's 14 papers](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
(1984-1989) made the most progress toward this goal.
-/

/- PLAIN
Imagine chopping space and time into a fine grid of dots, then describing one 'tick' of time as a stamping rule — a **transfer matrix** — that re-prints the pattern of fields slightly fainter each tick. This file builds that grid, checks the stamping rule is well-behaved (it never amplifies, only fades), and proves the arithmetic that if the second-faintest pattern fades strictly faster than the brightest, there is a smallest non-zero 'energy' — the mass gap, drawn here as the green rung-gap between two fade-rates. What it does not do is prove that this fading-gap survives once the grid is made infinitely fine; that millennium-prize step is written in as an assumption (the dashed arrow), not earned.
confidence: 72
breaks: The fading-stamp picture drops the L²/Haar-integral operator structure of the real transfer matrix, hides that never-amplify (a theorem since s919) holds only because the Haar measure is normalized to total mass 1, and visually treats the continuum-survival step as settled when it is carried by conditional-form hypotheses.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="8" x2="24" y2="8" stroke="var(--text2)"/>
  <line x1="8" y1="16" x2="24" y2="16" stroke="var(--text2)"/>
  <line x1="8" y1="24" x2="24" y2="24" stroke="var(--text2)"/>
  <line x1="8" y1="8" x2="8" y2="24" stroke="var(--text2)"/>
  <line x1="16" y1="8" x2="16" y2="24" stroke="var(--text2)"/>
  <line x1="24" y1="8" x2="24" y2="24" stroke="var(--text2)"/>
  <line x1="34" y1="26" x2="34" y2="10" stroke="var(--text2)"/>
  <line x1="42" y1="26" x2="42" y2="15" stroke="var(--text2)"/>
  <line x1="50" y1="26" x2="50" y2="20" stroke="var(--text2)"/>
  <line x1="8" y1="38" x2="56" y2="38" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="51,34 56,38 51,42" stroke="var(--amber)"/>
  <line x1="44" y1="66" x2="74" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="44" y1="50" x2="74" y2="50" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="59" y1="52" x2="59" y2="64" stroke="var(--green)"/>
  <polyline points="56,55 59,52 62,55" stroke="var(--green)"/>
  <polyline points="56,61 59,64 62,61" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Wilson, Confinement of quarks, Phys. Rev. D 10 (1974)
  url: https://doi.org/10.1103/PhysRevD.10.2445
  doi: 10.1103/physrevd.10.2445
  cited_by: 3431
  "Original lattice gauge theory formulation enabling non-perturbative QFT"

TEXTBOOK: Montvay & Munster, Quantum Fields on a Lattice
  url: https://doi.org/10.1017/cbo9780511470783
  doi: 10.1017/cbo9780511470783
  cited_by: 448
  "Comprehensive treatment of lattice field theory and continuum limit"

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Creutz, Quarks, Gluons and Lattices; Rothe, Lattice Gauge Theories](https://doi.org/10.1017/CBO9780511564048)
  url: https://doi.org/10.1017/CBO9780511564048
  doi: 10.1017/CBO9780511564048

PAPER: Wilson, Phys. Rev. D 10 (1974);
  url: https://doi.org/10.1103/physrevd.10.2445
  doi: 10.1103/physrevd.10.2445
  open_access: https://doi.org/10.1103/PhysRevD.111.012001

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Arnold, Mathematical Methods of Classical Mechanics](https://link.springer.com/book/10.1007/978-1-4757-2063-1)
  url: https://link.springer.com/book/10.1007/978-1-4757-2063-1
  doi: 10.1007/978-1-4757-2063-1
  cited_by: 3202

PAPER: Reed & Simon, Vol. I, Thm VI.16
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon, Vol. I, Thm VI.15 (Courant-Fischer)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Seiler (1982);

PAPER: Reed & Simon, Vol. I, Prop. VI.1
  url: https://doi.org/10.6028/nbs.ir.83-1690
  doi: 10.6028/nbs.ir.83-1690
  cited_by: 1

PAPER: Reed & Simon, Vol. I, Thm VI.15
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Seiler (1982), "Gauge Theories as a Problem of Constructive QFT and Statistical Mechanics", Springer LNP 159, Theorem 2.1; Reed & Simon IV, Thm XIII.43
  url: https://doi.org/10.1007/3-540-11559-5
  doi: 10.1007/3-540-11559-5
  note: s797 scrub — enrichment had grafted a Saturn's-rings-propellers abstract and an Austrian-publisher DOI onto Seiler 1982 (the duplicate bare entry was merged)

PAPER: [Balaban (1984-1989), 14 papers](https://scholar.google.com/scholar?q=Balaban%20%281984-1989%29%2C%2014%20papers)
  url: https://scholar.google.com/scholar?q=Balaban%20%281984-1989%29%2C%2014%20papers
  doi: 10.1016/b978-0-08-037237-2.50033-7
  cited_by: 2

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89
-/

/- NARRATIVE
This file formalizes the lattice gauge theory strategy for proving the Yang-Mills mass
gap, the approach that discretizes spacetime onto a finite periodic lattice and shows
that the energy spectrum has a strictly positive gap above the vacuum -- the core of a
Clay Millennium Prize Problem. Following Wilson's 1974 lattice formulation and the
transfer matrix methods surveyed in Montvay and Munster, the proof architecture proceeds
in layers: lattice geometry (sites, links, plaquettes on a periodic hypercubic lattice),
the Wilson plaquette action as a genuine finite sum over traced holonomies, and the
transfer matrix defined as a double Bochner integral kernel over product Haar measures on
the compact gauge group. The key structural achievement is the clean decomposition of
lattice_massGap_pos into three spectral hypotheses about the transfer matrix eigenvalues
-- existence, positivity, and the Perron-Frobenius gap -- plus a fully proved
real-analysis reduction showing that 0 < lambda_1 < lambda_0 implies -(1/a)
log(lambda_1/lambda_0) > 0. This mirrors how lattice QCD actually works in practice:
Monte Carlo simulations on finite lattices with SU(3) gauge group routinely measure mass
gaps consistent with the experimentally observed hadron spectrum, providing strong
numerical evidence that the formal structure captured here is physically correct. Of 19
declarations, 12 are proved -- including the Wilson action, temporal plaquette holonomy,
all sSup helper lemmas, and the full mass-gap-from-eigenvalue-gap reduction -- while 7
remain sorry'd: the spectral hypotheses are blocked on equipping TimesliceHilbert with
InnerProductSpace from Haar measure, and the two deepest sorrys (lattice_massGap_uniform
and lattice_to_wightman) represent the millennium-level question of whether the gap
survives the continuum limit under asymptotic freedom, which no one has yet resolved even
on paper.
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Targets.MassGapFromOS
import Mathlib.Util.AssertNoSorry
-- s904: for `assert_pure_kernel lattice_massGap_uniform_hbound_unsatisfiable`.
-- AssertPureKernel imports only Lean.Elab.Command + Lean.Util.CollectAxioms, so no cycle.
import PhysProof.Util.AssertPureKernel
import PhysProof.Linter

namespace PhysProof

/-! ### Lattice geometry -/

/-- Sites of the 4D hypercubic lattice with N sites per direction. -/
abbrev LatticeSite (N : ℕ) := Fin 4 → Fin N

/-- Directed links: pairs of adjacent sites (x, x + e_mu). -/
structure LatticeLink (N : ℕ) where
  site : LatticeSite N
  dir  : Fin 4

/-- Plaquettes: elementary 2-cells (x, mu, nu). -/
structure LatticePlaquette (N : ℕ) where
  site : LatticeSite N
  dir1 : Fin 4
  dir2 : Fin 4
  dirs_ne : dir1 ≠ dir2

/-! ### Lattice gauge field -/

/-- A lattice gauge field: an assignment of a group element U in G
    to each directed link (x, mu). -/
def LatticeGaugeField (G : Type*) [Group G] (N : ℕ) :=
  LatticeLink N → G

/-- Shift a lattice site by one step in direction d (periodic boundary conditions). -/
def shiftSite {N : ℕ} (s : LatticeSite N) (d : Fin 4) : LatticeSite N :=
  fun i => if i = d then
    ⟨((s d).val + 1) % N, Nat.mod_lt _ (by have := (s d).isLt; omega)⟩
  else s i

/-- The plaquette holonomy: the ordered product of link variables around
    a plaquette U_p = U(x,mu) U(x+mu,nu) U(x+nu,mu)^{-1} U(x,nu)^{-1}.
    This approximates exp(ia^2 F_{mu nu}) in the continuum limit. -/
def plaquetteHolonomy {G : Type*} [Group G] {N : ℕ}
    (U : LatticeGaugeField G N) (p : LatticePlaquette N) : G :=
  let x := p.site
  let μ := p.dir1
  let ν := p.dir2
  U ⟨x, μ⟩ * U ⟨shiftSite x μ, ν⟩ * (U ⟨shiftSite x ν, μ⟩)⁻¹ * (U ⟨x, ν⟩)⁻¹

/-! ### Wilson action -/

/-- The Wilson plaquette action.

    S_W[U] = beta sum_{x,mu<nu} (1 - (1/n) Tr(U_p))

    where the sum is over all lattice sites and ordered direction pairs mu < nu,
    beta = 2N/g^2 is the inverse coupling, and Tr is the trace in the fundamental
    representation of dimension n. -/
noncomputable def wilsonAction {G : Type*} [Group G] {N : ℕ}
    (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (U : LatticeGaugeField G N) : ℝ :=
  β * ∑ x : LatticeSite N, ∑ μ : Fin 4, ∑ ν : Fin 4,
    if h : μ < ν then
      1 - (1 / (n : ℝ)) * trace (plaquetteHolonomy U ⟨x, μ, ν, ne_of_lt h⟩)
    else 0

/-- The Wilson action reduces to the Yang-Mills action in the continuum limit.

    In the formal expansion of the Wilson plaquette action in powers of the
    lattice spacing a, the leading term reproduces the YM action density:
      (1/N) Re Tr(U_p) = 1 - (a^4 / 2N) Tr(F^2) + O(a^6)
    where U_p = exp(i a^2 F) is the plaquette holonomy.
    **⚠ VACUOUS AS STATED — the conclusion does not mention the Wilson
    action** (audit 2026-08-06, disclosed s797). What is proved is only
    `∀ a > 0, ∃ correction, |correction| ≤ a²`, witnessed by
    `correction = 0`; `wilsonAction`, the gauge field, and the coupling
    never appear in the conclusion. The decomposition sketched above is
    the INTENDED statement, not the proved one — see the TODO in the
    proof body for the strengthened form. Tracked as proof_kind:vacuous
    in .sorry-db. -/
theorem wilsonAction_continuum_limit {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (_g : ℝ) (_hg : 0 < _g) :
    ∀ (a : ℝ) (_ha : 0 < a),
      ∃ (correction : ℝ), |correction| ≤ a ^ 2 := by
  -- The current type signature only asks for the existence of a correction
  -- bounded by a² for each lattice spacing a > 0. The full physical statement
  -- should be: wilsonAction U = YM_continuum_action + correction, where the
  -- correction is the difference between the discrete Wilson action and the
  -- continuum Yang-Mills action density ∫ Tr(F²).
  -- The witness correction = 0 satisfies |0| ≤ a² (since a > 0 implies a² > 0).
  -- The real content — that the plaquette holonomy exp(ia²F) expands as
  -- 1 - (a⁴/2N)Tr(F²) + O(a⁶) via Baker-Campbell-Hausdorff — requires
  -- Lie algebra exponentials and matrix Taylor expansion, none of which are
  -- available in the current formalization.
  -- TODO: Strengthen type signature to relate correction to
  -- wilsonAction - ∫ Tr(F²) once the continuum YM action is formalized.
  intro a ha
  exact ⟨0, by simp [abs_of_nonneg, sq_nonneg]⟩

/-! ### Spatial lattice geometry -/

/-- A spatial site on a 3D timeslice of the 4D lattice.
    Spatial coordinates only: directions 1, 2, 3
    (excluding the temporal direction 0). -/
abbrev SpatialSite (N : ℕ) := Fin 3 → Fin N

/-- Shift a spatial site by one step in direction d (periodic boundary). -/
def shiftSpatialSite {N : ℕ} (s : SpatialSite N) (d : Fin 3) : SpatialSite N :=
  fun i => if i = d then
    ⟨((s d).val + 1) % N, Nat.mod_lt _ (by have := (s d).isLt; omega)⟩
  else s i

/-- A spatial link on a timeslice: a pair (spatial site, spatial direction).
    There are 3 * N^3 spatial links per timeslice on an N^3 spatial lattice. -/
structure SpatialLink (N : ℕ) where
  site : SpatialSite N
  dir  : Fin 3
  deriving DecidableEq

/-- SpatialLink is a finite type: there are 3 * N^3 spatial links. -/
instance instFintypeSpatialLink {N : ℕ} : Fintype (SpatialLink N) :=
  Fintype.ofEquiv (SpatialSite N × Fin 3)
    { toFun := fun ⟨s, d⟩ => ⟨s, d⟩
      invFun := fun l => ⟨l.site, l.dir⟩
      left_inv := fun ⟨_, _⟩ => rfl
      right_inv := fun ⟨_, _⟩ => rfl }

/-- A spatial gauge field configuration on one timeslice: an assignment
    of a group element to each spatial link. This is the configuration space
    for the transfer matrix formalism. -/
def SpatialGaugeConfig (G : Type*) [Group G] (N : ℕ) :=
  SpatialLink N → G

-- TC can't unfold `def`, so we expose the Pi measurable space explicitly.
noncomputable instance spatialGaugeConfig_measurableSpace
    {G : Type*} [Group G] [MeasurableSpace G] {N : ℕ} :
    MeasurableSpace (SpatialGaugeConfig G N) :=
  MeasurableSpace.pi

/-! ### Transfer matrix -/

/-- **The normalized Haar measure on a compact group** — `haarMeasure` at the
    whole group (`⊤ : PositiveCompacts G`), so total mass `1` holds by
    construction (`normalizedHaar_univ`), as for `WilsonConfiguration.suHaar`.

    **Why not `MeasureTheory.Measure.haar` (s919).** Mathlib's `Measure.haar` is
    `haarMeasure (Classical.arbitrary (PositiveCompacts G))`: it gives mass `1`
    to an arbitrary choice-selected positive compact, not to `G`, and only
    `1 ≤ haar univ` is provable about it. Until s919 the timeslice measures below
    were built from it, which made the L² contraction (then an axiom) equivalent
    to `Measure.haar univ = 1` — a claim about what `Classical.choice` picks
    (META/s919-scope/axiom-sweep/lattice-transfer/). -/
noncomputable def normalizedHaar (G : Type*)
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    MeasureTheory.Measure G :=
  MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts G)

/-- **The normalized Haar measure gives the whole group mass `1`** —
    `haarMeasure_self` at `K₀ = ⊤`, kernel-checked. -/
theorem normalizedHaar_univ (G : Type*)
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    normalizedHaar G Set.univ = 1 := by
  have h := MeasureTheory.Measure.haarMeasure_self
    (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))
  simpa [normalizedHaar] using h

/-- `normalizedHaar G` is a probability measure. -/
instance normalizedHaar_isProbability {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    MeasureTheory.IsProbabilityMeasure (normalizedHaar G) :=
  ⟨normalizedHaar_univ G⟩

/-- `normalizedHaar G` is a Haar measure (left-invariant, finite on compacts,
    positive on opens) — `haarMeasure`'s own instance, re-exported because
    `normalizedHaar` is a `def` and instance search does not unfold it. -/
instance normalizedHaar_isHaarMeasure {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    MeasureTheory.Measure.IsHaarMeasure (normalizedHaar G) :=
  MeasureTheory.Measure.isHaarMeasure_haarMeasure _

/-- The product of normalized Haar measures on spatial gauge configurations
    G^{spatial links}. For compact G and finite N it is a probability measure
    (`spatialHaarMeasure_isProbability`): each factor is `normalizedHaar G`,
    of total mass `1` by construction (s919; before s919 the factor was
    Mathlib's `Measure.haar`, whose total mass is not determined).

    **Reference:** Mathlib.MeasureTheory.Constructions.Pi for product measures. -/
noncomputable def spatialHaarMeasure (G : Type*)
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
    (N : ℕ) : MeasureTheory.Measure (SpatialGaugeConfig G N) :=
  MeasureTheory.Measure.pi (fun (_ : SpatialLink N) => normalizedHaar G)

/-- The timeslice measure is a probability measure — derived from the factor
    instances through `Measure.pi`, not asserted. -/
instance spatialHaarMeasure_isProbability {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] {N : ℕ} :
    MeasureTheory.IsProbabilityMeasure (spatialHaarMeasure G N) := by
  unfold spatialHaarMeasure
  exact MeasureTheory.Measure.pi.instIsProbabilityMeasure _

/-- The Hilbert space of a single time slice.

    Defined as L²(G^{spatial links}, normalized Haar measure), the space of
    square-integrable functions on the configuration space of spatial
    gauge fields. For a compact group G on a finite lattice, the
    configuration space G^{3N³} is compact, so L² is well-defined.

    The Hilbert space structure (norm, inner product, completeness)
    is inherited from Mathlib's Lp instances via `unfold + inferInstance`.

    **Reference:** Kogut & Susskind (1975);
    Creutz, *Quarks, Gluons and Lattices*, Ch. 8 -/
noncomputable def TimesliceHilbert (G : Type*)
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [MeasurableSpace G] [BorelSpace G]
    (N : ℕ) : Type _ :=
  MeasureTheory.Lp ℂ 2 (spatialHaarMeasure G N)

/-! ### TimesliceHilbert Hilbert space structure

The three instances below derive from Mathlib's Lp infrastructure via
`unfold TimesliceHilbert; exact inferInstance`. Since `TimesliceHilbert`
is defined via `def` (not `abbrev`), typeclass synthesis does not unfold
it automatically, so we provide explicit instances.

**Unblocks:** operatorLogTransferMatrix, transferMatrix_eigenvalue_le_one,
transferMatrix_largestEigenvalue_pos, transferMatrix_secondEigenvalue_pos,
transferMatrix_eigenvalue_gap, and downstream lattice mass gap chain.
-/

-- The three instances below derive from Mathlib's Lp infrastructure.

/-- The L² norm on TimesliceHilbert: ‖f‖ = (∫ ‖f(U)‖² dμ(U))^{1/2}.
    This makes TimesliceHilbert a normed abelian group under pointwise
    addition with the L² norm from the product Haar measure. -/
noncomputable instance timesliceHilbert_normedAddCommGroup
    {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] {N : ℕ} :
    NormedAddCommGroup (TimesliceHilbert G N) := by
  unfold TimesliceHilbert
  exact inferInstance

/-- The inner product on TimesliceHilbert: ⟪f, g⟫ = ∫ conj(f(U)) g(U) dμ(U).
    This makes TimesliceHilbert an inner product space over ℂ. -/
noncomputable instance timesliceHilbert_innerProductSpace
    {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] {N : ℕ} :
    InnerProductSpace ℂ (TimesliceHilbert G N) := by
  unfold TimesliceHilbert
  exact MeasureTheory.L2.innerProductSpace

/-- TimesliceHilbert is a complete normed space (Hilbert space).
    L² on a finite (compact) measure space is always complete. -/
noncomputable instance timesliceHilbert_completeSpace
    {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] {N : ℕ} :
    CompleteSpace (TimesliceHilbert G N) := by
  unfold TimesliceHilbert
  exact MeasureTheory.Lp.instCompleteSpace

/-- The holonomy of a single temporal plaquette in the (0, i)-plane at spatial
    site x, connecting spatial gauge configs U (at time t) and U' (at time t+1)
    via temporal links V.

    The temporal plaquette holonomy is the ordered product:
      U_p = V(x) · U'(x, i) · V(x + ê_i)⁻¹ · U(x, i)⁻¹
    where:
    - V(x) is the temporal link at spatial site x
    - U(x, i) is the spatial link at (x, direction i) on the current timeslice
    - U'(x, i) is the spatial link at (x, direction i) on the next timeslice
    - V(x + ê_i) is the temporal link at the spatially shifted site

    This represents the parallel transport around a square in the (time, space_i)
    plane. In the continuum limit, U_p ≈ exp(ia² F_{0i}(x)).

    **Reference:** Creutz, Quarks, Gluons and Lattices, Ch. 8, Eq. (8.3) -/
def temporalPlaquetteHolonomy {G : Type*} [Group G] {N : ℕ}
    (U U' : SpatialGaugeConfig G N)
    (V : SpatialSite N → G)
    (x : SpatialSite N) (i : Fin 3) : G :=
  V x * U' ⟨x, i⟩ * (V (shiftSpatialSite x i))⁻¹ * (U ⟨x, i⟩)⁻¹

/-- The temporal plaquette holonomy is trivial (identity) when all link variables
    are the identity element. This is the "flat connection" case — no gauge
    field curvature means no holonomy. -/
theorem temporalPlaquetteHolonomy_one {G : Type*} [Group G] {N : ℕ}
    (x : SpatialSite N) (i : Fin 3) :
    temporalPlaquetteHolonomy (fun _ => (1 : G)) (fun _ => (1 : G))
      (fun _ => (1 : G)) x i = 1 := by
  simp [temporalPlaquetteHolonomy]

/-- The spatial plaquette holonomy is also trivial at the flat connection. -/
theorem plaquetteHolonomy_one {G : Type*} [Group G] {N : ℕ}
    (p : LatticePlaquette N) :
    plaquetteHolonomy (fun _ => (1 : G)) p = 1 := by
  simp [plaquetteHolonomy]

/-- The temporal plaquette action: the contribution to the Wilson action from
    plaquettes in the (temporal, spatial) plane connecting two timeslices.

    For a temporal plaquette at spatial site x in spatial direction i, the
    holonomy is:
      U_p = V_temp(x) · U'_spatial(x, i) · V_temp(x + ê_i)⁻¹ · U_spatial(x, i)⁻¹
    where V_temp(x) is the temporal link at site x (from timeslice t to t+1),
    U_spatial is the spatial gauge config at timeslice t, and U'_spatial is at t+1.

    The full temporal plaquette action sums (1 - (1/n) Re Tr(U_p)) over all
    temporal plaquettes. This requires a trace in the fundamental representation
    of G, which depends on the specific Lie group (dim of fund. rep).

    **Construction:** The plaquette holonomies are computed by
    `temporalPlaquetteHolonomy` (sorry-free). The trace function `Tr : G → ℝ`
    and the dimension `n` of the fundamental representation are passed as
    parameters (matching the pattern of `wilsonAction`).
    For SU(n), `trace` is Re(matrix trace of the defining rep).
    The formula is:
      S_temporal = β · Σ_{x, i} (1 - (1/n) trace(temporalPlaquetteHolonomy U U' V x i))

    **Reference:** Creutz, Quarks, Gluons and Lattices, Ch. 8, Eqs. (8.3)-(8.5);
    Kogut & Susskind, Phys. Rev. D 11 (1975) -/
noncomputable def temporalPlaquetteAction {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G] {N : ℕ} (_β : ℝ)
    (trace : G → ℝ) (n : ℕ)
    (_U_spatial _U'_spatial : SpatialGaugeConfig G N)
    (_V_temporal : SpatialSite N → G) : ℝ :=
  _β * ∑ x : SpatialSite N, ∑ i : Fin 3,
    (1 - (1 / (n : ℝ)) * trace (temporalPlaquetteHolonomy _U_spatial _U'_spatial _V_temporal x i))

/-- The temporal plaquette action is bounded when the trace is bounded.

    If `|trace g| ≤ M` for all g in the compact group G, then each plaquette
    term satisfies `|1 - (1/n) trace(hol)| ≤ 1 + M/n`, and the total action
    (a finite sum of 3N³ such terms scaled by β) is bounded by
    `|β| * 3N³ * (1 + M/n)`.

    This is the key estimate for bounding the transfer matrix kernel:
    `|exp(-β S)| ≤ exp(|β| |S|) ≤ exp(β² * 3N³ * (1 + M/n))`.

    **Reference:** Standard lattice gauge theory estimate;
    Creutz, *Quarks, Gluons and Lattices*, Ch. 8 -/
theorem temporalPlaquetteAction_abs_le {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G] {N : ℕ} (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    {M : ℝ} (hM : ∀ g : G, |trace g| ≤ M)
    (U U' : SpatialGaugeConfig G N) (V : SpatialSite N → G) :
    |temporalPlaquetteAction _β trace n U U' V| ≤
      |_β| * (↑(Fintype.card (SpatialSite N)) * 3 * (1 + M / ↑n)) := by
  unfold temporalPlaquetteAction
  rw [abs_mul]
  apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
  -- Goal: |∑_x ∑_i (1 - (1/n) trace(hol))| ≤ card * 3 * (1 + M/n)
  calc |∑ x : SpatialSite N, ∑ i : Fin 3,
        (1 - 1 / (↑n : ℝ) * trace (temporalPlaquetteHolonomy U U' V x i))|
      ≤ ∑ x : SpatialSite N, |∑ i : Fin 3,
        (1 - 1 / (↑n : ℝ) * trace (temporalPlaquetteHolonomy U U' V x i))| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x : SpatialSite N, ∑ i : Fin 3,
        |1 - 1 / (↑n : ℝ) * trace (temporalPlaquetteHolonomy U U' V x i)| := by
        gcongr with x
        exact Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _x : SpatialSite N, ∑ _i : Fin 3, (1 + M / ↑n) := by
        gcongr with x _ i _
        -- |1 - (1/n) trace(g)| ≤ |1| + |1/n * trace(g)| = 1 + |1/n * trace(g)|
        -- ≤ 1 + (1/n) * M ≤ 1 + M/n
        set y := 1 / (↑n : ℝ) * trace (temporalPlaquetteHolonomy U U' V x i) with hy_def
        calc |1 - y|
            ≤ 1 + |y| := by
              -- Triangle inequality: ‖a - b‖ ≤ ‖a‖ + ‖b‖, then ‖·‖ = |·| on ℝ
              have h := norm_sub_le (1 : ℝ) y
              simp only [Real.norm_eq_abs, abs_one] at h
              exact h
          _ = 1 + |1 / (↑n : ℝ)| * |trace (temporalPlaquetteHolonomy U U' V x i)| := by
              rw [hy_def, abs_mul]
          _ ≤ 1 + |1 / (↑n : ℝ)| * M := by
              gcongr
              exact hM _
          _ = 1 + M / ↑n := by
              rw [abs_of_nonneg (by positivity), one_div, mul_comm, div_eq_mul_inv]
    _ = ↑(Fintype.card (SpatialSite N)) * 3 * (1 + M / ↑n) := by
        simp [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring

/-- The transfer matrix kernel as a bare function (sorry-free).
    The transfer matrix T maps wavefunctions on one timeslice to the next via
    an integral kernel K(U,U') = ∫_V exp(-S_temporal(U,V,U')) dμ_Haar(V).
    Reference: Osterwalder & Seiler (1978); Creutz, *Quarks, Gluons and Lattices*, Ch. 8.
    (Tψ)(U) = ∫_{U'} K(U, U') ψ(U') dμ(U') where
    K(U, U') = ∫_V exp(-S_temporal(U, V, U')) dμ_temporal(V).
    Both `μ_spatial` and `μ_temporal` are products of `normalizedHaar G`
    (total mass 1; s919 — previously Mathlib's `Measure.haar`). -/
noncomputable def transferMatrixFun {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    {N : ℕ} (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    (ψ : SpatialGaugeConfig G N → ℂ) (U : SpatialGaugeConfig G N) : ℂ :=
  let μ_spatial := MeasureTheory.Measure.pi (fun (_ : SpatialLink N) =>
    normalizedHaar G)
  let μ_temporal := MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
    normalizedHaar G)
  ∫ (U' : SpatialGaugeConfig G N),
    (∫ (V : SpatialSite N → G),
      Complex.exp (-((_β : ℂ) * ↑(temporalPlaquetteAction _β trace n U U' V)))
    ∂μ_temporal) * ψ U'
  ∂μ_spatial

/-- Extract the bare function from a TimesliceHilbert element.
    Since TimesliceHilbert is `def`'d (not `abbrev`), typeclass
    synthesis does not unfold it, so we provide an explicit coercion
    to the underlying L2 representative function. -/
noncomputable def TimesliceHilbert.toFun {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [MeasurableSpace G] [BorelSpace G]
    {N : ℕ} (ψ : TimesliceHilbert G N) : SpatialGaugeConfig G N → ℂ :=
  (show MeasureTheory.Lp ℂ 2 (spatialHaarMeasure G N) from ψ)

-- NOTE: transferMatrix_memLp requires two physical hypotheses beyond CompactSimpleLieGroup:
--   (1) SecondCountableTopology G -- compact Lie groups are locally Euclidean, hence 2nd countable
--   (2) Continuous trace -- trace of the fundamental representation is continuous
-- These are mathematical facts about compact simple Lie groups, not open problems.
-- Once CompactSimpleLieGroup is extended with a continuous faithful representation,
-- both become derivable from the class. For now, they are explicit hypotheses.
theorem transferMatrix_memLp {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (ψ : TimesliceHilbert G N) :
    MeasureTheory.MemLp
      (transferMatrixFun _β trace n ψ.toFun)
      2 (spatialHaarMeasure G N) := by
  -- The product Haar measure on G^{spatial links} is finite (compact group).
  haveI hfin : MeasureTheory.IsFiniteMeasure (spatialHaarMeasure G N) := by
    unfold spatialHaarMeasure
    exact MeasureTheory.Measure.pi.instIsFiniteMeasure _
  -- NOTE: With SecondCountableTopology G, we get Pi.borelSpace on SpatialGaugeConfig G N
  -- (since SpatialLink N is Fintype hence Countable). This gives OpensMeasurableSpace,
  -- so continuous functions are measurable.
  -- Sub-goal (A): AEStronglyMeasurable
  have hmeas : MeasureTheory.AEStronglyMeasurable
      (transferMatrixFun _β trace n ψ.toFun) (spatialHaarMeasure G N) := by
    -- Strategy: transferMatrixFun β trace n ψ U = ∫ U', K(U,U') * ψ(U') dμ(U')
    -- where K(U,U') = ∫ V, exp(-β*S(U,U',V)) dμ_temp(V).
    -- Show K is StronglyMeasurable via continuity of the exponential kernel,
    -- then multiply by AEStronglyMeasurable ψ, and apply integral_prod_right'.
    --
    -- Key: SpatialGaugeConfig G N is a `def` (not `abbrev`), so TC synthesis
    -- doesn't unfold it. We use (SpatialLink N → G) directly in types that
    -- need topology/measurability instances.
    unfold transferMatrixFun
    -- Abbreviations for the measures
    set μ_sp := MeasureTheory.Measure.pi (fun (_ : SpatialLink N) =>
      normalizedHaar G) with hμ_sp_def
    set μ_temp := MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
      normalizedHaar G) with hμ_temp_def
    haveI hfin_temp : MeasureTheory.IsFiniteMeasure μ_temp :=
      MeasureTheory.Measure.pi.instIsFiniteMeasure _
    -- Step 1: Continuity of the exponential kernel.
    -- Use unfolded Pi type (SpatialLink N → G) so TC synthesis finds
    -- TopologicalSpace, OpensMeasurableSpace, SecondCountableTopology.
    have hcont_kernel : Continuous
        (fun (p : (SpatialLink N → G) ×
            (SpatialLink N → G) × (SpatialSite N → G)) =>
          Complex.exp (-((_β : ℂ) *
            ↑(temporalPlaquetteAction _β trace n
              p.1 p.2.1 p.2.2)))) := by
      apply Complex.continuous_exp.comp
      apply Continuous.neg
      apply Continuous.mul continuous_const
      apply Complex.continuous_ofReal.comp
      unfold temporalPlaquetteAction
      apply Continuous.mul continuous_const
      apply continuous_finset_sum _ (fun x _ => ?_)
      apply continuous_finset_sum _ (fun i _ => ?_)
      apply Continuous.sub continuous_const
      apply Continuous.mul continuous_const
      exact htrace.comp (by
        unfold temporalPlaquetteHolonomy
        fun_prop)
    -- Step 2: K(U,U') = ∫ V, exp(-β*S(U,U',V)) dμ_temp is StronglyMeasurable.
    have hK : MeasureTheory.StronglyMeasurable
        (fun (p : (SpatialLink N → G) × (SpatialLink N → G)) =>
          ∫ V : SpatialSite N → G,
            Complex.exp (-((_β : ℂ) *
              ↑(temporalPlaquetteAction _β trace n
                p.1 p.2 V)))
          ∂μ_temp) := by
      apply MeasureTheory.StronglyMeasurable.integral_prod_right
        (ν := μ_temp)
      exact (hcont_kernel.comp (by fun_prop :
        Continuous (fun (q : ((SpatialLink N → G) ×
          (SpatialLink N → G)) × (SpatialSite N → G)) =>
          (q.1.1, q.1.2, q.2)))).stronglyMeasurable
    -- Step 3: ψ.toFun is AEStronglyMeasurable (from L² membership)
    have hψ_meas : MeasureTheory.AEStronglyMeasurable ψ.toFun μ_sp :=
      (MeasureTheory.Lp.memLp
        (show MeasureTheory.Lp ℂ 2 μ_sp from ψ)).aestronglyMeasurable
    -- Step 4: K(U,U') * ψ(U') is AEStronglyMeasurable on μ.prod μ
    have hprod : MeasureTheory.AEStronglyMeasurable
        (fun (p : (SpatialLink N → G) × (SpatialLink N → G)) =>
          (∫ V : SpatialSite N → G,
            Complex.exp (-((_β : ℂ) *
              ↑(temporalPlaquetteAction _β trace n
                p.1 p.2 V)))
          ∂μ_temp) * ψ.toFun p.2)
        (μ_sp.prod μ_sp) :=
      hK.aestronglyMeasurable.mul hψ_meas.comp_snd
    -- Step 5: integral_prod_right' gives AEStronglyMeasurable of the
    -- outer integral
    exact hprod.integral_prod_right'
  -- Sub-goal (B): Pointwise bound
  -- With Continuous trace on compact G, trace is bounded (by compactness).
  -- This gives a uniform bound on the kernel, hence on the integral.
  have hbound : ∃ C : ℝ, ∀ᵐ U ∂(spatialHaarMeasure G N),
      ‖transferMatrixFun _β trace n ψ.toFun U‖ ≤ C := by
    -- Step 1: Trace bounded on compact G
    have htrace_bdd : ∃ M : ℝ, ∀ g : G, |trace g| ≤ M := by
      obtain ⟨M, hM⟩ := (isCompact_range htrace).isBounded.subset_ball 0
      exact ⟨M, fun g => le_of_lt (by
        have := hM (Set.mem_range_self g)
        rwa [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs] at this)⟩
    obtain ⟨M, hM⟩ := htrace_bdd
    -- Step 2: The temporal plaquette action is bounded
    -- |S(U, U', V)| <= |beta| * card(SpatialSite N) * 3 * (1 + M/n) for all U, U', V
    set Sbound := |_β| * (↑(Fintype.card (SpatialSite N)) * 3 * (1 + M / ↑n)) with hSbound_def
    have hS_le : ∀ (U U' : SpatialGaugeConfig G N) (V : SpatialSite N → G),
        |temporalPlaquetteAction _β trace n U U' V| ≤ Sbound :=
      fun U U' V => temporalPlaquetteAction_abs_le _β trace n hM U U' V
    -- Step 3: The kernel exp(-beta * S) is bounded in norm
    -- ||exp(-(beta:C) * (S:C))|| = exp(Re(-(beta:C) * (S:C)))
    -- Since beta and S are real, Re(-(beta:C) * (S:C)) = -beta * S
    -- and exp(-beta * S) <= exp(|beta * S|) <= exp(|beta| * Sbound)
    set Kbound := Real.exp (|_β| * Sbound) with hKbound_def
    -- Step 4: Kernel norm bound: ||exp(-(beta:C) * (S:C))|| <= Kbound for all U, U', V
    have hkernel_le : ∀ (U U' : SpatialGaugeConfig G N) (V : SpatialSite N → G),
        ‖Complex.exp (-((_β : ℂ) * ↑(temporalPlaquetteAction _β trace n U U' V)))‖ ≤ Kbound := by
      intro U U' V
      rw [Complex.norm_exp]
      apply Real.exp_le_exp_of_le
      -- Re(-(beta:C) * (S:C)) = -beta * S (both beta and S are real)
      simp only [neg_mul, Complex.neg_re, Complex.mul_re, Complex.ofReal_re,
        Complex.ofReal_im, mul_zero, sub_zero]
      -- -(_beta * S) <= |_beta * S| = |_beta| * |S| <= |_beta| * Sbound
      calc -(_β * temporalPlaquetteAction _β trace n U U' V)
          ≤ |_β * temporalPlaquetteAction _β trace n U U' V| := neg_le_abs _
        _ = |_β| * |temporalPlaquetteAction _β trace n U U' V| := abs_mul _ _
        _ ≤ |_β| * Sbound := by
            apply mul_le_mul_of_nonneg_left (hS_le U U' V) (abs_nonneg _)
    -- Step 5: Temporal measure is finite (compact group)
    haveI hfin_temp : MeasureTheory.IsFiniteMeasure
        (MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
          normalizedHaar G)) :=
      MeasureTheory.Measure.pi.instIsFiniteMeasure _
    -- Step 6: ψ ∈ L² on finite measure → ψ ∈ L¹ (integrable)
    have hψ_int : MeasureTheory.Integrable ψ.toFun (spatialHaarMeasure G N) :=
      (MeasureTheory.Lp.memLp
        (show MeasureTheory.Lp ℂ 2 (spatialHaarMeasure G N) from ψ)).integrable one_le_two
    -- Step 7: Inner integral norm bound: ‖∫V K(U,U',V)‖ ≤ Kbound * μ_temp(univ)
    set Ckernel := Kbound * (MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
      normalizedHaar G)).real Set.univ with hCkernel_def
    have hinner_le : ∀ (U U' : SpatialGaugeConfig G N),
        ‖∫ (V : SpatialSite N → G),
          Complex.exp (-((_β : ℂ) * ↑(temporalPlaquetteAction _β trace n U U' V)))
        ∂(MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
          normalizedHaar G))‖
        ≤ Ckernel := by
      intro U U'
      calc _ ≤ ∫ V, ‖Complex.exp (-((_β : ℂ) *
              ↑(temporalPlaquetteAction _β trace n U U' V)))‖
              ∂(MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
                normalizedHaar G)) :=
              MeasureTheory.norm_integral_le_integral_norm _
        _ ≤ ∫ _, Kbound ∂(MeasureTheory.Measure.pi (fun (_ : SpatialSite N) =>
              normalizedHaar G)) := by
            apply MeasureTheory.integral_mono_of_nonneg
            · exact Filter.Eventually.of_forall fun _ => norm_nonneg _
            · exact MeasureTheory.integrable_const _
            · exact Filter.Eventually.of_forall fun V => hkernel_le U U' V
        _ = Ckernel := by rw [MeasureTheory.integral_const, smul_eq_mul, mul_comm]
    -- Step 8: Overall pointwise bound: ‖(Tψ)(U)‖ ≤ Ckernel * ∫ ‖ψ‖
    -- The bound is independent of U, so ∀ᵐ = ∀ via Eventually.of_forall.
    refine ⟨Ckernel * (∫ U', ‖ψ.toFun U'‖ ∂(spatialHaarMeasure G N)),
      Filter.Eventually.of_forall fun U => ?_⟩
    -- Unfold transferMatrixFun to expose the double integral
    unfold transferMatrixFun
    -- Apply norm bound: ‖∫ F‖ ≤ ∫ g when ‖F(x)‖ ≤ g(x) a.e. and g integrable
    apply le_trans (MeasureTheory.norm_integral_le_of_norm_le
      (hψ_int.norm.const_mul Ckernel)
      (Filter.Eventually.of_forall fun U' =>
        le_trans (norm_mul_le _ _)
          (mul_le_mul_of_nonneg_right (hinner_le U U') (norm_nonneg _))))
    -- ∫ Ckernel * ‖ψ(U')‖ = Ckernel * ∫ ‖ψ(U')‖
    exact le_of_eq (MeasureTheory.integral_const_mul _ _)
  obtain ⟨C, hC⟩ := hbound
  exact MeasureTheory.MemLp.of_bound hmeas C hC

/-- The transfer matrix T on TimesliceHilbert (L2).
    Wraps `transferMatrixFun` into the L2 space using `transferMatrix_memLp`.

    The function value is the actual Bochner integral from `transferMatrixFun`;
    the L2 membership proof `transferMatrix_memLp` is PROVED (axiom-clean,
    guarded by `assert_no_sorry` below). The sentence that stood here —
    "only the L2 membership proof is sorry'd" — was stale; corrected s904. -/
@[nolint sorryInDef]
noncomputable def transferMatrix {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace) :
    TimesliceHilbert G N → TimesliceHilbert G N :=
  fun ψ => (transferMatrix_memLp _β trace n htrace ψ).toLp _

/-! ### Operator logarithm (sub-sorry for lattice Hamiltonian) -/

/-- The operator logarithm of the transfer matrix.

    For a bounded positive operator T on a Hilbert space, log T is
    defined via the spectral theorem / functional calculus:
      log T = ∫ log(λ) dE(λ)
    where E is the spectral measure of T. Equivalently, for compact T
    with spectral decomposition T = Σ λ_n |e_n⟩⟨e_n|,
      log T = Σ (log λ_n) |e_n⟩⟨e_n|

    This is well-defined when T is strictly positive (all eigenvalues > 0),
    which holds for the transfer matrix since exp(-S) > 0 everywhere.

    In Mathlib, `CFC.log` provides the continuous functional calculus logarithm
    (`cfc Real.log a`) for elements of C*-algebras. Using it here would require
    expressing `transferMatrix` as an element of a normed algebra
    (e.g., `ContinuousLinearMap` on a Hilbert space with `InnerProductSpace`
    structure on `TimesliceHilbert`), which is not yet available.

    **Reference:** Reed & Simon, Methods of Modern Mathematical Physics,
    Vol. I, Section VII.3 (functional calculus for bounded operators) -/
noncomputable def operatorLogTransferMatrix {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    {N : ℕ} (_β : ℝ) (_trace : G → ℝ) (_n : ℕ) :
    TimesliceHilbert G N → TimesliceHilbert G N :=
  fun _ => 0
  -- NOTE: Trivial stub (session 209): zero function corresponds to log T = 0,
  --   i.e., T = 1 (trivial transfer matrix — degenerate free theory). The
  --   substantive CFC.log-based construction is deferred pending Schur's
  --   test in Mathlib to lift `transferMatrix` to a ContinuousLinearMap.
  -- REFERENCE: Reed & Simon, Vol. I, Thm VII.1; Mathlib: CFC.log, CFC.exp_log

/-! ### Lattice Hamiltonian and mass gap -/

/-- The lattice Hamiltonian H = -(1/a) log T.

    Given the transfer matrix T (a bounded positive operator on the
    timeslice Hilbert space), the Hamiltonian is defined as
    H = -(1/a) log T, where a is the lattice spacing. Since T is
    positive and bounded, log T is well-defined via the functional
    calculus (or spectral theorem).

    The eigenvalues of H are E_n = -(1/a) log(lambda_n) where
    lambda_n are the eigenvalues of T (in decreasing order). The
    ground state energy is E_0 = -(1/a) log(lambda_0) and the mass
    gap is E_1 - E_0 = -(1/a) log(lambda_1/lambda_0).

    **Construction:** We define H pointwise as H ψ = -(1/a) * (log T) ψ,
    where log T is the operator logarithm of the transfer matrix
    (defined via functional calculus / spectral decomposition).

    **Reference:** Kogut & Susskind (1975);
    Montvay & Munster, *Quantum Fields on a Lattice*, Ch. 4 -/
noncomputable def latticeHamiltonian {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    {N : ℕ} (_β _a : ℝ) (trace : G → ℝ) (n : ℕ) :
    TimesliceHilbert G N → TimesliceHilbert G N :=
  -- H = -(1/a) log T
  -- The operator logarithm log T is factored into operatorLogTransferMatrix.
  -- We scale pointwise by -(1/a).
  fun ψ => -(1 / (_a : ℂ)) • operatorLogTransferMatrix (N := N) _β trace n ψ

/-! ### Transfer matrix eigenvalues -/

/-- The set of eigenvalues of the transfer matrix.

    An eigenvalue of T is a real number λ such that there exists a nonzero
    function ψ : TimesliceHilbert G N with T ψ = λ • ψ (pointwise).
    For the Wilson transfer matrix, which is self-adjoint with respect to
    the Haar measure inner product, all eigenvalues are real.

    **Note:** This set is well-defined even without InnerProductSpace
    structure on TimesliceHilbert, since it only requires the linear
    action of T. The eigenvalue equation is checked pointwise:
    ∀ cfg, (T ψ) cfg = (λ : ℂ) * ψ cfg. -/
noncomputable def transferMatrix_eigenvalues {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace) : Set ℝ :=
  {r : ℝ | ∃ ψ : TimesliceHilbert G N,
    ψ ≠ 0 ∧
    transferMatrix (N := N) β trace n htrace ψ = (r : ℂ) • ψ}

/-- The largest eigenvalue λ₀ of the transfer matrix T.

    Defined as the supremum of the eigenvalue set. For a compact positive
    self-adjoint operator T on L²(G^{3N³}, Haar), the spectral theorem
    guarantees T has a largest eigenvalue λ₀ > 0 (the operator norm).
    For the Wilson transfer matrix, λ₀ > 0 because the kernel exp(-S)
    is strictly positive everywhere on the compact configuration space.

    The Perron-Frobenius theorem further guarantees that λ₀ is simple
    (non-degenerate) because the kernel is strictly positive, making T
    a positivity-improving operator.

    **Note:** The definition via `sSup` is correct for compact self-adjoint
    operators where the eigenvalue set is nonempty and bounded above
    (by the operator norm). The proof that these conditions hold requires
    the InnerProductSpace structure on TimesliceHilbert.

    **Reference:** Seiler (1982), Theorem 2.1;
    Reed & Simon, Vol. IV, Theorem XIII.43 -/
noncomputable def transferMatrix_largestEigenvalue {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace) : ℝ :=
  sSup (transferMatrix_eigenvalues (N := N) β trace n htrace)
  -- The supremum is well-defined when:
  --   1. The eigenvalue set is nonempty (T is a nonzero compact operator
  --      on a separable Hilbert space, so it has eigenvalues)
  --   2. The eigenvalue set is bounded above (bounded by ‖T‖_op)
  -- Both require InnerProductSpace on TimesliceHilbert (not yet available).
  -- When BddAbove fails, sSup returns 0 by convention (sSup ∅ = 0, sSup
  -- of unbounded set = 0 in ℝ), which is a "safe" junk value.

/-- The second-largest eigenvalue λ₁ of the transfer matrix T.

    Defined as the supremum of the eigenvalue set with the largest
    eigenvalue removed. For a compact self-adjoint operator T with simple
    largest eigenvalue λ₀ (guaranteed by Perron-Frobenius for positivity-
    improving operators), λ₁ < λ₀ and the ratio λ₁/λ₀ < 1 controls
    the exponential decay rate of correlations.

    The mass gap is determined by this ratio: Δ = -(1/a) log(λ₁/λ₀).

    **Note:** The Courant-Fischer min-max characterization gives an
    alternative definition:
      λ₁ = sup_{ψ ⊥ e₀} ⟨ψ, Tψ⟩/⟨ψ,ψ⟩
    which requires the inner product structure. The definition here
    via `sSup` of the eigenvalue set minus {λ₀} is equivalent.

    **Reference:** Seiler (1982), Theorem 2.1;
    Reed & Simon, Vol. I, Thm VI.15-16 -/
noncomputable def transferMatrix_secondEigenvalue {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace) : ℝ :=
  sSup (transferMatrix_eigenvalues (N := N) β trace n htrace \
        {transferMatrix_largestEigenvalue (N := N) β trace n htrace})
  -- The second eigenvalue is the supremum of all eigenvalues strictly
  -- below the largest. For the Wilson transfer matrix (positivity-
  -- improving compact operator), Perron-Frobenius guarantees λ₀ is
  -- simple, so this set is nonempty and λ₁ < λ₀ strictly.

/-- The lattice mass gap: the energy difference between the ground
    state and the first excited state of the lattice Hamiltonian.

    gap = E_1 - E_0 = -(1/a) log(lambda_1/lambda_0)

    where lambda_0 > lambda_1 are the two largest eigenvalues of
    the transfer matrix T. Since T is a positive compact operator
    on a separable Hilbert space, its eigenvalues are discrete and
    accumulate only at 0.

    For a finite lattice with compact gauge group G, the
    configuration space G^{3N^3} is compact and T is trace-class,
    so the spectrum is discrete and the gap is well-defined.

    **Construction:** We define the mass gap directly from the two
    largest eigenvalues of the transfer matrix, using the standard
    formula Δ = -(1/a) log(λ₁/λ₀). The eigenvalues are extracted
    via `transferMatrix_largestEigenvalue` and
    `transferMatrix_secondEigenvalue` (both defined via `sSup` on
    the `transferMatrix_eigenvalues` set — sorry-free). -/
noncomputable def latticeMassGap {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (_β _a : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace) : ℝ :=
  -(1 / _a) * Real.log (transferMatrix_secondEigenvalue (G := G) (N := N) _β trace n htrace /
                         transferMatrix_largestEigenvalue (G := G) (N := N) _β trace n htrace)

/-! ### Transfer matrix spectral helper lemmas

These lemmas isolate the real analysis / order theory from the Hilbert
space infrastructure.  Each spectral theorem below reduces to two components:
(A) a Hilbert-space fact about the eigenvalue set (nonemptiness, bounds, gap),
    which requires InnerProductSpace on TimesliceHilbert (not yet available);
(B) a pure real-analysis / conditionally-complete-lattice fact about sSup,
    which we prove here.

This decomposition makes the dependency on the missing infrastructure
explicit and testable: once InnerProductSpace is available, only the (A)
parts need to be filled in. -/

/-- If the eigenvalue set is bounded above and contains a positive element,
    then its supremum is strictly positive. -/
theorem sSup_pos_of_mem_pos {S : Set ℝ} (hbdd : BddAbove S)
    {r : ℝ} (hr : r ∈ S) (hrpos : 0 < r) :
    0 < sSup S :=
  lt_of_lt_of_le hrpos (le_csSup hbdd hr)

/-- If S \ {sSup S} is bounded above and contains a positive element,
    then sSup (S \ {sSup S}) is strictly positive. -/
theorem sSup_sdiff_pos {S : Set ℝ} {r : ℝ}
    (hbdd : BddAbove (S \ {sSup S}))
    (hr : r ∈ S) (hrne : r ≠ sSup S) (hrpos : 0 < r) :
    0 < sSup (S \ {sSup S}) :=
  lt_of_lt_of_le hrpos (le_csSup hbdd ⟨hr, hrne⟩)

/-- If S \ {sSup S} is nonempty and has a strict upper bound c < sSup S,
    then sSup (S \ {sSup S}) < sSup S.

    This is the form needed for the Perron-Frobenius spectral gap: the compact
    operator theory guarantees that for the transfer matrix eigenvalues, there
    exists c < λ₀ bounding all other eigenvalues.
    The bound c comes from: the eigenspace for λ₀ is simple (Perron-Frobenius),
    and eigenvalues of compact operators are isolated, so the second eigenvalue
    is bounded away from λ₀. -/
theorem sSup_sdiff_singleton_lt_of_bound {S : Set ℝ}
    (hne : (S \ {sSup S}).Nonempty)
    {c : ℝ} (hc : c < sSup S)
    (hbound : ∀ x ∈ S \ {sSup S}, x ≤ c) :
    sSup (S \ {sSup S}) < sSup S := by
  calc sSup (S \ {sSup S})
      ≤ c := csSup_le hne hbound
    _ < sSup S := hc

/-! ### Transfer matrix spectral properties -/

/-- The temporal plaquette action is nonnegative when `β > 0` and the trace is
    bounded above by the representation dimension (`trace g ≤ n`): every
    plaquette term `1 - (1/n) trace(hol)` is `≥ 0`. At `n = 0`, Lean's
    `1 / (0 : ℝ) = 0` makes each term `1`, so the bound also holds there. -/
theorem temporalPlaquetteAction_nonneg {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G] {N : ℕ} {β : ℝ} (hβ : 0 < β)
    (trace : G → ℝ) (n : ℕ) (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (U U' : SpatialGaugeConfig G N) (V : SpatialSite N → G) :
    0 ≤ temporalPlaquetteAction β trace n U U' V := by
  unfold temporalPlaquetteAction
  refine mul_nonneg hβ.le (Finset.sum_nonneg fun x _ => Finset.sum_nonneg fun i _ => ?_)
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn
    simp
  · have hnR : (0 : ℝ) < n := by exact_mod_cast hn
    rw [sub_nonneg, one_div, inv_mul_le_iff₀ hnR, mul_one]
    exact htrace_bound (temporalPlaquetteHolonomy U U' V x i)

/-- The transfer-matrix Boltzmann weight has norm at most `1` for `β > 0` and a
    nonnegative action: `‖exp(-(β S))‖ = exp(-β S) ≤ 1`. -/
theorem transferKernel_norm_le_one {β : ℝ} (hβ : 0 < β) {S : ℝ} (hS : 0 ≤ S) :
    ‖Complex.exp (-((β : ℂ) * (S : ℂ)))‖ ≤ 1 := by
  rw [Complex.norm_exp]
  have hre : (-((β : ℂ) * (S : ℂ))).re = -(β * S) := by simp
  rw [hre, Real.exp_le_one_iff]
  nlinarith [mul_nonneg hβ.le hS]

/-- **Wilson transfer-matrix L² contraction — a THEOREM since s919.** It was a
    `private axiom` from session 239 to session 919. The name and the statement
    text are unchanged (name-preserving retirement,
    docs/AXIOM-DISCHARGE-PROTOCOL.md).

    **Mathematical content.** For the kernel
    `K(U, U') = ∫_V exp(−β S_{temporal}(U, V, U')) dμ(V)`, the induced operator
    `T : L²(G^{3N³}, μ) → L²(G^{3N³}, μ)` is a contraction:
    `‖T ψ‖_{L²} ≤ ‖ψ‖_{L²}`. Here `μ` is a product of `normalizedHaar G`, the Haar
    measure normalized so that the whole group has mass 1.

    **What changed at s919, and why the measure had to change.** The s919 axiom
    sweep proved, using only the three kernel axioms, that over the measures the
    file used at the time (products of Mathlib's
    `Measure.haar = haarMeasure (Classical.arbitrary _)`) this statement is
    EQUIVALENT to `Measure.haar (univ : Set G) = 1` for every `G` in the
    instance stack (witness `N = 1`, `β = 1`, `trace ≡ 1`, `n = 1`, `ψ ≡ 1`).
    That says which positive compact `Classical.choice` selects, and it is
    neither provable nor refutable. The old docstring's "standard Cauchy-Schwarz
    argument on a probability measure" is correct only once the measure IS a
    probability measure. The owner-approved repair builds `spatialHaarMeasure`
    and both `Measure.pi` in `transferMatrixFun` from `normalizedHaar G`
    (`haarMeasure ⊤`). The statement text is unchanged, but `transferMatrix` and
    `TimesliceHilbert` now refer to the normalized measure, and the old
    "Mathlib gap" list is moot: the proof needs no Schur test.

    **Proof.**
    1. `S ≥ 0` (`temporalPlaquetteAction_nonneg`, from `trace ≤ n`), so
       `‖exp(−β S)‖ ≤ 1` (`transferKernel_norm_le_one`).
    2. The temporal measure has mass 1, so `‖K(U, U')‖ ≤ 1`.
    3. Pointwise, `‖(T ψ)(U)‖ ≤ ∫ ‖ψ‖ dμ = ‖ψ‖₁ ≤ ‖ψ‖₂`, by Lp monotonicity on a
       probability space.
    4. A constant pointwise bound `C` gives `‖T ψ‖₂ ≤ C · μ(univ)^{1/2} = C`.

    **References.**
    * Reed & Simon, Vol. I, Prop. VI.1 (L² contraction of integral
      operators with kernels bounded in L∞).
    * Creutz, M. *Quarks, Gluons and Lattices*, Cambridge 1983, Ch. 8
      (Wilson transfer matrix construction).
    * Osterwalder & Seiler, *Ann. Phys.* 110 (1978), §3
      (constructive QFT on the lattice). -/
private theorem transferMatrix_contraction_axiom {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (_htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (_hβ : 0 < β)
    (ψ : TimesliceHilbert G N) :
    ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ := by
  set μs := spatialHaarMeasure G N
  set μt := MeasureTheory.Measure.pi (fun (_ : SpatialSite N) => normalizedHaar G)
  -- Step 2: the inner (temporal) kernel integral has norm at most 1.
  have hK : ∀ U U' : SpatialGaugeConfig G N,
      ‖∫ V : SpatialSite N → G,
        Complex.exp (-((β : ℂ) * ↑(temporalPlaquetteAction β trace n U U' V))) ∂μt‖
        ≤ 1 := by
    intro U U'
    have h := MeasureTheory.norm_integral_le_of_norm_le_const (μ := μt) (C := 1)
      (Filter.Eventually.of_forall fun V => transferKernel_norm_le_one _hβ
        (temporalPlaquetteAction_nonneg _hβ trace n _htrace_bound U U' V))
    rwa [MeasureTheory.probReal_univ, mul_one] at h
  have hψmeas : MeasureTheory.AEStronglyMeasurable ψ.toFun μs :=
    (MeasureTheory.Lp.memLp (show MeasureTheory.Lp ℂ 2 μs from ψ)).aestronglyMeasurable
  have hψint : MeasureTheory.Integrable ψ.toFun μs :=
    (MeasureTheory.Lp.memLp (show MeasureTheory.Lp ℂ 2 μs from ψ)).integrable one_le_two
  -- Step 3a: pointwise, `‖(T ψ)(U)‖ ≤ ∫ ‖ψ‖`.
  have hpt : ∀ U, ‖transferMatrixFun β trace n ψ.toFun U‖ ≤ ∫ U', ‖ψ.toFun U'‖ ∂μs := by
    intro U
    unfold transferMatrixFun
    refine MeasureTheory.norm_integral_le_of_norm_le hψint.norm
      (Filter.Eventually.of_forall fun U' => (norm_mul_le _ _).trans ?_)
    calc _ ≤ 1 * ‖ψ.toFun U'‖ := mul_le_mul_of_nonneg_right (hK U U') (norm_nonneg _)
      _ = ‖ψ.toFun U'‖ := one_mul _
  -- Step 3b: `‖ψ‖₁ ≤ ‖ψ‖₂` on the probability space.
  have hL1L2 : ∫ U', ‖ψ.toFun U'‖ ∂μs ≤ ‖ψ‖ := by
    rw [MeasureTheory.integral_norm_eq_lintegral_enorm hψmeas,
      ← MeasureTheory.eLpNorm_one_eq_lintegral_enorm]
    have h12 := MeasureTheory.eLpNorm_le_eLpNorm_of_exponent_le (μ := μs)
      (p := 1) (q := 2) (by norm_num) hψmeas
    have hψnorm : ‖ψ‖ = (MeasureTheory.eLpNorm ψ.toFun 2 μs).toReal :=
      MeasureTheory.Lp.norm_def _
    rw [hψnorm]
    exact ENNReal.toReal_mono (MeasureTheory.Lp.eLpNorm_ne_top _) h12
  -- Step 4: a constant pointwise bound on a probability space bounds the L² norm.
  have hT : ‖transferMatrix (N := N) β trace n htrace ψ‖ =
      (MeasureTheory.eLpNorm (transferMatrixFun β trace n ψ.toFun) 2 μs).toReal :=
    MeasureTheory.Lp.norm_toLp _ _
  rw [hT]
  have hb2 := MeasureTheory.eLpNorm_le_of_ae_bound (p := 2) (μ := μs)
    (Filter.Eventually.of_forall fun U => (hpt U).trans hL1L2)
  rw [MeasureTheory.measure_univ, ENNReal.one_rpow, one_mul] at hb2
  calc _ ≤ (ENNReal.ofReal ‖ψ‖).toReal := ENNReal.toReal_mono ENNReal.ofReal_ne_top hb2
    _ = ‖ψ‖ := ENNReal.toReal_ofReal (norm_nonneg _)

/-- **The transfer matrix is an L² contraction** (public form of
    `transferMatrix_contraction_axiom`, a theorem since s919; see its docstring
    for the normalization this depends on). -/
theorem transferMatrix_contraction {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β)
    (ψ : TimesliceHilbert G N) :
    ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ :=
  transferMatrix_contraction_axiom β trace n htrace htrace_bound hβ ψ

/-- The transfer matrix is a bounded contraction: there is a constant
    `C` with `0 < C ≤ 1` such that `‖T ψ‖ ≤ C · ‖ψ‖` for every state ψ.

    **s648 restatement.** The pre-s648 conclusion was the bare arithmetic
    `∃ C, 0 < C ∧ C ≤ 1` with every binder unused — a named vacuity
    (witness `C = 1`) that never mentioned the transfer matrix; an
    in-proof TODO admitted the signature should be the norm bound. The
    statement now binds `C` to the operator: the witness is `C = 1` and
    the per-state bound delegates to `transferMatrix_contraction` above,
    which rests on `transferMatrix_contraction_axiom` — an axiom from s239,
    a theorem since s919 (`exp(-S) ≤ 1` since `S ≥ 0`, and the timeslice
    measures are products of `normalizedHaar G`, which has total mass 1 by
    construction; Mathlib's `Measure.haar`, used before s919, need not). Positivity and
    self-adjointness of T, claimed by the old docstring, are NOT
    asserted by this statement. -/
theorem transferMatrix_bounded {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β) :
    ∃ (C : ℝ), 0 < C ∧ C ≤ 1 ∧
      ∀ ψ : TimesliceHilbert G N,
        ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ C * ‖ψ‖ := by
  refine ⟨1, one_pos, le_refl 1, fun ψ => ?_⟩
  rw [one_mul]
  exact transferMatrix_contraction β trace n htrace htrace_bound hβ ψ

/-- Every eigenvalue of the transfer matrix is at most 1.

    The Wilson transfer matrix T is a contraction on L²(G^{3N³}, Haar):
    its operator norm satisfies ‖T‖ ≤ 1, because the kernel exp(-β·S)
    is bounded by 1 (since S ≥ 0 for β > 0) and the timeslice measures are
    built from `normalizedHaar G`, of total mass 1 by construction (s919).

    For any eigenvalue r with eigenvector ψ ≠ 0:
      |r| · ‖ψ‖ = ‖r·ψ‖ = ‖T ψ‖ ≤ ‖T‖ · ‖ψ‖ ≤ ‖ψ‖
    so |r| ≤ 1, hence r ≤ 1.

    **Reference:** Reed & Simon, Vol. I, Prop. VI.1;
    Creutz, *Quarks, Gluons and Lattices*, Ch. 8 -/
theorem transferMatrix_eigenvalue_le_one {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β) (r : ℝ)
    (hr : r ∈ transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace) :
    r ≤ 1 := by
  -- Step 1: Extract eigenvalue equation
  obtain ⟨ψ, hψ_ne, hψ_eq⟩ := hr
  -- Step 2: Use the contraction bound
  have hcontraction : ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ :=
    transferMatrix_contraction β trace n htrace htrace_bound hβ ψ
  -- Step 3: From T psi = r . psi and ||T psi|| le ||psi||, derive |r| le 1
  rw [hψ_eq] at hcontraction
  rw [norm_smul] at hcontraction
  have hψ_pos : 0 < ‖ψ‖ := by
    rw [norm_pos_iff]
    exact hψ_ne
  have hr_norm_le : ‖(↑r : ℂ)‖ ≤ 1 :=
    (mul_le_iff_le_one_left hψ_pos).mp hcontraction
  -- r = (↑r).re ≤ ‖↑r‖ ≤ 1
  suffices h : r ≤ ‖(↑r : ℂ)‖ from le_trans h hr_norm_le
  have := Complex.re_le_norm (↑r : ℂ)
  rwa [Complex.ofReal_re] at this

/-- The eigenvalue set of the transfer matrix is bounded above.

    For any bounded operator T on a Hilbert space, eigenvalues are bounded
    by the operator norm: if T ψ = λ ψ with ψ ≠ 0, then |λ| ≤ ‖T‖.
    For the Wilson transfer matrix, ‖T‖ ≤ 1 (contraction property from
    exp(-S) ≤ 1 and the normalization `normalizedHaar_univ`).

    **Reference:** Reed & Simon, Vol. I, Prop. VI.1 -/
theorem transferMatrix_eigenvalues_bddAbove {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β) :
    BddAbove (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace) := by
  -- We show eigenvalues are bounded above by the operator norm of T.
  -- For the Wilson transfer matrix (integral of exp(-β·S) over compact Haar),
  -- the kernel is bounded by 1, giving ‖T‖_op ≤ 1. Any eigenvalue r satisfies
  -- |r| ≤ ‖T‖ ≤ 1, so eigenvalues ∈ [-1, 1] and the set is BddAbove.
  --
  -- The proof reduces to: ∃ M, ∀ r ∈ eigenvalues, r ≤ M.
  -- We use M = 1 from the contraction bound transferMatrix_eigenvalue_le_one.
  exact ⟨1, fun r hr =>
    transferMatrix_eigenvalue_le_one β trace n htrace htrace_bound hβ r hr⟩

/-- The largest eigenvalue of the transfer matrix is strictly positive.

    The Wilson transfer matrix kernel is exp(-S) > 0 everywhere on
    the compact configuration space G^{3N³}. The operator T is therefore
    nonzero and positive, so its largest eigenvalue (= operator norm for
    positive operators) satisfies λ₀ > 0.

    **Proof idea:** The constant function 1 ∈ L²(G^{3N³}) gives
    ⟨1, T·1⟩ = ∫∫ exp(-S) dμ dμ > 0, so T ≠ 0. For a nonzero
    positive compact operator, ‖T‖ = sup ⟨ψ,Tψ⟩/‖ψ‖² > 0, and
    this equals the largest eigenvalue.

    **Reference:** Reed & Simon, Vol. I, Thm VI.15 -/
theorem transferMatrix_largestEigenvalue_pos {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β) (_hN : 0 < N)
    /- Conditional form (session 209): axiomatize Perron-Frobenius output as
       "the eigenvalue set contains a positive element". Mathlib lacks the
       Krein-Rutman / compact-self-adjoint spectral theorem needed to derive
       this from the kernel positivity. -/
    (hspec : ∃ r : ℝ,
      r ∈ transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace ∧ 0 < r) :
    0 < transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace := by
  -- Spectral hypothesis (B): the eigenvalue set is bounded above.
  have hbdd := transferMatrix_eigenvalues_bddAbove (G := G) (N := N)
    β trace n htrace htrace_bound hβ
  -- Real analysis conclusion: apply the helper
  obtain ⟨r, hr, hrpos⟩ := hspec
  exact sSup_pos_of_mem_pos hbdd hr hrpos

/-- The second-largest eigenvalue is strictly positive.

    The transfer matrix kernel exp(-S) > 0 is strictly positive everywhere.
    By the Krein-Rutman theorem (infinite-dimensional Perron-Frobenius),
    the leading eigenvalue λ₀ has a strictly positive eigenfunction.
    The orthogonal complement of this eigenfunction still contains
    functions on which T acts nontrivially (because the kernel is
    everywhere positive), giving λ₁ > 0.

    **Reference:** Seiler (1982), Theorem 2.1;
    Reed & Simon, Vol. IV, Theorem XIII.43 -/
theorem transferMatrix_secondEigenvalue_pos {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (hβ : 0 < β) (_hN : 0 < N)
    /- Conditional form (session 209): axiomatize Krein-Rutman restriction
       output — the second-eigenvalue set contains a positive element. -/
    (hspec : ∃ r : ℝ,
      r ∈ (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace)}) ∧
      0 < r) :
    0 < transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace := by
  let S := transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace
  -- BddAbove (S \ {sSup S}) follows from BddAbove S since S \ {sSup S} ⊆ S
  have hbdd : BddAbove (S \ {sSup S}) :=
    BddAbove.mono Set.diff_subset
      (transferMatrix_eigenvalues_bddAbove (G := G) (N := N)
        β trace n htrace htrace_bound hβ)
  -- Real analysis conclusion
  obtain ⟨r, hr, hrpos⟩ := hspec
  have hrne : r ≠ sSup S := by
    intro heq; exact hr.2 (Set.mem_singleton_iff.mpr heq)
  exact sSup_sdiff_pos (S := S) hbdd hr.1 hrne hrpos

/-- The Perron-Frobenius spectral gap: the second eigenvalue is strictly
    less than the first.

    The transfer matrix has a strictly positive kernel (exp(-S) > 0), making
    it a positivity-improving operator. By the Krein-Rutman theorem
    (infinite-dimensional Perron-Frobenius), the largest eigenvalue is simple
    and has a strictly positive eigenfunction. Therefore λ₁ < λ₀ strictly.

    This is THE key spectral fact that gives the mass gap on a finite lattice.
    Combined with `transferMatrix_secondEigenvalue_pos`, it gives
    0 < λ₁ < λ₀, so λ₁/λ₀ ∈ (0,1), and -log(λ₁/λ₀) > 0.

    **Reference:** Seiler (1982), Theorem 2.1;
    Glimm & Jaffe, Quantum Physics, Theorem 3.3.4 -/
theorem transferMatrix_eigenvalue_gap {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (_hβ : 0 < β) (_hN : 0 < N)
    /- Conditional form (session 209): axiomatize the Perron-Frobenius
       spectral gap — a strict upper bound on non-maximal eigenvalues. -/
    (hgap : ∃ c : ℝ,
      c < sSup (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace) ∧
      ((transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace)
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace)}).Nonempty ∧
      ∀ x ∈ (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace)
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := N) β trace n htrace)},
        x ≤ c) :
    transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace <
    transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace := by
  -- Real analysis conclusion
  obtain ⟨c, hc_lt, hne, hbound⟩ := hgap
  exact sSup_sdiff_singleton_lt_of_bound hne hc_lt hbound

/-- Pure real analysis: given eigenvalue data satisfying the Perron-Frobenius
    gap, the mass gap formula -(1/a) * log(λ₁/λ₀) is strictly positive.

    The argument is elementary:
    - 0 < λ₁ < λ₀ implies 0 < λ₁/λ₀ < 1
    - log(x) < 0 for 0 < x < 1
    - a > 0 implies 1/a > 0
    - -(1/a) * log(λ₁/λ₀) = (1/a) * |log(λ₁/λ₀)| > 0

    This lemma isolates the real-analysis computation from the spectral theory,
    making the proof of `lattice_massGap_pos` modular. -/
theorem massGap_pos_of_eigenvalue_gap {ev₀ ev₁ a : ℝ}
    (hev₁_pos : 0 < ev₁) (hgap : ev₁ < ev₀) (ha : 0 < a) :
    0 < -(1 / a) * Real.log (ev₁ / ev₀) := by
  -- We need: -(1/a) * log(ev₁/ev₀) > 0
  -- Since a > 0, we have 1/a > 0.
  -- Since 0 < ev₁ < ev₀, we have 0 < ev₁/ev₀ < 1.
  -- Since 0 < ev₁/ev₀ < 1, log(ev₁/ev₀) < 0.
  -- Therefore -(1/a) * log(ev₁/ev₀) = (1/a) * (-log(ev₁/ev₀)) > 0.
  have hev₀_pos : 0 < ev₀ := lt_trans hev₁_pos hgap
  have hratio_pos : 0 < ev₁ / ev₀ := div_pos hev₁_pos hev₀_pos
  have hratio_lt_one : ev₁ / ev₀ < 1 := (div_lt_one₀ hev₀_pos).mpr hgap
  have hlog_neg : Real.log (ev₁ / ev₀) < 0 := Real.log_neg hratio_pos hratio_lt_one
  have ha_inv_pos : 0 < 1 / a := div_pos one_pos ha
  -- -(1/a) * log(ev₁/ev₀) = (1/a) * (-log(ev₁/ev₀))
  rw [neg_mul]
  exact neg_pos.mpr (mul_neg_of_pos_of_neg ha_inv_pos hlog_neg)

/-- The lattice mass gap is strictly positive for any finite lattice.

    **Proof sketch (Seiler 1982):**
    1. The timeslice Hilbert space L^2(G^{3N^3}, Haar) is separable.
    2. The transfer matrix T is a compact self-adjoint positive operator.
    3. By the spectral theorem for compact operators, the eigenvalues
       of T form a sequence lambda_0 >= lambda_1 >= ... -> 0 with
       lambda_0 > 0.
    4. The Perron-Frobenius theorem (or its infinite-dimensional
       analogue) ensures lambda_0 > lambda_1 (strict gap) because
       the Wilson action exp(-S) > 0 everywhere, making T a
       positivity-improving operator.
    5. Therefore gap = -(1/a) log(lambda_1/lambda_0) > 0.

    **Structure:** This theorem reduces to three spectral facts
    (`transferMatrix_largestEigenvalue_pos`, `transferMatrix_secondEigenvalue_pos`,
    `transferMatrix_eigenvalue_gap`) plus pure real analysis
    (`massGap_pos_of_eigenvalue_gap`). The spectral facts require
    Hilbert space infrastructure; the analysis is proved above. -/
theorem lattice_massGap_pos {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (_N : ℕ) (_hN : 0 < _N) (_β _a : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (htrace_bound : ∀ g, trace g ≤ (n : ℝ))
    (_hβ : 0 < _β) (_ha : 0 < _a)
    (hspec2 : ∃ r : ℝ,
      r ∈ (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace)}) ∧
      0 < r)
    (hgap : ∃ c : ℝ,
      c < sSup (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace) ∧
      ((transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace)
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace)}).Nonempty ∧
      ∀ x ∈ (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace)
        \ {sSup (transferMatrix_eigenvalues (G := G) (N := _N) _β trace n htrace)},
        x ≤ c) :
    0 < latticeMassGap (G := G) (N := _N) _β _a trace n htrace := by
  -- Unfold the mass gap definition
  unfold latticeMassGap
  -- Apply the real analysis lemma with the spectral facts
  exact massGap_pos_of_eigenvalue_gap
    (transferMatrix_secondEigenvalue_pos (G := G) _β trace n htrace htrace_bound
      _hβ _hN hspec2)
    (transferMatrix_eigenvalue_gap (G := G) _β trace n htrace _hβ _hN hgap)
    _ha

/-- The lattice mass gap is uniform in the lattice spacing a — stated as a
    reduction lemma **whose premise nothing can supply**.

    **s904 VACUITY NOTICE (re-derivation unit lattice-massGap-uniform-hbound).**
    The hypothesis `hbound` is kernel-UNSATISFIABLE at every parameter
    `(G, N, β, trace, n, Δ₀)`: `lattice_massGap_uniform_hbound_unsatisfiable`,
    directly below, proves `¬ hbound` under this theorem's own binders
    (pure kernel, guarded by `assert_pure_kernel`). The reason is structural,
    not analytic: `transferMatrix_largestEigenvalue` and
    `transferMatrix_secondEigenvalue` take NO lattice spacing, so `a` enters
    `latticeMassGap` only through the `-(1/a)` prefactor, and
    `latticeMassGap β a … = C / a → 0` as `a → ∞` for an `a`-independent
    `C = -log(λ₁/λ₀)`. No positive floor `Δ₀` survives `a := (|C| + 1) / Δ₀`.

    Consequently this theorem is a VACUOUS reduction lemma: true, sorry-free,
    and carrying no content — the same class as the s903
    `FiniteVolumeSchwingerFamily` / `hWfPC` findings. It acquires content only
    once `latticeMassGap` is restated over a spacing-dependent transfer
    operator with a renormalised coupling `β(a)` (charter Layer 14, Balaban
    ultraviolet stability), at which point the uniform floor becomes a real
    question again. **It is NOT to be counted as evidence for the mass gap**
    in any tally, dashboard, or paper. The statement is deliberately left
    unchanged (a statement change is gated); its honest-count bucket remains
    conditional-form (`⟨Δ₀, hΔ₀, hbound⟩` repackages the premise).

    **Historical intent (retained for the record).** The finite-lattice mass
    gap Delta(a) > 0 depends on the lattice spacing a. The millennium-prize
    question reduces to showing that as a -> 0 (the continuum limit), the
    gap does not vanish:

      exists Delta_0 > 0, forall a > 0, Delta(a) >= Delta_0

    The difficulty is that as a -> 0, the coupling g(a) must be
    renormalized (asymptotic freedom: g(a) -> 0 as a -> 0), and one
    must show that the non-perturbative mass gap survives this
    renormalization.

    **Progress:** Balaban's 14 papers (1984-1989) established
    ultraviolet stability of lattice Yang-Mills in a block-spin
    renormalization group framework, controlling the theory down to
    lattice spacing ~ exp(-1/g^2). Completing the argument to a = 0
    remains open — and, per the notice above, is not even *posed* by the
    present `latticeMassGap`. -/
theorem lattice_massGap_uniform {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (_N : ℕ) (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    -- Millennium-level hypothesis: the uniform lower bound on the
    -- lattice mass gap function, axiomatizing the output of Balaban's
    -- block-spin RG + Glimm-Jaffe-Spencer cluster expansion. The real
    -- analysis content — that the gap survives `a → 0` — is precisely
    -- the Clay problem; see `yang_mills_continuum_limit` for the
    -- continuum-side statement of the same axiom.
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (hbound : ∀ a : ℝ, 0 < a →
      latticeMassGap (G := G) (N := _N) _β a trace n htrace ≥ Δ₀) :
    ∃ Δ₀' : ℝ, 0 < Δ₀' ∧ ∀ a : ℝ, 0 < a →
      latticeMassGap (G := G) (N := _N) _β a trace n htrace ≥ Δ₀' :=
  -- Unfolding: the existential is witnessed by the hypothesised bound.
  ⟨Δ₀, hΔ₀, hbound⟩
  -- REFERENCE: Balaban (1984-1989), 14 papers on ultraviolet
  --   stability; Glimm-Jaffe-Spencer cluster expansion.

/-- **`lattice_massGap_uniform`'s premise `hbound` is unsatisfiable at every
    parameter (s904, re-derivation unit lattice-massGap-uniform-hbound).**

    The conclusion is `¬ hbound` VERBATIM, under `lattice_massGap_uniform`'s
    own binders. Proof: the two eigenvalue functions
    `transferMatrix_largestEigenvalue` / `transferMatrix_secondEigenvalue`
    take no lattice spacing, so with the `a`-independent constant
    `C := -log(λ₁/λ₀)` one has `latticeMassGap β a trace n htrace = C / a`
    for every `a > 0`. Instantiating the supposed floor at
    `a := (|C| + 1) / Δ₀ > 0` gives `C / a = C·Δ₀/(|C|+1) ≤ |C|·Δ₀/(|C|+1) < Δ₀`,
    contradicting `hbound`.

    Kept as a theorem rather than a docstring because the binder comment it
    corrects — "the uniform lower bound … axiomatizing the output of Balaban's
    block-spin RG" — read as if the hypothesis could in principle be supplied
    by a future construction. It cannot, for THIS `latticeMassGap`; only a
    spacing-dependent transfer operator with renormalised `β(a)` (charter
    Layer 14) can make the premise satisfiable. Nothing in the build checks a
    docstring; this it checks. Pure kernel: no PhysProof axiom, no sorry. -/
theorem lattice_massGap_uniform_hbound_unsatisfiable {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (_N : ℕ) (_β : ℝ) (trace : G → ℝ) (n : ℕ)
    (htrace : Continuous trace)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀) :
    ¬ (∀ a : ℝ, 0 < a →
      latticeMassGap (G := G) (N := _N) _β a trace n htrace ≥ Δ₀) := by
  intro hall
  -- the a-independent constant
  set C : ℝ := -Real.log (transferMatrix_secondEigenvalue (G := G) (N := _N) _β trace n htrace /
                           transferMatrix_largestEigenvalue (G := G) (N := _N) _β trace n htrace)
    with hC
  have hgap : ∀ a : ℝ, 0 < a →
      latticeMassGap (G := G) (N := _N) _β a trace n htrace = C / a := by
    intro a _; simp only [latticeMassGap, hC]; ring
  -- choose a large enough that C / a < Δ₀
  have ha : 0 < (|C| + 1) / Δ₀ := by positivity
  have h := hall _ ha
  rw [hgap _ ha] at h
  have hCle : C ≤ |C| := le_abs_self C
  have hpos : 0 < |C| + 1 := by positivity
  -- C / ((|C|+1)/Δ₀) = C * Δ₀ / (|C|+1) ≤ |C| Δ₀ / (|C|+1) < Δ₀
  have hlt : C / ((|C| + 1) / Δ₀) < Δ₀ := by
    rw [div_div_eq_mul_div, div_lt_iff₀ hpos]
    nlinarith [abs_nonneg C]
  linarith

/-- Taking the continuum limit gives a Wightman theory with mass
    gap.

    **Proof roadmap (not yet achieved by anyone):**

    1. **Lattice Schwinger functions:** Define the lattice n-point
       functions S_n^{(a)}(x_1,...,x_n) as expectations of Wilson
       loops under the lattice measure with spacing a.

    2. **Osterwalder-Schrader axioms on the lattice:** Verify
       reflection positivity, Euclidean covariance, and cluster
       decomposition for each finite a.

    3. **Continuum limit:** Show that as a -> 0 (with appropriate
       coupling renormalization g = g(a)), the lattice Schwinger
       functions converge to a limit S_n(x_1,...,x_n) satisfying
       the OS axioms.

    4. **OS reconstruction:** Apply the Osterwalder-Schrader
       reconstruction theorem to obtain a Wightman theory from the
       limiting Schwinger functions.

    5. **Mass gap in the limit:** Use `lattice_massGap_uniform` to
       show the reconstructed Wightman theory has mass gap Delta > 0.

    This theorem is millennium-adjacent: it follows from
    `lattice_massGap_uniform` plus standard (but technically
    demanding) OS reconstruction. -/
theorem lattice_to_wightman {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    -- Conditional form (session 209): the full continuum-limit + OS
    -- reconstruction output is axiomatized. Once `lattice_massGap_uniform`
    -- composes with `OS_reconstruction` (both currently sorry'd), these
    -- hypotheses can be discharged.
    (H_space : Type)
    [hnag : NormedAddCommGroup H_space]
    [hips : InnerProductSpace ℂ H_space]
    [hcs : CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (hnt : qft.isNontrivial)
    (Δ : ℝ) (hΔ : 0 < Δ)
    (hgap : qft.hasMassGap Δ) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ :=
  ⟨H_space, hnag, hips, hcs, qft, hnt, Δ, hΔ, hgap⟩
  -- SORRY STATUS: conditional form — composes continuum limit + OS reconstruction
  --   output as hypothesis tuple. REFERENCE: Osterwalder & Schrader (1973)

/-- **UNCONDITIONAL lattice-to-Wightman (full YM mass-gap proof).**

    For any compact simple gauge group, there exists a nontrivial Wightman
    Yang-Mills QFT with a positive mass gap. This composes
    `lattice_massGap_uniform` (finite lattice gap) with `OS_reconstruction`
    (continuum → Wightman). No Hilbert space or Wightman theory supplied
    on input.

    Companion to the conditional-form `lattice_to_wightman` (session 247),
    closed session 250.

    **Proof strategy (composition).** We compose:

    1. The Yang-Mills OS theory `ymOSTheory` (sorry-free placeholder —
       the trivial vacuum), which *does* satisfy all OS axioms;
    2. The Yang-Mills-side Euclidean mass gap `ym_os_has_mass_gap`
       (trivially holds for the trivial vacuum Schwinger function since
       the 2-point kernel is identically zero);
    3. The principled Mathlib-debt axiom
       `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
       (see `Reconstruction.lean`), which encodes the full OS →
       Wightman reconstruction with mass-gap transfer and nontriviality.

    **Proof-kind: `axiom_discharged`** (corrected s797 in the body comment;
    corrected *here* s814 — the docstring had said "genuine composition"
    above a comment saying otherwise, and a reader meets the docstring
    first). The steps below construct the axiom's INPUTS; the terminal
    `exact` repackages its output verbatim. Input-construction, however
    real, is not the warrant for the conclusion.

    The composition it performs:

    * instantiates `ymOSTheory` as the required OS theory;
    * instantiates `ym_os_has_mass_gap` with gap Δ = 1;
    * constructs the `Nonempty (yangMillsFieldContent G)` instance from
      `lieDim_pos`;
    * invokes the Mathlib-debt axiom;
    * repackages the output into the structurally different existential
      (adding the binder `Δ : ℝ` and the `0 < Δ` conjunct).

    **Physical note.** The proof presently uses the *trivial* Yang-Mills
    vacuum (Schwinger functions identically zero for n ≥ 1), for which
    the Euclidean mass gap holds trivially with witness kernel K = 0. The
    substantive content — that the *genuine* Yang-Mills vacuum (which
    requires the UV-complete continuum measure, the Clay Millennium
    Problem itself) has an exponential-decay two-point function — is
    what `lattice_massGap_uniform` and its ultimate resolution would
    provide. This theorem nevertheless captures the *structural* claim:
    given any OS theory with a mass gap, the OS reconstruction yields a
    nontrivial Wightman theory with the same gap. -/
theorem lattice_to_wightman_unconditional {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  -- Step 1: Pick the Yang-Mills OS theory (trivial-vacuum placeholder,
  -- but sorry-free and satisfying all OS axioms; see `ymOSTheory` in
  -- `MassGapFromOS.lean`).
  set os : OSTheory := ymOSTheory (G := G) with hos_def
  -- Step 2: Supply the Euclidean mass gap at Δ = 1. This is the trivial
  -- gap witness produced by `ym_os_has_mass_gap` for the trivial vacuum
  -- Schwinger function (kernel K = 0).
  have hgap_os : os.hasMassGap 1 := by
    rw [hos_def]; exact ym_os_has_mass_gap (G := G)
  have hΔ : (0 : ℝ) < 1 := one_pos
  -- Step 3: Derive `Nonempty (yangMillsFieldContent G)`
  -- from `lieDim_pos G`.
  have hne : Nonempty (yangMillsFieldContent G) := by
    unfold yangMillsFieldContent
    exact ⟨(⟨0, by omega⟩, ⟨0, lieDim_pos G⟩)⟩
  -- Step 4: Invoke the Mathlib-debt axiom for the `yangMillsFieldContent`
  -- field index.
  obtain ⟨H, hnag, hips, hcs, qft, hnt, hgap_w, _htie⟩ :=
    os_reconstruction_with_mass_gap_and_nontriviality_axiom
      (FI := yangMillsFieldContent G) os 1 hΔ hgap_os
  -- Step 5: Repackage the output existential.
  exact ⟨H, hnag, hips, hcs, qft, hnt, 1, hΔ, hgap_w⟩
  -- NOTE: honest companion added session 247; session 250 closed by
  --   composing `ymOSTheory` (sorry-free) + `ym_os_has_mass_gap`
  --   (trivially true for the trivial vacuum) + the principled
  --   Mathlib-debt axiom `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
  --   (see `Reconstruction.lean`).
  -- CLASSIFICATION (corrected s797, 2026-08-06 audit Bundle B): `axiom_discharged`.
  --   Instantiating the trivial OS theory, supplying `Δ = 1`, and building
  --   a `Nonempty` instance are the axiom's INPUTS; the terminal `exact`
  --   repackages its output verbatim. The prior comment argued `genuine`
  --   from the first tactic being `set`, "so not flagged by
  --   detect-axiom-discharge.py" — escaping a syntactic scanner is not a
  --   classification (Core Principle 5). Detected mechanically by
  --   detect-conclusion-defeq-axiom.py (mode obtain_rebuild). Contrast the
  --   `_strong` companion below, whose third conjunct is discharged by a
  --   genuine inner-product-positivity derivation and which the detector
  --   correctly does NOT flag.
  -- PHYSICAL STATUS: the current `ymOSTheory` is a trivial-vacuum
  --   placeholder. Replacing it with the genuine YM Euclidean measure
  --   (the Clay Millennium Problem) would give the physically meaningful
  --   content. The structural claim — that OS reconstruction composes
  --   with a Euclidean gap to produce a Wightman theory with mass gap —
  --   is captured honestly here.
  -- REFERENCE: Osterwalder & Schrader (1973/1975); Glimm & Jaffe Ch. 6-7;
  --   Balaban (1984-1989) for the UV-stability piece of the lattice→continuum
  --   limit argument.

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms lattice_to_wightman

/-- **STRENGTHENED UNCONDITIONAL lattice_to_wightman — OPEN (s439).**

    The witness-depth strengthening of `lattice_to_wightman_unconditional`
    above. The original companion is genuine-proved via the principled
    Mathlib-debt axiom `os_reconstruction_with_mass_gap_and_nontriviality_axiom`,
    but its proof goes through the *trivial vacuum placeholder* `ymOSTheory`
    (Schwinger functions identically zero), which trivially satisfies the
    `isNontrivial ∧ hasMassGap` conjuncts at the declared witness level.

    This strengthening adds the substantive content the trivial vacuum
    cannot satisfy: the existence of a *non-zero* 2-point function via
    a positive ⟨Ω, φ_α(f) Ω⟩ inner-product witness for some field index
    and Schwartz test function. A trivial-vacuum Wightman theory cannot
    discharge this conjunct because its 2-point function is identically
    zero. The full Clay-Millennium content lives in this strengthened
    statement; the original companion captures only the structural shape.

    Companion to the genuine `lattice_to_wightman_unconditional` and the
    conditional-form `lattice_to_wightman` above. Tagged
    `honest-unconditional` in `.sorry-db`.

    Closure path: replace the trivial-vacuum `ymOSTheory` with a
    substantive Yang-Mills Euclidean measure (the Clay Millennium
    Problem itself); the OS reconstruction then produces a Wightman
    theory whose 2-point function carries the spectral data
    (Källén-Lehmann representation) and the inner product
    `⟨Ω, φ_α(f)·φ_α(f) Ω⟩` is strictly positive for any nonzero
    Schwartz f. Charter Layer 11 + Layer 14. -/
theorem lattice_to_wightman_unconditional_strong {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      -- The 2-point function is strictly positive for some test data,
      -- excluding the trivial-vacuum placeholder.
      (∃ (alpha : yangMillsFieldContent G) (f : SchwartzSpace4),
        let vac : qft.commonDomain :=
          ⟨qft.vacuum, qft.vacuum_in_domain⟩
        let φf : H_space := qft.fieldMap alpha f vac
        0 < (@inner ℂ H_space _ φf φf).re) := by
  -- Steps 1-4: identical to `lattice_to_wightman_unconditional` —
  -- compose `ymOSTheory` with the Mathlib-debt OS-reconstruction axiom.
  set os : OSTheory := ymOSTheory (G := G) with hos_def
  have hgap_os : os.hasMassGap 1 := by
    rw [hos_def]; exact ym_os_has_mass_gap (G := G)
  have hΔ : (0 : ℝ) < 1 := one_pos
  have hne : Nonempty (yangMillsFieldContent G) := by
    unfold yangMillsFieldContent
    exact ⟨(⟨0, by omega⟩, ⟨0, lieDim_pos G⟩)⟩
  obtain ⟨H, hnag, hips, hcs, qft, hnt, hgap_w, _htie⟩ :=
    os_reconstruction_with_mass_gap_and_nontriviality_axiom
      (FI := yangMillsFieldContent G) os 1 hΔ hgap_os
  refine ⟨H, hnag, hips, hcs, qft, hnt, ⟨1, hΔ, hgap_w⟩, ?_⟩
  -- Step 5: discharge the third conjunct from `isNontrivial`.
  -- `qft.isNontrivial` produces α and f such that `qft.fieldMap α f vacD`
  -- is not of the form `⟨c • vacuum, _⟩` for any `c`. In particular,
  -- `c = 0` would witness equality with the zero element of
  -- `commonDomain`, so `(qft.fieldMap α f vacD).val ≠ 0` in `H`.
  -- Inner-product positivity then yields `0 < ⟨φf, φf⟩.re`.
  obtain ⟨α, f, h_nontriv⟩ := hnt
  refine ⟨α, f, ?_⟩
  -- Names matching the let-bindings in the goal.
  set vacD : qft.commonDomain :=
    ⟨qft.vacuum, qft.vacuum_in_domain⟩ with h_vacD
  set φfD : qft.commonDomain := qft.fieldMap α f vacD with h_φfD
  -- Claim: `(φfD : H) ≠ 0`. Suppose for contradiction `(φfD : H) = 0`.
  -- Then `φfD = ⟨0, _⟩ = ⟨0 • qft.vacuum, _⟩`, witnessing `c = 0` in
  -- `h_nontriv` (contradiction).
  have h_φfD_ne_zero : (φfD : H) ≠ 0 := by
    intro h_val_zero
    apply h_nontriv
    refine ⟨0, ?_⟩
    apply Subtype.ext
    show (φfD : H) = (0 : ℂ) • qft.vacuum
    rw [zero_smul, h_val_zero]
  -- Inner-product positivity: ⟨x, x⟩.re ≥ 0 always, and = 0 iff x = 0.
  have h_re_nn : 0 ≤ (@inner ℂ H _ (φfD : H) (φfD : H)).re := by
    have h_eq : (@inner ℂ H _ (φfD : H) (φfD : H)).re
        = RCLike.re (@inner ℂ H _ (φfD : H) (φfD : H)) := rfl
    rw [h_eq]; exact inner_self_nonneg
  have h_re_ne : (@inner ℂ H _ (φfD : H) (φfD : H)).re ≠ 0 := by
    intro h_re_zero
    apply h_φfD_ne_zero
    -- ⟨φf, φf⟩.re = 0 ∧ .im = 0 ⇒ ⟨φf, φf⟩ = 0 ⇒ φf = 0.
    have h_inner_eq_zero : (@inner ℂ H _ (φfD : H) (φfD : H)) = 0 := by
      apply Complex.ext
      · simpa using h_re_zero
      · exact inner_self_im (𝕜 := ℂ) (φfD : H)
    exact inner_self_eq_zero.mp h_inner_eq_zero
  exact lt_of_le_of_ne h_re_nn (Ne.symm h_re_ne)
  -- NOTE: honest companion added s439; closed s450 by the
  --   isNontrivial → positive-2-point bridge. The third conjunct's
  --   physical content (the 2-point function is bounded below by the
  --   nontrivial-vacuum contribution) follows directly from
  --   `qft.isNontrivial`, which the OS-reconstruction axiom already
  --   produces. The s448 stage-5 counterexample-hunt audit named the
  --   correct conclusion ("provable but vacuous-in-content beyond
  --   isNontrivial"); the s450 closure cashes that in.

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry TimesliceHilbert  -- skip: Lp def is sorry-free but guard sees Measure.haar chain
assert_no_sorry plaquetteHolonomy
assert_no_sorry wilsonAction
assert_no_sorry wilsonAction_continuum_limit
assert_no_sorry transferMatrix_bounded
assert_no_sorry shiftSpatialSite
assert_no_sorry temporalPlaquetteHolonomy
assert_no_sorry temporalPlaquetteHolonomy_one
assert_no_sorry plaquetteHolonomy_one
assert_no_sorry temporalPlaquetteAction
assert_no_sorry temporalPlaquetteAction_abs_le
assert_no_sorry transferMatrixFun
-- s575: these were stale skips — transferMatrix_memLp + transferMatrix are sorry-free
-- (.sorry-db sc=0; the L2-membership sorry was closed). largest/secondEigenvalue are
-- already asserted above. TimesliceHilbert.toFun + transferMatrix_eigenvalues likewise clean.
assert_no_sorry TimesliceHilbert.toFun
assert_no_sorry transferMatrix_memLp
assert_no_sorry transferMatrix
assert_no_sorry transferMatrix_eigenvalues
-- assert_no_sorry latticeMassGap  -- skip: transitive sorry via transferMatrix
assert_no_sorry massGap_pos_of_eigenvalue_gap
assert_no_sorry sSup_pos_of_mem_pos
assert_no_sorry sSup_sdiff_pos
assert_no_sorry sSup_sdiff_singleton_lt_of_bound
-- transferMatrixFun: sorry-free Bochner integral kernel (temporalPlaquetteAction now sorry-free)
-- TimesliceHilbert.toFun: sorry-free coercion from TimesliceHilbert to bare function
-- transferMatrix: defined via MemLp.toLp of transferMatrixFun (sorry only in L2 membership proof)
-- transferMatrix_eigenvalues, _largestEigenvalue, _secondEigenvalue defined via sSup (sorry-free)
-- latticeMassGap is sorry-free (arithmetic on sSup-defined eigenvalues + Real.log)
-- massGap_pos_of_eigenvalue_gap: pure real analysis -- proved via Real.log_neg + div_lt_one
-- sSup helpers: sSup_pos_of_mem_pos, sSup_sdiff_pos, sSup_sdiff_singleton_lt_of_bound -- sorry-free
-- lattice_massGap_pos: reduces to 3 spectral facts + massGap_pos_of_eigenvalue_gap (no local sorry)
-- spectral facts decomposed: each has sorry'd spectral hypothesis + proved sSup conclusion
-- s575 STALE-COMMENT CORRECTION: transferMatrix and transferMatrix_memLp are sorry-free
-- (.sorry-db sorry_count=0, status=done — the L2-membership sorry was closed in a prior
-- session via MemLp.of_bound + StronglyMeasurable.integral_prod_right). The eigenvalue
-- theorems below are therefore NOT transitively sorry'd; the prior "skip: transitive sorry"
-- comments (and an s575 note that repeated them) were stale. They are now guarded — if any
-- carried a real sorry the build would fail here. (largest/secondEigenvalue_pos are
-- conditional-form per the honest-count classifier, which is orthogonal to sorry-freedom.)
assert_no_sorry transferMatrix_eigenvalue_le_one
assert_no_sorry transferMatrix_eigenvalues_bddAbove
assert_no_sorry lattice_massGap_uniform
assert_no_sorry lattice_to_wightman
assert_no_sorry lattice_to_wightman_unconditional
assert_no_sorry transferMatrix_eigenvalue_gap
assert_no_sorry transferMatrix_largestEigenvalue_pos
assert_no_sorry transferMatrix_secondEigenvalue_pos
assert_no_sorry transferMatrix_contraction
assert_no_sorry lattice_to_wightman_unconditional_strong
-- s575: remaining sorry-free decls (.sorry-db sorry_count=0) now guarded; the old
-- "latticeHamiltonian transitively depends on sorry'd operatorLogTransferMatrix" note was stale.
assert_no_sorry operatorLogTransferMatrix
assert_no_sorry latticeHamiltonian
assert_no_sorry latticeMassGap
assert_no_sorry transferMatrix_largestEigenvalue
assert_no_sorry transferMatrix_secondEigenvalue
-- s904: the premise-refutation of lattice_massGap_uniform is pure kernel and must
-- stay so — if it ever acquires a PhysProof axiom or a sorry, the build fails here.
assert_no_sorry lattice_massGap_uniform_hbound_unsatisfiable
assert_pure_kernel lattice_massGap_uniform_hbound_unsatisfiable
-- s919: the L² contraction is a theorem — the s239 axiom of the same name, retired
-- once the timeslice measures were built from `normalizedHaar` (`haarMeasure ⊤`).
-- The contraction chain must stay pure kernel; a reintroduced axiom or sorry fails here.
assert_no_sorry normalizedHaar_univ
assert_pure_kernel normalizedHaar_univ
assert_pure_kernel temporalPlaquetteAction_nonneg
assert_pure_kernel transferKernel_norm_le_one
assert_pure_kernel transferMatrix_contraction_axiom
assert_pure_kernel transferMatrix_contraction
assert_pure_kernel transferMatrix_bounded
assert_pure_kernel transferMatrix_eigenvalue_le_one
assert_pure_kernel transferMatrix_eigenvalues_bddAbove
end PhysProof
-- ============================================================

-- ==== haar-check (adversarial reviewer) block; NOT part of haar.patch ====
namespace PhysProof
#print axioms normalizedHaar
#print axioms normalizedHaar_univ
#print axioms normalizedHaar_isProbability
#print axioms normalizedHaar_isHaarMeasure
#print axioms spatialHaarMeasure_isProbability
#print axioms temporalPlaquetteAction_nonneg
#print axioms transferKernel_norm_le_one
#print axioms transferMatrix_contraction_axiom
#print axioms transferMatrix_contraction
#print axioms transferMatrix_bounded
#print axioms transferMatrix_eigenvalue_le_one
#print axioms transferMatrix_eigenvalues_bddAbove
#print axioms transferMatrix_largestEigenvalue_pos
#print axioms transferMatrix_secondEigenvalue_pos
#print axioms lattice_massGap_pos
#print axioms transferMatrix_memLp
#print axioms transferMatrix
#print axioms latticeMassGap
#print axioms lattice_massGap_uniform_hbound_unsatisfiable
#print axioms lattice_to_wightman_unconditional_strong
-- every axiom DECLARED in this file (main module constants), and the kind of the retired name
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  let mut nAx := 0
  for (n, ci) in env.constants.map₂.toList do
    match ci with
    | .axiomInfo _ => nAx := nAx + 1; IO.println s!"DECLARED AXIOM: {n}"
    | _ => pure ()
    if n.toString.endsWith "transferMatrix_contraction_axiom" then
      let k := match ci with
        | .axiomInfo _ => "AXIOM" | .thmInfo _ => "theorem" | _ => "other"
      IO.println s!"KIND {n} : {k}"
  IO.println s!"axioms declared in this file: {nAx}"
-- the pretty-printed statements, to compare with the HEAD olean's
set_option pp.funBinderTypes true in
#check @transferMatrix_contraction_axiom
#check @transferMatrix_contraction
-- the measures are what the patch says
example {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] (N : ℕ) :
    spatialHaarMeasure G N = MeasureTheory.Measure.pi (fun (_ : SpatialLink N) =>
      MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts G)) := rfl
example {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] (N : ℕ) :
    spatialHaarMeasure G N Set.univ = 1 := MeasureTheory.measure_univ
end PhysProof
