import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Util.AssertPureKernel

open PhysProof
open PhysProof.BoseFockSpace

namespace S8Probe

variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The creation component family used inside the `dite` of `BoseFockSpace.creation`. -/
noncomputable def creComp (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] (f : h) (Ψ : BoseFockSpace h) : (n : ℕ) → BosonNParticleSpace h n :=
  fun n => match n with
    | 0 => (0 : BosonNParticleSpace h 0)
    | k + 1 => creationH h f k (Ψ.1 k)

/-- Off the summable class, `creation` returns the default `0`. -/
theorem creation_eq_zero_of_not_memℓp (f : h) (Ψ : BoseFockSpace h)
    (hnm : ¬ Memℓp (creComp h f Ψ) 2) : creation h f Ψ = 0 := by
  simp only [creation]
  rw [dif_neg hnm]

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
    have : (Φ + vacuum h).1 (n + 1) = Φ.1 (n + 1) + (vacuum h).1 (n + 1) := rfl
    rw [this, hvac n, add_zero]
  simp only [annihilation, hfun]

/-- `a†(f)|0⟩ ≠ 0` for `f ≠ 0`, from the vacuum CCR. -/
theorem creation_vacuum_ne_zero (f : h) (hf : f ≠ 0) :
    creation h f (vacuum h) ≠ 0 := by
  intro hzero
  have hccr := ccr_vacuum h f f
  rw [vacuum_annihilation, creation_zero, sub_zero, hzero, annihilation_zero] at hccr
  have hin : (inner (𝕜 := ℂ) f f : ℂ) ≠ 0 := by
    simpa using hf
  have hvne : (vacuum h) ≠ 0 := by
    intro hv
    have := vacuum_norm h
    rw [hv, norm_zero] at this
    exact zero_ne_one this
  exact hvne (by
    have := hccr.symm
    exact (smul_eq_zero.mp this).resolve_left hin)

/-- **The skeleton refutation.** If the creation operator's natural domain is
    PROPER (some `Φ` escapes) and `f ≠ 0`, then the Segal field function
    `Ψ ↦ a(f)Ψ + a†(f)Ψ` is NOT additive on all of Fock space. -/
theorem segalFn_not_additive
    (f : h) (hf : f ≠ 0) (Φ : BoseFockSpace h)
    (hesc  : ¬ Memℓp (creComp h f Φ) 2)
    (hesc' : ¬ Memℓp (creComp h f (Φ + vacuum h)) 2) :
    ¬ (∀ x y : BoseFockSpace h,
        annihilation h f (x + y) + creation h f (x + y)
          = (annihilation h f x + creation h f x)
            + (annihilation h f y + creation h f y)) := by
  intro hadd
  have H := hadd Φ (vacuum h)
  rw [creation_eq_zero_of_not_memℓp f _ hesc',
      creation_eq_zero_of_not_memℓp f _ hesc,
      annihilation_add_vacuum, vacuum_annihilation] at H
  -- H : annihilation Φ + 0 = (annihilation Φ + 0) + (0 + creation (vacuum))
  simp only [add_zero, zero_add] at H
  exact creation_vacuum_ne_zero f hf (by
    have := H
    exact (self_eq_add_right.mp this))

assert_pure_kernel creation_eq_zero_of_not_memℓp
assert_pure_kernel annihilation_add_vacuum
assert_pure_kernel creation_vacuum_ne_zero
assert_pure_kernel segalFn_not_additive

#print axioms segalFn_not_additive

end S8Probe
