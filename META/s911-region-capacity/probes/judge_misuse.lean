/-
JUDGE probe 2 (honesty lens): the latent escape surface of a STATE-INDEPENDENT energy.

Route C's `branchEnergy := (Σ ω)/2` hardcodes occupation ½. Applied to the
Shannon-pinned broadcast casBroadcastSetupH N p for ANY nondegenerate p —
including the dilute p = (1 − e^{-20}, e^{-20}) where Route A's a2 proves the
conclusion FALSE at the ACTUAL record energy p₁·Σω — the objectivity theorem
"fires" with every premise discharged. The E is then not the energy of the
state the setup describes: a choose-E escape reachable by reuse, not by the
headline. Fix: parametrize by p.prob 1 (Route A's recordEnergy + a5 trace).
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism
namespace JudgeMisuse

open InformationTheory
open scoped BigOperators

/-- Route C's energy, restated: occupation ½ hardcoded, no state parameter. -/
noncomputable def branchEnergyC {N : ℕ} (ω : Fin N → ℝ) : ℝ := (∑ j, ω j) / 2

/-- Fires for EVERY nondegenerate p with the state-independent energy. -/
theorem misuse_fires_for_any_p (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (ω : Fin N → ℝ)
    (hf : ∀ k, Real.pi / (2 * R) ≤ ω k) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (branchEnergyC ω) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH ?hAL ?hcap ?hne R (branchEnergyC ω) ?hBek
  case hAL =>
    intro F
    change H p - (if F = ∅ then (0 : ℝ) else H p) ≤ H p
    split <;> linarith
  case hcap =>
    intro F
    change (if F = ∅ then (0 : ℝ) else H p) ≤ (F.card : ℝ) * H p
    by_cases hFe : F = ∅
    · subst hFe; rw [if_pos rfl]; exact mul_nonneg (Nat.cast_nonneg _) hH.le
    · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [if_neg hFe]; nlinarith
  case hne =>
    refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
    rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
    change H p ≥ (1 - δ) * H p
    nlinarith
  case hBek =>
    have hHl : H p ≤ Real.log 2 := by
      have := H_le_log_card p
      simpa using this
    have hsum : (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, ω k := by
      have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hf k)
      simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
    unfold bekensteinBound branchEnergyC
    have key : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R)) / 2) =
        Real.pi ^ 2 / 2 * N := by field_simp
    have hmono : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R)) / 2) ≤
        2 * Real.pi * R * ((∑ k, ω k) / 2) := by
      apply mul_le_mul_of_nonneg_left _ (by positivity); linarith
    have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
    have hpi : (3 : ℝ) < Real.pi := Real.pi_gt_three
    have hN0 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
    have hc : H p ≤ Real.pi ^ 2 / 2 := by nlinarith
    have := mul_le_mul_of_nonneg_left hc hN0
    nlinarith

/-- The dilute record of Route A's a2, restated. -/
noncomputable def diluteDist (t : ℝ) (ht : 0 ≤ t) : FinDist (Fin 2) where
  prob := ![1 - Real.exp (-t), Real.exp (-t)]
  nonneg := by
    intro i
    fin_cases i
    · simp only [Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, sub_nonneg]
      exact Real.exp_le_one_iff.mpr (by linarith)
    · simp only [Fin.mk_one, Fin.isValue, Matrix.cons_val_one, Matrix.cons_val_fin_one]
      exact (Real.exp_pos _).le
  sum_one := by
    rw [Fin.sum_univ_two]; simp

theorem H_dilute_pos : 0 < H (diluteDist 20 (by norm_num)) := by
  unfold H
  rw [Fin.sum_univ_two]
  have h0 : 0 ≤ Real.negMulLog ((diluteDist 20 (by norm_num)).prob 0) :=
    Real.negMulLog_nonneg ((diluteDist 20 (by norm_num)).nonneg 0)
      ((diluteDist 20 (by norm_num)).prob_le_one 0)
  have h1 : Real.negMulLog ((diluteDist 20 (by norm_num)).prob 1) = 20 * Real.exp (-20) := by
    show Real.negMulLog (Real.exp (-20)) = _
    unfold Real.negMulLog; rw [Real.log_exp]; ring
  rw [h1]
  have := Real.exp_pos (-20 : ℝ)
  linarith

/-- Concrete misuse: the dilute record, whose conclusion is FALSE at its actual
energy e^{-20}·Σω (Route A a2 `dilute_breaks_objectivity`), "satisfies" the
objectivity bound with Route C's state-independent energy. -/
example (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH N (diluteDist 20 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 20 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R (branchEnergyC (fun _ : Fin N => Real.pi / (2 * R))) :=
  misuse_fires_for_any_p N hN _ H_dilute_pos 0 le_rfl (by norm_num) R hR _ (fun _ => le_rfl)

#print axioms misuse_fires_for_any_p

end JudgeMisuse
end QuantumDarwinism
end PhysProof
