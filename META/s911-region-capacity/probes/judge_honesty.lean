/-
JUDGE (honesty / non-vacuity lens) probe, s911 region-capacity.
Independent re-derivation of the three routes' load-bearing claims, written
from scratch (not importing any route probe).

J-a  Regime collapse: on casBroadcastSetup the objectivity CONCLUSION follows
     from hBek alone (R_δ = N, S = ln 2), and with the Dirichlet floor it is
     ≥ 7× slack AND weaker than the trivial ceiling R_δ ≤ N.
J-b  Conditional-form test: Route B's GENERIC ConfinedCarriers N c floor is
     inter-derivable with a per-carrier hBek when c is free (c := L/2π).
J-c  Independent failure arithmetic for each route (dilute; unconfined;
     Route B leakage — not kernel-checked by Route B itself; Route C
     sub-wavelength).
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism
namespace JudgeHonesty

open scoped BigOperators

/-! ## J-a  Regime collapse -/

/-- The conclusion on casBroadcastSetup follows from hBek ALONE (no hAL/hcap/hne
content is exercised): pure arithmetic once R_δ = N and S = ln 2. -/
theorem conclusion_of_hBek_only (N : ℕ) (hN : 1 ≤ N) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (B : ℝ) (hBek : (N : ℝ) * Real.log 2 ≤ B) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤ 2 * B := by
  rw [casBroadcast_redundancy N hN δ hδ0 hδ1]
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 := vonNeumannEntropy_mixedQubit
  rw [hS]
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hNn : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have hB : 0 ≤ B := le_trans (mul_nonneg hNn hl.le) hBek
  nlinarith

/-- Local restatement of the shared floor (Routes A/C): every carrier frequency
is at least π/(2R). -/
def Floor {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop := ∀ k, Real.pi / (2 * R) ≤ ω k

/-- Under the floor with occupation ½ (Routes A/C energy), 2·bekensteinBound is at
least π²·N — so the closed-form objectivity bound R_δ ≤ 2·bek/((1-δ)ln2) is at
least π²/ln2 ≈ 14.2 × N: WEAKER than the trivial ceiling R_δ ≤ N. -/
theorem geometric_weaker_than_trivial {N : ℕ} (R : ℝ) (hR : 0 < R) (ω : Fin N → ℝ)
    (hf : Floor R ω) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    (N : ℝ) * ((1 - δ) * Real.log 2) < 2 * bekensteinBound R ((1 / 2) * ∑ k, ω k) ∨ N = 0 := by
  rcases Nat.eq_zero_or_pos N with h0 | hpos
  · right; exact h0
  left
  have hsum : (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, ω k := by
    have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hf k)
    simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
  have key : 2 * (2 * Real.pi * R * ((1 / 2) * ((N : ℝ) * (Real.pi / (2 * R))))) =
      Real.pi ^ 2 * N := by field_simp
  have hmono : 2 * (2 * Real.pi * R * ((1 / 2) * ((N : ℝ) * (Real.pi / (2 * R))))) ≤
      2 * (2 * Real.pi * R * ((1 / 2) * ∑ k, ω k)) := by
    have : 0 ≤ 2 * Real.pi * R := by positivity
    nlinarith
  unfold bekensteinBound
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hpos
  have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hpi : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have h1 : (N : ℝ) * ((1 - δ) * Real.log 2) < (N : ℝ) * 1 := by
    apply mul_lt_mul_of_pos_left _ hNpos
    nlinarith
  have hpisq : (1 : ℝ) ≤ Real.pi ^ 2 := by nlinarith
  have hpi2 : (N : ℝ) * 1 ≤ Real.pi ^ 2 * N := by
    have := mul_le_mul_of_nonneg_right hpisq hNpos.le
    linarith
  calc (N : ℝ) * ((1 - δ) * Real.log 2) < (N : ℝ) * 1 := h1
    _ ≤ Real.pi ^ 2 * N := hpi2
    _ = 2 * (2 * Real.pi * R * ((1 / 2) * ((N : ℝ) * (Real.pi / (2 * R))))) := key.symm
    _ ≤ 2 * (2 * Real.pi * R * ((1 / 2) * ∑ k, ω k)) := hmono

/-! ## J-b  Conditional-form test on Route B's generic structure -/

/-- Route B's generic structure, restated verbatim. -/
structure ConfinedCarriers (N : ℕ) (c : ℝ) where
  R : ℝ
  r : Fin N → ℝ
  e : Fin N → ℝ
  r_pos : ∀ k, 0 < r k
  r_le_R : ∀ k, r k ≤ R
  floor : ∀ k, c / r k ≤ e k

/-- ANY per-carrier hBek (L ≤ 2πR·e_k) BUILDS a ConfinedCarriers N (L/2π):
with c free, the generic floor field IS per-carrier hBek (conditional form).
Only an instance whose floor is a THEOREM (ofHardWall) is a derivation. -/
def ofPerCarrierHBek {N : ℕ} (R : ℝ) (hR : 0 < R) (L : ℝ) (e : Fin N → ℝ)
    (h : ∀ k, L ≤ 2 * Real.pi * R * e k) : ConfinedCarriers N (L / (2 * Real.pi)) where
  R := R
  r := fun _ => R
  e := e
  r_pos := fun _ => hR
  r_le_R := fun _ => le_rfl
  floor := fun k => by
    have hpi : 0 < Real.pi := Real.pi_pos
    rw [div_div, div_le_iff₀ (by positivity)]
    have := h k
    linarith

/-! ## J-c  Independent failure arithmetic -/

/-- Route A dilute (q = e^{-20}): even the −q·log q part of H(q) (= 20q) exceeds
2π²q, so hBek (needs H ≤ π²q) AND the δ = 0 conclusion (needs H ≤ 2π²q) fail. -/
theorem dilute_margin : 2 * Real.pi ^ 2 * Real.exp (-20) <
    -(Real.exp (-20) * Real.log (Real.exp (-20))) := by
  rw [Real.log_exp]
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  have hpi0 : 0 < Real.pi := Real.pi_pos
  have he : 0 < Real.exp (-20) := Real.exp_pos _
  have : 2 * Real.pi ^ 2 < 20 := by nlinarith
  nlinarith

/-- Route A unconfined (ℓ = 40R, q = ½): conclusion at δ = 0 FALSE on casBroadcastSetup. -/
theorem routeA_unconfined_false (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetup N) 0 * ((1 - 0) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound R ((1 / 2) * ∑ _k : Fin N, Real.pi / (40 * R))) := by
  rw [casBroadcast_redundancy N hN 0 le_rfl (by norm_num)]
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 := vonNeumannEntropy_mixedQubit
  rw [hS]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have e : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (40 * R))))) =
      Real.pi ^ 2 / 20 * N := by field_simp; ring
  rw [e]
  have hl : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  have hpi0 : 0 < Real.pi := Real.pi_pos
  intro h
  have : Real.pi ^ 2 / 20 < Real.log 2 := by nlinarith
  nlinarith

/-- Route B LEAKAGE (its failure mode (c), NOT kernel-checked by Route B): hard-wall
carriers in their GROUND state (energy π/ℓ, the floor, total-energy accounting) on
segments ℓ = 60R > 2R: the δ = 0 conclusion on casBroadcastSetup is FALSE.
Threshold: ℓ > 4π²R/ln2 ≈ 57R. So Route B's model can fail, but only by leaving
the ball by a factor ~28 — within the model (ℓ ≤ 2R) the margin is π²/ln2 ≈ 14.2. -/
theorem routeB_leakage_false (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetup N) 0 * ((1 - 0) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound R (∑ _k : Fin N, Real.pi / (60 * R))) := by
  rw [casBroadcast_redundancy N hN 0 le_rfl (by norm_num)]
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 := vonNeumannEntropy_mixedQubit
  rw [hS]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  have e : 2 * (2 * Real.pi * R * ((N : ℝ) * (Real.pi / (60 * R)))) =
      Real.pi ^ 2 / 15 * N := by field_simp; ring
  rw [e]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hl : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  have hpi0 : 0 < Real.pi := Real.pi_pos
  intro h
  have : Real.pi ^ 2 / 15 < Real.log 2 := by nlinarith
  nlinarith

/-- Route B at the boundary of its model (ℓ = 2R, ground state): conclusion holds with
margin — consistency check that the leakage failure is not a slip. -/
theorem routeB_boundary_holds (N : ℕ) (R : ℝ) (hR : 0 < R) :
    (N : ℝ) * Real.log 2 * 14 ≤ bekensteinBound R (∑ _k : Fin N, Real.pi / (2 * R)) := by
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  have e : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R))) = Real.pi ^ 2 * N := by
    field_simp
  rw [e]
  have hN : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have hl : Real.log 2 < 0.6931471808 := Real.log_two_lt_d9
  have hpi : (3.14 : ℝ) < Real.pi := Real.pi_gt_d2
  have : Real.log 2 * 14 ≤ Real.pi ^ 2 := by nlinarith
  nlinarith

/-- Route C sub-wavelength counterexample (R = 1, ω = 1/10, N = 2). -/
theorem routeC_subwavelength : bekensteinBound 1 ((2 : ℝ) * (1 / 10) / 2) < 2 * Real.log 2 := by
  unfold bekensteinBound
  have hl : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  nlinarith

#print axioms conclusion_of_hBek_only
#print axioms geometric_weaker_than_trivial
#print axioms ofPerCarrierHBek
#print axioms dilute_margin
#print axioms routeA_unconfined_false
#print axioms routeB_leakage_false
#print axioms routeB_boundary_holds
#print axioms routeC_subwavelength

end JudgeHonesty
end QuantumDarwinism
end PhysProof
