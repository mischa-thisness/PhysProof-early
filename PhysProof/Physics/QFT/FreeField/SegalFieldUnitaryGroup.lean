import PhysProof.Physics.QFT.FreeField.SegalFieldSelfAdjoint
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-!
# The actual Segal unitary group

The Borel Stone construction is applied to the earned self-adjoint graph closure
of the actual finite-particle Segal operator. The generator is that closure,
and finite-particle orbit derivatives retain the repository's `exp(itλ)` sign.
Nonzero smearing moves the vacuum at some nonzero time; zero smearing gives
the identity on the full Fock space. No preservation of the finite-particle
core by exponentials, strong commutation or Weyl relation is asserted.
-/

noncomputable section

namespace PhysProof.BoseFockSpace

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The norm-one vacuum makes Fock space nontrivial even for a trivial one-particle space. -/
theorem segalFockNontrivial : Nontrivial (BoseFockSpace h) := by
  refine ⟨⟨vacuum h, 0, ?_⟩⟩
  intro he
  have hn := vacuum_norm h
  rw [he, norm_zero] at hn
  norm_num at hn

attribute [local instance] segalFockNontrivial

/-- The actual Borel spectral measure of the proved canonical Segal closure. -/
def segalSpectralPVMB (f : h) : BorelPVM (BoseFockSpace h) :=
  stoneSpectralPVMB ⟨UnboundedOperator.closure (segalOperator f),
    segalOperator_closure_selfAdjoint f⟩

/-- The actual Stone group `exp(it closure(Φ(f)))`, built from its Borel spectral measure. -/
def segalUnitaryGroup (f : h) : StronglyContUnitaryGroup (BoseFockSpace h) :=
  stonesEquivB ⟨UnboundedOperator.closure (segalOperator f),
    segalOperator_closure_selfAdjoint f⟩

#check @segalSpectralPVMB
#check @segalUnitaryGroup

theorem segalUnitaryGroup_eq_borel (f : h) :
    segalUnitaryGroup f = BorelPVM.stoneGroupB (segalSpectralPVMB f) := rfl

/-- Equality of unbounded operators includes the full generator domain and action. -/
theorem segalUnitaryGroup_generator (f : h) :
    (segalUnitaryGroup f).generator = UnboundedOperator.closure (segalOperator f) :=
  stonesEquivB_generator _

theorem segalUnitaryGroup_zero (f : h) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U 0).toClm Ψ = Ψ := by
  rw [(segalUnitaryGroup f).map_zero]
  rfl

theorem segalUnitaryGroup_add (f : h) (s t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U (s + t)).toClm Ψ =
      ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup f).U t).toClm Ψ) := by
  rw [(segalUnitaryGroup f).map_add]
  rfl

theorem segalUnitaryGroup_neg (f : h) (t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U (-t)).toClm (((segalUnitaryGroup f).U t).toClm Ψ) = Ψ := by
  rw [← segalUnitaryGroup_add, neg_add_cancel, segalUnitaryGroup_zero]

theorem segalUnitaryGroup_norm (f : h) (t : ℝ) (Ψ : BoseFockSpace h) :
    ‖((segalUnitaryGroup f).U t).toClm Ψ‖ = ‖Ψ‖ :=
  ((segalUnitaryGroup f).U t).norm_apply Ψ

theorem segalUnitaryGroup_continuous (f : h) (Ψ : BoseFockSpace h) :
    Continuous (fun t : ℝ => ((segalUnitaryGroup f).U t).toClm Ψ) :=
  (segalUnitaryGroup f).strong_continuity Ψ

/-- Every original core vector lies in the generator domain with its original field value. -/
theorem segalUnitaryGroup_generator_core (f : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) :
    ∃ hdom : Ψ ∈ (segalUnitaryGroup f).generator.domain,
      (segalUnitaryGroup f).generator.toFun ⟨Ψ, hdom⟩ = segalField f Ψ := by
  rw [segalUnitaryGroup_generator]
  have hm := segalOperator_closure_extends f
    (show (Ψ, segalField f Ψ) ∈ ((segalOperator f).graph :
      Set (BoseFockSpace h × BoseFockSpace h)) from ⟨⟨Ψ, hΨ⟩, rfl⟩)
  obtain ⟨⟨x, hx⟩, he⟩ := hm
  have he₁ : x = Ψ := congrArg Prod.fst he
  subst x
  exact ⟨hx, congrArg Prod.snd he⟩

/-- The positive `i` sign is earned from the repository's `exp(itλ)` Stone convention. -/
theorem segalUnitaryGroup_hasDerivAt_core (f : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) :
    HasDerivAt (fun s : ℝ => ((segalUnitaryGroup f).U s).toClm Ψ)
      (Complex.I • ((segalUnitaryGroup f).U t).toClm (segalField f Ψ)) t := by
  obtain ⟨hdom, hval⟩ := segalUnitaryGroup_generator_core f hΨ
  simpa only [hval] using (segalUnitaryGroup f).hasDerivAt_orbit ⟨Ψ, hdom⟩ t

theorem segalUnitaryGroup_hasDerivAt_zero (f : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) :
    HasDerivAt (fun s : ℝ => ((segalUnitaryGroup f).U s).toClm Ψ)
      (Complex.I • segalField f Ψ) 0 := by
  simpa only [segalUnitaryGroup_zero] using segalUnitaryGroup_hasDerivAt_core f hΨ 0

/-- Zero smearing gives zero derivative on the core, then identity on all vectors by density. -/
theorem segalUnitaryGroup_zero_smearing (t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup (0 : h)).U t).toClm Ψ = Ψ := by
  have hcore : ∀ Φ ∈ finiteParticle h,
      ((segalUnitaryGroup (0 : h)).U t).toClm Φ = Φ := by
    intro Φ hΦ
    have hd : ∀ s : ℝ,
        HasDerivAt (fun s : ℝ => ((segalUnitaryGroup (0 : h)).U s).toClm Φ) 0 s := by
      intro s
      simpa only [segalField_zero, map_zero, smul_zero] using
        segalUnitaryGroup_hasDerivAt_core (0 : h) hΦ s
    have he := is_const_of_deriv_eq_zero (fun s => (hd s).differentiableAt)
      (fun s => (hd s).deriv) t 0
    simpa only [segalUnitaryGroup_zero] using he
  have hclm : ((segalUnitaryGroup (0 : h)).U t).toClm =
      ContinuousLinearMap.id ℂ (BoseFockSpace h) := by
    apply ContinuousLinearMap.ext_on (s := (finiteParticle h : Set (BoseFockSpace h)))
    · rw [Submodule.span_eq]
      exact finiteParticle_dense h
    · exact hcore
  rw [hclm]
  rfl

/-- Nonzero vacuum velocity prevents the entire vacuum orbit from being constant. -/
theorem segalUnitaryGroup_moves_vacuum (f : h) (hf : f ≠ 0) :
    ∃ t : ℝ, t ≠ 0 ∧ ((segalUnitaryGroup f).U t).toClm (vacuum h) ≠ vacuum h := by
  have hm : ∃ t : ℝ, ((segalUnitaryGroup f).U t).toClm (vacuum h) ≠ vacuum h := by
    by_contra! hc
    have hd := segalUnitaryGroup_hasDerivAt_zero f (vacuum_mem_finiteParticle h)
    have he : (fun s : ℝ => ((segalUnitaryGroup f).U s).toClm (vacuum h)) =
        fun _ : ℝ => vacuum h := funext hc
    rw [he] at hd
    have hz := hd.unique (hasDerivAt_const (0 : ℝ) (vacuum h))
    exact (smul_ne_zero Complex.I_ne_zero (segalOperator_vacuum_control f hf).2.2.1) hz
  obtain ⟨t, ht⟩ := hm
  refine ⟨t, ?_, ht⟩
  rintro rfl
  exact ht (segalUnitaryGroup_zero f (vacuum h))

example (t : ℝ) (Ψ : BoseFockSpace ℂ) :
    ((segalUnitaryGroup (0 : ℂ)).U t).toClm Ψ = Ψ :=
  segalUnitaryGroup_zero_smearing t Ψ

example : ∃ t : ℝ, t ≠ 0 ∧
    ((segalUnitaryGroup (1 : ℂ)).U t).toClm (vacuum ℂ) ≠ vacuum ℂ :=
  segalUnitaryGroup_moves_vacuum 1 one_ne_zero

example : ∃ t : ℝ, t ≠ 0 ∧
    ((segalUnitaryGroup Complex.I).U t).toClm (vacuum ℂ) ≠ vacuum ℂ :=
  segalUnitaryGroup_moves_vacuum Complex.I Complex.I_ne_zero

assert_pure_kernel segalFockNontrivial
assert_pure_kernel segalSpectralPVMB
assert_pure_kernel segalUnitaryGroup
assert_pure_kernel segalUnitaryGroup_eq_borel
assert_pure_kernel segalUnitaryGroup_generator
assert_pure_kernel segalUnitaryGroup_zero
assert_pure_kernel segalUnitaryGroup_add
assert_pure_kernel segalUnitaryGroup_neg
assert_pure_kernel segalUnitaryGroup_norm
assert_pure_kernel segalUnitaryGroup_continuous
assert_pure_kernel segalUnitaryGroup_generator_core
assert_pure_kernel segalUnitaryGroup_hasDerivAt_core
assert_pure_kernel segalUnitaryGroup_hasDerivAt_zero
assert_pure_kernel segalUnitaryGroup_zero_smearing
assert_pure_kernel segalUnitaryGroup_moves_vacuum

#print axioms segalUnitaryGroup
#print axioms segalUnitaryGroup_hasDerivAt_core
#print axioms segalUnitaryGroup_zero_smearing
#print axioms segalUnitaryGroup_moves_vacuum

end PhysProof.BoseFockSpace
