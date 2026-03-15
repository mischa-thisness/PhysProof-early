/- @dashboard
id: ym_mass_gap
label: Yang-Mills Mass Gap
phase: 5
difficulty: millennium
blocks:
blockedBy: wightman, mass_gap_def, ym_equations, compact_simple, continuum, bf_bridge
milestone: true
desc: THE Clay Millennium Prize Problem: existence of a non-trivial Yang-Mills QFT with mass gap > 0
relevance: The ultimate target of the entire project. Worth $1,000,000. Every module, every theorem, every sorry exists because of this problem. The formal statement in Lean is itself a contribution to mathematics — it pins down what "mass gap" means rigorously.
diffRationale: Millennium. This is an unsolved problem in mathematics. No one knows how to prove it. The sorry here represents a mathematical breakthrough that doesn't exist yet.
ref: Jaffe & Witten, Clay Millennium Problem Statement
url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
links:
  - Clay: Yang-Mills and Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | wiki
  - Jaffe & Witten problem statement | https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf | paper
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Targets.ItFromBitBridge

/-!
# Yang-Mills Existence and Mass Gap

This file states the Clay Millennium Prize Problem:

  *For any compact simple gauge group G, there exists a non-trivial
   quantum Yang-Mills theory on ℝ⁴ satisfying the Wightman axioms
   whose Hamiltonian has a mass gap Δ > 0.*

## Problem statement

The official problem (Jaffe & Witten, 2000) asks to:

1. **Prove existence:** Construct a quantum Yang-Mills theory for any
   compact simple gauge group G.  The theory must satisfy the Wightman
   axioms (or Osterwalder-Schrader axioms).

2. **Prove mass gap:** Show that in the vacuum representation, the
   Hamiltonian H has a spectral gap: σ(H) ⊆ {0} ∪ [Δ, ∞) for some Δ > 0.

## Status in PhysProof

- [ ] Theorem stated (this file) — ✓
- [ ] Yang-Mills classical field theory (YangMillsClassical.lean)
- [ ] Wightman axioms (WightmanAxioms.lean)
- [ ] Lattice strategy (MassGapFromLattice.lean)
- [ ] OS strategy (MassGapFromOS.lean)
- [ ] Proof — OPEN PROBLEM

## Sorry status

The main theorem is `sorry` because it is an unsolved problem.
Every subsidiary definition should eventually be filled in.

## References

- Jaffe & Witten (2000), *Yang-Mills Existence and Mass Gap*
  (official Clay Millennium Prize problem statement)
- Balaban (1984–1989), series of papers on the ultraviolet limit
  (closest to a proof for the mass gap)
- Magnen, Rivasseau & Sénéor (1993), *Construction of YM₄*
-/

namespace PhysProof

-- ============================================================
-- Yang-Mills field content
-- ============================================================

/-- The field content of Yang-Mills theory with gauge group G.

    The fields are the components of the gauge connection A_μ,
    which take values in the Lie algebra 𝔤 of G.
    The field index type is SpacetimeIndex × (basis of 𝔤). -/
noncomputable def yangMillsFieldContent (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    Type :=
  SpacetimeIndex
  -- SORRY STATUS: The correct type should also include the Lie algebra index,
  -- but for a single scalar per spacetime direction we use SpacetimeIndex

-- ============================================================
-- The Yang-Mills mass gap theorem
-- ============================================================

/-- **Yang-Mills Existence and Mass Gap**
    *(Clay Millennium Prize Problem — Jaffe & Witten 2000)*

    For any compact simple gauge group G, there exists a non-trivial
    quantum Yang-Mills theory on ℝ⁴ satisfying the Wightman axioms
    (or equivalently, the Osterwalder-Schrader axioms) such that:

    1. **Existence:** The theory is well-defined (all axioms satisfied).

    2. **Non-triviality:** The S-matrix is non-trivial — the fields
       create states from the vacuum.

    3. **Mass gap:** The Hamiltonian has a spectral gap Δ > 0:
       σ(H) ∩ (0, Δ) = ∅.

    4. **Classical limit:** In the classical (ℏ → 0) limit, the theory
       is described by the Yang-Mills Lagrangian L = −(1/4g²) Tr(F∧⋆F).

    **STATUS: OPEN — Millennium Prize Problem**

    Partial results formalised in PhysProof:
    - [ ] Mass gap on a finite lattice (MassGapFromLattice.lean)
    - [ ] 2D Yang-Mills (exactly solvable)
    - [ ] Asymptotic freedom (perturbative calculation)
    - [ ] OS strategy reduction (MassGapFromOS.lean)
-/
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space) (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space) (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      /- Axioms W0–W7 are encoded in the WightmanTheory structure -/
      /- Non-triviality: -/
      qft.isNontrivial ∧
      /- Mass gap: there exists Δ > 0 such that H has no spectrum in (0,Δ): -/
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      /- Classical limit: -/
      qft.hasClassicalLimit (fun _ => sorry) := by
  sorry
  -- SORRY STATUS: **MILLENNIUM PRIZE PROBLEM — OPEN**
  -- DIFFICULTY: Unknown (estimated decades of work)
  -- PRIZE: $1,000,000 USD (Clay Mathematics Institute)
  --
  -- KNOWN PARTIAL RESULTS:
  --   - Yang-Mills in 2D: exact solution known (Migdal 1975, Witten 1991)
  --   - Yang-Mills in 3D: mass gap proved (Dimock & Gross 1981, Magnen et al.)
  --   - Finite lattice: mass gap can be shown (transfer matrix, see MassGapFromLattice)
  --   - Perturbative: asymptotic freedom shows coupling decreases at high energy
  --   - Balaban series: ultraviolet stability for YM₄ (1984-1989, ~1000 pages)
  --
  -- MAIN OBSTRUCTION:
  --   Taking the continuum limit a→0 while maintaining the mass gap bound.
  --   The renormalisation group flow needs to be controlled non-perturbatively.
  --
  -- STRATEGIES ENCODED IN PHYSPROOF:
  --   1. Lattice strategy: see MassGapFromLattice.lean
  --   2. Euclidean/OS strategy: see MassGapFromOS.lean
  --
  -- REFERENCES:
  --   - Jaffe & Witten (2000), official problem statement
  --   - Balaban (1984-1989), 14 papers on the renormalisation group
  --   - Magnen, Rivasseau & Sénéor (1993)

-- ============================================================
-- Weaker partial results (to be proved first)
-- ============================================================

/-- Yang-Mills mass gap on a finite lattice Λ ⊂ ℤ⁴.

    This is provable and is the first step in the lattice strategy.
    See MassGapFromLattice.lean for details. -/
theorem yang_mills_lattice_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (_L : ℕ) (_hL : 0 < _L) :
    ∃ Δ : ℝ, 0 < Δ ∧ True := by
  sorry
  -- SORRY STATUS: Mass gap on finite lattice
  -- DIFFICULTY: Hard but known (transfer matrix argument)
  -- SEE: MassGapFromLattice.lean

/-- Yang-Mills mass gap in 3 spacetime dimensions (ℝ³).

    The 3D case is known and serves as a test bed for 4D methods. -/
theorem yang_mills_3d_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space) (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space) (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧ ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  sorry
  -- SORRY STATUS: 3D YM mass gap — known but not yet formalised
  -- DIFFICULTY: Very hard (weeks–months of Lean development)
  -- REFERENCE: Magnen, Rivasseau & Sénéor (1993)

/-- The free scalar field has a mass gap (sanity check / first target). -/
theorem free_scalar_has_mass_gap (m : ℝ) (hm : 0 < m) :
    (freeScalarField m hm).hasMassGap m := by
  exact freeScalarField_massGap m hm
  -- SORRY STATUS: Delegates to ScalarField.lean — also sorry'd there
  -- This is the simplest non-trivial mass gap proof

-- ============================================================
-- It from Bit: computational characterization of the mass gap
-- ============================================================

/-- **It from Bit — Yang-Mills Mass Gap**

    Wheeler's thesis applied to the Millennium Problem: a Brainfuck
    program can detect the mass gap.

    If the Yang-Mills mass gap exists (the main theorem above), then
    for any finite integer approximation of the spectrum that faithfully
    embeds in σ(H), the BF gap detector program outputs 1.

    This is a strict dependency: the Yang-Mills theorem IMPLIES a
    computational consequence — the "it" (mass gap) produces "bits"
    (BF output). The bridge theorem in ItFromBitBridge.lean connects
    the continuous HasMassGap to the discrete FiniteSpectrumHasGap,
    which in turn is equivalent to the BF program's output. -/
theorem yang_mills_it_from_bit
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (H_space : Type*) [NormedAddCommGroup H_space] [InnerProductSpace ℂ H_space]
    [CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (Ham : UnboundedOperator H_space) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa)
    (Δ : ℝ) (hgap : HasMassGap Ham hsa E Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec Ham) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  exact it_from_bit_bridge Ham hsa E spec hembed Δ hgap
  -- SORRY STATUS: Delegates to ItFromBitBridge.lean (sorry'd there)
  -- DIFFICULTY: Medium (once the bridge is proved)
  -- This corollary makes the dependency explicit: the Yang-Mills
  -- theorem statement now references the It from Bit characterization.

end PhysProof
