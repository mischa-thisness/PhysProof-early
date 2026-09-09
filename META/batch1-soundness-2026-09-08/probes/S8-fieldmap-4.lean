import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace

open PhysProof
open PhysProof.BoseFockSpace

namespace S8Ladder

variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- finite-particle states -/
def FP (Ψ : BoseFockSpace h) : Prop := ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0

lemma creMem (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k (Ψ.1 k)) 2 := by
  obtain ⟨N, hN⟩ := hΨ
  apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  match n with
  | 0 => exact Nat.zero_le N
  | k + 1 =>
    by_contra hgt
    rw [not_le] at hgt
    apply hn
    show creationH h f k (Ψ.1 k) = 0
    rw [hN k (by omega), map_zero]

lemma annMem (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    Memℓp (fun n => annihilationH h f n (Ψ.1 (n + 1))) 2 := by
  obtain ⟨N, hN⟩ := hΨ
  apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
  apply Set.Finite.subset (Set.finite_Iic N)
  intro n hn
  simp only [Set.mem_setOf_eq, ne_eq] at hn
  rw [Set.mem_Iic]
  by_contra hgt
  rw [not_le] at hgt
  exact hn (by rw [hN (n + 1) (by omega), map_zero])

lemma creation_coe_succ (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) (n : ℕ) :
    (creation h f Ψ).1 (n + 1) = creationH h f n (Ψ.1 n) := by
  simp only [creation]
  split
  · rfl
  · rename_i hmem; exact absurd (creMem f Ψ hΨ) hmem

lemma annihilation_coe (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) (n : ℕ) :
    (annihilation h f Ψ).1 n = annihilationH h f n (Ψ.1 (n + 1)) := by
  simp only [annihilation]
  split
  · rfl
  · rename_i hmem; exact absurd (annMem f Ψ hΨ) hmem

lemma FP_creation (f : h) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) : FP (creation h f Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N + 1, ?_⟩
  intro n hn
  match n with
  | 0 => exact creation_sector0 h f Ψ
  | k + 1 =>
    rw [creation_coe_succ f Ψ ⟨N, hN⟩ k, hN k (by omega), map_zero]

lemma FP_smul (c : ℂ) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) : FP (c • Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  refine ⟨N, fun n hn => ?_⟩
  show c • Ψ.1 n = 0
  rw [hN n hn, smul_zero]

lemma creation_smul_of_finite (f : h) (c : ℂ) (Ψ : BoseFockSpace h) (hΨ : FP Ψ) :
    creation h f (c • Ψ) = c • creation h f Ψ := by
  apply Subtype.ext; funext n
  match n with
  | 0 =>
    rw [creation_sector0 h f (c • Ψ)]
    show (0 : BosonNParticleSpace h 0) = c • (creation h f Ψ).1 0
    rw [creation_sector0 h f Ψ, smul_zero]
  | k + 1 =>
    rw [creation_coe_succ f (c • Ψ) (FP_smul c Ψ hΨ) k]
    show creationH h f k (c • Ψ.1 k) = c • (creation h f Ψ).1 (k + 1)
    rw [creation_coe_succ f Ψ hΨ k, map_smul]

/-- The Fock ladder `y n = (a†(f))ⁿ Ω`. -/
noncomputable def y (f : h) : ℕ → BoseFockSpace h
  | 0 => vacuum h
  | n + 1 => creation h f (y f n)

lemma FP_y (f : h) : ∀ n, FP (y f n)
  | 0 => ⟨1, fun n hn => by
      show (vacuum h).1 n = 0
      simp only [vacuum]
      exact lp.single_apply_ne 2 0 _ (by omega)⟩
  | n + 1 => FP_creation f _ (FP_y f n)

/-- `a(f) (a†(f))ⁿ⁺¹ Ω = (n+1)‖f‖² (a†(f))ⁿ Ω`. -/
lemma ann_y (f : h) : ∀ n : ℕ,
    annihilation h f (y f (n + 1)) = (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • y f n
  | 0 => by
      have hccr := ccr_vacuum h f f
      rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
      show annihilation h f (creation h f (vacuum h)) = _
      rw [hccr]
      norm_num
  | n + 1 => by
      have hFP := FP_y f (n + 1)
      have hccr := ccr h f f (y f (n + 1)) hFP
      -- a(f)(a†(f) Ψ) = ⟨f,f⟩ • Ψ + a†(f)(a(f) Ψ)
      have hstep : annihilation h f (creation h f (y f (n + 1)))
          = (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + creation h f (annihilation h f (y f (n + 1))) := by
        rw [← hccr]; abel
      show annihilation h f (creation h f (y f (n + 1))) = _
      rw [hstep, ann_y f n,
          creation_smul_of_finite f _ (y f n) (FP_y f n)]
      show (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • creation h f (y f n) = _
      show (inner (𝕜 := ℂ) f f) • y f (n + 1)
            + (((n : ℂ) + 1) * (inner (𝕜 := ℂ) f f)) • y f (n + 1) = _
      rw [← add_smul]
      congr 1
      push_cast
      ring

/-- `y f n` is supported in sector `n`. -/
lemma y_support (f : h) : ∀ n k, k ≠ n → (y f n).1 k = 0
  | 0, k, hk => by
      show (vacuum h).1 k = 0
      simp only [vacuum]
      exact lp.single_apply_ne 2 0 _ hk
  | n + 1, 0, _ => creation_sector0 h f (y f n)
  | n + 1, k + 1, hk => by
      show (creation h f (y f n)).1 (k + 1) = 0
      rw [creation_coe_succ f (y f n) (FP_y f n) k,
          y_support f n k (by omega), map_zero]

lemma y_eq_single (f : h) (n : ℕ) : y f n = lp.single 2 n ((y f n).1 n) := by
  apply Subtype.ext; funext k
  by_cases hk : k = n
  · subst hk; exact (lp.single_apply_self 2 k _).symm
  · rw [y_support f n k hk]
    exact (lp.single_apply_ne 2 n _ hk).symm

lemma norm_y_eq (f : h) (n : ℕ) : ‖y f n‖ = ‖(y f n).1 n‖ := by
  conv_lhs => rw [y_eq_single f n]
  exact lp.norm_single (by norm_num) n _

#print axioms ann_y
#print axioms y_support
#print axioms norm_y_eq

end S8Ladder
