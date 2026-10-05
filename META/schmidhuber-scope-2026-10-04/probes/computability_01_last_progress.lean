/-
Scoping file (computability map reader, 2026-10-04). NOT part of the build.
Claim compiled: no computable procedure bounds the time of the last
compression progress, by reduction to ComputablePred.halting_problem
(the same Mathlib lemma VerificationAsymmetry.certificate_search_uncomputable wraps).
-/
import PhysProof.Foundations.Interpretability.VerificationAsymmetry

set_option autoImplicit false

namespace SchmidhuberScope

open Nat.Partrec (Code)
open Nat.Partrec.Code

/-- Toy code length of a fixed one-bit-regular history under the compressor
    "search for a halting certificate of `c` on input 0 with fuel `t`":
    1 bit while no certificate is found, 0 bits once one is. -/
def descentLen (c : Code) (t : ℕ) : ℕ := if (evaln t c 0).isSome then 0 else 1

/-- The family is uniformly computable in (code, time). -/
theorem descentLen_computable : Computable₂ descentLen := by
  have h1 : Computable (fun p : Code × ℕ => evaln p.2 p.1 0) :=
    PhysProof.Interpretability.certificate_check_computable.comp
      ((Computable.snd.pair Computable.fst).pair (Computable.const 0))
  have h2 : Computable (fun p : Code × ℕ => (evaln p.2 p.1 0).isSome) :=
    Primrec.option_isSome.to_comp.comp h1
  exact (Computable.cond h2 (Computable.const 0) (Computable.const 1)).of_eq
    (fun p => by unfold descentLen; cases (evaln p.2 p.1 0).isSome <;> rfl)

/-- Code length never increases as the compressor is given more time. -/
theorem descentLen_antitone (c : Code) : Antitone (descentLen c) := by
  intro s t hst
  unfold descentLen
  by_cases hs : (evaln s c 0).isSome
  · obtain ⟨x, hx⟩ := Option.isSome_iff_exists.mp hs
    have ht : (evaln t c 0).isSome := Option.isSome_iff_exists.mpr ⟨x, evaln_mono hst hx⟩
    simp [hs, ht]
  · simp only [hs]
    split <;> simp

/-- Progress ever happens iff the code halts. -/
theorem descent_iff_halts (c : Code) :
    (∃ t, descentLen c t = 0) ↔ (eval c 0).Dom := by
  rw [PhysProof.Interpretability.certificate_iff_halts]
  constructor
  · rintro ⟨t, ht⟩
    unfold descentLen at ht
    by_cases h : (evaln t c 0).isSome
    · obtain ⟨x, hx⟩ := Option.isSome_iff_exists.mp h
      exact ⟨t, x, hx⟩
    · simp [h] at ht
  · rintro ⟨k, x, hx⟩
    exact ⟨k, by unfold descentLen; simp [Option.isSome_iff_exists.mpr ⟨x, hx⟩]⟩

/-- **No computable bound on the time of the last compression progress.**
    There is no computable `B` such that, for every member `c` of this
    uniformly computable family of antitone code-length sequences, the
    sequence is constant from time `B c` on. -/
theorem no_computable_last_progress_bound :
    ¬ ∃ B : Code → ℕ, Computable B ∧
        ∀ c t, B c ≤ t → descentLen c t = descentLen c (B c) := by
  rintro ⟨B, hB, hstab⟩
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr
    ⟨fun c => decide (descentLen c (B c) = 0), ?_, ?_⟩
  · have h : Computable (fun c : Code => descentLen c (B c)) :=
      descentLen_computable.comp Computable.id hB
    exact (Primrec.eq.decide.to_comp.comp h (Computable.const 0)).of_eq (fun _ => rfl)
  · funext c
    simp only [decide_eq_true_eq, eq_iff_iff]
    rw [← descent_iff_halts]
    constructor
    · rintro ⟨t, ht⟩
      rcases le_total (B c) t with h | h
      · rw [← hstab c t h]; exact ht
      · exact Nat.le_zero.mp (ht ▸ descentLen_antitone c h)
    · exact fun h => ⟨B c, h⟩

/-- Corollary: whether ANY future compression progress remains at time 0 is
    not a computable predicate of the compressor. -/
theorem remaining_progress_undecidable :
    ¬ ComputablePred (fun c : Code => ∃ t, descentLen c t < descentLen c 0) := by
  intro h
  apply ComputablePred.halting_problem 0
  refine h.of_eq (fun c => ?_)
  rw [← descent_iff_halts]
  have h0 : descentLen c 0 = 1 := by simp [descentLen, evaln]
  simp only [h0, Nat.lt_one_iff]

/-- Upper semicomputability is statable with Mathlib primitives alone. -/
def UpperSemicomputable {α : Type} [Primcodable α] (f : α → ℕ) : Prop :=
  ∃ g : α → ℕ → ℕ, Computable₂ g ∧ (∀ a, Antitone (g a)) ∧
    ∀ a, ∃ T, ∀ t, T ≤ t → g a t = f a

/-- The limit of `descentLen` is upper semicomputable but not computable. -/
noncomputable def descentLim (c : Code) : ℕ := open Classical in if (eval c 0).Dom then 0 else 1

theorem descentLim_upperSemicomputable : UpperSemicomputable descentLim := by
  refine ⟨descentLen, descentLen_computable, descentLen_antitone, fun c => ?_⟩
  unfold descentLim
  by_cases hd : (eval c 0).Dom
  · obtain ⟨T, hT⟩ := (descent_iff_halts c).mpr hd
    refine ⟨T, fun t ht => ?_⟩
    rw [if_pos hd]
    exact Nat.le_zero.mp (hT ▸ descentLen_antitone c ht)
  · refine ⟨0, fun t _ => ?_⟩
    rw [if_neg hd]
    have : ¬ ∃ t, descentLen c t = 0 := fun h => hd ((descent_iff_halts c).mp h)
    have ht : descentLen c t ≠ 0 := fun h => this ⟨t, h⟩
    unfold descentLen at ht ⊢
    split <;> simp_all

theorem descentLim_not_computable : ¬ Computable descentLim := by
  intro h
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr ⟨fun c => decide (descentLim c = 0), ?_, ?_⟩
  · exact (Primrec.eq.decide.to_comp.comp h (Computable.const 0)).of_eq (fun _ => rfl)
  · funext c
    simp only [decide_eq_true_eq, eq_iff_iff]
    unfold descentLim
    by_cases hd : (eval c 0).Dom <;> simp [hd]

end SchmidhuberScope

#print axioms SchmidhuberScope.no_computable_last_progress_bound
#print axioms SchmidhuberScope.remaining_progress_undecidable
#print axioms SchmidhuberScope.descentLim_upperSemicomputable
#print axioms SchmidhuberScope.descentLim_not_computable
