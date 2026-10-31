import PhysProof.Physics.QFT.FreeField.FockSecondQuantization
import PhysProof.Physics.QFT.FreeField.MassShellConjugation

/-!
# Constructed antiunitary on completed bosonic Fock space

Conjugating coefficients and applying a one-particle antiunitary involution to
all pure-tensor factors gives a norm-preserving map on the dense formal source.
Its semilinear continuous extension is an actual antiunitary involution of the
completed Fock Hilbert space. The vacuum and pure-tensor actions are earned.

This leaf makes no assertion about preservation of completed particle sectors,
the domain of an unbounded field, or a generic Wightman reconstruction.
-/

noncomputable section
open scoped ComplexConjugate

namespace PhysProof.FockAntiunitary

open BoseFockSpace

variable (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

@[simp] private theorem fock_zero_smul (x : BoseFockSpace H) : (0 : ℂ) • x = 0 :=
  zero_smul ℂ x

@[simp] private theorem fock_one_smul (x : BoseFockSpace H) : (1 : ℂ) • x = x :=
  one_smul ℂ x

@[simp] private theorem fock_inner_self_conj (x : BoseFockSpace H) :
    conj (inner ℂ x x) = inner ℂ x x :=
  inner_self_conj (𝕜 := ℂ) (E := BoseFockSpace H) x

@[simp] private theorem fock_inner_zero_right (x : BoseFockSpace H) :
    inner ℂ x 0 = 0 :=
  inner_zero_right (𝕜 := ℂ) (E := BoseFockSpace H) x

@[simp] private theorem fock_inner_sum {ι : Type*} (s : Finset ι) (x : BoseFockSpace H)
    (f : ι → BoseFockSpace H) :
    inner ℂ x (∑ i ∈ s, f i) = ∑ i ∈ s, inner ℂ x (f i) :=
  inner_sum (𝕜 := ℂ) (E := BoseFockSpace H) s f x

@[simp] private theorem fock_sum_inner {ι : Type*} (s : Finset ι)
    (f : ι → BoseFockSpace H) (x : BoseFockSpace H) :
    inner ℂ (∑ i ∈ s, f i) x = ∑ i ∈ s, inner ℂ (f i) x :=
  sum_inner (𝕜 := ℂ) (E := BoseFockSpace H) s f x

@[simp] private theorem fock_inner_smul_right (x y : BoseFockSpace H) (r : ℂ) :
    inner ℂ x (r • y) = r * inner ℂ x y :=
  inner_smul_right (𝕜 := ℂ) (E := BoseFockSpace H) x y r

@[simp] private theorem fock_inner_smul_left (x y : BoseFockSpace H) (r : ℂ) :
    inner ℂ (r • x) y = conj r * inner ℂ x y :=
  inner_smul_left (𝕜 := ℂ) (E := BoseFockSpace H) x y r

/-- Pure-tensor inner products conjugate under the actual one-particle action,
including tensors in different particle sectors. -/
theorem inner_pureFock_conjugate (Θ : AntiunitaryInvolution H) (n m : ℕ)
    (v : Fin n → H) (w : Fin m → H) :
    inner ℂ (pureFock H n (fun i => Θ.toFun (v i)))
      (pureFock H m (fun i => Θ.toFun (w i))) =
        conj (inner ℂ (pureFock H n v) (pureFock H m w)) := by
  induction n generalizing m with
  | zero =>
    rw [pureFock_zero, pureFock_zero]
    cases m with
    | zero => simp only [pureFock_zero, fock_inner_self_conj]
    | succ m =>
      rw [FockIsometricIntertwiner.pureFock_succ,
        FockIsometricIntertwiner.pureFock_succ,
        vacuum_inner_creation _ (pureFock_mem_finiteParticle H m _),
        vacuum_inner_creation _ (pureFock_mem_finiteParticle H m _), map_zero]
  | succ n ih =>
    rw [FockIsometricIntertwiner.pureFock_succ,
      FockIsometricIntertwiner.pureFock_succ,
      creation_adjoint_of_finite _ (pureFock_mem_finiteParticle H n _)
        (pureFock_mem_finiteParticle H m _),
      creation_adjoint_of_finite _ (pureFock_mem_finiteParticle H n _)
        (pureFock_mem_finiteParticle H m _)]
    cases m with
    | zero => simp only [pureFock_zero, vacuum_annihilation, fock_inner_zero_right, map_zero]
    | succ m =>
      rw [annihilation_pureFock_succ, annihilation_pureFock_succ]
      simp only [fock_inner_sum, fock_inner_smul_right, map_sum, map_mul]
      apply Finset.sum_congr rfl
      intro j _
      rw [Θ.antiunitary, inner_conj_symm]
      congr 1
      exact ih m (Fin.tail v) (fun i => w (j.succAbove i))

private abbrev TensorIndex := Σ n : ℕ, Fin n → H

private def tensorSource : (TensorIndex H →₀ ℂ) →ₗ[ℂ] BoseFockSpace H :=
  Finsupp.linearCombination ℂ (fun i => pureFock H i.1 i.2)

private def conjugateCoefficients : (TensorIndex H →₀ ℂ) →ₗ⋆[ℂ] (TensorIndex H →₀ ℂ) :=
  Finsupp.mapRange.linearMap (starL ℂ).toContinuousLinearMap.toLinearMap

private def tensorTarget (Θ : AntiunitaryInvolution H) :
    (TensorIndex H →₀ ℂ) →ₗ⋆[ℂ] BoseFockSpace H :=
  (Finsupp.linearCombination ℂ (fun i => pureFock H i.1 (fun j => Θ.toFun (i.2 j)))).comp
    (conjugateCoefficients H)

private theorem tensorTarget_apply (Θ : AntiunitaryInvolution H)
    (a : TensorIndex H →₀ ℂ) :
    tensorTarget H Θ a = a.sum (fun i c => conj c • pureFock H i.1
      (fun j => Θ.toFun (i.2 j))) := by
  classical
  unfold tensorTarget conjugateCoefficients
  rw [LinearMap.comp_apply, Finsupp.mapRange.linearMap_apply, Finsupp.linearCombination_apply,
    Finsupp.sum_mapRange_index (by intro i; exact fock_zero_smul H _)]
  rfl

private theorem inner_tensorTarget (Θ : AntiunitaryInvolution H)
    (a b : TensorIndex H →₀ ℂ) :
    inner ℂ (tensorTarget H Θ a) (tensorTarget H Θ b) =
      conj (inner ℂ (tensorSource H a) (tensorSource H b)) := by
  classical
  simp only [tensorTarget_apply, tensorSource, Finsupp.linearCombination_apply, Finsupp.sum,
    fock_sum_inner, fock_inner_sum, fock_inner_smul_left, fock_inner_smul_right,
    inner_pureFock_conjugate, map_sum, map_mul, starRingEnd_self_apply]

private theorem norm_tensorTarget (Θ : AntiunitaryInvolution H) (a : TensorIndex H →₀ ℂ) :
    ‖tensorTarget H Θ a‖ = ‖tensorSource H a‖ := by
  exact (norm_eq_sqrt_re_inner (𝕜 := ℂ) (E := BoseFockSpace H) (tensorTarget H Θ a)).trans
    ((congrArg (fun z : ℂ => Real.sqrt z.re) (inner_tensorTarget H Θ a a)).trans
      (norm_eq_sqrt_re_inner (𝕜 := ℂ) (E := BoseFockSpace H) (tensorSource H a)).symm)

private theorem denseRange_tensorSource : DenseRange (tensorSource H) := by
  have he : LinearMap.range (tensorSource H) = FockIsometricIntertwiner.pureSpan H Set.univ := by
    rw [tensorSource, Finsupp.range_linearCombination]
    congr 1
    ext x
    constructor
    · rintro ⟨⟨n, v⟩, rfl⟩
      exact ⟨n, v, fun _ => Set.mem_univ _, rfl⟩
    · rintro ⟨n, v, _, rfl⟩
      exact ⟨⟨n, v⟩, rfl⟩
  change Dense (Set.range (tensorSource H))
  change Dense ((LinearMap.range (tensorSource H)) : Set (BoseFockSpace H))
  rw [he]
  apply FockIsometricIntertwiner.dense_pureSpan
  simp only [Submodule.span_univ, Submodule.top_coe]
  exact dense_univ

/-- The continuous conjugate-linear extension from the actual dense tensor source. -/
def lift (Θ : AntiunitaryInvolution H) : BoseFockSpace H →L⋆[ℂ] BoseFockSpace H :=
  (tensorTarget H Θ).extendOfNorm (tensorSource H)

private theorem lift_tensorSource (Θ : AntiunitaryInvolution H) (a : TensorIndex H →₀ ℂ) :
    lift H Θ (tensorSource H a) = tensorTarget H Θ a := by
  apply LinearMap.extendOfNorm_eq (denseRange_tensorSource H)
  exact ⟨1, fun a => by simp only [one_mul, norm_tensorTarget, le_refl]⟩

/-- Every completed pure tensor receives the actual one-particle action. -/
theorem lift_pureFock (Θ : AntiunitaryInvolution H) (n : ℕ) (v : Fin n → H) :
    lift H Θ (pureFock H n v) = pureFock H n (fun i => Θ.toFun (v i)) := by
  have h := lift_tensorSource H Θ (Finsupp.single ⟨n, v⟩ 1)
  rw [tensorSource, Finsupp.linearCombination_single, fock_one_smul,
    tensorTarget_apply, Finsupp.sum_single_index (by rw [map_zero]; exact fock_zero_smul H _)] at h
  simpa only [map_one, fock_one_smul] using h

/-- The completed Fock inner product is swapped. -/
theorem lift_inner (Θ : AntiunitaryInvolution H) (x y : BoseFockSpace H) :
    inner ℂ (lift H Θ x) (lift H Θ y) = inner ℂ y x := by
  refine (denseRange_tensorSource H).induction_on₂ (isClosed_eq (by fun_prop)
    (by fun_prop)) ?_ x y
  intro a b
  rw [lift_tensorSource, lift_tensorSource, inner_tensorTarget]
  exact inner_conj_symm (𝕜 := ℂ) (E := BoseFockSpace H) (tensorSource H b) (tensorSource H a)

/-- Squaring the actual extension gives the identity on completed Fock space. -/
@[simp] theorem lift_lift (Θ : AntiunitaryInvolution H) (x : BoseFockSpace H) :
    lift H Θ (lift H Θ x) = x := by
  refine (denseRange_tensorSource H).induction_on x (isClosed_eq (by fun_prop)
    (by fun_prop)) ?_
  intro a
  rw [lift_tensorSource, tensorTarget_apply]
  classical
  simp only [Finsupp.sum, map_sum, map_smulₛₗ, lift_pureFock, Θ.involution,
    starRingEnd_self_apply, tensorSource, Finsupp.linearCombination_apply]

/-- The constructed antiunitary involution on the full completed Fock space. -/
def involution (Θ : AntiunitaryInvolution H) : AntiunitaryInvolution (BoseFockSpace H) where
  toFun := lift H Θ
  antilinear := by intros; simp only [map_add, map_smulₛₗ]
  antiunitary := lift_inner H Θ
  involution := lift_lift H Θ

@[simp] theorem lift_vacuum (Θ : AntiunitaryInvolution H) :
    lift H Θ (vacuum H) = vacuum H := by
  simpa only [pureFock_zero] using lift_pureFock H Θ 0 Fin.elim0

theorem lift_norm (Θ : AntiunitaryInvolution H) (x : BoseFockSpace H) :
    ‖lift H Θ x‖ = ‖x‖ := (involution H Θ).norm_map x

/-- The imaginary vacuum is an actual nonzero vector that is negated, not fixed. -/
theorem imaginary_vacuum_control (Θ : AntiunitaryInvolution H) :
    Complex.I • vacuum H ≠ 0 ∧
      lift H Θ (Complex.I • vacuum H) = -(Complex.I • vacuum H) ∧
      lift H Θ (Complex.I • vacuum H) ≠ Complex.I • vacuum H := by
  have hΩ : vacuum H ≠ 0 := by
    intro hz
    have hn := vacuum_norm H
    rw [hz, norm_zero] at hn
    exact zero_ne_one hn
  have hI : Complex.I • vacuum H ≠ 0 := smul_ne_zero Complex.I_ne_zero hΩ
  have hneg : lift H Θ (Complex.I • vacuum H) = -(Complex.I • vacuum H) := by
    rw [map_smulₛₗ, lift_vacuum]
    simp
  refine ⟨hI, hneg, ?_⟩
  intro heq
  have hz : (2 : ℂ) • (Complex.I • vacuum H) = 0 := by
    have hn := hneg.symm.trans heq
    have hs := congrArg (fun w => w + Complex.I • vacuum H) hn
    simpa [two_smul] using hs.symm
  exact hI ((smul_eq_zero.mp hz).resolve_left (by norm_num))

/-- The construction instantiated on the actual massive scalar one-particle space. -/
def massShell (m : ℝ) (hm : 0 < m) : AntiunitaryInvolution (ScalarFockSpace m hm) :=
  involution (OneParticleSpace m hm) (MassShellConjugation.involution m hm)

theorem massShell_pureFock (m : ℝ) (hm : 0 < m) (n : ℕ)
    (v : Fin n → OneParticleSpace m hm) :
    (massShell m hm).toFun (pureFock (OneParticleSpace m hm) n v) =
      pureFock (OneParticleSpace m hm) n (fun i => MassShellConjugation.conjugate m hm (v i)) :=
  lift_pureFock _ _ n v

theorem massShell_vacuum (m : ℝ) (hm : 0 < m) :
    (massShell m hm).toFun (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) :=
  lift_vacuum _ _

#check lift
#check involution
#check massShell
#check massShell_pureFock

example : (massShell 1 one_pos).toFun (vacuum (OneParticleSpace 1 one_pos)) =
    vacuum (OneParticleSpace 1 one_pos) := massShell_vacuum 1 one_pos

example : Complex.I • vacuum (OneParticleSpace 1 one_pos) ≠ 0 ∧
    lift _ (MassShellConjugation.involution 1 one_pos)
      (Complex.I • vacuum (OneParticleSpace 1 one_pos)) =
        -(Complex.I • vacuum (OneParticleSpace 1 one_pos)) ∧
    lift _ (MassShellConjugation.involution 1 one_pos)
      (Complex.I • vacuum (OneParticleSpace 1 one_pos)) ≠
        Complex.I • vacuum (OneParticleSpace 1 one_pos) :=
  imaginary_vacuum_control _ _

assert_pure_kernel inner_pureFock_conjugate
assert_pure_kernel lift
assert_pure_kernel lift_pureFock
assert_pure_kernel lift_inner
assert_pure_kernel lift_lift
assert_pure_kernel involution
assert_pure_kernel lift_vacuum
assert_pure_kernel lift_norm
assert_pure_kernel imaginary_vacuum_control
assert_pure_kernel massShell
assert_pure_kernel massShell_pureFock
assert_pure_kernel massShell_vacuum

#print axioms involution
#print axioms massShell
#print axioms imaginary_vacuum_control

end PhysProof.FockAntiunitary
