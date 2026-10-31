import PhysProof.Physics.QFT.FreeField.SegalFieldLocalAlgebras
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryPoincare

/-!
# Covariance of the actual Segal algebras

The earned finite-core intertwining identifies the actual Stone orbit series.
Density and time subdivision extend covariance to all Fock vectors and times;
unitary conjugation then transports star generation and norm closure. The
free-field specialization uses the explicit public Poincare representation and
its actual inverse-affine action on real Schwartz tests. It does not identify
the private historical ScalarField representation or reconstruct a generic theory.
-/

noncomputable section

namespace PhysProof.BoseFockSpace

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Actual finite-core intertwining iterates without leaving that core. -/
theorem secondQuantization_iteratedSegalField (T : h →ₗᵢ[ℂ] h) (f : h)
    {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    secondQuantization h T (iteratedSegalField f Ψ n) =
      iteratedSegalField (T f) (secondQuantization h T Ψ) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [iteratedSegalField, secondQuantization_segalField h T f
      (iteratedSegalField_mem f hΨ n), ih, iteratedSegalField]

/-- Local actual group covariance follows from the two earned convergent orbit series. -/
theorem secondQuantization_segalUnitaryGroup_local (T : h →ₗᵢ[ℂ] h) (f : h)
    (t : ℝ) (ht : |t| < segalAnalyticRadius f / 2) (Ψ : BoseFockSpace h) :
    secondQuantization h T (((segalUnitaryGroup f).U t).toClm Ψ) =
      ((segalUnitaryGroup (T f)).U t).toClm (secondQuantization h T Ψ) := by
  have hr : segalAnalyticRadius (T f) = segalAnalyticRadius f := by
    simp only [segalAnalyticRadius, T.norm_map]
  have hcore (Ψ : BoseFockSpace h) (hΨ : Ψ ∈ finiteParticle h) :
      secondQuantization h T (((segalUnitaryGroup f).U t).toClm Ψ) =
        ((segalUnitaryGroup (T f)).U t).toClm (secondQuantization h T Ψ) := by
    have hs := (secondQuantization h T).hasSum (segalUnitaryGroup_hasSum f Ψ hΨ t ht)
    simp only [map_smul, secondQuantization_iteratedSegalField T f hΨ] at hs
    exact hs.unique (segalUnitaryGroup_hasSum (T f) (secondQuantization h T Ψ)
      (secondQuantization_mem_finiteParticle h T hΨ) t (hr ▸ ht))
  have he : (secondQuantization h T).comp ((segalUnitaryGroup f).U t).toClm =
      ((segalUnitaryGroup (T f)).U t).toClm.comp (secondQuantization h T) := by
    apply ContinuousLinearMap.ext_on (s := (finiteParticle h : Set (BoseFockSpace h)))
    · rw [Submodule.span_eq]
      exact finiteParticle_dense h
    · exact hcore
  exact DFunLike.congr_fun he Ψ

/-- Covariance on all completed Fock vectors and all real times.
No exponential preservation of the finite-particle core is assumed. -/
theorem secondQuantization_segalUnitaryGroup (T : h →ₗᵢ[ℂ] h) (f : h)
    (t : ℝ) (Ψ : BoseFockSpace h) :
    secondQuantization h T (((segalUnitaryGroup f).U t).toClm Ψ) =
      ((segalUnitaryGroup (T f)).U t).toClm (secondQuantization h T Ψ) := by
  have hr := half_pos (segalAnalyticRadius_pos f)
  obtain ⟨n, hn⟩ := exists_nat_gt (|t| / (segalAnalyticRadius f / 2))
  have hn0 : (0 : ℝ) < n := lt_of_le_of_lt (div_nonneg (abs_nonneg t) hr.le) hn
  have ht : |t / (n : ℝ)| < segalAnalyticRadius f / 2 := by
    rw [abs_div, abs_of_pos hn0, div_lt_iff₀ hn0]
    simpa only [mul_comm] using (div_lt_iff₀ hr).mp hn
  have hc : Function.Semiconj (secondQuantization h T)
      (fun Φ => ((segalUnitaryGroup f).U (t / n)).toClm Φ)
      (fun Φ => ((segalUnitaryGroup (T f)).U (t / n)).toClm Φ) :=
    secondQuantization_segalUnitaryGroup_local T f (t / n) ht
  simpa only [segalUnitaryGroup_iterate, mul_div_cancel₀ _ (ne_of_gt hn0)] using
    hc.iterate_right n Ψ

/-- The actual second quantization of an invertible isometry is an isometry equivalence. -/
def secondQuantizationEquiv (T : h ≃ₗᵢ[ℂ] h) :
    BoseFockSpace h ≃ₗᵢ[ℂ] BoseFockSpace h where
  toLinearEquiv :=
    { (secondQuantization h T.toLinearIsometry).toLinearMap with
      invFun := secondQuantization h T.symm.toLinearIsometry
      left_inv := by
        intro Ψ
        change ((secondQuantization h T.symm.toLinearIsometry).comp
          (secondQuantization h T.toLinearIsometry)) Ψ = Ψ
        rw [← secondQuantization_comp]
        have he : T.symm.toLinearIsometry.comp T.toLinearIsometry = LinearIsometry.id := by
          ext x
          exact T.symm_apply_apply x
        rw [he, secondQuantization_id, ContinuousLinearMap.id_apply]
      right_inv := by
        intro Ψ
        change ((secondQuantization h T.toLinearIsometry).comp
          (secondQuantization h T.symm.toLinearIsometry)) Ψ = Ψ
        rw [← secondQuantization_comp]
        have he : T.toLinearIsometry.comp T.symm.toLinearIsometry = LinearIsometry.id := by
          ext x
          exact T.apply_symm_apply x
        rw [he, secondQuantization_id, ContinuousLinearMap.id_apply] }
  norm_map' Ψ :=
    ((secondQuantization h T.toLinearIsometry).toLinearMap.isometryOfInner
      (secondQuantization_inner h T.toLinearIsometry)).norm_map Ψ

@[simp] theorem secondQuantizationEquiv_apply (T : h ≃ₗᵢ[ℂ] h) (Ψ : BoseFockSpace h) :
    secondQuantizationEquiv T Ψ = secondQuantization h T.toLinearIsometry Ψ := rfl

@[simp] theorem secondQuantizationEquiv_symm_apply (T : h ≃ₗᵢ[ℂ] h) (Ψ : BoseFockSpace h) :
    (secondQuantizationEquiv T).symm Ψ =
      secondQuantization h T.symm.toLinearIsometry Ψ := rfl

/-- Unitary conjugation sends the actual group to the transformed-smearing group. -/
theorem secondQuantizationEquiv_conj_segalUnitaryGroup (T : h ≃ₗᵢ[ℂ] h) (f : h) (t : ℝ) :
    (secondQuantizationEquiv T).conjStarAlgEquiv ((segalUnitaryGroup f).U t).toClm =
      ((segalUnitaryGroup (T f)).U t).toClm := by
  ext Ψ
  change secondQuantization h T.toLinearIsometry
    (((segalUnitaryGroup f).U t).toClm ((secondQuantizationEquiv T).symm Ψ)) = _
  rw [secondQuantization_segalUnitaryGroup]
  change ((segalUnitaryGroup (T f)).U t).toClm
    (secondQuantizationEquiv T ((secondQuantizationEquiv T).symm Ψ)) = _
  rw [LinearIsometryEquiv.apply_symm_apply]

/-- The generator image is exact in both directions. -/
theorem secondQuantizationEquiv_generators (T : h ≃ₗᵢ[ℂ] h) (K : Set h) :
    (secondQuantizationEquiv T).conjStarAlgEquiv '' segalUnitaryGenerators K =
      segalUnitaryGenerators (T '' K) := by
  ext A
  constructor
  · rintro ⟨B, ⟨f, hf, t, rfl⟩, rfl⟩
    exact ⟨T f, ⟨f, hf, rfl⟩, t, secondQuantizationEquiv_conj_segalUnitaryGroup T f t⟩
  · rintro ⟨_, ⟨f, hf, rfl⟩, t, rfl⟩
    exact ⟨_, ⟨f, hf, t, rfl⟩, secondQuantizationEquiv_conj_segalUnitaryGroup T f t⟩

instance {R A B : Type*} [CommSemiring R] [Semiring A] [Algebra R A] [Star A]
    [Semiring B] [Algebra R B] [Star B] : Coe (A ≃⋆ₐ[R] B) (A →⋆ₐ[R] B) :=
  ⟨StarAlgEquiv.toStarAlgHom⟩

/-- Conjugation transports the actual norm-closed generated algebra. -/
theorem segalLocalAlgebra_covariance (T : h ≃ₗᵢ[ℂ] h) (K : Set h) :
    (segalLocalAlgebra K).map ((secondQuantizationEquiv T).conjStarAlgEquiv : _ →⋆ₐ[ℂ] _) =
      segalLocalAlgebra (T '' K) := by
  let e := secondQuantizationEquiv T
  have hc : Continuous e.conjStarAlgEquiv :=
    e.toContinuousLinearEquiv.conjContinuousAlgEquiv.continuous
  have hcl : IsClosedMap e.conjStarAlgEquiv :=
    e.toContinuousLinearEquiv.conjContinuousAlgEquiv.toHomeomorph.isClosedMap
  unfold segalLocalAlgebra
  rw [← StarSubalgebra.topologicalClosure_map _ _ hcl hc, StarAlgHom.map_adjoin]
  exact congrArg (fun S : Set (BoseFockSpace h →L[ℂ] BoseFockSpace h) =>
    (StarAlgebra.adjoin ℂ S).topologicalClosure) (secondQuantizationEquiv_generators T K)

/-- The covariance law acts on a moved nonzero one-particle vector and a nonscalar generator. -/
theorem quarterTurn_covariance_control :
    let T := scalarPhaseIsometry ℂ Complex.I Complex.norm_I
    let x := pureFock ℂ 1 (fun _ => (1 : ℂ))
    ‖x‖ = 1 ∧ secondQuantization ℂ T x ≠ x ∧
      (∀ (t : ℝ) (Ψ : BoseFockSpace ℂ),
        secondQuantization ℂ T (((segalUnitaryGroup (1 : ℂ)).U t).toClm Ψ) =
          ((segalUnitaryGroup Complex.I).U t).toClm (secondQuantization ℂ T Ψ)) ∧
      ∃ t : ℝ, t ≠ 0 ∧ ∀ c : ℂ, ((segalUnitaryGroup (1 : ℂ)).U t).toClm ≠
        c • ContinuousLinearMap.id ℂ (BoseFockSpace ℂ) := by
  dsimp only
  refine ⟨quarterTurn_oneParticle_control.1, quarterTurn_oneParticle_control.2.2, ?_, ?_⟩
  · intro t Ψ
    have hi : scalarPhaseIsometry ℂ Complex.I Complex.norm_I (1 : ℂ) = Complex.I := by
      change Complex.I * 1 = Complex.I
      exact mul_one _
    have he := secondQuantization_segalUnitaryGroup
      (scalarPhaseIsometry ℂ Complex.I Complex.norm_I) (1 : ℂ) t Ψ
    rw [hi] at he
    exact he
  · obtain ⟨t, ht, _, hn⟩ := segalUnitaryGroup_nonscalar_control (1 : ℂ) one_ne_zero
    exact ⟨t, ht, hn⟩

#check secondQuantization_segalUnitaryGroup
#check segalLocalAlgebra_covariance

assert_pure_kernel secondQuantization_iteratedSegalField
assert_pure_kernel secondQuantization_segalUnitaryGroup_local
assert_pure_kernel secondQuantization_segalUnitaryGroup
assert_pure_kernel secondQuantizationEquiv
assert_pure_kernel secondQuantizationEquiv_conj_segalUnitaryGroup
assert_pure_kernel secondQuantizationEquiv_generators
assert_pure_kernel segalLocalAlgebra_covariance
assert_pure_kernel quarterTurn_covariance_control

#print axioms secondQuantization_segalUnitaryGroup
#print axioms segalLocalAlgebra_covariance
#print axioms quarterTurn_covariance_control

end PhysProof.BoseFockSpace

namespace PhysProof.FreeScalarLocalAlgebras

open BoseFockSpace FockAntiunitary

/-- The explicit public one-particle action is invertible by its earned group law. -/
def poincareOneParticleEquiv (m : ℝ) (hm : 0 < m) (g : PoincareCover) :
    OneParticleSpace m hm ≃ₗᵢ[ℂ] OneParticleSpace m hm :=
  LinearIsometryEquiv.ofLinearIsometry (poincareOneParticle m hm g)
    (poincareOneParticle m hm g⁻¹).toLinearMap
    (by
      ext x
      change (poincareOneParticle m hm g).comp (poincareOneParticle m hm g⁻¹) x = x
      rw [← poincareOneParticle_mul, mul_inv_cancel, poincareOneParticle_one]
      rfl)
    (by
      ext x
      change (poincareOneParticle m hm g⁻¹).comp (poincareOneParticle m hm g) x = x
      rw [← poincareOneParticle_mul, inv_mul_cancel, poincareOneParticle_one]
      rfl)

@[simp] theorem poincareOneParticleEquiv_apply (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (x : OneParticleSpace m hm) :
    poincareOneParticleEquiv m hm g x = poincareOneParticle m hm g x := rfl

/-- The Fock equivalence is exactly the explicit public Poincare operator. -/
def poincareFockEquiv (m : ℝ) (hm : 0 < m) (g : PoincareCover) :
    ScalarFockSpace m hm ≃ₗᵢ[ℂ] ScalarFockSpace m hm :=
  secondQuantizationEquiv (poincareOneParticleEquiv m hm g)

@[simp] theorem poincareFockEquiv_apply (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (x : ScalarFockSpace m hm) :
    poincareFockEquiv m hm g x = poincare m hm g x := rfl

/-- The forward affine spacetime map and its actual inverse, in Euclidean coordinates. -/
def poincarePositionEquiv (g : PoincareCover) : PauliJordan.Position ≃ PauliJordan.Position where
  toFun x := WithLp.toLp 2 ((sl2c_to_lorentz g.2).val.mulVec (WithLp.ofLp x) + g.1)
  invFun x := WithLp.toLp 2 (poincareInverseCoordinate g (WithLp.ofLp x))
  left_inv := by
    intro x
    apply WithLp.ofLp_injective 2
    change ((sl2c_to_lorentz g.2)⁻¹).val.mulVec
      (((sl2c_to_lorentz g.2).val.mulVec (WithLp.ofLp x) + g.1) - g.1) = WithLp.ofLp x
    rw [add_sub_cancel_right, Matrix.mulVec_mulVec, ← RestrictedLorentzGroup.mul_val,
      inv_mul_cancel, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  right_inv := by
    intro x
    apply WithLp.ofLp_injective 2
    change (sl2c_to_lorentz g.2).val.mulVec
      (((sl2c_to_lorentz g.2)⁻¹).val.mulVec (WithLp.ofLp x - g.1)) + g.1 = WithLp.ofLp x
    rw [Matrix.mulVec_mulVec, ← RestrictedLorentzGroup.mul_val,
      mul_inv_cancel, RestrictedLorentzGroup.one_val, Matrix.one_mulVec, sub_add_cancel]

/-- Exact spacetime region transformation by `x ↦ Λx + a`. -/
def poincareRegion (g : PoincareCover) (O : Set PauliJordan.Position) :
    Set PauliJordan.Position := poincarePositionEquiv g '' O

/-- The original Schwartz action is exactly pullback by the inverse affine equivalence. -/
theorem poincareActTestFn_eq_inverse (g : PoincareCover) (f : SchwartzSpace4)
    (x : PauliJordan.Position) :
    poincareActTestFn g f x = f ((poincarePositionEquiv g).symm x) := rfl

/-- Equality of the actual supports, not merely a support inclusion hypothesis. -/
theorem support_poincareActTestFn (g : PoincareCover) (f : SchwartzSpace4) :
    Function.support (poincareActTestFn g f) = poincareRegion g (Function.support f) := by
  ext x
  constructor
  · intro hx
    exact ⟨(poincarePositionEquiv g).symm x, hx, (poincarePositionEquiv g).apply_symm_apply x⟩
  · rintro ⟨y, hy, rfl⟩
    change f ((poincarePositionEquiv g).symm (poincarePositionEquiv g y)) ≠ 0
    rw [Equiv.symm_apply_apply]
    exact hy

/-- Covariance identifies the localized real-test one-particle sets in both directions. -/
theorem localizedOneParticle_poincare (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (O : Set PauliJordan.Position) :
    poincareOneParticleEquiv m hm g '' localizedOneParticle m hm O =
      localizedOneParticle m hm (poincareRegion g O) := by
  ext v
  constructor
  · rintro ⟨u, ⟨f, hf, rfl⟩, rfl⟩
    refine ⟨poincareActTestFn g f, ?_, poincareOneParticle_restriction m hm g f⟩
    rw [support_poincareActTestFn]
    exact Set.image_mono hf
  · rintro ⟨f, hf, rfl⟩
    refine ⟨massShellRestriction m hm (poincareActTestFn g⁻¹ f),
      ⟨poincareActTestFn g⁻¹ f, ?_, rfl⟩, ?_⟩
    · intro x hx
      have he : poincareActTestFn g (poincareActTestFn g⁻¹ f)
          (poincarePositionEquiv g x) = poincareActTestFn g⁻¹ f x := by
        rw [poincareActTestFn_eq_inverse, Equiv.symm_apply_apply]
      have hfx : f (poincarePositionEquiv g x) ≠ 0 := by
        rw [poincareActTestFn_act_inv] at he
        exact he.symm ▸ hx
      obtain ⟨y, hy, hxy⟩ := hf hfx
      exact (poincarePositionEquiv g).injective hxy ▸ hy
    · change poincareOneParticle m hm g
        (massShellRestriction m hm (poincareActTestFn g⁻¹ f)) = massShellRestriction m hm f
      rw [poincareOneParticle_restriction, poincareActTestFn_act_inv]

/-- Actual Poincare conjugation carries the norm-closed algebra to the transformed region. -/
theorem covariance (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (O : Set PauliJordan.Position) :
    (algebra m hm O).map ((poincareFockEquiv m hm g).conjStarAlgEquiv : _ →⋆ₐ[ℂ] _) =
      algebra m hm (poincareRegion g O) := by
  have he := segalLocalAlgebra_covariance (poincareOneParticleEquiv m hm g)
    (localizedOneParticle m hm O)
  rw [localizedOneParticle_poincare] at he
  exact he

/-- A genuine nonzero time translation moves the singleton origin to a distinct region. -/
theorem translated_origin_control :
    poincareRegion ((Pi.single 0 2 : MinkowskiSpace), (1 : SL2C)) {0} =
      {WithLp.toLp 2 (Pi.single 0 2 : MinkowskiSpace)} ∧
    poincareRegion ((Pi.single 0 2 : MinkowskiSpace), (1 : SL2C)) {0} ≠ {0} := by
  constructor
  · simp [poincareRegion, poincarePositionEquiv]
  · intro he
    have hx : WithLp.toLp 2 (Pi.single 0 2 : MinkowskiSpace) ∈
        poincareRegion ((Pi.single 0 2 : MinkowskiSpace), (1 : SL2C)) {0} := by
      exact ⟨0, Set.mem_singleton 0, by simp [poincarePositionEquiv]⟩
    rw [he] at hx
    have hz : WithLp.toLp 2 (Pi.single 0 2 : MinkowskiSpace) = (0 : PauliJordan.Position) := hx
    have hc := congrArg (fun x : PauliJordan.Position => WithLp.ofLp x 0) hz
    norm_num at hc

/-- Nonzero actual real-test restrictions stay nonzero under every constructed transformation. -/
theorem nonzero_transformed_mode_control (m : ℝ) (hm : 0 < m) (g : PoincareCover) :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      massShellRestriction m hm (poincareActTestFn g f) ≠ 0 := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  refine ⟨f, hf, ?_⟩
  rw [← poincareOneParticle_restriction]
  intro he
  apply hf
  apply (poincareOneParticle m hm g).injective
  simpa only [map_zero] using he

#check covariance

assert_pure_kernel poincareOneParticleEquiv
assert_pure_kernel poincareFockEquiv
assert_pure_kernel poincareFockEquiv_apply
assert_pure_kernel poincarePositionEquiv
assert_pure_kernel poincareRegion
assert_pure_kernel poincareActTestFn_eq_inverse
assert_pure_kernel support_poincareActTestFn
assert_pure_kernel localizedOneParticle_poincare
assert_pure_kernel covariance
assert_pure_kernel translated_origin_control
assert_pure_kernel nonzero_transformed_mode_control

#print axioms localizedOneParticle_poincare
#print axioms covariance
#print axioms nonzero_transformed_mode_control

end PhysProof.FreeScalarLocalAlgebras
