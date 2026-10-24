/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import PhysProof.Analysis.UnboundedOperator.AntiunitaryBorelConjugation
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
# Unitary conjugation and strong commutation at Borel grade

Conjugating a represented spectral measure by a complex linear isometry
preserves its full weak operator certificate when the isometry preserves
the operator graph in both directions. Uniqueness then fixes every spectral
projection. A bounded intertwiner of a strongly continuous unitary group
also intertwines its Stone generator, by passing through the difference
quotient. Together these give spectral projection commutation for commuting
unitary groups, without presupposing a joint spectral measure.

This is support for the finite joint spectral theorem. It neither constructs
that joint measure nor retires the free-field joint-measure axiom on its own.
The proof follows the existing antiunitary Borel conjugation module; here
the isometry need not be involutive, so inverse-domain invariance is explicit.
-/

noncomputable section

namespace PhysProof.UnitaryBorelConjugation

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-- A unitary preserves the entire graph, including both directions of the
domain condition. The last two membership proofs carry no extra premise. -/
def Commutes (V : H ≃ₗᵢ[ℂ] H) (T : UnboundedOperator H) : Prop :=
  (∀ x : H, V x ∈ T.domain ↔ x ∈ T.domain) ∧
    ∀ (x : H) (hx : x ∈ T.domain) (hVx : V x ∈ T.domain),
      T.toFun ⟨V x, hVx⟩ = V (T.toFun ⟨x, hx⟩)

theorem Commutes.symm {V : H ≃ₗᵢ[ℂ] H} {T : UnboundedOperator H}
    (h : Commutes V T) : Commutes V.symm T := by
  constructor
  · intro x
    simpa using (h.1 (V.symm x)).symm
  · intro x hx hVx
    apply V.injective
    simpa using (h.2 (V.symm x) hVx (by simpa using hx)).symm

/-- Conjugation of an orthogonal projection by a unitary equivalence. -/
def conjProj (V : H ≃ₗᵢ[ℂ] H) (P : OrthogonalProjection H) :
    OrthogonalProjection H where
  toClm := (V : H →L[ℂ] H).comp (P.toClm.comp (V.symm : H →L[ℂ] H))
  idempotent := by
    ext x
    change V (P.toClm (V.symm (V (P.toClm (V.symm x))))) = V (P.toClm (V.symm x))
    rw [V.symm_apply_apply, P.apply_apply]
  self_adjoint := by
    intro x y
    change inner ℂ (V (P.toClm (V.symm x))) y =
      inner ℂ x (V (P.toClm (V.symm y)))
    calc
      _ = inner ℂ (P.toClm (V.symm x)) (V.symm y) := V.inner_map_eq_flip _ _
      _ = inner ℂ (V.symm x) (P.toClm (V.symm y)) := P.self_adjoint _ _
      _ = inner ℂ x (V (P.toClm (V.symm y))) := by
        simpa only [LinearIsometryEquiv.apply_symm_apply] using
          (V.inner_map_map (V.symm x) (P.toClm (V.symm y))).symm

@[simp] theorem conjProj_apply (V : H ≃ₗᵢ[ℂ] H) (P : OrthogonalProjection H) (x : H) :
    (conjProj V P).toClm x = V (P.toClm (V.symm x)) := rfl

@[simp] theorem conjProj_zero (V : H ≃ₗᵢ[ℂ] H) :
    conjProj V OrthogonalProjection.zero = OrthogonalProjection.zero := by
  apply OrthogonalProjection.ext
  ext x
  simp [OrthogonalProjection.zero]

@[simp] theorem conjProj_id (V : H ≃ₗᵢ[ℂ] H) :
    conjProj V OrthogonalProjection.id = OrthogonalProjection.id := by
  apply OrthogonalProjection.ext
  ext x
  simp [OrthogonalProjection.id]

/-- The transported projection measure retains strong countable additivity. -/
def conjBorelPVM (V : H ≃ₗᵢ[ℂ] H) (E : BorelPVM H) : BorelPVM H where
  proj := fun S hS => conjProj V (E.proj S hS)
  proj_empty := by rw [E.proj_empty, conjProj_zero]
  proj_univ := by rw [E.proj_univ, conjProj_id]
  proj_inter := by
    intro S T hS hT
    ext x
    simp only [conjProj_apply, ContinuousLinearMap.comp_apply,
      LinearIsometryEquiv.symm_apply_apply]
    rw [E.proj_inter]
    rfl
  proj_iUnion_disjoint := by
    intro f hf hdisj x
    have h := E.proj_iUnion_disjoint f hf hdisj (V.symm x)
    have hc := (V.continuous.tendsto _).comp h
    simp only [Function.comp_def] at hc
    convert hc using 1
    · funext n
      simp only [map_sum]
      rfl
    · rfl

@[simp] theorem conjBorelPVM_proj (V : H ≃ₗᵢ[ℂ] H) (E : BorelPVM H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    (conjBorelPVM V E).proj S hS = conjProj V (E.proj S hS) := rfl

theorem scalarPVMMeasureB_conjBorelPVM (V : H ≃ₗᵢ[ℂ] H) (E : BorelPVM H) (x : H) :
    BorelPVM.scalarPVMMeasureB (conjBorelPVM V E) x =
      BorelPVM.scalarPVMMeasureB E (V.symm x) := by
  refine Measure.ext fun S hS => ?_
  rw [BorelPVM.scalarPVMMeasureB_apply _ x S hS,
    BorelPVM.scalarPVMMeasureB_apply _ (V.symm x) S hS]
  simp only [conjBorelPVM_proj, conjProj_apply, LinearIsometryEquiv.norm_map]

/-- Complex linearity transports all four polarization states without a
complex conjugation; this identity holds for arbitrary symbols. -/
theorem offDiagIntegralB_conjBorelPVM (V : H ≃ₗᵢ[ℂ] H) (E : BorelPVM H)
    (f : ℝ → ℂ) (x y : H) :
    BorelPVM.offDiagIntegralB (conjBorelPVM V E) f x y =
      BorelPVM.offDiagIntegralB E f (V.symm x) (V.symm y) := by
  simp only [BorelPVM.offDiagIntegralB, scalarPVMMeasureB_conjBorelPVM,
    map_add, map_sub, map_smul]

/-- Conjugation preserves the domain, second-moment energy identity, and
first-moment representation tie. -/
theorem representsBW_conjBorelPVM (V : H ≃ₗᵢ[ℂ] H)
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hbw : BoundedTransformLift.RepresentsBW T hsa E) (hcomm : Commutes V T) :
    BoundedTransformLift.RepresentsBW T hsa (conjBorelPVM V E) := by
  obtain ⟨⟨hdom, henergy⟩, htie⟩ := hbw
  have hi := hcomm.symm
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · intro x
    rw [scalarPVMMeasureB_conjBorelPVM, ← hdom]
    exact (hi.1 x).symm
  · intro x
    have hx := (hi.1 (x : H)).mpr x.2
    rw [scalarPVMMeasureB_conjBorelPVM, henergy ⟨V.symm (x : H), hx⟩,
      hi.2 (x : H) x.2 hx, LinearIsometryEquiv.norm_map]
  · intro x y
    have hx := (hi.1 (x : H)).mpr x.2
    have hy := (hi.1 (y : H)).mpr y.2
    rw [offDiagIntegralB_conjBorelPVM, ← htie ⟨V.symm (x : H), hx⟩
      ⟨V.symm (y : H), hy⟩, hi.2 (x : H) x.2 hx,
      LinearIsometryEquiv.inner_map_map]

theorem spectralMeasureB_conjProj_fixed [Nontrivial H] (V : H ≃ₗᵢ[ℂ] H)
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) (hcomm : Commutes V T)
    (S : Set ℝ) (hS : MeasurableSet S) :
    conjProj V (E.pvm.proj S hS) = E.pvm.proj S hS := by
  have heq : (⟨conjBorelPVM V E.pvm,
      representsBW_conjBorelPVM V E.represents hcomm⟩ : SpectralMeasureB T hsa) = E :=
    spectralMeasureB_subsingleton _ E
  exact congrArg (fun F : SpectralMeasureB T hsa => F.pvm.proj S hS) heq

/-- Every spectral projection commutes with a unitary preserving the graph. -/
theorem spectralMeasureB_proj_commute [Nontrivial H] (V : H ≃ₗᵢ[ℂ] H)
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) (hcomm : Commutes V T)
    (S : Set ℝ) (hS : MeasurableSet S) :
    Commute (V : H →L[ℂ] H) (E.pvm.proj S hS).toClm := by
  change (V : H →L[ℂ] H) * (E.pvm.proj S hS).toClm =
    (E.pvm.proj S hS).toClm * (V : H →L[ℂ] H)
  ext x
  have h := congrArg (fun P : OrthogonalProjection H => P.toClm (V x))
    (spectralMeasureB_conjProj_fixed V E hcomm S hS)
  simpa using h

/-- Any bounded intertwiner passes through the Stone difference quotient.
This one-way assertion needs neither invertibility nor isometry. -/
theorem generator_intertwines (A : H →L[ℂ] H) (G : StronglyContUnitaryGroup H)
    (hcomm : ∀ t : ℝ, Commute A (G.U t).toClm) (x : H) (hx : x ∈ G.generator.domain) :
    ∃ hx' : A x ∈ G.generator.domain,
      G.generator.toFun ⟨A x, hx'⟩ = A (G.generator.toFun ⟨x, hx⟩) := by
  have hlim := (A.continuous.tendsto hx.choose).comp hx.choose_spec
  have heq : (fun t : ℝ => A (((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x))) =
      fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (A x) - A x) := by
    funext t
    rw [map_smul, map_sub]
    have h := congrArg (fun B : H →L[ℂ] H => B x) (hcomm t).eq
    simpa only [ContinuousLinearMap.mul_apply] using
      congrArg (fun z : H => ((t : ℂ) * Complex.I)⁻¹ • (z - A x)) h
  change Filter.Tendsto
    (fun t : ℝ => A (((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x)))
    _ (nhds (A hx.choose)) at hlim
  rw [heq] at hlim
  have hx' : A x ∈ G.generator.domain := ⟨A hx.choose, hlim⟩
  refine ⟨hx', ?_⟩
  change hx'.choose = A hx.choose
  exact tendsto_nhds_unique hx'.choose_spec hlim

/-- A unitary intertwiner preserves the full generator graph. Its inverse
commutes as well, giving the reverse domain implication. -/
theorem commutes_generator (V : H ≃ₗᵢ[ℂ] H) (G : StronglyContUnitaryGroup H)
    (hcomm : ∀ t : ℝ, Commute (V : H →L[ℂ] H) (G.U t).toClm) :
    Commutes V G.generator := by
  have hinv : ∀ t : ℝ, Commute (V.symm : H →L[ℂ] H) (G.U t).toClm := by
    intro t
    change (V.symm : H →L[ℂ] H) * (G.U t).toClm =
      (G.U t).toClm * (V.symm : H →L[ℂ] H)
    ext x
    apply V.injective
    change V (V.symm ((G.U t).toClm x)) = V ((G.U t).toClm (V.symm x))
    rw [V.apply_symm_apply]
    have h := congrArg (fun A : H →L[ℂ] H => A (V.symm x)) (hcomm t).eq
    change V ((G.U t).toClm (V.symm x)) = (G.U t).toClm (V (V.symm x)) at h
    simpa only [V.apply_symm_apply] using h.symm
  constructor
  · intro x
    constructor
    · intro hx
      obtain ⟨hx', -⟩ := generator_intertwines (V.symm : H →L[ℂ] H) G hinv (V x) hx
      simpa using hx'
    · intro hx
      exact (generator_intertwines (V : H →L[ℂ] H) G hcomm x hx).choose
  · intro x hx hx'
    exact (generator_intertwines (V : H →L[ℂ] H) G hcomm x hx).choose_spec

/-- The project's bundled unitary operator as a linear isometry equivalence. -/
def unitaryEquiv (U : UnitaryOp H) : H ≃ₗᵢ[ℂ] H :=
  LinearIsometryEquiv.ofSurjective
    { toLinearMap := U.toClm.toLinearMap, norm_map' := U.norm_apply } U.surjective

@[simp] theorem unitaryEquiv_apply (U : UnitaryOp H) (x : H) :
    unitaryEquiv U x = U.toClm x := rfl

/-- Commuting unitary groups commute with each other's represented spectral
projections. This is a necessary input to constructing their joint PVM. -/
theorem commuting_groups_spectral_projection [Nontrivial H]
    (G K : StronglyContUnitaryGroup H)
    (hcomm : ∀ s t : ℝ, Commute (G.U s).toClm (K.U t).toClm)
    (E : SpectralMeasureB G.generator (stones_theorem_reverse G))
    (t : ℝ) (S : Set ℝ) (hS : MeasurableSet S) :
    Commute (K.U t).toClm (E.pvm.proj S hS).toClm := by
  exact spectralMeasureB_proj_commute (unitaryEquiv (K.U t)) E
    (commutes_generator (unitaryEquiv (K.U t)) G (fun s => (hcomm s t).symm)) S hS

/-- The reflection in the range of an orthogonal projection. -/
def projectionReflectionOp (P : OrthogonalProjection H) : H →L[ℂ] H :=
  (2 : ℂ) • P.toClm - 1

@[simp] theorem projectionReflectionOp_apply (P : OrthogonalProjection H) (x : H) :
    projectionReflectionOp P x = (2 : ℂ) • P.toClm x - x := rfl

theorem projectionReflectionOp_involutive (P : OrthogonalProjection H) :
    Function.Involutive (projectionReflectionOp P) := by
  intro x
  simp only [projectionReflectionOp_apply, map_sub, map_smul, P.apply_apply,
    smul_sub, smul_smul]
  module

/-- Unlike a projection, its reflection is unitary, so the spectral
uniqueness argument applies to it directly. -/
def projectionReflection (P : OrthogonalProjection H) : UnitaryOp H where
  toClm := projectionReflectionOp P
  inner_preserving := by
    intro x y
    simp only [projectionReflectionOp_apply, inner_sub_left, inner_sub_right,
      inner_smul_left, inner_smul_right, map_ofNat]
    rw [P.self_adjoint x (P.toClm y), P.apply_apply, P.self_adjoint x y]
    ring
  surjective := (projectionReflectionOp_involutive P).surjective

/-- Commuting with a projection is equivalent to commuting with its
reflection; the nonzero factor two is cancelled in the reverse direction. -/
theorem commute_projectionReflection_iff (P : OrthogonalProjection H) (A : H →L[ℂ] H) :
    Commute (projectionReflection P).toClm A ↔ Commute P.toClm A := by
  constructor
  · intro h
    change P.toClm * A = A * P.toClm
    ext x
    have hh := congrArg (fun B : H →L[ℂ] H => B x) h.eq
    change (2 : ℂ) • P.toClm (A x) - A x = A ((2 : ℂ) • P.toClm x - x) at hh
    rw [map_sub, map_smul] at hh
    have hh' := sub_left_inj.mp hh
    exact (smul_right_injective H (by norm_num : (2 : ℂ) ≠ 0)) hh'
  · intro h
    change (projectionReflection P).toClm * A = A * (projectionReflection P).toClm
    ext x
    change (2 : ℂ) • P.toClm (A x) - A x = A ((2 : ℂ) • P.toClm x - x)
    rw [map_sub, map_smul]
    exact congrArg (fun z : H => (2 : ℂ) • z - A x)
      (congrArg (fun B : H →L[ℂ] H => B x) h.eq)

/-- Strong commutation: every Borel spectral projection of either generator
commutes with every Borel spectral projection of the other generator. -/
theorem commuting_groups_spectral_projections [Nontrivial H]
    (G K : StronglyContUnitaryGroup H)
    (hcomm : ∀ s t : ℝ, Commute (G.U s).toClm (K.U t).toClm)
    (E : SpectralMeasureB G.generator (stones_theorem_reverse G))
    (F : SpectralMeasureB K.generator (stones_theorem_reverse K))
    (S T : Set ℝ) (hS : MeasurableSet S) (hT : MeasurableSet T) :
    Commute (E.pvm.proj S hS).toClm (F.pvm.proj T hT).toClm := by
  let P := E.pvm.proj S hS
  have hR : ∀ t : ℝ, Commute (projectionReflection P).toClm (K.U t).toClm := by
    intro t
    apply (commute_projectionReflection_iff P _).mpr
    exact (commuting_groups_spectral_projection G K hcomm E t S hS).symm
  have hRF := spectralMeasureB_proj_commute (unitaryEquiv (projectionReflection P)) F
    (commutes_generator (unitaryEquiv (projectionReflection P)) K hR) T hT
  exact (commute_projectionReflection_iff P _).mp hRF

/-! ## Concrete controls -/

private def quarterPhase : ℂ ≃ₗᵢ[ℂ] ℂ :=
  unitaryEquiv (StronglyContUnitaryGroup.phaseUnitary (Real.pi / 2))

private theorem quarterPhase_apply (z : ℂ) : quarterPhase z = Complex.I * z := by
  simp [quarterPhase, StronglyContUnitaryGroup.phaseUnitary,
    Complex.exp_pi_div_two_mul_I]

/-- The allowed conjugating unitary need not be an involution. -/
theorem noninvolutive_unitary_control : quarterPhase (quarterPhase 1) = -1 := by
  simp [quarterPhase_apply]

private theorem quarterPhase_commutes_id : Commutes quarterPhase (UnboundedOperator.idOp :
    UnboundedOperator ℂ) := by
  constructor
  · intro x
    simp [UnboundedOperator.idOp, UnboundedOperator.ofContinuousLinearMap]
  · intro x hx hx'
    rfl

/-- The conjugation theorem applies to the non-involutive phase unitary and
the nonzero identity generator. -/
theorem identity_generator_control (S : Set ℝ) (hS : MeasurableSet S) :
    conjProj quarterPhase ((BorelPVM.dirac 1 : BorelPVM ℂ).proj S hS) =
      (BorelPVM.dirac 1 : BorelPVM ℂ).proj S hS := by
  exact spectralMeasureB_conjProj_fixed quarterPhase
    ⟨BorelPVM.dirac 1, BoundedTransformLift.representsBW_dirac_one_idOp⟩
    quarterPhase_commutes_id S hS

private abbrev Two := EuclideanSpace ℂ (Fin 2)

private def firstCoordinate : OrthogonalProjection Two where
  toClm := (EuclideanSpace.proj (0 : Fin 2)).smulRight (EuclideanSpace.single 0 1)
  idempotent := by
    ext x i
    simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.smulRight_apply,
      PiLp.single_apply]
  self_adjoint := by
    intro x y
    simp [ContinuousLinearMap.smulRight_apply, inner_smul_left, inner_smul_right,
      EuclideanSpace.inner_single_left, EuclideanSpace.inner_single_right, mul_comm]

private def swapCoordinates : Two ≃ₗᵢ[ℂ] Two :=
  LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (Equiv.swap (0 : Fin 2) 1)

/-- Unitarity alone does not fix spectral projections: swapping coordinates
moves the first coordinate projection. The graph-commutation premise matters. -/
theorem conjugation_need_not_fix_projection :
    conjProj swapCoordinates firstCoordinate ≠ firstCoordinate := by
  intro h
  have hh := congrArg (fun P : OrthogonalProjection Two =>
    (P.toClm (EuclideanSpace.single 0 1)) 0) h
  norm_num [conjProj_apply, firstCoordinate, swapCoordinates,
    ContinuousLinearMap.smulRight_apply, LinearIsometryEquiv.piLpCongrLeft_apply,
    LinearIsometryEquiv.piLpCongrLeft_symm, Equiv.piCongrLeft', PiLp.single_apply] at hh

/-- The strong-commutation theorem applies to two distinct groups, with
different generators, rather than merely to a group paired with itself. -/
theorem distinct_groups_control (S T : Set ℝ) (hS : MeasurableSet S)
    (hT : MeasurableSet T) :
    Commute
      ((canonicalSpectralMeasureB StronglyContUnitaryGroup.phaseGroup.generator
        (stones_theorem_reverse _)).pvm.proj S hS).toClm
      ((canonicalSpectralMeasureB StronglyContUnitaryGroup.trivialGroup.generator
        (stones_theorem_reverse _)).pvm.proj T hT).toClm := by
  apply commuting_groups_spectral_projections
  intro s t
  change Commute (StronglyContUnitaryGroup.phaseGroup.U s).toClm 1
  exact Commute.one_right _

example : StronglyContUnitaryGroup.phaseGroup.generator ≠
    StronglyContUnitaryGroup.trivialGroup.generator := by
  intro h
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _ h)

#check @conjBorelPVM
#check @representsBW_conjBorelPVM
#check @generator_intertwines
#check @commuting_groups_spectral_projection
#check @commuting_groups_spectral_projections

assert_pure_kernel conjProj
assert_pure_kernel conjBorelPVM
assert_pure_kernel representsBW_conjBorelPVM
assert_pure_kernel spectralMeasureB_proj_commute
assert_pure_kernel generator_intertwines
assert_pure_kernel commutes_generator
assert_pure_kernel commuting_groups_spectral_projection
assert_pure_kernel projectionReflection
assert_pure_kernel commuting_groups_spectral_projections
assert_pure_kernel noninvolutive_unitary_control
assert_pure_kernel identity_generator_control
assert_pure_kernel conjugation_need_not_fix_projection
assert_pure_kernel distinct_groups_control

end PhysProof.UnitaryBorelConjugation
