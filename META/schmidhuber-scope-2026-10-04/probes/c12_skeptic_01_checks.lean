/-
Scoping file (mathematical skeptic, candidate c12, 2026-10-05). NOT project source.
Attacks on probes/c12.lean. Self-contained over Mathlib (scoping files cannot import each other);
the four definitions below are verbatim copies of the c12 ones.
-/
import Mathlib

set_option autoImplicit false

namespace SchmidhuberScope.C12Skeptic

open Finset

def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
def frozenView (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ s i
def adaptiveView (ℓ : ℕ → ℕ → ℝ) (_s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ i i
def rawExtensionView (P : ℕ → ℝ) (raw : ℝ) (s t : ℕ) : ℝ := P s + raw * ((t : ℝ) - s)

/-! ## S1. Part (i) is one line of ordered-field arithmetic -/

/-- Strongest pointwise form: no progress hypothesis, no time, no sequence. Everything in
    part (i) of c12 is an instance. -/
theorem S1_sign_full (k a b : ℝ) :
    0 < k * a - k * b ↔ (0 < k ∧ b < a) ∨ (k < 0 ∧ a < b) := by
  have e : k * a - k * b = k * (a - b) := by ring
  rw [e, mul_pos_iff]
  constructor
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩)
    · left; exact ⟨h1, by linarith⟩
    · right; exact ⟨h1, by linarith⟩
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩)
    · left; exact ⟨h1, by linarith⟩
    · right; exact ⟨h1, by linarith⟩

/-- `sign_trilemma` re-proved by a single `nlinarith`. -/
theorem S1_trilemma_oneline :
    ¬ ∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ L (t + 1) < L t ∧ 0 < k * L (t + 1) - k * L t := by
  rintro ⟨k, L, t, hk, hp, hI⟩
  nlinarith

/-! ## S2. Part (ii): unnecessary hypothesis, true converse, stronger forms -/

/-- `differentiableAt_intCast_locally_const` uses differentiability only through continuity. -/
theorem S2_continuousAt_suffices (f : ℝ → ℤ) (t : ℝ)
    (h : ContinuousAt (fun s => (f s : ℝ)) t) : ∀ᶠ s in nhds t, f s = f t := by
  have hball := h.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
  filter_upwards [hball] with s hs
  rw [Real.dist_eq] at hs
  have h1 : |f s - f t| < 1 := by exact_mod_cast hs
  have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
  omega

/-- The converse of `differentiableAt_intCast_locally_const` is true, so it is an iff. -/
theorem S2_differentiable_iff_locally_const (f : ℝ → ℤ) (t : ℝ) :
    DifferentiableAt ℝ (fun s => (f s : ℝ)) t ↔ ∀ᶠ s in nhds t, f s = f t := by
  constructor
  · intro h; exact S2_continuousAt_suffices f t h.continuousAt
  · intro hev
    have hev' : (fun s => (f s : ℝ)) =ᶠ[nhds t] (fun _ => (f t : ℝ)) := by
      filter_upwards [hev] with s hs
      simp [hs]
    exact (differentiableAt_const (f t : ℝ)).congr_of_eventuallyEq hev'

/-- In Mathlib's own convention (`deriv` is 0 where no derivative exists) eq. (1) applied to a
    bit count is the zero function, with NO hypothesis at all. -/
theorem S2_deriv_identically_zero (f : ℝ → ℤ) (t : ℝ) : deriv (fun s => (f s : ℝ)) t = 0 := by
  by_cases h : DifferentiableAt ℝ (fun s => (f s : ℝ)) t
  · have hev := (S2_differentiable_iff_locally_const f t).mp h
    have hev' : (fun s => (f s : ℝ)) =ᶠ[nhds t] (fun _ => (f t : ℝ)) := by
      filter_upwards [hev] with s hs
      simp [hs]
    rw [hev'.deriv_eq]
    simp
  · exact deriv_zero_of_not_differentiableAt h

/-- One-sided strengthening: even a RIGHT derivative (the continuous-time reading of "forward
    difference") of a bit count is zero wherever it exists. -/
theorem S2_right_deriv_zero (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivWithinAt (fun s => (f s : ℝ)) d (Set.Ioi t) t) : d = 0 := by
  have hc : ContinuousWithinAt (fun s => (f s : ℝ)) (Set.Ioi t) t := h.continuousWithinAt
  have hball := hc.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
  have hev : (fun s => (f s : ℝ)) =ᶠ[nhdsWithin t (Set.Ioi t)] (fun _ => (f t : ℝ)) := by
    filter_upwards [hball] with s hs
    rw [Real.dist_eq] at hs
    have h1 : |f s - f t| < 1 := by exact_mod_cast hs
    have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
    have h3 : f s = f t := by omega
    simp [h3]
  have h0 : HasDerivWithinAt (fun s => (f s : ℝ)) 0 (Set.Ioi t) t :=
    (hasDerivWithinAt_const t (Set.Ioi t) (f t : ℝ)).congr_of_eventuallyEq hev rfl
  exact (uniqueDiffWithinAt_Ioi t).eq_deriv _ h h0

/-- Integrality is the load-bearing hypothesis: a REAL code length (minus log probability) can have
    any derivative. Trivial witness, recorded so nobody reads (ii) as "eq. (1) is ill-posed". -/
theorem S2_real_code_length_has_nonzero_derivative :
    ∃ L : ℝ → ℝ, HasDerivAt L (-1) 0 := ⟨fun s => -s, by simpa using (hasDerivAt_id (0 : ℝ)).neg⟩

/-! ## S3. Part (iii): the first total is zero by construction; "three different totals" is
    not what `three_conventions` states -/

/-- ANY code-length table that ignores the compressor state earns zero. `adaptiveView_total`
    is this with `ℓ` playing no role. -/
theorem S3_state_blind_zero (C : ℕ → ℕ → ℝ) (hC : ∀ s s' t, C s t = C s' t) (n : ℕ) :
    totalProgress C n = 0 := by
  unfold totalProgress
  apply Finset.sum_eq_zero
  intro t _
  rw [hC t (t + 1) (t + 1)]
  ring

/-- Repair of the informal claim: on the probe's own toy (`ℓ s i = 1/(s+1)`, `raw = 1`, three
    steps) the three totals are pairwise different: 0, 13/12, 7/6. -/
theorem S3_three_pairwise_distinct :
    totalProgress (adaptiveView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 0
      ∧ totalProgress (frozenView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 13 / 12
      ∧ totalProgress (rawExtensionView
          (fun s => ∑ i ∈ range s, (fun (s : ℕ) (_ : ℕ) => 1 / ((s : ℝ) + 1)) i i) 1) 3 = 7 / 6 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [totalProgress, adaptiveView]
  · simp [totalProgress, frozenView, sum_range_succ]
    norm_num
  · simp [totalProgress, rawExtensionView, sum_range_succ]
    norm_num

/-- Counter-witness to "give different totals" read universally: for the unit-cost coder with
    `raw = 1` all three conventions give zero at every horizon. -/
theorem S3_three_coincide_unit_cost (n : ℕ) :
    totalProgress (adaptiveView (fun _ _ => (1 : ℝ))) n = 0
      ∧ totalProgress (frozenView (fun _ _ => (1 : ℝ))) n = 0
      ∧ totalProgress (rawExtensionView
          (fun s => ∑ i ∈ range s, (fun (_ : ℕ) (_ : ℕ) => (1 : ℝ)) i i) 1) n = 0 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [totalProgress, adaptiveView]
  · simp [totalProgress, frozenView]
  · unfold totalProgress
    apply Finset.sum_eq_zero
    intro t _
    simp [rawExtensionView]

/-- The coincidence is not confined to state-blind coders: a table whose final state re-prices
    both past symbols (2 and 0 instead of 1 and 1) still gives 0 = 0 = 0 at n = 2. -/
theorem S3_three_coincide_state_dependent :
    totalProgress (adaptiveView
        (fun s i => if s = 2 then (if i = 0 then (2 : ℝ) else 0) else 1)) 2 = 0
      ∧ totalProgress (frozenView
        (fun s i => if s = 2 then (if i = 0 then (2 : ℝ) else 0) else 1)) 2 = 0
      ∧ totalProgress (rawExtensionView
          (fun s => ∑ i ∈ range s,
            (fun (s i : ℕ) => if s = 2 then (if i = 0 then (2 : ℝ) else 0) else 1) i i) 1) 2 = 0 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [totalProgress, adaptiveView]
  · simp [totalProgress, frozenView, sum_range_succ]
    norm_num
  · simp [totalProgress, rawExtensionView, sum_range_succ]
    norm_num

/-! ## S4. Part (iv): what the existentials are worth -/

/-- The nonnegativity conjuncts of `sync_reward_no_solution` do no work: the statement is
    EQUIVALENT to "some function ℝ → ℝ has no fixed point". -/
theorem S4_nonneg_is_decorative :
    (∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧ ¬ ∃ r : ℝ, r = A r - B r) ↔
    (∃ D : ℝ → ℝ, ¬ ∃ r : ℝ, r = D r) := by
  constructor
  · rintro ⟨A, B, -, -, h⟩
    exact ⟨fun r => A r - B r, h⟩
  · rintro ⟨D, h⟩
    refine ⟨fun r => max (D r) 0, fun r => max (-(D r)) 0,
      fun r => le_max_right _ _, fun r => le_max_right _ _, ?_⟩
    rintro ⟨r, hr⟩
    apply h
    refine ⟨r, ?_⟩
    have hr' : r = max (D r) 0 - max (-(D r)) 0 := hr
    have e : max (D r) 0 - max (-(D r)) 0 = D r := by
      rcases le_total 0 (D r) with h0 | h0
      · rw [max_eq_left h0, max_eq_right (by linarith)]; ring
      · rw [max_eq_right h0, max_eq_left (by linarith)]; ring
    linarith

/-- Same for `sync_reward_two_solutions`. -/
theorem S4_nonneg_is_decorative_two :
    (∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧
        ∃ r₁ r₂ : ℝ, r₁ ≠ r₂ ∧ r₁ = A r₁ - B r₁ ∧ r₂ = A r₂ - B r₂) ↔
    (∃ D : ℝ → ℝ, ∃ r₁ r₂ : ℝ, r₁ ≠ r₂ ∧ r₁ = D r₁ ∧ r₂ = D r₂) := by
  constructor
  · rintro ⟨A, B, -, -, r₁, r₂, hne, h1, h2⟩
    exact ⟨fun r => A r - B r, r₁, r₂, hne, h1, h2⟩
  · rintro ⟨D, r₁, r₂, hne, h1, h2⟩
    have e : ∀ r, max (D r) 0 - max (-(D r)) 0 = D r := by
      intro r
      rcases le_total 0 (D r) with h0 | h0
      · rw [max_eq_left h0, max_eq_right (by linarith)]; ring
      · rw [max_eq_right h0, max_eq_left (by linarith)]; ring
    refine ⟨fun r => max (D r) 0, fun r => max (-(D r)) 0,
      fun r => le_max_right _ _, fun r => le_max_right _ _, r₁, r₂, hne, ?_, ?_⟩
    · show r₁ = max (D r₁) 0 - max (-(D r₁)) 0
      rw [e]; exact h1
    · show r₂ = max (D r₂) 0 - max (-(D r₂)) 0
      rw [e]; exact h2

/-- Type trap: with a REAL-valued reward entry no lossless binary code of the history exists at
    all (ℝ is uncountable, bit strings are countable). So no pair `A B : ℝ → ℝ` in section (iv)
    is the length profile of a lossless compressor on histories distinguished by `r : ℝ`. -/
theorem S4_no_lossless_code_for_real_reward : ¬ ∃ c : ℝ → List Bool, Function.Injective c := by
  rintro ⟨c, hc⟩
  have hcount : Countable ℝ := hc.countable
  exact Cardinal.not_countable_real (Set.countable_univ_iff.mpr hcount)

/-- The probe's literal witness `B = 0` is not a code length even on a two-point reward set. -/
theorem S4_zero_length_not_injective :
    ¬ ∃ c : Bool → List Bool, Function.Injective c ∧ ∀ b, (c b).length = 0 := by
  rintro ⟨c, hc, h0⟩
  have h1 : c true = [] := List.length_eq_zero_iff.mp (h0 true)
  have h2 : c false = [] := List.length_eq_zero_iff.mp (h0 false)
  have := hc (h1.trans h2.symm)
  exact Bool.noConfusion this

/-! ### Repair: a REALIZABLE no-solution witness (integer reward, prefix-free codes) -/

/-- sign bit, then `|r|` in unary with a terminator. Length `|r| + 2`. -/
def enc (r : ℤ) : List Bool := decide (0 ≤ r) :: (List.replicate r.natAbs true ++ [false])

/-- the "old" compressor wastes one leading bit exactly when the reward entry is `≤ 0`. -/
def encOld (r : ℤ) : List Bool := if r ≤ 0 then false :: enc r else enc r

theorem replicate_prefix_aux : ∀ (m n : ℕ) (u : List Bool),
    List.replicate m true ++ [false] ++ u = List.replicate n true ++ [false] → m = n
  | 0, 0, _, _ => rfl
  | 0, n + 1, u, h => by simp [List.replicate_succ] at h
  | m + 1, 0, u, h => by simp [List.replicate_succ] at h
  | m + 1, n + 1, u, h => by
      simp only [List.replicate_succ, List.cons_append, List.cons.injEq, true_and] at h
      exact congrArg (· + 1) (replicate_prefix_aux m n u h)

theorem enc_prefix_free (a b : ℤ) (h : enc a <+: enc b) : a = b := by
  obtain ⟨u, hu⟩ := h
  unfold enc at hu
  simp only [List.cons_append, List.cons.injEq, decide_eq_decide] at hu
  obtain ⟨hs, ht⟩ := hu
  have hm := replicate_prefix_aux _ _ u ht
  omega

theorem encOld_prefix_free (a b : ℤ) (h : encOld a <+: encOld b) : a = b := by
  unfold encOld at h
  by_cases ha : a ≤ 0 <;> by_cases hb : b ≤ 0
  · rw [if_pos ha, if_pos hb] at h
    exact enc_prefix_free a b ((List.cons_prefix_cons.mp h).2)
  · rw [if_pos ha, if_neg hb] at h
    unfold enc at h
    have h1 := (List.cons_prefix_cons.mp h).1
    simp at h1
    omega
  · rw [if_neg ha, if_pos hb] at h
    unfold enc at h
    have h1 := (List.cons_prefix_cons.mp h).1
    simp at h1
    omega
  · rw [if_neg ha, if_neg hb] at h
    exact enc_prefix_free a b h

/-- **Realizable liar.** Two prefix-free (hence lossless, Kraft-valid) binary codes for the integer
    reward entry such that `r = (old length) - (new length)` has no integer solution. -/
theorem S4_sync_no_solution_realizable :
    (∀ a b : ℤ, enc a <+: enc b → a = b) ∧ (∀ a b : ℤ, encOld a <+: encOld b → a = b) ∧
    ¬ ∃ r : ℤ, r = ((encOld r).length : ℤ) - ((enc r).length : ℤ) := by
  refine ⟨enc_prefix_free, encOld_prefix_free, ?_⟩
  rintro ⟨r, hr⟩
  unfold encOld at hr
  by_cases h : r ≤ 0
  · rw [if_pos h] at hr
    simp at hr
    omega
  · rw [if_neg h] at hr
    simp at hr
    omega

/-- Degenerate regime of `sync_reward_unique_of_contraction`: if the progress `A - B` is an
    integer number of bits (what section (ii) of the same file insists on), a contraction in the
    reward entry is CONSTANT. So for bit counts the Banach criterion adds nothing to
    `sync_reward_unique_of_const`. -/
theorem S4_int_valued_contraction_is_const (D : ℝ → ℤ) (K : NNReal) (hK : K < 1)
    (hL : LipschitzWith K (fun r => (D r : ℝ))) : ∀ r r' : ℝ, D r = D r' := by
  have hK' : (K : ℝ) < 1 := by exact_mod_cast hK
  have step : ∀ x y : ℝ, |x - y| ≤ 1 → D x = D y := by
    intro x y hxy
    have h := hL.dist_le_mul x y
    rw [Real.dist_eq, Real.dist_eq] at h
    have hlt : |(D x : ℝ) - (D y : ℝ)| < 1 := by
      calc |(D x : ℝ) - (D y : ℝ)| ≤ (K : ℝ) * |x - y| := h
        _ ≤ (K : ℝ) * 1 := mul_le_mul_of_nonneg_left hxy K.coe_nonneg
        _ < 1 := by linarith
    have h1 : |D x - D y| < 1 := by exact_mod_cast hlt
    have h2 : D x - D y = 0 := Int.abs_lt_one_iff.mp h1
    omega
  intro r r'
  have hnpos : (0 : ℝ) < (⌈|r' - r|⌉₊ : ℝ) + 1 := by positivity
  have hδle : |(r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1)| ≤ 1 := by
    rw [abs_div, abs_of_pos hnpos, div_le_one hnpos]
    have := Nat.le_ceil (|r' - r|)
    linarith
  have key : ∀ k : ℕ, D (r + k * ((r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1))) = D r := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      rw [← ih]
      apply step
      have e : (r + ((k + 1 : ℕ) : ℝ) * ((r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1)))
          - (r + (k : ℝ) * ((r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1)))
          = (r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1) := by push_cast; ring
      rw [e]
      exact hδle
  have hend : r + ((⌈|r' - r|⌉₊ + 1 : ℕ) : ℝ) * ((r' - r) / ((⌈|r' - r|⌉₊ : ℝ) + 1)) = r' := by
    push_cast
    field_simp
    ring
  have := key (⌈|r' - r|⌉₊ + 1)
  rw [hend] at this
  exact this.symm

/-- `delayed_reward_exists_unique` is the recursion theorem: nothing in it is about rewards, code
    lengths or real numbers. Same statement and proof over an arbitrary type. -/
noncomputable def delayedGen {α : Type} (F : ℕ → (ℕ → α) → α) (r0 : α) : ℕ → α
  | 0 => r0
  | t + 1 => F t (fun i => if _h : i < t + 1 then delayedGen F r0 i else r0)

theorem S4_recursion_theorem_any_type {α : Type} (F : ℕ → (ℕ → α) → α) (r0 : α)
    (hF : ∀ t (r r' : ℕ → α), (∀ i, i ≤ t → r i = r' i) → F t r = F t r') :
    ∃! r : ℕ → α, r 0 = r0 ∧ ∀ t, r (t + 1) = F t r := by
  refine ⟨delayedGen F r0, ⟨by rw [delayedGen], fun t => ?_⟩, ?_⟩
  · rw [delayedGen]
    refine hF t _ _ (fun i hi => ?_)
    have : i < t + 1 := Nat.lt_succ_of_le hi
    simp [this]
  · rintro r ⟨h0, hstep⟩
    have key : ∀ t, ∀ i, i ≤ t → r i = delayedGen F r0 i := by
      intro t
      induction t with
      | zero =>
        intro i hi
        have : i = 0 := Nat.le_zero.mp hi
        subst this
        rw [h0, delayedGen]
      | succ t ih =>
        intro i hi
        rcases Nat.lt_or_ge i (t + 1) with hlt | hge
        · exact ih i (Nat.lt_succ_iff.mp hlt)
        · have hi' : i = t + 1 := le_antisymm hi hge
          subst hi'
          rw [hstep t, delayedGen]
          refine hF t _ _ (fun j hj => ?_)
          have hjlt : j < t + 1 := Nat.lt_succ_of_le hj
          simp [hjlt, ih j hj]
    funext t
    exact key t t (le_refl t)

/-- The informal sentence "a reward that is part of the history it scores has no solution
    synchronously" is false as a universal: in the sequence formulation a synchronous rule
    (reading index `t + 1`) can have exactly one solution. -/
theorem S4_sync_sequence_can_be_unique :
    ∃! r : ℕ → ℝ, r 0 = 0 ∧ ∀ t, r (t + 1) = (fun (t : ℕ) (r : ℕ → ℝ) => r (t + 1) / 2) t r := by
  refine ⟨fun _ => 0, ⟨rfl, fun t => by simp⟩, ?_⟩
  rintro r ⟨h0, hstep⟩
  funext t
  cases t with
  | zero => exact h0
  | succ t =>
    have := hstep t
    simp only at this
    show r (t + 1) = 0
    linarith

end SchmidhuberScope.C12Skeptic

open SchmidhuberScope.C12Skeptic
#print axioms S1_sign_full
#print axioms S1_trilemma_oneline
#print axioms S2_continuousAt_suffices
#print axioms S2_differentiable_iff_locally_const
#print axioms S2_deriv_identically_zero
#print axioms S2_right_deriv_zero
#print axioms S2_real_code_length_has_nonzero_derivative
#print axioms S3_state_blind_zero
#print axioms S3_three_pairwise_distinct
#print axioms S3_three_coincide_unit_cost
#print axioms S3_three_coincide_state_dependent
#print axioms S4_nonneg_is_decorative
#print axioms S4_nonneg_is_decorative_two
#print axioms S4_no_lossless_code_for_real_reward
#print axioms S4_zero_length_not_injective
#print axioms S4_sync_no_solution_realizable
#print axioms S4_int_valued_contraction_is_const
#print axioms S4_recursion_theorem_any_type
#print axioms S4_sync_sequence_can_be_unique
