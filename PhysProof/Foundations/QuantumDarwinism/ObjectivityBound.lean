/- @dashboard
id: qd_objectivity_bound
label: QD Objectivity Bound
phase: 9
difficulty: medium
blocks: digital_physics
blockedBy: qd_redundancy, bekenstein_bound
desc: Objectivity costs geometry — the Bekenstein bound caps quantum-Darwinist redundancy. The number of observers who can independently learn a system's pointer state from disjoint environment fragments is bounded by the information capacity of the region holding the environment, closed form R_δ ≤ 4πRE/((1-δ)·S). Only finitely many observers can objectively know a bit inside a bounded region of spacetime.
relevance: First bridge between the quantum-Darwinism stack (Foundations, Phase 6D) and the gravity-side information bounds (Physics/Quantum/BekensteinBound). Proves redundancy_le_of_capacity (R_δ·(1-δ)·S ≤ 2NL) and objectivity_geometrically_bounded (≤ 2·bekensteinBound R E), both kernel-pure. Ships broadcastQubitSetup, the FIRST in-tree QDarwinismSetup instance — a GHZ-profile witness closing the joint-satisfiability gap the Redundancy module carried since s204.
diffRationale: Medium. The csInf lower-bound extraction mirrors the inline technique in Redundancy.lean; the probe instance needs a concrete DensityOperator (maximally mixed qubit) with entropy positivity proved via non-purity rather than eigenvalue computation.
ref: Zurek (2009), Bekenstein (1981), Blume-Kohout & Zurek (2006), Araki & Lieb (1970)
url: https://en.wikipedia.org/wiki/Quantum_Darwinism
links:
  - Quantum Darwinism (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_Darwinism | wiki
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Bekenstein, Universal upper bound (1981) | https://doi.org/10.1103/PhysRevD.23.287 | paper
  - Blume-Kohout & Zurek, QD entanglement (2006) | https://arxiv.org/abs/quant-ph/0505031 | paper
  - Araki & Lieb, Entropy inequalities (1970) | https://doi.org/10.1007/BF01646092 | paper
  - Observation of QD with superconducting circuits (2025) | https://doi.org/10.1126/sciadv.adx6857 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-14
---
# The Objectivity Bound: Redundancy ≤ Bekenstein Capacity

Quantum Darwinism's redundancy R_δ counts how many observers can
INDEPENDENTLY learn a system's pointer state, each from a disjoint
fragment of the environment. The Bekenstein bound caps the entropy any
bounded region can hold. This module composes the two:

  R_δ · (1-δ) · S(ρ_S)  ≤  2 · N · L          (capacity form)
  R_δ · (1-δ) · S(ρ_S)  ≤  2 · 2πRE           (geometric form)
  R_δ  ≤  4πRE / ((1-δ) · S(ρ_S))             (closed form)

Objectivity — many independent witnesses agreeing on a fact — is a
spacetime-extensive resource: a bounded region admits only finitely
many independent observers of any given bit, and the richer the fact
(larger S(ρ_S)), the FEWER observers can share it.

## What this is NOT (non-claims, per docs/QUANTUM-GRAVITY-ROADMAP.md §5)

1. This does NOT solve quantum gravity; no quantum theory of gravity is
   claimed or implied. The roadmap's §0 answer ("No") stands.
2. Special relativity + gravity is general relativity (1915); the open
   problem is quantum mechanics + gravity, and this module addresses its
   quantum→classical edge only.
3. The composition premises (`hAL`, `hcap`, `hBek`) are explicit,
   physically-named hypotheses in the session-204–207 convention of the
   Redundancy module — deferred infrastructure made visible, not smuggled.
4. The Bekenstein input's witness depth is inherited, not strengthened:
   `bekensteinBound` is the repo's natural-units statement of the bound,
   not a derivation of it.
-/

/- NARRATIVE
This module proves the first theorem connecting PhysProof's quantum-Darwinism
stack to its gravity-side information bounds. Quantum Darwinism formalizes
objectivity as redundancy: a fact is objective when many observers can learn
it independently from disjoint environment fragments. The Bekenstein bound
caps the information capacity of any bounded spatial region. Composing them,
the module shows redundancy is capacity-limited — R_δ·(1-δ)·S ≤ 2NL against
an abstract per-subsystem capacity ceiling L, and R_δ ≤ 4πRE/((1-δ)·S) when
the environment is confined to a region of radius R and energy E. Every step
is kernel-pure: the chain deliberately avoids strong subadditivity (then
axiom-discharged; pure kernel since session 919), taking the Araki–Lieb
direction as an explicit hypothesis instead. The module also ships
broadcastQubitSetup, the first concrete QDarwinismSetup instance in the tree —
a GHZ-profile three-qubit witness whose oracle assignment reproduces the
textbook mutual-information plateau I(S:{i}) = S(ρ_S) exactly and satisfies
the Schmidt complementarity of PureGlobalState, closing a latent
joint-satisfiability gap: before this file no instance witnessed that the
Redundancy module's hypotheses can hold at all.
-/

/- PLAIN
Think of a town square where a rumor becomes "objective fact" once enough
bystanders have each independently overheard it. Quantum Darwinism counts the
bystanders: redundancy is how many separate earshots of the environment each
carry the whole story. The Bekenstein bound is the fire-marshal capacity limit
of the square itself — a room of given size and energy can only hold so much
information. This module proves the two limits compose: the marshal's capacity
sign caps the number of independent bystanders, and the juicier the story
(higher entropy), the fewer people can independently hold all of it. "Only
finitely many witnesses fit in a bounded room, and big stories need big rooms."
confidence: 78
breaks: the analogy under-represents the quantum factor 2 (a fragment can hold
up to TWICE the story's classical size in total correlations when the global
state is pure) and treats "earshot" fragments as disjoint by fiat, which is
exactly the antichain/disjointness structure the formal redundancy encodes.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.Redundancy
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast
import PhysProof.Physics.Quantum.BekensteinBound
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: System entropy is Bekenstein-bounded (warm-up)

If the system's Hilbert dimension fits the region's state count, the
system entropy is capped by the region's Bekenstein bound. Natural
units throughout: `vonNeumannEntropy` and `bekensteinBound` are BOTH
natural-log quantities (nats), so no ln 2 conversion appears anywhere. -/

/-- **System entropy is bounded by the Bekenstein bound of any region
whose state count accommodates the system's Hilbert dimension.**

The chain is S(ρ_S) ≤ log(dim H_S) ≤ log(exp(2πRE)) = 2πRE, using the
in-house Jensen bound `vonNeumannEntropy_le_log_finrank`.

The hypothesis `hcapS` is the confinement premise: the system's Hilbert
dimension does not exceed the region's Bekenstein state count
`bekensteinMaxStates R E = exp(2πRE)`. It is an explicit, physically
transparent premise (the session-204–207 convention), NOT a smuggled
conclusion: it constrains a dimension by a state count, while the
conclusion bounds an entropy by an action-scale quantity.

Reference: Bekenstein (1981), Eq. (2); Nielsen & Chuang (2000), Thm 11.1. -/
theorem system_entropy_le_bekenstein
    {N : ℕ} (setup : QDarwinismSetup N) (R E : ℝ)
    (hdim : 0 < Module.finrank ℂ setup.H_S)
    (hcapS : (Module.finrank ℂ setup.H_S : ℝ) ≤ bekensteinMaxStates R E) :
    setup.system_entropy ≤ bekensteinBound R E := by
  rw [setup.hsystem_entropy]
  refine (vonNeumannEntropy_le_log_finrank setup.ρ_S hdim).trans ?_
  rw [Real.log_le_iff_le_exp (by exact_mod_cast hdim)]
  exact hcapS

/-! ## Part II: The trivial ceiling R_δ ≤ N, extracted

The inline sInf-positivity technique used twice inside
`redundancy_scales_linearly` and `generic_quantum_darwinism` is
extracted here into named lemmas, so the capacity bound below (and any
future consumer) can cite it instead of re-deriving it. -/

/-- **Every sufficient fragment fraction is at least 1/N.**

The non-vacuity premise `hne` (some fragment meets the (1-δ)-information
threshold — physically: at least one observer CAN learn the state) is
what keeps this away from the `sInf ∅ = 0` junk value; without it the
sInf set could be empty and the bound false. `hI_empty` excludes the
empty fragment from the threshold set (observing nothing tells you
nothing), which is what pushes the minimum to a strictly positive value. -/
theorem minSufficientFraction_ge_inv_card
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1)
    -- System carries non-trivial information.
    (hsys : 0 < setup.system_entropy)
    -- Empty fragment has zero mutual information: I(S:∅) = 0.
    (hI_empty : fragmentMutualInfo setup ∅ = 0)
    -- Non-vacuity: some fragment meets the (1-δ)-information threshold.
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    1 / (N : ℝ) ≤ minSufficientFraction setup δ := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hempty_not : ¬(fragmentMutualInfo setup ∅ ≥
      (1 - δ) * setup.system_entropy) := by
    rw [hI_empty]; push_neg; exact mul_pos (by linarith) hsys
  obtain ⟨F₀, hF₀⟩ := hne
  unfold minSufficientFraction
  apply le_csInf
  · -- Nonempty: the witness fragment F₀ is in the set.
    exact ⟨(F₀.card : ℝ) / N, F₀, hF₀, rfl⟩
  · -- Lower bound: every element ≥ 1/N.
    rintro y ⟨G, hG_thresh, hyeq⟩
    rw [← hyeq]
    apply div_le_div_of_nonneg_right _ hN_pos.le
    rw [Nat.one_le_cast, Nat.one_le_iff_ne_zero, Finset.card_ne_zero]
    rw [Finset.nonempty_iff_ne_empty]
    intro hGempty
    rw [hGempty] at hG_thresh
    exact hempty_not hG_thresh

/-- The minimum sufficient fraction is strictly positive (under the
same premises). This is the guard against the `redundancy = 1/0 = 0`
junk-value degeneracy. -/
theorem minSufficientFraction_pos
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (hI_empty : fragmentMutualInfo setup ∅ = 0)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    0 < minSufficientFraction setup δ :=
  lt_of_lt_of_le (div_pos one_pos (Nat.cast_pos.mpr hN))
    (minSufficientFraction_ge_inv_card hN setup δ hδ1 hsys hI_empty hne)

/-- **Redundancy never exceeds the number of environment subsystems.**

R_δ = 1/f_δ ≤ N because every sufficient fragment uses at least one of
the N subsystems. The trivial ceiling — the capacity bound in Part III
is the interesting one precisely when it beats this. -/
theorem redundancy_le_card_env
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (hI_empty : fragmentMutualInfo setup ∅ = 0)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    redundancy setup δ ≤ (N : ℝ) := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have h := one_div_le_one_div_of_le (div_pos one_pos hN_pos)
    (minSufficientFraction_ge_inv_card hN setup δ hδ1 hsys hI_empty hne)
  unfold redundancy
  calc 1 / minSufficientFraction setup δ
      ≤ 1 / (1 / (N : ℝ)) := h
    _ = (N : ℝ) := one_div_one_div _

/-! ## Part III: The capacity bound (the headline)

The two physical hypotheses, in the explicit-premise convention of
`redundancy_scales_linearly` / `generic_quantum_darwinism`:

* `hAL` — the Araki–Lieb triangle direction S(ρ_S) - S(ρ_F) ≤ S(ρ_SF),
  a true theorem of quantum theory (Araki & Lieb 1970; Nielsen & Chuang
  §11.3.4) taken at the oracle level. Taking it as a premise keeps this
  chain OFF `strongSubadditivity`; while that theorem was axiom-discharged
  (until session 919; now pure kernel), this is what kept the chain
  kernel-pure. The same direction is now proved for actual
  `DensityOperator` marginals (`vonNeumannEntropy_triangle_ineq_one_way`,
  s919); whether this oracle-level premise can be discharged from it is
  unchecked.
* `hcap` — the capacity coupling S(ρ_F) ≤ |F|·L: fragment entropy is
  bounded by the fragment's share of an abstract per-subsystem capacity
  ceiling L. For Hilbert fragments, L = max_k log(dim H_Eₖ) realizes
  this via `vonNeumannEntropy_le_log_finrank` (the coupling the
  `QDarwinismSetup` oracles deliberately do not hard-wire — see the
  module docstring of `generic_quantum_darwinism`). -/

/-- **A fragment meeting the (1-δ)-information threshold must be large:**
(1-δ)·S(ρ_S) ≤ 2·|F|·L.

Chain: I(S:F) = S + S_F - S_SF ≤ 2·S_F (by `hAL`) ≤ 2·|F|·L (by `hcap`).
The factor 2 is the quantum mutual-information ceiling — saturated at
full environment for pure global states (`complementary_redundancy`),
and measured at ≈1.83·S in the 2025 superconducting-circuit experiment
(doi:10.1126/sciadv.adx6857, Fig. 3C). -/
theorem sufficient_fragment_card_lower_bound
    {N : ℕ} (setup : QDarwinismSetup N) (δ : ℝ) (L : ℝ)
    -- Araki–Lieb direction at the oracle level: S - S_F ≤ S_SF.
    (hAL : ∀ F : Finset (Fin N),
      setup.system_entropy - setup.S_fragment F ≤ setup.S_system_fragment F)
    -- Capacity coupling: fragment entropy ≤ fragment size × ceiling L.
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    {F : Finset (Fin N)}
    (hF : fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    (1 - δ) * setup.system_entropy ≤ 2 * ((F.card : ℝ) * L) := by
  have h1 := hAL F
  have h2 := hcap F
  unfold fragmentMutualInfo at hF
  linarith

/-- **THE OBJECTIVITY BOUND (capacity form).**

Redundancy is capped by the environment's information capacity:

  R_δ · (1-δ) · S(ρ_S) ≤ 2 · N · L

Each of the R_δ independent observers needs a fragment carrying
(1-δ)·S(ρ_S) of information; by `sufficient_fragment_card_lower_bound`
such a fragment occupies at least (1-δ)·S/(2L) of the N subsystems, so
at most 2NL/((1-δ)·S) disjoint copies fit.

The bound BEATS the trivial `redundancy_le_card_env` ceiling exactly
when (1-δ)·S(ρ_S) > 2L — information-rich systems admit FEWER
independent observers. Objectivity is a resource that large facts
consume faster.

Stated in product form (division form in
`objectivity_finite_in_bounded_region`); proof mirrors the csInf idiom
of `redundancy_scales_linearly`. -/
theorem redundancy_le_of_capacity
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1)
    -- System carries non-trivial information.
    (hsys : 0 < setup.system_entropy)
    -- Positive per-subsystem capacity ceiling.
    (L : ℝ) (hL : 0 < L)
    -- Araki–Lieb direction at the oracle level.
    (hAL : ∀ F : Finset (Fin N),
      setup.system_entropy - setup.S_fragment F ≤ setup.S_system_fragment F)
    -- Capacity coupling to the ceiling L.
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    -- Non-vacuity: some fragment meets the threshold (kills the
    -- sInf-∅/1-div-0 junk-value degeneracy; physically, at least one
    -- observer CAN learn the state).
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    redundancy setup δ * ((1 - δ) * setup.system_entropy) ≤
      2 * (N : ℝ) * L := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hD : 0 < (1 - δ) * setup.system_entropy := mul_pos (by linarith) hsys
  have hNL : (0 : ℝ) < 2 * (N : ℝ) * L := by positivity
  -- Every member of the threshold set is ≥ ((1-δ)·S)/(2NL).
  have hlb : (1 - δ) * setup.system_entropy / (2 * (N : ℝ) * L) ≤
      minSufficientFraction setup δ := by
    obtain ⟨F₀, hF₀⟩ := hne
    unfold minSufficientFraction
    apply le_csInf
    · exact ⟨(F₀.card : ℝ) / N, F₀, hF₀, rfl⟩
    · rintro y ⟨G, hG_thresh, hyeq⟩
      rw [← hyeq]
      rw [div_le_div_iff₀ hNL hN_pos]
      have hG := sufficient_fragment_card_lower_bound setup δ L hAL hcap hG_thresh
      calc (1 - δ) * setup.system_entropy * (N : ℝ)
          ≤ 2 * ((G.card : ℝ) * L) * (N : ℝ) :=
            mul_le_mul_of_nonneg_right hG hN_pos.le
        _ = (G.card : ℝ) * (2 * (N : ℝ) * L) := by ring
  -- msf is positive, so redundancy = 1/msf is finite and bounded.
  have hred : redundancy setup δ ≤
      2 * (N : ℝ) * L / ((1 - δ) * setup.system_entropy) := by
    unfold redundancy
    have h := one_div_le_one_div_of_le (div_pos hD hNL) hlb
    rwa [one_div_div] at h
  calc redundancy setup δ * ((1 - δ) * setup.system_entropy)
      ≤ (2 * (N : ℝ) * L / ((1 - δ) * setup.system_entropy)) *
          ((1 - δ) * setup.system_entropy) :=
        mul_le_mul_of_nonneg_right hred hD.le
    _ = 2 * (N : ℝ) * L := div_mul_cancel₀ _ (ne_of_gt hD)

/-! ## Part IV: The geometric form — objectivity costs geometry -/

/-- **THE OBJECTIVITY BOUND (geometric form).**

If the environment fits a region of radius R and energy E — the
confinement premise `hBek : N·L ≤ bekensteinBound R E`, i.e. the
environment's total information capacity is within the region's
Bekenstein budget — then

  R_δ · (1-δ) · S(ρ_S) ≤ 2 · bekensteinBound R E = 4πRE.

Only finitely many observers can objectively know a bit inside a
bounded region of spacetime, and the ceiling is geometric. This is the
composition the `QuantumInfoBridge` module wished for in prose
("Bekenstein: S ≤ 2πRE bounds now connect…") made an actual theorem. -/
theorem objectivity_geometrically_bounded
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (L : ℝ) (hL : 0 < L)
    (hAL : ∀ F : Finset (Fin N),
      setup.system_entropy - setup.S_fragment F ≤ setup.S_system_fragment F)
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy)
    (R E : ℝ)
    -- Confinement: the environment's capacity fits the region's
    -- Bekenstein budget. Explicit premise. For a 1-D resonator model
    -- (each fragment on its own straight Dirichlet segment ℓ ≤ 2R, E the
    -- computed excitation energy) RegionCapacity.lean (s912) DERIVES it
    -- for dual-rail carriers in every code-space state (`hBek_dualRail`),
    -- and for single-rail carriers holds it only in the regime
    -- H p ≤ π²·p₁, which is exactly this premise with R cancelled
    -- (`hBek_singleRail`, `singleRail_hBek_all_iff_regime`). Confinement
    -- alone does NOT imply it: `singleRail_dilute_breaks` is a confined
    -- single-rail environment where it, and this theorem's conclusion,
    -- fail. `dualRail_objectivity` / `singleRail_objectivity` are this
    -- theorem's first instantiations. General region-embedding glue is
    -- still not built; the opaque axiom `bekenstein_constrains_causet_size`
    -- (Pregeometry/CausalSet.lean, a causal-set cardinality bound) is a
    -- different claim and is untouched by that witness.
    (hBek : (N : ℝ) * L ≤ bekensteinBound R E) :
    redundancy setup δ * ((1 - δ) * setup.system_entropy) ≤
      2 * bekensteinBound R E := by
  have h := redundancy_le_of_capacity hN setup δ hδ1 hsys L hL hAL hcap hne
  linarith

/-- **THE OBJECTIVITY BOUND (closed form).**

  R_δ ≤ 4πRE / ((1-δ) · S(ρ_S))

The observer count falls with the information content of the fact being
witnessed: in a fixed region, rich facts support fewer independent
witnesses. Classical objective reality is a spacetime-extensive
resource. -/
theorem objectivity_finite_in_bounded_region
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (L : ℝ) (hL : 0 < L)
    (hAL : ∀ F : Finset (Fin N),
      setup.system_entropy - setup.S_fragment F ≤ setup.S_system_fragment F)
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy)
    (R E : ℝ)
    (hBek : (N : ℝ) * L ≤ bekensteinBound R E) :
    redundancy setup δ ≤
      4 * Real.pi * R * E / ((1 - δ) * setup.system_entropy) := by
  have hD : 0 < (1 - δ) * setup.system_entropy := mul_pos (by linarith) hsys
  rw [le_div_iff₀ hD]
  have h := objectivity_geometrically_bounded hN setup δ hδ1 hsys L hL
    hAL hcap hne R E hBek
  have hunfold : 2 * bekensteinBound R E = 4 * Real.pi * R * E := by
    unfold bekensteinBound; ring
  linarith

/-! ## Part V: The probe — the first `QDarwinismSetup` instance in the tree

Statement Verification Protocol #1 (vacuity): before this file, NO
instance of `QDarwinismSetup` existed anywhere in PhysProof — the joint
satisfiability of the Redundancy module's hypothesis set was unwitnessed.
The instance below closes that gap with the textbook GHZ profile: one
qubit S and a two-qubit environment in the branching state
(|000⟩+|111⟩)/√2, whose entropy oracles are

  S(ρ_F)  = 0 if F = ∅, else ln 2          (every marginal is ½,½)
  S(ρ_SF) = 0 if F = univ (global purity), else ln 2

giving the exact textbook mutual-information profile
  I(S:∅) = 0 · I(S:{i}) = S(ρ_S) (the classical plateau) ·
  I(S:univ) = 2·S(ρ_S) (the quantum ceiling),
Schmidt-consistent with `PureGlobalState`. The entropy value ln 2 enters
only as `vonNeumannEntropy mixedQubit` — in this module positivity is
proved via non-purity, no eigenvalue computed. (The value itself became
a theorem in s858: `vonNeumannEntropy_mixedQubit`, DiagonalEntropy.lean.) -/

/-- The maximally mixed qubit ρ = I/2 on ℂ². The scalar is written as an
explicit real coercion `((2⁻¹ : ℝ) : ℂ)` so the hermiticity/positivity
proofs ride the stable `Complex.conj_ofReal` / `Complex.ofReal_re` API
(cf. docs/COERCION-DISPLAY-PATTERNS.md on the two-coercion trap). -/
noncomputable def mixedQubit : DensityOperator (EuclideanSpace ℂ (Fin 2)) where
  op := (((2⁻¹ : ℝ) : ℂ)) • LinearMap.id
  hermitian := fun φ ψ => by
    simp only [LinearMap.smul_apply, LinearMap.id_apply, inner_smul_left,
      inner_smul_right, Complex.conj_ofReal]
  pos := fun ψ => by
    simp only [LinearMap.smul_apply, LinearMap.id_apply, inner_smul_right]
    show 0 ≤ RCLike.re ((RCLike.ofReal (K := ℂ) (2⁻¹ : ℝ)) * inner ℂ ψ ψ)
    rw [RCLike.re_ofReal_mul]
    exact mul_nonneg (by norm_num) inner_self_nonneg
  trace_one := by
    rw [map_smul, LinearMap.trace_id, smul_eq_mul]
    rw [finrank_euclideanSpace_fin]
    push_cast
    norm_num

/-- The maximally mixed qubit is not pure — by a trace argument
(tr(ρ²) = ½ ≠ 1 = tr(ρ)), never touching eigenvalues or the deprecated
`EuclideanSpace.single` API. -/
theorem mixedQubit_not_pure : ¬ mixedQubit.IsPure := by
  intro h
  have htr := congrArg (LinearMap.trace ℂ (EuclideanSpace ℂ (Fin 2))) h
  simp only [mixedQubit, LinearMap.smul_comp, LinearMap.comp_smul,
    LinearMap.id_comp, smul_smul, map_smul, LinearMap.trace_id,
    smul_eq_mul] at htr
  rw [finrank_euclideanSpace_fin] at htr
  push_cast at htr
  norm_num at htr

/-- The maximally mixed qubit has strictly positive entropy — from
non-purity via `vonNeumannEntropy_zero_iff_pure`, with no eigenvalue
computation. (The exact value is not needed here; it had lived only in
prose until s858 — now it is the theorem `vonNeumannEntropy_mixedQubit`
in DiagonalEntropy.lean.) -/
theorem mixedQubit_entropy_pos : 0 < vonNeumannEntropy mixedQubit := by
  rcases lt_or_eq_of_le (vonNeumannEntropy_nonneg mixedQubit) with h | h
  · exact h
  · exact absurd ((vonNeumannEntropy_zero_iff_pure mixedQubit).mp h.symm)
      mixedQubit_not_pure

/-- **The first concrete `QDarwinismSetup` in the tree**: the GHZ
branching profile (|000⟩+|111⟩)/√2 for one system qubit and N = 2
environment qubits, at the oracle level. -/
noncomputable def broadcastQubitSetup : QDarwinismSetup 2 where
  H_S := EuclideanSpace ℂ (Fin 2)
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := mixedQubit
  system_entropy := vonNeumannEntropy mixedQubit
  hsystem_entropy := rfl
  S_fragment := fun F =>
    if F = ∅ then 0 else vonNeumannEntropy mixedQubit
  S_system_fragment := fun F =>
    if F = Finset.univ then 0 else vonNeumannEntropy mixedQubit
  S_fragment_nonneg := fun F => by
    split
    · exact le_rfl
    · exact vonNeumannEntropy_nonneg mixedQubit
  S_system_fragment_nonneg := fun F => by
    split
    · exact le_rfl
    · exact vonNeumannEntropy_nonneg mixedQubit
  subadditivity := fun F => by
    have h0 := vonNeumannEntropy_nonneg mixedQubit
    split <;> split <;> linarith

/-- The GHZ profile has the exact textbook classical plateau:
I(S:{0}) = S(ρ_S). One environment qubit already carries the system's
full classical information. -/
theorem broadcastQubit_plateau :
    fragmentMutualInfo broadcastQubitSetup {0} =
      broadcastQubitSetup.system_entropy := by
  unfold fragmentMutualInfo broadcastQubitSetup
  norm_num [Finset.eq_univ_iff_forall]

/-- The GHZ profile satisfies `hI_empty`: observing nothing tells you
nothing. -/
theorem broadcastQubit_I_empty :
    fragmentMutualInfo broadcastQubitSetup ∅ = 0 := by
  unfold fragmentMutualInfo broadcastQubitSetup
  norm_num [Finset.eq_univ_iff_forall]

/-- The GHZ profile is Schmidt-consistent: it satisfies the
pure-global-state complementarity of `PureGlobalState`, because the
branching state (|000⟩+|111⟩)/√2 it models is globally pure. This
upgrades the probe from "structure-satisfiable" to "realizable by an
actual quantum state." -/
noncomputable def broadcastQubitPure : PureGlobalState broadcastQubitSetup where
  S_global_zero := by
    show (if (Finset.univ : Finset (Fin 2)) = Finset.univ then (0 : ℝ)
      else vonNeumannEntropy mixedQubit) = 0
    rw [if_pos rfl]
  fragment_complement := fun F => by
    show (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) =
      (if Fᶜ = Finset.univ then (0 : ℝ) else vonNeumannEntropy mixedQubit)
    simp only [Finset.compl_eq_univ_iff]
  system_fragment_complement := fun F => by
    show (if F = Finset.univ then (0 : ℝ) else vonNeumannEntropy mixedQubit) =
      (if Fᶜ = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit)
    simp only [Finset.compl_eq_empty_iff]

/-- **The quantum ceiling, exactly**: at the full environment the GHZ
profile's mutual information reaches 2·S(ρ_S) — the antisymmetric rise
above the classical plateau (via `complementary_redundancy`). This is
the quantity the 2025 superconducting-circuit experiment measures at
≈1.83·S (doi:10.1126/sciadv.adx6857), approaching this ceiling. -/
theorem broadcastQubit_full_env_ceiling :
    fragmentMutualInfo broadcastQubitSetup Finset.univ =
      2 * broadcastQubitSetup.system_entropy := by
  have h := complementary_redundancy broadcastQubitSetup Finset.univ
    broadcastQubitPure
  rw [Finset.compl_univ, broadcastQubit_I_empty] at h
  linarith

/-- The GHZ mutual-information profile on every nonempty proper fragment:
I(S:F) = S(ρ_S). Generalizes `broadcastQubit_plateau` from `{0}` to any
fragment strictly between ∅ and the full environment — the whole plateau,
not one point of it. -/
theorem broadcastQubit_mutualInfo_of_ne (F : Finset (Fin 2)) (hFe : F ≠ ∅)
    (hFu : F ≠ Finset.univ) :
    fragmentMutualInfo broadcastQubitSetup F =
      broadcastQubitSetup.system_entropy := by
  show vonNeumannEntropy mixedQubit +
      (if F = ∅ then 0 else vonNeumannEntropy mixedQubit) -
      (if F = Finset.univ then 0 else vonNeumannEntropy mixedQubit) =
    vonNeumannEntropy mixedQubit
  rw [if_neg hFe, if_neg hFu]
  ring

/-- **At δ = ½ the GHZ minimum sufficient fraction is exactly ½**: one
environment qubit is needed and suffices to meet the half-information
threshold I(S:F) ≥ ½·S(ρ_S). Membership via the plateau at `{0}`; the
lower bound because the threshold rejects ∅ (I(S:∅) = 0 < ½·S, as
S(ρ_S) > 0 by `mixedQubit_entropy_pos`). Proof shape follows
`bellPair_minSufficientFraction` (ObjectivitySharpness, s845). -/
theorem broadcastQubit_minSufficientFraction :
    minSufficientFraction broadcastQubitSetup (1/2) = 1/2 := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  have hmem : fragmentMutualInfo broadcastQubitSetup {0} ≥
      (1 - 1/2) * broadcastQubitSetup.system_entropy := by
    rw [broadcastQubit_plateau]
    show vonNeumannEntropy mixedQubit ≥
      (1 - 1/2) * vonNeumannEntropy mixedQubit
    linarith
  unfold minSufficientFraction
  apply le_antisymm
  · -- sInf ≤ ½ via the member {0}.
    apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · exact ⟨{0}, hmem, by norm_num⟩
  · -- ½ ≤ every member: the threshold rejects ∅.
    apply le_csInf
    · exact ⟨(({0} : Finset (Fin 2)).card : ℝ) / 2, {0}, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      have hFe : F ≠ ∅ := by
        rintro rfl
        rw [broadcastQubit_I_empty] at hF
        have hrw : (1 - 1/2 : ℝ) * broadcastQubitSetup.system_entropy =
            (1/2) * vonNeumannEntropy mixedQubit := by
          show (1 - 1/2 : ℝ) * vonNeumannEntropy mixedQubit = _
          ring
        rw [hrw] at hF
        nlinarith
      have hone : (1 : ℝ) ≤ (F.card : ℝ) := by
        have h1 : 1 ≤ F.card :=
          Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
        exact_mod_cast h1
      show (1 : ℝ) / 2 ≤ (F.card : ℝ) / (2 : ℕ)
      push_cast
      linarith

/-- **The GHZ redundancy at δ = ½ is exactly 2** — both single-qubit
fragments independently carry the system's full classical information.
This is the theorem behind `broadcastQubit_objectivity_bound`'s docstring
claim (which asserted R_½ = 2 in prose for four sessions before this
proof existed — the s844 narrative-overclaim class, closed here). -/
theorem broadcastQubit_redundancy :
    redundancy broadcastQubitSetup (1/2) = 2 := by
  unfold redundancy
  rw [broadcastQubit_minSufficientFraction]
  norm_num

/-- **The probe: every hypothesis of the objectivity bound is jointly
satisfiable** — exercised nondegenerately on the GHZ instance at
δ = ½, L = S(ρ_S). The bound reads R_½ · ½·S ≤ 4·S, and the GHZ
redundancy is R_½ = 2 — a theorem, `broadcastQubit_redundancy` above,
not a prose claim — so the inequality is honest: 2 · ½·S = S ≤ 4S. -/
theorem broadcastQubit_objectivity_bound :
    redundancy broadcastQubitSetup (1/2) *
      ((1 - 1/2) * broadcastQubitSetup.system_entropy) ≤
      2 * (2 : ℝ) * vonNeumannEntropy mixedQubit := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  refine redundancy_le_of_capacity (by norm_num) broadcastQubitSetup (1/2)
    (by norm_num) hS (vonNeumannEntropy mixedQubit) hS ?_ ?_ ?_
  · -- hAL: S - S_F ≤ S_SF, by cases on the GHZ oracle values.
    intro F
    show vonNeumannEntropy mixedQubit -
        (if F = ∅ then 0 else vonNeumannEntropy mixedQubit) ≤
        (if F = Finset.univ then 0 else vonNeumannEntropy mixedQubit)
    by_cases hFe : F = ∅
    · subst hFe
      rw [if_pos rfl,
        if_neg (by decide : ¬(∅ : Finset (Fin 2)) = Finset.univ)]
      linarith
    · by_cases hFu : F = Finset.univ
      · subst hFu
        rw [if_neg (by decide : ¬(Finset.univ : Finset (Fin 2)) = ∅),
          if_pos rfl]
        linarith
      · rw [if_neg hFe, if_neg hFu]
        linarith
  · -- hcap: S_F ≤ |F| · L, with L = S(ρ_S).
    intro F
    show (if F = ∅ then 0 else vonNeumannEntropy mixedQubit) ≤
        (F.card : ℝ) * vonNeumannEntropy mixedQubit
    by_cases hFe : F = ∅
    · subst hFe
      rw [if_pos rfl]
      exact mul_nonneg (Nat.cast_nonneg _) (vonNeumannEntropy_nonneg mixedQubit)
    · have hcard : 1 ≤ F.card :=
        Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      have hcardR : (1 : ℝ) ≤ (F.card : ℝ) := by exact_mod_cast hcard
      rw [if_neg hFe]
      nlinarith
  · -- hne: the singleton {0} meets the ½-threshold (it sits ON the plateau).
    refine ⟨{0}, ?_⟩
    rw [broadcastQubit_plateau]
    show broadcastQubitSetup.system_entropy ≥
      (1 - 1/2) * broadcastQubitSetup.system_entropy
    have : (0:ℝ) < broadcastQubitSetup.system_entropy := mixedQubit_entropy_pos
    linarith

/-- End-to-end geometric probe: a unit region (R = E = 1) accommodates
the qubit system, so the warm-up Bekenstein bound fires on the GHZ
instance. Uses exp(2π) ≥ 2π + 1 > 7 > 2 — no transcendental evaluation. -/
example : broadcastQubitSetup.system_entropy ≤ bekensteinBound 1 1 := by
  refine system_entropy_le_bekenstein broadcastQubitSetup 1 1 ?_ ?_
  · show 0 < Module.finrank ℂ (EuclideanSpace ℂ (Fin 2))
    rw [finrank_euclideanSpace_fin]; norm_num
  · show (Module.finrank ℂ (EuclideanSpace ℂ (Fin 2)) : ℝ) ≤
      bekensteinMaxStates 1 1
    rw [finrank_euclideanSpace_fin]
    unfold bekensteinMaxStates bekensteinBound
    have h1 : (2 : ℝ) * Real.pi * 1 * 1 + 1 ≤ Real.exp (2 * Real.pi * 1 * 1) :=
      Real.add_one_le_exp _
    have h2 : (3 : ℝ) < Real.pi := Real.pi_gt_three
    push_cast
    linarith

/-- Each single-qubit fragment of the GHZ instance meets the
half-information threshold — both fields of `StrongQuantumDarwinism`
below reduce to this one fact. Public per the house private-lemma
convention (session 150). -/
theorem broadcastQubit_singleton_meets_half (k : Fin 2) :
    fragmentMutualInfo broadcastQubitSetup {k} ≥
      (1 - 1/2) * broadcastQubitSetup.system_entropy := by
  have hne_univ : ({k} : Finset (Fin 2)) ≠ Finset.univ := by
    intro h
    have hcard := congrArg Finset.card h
    simp [Finset.card_univ] at hcard
  rw [broadcastQubit_mutualInfo_of_ne {k} (Finset.singleton_ne_empty k)
    hne_univ]
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  change vonNeumannEntropy mixedQubit ≥
    (1 - 1/2) * vonNeumannEntropy mixedQubit
  linarith

/-- **The first `StrongQuantumDarwinism` witness in the tree** — the GHZ
instance with singleton fragments `k ↦ {k}` at δ = ε = ½. Both fields
follow from the plateau: each single environment qubit already carries
the system's full classical information.

**Honesty note.** This witnesses the structure *as it exists*: its
`low_discord` field is the structure's own documented simplification (a
mutual-information bound standing in for the true discord condition —
see the inline SORRY STATUS at the field in `SpectrumBroadcast.lean`).
It is NOT a formalization of the full Le & Olaya-Castro (2019) zero-
discord condition; that upgrade needs `quantumDiscord` over reduced
states, the same partial-trace-over-subsets infrastructure the oracle
level defers. Before this witness the structure had ZERO named in-tree
producers (the s845 witness-census class) — every theorem quantifying
over it was satisfiable-unknown. -/
def broadcastQubit_strongQD :
    StrongQuantumDarwinism broadcastQubitSetup (fun k => {k}) (1/2) (1/2) where
  high_mutual_info := broadcastQubit_singleton_meets_half
  low_discord := broadcastQubit_singleton_meets_half

-- Type-check verification
#check @system_entropy_le_bekenstein
#check @minSufficientFraction_ge_inv_card
#check @minSufficientFraction_pos
#check @redundancy_le_card_env
#check @sufficient_fragment_card_lower_bound
#check @redundancy_le_of_capacity
#check @objectivity_geometrically_bounded
#check @objectivity_finite_in_bounded_region
#check @broadcastQubitSetup
#check @broadcastQubit_objectivity_bound
#check @broadcastQubit_mutualInfo_of_ne
#check @broadcastQubit_minSufficientFraction
#check @broadcastQubit_redundancy
#check @broadcastQubit_singleton_meets_half
#check @broadcastQubit_strongQD

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.system_entropy_le_bekenstein
assert_no_sorry QuantumDarwinism.minSufficientFraction_ge_inv_card
assert_no_sorry QuantumDarwinism.minSufficientFraction_pos
assert_no_sorry QuantumDarwinism.redundancy_le_card_env
assert_no_sorry QuantumDarwinism.sufficient_fragment_card_lower_bound
assert_no_sorry QuantumDarwinism.redundancy_le_of_capacity
assert_no_sorry QuantumDarwinism.objectivity_geometrically_bounded
assert_no_sorry QuantumDarwinism.objectivity_finite_in_bounded_region
assert_no_sorry QuantumDarwinism.mixedQubit_not_pure
assert_no_sorry QuantumDarwinism.mixedQubit_entropy_pos
assert_no_sorry QuantumDarwinism.broadcastQubit_objectivity_bound
assert_no_sorry QuantumDarwinism.broadcastQubit_plateau
assert_no_sorry QuantumDarwinism.broadcastQubit_I_empty
assert_no_sorry QuantumDarwinism.broadcastQubit_full_env_ceiling
assert_no_sorry QuantumDarwinism.broadcastQubit_mutualInfo_of_ne
assert_no_sorry QuantumDarwinism.broadcastQubit_minSufficientFraction
assert_no_sorry QuantumDarwinism.broadcastQubit_redundancy
assert_no_sorry QuantumDarwinism.broadcastQubit_singleton_meets_half
assert_no_sorry QuantumDarwinism.broadcastQubit_strongQD
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 841).
-- The objectivity-bound chain deliberately routes AROUND
-- `strongSubadditivity`, axiom-discharged until session 919 and now pure
-- kernel (the Araki–Lieb direction is the explicit `hAL` premise
-- instead), so every theorem here rests on nothing but propext,
-- Classical.choice and Quot.sound. These guards
-- turn that design decision into a build invariant: if a future edit
-- routes any of these through a project axiom, a `sorry`, or a
-- `native_decide`, the BUILD fails rather than the docstring quietly
-- going stale. See docs/AXIOM-LEDGER.md.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel system_entropy_le_bekenstein
assert_pure_kernel redundancy_le_of_capacity
assert_pure_kernel objectivity_geometrically_bounded
assert_pure_kernel objectivity_finite_in_bounded_region
assert_pure_kernel broadcastQubit_objectivity_bound
assert_pure_kernel broadcastQubit_minSufficientFraction
assert_pure_kernel broadcastQubit_redundancy
assert_pure_kernel broadcastQubit_strongQD
end PhysProof.QuantumDarwinism
-- ============================================================
