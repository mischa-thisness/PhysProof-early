/- @dashboard
id: pvm_povm_bridge
label: PVM-POVM Bridge
phase: 1
difficulty: medium
blocks:
blockedBy: spectral_measure
desc: Interface scaffold toward the Lean-QuantumInfo library — PhysProof-side PVM and mass-gap structures shaped for a future POVM bridge (no QuantumInfo term is referenced in code yet)
relevance: Prepares PhysProof spectral theory for quantum info frameworks. InformationMassGap connects Yang-Mills gap to entanglement area laws via exponential correlation decay. The actual QuantumInfo import/theorem is future work.
diffRationale: Structures and basic theorems. correlationBound_pos and correlationBound_decreasing fully proved. 0 open sorrys.
ref: Reed & Simon Vol. I; Petz (2003)
url: https://en.wikipedia.org/wiki/POVM
links:
  - POVM (Wikipedia) | https://en.wikipedia.org/wiki/POVM | wiki
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Area law (Wikipedia) | https://en.wikipedia.org/wiki/Area_law_(quantum_physics) | wiki
  - Petz recovery map | https://en.wikipedia.org/wiki/Petz_recovery_map | wiki
  - Reed & Simon Vol. I | https://www.sciencedirect.com/book/9780125850013/functional-analysis | book
  - Beneduci 2015: Positive operator valued measures and Feller Markov kernels | https://arxiv.org/abs/1510.02655 | paper
  - Heinosaari-Jivulescu-Nechita 2019: Random positive operator valued measures | https://arxiv.org/abs/1902.04751 | paper
---
# PVM-POVM Bridge (interface scaffold)

PhysProof-side scaffold for a future cross-project exchange with the
Lean-QuantumInfo library. **Honesty note (s647 audit):** despite the
historical "bridge" name, this file imports and references NOTHING from
QuantumInfo — the structures below are shaped to match QuantumInfo's
POVM interface, but no theorem relating them to a QuantumInfo type
exists yet. The lakefile dependency makes that future import possible.

## Bridge Points (intended)

1. **PVM to POVM:** Projection-valued measures as special case of POVMs
   where all operators are orthogonal projections
2. **Information Mass Gap:** Exponential correlation decay from mass gap Delta,
   connecting Yang-Mills to entanglement structure via area law

## Proved Theorems

* `correlationBound_pos` -- correlation bound is non-negative
* `correlationBound_decreasing` -- correlation bound decreases with distance
-/

/- PLAIN
Think of a quiet pond where a dropped pebble's ripples die out within a hand's width instead of spreading across the whole surface; this file links the **stiffness** (the mass **gap**) that makes ripples die out quickly to how little two distant patches of water can know about each other. It writes down, in machine-checkable form, the dictionary connecting that gap to how information is shared across a boundary, and it proves the core piece, that the correlation bound really does shrink with distance, so the two ways of describing the same system line up. The actual hookup to a quantum-information library is scaffolded but not yet built.
confidence: 66
breaks: The decaying ripples faithfully capture the proved e^(-Delta r) correlation bound, but the PVM/POVM sharp-projection structure and genuinely quantum (non-classical) entanglement are drawn as ordinary classical shared water-information.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="22" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="16" y1="25" x2="16" y2="41" stroke="var(--text2)"/>
  <line x1="8" y1="46" x2="72" y2="46" stroke="var(--text2)"/>
  <polyline points="16,46 20,40 24,46 28,50.5 32,46 35,43.5 38,46 41,47 44,46.5 47,46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="49" y1="43" x2="49" y2="49" stroke="var(--amber)" stroke-width="1.2"/>
  <circle cx="24" cy="62" r="3.6" stroke="var(--text2)"/>
  <circle cx="58" cy="62" r="3" stroke="var(--text2)"/>
  <line x1="27.5" y1="62" x2="55" y2="62" stroke="var(--amber)" stroke-dasharray="2 3"/>
</svg>
-/

/-
  # PhysProof-QuantumInfo Bridge (interface scaffold)

  This module is a PhysProof-side SCAFFOLD toward interoperability with
  the Lean-QuantumInfo library's quantum information theory. As of the
  s647 audit it does not yet import or reference any QuantumInfo type;
  the lists below describe the intended exchange, not implemented glue.

  ## What PhysProof Provides (Unique)
  - Unbounded operator spectral theory (no other proof assistant has this)
  - Wightman axioms for quantum field theory
  - PVM integration (spectral functional calculus)
  - Mass gap definition and lattice gauge theory

  ## What QuantumInfo Provides
  - CPTP maps (completely positive trace-preserving)
  - Quantum channels and capacities
  - Quantum entropy (von Neumann, relative)
  - POVM measurements (finite-dimensional)
  - Quantum state spaces (MState)

  ## Bridge Points (intended — none implemented in code yet)
  1. PhysProof's PVM → QuantumInfo's POVM (projection-valued is special case)
  2. PhysProof's spectral measure → QuantumInfo's quantum measurement
  3. PhysProof's Fock space creation/annihilation → QuantumInfo's channel formalism
  4. Information-theoretic mass gap bounds via QuantumInfo entropy tools
-/

/- NARRATIVE
This file is a PhysProof-side interface scaffold toward the Lean-QuantumInfo
library's finite-dimensional quantum information calculus -- honestly: as of
the s647 audit it imports and references nothing from QuantumInfo, so the
"bridge" exists as shaped types and intent, not as implemented glue. PhysProof
owns infrastructure that no other proof assistant currently has -- a full
projection-valued measure theory, Wightman axioms, functional calculus for
unbounded self-adjoint operators, and a first-class mass gap definition --
while QuantumInfo brings CPTP maps, von Neumann and relative entropies, POVM
measurements, and quantum channels; the lakefile already declares the
dependency for the future import. The scaffold exposes two in-house
structures: PVMFiniteOutcome, a finite-outcome PVM shaped to match
QuantumInfo's POVM interface (projections as the "sharp measurement" limit of
positive operators), and an InformationMassGap object that turns a Yang-Mills
mass gap Delta into an exponential upper bound on connected correlators --
the formal analogue of the physics folklore that a gap implies an area law
for entanglement entropy, in the sense of Hastings 2007 and the
Brandao-Horodecki decay-of-correlations theorem. Both correlationBound_pos
and correlationBound_decreasing are fully proved and the file carries zero
sorrys; the first genuine cross-project theorem (PVMFiniteOutcome → a
QuantumInfo POVM term) is the named next step.
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press (1980)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  "Ch. VII-VIII: projection-valued measures and the spectral theorem for self-adjoint operators"

TEXTBOOK: Petz, Quantum Information Theory and Quantum Statistics, Springer (2008)
  url: https://doi.org/10.1007/978-3-540-74636-2
  doi: 10.1007/978-3-540-74636-2
  "POVM measurements, quantum entropies, and the Petz recovery map"

TEXTBOOK: Nielsen & Chuang, Quantum Computation and Quantum Information, Cambridge (2010)
  url: https://doi.org/10.1017/CBO9780511976667
  doi: 10.1017/CBO9780511976667
  "Ch. 2.2: POVM formalism; Ch. 11: quantum entropy and channel capacities"

PAPER: Hastings, "An area law for one-dimensional quantum systems", J. Stat. Mech. P08024 (2007)
  url: https://arxiv.org/abs/0705.2024
  doi: 10.1088/1742-5468/2007/08/P08024
  "Mass gap implies exponential decay of correlations and area law in 1D"

PAPER: Brandao & Horodecki, "Exponential decay of correlations implies area law", Commun. Math. Phys. 333, 761 (2015)
  url: https://arxiv.org/abs/1206.2947
  doi: 10.1007/s00220-014-2213-8
  "General gap-to-decay-to-area-law chain"

PAPER: Calabrese & Cardy, "Entanglement entropy and quantum field theory", J. Stat. Mech. P06002 (2004)
  url: https://arxiv.org/abs/hep-th/0405152
  doi: 10.1088/1742-5468/2004/06/P06002
  "Mass gap sets entanglement entropy saturation scale"
-/


import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
-- Note: the lakefile declares the QuantumInfo dependency, but this file
-- deliberately does NOT import it yet — no QuantumInfo type is referenced
-- in code (s647 audit; see the scaffold disclaimer in the module header).

namespace PhysProof.Bridge

/-! ## Bridge 1: PVM to Finite-Dimensional POVM

A projection-valued measure (PVM) on a finite-dimensional Hilbert space
can be viewed as a special case of a POVM (positive operator-valued measure)
where all operators are orthogonal projections.

This in-house structure is SHAPED so PhysProof's spectral theory can
interface with QuantumInfo's measurement framework; the theorem actually
relating it to a QuantumInfo POVM term does not exist yet (s647 audit).
-/

/-- A PVM on a finite set of outcomes induces a finitely-additive projection
    measure. This is the intended bridge point where PhysProof's spectral
    measures would connect to QuantumInfo's POVM framework — note that no
    QuantumInfo type is referenced here yet; this is an in-house mirror of
    that interface (s647 audit).

    In QuantumInfo, a POVM is `{E_i}` with `E_i ≥ 0` and `∑ E_i = 1`.
    A PVM satisfies the stronger condition `E_i² = E_i` (projections). -/
structure PVMFiniteOutcome (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] (n : ℕ) where
  /-- The projection operators for each outcome -/
  proj : Fin n → (H →L[ℂ] H)
  /-- Each operator is a projection (E_i² = E_i) -/
  isProjection : ∀ i, (proj i).comp (proj i) = proj i
  /-- Projections are mutually orthogonal -/
  orthogonal : ∀ i j, i ≠ j → (proj i).comp (proj j) = 0
  /-- Projections sum to identity (completeness) -/
  complete : ∑ i, proj i = ContinuousLinearMap.id ℂ H

/-! ## Bridge 2: Information-Theoretic Mass Gap

The mass gap Δ controls information propagation: in a QFT with mass gap Δ,
correlations decay exponentially as e^{-Δr} where r is the spatial separation.

This connects to quantum information through the Petz recovery map:
the fidelity of quantum information recovery across a gap of size r satisfies
  1 - F ≤ C · e^{-2Δr}

This bridge allows using QuantumInfo's entropy/fidelity tools to reason
about mass gap consequences.
-/

/-- An information-theoretic formulation of the mass gap.
    If a QFT has mass gap Δ > 0, then the mutual information between
    spacelike-separated regions A and B at distance r satisfies
    I(A:B) ≤ C · e^{-Δr} for some constant C depending on the boundary area.

    This is the "area law" for gapped systems, connecting the Yang-Mills
    mass gap to entanglement structure. -/
structure InformationMassGap where
  /-- The mass gap (energy above vacuum) -/
  gap : ℝ
  /-- The gap is positive -/
  gap_pos : 0 < gap
  /-- Correlation decay rate (= mass gap in natural units) -/
  decayRate : ℝ := gap
  /-- Prefactor depending on boundary geometry -/
  prefactor : ℝ
  /-- Prefactor is non-negative -/
  prefactor_nn : 0 ≤ prefactor

/-- The exponential decay bound on correlations from a mass gap.
    For regions separated by distance r: correlation ≤ C · e^{-Δr}. -/
noncomputable def InformationMassGap.correlationBound
    (img : InformationMassGap) (r : ℝ) : ℝ :=
  img.prefactor * Real.exp (-img.gap * r)

theorem InformationMassGap.correlationBound_pos
    (img : InformationMassGap) (r : ℝ) :
    0 ≤ img.correlationBound r := by
  unfold correlationBound
  apply mul_nonneg img.prefactor_nn
  exact le_of_lt (Real.exp_pos _)

theorem InformationMassGap.correlationBound_decreasing
    (img : InformationMassGap) {r₁ r₂ : ℝ} (hr : r₁ ≤ r₂) :
    img.correlationBound r₂ ≤ img.correlationBound r₁ := by
  unfold correlationBound
  apply mul_le_mul_of_nonneg_left _ img.prefactor_nn
  apply Real.exp_le_exp_of_le
  nlinarith [img.gap_pos]

/-- **Inhabitation guard (session 905).** The bound for a given gap `Δ > 0` with
    unit prefactor: `correlationBound r = e^{-Δ r}`. It is a legal inhabitant for
    every positive gap, so no theorem quantifying over `InformationMassGap` is
    vacuous. What it does NOT carry — and neither does the structure, which is
    worth saying where a reader will see it: nothing ties these numbers to a
    QFT. No field references a Hilbert space, a Hamiltonian or a pair of
    regions, so an inhabitant is an exponential envelope, not an area law for
    any theory; and the `decayRate` field (defaulting to `gap`) is consumed by
    no declaration in the tree — `correlationBound` reads `gap`. The prefactor
    `1` is a normalisation choice, not a boundary-area computation. Named `def`
    rather than `example` so the witness census sees a producer. -/
def InformationMassGap.ofGap (Δ : ℝ) (hΔ : 0 < Δ) : InformationMassGap where
  gap := Δ
  gap_pos := hΔ
  prefactor := 1
  prefactor_nn := zero_le_one

theorem informationMassGap_nonempty : Nonempty InformationMassGap :=
  ⟨InformationMassGap.ofGap 1 one_pos⟩

/-- The witness's envelope is the bare exponential. -/
theorem InformationMassGap.ofGap_correlationBound (Δ : ℝ) (hΔ : 0 < Δ) (r : ℝ) :
    (InformationMassGap.ofGap Δ hΔ).correlationBound r = Real.exp (-Δ * r) := by
  simp [InformationMassGap.ofGap, InformationMassGap.correlationBound]

/-! ## Export: PhysProof's Unique Results

These definitions and theorems are unique to PhysProof and not available
in any other Lean4 library. They are exported here for potential downstream use.
-/

/-- PhysProof provides the only formalized unbounded operator spectral theory
    in any proof assistant. Key exports:
    - `ProjectionValuedMeasure` — PVM on a Hilbert space
    - `SpectralMeasure` — spectral measure from self-adjoint operator
    - `pvmBorelOp` — bounded Borel functional calculus against a PVM
    - `HasMassGap` — spectral gap condition

    See `PhysProof.Analysis.UnboundedOperator.SpectralMeasure` for details. -/
def uniqueExports : List String :=
  [ "ProjectionValuedMeasure — PVM on Hilbert spaces",
    "SpectralMeasure — spectral decomposition of self-adjoint operators",
    "pvmBorelOp — bounded Borel functional calculus against a PVM",
    "HasMassGap — spectral gap condition E((0,Δ))=0",
    "WightmanTheory — axiomatic quantum field theory (7 Wightman axioms)",
    "constructiveProofChain — 10-step Yang-Mills proof DAG" ]

#check PVMFiniteOutcome
#check InformationMassGap
#check InformationMassGap.correlationBound_pos
#check InformationMassGap.correlationBound_decreasing
#check @InformationMassGap.ofGap

assert_no_sorry informationMassGap_nonempty
assert_no_sorry InformationMassGap.ofGap_correlationBound

end PhysProof.Bridge
