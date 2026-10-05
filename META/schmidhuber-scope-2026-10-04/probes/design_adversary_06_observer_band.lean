import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Paper S3.8: "any objective theory of what is good art must take the subjective observer
as a parameter".

A9. For two observers that simulate each other with overheads c₁₂, c₂₁, the ORDER of
description lengths is observer-free whenever the gap exceeds c₁₂ + c₂₁; inside the band
a reversal exists. In-tree `kolmogorovComplexity` is a program INDEX, not a bit length. -/

namespace SchmidhuberScope.Adversary

open PhysProof

/-- Outside the invariance band the description-length order does not depend on the
    observer. -/
theorem order_observer_free_outside_band (U₁ U₂ : UniversalInterpreter) (c₁₂ c₂₁ : ℕ)
    (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁)
    (x y : List UInt8) (hx : ∃ p, U₁.eval p = some x) (hy : ∃ p, U₂.eval p = some y)
    (hgap : kolmogorovComplexity U₁ x + c₁₂ + c₂₁ < kolmogorovComplexity U₁ y) :
    kolmogorovComplexity U₂ x < kolmogorovComplexity U₂ y := by
  have hxle := kolmogorov_simulate_le U₂ U₁ c₂₁ h₂₁ x hx
  have hyle := kolmogorov_simulate_le U₁ U₂ c₁₂ h₁₂ y hy
  omega

/-- Helper: K is the least producing index. -/
theorem K_eq_of_least (U : UniversalInterpreter) (x : List UInt8) (n : ℕ)
    (h : U.eval n = some x) (hmin : ∀ m < n, U.eval m ≠ some x) :
    kolmogorovComplexity U x = n := by
  classical
  unfold kolmogorovComplexity
  rw [dif_pos ⟨n, h⟩]
  exact (Nat.find_eq_iff _).mpr ⟨h, hmin⟩

/-- Observer 1: program 0 prints `[0]`, program 1 prints `[1]`, program 5 prints `[2]`. -/
def obsA : UniversalInterpreter where
  eval := fun p => if p = 0 then some [0] else if p = 1 then some [1]
    else if p = 5 then some [2] else none

/-- Observer 2: the two short programs are swapped. -/
def obsB : UniversalInterpreter where
  eval := fun p => if p = 0 then some [1] else if p = 1 then some [0]
    else if p = 5 then some [2] else none

theorem obsA_sim_obsB : CanSimulate obsA obsB 1 := by
  intro p x hp
  simp only [obsB] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [obsA], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [obsA], by omega⟩
    · by_cases h5 : p = 5
      · subst h5; simp at hp; subst hp; exact ⟨5, by simp [obsA], by omega⟩
      · simp [h0, h1, h5] at hp

theorem obsB_sim_obsA : CanSimulate obsB obsA 1 := by
  intro p x hp
  simp only [obsA] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [obsB], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [obsB], by omega⟩
    · by_cases h5 : p = 5
      · subst h5; simp at hp; subst hp; exact ⟨5, by simp [obsB], by omega⟩
      · simp [h0, h1, h5] at hp

theorem K_obsA_zero : kolmogorovComplexity obsA [0] = 0 :=
  K_eq_of_least obsA [0] 0 (by simp [obsA]) (by intro m hm; omega)

theorem K_obsA_one : kolmogorovComplexity obsA [1] = 1 :=
  K_eq_of_least obsA [1] 1 (by simp [obsA]) (by
    intro m hm
    have : m = 0 := by omega
    subst this; simp [obsA])

theorem K_obsB_zero : kolmogorovComplexity obsB [0] = 1 :=
  K_eq_of_least obsB [0] 1 (by simp [obsB]) (by
    intro m hm
    have : m = 0 := by omega
    subst this; simp [obsB])

theorem K_obsB_one : kolmogorovComplexity obsB [1] = 0 :=
  K_eq_of_least obsB [1] 0 (by simp [obsB]) (by intro m hm; omega)

theorem K_obsA_two : kolmogorovComplexity obsA [2] = 5 :=
  K_eq_of_least obsA [2] 5 (by simp [obsA]) (by
    intro m hm
    interval_cases m <;> simp [obsA])

/-- **Inside the band the order reverses**: two mutually simulating observers (overhead 1
    each way) rank `[0]` and `[1]` oppositely. -/
theorem order_reverses_inside_band :
    CanSimulate obsA obsB 1 ∧ CanSimulate obsB obsA 1
      ∧ kolmogorovComplexity obsA [0] < kolmogorovComplexity obsA [1]
      ∧ kolmogorovComplexity obsB [1] < kolmogorovComplexity obsB [0] := by
  refine ⟨obsA_sim_obsB, obsB_sim_obsA, ?_, ?_⟩
  · rw [K_obsA_zero, K_obsA_one]; omega
  · rw [K_obsB_zero, K_obsB_one]; omega

/-- **Non-vacuity of the outside-band theorem** on the same pair: `[1]` vs `[2]`. -/
theorem order_agrees_outside_band_witness :
    kolmogorovComplexity obsB [1] < kolmogorovComplexity obsB [2] :=
  order_observer_free_outside_band obsA obsB 1 1 obsA_sim_obsB obsB_sim_obsA [1] [2]
    ⟨1, by simp [obsA]⟩ ⟨5, by simp [obsB]⟩ (by rw [K_obsA_one, K_obsA_two]; omega)

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.order_observer_free_outside_band
#print axioms SchmidhuberScope.Adversary.order_reverses_inside_band
#print axioms SchmidhuberScope.Adversary.order_agrees_outside_band_witness
