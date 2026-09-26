import PhysProof.Linter
/-
Route A probe 2 — the witness CAN FAIL. Three kernel-checked failure regimes:
 (F1) unconfined modes (ℓ = 20R ≫ 2R): hBek AND the objectivity conclusion
      itself are FALSE on casBroadcastSetup N at δ = 0.
 (F2) dilute records (occupation q = e^{-20}, modes at the fundamental
      π/(2R), i.e. the premise holds with EQUALITY): hBek fails for EVERY
      admissible L, and the objectivity conclusion is FALSE on the
      Shannon-pinned broadcast casBroadcastSetupH N p at δ = 0.
 (F3) large degenerate fragments (species problem): ln d > π² at d = 3^10.
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators

def DirichletConfined {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop :=
  ∀ k, Real.pi / (2 * R) ≤ ω k

noncomputable def recordEnergy {N : ℕ} (q : ℝ) (ω : Fin N → ℝ) : ℝ :=
  q * ∑ k, ω k

theorem pi_sq_lt_ten : Real.pi ^ 2 < 10 := by
  have h := Real.pi_lt_d2
  have h0 := Real.pi_pos
  nlinarith

/-! ### (F1) Unconfined modes: the confinement premise is load-bearing -/

/-- With every mode at π/(40R) (a segment of length 40R, twenty times the
region's diameter; the conclusion first fails past ℓ = 2π²R/ln2 ≈ 28.5R) the premise fails, and so does the objectivity
conclusion on the uniform classical broadcast at δ = 0. -/
theorem unconfined_breaks_objectivity (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetup N) 0 *
        ((1 - 0) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound R (recordEnergy (1 / 2) (fun _ : Fin N => Real.pi / (40 * R)))) := by
  rw [casBroadcast_redundancy N hN 0 le_rfl (by norm_num)]
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 :=
    vonNeumannEntropy_mixedQubit
  rw [hS]
  unfold bekensteinBound recordEnergy
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (40 * R))))) =
      Real.pi ^ 2 / 20 * N := by
    field_simp; ring
  rw [hrhs]
  have hl2 := Real.log_two_gt_d9
  have hpi := pi_sq_lt_ten
  intro h
  nlinarith

/-- ... and the premise indeed fails there. -/
theorem unconfined_not_confined (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ DirichletConfined R (fun _ : Fin N => Real.pi / (40 * R)) := by
  intro h
  have := h ⟨0, hN⟩
  have hpi := Real.pi_pos
  rw [div_le_div_iff₀ (by positivity) (by positivity)] at this
  nlinarith

/-! ### (F2) Dilute records -/

open InformationTheory

/-- The dilute record distribution: excited branch with probability e^{-t}. -/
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

/-- Entropy of the dilute record is at least t·e^{-t} (the excited-branch
surprisal term alone). -/
theorem H_diluteDist_ge (t : ℝ) (ht : 0 ≤ t) :
    t * Real.exp (-t) ≤ H (diluteDist t ht) := by
  unfold H
  rw [Fin.sum_univ_two]
  have h0 : 0 ≤ Real.negMulLog ((diluteDist t ht).prob 0) :=
    Real.negMulLog_nonneg ((diluteDist t ht).nonneg 0) ((diluteDist t ht).prob_le_one 0)
  have h1 : Real.negMulLog ((diluteDist t ht).prob 1) = t * Real.exp (-t) := by
    change Real.negMulLog (Real.exp (-t)) = _
    rw [Real.negMulLog, Real.log_exp]; ring
  linarith

theorem H_diluteDist_pos (t : ℝ) (ht : 0 < t) : 0 < H (diluteDist t ht.le) :=
  lt_of_lt_of_le (mul_pos ht (Real.exp_pos _)) (H_diluteDist_ge t ht.le)

/-- (F2a) **hBek fails for EVERY admissible capacity ceiling L** at the
dilute record with the modes AT the fundamental π/(2R) (the confinement
premise holds with equality): any L obeying hcap on a singleton must be
≥ H(p) ≥ 20·e^{-20}, while 2πR·E = π²·N·e^{-20}. -/
theorem dilute_hBek_fails (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) (L : ℝ)
    (hcap : ∀ F : Finset (Fin N),
      (casBroadcastSetupH N (diluteDist 20 (by norm_num))).S_fragment F ≤ (F.card : ℝ) * L) :
    ¬ ((N : ℝ) * L ≤ bekensteinBound R
        (recordEnergy (Real.exp (-20)) (fun _ : Fin N => Real.pi / (2 * R)))) := by
  have hk := hcap {(⟨0, hN⟩ : Fin N)}
  have hk' : H (diluteDist 20 (by norm_num)) ≤ L := by
    have : (casBroadcastSetupH N (diluteDist 20 (by norm_num))).S_fragment
        {(⟨0, hN⟩ : Fin N)} = H (diluteDist 20 (by norm_num)) := by
      change (if ({(⟨0, hN⟩ : Fin N)} : Finset (Fin N)) = ∅ then (0:ℝ)
        else H (diluteDist 20 (by norm_num))) = _
      rw [if_neg (Finset.singleton_ne_empty _)]
    rw [this, Finset.card_singleton] at hk
    simpa using hk
  have hH := H_diluteDist_ge 20 (by norm_num)
  unfold bekensteinBound recordEnergy
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * Real.pi * R * (Real.exp (-20) * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 * Real.exp (-20) * N := by
    field_simp
  rw [hrhs]
  have hpi := pi_sq_lt_ten
  have he := Real.exp_pos (-20 : ℝ)
  intro h
  have : (N : ℝ) * (20 * Real.exp (-20)) ≤ (N : ℝ) * L :=
    mul_le_mul_of_nonneg_left (hH.trans hk') hNpos.le
  nlinarith [mul_pos hNpos he]

/-- The Shannon-pinned broadcast at any nondegenerate p has R_δ = N (mirror
of `casBroadcast_redundancy`, with 0 < H p in place of mixedQubit positivity). -/
theorem casBroadcastH_minSufficientFraction (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    minSufficientFraction (casBroadcastSetupH N p) δ = 1 / N := by
  have hN0 : 0 < N := hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN0
  have hI_empty : fragmentMutualInfo (casBroadcastSetupH N p) ∅ = 0 := by
    change H p + (if (∅ : Finset (Fin N)) = ∅ then (0 : ℝ) else H p) - H p = 0
    rw [if_pos rfl]; ring
  have hmem : fragmentMutualInfo (casBroadcastSetupH N p) {(⟨0, hN0⟩ : Fin N)} ≥
      (1 - δ) * (casBroadcastSetupH N p).system_entropy := by
    rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
    change H p ≥ (1 - δ) * H p
    nlinarith
  unfold minSufficientFraction
  apply le_antisymm
  · apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · refine ⟨{(⟨0, hN0⟩ : Fin N)}, hmem, ?_⟩
      rw [Finset.card_singleton]
      norm_num
  · apply le_csInf
    · exact ⟨_, {(⟨0, hN0⟩ : Fin N)}, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      have hFe : F ≠ ∅ := by
        intro hFempty
        subst hFempty
        rw [hI_empty] at hF
        have hF' : (0 : ℝ) ≥ (1 - δ) * H p := hF
        have hpos := mul_pos (by linarith : (0:ℝ) < 1 - δ) hH
        linarith
      have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [div_le_div_iff₀ hN_pos hN_pos]
      exact mul_le_mul_of_nonneg_right hcard hN_pos.le

theorem casBroadcastH_redundancy (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetupH N p) δ = N := by
  unfold redundancy
  rw [casBroadcastH_minSufficientFraction N hN p hH δ hδ0 hδ1, one_div_one_div]

/-- (F2b) **The objectivity CONCLUSION is false** for the dilute record in a
cavity whose modes sit exactly at the fundamental π/(2R) — the confinement
premise HOLDS (with equality), hsys/hAL/hne hold, only hBek fails. So hBek is
load-bearing and the geometric form is not a law below the occupation
threshold (the naive-Bekenstein low-occupation regime). -/
theorem dilute_breaks_objectivity (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    DirichletConfined R (fun _ : Fin N => Real.pi / (2 * R)) ∧
    ¬ (redundancy (casBroadcastSetupH N (diluteDist 20 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 20 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R
        (recordEnergy (Real.exp (-20)) (fun _ : Fin N => Real.pi / (2 * R)))) := by
  refine ⟨fun _ => le_rfl, ?_⟩
  have hHpos := H_diluteDist_pos 20 (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hHpos 0 le_rfl (by norm_num)]
  change ¬ ((N : ℝ) * ((1 - 0) * H (diluteDist 20 (by norm_num))) ≤ _)
  have hH := H_diluteDist_ge 20 (by norm_num)
  unfold bekensteinBound recordEnergy
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (Real.exp (-20) * ((N : ℝ) * (Real.pi / (2 * R))))) =
      2 * Real.pi ^ 2 * Real.exp (-20) * N := by
    field_simp
  rw [hrhs]
  have hpi := pi_sq_lt_ten
  have he := Real.exp_pos (-20 : ℝ)
  intro h
  have : (N : ℝ) * (20 * Real.exp (-20)) ≤ (N : ℝ) * ((1 - 0) * H (diluteDist 20 (by norm_num))) := by
    apply mul_le_mul_of_nonneg_left _ hNpos.le; linarith
  nlinarith [mul_pos hNpos he]

/-! ### (F3) Species problem: a d-level fragment with a degenerate lowest level -/

/-- At d = 3^10 the capacity ln d exceeds the most the fundamental can pay,
π²·(d-1)/d < π² (maximally mixed fragment, all excited levels at π/(2R)). -/
theorem species_breaks_margin :
    Real.pi ^ 2 * (((3:ℝ) ^ 10 - 1) / 3 ^ 10) < Real.log ((3:ℝ) ^ 10) := by
  rw [Real.log_pow]
  have h3 : 1 < Real.log 3 := by
    rw [Real.lt_log_iff_exp_lt (by norm_num)]
    have := Real.exp_one_lt_d9; linarith
  have hpi := pi_sq_lt_ten
  have hfrac : ((3:ℝ) ^ 10 - 1) / 3 ^ 10 ≤ 1 := by
    rw [div_le_one (by positivity)]; linarith
  have hpi0 : 0 ≤ Real.pi ^ 2 := by positivity
  push_cast
  nlinarith

#print axioms unconfined_breaks_objectivity
#print axioms dilute_hBek_fails
#print axioms dilute_breaks_objectivity
#print axioms species_breaks_margin

end QuantumDarwinism
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
