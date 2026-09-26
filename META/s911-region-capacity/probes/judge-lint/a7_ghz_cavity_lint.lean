import PhysProof.Linter
/-
Route A probe 7 — the PURE-state branching record (GHZ, N = 2) in a cavity:
objectivity_geometrically_bounded instantiated on broadcastQubitSetup with
E = mean occupation energy of the GHZ environment ((|000⟩+|111⟩)/√2 ⇒ each
environment marginal is I/2 ⇒ ⟨n_k⟩ = 1/2), R arbitrary, ω confined.
Also: the closed form with R_½ = 2 evaluated.
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators

def DirichletConfined {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop :=
  ∀ k, Real.pi / (2 * R) ≤ ω k

noncomputable def recordEnergy {N : ℕ} (q : ℝ) (ω : Fin N → ℝ) : ℝ :=
  q * ∑ k, ω k

theorem hBek_uniform_record {N : ℕ} (R : ℝ) (hR : 0 < R)
    (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound R (recordEnergy (1 / 2) ω) := by
  unfold bekensteinBound recordEnergy
  have hsum : (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, ω k := by
    have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hconf k)
    simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
  have key : 2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 / 2 * (N : ℝ) := by field_simp
  have h1 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have h3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hN : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have hmono : 2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (2 * R)))) ≤
      2 * Real.pi * R * (1 / 2 * ∑ k, ω k) := by
    apply mul_le_mul_of_nonneg_left _ (by positivity); linarith
  have hpi2 : Real.log 2 ≤ Real.pi ^ 2 / 2 := by nlinarith
  have := mul_le_mul_of_nonneg_left hpi2 hN
  linarith

theorem broadcastQubit_objectivity_in_cavity
    (R : ℝ) (hR : 0 < R) (ω : Fin 2 → ℝ) (hconf : DirichletConfined R ω) :
    redundancy broadcastQubitSetup (1/2) *
        ((1 - 1/2) * broadcastQubitSetup.system_entropy) ≤
      2 * bekensteinBound R (recordEnergy (1 / 2) ω) := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  refine objectivity_geometrically_bounded (by norm_num) broadcastQubitSetup (1/2)
    (by norm_num) hS (vonNeumannEntropy mixedQubit) hS ?_ ?_ ?_ R _ ?_
  · intro F
    show vonNeumannEntropy mixedQubit -
        (if F = ∅ then 0 else vonNeumannEntropy mixedQubit) ≤
        (if F = Finset.univ then 0 else vonNeumannEntropy mixedQubit)
    by_cases hFe : F = ∅
    · subst hFe
      rw [if_pos rfl, if_neg (by decide : ¬(∅ : Finset (Fin 2)) = Finset.univ)]
      linarith
    · by_cases hFu : F = Finset.univ
      · subst hFu
        rw [if_neg (by decide : ¬(Finset.univ : Finset (Fin 2)) = ∅), if_pos rfl]
        linarith
      · rw [if_neg hFe, if_neg hFu]; linarith
  · intro F
    show (if F = ∅ then 0 else vonNeumannEntropy mixedQubit) ≤
        (F.card : ℝ) * vonNeumannEntropy mixedQubit
    by_cases hFe : F = ∅
    · subst hFe; rw [if_pos rfl]
      exact mul_nonneg (Nat.cast_nonneg _) (vonNeumannEntropy_nonneg mixedQubit)
    · have hcardR : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [if_neg hFe]; nlinarith
  · exact ⟨{0}, broadcastQubit_singleton_meets_half 0⟩
  · rw [vonNeumannEntropy_mixedQubit]
    exact hBek_uniform_record R hR ω hconf

/-- Evaluated: R_½ = 2 and S = ln 2, so ln 2 ≤ 4πR·E, i.e. the GHZ record needs
only E ≥ ln2/(4πR) while confinement supplies E ≥ π/(2R). -/
theorem broadcastQubit_cavity_closed
    (R : ℝ) (hR : 0 < R) (ω : Fin 2 → ℝ) (hconf : DirichletConfined R ω) :
    Real.log 2 ≤ 2 * bekensteinBound R (recordEnergy (1 / 2) ω) := by
  have h := broadcastQubit_objectivity_in_cavity R hR ω hconf
  rw [broadcastQubit_redundancy, broadcastQubitSetup_system_entropy] at h
  linarith

#print axioms broadcastQubit_objectivity_in_cavity
#print axioms broadcastQubit_cavity_closed

end QuantumDarwinism
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
