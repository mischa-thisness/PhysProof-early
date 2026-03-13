/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

/-!
# Spectrum and Resolvent for Unbounded Operators

This file defines the resolvent set, resolvent operator, and spectrum
for unbounded operators on a Hilbert space, along with the decomposition
into point, continuous, and residual spectrum.

## Main definitions

* `PhysProof.UnboundedOperator.resolventSet` — the resolvent set ρ(T).
* `PhysProof.UnboundedOperator.resolvent` — the resolvent operator R(z, T).
* `PhysProof.UnboundedOperator.spectrum` — the spectrum σ(T) = ℂ \ ρ(T).
* `PhysProof.UnboundedOperator.pointSpectrum` — eigenvalues of T.
* `PhysProof.UnboundedOperator.continuousSpectrum` — continuous spectrum.
* `PhysProof.UnboundedOperator.residualSpectrum` — residual spectrum.

## Key results

* `spectrum_real` — the spectrum of a self-adjoint operator is real.
* `resolvent_identity` — the first resolvent identity.
* `residualSpectrum_empty_of_isSelfAdjoint` — self-adjoint operators have
  empty residual spectrum.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. VIII
* Kato, *Perturbation Theory for Linear Operators*, Ch. V
-/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The operator (T - zI) restricted to the domain of T.
This is the operator whose invertibility determines the resolvent set. -/
def shiftByScalar (T : UnboundedOperator H) (z : ℂ) : T.domain →ₗ[ℂ] H where
  toFun x := T.toFun x - z • (↑x : H)
  map_add' := by
    intro x y
    simp only [map_add, Submodule.coe_add, smul_add, sub_add_sub_comm]
  map_smul' := by
    intro c x
    simp only [map_smul, RingHom.id_apply, Submodule.coe_smul, smul_sub]
    congr 1
    rw [smul_comm]

/-- The resolvent set ρ(T) of an unbounded operator T.

A complex number z belongs to the resolvent set if and only if
(T - zI) : D(T) → H is a bijection with bounded inverse. That is:
1. (T - zI) is injective (z is not an eigenvalue)
2. (T - zI) is surjective (Range(T - zI) = H)
3. The inverse (T - zI)⁻¹ is bounded -/
def resolventSet (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ |
    Function.Bijective (T.shiftByScalar z) ∧
    ∃ (R : H →L[ℂ] H), ∀ (y : H),
      ∃ (x : T.domain), T.shiftByScalar z x = y ∧ R y = (↑x : H) }

/-- The spectrum σ(T) = ℂ \ ρ(T). -/
def spectrum (T : UnboundedOperator H) : Set ℂ :=
  (T.resolventSet)ᶜ

/-- The resolvent operator R(z, T) = (T - zI)⁻¹ for z ∈ ρ(T).
This is a bounded linear operator H → H. -/
def resolvent (T : UnboundedOperator H) (z : ℂ) (hz : z ∈ T.resolventSet) : H →L[ℂ] H :=
  hz.2.choose

/-- The point spectrum σ_p(T) consists of eigenvalues of T, i.e.,
those z for which (T - zI)x = 0 has a nonzero solution x ∈ D(T). -/
def pointSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | ∃ (x : T.domain), x ≠ 0 ∧ T.shiftByScalar z x = 0 }

/-- The continuous spectrum consists of z where (T - zI) is injective,
has dense range, but the range is not all of H (so the inverse exists
but is unbounded). -/
def continuousSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧
    Dense (Set.range (T.shiftByScalar z)) ∧
    ¬ Function.Surjective (T.shiftByScalar z) }

/-- The residual spectrum consists of z where (T - zI) is injective
but does NOT have dense range. -/
def residualSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧ ¬ Dense (Set.range (T.shiftByScalar z)) }

/-- The spectrum decomposes as the disjoint union of point, continuous,
and residual spectrum. -/
theorem spectrum_eq_union :
    T.spectrum = T.pointSpectrum ∪ T.continuousSpectrum ∪ T.residualSpectrum := by
  sorry
  -- SORRY STATUS: Set-theoretic decomposition
  -- DIFFICULTY: Medium
  -- STRATEGY: Case analysis on whether (T - zI) is injective and whether
  --   its range is dense. The resolvent set requires bijectivity + bounded inverse.

/-- For a symmetric operator, ⟨Tx, ↑x⟩ is real: conj(⟨Tx, ↑x⟩) = ⟨Tx, ↑x⟩. -/
theorem IsSymmetric.inner_apply_self_conj {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    starRingEnd ℂ (@inner ℂ H _ (T.toFun x) (↑x)) = @inner ℂ H _ (T.toFun x) (↑x) := by
  rw [inner_conj_symm]
  exact (hsym x x).symm

/-- For a symmetric operator, Im(⟨Tx, ↑x⟩) = 0. -/
theorem IsSymmetric.inner_apply_self_im {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    (@inner ℂ H _ (T.toFun x) (↑x)).im = 0 :=
  RCLike.conj_eq_iff_im.mp (hsym.inner_apply_self_conj x)

/-- Key estimate: for symmetric T and any z ∈ ℂ,
    |Im(z)| · ‖x‖ ≤ ‖(T - z)x‖ for all x ∈ D(T).

This follows from: Im(⟨(T-z)x, x⟩) = Im(z)·‖x‖² (since ⟨Tx, x⟩ is real
and the inner product is conjugate-linear in the first argument),
Cauchy-Schwarz gives |⟨(T-z)x, x⟩| ≤ ‖(T-z)x‖·‖x‖, and |Im(c)| ≤ |c|. -/
theorem IsSymmetric.norm_shiftByScalar_le {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (z : ℂ) (x : T.domain) :
    |z.im| * ‖(↑x : H)‖ ≤ ‖T.shiftByScalar z x‖ := by
  -- Handle x = 0 trivially
  by_cases hx : (↑x : H) = 0
  · simp [hx, shiftByScalar, show T.toFun x = 0 from by
      have : x = 0 := Subtype.ext hx; simp [this]]
  -- Step 1: Compute ⟨(T-z)x, ↑x⟩ = ⟨Tx, ↑x⟩ - conj(z)·⟨↑x, ↑x⟩
  have inner_expand : @inner ℂ H _ (T.shiftByScalar z x) (↑x) =
      @inner ℂ H _ (T.toFun x) (↑x) - starRingEnd ℂ z * @inner ℂ H _ (↑x) (↑x) := by
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
    rw [inner_sub_left, inner_smul_left]
  -- Step 2: |Im(⟨(T-z)x, x⟩)| = |z.im| * ‖x‖²
  have him : (@inner ℂ H _ (↑x : H) (↑x)).im = 0 := inner_self_im (𝕜 := ℂ) _
  have hre : (@inner ℂ H _ (↑x : H) (↑x)).re = ‖(↑x : H)‖ ^ 2 :=
    inner_self_eq_norm_sq (𝕜 := ℂ) _
  have im_eq : (@inner ℂ H _ (T.shiftByScalar z x) (↑x)).im =
      z.im * ‖(↑x : H)‖ ^ 2 := by
    rw [inner_expand, Complex.sub_im, Complex.mul_im, starRingEnd_apply]
    simp only [Complex.star_def, Complex.conj_re, Complex.conj_im]
    rw [hsym.inner_apply_self_im x, him, hre]
    ring
  -- Step 3: |z.im| * ‖x‖² ≤ ‖(T-z)x‖ * ‖x‖ via Cauchy-Schwarz
  have key : |z.im| * ‖(↑x : H)‖ ^ 2 ≤ ‖T.shiftByScalar z x‖ * ‖(↑x : H)‖ :=
    calc |z.im| * ‖(↑x : H)‖ ^ 2
        = |(@inner ℂ H _ (T.shiftByScalar z x) (↑x)).im| := by
          rw [im_eq]; symm; rw [abs_mul]
          congr 1; exact abs_of_nonneg (sq_nonneg _)
      _ ≤ ‖@inner ℂ H _ (T.shiftByScalar z x) (↑x)‖ :=
          Complex.abs_im_le_norm _
      _ ≤ ‖T.shiftByScalar z x‖ * ‖(↑x : H)‖ :=
          norm_inner_le_norm _ _
  -- Step 4: Cancel ‖x‖ from both sides (‖x‖ > 0)
  have hxn : (0 : ℝ) < ‖(↑x : H)‖ := norm_pos_iff.mpr hx
  rw [sq, ← mul_assoc] at key
  exact le_of_mul_le_mul_right key hxn

/-- For symmetric T and z with Im(z) ≠ 0, (T - zI) is injective. -/
theorem IsSymmetric.shiftByScalar_injective {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) {z : ℂ} (hz : z.im ≠ 0) :
    Function.Injective (T.shiftByScalar z) := by
  intro x y hxy
  have hsub : T.shiftByScalar z (x - y) = 0 := by
    simp only [map_sub, hxy, sub_self]
  have est := hsym.norm_shiftByScalar_le z (x - y)
  rw [hsub, norm_zero] at est
  -- |z.im| * ‖x - y‖ ≤ 0, but |z.im| > 0 and ‖·‖ ≥ 0, so ‖x - y‖ = 0
  have hnorm : ‖(↑(x - y) : H)‖ = 0 := by
    nlinarith [abs_pos.mpr hz, norm_nonneg (↑(x - y) : H)]
  have hsub_zero : (↑(x - y) : H) = 0 := norm_eq_zero.mp hnorm
  have : (↑x : H) = ↑y := by
    rwa [Submodule.coe_sub, sub_eq_zero] at hsub_zero
  exact Subtype.ext this

/-- If y is orthogonal to the range of (T-z) for a self-adjoint T with z.im ≠ 0,
then y ∈ D(T) and (T - conj(z))y = 0, hence y = 0 by the norm estimate. -/
theorem IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero
    {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) {z : ℂ} (hz : z.im ≠ 0)
    (y : H) (hy : ∀ x : T.domain, @inner ℂ H _ (T.shiftByScalar z x) y = 0) :
    y = 0 := by
  -- Step 1: From hy, deduce ⟪Tx, y⟫ = conj(z)·⟪x, y⟫ for all x ∈ D(T)
  have hfun : ∀ x : T.domain,
      @inner ℂ H _ (T.toFun x) y = starRingEnd ℂ z * @inner ℂ H _ (↑x) y := by
    intro x
    have := hy x
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at this
    rwa [inner_sub_left, inner_smul_left, sub_eq_zero] at this
  -- Step 2: y ∈ D(T*) via explicit witness w = conj(z)·y
  -- From hfun: ⟪Tx, y⟫ = conj(z)·⟪↑x, y⟫. Taking conjugates:
  -- ⟪y, Tx⟫ = z·⟪y, ↑x⟫ = ⟪conj(z)•y, ↑x⟫ (by inner_smul_left).
  have hy_adj : ∀ x : T.domain,
      @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ (starRingEnd ℂ z • y) (↑x) := by
    intro x
    -- ⟪conj(z)•y, ↑x⟫ = conj(conj(z)) * ⟪y, ↑x⟫ = z * ⟪y, ↑x⟫
    rw [inner_smul_left, starRingEnd_apply, starRingEnd_apply, Complex.star_def,
        Complex.conj_conj]
    -- Goal: ⟪y, Tx⟫ = z * ⟪y, ↑x⟫
    -- From hfun: ⟪Tx, y⟫ = conj(z) * ⟪↑x, y⟫. Apply conj to both sides.
    have h1 := congr_arg (starRingEnd ℂ) (hfun x)
    simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
    exact h1
  have hy_mem : y ∈ T.adjointDomain :=
    ⟨starRingEnd ℂ z • y, hy_adj⟩
  -- Step 3: By self-adjointness D(T*) = D(T), so y ∈ D(T)
  have hy_dom : y ∈ (T.domain : Set H) := by
    rw [hsa.1]; exact hy_mem
  -- Step 4: The adjoint value (= T*y) equals Ty, and also equals conj(z)•y
  -- So (T - conj(z))y = 0. By norm estimate, y = 0.
  -- Get y as element of T.domain
  set y' : T.domain := ⟨y, hy_dom⟩
  -- T*y = conj(z)•y (the witness from adjointDomain)
  -- By SA, Ty = T*y = conj(z)•y
  -- So (T - conj(z))y = 0, i.e., shiftByScalar (conj z) y' = 0
  have hTy : T.toFun y' = starRingEnd ℂ z • y := by
    -- hsa.2 gives: (⟨y, hy_mem⟩ : adjointDomain).property.choose = T.toFun y'
    -- (⟨y, hy_mem⟩ : adjointDomain).property is hy_mem : ∃ w, ∀ x, ⟪y, Tx⟫ = ⟪w, ↑x⟫
    -- choose picks some w₀ satisfying this. We know conj(z)•y also satisfies it.
    -- By density, w₀ = conj(z)•y. Then hsa.2 gives T y' = w₀ = conj(z)•y.
    have hval := hsa.2 y' hy_mem
    -- hval : (⟨y, hy_mem⟩ : adjointDomain).property.choose = T.toFun y'
    -- Exists.choose_spec gives: ∀ x, ⟪y, Tx⟫ = ⟪choose, ↑x⟫
    have hspec : ∀ x : T.domain,
        @inner ℂ H _ y (T.toFun x) =
        @inner ℂ H _ (⟨y, hy_mem⟩ : T.adjointDomain).property.choose (↑x) :=
      (⟨y, hy_mem⟩ : T.adjointDomain).property.choose_spec
    -- conj(z)•y also satisfies: ∀ x, ⟪y, Tx⟫ = ⟪conj(z)•y, ↑x⟫
    -- By density: choose = conj(z)•y
    have huniq : (⟨y, hy_mem⟩ : T.adjointDomain).property.choose = starRingEnd ℂ z • y := by
      refine T.domain_dense.eq_of_inner_left ℂ (fun v hv => ?_)
      have hv_dom : v ∈ (T.domain : Set H) := hv
      set v' : T.domain := ⟨v, hv_dom⟩
      rw [← hspec v', hy_adj v']
    rw [← huniq, hval]
  have hshift : T.shiftByScalar (starRingEnd ℂ z) y' = 0 := by
    show T.toFun y' - starRingEnd ℂ z • (↑y' : H) = 0
    rw [hTy, sub_self]
  -- conj(z).im = -z.im ≠ 0
  have hzbar_im : (starRingEnd ℂ z).im ≠ 0 := by
    rw [starRingEnd_apply, Complex.star_def, Complex.conj_im]
    exact neg_ne_zero.mpr hz
  have est := hsa.isSymmetric.norm_shiftByScalar_le (starRingEnd ℂ z) y'
  rw [hshift, norm_zero] at est
  have : ‖(↑y' : H)‖ = 0 := by
    nlinarith [abs_pos.mpr hzbar_im, norm_nonneg (↑y' : H)]
  exact norm_eq_zero.mp this

/-- **The spectrum of a self-adjoint operator is real.**

If T = T*, then σ(T) ⊆ ℝ (viewed as a subset of ℂ). This is because
for z = a + bi with b ≠ 0, ‖(T-z)x‖ ≥ |b| ‖x‖ for all x ∈ D(T),
which implies (T-z) is bounded below and has closed range. Since T = T*,
the range is also dense, hence surjective. -/
theorem spectrum_real {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) :
    T.spectrum ⊆ { z : ℂ | z.im = 0 } := by
  -- Contrapositive: if z.im ≠ 0, then z ∈ resolventSet (so z ∉ spectrum)
  intro z hz_spec
  simp only [Set.mem_setOf_eq]
  by_contra hz_im
  apply hz_spec
  -- z ∉ spectrum means z ∈ resolventSet
  -- Need: bijectivity of (T - z) and bounded inverse
  show z ∈ T.resolventSet
  have hsym := hsa.isSymmetric
  have hinj := hsym.shiftByScalar_injective hz_im
  have hest : ∀ x : T.domain, |z.im| * ‖(↑x : H)‖ ≤ ‖T.shiftByScalar z x‖ :=
    hsym.norm_shiftByScalar_le z
  -- The hard part: surjectivity of (T - z)
  -- Range is dense (orthogonal complement = {0}) + range is closed (bounded below + T closed)
  have hsurj : Function.Surjective (T.shiftByScalar z) := by
    sorry
    -- SORRY STATUS: Surjectivity of (T-z) for SA operator with z.im ≠ 0
    -- DIFFICULTY: Hard
    -- STRATEGY: Two steps:
    --   (a) Range is dense: if ⟪(T-z)x, y⟫=0 ∀x∈D(T), then y∈D(T*) = D(T)
    --       and (T-conj(z))y = 0, so y = 0 by norm estimate (conj(z).im = -z.im ≠ 0).
    --   (b) Range is closed: T is closed (self-adjoint), T-z is closed, bounded below
    --       linear map with closed graph has closed range.
    --   Dense + closed = all of H.
  -- Construct bounded inverse R
  have hbij : Function.Bijective (T.shiftByScalar z) := ⟨hinj, hsurj⟩
  constructor
  · exact hbij
  · -- Construct R : H →L[ℂ] H, the bounded resolvent operator
    sorry
    -- SORRY STATUS: Construction of bounded inverse
    -- DIFFICULTY: Medium
    -- STRATEGY: From bijectivity, define R(y) = x where (T-z)x = y.
    --   Linearity: from linearity of (T-z) and injectivity.
    --   Boundedness: ‖R(y)‖ = ‖x‖ ≤ (1/|z.im|)·‖(T-z)x‖ = (1/|z.im|)·‖y‖.
    --   Use ContinuousLinearMap.mkOfBound or LinearMap.mkContinuous.

/-- **First resolvent identity.**

For z, w ∈ ρ(T):
  R(z, T) - R(w, T) = (w - z) R(z, T) R(w, T)

This algebraic identity is fundamental for studying the analytic
dependence of the resolvent on the spectral parameter. -/
theorem resolvent_identity {T : UnboundedOperator H}
    {z w : ℂ} (hz : z ∈ T.resolventSet) (hw : w ∈ T.resolventSet) :
    (T.resolvent z hz : H →L[ℂ] H) - T.resolvent w hw =
      (w - z) • (T.resolvent z hz).comp (T.resolvent w hw) := by
  sorry
  -- SORRY STATUS: Standard algebraic identity
  -- DIFFICULTY: Medium
  -- STRATEGY: Direct computation. Apply both sides to arbitrary y ∈ H,
  --   use the definition R(z)(T - z)x = x and (T - z)R(z)y = y.
  -- REFERENCE: Reed & Simon Vol I, Theorem VI.5

/-- Self-adjoint operators have empty residual spectrum. -/
theorem residualSpectrum_empty_of_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.residualSpectrum = ∅ := by
  sorry
  -- SORRY STATUS: Standard result for self-adjoint operators
  -- DIFFICULTY: Medium
  -- STRATEGY: If T = T* and (T-z) is injective, then Ran(T-z)⊥ = Ker(T*-z̄) = {0}
  --   Hence Ran(T-z) is dense.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.3

/-- The resolvent set is open (equivalently, the spectrum is closed). -/
theorem resolventSet_isOpen {T : UnboundedOperator H} :
    IsOpen T.resolventSet := by
  sorry
  -- SORRY STATUS: Resolvent set is open
  -- DIFFICULTY: Medium
  -- STRATEGY: Neumann series argument: if ‖(w-z) R(z)‖ < 1, then
  --   R(w) = Σ (z-w)ⁿ R(z)^{n+1} converges.
  -- REFERENCE: Reed & Simon Vol I, Theorem VI.5

end UnboundedOperator

end PhysProof
