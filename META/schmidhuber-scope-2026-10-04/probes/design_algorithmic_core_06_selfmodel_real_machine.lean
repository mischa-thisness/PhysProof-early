/-
Scoping file (designer, lens algorithmic_core, 2026-10-04). NOT part of the build.

Preamble (Kc and basic lemmas) copied from design_algorithmic_core_01.
New here (paper S3.2, "it will profit from creating some sort of internal 'symbol' or code
representing itself"): UNCONDITIONAL post-processing bound on the real machine.  If the full
history is a computable function `g` of the observations (the agent's own actions are computed
from what it has seen), its shortest program is at most the code of `g` composed with the
shortest program of the observations.  The bound depends on the policy's code and on K(obs),
never on the length of the life.
-/
import Mathlib.Computability.Halting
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

/-- **Computable post-processing costs one composition.** -/
theorem Kc_computable_image_le (g : ℕ → ℕ) (hg : Computable g) :
    ∃ cg : Code, ∀ x : ℕ, Kc (g x) ≤ 2 * (2 * Nat.pair (encode cg) (Kc x) + 1) + 4 := by
  obtain ⟨cg, hcg⟩ := exists_code.1 (Partrec.nat_iff.1 hg.partrec)
  refine ⟨cg, fun x => ?_⟩
  have hmem : g x ∈ eval (Code.comp cg (ofNat Code (Kc x))) 0 := by
    show g x ∈ (eval (ofNat Code (Kc x)) 0 >>= eval cg)
    rw [Part.bind_eq_bind, Part.mem_bind_iff]
    exact ⟨x, Kc_spec x, by rw [hcg]; exact Part.mem_some _⟩
  have hle := Kc_le_of_mem hmem
  have henc : encode (Code.comp cg (ofNat Code (Kc x)))
      = 2 * (2 * Nat.pair (encode cg) (Kc x) + 1) + 4 := by
    show encodeCode (Code.comp cg (ofNat Code (Kc x))) = _
    simp only [encodeCode]
    have h1 : encodeCode (ofNat Code (Kc x)) = Kc x := encode_ofNat (α := Code) (Kc x)
    have h2 : encodeCode cg = encode cg := rfl
    rw [h1, h2]
  omega

/-- Non-degeneracy of the bound: the pairing is the only growth, and it is quadratic in the index
(a factor 2 in bits).  This is a property of Mathlib's `encodeCode`, not of computation. -/
theorem pair_le_sq (a b : ℕ) : Nat.pair a b < (max a b + 1) ^ 2 := by
  have := Nat.pair_lt_max_add_one_sq a b
  exact this

end SchmidhuberScope.AlgoCore

#print axioms SchmidhuberScope.AlgoCore.Kc_computable_image_le
