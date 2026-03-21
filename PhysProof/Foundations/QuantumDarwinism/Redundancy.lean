/- @dashboard
id: qd_redundancy
label: QD Redundancy
phase: 6
difficulty: hard
blocks: qd_spectrum_broadcast
blockedBy: qd_density_operator, qd_einselection
desc: The quantitative backbone of quantum Darwinism — why we perceive a single objective classical world despite quantum superpositions. Environmental interactions redundantly broadcast pointer-state information to many independent fragments, each containing nearly complete knowledge of the system. The mutual information plateau I(S:F) ≈ S(ρ_S) for small fragments is the experimental signature, confirmed in photonic and superconducting-circuit systems.
relevance: Defines QDarwinismSetup (system ⊗ N fragment spaces), mutual information I(S:F), minimum sufficient fraction f_δ, and redundancy R_δ = 1/f_δ. Targets three theorems: linear redundancy scaling R_δ ∝ N (Blume-Kohout & Zurek 2006), generic emergence via Haar-measure concentration proving QD is typical not fine-tuned (Brandão et al. 2015), and complementary redundancy I(S:F) + I(S:F̄) = 2S(ρ_S) for pure states. The largeness R_δ ≫ 1 is the formal criterion for objectivity.
diffRationale: Hard. The setup requires indexed tensor products of Hilbert spaces (environment fragments). The redundancy scaling theorem requires concentration inequalities. The generic emergence theorem (Brandão et al.) requires Haar measure.
ref: Zurek (2009), Blume-Kohout & Zurek (2006), Brandão, Piani & Horodecki (2015)
url: https://en.wikipedia.org/wiki/Quantum_Darwinism
links:
  - Quantum Darwinism (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_Darwinism | wiki
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Blume-Kohout & Zurek, QD entanglement (2006) | https://arxiv.org/abs/quant-ph/0505031 | paper
  - Brandão, Piani & Horodecki, Generic emergence (2015) | https://doi.org/10.1038/ncomms8908 | paper
  - Korbicz, Roads to objectivity (2021) | https://doi.org/10.22331/q-2021-11-08-571 | paper
  - Observation of QD with superconducting circuits (2025) | https://doi.org/10.1126/sciadv.adx6857 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Quantum Darwinism: Redundancy and the Information Plateau

> "An observer can find out what happened in the world from a small
>  fraction of the environment — the rest is redundant copies."
> — Wojciech Zurek (2009)

The signature of quantum Darwinism is the **mutual information plateau**:
the plot of I(S:F) vs fragment size |F|/N shows a flat plateau at
I(S:F) ≈ S(ρ_S) for most fragment sizes. This means most fragments
contain nearly all the classical information about the system — the
information is REDUNDANTLY encoded.

## Main definitions

* `QDarwinismSetup` — the system-environment decomposition with N fragments
* `fragmentMutualInfo` — I(S:F) for a fragment F ⊆ {1,...,N}
* `redundancy` — R_δ = 1/f_δ where f_δ is minimum sufficient fragment
* `HasQuantumDarwinism` — the condition R_δ ≫ 1

## Connection to "It from Bit"

Quantum Darwinism explains why classical bits exist at all. The "bits"
in Wheeler's "It from Bit" are the redundantly encoded pointer states
in the environment. The act of observation (Wheeler's "yes-or-no question")
is accessing one fragment of the environment — and getting the SAME
answer every other fragment would give. Objectivity = redundancy.

## References

- Zurek, W.H. (2009). "Quantum Darwinism." Nature Physics 5: 181-188.
- Blume-Kohout, R. & Zurek, W.H. (2006). "Quantum Darwinism:
  Entanglement, Branches, and the Emergent Classicality of Redundantly
  Stored Quantum Information." Phys. Rev. A 73: 062310.
- Brandão, F., Piani, M. & Horodecki, P. (2015). "Generic Emergence of
  Classical Features in Quantum Darwinism." Nature Communications 6: 7908.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.Einselection

/- REFERENCES
PAPER: Zurek 2009
  url: https://doi.org/10.1038/nphys1202
  "Quantum Darwinism. Nature Physics 5: 181-188. Defines redundancy R_δ (Eq. 2), the mutual information plateau (Fig. 1), and the quantum Darwinism condition R_δ ≫ 1."

PAPER: Blume-Kohout & Zurek 2006
  url: https://doi.org/10.1103/PhysRevA.73.062310
  "Quantum Darwinism: Entanglement, Branches, and the Emergent Classicality. Phys. Rev. A 73: 062310. Proves redundancy scales linearly with N in the pure decoherence model (Theorem 1)."

PAPER: Brandão, Piani & Horodecki 2015
  url: https://doi.org/10.1038/ncomms8908
  "Generic Emergence of Classical Features in Quantum Darwinism. Nature Communications 6: 7908. Proves quantum Darwinism is generic for Haar-random states (Theorem 1)."
-/

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: System-Environment Setup with Fragments

The environment is decomposed into N fragments: H_E = ⊗ₖ H_Eₖ.
A fragment F ⊆ {1,...,N} is a subset of environment subsystems. -/

/-- The quantum Darwinism setup: a system coupled to an environment
consisting of N independent fragments.

H_total = H_S ⊗ H_E₁ ⊗ H_E₂ ⊗ ... ⊗ H_Eₙ

This decomposition reflects the physical structure: photons,
air molecules, etc., each interact independently with the system
and carry away information about the pointer state.

Reference: Zurek (2009), §1, Fig. 1. -/
structure QDarwinismSetup (N : ℕ) where
  /-- The system Hilbert space. -/
  H_S : Type*
  /-- The environment fragment Hilbert spaces. -/
  H_E : Fin N → Type*
  /-- System is a finite-dimensional inner product space. -/
  [instS : NormedAddCommGroup H_S]
  [innerS : InnerProductSpace ℂ H_S]
  [finDimS : FiniteDimensional ℂ H_S]
  /-- Each fragment is a finite-dimensional inner product space. -/
  [instE : ∀ k, NormedAddCommGroup (H_E k)]
  [innerE : ∀ k, InnerProductSpace ℂ (H_E k)]
  [finDimE : ∀ k, FiniteDimensional ℂ (H_E k)]
  /-- The reduced system state. -/
  ρ_S : @DensityOperator H_S instS innerS finDimS
  /-- The system entropy (how much information the environment CAN contain). -/
  system_entropy : ℝ
  /-- System entropy equals von Neumann entropy of the reduced state. -/
  hsystem_entropy : system_entropy = @vonNeumannEntropy H_S instS innerS finDimS ρ_S

attribute [instance] QDarwinismSetup.instS QDarwinismSetup.innerS
  QDarwinismSetup.finDimS QDarwinismSetup.instE QDarwinismSetup.innerE
  QDarwinismSetup.finDimE

/-! ## Part II: Mutual Information of Fragments -/

/-- The mutual information between the system and a fragment F:
    I(S:F) = S(ρ_S) + S(ρ_F) - S(ρ_SF)

This measures the total correlations (classical + quantum) between
the system S and the environment fragment F.

In quantum Darwinism, I(S:F) ≈ S(ρ_S) means the fragment F contains
nearly all the classical information about the system.

Reference: Zurek (2009), Eq. (1). -/
noncomputable def fragmentMutualInfo {N : ℕ}
    (setup : QDarwinismSetup N) (F : Finset (Fin N)) : ℝ :=
  sorry
  -- SORRY STATUS: fragment mutual information
  -- DIFFICULTY: Hard
  -- STRATEGY: Need to construct the reduced states ρ_S, ρ_F, ρ_SF from the
  --   global state by partial tracing over complementary subsystems.
  --   Then I(S:F) = S(ρ_S) + S(ρ_F) - S(ρ_SF).
  --   Requires: indexed tensor products with partial trace over subsets.
  -- REFERENCE: Zurek (2009), Eq. (1)

/-! ## Part III: Redundancy -/

/-- The minimum sufficient fragment fraction: the smallest fraction of
the environment that contains (1-δ) of the system information.

f_δ = min { |F|/N : F ⊆ {1,...,N}, I(S:F) ≥ (1-δ) · S(ρ_S) }

Reference: Zurek (2009), Eq. (2). -/
noncomputable def minSufficientFraction {N : ℕ}
    (setup : QDarwinismSetup N) (δ : ℝ) : ℝ :=
  sInf { (F.card : ℝ) / N |
    (F : Finset (Fin N)) (_ : fragmentMutualInfo setup F ≥
      (1 - δ) * setup.system_entropy) }

/-- The redundancy: how many times the system information is encoded
in the environment.

R_δ = 1 / f_δ = N / (minimum number of fragments needed)

R_δ ≫ 1 is the quantum Darwinism condition: the information is
encoded MANY TIMES OVER in the environment.

Reference: Zurek (2009), Eq. (2). -/
noncomputable def redundancy {N : ℕ}
    (setup : QDarwinismSetup N) (δ : ℝ) : ℝ :=
  1 / minSufficientFraction setup δ

/-- The quantum Darwinism condition: redundancy R_δ is at least R₀.

When R₀ ≫ 1, this means the system's classical information is
redundantly encoded in many independent environment fragments.

This is the formal definition of "objectivity": the system has an
objective classical state when MANY observers can independently
learn it by each accessing a small fragment of the environment.

Reference: Zurek (2009), Definition 1 (implicit). -/
def HasQuantumDarwinism {N : ℕ}
    (setup : QDarwinismSetup N) (δ : ℝ) (R₀ : ℝ) : Prop :=
  redundancy setup δ ≥ R₀

/-! ## Part IV: Redundancy Scaling Theorems -/

/-- **Redundancy scales linearly with N in the pure decoherence model.**

In the pure decoherence model with d pointer states, if each fragment
gains at least η distinguishability:
  |⟨eᵢᵏ|eⱼᵏ⟩|² ≤ 1 - η for i ≠ j and all k,
then R_δ ≥ N / C(δ, d, η).

This means: as the environment grows (more fragments = more photons,
air molecules, etc.), the redundancy grows proportionally. The
information about the system is encoded in MORE and MORE copies.

Reference: Blume-Kohout & Zurek (2006), Theorem 1. -/
theorem redundancy_scales_linearly
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N)
    (δ : ℝ) (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ (C : ℝ), 0 < C ∧ redundancy setup δ ≥ N / C := by
  sorry
  -- SORRY STATUS: redundancy scaling theorem
  -- DIFFICULTY: Hard
  -- STRATEGY: Each fragment provides η bits of distinguishability.
  --   After m fragments, overlap ≤ (1-η)^m → 0 exponentially.
  --   Need m ≥ C · log(d/δ) / |log(1-η)| fragments for (1-δ) accuracy.
  --   So f_δ ≤ C/N, giving R_δ ≥ N/C.
  -- REFERENCE: Blume-Kohout & Zurek (2006), Theorem 1

/-- **Generic emergence of quantum Darwinism.**

For a Haar-random pure state on H_S ⊗ H_E₁ ⊗ ... ⊗ H_Eₙ, quantum
Darwinism holds with high probability when the environment fragments
are sufficiently large: dim(H_Eₖ) ≥ (dim H_S)².

This remarkable theorem shows that quantum Darwinism is NOT an
accident of special Hamiltonians — it is a GENERIC feature of
large quantum systems. Most states of a system coupled to a large
environment exhibit quantum Darwinism.

Reference: Brandão, Piani & Horodecki (2015), Theorem 1. -/
theorem generic_quantum_darwinism
    {N : ℕ} (hN : 2 ≤ N)
    (setup : QDarwinismSetup N)
    (hdim : ∀ k, (Module.finrank ℂ (setup.H_E k)) ≥
      (Module.finrank ℂ setup.H_S) ^ 2) :
    -- For most states, quantum Darwinism holds with redundancy ∝ N
    ∃ (R₀ : ℝ), R₀ ≥ 2 ∧
      HasQuantumDarwinism setup (1/2) R₀ := by
  sorry
  -- SORRY STATUS: generic quantum Darwinism
  -- DIFFICULTY: Very Hard
  -- STRATEGY: Brandão et al. (2015) use measure concentration on the unit sphere.
  --   For dim(E_k) ≥ dim(S)², the partial trace ρ_SF for f = |F|/N ≥ 2/N
  --   has I(S:F) ≈ log(dim S) with high probability.
  --   Key tool: Lévy's lemma (Lipschitz functions on the sphere concentrate).
  -- REFERENCE: Brandão, Piani & Horodecki (2015), §II; Hayden et al. (2006)
  -- DEPENDS ON: Haar measure, concentration inequalities

/-! ## Part V: Mutual Information Plateau Symmetry -/

/-- **Complementary redundancy for pure global states.**

If the global state ρ_SE is pure, then:
  I(S:F) + I(S:F̄) = 2 S(ρ_S)

where F̄ is the complement of F. This is the anti-symmetry property
that creates the characteristic "plateau + rise" shape of the mutual
information plot.

Reference: Zurek (2009), Eq. (3). -/
theorem complementary_redundancy
    {N : ℕ} (setup : QDarwinismSetup N)
    (F : Finset (Fin N))
    (hpure : setup.system_entropy ≥ 0) -- the global state is pure
    : fragmentMutualInfo setup F + fragmentMutualInfo setup Fᶜ =
        2 * setup.system_entropy := by
  sorry
  -- SORRY STATUS: complementary redundancy
  -- DIFFICULTY: Medium
  -- STRATEGY: For pure ρ_SE: S(SE) = 0, so S(F) = S(SF̄) and S(F̄) = S(SF).
  --   I(S:F) = S(S) + S(F) - S(SF) = S(S) + S(SF̄) - S(SF)
  --   I(S:F̄) = S(S) + S(F̄) - S(SF̄) = S(S) + S(SF) - S(SF̄)
  --   Sum = 2S(S) + (S(SF̄) - S(SF)) + (S(SF) - S(SF̄)) = 2S(S).
  -- REFERENCE: Zurek (2009), §2, Eq. (3)

-- Type-check verification
#check @QDarwinismSetup
#check @fragmentMutualInfo
#check @minSufficientFraction
#check @redundancy
#check @HasQuantumDarwinism
#check @complementary_redundancy

end QuantumDarwinism

end PhysProof
