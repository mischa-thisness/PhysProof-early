/-! ### Public completed pure-tensor interface

These maps expose the existing algebraic tensor formulas after the genuine
Hilbert completion. They support cyclicity arguments without replacing a
completed sector by its dense algebraic subspace.
-/

/-- The symmetric pure tensor, continuously multilinear in its one-particle
    entries, valued in the completed bosonic sector. -/
noncomputable def pureTensor (n : ℕ) :
    ContinuousMultilinearMap ℂ (fun _ : Fin n => h) (BosonNParticleSpace h n) :=
  (UniformSpace.Completion.toComplL :
      BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n).compContinuousMultilinearMap
    { toMultilinearMap := tprodAlg h n, cont := continuous_tprodAlg h n }

@[simp] theorem pureTensor_apply (n : ℕ) (v : Fin n → h) :
    pureTensor h n v = (UniformSpace.Completion.toComplL :
      BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n)
        (SymmetricPower.tprod ℂ v) := rfl

/-- Creation prepends a one-particle vector to a completed pure tensor. -/
theorem creationH_pureTensor (f : h) (n : ℕ) (v : Fin n → h) :
    creationH h f n (pureTensor h n v) = pureTensor h (n + 1) (Fin.cons f v) := by
  have hc := (creationComponentL h f n).completion_apply_coe
    (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h n)
  change creationH h f n (pureTensor h n v) =
    (UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg h (n + 1) →L[ℂ]
      BosonNParticleSpace h (n + 1))
        (creationFun h f n (SymmetricPower.tprod ℂ v)) at hc
  rw [creationFun_tprod] at hc
  exact hc

/-- Annihilation contracts each tensor entry, including the correct complex
    inner-product coefficient, in the completed sector. -/
theorem annihilationH_pureTensor (f : h) (n : ℕ) (v : Fin (n + 1) → h) :
    annihilationH h f n (pureTensor h (n + 1) v) =
      ∑ j : Fin (n + 1), inner ℂ f (v j) •
        pureTensor h n (fun i => v (j.succAbove i)) := by
  have hc := (annihilationComponentL h f n).completion_apply_coe
    (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h (n + 1))
  change annihilationH h f n (pureTensor h (n + 1) v) =
    (UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg h n →L[ℂ]
      BosonNParticleSpace h n)
        (annihilationFun h f n (SymmetricPower.tprod ℂ v)) at hc
  rw [annihilationFun_tprod] at hc
  refine hc.trans ?_
  let L : BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n :=
    UniformSpace.Completion.toComplL
  change L (∑ j : Fin (n + 1), inner ℂ f (v j) •
    (SymmetricPower.tprod ℂ (fun i => v (j.succAbove i)) : BosonNParticleSpaceAlg h n)) = _
  exact (map_sum L _ _).trans (Finset.sum_congr rfl (fun j _ => L.map_smul _ _))

#check @pureTensor
#check @creationH_pureTensor
#check @annihilationH_pureTensor
assert_pure_kernel pureTensor
assert_pure_kernel creationH_pureTensor
assert_pure_kernel annihilationH_pureTensor

