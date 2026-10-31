import PhysProof.Physics.QFT.FreeField.FockAntiunitaryPoincare
import PhysProof.Physics.QFT.FreeField.FockStrongContinuity
import Mathlib.MeasureTheory.Function.LpSpace.ContinuousCompMeasurePreserving
import Mathlib.Topology.Algebra.Group.Matrix

/-!
# Strong continuity of the actual mass-shell Poincaré representation

All parameter spaces carry their usual Euclidean, matrix-subtype and product
topologies. The actual shell pullback is continuous on L² by measure-preserving
composition; the actual positive Fourier phase is continuous by dominated
convergence. The dense complex span of restrictions of real Schwartz tests
then gives strong continuity on the completed Fock space.

This concerns the public explicit operators, without asserting equality with
the private historical ScalarField representation or generic CPT reconstruction.
-/

noncomputable section
open MeasureTheory
open scoped Topology

namespace PhysProof.FockAntiunitary

open BoseFockSpace

/-- The usual topology inherited from the real Lorentz matrix subtype. -/
instance restrictedLorentzTopology : TopologicalSpace RestrictedLorentzGroup := by
  unfold RestrictedLorentzGroup
  infer_instance

/-- The usual product of spacetime and the complex special-linear matrix topology. -/
instance poincareCoverTopology : TopologicalSpace PoincareCover := by
  unfold PoincareCover
  infer_instance

local instance (m : ℝ) (hm : 0 < m) :
    CoeFun (OneParticleSpace m hm) (fun _ => PauliJordan.Momentum → ℂ) := Lp.instCoeFun

/-- Local finiteness is earned from the existing finite-on-compacts bound and
the usual locally compact momentum space; no finite total mass is assumed. -/
theorem massShell_locallyFinite (m : ℝ) (hm : 0 < m) :
    IsLocallyFiniteMeasure (massShellMeasure m hm) := inferInstance

/-- The actual Borel mass-shell measure is inner regular on finite-measure sets. -/
theorem massShell_innerRegular (m : ℝ) (hm : 0 < m) :
    (massShellMeasure m hm).InnerRegularCompactLTTop := inferInstance

/-- Joint continuity of the actual transpose Lorentz shell map. -/
theorem continuous_lorentzShellMap (m : ℝ) (hm : 0 < m) :
    Continuous (fun z : RestrictedLorentzGroup × PauliJordan.Momentum =>
      lorentzShellMap m z.1 z.2) := by
  apply (PiLp.continuous_toLp 2 _).comp
  apply continuous_pi
  intro i
  change Continuous (fun z : RestrictedLorentzGroup × PauliJordan.Momentum =>
    ∑ j, z.1.val j i.succ * MassShellLorentz.shell m z.2 j)
  apply continuous_finsetSum
  intro j _
  apply Continuous.mul
  · exact (continuous_subtype_val.comp continuous_fst).matrix_elem j i.succ
  · cases j using Fin.cases with
    | zero => exact (MassShellLorentz.energy_contDiff hm).continuous.comp continuous_snd
    | succ k => exact (EuclideanSpace.proj k).continuous.comp continuous_snd

/-- The SL(2,ℂ) cover map is continuous in the actual matrix subtype topology. -/
theorem continuous_sl2c_to_lorentz : Continuous sl2c_to_lorentz := by
  apply Continuous.subtype_mk
  change Continuous sl2cToLorentzMatrix
  apply continuous_matrix
  intro i j
  have h (X : Matrix (Fin 2) (Fin 2) ℂ) : Continuous (fun A : SL2C => sl2cAct A X) :=
    (continuous_subtype_val.mul continuous_const).mul continuous_subtype_val.matrix_conjTranspose
  fin_cases i <;>
    simp only [sl2cToLorentzMatrix, Matrix.of_apply, fromHermitian2] <;>
    fun_prop

/-- Continuity of completed mass-shell L² Lorentz orbits, including vectors
with no continuous representative. -/
theorem continuous_lorentzPullback (m : ℝ) (hm : 0 < m)
    (u : OneParticleSpace m hm) :
    Continuous (fun Λ : RestrictedLorentzGroup => lorentzPullback m hm Λ u) := by
  let F : C(RestrictedLorentzGroup × PauliJordan.Momentum, PauliJordan.Momentum) :=
    ⟨_, continuous_lorentzShellMap m hm⟩
  exact (continuous_const : Continuous (fun _ : RestrictedLorentzGroup =>
    (u : Lp ℂ 2 (massShellMeasure m hm)))).compMeasurePreservingLp F.curry.continuous
    (lorentzShellMap_measurePreserving m hm) (by norm_num)

/-- Arbitrary spacetime phase orbits are continuous, with the original +2π sign. -/
theorem continuous_oneParticleTranslation (m : ℝ) (hm : 0 < m)
    (u : OneParticleSpace m hm) :
    Continuous (fun a : MinkowskiSpace => oneParticleTranslation m hm a u) := by
  have hq (a : MinkowskiSpace) : Measurable (translationFrequency m hm a) := by
    unfold translationFrequency
    exact (continuous_const.mul (continuous_const.inner
      (massShellEmbed_continuous m hm))).measurable
  have hc (p : PauliJordan.Momentum) :
      Continuous (fun a : MinkowskiSpace => translationFrequency m hm a p) := by
    unfold translationFrequency
    exact continuous_const.mul
      ((PiLp.continuous_toLp 2 (fun _ : Fin 4 => ℝ)).inner continuous_const)
  apply UnboundedOperator.continuous_of_phase_family_relation
    (translationFrequency m hm) hq hc (u : Lp ℂ 2 (massShellMeasure m hm))
  intro a
  change (UnboundedOperator.phaseL2 (translationFrequency m hm a) (hq a) 1 u :
    Lp ℂ 2 (massShellMeasure m hm)) =ᵐ[_] _
  simpa only [UnboundedOperator.phaseSymbol, one_mul] using
    UnboundedOperator.phaseL2_coeFn (translationFrequency m hm a) (hq a) 1 u

/-- The uniform isometry bound upgrades phase orbit continuity to joint continuity. -/
theorem continuous_oneParticleTranslation_joint (m : ℝ) (hm : 0 < m) :
    Continuous (fun z : MinkowskiSpace × OneParticleSpace m hm =>
      oneParticleTranslation m hm z.1 z.2) :=
  continuous_prod_of_continuous_lipschitzWith' _ 1
    (fun a => (oneParticleTranslation m hm a).isometry.lipschitz)
    (continuous_oneParticleTranslation m hm)

/-- Strong continuity of the actual T(a)L(A) one-particle family. -/
theorem continuous_poincareOneParticle (m : ℝ) (hm : 0 < m)
    (u : OneParticleSpace m hm) :
    Continuous (fun g : PoincareCover => poincareOneParticle m hm g u) := by
  change Continuous (fun g : PoincareCover => oneParticleTranslation m hm g.1
    (lorentzPullback m hm (sl2c_to_lorentz g.2) u))
  have hA : Continuous (fun g : PoincareCover => sl2c_to_lorentz g.2) :=
    continuous_sl2c_to_lorentz.comp continuous_snd
  have hL : Continuous (fun g : PoincareCover =>
      lorentzPullback m hm (sl2c_to_lorentz g.2) u) :=
    (continuous_lorentzPullback m hm u).comp hA
  have hp : Continuous (fun g : PoincareCover =>
      (g.1, lorentzPullback m hm (sl2c_to_lorentz g.2) u)) :=
    (continuous_fst : Continuous (fun g : PoincareCover => g.1)).prodMk hL
  have hc := (continuous_oneParticleTranslation_joint m hm).comp hp
  exact hc

/-- All completed Fock orbits are continuous. The extension uses the actual
dense complex span of real-test restrictions and earned finite-particle covariance. -/
theorem continuous_poincare (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    Continuous (fun g : PoincareCover => poincare m hm g x) := by
  apply FockStrongContinuity.continuous_orbit_of_indexed_covariance
    (OneParticleSpace m hm) (massShellRestriction m hm)
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
    (poincareOneParticle m hm) (poincare m hm)
  · intro g
    exact secondQuantization_vacuum _ _
  · intro g f y hy
    exact secondQuantization_segalField _ _ _ hy
  · intro f
    exact continuous_poincareOneParticle m hm _

/-- The same completion argument covers the whole restricted Lorentz group. -/
theorem continuous_lorentzFock (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    Continuous (fun Λ : RestrictedLorentzGroup =>
      secondQuantization _ (lorentzPullback m hm Λ) x) := by
  apply FockStrongContinuity.continuous_orbit_of_indexed_covariance
    (OneParticleSpace m hm) (massShellRestriction m hm)
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
    (lorentzPullback m hm) (fun Λ => secondQuantization _ (lorentzPullback m hm Λ))
  · intro Λ
    exact secondQuantization_vacuum _ _
  · intro Λ f y hy
    exact secondQuantization_segalField _ _ _ hy
  · intro f
    exact continuous_lorentzPullback m hm _

/-- Zero translation really is the identity on the completed one-particle space. -/
@[simp] theorem oneParticleTranslation_zero (m : ℝ) (hm : 0 < m) :
    oneParticleTranslation m hm 0 = LinearIsometry.id := by
  have he : (oneParticleTranslation m hm 0).toContinuousLinearMap =
      ContinuousLinearMap.id ℂ (OneParticleSpace m hm) := by
    apply massShellRestriction_ext
    intro f
    change oneParticleTranslation m hm 0 (massShellRestriction m hm f) =
      massShellRestriction m hm f
    rw [oneParticleTranslation_restriction]
    exact congrArg (massShellRestriction m hm) (poincareActTestFn_one f)
  ext u
  exact DFunLike.congr_fun he u

/-- The pure Lorentz specialization of the actual product family. -/
theorem poincare_pureLorentz (m : ℝ) (hm : 0 < m) (A : SL2C) :
    poincare m hm (0, A) =
      secondQuantization _ (lorentzPullback m hm (sl2c_to_lorentz A)) := by
  unfold poincare poincareOneParticle
  rw [oneParticleTranslation_zero]
  rfl

/-- The actual normalized nonzero vacuum has a continuous constant orbit. -/
theorem continuous_vacuum_control (m : ℝ) (hm : 0 < m) :
    Continuous (fun g : PoincareCover => poincare m hm g (vacuum (OneParticleSpace m hm))) ∧
      ‖vacuum (OneParticleSpace m hm)‖ = 1 ∧
      ∀ g, poincare m hm g (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) :=
  ⟨continuous_poincare m hm _, vacuum_norm _, fun _ => secondQuantization_vacuum _ _⟩

/-- A compact bump supplies a nonzero one-particle vector with a continuous
Poincaré orbit genuinely moved by the explicit diagonal spin-matrix boost. -/
theorem continuous_moved_vector_control :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let hm : (0 : ℝ) < 8 := by norm_num
      let u : OneParticleSpace 8 hm := (h.memLp 2 (massShellMeasure 8 hm)).toLp h
      let x := oneParticleEmbedding (OneParticleSpace 8 hm) u
      let A : SL2C := ⟨!![(2 : ℂ), 0; 0, 1 / 2], by norm_num [Matrix.det_fin_two]⟩
      u ≠ 0 ∧ x ≠ 0 ∧ ‖x‖ = ‖u‖ ∧ x ∈ scalarFPDomain 8 hm ∧
        Continuous (fun g : PoincareCover => poincare 8 hm g x) ∧
        poincare 8 hm (0, A) x ≠ x := by
  obtain ⟨h, hs, h0, hu, hx, hn, hd, _, hmove⟩ := lorentz_nonidentity_control
  refine ⟨h, hs, h0, hu, hx, hn, hd, continuous_poincare 8 _ _, ?_⟩
  let A : SL2C := ⟨!![(2 : ℂ), 0; 0, 1 / 2], by norm_num [Matrix.det_fin_two]⟩
  have hp := poincare_pureLorentz 8 (by norm_num) A
  exact fun heq => hmove ((congrFun (congrArg DFunLike.coe hp) _).symm.trans heq)

example (x : ScalarFockSpace 1 (by norm_num)) :
    Continuous (fun a : MinkowskiSpace => poincare 1 (by norm_num) (a, 1) x) :=
  (continuous_poincare 1 (by norm_num) x).comp (continuous_id.prodMk continuous_const)

assert_pure_kernel massShell_locallyFinite
assert_pure_kernel massShell_innerRegular
assert_pure_kernel continuous_lorentzShellMap
assert_pure_kernel continuous_sl2c_to_lorentz
assert_pure_kernel continuous_lorentzPullback
assert_pure_kernel continuous_oneParticleTranslation
assert_pure_kernel continuous_oneParticleTranslation_joint
assert_pure_kernel continuous_poincareOneParticle
assert_pure_kernel continuous_poincare
assert_pure_kernel continuous_lorentzFock
assert_pure_kernel oneParticleTranslation_zero
assert_pure_kernel poincare_pureLorentz
assert_pure_kernel continuous_vacuum_control
assert_pure_kernel continuous_moved_vector_control

#check @continuous_poincare
#print axioms continuous_lorentzPullback
#print axioms continuous_poincare
#print axioms continuous_moved_vector_control

end PhysProof.FockAntiunitary
