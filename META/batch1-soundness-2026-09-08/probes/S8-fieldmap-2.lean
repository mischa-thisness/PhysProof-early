import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Util.AssertPureKernel

open PhysProof
open PhysProof.BoseFockSpace

namespace S8Probe

variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Off the summable class, `creation` returns the default `0`. -/
theorem creation_eq_zero_of_not_memℓp (f : h) (Ψ : BoseFockSpace h)
    (hnm : ¬ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Ψ.1 k)) 2) : creation h f Ψ = 0 := by
  simp only [creation]
  split
  · rename_i hmem; exact absurd hmem hnm
  · rfl

/-- `annihilation` is blind to adding the vacuum: the two component families are
    literally the same function, so the `dite` takes the same branch. -/
theorem annihilation_add_vacuum (f : h) (Φ : BoseFockSpace h) :
    annihilation h f (Φ + vacuum h) = annihilation h f Φ := by
  have hvac : ∀ n : ℕ, (vacuum h).1 (n + 1) = 0 := fun n => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : n + 1 ≠ 0)
  have hfun : (fun n => annihilationH h f n ((Φ + vacuum h).1 (n + 1)))
            = (fun n => annihilationH h f n (Φ.1 (n + 1))) := by
    funext n
    have hc : (Φ + vacuum h).1 (n + 1) = Φ.1 (n + 1) + (vacuum h).1 (n + 1) := rfl
    rw [hc, hvac n, add_zero]
  simp only [annihilation]
  rw [hfun]

/-- The creation component family of `Φ + Ω` differs from that of `Φ` only at
    sector 1, so the two lie in `Memℓp` together. -/
theorem creComp_add_vacuum_memℓp_iff (f : h) (Φ : BoseFockSpace h) :
    Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k ((Φ + vacuum h).1 k)) 2
    ↔ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Φ.1 k)) 2 := by
  classical
  set A : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((Φ + vacuum h).1 k) with hA
  set B : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k (Φ.1 k) with hB
  set C : (n : ℕ) → BosonNParticleSpace h n := fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((vacuum h).1 k) with hC
  have hvac : ∀ n : ℕ, (vacuum h).1 (n + 1) = 0 := fun n => by
    simp only [vacuum]
    exact lp.single_apply_ne 2 0 _ (by omega : n + 1 ≠ 0)
  have hCmem : Memℓp C 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply Set.Finite.subset (Set.finite_Iic 1)
    intro n hn
    simp only [Set.mem_setOf_eq, ne_eq] at hn
    rw [Set.mem_Iic]
    by_contra hgt
    rw [not_le] at hgt
    apply hn
    match n with
    | 0 => rfl
    | 1 => omega
    | k + 2 =>
      show creationH h f (k + 1) ((vacuum h).1 (k + 1)) = 0
      rw [hvac k, map_zero]
  have hAeq : A = fun n => B n + C n := by
    funext n
    match n with
    | 0 => simp [hA, hB, hC]
    | k + 1 =>
      show creationH h f k ((Φ + vacuum h).1 k) = creationH h f k (Φ.1 k)
              + creationH h f k ((vacuum h).1 k)
      have hc : (Φ + vacuum h).1 k = Φ.1 k + (vacuum h).1 k := rfl
      rw [hc, map_add]
  constructor
  · intro hAm
    have : B = fun n => A n - C n := by
      funext n; rw [hAeq]; ring_nf; simp
    rw [this]
    exact hAm.sub hCmem
  · intro hBm
    rw [hAeq]
    exact hBm.add hCmem

/-- `a†(f)|0⟩ ≠ 0` for `f ≠ 0`, from the vacuum CCR. -/
theorem creation_vacuum_ne_zero (f : h) (hf : f ≠ 0) :
    creation h f (vacuum h) ≠ 0 := by
  intro hzero
  have hccr := ccr_vacuum h f f
  rw [vacuum_annihilation, creation_zero, sub_zero, hzero, annihilation_zero] at hccr
  have hin : (inner (𝕜 := ℂ) f f : ℂ) ≠ 0 := by simpa using hf
  have hvne : (vacuum h) ≠ 0 := by
    intro hv
    have hn := vacuum_norm h
    rw [hv, norm_zero] at hn
    exact zero_ne_one hn
  exact hvne ((smul_eq_zero.mp hccr.symm).resolve_left hin)

/-- **The skeleton refutation.** If the creation operator's natural domain is
    PROPER (some `Φ` escapes `Memℓp`) and `f ≠ 0`, then the Segal field function
    `Ψ ↦ a(f)Ψ + a†(f)Ψ` is NOT additive on all of Fock space. -/
theorem segalFn_not_additive
    (f : h) (hf : f ≠ 0) (Φ : BoseFockSpace h)
    (hesc : ¬ Memℓp (fun n => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => creationH h f k (Φ.1 k)) 2) :
    ¬ (∀ x y : BoseFockSpace h,
        annihilation h f (x + y) + creation h f (x + y)
          = (annihilation h f x + creation h f x)
            + (annihilation h f y + creation h f y)) := by
  intro hadd
  have hesc' : ¬ Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h f k ((Φ + vacuum h).1 k)) 2 :=
    fun hm => hesc ((creComp_add_vacuum_memℓp_iff f Φ).mp hm)
  have H := hadd Φ (vacuum h)
  rw [creation_eq_zero_of_not_memℓp f _ hesc',
      creation_eq_zero_of_not_memℓp f _ hesc,
      annihilation_add_vacuum, vacuum_annihilation] at H
  simp only [add_zero, zero_add] at H
  apply creation_vacuum_ne_zero f hf
  have hd := congrArg (fun z => z - annihilation h f Φ) H
  simpa using hd.symm

#print axioms creation_eq_zero_of_not_memℓp
#print axioms annihilation_add_vacuum
#print axioms creComp_add_vacuum_memℓp_iff
#print axioms creation_vacuum_ne_zero
#print axioms segalFn_not_additive

end S8Probe
