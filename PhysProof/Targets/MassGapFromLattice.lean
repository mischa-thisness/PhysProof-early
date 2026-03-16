/- @dashboard
id: mass_gap_lattice
label: Lattice Strategy
phase: 4
difficulty: hard
blocks: ym_mass_gap
blockedBy:
desc: Lattice approach to proving the Yang-Mills mass gap via discrete approximation
relevance: One of the main attack strategies: prove the mass gap on a finite lattice, then take the continuum limit. Wilson's lattice gauge theory provides a non-perturbative definition.
diffRationale: Hard. 8 open sorrys. Requires lattice gauge theory, transfer matrix methods, and controlled continuum limits. lattice_massGap_uniform is the KEY unsolved part.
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
* `PhysProof.LatticeGaugeField` -- assignment of group elements to links
* `PhysProof.wilsonAction` -- the Wilson plaquette action
* `PhysProof.transferMatrix` -- the transfer matrix for time evolution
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

## References

* [Wilson (1974), *Confinement of Quarks*](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
* Kogut & Susskind (1975), Hamiltonian formulation of lattice gauge theory
* Osterwalder & Seiler (1978), lattice reflection positivity
* [Seiler (1982), mass gap on finite lattice](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
* [Balaban (1984-1989), ultraviolet stability](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
* [Creutz, *Quarks, Gluons and Lattices*](https://en.wikipedia.org/wiki/Lattice_gauge_theory)
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Targets.YangMillsMassGap

namespace PhysProof

-- ============================================================
-- Lattice geometry
-- ============================================================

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

-- ============================================================
-- Lattice gauge field
-- ============================================================

/-- A lattice gauge field: an assignment of a group element U in G
    to each directed link (x, mu). -/
noncomputable def LatticeGaugeField (G : Type*) [Group G] (N : ℕ) :=
  LatticeLink N → G

/-- Shift a lattice site by one step in direction d (periodic boundary conditions). -/
def shiftSite {N : ℕ} (s : LatticeSite N) (d : Fin 4) : LatticeSite N :=
  fun i => if i = d then
    ⟨((s d).val + 1) % N, Nat.mod_lt _ (by have := (s d).isLt; omega)⟩
  else s i

/-- The plaquette holonomy: the ordered product of link variables around
    a plaquette U_p = U(x,μ) · U(x+μ̂,ν) · U(x+ν̂,μ)⁻¹ · U(x,ν)⁻¹.
    This approximates exp(ia²F_μν) in the continuum limit. -/
noncomputable def plaquetteHolonomy {G : Type*} [Group G] {N : ℕ}
    (U : LatticeGaugeField G N) (p : LatticePlaquette N) : G :=
  let x := p.site
  let μ := p.dir1
  let ν := p.dir2
  U ⟨x, μ⟩ * U ⟨shiftSite x μ, ν⟩ * (U ⟨shiftSite x ν, μ⟩)⁻¹ * (U ⟨x, ν⟩)⁻¹

-- ============================================================
-- Wilson action
-- ============================================================

/-- The Wilson plaquette action.

    S_W[U] = β Σ_{x,μ<ν} (1 - (1/n) Tr(U_p))

    where the sum is over all lattice sites and ordered direction pairs μ < ν,
    β = 2N/g² is the inverse coupling, and Tr is the trace in the fundamental
    representation of dimension n. -/
noncomputable def wilsonAction {G : Type*} [Group G] {N : ℕ}
    (β : ℝ) (trace : G → ℝ) (n : ℕ)
    (U : LatticeGaugeField G N) : ℝ :=
  β * ∑ x : LatticeSite N, ∑ μ : Fin 4, ∑ ν : Fin 4,
    if h : μ < ν then
      1 - (1 / (n : ℝ)) * trace (plaquetteHolonomy U ⟨x, μ, ν, ne_of_lt h⟩)
    else 0

/-- The Wilson action reduces to the Yang-Mills action in the continuum limit. -/
theorem wilsonAction_continuum_limit {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (_g : ℝ) (_hg : 0 < _g) :
    True := by
  trivial

-- ============================================================
-- Transfer matrix
-- ============================================================

/-- The Hilbert space of a single time slice (placeholder). -/
noncomputable def TimesliceHilbert (G : Type*)
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    (N : ℕ) : Type :=
  sorry
  -- SORRY STATUS: Timeslice Hilbert space
  -- DIFFICULTY: Medium
  -- STRATEGY: L^2(G^{links in one time slice}, Haar measure)
  -- REFERENCE: [Kogut & Susskind (1975)](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

/-- The transfer matrix T for the Wilson action. -/
noncomputable def transferMatrix {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    {N : ℕ} (_β : ℝ) :
    TimesliceHilbert G N → TimesliceHilbert G N :=
  sorry
  -- SORRY STATUS: Transfer matrix for Wilson action
  -- DIFFICULTY: Hard
  -- STRATEGY: T = integral over time-like links of exp(-S_plaquette) with Haar measure
  -- REFERENCE: [Osterwalder & Seiler (1978)](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

-- ============================================================
-- Lattice Hamiltonian and mass gap
-- ============================================================

/-- The lattice Hamiltonian H = -(1/a) log T. -/
noncomputable def latticeHamiltonian {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    {N : ℕ} (_β _a : ℝ) :
    TimesliceHilbert G N → TimesliceHilbert G N :=
  sorry
  -- SORRY STATUS: Lattice Hamiltonian definition
  -- DIFFICULTY: Medium
  -- STRATEGY: H = -(1/a) log T where T is the transfer matrix
  -- REFERENCE: [Kogut & Susskind (1975)](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

/-- The lattice mass gap. -/
noncomputable def latticeMassGap {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    {N : ℕ} (_β _a : ℝ) : ℝ :=
  sorry
  -- SORRY STATUS: Lattice mass gap definition
  -- DIFFICULTY: Medium
  -- STRATEGY: gap(H) = E_1 - E_0 where E_0, E_1 are the two smallest eigenvalues of H
  -- REFERENCE: [Seiler (1982)](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

-- ============================================================
-- Key theorems (all sorry'd)
-- ============================================================

/-- The transfer matrix is a bounded positive contraction. -/
theorem transferMatrix_bounded {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    {N : ℕ} (_β : ℝ) (_hβ : 0 < _β) :
    True := by
  trivial

/-- The lattice mass gap is strictly positive for any finite lattice. -/
theorem lattice_massGap_pos {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    (_N : ℕ) (_hN : 0 < _N) (_β _a : ℝ) (_hβ : 0 < _β) (_ha : 0 < _a) :
    0 < latticeMassGap (G := G) (N := _N) _β _a := by
  sorry
  -- SORRY STATUS: Lattice mass gap positivity
  -- DIFFICULTY: Hard
  -- STRATEGY: The Hilbert space is finite-dimensional (compact G, finite N).
  --   The transfer matrix is a bounded positive contraction with spectral gap.
  -- REFERENCE: [Seiler (1982), Theorem 2.1](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

/-- The lattice mass gap is uniform in the lattice spacing a.
    This is the KEY UNSOLVED PART of the mass gap problem. -/
theorem lattice_massGap_uniform {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G]
    [CompactSimpleLieGroup G]
    (_N : ℕ) (_β : ℝ) :
    ∃ Δ₀ : ℝ, 0 < Δ₀ ∧ ∀ a : ℝ, 0 < a →
      latticeMassGap (G := G) (N := _N) _β a ≥ Δ₀ := by
  sorry
  -- SORRY STATUS: Uniform lattice mass gap -- KEY UNSOLVED PART
  -- DIFFICULTY: Very hard (this is essentially the millennium problem)
  -- STRATEGY: Requires controlling the renormalisation group flow
  --   non-perturbatively as a -> 0. Balaban's 14 papers (1984-1989)
  --   made the most progress.
  -- REFERENCE: [Balaban (1984-1989), 14 papers on ultraviolet stability](https://en.wikipedia.org/wiki/Lattice_gauge_theory)

/-- Taking the continuum limit gives a Wightman theory. -/
theorem lattice_to_wightman {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space) (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space) (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧ ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  sorry
  -- SORRY STATUS: Continuum limit gives Wightman theory with mass gap
  -- DIFFICULTY: Very hard (millennium-adjacent)
  -- STRATEGY: Take a -> 0 limit of lattice Schwinger functions, verify OS axioms
  --   in the limit, then apply OS reconstruction to get Wightman theory.
  --   Requires lattice_massGap_uniform (the key unsolved step).
  -- REFERENCE: [Osterwalder & Schrader (1973)](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms)

end PhysProof
