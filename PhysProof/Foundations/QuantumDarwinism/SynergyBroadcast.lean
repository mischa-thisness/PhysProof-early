/- @dashboard
id: qd_synergy_broadcast
label: Synergy Broadcast (CAS Counterexample)
phase: 9
difficulty: medium
blocks:
blockedBy: qd_redundancy, classical_broadcast
domain: quantum_darwinism
witness_level: intended
desc: The synergy counterexample — the dual of casBroadcastSetup. A classical profile where the macro-variable lives ONLY in the parity (XOR) of all N agent records, so every proper coalition has ZERO mutual information with the system (synergy_I_proper), the plateau never forms (synergy_no_plateau), and redundancy collapses to exactly 1 (synergy_redundancy). Together with casBroadcast_redundancy = N, the two instances bracket the classical range — all-redundancy vs all-synergy — and prove the framework DETECTS synergy-dominated emergence rather than misreporting it as objectivity. Includes the honest N = 0 corner: that degenerate profile genuinely admits a PureGlobalState (synergyBroadcastZeroPure) while provably violating the Araki–Lieb direction (synergy_zero_violates_arakiLieb), which is why the headline theorems carry 0 < N.
relevance: Breaking point 2 of the CAS reading (META/qd-cas-coarse-graining-2026-08-19.md, after Rosas et al. 2020) said synergy-dominated emergence is the failure mode of the redundancy measure — a macro-variable carried in the synergy of many parts is invisible to every small fragment. This module witnesses that limit FROM INSIDE the framework: minSufficientFraction = 1 says only the full environment reads the bit, and R_δ = 1 says the "objectivity" count is one observer. The framework's verdict is correct — zero robustness — which is the content: redundancy does not mistake synergy for objectivity, it reports its absence.
diffRationale: Medium. The oracle arithmetic is linear (card-weighted multiples of one symbolic entropy), but the csInf argument dualizes casBroadcast_minSufficientFraction (dichotomy univ-vs-proper instead of nonempty-vs-empty), and the N = 0 corner required genuine verification — it admits purity (all three PureGlobalState fields hold vacuously) while violating Araki–Lieb, so the not-pure and Araki–Lieb theorems take 0 < N and the corner is documented with an explicit witness instead of being hypothesized away silently.
ref: Rosas et al. (2020), Zurek (2009), Daniels, Krakauer & Flack (2012)
url: https://en.wikipedia.org/wiki/Synergy
links:
  - Rosas et al., Reconciling emergences (2020) | https://doi.org/10.1371/journal.pcbi.1008289 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - QD-as-CAS research memo | /META/qd-cas-coarse-graining-2026-08-19.md | doc
integrity: 100
findings: 0
contagion: 0
---
# The Synergy Broadcast: where redundancy honestly reads zero

One macro-bit hidden in the PARITY of N agent records: any N−1 records
are pure noise about it; all N together determine it. Every proper
coalition has I(S:F) = 0, only the full environment reaches I = S, and
the redundancy is exactly 1 — no independent observers.

## What this is NOT (non-claims)
1. **Not a quantum profile.** The oracles are the Shannon entropies of
   the parity ensemble (r₁…r_{N−1} iid uniform, b uniform independent,
   r_N := b ⊕ r₁ ⊕ … ⊕ r_{N−1}), declared at oracle level with
   `ρ_S = mixedQubit` the same symbolic stand-in `casBroadcastSetup`
   uses. No joint distribution is constructed here — the
   `JointDistribution.lean` layer is the upgrade path.
2. **Not partial-information decomposition.** PID synergy is a finer,
   graded notion; this is the all-or-nothing XOR profile — the extreme
   point, not the general theory.
3. **The N = 0 corner is degenerate and admits purity.** All three
   `PureGlobalState` fields hold vacuously at N = 0
   (`synergyBroadcastZeroPure`), yet the profile violates the
   Araki–Lieb direction there (`synergy_zero_violates_arakiLieb`) —
   the structure accepts it because Araki–Lieb is not a
   `QDarwinismSetup` field. The headline theorems therefore carry
   `0 < N`, stated rather than hidden.
4. **At N = 1 the synergy and broadcast profiles COINCIDE** (one agent
   IS the whole environment); the redundancy bracket [1, N] is
   degenerate there. The contrast with `casBroadcastSetup` has content
   only for N ≥ 2.
-/

/- NARRATIVE
The dual witness the CAS reading needed. casBroadcastSetup (s855) is the
all-redundancy limit: every agent carries the whole macro-bit, R = N.
This module is the all-synergy limit: the macro-bit is the XOR of all N
records, so any proper coalition — including any single agent, and any
N−1 of them — has exactly zero mutual information with the system, the
information plateau never forms, the minimum sufficient fraction is 1
(only the full environment qualifies, by a csInf argument dual to the
broadcast one), and redundancy R_δ = 1 for every 0 ≤ δ < 1. Together the
two instances bracket the classical range and machine-check the memo's
breaking point 2: synergy-dominated emergence is invisible to every
small fragment, and the redundancy measure correctly reports zero
robustness instead of mistaking conformity of the whole for objectivity
of the parts. The honest corner: at N = 0 the profile admits a
PureGlobalState (all fields vacuous) while provably violating the
Araki–Lieb inequality — so the not-pure theorem takes 0 < N and the
corner gets an explicit witness plus a violation theorem rather than
silence.
-/

/- PLAIN
A committee hides its verdict by giving each member a random slip of
paper, arranged so that only the XOR of ALL slips spells the answer.
Interview any one member — or any all-but-one coalition — and you learn
exactly nothing; only the full room, together, can read the verdict. Our
ledger now certifies both extremes: yesterday's town where every citizen
carries the whole headline (redundancy N), and this committee where the
headline is carried by nobody short of everyone (redundancy 1). The
bookkeeping honestly reports the difference — which is the point: a
"collective secret" is not an objective fact, and the count says so.
confidence: 84
breaks: the slips-of-paper story is the exact XOR construction, but the
Lean object is its ENTROPY PROFILE declared at oracle level, not the
distribution itself; and "redundancy 1" means the minimum sufficient
fragment is the whole environment, not that one observer succeeds alone.
-/

import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: The synergy profile

Generative model (documented, not constructed — non-claim 1):
r₁…r_{N−1} iid uniform bits, b uniform independent,
r_N := b ⊕ r₁ ⊕ … ⊕ r_{N−1}. Then the N records alone are uniform on
{0,1}^N, any PROPER sub-collection is independent of b, and all N
records determine b. With S := S(ρ_S) the resulting Shannon profile is

  S_F  = |F| · S                    (m iid uniform bits)
  S_SF = if F = univ then N · S else (|F| + 1) · S

Subadditivity holds with EQUALITY on proper fragments ((m+1)S = S + mS)
and with slack S at univ (N·S ≤ S + N·S). -/

/-- **The synergy broadcast**: one macro-bit hidden in the parity of N
agent records, at oracle level. Dual of `casBroadcastSetup`: there every
agent carries the whole bit; here no proper coalition carries any of it. -/
noncomputable def synergyBroadcastSetup (N : ℕ) : QDarwinismSetup N where
  H_S := EuclideanSpace ℂ (Fin 2)
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := mixedQubit
  system_entropy := vonNeumannEntropy mixedQubit
  hsystem_entropy := rfl
  S_fragment := fun F => (F.card : ℝ) * vonNeumannEntropy mixedQubit
  S_system_fragment := fun F =>
    if F = Finset.univ then (N : ℝ) * vonNeumannEntropy mixedQubit
    else ((F.card : ℝ) + 1) * vonNeumannEntropy mixedQubit
  S_fragment_nonneg := fun F =>
    mul_nonneg (Nat.cast_nonneg _) (vonNeumannEntropy_nonneg mixedQubit)
  S_system_fragment_nonneg := fun F => by
    have h0 := vonNeumannEntropy_nonneg mixedQubit
    split
    · exact mul_nonneg (Nat.cast_nonneg _) h0
    · have hc : (0 : ℝ) ≤ (F.card : ℝ) := Nat.cast_nonneg _
      nlinarith
  subadditivity := fun F => by
    have h0 := vonNeumannEntropy_nonneg mixedQubit
    by_cases hF : F = Finset.univ
    · subst hF
      rw [if_pos rfl, Finset.card_univ, Fintype.card_fin]
      linarith
    · rw [if_neg hF]
      exact le_of_eq (by ring)

/-! ## Part II: Zero information at every proper coalition -/

/-- **Every proper coalition learns NOTHING** — singletons and
all-but-one coalitions alike: I(S:F) = 0 for F ≠ univ. The arithmetic:
S + m·S − (m+1)·S = 0. Compare `casBroadcast_plateau`, where the same
fragments each carry the WHOLE bit. -/
theorem synergy_I_proper {N : ℕ} (F : Finset (Fin N))
    (hF : F ≠ Finset.univ) :
    fragmentMutualInfo (synergyBroadcastSetup N) F = 0 := by
  change vonNeumannEntropy mixedQubit +
      (F.card : ℝ) * vonNeumannEntropy mixedQubit -
      (if F = Finset.univ then (N : ℝ) * vonNeumannEntropy mixedQubit
        else ((F.card : ℝ) + 1) * vonNeumannEntropy mixedQubit) = 0
  rw [if_neg hF]
  ring

/-- **Only the whole reads the bit**: I(S:univ) = S. The hypothesis
`0 < N` is interpretive scope (underscore, `casBroadcast_holevo` house
precedent): at N = 0 the equation still holds as oracle arithmetic, but
it reads I(S:∅) = S — an artifact of the Araki–Lieb violation
(`synergy_zero_violates_arakiLieb`), not content. -/
theorem synergy_I_univ (N : ℕ) (_hN : 0 < N) :
    fragmentMutualInfo (synergyBroadcastSetup N) Finset.univ =
      (synergyBroadcastSetup N).system_entropy := by
  change vonNeumannEntropy mixedQubit +
      ((Finset.univ : Finset (Fin N)).card : ℝ) *
        vonNeumannEntropy mixedQubit -
      (if (Finset.univ : Finset (Fin N)) = Finset.univ
        then (N : ℝ) * vonNeumannEntropy mixedQubit
        else (((Finset.univ : Finset (Fin N)).card : ℝ) + 1) *
          vonNeumannEntropy mixedQubit) = vonNeumannEntropy mixedQubit
  rw [if_pos rfl, Finset.card_univ, Fintype.card_fin]
  ring

/-- **The plateau NEVER forms**: every proper coalition sits strictly
below the system entropy. The exact opposite of the broadcast plateau. -/
theorem synergy_no_plateau {N : ℕ} (F : Finset (Fin N))
    (hF : F ≠ Finset.univ) :
    fragmentMutualInfo (synergyBroadcastSetup N) F <
      (synergyBroadcastSetup N).system_entropy := by
  rw [synergy_I_proper F hF]
  exact mixedQubit_entropy_pos

/-! ## Part III: Redundancy collapses to one -/

/-- **The minimum sufficient fraction is 1** for every 0 ≤ δ < 1: only
`univ` meets the threshold (membership via `synergy_I_univ`; any
qualifying fragment has I ≥ (1−δ)·S > 0, and proper fragments have
I = 0). Dual of `casBroadcast_minSufficientFraction`, with the
dichotomy univ-vs-proper replacing nonempty-vs-empty. -/
theorem synergy_minSufficientFraction (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    minSufficientFraction (synergyBroadcastSetup N) δ = 1 := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  have hN0 : 0 < N := hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN0
  -- Membership: the full environment meets the threshold.
  have hmem : fragmentMutualInfo (synergyBroadcastSetup N) Finset.univ ≥
      (1 - δ) * (synergyBroadcastSetup N).system_entropy := by
    rw [synergy_I_univ N hN0]
    change vonNeumannEntropy mixedQubit ≥
      (1 - δ) * vonNeumannEntropy mixedQubit
    nlinarith
  unfold minSufficientFraction
  apply le_antisymm
  · -- sInf ≤ 1 via the univ member.
    apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · refine ⟨Finset.univ, hmem, ?_⟩
      simp [div_self hN_pos.ne']
  · -- 1 ≤ every member: proper fragments have I = 0 < threshold.
    apply le_csInf
    · exact ⟨_, Finset.univ, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      by_cases hFu : F = Finset.univ
      · subst hFu
        simp [div_self hN_pos.ne']
      · have h0 := synergy_I_proper F hFu
        rw [h0] at hF
        have hF' : (0 : ℝ) ≥
            (1 - δ) * vonNeumannEntropy mixedQubit := hF
        have h1δ : (0 : ℝ) < 1 - δ := by linarith
        have hpos := mul_pos h1δ hS
        linarith

/-- **Redundancy is exactly 1**: no independent observers — the
macro-bit is encoded once, in the whole. With
`casBroadcast_redundancy = N` this brackets the classical range:
all-redundancy vs all-synergy. -/
theorem synergy_redundancy (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (synergyBroadcastSetup N) δ = 1 := by
  unfold redundancy
  rw [synergy_minSufficientFraction N hN δ hδ0 hδ1]
  norm_num

/-! ## Part IV: The honest N = 0 corner and the purity divide -/

/-- **The purity divide, synergy side** (N ≥ 1): a `PureGlobalState`
would give `S_SF(univ) = 0`, but here that oracle is N·S with S > 0. -/
theorem synergy_not_pure (N : ℕ) (hN : 0 < N) :
    IsEmpty (PureGlobalState (synergyBroadcastSetup N)) := by
  refine ⟨fun hpure => ?_⟩
  have h0 : (if (Finset.univ : Finset (Fin N)) = Finset.univ
      then (N : ℝ) * vonNeumannEntropy mixedQubit
      else (((Finset.univ : Finset (Fin N)).card : ℝ) + 1) *
        vonNeumannEntropy mixedQubit) = 0 := hpure.S_global_zero
  rw [if_pos rfl] at h0
  have hS := mixedQubit_entropy_pos
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  nlinarith

/-- **The N = 0 corner genuinely admits purity** — verified, not
assumed away: at N = 0 every `Finset (Fin 0)` equals both `∅` and
`univ`, all oracles evaluate to 0, and all three `PureGlobalState`
fields hold. This is why `synergy_not_pure` carries `0 < N`. -/
noncomputable def synergyBroadcastZeroPure :
    PureGlobalState (synergyBroadcastSetup 0) where
  S_global_zero := by
    change (if (Finset.univ : Finset (Fin 0)) = Finset.univ
      then ((0 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit
      else (((Finset.univ : Finset (Fin 0)).card : ℝ) + 1) *
        vonNeumannEntropy mixedQubit) = 0
    rw [if_pos rfl]
    norm_num
  fragment_complement := fun F => by
    have hu : Fᶜ = (Finset.univ : Finset (Fin 0)) :=
      Finset.eq_univ_of_forall fun x => x.elim0
    have hc : F.card = 0 :=
      Finset.card_eq_zero.mpr (Finset.eq_empty_of_isEmpty F)
    change (F.card : ℝ) * vonNeumannEntropy mixedQubit =
      (if Fᶜ = Finset.univ
        then ((0 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit
        else ((Fᶜ.card : ℝ) + 1) * vonNeumannEntropy mixedQubit)
    rw [hu, if_pos rfl, hc]
  system_fragment_complement := fun F => by
    have hu : F = (Finset.univ : Finset (Fin 0)) :=
      Finset.eq_univ_of_forall fun x => x.elim0
    have hc : Fᶜ.card = 0 :=
      Finset.card_eq_zero.mpr (Finset.eq_empty_of_isEmpty Fᶜ)
    change (if F = Finset.univ
        then ((0 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit
        else ((F.card : ℝ) + 1) * vonNeumannEntropy mixedQubit) =
      (Fᶜ.card : ℝ) * vonNeumannEntropy mixedQubit
    rw [if_pos hu, hc]
  -- NOTE: the s858 statement-verification pass found this corner BEFORE
  -- authoring: the first draft of `synergy_not_pure` had no hypothesis
  -- and was FALSE at N = 0. The witness above is the honest record.

/-- **The N = 0 profile is unrealizable, provably**: it violates the
Araki–Lieb direction S − S_F ≤ S_SF at `univ` (it reads S ≤ 0). The
structure accepts it because Araki–Lieb is not a `QDarwinismSetup`
field — the same gap `casBroadcast_arakiLieb` fills on the broadcast
side. -/
theorem synergy_zero_violates_arakiLieb :
    ¬ ((synergyBroadcastSetup 0).system_entropy -
        (synergyBroadcastSetup 0).S_fragment Finset.univ ≤
      (synergyBroadcastSetup 0).S_system_fragment Finset.univ) := by
  intro h
  have h' : vonNeumannEntropy mixedQubit -
      ((Finset.univ : Finset (Fin 0)).card : ℝ) *
        vonNeumannEntropy mixedQubit ≤
      (if (Finset.univ : Finset (Fin 0)) = Finset.univ
        then ((0 : ℕ) : ℝ) * vonNeumannEntropy mixedQubit
        else (((Finset.univ : Finset (Fin 0)).card : ℝ) + 1) *
          vonNeumannEntropy mixedQubit) := h
  rw [if_pos rfl] at h'
  have hc : ((Finset.univ : Finset (Fin 0)).card : ℝ) = 0 := by simp
  rw [hc] at h'
  norm_num at h'
  linarith [mixedQubit_entropy_pos]

/-- **Araki–Lieb holds for every N ≥ 1**, at every fragment — equality
gap 2·|F|·S on proper fragments, slack (2N−1)·S at univ. The `hAL`
premise shape of `redundancy_le_of_capacity`, discharged. -/
theorem synergy_arakiLieb (N : ℕ) (hN : 0 < N) (F : Finset (Fin N)) :
    (synergyBroadcastSetup N).system_entropy -
        (synergyBroadcastSetup N).S_fragment F ≤
      (synergyBroadcastSetup N).S_system_fragment F := by
  have hS := mixedQubit_entropy_pos
  have hc : (0 : ℝ) ≤ (F.card : ℝ) := Nat.cast_nonneg _
  change vonNeumannEntropy mixedQubit -
      (F.card : ℝ) * vonNeumannEntropy mixedQubit ≤
      (if F = Finset.univ then (N : ℝ) * vonNeumannEntropy mixedQubit
        else ((F.card : ℝ) + 1) * vonNeumannEntropy mixedQubit)
  by_cases hFu : F = Finset.univ
  · subst hFu
    rw [if_pos rfl, Finset.card_univ, Fintype.card_fin]
    have hN1 : (1 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
    nlinarith
  · rw [if_neg hFu]
    nlinarith

/-! ## Part V: Concrete exercises -/

-- Three agents, δ = ½: the committee's redundancy is exactly 1.
example : redundancy (synergyBroadcastSetup 3) (1 / 2) = 1 := by
  rw [synergy_redundancy 3 (by norm_num) (1 / 2) (by norm_num)
    (by norm_num)]

-- A single member of the three-agent committee learns nothing —
-- the exact opposite of casBroadcast, where one agent learns all.
example : fragmentMutualInfo (synergyBroadcastSetup 3) {0} = 0 :=
  synergy_I_proper {0} (by decide)

-- Even ALL-BUT-ONE learns nothing: two of three agents, I = 0.
example : fragmentMutualInfo (synergyBroadcastSetup 3) {0, 1} = 0 :=
  synergy_I_proper {0, 1} (by decide)

-- Type-check verification
#check @synergyBroadcastSetup
#check @synergy_I_proper
#check @synergy_I_univ
#check @synergy_no_plateau
#check @synergy_minSufficientFraction
#check @synergy_redundancy
#check @synergy_not_pure
#check @synergyBroadcastZeroPure
#check @synergy_zero_violates_arakiLieb
#check @synergy_arakiLieb

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.synergy_I_proper
assert_no_sorry QuantumDarwinism.synergy_I_univ
assert_no_sorry QuantumDarwinism.synergy_no_plateau
assert_no_sorry QuantumDarwinism.synergy_minSufficientFraction
assert_no_sorry QuantumDarwinism.synergy_redundancy
assert_no_sorry QuantumDarwinism.synergy_not_pure
assert_no_sorry QuantumDarwinism.synergy_zero_violates_arakiLieb
assert_no_sorry QuantumDarwinism.synergy_arakiLieb
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards.
-- The synergy chain inherits the ClassicalBroadcast design: the entropy
-- profile is oracle data on the structure, the chain routes AROUND
-- `strongSubadditivity` (axiom-discharged until session 919; now pure
-- kernel), so every theorem here rests on nothing but propext,
-- Classical.choice and Quot.sound.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel synergy_I_proper
assert_pure_kernel synergy_I_univ
assert_pure_kernel synergy_no_plateau
assert_pure_kernel synergy_minSufficientFraction
assert_pure_kernel synergy_redundancy
assert_pure_kernel synergy_not_pure
assert_pure_kernel synergy_zero_violates_arakiLieb
assert_pure_kernel synergy_arakiLieb
end PhysProof.QuantumDarwinism
