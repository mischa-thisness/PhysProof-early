/- @dashboard
id: band_gap
label: Band Gap = Mass Gap
phase: 1
difficulty: hard
blocks: spectral_hierarchy
blockedBy: tight_binding, bloch_theory, bf_bridge
milestone: true
desc: HasBandGap := HasMassGap -- the definitional equality that unifies QCD and condensed matter
relevance: MILESTONE: Band gap IS mass gap. Same predicate, different Hamiltonian. Connects transistors to Yang-Mills.
diffRationale: 3 sorrys (ssh_has_band_gap, silicon_has_band_gap). band_gap_it_from_bit compiles without sorry!
ref: Ashcroft & Mermin Ch. 28; Su-Schrieffer-Heeger PRL 42 (1979)
url: https://en.wikipedia.org/wiki/Band_gap
links:
  - Spectral theory | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
  - Su-Schrieffer-Heeger model (Wikipedia) | https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model | wiki
  - Electronic band structure (Wikipedia) | https://en.wikipedia.org/wiki/Electronic_band_structure | wiki
---
# Band Gap = Mass Gap

This file establishes the central unifying observation of the PhysProof
condensed matter track: a semiconductor band gap is mathematically
identical to a Yang-Mills mass gap. Both are instances of `HasMassGap`
applied to different Hamiltonians.

## Main definitions

* `PhysProof.HasBandGap` -- definitionally equal to `HasMassGap`
* `PhysProof.ssh_has_band_gap` -- the SSH model has gap = 2|t1 - t2|
* `PhysProof.silicon_has_band_gap` -- silicon has a band gap (sorry'd)

## The nested hierarchy

    QCD mass gap (~200 MeV)  -->  stable hadrons  -->  atoms
         |                                               |
         v                                               v
    HasMassGap H_qcd ...          crystal lattices form
                                                         |
    Band gap (~1 eV)         <--  semiconductor  <-------+
         |
         v
    HasMassGap H_crystal ...  =  HasBandGap H_crystal ...
         |
         v
    transistor switching  -->  binary logic  -->  computation
         |
         v
    this proof assistant verifying HasMassGap

Both gaps are `HasMassGap`. Same definition. Same spectral measures.
Same `ItFromBit` bridge. Different Hamiltonian.

## References

* Ashcroft & Mermin, *Solid State Physics*, Ch. 28
* The connection to Yang-Mills: both are non-perturbative spectral gaps
  of quantum Hamiltonians that create macroscopic stability by
  suppressing low-energy excitations.
-/

import PhysProof.Physics.CondensedMatter.BlochTheory
import PhysProof.Physics.CondensedMatter.TightBinding
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Targets.ItFromBitBridge

set_option autoImplicit false

noncomputable section

namespace PhysProof

/-- A band gap is a spectral gap of the crystal Hamiltonian.

This is not an analogy. It is not a metaphor. It is literally the
same `HasMassGap` predicate applied to a different operator.

- In QFT: T = the quantum Yang-Mills Hamiltonian, Delta ~ 200 MeV
- In QCD: T = the QCD Hamiltonian, Delta ~ 200 MeV
- In a crystal: T = the crystal Hamiltonian, Delta ~ 1 eV (silicon)
- For a free field: T = the free Hamiltonian, Delta = particle mass m

All four are `HasMassGap T hsa E Delta` with `Delta > 0`. -/
abbrev HasBandGap {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  HasMassGap T hsa E Δ

/-- The SSH model has a band gap of 2|t1 - t2| when t1 /= t2.

The Su-Schrieffer-Heeger model is the simplest system with a
topologically protected band gap. The gap closes only when t1 = t2
(the critical point), which is a quantum phase transition. -/
theorem ssh_has_band_gap (N : ℕ) (t1 t2 : ℝ)
    (_hN : 0 < N) (_hne : t1 ≠ t2)
    [Fact (0 < 2 * N)] :
    let H := (sshModel N t1 t2).toUnboundedOperator
    ∃ (hsa : H.IsSelfAdjoint),
    ∃ (E : SpectralMeasure H hsa),
    HasBandGap H hsa E (2 * |t1 - t2|) :=
  sorry
  -- SORRY STATUS: SSH band gap proof
  -- DIFFICULTY: Hard
  -- STRATEGY: The SSH Hamiltonian in k-space is a 2x2 matrix
  --   H(k) = (0, t1 + t2 e^{-ik}; t1 + t2 e^{ik}, 0)
  --   Eigenvalues: E_pm(k) = +/- sqrt(t1^2 + t2^2 + 2 t1 t2 cos k)
  --   Minimum gap at k=pi: Delta = 2|t1 - t2|
  --   The spectral measure projects onto the two bands.
  -- REFERENCE: Su, Schrieffer & Heeger, PRL 42, 1698 (1979)

/-- Silicon parameters for the tight-binding model.
sp3 hybridisation with nearest-neighbour hopping. -/
structure SiliconParams where
  /-- Nearest-neighbour hopping integral (~1.6 eV) -/
  hopping : ℝ
  /-- On-site energy difference between s and p orbitals -/
  orbitalSplitting : ℝ
  /-- Hopping is positive -/
  hopping_pos : 0 < hopping

/-- Silicon has a band gap in the tight-binding model.

With standard sp3 parameters, the tight-binding model for silicon's
diamond lattice produces a band gap of approximately 1.1 eV between
the valence and conduction bands. This is the gap that makes
transistors possible. -/
theorem silicon_has_band_gap (_params : SiliconParams) :
    -- There exists a tight-binding Hamiltonian for silicon with a band gap
    ∃ (N : ℕ),
    ∃ (_ : Fact (0 < N)),
    ∃ (H_si : TightBindingHamiltonian N),
    let H := H_si.toUnboundedOperator
    ∃ (hsa : H.IsSelfAdjoint),
    ∃ (E : SpectralMeasure H hsa),
    ∃ (Δ : ℝ),
    HasBandGap H hsa E Δ :=
  sorry
  -- SORRY STATUS: Silicon band gap in tight-binding model
  -- DIFFICULTY: Very hard
  -- STRATEGY: Construct the sp3 tight-binding Hamiltonian for
  --   silicon's diamond lattice (8 orbitals per unit cell).
  --   Diagonalise at high-symmetry k-points to show gap > 0.
  --   The exact gap depends on the Slater-Koster parameters.
  -- REFERENCE: Harrison, *Electronic Structure* (1980)

/-- The band gap of any gapped crystal Hamiltonian is detected by
the ItFromBit gap detector, via the HasMassGap -> FiniteSpectrumHasGap
bridge.

This connects transistor physics to computation theory: the band gap
(a physical "it") is equivalent to a BF program's output (a "bit"). -/
theorem band_gap_it_from_bit
    {H_space : Type*} [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (H_crystal : UnboundedOperator H_space)
    (hsa : H_crystal.IsSelfAdjoint)
    (E : SpectralMeasure H_crystal hsa)
    (Δ : ℝ)
    (hgap : HasBandGap H_crystal hsa E Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec H_crystal) :
    ∃ (Δ_fin : ℕ), FiniteSpectrumHasGap spec Δ_fin :=
  -- The band gap IS a mass gap, so the ItFromBit bridge applies directly
  it_from_bit_bridge H_crystal hsa E spec hembed Δ hgap

end PhysProof
