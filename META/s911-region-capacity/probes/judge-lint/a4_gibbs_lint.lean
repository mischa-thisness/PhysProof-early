import PhysProof.Linter
/-
Route A probe 4 — the repair that holds in EVERY occupation regime.
Gibbs' inequality against the thermal state of each mode at inverse
temperature β = 2πR (the in-house `gibbs_inequality`, CrossEntropyKL.lean)
gives, per two-level fragment, H(p) ≤ 2πR·ω·p₁ + log(1 + e^{-2πRω}); the
confinement premise makes the additive term ≤ log(1 + e^{-π²}) < e^{-π²}.
Hence hBek holds up to an exponentially small, R-independent correction
for EVERY record distribution p, and the objectivity bound follows in
corrected form on casBroadcastSetupH N p.
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators
open InformationTheory

def DirichletConfined {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop :=
  ∀ k, Real.pi / (2 * R) ≤ ω k

noncomputable def recordEnergy {N : ℕ} (q : ℝ) (ω : Fin N → ℝ) : ℝ :=
  q * ∑ k, ω k

/-- Thermal (Gibbs) distribution of a two-level mode at βω = x. -/
noncomputable def gibbsTwo (x : ℝ) : FinDist (Fin 2) where
  prob := ![1 / (1 + Real.exp (-x)), Real.exp (-x) / (1 + Real.exp (-x))]
  nonneg := by
    intro i; fin_cases i <;> simp <;> positivity
  sum_one := by
    rw [Fin.sum_univ_two]
    have h : (0 : ℝ) < 1 + Real.exp (-x) := by positivity
    simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]
    field_simp

theorem crossEntropy_gibbsTwo (p : FinDist (Fin 2)) (x : ℝ) :
    crossEntropy p (gibbsTwo x) = p.prob 1 * x + Real.log (1 + Real.exp (-x)) := by
  have hZ : (0 : ℝ) < 1 + Real.exp (-x) := by positivity
  have hs : p.prob 0 + p.prob 1 = 1 := by rw [← Fin.sum_univ_two]; exact p.sum_one
  unfold crossEntropy
  rw [Fin.sum_univ_two]
  change -(p.prob 0 * Real.log (1 / (1 + Real.exp (-x))) +
      p.prob 1 * Real.log (Real.exp (-x) / (1 + Real.exp (-x)))) = _
  rw [Real.log_div (by norm_num) hZ.ne', Real.log_div (Real.exp_pos _).ne' hZ.ne',
    Real.log_one, Real.log_exp]
  have : p.prob 0 = 1 - p.prob 1 := by linarith
  rw [this]; ring

/-- **Binary Gibbs bound**: H(p) ≤ x·p₁ + log(1 + e^{-x}). -/
theorem H_le_gibbs (p : FinDist (Fin 2)) (x : ℝ) :
    H p ≤ p.prob 1 * x + Real.log (1 + Real.exp (-x)) := by
  rw [← crossEntropy_gibbsTwo]
  apply gibbs_inequality
  intro i; fin_cases i <;> simp [gibbsTwo] <;> positivity

/-- **hBek, corrected, for EVERY occupation**: N·H(p) ≤ 2πR·E + N·log(1+e^{-π²}). -/
theorem hBek_gibbs_corrected {N : ℕ} (R : ℝ) (hR : 0 < R)
    (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) (p : FinDist (Fin 2)) :
    (N : ℝ) * H p ≤ bekensteinBound R (recordEnergy (p.prob 1) ω) +
      (N : ℝ) * Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
  have hp1 : 0 ≤ p.prob 1 := p.nonneg 1
  have hk : ∀ k, H p ≤ p.prob 1 * (2 * Real.pi * R * ω k) +
      Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
    intro k
    refine (H_le_gibbs p (2 * Real.pi * R * ω k)).trans ?_
    have hx : Real.pi ^ 2 ≤ 2 * Real.pi * R * ω k := by
      have h := hconf k
      have : 2 * Real.pi * R * (Real.pi / (2 * R)) = Real.pi ^ 2 := by field_simp
      rw [← this]
      exact mul_le_mul_of_nonneg_left h (by positivity)
    have hlog : Real.log (1 + Real.exp (-(2 * Real.pi * R * ω k))) ≤
        Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
      apply Real.log_le_log (by positivity)
      have := Real.exp_le_exp.mpr (neg_le_neg hx)
      linarith
    linarith
  have hsum := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hk k)
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_add_distrib] at hsum
  unfold bekensteinBound recordEnergy
  have : ∑ k, p.prob 1 * (2 * Real.pi * R * ω k) = 2 * Real.pi * R * (p.prob 1 * ∑ k, ω k) := by
    rw [← Finset.mul_sum, ← Finset.mul_sum]; ring
  rw [this] at hsum
  linarith

/-- The correction is exponentially small: log(1+e^{-π²}) ≤ e^{-π²}. -/
theorem gibbs_correction_small :
    Real.log (1 + Real.exp (-(Real.pi ^ 2))) ≤ Real.exp (-(Real.pi ^ 2)) := by
  have h := Real.log_le_sub_one_of_pos (by positivity : (0:ℝ) < 1 + Real.exp (-(Real.pi ^ 2)))
  linarith

/-- **Objectivity bound, Gibbs-corrected, for EVERY record distribution p**
on the Shannon-pinned broadcast (hsys = nondegeneracy of p). -/
theorem casBroadcastH_objectivity_corrected (N : ℕ) (hN : 1 ≤ N)
    (p : FinDist (Fin 2)) (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (R : ℝ) (hR : 0 < R) (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * (bekensteinBound R (recordEnergy (p.prob 1) ω) +
        (N : ℝ) * Real.log (1 + Real.exp (-(Real.pi ^ 2)))) := by
  have hcapf := redundancy_le_of_capacity (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH ?hAL ?hcap ?hne
  · have := hBek_gibbs_corrected R hR ω hconf p
    linarith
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

#print axioms hBek_gibbs_corrected
#print axioms casBroadcastH_objectivity_corrected
#print axioms gibbs_correction_small

end QuantumDarwinism
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
