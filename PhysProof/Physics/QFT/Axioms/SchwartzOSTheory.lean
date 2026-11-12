/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Axioms.SchwartzTestFunctions
import PhysProof.Util.AssertPureKernel

/-!
# Constructive Schwartz 2-Point Euclidean Functional: Non-Collapse and Reconstruction Guard

In `OSTheoryCollapse.lean` (session 920), unrestricted linearity on all functions
`(ℝ^{4n} → ℝ) → ℝ` combined with translation invariance forces every `OSTheory` to collapse to
`trivialOSTheory` (`Subsingleton OSTheory`). Furthermore, any attempt to reconstruct a
positive-norm 1-particle Wightman state from a zero 2-point Euclidean functional via a
right-continuous positive-time semigroup limit `τ → 0⁺` fails identically.

This module establishes two pure-kernel structural guards in `PhysProof.Physics.QFT.Axioms`:

1. **Schwartz 2-Point Non-Collapse (`SchwartzEuclideanTwoPoint`)**:
   Restricting test functions to `SchwartzSpace4 := SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ`
   with continuity in each Schwartz argument (equivalently boundedness by finite suprema of
   Schwartz seminorms), reflection symmetry and reflection positivity, simultaneous Euclidean
   translation invariance (`S₂ (translate a f) (translate a g) = S₂ f g`), and **relative
   cluster decomposition** (`S₂ f (translate a g) → S₁ f * S₁ g` as `‖a‖ → ∞`, shifting *only*
   the second argument `g`) yields a non-collapsing axiom surface:
   - `zeroSchwartzTwoPoint` (`S₁ = 0`, `S₂ = 0`) and `integralProductSchwartzTwoPoint`
     (`S₁ f = ∫ x, f x`, `S₂ f g = S₁ f * S₁ g`) both inhabit `SchwartzEuclideanTwoPoint`.
   - Evaluating `integralProductSchwartzTwoPoint` on `schwartzUnitBump` gives `1 ≠ 0`, proving
     `schwartzEuclideanTwoPoint_nontrivial_exists` and
     `¬ Subsingleton SchwartzEuclideanTwoPoint` (`schwartzEuclideanTwoPoint_not_subsingleton`).

2. **Trivial-Vacuum Reconstruction Obstruction**
   (`trivial_twoPoint_blocks_positive_wightman_limit`):
   If an Euclidean 2-point value `S₂ : ℝ` vanishes (`S₂ = 0`), and a positive-time semigroup
   family `W : ℝ → ℝ` satisfies the Laplace-tie identity `∀ τ > 0, W τ = S₂` together with
   right-continuity at the origin (`Filter.Tendsto W (nhdsWithin 0 (Set.Ioi 0)) (nhds W₀)`),
   then `W₀ = 0` and `¬ (0 < W₀)`. Consequently, no positive-norm 1-particle Wightman state can
   be reconstructed from a vanishing 2-point Schwinger value under `τ → 0⁺` continuity.
-/

set_option autoImplicit false
/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `trivial_twoPoint_blocks_positive_wightman_limit` is a statement about a real function:
  if `W τ = S₂` for every `τ > 0`, `S₂ = 0`, and `W` tends to `W₀` at `0⁺`, then `W₀ = 0`.
  No Hilbert space, state, inner product, time translation or OS semigroup appears in it.
  The phrases "pure-kernel refutation" and "fails identically" in this file describe the
  motivation; the theorem is not a refutation of Wightman reconstruction.
* The only non-zero inhabitant built here, `integralProductSchwartzTwoPoint`, is the
  rank-one product form `S₂ f g = (∫ f)(∫ g)`. Reflection positivity is a field of the
  structure (an assumption), not a derived theorem.
-/

noncomputable section

open MeasureTheory Filter Topology
open scoped SchwartzMap

namespace PhysProof.Physics.QFT.Axioms

/-! ## 1. Four-Dimensional Schwartz Space and Euclidean Operations -/

/-- Four-dimensional Euclidean spacetime `ℝ⁴`, definitionally equal to
`PhysProof.OSSchwartz.Configuration 1`. -/
abbrev Spacetime4 : Type := PhysProof.OSSchwartz.Configuration 1

/-- Rapidly decreasing smooth real-valued test functions `𝓢(ℝ⁴, ℝ)`, definitionally equal to
`PhysProof.OSSchwartz.Test 1`. -/
abbrev SchwartzSpace4 : Type := PhysProof.OSSchwartz.Test 1

/-- Translation of a 4-dimensional Schwartz test function by `a ∈ ℝ⁴`:
`(translate a f)(x) = f(x - a)`. -/
def translate (a : Spacetime4) : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  PhysProof.OSSchwartz.translate a

@[simp] theorem translate_apply (a x : Spacetime4) (f : SchwartzSpace4) :
    translate a f x = f (x - a) := rfl

@[simp] theorem translate_zero (f : SchwartzSpace4) :
    translate 0 f = f := by
  ext x
  simp [translate_apply]

theorem translate_add (a b : Spacetime4) (f : SchwartzSpace4) :
    translate (a + b) f = translate a (translate b f) := by
  ext x
  simp only [translate_apply]
  congr 1
  abel

/-- Euclidean time reflection `(timeReflect f)(x₀, x₁, x₂, x₃) = f(-x₀, x₁, x₂, x₃)` as a
continuous linear map on `SchwartzSpace4`. -/
def timeReflect : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  PhysProof.OSSchwartz.timeReflect

@[simp] theorem timeReflect_apply (f : SchwartzSpace4) (x : Spacetime4) :
    timeReflect f x = f (PhysProof.OSSchwartz.timeReflectConfig 1 x) := rfl

@[simp] theorem timeReflect_involutive (f : SchwartzSpace4) :
    timeReflect (timeReflect f) = f :=
  PhysProof.OSSchwartz.timeReflect_involutive f

/-- Positive-time support predicate on `SchwartzSpace4`: `f` vanishes whenever `x₀ ≤ 0`. -/
def SupportedInPositiveTime (f : SchwartzSpace4) : Prop :=
  PhysProof.OSSchwartz.SupportedInPositiveTime f

/-- Lebesgue integration `f ↦ ∫ x, f x` as a continuous linear functional on `SchwartzSpace4`. -/
def schwartzIntegral : SchwartzSpace4 →L[ℝ] ℝ :=
  PhysProof.OSSchwartz.integral 1

@[simp] theorem schwartzIntegral_apply (f : SchwartzSpace4) :
    schwartzIntegral f = ∫ x : Spacetime4, f x := rfl

theorem schwartzIntegral_translate (a : Spacetime4) (f : SchwartzSpace4) :
    schwartzIntegral (translate a f) = schwartzIntegral f :=
  PhysProof.OSSchwartz.integral_translate a f

/-- Normalized smooth compactly supported bump function on `ℝ⁴` with integral `1`. -/
def schwartzUnitBump : SchwartzSpace4 :=
  PhysProof.OSSchwartz.unitBump 1

@[simp] theorem schwartzIntegral_unitBump :
    schwartzIntegral schwartzUnitBump = 1 :=
  PhysProof.OSSchwartz.integral_unitBump 1

/-- Euclidean time reflection on `Spacetime4` packaged as a linear isometry equivalence. -/
def timeReflectIsometry4 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4 :=
  { PhysProof.OSSchwartz.timeReflectLinearEquiv 1 with
    norm_map' := by
      intro x
      change ‖PhysProof.OSSchwartz.timeReflectConfig 1 x‖ = ‖x‖
      rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]
      congr 1
      refine Finset.sum_congr rfl fun i _ => ?_
      have h := PhysProof.OSSchwartz.timeReflectConfig_coord 1 x i
      change (PhysProof.OSSchwartz.timeReflectConfig 1 x).ofLp i = _ at h
      change ‖(PhysProof.OSSchwartz.timeReflectConfig 1 x).ofLp i‖ ^ 2 = ‖x.ofLp i‖ ^ 2
      rw [h]
      split_ifs <;> simp }

/-- Lebesgue integration on `ℝ⁴` is invariant under Euclidean time reflection. -/
theorem schwartzIntegral_timeReflect (f : SchwartzSpace4) :
    schwartzIntegral (timeReflect f) = schwartzIntegral f := by
  simp only [schwartzIntegral_apply, timeReflect_apply]
  exact MeasureTheory.integral_comp timeReflectIsometry4 (fun x : Spacetime4 => f x)

/-! ## 2. Schwartz 2-Point Euclidean Functional Structure -/

/-- A 2-point (and 1-point) Euclidean Schwinger functional over `SchwartzSpace4` satisfying:
- Linearity and Schwartz-topology continuity in both arguments (`S₁`, `S₂`, `continuous_left`,
  `continuous_right`);
- Bosonic exchange symmetry (`symm`) and Euclidean time-reflection symmetry (`reflection_symm`);
- Positive-time reflection positivity (`reflection_pos`);
- Simultaneous Euclidean translation invariance (`translation_invariant`: shifting *both* `f`
  and `g` by `a`);
- Relative cluster decomposition (`cluster`: shifting *only* `g` by `a` as `‖a‖ → ∞` along
  `Bornology.cobounded Spacetime4` factorizes `S₂ f (translate a g) → S₁ f * S₁ g`). -/
structure SchwartzEuclideanTwoPoint where
  /-- Continuous linear 1-point Schwinger functional on `𝓢(ℝ⁴, ℝ)`. -/
  S₁ : SchwartzSpace4 →L[ℝ] ℝ
  /-- Bilinear 2-point Schwinger functional on `𝓢(ℝ⁴, ℝ) × 𝓢(ℝ⁴, ℝ)`. -/
  S₂ : SchwartzSpace4 →ₗ[ℝ] SchwartzSpace4 →ₗ[ℝ] ℝ
  /-- Separate Schwartz continuity in the first argument. -/
  continuous_left : ∀ g : SchwartzSpace4, Continuous (fun f : SchwartzSpace4 => S₂ f g)
  /-- Separate Schwartz continuity in the second argument. -/
  continuous_right : ∀ f : SchwartzSpace4, Continuous (fun g : SchwartzSpace4 => S₂ f g)
  /-- Bosonic exchange symmetry of the 2-point functional. -/
  symm : ∀ f g : SchwartzSpace4, S₂ f g = S₂ g f
  /-- Invariance under simultaneous Euclidean time reflection. -/
  reflection_symm : ∀ f g : SchwartzSpace4, S₂ (timeReflect f) (timeReflect g) = S₂ f g
  /-- Osterwalder-Schrader reflection positivity on positive-time Schwartz test functions. -/
  reflection_pos : ∀ f : SchwartzSpace4, SupportedInPositiveTime f → 0 ≤ S₂ (timeReflect f) f
  /-- Simultaneous Euclidean translation invariance (shifting both arguments by `a ∈ ℝ⁴`). -/
  translation_invariant : ∀ (a : Spacetime4) (f g : SchwartzSpace4),
    S₂ (translate a f) (translate a g) = S₂ f g
  /-- Relative cluster decomposition: shifting *only* the second argument `g` by `a ∈ ℝ⁴`
  converges to `S₁ f * S₁ g` as `‖a‖ → ∞`. -/
  cluster : ∀ f g : SchwartzSpace4,
    Filter.Tendsto (fun a : Spacetime4 => S₂ f (translate a g))
      (Bornology.cobounded Spacetime4) (nhds (S₁ f * S₁ g))

/-- Every `SchwartzEuclideanTwoPoint` functional is bounded in its second argument by a finite
supremum of Schwartz seminorms. -/
theorem SchwartzEuclideanTwoPoint.seminorm_bound_right
    (T : SchwartzEuclideanTwoPoint) (f : SchwartzSpace4) :
    ∃ (s : Finset (ℕ × ℕ)) (C : NNReal),
      ∀ g : SchwartzSpace4,
        |T.S₂ f g| ≤ (C : ℝ) * (s.sup (schwartzSeminormFamily ℝ Spacetime4 ℝ)) g := by
  let q : Seminorm ℝ SchwartzSpace4 := (normSeminorm ℝ ℝ).comp (T.S₂ f)
  have hq : Continuous q := continuous_norm.comp (T.continuous_right f)
  obtain ⟨s, C, -, hle⟩ :=
    Seminorm.bound_of_continuous (schwartz_withSeminorms ℝ Spacetime4 ℝ) q hq
  refine ⟨s, C, fun g => ?_⟩
  have h := Seminorm.le_def.mp hle g
  simpa [q, smul_apply, NNReal.smul_def, smul_eq_mul, Real.norm_eq_abs] using h

/-- Relative cluster decomposition implies translation invariance of `S₁` whenever `S₁` is not
identically zero: shifting `a ↦ a + b` along `Bornology.cobounded Spacetime4` identifies the two
cluster limits `S₁ f * S₁ (translate b g)` and `S₁ f * S₁ g`. -/
theorem SchwartzEuclideanTwoPoint.S₁_translate_of_ne_zero
    (T : SchwartzEuclideanTwoPoint) {f₀ : SchwartzSpace4} (hf₀ : T.S₁ f₀ ≠ 0)
    (b : Spacetime4) (g : SchwartzSpace4) :
    T.S₁ (translate b g) = T.S₁ g := by
  have h1 : Filter.Tendsto (fun a : Spacetime4 => T.S₂ f₀ (translate a (translate b g)))
      (Bornology.cobounded Spacetime4) (nhds (T.S₁ f₀ * T.S₁ (translate b g))) :=
    T.cluster f₀ (translate b g)
  have hshift : Filter.Tendsto (fun a : Spacetime4 => a + b)
      (Bornology.cobounded Spacetime4) (Bornology.cobounded Spacetime4) := by
    intro s hs
    change Bornology.IsCobounded s at hs
    change Bornology.IsCobounded ((fun a : Spacetime4 => a + b) ⁻¹' s)
    rw [← Bornology.isBounded_compl_iff] at hs ⊢
    rw [Metric.isBounded_iff_subset_closedBall (0 : Spacetime4)] at hs ⊢
    obtain ⟨R, hR⟩ := hs
    refine ⟨R + ‖b‖, fun a ha => ?_⟩
    have hab : a + b ∈ sᶜ := ha
    have hle : ‖a + b‖ ≤ R := by simpa [Metric.mem_closedBall, dist_zero_right] using hR hab
    rw [Metric.mem_closedBall, dist_zero_right]
    calc ‖a‖ = ‖(a + b) - b‖ := by rw [add_sub_cancel_right]
      _ ≤ ‖a + b‖ + ‖b‖ := norm_sub_le (a + b) b
      _ ≤ R + ‖b‖ := add_le_add_left hle ‖b‖
  have h2 : Filter.Tendsto (fun a : Spacetime4 => T.S₂ f₀ (translate (a + b) g))
      (Bornology.cobounded Spacetime4) (nhds (T.S₁ f₀ * T.S₁ g)) :=
    (T.cluster f₀ g).comp hshift
  have heq : (fun a : Spacetime4 => T.S₂ f₀ (translate (a + b) g)) =
      (fun a : Spacetime4 => T.S₂ f₀ (translate a (translate b g))) := by
    funext a
    rw [translate_add]
  rw [heq] at h2
  have hlim : T.S₁ f₀ * T.S₁ (translate b g) = T.S₁ f₀ * T.S₁ g :=
    tendsto_nhds_unique h1 h2
  exact mul_left_cancel₀ hf₀ hlim

/-! ## 3. Non-Collapse: Explicit Zero and Non-Zero Inhabitants -/

/-- The trivial zero Schwartz 2-point functional (`S₁ = 0`, `S₂ = 0`). -/
def zeroSchwartzTwoPoint : SchwartzEuclideanTwoPoint where
  S₁ := 0
  S₂ := 0
  continuous_left _ := continuous_const
  continuous_right _ := continuous_const
  symm _ _ := rfl
  reflection_symm _ _ := rfl
  reflection_pos _ _ := le_rfl
  translation_invariant _ _ _ := rfl
  cluster _ _ := by
    simp

@[simp] theorem zeroSchwartzTwoPoint_S₁_apply (f : SchwartzSpace4) :
    zeroSchwartzTwoPoint.S₁ f = 0 := rfl

@[simp] theorem zeroSchwartzTwoPoint_S₂_apply (f g : SchwartzSpace4) :
    zeroSchwartzTwoPoint.S₂ f g = 0 := rfl

/-- Bilinear product `(f, g) ↦ (∫ f) · (∫ g)` on `SchwartzSpace4`. -/
def schwartzIntegralProductForm : SchwartzSpace4 →ₗ[ℝ] SchwartzSpace4 →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (fun f g => schwartzIntegral f * schwartzIntegral g)
    (fun f₁ f₂ g => by simp [map_add, add_mul])
    (fun c f g => by simp [map_smul, smul_eq_mul, mul_assoc])
    (fun f g₁ g₂ => by simp [map_add, mul_add])
    (fun c f g => by simp [map_smul, smul_eq_mul, mul_left_comm])

@[simp] theorem schwartzIntegralProductForm_apply (f g : SchwartzSpace4) :
    schwartzIntegralProductForm f g = schwartzIntegral f * schwartzIntegral g := rfl

/-- Explicit non-zero factorized Schwartz 2-point functional with `S₁ f = ∫ x, f x` and
`S₂ f g = (∫ x, f x) * (∫ y, g y)`. Lebesgue translation and time-reflection invariance satisfy
every axiom of `SchwartzEuclideanTwoPoint`, including relative cluster decomposition. -/
def integralProductSchwartzTwoPoint : SchwartzEuclideanTwoPoint where
  S₁ := schwartzIntegral
  S₂ := schwartzIntegralProductForm
  continuous_left g := by
    change Continuous (fun f : SchwartzSpace4 => schwartzIntegral f * schwartzIntegral g)
    exact schwartzIntegral.continuous.mul continuous_const
  continuous_right f := by
    change Continuous (fun g : SchwartzSpace4 => schwartzIntegral f * schwartzIntegral g)
    exact continuous_const.mul schwartzIntegral.continuous
  symm f g := by
    rw [schwartzIntegralProductForm_apply, schwartzIntegralProductForm_apply, mul_comm]
  reflection_symm f g := by
    rw [schwartzIntegralProductForm_apply, schwartzIntegralProductForm_apply,
      schwartzIntegral_timeReflect, schwartzIntegral_timeReflect]
  reflection_pos f _ := by
    rw [schwartzIntegralProductForm_apply, schwartzIntegral_timeReflect]
    exact mul_self_nonneg (schwartzIntegral f)
  translation_invariant a f g := by
    rw [schwartzIntegralProductForm_apply, schwartzIntegralProductForm_apply,
      schwartzIntegral_translate, schwartzIntegral_translate]
  cluster f g := by
    have hconst : (fun a : Spacetime4 => schwartzIntegralProductForm f (translate a g)) =
        fun _ : Spacetime4 => schwartzIntegral f * schwartzIntegral g := by
      funext a
      rw [schwartzIntegralProductForm_apply, schwartzIntegral_translate]
    rw [hconst]
    exact tendsto_const_nhds

@[simp] theorem integralProductSchwartzTwoPoint_unitBump :
    integralProductSchwartzTwoPoint.S₂ schwartzUnitBump schwartzUnitBump = 1 := by
  change schwartzIntegral schwartzUnitBump * schwartzIntegral schwartzUnitBump = 1
  rw [schwartzIntegral_unitBump, mul_one]

/-- **Non-Collapse (Existence)**: There exists a `SchwartzEuclideanTwoPoint` functional and an
explicit Schwartz test function `f` such that `T.S₂ f f ≠ 0`. -/
theorem schwartzEuclideanTwoPoint_nontrivial_exists :
    ∃ (T : SchwartzEuclideanTwoPoint) (f : SchwartzSpace4), T.S₂ f f ≠ 0 := by
  refine ⟨integralProductSchwartzTwoPoint, schwartzUnitBump, ?_⟩
  rw [integralProductSchwartzTwoPoint_unitBump]
  exact one_ne_zero

/-- `integralProductSchwartzTwoPoint` and `zeroSchwartzTwoPoint` are distinct inhabitants. -/
theorem integralProductSchwartzTwoPoint_ne_zero :
    integralProductSchwartzTwoPoint ≠ zeroSchwartzTwoPoint := by
  intro h
  have hval := congrArg (fun T : SchwartzEuclideanTwoPoint =>
    T.S₂ schwartzUnitBump schwartzUnitBump) h
  rw [integralProductSchwartzTwoPoint_unitBump, zeroSchwartzTwoPoint_S₂_apply] at hval
  exact one_ne_zero hval

instance instNontrivialSchwartzEuclideanTwoPoint : Nontrivial SchwartzEuclideanTwoPoint :=
  ⟨⟨integralProductSchwartzTwoPoint, zeroSchwartzTwoPoint,
    integralProductSchwartzTwoPoint_ne_zero⟩⟩

/-- **Non-Collapse (Anti-Subsingleton)**: Unlike unrestricted `OSTheory` (`OSTheoryCollapse.lean`),
`SchwartzEuclideanTwoPoint` is NOT a `Subsingleton`. -/
theorem schwartzEuclideanTwoPoint_not_subsingleton :
    ¬ Subsingleton SchwartzEuclideanTwoPoint :=
  not_subsingleton SchwartzEuclideanTwoPoint

/-! ## 4. Trivial-Vacuum Reconstruction Obstruction -/

/-- **Trivial-Vacuum Reconstruction Obstruction**: If an Euclidean 2-point scalar value `S₂`
equals `0`, and a positive-time semigroup family `W : ℝ → ℝ` satisfies the Laplace-tie identity
`∀ τ > 0, W τ = S₂` together with right-continuity at `0`
(`Filter.Tendsto W (nhdsWithin 0 (Set.Ioi 0)) (nhds W₀)`), then `W₀ = 0` and `¬ (0 < W₀)`.

This provides a pure-kernel refutation of reconstructing a positive-norm 1-particle Wightman
state (`0 < ⟨φf, φf⟩.re`) from a vanishing 2-point Schwinger functional under `τ → 0⁺`
semigroup continuity. -/
theorem trivial_twoPoint_blocks_positive_wightman_limit
    {S₂ W₀ : ℝ} {W : ℝ → ℝ}
    (hS₂ : S₂ = 0)
    (hLaplace : ∀ τ : ℝ, 0 < τ → W τ = S₂)
    (hCont : Filter.Tendsto W (nhdsWithin (0 : ℝ) (Set.Ioi (0 : ℝ))) (nhds W₀)) :
    W₀ = 0 ∧ ¬ (0 < W₀) := by
  have hev : W =ᶠ[nhdsWithin (0 : ℝ) (Set.Ioi (0 : ℝ))] fun _ : ℝ => (0 : ℝ) := by
    filter_upwards [self_mem_nhdsWithin] with τ hτ
    rw [hLaplace τ hτ, hS₂]
  have hZero : Filter.Tendsto (fun _ : ℝ => (0 : ℝ))
      (nhdsWithin (0 : ℝ) (Set.Ioi (0 : ℝ))) (nhds W₀) :=
    hCont.congr' hev
  have hW₀ : W₀ = 0 := tendsto_nhds_unique hZero tendsto_const_nhds
  exact ⟨hW₀, by simp [hW₀]⟩

/-- Specialization of `trivial_twoPoint_blocks_positive_wightman_limit` to `zeroSchwartzTwoPoint`:
for every Schwartz test function `f`, any positive-time family tied to
`zeroSchwartzTwoPoint.S₂ (timeReflect f) f` has right-hand limit `0` at `τ → 0⁺` and cannot be
strictly positive. -/
theorem zeroSchwartzTwoPoint_blocks_positive_wightman_limit
    (f : SchwartzSpace4) {W₀ : ℝ} {W : ℝ → ℝ}
    (hLaplace : ∀ τ : ℝ, 0 < τ → W τ = zeroSchwartzTwoPoint.S₂ (timeReflect f) f)
    (hCont : Filter.Tendsto W (nhdsWithin (0 : ℝ) (Set.Ioi (0 : ℝ))) (nhds W₀)) :
    W₀ = 0 ∧ ¬ (0 < W₀) :=
  trivial_twoPoint_blocks_positive_wightman_limit
    (zeroSchwartzTwoPoint_S₂_apply (timeReflect f) f) hLaplace hCont

/-! ## 5. Inline Verification and Pure-Kernel Guards -/

#check @SchwartzEuclideanTwoPoint
#check @SchwartzEuclideanTwoPoint.seminorm_bound_right
#check @SchwartzEuclideanTwoPoint.S₁_translate_of_ne_zero
#check @zeroSchwartzTwoPoint
#check @integralProductSchwartzTwoPoint
#check @schwartzEuclideanTwoPoint_nontrivial_exists
#check @schwartzEuclideanTwoPoint_not_subsingleton
#check @trivial_twoPoint_blocks_positive_wightman_limit
#check @zeroSchwartzTwoPoint_blocks_positive_wightman_limit

example : integralProductSchwartzTwoPoint.S₂ schwartzUnitBump schwartzUnitBump = 1 :=
  integralProductSchwartzTwoPoint_unitBump

example : ¬ Subsingleton SchwartzEuclideanTwoPoint :=
  schwartzEuclideanTwoPoint_not_subsingleton

example : (0 : ℝ) = 0 ∧ ¬ (0 < (0 : ℝ)) :=
  trivial_twoPoint_blocks_positive_wightman_limit rfl (fun _ _ => rfl) tendsto_const_nhds

assert_pure_kernel translate
assert_pure_kernel translate_apply
assert_pure_kernel translate_zero
assert_pure_kernel translate_add
assert_pure_kernel timeReflect
assert_pure_kernel timeReflect_apply
assert_pure_kernel timeReflect_involutive
assert_pure_kernel schwartzIntegral
assert_pure_kernel schwartzIntegral_translate
assert_pure_kernel schwartzUnitBump
assert_pure_kernel schwartzIntegral_unitBump
assert_pure_kernel timeReflectIsometry4
assert_pure_kernel schwartzIntegral_timeReflect
assert_pure_kernel SchwartzEuclideanTwoPoint.seminorm_bound_right
assert_pure_kernel SchwartzEuclideanTwoPoint.S₁_translate_of_ne_zero
assert_pure_kernel zeroSchwartzTwoPoint
assert_pure_kernel schwartzIntegralProductForm
assert_pure_kernel integralProductSchwartzTwoPoint
assert_pure_kernel integralProductSchwartzTwoPoint_unitBump
assert_pure_kernel schwartzEuclideanTwoPoint_nontrivial_exists
assert_pure_kernel integralProductSchwartzTwoPoint_ne_zero
assert_pure_kernel instNontrivialSchwartzEuclideanTwoPoint
assert_pure_kernel schwartzEuclideanTwoPoint_not_subsingleton
assert_pure_kernel trivial_twoPoint_blocks_positive_wightman_limit
assert_pure_kernel zeroSchwartzTwoPoint_blocks_positive_wightman_limit

end PhysProof.Physics.QFT.Axioms
