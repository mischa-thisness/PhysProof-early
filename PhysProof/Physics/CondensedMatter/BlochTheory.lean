/- @dashboard
id: bloch_theory
label: Bloch Theory
phase: 1
difficulty: easy
blocks: band_gap
blockedBy: crystal_lattice
desc: Bloch waves, band structure E_n(k), direct and indirect band gaps
relevance: Band structure is the k-space decomposition that reveals spectral gaps in crystals. The band gap in condensed matter is the physical analogue of the mass gap in QFT — proving a spectral gap in a lattice Hamiltonian is a key step toward Yang-Mills.
diffRationale: 1 sorry (hasIndirectBandGap needs sup/inf). Clean mathematical definitions with BandStructure ordering axiomatized.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 8 | https://en.wikipedia.org/wiki/Solid_State_Physics_(book)
url: https://en.wikipedia.org/wiki/Bloch%27s_theorem
links:
  - Bloch's theorem | https://en.wikipedia.org/wiki/Bloch%27s_theorem | wiki
  - Brillouin zone | https://en.wikipedia.org/wiki/Brillouin_zone | wiki
  - Electronic band structure | https://en.wikipedia.org/wiki/Electronic_band_structure | wiki
  - Band gap | https://en.wikipedia.org/wiki/Band_gap | wiki
  - Reciprocal lattice | https://en.wikipedia.org/wiki/Reciprocal_lattice | wiki
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Mathlib: EuclideanSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/PiL2.html | mathlib
  - Asbóth et al., A Short Course on Topological Insulators | https://link.springer.com/book/10.1007/978-3-319-25607-8 | paper
  - nLab: Bloch's theorem | https://ncatlab.org/nlab/show/Bloch+theorem | edu
  - Ashcroft & Mermin, *Solid State Physics* | https://en.wikipedia.org/wiki/Solid_State_Physics_(book) | textbook
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Bloch's Theorem and Band Structure

## Research by Gemini

**What it is:** Formulates that the energy eigenstates for a particle in a periodic potential (like an electron in a crystal lattice) can be written as plane waves modulated by a periodic function. This leads to the formation of energy "bands" and "gaps."

**Role in PhysProof:** Found in your `CondensedMatter.BlochTheory` files. This represents finite-dimensional/lattice spectral theory. Structurally, proving band gaps for electrons in a lattice is a great "warm-up" theorem before tackling the infinite-dimensional QFT gap.

This file formalizes Bloch's theorem and the band structure of
crystalline solids. Bloch's theorem is the foundational result of
solid-state physics: it shows that electrons in a periodic potential
have wave functions labeled by a crystal momentum **k**, leading to
the band structure E_n(**k**) that determines whether a material is
a conductor, semiconductor, or insulator.

## Main definitions

* `PhysProof.BlochWave` -- a Bloch wave ψ_k(r) = e^{ik·r} u_k(r)
* `PhysProof.BandStructure` -- the energy bands E_n(k)
* `PhysProof.hasDirectBandGap` -- direct gap at a single k-point
* `PhysProof.hasIndirectBandGap` -- indirect gap (min over k)

## Physics context

Bloch's theorem states that the eigenstates of a periodic Hamiltonian
can be written as ψ_{n,k}(r) = e^{ik·r} u_{n,k}(r) where u has the
periodicity of the lattice. The quantum number k lives in the
[Brillouin zone](https://en.wikipedia.org/wiki/Brillouin_zone).
For each k, there are discrete energy levels E_n(k) forming
"bands" as k varies.

A [band gap](https://en.wikipedia.org/wiki/Band_gap) exists when the
maximum of band n (valence band) is strictly below the minimum of
band n+1 (conduction band) for ALL k in the Brillouin zone. This is
the indirect band gap. A direct band gap requires the extrema to occur
at the same k-point (relevant for optical transitions).

## Connection to Yang-Mills

The band gap in condensed matter is the physical analogue of the
[mass gap](https://en.wikipedia.org/wiki/Mass_gap) in quantum field
theory. Proving a spectral gap in a lattice Hamiltonian is a key
step toward the Yang-Mills mass gap — both involve showing the
spectrum of a Hamiltonian has a gap above the ground state.
-/

/- PLAIN
Picture a tall bookshelf where books can only rest on fixed shelves, never floating between them — and between two particular shelves there is a guaranteed empty band of height with nothing in it. This file pins down exactly that: electrons in a repeating crystal get sorted into stacked energy shelves (the bands), each one gently rising and dipping as you slide sideways along the crystal's momentum **k**. A **band gap** is the formal statement that the lowest point of the upper shelf still sits a clear distance Δ above the highest point of the shelf below, so no electron can occupy the forbidden in-between. When that empty band holds for every k, the material insulates; the same kind of unreachable gap, scaled up, is what the project chases in the Yang-Mills problem.
confidence: 78
breaks: Pictures only the bands-and-gap half; it omits the actual Bloch wave form psi_k = e^{ik.r} u_k, and draws the shelves as rigid levels rather than continuous dispersion bands.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="8" x2="12" y2="72" stroke="var(--text2)"/>
  <polyline points="9,12 12,8 15,12" stroke="var(--text2)"/>
  <path d="M14,22 Q40,19 72,22" stroke="var(--text2)"/>
  <path d="M14,30 Q22,39 30,38 Q50,33 72,29" stroke="var(--text2)"/>
  <line x1="14" y1="38" x2="72" y2="38" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <line x1="14" y1="50" x2="72" y2="50" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <path d="M14,57 Q40,57 52,50 Q60,54 72,57" stroke="var(--text2)"/>
  <path d="M14,66 Q40,69 72,66" stroke="var(--text2)"/>
  <line x1="40" y1="38" x2="40" y2="50" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="37,41 40,38 43,41" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="37,47 40,50 43,47" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Ashcroft & Mermin, Solid State Physics
  url: https://doi.org/10.1126/science.197.4305.753-a
  doi: 10.1126/science.197.4305.753-a
  cited_by: 1
  "Ch. 8: Bloch's theorem, crystal momentum, and the formation of energy bands in periodic potentials"

PAPER: Bloch 1929
  url: https://doi.org/10.1007/BF01339455
  doi: 10.1001/archderm.1929.02380200003001
  arxiv: 2008.11630v1
  abstract: In 1929 Felix Bloch suggested that the paramagnetic Fermi sea of electrons should make a spontaneous transition to a fully-magnetized state at very low densities, because the exchange energy gained by aligning the spins exceeds the enhancement in ...
  cited_by: 73
  open_access: https://doi.org/10.1038/s41567-020-1000-z
  "Uber die Quantenmechanik der Elektronen in Kristallgittern — original paper proving that electron wavefunctions in periodic potentials have the Bloch form"

TEXTBOOK: Ashcroft & Mermin, Solid State Physics
  url: https://doi.org/10.1126/science.197.4305.753-a
  doi: 10.1126/science.197.4305.753-a
  cited_by: 42
  "Ch. 12: direct and indirect band gaps, classification of conductors, semiconductors, and insulators"

TEXTBOOK: Kittel, Introduction to Solid State Physics
  url: https://doi.org/10.1063/1.3060399
  doi: 10.1063/1.3060399
  cited_by: 69
  "Ch. 7: energy bands, nearly-free-electron model, Brillouin zone boundaries"

PAPER: [Asbóth et al., A Short Course on Topological Insulators; Ashcroft & Mermin, Solid State Physics](https://link.springer.com/book/10.1007/978-3-319-25607-8)
  url: https://link.springer.com/book/10.1007/978-3-319-25607-8
  doi: 10.1007/978-3-319-25607-8
  cited_by: 863
-/

/- NARRATIVE
This file formalizes Bloch's theorem and electronic band structure, the foundational
framework explaining why some materials conduct electricity and others do not. Following
Ashcroft and Mermin's Solid State Physics (Chapters 8 and 12) and Bloch's original 1929
paper, the formalization defines BlochWave as a structure pairing a crystal momentum
vector k with a lattice-periodic function u_k, enforcing the periodicity condition u_k(r
+ R) = u_k(r) for all lattice vectors R. The BandStructure type then encodes the energy
dispersion E_n(k) with a built-in ordering axiom ensuring bands do not cross: E_n(k) <=
E_{n+1}(k) for all k. Two notions of band gap are distinguished: hasDirectBandGap
requires a gap at a single k-point (relevant for optical transitions in materials like
GaAs used in LEDs), while hasIndirectBandGap demands that the minimum of band n+1 over
all crystal momenta exceeds the maximum of band n by at least Delta, the condition that
classifies insulators and semiconductors. This indirect gap is the condensed-matter
analogue of the mass gap in quantum field theory, making the formalization a
lattice-scale warm-up for the Yang-Mills spectral gap problem that anchors the broader
PhysProof project. The module is fully sorry-free, with all definitions typechecking and
an assert_no_sorry guard on hasIndirectBandGap confirming no hidden gaps; deferred work
includes formalizing the Berry connection and Chern number as topological invariants of
the band structure, which awaits differential geometry infrastructure on the Brillouin
zone.
-/

import PhysProof.Physics.CondensedMatter.CrystalLattice
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false

namespace PhysProof

/-- A Bloch wave in d dimensions: psi_k(r) = e^{i k . r} u_k(r)
where u_k has the lattice periodicity.

Bloch's theorem (1928) states that the eigenstates of a Hamiltonian with
a periodic potential can always be written in this form. The crystal
momentum k lives in the Brillouin zone and labels the irreducible
representations of the translation group of the lattice. For each k,
there is a discrete tower of energy levels E_n(k) indexed by the band
index n, forming the band structure.

The Bloch wave decomposition is the Fourier transform adapted to periodic
potentials, generalizing the plane-wave basis of free space.

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 8;
Bloch, Z. Physik 52 (1928). -/
structure BlochWave (d : ℕ) (L : BravaisLattice d) where
  /-- Crystal momentum k in the Brillouin zone -/
  crystalMomentum : EuclideanSpace ℝ (Fin d)
  /-- The periodic part u_k -/
  periodicPart : EuclideanSpace ℝ (Fin d) → ℂ
  /-- u_k is periodic: u_k(r + R) = u_k(r) -/
  periodic : ∀ (r : EuclideanSpace ℝ (Fin d)) (n : LatticeSiteVec d),
    periodicPart (r + L.position n) = periodicPart r

/-- Band structure: energy as a function of band index and crystal momentum.

For a crystal with a periodic potential, the electronic energy levels
form bands E_n(k) indexed by:
- n : ℕ (the band index, starting from 0 = lowest band)
- k : BZ (the crystal momentum in the Brillouin zone) -/
structure BandStructure (d : ℕ) (L : BravaisLattice d) where
  /-- Energy of band n at crystal momentum k -/
  energy : ℕ → EuclideanSpace ℝ (Fin d) → ℝ
  /-- Bands are ordered: E_n(k) ≤ E_{n+1}(k) for all k -/
  ordered : ∀ (n : ℕ) (k : EuclideanSpace ℝ (Fin d)),
    energy n k ≤ energy (n + 1) k

/-- A direct band gap of size at least Delta at crystal momentum k between
bands n and n+1.

A direct band gap means that at a specific k-point, the energy difference
between the bottom of band n+1 and the top of band n is at least Delta > 0.
Direct band gaps are important for optical transitions: a photon can excite
an electron from the valence band to the conduction band without changing
the crystal momentum (vertical transition in the E-k diagram).

Materials with direct band gaps (e.g., GaAs) are used in LEDs and laser
diodes. Materials with indirect band gaps (e.g., Si) require phonon
assistance for optical transitions and are less efficient light emitters.

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 12. -/
def hasDirectBandGap {d : ℕ} {L : BravaisLattice d}
    (bs : BandStructure d L) (n : ℕ)
    (k : EuclideanSpace ℝ (Fin d)) (Δ : ℝ) : Prop :=
  0 < Δ ∧ bs.energy (n + 1) k - bs.energy n k ≥ Δ

/-- An indirect (global) band gap of size at least Delta between bands n
and n+1.

The indirect band gap requires E_{n+1}(k1) - E_n(k2) >= Delta for ALL
crystal momenta k1, k2 in the Brillouin zone. This is stronger than a
direct gap: the minimum of band n+1 over all k must be at least Delta
above the maximum of band n over all k. The minimum and maximum may occur
at different k-points (hence "indirect").

An indirect band gap Delta > 0 means the material is an insulator or
semiconductor: there are no electronic states in the energy interval
between the top of the valence band and the bottom of the conduction band.
This is the condensed-matter analogue of the mass gap in QFT.

-- gemini-suggest: Formalize the Berry connection A_n(k) = i <u_nk | grad_k | u_nk> and
-- the Chern number as a topological invariant of the band structure.
-- STATUS: DEFERRED — Requires differential geometry on Brillouin zone (Phase 2 infrastructure).

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 12. -/
def hasIndirectBandGap {d : ℕ} {L : BravaisLattice d}
    (bs : BandStructure d L) (n : ℕ) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∀ (k₁ k₂ : EuclideanSpace ℝ (Fin d)),
    bs.energy (n + 1) k₁ - bs.energy n k₂ ≥ Δ

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry hasIndirectBandGap
end PhysProof
-- ============================================================
