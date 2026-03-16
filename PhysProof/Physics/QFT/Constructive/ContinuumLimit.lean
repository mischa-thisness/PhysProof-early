/- @dashboard
id: continuum
label: Continuum Limit
phase: 4
difficulty: very-hard
blocks: ym_mass_gap
blockedBy: lattice_gap, os_recon
desc: Taking lattice spacing a -> 0 while preserving the mass gap; requires asymptotic freedom
relevance: THE core technical challenge. Asymptotic freedom means g(a) -> 0 as a -> 0, and the question is whether the mass gap survives.
diffRationale: Requires Balaban's multi-scale RG. ~500 pages of dense analysis.
ref: Balaban (1989)
url: https://en.wikipedia.org/wiki/Continuum_limit
links:
  - Continuum limit (Wikipedia) | https://en.wikipedia.org/wiki/Continuum_limit | wiki
  - Renormalization group (Wikipedia) | https://en.wikipedia.org/wiki/Renormalization_group | wiki
  - Asymptotic freedom (Wikipedia) | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Balaban, RG approach (1984) | https://link.springer.com/article/10.1007/BF01215223 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Filter.Tendsto (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Filter/Basic.html | mathlib
---
# Continuum Limit of Lattice Gauge Theory

The continuum limit is the process of taking the lattice spacing a -> 0 while
tuning the bare coupling g(a) via the renormalization group to maintain fixed
physical observables. This is where the lattice regularization meets the
continuum theory.

## This IS the Millennium Problem

Proving that the continuum limit of 4D Yang-Mills lattice gauge theory
(a) exists, (b) satisfies the OS axioms (or equivalently Wightman axioms),
and (c) has a positive mass gap Delta > 0 -- this is precisely the Clay
Millennium Prize problem on Yang-Mills existence and mass gap.

The key difficulty is controlling the theory across all length scales
simultaneously. Asymptotic freedom (Gross, Wilczek, Politzer 1973, Nobel
2004) tells us the coupling g(a) -> 0 as a -> 0, which means the UV
behavior is perturbatively tractable. But the mass gap is a fundamentally
non-perturbative phenomenon -- it requires controlling the IR behavior
where the coupling is strong.

Balaban's monumental series of papers (1984-1989) established UV stability
for 4D lattice Yang-Mills using a rigorous multi-scale renormalization group,
but did not complete the mass gap. This remains the frontier.

## Main definitions

* `RGFlow` -- renormalization group flow for the gauge coupling g(a)
* `AsymptoticFreedom` -- g(a) -> 0 as a -> 0+
* `ContinuumLimitExists` -- Schwinger functions converge as a -> 0
* `ContinuumMassGap` -- the mass gap Delta survives the limit

## References

* [Balaban, Commun. Math. Phys. 95-122 (1984-1989)](https://link.springer.com/article/10.1007/BF01215223)
* [Jaffe & Witten, Clay Millennium Problem Statement](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
* [Glimm & Jaffe, *Quantum Physics*](https://doi.org/10.1007/978-1-4612-4728-9)
-/

import PhysProof.Physics.QFT.Constructive.TransferMatrix

noncomputable section

namespace PhysProof.Constructive

/-- The renormalization group flow for the gauge coupling. -/
structure RGFlow where
  coupling : ℝ → ℝ
  coupling_pos : ∀ a, 0 < a → 0 < coupling a
  betaFunction : ℝ → ℝ

/-- Asymptotic freedom: g(a) -> 0 as a -> 0. -/
def AsymptoticFreedom (rg : RGFlow) : Prop :=
  Filter.Tendsto rg.coupling (nhdsWithin 0 (Set.Ioi 0)) (nhds 0)

/-- The continuum limit exists (Schwinger functions converge). -/
def ContinuumLimitExists : Prop := by
  sorry
  -- SORRY STATUS: Existence of continuum limit
  -- DIFFICULTY: millennium
  -- STRATEGY: Show Schwinger functions on lattice converge as a -> 0
  --   with coupling tuned by asymptotic freedom
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- The mass gap survives: lim_{a->0} Delta(a) = Delta > 0. -/
def ContinuumMassGap (Delta : ℝ) : Prop :=
  0 < Delta ∧ sorry
  -- SORRY STATUS: Mass gap persistence in continuum limit
  -- DIFFICULTY: millennium
  -- STRATEGY: Show lim_{a -> 0} Delta(a) = Delta > 0 using uniform
  --   bounds from cluster expansion / Balaban RG
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- The full Yang-Mills continuum limit theorem:
    For any compact gauge group G, the lattice Yang-Mills theory has a
    continuum limit satisfying OS axioms with a positive mass gap. -/
theorem yang_mills_continuum_limit
    (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G] :
    ∃ (Δ : ℝ), ContinuumMassGap Δ := by
  sorry
  -- SORRY STATUS: THE MILLENNIUM PRIZE PROBLEM (lattice approach)
  -- DIFFICULTY: millennium
  -- STRATEGY: Combine Balaban's UV stability with cluster expansion
  --   mass gap bounds and OS reconstruction
  -- REFERENCE: Jaffe & Witten (2000), Clay Millennium Problem Statement

end PhysProof.Constructive
