/-
Scoping file c01 (prober, 2026-10-04; built on the designer's design_algorithmic_core_01). NOT part of the build.

Claim compiled (paper S1): "there is no general way of finding the shortest program
computing any given data".  Here: the minimal-index Kolmogorov complexity relative to
Mathlib's `Nat.Partrec.Code` reference machine is NOT a computable function.
Route: Kleene's second recursion theorem (`Nat.Partrec.Code.fixed_point₂`) + pigeonhole
(a Berry-paradox argument that needs no bound on the size of numerals).
-/
import Mathlib.Computability.Halting
import Mathlib.Data.Nat.Log
import Mathlib.Tactic
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity

set_option autoImplicit false

namespace SchmidhuberScope.C01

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

/-! ### Bridge to the in-tree `kolmogorovComplexity` -/

open PhysProof

/-- An injective coding of ℕ data as byte strings (unary; any injection works). -/
def dataOf (n : ℕ) : List UInt8 := List.replicate n 0

theorem dataOf_injective : Function.Injective dataOf := by
  intro a b h
  have := congrArg List.length h
  simpa [dataOf] using this

/-- Mathlib's partial recursive codes, packaged as an in-tree interpreter. -/
noncomputable def codeInterp : UniversalInterpreter where
  eval := fun p => open Classical in
    if h : (eval (ofNat Code p) 0).Dom then some (dataOf ((eval (ofNat Code p) 0).get h)) else none

theorem codeInterp_eval_iff (p x : ℕ) :
    codeInterp.eval p = some (dataOf x) ↔ x ∈ eval (ofNat Code p) 0 := by
  unfold codeInterp
  simp only
  constructor
  · intro h
    by_cases hd : (eval (ofNat Code p) 0).Dom
    · rw [dif_pos hd] at h
      have := dataOf_injective (Option.some.inj h)
      exact this ▸ Part.get_mem hd
    · rw [dif_neg hd] at h; exact absurd h (by simp)
  · intro h
    have hd : (eval (ofNat Code p) 0).Dom := Part.dom_iff_mem.mpr ⟨x, h⟩
    rw [dif_pos hd]
    exact congrArg (fun n => some (dataOf n)) (Part.get_eq_of_mem h hd)

/-- The in-tree K of the packaged machine IS `Kc`. -/
theorem kolmogorovComplexity_codeInterp (x : ℕ) :
    kolmogorovComplexity codeInterp (dataOf x) = Kc x := by
  have hex : ∃ p, codeInterp.eval p = some (dataOf x) :=
    ⟨Kc x, (codeInterp_eval_iff _ _).mpr (Kc_spec x)⟩
  unfold kolmogorovComplexity
  rw [dif_pos hex]
  apply le_antisymm
  · exact Nat.find_min' hex ((codeInterp_eval_iff _ _).mpr (Kc_spec x))
  · exact Kc_le_of_mem_ofNat ((codeInterp_eval_iff _ _).mp (Nat.find_spec hex))

/-- **The in-tree `kolmogorovComplexity`, at a concrete machine, is not computable.** -/
theorem kolmogorovComplexity_codeInterp_not_computable :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity codeInterp (dataOf x)) := by
  intro h
  exact Kc_not_computable (h.of_eq kolmogorovComplexity_codeInterp)


/-! ### Prober additions: sanity value, the general lower-bound theorem, and the "finder" form -/

/-- Sanity (non-degeneracy): program 0 is `Code.zero`, which prints 0. -/
theorem Kc_zero : Kc 0 = 0 := by
  have h : (0 : ℕ) ∈ eval Code.zero 0 := by
    have h0 : (0 : ℕ) ∈ eval (Code.const 0) 0 := by rw [eval_const]; exact Part.mem_some 0
    exact h0
  have h2 : encode Code.zero = 0 := rfl
  have := Kc_le_of_mem h
  omega

/-- Sanity: `Kc` is not constant (so the theorems are not about a degenerate function). -/
theorem Kc_one_pos : 0 < Kc 1 := by
  rcases Nat.eq_zero_or_pos (Kc 1) with h | h
  · exact absurd (Kc_injective (h.trans Kc_zero.symm)) (by decide)
  · exact h

/-- **No computable unbounded lower bound on `Kc`** (the general Berry/Kleene statement).
Both `Kc_not_computable` and `bitLen_Kc_not_computable` are instances. -/
theorem no_computable_unbounded_lower_bound (L : ℕ → ℕ) (hL : Computable L)
    (hle : ∀ x, L x ≤ Kc x) (hunb : ∀ b, ∃ x, b < L x) : False := by
  let f : Code → ℕ →. ℕ := fun c _ => Nat.rfind (fun x => Part.some (decide (encode c < L x)))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) => decide (encode a.1 < L x)) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => encode p.1.1) :=
      Computable.encode.comp (Computable.fst.comp Computable.fst)
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => L p.2) := hL.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f :=
    Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (encode a.1 < L x)) : Part Bool)) hdec.partrec₂
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := hunb (encode c)
  have hdom : (f c 0).Dom := by
    show (Nat.rfind _).Dom
    rw [Nat.rfind_dom]
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  have hymem : (f c 0).get hdom ∈ f c 0 := Part.get_mem hdom
  have hspec : encode c < L ((f c 0).get hdom) := by
    have := Nat.rfind_spec hymem
    simpa using this
  have h1 : Kc ((f c 0).get hdom) ≤ encode c := Kc_le_of_mem (by rw [hc]; exact hymem)
  have h2 := hle ((f c 0).get hdom)
  omega

/-- **The paper's sentence in "finder" form.** There is no computable procedure `g` that, for
every datum `x`, returns a program for `x` whose index is within a factor two of the shortest
(`g x ≤ 2 * Kc x + 1`).  Exact finders (`g x = Kc x`) and bit-length-optimal finders are
special cases (next theorem). -/
theorem no_computable_near_shortest_program :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ 2 * Kc x + 1 := by
  rintro ⟨g, hg, hspec⟩
  have hdiv : Computable (fun x => g x / 2) :=
    (Primrec.nat_div.to_comp.comp hg (Computable.const 2)).of_eq (fun _ => rfl)
  refine no_computable_unbounded_lower_bound (fun x => g x / 2) hdiv ?_ ?_
  · intro x
    have := (hspec x).2
    show g x / 2 ≤ Kc x
    omega
  · intro b
    obtain ⟨x, hx⟩ := exists_Kc_gt (2 * b + 1)
    have := Kc_le_of_mem_ofNat (hspec x).1
    exact ⟨x, by show b < g x / 2; omega⟩

/-- No computable procedure returns, for every datum, a program of minimal BIT LENGTH. -/
theorem no_computable_shortest_program_finder :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) := by
  rintro ⟨g, hg, hspec⟩
  refine no_computable_near_shortest_program ⟨g, hg, fun x => ⟨(hspec x).1, ?_⟩⟩
  have h := (hspec x).2
  unfold bitLen at h
  by_contra hcon
  have h1 : 2 * (Kc x + 1) ≤ g x + 1 := by omega
  have h2 := Nat.log_mono_right (b := 2) h1
  have h3 : Nat.log 2 (2 * (Kc x + 1)) = Nat.log 2 (Kc x + 1) + 1 := by
    rw [mul_comm]; exact Nat.log_mul_base (by omega) (by omega)
  omega

end SchmidhuberScope.C01


/-! SKEPTIC 2 additions (resumed run, 2026-10-05). Above = verbatim copy of c01.lean body. -/
namespace SchmidhuberScope.C01
open Nat.Partrec (Code)
open Nat.Partrec.Code
open Encodable Denumerable

/-- Name check: `bitLen (Kc x)` really is the minimum bit length over ALL programs for x
(not merely the bit length of the least index). -/
theorem bitLen_Kc_is_min (x : ℕ) :
    (∃ e, x ∈ eval (ofNat Code e) 0 ∧ bitLen e = bitLen (Kc x)) ∧
    ∀ e, x ∈ eval (ofNat Code e) 0 → bitLen (Kc x) ≤ bitLen e :=
  ⟨⟨Kc x, Kc_spec x, rfl⟩, fun _ h => bitLen_mono (Kc_le_of_mem_ofNat h)⟩

/-- bitLen sanity: 0 ↦ 0, 1,2 ↦ 1, 3..6 ↦ 2 (length-lex enumeration of binary strings). -/
example : (List.range 8).map bitLen = [0,1,1,2,2,2,2,3] := by decide

/-- Kc is a left inverse witness: the datum is recoverable from Kc x (so Kc is "finder" and
"complexity" at once; injectivity is forced by the machine, not rigged by the definition). -/
theorem Kc_recovers (x : ℕ) : eval (ofNat Code (Kc x)) 0 = Part.some x :=
  Part.eq_some_iff.mpr (Kc_spec x)

/-- Canonical-instance check: the `Computable` in the headline is at the default
`Primcodable ℕ`; the identity is computable there (wrapper is not degenerate). -/
example : Computable (id : ℕ → ℕ) := Computable.id

end SchmidhuberScope.C01
#print axioms SchmidhuberScope.C01.bitLen_Kc_is_min
#print axioms SchmidhuberScope.C01.Kc_recovers
#synth Primcodable (List UInt8)
