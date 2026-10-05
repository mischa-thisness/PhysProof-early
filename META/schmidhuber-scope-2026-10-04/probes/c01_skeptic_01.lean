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

/-! ###########################################################################
SKEPTIC ADDITIONS (c01 skeptic, 2026-10-04).  Everything above this banner is a
verbatim copy of probes/c01.lean lines 1-275 (same definitions, same namespace).
NOT part of the build.
########################################################################### -/

namespace SchmidhuberScope.C01

open Nat.Partrec (Code)
open Nat.Partrec.Code
open Encodable Denumerable
open PhysProof

/-! ## S1. Instance-trap check: the headline restated with no `Computable` wrapper -/

/-- No code of the reference machine computes `Kc` (literal "no program computes it"). -/
theorem Kc_no_code : ¬ ∃ c : Code, ∀ n, eval c n = Part.some (Kc n) := by
  rintro ⟨c, hc⟩
  apply Kc_not_computable
  have h : Nat.Partrec (fun n => Part.some (Kc n)) := Code.exists_code.mpr ⟨c, funext hc⟩
  exact Partrec.nat_iff.mpr h

/-- And conversely the wrapper form follows from the code form: the two are equivalent,
so `Computable` hides nothing at this type. -/
theorem computable_iff_code (f : ℕ → ℕ) :
    Computable f ↔ ∃ c : Code, ∀ n, eval c n = Part.some (f n) := by
  constructor
  · intro h
    obtain ⟨c, hc⟩ := Code.exists_code.mp (Partrec.nat_iff.mp h)
    exact ⟨c, fun n => congrFun hc n⟩
  · rintro ⟨c, hc⟩
    exact Partrec.nat_iff.mpr (Code.exists_code.mpr ⟨c, funext hc⟩)

/-! ## S2. Statement-level positive controls -/

/-- A program finder WITHOUT minimality is computable: `x ↦ encode (const x)`.
So the first conjunct of the finder theorems is satisfiable by a computable `g`. -/
theorem computable_finder_exists :
    ∃ g : ℕ → ℕ, Computable g ∧ ∀ x, x ∈ eval (ofNat Code (g x)) 0 :=
  ⟨fun x => encode (Code.const x), Computable.encode.comp primrec_const.to_comp,
    fun x => by rw [ofNat_encode, eval_const]; exact Part.mem_some x⟩

/-- `Kc` sits below a computable function, yet is not computable. -/
theorem Kc_le_const (x : ℕ) : Kc x ≤ encode (Code.const x) :=
  Kc_le_of_mem (by rw [eval_const]; exact Part.mem_some x)

/-- Negative control on the wrapper: a constant built from `Kc` IS computable. -/
theorem const_control : Computable (fun _ : ℕ => Kc 0) := Computable.const _

/-! ## S3. Tightness of `no_computable_unbounded_lower_bound`: any two hypotheses are jointly
satisfiable, so none of the three can be dropped. -/

theorem tight_drop_unbounded : ∃ L : ℕ → ℕ, Computable L ∧ ∀ x, L x ≤ Kc x :=
  ⟨fun _ => 0, Computable.const 0, fun _ => Nat.zero_le _⟩

theorem tight_drop_computable : ∃ L : ℕ → ℕ, (∀ x, L x ≤ Kc x) ∧ ∀ b, ∃ x, b < L x :=
  ⟨Kc, fun _ => le_rfl, exists_Kc_gt⟩

theorem tight_drop_le : ∃ L : ℕ → ℕ, Computable L ∧ ∀ b, ∃ x, b < L x :=
  ⟨id, Computable.id, fun b => ⟨b + 1, Nat.lt_succ_self b⟩⟩

/-! ## S4. Degenerate values of the bridged in-tree K: it is 0 off the unary image -/

theorem codeInterp_range (p : ℕ) (s : List UInt8) (h : codeInterp.eval p = some s) :
    ∃ n, s = dataOf n := by
  unfold codeInterp at h
  simp only at h
  by_cases hd : (eval (ofNat Code p) 0).Dom
  · rw [dif_pos hd] at h; exact ⟨_, (Option.some.inj h).symm⟩
  · rw [dif_neg hd] at h; exact absurd h (by simp)

/-- Any byte string that is not all-zero has in-tree complexity 0 at `codeInterp`
(the junk `else` branch of `kolmogorovComplexity`). -/
theorem K_codeInterp_off_image (s : List UInt8) (hs : ∀ n, s ≠ dataOf n) :
    kolmogorovComplexity codeInterp s = 0 := by
  have hneg : ¬ ∃ p, codeInterp.eval p = some s := by
    rintro ⟨p, hp⟩
    obtain ⟨n, hn⟩ := codeInterp_range p s hp
    exact hs n hn
  unfold kolmogorovComplexity
  rw [dif_neg hneg]

theorem K_codeInterp_one : kolmogorovComplexity codeInterp [1] = 0 := by
  apply K_codeInterp_off_image
  intro n h
  cases n with
  | zero => simp [dataOf] at h
  | succ n => simp [dataOf, List.replicate_succ] at h

/-- Collision: the string `[1]` and the empty string get the same in-tree complexity. -/
theorem K_codeInterp_collision :
    kolmogorovComplexity codeInterp [1] = kolmogorovComplexity codeInterp (dataOf 0) := by
  rw [K_codeInterp_one, kolmogorovComplexity_codeInterp, Kc_zero]

/-! ## S5. Degenerate model: the in-tree `UniversalInterpreter` carries no universality,
so "K_U is not computable" is FALSE for a general in-tree `U`. -/

/-- The "print your own index in unary" interpreter. -/
def idInterp : UniversalInterpreter where
  eval := fun p => some (dataOf p)

theorem K_idInterp (x : ℕ) : kolmogorovComplexity idInterp (dataOf x) = x := by
  have hex : ∃ p, idInterp.eval p = some (dataOf x) := ⟨x, rfl⟩
  unfold kolmogorovComplexity
  rw [dif_pos hex]
  have hspec : idInterp.eval (Nat.find hex) = some (dataOf x) := Nat.find_spec hex
  exact dataOf_injective (Option.some.inj hspec)

/-- The mutant "for every in-tree interpreter, K is not computable" is refuted. -/
theorem K_idInterp_computable :
    Computable (fun x : ℕ => kolmogorovComplexity idInterp (dataOf x)) :=
  Computable.id.of_eq (fun x => (K_idInterp x).symm)

theorem general_interpreter_mutant_false :
    ¬ ∀ U : UniversalInterpreter,
        ¬ Computable (fun x : ℕ => kolmogorovComplexity U (dataOf x)) :=
  fun h => h idInterp K_idInterp_computable

/-! ## S6. STRONGER (repair of the "one concrete machine" caveat): every in-tree interpreter
that computably simulates the `Code` machine, under ANY injective data coding, has
uncomputable K.  `codeInterp` with `dataOf` is the instance `s = id`. -/

theorem K_not_computable_of_simulates (U : UniversalInterpreter)
    (d : ℕ → List UInt8) (hd : Function.Injective d)
    (s : ℕ → ℕ) (hs : Computable s)
    (hsim : ∀ e x, x ∈ eval (ofNat Code e) 0 → U.eval (s e) = some (d x)) :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity U (d x)) := by
  intro hK
  have hex : ∀ x, ∃ p, U.eval p = some (d x) := fun x => ⟨s (Kc x), hsim _ _ (Kc_spec x)⟩
  have hκspec : ∀ x, U.eval (kolmogorovComplexity U (d x)) = some (d x) := by
    intro x
    unfold kolmogorovComplexity
    rw [dif_pos (hex x)]
    exact Nat.find_spec (hex x)
  have hκle : ∀ x p, U.eval p = some (d x) → kolmogorovComplexity U (d x) ≤ p := by
    intro x p hp
    unfold kolmogorovComplexity
    rw [dif_pos (hex x)]
    exact Nat.find_min' (hex x) hp
  have hκinj : Function.Injective (fun x : ℕ => kolmogorovComplexity U (d x)) := by
    intro x y hxy
    have hx := hκspec x
    have hy := hκspec y
    simp only at hxy
    rw [hxy] at hx
    exact hd (Option.some.inj (hx.symm.trans hy))
  have hκunb : ∀ b, ∃ x, b < kolmogorovComplexity U (d x) := by
    intro b
    by_contra hcon
    push Not at hcon
    have hmaps : ∀ x ∈ Finset.range (b + 2),
        (fun x : ℕ => kolmogorovComplexity U (d x)) x ∈ Finset.range (b + 1) :=
      fun x _ => Finset.mem_range.mpr (Nat.lt_succ_of_le (hcon x))
    obtain ⟨x, _, y, _, hne, hxy⟩ :=
      Finset.exists_ne_map_eq_of_card_lt_of_maps_to
        (by simp : (Finset.range (b + 1)).card < (Finset.range (b + 2)).card) hmaps
    exact hne (hκinj hxy)
  let f : Code → ℕ →. ℕ := fun c _ =>
    Nat.rfind (fun x => Part.some (decide (s (encode c) < kolmogorovComplexity U (d x))))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) =>
      decide (s (encode a.1) < kolmogorovComplexity U (d x))) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => s (encode p.1.1)) :=
      hs.comp (Computable.encode.comp (Computable.fst.comp Computable.fst))
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => kolmogorovComplexity U (d p.2)) :=
      hK.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f :=
    Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (s (encode a.1) < kolmogorovComplexity U (d x))) : Part Bool))
      hdec.partrec₂
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := hκunb (s (encode c))
  have hdom : (f c 0).Dom := by
    show (Nat.rfind _).Dom
    rw [Nat.rfind_dom]
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  have hymem : (f c 0).get hdom ∈ f c 0 := Part.get_mem hdom
  have hspec : s (encode c) < kolmogorovComplexity U (d ((f c 0).get hdom)) := by
    have := Nat.rfind_spec hymem
    simpa using this
  have hprint : (f c 0).get hdom ∈ eval (ofNat Code (encode c)) 0 := by
    rw [ofNat_encode, hc]; exact hymem
  have hle := hκle _ _ (hsim _ _ hprint)
  omega

/-- The candidate's bridge theorem is the instance `U = codeInterp`, `d = dataOf`, `s = id`. -/
theorem bridge_is_instance :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity codeInterp (dataOf x)) :=
  K_not_computable_of_simulates codeInterp dataOf dataOf_injective id Computable.id
    (fun e x h => (codeInterp_eval_iff e x).mpr h)

/-- Byte-string level: under ANY `Primcodable (List UInt8)` structure that makes the unary
coding computable, the in-tree K at `codeInterp` is not computable as a function of the
byte string. -/
theorem K_bytes_not_computable [Primcodable (List UInt8)] (hd : Computable dataOf) :
    ¬ Computable (kolmogorovComplexity codeInterp) := fun h =>
  kolmogorovComplexity_codeInterp_not_computable (h.comp hd)

/-! ## S7. STRONGER finder theorem: the factor 2 generalises to ANY computable slack -/

/-- Running maximum of `t` on `[0, n]`. -/
def runMax (t : ℕ → ℕ) (n : ℕ) : ℕ :=
  Nat.rec (motive := fun _ => ℕ) (t 0) (fun y IH => max IH (t (y + 1))) n

theorem runMax_ge (t : ℕ → ℕ) : ∀ b n, n ≤ b → t n ≤ runMax t b := by
  intro b
  induction b with
  | zero =>
    intro n hn
    have h0 : n = 0 := by omega
    subst h0
    exact le_rfl
  | succ b ih =>
    intro n hn
    show t n ≤ max (runMax t b) (t (b + 1))
    rcases Nat.lt_or_ge n (b + 1) with h | h
    · exact le_trans (ih n (by omega)) (le_max_left _ _)
    · have h1 : n = b + 1 := by omega
      subst h1
      exact le_max_right _ _

theorem runMax_computable {t : ℕ → ℕ} (ht : Computable t) : Computable (runMax t) := by
  have hh : Computable₂ (fun (_ : ℕ) (p : ℕ × ℕ) => max p.2 (t (p.1 + 1))) := by
    have h1 : Computable (fun q : ℕ × (ℕ × ℕ) => q.2.2) := Computable.snd.comp Computable.snd
    have h2 : Computable (fun q : ℕ × (ℕ × ℕ) => t (q.2.1 + 1)) :=
      ht.comp (Computable.succ.comp (Computable.fst.comp Computable.snd))
    exact Primrec.nat_max.to_comp.comp h1 h2
  exact (Computable.nat_rec Computable.id (Computable.const (t 0)) hh).of_eq (fun n => rfl)

/-- **No computable finder within any computable slack.** For every computable `t`, no
computable `g` returns for every `x` a program for `x` of index at most `t (Kc x)`.
(`t n = 2 * n + 1` is the prober's `no_computable_near_shortest_program`.) -/
theorem no_computable_finder_within_computable_slack (t : ℕ → ℕ) (ht : Computable t) :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ t (Kc x) := by
  rintro ⟨g, hg, hspec⟩
  have hginj : Function.Injective g := by
    intro x y hxy
    have hx := (hspec x).1
    have hy := (hspec y).1
    rw [hxy] at hx
    exact Part.mem_unique hx hy
  have hgunb : ∀ b, ∃ x, b < g x := by
    intro b
    by_contra hcon
    push Not at hcon
    have hmaps : ∀ x ∈ Finset.range (b + 2), g x ∈ Finset.range (b + 1) :=
      fun x _ => Finset.mem_range.mpr (Nat.lt_succ_of_le (hcon x))
    obtain ⟨x, _, y, _, hne, hxy⟩ :=
      Finset.exists_ne_map_eq_of_card_lt_of_maps_to
        (by simp : (Finset.range (b + 1)).card < (Finset.range (b + 2)).card) hmaps
    exact hne (hginj hxy)
  have hT := runMax_computable ht
  let f : Code → ℕ →. ℕ := fun c _ =>
    Nat.rfind (fun x => Part.some (decide (runMax t (encode c) < g x)))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) =>
      decide (runMax t (encode a.1) < g x)) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => runMax t (encode p.1.1)) :=
      hT.comp (Computable.encode.comp (Computable.fst.comp Computable.fst))
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => g p.2) := hg.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f :=
    Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (runMax t (encode a.1) < g x)) : Part Bool)) hdec.partrec₂
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := hgunb (runMax t (encode c))
  have hdom : (f c 0).Dom := by
    show (Nat.rfind _).Dom
    rw [Nat.rfind_dom]
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  have hymem : (f c 0).get hdom ∈ f c 0 := Part.get_mem hdom
  have hsp : runMax t (encode c) < g ((f c 0).get hdom) := by
    have := Nat.rfind_spec hymem
    simpa using this
  have hle : Kc ((f c 0).get hdom) ≤ encode c := Kc_le_of_mem (by rw [hc]; exact hymem)
  have h3 := (hspec ((f c 0).get hdom)).2
  have h4 := runMax_ge t (encode c) (Kc ((f c 0).get hdom)) hle
  omega

/-- The prober's factor-two theorem is the instance `t n = 2 * n + 1`. -/
theorem factor_two_is_instance :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ 2 * Kc x + 1 :=
  no_computable_finder_within_computable_slack (fun n => 2 * n + 1)
    ((Primrec.nat_add.comp (Primrec.nat_mul.comp (Primrec.const 2) Primrec.id)
      (Primrec.const 1)).to_comp.of_eq (fun _ => rfl))

/-- **Additive-constant form in BITS** (the natural Kolmogorov form): for every constant `k`,
no computable finder returns a program within `k` bits of the shortest. -/
theorem no_computable_finder_within_additive_bits (k : ℕ) :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) + k := by
  rintro ⟨g, hg, hspec⟩
  refine no_computable_finder_within_computable_slack (fun n => 2 ^ (k + 1) * (n + 1))
    ((Primrec.nat_mul.comp (Primrec.const (2 ^ (k + 1))) Primrec.succ).to_comp.of_eq
      (fun _ => rfl)) ⟨g, hg, fun x => ⟨(hspec x).1, ?_⟩⟩
  have h := (hspec x).2
  unfold bitLen at h
  -- g x + 1 < 2 ^ (log (g x + 1) + 1) ≤ 2 ^ (log (Kc x + 1) + k + 1) ≤ 2^(k+1) * (Kc x + 1)
  have h1 : g x + 1 < 2 ^ (Nat.log 2 (g x + 1) + 1) :=
    Nat.lt_pow_succ_log_self (by omega) _
  have h2 : 2 ^ (Nat.log 2 (g x + 1) + 1) ≤ 2 ^ (Nat.log 2 (Kc x + 1) + k + 1) :=
    Nat.pow_le_pow_right (by omega) (by omega)
  have h3 : 2 ^ Nat.log 2 (Kc x + 1) ≤ Kc x + 1 := Nat.pow_log_le_self 2 (by omega)
  have h4 : 2 ^ (Nat.log 2 (Kc x + 1) + k + 1) = 2 ^ (k + 1) * 2 ^ Nat.log 2 (Kc x + 1) := by
    rw [add_assoc, pow_add, mul_comm]
  have h5 : 2 ^ (k + 1) * 2 ^ Nat.log 2 (Kc x + 1) ≤ 2 ^ (k + 1) * (Kc x + 1) :=
    Nat.mul_le_mul_left _ h3
  show g x ≤ 2 ^ (k + 1) * (Kc x + 1)
  omega

end SchmidhuberScope.C01

#print axioms SchmidhuberScope.C01.Kc_no_code
#print axioms SchmidhuberScope.C01.computable_iff_code
#print axioms SchmidhuberScope.C01.computable_finder_exists
#print axioms SchmidhuberScope.C01.Kc_le_const
#print axioms SchmidhuberScope.C01.tight_drop_unbounded
#print axioms SchmidhuberScope.C01.tight_drop_computable
#print axioms SchmidhuberScope.C01.tight_drop_le
#print axioms SchmidhuberScope.C01.K_codeInterp_off_image
#print axioms SchmidhuberScope.C01.K_codeInterp_one
#print axioms SchmidhuberScope.C01.K_codeInterp_collision
#print axioms SchmidhuberScope.C01.K_idInterp_computable
#print axioms SchmidhuberScope.C01.general_interpreter_mutant_false
#print axioms SchmidhuberScope.C01.K_not_computable_of_simulates
#print axioms SchmidhuberScope.C01.bridge_is_instance
#print axioms SchmidhuberScope.C01.K_bytes_not_computable
#print axioms SchmidhuberScope.C01.no_computable_finder_within_computable_slack
#print axioms SchmidhuberScope.C01.factor_two_is_instance
#print axioms SchmidhuberScope.C01.no_computable_finder_within_additive_bits

-- Growth of the obvious upper-bound program `Code.const n` (index, then bit length).
#eval (List.range 7).map (fun n => Encodable.encode (Nat.Partrec.Code.const n))
#eval (List.range 9).map (fun n => Nat.log 2 (Encodable.encode (Nat.Partrec.Code.const n) + 1))
