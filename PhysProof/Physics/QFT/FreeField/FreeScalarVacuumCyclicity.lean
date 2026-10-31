import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet

/-!
# Cyclicity of the actual global free-scalar vacuum algebra

The closure of the evaluation range at the vacuum is invariant under every
bounded operator in the generated algebra. At finite-particle vectors only, the earned
Stone derivative then places the Segal-field action in that closure.
Induction gives all allowed Segal words, whose density follows from the actual
complex span density of real-test mass-shell restrictions.

This proves global vacuum cyclicity. It does not assert local Reeh–Schlieder,
positive energy, generic reconstruction, or equality with the private historical
ScalarField representation. The scalar bottom algebra fails the same cyclicity
test in the actual positive-mass model, witnessed by a nonzero one-particle
excitation orthogonal to the vacuum.
-/

noncomputable section

namespace PhysProof.VacuumAlgebraCyclicity

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Actual evaluation of bounded algebra operators at the specified vector. -/
def evaluation (A : StarSubalgebra ℂ (H →L[ℂ] H)) (Ω : H) : A →L[ℂ] H where
  toFun B := (B : H →L[ℂ] H) Ω
  map_add' B C := by
    change ((B : H →L[ℂ] H) + (C : H →L[ℂ] H)) Ω = _
    exact ContinuousLinearMap.add_apply _ _ _
  map_smul' c B := by
    change (c • (B : H →L[ℂ] H)) Ω = _
    exact ContinuousLinearMap.smul_apply _ _ _
  cont := (ContinuousLinearMap.apply ℂ H Ω).continuous.comp continuous_subtype_val

/-- The closure of the actual evaluation range, already a complex submodule. -/
def closedOrbit (A : StarSubalgebra ℂ (H →L[ℂ] H)) (Ω : H) : Submodule ℂ H :=
  (evaluation A Ω).toLinearMap.range.topologicalClosure

#check evaluation
#check closedOrbit

theorem mem_closedOrbit (A : StarSubalgebra ℂ (H →L[ℂ] H)) (Ω : H) :
    Ω ∈ closedOrbit A Ω := by
  apply Submodule.le_topologicalClosure
  exact ⟨1, rfl⟩

/-- Bounded algebra invariance extends from the evaluation range to its closure. -/
theorem map_mem_closedOrbit (A : StarSubalgebra ℂ (H →L[ℂ] H)) (Ω : H)
    (B : A) {x : H} (hx : x ∈ closedOrbit A Ω) :
    (B : H →L[ℂ] H) x ∈ closedOrbit A Ω := by
  have hr : (evaluation A Ω).toLinearMap.range ∈
      Module.End.invtSubmodule (B : H →L[ℂ] H) := by
    rw [Module.End.mem_invtSubmodule_iff_forall_mem_of_mem]
    rintro y ⟨C, rfl⟩
    exact ⟨B * C, rfl⟩
  exact (Module.End.mem_invtSubmodule_iff_forall_mem_of_mem _).mp
    (Submodule.topologicalClosure_mem_invtSubmodule hr) x hx

/-- A nonzero orthogonal direction obstructs cyclicity of the scalar algebra. -/
theorem scalar_not_denseRange (Ω v : H) (hv : v ≠ 0)
    (horth : @inner ℂ H _ v Ω = 0) :
    ¬ DenseRange (evaluation (⊥ : StarSubalgebra ℂ (H →L[ℂ] H)) Ω) := by
  intro hd
  have he : (fun x : H => @inner ℂ H _ v x) = (fun _ : H => (0 : ℂ)) := by
    apply hd.equalizer (continuous_const.inner continuous_id) continuous_const
    funext B
    obtain ⟨c, hc⟩ := StarSubalgebra.mem_bot.mp B.property
    change @inner ℂ H _ v ((B : H →L[ℂ] H) Ω) = 0
    rw [← hc, ContinuousLinearMap.algebraMap_apply, inner_smul_right, horth, mul_zero]
  exact hv (inner_self_eq_zero.mp (congrFun he v))

assert_pure_kernel evaluation
assert_pure_kernel closedOrbit
assert_pure_kernel mem_closedOrbit
assert_pure_kernel map_mem_closedOrbit
assert_pure_kernel scalar_not_denseRange

end PhysProof.VacuumAlgebraCyclicity

namespace PhysProof.BoseFockSpace

open VacuumAlgebraCyclicity

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Only an earned finite-core derivative is used; no unbounded operator is
applied to a limit and no finite-core preservation by exponentials is assumed. -/
theorem segalField_mem_closedVacuumOrbit (S : Set h) {f : h} (hf : f ∈ S)
    {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h)
    (hx : Ψ ∈ closedOrbit (segalLocalAlgebra S) (vacuum h)) :
    segalField f Ψ ∈ closedOrbit (segalLocalAlgebra S) (vacuum h) := by
  let C := closedOrbit (segalLocalAlgebra S) (vacuum h)
  have hu (t : ℝ) : ((segalUnitaryGroup f).U t).toClm Ψ ∈ C :=
    map_mem_closedOrbit _ _ ⟨_, segalLocalAlgebra_generator_mem f hf t⟩ hx
  have hi : Complex.I • segalField f Ψ ∈ C := by
    have hc : IsClosed (C : Set (BoseFockSpace h)) := isClosed_closure
    apply hc.mem_of_tendsto
      (segalUnitaryGroup_hasDerivAt_zero f hΨ).tendsto_slope_zero
    apply Filter.Eventually.of_forall
    intro t
    exact (C.restrictScalars ℝ).smul_mem t⁻¹ (C.sub_mem (hu (0 + t)) (hu 0))
  have hn := C.smul_mem (-Complex.I) hi
  simpa only [smul_smul, neg_mul, Complex.I_mul_I, neg_neg, one_smul] using hn

/-- Every allowed finite word lies in the closed actual bounded-algebra orbit. -/
theorem segalWord_mem_closedVacuumOrbit (S : Set h) (fs : List h)
    (hfs : ∀ f ∈ fs, f ∈ S) :
    segalWord h fs ∈ closedOrbit (segalLocalAlgebra S) (vacuum h) := by
  induction fs with
  | nil => exact mem_closedOrbit _ _
  | cons f fs ih =>
    exact segalField_mem_closedVacuumOrbit S (hfs f (by simp))
      (segalWord_mem_finiteParticle h fs) (ih (fun g hg => hfs g (by simp [hg])))

/-- Dense one-particle complex span earns dense evaluation of the generated
bounded algebra at the vacuum through the existing Segal-word density theorem. -/
theorem segalLocalAlgebra_denseRange_vacuum (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) :
    DenseRange (evaluation (segalLocalAlgebra S) (vacuum h)) := by
  have hw : segalWordSpan h S ≤ closedOrbit (segalLocalAlgebra S) (vacuum h) := by
    apply Submodule.span_le.mpr
    rintro x ⟨fs, hfs, rfl⟩
    exact segalWord_mem_closedVacuumOrbit S fs hfs
  have hc : IsClosed (closedOrbit (segalLocalAlgebra S) (vacuum h) :
      Set (BoseFockSpace h)) := isClosed_closure
  have hall := (Submodule.topologicalClosure_minimal (segalWordSpan h S) hw hc)
  rw [Submodule.dense_iff_topologicalClosure_eq_top.mp (dense_segalWordSpan h S hS)] at hall
  intro x
  exact hall (Submodule.mem_top)

example : DenseRange (evaluation (segalLocalAlgebra (Set.univ : Set ℂ)) (vacuum ℂ)) := by
  apply segalLocalAlgebra_denseRange_vacuum
  simp

assert_pure_kernel segalField_mem_closedVacuumOrbit
assert_pure_kernel segalWord_mem_closedVacuumOrbit
assert_pure_kernel segalLocalAlgebra_denseRange_vacuum

end PhysProof.BoseFockSpace

namespace PhysProof.FreeScalarVacuumCyclicity

open BoseFockSpace VacuumAlgebraCyclicity

variable (m : ℝ) (hm : 0 < m)

/-- All actual real spacetime tests are available in the full spacetime region. -/
theorem localizedOneParticle_univ :
    FreeScalarLocalAlgebras.localizedOneParticle m hm Set.univ =
      Set.range (massShellRestriction m hm) := by
  ext v
  constructor
  · rintro ⟨f, _, rfl⟩
    exact ⟨f, rfl⟩
  · rintro ⟨f, rfl⟩
    exact ⟨f, Set.subset_univ _, rfl⟩

/-- The full-region generated algebra is exactly the algebra of all real-test restrictions. -/
theorem globalAlgebra_eq : FreeScalarVacuumAlgebraNet.globalAlgebra m hm =
    segalLocalAlgebra (Set.range (massShellRestriction m hm)) := by
  unfold FreeScalarVacuumAlgebraNet.globalAlgebra FreeScalarVacuumAlgebraNet.regionAlgebra
    FreeScalarLocalAlgebras.algebra
  rw [Set.preimage_univ, localizedOneParticle_univ]

/-- Actual global vacuum cyclicity, with no density or spectral premise added. -/
theorem denseRange_vacuumEvaluation :
    DenseRange (fun A : FreeScalarVacuumAlgebraNet.globalAlgebra m hm =>
      (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (vacuum (OneParticleSpace m hm))) := by
  change DenseRange (evaluation (FreeScalarVacuumAlgebraNet.globalAlgebra m hm)
    (vacuum (OneParticleSpace m hm)))
  rw [globalAlgebra_eq]
  apply segalLocalAlgebra_denseRange_vacuum
  exact Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm)

/-- A genuine nonzero one-particle excitation is approximated by bounded global
algebra operators applied to the vacuum, with its norm and orthogonality retained. -/
theorem oneParticle_approximation_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let v : ScalarFockSpace m hm :=
        segalField (massShellRestriction m hm f) (vacuum (OneParticleSpace m hm))
      v ≠ 0 ∧ ‖v‖ = ‖massShellRestriction m hm f‖ ∧
      @inner ℂ (ScalarFockSpace m hm) _ v (vacuum (OneParticleSpace m hm)) = 0 ∧
      ∀ ε : ℝ, 0 < ε → ∃ A : FreeScalarVacuumAlgebraNet.globalAlgebra m hm,
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
          (vacuum (OneParticleSpace m hm)) - v‖ < ε := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  refine ⟨f, hf, ?_, segalField_vacuum_norm _, segalField_vacuum_inner_zero _, ?_⟩
  · intro hz
    have hn := segalField_vacuum_norm (massShellRestriction m hm f)
    have hz' : segalField (massShellRestriction m hm f)
        (vacuum (OneParticleSpace m hm)) = (0 : BoseFockSpace (OneParticleSpace m hm)) := hz
    rw [hz', norm_zero] at hn
    exact hf (norm_eq_zero.mp hn.symm)
  · intro ε hε
    let v : ScalarFockSpace m hm :=
      segalField (massShellRestriction m hm f) (vacuum (OneParticleSpace m hm))
    obtain ⟨A, hA⟩ := (denseRange_vacuumEvaluation m hm).exists_dist_lt v hε
    let u : ScalarFockSpace m hm :=
      (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) (vacuum (OneParticleSpace m hm))
    have hd : dist v u = ‖u - v‖ := (dist_comm v u).trans (dist_eq_norm u v)
    exact ⟨A, hd ▸ hA⟩

/-- The scalar algebra is not cyclic in the actual positive-mass model.
Nontriviality of Fock space alone would not suffice: zero one-particle space
would leave only the vacuum line. The preceding nonzero excitation rules that out. -/
theorem scalarAlgebra_not_cyclic :
    ¬ DenseRange (fun A : (⊥ : StarSubalgebra ℂ
      (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)) =>
      (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (vacuum (OneParticleSpace m hm))) := by
  obtain ⟨f, _, hv, _, horth, _⟩ := oneParticle_approximation_control m hm
  exact scalar_not_denseRange _ _ hv horth

example : DenseRange (fun A : FreeScalarVacuumAlgebraNet.globalAlgebra 1 one_pos =>
    (A : ScalarFockSpace 1 one_pos →L[ℂ] ScalarFockSpace 1 one_pos)
      (vacuum (OneParticleSpace 1 one_pos))) := denseRange_vacuumEvaluation 1 one_pos

#check denseRange_vacuumEvaluation
#check oneParticle_approximation_control
#check scalarAlgebra_not_cyclic

assert_pure_kernel localizedOneParticle_univ
assert_pure_kernel globalAlgebra_eq
assert_pure_kernel denseRange_vacuumEvaluation
assert_pure_kernel oneParticle_approximation_control
assert_pure_kernel scalarAlgebra_not_cyclic

#print axioms denseRange_vacuumEvaluation
#print axioms oneParticle_approximation_control
#print axioms scalarAlgebra_not_cyclic
#print axioms BoseFockSpace.segalLocalAlgebra_denseRange_vacuum

end PhysProof.FreeScalarVacuumCyclicity
