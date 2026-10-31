import PhysProof.Physics.QFT.FreeField.FockAntiunitaryTranslations

/-!
# Actual Lorentz and Poincaré compatibility of the Fock antiunitary

The mass-shell Lorentz pullback is constructed from the earned invariant measure.
Complex conjugation commutes with this actual L² map. Composition with the
positive translation phase gives the original real-test Poincaré action and
its Fock lift obeys Θ U(a,A) = U(-a,A) Θ. A compact bump moved by a numerical
boost excludes an identity Lorentz family.

These are explicit operators built through public APIs. Agreement with the
private historical ScalarField representation is only source-inspected here;
no theorem identifies that private representation and no generic CPT
reconstruction conclusion is asserted.
-/

noncomputable section
open MeasureTheory
open scoped ComplexConjugate

namespace PhysProof.FockAntiunitary

open BoseFockSpace

local instance (m : ℝ) (hm : 0 < m) :
    CoeFun (OneParticleSpace m hm) (fun _ => PauliJordan.Momentum → ℂ) :=
  Lp.instCoeFun

/-- Fourier duality pulls momentum back through the Lorentz transpose. -/
def lorentzShellMap (m : ℝ) (Λ : RestrictedLorentzGroup) :
    PauliJordan.Momentum → PauliJordan.Momentum :=
  MassShellLorentz.shellMap m (MassShellLorentz.transposeLorentz Λ)

theorem lorentzShellMap_measurePreserving (m : ℝ) (hm : 0 < m)
    (Λ : RestrictedLorentzGroup) :
    MeasurePreserving (lorentzShellMap m Λ) (massShellMeasure m hm)
      (massShellMeasure m hm) :=
  MassShellLorentz.measurePreserving_shellMap m hm (MassShellLorentz.transposeLorentz Λ)

/-- The actual completed L² Lorentz pullback, with its earned isometry. -/
def lorentzPullback (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup) :
    OneParticleSpace m hm →ₗᵢ[ℂ] OneParticleSpace m hm :=
  Lp.compMeasurePreservingₗᵢ ℂ (lorentzShellMap m Λ)
    (lorentzShellMap_measurePreserving m hm Λ)

/-- Conjugation commutes with the real momentum change of variables. -/
theorem conjugate_lorentzPullback (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (u : OneParticleSpace m hm) :
    MassShellConjugation.conjugate m hm (lorentzPullback m hm Λ u) =
      lorentzPullback m hm Λ (MassShellConjugation.conjugate m hm u) := by
  have hφ := lorentzShellMap_measurePreserving m hm Λ
  apply Lp.ext
  filter_upwards [MassShellConjugation.conjugate_coeFn m hm (lorentzPullback m hm Λ u),
    Lp.coeFn_compMeasurePreserving (u : Lp ℂ 2 (massShellMeasure m hm)) hφ,
    Lp.coeFn_compMeasurePreserving
      (MassShellConjugation.conjugate m hm u : Lp ℂ 2 (massShellMeasure m hm)) hφ,
    hφ.quasiMeasurePreserving.ae_eq_comp (MassShellConjugation.conjugate_coeFn m hm u)]
      with p h1 h2 h3 h4
  change (MassShellConjugation.conjugate m hm (lorentzPullback m hm Λ u) :
    Lp ℂ 2 (massShellMeasure m hm)) p =
      (Lp.compMeasurePreserving (lorentzShellMap m Λ) hφ
        (MassShellConjugation.conjugate m hm u)) p
  simpa only [Function.comp_apply, lorentzPullback]
    using h1.trans ((congrArg conj h2).trans (h4.symm.trans h3.symm))

private theorem embed_eq_shell (m : ℝ) (hm : 0 < m) :
    massShellEmbed m hm = MassShellLorentz.shell m := by
  funext p
  ext i
  exact Fin.cases rfl (fun _ => rfl) i

/-- The public shell embedding transforms by the actual transpose matrix. -/
theorem embed_lorentzShellMap (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : PauliJordan.Momentum) :
    massShellEmbed m hm (lorentzShellMap m Λ p) =
      WithLp.toLp 2 (Λ.val.transpose.mulVec (WithLp.ofLp (massShellEmbed m hm p))) := by
  rw [embed_eq_shell]
  exact MassShellLorentz.shell_shellMap m hm (MassShellLorentz.transposeLorentz Λ) p

/-- The pullback acts on the actual Fourier restrictions of real Schwartz tests. -/
theorem lorentzPullback_restriction (m : ℝ) (hm : 0 < m) (A : SL2C)
    (f : SchwartzSpace4) :
    lorentzPullback m hm (sl2c_to_lorentz A) (massShellRestriction m hm f) =
      massShellRestriction m hm (poincareActTestFn (0, A) f) := by
  let φ := lorentzShellMap m (sl2c_to_lorentz A)
  have hφ := lorentzShellMap_measurePreserving m hm (sl2c_to_lorentz A)
  let u : Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v : Lp ℂ 2 (massShellMeasure m hm) :=
    massShellRestriction m hm (poincareActTestFn (0, A) f)
  change Lp.compMeasurePreserving φ hφ u = v
  symm
  apply Lp.ext
  have hu : u =ᵐ[massShellMeasure m hm] massShellRestrictionFn m hm f :=
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp
  have hv : v =ᵐ[massShellMeasure m hm]
      massShellRestrictionFn m hm (poincareActTestFn (0, A) f) :=
    (massShellRestrictionFn_memLp m hm (poincareActTestFn (0, A) f)).coeFn_toLp
  filter_upwards [hv, Lp.coeFn_compMeasurePreserving u hφ,
    hφ.quasiMeasurePreserving.ae_eq_comp hu] with p hvp hpp hup
  rw [hvp, hpp, hup]
  have hFourier (q : SchwartzSpace4) (z : EuclideanSpace ℝ (Fin 4)) :
      FourierTransform.fourierInv (toComplexSchwartz q) z =
        FourierTransform.fourierInv (fun x => (q x : ℂ)) z :=
    congrFun (SchwartzMap.fourierInv_coe (toComplexSchwartz q)) z
  simp only [Function.comp_apply] at *
  unfold massShellRestrictionFn
  rw [hFourier, PoincareFourierAction.fourierInv_poincareActTestFn ((0, A) : PoincareCover), hFourier]
  change _ = FourierTransform.fourierInv (fun x => (f x : ℂ))
    (massShellEmbed m hm (lorentzShellMap m (sl2c_to_lorentz A) p))
  rw [embed_lorentzShellMap]
  simp

/-- Positive translation phase after the actual Lorentz pullback. -/
def poincareOneParticle (m : ℝ) (hm : 0 < m) (g : PoincareCover) :
    OneParticleSpace m hm →ₗᵢ[ℂ] OneParticleSpace m hm :=
  (oneParticleTranslation m hm g.1).comp (lorentzPullback m hm (sl2c_to_lorentz g.2))

/-- Exact action of the explicit composed isometry on the original real tests. -/
theorem poincareOneParticle_restriction (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (f : SchwartzSpace4) :
    poincareOneParticle m hm g (massShellRestriction m hm f) =
      massShellRestriction m hm (poincareActTestFn g f) := by
  change oneParticleTranslation m hm g.1
    (lorentzPullback m hm (sl2c_to_lorentz g.2) (massShellRestriction m hm f)) = _
  rw [lorentzPullback_restriction, oneParticleTranslation_restriction,
    ← poincareActTestFn_mul ((g.1, (1 : SL2C)) : PoincareCover) ((0, g.2) : PoincareCover)]
  have hg : (⟨g.1, (1 : SL2C)⟩ * ⟨0, g.2⟩ : PoincareCover) = g := by
    rcases g with ⟨a, A⟩
    change (⟨a + lorentzAction (sl2c_to_lorentz 1) 0, 1 * A⟩ : PoincareCover) = ⟨a, A⟩
    simp [lorentzAction]
  rw [hg]

/-- The actual test-action multiplication determines the completed isometries. -/
theorem poincareOneParticle_mul (m : ℝ) (hm : 0 < m) (g₁ g₂ : PoincareCover) :
    poincareOneParticle m hm (g₁ * g₂) =
      (poincareOneParticle m hm g₁).comp (poincareOneParticle m hm g₂) := by
  have he : (poincareOneParticle m hm (g₁ * g₂)).toContinuousLinearMap =
      ((poincareOneParticle m hm g₁).comp
        (poincareOneParticle m hm g₂)).toContinuousLinearMap := by
    apply massShellRestriction_ext
    intro f
    change poincareOneParticle m hm (g₁ * g₂) (massShellRestriction m hm f) =
      poincareOneParticle m hm g₁ (poincareOneParticle m hm g₂ (massShellRestriction m hm f))
    simp only [poincareOneParticle_restriction, poincareActTestFn_mul]
  ext u
  exact DFunLike.congr_fun he u

@[simp] theorem poincareOneParticle_one (m : ℝ) (hm : 0 < m) :
    poincareOneParticle m hm 1 = LinearIsometry.id := by
  have he : (poincareOneParticle m hm 1).toContinuousLinearMap =
      ContinuousLinearMap.id ℂ (OneParticleSpace m hm) := by
    apply massShellRestriction_ext
    intro f
    change poincareOneParticle m hm 1 (massShellRestriction m hm f) = massShellRestriction m hm f
    rw [poincareOneParticle_restriction, poincareActTestFn_one]
  ext u
  exact DFunLike.congr_fun he u

/-- The actual antiunitary reverses translation and commutes with Lorentz action. -/
theorem conjugate_poincareOneParticle (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (u : OneParticleSpace m hm) :
    MassShellConjugation.conjugate m hm (poincareOneParticle m hm g u) =
      poincareOneParticle m hm (-g.1, g.2) (MassShellConjugation.conjugate m hm u) := by
  change MassShellConjugation.conjugate m hm
    (oneParticleTranslation m hm g.1 (lorentzPullback m hm (sl2c_to_lorentz g.2) u)) = _
  rw [conjugate_oneParticle_translation, conjugate_lorentzPullback]
  rfl

/-- Explicit second quantization of the constructed Poincaré isometries. -/
def poincare (m : ℝ) (hm : 0 < m) (g : PoincareCover) :
    ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
  secondQuantization (OneParticleSpace m hm) (poincareOneParticle m hm g)

/-- The constructed Fock family respects the actual Poincaré group product. -/
theorem poincare_mul (m : ℝ) (hm : 0 < m) (g₁ g₂ : PoincareCover) :
    poincare m hm (g₁ * g₂) = (poincare m hm g₁).comp (poincare m hm g₂) := by
  unfold poincare
  rw [poincareOneParticle_mul, secondQuantization_comp]
  ext x
  rfl

@[simp] theorem poincare_one (m : ℝ) (hm : 0 < m) :
    poincare m hm 1 = ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  unfold poincare
  rw [poincareOneParticle_one, secondQuantization_id]
  ext x
  rfl

theorem massShell_poincare (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (x : ScalarFockSpace m hm) :
    (massShell m hm).toFun (poincare m hm g x) =
      poincare m hm (-g.1, g.2) ((massShell m hm).toFun x) :=
  lift_secondQuantization _ _ _ _ (conjugate_poincareOneParticle m hm g) x

/-- Pure Lorentz commutation on every completed Fock vector. -/
theorem massShell_lorentz (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (x : ScalarFockSpace m hm) :
    (massShell m hm).toFun (secondQuantization _ (lorentzPullback m hm Λ) x) =
      secondQuantization _ (lorentzPullback m hm Λ) ((massShell m hm).toFun x) :=
  lift_secondQuantization _ _ _ _ (conjugate_lorentzPullback m hm Λ) x

/-- The public rational boost sends mass-eight rest momentum to `(0,0,15)`. -/
theorem rationalBoost_shell_rest :
    lorentzShellMap 8 PoincareFourierAction.rationalBoost 0 =
      WithLp.toLp 2 ![0, 0, 15] := by
  ext i
  fin_cases i <;>
    norm_num [lorentzShellMap, MassShellLorentz.shellMap_apply,
      MassShellLorentz.transposeLorentz_val, PoincareFourierAction.rationalBoost_matrix,
      Matrix.transpose_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_succ,
      MassShellLorentz.shell, MassShellLorentz.energy,
      Matrix.cons_val_succ, Matrix.cons_val_zero, Matrix.cons_val_fin_one,
      Matrix.cons_val_two, Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons, Fin.ext_iff]

private theorem eight_pos : (0 : ℝ) < 8 := by norm_num

/-- A compact momentum bump and its nonzero one-particle Fock vector are genuinely
moved by this Lorentz boost. Point evaluation is used only after continuous
representatives are identified from their almost-everywhere equality. -/
theorem lorentz_nonidentity_control :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let u : OneParticleSpace 8 eight_pos :=
        (h.memLp 2 (massShellMeasure 8 eight_pos)).toLp h
      let x := oneParticleEmbedding (OneParticleSpace 8 eight_pos) u
      u ≠ 0 ∧ x ≠ 0 ∧ ‖x‖ = ‖u‖ ∧ x ∈ scalarFPDomain 8 eight_pos ∧
        lorentzPullback 8 eight_pos PoincareFourierAction.rationalBoost u ≠ u ∧
        secondQuantization _
          (lorentzPullback 8 eight_pos PoincareFourierAction.rationalBoost) x ≠ x := by
  have hm : (0 : ℝ) < 8 := eight_pos
  let b : ContDiffBump (0 : PauliJordan.Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SchwartzMap PauliJordan.Momentum ℂ :=
    SchwartzMap.postcompCLM Complex.ofRealCLM (b.hasCompactSupport.toSchwartzMap b.contDiff)
  have hh (p : PauliJordan.Momentum) : h p = (b p : ℂ) := rfl
  have h0 : h 0 = 1 := by
    rw [hh, b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])]
    norm_num
  have hb : h (lorentzShellMap 8 PoincareFourierAction.rationalBoost 0) = 0 := by
    rw [rationalBoost_shell_rest, hh, b.zero_of_le_dist]
    · norm_num
    · norm_num [b, dist_eq_norm, EuclideanSpace.norm_eq, Fin.sum_univ_three,
        Matrix.cons_val_succ, Matrix.cons_val_zero, Matrix.cons_val_fin_one,
        Matrix.cons_val_two, Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons, Fin.ext_iff]
  let u : OneParticleSpace 8 hm := (h.memLp 2 (massShellMeasure 8 hm)).toLp h
  have hu : (u : Lp ℂ 2 (massShellMeasure 8 hm)) =ᵐ[massShellMeasure 8 hm] h :=
    (h.memLp 2 (massShellMeasure 8 hm)).coeFn_toLp
  have hne : u ≠ 0 := by
    intro hz
    have hae : (h : PauliJordan.Momentum → ℂ) =ᵐ[massShellMeasure 8 hm] 0 := by
      rw [hz] at hu
      exact hu.symm.trans (Lp.coeFn_zero _ _ _)
    have hall := (Continuous.ae_eq_iff_eq (massShellMeasure 8 hm)
      h.continuous continuous_const).mp hae
    exact one_ne_zero (h0.symm.trans (congrFun hall 0))
  have hmove : lorentzPullback 8 hm PoincareFourierAction.rationalBoost u ≠ u := by
    intro heq
    let φ := lorentzShellMap 8 PoincareFourierAction.rationalBoost
    have hφ := lorentzShellMap_measurePreserving 8 hm PoincareFourierAction.rationalBoost
    have he : (fun p => h (φ p)) =ᵐ[massShellMeasure 8 hm] h := by
      have hp := Lp.coeFn_compMeasurePreserving (u : Lp ℂ 2 (massShellMeasure 8 hm)) hφ
      change (lorentzPullback 8 hm PoincareFourierAction.rationalBoost u :
        Lp ℂ 2 (massShellMeasure 8 hm)) =ᵐ[_] _ at hp
      rw [heq] at hp
      filter_upwards [hu, hp, hφ.quasiMeasurePreserving.ae_eq_comp hu] with p h1 h2 h3
      exact h3.symm.trans (h2.symm.trans h1)
    have hcont : Continuous φ :=
      (MassShellLorentz.shellHomeomorph 8 hm
        (MassShellLorentz.transposeLorentz PoincareFourierAction.rationalBoost)).continuous
    have hall := (Continuous.ae_eq_iff_eq (massShellMeasure 8 hm)
      (h.continuous.comp hcont) h.continuous).mp he
    have he0 := congrFun hall 0
    change h (lorentzShellMap 8 PoincareFourierAction.rationalBoost 0) = h 0 at he0
    rw [hb, h0] at he0
    exact zero_ne_one he0
  let x := oneParticleEmbedding (OneParticleSpace 8 hm) u
  have hx : x ≠ 0 := by
    intro hz
    exact hne ((oneParticleEmbedding _).injective (hz.trans (map_zero _).symm))
  refine ⟨h, b.hasCompactSupport.comp_left (g := Complex.ofReal) (by simp), h0,
    hne, hx, (oneParticleEmbedding _).norm_map u, pureFock_mem_finiteParticle _ _ _, hmove, ?_⟩
  intro heq
  change secondQuantization _ _ (pureFock _ 1 (fun _ => u)) = pureFock _ 1 (fun _ => u) at heq
  rw [secondQuantization_pureFock] at heq
  exact hmove ((oneParticleEmbedding _).injective heq)

#check conjugate_lorentzPullback
#check poincareOneParticle_restriction
#check massShell_poincare
#check lorentz_nonidentity_control

example (A : SL2C) (x : ScalarFockSpace 1 one_pos) :
    (massShell 1 one_pos).toFun (poincare 1 one_pos (0, A) x) =
      poincare 1 one_pos (0, A) ((massShell 1 one_pos).toFun x) := by
  simpa using massShell_poincare 1 one_pos (0, A) x

assert_pure_kernel lorentzShellMap_measurePreserving
assert_pure_kernel lorentzPullback
assert_pure_kernel conjugate_lorentzPullback
assert_pure_kernel embed_lorentzShellMap
assert_pure_kernel lorentzPullback_restriction
assert_pure_kernel poincareOneParticle
assert_pure_kernel poincareOneParticle_restriction
assert_pure_kernel poincareOneParticle_mul
assert_pure_kernel poincareOneParticle_one
assert_pure_kernel poincare_mul
assert_pure_kernel poincare_one
assert_pure_kernel conjugate_poincareOneParticle
assert_pure_kernel poincare
assert_pure_kernel massShell_poincare
assert_pure_kernel massShell_lorentz
assert_pure_kernel rationalBoost_shell_rest
assert_pure_kernel lorentz_nonidentity_control

#print axioms poincareOneParticle_restriction
#print axioms massShell_poincare
#print axioms lorentz_nonidentity_control

end PhysProof.FockAntiunitary
