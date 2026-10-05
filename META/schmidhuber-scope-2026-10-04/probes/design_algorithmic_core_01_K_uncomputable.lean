/-
Scoping file (designer, lens algorithmic_core, 2026-10-04). NOT part of the build.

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

end SchmidhuberScope.AlgoCore

#print axioms SchmidhuberScope.AlgoCore.Kc_not_computable
#print axioms SchmidhuberScope.AlgoCore.bitLen_Kc_not_computable
#print axioms SchmidhuberScope.AlgoCore.kolmogorovComplexity_codeInterp_not_computable
