/-
Scoping file (designer, lens algorithmic_core, 2026-10-04). NOT part of the build.

Part A (copied from design_algorithmic_core_01): Kc and its uncomputability.
Part B (new): the time-bounded complexity `Kt t x` is uniformly computable, non-increasing in
the time budget `t`, and reaches `Kc x` after finitely many steps, yet NO computable function
bounds the time of its last improvement, and "this datum is now boring for good" is undecidable.
Paper S3.4 / S3.6 / S6: "As long as this process is not over the data remains interesting";
"things that are currently incompressible but will apparently remain so".
-/
import Mathlib.Computability.Halting
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity

set_option autoImplicit false

namespace SchmidhuberScope.AlgoCore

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

end SchmidhuberScope.AlgoCore

#print axioms SchmidhuberScope.AlgoCore.Kt_computable
#print axioms SchmidhuberScope.AlgoCore.eventually_boring
#print axioms SchmidhuberScope.AlgoCore.total_interest
#print axioms SchmidhuberScope.AlgoCore.no_computable_boredom_time
#print axioms SchmidhuberScope.AlgoCore.Kc_upperSemicomputable
#print axioms SchmidhuberScope.AlgoCore.permanent_boredom_undecidable
#print axioms SchmidhuberScope.AlgoCore.interest_nontrivial
