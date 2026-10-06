/- @dashboard
id: classical_broadcast
label: Classical Broadcast (CAS)
phase: 6
difficulty: medium
blocks:
blockedBy: qd_redundancy, qd_objectivity_sharpness
desc: The first general-N QDarwinismSetup instance — a classical coarse-graining / complex-adaptive-systems (CAS) reading of redundancy, where one macro-bit is perfectly copied into N agents. Proves the classical mutual-information profile is a plateau WITHOUT the quantum ceiling (I(S:F) = S for EVERY nonempty fragment, including the full environment, vs. the GHZ instance's 2S at univ), that the global state is provably outside the PureGlobalState regime, that the Holevo classicality premise holds at every fragment (not just proper ones), and that redundancy is exactly extensive, R_δ = N for all 0 ≤ δ < 1.
relevance: Zurek's quantum/classical divide as a machine-checked theorem pair — casBroadcast_ceiling_eq_S (= S) against broadcastQubit_full_env_ceiling (= 2S), and casBroadcast_not_pure against broadcastQubitPure witnessing the purity divide from both sides. Gives redundancy_scales_linearly its first witness family (R_δ = N exactly, at every environment size) and formalizes EXTENSIVE redundancy as the CAS notion of a maximally objective collectively-computed macro-variable (Flack/Krakauer).
diffRationale: Medium. The oracle assignment and plateau/ceiling/purity theorems are short case splits, but the general-N two-sided csInf characterization of minSufficientFraction (= 1/N) needs the singleton-membership + threshold-rejects-empty argument with general-N cast arithmetic, and the δ-corner analysis (δ = 1 makes ∅ qualify and collapses the sInf to 0) has to be gotten exactly right rather than papered over.
ref: Zurek (2009) Nature Physics 5, 181; Flack (2017) Phil. Trans. R. Soc. A 375:20160338; Korbicz (2021) Quantum 5, 571
url: https://doi.org/10.1038/nphys1202
links:
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Flack, Coarse-graining as a downward causation mechanism (2017) | https://doi.org/10.1098/rsta.2016.0338 | paper
  - Korbicz, Roads to objectivity — a review (2021) | https://doi.org/10.22331/q-2021-11-08-571 | paper
  - Rosas et al., Reconciling emergences (2020) | https://doi.org/10.1371/journal.pcbi.1008289 | paper
  - Ciampini et al., Experimental signature of quantum Darwinism (2018) | https://doi.org/10.1103/PhysRevA.98.020101 | paper
integrity: 100
findings: 0
contagion: 0
---
# Classical Broadcast: the plateau without the ceiling

The GHZ instance (`broadcastQubitSetup`) shows the QUANTUM branching
profile: a plateau I(S:F) = S on proper fragments that jumps to 2S at
the full environment, forced by global purity. This module builds its
classical mirror: a macro-bit perfectly copied into N agents — the
coarse-grained, complex-adaptive-systems (CAS) reading of redundancy —
whose global state is a MIXED classical ensemble. The profile is

  I(S:∅) = 0 · I(S:F) = S for EVERY nonempty F **including univ**.

No purity, no antisymmetric rise, no quantum ceiling. The pair

  casBroadcast_ceiling_eq_S  (classical: I(S:univ) = S)
  broadcastQubit_full_env_ceiling  (quantum: I(S:univ) = 2S)

is Zurek's quantum/classical divide as a theorem pair, and

  casBroadcast_not_pure  ·  broadcastQubitPure

witnesses the purity divide from both sides. The redundancy is exactly
extensive: R_δ = N for every 0 ≤ δ < 1 — the first general-N redundancy
computation in the tree, and the first witness family for
`redundancy_scales_linearly`.

## What this is NOT (non-claims)

1. **A NEW proposed instantiation, not an application of established
   results.** No peer-reviewed work applies quantum-Darwinist redundancy
   QUANTITATIVELY to classical complex-adaptive systems. The CAS reading
   (Flack/Krakauer coarse-graining: a collectively-computed macro-variable
   carried redundantly by agents) is this module's proposal, stated at the
   oracle level so it can be checked, contested, or falsified.
2. **Oracle-level witness depth.** The entropies are DECLARED profile
   data: `S_fragment` and `S_system_fragment` are assigned the values the
   perfectly-correlated classical ensemble p(0) = p(1) = ½ would have, and
   `ρ_S = mixedQubit` is a stand-in anchoring the von Neumann tie.
   Nothing here is computed from a measured joint distribution. The
   Shannon-pinned upgrade landed in s856 (`DiagonalEntropy.lean`,
   `casBroadcastSetupH`), and since s858 the stand-in itself is pinned —
   `vonNeumannEntropy_mixedQubit` computes S(mixedQubit) = Real.log 2
   there. THIS module's oracles remain declared.
3. **Only the `*_classical` capacity-factor-1 family applies.** The
   `PureGlobalState` / `complementary_redundancy` bookkeeping (the 2S
   ceiling) is quantum-only, and `casBroadcast_not_pure` PROVES this
   instance is outside it, for every N including N = 0.
4. **Where the CAS reading breaks.** It fails where emergence is
   synergy-dominated (Rosas et al. 2020, PLoS Comput Biol 16:e1008289 —
   macro-variables carried jointly, invisible to every small fragment,
   i.e. exactly NOT this profile), and where agents interact and adapt so
   records decay (Ciampini et al. 2018, PRA 98:020101). A plain
   mutual-information plateau is also the WEAKEST of the three roads to
   objectivity (Korbicz 2021, Quantum 5, 571): it does not by itself
   certify spectrum-broadcast structure or strong quantum Darwinism.
5. **Single-time entropy profile.** One snapshot of the record structure;
   no dynamics, no claim that the macro-bit is a slow variable, no claim
   about how the broadcast was produced.
-/

/- NARRATIVE
This module lands the first general-N instance of QDarwinismSetup: the
classical broadcast profile, one macro-bit perfectly copied into N agents —
the coarse-graining reading of redundancy proposed here for complex adaptive
systems. Where the GHZ witness models a PURE global state whose mutual
information plateaus at S on proper fragments and then doubles to 2S at the
full environment, the classical broadcast is a mixed ensemble: its joint
(system, fragment) entropy is the constant H(macro) = ln 2 at every fragment
including the empty and full ones, so the mutual information is a plateau
WITHOUT a ceiling — I(S:F) = S for every nonempty F, univ included. The
module machine-checks Zurek's quantum/classical divide as a theorem pair
(casBroadcast_ceiling_eq_S at S against broadcastQubit_full_env_ceiling at
2S), proves the instance is outside the pure-state regime from both sides
(casBroadcast_not_pure against broadcastQubitPure), shows the Holevo
classicality premise holds at EVERY fragment with no proper-fragment
restriction — the strictness contrast with the GHZ profile, which violates
it exactly at univ — and computes the redundancy exactly: the minimum
sufficient fraction is 1/N and R_δ = N for every 0 ≤ δ < 1, the first
general-N redundancy computation in the tree and the first witness family
for redundancy_scales_linearly. The δ = 1 corner is documented rather than
papered over: there the threshold degenerates to 0, the empty fragment
qualifies, and the sInf collapses to 0, which is why the hypothesis is
strict. Everything is at the oracle level of witness depth, stated as a NEW
proposed instantiation — no peer-reviewed work applies redundancy
quantitatively to classical CAS. (The Shannon-pinned upgrade this
narrative once named as future work landed in DiagonalEntropy.lean.)
-/

/- PLAIN
A town where every resident independently heard the same news item. Ask any
one resident and you recover the whole headline — that is the plateau. Ask
every resident at once and you learn nothing beyond the headline — there is
no bonus edition hiding in the whole town that no individual carries, which
is exactly the quantum ceiling this classical town lacks (the GHZ town pays
out double, but only if you interview absolutely everyone simultaneously).
The town's consensus is the objectivity of the coarse-grained fact, and the
redundancy count is exact: N residents, N independent copies, so the story
survives losing all but any one of them.
confidence: 82
breaks: the entropies are declared profile data, not measured from any real
town; the analogy hides that the "headline" is a single bit (ln 2) and that
real agents interact and let records decay, which this single-time snapshot
deliberately ignores; and the quantum side of the contrast (the double
payout) lives in a different module, not in this town.
-/

import PhysProof.Foundations.QuantumDarwinism.ObjectivitySharpness
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: The classical broadcast setup

One macro-bit, perfectly copied into N agents. The global state is the
MIXED classical ensemble p(0) = p(1) = ½ over the configurations
(0,0,…,0) and (1,1,…,1) of (S, E₁, …, E_N). Its entropy profile:

  S(ρ_F)  = 0 if F = ∅, else ln 2      (every marginal is ½,½)
  S(ρ_SF) = ln 2 for ALL F             (the joint always has exactly
                                        two equiprobable configurations —
                                        no purity anywhere)

Pre-flight checks (against the ensemble, before the oracles were
written): subadditivity S_SF ≤ S + S_F reads ln2 ≤ ln2 ± 0 at F = ∅ and
ln2 ≤ 2·ln2 elsewhere; the Araki–Lieb direction S − S_F ≤ S_SF reads
ln2 ≤ ln2 at F = ∅ and 0 ≤ ln2 elsewhere. Both hold, and both are
proved below (`subadditivity` field, `casBroadcast_arakiLieb`).

The value ln 2 enters only as `vonNeumannEntropy mixedQubit` — the
stand-in density operator anchoring the tie; within this module,
positivity comes from `mixedQubit_entropy_pos`, computation-free.
(Since s858 the anchor is also evaluated: `vonNeumannEntropy_mixedQubit`
in DiagonalEntropy.lean proves it equals `Real.log 2` exactly.) -/

/-- **The first general-N `QDarwinismSetup` in the tree**: the classical
broadcast (CAS) profile — one macro-bit perfectly copied into N agents,
at the oracle level.

This is a NEW proposed instantiation: no peer-reviewed work applies
quantum-Darwinist redundancy quantitatively to classical
complex-adaptive systems. The oracles are the entropy profile of the
perfectly-correlated classical ensemble p(0) = p(1) = ½ over
(S, E₁, …, E_N); `ρ_S = mixedQubit` is a symbolic stand-in (see the
module header, non-claim 2). Contrast `broadcastQubitSetup`, whose
`S_system_fragment` vanishes at `univ` (global purity): here it is
CONSTANT — the global state is mixed, and `casBroadcast_not_pure`
proves the instance is outside the pure-state regime. -/
noncomputable def casBroadcastSetup (N : ℕ) : QDarwinismSetup N where
  H_S := EuclideanSpace ℂ (Fin 2)
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := mixedQubit
  system_entropy := vonNeumannEntropy mixedQubit
  hsystem_entropy := rfl
  S_fragment := fun F =>
    if F = ∅ then 0 else vonNeumannEntropy mixedQubit
  S_system_fragment := fun _ => vonNeumannEntropy mixedQubit
  S_fragment_nonneg := fun F => by
    split
    · exact le_rfl
    · exact vonNeumannEntropy_nonneg mixedQubit
  S_system_fragment_nonneg := fun _ => vonNeumannEntropy_nonneg mixedQubit
  subadditivity := fun F => by
    have h0 := vonNeumannEntropy_nonneg mixedQubit
    split <;> linarith

/-! ## Part II: The classical plateau — at EVERY nonempty fragment -/

/-- **The classical plateau**: I(S:F) = S(ρ_S) for EVERY nonempty
fragment F — including `univ` (see `casBroadcast_ceiling_eq_S`). Any
single agent already carries the whole macro-bit, and no collection of
agents carries more. Compare `broadcastQubit_plateau`, where the same
equality holds only on PROPER nonempty fragments. -/
theorem casBroadcast_plateau (N : ℕ) (F : Finset (Fin N)) (hFe : F ≠ ∅) :
    fragmentMutualInfo (casBroadcastSetup N) F =
      (casBroadcastSetup N).system_entropy := by
  change vonNeumannEntropy mixedQubit +
      (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) -
      vonNeumannEntropy mixedQubit = vonNeumannEntropy mixedQubit
  rw [if_neg hFe]
  ring

/-- Observing no agents tells you nothing: I(S:∅) = 0. This is the
`hI_empty` hypothesis of `redundancy_scales_linearly`, discharged. -/
theorem casBroadcast_I_empty (N : ℕ) :
    fragmentMutualInfo (casBroadcastSetup N) (∅ : Finset (Fin N)) = 0 := by
  change vonNeumannEntropy mixedQubit +
      (if (∅ : Finset (Fin N)) = ∅ then (0 : ℝ)
        else vonNeumannEntropy mixedQubit) -
      vonNeumannEntropy mixedQubit = 0
  rw [if_pos rfl]
  ring

/-- **The plateau WITHOUT the ceiling — Zurek's quantum/classical divide,
classical side.** At the FULL environment the classical broadcast's
mutual information is still S(ρ_S), not 2·S(ρ_S):

  classical (this theorem):  I(S:univ) = S
  quantum (`broadcastQubit_full_env_ceiling`):  I(S:univ) = 2S

The quantum doubling is forced by global purity (Schmidt complementarity
via `complementary_redundancy`); the classical ensemble has no purity to
force it. The two theorems together are the divide, machine-checked. -/
theorem casBroadcast_ceiling_eq_S (N : ℕ) (hN : 0 < N) :
    fragmentMutualInfo (casBroadcastSetup N) Finset.univ =
      (casBroadcastSetup N).system_entropy := by
  have : Nonempty (Fin N) := Fin.pos_iff_nonempty.mp hN
  exact casBroadcast_plateau N Finset.univ Finset.univ_nonempty.ne_empty

/-! ## Part III: Outside the pure-state regime — provably -/

/-- **The purity divide, classical side**: the classical broadcast admits
NO `PureGlobalState` structure. A `PureGlobalState` would give
`S_global_zero : S_system_fragment univ = 0`, but here that oracle is
the CONSTANT `vonNeumannEntropy mixedQubit > 0` — so the
`complementary_redundancy` (2S) bookkeeping provably does not apply.
Holds for every N, including N = 0 (the oracle is constant, so even the
degenerate `univ = ∅` case carries entropy ln 2 = H(S) > 0).

Together with `broadcastQubitPure` (the GHZ instance IS a
`PureGlobalState`), the purity divide is witnessed from both sides:
one instance inside the pure regime, one proved outside it. -/
theorem casBroadcast_not_pure (N : ℕ) :
    IsEmpty (PureGlobalState (casBroadcastSetup N)) := by
  refine ⟨fun hpure => ?_⟩
  have h0 : vonNeumannEntropy mixedQubit = 0 := hpure.S_global_zero
  exact absurd h0 (ne_of_gt mixedQubit_entropy_pos)

/-! ## Part IV: The classicality premises, discharged -/

/-- **Holevo classicality at EVERY fragment** — no proper-fragment
restriction. Classically I(S:F) ≤ H(F) has no exception at the full
environment: here I(S:univ) = S = S_fragment(univ) (equality, for
N ≥ 1). This strictness contrast is content: the GHZ profile VIOLATES
the same inequality exactly at the fragments where its ceiling lives
(cf. `bellPair_not_classical`), which is why the
`redundancy_le_of_capacity_classical` premise must exclude `univ` to
admit pure-state models at all. The classical broadcast needs no such
exclusion. -/
theorem casBroadcast_holevo_all (N : ℕ) (F : Finset (Fin N)) :
    fragmentMutualInfo (casBroadcastSetup N) F ≤
      (casBroadcastSetup N).S_fragment F := by
  by_cases hFe : F = ∅
  · subst hFe
    rw [casBroadcast_I_empty]
    exact (casBroadcastSetup N).S_fragment_nonneg ∅
  · rw [casBroadcast_plateau N F hFe]
    change vonNeumannEntropy mixedQubit ≤
      if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit
    rw [if_neg hFe]

/-- The Holevo premise in the exact shape `redundancy_le_of_capacity_classical`
takes it (restricted to proper fragments). The restriction is VACUOUS
here — see `casBroadcast_holevo_all` — which is itself the classical
signature. -/
theorem casBroadcast_holevo (N : ℕ) (F : Finset (Fin N))
    (_hF : F ≠ Finset.univ) :
    fragmentMutualInfo (casBroadcastSetup N) F ≤
      (casBroadcastSetup N).S_fragment F :=
  casBroadcast_holevo_all N F

/-- The Araki–Lieb direction S − S_F ≤ S_SF holds at every fragment —
the `hAL` premise shape of `redundancy_le_of_capacity`, discharged on
the classical broadcast (equality at F = ∅, slack ln 2 elsewhere). -/
theorem casBroadcast_arakiLieb (N : ℕ) (F : Finset (Fin N)) :
    (casBroadcastSetup N).system_entropy -
      (casBroadcastSetup N).S_fragment F ≤
      (casBroadcastSetup N).S_system_fragment F := by
  have h0 := vonNeumannEntropy_nonneg mixedQubit
  change vonNeumannEntropy mixedQubit -
      (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) ≤
      vonNeumannEntropy mixedQubit
  split <;> linarith

/-! ## Part V: Extensive redundancy — R_δ = N, exactly

The first general-N redundancy computation in the tree, and the first
witness family for `redundancy_scales_linearly` (which bounds R_δ from
below; here R_δ = N is computed exactly, at every environment size).
In CAS terms (Flack/Krakauer): the collectively-computed macro-variable
is maximally objective — every agent independently carries it.

**The δ = 1 corner is real and is why the hypothesis is strict.** At
δ = 1 the threshold (1−δ)·S degenerates to 0, so the EMPTY fragment
qualifies (I(S:∅) = 0 ≥ 0), the fraction 0 enters the sInf set, and
`minSufficientFraction` collapses to 0 — whence `redundancy` hits the
division-by-zero junk value. This is the `sInf` junk behavior the
statement-verification pass warned about; we keep `δ < 1` rather than
paper over it. Symmetrically, δ < 0 would EMPTY the threshold set
(no fragment reaches I > S), making the sInf junk again — whence
`0 ≤ δ`. -/

/-- **The minimum sufficient fraction is exactly 1/N** for every
0 ≤ δ < 1: any single agent meets the (1−δ)-threshold (membership,
via the plateau), and no fragment smaller than a single agent does
(the threshold (1−δ)·S > 0 rejects ∅). -/
theorem casBroadcast_minSufficientFraction (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    minSufficientFraction (casBroadcastSetup N) δ = 1 / N := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  have hN0 : 0 < N := hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN0
  -- Membership: the singleton {0} sits on the plateau and meets the
  -- threshold, since δ ≥ 0 gives (1−δ)·S ≤ S.
  have hmem : fragmentMutualInfo (casBroadcastSetup N)
      {(⟨0, hN0⟩ : Fin N)} ≥
      (1 - δ) * (casBroadcastSetup N).system_entropy := by
    rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
    change vonNeumannEntropy mixedQubit ≥
      (1 - δ) * vonNeumannEntropy mixedQubit
    linarith [mul_nonneg hδ0 hS.le]
  unfold minSufficientFraction
  apply le_antisymm
  · -- sInf ≤ 1/N via the singleton member.
    apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · refine ⟨{(⟨0, hN0⟩ : Fin N)}, hmem, ?_⟩
      rw [Finset.card_singleton]
      norm_num
  · -- 1/N ≤ every member: the threshold (1−δ)·S > 0 rejects ∅,
    -- so every qualifying fragment has ≥ 1 agent.
    apply le_csInf
    · exact ⟨_, {(⟨0, hN0⟩ : Fin N)}, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      have hFe : F ≠ ∅ := by
        intro hFempty
        subst hFempty
        rw [casBroadcast_I_empty] at hF
        have hF' : (0 : ℝ) ≥ (1 - δ) * vonNeumannEntropy mixedQubit := hF
        have h1δ : (0 : ℝ) < 1 - δ := by linarith
        have hpos := mul_pos h1δ hS
        linarith
      have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr
          (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [div_le_div_iff₀ hN_pos hN_pos]
      exact mul_le_mul_of_nonneg_right hcard hN_pos.le

/-- **Extensive redundancy: R_δ = N, exactly, for every 0 ≤ δ < 1.**
Every agent independently carries the macro-variable, so the
macro-bit is encoded exactly N times over — the CAS notion of a
maximally objective collectively-computed macro-variable, and the
first exact general-N redundancy in the tree. (At δ = 1 the value
degenerates through the sInf junk corner — see the Part V header —
which is why the hypothesis is strict.) -/
theorem casBroadcast_redundancy (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetup N) δ = N := by
  unfold redundancy
  rw [casBroadcast_minSufficientFraction N hN δ hδ0 hδ1, one_div_one_div]

/-- Concrete exercise, N = 3 at δ = ½: three agents, redundancy exactly 3. -/
example : redundancy (casBroadcastSetup 3) (1 / 2) = 3 := by
  rw [casBroadcast_redundancy 3 (by norm_num) (1 / 2) (by norm_num)
    (by norm_num)]
  norm_num

-- Type-check verification
#check @casBroadcastSetup
#check @casBroadcast_plateau
#check @casBroadcast_I_empty
#check @casBroadcast_ceiling_eq_S
#check @casBroadcast_not_pure
#check @casBroadcast_holevo_all
#check @casBroadcast_holevo
#check @casBroadcast_arakiLieb
#check @casBroadcast_minSufficientFraction
#check @casBroadcast_redundancy

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.casBroadcast_plateau
assert_no_sorry QuantumDarwinism.casBroadcast_I_empty
assert_no_sorry QuantumDarwinism.casBroadcast_ceiling_eq_S
assert_no_sorry QuantumDarwinism.casBroadcast_not_pure
assert_no_sorry QuantumDarwinism.casBroadcast_holevo_all
assert_no_sorry QuantumDarwinism.casBroadcast_holevo
assert_no_sorry QuantumDarwinism.casBroadcast_arakiLieb
assert_no_sorry QuantumDarwinism.casBroadcast_minSufficientFraction
assert_no_sorry QuantumDarwinism.casBroadcast_redundancy
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards.
-- The classical-broadcast chain inherits the ObjectivityBound design:
-- it routes AROUND `strongSubadditivity`, axiom-discharged until
-- session 919 and now pure kernel (the entropy profile is oracle data
-- on the structure; the Araki–Lieb direction is proved as a lemma, not
-- assumed as an axiom), so every theorem here rests on nothing but
-- propext, Classical.choice and Quot.sound. See docs/AXIOM-LEDGER.md.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel casBroadcast_plateau
assert_pure_kernel casBroadcast_ceiling_eq_S
assert_pure_kernel casBroadcast_not_pure
assert_pure_kernel casBroadcast_minSufficientFraction
assert_pure_kernel casBroadcast_redundancy
end PhysProof.QuantumDarwinism
-- ============================================================
