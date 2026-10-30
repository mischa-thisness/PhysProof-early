import PhysProof.Physics.QFT.FreeField.FockIsometricIntertwiner
import Mathlib.Analysis.Normed.Operator.Extend
import Mathlib.LinearAlgebra.Finsupp.LinearCombination

/-!
# Second quantization on completed bosonic Fock space

A one-particle complex linear isometry induces a genuine bounded isometry of
Fock space. We first map formal linear combinations of pure tensors; equality
of their inner products makes this map well-defined on the dense image. Its
continuous extension acts separately on the completed particle sectors.
Covariance is proved with bounded sector operators, never by assuming that
the full creation or annihilation operator is continuous.
-/

noncomputable section
open scoped ComplexConjugate

namespace PhysProof.BoseFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

private abbrev TensorIndex := Σ n : ℕ, Fin n → h

private def tensorSource : (TensorIndex h →₀ ℂ) →ₗ[ℂ] BoseFockSpace h :=
  Finsupp.linearCombination ℂ (fun i => pureFock h i.1 i.2)

private def tensorTarget (T : h →ₗᵢ[ℂ] h) :
    (TensorIndex h →₀ ℂ) →ₗ[ℂ] BoseFockSpace h :=
  Finsupp.linearCombination ℂ (fun i => pureFock h i.1 (fun j => T (i.2 j)))

private theorem inner_tensorTarget (T : h →ₗᵢ[ℂ] h)
    (a b : TensorIndex h →₀ ℂ) :
    inner ℂ (tensorTarget h T a) (tensorTarget h T b) =
      inner ℂ (tensorSource h a) (tensorSource h b) := by
  classical
  have expand {F : Type _} [NormedAddCommGroup F] [InnerProductSpace ℂ F]
      (f g : TensorIndex h → F) :
      inner ℂ (∑ i ∈ a.support, a i • f i) (∑ j ∈ b.support, b j • g j) =
        ∑ j ∈ b.support, b j *
          ∑ i ∈ a.support, starRingEnd ℂ (a i) * inner ℂ (f i) (g j) := by
    simp only [sum_inner, inner_sum, inner_smul_left, inner_smul_right]
  simp only [tensorTarget, tensorSource, Finsupp.linearCombination_apply, Finsupp.sum]
  refine (expand (F := BoseFockSpace h) _ _).trans
    (Eq.trans ?_ (expand (F := BoseFockSpace h) _ _).symm)
  apply Finset.sum_congr rfl
  intro j _
  apply congrArg (fun z : ℂ => b j * z)
  apply Finset.sum_congr rfl
  intro i _
  exact congrArg (fun z : ℂ => starRingEnd ℂ (a i) * z)
    (FockIsometricIntertwiner.inner_pureFock_map h T i.1 j.1 i.2 j.2)

private theorem norm_tensorTarget (T : h →ₗᵢ[ℂ] h) (a : TensorIndex h →₀ ℂ) :
    ‖tensorTarget h T a‖ = ‖tensorSource h a‖ := by
  exact (norm_eq_sqrt_re_inner (𝕜 := ℂ) (E := BoseFockSpace h) (tensorTarget h T a)).trans
    ((congrArg (fun z : ℂ => Real.sqrt z.re) (inner_tensorTarget h T a a)).trans
      (norm_eq_sqrt_re_inner (𝕜 := ℂ) (E := BoseFockSpace h) (tensorSource h a)).symm)

private theorem denseRange_tensorSource : DenseRange (tensorSource h) := by
  have he : LinearMap.range (tensorSource h) = FockIsometricIntertwiner.pureSpan h Set.univ := by
    rw [tensorSource, Finsupp.range_linearCombination]
    congr 1
    ext x
    constructor
    · rintro ⟨⟨n, v⟩, rfl⟩
      exact ⟨n, v, fun _ => Set.mem_univ _, rfl⟩
    · rintro ⟨n, v, _, rfl⟩
      exact ⟨⟨n, v⟩, rfl⟩
  change Dense (Set.range (tensorSource h))
  change Dense ((LinearMap.range (tensorSource h)) : Set (BoseFockSpace h))
  rw [he]
  apply FockIsometricIntertwiner.dense_pureSpan
  simp only [Submodule.span_univ, Submodule.top_coe]
  exact dense_univ

/-- The actual continuous second quantization of a one-particle isometry. -/
def secondQuantization (T : h →ₗᵢ[ℂ] h) : BoseFockSpace h →L[ℂ] BoseFockSpace h :=
  (tensorTarget h T).extendOfNorm (tensorSource h)

private theorem secondQuantization_tensorSource (T : h →ₗᵢ[ℂ] h)
    (a : TensorIndex h →₀ ℂ) :
    secondQuantization h T (tensorSource h a) = tensorTarget h T a := by
  apply LinearMap.extendOfNorm_eq (denseRange_tensorSource h)
  exact ⟨1, fun a => by simp only [one_mul, norm_tensorTarget, le_refl]⟩

/-- Every pure tensor is mapped by applying `T` to each of its factors. -/
theorem secondQuantization_pureFock (T : h →ₗᵢ[ℂ] h)
    (n : ℕ) (v : Fin n → h) :
    secondQuantization h T (pureFock h n v) = pureFock h n (fun i => T (v i)) := by
  simpa only [tensorSource, tensorTarget, Finsupp.linearCombination_single, one_smul] using
    secondQuantization_tensorSource h T (Finsupp.single ⟨n, v⟩ 1)

/-- The constructed map preserves the full Fock inner product. -/
theorem secondQuantization_inner (T : h →ₗᵢ[ℂ] h) (x y : BoseFockSpace h) :
    inner ℂ (secondQuantization h T x) (secondQuantization h T y) = inner ℂ x y := by
  refine (denseRange_tensorSource h).induction_on₂ (isClosed_eq (by fun_prop)
    (by fun_prop)) ?_ x y
  intro a b
  rw [secondQuantization_tensorSource, secondQuantization_tensorSource, inner_tensorTarget]

/-- Second quantization is an isometry, without requiring surjectivity of `T`. -/
theorem secondQuantization_isometry (T : h →ₗᵢ[ℂ] h) :
    Isometry (secondQuantization h T) :=
  ((secondQuantization h T).toLinearMap.isometryOfInner
    (secondQuantization_inner h T)).isometry

/-- The zero-particle sector is fixed exactly. -/
@[simp] theorem secondQuantization_vacuum (T : h →ₗᵢ[ℂ] h) :
    secondQuantization h T (vacuum h) = vacuum h := by
  simpa only [pureFock_zero] using secondQuantization_pureFock h T 0 Fin.elim0

/-- Bounded maps out of Fock space are determined by their pure-tensor values. -/
theorem continuousLinearMap_ext_pureFock {F : Type*} [NormedAddCommGroup F]
    [NormedSpace ℂ F] (A B : BoseFockSpace h →L[ℂ] F)
    (hab : ∀ n v, A (pureFock h n v) = B (pureFock h n v)) : A = B := by
  have hd := FockIsometricIntertwiner.dense_pureSpan h Set.univ
    (by simpa only [Submodule.span_univ, Submodule.top_coe] using
      (dense_univ : Dense (Set.univ : Set h)))
  apply DFunLike.ext
  exact congrFun (Continuous.ext_on hd A.continuous B.continuous
    (LinearMap.eqOn_span' (f := A.toLinearMap) (g := B.toLinearMap)
      (by rintro x ⟨n, v, _, rfl⟩; exact hab n v)))

/-- Functoriality on arbitrary one-particle isometries. -/
theorem secondQuantization_comp (S T : h →ₗᵢ[ℂ] h) :
    secondQuantization h (S.comp T) =
      (secondQuantization h S).comp (secondQuantization h T) := by
  apply continuousLinearMap_ext_pureFock
  intro n v
  simp only [ContinuousLinearMap.comp_apply, secondQuantization_pureFock]
  rfl

@[simp] theorem secondQuantization_id :
    secondQuantization h (LinearIsometry.id : h →ₗᵢ[ℂ] h) =
      ContinuousLinearMap.id ℂ (BoseFockSpace h) := by
  apply continuousLinearMap_ext_pureFock
  intro n v
  simp only [secondQuantization_pureFock, LinearIsometry.id_apply,
    ContinuousLinearMap.id_apply]

/-- Bounded maps out of a completed sector are determined by pure tensors.
    The algebraic symmetric power is used only as a dense subspace. -/
theorem continuousLinearMap_ext_pureTensor (n : ℕ) {F : Type*}
    [NormedAddCommGroup F] [NormedSpace ℂ F]
    (A B : BosonNParticleSpace h n →L[ℂ] F)
    (hab : ∀ v, A (pureTensor h n v) = B (pureTensor h n v)) : A = B := by
  apply ContinuousLinearMap.ext
  intro y
  refine UniformSpace.Completion.induction_on y
    (isClosed_eq A.continuous B.continuous) (fun a => ?_)
  let C := A.comp (UniformSpace.Completion.toComplL :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n)
  let D := B.comp (UniformSpace.Completion.toComplL :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpace h n)
  have htop : (Submodule.span ℂ (Set.range
      (fun v : Fin n → h => (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h n))) :
      Submodule ℂ (BosonNParticleSpaceAlg h n)) = ⊤ :=
    SymmetricPower.span_tprod_eq_top ℂ (Fin n) h
  have he : C.toLinearMap = D.toLinearMap :=
    LinearMap.ext_on_range htop hab
  exact DFunLike.congr_fun he a

/-- The bounded map induced on a fixed completed particle sector. -/
def secondQuantizationSector (T : h →ₗᵢ[ℂ] h) (n : ℕ) :
    BosonNParticleSpace h n →L[ℂ] BosonNParticleSpace h n :=
  (lp.evalCLM ℂ (fun i => BosonNParticleSpace h i) 2 n).comp
    ((secondQuantization h T).comp
      (lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace h i) 2 n))

theorem secondQuantizationSector_pureTensor (T : h →ₗᵢ[ℂ] h)
    (n : ℕ) (v : Fin n → h) :
    secondQuantizationSector h T n (pureTensor h n v) =
      pureTensor h n (fun i => T (v i)) := by
  change (secondQuantization h T (pureFock h n v)).1 n = _
  rw [secondQuantization_pureFock, pureFock_apply]
  exact lp.single_apply_self 2 n _

/-- The extension preserves each completed sector, not only algebraic tensors. -/
theorem secondQuantization_single (T : h →ₗᵢ[ℂ] h) (n : ℕ)
    (y : BosonNParticleSpace h n) :
    secondQuantization h T (lp.single 2 n y) =
      lp.single 2 n (secondQuantizationSector h T n y) := by
  let J := lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace h i) 2 n
  have he : (secondQuantization h T).comp J = J.comp (secondQuantizationSector h T n) := by
    apply continuousLinearMap_ext_pureTensor
    intro v
    change secondQuantization h T (pureFock h n v) =
      lp.single 2 n (secondQuantizationSector h T n (pureTensor h n v))
    rw [secondQuantization_pureFock, secondQuantizationSector_pureTensor, pureFock_apply]
  exact DFunLike.congr_fun he y

/-- Exact component formula on every Fock vector, including infinite sectors. -/
theorem secondQuantization_apply (T : h →ₗᵢ[ℂ] h) (x : BoseFockSpace h) (n : ℕ) :
    (secondQuantization h T x).1 n = secondQuantizationSector h T n (x.1 n) := by
  let E := lp.evalCLM ℂ (fun i => BosonNParticleSpace h i) 2 n
  have he : E.comp (secondQuantization h T) = (secondQuantizationSector h T n).comp E := by
    apply continuousLinearMap_ext_pureFock
    intro m v
    change (secondQuantization h T (pureFock h m v)).1 n =
      secondQuantizationSector h T n ((pureFock h m v).1 n)
    rw [secondQuantization_pureFock, pureFock_apply, pureFock_apply]
    by_cases hn : n = m
    · subst n
      rw [lp.single_apply_self, lp.single_apply_self, secondQuantizationSector_pureTensor]
    · rw [lp.single_apply_ne 2 m _ hn, lp.single_apply_ne 2 m _ hn, map_zero]
  exact DFunLike.congr_fun he x

/-- Every finite-particle vector remains finite-particle under second quantization. -/
theorem secondQuantization_mem_finiteParticle (T : h →ₗᵢ[ℂ] h)
    {x : BoseFockSpace h} (hx : x ∈ finiteParticle h) :
    secondQuantization h T x ∈ finiteParticle h := by
  obtain ⟨N, hN⟩ := hx
  refine ⟨N, fun n hn => ?_⟩
  rw [secondQuantization_apply, hN n hn, map_zero]

/-- Creation intertwines on each entire completed sector. -/
theorem secondQuantizationSector_creationH (T : h →ₗᵢ[ℂ] h) (f : h) (n : ℕ)
    (y : BosonNParticleSpace h n) :
    secondQuantizationSector h T (n + 1) (creationH h f n y) =
      creationH h (T f) n (secondQuantizationSector h T n y) := by
  have he : (secondQuantizationSector h T (n + 1)).comp (creationH h f n) =
      (creationH h (T f) n).comp (secondQuantizationSector h T n) := by
    apply continuousLinearMap_ext_pureTensor
    intro v
    simp only [ContinuousLinearMap.comp_apply, creationH_pureTensor,
      secondQuantizationSector_pureTensor]
    congr 1
    funext i
    exact Fin.cases rfl (fun _ => rfl) i
  exact DFunLike.congr_fun he y

/-- Annihilation intertwines because `T` preserves the contraction coefficients. -/
theorem secondQuantizationSector_annihilationH (T : h →ₗᵢ[ℂ] h) (f : h) (n : ℕ)
    (y : BosonNParticleSpace h (n + 1)) :
    secondQuantizationSector h T n (annihilationH h f n y) =
      annihilationH h (T f) n (secondQuantizationSector h T (n + 1) y) := by
  have he : (secondQuantizationSector h T n).comp (annihilationH h f n) =
      (annihilationH h (T f) n).comp (secondQuantizationSector h T (n + 1)) := by
    apply continuousLinearMap_ext_pureTensor
    intro v
    simp only [ContinuousLinearMap.comp_apply, annihilationH_pureTensor,
      secondQuantizationSector_pureTensor, map_sum, map_smul, T.inner_map_map]
  exact DFunLike.congr_fun he y

/-- Exact creation covariance on the genuine finite-particle domain. -/
theorem secondQuantization_creation (T : h →ₗᵢ[ℂ] h) (f : h)
    {x : BoseFockSpace h} (hx : x ∈ finiteParticle h) :
    secondQuantization h T (creation h f x) = creation h (T f) (secondQuantization h T x) := by
  apply Subtype.ext
  funext n
  rw [secondQuantization_apply]
  cases n with
  | zero => rw [creation_sector0, map_zero, creation_sector0]
  | succ n =>
    rw [DomainEscaper.creation_coe_succ f x hx,
      DomainEscaper.creation_coe_succ (T f) _ (secondQuantization_mem_finiteParticle h T hx),
      secondQuantization_apply, secondQuantizationSector_creationH]

/-- Exact annihilation covariance on the genuine finite-particle domain. -/
theorem secondQuantization_annihilation (T : h →ₗᵢ[ℂ] h) (f : h)
    {x : BoseFockSpace h} (hx : x ∈ finiteParticle h) :
    secondQuantization h T (annihilation h f x) =
      annihilation h (T f) (secondQuantization h T x) := by
  apply Subtype.ext
  funext n
  rw [secondQuantization_apply, DomainEscaper.annihilation_coe f x hx,
    DomainEscaper.annihilation_coe (T f) _ (secondQuantization_mem_finiteParticle h T hx),
    secondQuantization_apply, secondQuantizationSector_annihilationH]

/-- Second quantization intertwines Segal fields on all completed
    finite-particle vectors. No pre-existing covariance map is assumed. -/
theorem secondQuantization_segalField (T : h →ₗᵢ[ℂ] h) (f : h)
    {x : BoseFockSpace h} (hx : x ∈ finiteParticle h) :
    secondQuantization h T (segalField f x) =
      segalField (T f) (secondQuantization h T x) := by
  change secondQuantization h T (annihilation h f x + creation h f x) =
    annihilation h (T f) (secondQuantization h T x) +
      creation h (T f) (secondQuantization h T x)
  rw [map_add, secondQuantization_annihilation h T f hx,
    secondQuantization_creation h T f hx]

/-- Scalar multiplication by a unit-modulus complex number, bundled as an isometry. -/
def scalarPhaseIsometry (c : ℂ) (hc : ‖c‖ = 1) : h →ₗᵢ[ℂ] h where
  toLinearMap := c • LinearMap.id
  norm_map' x := by simp [norm_smul, hc]

/-- On the `n`-particle sector a scalar phase acquires its genuine `n`th power. -/
theorem secondQuantization_scalarPhase_pureFock (c : ℂ) (hc : ‖c‖ = 1)
    (n : ℕ) (v : Fin n → h) :
    secondQuantization h (scalarPhaseIsometry h c hc) (pureFock h n v) =
      c ^ n • pureFock h n v := by
  rw [secondQuantization_pureFock]
  change pureFock h n (fun i => c • v i) = _
  rw [(pureFock h n).map_smul_univ (fun _ => c) v]
  simp


/-- A quarter-turn on one-particle space acts by `I` on a normalized nonzero
    one-particle Fock vector. It is genuinely different from the identity. -/
theorem quarterTurn_oneParticle_control :
    let x := pureFock ℂ 1 (fun _ => (1 : ℂ))
    ‖x‖ = 1 ∧
      secondQuantization ℂ (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) x =
        Complex.I • x ∧
      secondQuantization ℂ (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) x ≠ x := by
  dsimp only
  let x := pureFock ℂ 1 (fun _ => (1 : ℂ))
  have hn : ‖x‖ = 1 := by
    change ‖pureFock ℂ 1 (fun _ => (1 : ℂ))‖ = 1
    rw [← segalWord_singleton]
    exact (segalField_vacuum_norm (1 : ℂ)).trans norm_one
  have ha : secondQuantization ℂ (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) x =
      Complex.I • x := by
    simpa only [pow_one] using
      secondQuantization_scalarPhase_pureFock ℂ Complex.I Complex.norm_I 1 (fun _ => 1)
  refine ⟨hn, ha, ?_⟩
  intro he
  have hi := congrArg (fun y => inner ℂ x y) (ha.symm.trans he)
  change inner ℂ x (Complex.I • x) = inner ℂ x x at hi
  have hself : inner ℂ x x = 1 := by
    exact (inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (E := BoseFockSpace ℂ) x).trans
      (by norm_num [hn])
  have heq := ((congrArg (fun z : ℂ => Complex.I * z) hself).symm.trans
    ((inner_smul_right (𝕜 := ℂ) (E := BoseFockSpace ℂ) x x Complex.I).symm.trans hi)).trans hself
  have him := congrArg Complex.im heq
  norm_num at him

/-- Two genuine particles acquire the square of the phase, so a quarter-turn
    changes the sign of a nonzero two-particle vector. -/
theorem quarterTurn_twoParticle_control :
    let x := pureFock ℂ 2 (fun _ => (1 : ℂ))
    x ≠ 0 ∧
      secondQuantization ℂ (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) x = -x := by
  dsimp only
  have h1 : pureFock ℂ 1 (fun _ => (1 : ℂ)) ≠ 0 := by
    intro hz
    have hn := quarterTurn_oneParticle_control.1
    rw [hz, norm_zero] at hn
    norm_num at hn
  have h2 : pureFock ℂ 2 (fun _ => (1 : ℂ)) ≠ 0 := by
    intro hz
    have ha := annihilation_pureFock_succ ℂ (1 : ℂ) 1 (fun _ => (1 : ℂ))
    rw [hz, annihilation_zero] at ha
    have he : (2 : ℂ) • pureFock ℂ 1 (fun _ => (1 : ℂ)) = 0 := by
      have hsum : pureFock ℂ 1 (fun _ => (1 : ℂ)) +
          pureFock ℂ 1 (fun _ => (1 : ℂ)) = 0 := by
        have hunit : inner ℂ (1 : ℂ) (1 : ℂ) = 1 := by norm_num
        have ha' := ha.symm
        change (∑ j : Fin 2, inner ℂ (1 : ℂ) (1 : ℂ) •
          pureFock ℂ 1 (fun _ => (1 : ℂ))) = 0 at ha'
        simpa only [Fin.sum_univ_two, hunit, one_smul] using ha'
      exact (two_smul ℂ (pureFock ℂ 1 (fun _ => (1 : ℂ)))).trans hsum
    exact h1 ((smul_eq_zero.mp he).resolve_left (by norm_num))
  refine ⟨h2, ?_⟩
  simpa only [Complex.I_sq, neg_one_smul] using
    secondQuantization_scalarPhase_pureFock ℂ Complex.I Complex.norm_I 2 (fun _ => 1)

/-- Covariance is instantiated at a nonzero field and nonzero one-particle
    input; the annihilation contraction is retained along with creation. -/
theorem quarterTurn_segal_control :
    secondQuantization ℂ (scalarPhaseIsometry ℂ Complex.I Complex.norm_I)
        (segalField (1 : ℂ) (pureFock ℂ 1 (fun _ => (1 : ℂ)))) =
      segalField Complex.I
        (Complex.I • pureFock ℂ 1 (fun _ => (1 : ℂ))) := by
  have he := secondQuantization_segalField ℂ
    (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) (1 : ℂ)
    (pureFock_mem_finiteParticle ℂ 1 (fun _ => (1 : ℂ)))
  rw [quarterTurn_oneParticle_control.2.1] at he
  simpa [scalarPhaseIsometry] using he

#check secondQuantization
#check secondQuantization_pureFock
assert_pure_kernel secondQuantization
assert_pure_kernel secondQuantization_pureFock
assert_pure_kernel secondQuantization_inner
assert_pure_kernel secondQuantization_isometry
assert_pure_kernel secondQuantization_vacuum
assert_pure_kernel secondQuantization_comp
assert_pure_kernel secondQuantization_id
assert_pure_kernel continuousLinearMap_ext_pureFock
assert_pure_kernel continuousLinearMap_ext_pureTensor
assert_pure_kernel secondQuantization_apply
assert_pure_kernel secondQuantization_mem_finiteParticle
assert_pure_kernel secondQuantizationSector_creationH
assert_pure_kernel secondQuantizationSector_annihilationH
assert_pure_kernel secondQuantization_creation
assert_pure_kernel secondQuantization_annihilation
assert_pure_kernel secondQuantization_segalField
assert_pure_kernel secondQuantization_scalarPhase_pureFock
assert_pure_kernel quarterTurn_oneParticle_control
assert_pure_kernel quarterTurn_twoParticle_control
assert_pure_kernel quarterTurn_segal_control
#check secondQuantization_segalField
#check secondQuantization_comp
#print axioms secondQuantization
#print axioms secondQuantization_segalField

end PhysProof.BoseFockSpace
