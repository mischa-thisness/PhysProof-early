import PhysProof.Foundations.Awareness.Core
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Logic.Function.Iterate
import Mathlib.Tactic.Linarith
import Mathlib.Order.Monotone.Basic

/-! Scoping file (2026-10-04), lens physics_bridge, candidate C5.
S1 premise ("the history of the entire universe [is] computable") + a finite state
space (what a Bekenstein-bounded closed region has) against S2 principle 1
("store everything") and eq. (1) (interestingness = d(beauty)/dt).
First theorems in the tree that READ `PhysicalSystem.evolution`
(`Awareness/Core.lean:77`; the awareness map notes no A-condition reads it).
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof.Awareness

/-- The state of the closed system at step `t`. -/
def orbit (P : PhysicalSystem) (s₀ : P.state) (t : ℕ) : P.state := P.evolution^[t] s₀

/-- **Principle 1 forces an unbounded world.** If at every step `t` the state
    carries a raw history of length `t` (some readout `hist` returns a list of
    length exactly `t`), the state space is infinite. -/
theorem store_everything_forces_infinite_state (P : PhysicalSystem) (s₀ : P.state)
    {β : Type} (hist : P.state → List β)
    (hstore : ∀ t : ℕ, (hist (orbit P s₀ t)).length = t) : Infinite P.state := by
  have hinj : Function.Injective (orbit P s₀) := by
    intro a b hab
    have := congrArg (fun s => (hist s).length) hab
    simpa [hstore] using this
  exact Infinite.of_injective _ hinj

/-- **Eventual periodicity (pigeonhole).** A deterministic system on a finite
    state space enters a cycle within `card` steps. -/
theorem finite_world_eventually_periodic (P : PhysicalSystem) [Fintype P.state]
    (s₀ : P.state) :
    ∃ T p : ℕ, 0 < p ∧ T + p ≤ Fintype.card P.state ∧
      ∀ k : ℕ, T ≤ k → orbit P s₀ (k + p) = orbit P s₀ k := by
  classical
  -- pigeonhole on Fin (card + 1) → state
  have hcard : Fintype.card P.state < Fintype.card (Fin (Fintype.card P.state + 1)) := by
    simp
  obtain ⟨i, j, hij, hEq⟩ := Fintype.exists_ne_map_eq_of_card_lt
    (fun i : Fin (Fintype.card P.state + 1) => orbit P s₀ i) hcard
  -- order the two indices
  wlog hlt : (i : ℕ) < (j : ℕ) generalizing i j
  · have hne : (i : ℕ) ≠ (j : ℕ) := fun h => hij (Fin.ext h)
    exact this j i hij.symm hEq.symm (lt_of_le_of_ne (not_lt.mp hlt) (Ne.symm hne))
  refine ⟨i, j - i, by omega, by have := j.isLt; omega, ?_⟩
  intro k hk
  have hj : (i : ℕ) + (j - i) = j := by omega
  have hbase : orbit P s₀ ((i : ℕ) + (j - i)) = orbit P s₀ i := by rw [hj]; exact hEq.symm
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hk
  -- orbit (i + d + p) = evolution^[d] (orbit (i + p)) = evolution^[d] (orbit i) = orbit (i + d)
  have h1 : orbit P s₀ ((i : ℕ) + d + (j - i)) = P.evolution^[d] (orbit P s₀ ((i : ℕ) + (j - i))) := by
    unfold orbit
    rw [← Function.iterate_add_apply]
    congr 1; omega
  have h2 : orbit P s₀ ((i : ℕ) + d) = P.evolution^[d] (orbit P s₀ i) := by
    unfold orbit
    rw [← Function.iterate_add_apply]
    congr 1; omega
  rw [h1, h2, hbase]

/-- **No perpetual curiosity in a closed finite world.** Let `B` be ANY real
    readout of the total state (e.g. the subjective beauty `B(D | O, t)` of a fixed
    datum `D`, where the observer's compressor is part of the state). After a
    transient of at most `card` steps, the discrete eq. (1) sums to exactly zero
    over each recurrence period: every bit of progress is paid back. -/
theorem interestingness_sums_to_zero_over_recurrence (P : PhysicalSystem) [Fintype P.state]
    (s₀ : P.state) (B : P.state → ℝ) :
    ∃ T p : ℕ, 0 < p ∧ T + p ≤ Fintype.card P.state ∧
      ∀ k : ℕ, T ≤ k →
        ∑ j ∈ Finset.range p,
          (B (orbit P s₀ (k + (j + 1))) - B (orbit P s₀ (k + j))) = 0 := by
  obtain ⟨T, p, hp, hle, hper⟩ := finite_world_eventually_periodic P s₀
  refine ⟨T, p, hp, hle, fun k hk => ?_⟩
  have : ∑ j ∈ Finset.range p,
      (B (orbit P s₀ (k + (j + 1))) - B (orbit P s₀ (k + j)))
      = B (orbit P s₀ (k + p)) - B (orbit P s₀ (k + 0)) :=
    Finset.sum_range_sub (fun j => B (orbit P s₀ (k + j))) p
  rw [this, hper k hk, Nat.add_zero, sub_self]

/-- Corollary in the paper's sign-free form: over a recurrence period the positive
    part of the reward equals the negative part, so if no step is negative
    (a learner that never forgets) every step is exactly zero: boredom. -/
theorem monotone_learner_is_bored_after_transient (P : PhysicalSystem) [Fintype P.state]
    (s₀ : P.state) (B : P.state → ℝ)
    (hmono : ∀ t : ℕ, B (orbit P s₀ t) ≤ B (orbit P s₀ (t + 1))) :
    ∃ T : ℕ, T ≤ Fintype.card P.state ∧
      ∀ k : ℕ, T ≤ k → B (orbit P s₀ (k + 1)) - B (orbit P s₀ k) = 0 := by
  obtain ⟨T, p, hp, hle, hper⟩ := finite_world_eventually_periodic P s₀
  refine ⟨T, by omega, fun k hk => ?_⟩
  -- B is monotone along the orbit and returns to its value after p steps
  have hmono' : Monotone (fun t => B (orbit P s₀ t)) := monotone_nat_of_le_succ hmono
  have h1 : B (orbit P s₀ (k + 1)) ≤ B (orbit P s₀ (k + p)) := hmono' (by omega)
  have h2 : B (orbit P s₀ k) ≤ B (orbit P s₀ (k + 1)) := hmono k
  rw [hper k hk] at h1
  linarith

/-! Non-vacuity and sharpness witnesses. -/

/-- A two-state flip-flop world: hypotheses of the recurrence theorems are
    instantiable, and the per-step reward is NOT zero (it alternates ±1), so
    "sums to zero over a period" cannot be strengthened to "each step is zero"
    without the monotone hypothesis. -/
def flipWorld : PhysicalSystem := ⟨Bool, not, 300⟩

instance : Fintype flipWorld.state := inferInstanceAs (Fintype Bool)

theorem flipWorld_step_reward_ne_zero :
    (fun b : Bool => if b then (1 : ℝ) else 0) (orbit flipWorld false 1)
      - (fun b : Bool => if b then (1 : ℝ) else 0) (orbit flipWorld false 0) = 1 := by
  simp [orbit, flipWorld]

/-- The store-everything hypothesis is instantiable: the counter world on `ℕ`
    with unary history readout. (So the first theorem is not vacuous; its
    conclusion, `Infinite ℕ`, is of course true there.) -/
def counterWorld : PhysicalSystem := ⟨ℕ, Nat.succ, 300⟩

theorem counterWorld_stores_everything (t : ℕ) :
    ((fun n : ℕ => List.replicate n ()) (orbit counterWorld (0 : ℕ) t)).length = t := by
  simp [orbit, counterWorld, Nat.succ_iterate]

#print axioms store_everything_forces_infinite_state
#print axioms finite_world_eventually_periodic
#print axioms interestingness_sums_to_zero_over_recurrence
#print axioms monotone_learner_is_bored_after_transient
#print axioms flipWorld_step_reward_ne_zero
#print axioms counterWorld_stores_everything

end PhysProof.SchmidhuberScope.PhysicsBridge
