import PhysProof.Physics.QFT.HKClustering.Fredenhagen
/-!
# Controls for the abstract Fredenhagen theorem

Finite-dimensional models cannot exhibit nonzero covariance: `twoLevel_premises_force_zero`. That is
why the non-vacuity control with nonzero covariance is on the actual free net
(`FredenhagenFreeNet.free_net_nonvacuous`). Here:

* each predicate fires and fails on a concrete model;
* removing commutation makes the conclusion false on `ℂ²`;
* removing nondegeneracy makes the conclusion false on `ℂ²`, with all other premises holding.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FredenhagenControls
open Fredenhagen SpectralCorrelationDecay SpectralCorrelationDecay.TwoLevel
open UnboundedOperator BorelPVM

/-- The two-level model `H = diag(0, 1)` on `ℂ²` meets all spectral hypotheses at `m = 1`. -/
theorem twoLevel_gappedVacuum : GappedVacuum pvm 1 vacuum := by
  refine ⟨one_pos, ?_, vacuum_norm, ?_⟩
  · apply proj_eq_zero
    intro i hi
    apply hi
    fin_cases i
    · left; simp [energy]
    · right; simp [energy]
  · apply ContinuousLinearMap.ext
    intro v
    exact zeroProjection_eq_vacuum v

/-- Negated control, `support` clause: the same model has spectrum at `1`, below `m = 2`. -/
theorem not_gappedVacuum_mass_two : ¬ GappedVacuum pvm 2 vacuum := by
  intro h
  have he := h.support
  have hs : (pvm.proj ({0} ∪ Ici 2)ᶜ (measurableSet_offSpectrum 2)).toClm excited = excited := by
    change (pvm.proj _ _).toClm (basis 1) = basis 1
    rw [proj_basis, indSymbol_apply_mem (by norm_num [energy]), one_smul]
  rw [he] at hs
  exact excited_ne_zero hs.symm

/-- Negated control, nondegeneracy clause: the excited vector is not the zero eigenvector. -/
theorem not_gappedVacuum_wrong_vector : ¬ GappedVacuum pvm 1 excited := by
  intro h
  have h1 := h.proj_zero_vacuum
  have h2 : (pvm.proj {0} (measurableSet_singleton 0)).toClm excited = 0 := zeroProjection_excited
  rw [h2] at h1
  exact excited_ne_zero h1.symm

theorem inner_vv : inner ℂ vacuum vacuum = (1 : ℂ) := twoLevel_gappedVacuum.inner_self_eq_one

theorem inner_ee : inner ℂ excited excited = (1 : ℂ) := by
  rw [inner_self_eq_norm_sq_to_K, excited_norm]
  simp

theorem inner_ve : inner ℂ vacuum excited = (0 : ℂ) :=
  basis.orthonormal.inner_eq_zero (by decide : (0 : Fin 2) ≠ 1)

theorem inner_ev : inner ℂ excited vacuum = (0 : ℂ) :=
  basis.orthonormal.inner_eq_zero (by decide : (1 : Fin 2) ≠ 0)

/-- The flip `σ_x`. -/
def flip : Space →L[ℂ] Space :=
  InnerProductSpace.rankOne ℂ excited vacuum + InnerProductSpace.rankOne ℂ vacuum excited

theorem flip_vacuum : flip vacuum = excited := by
  simp [flip, inner_ev, vacuum_norm]

theorem flip_excited : flip excited = vacuum := by
  simp [flip, inner_ve, excited_norm]

theorem flip_adjoint : flip.adjoint = flip := by
  simp only [flip, map_add, InnerProductSpace.adjoint_rankOne]
  exact add_comm _ _

theorem covariance_flip : covariance vacuum flip flip = 1 := by
  simp only [covariance, flip_vacuum, flip_excited, inner_vv, inner_ve, mul_zero, sub_zero]

theorem legs_flip : ‖flip.adjoint vacuum‖ * ‖flip vacuum‖ * ‖flip vacuum‖ *
    ‖flip.adjoint vacuum‖ = 1 := by
  simp only [flip_adjoint, flip_vacuum, excited_norm]
  norm_num

/-- **Commutation is load-bearing.** The spectral hypotheses hold, the conclusion is false at every
positive `τ`, hence commutation fails at every positive `τ`. This also shows `CommutesOnCollar` can
fail. -/
theorem commutation_load_bearing {τ : ℝ} (hτ : 0 < τ) :
    GappedVacuum pvm 1 vacuum ∧
      ¬ ‖covariance vacuum flip flip‖ ≤ Real.exp (-1 * τ) *
        Real.sqrt (‖flip.adjoint vacuum‖ * ‖flip vacuum‖ * ‖flip vacuum‖ *
          ‖flip.adjoint vacuum‖) ∧
      ¬ CommutesOnCollar pvm τ flip flip := by
  have hn : ¬ ‖covariance vacuum flip flip‖ ≤ Real.exp (-1 * τ) *
      Real.sqrt (‖flip.adjoint vacuum‖ * ‖flip vacuum‖ * ‖flip vacuum‖ *
        ‖flip.adjoint vacuum‖) := by
    rw [legs_flip, covariance_flip, norm_one, Real.sqrt_one, mul_one]
    exact not_le_of_gt (Real.exp_lt_one_iff.mpr (by linarith))
  exact ⟨twoLevel_gappedVacuum, hn, fun hc => hn (fredenhagen_open twoLevel_gappedVacuum hτ hc)⟩

/-- The number operator. -/
def number : Space →L[ℂ] Space := InnerProductSpace.rankOne ℂ excited excited

theorem expOp_basis (t : ℝ) (i : Fin 2) :
    pvm.expOp t (basis i) = expFun t (energy i) • basis i := by
  unfold BorelPVM.expOp pvm
  rw [← diagOnBasis_eq_offDiagOpB basis energy (expFun t)
    1 zero_le_one (fun s => (BorelPVM.expFun_norm t s).le) (expFun_continuous t)]
  apply basis.repr.injective
  ext j
  simp only [diagOnBasis_repr_apply, map_smul, lp.coeFn_smul, Pi.smul_apply,
    smul_eq_mul]
  rw [basis.repr_self]
  by_cases hij : j = i
  · subst j
    rfl
  · simp [lp.single_apply, hij]

theorem decomposition (v : Space) :
    v = inner ℂ vacuum v • vacuum + inner ℂ excited v • excited := by
  have h := (EuclideanSpace.basisFun (Fin 2) ℂ).sum_repr' v
  rw [Fin.sum_univ_two] at h
  have hv : vacuum = (EuclideanSpace.basisFun (Fin 2) ℂ) 0 := by
    simp [vacuum, basis]
  have he : excited = (EuclideanSpace.basisFun (Fin 2) ℂ) 1 := by
    simp [excited, basis]
  rw [hv, he]
  exact h.symm

theorem expFun_energy_zero (t : ℝ) : expFun t (energy 0) = 1 := by
  simp [expFun, energy]

theorem expFun_energy_one (t : ℝ) : expFun t (energy 1) = Complex.exp (Complex.I * t) := by
  simp [expFun, energy]

/-- The group on `ℂ²`, explicitly. -/
theorem expOp_apply (t : ℝ) (v : Space) :
    pvm.expOp t v = inner ℂ vacuum v • vacuum +
      (Complex.exp (Complex.I * t) * inner ℂ excited v) • excited := by
  conv_lhs => rw [decomposition v]
  rw [map_add, map_smul, map_smul]
  have h0 : pvm.expOp t vacuum = vacuum := by
    change pvm.expOp t (basis 0) = basis 0
    rw [expOp_basis, expFun_energy_zero, one_smul]
  have h1 : pvm.expOp t excited = Complex.exp (Complex.I * t) • excited := by
    change pvm.expOp t (basis 1) = _ • basis 1
    rw [expOp_basis, expFun_energy_one]
  rw [h0, h1, smul_smul, mul_comm]

/-- The matrix coefficient on `ℂ²`. -/
theorem coefficient (X Y : Space →L[ℂ] Space) (t : ℝ) :
    inner ℂ vacuum (X (pvm.expOp t (Y vacuum))) =
      inner ℂ vacuum (Y vacuum) * inner ℂ vacuum (X vacuum) +
        Complex.exp (Complex.I * t) *
          (inner ℂ excited (Y vacuum) * inner ℂ vacuum (X excited)) := by
  rw [expOp_apply, map_add, map_smul, map_smul, inner_add_right, inner_smul_right,
    inner_smul_right]
  ring

/-- **On `ℂ²` the premises force zero covariance.** So no two-level model can serve as a non-vacuity
control with nonzero covariance, for any `τ > 0`. `bounded_generator_forces_zero` below is the
general form. -/
theorem twoLevel_premises_force_zero {τ : ℝ} (hτ : 0 < τ) {A B : Space →L[ℂ] Space}
    (hc : CommutesOnCollar pvm τ A B) : covariance vacuum A B = 0 := by
  have hm := fun t ht => boundary_match twoLevel_gappedVacuum hc t ht
  set p := inner ℂ excited (B vacuum) * inner ℂ vacuum (A excited) with hp
  set q := inner ℂ excited (A vacuum) * inner ℂ vacuum (B excited) with hq
  have key : ∀ t : ℝ, |t| < τ →
      Complex.exp (Complex.I * t) * p = Complex.exp (Complex.I * ((-t : ℝ) : ℂ)) * q := by
    intro t ht
    have := hm t ht
    rw [coefficient, coefficient] at this
    have hcomm : inner ℂ vacuum (B vacuum) * inner ℂ vacuum (A vacuum) =
        inner ℂ vacuum (A vacuum) * inner ℂ vacuum (B vacuum) := mul_comm _ _
    rw [hcomm] at this
    exact add_left_cancel this
  have hpq : p = q := by
    have := key 0 (by simpa using hτ)
    simpa using this
  let s : ℝ := min (τ / 2) 1
  have hs0 : 0 < s := lt_min (half_pos hτ) one_pos
  have hsτ : |s| < τ := by
    rw [abs_of_pos hs0]
    exact lt_of_le_of_lt (min_le_left _ _) (half_lt_self hτ)
  have hsπ : s < Real.pi := lt_of_le_of_lt (min_le_right _ _)
    (lt_trans (by norm_num) Real.pi_gt_three)
  have hsin : Real.sin s ≠ 0 := (Real.sin_pos_of_pos_of_lt_pi hs0 hsπ).ne'
  have hk := key s hsτ
  rw [← hpq] at hk
  have hp0 : p = 0 := by
    have h1 : Complex.exp (Complex.I * s) = Complex.cos s + Complex.sin s * Complex.I := by
      rw [mul_comm, Complex.exp_mul_I]
    have h2 : Complex.exp (Complex.I * ((-s : ℝ) : ℂ)) =
        Complex.cos s - Complex.sin s * Complex.I := by
      rw [mul_comm, Complex.exp_mul_I]
      push_cast
      rw [Complex.cos_neg, Complex.sin_neg]
      ring
    rw [h1, h2] at hk
    have h3 : (2 * Complex.sin s * Complex.I) * p = 0 := by
      linear_combination hk
    have h4 : (2 * Complex.sin s * Complex.I) ≠ 0 := by
      refine mul_ne_zero (mul_ne_zero two_ne_zero ?_) Complex.I_ne_zero
      rw [← Complex.ofReal_sin]
      exact_mod_cast hsin
    exact (mul_eq_zero.mp h3).resolve_left h4
  have h0 := coefficient A B 0
  rw [BorelPVM.expOp_zero] at h0
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero, one_mul] at h0
  change inner ℂ vacuum (A (B vacuum)) = _ at h0
  unfold covariance
  rw [h0, ← hp, hp0, add_zero, mul_comm]
  exact sub_self _

/-- Premise-fires control for `CommutesOnCollar` on `ℂ²`, with a nonscalar operator. -/
theorem number_commutes (τ : ℝ) : CommutesOnCollar pvm τ number number := by
  intro t _
  have he : (pvm.expOp t).comp (number.comp (pvm.expOp (-t))) = number := by
    apply ContinuousLinearMap.ext
    intro v
    change pvm.expOp t (number (pvm.expOp (-t) v)) = number v
    have h1 : number v = inner ℂ excited v • excited := rfl
    have h2 : number (pvm.expOp (-t) v) = inner ℂ excited (pvm.expOp (-t) v) • excited := rfl
    rw [h1, h2, expOp_apply (-t) v, inner_add_right, inner_smul_right, inner_smul_right, inner_ev,
      inner_ee, map_smul, expOp_apply t excited, inner_ve, inner_ee]
    simp only [mul_zero, zero_add, mul_one, zero_smul, smul_smul]
    congr 1
    push_cast
    rw [mul_right_comm, ← Complex.exp_add]
    have : Complex.I * -(t : ℂ) + Complex.I * (t : ℂ) = 0 := by ring
    rw [this, Complex.exp_zero, one_mul]
  rw [he]

theorem number_nonscalar : ∀ c : ℂ, number ≠ c • ContinuousLinearMap.id ℂ Space := by
  intro c hc
  have h0 := congrArg (fun T : Space →L[ℂ] Space => T vacuum) hc
  have h1 := congrArg (fun T : Space →L[ℂ] Space => T excited) hc
  simp only [number, InnerProductSpace.rankOne_apply, smul_apply,
    ContinuousLinearMap.id_apply, inner_ev, inner_ee, zero_smul, one_smul] at h0 h1
  have hc0 : c = 0 := by
    have h := congrArg (fun v => inner ℂ vacuum v) h0
    simp only [inner_zero_right, inner_smul_right, inner_vv, mul_one] at h
    exact h.symm
  rw [hc0, zero_smul] at h1
  exact excited_ne_zero h1

theorem dirac_expOp (t : ℝ) : (BorelPVM.dirac (H := Space) 0).expOp t = 1 := by
  symm
  apply BorelPVM.eq_offDiagOpB_of_inner
  intro x y
  rw [BorelPVM.offDiagIntegralB_dirac]
  simp [expFun]

/-- **Nondegeneracy is load-bearing.** `H = 0` on `ℂ²` (the Dirac PVM at zero, two-dimensional ground
space). Every premise except `zero_eq` holds, and the conclusion is false at every positive
`m`, `τ`. -/
theorem nondegeneracy_load_bearing {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ) :
    let E := BorelPVM.dirac (H := Space) 0
    E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero ∧
      ‖vacuum‖ = 1 ∧
      (∀ t : ℝ, Commute ((E.expOp t).comp (flip.comp (E.expOp (-t)))) flip) ∧
      (E.proj {0} (measurableSet_singleton 0)).toClm ≠ InnerProductSpace.rankOne ℂ vacuum vacuum ∧
      ¬ ‖covariance vacuum flip flip‖ ≤ Real.exp (-m * τ) *
        Real.sqrt (‖flip.adjoint vacuum‖ * ‖flip vacuum‖ * ‖flip vacuum‖ *
          ‖flip.adjoint vacuum‖) := by
  intro E
  refine ⟨?_, vacuum_norm, ?_, ?_, ?_⟩
  · simp [E, BorelPVM.dirac]
  · intro t
    have he : (E.expOp t).comp (flip.comp (E.expOp (-t))) = flip := by
      simp only [E, dirac_expOp]
      rfl
    rw [he]
  · intro he
    have h1 := congrArg (fun T : Space →L[ℂ] Space => T excited) he
    have h2 : (E.proj {0} (measurableSet_singleton 0)).toClm excited = excited := by
      simp [E, BorelPVM.dirac, OrthogonalProjection.id]
    simp only [h2, InnerProductSpace.rankOne_apply, inner_ve, zero_smul] at h1
    exact excited_ne_zero h1
  · rw [legs_flip, covariance_flip, norm_one, Real.sqrt_one, mul_one]
    exact not_le_of_gt (Real.exp_lt_one_iff.mpr (by nlinarith [mul_pos hm hτ]))

#print axioms twoLevel_gappedVacuum
#print axioms not_gappedVacuum_mass_two
#print axioms not_gappedVacuum_wrong_vector
#print axioms commutation_load_bearing
#print axioms twoLevel_premises_force_zero
#print axioms number_commutes
#print axioms number_nonscalar
#print axioms nondegeneracy_load_bearing

end PhysProof.FredenhagenControls
