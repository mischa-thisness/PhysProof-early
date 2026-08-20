/- @dashboard
id: qd_redundancy
label: QD Redundancy
phase: 9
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

* `QDarwinismSetup` — the system-environment decomposition with N fragments,
  including entropy oracles S_fragment and S_system_fragment
* `fragmentMutualInfo` — I(S:F) = S(ρ_S) + S(ρ_F) - S(ρ_SF)
* `redundancy` — R_δ = 1/f_δ where f_δ is minimum sufficient fragment
* `HasQuantumDarwinism` — the condition R_δ ≫ 1
* `PureGlobalState` — axiom for pure global states: S(F) = S(SF̄)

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

/- PLAIN
Imagine a breaking-news story photocopied onto many flyers scattered across town: pick up any single flyer and you learn nearly the whole story, so the truth is **objective** precisely because it is copied so many times. This file pins that down. It measures how much of the original story each scattered copy carries (the **mutual information**), counts how many independent copies exist (the **redundancy**), and proves that the number of redundant copies grows in step with how big the environment is. It also proves a balance law: a fragment and everything it leaves out together always account for the full original.
confidence: 70
breaks: The flyer renders the copied content as plain classical text, hiding that the mutual information mixes quantum with classical correlations, that the entropies are axiomatized oracle inputs rather than derived, and that the 'copies appear generically' result is conditional on an unproved Haar-concentration premise (the lone amber copy).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="32" y="33" width="16" height="15" rx="1.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="35" y1="39" x2="45" y2="39" stroke="var(--green)" stroke-width="1.2"/>
  <line x1="35" y1="43" x2="43" y2="43" stroke="var(--green)" stroke-width="1.2"/>
  <line x1="40" y1="33" x2="38" y2="14" stroke="var(--text2)"/>
  <line x1="48" y1="38" x2="62" y2="22" stroke="var(--text2)"/>
  <line x1="48" y1="43" x2="62" y2="53" stroke="var(--text2)"/>
  <line x1="40" y1="48" x2="38" y2="66" stroke="var(--text2)"/>
  <line x1="32" y1="41" x2="16" y2="40" stroke="var(--text2)"/>
  <rect x="33" y="6" width="10" height="7" rx="1" stroke="var(--green)"/>
  <rect x="62" y="18" width="10" height="7" rx="1" stroke="var(--green)"/>
  <rect x="62" y="50" width="10" height="7" rx="1" stroke="var(--green)"/>
  <rect x="6" y="36" width="10" height="7" rx="1" stroke="var(--green)"/>
  <rect x="33" y="66" width="10" height="7" rx="1" stroke="var(--amber)"/>
</svg>
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.Einselection
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Zurek 2009
  url: https://doi.org/10.1038/nphys1202
  doi: 10.1103/physics.2.54
  arxiv: 1001.2563v1
  abstract: These TASI lectures consider low mass hidden sectors from Hidden Valleys, Quirks and Unparticles. We show how each corresponds to a different limit of the same class of models: hidden sectors with non-abelian gauge groups with mass gaps well below...
  open_access: https://arxiv.org/pdf/1001.2563v1
  "Quantum Darwinism. Nature Physics 5: 181-188."

PAPER: Blume-Kohout & Zurek 2006
  url: https://doi.org/10.1103/PhysRevA.73.062310
  doi: 10.1103/physreva.73.062310
  cited_by: 152
  "Quantum Darwinism: Entanglement, Branches, and the"

PAPER: Brandão, Piani & Horodecki 2015
  url: https://doi.org/10.1038/ncomms8908
  doi: 10.1038/ncomms8908
  cited_by: 97
  "Generic Emergence of Classical Features in Quantum"

PAPER: Zurek (2009), Eq. (1)
  url: https://doi.org/10.1103/physics.2.54
  doi: 10.1103/physics.2.54

PAPER: Blume-Kohout & Zurek (2006), Theorem 1
  url: https://doi.org/10.1103/physrevlett.101.240405
  doi: 10.1103/physrevlett.101.240405
  cited_by: 67

PAPER: Brandão, Piani & Horodecki (2015), §II; Hayden et al. (2006)
  url: https://doi.org/10.1038/ncomms8908
  doi: 10.1038/ncomms8908
  cited_by: 97

PAPER: Zurek (2009), §2, Eq. (3)
  url: https://doi.org/10.1103/physics.2.54
  doi: 10.1103/physics.2.54
-/

/- NARRATIVE
This file formalizes quantum Darwinism -- the theory explaining why we perceive a single,
objective classical world even though quantum mechanics allows superpositions:
information about a quantum system gets redundantly copied into many independent
fragments of its environment, so that any observer accessing even a small piece learns
the same classical answer. The formalization follows Zurek's 2009 framework, defining the
system-environment decomposition (H_S tensored with N fragment spaces), the mutual
information I(S:F) = S(rho_S) + S(rho_F) - S(rho_SF) between the system and a fragment
subset F, and the redundancy R_delta = 1/f_delta measuring how many times the system's
information is independently encoded. Entropy oracles axiomatize the von Neumann
entropies of reduced states, sidestepping the need for indexed tensor products and
partial traces that lack Mathlib infrastructure, while preserving the algebraic structure
needed for the key results. The redundancy scaling theorem (Blume-Kohout and Zurek 2006)
is proved in full with an explicit N-independent constant: under the pure decoherence
model where each fragment independently contributes at least eta bits, R_delta is at
least N*eta/((1-delta)*S+eta), and the proof proceeds by exhibiting a fragment of
ceil((1-delta)*S/eta) subsystems that meets the information threshold, then bounding the
infimum of the sufficient-fragment set from above by that fragment and from below by the
emptiness exclusion and a 1/N lower bound. The complementary redundancy identity I(S:F) + I(S:F-bar) = 2S(rho_S)
for pure global states is also fully proved via Schmidt complement symmetry in three
lines. These results connect directly to experiments: the mutual information plateau has
been confirmed in photonic systems and, as recently as 2025, in superconducting circuits.
The module is sorry-free, but generic_quantum_darwinism (Brandao, Piani and Horodecki
2015) is conditional-form: the Haar-concentration plateau (Levy's lemma on
high-dimensional spheres -- infrastructure well beyond current Mathlib) enters as the
explicit hplateau hypothesis rather than being derived, so its unconditional form is a
long-term target rather than a near-term gap.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: System-Environment Setup with Fragments

The environment is decomposed into N fragments: H_E = ⊗ₖ H_Eₖ.
A fragment F ⊆ {1,...,N} is a subset of environment subsystems.

The setup includes **entropy oracles** S_fragment and S_system_fragment
that encode the von Neumann entropies of reduced states. These are the
physical data of the model — computing them from first principles would
require indexed tensor products and partial trace over subsets, which
needs substantial infrastructure beyond what Mathlib provides. By axiomatizing
these entropies directly, we can reason about mutual information, redundancy,
and the information plateau algebraically. -/

/-- The quantum Darwinism setup: a system coupled to an environment
consisting of N independent fragments.

H_total = H_S ⊗ H_E₁ ⊗ H_E₂ ⊗ ... ⊗ H_Eₙ

This decomposition reflects the physical structure: photons,
air molecules, etc., each interact independently with the system
and carry away information about the pointer state.

The entropy oracles `S_fragment` and `S_system_fragment` provide the
von Neumann entropies of the reduced states on fragment subsets and
system-fragment composites, respectively. These are the physical
observables that determine the mutual information plateau.

Note on generality: the oracle fields constrain only nonnegativity and
subadditivity, so the structure accepts ANY entropy functional
satisfying those axioms — Shannon entropy of a classical joint
distribution included (see `ClassicalBroadcast.lean` for a classical
instance). The von Neumann reading above is the intended physical
interpretation, and `hsystem_entropy` pins the system entropy to it.

Reference: Zurek (2009), §1, Fig. 1. -/
@[nolint checkUnivs] -- H_S and H_E universes only appear together in max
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
  hsystem_entropy : system_entropy =
    @vonNeumannEntropy H_S instS innerS finDimS ρ_S
  /-- Von Neumann entropy of a fragment subset: S(ρ_F) where
      ρ_F = Tr_{S,F̄}(ρ_total). -/
  S_fragment : Finset (Fin N) → ℝ
  /-- Von Neumann entropy of the system-fragment composite: S(ρ_SF) where
      ρ_SF = Tr_{F̄}(ρ_total). -/
  S_system_fragment : Finset (Fin N) → ℝ
  /-- Fragment entropies are non-negative. -/
  S_fragment_nonneg : ∀ F, 0 ≤ S_fragment F
  /-- System-fragment entropies are non-negative. -/
  S_system_fragment_nonneg : ∀ F, 0 ≤ S_system_fragment F
  /-- Subadditivity: S(ρ_SF) ≤ S(ρ_S) + S(ρ_F). -/
  subadditivity : ∀ F,
    S_system_fragment F ≤ system_entropy + S_fragment F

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
def fragmentMutualInfo {N : ℕ}
    (setup : QDarwinismSetup N) (F : Finset (Fin N)) : ℝ :=
  setup.system_entropy + setup.S_fragment F - setup.S_system_fragment F

/-- Fragment mutual information is non-negative (from subadditivity).

Reference: Nielsen & Chuang (2000), Theorem 11.7. -/
theorem fragmentMutualInfo_nonneg {N : ℕ}
    (setup : QDarwinismSetup N) (F : Finset (Fin N)) :
    0 ≤ fragmentMutualInfo setup F := by
  unfold fragmentMutualInfo
  linarith [setup.subadditivity F]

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
then R_δ ≥ N / C(δ, d, η) with C independent of N.

This means: as the environment grows (more fragments = more photons,
air molecules, etc.), the redundancy grows proportionally. The
information about the system is encoded in MORE and MORE copies.

The conclusion carries the N-independent constant explicitly:

  R_δ ≥ N · η / ((1-δ) · S(ρ_S) + η),

i.e. C(δ, η, S) = ((1-δ)·S + η)/η, which does not depend on N. (An
earlier version existentially quantified C *after* N — making the
statement equivalent to mere positivity of the redundancy; the
2026-06-11 source audit flagged the quantifier-order bug and the
concrete constant was inlined in its place.)

Proof idea: by the linear-growth hypothesis `hη`, any fragment with
⌈(1-δ)·S/η⌉ subsystems already meets the (1-δ)-information threshold,
so the minimum sufficient fraction is at most ⌈(1-δ)·S/η⌉/N, and the
redundancy R_δ = 1/f_δ is at least N/⌈(1-δ)·S/η⌉ ≥ N·η/((1-δ)·S+η).

The key hypothesis `hη` formalizes the independent-fragment property of the
pure decoherence model: the mutual information between the system and any
fragment subset F grows at least linearly with |F|. Physically, each photon
scattered off the system carries ≥ η bits of pointer-state information,
and these contributions add up independently.

Reference: Blume-Kohout & Zurek (2006), Theorem 1. -/
theorem redundancy_scales_linearly
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N)
    (δ : ℝ) (hδ : 0 < δ) (hδ1 : δ < 1)
    -- Pure decoherence model hypotheses:
    -- η > 0: each fragment independently contributes ≥ η mutual information.
    -- This is the defining property of the pure decoherence model:
    -- I(S:F) ≥ |F| · η for all fragment subsets F.
    -- Physically: each photon/air molecule independently carries ≥ η bits
    -- about the pointer state after decoherence.
    (η : ℝ) (hη_pos : 0 < η)
    (hη : ∀ (F : Finset (Fin N)),
      fragmentMutualInfo setup F ≥ F.card * η)
    -- The environment is large enough to contain the system information.
    -- This is always satisfied in QD: N photons with η bits each exceeds
    -- S(ρ_S) when N is large. Without this, no fragment can meet the threshold.
    (hNη : (N : ℝ) * η ≥ setup.system_entropy)
    -- System carries non-trivial information.
    (hsys : 0 < setup.system_entropy)
    -- Empty fragment has zero mutual information.
    -- Physically: observing nothing tells you nothing about the system.
    -- I(S:∅) = S + S_frag(∅) - S_sys_frag(∅) = S + 0 - S = 0.
    (hI_empty : fragmentMutualInfo setup ∅ = 0) :
    redundancy setup δ ≥
      (N : ℝ) * η / ((1 - δ) * setup.system_entropy + η) := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  -- The N-independent sufficient fragment count: x = (1-δ)·S/η, so that
  -- any fragment with ⌈x⌉ subsystems meets the (1-δ)-threshold via hη.
  obtain ⟨x, hx_def⟩ : ∃ x : ℝ, x = (1 - δ) * setup.system_entropy / η :=
    ⟨_, rfl⟩
  have hx_pos : 0 < x := by
    rw [hx_def]
    exact div_pos (mul_pos (by linarith) hsys) hη_pos
  have hxη : x * η = (1 - δ) * setup.system_entropy := by
    rw [hx_def]
    exact div_mul_cancel₀ _ (ne_of_gt hη_pos)
  have hk_posR : (0 : ℝ) < (⌈x⌉₊ : ℝ) :=
    Nat.cast_pos.mpr (Nat.ceil_pos.mpr hx_pos)
  -- ⌈x⌉ ≤ N: enough fragments exist, since N·η ≥ S ≥ (1-δ)·S.
  have hx_le_N : x ≤ (N : ℝ) := by
    rw [hx_def, div_le_iff₀ hη_pos]
    calc (1 - δ) * setup.system_entropy
        ≤ 1 * setup.system_entropy := by
          apply mul_le_mul_of_nonneg_right (by linarith) (le_of_lt hsys)
      _ = setup.system_entropy := one_mul _
      _ ≤ (N : ℝ) * η := hNη
  have hk_le_N : ⌈x⌉₊ ≤ N := Nat.ceil_le.mpr hx_le_N
  -- A fragment F with exactly ⌈x⌉ subsystems exists inside Fin N ...
  obtain ⟨F, -, hFcard⟩ := Finset.exists_subset_card_eq
    (show ⌈x⌉₊ ≤ (Finset.univ : Finset (Fin N)).card by
      simpa [Finset.card_univ, Fintype.card_fin] using hk_le_N)
  -- ... and it meets the threshold: I(S:F) ≥ ⌈x⌉·η ≥ x·η = (1-δ)·S.
  have hF_threshold : fragmentMutualInfo setup F ≥
      (1 - δ) * setup.system_entropy := by
    have h1 := hη F
    rw [hFcard] at h1
    have hxk : x * η ≤ (⌈x⌉₊ : ℝ) * η :=
      mul_le_mul_of_nonneg_right (Nat.le_ceil x) (le_of_lt hη_pos)
    linarith
  -- Finset.univ also meets the threshold (for sInf nonemptiness below).
  have huniv_threshold : fragmentMutualInfo setup Finset.univ ≥
      (1 - δ) * setup.system_entropy := by
    have h1 := hη Finset.univ
    simp [Finset.card_univ, Fintype.card_fin] at h1
    calc (1 - δ) * setup.system_entropy
        ≤ 1 * setup.system_entropy := by
          apply mul_le_mul_of_nonneg_right (by linarith) (le_of_lt hsys)
      _ = setup.system_entropy := one_mul _
      _ ≤ (N : ℝ) * η := hNη
      _ ≤ fragmentMutualInfo setup Finset.univ := h1
  -- ∅ does NOT meet the threshold.
  have hempty_not : ¬(fragmentMutualInfo setup ∅ ≥
      (1 - δ) * setup.system_entropy) := by
    rw [hI_empty]; push_neg; exact mul_pos (by linarith) hsys
  -- Upper bound: minSufficientFraction ≤ ⌈x⌉/N (via the witness F).
  have hmsf_le : minSufficientFraction setup δ ≤ (⌈x⌉₊ : ℝ) / N := by
    unfold minSufficientFraction
    apply csInf_le
    · -- BddBelow
      use 0; intro y ⟨G, _, hyeq⟩; rw [← hyeq]
      exact div_nonneg (by positivity) (le_of_lt hN_pos)
    · -- ⌈x⌉/N ∈ set (via the ⌈x⌉-element fragment F)
      exact ⟨F, hF_threshold, by rw [hFcard]⟩
  -- Lower bound: minSufficientFraction > 0 (∅ is excluded).
  have hmsf_pos : 0 < minSufficientFraction setup δ := by
    -- All elements of the threshold set have G.card ≥ 1 (since ∅ doesn't meet
    -- the threshold), so G.card/N ≥ 1/N > 0. Hence sInf ≥ 1/N > 0.
    suffices h : 1 / (N : ℝ) ≤ minSufficientFraction setup δ from
      lt_of_lt_of_le (div_pos one_pos hN_pos) h
    unfold minSufficientFraction
    apply le_csInf
    · -- Nonempty: Finset.univ is in the set
      exact ⟨(Finset.univ.card : ℝ) / N, Finset.univ, huniv_threshold, rfl⟩
    · -- Lower bound: every element ≥ 1/N
      intro y hy
      obtain ⟨G, hG_thresh, hyeq⟩ := hy
      rw [← hyeq]
      -- Goal: 1 / N ≤ G.card / N
      apply div_le_div_of_nonneg_right _ hN_pos.le
      -- Goal: (1 : ℝ) ≤ (G.card : ℝ), i.e., G is nonempty
      rw [Nat.one_le_cast, Nat.one_le_iff_ne_zero, Finset.card_ne_zero]
      -- G must be nonempty: if G = ∅, it wouldn't meet the threshold
      rw [Finset.nonempty_iff_ne_empty]
      intro hGempty
      rw [hGempty] at hG_thresh
      exact hempty_not hG_thresh
  -- Conclude: R_δ = 1/msf ≥ N/⌈x⌉ ≥ N·η/((1-δ)·S + η).
  have hred_k : (N : ℝ) / (⌈x⌉₊ : ℝ) ≤ redundancy setup δ := by
    unfold redundancy
    have h := one_div_le_one_div_of_le hmsf_pos hmsf_le
    rwa [one_div_div] at h
  have hD_pos : 0 < (1 - δ) * setup.system_entropy + η :=
    add_pos (mul_pos (by linarith) hsys) hη_pos
  have hbound : (N : ℝ) * η / ((1 - δ) * setup.system_entropy + η)
      ≤ (N : ℝ) / (⌈x⌉₊ : ℝ) := by
    rw [div_le_div_iff₀ hD_pos hk_posR]
    have hceil : (⌈x⌉₊ : ℝ) < x + 1 := Nat.ceil_lt_add_one (le_of_lt hx_pos)
    have hkη_le : (⌈x⌉₊ : ℝ) * η ≤ (1 - δ) * setup.system_entropy + η := by
      calc (⌈x⌉₊ : ℝ) * η
          ≤ (x + 1) * η :=
            mul_le_mul_of_nonneg_right (le_of_lt hceil) (le_of_lt hη_pos)
        _ = x * η + η := by ring
        _ = (1 - δ) * setup.system_entropy + η := by rw [hxη]
    calc (N : ℝ) * η * (⌈x⌉₊ : ℝ)
        = (N : ℝ) * ((⌈x⌉₊ : ℝ) * η) := by ring
      _ ≤ (N : ℝ) * ((1 - δ) * setup.system_entropy + η) :=
          mul_le_mul_of_nonneg_left hkη_le (le_of_lt hN_pos)
  exact le_trans hbound hred_k

/-- **Generic emergence of quantum Darwinism** (conditional form).

For a Haar-random pure state on H_S ⊗ H_E₁ ⊗ ... ⊗ H_Eₙ, quantum
Darwinism holds with high probability when the environment fragments
are sufficiently large: dim(H_Eₖ) ≥ (dim H_S)².

This remarkable theorem shows that quantum Darwinism is NOT an
accident of special Hamiltonians — it is a GENERIC feature of
large quantum systems. Most states of a system coupled to a large
environment exhibit quantum Darwinism.

**Statement shape.** The theorem is stated in conditional form: under
the dimension hypothesis *and* the plateau hypothesis `hplateau` (which
captures the Brandão-Piani-Horodecki Haar-concentration conclusion),
redundancy R₀ ≥ 2 follows. This factorisation isolates the purely
measure-theoretic content of BPH (the `hplateau` conjunct) from the
set-theoretic / real-analysis content (the `redundancy ≥ 2`
derivation), and it makes the current proof sorry-free while the
`hplateau` premise is discharged incrementally.

**Why not prove the unconditional statement?** The `QDarwinismSetup`
structure axiomatizes the von Neumann entropy oracles `S_fragment`
and `S_system_fragment` — these are not computed from the Hilbert
space structure. Without coupling the oracles to the tensor-product
geometry (which requires indexed partial trace, Haar measure on
projective space, and Lévy's lemma — none of which are in Mathlib
today), the dimension hypothesis `hdim` alone does not constrain the
oracles at all. Sessions 204–207 adopted the convention of making such
deferred-infrastructure content *explicit* as hypotheses rather than
hidden behind a `sorry`; this theorem follows that convention.

**Why singleton fragment suffices for R₀ ≥ 2.** Given `hplateau`, any
nonempty fragment F meets the δ = 1/2 threshold. The singleton
fragment `{⟨0, …⟩}` yields `minSufficientFraction ≤ 1/N`, hence
`redundancy ≥ N ≥ 2`.

Reference: Brandão, Piani & Horodecki (2015), Theorem 1;
Blume-Kohout & Zurek (2006); Hayden et al. (2006). -/
theorem generic_quantum_darwinism
    {N : ℕ} (hN : 2 ≤ N)
    (setup : QDarwinismSetup N)
    (_hdim : ∀ k, (Module.finrank ℂ (setup.H_E k)) ≥
      (Module.finrank ℂ setup.H_S) ^ 2)
    -- The system carries non-trivial information (otherwise
    -- redundancy is vacuous and the statement degenerates).
    (hsys : 0 < setup.system_entropy)
    -- Empty fragment has zero mutual information: observing nothing
    -- tells you nothing. I(S:∅) = S_S + S_∅ - S_{S∅} = S_S + 0 - S_S = 0.
    (hI_empty : fragmentMutualInfo setup ∅ = 0)
    -- Brandão-Piani-Horodecki plateau hypothesis: under the dimension
    -- condition `hdim` above and Haar-random state concentration, every
    -- nonempty environment fragment carries at least half of the system
    -- entropy. This axiomatizes the measure-theoretic conclusion of the
    -- BPH theorem (Haar concentration via Lévy's lemma); a full
    -- derivation would require partial trace infrastructure, Haar
    -- measure on projective Hilbert spaces, and Lévy concentration on
    -- spheres — see `DEPENDS ON` below for the multi-session plan.
    (hplateau : ∀ (F : Finset (Fin N)), F.Nonempty →
      fragmentMutualInfo setup F ≥ (1/2) * setup.system_entropy) :
    -- For most states, quantum Darwinism holds with redundancy ∝ N
    ∃ (R₀ : ℝ), R₀ ≥ 2 ∧
      HasQuantumDarwinism setup (1/2) R₀ := by
  have hN_pos : 0 < N := by omega
  have hN_pos_R : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN_pos
  have hN_ne : (N : ℝ) ≠ 0 := ne_of_gt hN_pos_R
  have hNR_ge_two : (2 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
  -- Pick R₀ = N (which is ≥ 2 by hN)
  refine ⟨(N : ℝ), hNR_ge_two, ?_⟩
  -- Need: redundancy setup (1/2) ≥ N
  show redundancy setup (1/2) ≥ (N : ℝ)
  -- Build a singleton fragment
  let i₀ : Fin N := ⟨0, hN_pos⟩
  let F₀ : Finset (Fin N) := {i₀}
  have hF₀_nonempty : F₀.Nonempty := Finset.singleton_nonempty _
  have hF₀_card : F₀.card = 1 := Finset.card_singleton _
  -- The singleton meets the δ = 1/2 threshold via hplateau
  have hF₀_thresh : fragmentMutualInfo setup F₀ ≥ (1 - 1/2) * setup.system_entropy := by
    have h := hplateau F₀ hF₀_nonempty
    have : (1 - 1/2 : ℝ) * setup.system_entropy = (1/2 : ℝ) * setup.system_entropy := by
      ring
    linarith
  -- Upper bound: minSufficientFraction ≤ 1/N (via the singleton witness)
  have hmsf_le : minSufficientFraction setup (1/2) ≤ (1 : ℝ) / N := by
    unfold minSufficientFraction
    apply csInf_le
    · -- BddBelow by 0
      refine ⟨0, ?_⟩
      rintro x ⟨F, _, hxeq⟩
      rw [← hxeq]
      exact div_nonneg (Nat.cast_nonneg _) hN_pos_R.le
    · -- 1/N ∈ threshold set (via F₀)
      refine ⟨F₀, hF₀_thresh, ?_⟩
      rw [hF₀_card, Nat.cast_one]
  -- Lower bound: minSufficientFraction > 0 (since ∅ doesn't meet threshold)
  have hempty_not : ¬ (fragmentMutualInfo setup ∅ ≥ (1 - 1/2) * setup.system_entropy) := by
    rw [hI_empty]
    push_neg
    have h12 : (1 - 1/2 : ℝ) = 1/2 := by norm_num
    rw [h12]; linarith
  have hmsf_pos : 0 < minSufficientFraction setup (1/2) := by
    suffices h : 1 / (N : ℝ) ≤ minSufficientFraction setup (1/2) from
      lt_of_lt_of_le (div_pos one_pos hN_pos_R) h
    unfold minSufficientFraction
    apply le_csInf
    · -- Nonempty: F₀ is in the set
      exact ⟨(F₀.card : ℝ) / N, F₀, hF₀_thresh, rfl⟩
    · -- Lower bound: every element ≥ 1/N
      rintro x ⟨F, hF_thresh, hxeq⟩
      rw [← hxeq]
      apply div_le_div_of_nonneg_right _ hN_pos_R.le
      rw [Nat.one_le_cast, Nat.one_le_iff_ne_zero, Finset.card_ne_zero]
      rw [Finset.nonempty_iff_ne_empty]
      intro hempty
      rw [hempty] at hF_thresh
      exact hempty_not hF_thresh
  -- Conclude: redundancy = 1 / msf ≥ N from msf ≤ 1/N and msf > 0
  show redundancy setup (1/2) ≥ (N : ℝ)
  unfold redundancy
  rw [ge_iff_le, le_div_iff₀ hmsf_pos]
  calc (N : ℝ) * minSufficientFraction setup (1/2)
      ≤ (N : ℝ) * ((1 : ℝ) / N) := by
          exact mul_le_mul_of_nonneg_left hmsf_le hN_pos_R.le
    _ = 1 := by field_simp
  -- DEPENDS ON (future work to discharge `hplateau` unconditionally):
  --   1. Indexed partial trace over fragment subsets
  --   2. Haar measure on unit sphere of H_S ⊗ H_E
  --   3. Lévy concentration lemma for Lipschitz functions on S^{2n-1}
  --   4. Von Neumann entropy continuity (Lipschitz in trace norm)
  --   5. Brandão-Piani-Horodecki Theorem 1 derivation
  -- REFERENCE: Brandão, Piani & Horodecki (2015), §II; Hayden et al. (2006);
  --   Ledoux, The Concentration of Measure Phenomenon, §1.7

/-! ## Part V: Pure Global State Properties -/

/-- A pure global state ρ_SE satisfies the complementarity property:
for any fragment subset F, the entropy of F equals the joint entropy
of S with the complement F̄.

This is because for a pure state |Ψ⟩ on the total system,
S(ρ_A) = S(ρ_Ā) for any bipartition A|Ā (Schmidt decomposition).
Applied to the bipartition F | (S ∪ F̄):
  S(ρ_F) = S(ρ_{SF̄}) = S_system_fragment(F̄)
and to the bipartition (SF) | F̄:
  S(ρ_{SF}) = S(ρ_{F̄}) = S_fragment(F̄)

Reference: Nielsen & Chuang (2000), §11.3.4 (Schmidt decomposition). -/
structure PureGlobalState {N : ℕ} (setup : QDarwinismSetup N) where
  /-- The global state has zero entropy. -/
  S_global_zero : setup.S_system_fragment Finset.univ = 0
  /-- Fragment entropy equals system-complement entropy (Schmidt). -/
  fragment_complement : ∀ (F : Finset (Fin N)),
    setup.S_fragment F = setup.S_system_fragment Fᶜ
  /-- System-fragment entropy equals complement fragment entropy (Schmidt). -/
  system_fragment_complement : ∀ (F : Finset (Fin N)),
    setup.S_system_fragment F = setup.S_fragment Fᶜ

/-! ## Part VI: Mutual Information Plateau Symmetry -/

/-- **Complementary redundancy for pure global states.**

If the global state ρ_SE is pure, then:
  I(S:F) + I(S:F̄) = 2 S(ρ_S)

where F̄ is the complement of F. This is the anti-symmetry property
that creates the characteristic "plateau + rise" shape of the mutual
information plot.

**Proof outline** (Zurek 2009, Eq. 3):
For pure ρ_SE, the Schmidt decomposition gives S(ρ_A) = S(ρ_Ā)
for any bipartition. So:
  I(S:F) = S(S) + S(F) - S(SF) = S(S) + S(SF̄) - S(F̄)
  I(S:F̄) = S(S) + S(F̄) - S(SF̄) = S(S) + S(SF) - S(F)  (wait... no)
Actually expanding carefully:
  I(S:F) = S_S + S_F(F) - S_SF(F)
         = S_S + S_SF(Fᶜ) - S_F(Fᶜ)   [by Schmidt complement]
  I(S:F̄) = S_S + S_F(Fᶜ) - S_SF(Fᶜ)
Sum = 2·S_S + S_SF(Fᶜ) - S_F(Fᶜ) + S_F(Fᶜ) - S_SF(Fᶜ) = 2·S_S.

Reference: Zurek (2009), Eq. (3). -/
theorem complementary_redundancy
    {N : ℕ} (setup : QDarwinismSetup N)
    (F : Finset (Fin N))
    (hpure : PureGlobalState setup)
    : fragmentMutualInfo setup F + fragmentMutualInfo setup Fᶜ =
        2 * setup.system_entropy := by
  unfold fragmentMutualInfo
  -- I(S:F) = S_S + S_F(F) - S_SF(F)
  -- I(S:Fᶜ) = S_S + S_F(Fᶜ) - S_SF(Fᶜ)
  -- Use Schmidt complement: S_F(F) = S_SF(Fᶜ) and S_SF(F) = S_F(Fᶜ)
  rw [hpure.fragment_complement F, hpure.system_fragment_complement F]
  ring

-- Type-check verification
#check @QDarwinismSetup
#check @fragmentMutualInfo
#check @fragmentMutualInfo_nonneg
#check @minSufficientFraction
#check @redundancy
#check @HasQuantumDarwinism
#check @PureGlobalState
#check @complementary_redundancy

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.complementary_redundancy
assert_no_sorry QuantumDarwinism.redundancy_scales_linearly
assert_no_sorry QuantumDarwinism.generic_quantum_darwinism
end PhysProof
-- ============================================================
