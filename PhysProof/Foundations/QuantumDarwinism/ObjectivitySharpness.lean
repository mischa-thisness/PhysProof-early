/- @dashboard
id: qd_objectivity_sharpness
label: QD Sharp Constant
phase: 9
difficulty: medium
blockedBy: qd_objectivity_bound
desc: The factor 2 in the Objectivity Bound is sharp, and it is exactly the quantum/classical divide. A two-Bell-pair witness saturates R_δ·(1-δ)·S = 2NL (no constant below 2 is provable from the bound's hypotheses), while a Holevo-type classicality premise I(S:F) ≤ S(ρ_F) provably halves the bound to R_δ·(1-δ)·S ≤ NL — closed form R_δ ≤ 2πRE/((1-δ)·S). GHZ satisfies the classical premise; the Bell-pair witness provably violates it.
relevance: Iteration D of the objectivity arc (s841-844). Answers the sharp-constant question both ways, kernel-pure with zero new axioms — the quantum witness attains the constant 2, the classical regime pays only 1, and the divide itself is a pair of machine-checked theorems (broadcastQubit_holevo vs bellPair_not_classical). Ships the SECOND QDarwinismSetup instance in the tree.
diffRationale: Medium. The saturation needs an exact minSufficientFraction computation (csInf equality, both directions), and the classical bound needs a case split at the full environment where the Holevo premise must honestly fail for pure global states.
ref: Zurek (2009), Blume-Kohout & Zurek (2006), Holevo (1973), Horodecki-Korbicz-Horodecki (2015), Araki & Lieb (1970)
url: https://en.wikipedia.org/wiki/Quantum_Darwinism
links:
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Blume-Kohout & Zurek, QD entanglement (2006) | https://arxiv.org/abs/quant-ph/0505031 | paper
  - Holevo, Information capacity bound (1973) | https://www.mathnet.ru/eng/ppi903 | paper
  - Korbicz, Horodecki & Horodecki, Spectrum broadcast structures (2014) | https://doi.org/10.1103/PhysRevLett.112.120402 | paper
  - Araki & Lieb, Entropy inequalities (1970) | https://doi.org/10.1007/BF01646092 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-15
---
# The Sharp Constant: Factor 2 Is the Price of Quantumness

Session 841 proved the Objectivity Bound R_δ·(1-δ)·S ≤ 2·N·L. This
module answers the question that bound left open — is the 2 tight? —
in both directions:

  SHARP.     A two-Bell-pair profile attains R_δ·(1-δ)·S = 2·N·L
             (equality, at δ = 0). No constant c < 2 admits the bound
             over the same hypothesis class.
  CLASSICAL. Under the Holevo classicality premise I(S:F) ≤ S(ρ_F)
             (proper fragments) + capacity fit S ≤ N·L, the bound
             HALVES:  R_δ·(1-δ)·S ≤ N·L,  R_δ ≤ 2πRE/((1-δ)·S).

The divide is itself a theorem pair: the GHZ broadcast instance
satisfies the classicality premise (with equality I = S_F on proper
fragments — the textbook plateau), while the saturating Bell-pair
witness provably violates it. Objectivity lives in the classical
regime, and the classical regime pays capacity factor 1; the factor 2
is reachable only by maximally quantum correlations, which are
precisely the ones with NO redundant (objective) content.

## What this is NOT (non-claims)

1. Sharpness is proved OVER THE HYPOTHESIS CLASS of
   `redundancy_le_of_capacity` (oracle-level setups + hAL + hcap +
   hne). The witness is Schmidt-consistent (`PureGlobalState`) and its
   profile is realized by two independent Bell pairs (S = S₁S₂ ≅ ℂ⁴,
   E = E₁E₂, each pair maximally entangled); the in-tree witness stays
   at the oracle level, the same witness depth as `broadcastQubitSetup`.
2. The classical bound takes its classicality as an explicit premise
   (`hHolevo`), the session-204–207 convention — it does not claim to
   derive classicality from anything.
3. Equality holds at δ = 0 and N = 2; for δ > 0 the same profile
   family at larger N approaches the constant 2 up to an integrality
   gap. The δ = 0 member suffices to pin the constant.
4. No claim about quantum gravity is made or implied (see the
   ObjectivityBound module's non-claims block, inherited unchanged).
-/

/- NARRATIVE
This module closes the sharp-constant question for the Objectivity Bound of
session 841, in both directions at once. Downward: no constant smaller than 2
is provable — a second concrete QDarwinismSetup instance, the two-Bell-pair
profile (each environment qubit a Bell partner of half the system), satisfies
every hypothesis of redundancy_le_of_capacity and attains the bound with
equality at δ = 0, so any improvement of the constant is refuted by a witness.
Upward: the constant 2 is a quantum phenomenon — adding the Holevo-type
classicality premise I(S:F) ≤ S(ρ_F) for proper fragments (true for all
classical-on-S states, in particular for spectrum-broadcast structures)
provably halves the bound to R_δ·(1-δ)·S ≤ N·L, with the closed geometric
form R_δ ≤ 2πRE/((1-δ)·S). The two regimes are separated by machine-checked
theorems: the GHZ broadcast instance satisfies the classical premise with
equality on every proper fragment (the textbook plateau), while the Bell-pair
witness provably violates it at a named fragment. Every theorem is kernel-pure
and the chain adds zero new axioms.
-/

/- PLAIN
A courtroom can hold N seats. A classical fact — a rumor already broadcast to
everyone — lets each seated witness independently confirm it, and the seat
count caps the witnesses one-for-one: capacity factor 1. A quantum secret
shared as entangled pairs is different: each seat holds half of a private
two-party handshake, and bookkeeping total correlations (which count each
handshake from both ends) lets the room "hold" twice its seat count — capacity
factor 2. This module proves both numbers are exact: the handshake room
really reaches 2, the broadcast room can never exceed 1, and no room can beat
the handshake number. The kicker: the handshake room contains no objective
fact at all — nobody in it can tell a third party what the secret was — so
objectivity, the thing redundancy measures, always lives under the factor-1
ceiling.
confidence: 74
breaks: the "handshake counted from both ends" image compresses why quantum
mutual information reaches 2·min(S_S,S_F) for pure states — the real mechanism
is entanglement entropy appearing in both marginals, not double-counting; and
"nobody can tell a third party" overstates the formal content, which is only
that the Bell witness violates the Holevo premise, not a no-broadcasting
theorem.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: The classical bound — capacity factor 1

The Holevo premise `hHolevo`: for every PROPER fragment, the S:F mutual
information is at most the fragment's own entropy, I(S:F) ≤ S(ρ_F).

* True for every classical-on-S (cq) state ρ_SF = Σ pᵢ |i⟩⟨i| ⊗ ρ_F^i:
  there I(S:F) equals the Holevo quantity χ ≤ S(ρ_F) (Holevo 1973).
  Spectrum-broadcast structures — the states that make facts objective
  (Korbicz–Horodecki–Horodecki 2014) — are cq, so the objectivity
  regime satisfies this premise.
* The restriction to proper fragments is forced and honest: for a PURE
  global state with S(ρ_S) > 0, the full environment has
  I(S:E) = 2·S(ρ_S) > S(ρ_S) = S(ρ_E), so the premise at F = univ
  would exclude every pure-global-state model. The full-environment
  member is handled by the capacity-fit premise `hcapS` instead.
* `hcapS` — the system's information fits the environment's capacity,
  S(ρ_S) ≤ N·L. Physically prior to any redundancy claim: an
  environment that cannot hold one copy certainly cannot hold many. -/

/-- **THE OBJECTIVITY BOUND, CLASSICAL REGIME (capacity form).**

Under the Holevo classicality premise, redundancy is capped by the
environment's capacity WITHOUT the quantum factor 2:

  R_δ · (1-δ) · S(ρ_S) ≤ N · L

Compare `redundancy_le_of_capacity` (factor 2, no classicality
premise). The gap between the two is exactly the quantum
mutual-information ceiling; `bellPair_not_classical` below shows the
factor-2-saturating witness violates this theorem's premise, and
`capacity_constant_lt_two_fails` shows the premise cannot simply be
dropped. -/
theorem redundancy_le_of_capacity_classical
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    -- System carries non-trivial information.
    (hsys : 0 < setup.system_entropy)
    -- Positive per-subsystem capacity ceiling.
    (L : ℝ) (hL : 0 < L)
    -- Capacity fit: the system's information fits the environment.
    (hcapS : setup.system_entropy ≤ (N : ℝ) * L)
    -- Holevo classicality: proper fragments hold no more about S than
    -- they hold at all. True for cq states (Holevo 1973); the SBS /
    -- objectivity regime. Necessarily restricted to proper fragments
    -- (see the section docstring).
    (hHolevo : ∀ F : Finset (Fin N), F ≠ Finset.univ →
      fragmentMutualInfo setup F ≤ setup.S_fragment F)
    -- Capacity coupling to the ceiling L.
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    -- Non-vacuity: some fragment meets the threshold.
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy) :
    redundancy setup δ * ((1 - δ) * setup.system_entropy) ≤ (N : ℝ) * L := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hD : 0 < (1 - δ) * setup.system_entropy := mul_pos (by linarith) hsys
  have hNL : (0 : ℝ) < (N : ℝ) * L := by positivity
  -- Every member of the threshold set is ≥ ((1-δ)·S)/(N·L).
  have hlb : (1 - δ) * setup.system_entropy / ((N : ℝ) * L) ≤
      minSufficientFraction setup δ := by
    obtain ⟨F₀, hF₀⟩ := hne
    unfold minSufficientFraction
    apply le_csInf
    · exact ⟨(F₀.card : ℝ) / N, F₀, hF₀, rfl⟩
    · rintro y ⟨G, hG_thresh, hyeq⟩
      rw [← hyeq]
      rw [div_le_div_iff₀ hNL hN_pos]
      by_cases hGu : G = Finset.univ
      · -- Full environment: fraction 1, handled by the capacity fit.
        subst hGu
        have hcard : ((Finset.univ : Finset (Fin N)).card : ℝ) = (N : ℝ) := by
          simp
        rw [hcard]
        have h1 : (1 - δ) * setup.system_entropy ≤ (N : ℝ) * L :=
          le_trans (by nlinarith) hcapS
        nlinarith
      · -- Proper fragment: (1-δ)·S ≤ I(G) ≤ S_G ≤ |G|·L.
        have hchain : (1 - δ) * setup.system_entropy ≤ (G.card : ℝ) * L :=
          le_trans (le_trans hG_thresh (hHolevo G hGu)) (hcap G)
        calc (1 - δ) * setup.system_entropy * (N : ℝ)
            ≤ (G.card : ℝ) * L * (N : ℝ) :=
              mul_le_mul_of_nonneg_right hchain hN_pos.le
          _ = (G.card : ℝ) * ((N : ℝ) * L) := by ring
  -- msf is positive, so redundancy = 1/msf is finite and bounded.
  have hred : redundancy setup δ ≤
      (N : ℝ) * L / ((1 - δ) * setup.system_entropy) := by
    unfold redundancy
    have h := one_div_le_one_div_of_le (div_pos hD hNL) hlb
    rwa [one_div_div] at h
  calc redundancy setup δ * ((1 - δ) * setup.system_entropy)
      ≤ ((N : ℝ) * L / ((1 - δ) * setup.system_entropy)) *
          ((1 - δ) * setup.system_entropy) :=
        mul_le_mul_of_nonneg_right hred hD.le
    _ = (N : ℝ) * L := div_mul_cancel₀ _ (ne_of_gt hD)

/-- **Classical regime, geometric form**: within a region of radius R
and energy E, classical redundancy is capped by the Bekenstein bound
itself — not twice it. Compare `objectivity_geometrically_bounded`. -/
theorem objectivity_geometrically_bounded_classical
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (L : ℝ) (hL : 0 < L)
    (hcapS : setup.system_entropy ≤ (N : ℝ) * L)
    (hHolevo : ∀ F : Finset (Fin N), F ≠ Finset.univ →
      fragmentMutualInfo setup F ≤ setup.S_fragment F)
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy)
    (R E : ℝ)
    (hBek : (N : ℝ) * L ≤ bekensteinBound R E) :
    redundancy setup δ * ((1 - δ) * setup.system_entropy) ≤
      bekensteinBound R E :=
  le_trans (redundancy_le_of_capacity_classical hN setup δ hδ0 hδ1 hsys
    L hL hcapS hHolevo hcap hne) hBek

/-- **Classical regime, closed form**:

  R_δ ≤ 2πRE / ((1-δ) · S(ρ_S))

— half the quantum ceiling `objectivity_finite_in_bounded_region`.
In a fixed region, classical (objective) facts admit at most half the
independent witnesses that raw total-correlation bookkeeping would
allow. -/
theorem objectivity_finite_in_bounded_region_classical
    {N : ℕ} (hN : 0 < N)
    (setup : QDarwinismSetup N) (δ : ℝ)
    (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (hsys : 0 < setup.system_entropy)
    (L : ℝ) (hL : 0 < L)
    (hcapS : setup.system_entropy ≤ (N : ℝ) * L)
    (hHolevo : ∀ F : Finset (Fin N), F ≠ Finset.univ →
      fragmentMutualInfo setup F ≤ setup.S_fragment F)
    (hcap : ∀ F : Finset (Fin N), setup.S_fragment F ≤ (F.card : ℝ) * L)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo setup F ≥ (1 - δ) * setup.system_entropy)
    (R E : ℝ)
    (hBek : (N : ℝ) * L ≤ bekensteinBound R E) :
    redundancy setup δ ≤
      2 * Real.pi * R * E / ((1 - δ) * setup.system_entropy) := by
  have hD : 0 < (1 - δ) * setup.system_entropy :=
    mul_pos (by linarith) hsys
  rw [le_div_iff₀ hD]
  have h := objectivity_geometrically_bounded_classical hN setup δ hδ0 hδ1
    hsys L hL hcapS hHolevo hcap hne R E hBek
  have hunfold : bekensteinBound R E = 2 * Real.pi * R * E := by
    unfold bekensteinBound
    ring
  linarith

/-! ## Part II: The GHZ broadcast instance satisfies the classical premise

The `broadcastQubitSetup` of the ObjectivityBound module — the GHZ
profile, the tree's objectivity witness — sits squarely in the
classical regime: on every PROPER fragment its mutual information
EQUALS the fragment entropy (the textbook plateau, with nothing to
spare), so the Holevo premise holds with equality. -/

/-- The GHZ profile satisfies the Holevo classicality premise, with
equality on every proper fragment: I(S:F) = S(ρ_F). This is the
plateau seen from the classical side — a proper fragment is exactly as
informative about S as it is big. -/
theorem broadcastQubit_holevo :
    ∀ F : Finset (Fin 2), F ≠ Finset.univ →
      fragmentMutualInfo broadcastQubitSetup F ≤
        broadcastQubitSetup.S_fragment F := by
  intro F hFu
  unfold fragmentMutualInfo broadcastQubitSetup
  simp only [if_neg hFu]
  by_cases hFe : F = ∅ <;> simp [hFe]

/-- **The GHZ instance under the classical bound**: at δ = ½ and
L = S(ρ_S), the classical capacity form gives R·½S ≤ 2S — factor 1,
half of what `broadcastQubit_objectivity_bound` (factor 2) allows.
The objectivity witness pays the classical price, as it should. -/
theorem broadcastQubit_classical_bound :
    redundancy broadcastQubitSetup (1/2) *
      ((1 - 1/2) * broadcastQubitSetup.system_entropy) ≤
      (2 : ℝ) * vonNeumannEntropy mixedQubit := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  have hcapS : broadcastQubitSetup.system_entropy ≤
      ((2 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit := by
    show vonNeumannEntropy mixedQubit ≤
      ((2 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit
    push_cast
    linarith
  have h := redundancy_le_of_capacity_classical (N := 2) (by norm_num)
    broadcastQubitSetup (1/2) (by norm_num) (by norm_num)
    hS (vonNeumannEntropy mixedQubit) hS
    hcapS
    broadcastQubit_holevo
    ?_ ?_
  · calc redundancy broadcastQubitSetup (1/2) *
        ((1 - 1/2) * broadcastQubitSetup.system_entropy)
        ≤ ((2 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit := h
      _ = (2 : ℝ) * vonNeumannEntropy mixedQubit := by norm_num
  · -- hcap with L = S(ρ_S): as in broadcastQubit_objectivity_bound.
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
  · -- hne: the singleton {0} sits on the plateau.
    refine ⟨{0}, ?_⟩
    rw [broadcastQubit_plateau]
    have : (0:ℝ) < broadcastQubitSetup.system_entropy := mixedQubit_entropy_pos
    show broadcastQubitSetup.system_entropy ≥
      (1 - 1/2) * broadcastQubitSetup.system_entropy
    linarith

/-! ## Part III: The maximally mixed two-qubit system

The sharpness witness needs a system of Hilbert dimension 4 — by the
purification rank argument, NO qubit system admits a pure global state
with the extensive half-entropy profile below (the purifying dimension
must reach rank(ρ_E₁)·rank(ρ_E₂) = 4), while a two-qubit system
realizes it with two independent Bell pairs. -/

/-- The maximally mixed two-qubit state ρ = I/4 on ℂ⁴. Mirrors
`mixedQubit`; the explicit real coercion keeps the hermiticity and
positivity proofs on the stable RCLike API
(docs/COERCION-DISPLAY-PATTERNS.md, Pattern 6). -/
noncomputable def mixedTwoQubit :
    DensityOperator (EuclideanSpace ℂ (Fin 4)) where
  op := (((4⁻¹ : ℝ) : ℂ)) • LinearMap.id
  hermitian := fun φ ψ => by
    simp only [LinearMap.smul_apply, LinearMap.id_apply, inner_smul_left,
      inner_smul_right, Complex.conj_ofReal]
  pos := fun ψ => by
    simp only [LinearMap.smul_apply, LinearMap.id_apply, inner_smul_right]
    show 0 ≤ RCLike.re ((RCLike.ofReal (K := ℂ) (4⁻¹ : ℝ)) * inner ℂ ψ ψ)
    rw [RCLike.re_ofReal_mul]
    exact mul_nonneg (by norm_num) inner_self_nonneg
  trace_one := by
    rw [map_smul, LinearMap.trace_id, smul_eq_mul]
    rw [finrank_euclideanSpace_fin]
    push_cast
    norm_num

/-- The maximally mixed two-qubit state is not pure — trace argument,
tr(ρ²) = ¼ ≠ 1 = tr(ρ), no eigenvalues touched. -/
theorem mixedTwoQubit_not_pure : ¬ mixedTwoQubit.IsPure := by
  intro h
  have htr := congrArg (LinearMap.trace ℂ (EuclideanSpace ℂ (Fin 4))) h
  simp only [mixedTwoQubit, LinearMap.smul_comp, LinearMap.comp_smul,
    LinearMap.id_comp, smul_smul, map_smul, LinearMap.trace_id,
    smul_eq_mul] at htr
  rw [finrank_euclideanSpace_fin] at htr
  push_cast at htr
  norm_num at htr

/-- The maximally mixed two-qubit state has strictly positive entropy.
(The exact value ln 4 is true but never needed — every theorem below is
stated relative to this entropy.) -/
theorem mixedTwoQubit_entropy_pos : 0 < vonNeumannEntropy mixedTwoQubit := by
  rcases lt_or_eq_of_le (vonNeumannEntropy_nonneg mixedTwoQubit) with h | h
  · exact h
  · exact absurd ((vonNeumannEntropy_zero_iff_pure mixedTwoQubit).mp h.symm)
      mixedTwoQubit_not_pure

/-! ## Part IV: The Bell-pair witness — the second `QDarwinismSetup` in the tree

Two independent Bell pairs: system S = S₁S₂ (two qubits, ℂ⁴), environment
E = E₁E₂ (one qubit each), with S₁E₁ and S₂E₂ maximally entangled:

  |Ψ⟩ = |Φ⁺⟩_{S₁E₁} ⊗ |Φ⁺⟩_{S₂E₂}

Writing H = S(ρ_S) (= ln 4 physically), the entropy profile is EXTENSIVE:

  S(ρ_F)  = |F| · H/2        (each environment qubit carries H/2 = ln 2)
  S(ρ_SF) = (2-|F|) · H/2    (purity: joint entropy = complement entropy)

so I(S:F) = |F|·H — the mutual information grows LINEARLY, with no
plateau: this is the maximally quantum profile, the opposite extreme
from GHZ. Araki–Lieb is saturated at every fragment
(S - S_F = S_SF exactly), which is what lets the capacity bound's
factor 2 be attained. -/

/-- **The Bell-pair witness**: two independent Bell pairs at the oracle
level. The second concrete `QDarwinismSetup` instance in the tree, and
the extremal partner to `broadcastQubitSetup`: GHZ is maximal
redundancy (classical broadcast), this is zero redundancy (pure
pairwise entanglement). -/
noncomputable def bellPairSetup : QDarwinismSetup 2 where
  H_S := EuclideanSpace ℂ (Fin 4)
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := mixedTwoQubit
  system_entropy := vonNeumannEntropy mixedTwoQubit
  hsystem_entropy := rfl
  S_fragment := fun F =>
    (F.card : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2)
  S_system_fragment := fun F =>
    ((2 : ℝ) - (F.card : ℝ)) * (vonNeumannEntropy mixedTwoQubit / 2)
  S_fragment_nonneg := fun F =>
    mul_nonneg (Nat.cast_nonneg _)
      (by linarith [vonNeumannEntropy_nonneg mixedTwoQubit])
  S_system_fragment_nonneg := fun F => by
    have hle : F.card ≤ 2 := by
      simpa using Finset.card_le_univ F
    have hleR : (F.card : ℝ) ≤ 2 := by exact_mod_cast hle
    have := vonNeumannEntropy_nonneg mixedTwoQubit
    nlinarith
  subadditivity := fun F => by
    have hcH : (0:ℝ) ≤ (F.card : ℝ) * vonNeumannEntropy mixedTwoQubit :=
      mul_nonneg (Nat.cast_nonneg _) (vonNeumannEntropy_nonneg _)
    nlinarith [vonNeumannEntropy_nonneg mixedTwoQubit]

/-- The Bell-pair mutual information is exactly linear:
I(S:F) = |F| · S(ρ_S). No plateau — each new environment qubit adds a
full quantum share. Compare `broadcastQubit_plateau`, where the FIRST
qubit already carries everything. -/
theorem bellPair_mutualInfo (F : Finset (Fin 2)) :
    fragmentMutualInfo bellPairSetup F =
      (F.card : ℝ) * vonNeumannEntropy mixedTwoQubit := by
  unfold fragmentMutualInfo bellPairSetup
  ring

/-- The Bell-pair profile is Schmidt-consistent (`PureGlobalState`):
the realizing state |Φ⁺⟩⊗|Φ⁺⟩ is globally pure, and the extensive
profile satisfies both complementarity identities exactly. -/
noncomputable def bellPairPure : PureGlobalState bellPairSetup where
  S_global_zero := by
    show ((2 : ℝ) - ((Finset.univ : Finset (Fin 2)).card : ℝ)) * _ = 0
    simp
  fragment_complement := fun F => by
    have hle : F.card ≤ 2 := by simpa using Finset.card_le_univ F
    have hcompl : ((Fᶜ.card : ℕ) : ℝ) = 2 - (F.card : ℝ) := by
      rw [Finset.card_compl, Fintype.card_fin, Nat.cast_sub hle]
      norm_num
    show (F.card : ℝ) * _ = ((2 : ℝ) - (Fᶜ.card : ℝ)) * _
    rw [hcompl]
    ring
  system_fragment_complement := fun F => by
    have hle : F.card ≤ 2 := by simpa using Finset.card_le_univ F
    have hcompl : ((Fᶜ.card : ℕ) : ℝ) = 2 - (F.card : ℝ) := by
      rw [Finset.card_compl, Fintype.card_fin, Nat.cast_sub hle]
      norm_num
    show ((2 : ℝ) - (F.card : ℝ)) * _ = (Fᶜ.card : ℝ) * _
    rw [hcompl]

/-! ## Part V: Saturation — the factor 2 is attained -/

/-- At δ = 0 the Bell-pair minimum sufficient fraction is exactly ½:
one environment qubit is needed and suffices to meet the
full-information threshold I(S:F) ≥ S(ρ_S). -/
theorem bellPair_minSufficientFraction :
    minSufficientFraction bellPairSetup 0 = 1 / 2 := by
  have hH : 0 < vonNeumannEntropy mixedTwoQubit := mixedTwoQubit_entropy_pos
  have hmem : fragmentMutualInfo bellPairSetup {0} ≥
      (1 - 0) * bellPairSetup.system_entropy := by
    rw [bellPair_mutualInfo]
    show (({0} : Finset (Fin 2)).card : ℝ) * vonNeumannEntropy mixedTwoQubit ≥
      (1 - 0) * vonNeumannEntropy mixedTwoQubit
    norm_num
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
      rw [bellPair_mutualInfo] at hF
      have hone : (1 : ℝ) ≤ (F.card : ℝ) := by
        by_contra hlt
        push_neg at hlt
        have hz : (F.card : ℝ) = 0 := by
          have : F.card = 0 := by
            by_contra hnz
            have : 1 ≤ F.card := Nat.one_le_iff_ne_zero.mpr hnz
            have : (1 : ℝ) ≤ (F.card : ℝ) := by exact_mod_cast this
            linarith
          exact_mod_cast this
        rw [hz] at hF
        show False
        have : (1 - 0 : ℝ) * bellPairSetup.system_entropy =
            vonNeumannEntropy mixedTwoQubit := by
          show (1 - 0 : ℝ) * vonNeumannEntropy mixedTwoQubit = _
          ring
        rw [this] at hF
        nlinarith
      show (1 : ℝ) / 2 ≤ (F.card : ℝ) / (2 : ℕ)
      push_cast
      linarith

/-- The Bell-pair redundancy at δ = 0 is exactly 2. -/
theorem bellPair_redundancy : redundancy bellPairSetup 0 = 2 := by
  unfold redundancy
  rw [bellPair_minSufficientFraction]
  norm_num

/-- **The capacity bound holds on the Bell-pair witness** — every
hypothesis of `redundancy_le_of_capacity` is jointly satisfied at
δ = 0, L = S(ρ_S)/2, with `hAL` and `hcap` both holding with EQUALITY
(the Araki–Lieb-saturating profile). -/
theorem bellPair_objectivity_bound :
    redundancy bellPairSetup 0 *
      ((1 - 0) * bellPairSetup.system_entropy) ≤
      2 * (2 : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2) := by
  have hH : 0 < vonNeumannEntropy mixedTwoQubit := mixedTwoQubit_entropy_pos
  refine redundancy_le_of_capacity (by norm_num) bellPairSetup 0
    (by norm_num) hH (vonNeumannEntropy mixedTwoQubit / 2) (by positivity)
    ?_ ?_ ?_
  · -- hAL, with equality: S - S_F = S_SF at every fragment.
    intro F
    show vonNeumannEntropy mixedTwoQubit -
        (F.card : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2) ≤
        ((2 : ℝ) - (F.card : ℝ)) * (vonNeumannEntropy mixedTwoQubit / 2)
    exact le_of_eq (by ring)
  · -- hcap, with equality: S_F = |F|·L at every fragment.
    intro F
    show (F.card : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2) ≤
        (F.card : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2)
    exact le_rfl
  · -- hne: one qubit meets the δ = 0 threshold.
    refine ⟨{0}, ?_⟩
    rw [bellPair_mutualInfo]
    show (({0} : Finset (Fin 2)).card : ℝ) * vonNeumannEntropy mixedTwoQubit ≥
      (1 - 0) * bellPairSetup.system_entropy
    show (({0} : Finset (Fin 2)).card : ℝ) * vonNeumannEntropy mixedTwoQubit ≥
      (1 - 0) * vonNeumannEntropy mixedTwoQubit
    norm_num

/-- **SATURATION: the Objectivity Bound's factor 2 is attained.**

On the Bell-pair witness at δ = 0, with L = S(ρ_S)/2:

  R₀ · (1-0) · S(ρ_S)  =  2 · N · L      (equality, N = 2)

The left side is 2·S(ρ_S) (redundancy exactly 2), the right side is
2·2·(S/2) = 2·S(ρ_S). Together with `bellPair_objectivity_bound`, the
capacity bound of `redundancy_le_of_capacity` is EXACT here. -/
theorem bellPair_saturates_capacity :
    redundancy bellPairSetup 0 *
      ((1 - 0) * bellPairSetup.system_entropy) =
      2 * (2 : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2) := by
  rw [bellPair_redundancy]
  show (2 : ℝ) * ((1 - 0) * vonNeumannEntropy mixedTwoQubit) = _
  ring

/-- **SHARPNESS: no constant below 2 admits the capacity bound.**

For every c < 2, the c-version of `redundancy_le_of_capacity` FAILS on
the Bell-pair witness — which satisfies every one of the bound's
hypotheses (`bellPair_objectivity_bound` exhibits them). The constant
2 is therefore optimal over the bound's hypothesis class: improving it
requires strengthening the premises, and `redundancy_le_of_capacity_classical`
shows the Holevo classicality premise is one honest way to do so. -/
theorem capacity_constant_lt_two_fails (c : ℝ) (hc : c < 2) :
    ¬ (redundancy bellPairSetup 0 *
        ((1 - 0) * bellPairSetup.system_entropy) ≤
        c * (2 : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2)) := by
  have hH : 0 < vonNeumannEntropy mixedTwoQubit := mixedTwoQubit_entropy_pos
  rw [bellPair_saturates_capacity]
  intro h
  nlinarith

/-- **The saturating witness is NOT classical**: the Bell-pair profile
violates the Holevo premise at the proper fragment {0}, where
I(S:{0}) = S(ρ_S) = 2·S(ρ_{E₁}). The factor-2 gap between
`redundancy_le_of_capacity` and its classical refinement is exactly
this violation — machine-checked from both sides. -/
theorem bellPair_not_classical :
    ¬ (∀ F : Finset (Fin 2), F ≠ Finset.univ →
        fragmentMutualInfo bellPairSetup F ≤ bellPairSetup.S_fragment F) := by
  intro h
  have hH : 0 < vonNeumannEntropy mixedTwoQubit := mixedTwoQubit_entropy_pos
  have h0 := h {0} (by decide)
  rw [bellPair_mutualInfo] at h0
  have hS0 : bellPairSetup.S_fragment {0} =
      (({0} : Finset (Fin 2)).card : ℝ) *
        (vonNeumannEntropy mixedTwoQubit / 2) := rfl
  rw [hS0] at h0
  have hcard : ((({0} : Finset (Fin 2)).card : ℕ) : ℝ) = 1 := by norm_num
  rw [hcard] at h0
  nlinarith

-- Type-check verification
#check @redundancy_le_of_capacity_classical
#check @objectivity_geometrically_bounded_classical
#check @objectivity_finite_in_bounded_region_classical
#check @broadcastQubit_holevo
#check @broadcastQubit_classical_bound
#check @mixedTwoQubit
#check @bellPairSetup
#check @bellPairPure
#check @bellPair_minSufficientFraction
#check @bellPair_redundancy
#check @bellPair_saturates_capacity
#check @capacity_constant_lt_two_fails
#check @bellPair_not_classical

-- Inline probes (Core Principle 6): the two regimes are consistent —
-- the classical bound is strictly stronger where both apply, and the
-- quantum witness escapes it through a named premise violation.
example : redundancy bellPairSetup 0 *
    ((1 - 0) * bellPairSetup.system_entropy) ≤
    2 * (2 : ℝ) * (vonNeumannEntropy mixedTwoQubit / 2) :=
  le_of_eq bellPair_saturates_capacity

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.redundancy_le_of_capacity_classical
assert_no_sorry QuantumDarwinism.objectivity_geometrically_bounded_classical
assert_no_sorry QuantumDarwinism.objectivity_finite_in_bounded_region_classical
assert_no_sorry QuantumDarwinism.broadcastQubit_holevo
assert_no_sorry QuantumDarwinism.broadcastQubit_classical_bound
assert_no_sorry QuantumDarwinism.mixedTwoQubit_not_pure
assert_no_sorry QuantumDarwinism.mixedTwoQubit_entropy_pos
assert_no_sorry QuantumDarwinism.bellPair_mutualInfo
assert_no_sorry QuantumDarwinism.bellPair_minSufficientFraction
assert_no_sorry QuantumDarwinism.bellPair_redundancy
assert_no_sorry QuantumDarwinism.bellPair_objectivity_bound
assert_no_sorry QuantumDarwinism.bellPair_saturates_capacity
assert_no_sorry QuantumDarwinism.capacity_constant_lt_two_fails
assert_no_sorry QuantumDarwinism.bellPair_not_classical
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 845).
-- The sharp-constant chain inherits the ObjectivityBound design: it
-- routes AROUND `strongSubadditivity`, axiom-discharged until session
-- 919 and now pure kernel (the classical regime takes Holevo as an
-- explicit premise; the witness side needs no entropy inequality at all
-- beyond the structure fields), so every theorem rests on nothing but
-- propext, Classical.choice and Quot.sound. See docs/AXIOM-LEDGER.md.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel redundancy_le_of_capacity_classical
assert_pure_kernel objectivity_geometrically_bounded_classical
assert_pure_kernel objectivity_finite_in_bounded_region_classical
assert_pure_kernel broadcastQubit_classical_bound
assert_pure_kernel bellPair_saturates_capacity
assert_pure_kernel capacity_constant_lt_two_fails
assert_pure_kernel bellPair_not_classical
end PhysProof.QuantumDarwinism
-- ============================================================
