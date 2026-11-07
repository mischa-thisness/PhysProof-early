import WightmanTieFinal

/-!
# skeptic-round3 mutants on `WightmanRealization.covariant`

M-cov-1. Delete `covariant`. The two-point constant net then has a "realization" in every gapped theory,
and it fails the predicate at every rate. So the field is load-bearing for the transfer.

M-cov-2. Keep `covariant` only for time translations. The lab-frame headlines (`hasCommutationClustering`,
`hasCollarMassGap`) still go through, so the full Poincare covariance is not what they use.
-/

noncomputable section
open Set Filter

namespace PhysProof.WightmanTie.SkepticMut
open Fredenhagen Commutation FreeScalarLocalityBoundaryMatching

universe w x

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **Mutant M-cov-1**: `WightmanRealization` with the `covariant` field deleted. -/
structure RealizationNoCov (hk : HKTheory.{w, x}) (qft : WightmanTheory FI H) where
  rep : hk.net.globalAlgebra →⋆ₐ[ℂ] (H →L[ℂ] H)
  state_eq : ∀ a : hk.net.globalAlgebra, hk.vacuum a = inner ℂ qft.vacuum (rep a qft.vacuum)

/-- A unit vector orthogonal to the vacuum, in any gapped theory. -/
theorem exists_unit_orth (qft : WightmanTheory FI H) {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    ∃ v : H, ‖v‖ = 1 ∧ inner ℂ qft.vacuum v = (0 : ℂ) := by
  have hnl := not_line_of_hasMassGap qft hgap
  push Not at hnl
  obtain ⟨ψ, hψ⟩ := hnl
  set w : H := ψ - inner ℂ qft.vacuum ψ • qft.vacuum with hw
  have hwne : w ≠ 0 := fun h0 => hψ (inner ℂ qft.vacuum ψ) (sub_eq_zero.mp h0)
  have hnorm : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hwne
  have horth : inner ℂ qft.vacuum w = (0 : ℂ) := by
    rw [hw, inner_sub_right, inner_smul_right, inner_vacuum_self, mul_one, sub_self]
  refine ⟨((‖w‖ : ℂ))⁻¹ • w, ?_, ?_⟩
  · rw [norm_smul, norm_inv, Complex.norm_real, norm_norm, inv_mul_cancel₀ hnorm]
  · rw [inner_smul_right, horth, mul_zero]

/-- `P x = ⟪w, x⟫ w`. -/
def projOn (w : H) : H →L[ℂ] H := InnerProductSpace.rankOne ℂ w w

omit [CompleteSpace H] in
theorem projOn_apply (w x : H) : projOn w x = inner ℂ w x • w := rfl

omit [CompleteSpace H] in
theorem projOn_idem {w : H} (hw : inner ℂ w w = (1 : ℂ)) : projOn w * projOn w = projOn w := by
  apply ContinuousLinearMap.ext
  intro x
  change projOn w (projOn w x) = projOn w x
  rw [projOn_apply, projOn_apply, inner_smul_right, hw, mul_one]

theorem projOn_star (w : H) : star (projOn w) = projOn w := by
  rw [ContinuousLinearMap.star_eq_adjoint]
  apply ContinuousLinearMap.ext
  intro x
  apply ext_inner_right ℂ
  intro y
  rw [ContinuousLinearMap.adjoint_inner_left, projOn_apply, projOn_apply, inner_smul_right,
    inner_smul_left, inner_conj_symm]
  ring

/-- `f ↦ f true • P + f false • (1 - P)`, a unital star homomorphism for a self-adjoint idempotent `P`. -/
def twoRep (P : H →L[ℂ] H) (hPP : P * P = P) (hPs : star P = P) :
    Two →⋆ₐ[ℂ] (H →L[ℂ] H) where
  toFun f := f true • P + f false • (1 - P)
  map_one' := by
    simp only [Pi.one_apply, one_smul]
    abel
  map_mul' f g := by
    have h1 : P * (1 - P) = 0 := by rw [mul_sub, mul_one, hPP, sub_self]
    have h2 : (1 - P) * P = 0 := by rw [sub_mul, one_mul, hPP, sub_self]
    have h3 : (1 - P) * (1 - P) = 1 - P := by rw [sub_mul, one_mul, h1, sub_zero]
    simp only [Pi.mul_apply, add_mul, mul_add, smul_mul_assoc, mul_smul_comm, smul_smul, hPP, h1, h2,
      h3, smul_zero, add_zero, zero_add]
    ring_nf
  map_zero' := by simp
  map_add' f g := by
    simp only [Pi.add_apply, add_smul]
    abel
  commutes' c := by
    simp only [Algebra.algebraMap_eq_smul_one, Pi.smul_apply, Pi.one_apply, smul_eq_mul, mul_one]
    rw [← smul_add]
    congr 1
    abel
  map_star' f := by
    simp only [Pi.star_apply, star_add, star_smul, star_sub, star_one, hPs]

/-- The mixing vector `w = (Ω + v)/√2`. -/
def mixVec (qft : WightmanTheory FI H) (v : H) : H :=
  (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) • (qft.vacuum + v)

theorem sqrt2_sq : ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ)) * ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ)) = (1 / 2 : ℂ) := by
  have h : ((Real.sqrt 2)⁻¹ : ℝ) * (Real.sqrt 2)⁻¹ = 1 / 2 := by
    rw [← mul_inv, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have := congrArg (fun r : ℝ => (r : ℂ)) h
  push_cast at this ⊢
  exact this

theorem mixVec_inner_vacuum (qft : WightmanTheory FI H) {v : H}
    (hv0 : inner ℂ qft.vacuum v = (0 : ℂ)) :
    inner ℂ (mixVec qft v) qft.vacuum = (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) := by
  rw [mixVec, inner_smul_left, Complex.conj_ofReal, inner_add_left, inner_vacuum_self,
    inner_eq_zero_symm.mp hv0, add_zero, mul_one]

theorem vacuum_inner_mixVec (qft : WightmanTheory FI H) {v : H}
    (hv0 : inner ℂ qft.vacuum v = (0 : ℂ)) :
    inner ℂ qft.vacuum (mixVec qft v) = (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) := by
  rw [mixVec, inner_smul_right, inner_add_right, inner_vacuum_self, hv0, add_zero, mul_one]

theorem mixVec_inner_self (qft : WightmanTheory FI H) {v : H} (hv1 : ‖v‖ = 1)
    (hv0 : inner ℂ qft.vacuum v = (0 : ℂ)) :
    inner ℂ (mixVec qft v) (mixVec qft v) = (1 : ℂ) := by
  have hvv : inner ℂ v v = (1 : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K, hv1]; simp
  rw [mixVec, inner_smul_left, inner_smul_right, Complex.conj_ofReal, inner_add_left, inner_add_right,
    inner_add_right, inner_vacuum_self, hv0, inner_eq_zero_symm.mp hv0, hvv, ← mul_assoc, sqrt2_sq]
  norm_num

/-- **The two-point constant net has a covariance-free realization in any theory with a unit vector
orthogonal to the vacuum.** -/
def twoConstNoCov (qft : WightmanTheory FI H) (v : H) (hv1 : ‖v‖ = 1)
    (hv0 : inner ℂ qft.vacuum v = (0 : ℂ)) : RealizationNoCov twoConstHK qft where
  rep := twoRep (projOn (mixVec qft v)) (projOn_idem (mixVec_inner_self qft hv1 hv0)) (projOn_star _)
  state_eq := fun a => by
    have hP : inner ℂ qft.vacuum (projOn (mixVec qft v) qft.vacuum) = (1 / 2 : ℂ) := by
      rw [projOn_apply, inner_smul_right, mixVec_inner_vacuum qft hv0, vacuum_inner_mixVec qft hv0,
        sqrt2_sq]
    change (1 / 2 : ℂ) * (a true + a false) =
      inner ℂ qft.vacuum ((a true • projOn (mixVec qft v) + a false • (1 - projOn (mixVec qft v)))
        qft.vacuum)
    rw [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply, inner_add_right, inner_smul_right,
      inner_smul_right, inner_sub_right, hP, inner_vacuum_self]
    ring

/-- **M-cov-1, the load-bearing control.** Without `covariant`, the transfer statement is false: on the
actual free theory (gap `2πm`, nondegenerate), the two-point constant net is "realized" and does not
cluster at any rate. -/
theorem noCov_transfer_false :
    ¬ ∀ (hk : HKTheory.{0, 0}) (m : ℝ) (hm : 0 < m) (_ : RealizationNoCov hk (freeWightman m hm)) (Δ : ℝ),
        (freeWightman m hm).hasMassGap Δ → ZeroEnergyNondegenerate (freeWightman m hm) →
        HasCommutationClustering hk Δ := by
  intro h
  obtain ⟨v, hv1, hv0⟩ := exists_unit_orth (freeWightman 1 one_pos) (freeWightman_hasMassGap 1 one_pos)
  exact twoConst_not_clustering _ (h twoConstHK 1 one_pos (twoConstNoCov _ v hv1 hv0) _
    (freeWightman_hasMassGap 1 one_pos) (freeWightman_nondegenerate 1 one_pos))

/-- The same net and theory, with `covariant` restored: there is no realization. -/
theorem withCov_none : IsEmpty (WightmanRealization twoConstHK (freeWightman 1 one_pos)) :=
  twoConst_no_free_realization 1 one_pos

/-! ## M-cov-2: covariance only under time translations -/

/-- **Mutant M-cov-2**: covariance kept only for `timeElement t`. -/
structure RealizationTimeCov (hk : HKTheory.{w, x}) (qft : WightmanTheory FI H) where
  rep : hk.net.globalAlgebra →⋆ₐ[ℂ] (H →L[ℂ] H)
  state_eq : ∀ a : hk.net.globalAlgebra, hk.vacuum a = inner ℂ qft.vacuum (rep a qft.vacuum)
  time_cov : ∀ (t : ℝ) (a : hk.net.globalAlgebra), rep (hk.poincareAction (timeElement t) a) =
    (qft.poincareRep (timeElement t)).comp ((rep a).comp (qft.poincareRep (timeElement t)⁻¹))

theorem RealizationTimeCov.hasCommutationClustering {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : RealizationTimeCov hk qft) {Δ : ℝ} (hgap : qft.hasMassGap Δ) (hnd : ZeroEnergyNondegenerate qft) :
    HasCommutationClustering hk Δ := by
  refine ⟨hgap.1, 1, one_pos, fun a b r hr hc => ?_⟩
  have hcov : hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b =
      covariance qft.vacuum (R.rep a) (R.rep b) := by
    rw [R.state_eq, R.state_eq, R.state_eq, map_mul]
    rfl
  rw [hcov]
  have hcol : CommutesOnCollar qft.spectralMeasureH.pvm r (R.rep a) (R.rep b) := by
    apply commutesOnCollar_of_rep
    intro t ht
    have hm := (hc t ht).map R.rep
    rw [R.time_cov, timeElement_inv'] at hm
    exact hm
  refine (fredenhagen_norms (gappedVacuum_of_hasMassGap qft hgap hnd) hr hcol).trans ?_
  have h1 : ‖R.rep a‖ ≤ ‖a‖ := NonUnitalStarAlgHom.norm_apply_le R.rep a
  have h2 : ‖R.rep b‖ ≤ ‖b‖ := NonUnitalStarAlgHom.norm_apply_le R.rep b
  rw [one_mul]
  gcongr

theorem RealizationTimeCov.hasCollarMassGap {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : RealizationTimeCov hk qft) {Δ : ℝ} (hgap : qft.hasMassGap Δ) (hnd : ZeroEnergyNondegenerate qft) :
    Lens3.HasCollarMassGap hk Δ :=
  hasCollarMassGap_of_hasCommutationClustering hk (R.hasCommutationClustering hgap hnd)

end PhysProof.WightmanTie.SkepticMut

#print axioms PhysProof.WightmanTie.SkepticMut.twoConstNoCov
#print axioms PhysProof.WightmanTie.SkepticMut.noCov_transfer_false
#print axioms PhysProof.WightmanTie.SkepticMut.withCov_none
#print axioms PhysProof.WightmanTie.SkepticMut.RealizationTimeCov.hasCommutationClustering
#print axioms PhysProof.WightmanTie.SkepticMut.RealizationTimeCov.hasCollarMassGap
