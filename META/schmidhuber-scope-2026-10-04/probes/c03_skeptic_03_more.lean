import Mathlib.Computability.Halting
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Tactic

set_option autoImplicit false

namespace SchmidhuberScope.C03

open Nat.Partrec (Code)
open Nat.Partrec.Code
open Encodable Denumerable

/-- Every datum has a program: the constant code. -/
theorem exists_program (x : ℕ) : ∃ e : ℕ, x ∈ eval (ofNat Code e) 0 :=
  ⟨encode (Code.const x), by rw [ofNat_encode, eval_const]; exact Part.mem_some x⟩

open Classical in
/-- Minimal-index Kolmogorov complexity relative to the `Code` machine run on input 0. -/
noncomputable def Kc (x : ℕ) : ℕ := Nat.find (exists_program x)

open Classical in
theorem Kc_spec (x : ℕ) : x ∈ eval (ofNat Code (Kc x)) 0 := Nat.find_spec (exists_program x)

open Classical in
theorem Kc_le_of_mem {x : ℕ} {c : Code} (h : x ∈ eval c 0) : Kc x ≤ encode c :=
  Nat.find_min' (exists_program x) (by rw [ofNat_encode]; exact h)

open Classical in
theorem Kc_le_of_mem_ofNat {x e : ℕ} (h : x ∈ eval (ofNat Code e) 0) : Kc x ≤ e :=
  Nat.find_min' (exists_program x) h

/-- `Kc` is injective: one program has at most one output. -/
theorem Kc_injective : Function.Injective Kc := by
  intro x y hxy
  have hx := Kc_spec x
  have hy := Kc_spec y
  rw [hxy] at hx
  exact Part.mem_unique hx hy

/-- Pigeonhole: beyond any bound there is a datum of larger complexity. -/
theorem exists_Kc_gt (b : ℕ) : ∃ x : ℕ, b < Kc x := by
  by_contra hcon
  push Not at hcon
  have hmaps : ∀ x ∈ Finset.range (b + 2), Kc x ∈ Finset.range (b + 1) :=
    fun x _ => Finset.mem_range.mpr (Nat.lt_succ_of_le (hcon x))
  obtain ⟨x, _, y, _, hne, hxy⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to
      (by simp : (Finset.range (b + 1)).card < (Finset.range (b + 2)).card) hmaps
  exact hne (Kc_injective hxy)

/-- **Kolmogorov complexity is not computable** (real statement: `Computable` appears). -/
theorem Kc_not_computable : ¬ Computable Kc := by
  intro hK
  -- f c _ := least x with encode c < Kc x
  let f : Code → ℕ →. ℕ := fun c _ => Nat.rfind (fun x => Part.some (decide (encode c < Kc x)))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) => decide (encode a.1 < Kc x)) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => encode p.1.1) :=
      Computable.encode.comp (Computable.fst.comp Computable.fst)
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => Kc p.2) := hK.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f := by
    have := Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (encode a.1 < Kc x)) : Part Bool)) hdec.partrec₂
    exact this
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := exists_Kc_gt (encode c)
  -- the search halts
  have hdom : (f c 0).Dom := by
    show (Nat.rfind _).Dom
    rw [Nat.rfind_dom]
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  set y := (f c 0).get hdom with hy
  have hymem : y ∈ f c 0 := Part.get_mem hdom
  have hspec : encode c < Kc y := by
    have := Nat.rfind_spec hymem
    simpa using this
  have hle : Kc y ≤ encode c := Kc_le_of_mem (by rw [hc]; exact hymem)
  omega


/-! ### The LENGTH of the shortest program is not computable either -/

/-- Length in bits of the `p`-th binary string (length-lexicographic order). -/
def bitLen (p : ℕ) : ℕ := Nat.log 2 (p + 1)

theorem bitLen_mono : Monotone bitLen := fun _ _ h => Nat.log_mono_right (by omega)

/-- Pigeonhole in bits: beyond any bound there is a datum whose shortest program is longer. -/
theorem exists_bitLen_Kc_gt (b : ℕ) : ∃ x : ℕ, b < bitLen (Kc x) := by
  obtain ⟨x, hx⟩ := exists_Kc_gt (2 ^ (b + 1))
  refine ⟨x, ?_⟩
  unfold bitLen
  have h1 : 2 ^ (b + 1) ≤ Kc x + 1 := by omega
  have := Nat.log_mono_right (b := 2) h1
  rw [Nat.log_pow (by omega)] at this
  omega

theorem bitLen_le_self (p : ℕ) : bitLen p ≤ p := by
  unfold bitLen
  have : Nat.log 2 (p + 1) < p + 1 :=
    Nat.log_lt_of_lt_pow (by omega) Nat.lt_two_pow_self
  omega

/-- **The length of the shortest program is not computable.** -/
theorem bitLen_Kc_not_computable : ¬ Computable (fun x => bitLen (Kc x)) := by
  intro hK
  let f : Code → ℕ →. ℕ := fun c _ =>
    Nat.rfind (fun x => Part.some (decide (encode c < bitLen (Kc x))))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) =>
      decide (encode a.1 < bitLen (Kc x))) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => encode p.1.1) :=
      Computable.encode.comp (Computable.fst.comp Computable.fst)
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => bitLen (Kc p.2)) := hK.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f :=
    Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (encode a.1 < bitLen (Kc x))) : Part Bool)) hdec.partrec₂
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := exists_bitLen_Kc_gt (encode c)
  have hdom : (f c 0).Dom := by
    show (Nat.rfind _).Dom
    rw [Nat.rfind_dom]
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  have hymem : (f c 0).get hdom ∈ f c 0 := Part.get_mem hdom
  have hspec : encode c < bitLen (Kc ((f c 0).get hdom)) := by
    have := Nat.rfind_spec hymem
    simpa using this
  have hle : Kc ((f c 0).get hdom) ≤ encode c := Kc_le_of_mem (by rw [hc]; exact hymem)
  have h1 := bitLen_mono hle
  have h2 := bitLen_le_self (encode c)
  omega


/-! ## Part B: the time-bounded ideal observer -/

/-- "program `e` prints `x` within `t` steps, or `e` is the constant-code fallback for `x`". -/
def printsWithin (t e x : ℕ) : Bool :=
  decide (evaln t (ofNat Code e) 0 = some x) || decide (e = encode (Code.const x))

theorem exists_printsWithin (t x : ℕ) : ∃ e : ℕ, printsWithin t e x = true :=
  ⟨encode (Code.const x), by simp [printsWithin]⟩

/-- Time-bounded complexity: least program index that prints `x` within `t` steps
    (capped by the index of the constant code, which always prints `x` eventually). -/
def Kt (t x : ℕ) : ℕ := Nat.find (exists_printsWithin t x)

theorem Kt_spec (t x : ℕ) :
    evaln t (ofNat Code (Kt t x)) 0 = some x ∨ Kt t x = encode (Code.const x) := by
  have hs : printsWithin t (Kt t x) x = true := Nat.find_spec (exists_printsWithin t x)
  simpa [printsWithin] using hs

theorem Kt_le_of (t x e : ℕ)
    (h : evaln t (ofNat Code e) 0 = some x ∨ e = encode (Code.const x)) : Kt t x ≤ e :=
  Nat.find_min' (exists_printsWithin t x) (by simpa [printsWithin] using h)

theorem printsWithin_computable :
    Computable (fun p : (ℕ × ℕ) × ℕ => printsWithin p.1.1 p.2 p.1.2) := by
  have ht : Computable (fun p : (ℕ × ℕ) × ℕ => p.1.1) := Computable.fst.comp Computable.fst
  have hx : Computable (fun p : (ℕ × ℕ) × ℕ => p.1.2) := Computable.snd.comp Computable.fst
  have he : Computable (fun p : (ℕ × ℕ) × ℕ => p.2) := Computable.snd
  have hcode : Computable (fun p : (ℕ × ℕ) × ℕ => ofNat Code p.2) := (Computable.ofNat Code).comp he
  have hev : Computable (fun p : (ℕ × ℕ) × ℕ => evaln p.1.1 (ofNat Code p.2) 0) :=
    primrec_evaln.to_comp.comp ((ht.pair hcode).pair (Computable.const 0))
  have hsome : Computable (fun p : (ℕ × ℕ) × ℕ => some p.1.2) := Computable.option_some.comp hx
  have h1 : Computable (fun p : (ℕ × ℕ) × ℕ => decide (evaln p.1.1 (ofNat Code p.2) 0 = some p.1.2)) :=
    Primrec.eq.decide.to_comp.comp hev hsome
  have hconst : Computable (fun p : (ℕ × ℕ) × ℕ => encode (Code.const p.1.2)) :=
    Computable.encode.comp (primrec_const.to_comp.comp hx)
  have h2 : Computable (fun p : (ℕ × ℕ) × ℕ => decide (p.2 = encode (Code.const p.1.2))) :=
    Primrec.eq.decide.to_comp.comp he hconst
  exact (Primrec.or.to_comp.comp h1 h2).of_eq (fun p => by simp [printsWithin])

/-- `Kt` is uniformly computable in (time budget, datum). -/
theorem Kt_computable : Computable₂ Kt := by
  have hp : Partrec₂ (fun (a : ℕ × ℕ) (e : ℕ) => (Part.some (printsWithin a.1 e a.2) : Part Bool)) :=
    printsWithin_computable.partrec
  refine (Partrec.rfind hp).of_eq_tot (fun a => ?_)
  rw [Nat.mem_rfind]
  refine ⟨by simpa using Nat.find_spec (exists_printsWithin a.1 a.2), fun {m} hm => ?_⟩
  have := Nat.find_min (exists_printsWithin a.1 a.2) hm
  simpa using this

/-- More time never hurts: the code length is non-increasing in the time budget. -/
theorem Kt_antitone (x : ℕ) : Antitone (fun t => Kt t x) := by
  intro s t hst
  apply Kt_le_of
  rcases Kt_spec s x with h | h
  · exact Or.inl (evaln_mono hst h)
  · exact Or.inr h

/-- The time-bounded code is never shorter than the true shortest program. -/
theorem Kc_le_Kt (t x : ℕ) : Kc x ≤ Kt t x := by
  rcases Kt_spec t x with h | h
  · exact Kc_le_of_mem_ofNat (evaln_sound h)
  · have : Kc x ≤ encode (Code.const x) :=
      Kc_le_of_mem (by rw [eval_const]; exact Part.mem_some x)
    exact this.trans (le_of_eq h.symm)

/-- After finitely many steps the time-bounded observer has found the shortest program. -/
theorem Kt_eventually_eq (x : ℕ) : ∃ T, ∀ t, T ≤ t → Kt t x = Kc x := by
  obtain ⟨k, hk⟩ := evaln_complete.mp (Kc_spec x)
  refine ⟨k, fun t ht => le_antisymm ?_ (Kc_le_Kt t x)⟩
  exact Kt_le_of t x _ (Or.inl (evaln_mono ht hk))

/-- Interestingness of `x` for the time-bounded observer at time `t`: bits (index units) saved
    between `t` and `t+1`. Non-negative by `Kt_antitone`. -/
def interest (t x : ℕ) : ℕ := Kt t x - Kt (t + 1) x

/-- **Every datum eventually becomes boring**: interestingness is zero from some time on. -/
theorem eventually_boring (x : ℕ) : ∃ T, ∀ t, T ≤ t → interest t x = 0 := by
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  exact ⟨T, fun t ht => by simp [interest, hT t ht, hT (t + 1) (by omega)]⟩

/-- **The total interestingness of a datum is exactly its initial excess over K.** -/
theorem total_interest (x n : ℕ) :
    ∑ t ∈ Finset.range n, interest t x = Kt 0 x - Kt n x := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, ih]
    have h1 : Kt n x ≤ Kt 0 x := Kt_antitone x (Nat.zero_le n)
    have h2 : Kt (n + 1) x ≤ Kt n x := Kt_antitone x (Nat.le_succ n)
    simp only [interest]
    omega

/-- **No computable bound on the time of the last compression progress.** -/
theorem no_computable_boredom_time :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → Kt t x = Kt (B x) x := by
  rintro ⟨B, hB, hstab⟩
  apply Kc_not_computable
  have hcomp : Computable (fun x => Kt (B x) x) := Kt_computable.comp hB Computable.id
  refine hcomp.of_eq (fun x => ?_)
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  have h1 := hstab x (max T (B x)) (le_max_right _ _)
  have h2 := hT (max T (B x)) (le_max_left _ _)
  rw [← h1, h2]

/-- Upper semicomputability (definition taken from the computability map's probe). -/
def UpperSemicomputable {α : Type} [Primcodable α] (f : α → ℕ) : Prop :=
  ∃ g : α → ℕ → ℕ, Computable₂ g ∧ (∀ a, Antitone (g a)) ∧
    ∀ a, ∃ T, ∀ t, T ≤ t → g a t = f a

/-- K is the limit of a computable non-increasing sequence, though not itself computable. -/
theorem Kc_upperSemicomputable : UpperSemicomputable Kc :=
  ⟨fun x t => Kt t x,
   Kt_computable.comp₂ Computable.snd.to₂ Computable.fst.to₂,
   Kt_antitone, Kt_eventually_eq⟩

/-- **"This datum is now boring for good" is undecidable.**  No algorithm decides, from a time
    `s` and a datum `x`, whether the time-bounded observer will ever again shorten its code. -/
theorem permanent_boredom_undecidable :
    ¬ ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → Kt t p.2 = Kt p.1 p.2) := by
  rintro ⟨inst, hdec⟩
  apply no_computable_boredom_time
  have hex : ∀ x, ∃ s, (∀ t, s ≤ t → Kt t x = Kt s x) := fun x => by
    obtain ⟨T, hT⟩ := Kt_eventually_eq x
    exact ⟨T, fun t ht => by rw [hT t ht, hT T le_rfl]⟩
  have hp : Partrec₂ (fun (x : ℕ) (s : ℕ) =>
      (Part.some (@decide _ (inst (s, x))) : Part Bool)) :=
    (hdec.comp (Computable.snd.pair Computable.fst)).partrec
  have hdomx : ∀ x, (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).Dom := by
    intro x
    rw [Nat.rfind_dom]
    obtain ⟨s, hs⟩ := hex x
    exact ⟨s, by simpa using hs, fun _ => trivial⟩
  refine ⟨fun x => (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x),
    (Partrec.rfind hp).of_eq_tot (fun x => Part.get_mem (hdomx x)), fun x t ht => ?_⟩
  have hspec := Nat.rfind_spec (Part.get_mem (hdomx x))
  have hperm : ∀ t, (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x) ≤ t →
      Kt t x = Kt ((Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x)) x := by
    simpa using hspec
  exact hperm t ht

/-- Non-degeneracy: the datum `1` has strictly positive total interestingness
    (`succ` prints it and has a smaller index than the constant code `comp succ zero`). -/
theorem interest_nontrivial : ∃ n, 0 < ∑ t ∈ Finset.range n, interest t 1 := by
  obtain ⟨T, hT⟩ := Kt_eventually_eq 1
  refine ⟨T, ?_⟩
  rw [total_interest, hT T le_rfl]
  have h0 : Kt 0 1 = encode (Code.const 1) := by
    rcases Kt_spec 0 1 with h | h
    · simp [evaln] at h
    · exact h
  have hK : Kc 1 ≤ encode Code.succ := Kc_le_of_mem (by simp [eval])
  have hlt : encode Code.succ < encode (Code.const 1) := by
    show encode Code.succ < encode (Code.comp Code.succ Code.zero)
    exact encode_lt_comp _ _ |>.1
  omega


/-! ## Part C: prober's additions -/

/-- `Kt 0` is the fallback: with zero steps nothing has been printed. -/
theorem Kt_zero (x : ℕ) : Kt 0 x = encode (Code.const x) := by
  rcases Kt_spec 0 x with h | h
  · simp [evaln] at h
  · exact h

/-- **Total interestingness, in the limit, is exactly the initial excess over K.** -/
theorem total_interest_limit (x : ℕ) :
    ∃ T, ∀ n, T ≤ n →
      ∑ t ∈ Finset.range n, interest t x = encode (Code.const x) - Kc x := by
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  exact ⟨T, fun n hn => by rw [total_interest, hT n hn, Kt_zero]⟩

/-- Interestingness is itself uniformly computable. -/
theorem interest_computable : Computable₂ interest := by
  have h1 : Computable (fun p : ℕ × ℕ => Kt p.1 p.2) := Kt_computable
  have h2 : Computable (fun p : ℕ × ℕ => Kt (p.1 + 1) p.2) :=
    Kt_computable.comp (Computable.succ.comp Computable.fst) Computable.snd
  exact (Primrec.nat_sub.to_comp.comp h1 h2).of_eq (fun p => rfl)

/-- A uniform stabilisation time exists for any finite initial segment of data. -/
theorem exists_uniform_time (N : ℕ) : ∃ c, ∀ x, x < N → ∀ t, c ≤ t → Kt t x = Kc x := by
  induction N with
  | zero => exact ⟨0, fun x hx => absurd hx (Nat.not_lt_zero x)⟩
  | succ N ih =>
    obtain ⟨c, hc⟩ := ih
    obtain ⟨T, hT⟩ := Kt_eventually_eq N
    refine ⟨max c T, fun x hx t ht => ?_⟩
    rcases Nat.lt_succ_iff_lt_or_eq.mp hx with h | h
    · exact hc x h t (le_trans (le_max_left _ _) ht)
    · subst h; exact hT t (le_trans (le_max_right _ _) ht)

/-- **Non-degeneracy, infinitely often**: beyond every bound there is a datum whose
    fallback code is strictly longer than its shortest program, i.e. a datum with strictly
    positive total interestingness.  (Otherwise a CONSTANT boredom time would exist.) -/
theorem interest_infinitely_often (N : ℕ) : ∃ x, N ≤ x ∧ Kc x < Kt 0 x := by
  by_contra hcon
  push Not at hcon
  obtain ⟨c, hc⟩ := exists_uniform_time N
  apply no_computable_boredom_time
  refine ⟨fun _ => c, Computable.const c, fun x t ht => ?_⟩
  show Kt t x = Kt c x
  by_cases hx : x < N
  · rw [hc x hx t ht, hc x hx c le_rfl]
  · have h0 : Kt 0 x ≤ Kc x := hcon x (not_lt.mp hx)
    have h1 := Kc_le_Kt t x
    have h2 := Kc_le_Kt c x
    have h3 : Kt t x ≤ Kt 0 x := Kt_antitone x (Nat.zero_le t)
    have h4 : Kt c x ≤ Kt 0 x := Kt_antitone x (Nat.zero_le c)
    omega

/-- Same, phrased as the paper's quantity: infinitely many data have positive total interest. -/
theorem total_interest_pos_infinitely_often (N : ℕ) :
    ∃ x, N ≤ x ∧ ∃ n, 0 < ∑ t ∈ Finset.range n, interest t x := by
  obtain ⟨x, hx, hlt⟩ := interest_infinitely_often N
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  exact ⟨x, hx, T, by rw [total_interest, hT T le_rfl]; omega⟩

/-- `2 ^ k` is primitive recursive (Mathlib has no `Primrec` lemma for `Nat.pow`). -/
theorem primrec_two_pow : Primrec (fun k : ℕ => 2 ^ k) := by
  have hstep : Primrec₂ (fun (_ : ℕ) (ih : ℕ) => 2 * ih) :=
    (Primrec.nat_mul.comp (Primrec.const 2) Primrec.snd).to₂
  refine (Primrec.nat_rec₁ 1 hstep).of_eq (fun k => ?_)
  induction k with
  | zero => rfl
  | succ k ih => simp only [ih]; rw [pow_succ]; ring

/-- The bit length is computable (unbounded search for the first `k` with `p + 1 < 2^(k+1)`). -/
theorem bitLen_computable : Computable bitLen := by
  have hdec : Computable₂ (fun (p : ℕ) (k : ℕ) => decide (p + 1 < 2 ^ (k + 1))) := by
    have h1 : Computable (fun q : ℕ × ℕ => q.1 + 1) := Computable.succ.comp Computable.fst
    have h2 : Computable (fun q : ℕ × ℕ => 2 ^ (q.2 + 1)) :=
      primrec_two_pow.to_comp.comp (Computable.succ.comp Computable.snd)
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun q => by simp)
  have hp : Partrec₂ (fun (p : ℕ) (k : ℕ) => (Part.some (decide (p + 1 < 2 ^ (k + 1))) : Part Bool)) :=
    hdec.partrec₂
  refine (Partrec.rfind hp).of_eq_tot (fun p => ?_)
  rw [Nat.mem_rfind]
  unfold bitLen
  refine ⟨?_, fun {m} hm => ?_⟩
  · simpa using Nat.lt_pow_succ_log_self (by omega : 1 < 2) (p + 1)
  · have : 2 ^ (m + 1) ≤ p + 1 :=
      le_trans (Nat.pow_le_pow_right (by omega) hm) (Nat.pow_log_le_self 2 (by omega))
    simpa using this

/-- **Bit-length units**: no computable bound on the last time the code LENGTH IN BITS drops. -/
theorem no_computable_boredom_time_bits :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧
      ∀ x t, B x ≤ t → bitLen (Kt t x) = bitLen (Kt (B x) x) := by
  rintro ⟨B, hB, hstab⟩
  apply bitLen_Kc_not_computable
  have hlog : Computable bitLen := bitLen_computable
  have hcomp : Computable (fun x => bitLen (Kt (B x) x)) :=
    hlog.comp (Kt_computable.comp hB Computable.id)
  refine hcomp.of_eq (fun x => ?_)
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  have h1 := hstab x (max T (B x)) (le_max_right _ _)
  have h2 := hT (max T (B x)) (le_max_left _ _)
  rw [← h1, h2]

/-- **Negative control for the statement's shape**: dropping `Computable B` makes the
    negated existential FALSE (a non-computable boredom time exists), so the theorem's
    content is carried by the word `Computable`. -/
theorem boredom_time_exists_noncomputably :
    ∃ B : ℕ → ℕ, ∀ x t, B x ≤ t → Kt t x = Kt (B x) x := by
  choose T hT using Kt_eventually_eq
  exact ⟨T, fun x t ht => by rw [hT x t ht, hT x (T x) le_rfl]⟩

/-- Consequently every boredom-time function is non-computable. -/
theorem every_boredom_time_noncomputable (B : ℕ → ℕ)
    (hB : ∀ x t, B x ≤ t → Kt t x = Kt (B x) x) : ¬ Computable B :=
  fun hc => no_computable_boredom_time ⟨B, hc, hB⟩

/-- Positive half of the undecidability: "NOT yet bored for good" has a finite witness
    (a later time with a strictly shorter code), so only the permanence side lacks one. -/
theorem not_permanent_iff_witness (s x : ℕ) :
    (¬ ∀ t, s ≤ t → Kt t x = Kt s x) ↔ ∃ t, s ≤ t ∧ Kt t x < Kt s x := by
  constructor
  · intro h
    push Not at h
    obtain ⟨t, ht, hne⟩ := h
    exact ⟨t, ht, lt_of_le_of_ne (Kt_antitone x ht) hne⟩
  · rintro ⟨t, ht, hlt⟩ h
    exact absurd (h t ht) (Nat.ne_of_lt hlt)

/-- Permanence is exactly "the shortest program has been found". -/
theorem permanent_iff_eq_Kc (s x : ℕ) :
    (∀ t, s ≤ t → Kt t x = Kt s x) ↔ Kt s x = Kc x := by
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  constructor
  · intro h
    rw [← h (max s T) (le_max_left _ _), hT _ (le_max_right _ _)]
  · intro h t ht
    exact le_antisymm (Kt_antitone x ht) (by rw [h]; exact Kc_le_Kt t x)


/-! # SKEPTIC ADDITIONS, part 2 (c03 skeptic, resumed run 2026-10-05)
Everything above this line is c03.lean lines 19-449 VERBATIM. -/

/-! ## T1. `evaln`'s first argument is FUEL, not a step count -/

/-- A complete binary tree of `pair` nodes with `2^n` leaves. -/
def tower : ℕ → Code
  | 0 => Code.succ
  | n + 1 => Code.pair (tower n) (tower n)

def towerVal : ℕ → ℕ
  | 0 => 1
  | n + 1 => Nat.pair (towerVal n) (towerVal n)

/-- With fuel `t = 1` the "time-bounded" observer already runs `tower n` (2^n leaf evaluations)
    to completion, for every `n`. -/
theorem evaln_one_tower (n : ℕ) : evaln 1 (tower n) 0 = some (towerVal n) := by
  induction n with
  | zero => simp [tower, towerVal, evaln]
  | succ n ih => simp [tower, towerVal, evaln, ih]

theorem towerVal_pos (n : ℕ) : 0 < towerVal n := by
  induction n with
  | zero => simp [towerVal]
  | succ n ih =>
    have := Nat.left_le_pair (towerVal n) (towerVal n)
    simp only [towerVal]; omega

theorem towerVal_strictMono : StrictMono towerVal := by
  refine strictMono_nat_of_lt_succ (fun n => ?_)
  have hpos := towerVal_pos n
  show towerVal n < Nat.pair (towerVal n) (towerVal n)
  unfold Nat.pair
  simp only [lt_self_iff_false, if_false]
  nlinarith

/-- Hence at `t = 1` infinitely many distinct data have already been "printed within 1 step",
    by programs of unbounded size.  `t` bounds recursion depth and intermediate inputs, not work. -/
theorem fuel_one_prints_unboundedly_many (N : ℕ) :
    ∃ x, N ≤ x ∧ ∃ e, evaln 1 (ofNat Code e) 0 = some x := by
  refine ⟨towerVal N, ?_, encode (tower N), by rw [ofNat_encode]; exact evaln_one_tower N⟩
  have := towerVal_strictMono.id_le N
  exact this

/-! ## T2. Negative control for the DEFINITION `UpperSemicomputable` (is it satisfiable by everything?) -/

open Classical in
/-- The halting indicator is NOT upper semicomputable, so the definition has content. -/
theorem halting_indicator_not_upperSemicomputable :
    ¬ UpperSemicomputable (fun c : Code => if (eval c 0).Dom then 1 else 0) := by
  rintro ⟨g, hg, hanti, hlim⟩
  apply ComputablePred.halting_problem_not_re 0
  have hiff : ∀ c : Code, (∃ t, g c t = 0) ↔ ¬ (eval c 0).Dom := by
    intro c
    obtain ⟨T, hT⟩ := hlim c
    constructor
    · rintro ⟨t, ht⟩ hdom
      have h1 := hT (max t T) (le_max_right _ _)
      have h2 : g c (max t T) ≤ g c t := hanti c (le_max_left _ _)
      simp only [hdom, if_true] at h1
      omega
    · intro hnd
      refine ⟨T, ?_⟩
      have := hT T le_rfl
      simpa [hnd] using this
  have hdec : Computable₂ (fun (c : Code) (t : ℕ) => decide (g c t = 0)) := by
    have h1 : Computable (fun p : Code × ℕ => g p.1 p.2) := hg
    exact Primrec.eq.decide.to_comp.comp h1 (Computable.const 0)
  have hp : Partrec (fun c : Code =>
      Nat.rfind (fun t => (Part.some (decide (g c t = 0)) : Part Bool))) :=
    Partrec.rfind hdec.partrec₂
  refine hp.dom_re.of_eq (fun c => ?_)
  rw [Nat.rfind_dom, ← hiff]
  constructor
  · rintro ⟨t, ht, _⟩
    exact ⟨t, by simpa using ht⟩
  · rintro ⟨t, ht⟩
    exact ⟨t, by simpa using ht, fun _ => trivial⟩

/-- Positive control: every computable function is upper semicomputable (constant approximation). -/
theorem upperSemicomputable_of_computable (f : ℕ → ℕ) (hf : Computable f) :
    UpperSemicomputable f :=
  ⟨fun a _ => f a, hf.comp Computable.fst, fun _ _ _ _ => le_rfl, fun _ => ⟨0, fun _ _ => rfl⟩⟩

/-! ## T3. Control for the injectivity hypothesis of the family strengthening -/

theorem Kt_at_zero_datum (t : ℕ) : Kt t 0 = 0 := by
  have h0 : Kt 0 0 = 0 := by rw [Kt_zero]; rfl
  have h1 : Kt t 0 ≤ Kt 0 0 := Kt_antitone 0 (Nat.zero_le t)
  omega

/-- Without injectivity a computable boredom time along a computable family EXISTS. -/
theorem family_control_noninjective :
    ∃ f : ℕ → ℕ, Computable f ∧ ∃ B : ℕ → ℕ, Computable B ∧
      ∀ n t, B n ≤ t → Kt t (f n) = Kt (B n) (f n) :=
  ⟨fun _ => 0, Computable.const 0, fun _ => 0, Computable.const 0,
    fun _ t _ => by rw [Kt_at_zero_datum t, Kt_at_zero_datum 0]⟩

/-! ## T4. The "initial excess over K" in BITS (the probe states it in index units only) -/

def interestBits (t x : ℕ) : ℕ := bitLen (Kt t x) - bitLen (Kt (t + 1) x)

theorem total_interest_bits (x n : ℕ) :
    ∑ t ∈ Finset.range n, interestBits t x = bitLen (Kt 0 x) - bitLen (Kt n x) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, ih]
    have h1 : bitLen (Kt n x) ≤ bitLen (Kt 0 x) := bitLen_mono (Kt_antitone x (Nat.zero_le n))
    have h2 : bitLen (Kt (n + 1) x) ≤ bitLen (Kt n x) := bitLen_mono (Kt_antitone x (Nat.le_succ n))
    simp only [interestBits]
    omega

theorem total_interest_bits_limit (x : ℕ) :
    ∃ T, ∀ n, T ≤ n →
      ∑ t ∈ Finset.range n, interestBits t x = bitLen (encode (Code.const x)) - bitLen (Kc x) := by
  obtain ⟨T, hT⟩ := Kt_eventually_eq x
  exact ⟨T, fun n hn => by rw [total_interest_bits, hT n hn, Kt_zero]⟩

/-- An index-unit interest can be positive while the bit-length interest is zero:
    the two unit systems disagree about WHEN a datum is interesting. -/
theorem index_interest_without_bit_interest :
    ∃ a b : ℕ, b < a ∧ bitLen a - bitLen b = 0 := ⟨2, 1, by decide, by decide⟩

end SchmidhuberScope.C03

#print axioms SchmidhuberScope.C03.evaln_one_tower
#print axioms SchmidhuberScope.C03.fuel_one_prints_unboundedly_many
#print axioms SchmidhuberScope.C03.halting_indicator_not_upperSemicomputable
#print axioms SchmidhuberScope.C03.upperSemicomputable_of_computable
#print axioms SchmidhuberScope.C03.family_control_noninjective
#print axioms SchmidhuberScope.C03.total_interest_bits_limit

-- Compiler-evaluated illustrations (NOT kernel evidence).
open SchmidhuberScope.C03 Nat.Partrec Encodable in
#eval (List.range 9).map (fun x => encode (Code.const x) |> bitLen)
open SchmidhuberScope.C03 Nat.Partrec Encodable in
#eval (List.range 4).map (fun x => encode (Code.const x))
open SchmidhuberScope.C03 in
#eval (List.range 4).map (fun t => Kt t 1)
open SchmidhuberScope.C03 in
#eval (List.range 4).map (fun t => Kt t 2)
open SchmidhuberScope.C03 in
#eval (List.range 4).map (fun t => interest t 2)
open SchmidhuberScope.C03 in
#eval (List.range 4).map (fun t => (bitLen (Kt t 2)))
open SchmidhuberScope.C03 in
#eval ((List.range 4).map (fun t => Kt (t+1) 3), (List.range 4).map (fun t => Kt (t+1) 4), (List.range 4).map (fun t => Kt (t+1) 5))
open SchmidhuberScope.C03 in
#eval (List.range 12).map (fun x => Kt 6 x)
