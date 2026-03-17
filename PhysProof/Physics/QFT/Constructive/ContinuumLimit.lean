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
-/

import PhysProof.Physics.QFT.Constructive.TransferMatrix

noncomputable section

namespace PhysProof.Constructive

/-- The renormalization group (RG) flow for the gauge coupling constant.

The RG flow describes how the effective coupling g(a) changes as the
lattice spacing (UV cutoff) a is varied. The coupling satisfies the RG
equation dg/d(log a) = beta(g) where beta is the beta function. For
Yang-Mills theory, asymptotic freedom means beta(g) < 0 for small g,
so g(a) -> 0 as a -> 0 (the theory becomes free at short distances).

The beta function encodes the running of the coupling with energy scale.
For SU(N) Yang-Mills, the one-loop beta function is
beta(g) = -(11N/48 pi^2) g^3 + O(g^5), discovered independently by
Gross-Wilczek and Politzer (1973, Nobel Prize 2004).

Reference: Gross & Wilczek, Phys. Rev. Lett. 30 (1973);
Politzer, Phys. Rev. Lett. 30 (1973). -/
structure RGFlow where
  coupling : ℝ → ℝ
  coupling_pos : ∀ a, 0 < a → 0 < coupling a
  betaFunction : ℝ → ℝ

/-- Asymptotic freedom: the gauge coupling g(a) tends to zero as the
lattice spacing a tends to zero from above.

Asymptotic freedom is the defining property of non-abelian gauge theories
(Yang-Mills with gauge groups SU(N), N >= 2). It means the theory is
weakly coupled at short distances (UV), making perturbation theory
reliable for high-energy processes. However, it also means the coupling
grows at long distances (IR), leading to confinement and the mass gap --
phenomena that are inherently non-perturbative.

Asymptotic freedom was discovered by Gross, Wilczek, and Politzer in 1973
(Nobel Prize 2004) and is the reason QCD (SU(3) Yang-Mills coupled to
quarks) is a consistent quantum field theory.

Reference: Gross & Wilczek, Phys. Rev. Lett. 30 (1973);
Politzer, Phys. Rev. Lett. 30 (1973). -/
def AsymptoticFreedom (rg : RGFlow) : Prop :=
  Filter.Tendsto rg.coupling (nhdsWithin 0 (Set.Ioi 0)) (nhds 0)

/-- The continuum limit of lattice Yang-Mills theory exists: the Schwinger
functions on the lattice converge (in the sense of tempered distributions)
as the lattice spacing a -> 0 with the coupling g(a) tuned by the
renormalization group flow.

Proving this existence is one of the two parts of the Clay Millennium
Prize problem on Yang-Mills (the other being the mass gap). Balaban's
series of papers (1984-1989) established UV stability using a rigorous
multi-scale renormalization group, which is a major step toward the
full existence proof.

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000);
Balaban, Commun. Math. Phys. (1984-1989). -/
def ContinuumLimitExists : Prop := by
  sorry
  -- SORRY STATUS: Existence of continuum limit
  -- DIFFICULTY: millennium
  -- STRATEGY: Show Schwinger functions on lattice converge as a -> 0
  --   with coupling tuned by asymptotic freedom
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- The mass gap survives the continuum limit: lim_{a -> 0} Delta(a) = Delta > 0.

The lattice mass gap Delta(a) is the spectral gap of the transfer matrix
at lattice spacing a. This definition asserts that as a -> 0, the gaps
converge to a positive limit Delta, meaning the continuum theory also has
a mass gap. Establishing this requires uniform (in lattice volume and
lattice spacing) lower bounds on the spectral gap, which is the central
technical challenge of the Yang-Mills mass gap problem.

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000). -/
def ContinuumMassGap (Delta : ℝ) : Prop :=
  0 < Delta ∧ sorry
  -- SORRY STATUS: Mass gap persistence in continuum limit
  -- DIFFICULTY: millennium
  -- STRATEGY: Show lim_{a -> 0} Delta(a) = Delta > 0 using uniform
  --   bounds from cluster expansion / Balaban RG
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- **The Yang-Mills continuum limit theorem (Millennium Prize Problem).**

For any compact gauge group G, the lattice Yang-Mills theory has a
continuum limit that satisfies the Osterwalder-Schrader axioms (and hence,
by OS reconstruction, the Wightman axioms) with a positive mass gap Delta > 0.

This is precisely the Clay Millennium Prize problem, approached from the
lattice direction. The strategy is:
1. Start with lattice Yang-Mills at finite spacing a and volume V.
2. Show the mass gap Delta(a, V) > 0 uniformly in V (infinite volume limit).
3. Show Delta(a) has a positive limit as a -> 0 (continuum limit).
4. Show the Schwinger functions converge and satisfy OS axioms.

Balaban's multi-scale RG (1984-1989) addresses step 3 for UV stability.
Cluster expansion methods (Glimm-Jaffe-Spencer) address step 2.
No complete proof combining all steps currently exists.

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000). -/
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
