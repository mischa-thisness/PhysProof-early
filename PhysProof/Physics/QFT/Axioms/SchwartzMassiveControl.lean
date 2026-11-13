/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Util.AssertNoSorry
import PhysProof.Physics.QFT.Axioms.SchwartzOSTheory
import PhysProof.Physics.QFT.Axioms.SchwartzPositiveControls
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Util.AssertPureKernel

/-!
# Dynamical Massive Schwartz 2-Point Control and Repaired OS Reconstruction Specification

`SchwartzOSTheory.lean` introduced `SchwartzEuclideanTwoPoint` on `SchwartzSpace4` and inhabited it
with two rank-0 / rank-1 static witnesses:
- `zeroSchwartzTwoPoint` (`S₁ = 0`, `S₂ = 0`), and
- `integralProductSchwartzTwoPoint` (`S₁ f = ∫ f`, `S₂ f g = (∫ f) · (∫ g)`).

Meanwhile, `SchwartzPositiveControls.lean` constructed a single-order rank-1 time-kernel form
`e^{-|x₀ - y₀|}` constant in the spatial coordinates, which cannot inhabit
`SchwartzEuclideanTwoPoint` with `S₁ = 0` because shifting `g` purely spatially does not decay
(so relative cluster decomposition along `Bornology.cobounded Spacetime4` fails).

This module supplies the missing **4D dynamical positive control** on `SchwartzSpace4` and uses it
to state and validate the **repaired OS-to-Wightman mass-gap reconstruction specification** in
pure Lean kernel (`0 sorry`, `0` custom axioms):

1. **Dynamical Massive Schwartz 2-Point Functional (`massiveGaussianSchwartzTwoPoint m hm`)**:
   For every mass `m > 0`, the kernel
   `K_m(x, y) = exp(-m |x₀ - y₀| - (1/2) ((x₁ - y₁)² + (x₂ - y₂)² + (x₃ - y₃)²))`
   with `S₁ := 0` satisfies every axiom of `SchwartzEuclideanTwoPoint`:
   - Separate Schwartz continuity (`continuous_left`, `continuous_right`) via temperate-growth
     seminorm majorization of `L¹(ℝ⁴)`;
   - Bosonic exchange symmetry (`symm`), Euclidean time-reflection symmetry (`reflection_symm`),
     and simultaneous 4D Euclidean translation invariance (`translation_invariant`);
   - Osterwalder-Schrader reflection positivity (`reflection_pos`) on positive-time test functions
     by representing the spatial Gaussian `exp(-(1/2) ‖x⃗ - y⃗‖²)` as a 3D Gaussian convolution
     square `(√(π/2))⁻³ ∫_{ℝ³} e^{-‖x⃗ - u‖²} e^{-‖y⃗ - u‖²} du` and applying Fubini's theorem to
     reduce `S₂(θf, f)` to a non-negative integral of squares;
   - Relative cluster decomposition (`cluster`) along `Bornology.cobounded Spacetime4` to
     `0 = S₁ f * S₁ g` by Lebesgue dominated convergence;
   - **Explicit non-$O(4)$ scope (`OS1`):** Because `K_m` factorizes anisotropically into an
     exponential `exp(-m |x₀ - y₀|)` in Euclidean time `x₀` and a fixed-width Gaussian
     `exp(-(1/2) ‖x⃗ - y⃗‖²)` in space `(x₁, x₂, x₃)` (rather than a radially singular Bessel
     propagator `K₁(m ‖x - y‖) / ‖x - y‖`), neither `massiveGaussianKernel m` nor
     `massiveGaussianSchwartzTwoPoint m hm` is invariant under the 4D Euclidean orthogonal group
     $O(4)$ (`SchwartzEuclideanTwoPoint` enforces 4D translations and Euclidean time reflection,
     not $O(4)$ rotations). Section 3B proves this non-invariance explicitly at both the kernel
     level (`massiveGaussianKernel_not_O4_invariant`) and the smeared `SchwartzSpace4` functional
     level (`massiveGaussianSchwartzTwoPoint_not_O4_invariant`) under the orthogonal coordinate
     swap `swapTimeSpace01` (`x₀ ↔ x₁`).

2. **Exact Mass-Gap Semigroup Law (`massiveGaussian_semigroup_law`)**:
   For positive-time Schwartz test functions `f, g` and Euclidean time shift `τ ≥ 0`,
   `S₂ (timeReflect f) (timeShift τ g) = Real.exp (-m * τ) * S₂ (timeReflect f) g`.

3. **Strict Connected Variance & Rank-1 / Zero Exclusion**:
   On the explicit positive-time witness `positiveTimeWitness` (`OSSchwartz.shiftedBump 1`),
   `(T.S₁ positiveTimeWitness) ^ 2 < T.S₂ (timeReflect positiveTimeWitness) positiveTimeWitness`.
   By contrast, both `zeroSchwartzTwoPoint` and `integralProductSchwartzTwoPoint` have identically
   vanishing connected variance `(T.S₁ f) ^ 2 = T.S₂ (timeReflect f) f` for all `f`.

4. **Explicit $O(4)$ Non-Invariance Negative Controls (Section 3B)**:
   Proves in pure kernel that the orthogonal coordinate swap
   `swapTimeSpace01 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4` (`x₀ ↔ x₁`) strictly breaks invariance of
   `massiveGaussianKernel m` and `massiveGaussianSchwartzTwoPoint m hm` for every `m > 0`.

5. **Repaired `SchwartzOSReconstructionWithMassGapSpec` & Satisfiability / Exclusion**:
   States the non-vacuous OS-to-Wightman reconstruction specification over
   `SchwartzEuclideanTwoPoint` guarded by `SchwartzOSMassGapHypotheses T m`, proves in pure kernel
   that its hypotheses are jointly satisfiable at every `m > 0`, proves the exact Hilbert-space
   connected-variance identity `‖R f - ⟨Ω, R f⟩ • Ω‖² = S₂(θf, f) - (S₁ f)²`, and proves that both
   `zeroSchwartzTwoPoint` and `integralProductSchwartzTwoPoint` are excluded.
-/

set_option autoImplicit false
/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `SchwartzTwoPointTie T qft` uses only `qft.vacuum` and `qft.spectralMeasureH`, with an
  existentially quantified map `R : SchwartzSpace4 → H`. It does not mention
  `qft.fieldMap`, so it does not tie the Wightman fields or the Wightman functions to `T`.
  Read "OS-to-Wightman reconstruction specification" and "realizing `T`" in this file as a
  Gram and semigroup tie on some family of vectors, not as field reconstruction.
* Update (2026-11-12): Documented explicitly that the factorized time-exponential ×
  spatial-Gaussian control is not O(4)-Euclidean-rotation invariant (OS1), and proved
  pure-kernel negative controls at both the kernel level (`massiveGaussianKernel_not_O4_invariant`)
  and the smeared Schwartz-functional level (`massiveGaussianSchwartzTwoPoint_not_O4_invariant`)
  under the orthogonal coordinate swap `swapTimeSpace01` (`x₀ ↔ x₁`).
-/

noncomputable section

open MeasureTheory Filter Topology
open scoped SchwartzMap

namespace PhysProof.Physics.QFT.Axioms

/-! ## 1. Spacetime Coordinates, Forward Time Shift, and 3D Gaussian Convolution -/

/-- Alias matching the specification naming for positive-time support on `SchwartzSpace4`:
`f x = 0` whenever `x₀ ≤ 0`. -/
abbrev PositiveTimeSupported (f : SchwartzSpace4) : Prop :=
  SupportedInPositiveTime f

/-- Euclidean time coordinate `x₀` as a continuous linear map on `Spacetime4`. -/
def coord0 : Spacetime4 →L[ℝ] ℝ := EuclideanSpace.proj (0 : Fin (4 * 1))

/-- First spatial coordinate `x₁` as a continuous linear map on `Spacetime4`. -/
def coord1 : Spacetime4 →L[ℝ] ℝ := EuclideanSpace.proj (1 : Fin (4 * 1))

/-- Second spatial coordinate `x₂` as a continuous linear map on `Spacetime4`. -/
def coord2 : Spacetime4 →L[ℝ] ℝ := EuclideanSpace.proj (2 : Fin (4 * 1))

/-- Third spatial coordinate `x₃` as a continuous linear map on `Spacetime4`. -/
def coord3 : Spacetime4 →L[ℝ] ℝ := EuclideanSpace.proj (3 : Fin (4 * 1))

theorem coord0_eq_timeCoord₁ (x : Spacetime4) :
    coord0 x = PhysProof.OSSchwartz.timeCoord₁ x := rfl

theorem coord0_timeReflect (x : Spacetime4) :
    coord0 (PhysProof.OSSchwartz.timeReflectConfig 1 x) = -coord0 x :=
  PhysProof.OSSchwartz.timeCoord₁_timeReflect x

theorem coord1_timeReflect (x : Spacetime4) :
    coord1 (PhysProof.OSSchwartz.timeReflectConfig 1 x) = coord1 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (PhysProof.OSSchwartz.timeReflectConfig 1 x) 1 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 1
  rw [PhysProof.OSSchwartz.timeReflectConfig_coord, ite_eq_right_iff]
  intro h
  cases h

theorem coord2_timeReflect (x : Spacetime4) :
    coord2 (PhysProof.OSSchwartz.timeReflectConfig 1 x) = coord2 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (PhysProof.OSSchwartz.timeReflectConfig 1 x) 2 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 2
  rw [PhysProof.OSSchwartz.timeReflectConfig_coord, ite_eq_right_iff]
  intro h
  cases h

theorem coord3_timeReflect (x : Spacetime4) :
    coord3 (PhysProof.OSSchwartz.timeReflectConfig 1 x) = coord3 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (PhysProof.OSSchwartz.timeReflectConfig 1 x) 3 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 3
  rw [PhysProof.OSSchwartz.timeReflectConfig_coord, ite_eq_right_iff]
  intro h
  cases h

/-- Decomposition of the squared Euclidean norm on `Spacetime4 = ℝ⁴` into its four coordinates. -/
theorem norm_sq_eq_coords (x : Spacetime4) :
    ‖x‖ ^ 2 = (coord0 x) ^ 2 + (coord1 x) ^ 2 + (coord2 x) ^ 2 + (coord3 x) ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq]
  change (∑ i : Fin 4, ‖x.ofLp i‖ ^ 2) =
    (x.ofLp 0) ^ 2 + (x.ofLp 1) ^ 2 + (x.ofLp 2) ^ 2 + (x.ofLp 3) ^ 2
  rw [Fin.sum_univ_four]
  simp only [Real.norm_eq_abs, sq_abs, add_assoc]

/-- Pure Euclidean time displacement `(τ, 0, 0, 0) ∈ Spacetime4`. -/
def timeDisp (τ : ℝ) : Spacetime4 :=
  PhysProof.OSSchwartz.blockDisp 1 (PhysProof.OSSchwartz.timeSpacetime τ)

@[simp] theorem coord0_timeDisp (τ : ℝ) : coord0 (timeDisp τ) = τ := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ)
    (PhysProof.OSSchwartz.blockDisp 1 (PhysProof.OSSchwartz.timeSpacetime τ)) 0 = τ
  rw [PhysProof.OSSchwartz.blockDisp_coord, PhysProof.OSSchwartz.timeSpacetime_coord]
  simp

@[simp] theorem coord1_timeDisp (τ : ℝ) : coord1 (timeDisp τ) = 0 := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ)
    (PhysProof.OSSchwartz.blockDisp 1 (PhysProof.OSSchwartz.timeSpacetime τ)) 1 = 0
  rw [PhysProof.OSSchwartz.blockDisp_coord, PhysProof.OSSchwartz.timeSpacetime_coord]
  simp

@[simp] theorem coord2_timeDisp (τ : ℝ) : coord2 (timeDisp τ) = 0 := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ)
    (PhysProof.OSSchwartz.blockDisp 1 (PhysProof.OSSchwartz.timeSpacetime τ)) 2 = 0
  rw [PhysProof.OSSchwartz.blockDisp_coord, PhysProof.OSSchwartz.timeSpacetime_coord]
  simp

@[simp] theorem coord3_timeDisp (τ : ℝ) : coord3 (timeDisp τ) = 0 := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ)
    (PhysProof.OSSchwartz.blockDisp 1 (PhysProof.OSSchwartz.timeSpacetime τ)) 3 = 0
  rw [PhysProof.OSSchwartz.blockDisp_coord, PhysProof.OSSchwartz.timeSpacetime_coord]
  simp

/-- Euclidean time translation `(timeShift τ g)(x₀, x⃗) = g(x₀ - τ, x⃗)` on `SchwartzSpace4`. -/
def timeShift (τ : ℝ) : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  translate (timeDisp τ)

theorem timeShift_eq_blockTranslate (τ : ℝ) :
    timeShift τ = PhysProof.OSSchwartz.blockTranslate (PhysProof.OSSchwartz.timeSpacetime τ) := rfl

@[simp] theorem timeShift_apply (τ : ℝ) (g : SchwartzSpace4) (x : Spacetime4) :
    timeShift τ g x = g (x - timeDisp τ) := rfl

@[simp] theorem timeShift_zero (g : SchwartzSpace4) :
    timeShift 0 g = g := by
  rw [timeShift_eq_blockTranslate, PhysProof.OSSchwartz.timeSpacetime_zero,
    PhysProof.OSSchwartz.blockTranslate_zero]

theorem timeShift_add (s t : ℝ) (g : SchwartzSpace4) :
    timeShift (s + t) g = timeShift s (timeShift t g) := by
  rw [timeShift_eq_blockTranslate, PhysProof.OSSchwartz.timeSpacetime_add,
    PhysProof.OSSchwartz.blockTranslate_add, ← timeShift_eq_blockTranslate,
    ← timeShift_eq_blockTranslate]

/-- Forward Euclidean time translation (`τ ≥ 0`) preserves positive-time support. -/
theorem PositiveTimeSupported.timeShift {f : SchwartzSpace4}
    (hf : PositiveTimeSupported f) {τ : ℝ} (hτ : 0 ≤ τ) :
    PositiveTimeSupported (timeShift τ f) := by
  rw [timeShift_eq_blockTranslate]
  exact PhysProof.OSSchwartz.SupportedInPositiveTime.blockTranslate_of_time_nonneg
    (by simpa [PhysProof.OSSchwartz.timeSpacetime_coord] using hτ) hf

theorem eq_zero_of_positiveTimeSupported {f : SchwartzSpace4}
    (hf : PositiveTimeSupported f) {x : Spacetime4} (hx : coord0 x ≤ 0) :
    f x = 0 :=
  PhysProof.OSSchwartz.eq_zero_of_supportedInPositiveTime_of_timeCoord₁_nonpos hf hx

/-- Completing the square for the product of two 1D unit-width Gaussians. -/
theorem exp_neg_sq_mul_eq (a b t : ℝ) :
    Real.exp (-(a - t) ^ 2) * Real.exp (-(b - t) ^ 2) =
      Real.exp (-(1 / 2 : ℝ) * (a - b) ^ 2) *
        Real.exp (-2 * (t - (a + b) / 2) ^ 2) := by
  rw [← Real.exp_add, ← Real.exp_add]
  congr 1
  ring

theorem integrable_exp_neg_sq_sub (a : ℝ) :
    Integrable (fun t : ℝ => Real.exp (-(a - t) ^ 2)) := by
  have heq : (fun t : ℝ => Real.exp (-(a - t) ^ 2)) =
      fun t : ℝ => Real.exp (-(1 : ℝ) * (t - a) ^ 2) := by
    ext t
    congr 1
    ring
  rw [heq]
  exact (integrable_exp_neg_mul_sq one_pos).comp_sub_right a

theorem integrable_exp_neg_sq_mul (a b : ℝ) :
    Integrable (fun t : ℝ => Real.exp (-(a - t) ^ 2) * Real.exp (-(b - t) ^ 2)) := by
  simp_rw [exp_neg_sq_mul_eq a b]
  exact ((integrable_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 2)).comp_sub_right
    ((a + b) / 2)).const_mul _

/-- 1D Gaussian convolution identity:
`∫ t, e^{-(a - t)²} e^{-(b - t)²} = √(π / 2) · e^{-(1/2)(a - b)²}`. -/
theorem integral_exp_neg_sq_mul (a b : ℝ) :
    (∫ t : ℝ, Real.exp (-(a - t) ^ 2) * Real.exp (-(b - t) ^ 2)) =
      Real.sqrt (Real.pi / 2) * Real.exp (-(1 / 2 : ℝ) * (a - b) ^ 2) := by
  simp_rw [exp_neg_sq_mul_eq a b]
  rw [integral_const_mul,
    integral_sub_right_eq_self (fun t : ℝ => Real.exp (-2 * t ^ 2)) ((a + b) / 2),
    integral_gaussian 2, mul_comm]

/-- Three-dimensional spatial parameter space `ℝ³ = (ℝ × ℝ) × ℝ` for Gaussian convolution. -/
abbrev Space3 : Type := (ℝ × ℝ) × ℝ

/-- Squared spatial distance `(x₁ - y₁)² + (x₂ - y₂)² + (x₃ - y₃)²` on `Spacetime4`. -/
def spatialSqDist (x y : Spacetime4) : ℝ :=
  (coord1 x - coord1 y) ^ 2 + (coord2 x - coord2 y) ^ 2 + (coord3 x - coord3 y) ^ 2

theorem spatialSqDist_nonneg (x y : Spacetime4) : 0 ≤ spatialSqDist x y := by
  unfold spatialSqDist
  positivity

theorem spatialSqDist_symm (x y : Spacetime4) : spatialSqDist x y = spatialSqDist y x := by
  unfold spatialSqDist
  ring

theorem spatialSqDist_timeReflect (x y : Spacetime4) :
    spatialSqDist (PhysProof.OSSchwartz.timeReflectConfig 1 x)
      (PhysProof.OSSchwartz.timeReflectConfig 1 y) = spatialSqDist x y := by
  unfold spatialSqDist
  rw [coord1_timeReflect, coord1_timeReflect, coord2_timeReflect, coord2_timeReflect,
    coord3_timeReflect, coord3_timeReflect]

theorem spatialSqDist_sub_right (x y a : Spacetime4) :
    spatialSqDist (x - a) (y - a) = spatialSqDist x y := by
  unfold spatialSqDist
  simp only [map_sub]
  ring

/-- Unit-width 3D spatial Gaussian wavepacket centered at `u ∈ ℝ³`. -/
def spatialPacket (u : Space3) (x : Spacetime4) : ℝ :=
  Real.exp (-(coord1 x - u.1.1) ^ 2) *
    Real.exp (-(coord2 x - u.1.2) ^ 2) *
    Real.exp (-(coord3 x - u.2) ^ 2)

theorem spatialPacket_pos (u : Space3) (x : Spacetime4) : 0 < spatialPacket u x := by
  unfold spatialPacket
  positivity

theorem spatialPacket_timeReflect (u : Space3) (x : Spacetime4) :
    spatialPacket u (PhysProof.OSSchwartz.timeReflectConfig 1 x) = spatialPacket u x := by
  unfold spatialPacket
  rw [coord1_timeReflect, coord2_timeReflect, coord3_timeReflect]

theorem integrable_spatialPacket_mul (x y : Spacetime4) :
    Integrable (fun u : Space3 => spatialPacket u x * spatialPacket u y) := by
  have heq : (fun u : Space3 => spatialPacket u x * spatialPacket u y) =
      fun u : (ℝ × ℝ) × ℝ =>
        ((Real.exp (-(coord1 x - u.1.1) ^ 2) * Real.exp (-(coord1 y - u.1.1) ^ 2)) *
          (Real.exp (-(coord2 x - u.1.2) ^ 2) * Real.exp (-(coord2 y - u.1.2) ^ 2))) *
          (Real.exp (-(coord3 x - u.2) ^ 2) * Real.exp (-(coord3 y - u.2) ^ 2)) := by
    ext u
    unfold spatialPacket
    ring
  rw [heq]
  exact ((integrable_exp_neg_sq_mul (coord1 x) (coord1 y)).mul_prod
    (integrable_exp_neg_sq_mul (coord2 x) (coord2 y))).mul_prod
    (integrable_exp_neg_sq_mul (coord3 x) (coord3 y))

/-- 3D Gaussian convolution square identity:
`∫ u : ℝ³, spatialPacket u x * spatialPacket u y = (√(π / 2))³ · exp(-(1/2) spatialSqDist x y)`. -/
theorem integral_spatialPacket_mul (x y : Spacetime4) :
    (∫ u : Space3, spatialPacket u x * spatialPacket u y) =
      (Real.sqrt (Real.pi / 2)) ^ 3 * Real.exp (-(1 / 2 : ℝ) * spatialSqDist x y) := by
  have heq : (fun u : Space3 => spatialPacket u x * spatialPacket u y) =
      fun u : (ℝ × ℝ) × ℝ =>
        ((Real.exp (-(coord1 x - u.1.1) ^ 2) * Real.exp (-(coord1 y - u.1.1) ^ 2)) *
          (Real.exp (-(coord2 x - u.1.2) ^ 2) * Real.exp (-(coord2 y - u.1.2) ^ 2))) *
          (Real.exp (-(coord3 x - u.2) ^ 2) * Real.exp (-(coord3 y - u.2) ^ 2)) := by
    ext u
    unfold spatialPacket
    ring
  rw [heq]
  rw [show (volume : Measure Space3) = (volume : Measure (ℝ × ℝ)).prod (volume : Measure ℝ)
      from rfl,
    integral_prod_mul
      (fun v : ℝ × ℝ =>
        (Real.exp (-(coord1 x - v.1) ^ 2) * Real.exp (-(coord1 y - v.1) ^ 2)) *
          (Real.exp (-(coord2 x - v.2) ^ 2) * Real.exp (-(coord2 y - v.2) ^ 2)))
      (fun w : ℝ => Real.exp (-(coord3 x - w) ^ 2) * Real.exp (-(coord3 y - w) ^ 2)),
    show (volume : Measure (ℝ × ℝ)) = (volume : Measure ℝ).prod (volume : Measure ℝ) from rfl,
    integral_prod_mul
      (fun v₁ : ℝ => Real.exp (-(coord1 x - v₁) ^ 2) * Real.exp (-(coord1 y - v₁) ^ 2))
      (fun v₂ : ℝ => Real.exp (-(coord2 x - v₂) ^ 2) * Real.exp (-(coord2 y - v₂) ^ 2)),
    integral_exp_neg_sq_mul, integral_exp_neg_sq_mul, integral_exp_neg_sq_mul]
  unfold spatialSqDist
  have hexp :
      Real.exp (-(1 / 2 : ℝ) * ((coord1 x - coord1 y) ^ 2 +
        (coord2 x - coord2 y) ^ 2 + (coord3 x - coord3 y) ^ 2)) =
      Real.exp (-(1 / 2 : ℝ) * (coord1 x - coord1 y) ^ 2) *
        Real.exp (-(1 / 2 : ℝ) * (coord2 x - coord2 y) ^ 2) *
        Real.exp (-(1 / 2 : ℝ) * (coord3 x - coord3 y) ^ 2) := by
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    ring
  rw [hexp]
  ring

/-! ## 2. Massive Dynamical Schwartz 2-Point Functional -/

/-- Anisotropic massive Euclidean two-point kernel on `Spacetime4 × Spacetime4`:
`K_m(x, y) = exp(-m |x₀ - y₀| - (1/2) spatialSqDist x y)`.
Invariant under simultaneous 4D translations, coordinate swap `x ↔ y`, and Euclidean time
reflection `x₀ ↦ -x₀`, while **not** invariant under full $O(4)$ Euclidean rotations mixing
time `x₀` and space `(x₁, x₂, x₃)` (see `massiveGaussianKernel_not_O4_invariant`). -/
def massiveGaussianKernel (m : ℝ) (p : Spacetime4 × Spacetime4) : ℝ :=
  Real.exp (-m * |coord0 p.1 - coord0 p.2| - (1 / 2 : ℝ) * spatialSqDist p.1 p.2)

theorem massiveGaussianKernel_continuous (m : ℝ) : Continuous (massiveGaussianKernel m) := by
  unfold massiveGaussianKernel spatialSqDist
  fun_prop

theorem massiveGaussianKernel_pos (m : ℝ) (p : Spacetime4 × Spacetime4) :
    0 < massiveGaussianKernel m p := by
  unfold massiveGaussianKernel
  exact Real.exp_pos _

theorem norm_massiveGaussianKernel_le {m : ℝ} (hm : 0 ≤ m) (p : Spacetime4 × Spacetime4) :
    ‖massiveGaussianKernel m p‖ ≤ 1 := by
  rw [Real.norm_eq_abs, abs_of_pos (massiveGaussianKernel_pos m p)]
  unfold massiveGaussianKernel
  apply Real.exp_le_one_iff.mpr
  have h1 : 0 ≤ m * |coord0 p.1 - coord0 p.2| := mul_nonneg hm (abs_nonneg _)
  have h2 : 0 ≤ (1 / 2 : ℝ) * spatialSqDist p.1 p.2 :=
    mul_nonneg (by norm_num) (spatialSqDist_nonneg p.1 p.2)
  linarith

theorem massiveGaussianKernel_swap (m : ℝ) (p : Spacetime4 × Spacetime4) :
    massiveGaussianKernel m p.swap = massiveGaussianKernel m p := by
  unfold massiveGaussianKernel
  simp only [Prod.fst_swap, Prod.snd_swap, abs_sub_comm (coord0 p.2) (coord0 p.1),
    spatialSqDist_symm p.2 p.1]

theorem massiveGaussianKernel_timeReflect (m : ℝ) (p : Spacetime4 × Spacetime4) :
    massiveGaussianKernel m
      (PhysProof.OSSchwartz.timeReflectConfig 1 p.1,
        PhysProof.OSSchwartz.timeReflectConfig 1 p.2) =
      massiveGaussianKernel m p := by
  unfold massiveGaussianKernel
  simp only [coord0_timeReflect, spatialSqDist_timeReflect]
  have habs : |-coord0 p.1 - -coord0 p.2| = |coord0 p.1 - coord0 p.2| := by
    rw [show -coord0 p.1 - -coord0 p.2 = -(coord0 p.1 - coord0 p.2) by ring, abs_neg]
  rw [habs]

theorem massiveGaussianKernel_sub_diag (m : ℝ) (p : Spacetime4 × Spacetime4) (a : Spacetime4) :
    massiveGaussianKernel m (p - (a, a)) = massiveGaussianKernel m p := by
  unfold massiveGaussianKernel
  simp only [Prod.fst_sub, Prod.snd_sub, map_sub, spatialSqDist_sub_right]
  have hsub : coord0 p.1 - coord0 a - (coord0 p.2 - coord0 a) = coord0 p.1 - coord0 p.2 := by ring
  rw [hsub]

theorem integrable_massiveGaussianKernel_mul {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    Integrable (fun p : Spacetime4 × Spacetime4 =>
      f p.1 * g p.2 * massiveGaussianKernel m p) :=
  (f.integrable.mul_prod g.integrable).mul_bdd (c := 1)
    (massiveGaussianKernel_continuous m).aestronglyMeasurable
    (Filter.Eventually.of_forall (norm_massiveGaussianKernel_le hm))

/-- Raw integral pairing `∫∫ f(x) g(y) K_m(x, y) dx dy` on `SchwartzSpace4`. -/
def massiveGaussianPairing (m : ℝ) (f g : SchwartzSpace4) : ℝ :=
  ∫ p : Spacetime4 × Spacetime4, f p.1 * g p.2 * massiveGaussianKernel m p

/-- Bilinear massive Gaussian 2-point form on `SchwartzSpace4` for `m ≥ 0`. -/
def massiveGaussianForm {m : ℝ} (hm : 0 ≤ m) :
    SchwartzSpace4 →ₗ[ℝ] SchwartzSpace4 →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (massiveGaussianPairing m)
    (fun f₁ f₂ g => by
      unfold massiveGaussianPairing
      rw [← integral_add (integrable_massiveGaussianKernel_mul hm f₁ g)
        (integrable_massiveGaussianKernel_mul hm f₂ g)]
      congr 1; ext p; simp [add_mul])
    (fun c f g => by
      unfold massiveGaussianPairing
      rw [smul_eq_mul, ← integral_const_mul]
      congr 1; ext p; simp [mul_assoc])
    (fun f g₁ g₂ => by
      unfold massiveGaussianPairing
      rw [← integral_add (integrable_massiveGaussianKernel_mul hm f g₁)
        (integrable_massiveGaussianKernel_mul hm f g₂)]
      congr 1; ext p; simp [mul_add, add_mul])
    (fun c f g => by
      unfold massiveGaussianPairing
      rw [smul_eq_mul, ← integral_const_mul]
      congr 1; ext p; simp only [smul_apply, smul_eq_mul]; ring)

@[simp] theorem massiveGaussianForm_apply {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    massiveGaussianForm hm f g = massiveGaussianPairing m f g := rfl

/-- L¹ norm of a Schwartz test function on `Spacetime4` is bounded by a finite supremum of
Schwartz seminorms. -/
theorem schwartzSpace4_integral_norm_seminorm_bound :
    ∃ (s : Finset (ℕ × ℕ)) (C : ℝ), 0 ≤ C ∧
      ∀ f : SchwartzSpace4,
        (∫ x : Spacetime4, ‖f x‖) ≤
          C * (s.sup (schwartzSeminormFamily ℝ Spacetime4 ℝ)) f := by
  have htemp : Measure.HasTemperateGrowth (volume : Measure Spacetime4) := inferInstance
  rcases htemp.exists_integrable with ⟨n, hn⟩
  let m : ℕ × ℕ := (n, 0)
  refine ⟨Finset.Iic m, 2 ^ n * ∫ x : Spacetime4, (1 + ‖x‖) ^ (-(n : ℝ)), by positivity,
    fun f => ?_⟩
  have hpt : ∀ x : Spacetime4,
      ‖f x‖ ≤ (1 + ‖x‖) ^ (-(n : ℝ)) *
        (2 ^ n * ((Finset.Iic m).sup (fun m' => SchwartzMap.seminorm ℝ m'.1 m'.2) f)) := by
    intro x
    rw [Real.rpow_neg (by positivity), ← div_eq_inv_mul, le_div_iff₀' (by positivity),
      Real.rpow_natCast]
    simpa using SchwartzMap.one_add_le_sup_seminorm_apply
      (𝕜 := ℝ) (m := m) (k := n) (n := 0) le_rfl le_rfl f x
  refine (integral_mono (by simpa using f.integrable_pow_mul volume 0)
    (hn.mul_const _) hpt).trans ?_
  unfold schwartzSeminormFamily
  rw [integral_mul_const]
  exact le_of_eq (by ring)

theorem norm_massiveGaussianPairing_le {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    ‖massiveGaussianPairing m f g‖ ≤
      (∫ x : Spacetime4, ‖f x‖) * (∫ y : Spacetime4, ‖g y‖) := by
  unfold massiveGaussianPairing
  refine (norm_integral_le_integral_norm _).trans ?_
  have hdom : ∀ p : Spacetime4 × Spacetime4,
      ‖f p.1 * g p.2 * massiveGaussianKernel m p‖ ≤ ‖f p.1‖ * ‖g p.2‖ := by
    intro p
    rw [norm_mul, norm_mul]
    calc ‖f p.1‖ * ‖g p.2‖ * ‖massiveGaussianKernel m p‖
        ≤ ‖f p.1‖ * ‖g p.2‖ * 1 := by
          gcongr
          exact norm_massiveGaussianKernel_le hm p
      _ = ‖f p.1‖ * ‖g p.2‖ := mul_one _
  refine (integral_mono (integrable_massiveGaussianKernel_mul hm f g).norm
    (f.integrable.norm.mul_prod g.integrable.norm) hdom).trans ?_
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl,
    integral_prod_mul (fun x : Spacetime4 => ‖f x‖) (fun y : Spacetime4 => ‖g y‖)]

theorem massiveGaussianForm_continuous_left {m : ℝ} (hm : 0 ≤ m) (g : SchwartzSpace4) :
    Continuous (fun f : SchwartzSpace4 => massiveGaussianForm hm f g) := by
  let L : SchwartzSpace4 →ₗ[ℝ] ℝ := (massiveGaussianForm hm).flip g
  change Continuous L
  apply WithSeminorms.continuous_normedSpace_rng ℝ (schwartz_withSeminorms ℝ Spacetime4 ℝ)
  obtain ⟨s, C, hC, hbound⟩ := schwartzSpace4_integral_norm_seminorm_bound
  have hg_nonneg : 0 ≤ ∫ y : Spacetime4, ‖g y‖ := integral_nonneg fun _ => norm_nonneg _
  refine ⟨s, ⟨C * (∫ y : Spacetime4, ‖g y‖), mul_nonneg hC hg_nonneg⟩, fun f => ?_⟩
  change ‖massiveGaussianPairing m f g‖ ≤
    (C * ∫ y : Spacetime4, ‖g y‖) * (s.sup (schwartzSeminormFamily ℝ Spacetime4 ℝ)) f
  calc ‖massiveGaussianPairing m f g‖
      ≤ (∫ x : Spacetime4, ‖f x‖) * (∫ y : Spacetime4, ‖g y‖) :=
        norm_massiveGaussianPairing_le hm f g
    _ ≤ (C * (s.sup (schwartzSeminormFamily ℝ Spacetime4 ℝ)) f) *
          (∫ y : Spacetime4, ‖g y‖) := by gcongr; exact hbound f
    _ = (C * ∫ y : Spacetime4, ‖g y‖) *
          (s.sup (schwartzSeminormFamily ℝ Spacetime4 ℝ)) f := by ring

theorem massiveGaussianForm_symm {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    massiveGaussianForm hm f g = massiveGaussianForm hm g f := by
  simp only [massiveGaussianForm_apply]
  unfold massiveGaussianPairing
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl]
  rw [← integral_prod_swap]
  congr 1
  ext p
  simp only [Prod.fst_swap, Prod.snd_swap, massiveGaussianKernel_swap m p]
  ring

theorem massiveGaussianForm_continuous_right {m : ℝ} (hm : 0 ≤ m) (f : SchwartzSpace4) :
    Continuous (fun g : SchwartzSpace4 => massiveGaussianForm hm f g) := by
  have heq : (fun g : SchwartzSpace4 => massiveGaussianForm hm f g) =
      fun g : SchwartzSpace4 => massiveGaussianForm hm g f := by
    funext g
    exact massiveGaussianForm_symm hm f g
  rw [heq]
  exact massiveGaussianForm_continuous_left hm f

theorem massiveGaussianForm_reflection_symm {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    massiveGaussianForm hm (timeReflect f) (timeReflect g) = massiveGaussianForm hm f g := by
  simp only [massiveGaussianForm_apply]
  unfold massiveGaussianPairing
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl]
  rw [integral_prod _ (integrable_massiveGaussianKernel_mul hm (timeReflect f) (timeReflect g)),
    integral_prod _ (integrable_massiveGaussianKernel_mul hm f g)]
  have h1 : ∀ x : Spacetime4,
      (∫ y : Spacetime4, (timeReflect f) x * (timeReflect g) y *
        massiveGaussianKernel m (x, y)) =
      ∫ y : Spacetime4, (timeReflect f) x * g y *
        massiveGaussianKernel m (x, PhysProof.OSSchwartz.timeReflectConfig 1 y) := by
    intro x
    have hcomp := MeasureTheory.integral_comp timeReflectIsometry4
      (fun y : Spacetime4 => (timeReflect f) x * g y *
        massiveGaussianKernel m (x, PhysProof.OSSchwartz.timeReflectConfig 1 y))
    rw [← hcomp]
    congr 1
    ext y
    change (timeReflect f) x * g (PhysProof.OSSchwartz.timeReflectConfig 1 y) *
        massiveGaussianKernel m (x, y) =
      (timeReflect f) x * g (PhysProof.OSSchwartz.timeReflectConfig 1 y) *
        massiveGaussianKernel m (x,
          PhysProof.OSSchwartz.timeReflectConfig 1
            (PhysProof.OSSchwartz.timeReflectConfig 1 y))
    rw [PhysProof.OSSchwartz.timeReflectConfig_involutive]
  simp_rw [h1]
  have h2 := MeasureTheory.integral_comp timeReflectIsometry4
    (fun x : Spacetime4 => ∫ y : Spacetime4, f x * g y * massiveGaussianKernel m (x, y))
  rw [← h2]
  congr 1
  ext x
  change (∫ y : Spacetime4, f (PhysProof.OSSchwartz.timeReflectConfig 1 x) * g y *
      massiveGaussianKernel m (x, PhysProof.OSSchwartz.timeReflectConfig 1 y)) =
    ∫ y : Spacetime4, f (PhysProof.OSSchwartz.timeReflectConfig 1 x) * g y *
      massiveGaussianKernel m (PhysProof.OSSchwartz.timeReflectConfig 1 x, y)
  congr 1
  ext y
  have hK := massiveGaussianKernel_timeReflect m
    (PhysProof.OSSchwartz.timeReflectConfig 1 x, y)
  rw [PhysProof.OSSchwartz.timeReflectConfig_involutive] at hK
  rw [hK]

theorem massiveGaussianForm_translation_invariant {m : ℝ} (hm : 0 ≤ m)
    (a : Spacetime4) (f g : SchwartzSpace4) :
    massiveGaussianForm hm (translate a f) (translate a g) = massiveGaussianForm hm f g := by
  simp only [massiveGaussianForm_apply]
  unfold massiveGaussianPairing
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl]
  have hsub := integral_sub_right_eq_self
    (μ := (volume : Measure Spacetime4).prod (volume : Measure Spacetime4))
    (fun p : Spacetime4 × Spacetime4 => f p.1 * g p.2 * massiveGaussianKernel m p)
    (a, a)
  rw [← hsub]
  congr 1
  ext p
  simp only [translate_apply, massiveGaussianKernel_sub_diag m p a, Prod.fst_sub, Prod.snd_sub]

/-- Mode-resolved Laplace transform of a positive-time test function against the spatial Gaussian
packet `spatialPacket u`:
`L_{m,u}(f) = ∫ x, f(x) e^{-m x₀} spatialPacket u x dx`. -/
def massiveModeLaplace (m : ℝ) (u : Space3) (f : SchwartzSpace4) : ℝ :=
  ∫ x : Spacetime4, f x * Real.exp (-m * coord0 x) * spatialPacket u x

/-- **3D Mode-Resolved Reflection Positivity Identity**:
For positive-time test functions `f, g`, multiplying `S₂(θf, g)` by `(√(π / 2))³` equals the
`ℝ³`-integral of `massiveModeLaplace m u f * massiveModeLaplace m u g`. -/
theorem massiveGaussianPairing_timeReflect_mode_eq {m : ℝ} (hm : 0 ≤ m)
    {f g : SchwartzSpace4} (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g) :
    (Real.sqrt (Real.pi / 2)) ^ 3 * massiveGaussianPairing m (timeReflect f) g =
      ∫ u : Space3, massiveModeLaplace m u f * massiveModeLaplace m u g := by
  let F : (Spacetime4 × Spacetime4) → Space3 → ℝ := fun p u =>
    (timeReflect f) p.1 * g p.2 * Real.exp (-m * |coord0 p.1 - coord0 p.2|) *
      (spatialPacket u p.1 * spatialPacket u p.2)
  have hF_cont : Continuous (Function.uncurry F) := by
    change Continuous (fun q : (Spacetime4 × Spacetime4) × Space3 =>
      (timeReflect f) q.1.1 * g q.1.2 * Real.exp (-m * |coord0 q.1.1 - coord0 q.1.2|) *
        (spatialPacket q.2 q.1.1 * spatialPacket q.2 q.1.2))
    unfold spatialPacket
    fun_prop
  have hF_int_u : ∀ p : Spacetime4 × Spacetime4, Integrable (F p) := by
    intro p
    exact (integrable_spatialPacket_mul p.1 p.2).const_mul _
  have hF_norm_u : ∀ p : Spacetime4 × Spacetime4,
      (∫ u : Space3, ‖F p u‖) =
        (Real.sqrt (Real.pi / 2)) ^ 3 *
          ‖(timeReflect f) p.1 * g p.2 * massiveGaussianKernel m p‖ := by
    intro p
    have hnorm : (fun u : Space3 => ‖F p u‖) = fun u : Space3 =>
        ‖(timeReflect f) p.1 * g p.2 * Real.exp (-m * |coord0 p.1 - coord0 p.2|)‖ *
          (spatialPacket u p.1 * spatialPacket u p.2) := by
      ext u
      change ‖((timeReflect f) p.1 * g p.2 * Real.exp (-m * |coord0 p.1 - coord0 p.2|)) *
        (spatialPacket u p.1 * spatialPacket u p.2)‖ = _
      rw [norm_mul, Real.norm_of_nonneg
        (mul_pos (spatialPacket_pos u p.1) (spatialPacket_pos u p.2)).le]
    rw [hnorm, integral_const_mul, integral_spatialPacket_mul]
    have hK : ‖(timeReflect f) p.1 * g p.2 * massiveGaussianKernel m p‖ =
        ‖(timeReflect f) p.1 * g p.2 * Real.exp (-m * |coord0 p.1 - coord0 p.2|)‖ *
          Real.exp (-(1 / 2 : ℝ) * spatialSqDist p.1 p.2) := by
      unfold massiveGaussianKernel
      rw [sub_eq_add_neg,
        show -(1 / 2 : ℝ) * spatialSqDist p.1 p.2 = -((1 / 2 : ℝ) * spatialSqDist p.1 p.2) by ring,
        Real.exp_add, ← mul_assoc, norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le]
    rw [hK]
    ring
  have hF_prod : Integrable (Function.uncurry F)
      ((volume : Measure (Spacetime4 × Spacetime4)).prod (volume : Measure Space3)) := by
    rw [integrable_prod_iff hF_cont.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall hF_int_u, ?_⟩
    change Integrable (fun p : Spacetime4 × Spacetime4 => ∫ u : Space3, ‖F p u‖) _
    simp_rw [hF_norm_u]
    exact (integrable_massiveGaussianKernel_mul hm (timeReflect f) g).norm.const_mul _
  have hLHS : (Real.sqrt (Real.pi / 2)) ^ 3 * massiveGaussianPairing m (timeReflect f) g =
      ∫ p : Spacetime4 × Spacetime4, ∫ u : Space3, F p u := by
    unfold massiveGaussianPairing
    rw [← integral_const_mul]
    congr 1
    ext p
    dsimp [F]
    rw [integral_const_mul, integral_spatialPacket_mul]
    unfold massiveGaussianKernel
    rw [sub_eq_add_neg,
      show -((1 / 2 : ℝ) * spatialSqDist p.1 p.2) = -(1 / 2 : ℝ) * spatialSqDist p.1 p.2 by ring,
      Real.exp_add]
    ring
  rw [hLHS, integral_integral_swap hF_prod]
  congr 1
  ext u
  have hpt : ∀ p : Spacetime4 × Spacetime4,
      F p u =
        (f (PhysProof.OSSchwartz.timeReflectConfig 1 p.1) *
          Real.exp (m * coord0 p.1) *
          spatialPacket u (PhysProof.OSSchwartz.timeReflectConfig 1 p.1)) *
        (g p.2 * Real.exp (-m * coord0 p.2) * spatialPacket u p.2) := by
    intro p
    dsimp [F]
    by_cases hx : 0 ≤ coord0 p.1
    · have hfx : f (PhysProof.OSSchwartz.timeReflectConfig 1 p.1) = 0 :=
        eq_zero_of_positiveTimeSupported hf (by rw [coord0_timeReflect]; linarith)
      simp [hfx]
    by_cases hy : coord0 p.2 ≤ 0
    · have hgy : g p.2 = 0 := eq_zero_of_positiveTimeSupported hg hy
      simp [hgy]
    push Not at hx hy
    rw [spatialPacket_timeReflect, abs_of_neg (by linarith),
      show -m * -(coord0 p.1 - coord0 p.2) = m * coord0 p.1 + (-m * coord0 p.2) by ring,
      Real.exp_add]
    ring
  simp_rw [hpt]
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl,
    integral_prod_mul
      (fun x : Spacetime4 =>
        f (PhysProof.OSSchwartz.timeReflectConfig 1 x) * Real.exp (m * coord0 x) *
          spatialPacket u (PhysProof.OSSchwartz.timeReflectConfig 1 x))
      (fun y : Spacetime4 => g y * Real.exp (-m * coord0 y) * spatialPacket u y)]
  congr 1
  unfold massiveModeLaplace
  have hcomp := MeasureTheory.integral_comp timeReflectIsometry4
    (fun y : Spacetime4 => f y * Real.exp (-m * coord0 y) * spatialPacket u y)
  rw [← hcomp]
  congr 1
  ext x
  change f (PhysProof.OSSchwartz.timeReflectConfig 1 x) *
      Real.exp (m * coord0 x) *
      spatialPacket u (PhysProof.OSSchwartz.timeReflectConfig 1 x) =
    f (PhysProof.OSSchwartz.timeReflectConfig 1 x) *
      Real.exp (-m * coord0 (PhysProof.OSSchwartz.timeReflectConfig 1 x)) *
      spatialPacket u (PhysProof.OSSchwartz.timeReflectConfig 1 x)
  rw [coord0_timeReflect]
  ring_nf

/-- **Osterwalder-Schrader Reflection Positivity** of `massiveGaussianForm` on positive-time
Schwartz test functions: `0 ≤ S₂(θf, f)`. -/
theorem massiveGaussianForm_reflection_pos {m : ℝ} (hm : 0 ≤ m)
    (f : SchwartzSpace4) (hf : PositiveTimeSupported f) :
    0 ≤ massiveGaussianForm hm (timeReflect f) f := by
  rw [massiveGaussianForm_apply]
  have hmode := massiveGaussianPairing_timeReflect_mode_eq hm hf hf
  have hnonneg : 0 ≤ ∫ u : Space3, massiveModeLaplace m u f * massiveModeLaplace m u f :=
    integral_nonneg fun u => mul_self_nonneg (massiveModeLaplace m u f)
  have hpi : 0 < (Real.sqrt (Real.pi / 2)) ^ 3 := by
    have hsqrt : 0 < Real.sqrt (Real.pi / 2) := Real.sqrt_pos.mpr (by positivity [Real.pi_pos])
    positivity
  exact nonneg_of_mul_nonneg_right (hmode.symm ▸ hnonneg) hpi

/-- Algebraic lower bound on the massive Gaussian exponent for `m > 0` when `1 ≤ ‖x - y‖`:
`min m (1 / 2) * (‖x - y‖ - 1) ≤ m * |x₀ - y₀| + (1 / 2) * spatialSqDist x y`. -/
theorem massiveGaussian_exponent_lower_bound {m : ℝ} (hm : 0 < m) (x y : Spacetime4) :
    min m (1 / 2) * (‖x - y‖ - 1) ≤
      m * |coord0 x - coord0 y| + (1 / 2 : ℝ) * spatialSqDist x y := by
  let c : ℝ := min m (1 / 2)
  have hc_pos : 0 < c := lt_min hm (by norm_num)
  have hc_m : c ≤ m := min_le_left m (1 / 2)
  have hc_half : c ≤ 1 / 2 := min_le_right m (1 / 2)
  have hnorm_sq : ‖x - y‖ ^ 2 = (coord0 x - coord0 y) ^ 2 + spatialSqDist x y := by
    have h := norm_sq_eq_coords (x - y)
    simp only [map_sub] at h
    unfold spatialSqDist
    linarith
  by_cases h0 : 1 ≤ |coord0 x - coord0 y|
  · have h1 : (coord0 x - coord0 y) ^ 2 ≤ |coord0 x - coord0 y| ^ 2 := by rw [sq_abs]
    have hsum : ‖x - y‖ ≤ |coord0 x - coord0 y| + spatialSqDist x y + 1 := by
      by_cases hs : spatialSqDist x y ≤ 1
      · have hsq : ‖x - y‖ ^ 2 ≤ (|coord0 x - coord0 y| + 1) ^ 2 := by
          nlinarith [abs_nonneg (coord0 x - coord0 y), spatialSqDist_nonneg x y]
        have hle : ‖x - y‖ ≤ |coord0 x - coord0 y| + 1 := by
          nlinarith [norm_nonneg (x - y), abs_nonneg (coord0 x - coord0 y)]
        linarith [spatialSqDist_nonneg x y]
      · push Not at hs
        have hsq : ‖x - y‖ ^ 2 ≤ (|coord0 x - coord0 y| + spatialSqDist x y) ^ 2 := by
          nlinarith [abs_nonneg (coord0 x - coord0 y), spatialSqDist_nonneg x y]
        have hle : ‖x - y‖ ≤ |coord0 x - coord0 y| + spatialSqDist x y := by
          nlinarith [norm_nonneg (x - y), abs_nonneg (coord0 x - coord0 y),
            spatialSqDist_nonneg x y]
        linarith
    have hstep1 : c * (‖x - y‖ - 1) ≤ c * |coord0 x - coord0 y| + c * spatialSqDist x y := by
      nlinarith [hc_pos]
    have hstep2 : c * |coord0 x - coord0 y| ≤ m * |coord0 x - coord0 y| :=
      mul_le_mul_of_nonneg_right hc_m (abs_nonneg _)
    have hstep3 : c * spatialSqDist x y ≤ (1 / 2 : ℝ) * spatialSqDist x y :=
      mul_le_mul_of_nonneg_right hc_half (spatialSqDist_nonneg x y)
    linarith
  · push Not at h0
    have h0_sq : (coord0 x - coord0 y) ^ 2 ≤ |coord0 x - coord0 y| := by
      rw [← sq_abs]
      nlinarith [abs_nonneg (coord0 x - coord0 y)]
    have hsum_ge : (coord0 x - coord0 y) ^ 2 + spatialSqDist x y ≤
        |coord0 x - coord0 y| + spatialSqDist x y := by linarith
    have hnorm_le : ‖x - y‖ - 1 ≤ |coord0 x - coord0 y| + spatialSqDist x y := by
      by_cases hn : ‖x - y‖ ≤ 1
      · linarith [abs_nonneg (coord0 x - coord0 y), spatialSqDist_nonneg x y]
      · push Not at hn
        have hle_sq : ‖x - y‖ ≤ ‖x - y‖ ^ 2 := by nlinarith
        linarith
    have hstep1 : c * (‖x - y‖ - 1) ≤ c * |coord0 x - coord0 y| + c * spatialSqDist x y := by
      nlinarith [hc_pos]
    have hstep2 : c * |coord0 x - coord0 y| ≤ m * |coord0 x - coord0 y| :=
      mul_le_mul_of_nonneg_right hc_m (abs_nonneg _)
    have hstep3 : c * spatialSqDist x y ≤ (1 / 2 : ℝ) * spatialSqDist x y :=
      mul_le_mul_of_nonneg_right hc_half (spatialSqDist_nonneg x y)
    linarith

/-- Pointwise vanishing of `massiveGaussianKernel m (x, z + a)` as `‖a‖ → ∞` along
`Bornology.cobounded Spacetime4` for `m > 0`. -/
theorem tendsto_massiveGaussianKernel_cobounded {m : ℝ} (hm : 0 < m) (x z : Spacetime4) :
    Filter.Tendsto (fun a : Spacetime4 => massiveGaussianKernel m (x, z + a))
      (Bornology.cobounded Spacetime4) (nhds 0) := by
  let c : ℝ := min m (1 / 2)
  have hc_pos : 0 < c := lt_min hm (by norm_num)
  have hnorm_diff : Filter.Tendsto (fun a : Spacetime4 => ‖x - (z + a)‖ - 1)
      (Bornology.cobounded Spacetime4) Filter.atTop := by
    rw [Filter.tendsto_atTop]
    intro B
    filter_upwards [tendsto_norm_cobounded_atTop.eventually_ge_atTop (B + 1 + ‖x - z‖)]
      with a ha
    have htri : ‖a‖ ≤ ‖x - z‖ + ‖x - (z + a)‖ := by
      calc ‖a‖ = ‖(x - z) - (x - (z + a))‖ := by
            congr 1; abel
        _ ≤ ‖x - z‖ + ‖x - (z + a)‖ := norm_sub_le _ _
    linarith
  have hexp_lim : Filter.Tendsto
      (fun a : Spacetime4 => Real.exp (-(c * (‖x - (z + a)‖ - 1))))
      (Bornology.cobounded Spacetime4) (nhds 0) :=
    Real.tendsto_exp_atBot.comp
      (Filter.tendsto_neg_atTop_atBot.comp
        ((Filter.tendsto_const_mul_atTop_of_pos hc_pos).mpr hnorm_diff))
  refine squeeze_zero
    (fun a => (massiveGaussianKernel_pos m (x, z + a)).le)
    (fun a => ?_)
    hexp_lim
  unfold massiveGaussianKernel
  apply Real.exp_le_exp.mpr
  have hlow := massiveGaussian_exponent_lower_bound hm x (z + a)
  linarith

/-- **Relative Cluster Decomposition** of `massiveGaussianForm`:
For `m > 0`, shifting only the second Schwartz test function `g` by `a ∈ ℝ⁴` sends
`S₂ f (translate a g) → 0` as `‖a‖ → ∞` along `Bornology.cobounded Spacetime4`. -/
theorem massiveGaussianForm_cluster {m : ℝ} (hm : 0 < m) (f g : SchwartzSpace4) :
    Filter.Tendsto (fun a : Spacetime4 => massiveGaussianForm hm.le f (translate a g))
      (Bornology.cobounded Spacetime4) (nhds 0) := by
  have : (Bornology.cobounded Spacetime4).IsCountablyGenerated := by
    rw [← comap_norm_atTop]
    infer_instance
  have hshift : ∀ a : Spacetime4,
      massiveGaussianForm hm.le f (translate a g) =
        ∫ p : Spacetime4 × Spacetime4,
          f p.1 * g p.2 * massiveGaussianKernel m (p.1, p.2 + a) := by
    intro a
    rw [massiveGaussianForm_apply]
    unfold massiveGaussianPairing
    rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
      (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl]
    have hadd := integral_add_right_eq_self
      (μ := (volume : Measure Spacetime4).prod (volume : Measure Spacetime4))
      (fun p : Spacetime4 × Spacetime4 =>
        f p.1 * (translate a g) p.2 * massiveGaussianKernel m p)
      (0, a)
    rw [← hadd]
    congr 1
    ext p
    have hp : p + (0, a) = (p.1, p.2 + a) := Prod.ext (add_zero p.1) rfl
    rw [hp]
    simp only [translate_apply, add_sub_cancel_right]
  simp_rw [hshift]
  have hzero : (0 : ℝ) = ∫ _ : Spacetime4 × Spacetime4, (0 : ℝ) := by simp
  rw [hzero]
  refine tendsto_integral_filter_of_dominated_convergence
    (fun p : Spacetime4 × Spacetime4 => ‖f p.1‖ * ‖g p.2‖)
    (Filter.Eventually.of_forall fun a => ?_)
    (Filter.Eventually.of_forall fun a => Filter.Eventually.of_forall fun p => ?_)
    (f.integrable.norm.mul_prod g.integrable.norm)
    (Filter.Eventually.of_forall fun p => ?_)
  · have hcont : Continuous (fun p : Spacetime4 × Spacetime4 =>
        f p.1 * g p.2 * massiveGaussianKernel m (p.1, p.2 + a)) := by
      have hK : Continuous (fun p : Spacetime4 × Spacetime4 =>
          massiveGaussianKernel m (p.1, p.2 + a)) :=
        (massiveGaussianKernel_continuous m).comp
          (continuous_fst.prodMk (continuous_snd.add continuous_const))
      exact ((f.continuous.comp continuous_fst).mul (g.continuous.comp continuous_snd)).mul hK
    exact hcont.aestronglyMeasurable
  · rw [norm_mul, norm_mul]
    calc ‖f p.1‖ * ‖g p.2‖ * ‖massiveGaussianKernel m (p.1, p.2 + a)‖
        ≤ ‖f p.1‖ * ‖g p.2‖ * 1 := by
          gcongr
          exact norm_massiveGaussianKernel_le hm.le (p.1, p.2 + a)
      _ = ‖f p.1‖ * ‖g p.2‖ := mul_one _
  · simpa only [mul_zero] using
      (tendsto_massiveGaussianKernel_cobounded hm p.1 p.2).const_mul (f p.1 * g p.2)

/-- **Dynamical Massive Schwartz 2-Point Functional (`m > 0`)**:
A genuine 4D Euclidean 2-point functional on `SchwartzSpace4` with `S₁ = 0`, exponential Euclidean
time decay at rate `m > 0`, and spatial Gaussian decay, satisfying every axiom of
`SchwartzEuclideanTwoPoint` in pure kernel. Note that `SchwartzEuclideanTwoPoint` encodes 4D
translation and time-reflection symmetry rather than full $O(4)$ rotation invariance (`OS1`), and
this factorized control is explicitly non-$O(4)$-invariant (see
`massiveGaussianSchwartzTwoPoint_not_O4_invariant`). -/
def massiveGaussianSchwartzTwoPoint (m : ℝ) (hm : 0 < m) : SchwartzEuclideanTwoPoint where
  S₁ := 0
  S₂ := massiveGaussianForm hm.le
  continuous_left := massiveGaussianForm_continuous_left hm.le
  continuous_right := massiveGaussianForm_continuous_right hm.le
  symm := massiveGaussianForm_symm hm.le
  reflection_symm := massiveGaussianForm_reflection_symm hm.le
  reflection_pos := massiveGaussianForm_reflection_pos hm.le
  translation_invariant := massiveGaussianForm_translation_invariant hm.le
  cluster f g := by
    simpa using massiveGaussianForm_cluster hm f g

@[simp] theorem massiveGaussianSchwartzTwoPoint_S₁_apply
    (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    (massiveGaussianSchwartzTwoPoint m hm).S₁ f = 0 := rfl

@[simp] theorem massiveGaussianSchwartzTwoPoint_S₂_apply
    (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    (massiveGaussianSchwartzTwoPoint m hm).S₂ f g = massiveGaussianPairing m f g := rfl

/-! ## 3. Exact Mass-Gap Semigroup Law and Strict Connected Variance -/

/-- **Exact Mass-Gap Semigroup Law** on positive-time Schwartz test functions:
Shifting `g` forward in Euclidean time by `τ ≥ 0` scales
`S₂ (timeReflect f) (timeShift τ g) = Real.exp (-m * τ) * S₂ (timeReflect f) g`. -/
theorem massiveGaussian_semigroup_law {m : ℝ} (hm : 0 < m)
    {f g : SchwartzSpace4} (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g)
    {τ : ℝ} (hτ : 0 ≤ τ) :
    (massiveGaussianSchwartzTwoPoint m hm).S₂ (timeReflect f) (timeShift τ g) =
      Real.exp (-m * τ) * (massiveGaussianSchwartzTwoPoint m hm).S₂ (timeReflect f) g := by
  simp only [massiveGaussianSchwartzTwoPoint_S₂_apply]
  unfold massiveGaussianPairing
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
    (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl]
  have hadd := integral_add_right_eq_self
    (μ := (volume : Measure Spacetime4).prod (volume : Measure Spacetime4))
    (fun p : Spacetime4 × Spacetime4 =>
      (timeReflect f) p.1 * (timeShift τ g) p.2 * massiveGaussianKernel m p)
    (0, timeDisp τ)
  rw [← hadd, ← integral_const_mul]
  congr 1
  ext p
  have hp : p + (0, timeDisp τ) = (p.1, p.2 + timeDisp τ) := Prod.ext (add_zero p.1) rfl
  rw [hp]
  simp only [timeShift_apply, add_sub_cancel_right]
  by_cases hx : 0 ≤ coord0 p.1
  · have hfx : (timeReflect f) p.1 = 0 := by
      rw [timeReflect_apply]
      exact eq_zero_of_positiveTimeSupported hf (by rw [coord0_timeReflect]; linarith)
    simp [hfx]
  by_cases hy : coord0 p.2 ≤ 0
  · have hgy : g p.2 = 0 := eq_zero_of_positiveTimeSupported hg hy
    simp [hgy]
  push Not at hx hy
  unfold massiveGaussianKernel spatialSqDist
  simp only [map_add, coord0_timeDisp, coord1_timeDisp, coord2_timeDisp, coord3_timeDisp,
    add_zero]
  rw [abs_of_neg (by linarith), abs_of_neg (by linarith)]
  have hexp :
      Real.exp (-m * -(coord0 p.1 - (coord0 p.2 + τ)) -
        1 / 2 * ((coord1 p.1 - coord1 p.2) ^ 2 + (coord2 p.1 - coord2 p.2) ^ 2 +
          (coord3 p.1 - coord3 p.2) ^ 2)) =
      Real.exp (-m * τ) *
        Real.exp (-m * -(coord0 p.1 - coord0 p.2) -
          1 / 2 * ((coord1 p.1 - coord1 p.2) ^ 2 + (coord2 p.1 - coord2 p.2) ^ 2 +
            (coord3 p.1 - coord3 p.2) ^ 2)) := by
    rw [← Real.exp_add]
    congr 1
    ring
  rw [hexp]
  ring

/-- Explicit smooth compactly supported positive-time Schwartz witness on `Spacetime4`,
reusing `PhysProof.OSSchwartz.shiftedBump 1` from `SchwartzPositiveControls.lean`. -/
def positiveTimeWitness : SchwartzSpace4 :=
  PhysProof.OSSchwartz.shiftedBump 1

theorem positiveTimeWitness_supported : PositiveTimeSupported positiveTimeWitness :=
  PhysProof.OSSchwartz.shiftedBump_supportedInPositiveTime 1

/-- Strict reflection positivity of `massiveGaussianSchwartzTwoPoint m hm` on
`positiveTimeWitness`: `0 < S₂ (timeReflect positiveTimeWitness) positiveTimeWitness`. -/
theorem massiveGaussian_positiveTimeWitness_pos {m : ℝ} (hm : 0 < m) :
    0 < (massiveGaussianSchwartzTwoPoint m hm).S₂
      (timeReflect positiveTimeWitness) positiveTimeWitness := by
  rw [massiveGaussianSchwartzTwoPoint_S₂_apply]
  unfold massiveGaussianPairing
  let d₂ : Spacetime4 := timeDisp 2
  let p₀ : Spacetime4 × Spacetime4 := (PhysProof.OSSchwartz.timeReflectConfig 1 d₂, d₂)
  have hp₀ : p₀ ∈ Function.support (fun p : Spacetime4 × Spacetime4 =>
      (timeReflect positiveTimeWitness) p.1 * positiveTimeWitness p.2 *
        massiveGaussianKernel m p) := by
    rw [Function.mem_support]
    have h1 : (timeReflect positiveTimeWitness) p₀.1 = PhysProof.OSSchwartz.unitBump 1 0 := by
      dsimp [p₀, positiveTimeWitness, d₂, timeDisp]
      rw [PhysProof.OSSchwartz.timeReflectConfig_involutive,
        PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply, sub_self]
    have h2 : positiveTimeWitness p₀.2 = PhysProof.OSSchwartz.unitBump 1 0 := by
      dsimp [p₀, positiveTimeWitness, d₂, timeDisp]
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply, sub_self]
    rw [h1, h2]
    exact mul_ne_zero
      (mul_ne_zero (PhysProof.OSSchwartz.unitBump_pos_at_zero 1).ne'
        (PhysProof.OSSchwartz.unitBump_pos_at_zero 1).ne')
      (massiveGaussianKernel_pos m p₀).ne'
  have hcont : Continuous (fun p : Spacetime4 × Spacetime4 =>
      (timeReflect positiveTimeWitness) p.1 * positiveTimeWitness p.2 *
        massiveGaussianKernel m p) :=
    (((SchwartzMap.continuous _).comp continuous_fst).mul
      ((SchwartzMap.continuous _).comp continuous_snd)).mul
      (massiveGaussianKernel_continuous m)
  have hcomp : HasCompactSupport (fun p : Spacetime4 × Spacetime4 =>
      (timeReflect positiveTimeWitness) p.1 * positiveTimeWitness p.2 *
        massiveGaussianKernel m p) := by
    let R : ℝ := 2 + ‖d₂‖
    refine HasCompactSupport.of_support_subset_isCompact
      ((isCompact_closedBall (0 : Spacetime4) R).prod (isCompact_closedBall (0 : Spacetime4) R)) ?_
    intro p hp
    rw [Function.mem_support] at hp
    have hp1 : (timeReflect positiveTimeWitness) p.1 ≠ 0 := fun h => hp (by simp [h])
    have hp2 : positiveTimeWitness p.2 ≠ 0 := fun h => hp (by simp [h])
    have hnorm1 : ‖p.1‖ ≤ R := by
      by_contra hgt
      push Not at hgt
      have hge : 2 ≤ ‖PhysProof.OSSchwartz.timeReflectConfig 1 p.1 - d₂‖ := by
        have hiso : ‖PhysProof.OSSchwartz.timeReflectConfig 1 p.1‖ = ‖p.1‖ :=
          timeReflectIsometry4.norm_map p.1
        have htri := norm_le_norm_sub_add (PhysProof.OSSchwartz.timeReflectConfig 1 p.1) d₂
        dsimp [R] at hgt
        linarith
      apply hp1
      dsimp [positiveTimeWitness, d₂, timeDisp] at hge ⊢
      rw [PhysProof.OSSchwartz.shiftedBump,
        PhysProof.OSSchwartz.blockTranslate_apply]
      exact PhysProof.OSSchwartz.unitBump_eq_zero_of_two_le_norm _ hge
    have hnorm2 : ‖p.2‖ ≤ R := by
      by_contra hgt
      push Not at hgt
      have hge : 2 ≤ ‖p.2 - d₂‖ := by
        have htri := norm_le_norm_sub_add p.2 d₂
        dsimp [R] at hgt
        linarith
      apply hp2
      dsimp [positiveTimeWitness, d₂, timeDisp] at hge ⊢
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
      exact PhysProof.OSSchwartz.unitBump_eq_zero_of_two_le_norm _ hge
    exact ⟨by simpa [Metric.mem_closedBall, dist_zero_right] using hnorm1,
      by simpa [Metric.mem_closedBall, dist_zero_right] using hnorm2⟩
  have hnonneg : ∀ p : Spacetime4 × Spacetime4,
      0 ≤ (timeReflect positiveTimeWitness) p.1 * positiveTimeWitness p.2 *
        massiveGaussianKernel m p := by
    intro p
    have hb1 : 0 ≤ (timeReflect positiveTimeWitness) p.1 := by
      dsimp [positiveTimeWitness]
      rw [PhysProof.OSSchwartz.shiftedBump,
        PhysProof.OSSchwartz.blockTranslate_apply]
      exact (default : ContDiffBump (0 : Spacetime4)).nonneg_normed _
    have hb2 : 0 ≤ positiveTimeWitness p.2 := by
      dsimp [positiveTimeWitness]
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
      exact (default : ContDiffBump (0 : Spacetime4)).nonneg_normed _
    exact mul_nonneg (mul_nonneg hb1 hb2) (massiveGaussianKernel_pos m p).le
  exact Continuous.integral_pos_of_hasCompactSupport_nonneg_ne_zero hcont hcomp hnonneg hp₀

/-- **Strict Non-Degenerate Connected Variance**:
On the explicit positive-time witness `positiveTimeWitness`,
`(T.S₁ positiveTimeWitness) ^ 2 < T.S₂ (timeReflect positiveTimeWitness) positiveTimeWitness`. -/
theorem massiveGaussian_connected_variance_pos {m : ℝ} (hm : 0 < m) :
    ((massiveGaussianSchwartzTwoPoint m hm).S₁ positiveTimeWitness) ^ 2 <
      (massiveGaussianSchwartzTwoPoint m hm).S₂
        (timeReflect positiveTimeWitness) positiveTimeWitness := by
  rw [massiveGaussianSchwartzTwoPoint_S₁_apply, sq, zero_mul]
  exact massiveGaussian_positiveTimeWitness_pos hm

/-- **Zero-Functional Connected-Variance Collapse**:
`zeroSchwartzTwoPoint` has identically zero connected variance `(S₁ f)² = S₂(θf, f)` for all `f`. -/
theorem zeroSchwartzTwoPoint_connected_variance_eq (f : SchwartzSpace4) :
    (zeroSchwartzTwoPoint.S₁ f) ^ 2 = zeroSchwartzTwoPoint.S₂ (timeReflect f) f := by
  simp

/-- **Rank-1 Product Connected-Variance Collapse**:
`integralProductSchwartzTwoPoint` has identically zero connected variance
`(S₁ f)² = S₂(θf, f)` for every test function `f : SchwartzSpace4` (its OS quotient is spanned
purely by the vacuum class). -/
theorem integralProductSchwartzTwoPoint_connected_variance_eq (f : SchwartzSpace4) :
    (integralProductSchwartzTwoPoint.S₁ f) ^ 2 =
      integralProductSchwartzTwoPoint.S₂ (timeReflect f) f := by
  change (schwartzIntegral f) ^ 2 =
    schwartzIntegral (timeReflect f) * schwartzIntegral f
  rw [schwartzIntegral_timeReflect, sq]

/-- `massiveGaussianSchwartzTwoPoint m hm` is strictly distinct from `zeroSchwartzTwoPoint`. -/
theorem massiveGaussianSchwartzTwoPoint_ne_zero {m : ℝ} (hm : 0 < m) :
    massiveGaussianSchwartzTwoPoint m hm ≠ zeroSchwartzTwoPoint := by
  intro h
  have hpos := massiveGaussian_connected_variance_pos hm
  rw [h, zeroSchwartzTwoPoint_connected_variance_eq] at hpos
  exact lt_irrefl _ hpos

/-- `massiveGaussianSchwartzTwoPoint m hm` is strictly distinct from
`integralProductSchwartzTwoPoint`. -/
theorem massiveGaussianSchwartzTwoPoint_ne_integralProduct {m : ℝ} (hm : 0 < m) :
    massiveGaussianSchwartzTwoPoint m hm ≠ integralProductSchwartzTwoPoint := by
  intro h
  have hpos := massiveGaussian_connected_variance_pos hm
  rw [h, integralProductSchwartzTwoPoint_connected_variance_eq] at hpos
  exact lt_irrefl _ hpos

/-! ## 3B. Explicit Non-$O(4)$ Euclidean Rotation Negative Controls -/

/-- Coordinate permutation swapping Euclidean time `0` and first spatial coordinate `1` on
`Fin (4 * 1)`. -/
def swap01Perm : Equiv.Perm (Fin (4 * 1)) :=
  Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))

/-- Orthogonal Euclidean rotation/reflection `(x₀, x₁, x₂, x₃) ↦ (x₁, x₀, x₂, x₃)` on
`Spacetime4 = ℝ⁴` packaged as a linear isometry equivalence (`swapTimeSpace01 ∈ O(4)`). -/
def swapTimeSpace01 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4 where
  toFun x := (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).symm
    (fun i => WithLp.equiv 2 (Fin (4 * 1) → ℝ) x (swap01Perm i))
  invFun x := (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).symm
    (fun i => WithLp.equiv 2 (Fin (4 * 1) → ℝ) x (swap01Perm i))
  left_inv x := by
    apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
    funext i
    rw [Equiv.apply_symm_apply, Equiv.apply_symm_apply]
    simp [swap01Perm]
  right_inv x := by
    apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
    funext i
    rw [Equiv.apply_symm_apply, Equiv.apply_symm_apply]
    simp [swap01Perm]
  map_add' x y := by
    apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
    funext i
    rw [Equiv.apply_symm_apply]
    change WithLp.equiv 2 (Fin (4 * 1) → ℝ) x (swap01Perm i) +
        WithLp.equiv 2 (Fin (4 * 1) → ℝ) y (swap01Perm i) =
      WithLp.equiv 2 (Fin (4 * 1) → ℝ) _ i + WithLp.equiv 2 (Fin (4 * 1) → ℝ) _ i
    rw [Equiv.apply_symm_apply, Equiv.apply_symm_apply]
  map_smul' c x := by
    apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
    funext i
    rw [Equiv.apply_symm_apply]
    change c * WithLp.equiv 2 (Fin (4 * 1) → ℝ) x (swap01Perm i) =
      c * WithLp.equiv 2 (Fin (4 * 1) → ℝ) _ i
    rw [Equiv.apply_symm_apply]
  norm_map' x := by
    rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]
    congr 1
    exact Equiv.sum_comp swap01Perm (fun i : Fin (4 * 1) => ‖x.ofLp i‖ ^ 2)

@[simp] theorem swapTimeSpace01_coord (x : Spacetime4) (i : Fin (4 * 1)) :
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) (swapTimeSpace01 x) i =
      WithLp.equiv 2 (Fin (4 * 1) → ℝ) x (swap01Perm i) :=
  congrFun (Equiv.apply_symm_apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)) _) i

@[simp] theorem swapTimeSpace01_involutive (x : Spacetime4) :
    swapTimeSpace01 (swapTimeSpace01 x) = x :=
  swapTimeSpace01.left_inv x

@[simp] theorem coord0_swapTimeSpace01 (x : Spacetime4) :
    coord0 (swapTimeSpace01 x) = coord1 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (swapTimeSpace01 x) 0 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 1
  rw [swapTimeSpace01_coord]
  rfl

@[simp] theorem coord1_swapTimeSpace01 (x : Spacetime4) :
    coord1 (swapTimeSpace01 x) = coord0 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (swapTimeSpace01 x) 1 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 0
  rw [swapTimeSpace01_coord]
  rfl

@[simp] theorem coord2_swapTimeSpace01 (x : Spacetime4) :
    coord2 (swapTimeSpace01 x) = coord2 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (swapTimeSpace01 x) 2 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 2
  rw [swapTimeSpace01_coord]
  rfl

@[simp] theorem coord3_swapTimeSpace01 (x : Spacetime4) :
    coord3 (swapTimeSpace01 x) = coord3 x := by
  change WithLp.equiv 2 (Fin (4 * 1) → ℝ) (swapTimeSpace01 x) 3 =
    WithLp.equiv 2 (Fin (4 * 1) → ℝ) x 3
  rw [swapTimeSpace01_coord]
  rfl

/-- Pullback `(pullbackSwap01 f)(x) = f(swapTimeSpace01 x)` of a 4D Schwartz test function by the
orthogonal coordinate swap `x₀ ↔ x₁`. -/
def pullbackSwap01 : SchwartzSpace4 →L[ℝ] SchwartzSpace4 :=
  PhysProof.OSSchwartz.pullback swapTimeSpace01.toContinuousLinearEquiv

@[simp] theorem pullbackSwap01_apply (f : SchwartzSpace4) (x : Spacetime4) :
    pullbackSwap01 f x = f (swapTimeSpace01 x) := rfl

/-- **Kernel-Level Non-$O(4)$ Invariance (`massiveGaussianKernel_not_O4_invariant`)**:
For every mass `m > 0`, rotating the separation `(2m + 2, 0, 0, 0)` into `(0, 2m + 2, 0, 0)` by
`swapTimeSpace01 ∈ O(4)` replaces linear exponential decay `exp(-m(2m + 2))` with super-exponential
spatial Gaussian decay `exp(-(1/2)(2m + 2)²)`, strictly changing the kernel value. -/
theorem massiveGaussianKernel_not_O4_invariant {m : ℝ} (hm : 0 < m) :
    massiveGaussianKernel m (swapTimeSpace01 (timeDisp (2 * m + 2)), swapTimeSpace01 0) ≠
      massiveGaussianKernel m (timeDisp (2 * m + 2), 0) := by
  have hlt : massiveGaussianKernel m (swapTimeSpace01 (timeDisp (2 * m + 2)), swapTimeSpace01 0) <
      massiveGaussianKernel m (timeDisp (2 * m + 2), 0) := by
    unfold massiveGaussianKernel spatialSqDist
    simp only [map_zero, coord0_swapTimeSpace01, coord1_swapTimeSpace01,
      coord2_swapTimeSpace01, coord3_swapTimeSpace01, coord0_timeDisp, coord1_timeDisp,
      coord2_timeDisp, coord3_timeDisp, sub_zero]
    rw [abs_zero, mul_zero, abs_of_pos (by linarith : 0 < 2 * m + 2)]
    exact Real.exp_strictMono (by nlinarith)
  exact hlt.ne

/-- Change-of-variables identity for `massiveGaussianPairing` under simultaneous orthogonal swap
`pullbackSwap01` on both `SchwartzSpace4` arguments. -/
theorem massiveGaussianPairing_pullbackSwap01 {m : ℝ} (hm : 0 ≤ m) (f g : SchwartzSpace4) :
    massiveGaussianPairing m (pullbackSwap01 f) (pullbackSwap01 g) =
      ∫ p : Spacetime4 × Spacetime4,
        f p.1 * g p.2 * massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2) := by
  unfold massiveGaussianPairing
  have hint_swapped : Integrable (fun p : Spacetime4 × Spacetime4 =>
      f p.1 * g p.2 * massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2)) := by
    have hcont : Continuous (fun p : Spacetime4 × Spacetime4 =>
        massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2)) :=
      (massiveGaussianKernel_continuous m).comp
        ((swapTimeSpace01.continuous.comp continuous_fst).prodMk
          (swapTimeSpace01.continuous.comp continuous_snd))
    exact (f.integrable.mul_prod g.integrable).mul_bdd (c := 1) hcont.aestronglyMeasurable
      (Filter.Eventually.of_forall fun p => norm_massiveGaussianKernel_le hm _)
  rw [show (volume : Measure (Spacetime4 × Spacetime4)) =
      (volume : Measure Spacetime4).prod (volume : Measure Spacetime4) from rfl,
    integral_prod _
      (integrable_massiveGaussianKernel_mul hm (pullbackSwap01 f) (pullbackSwap01 g)),
    integral_prod _ hint_swapped]
  simp only [pullbackSwap01_apply]
  have Dinner : ∀ x : Spacetime4,
      (∫ y : Spacetime4, f (swapTimeSpace01 x) * g (swapTimeSpace01 y) *
        massiveGaussianKernel m (x, y)) =
      ∫ y : Spacetime4, f (swapTimeSpace01 x) * g y *
        massiveGaussianKernel m (x, swapTimeSpace01 y) := by
    intro x
    have hcomp := MeasureTheory.integral_comp swapTimeSpace01
      (fun y : Spacetime4 => f (swapTimeSpace01 x) * g y *
        massiveGaussianKernel m (x, swapTimeSpace01 y))
    simpa only [Function.comp_def, swapTimeSpace01_involutive] using hcomp
  simp_rw [Dinner]
  have Douter := MeasureTheory.integral_comp swapTimeSpace01
    (fun x : Spacetime4 => ∫ y : Spacetime4, f x * g y *
      massiveGaussianKernel m (swapTimeSpace01 x, swapTimeSpace01 y))
  simpa only [Function.comp_def, swapTimeSpace01_involutive] using Douter

/-- **Strict Smeared $O(4)$ Symmetry Breaking
(`massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt`)**:
For every `m > 0`, evaluating `massiveGaussianSchwartzTwoPoint m hm` on
`f = timeReflect positiveTimeWitness` and `g = timeShift (2 * m + 16) positiveTimeWitness` yields a
strictly smaller value after simultaneous $O(4)$ coordinate swap `pullbackSwap01`. -/
theorem massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt {m : ℝ} (hm : 0 < m) :
    (massiveGaussianSchwartzTwoPoint m hm).S₂
      (pullbackSwap01 (timeReflect positiveTimeWitness))
      (pullbackSwap01 (timeShift (2 * m + 16) positiveTimeWitness)) <
    (massiveGaussianSchwartzTwoPoint m hm).S₂
      (timeReflect positiveTimeWitness)
      (timeShift (2 * m + 16) positiveTimeWitness) := by
  set L : ℝ := 2 * m + 16
  set f : SchwartzSpace4 := timeReflect positiveTimeWitness
  set g : SchwartzSpace4 := timeShift L positiveTimeWitness
  have hL : 0 ≤ L := by dsimp [L]; linarith
  have hS₂_pos : 0 < (massiveGaussianSchwartzTwoPoint m hm).S₂ f g := by
    change 0 < (massiveGaussianSchwartzTwoPoint m hm).S₂
      (timeReflect positiveTimeWitness) (timeShift L positiveTimeWitness)
    rw [massiveGaussian_semigroup_law hm positiveTimeWitness_supported
      positiveTimeWitness_supported hL]
    exact mul_pos (Real.exp_pos _) (massiveGaussian_positiveTimeWitness_pos hm)
  have hint_swapped : Integrable (fun p : Spacetime4 × Spacetime4 =>
      f p.1 * g p.2 * massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2)) := by
    have hcont : Continuous (fun p : Spacetime4 × Spacetime4 =>
        massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2)) :=
      (massiveGaussianKernel_continuous m).comp
        ((swapTimeSpace01.continuous.comp continuous_fst).prodMk
          (swapTimeSpace01.continuous.comp continuous_snd))
    exact (f.integrable.mul_prod g.integrable).mul_bdd (c := 1) hcont.aestronglyMeasurable
      (Filter.Eventually.of_forall fun p => norm_massiveGaussianKernel_le hm.le _)
  have hpt : ∀ p : Spacetime4 × Spacetime4,
      f p.1 * g p.2 * massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2) ≤
        Real.exp (-1) * (f p.1 * g p.2 * massiveGaussianKernel m p) := by
    intro p
    by_cases h1 : 2 ≤ ‖PhysProof.OSSchwartz.timeReflectConfig 1 p.1 - timeDisp 2‖
    · have hf0 : f p.1 = 0 := by
        dsimp [f, positiveTimeWitness, timeDisp] at h1 ⊢
        rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
        exact PhysProof.OSSchwartz.unitBump_eq_zero_of_two_le_norm _ h1
      simp [hf0]
    by_cases h2 : 2 ≤ ‖(p.2 - timeDisp L) - timeDisp 2‖
    · have hg0 : g p.2 = 0 := by
        dsimp [g, positiveTimeWitness, timeDisp] at h2 ⊢
        rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
        exact PhysProof.OSSchwartz.unitBump_eq_zero_of_two_le_norm _ h2
      simp [hg0]
    push Not at h1 h2
    have hf_nonneg : 0 ≤ f p.1 := by
      dsimp [f, positiveTimeWitness]
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
      exact (default : ContDiffBump (0 : Spacetime4)).nonneg_normed _
    have hg_nonneg : 0 ≤ g p.2 := by
      dsimp [g, positiveTimeWitness]
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
      exact (default : ContDiffBump (0 : Spacetime4)).nonneg_normed _
    have hc1 := norm_sq_eq_coords (PhysProof.OSSchwartz.timeReflectConfig 1 p.1 - timeDisp 2)
    simp only [map_sub, coord0_timeReflect, coord1_timeReflect, coord2_timeReflect,
      coord3_timeReflect, coord0_timeDisp, coord1_timeDisp, coord2_timeDisp, coord3_timeDisp,
      sub_zero] at hc1
    have hnorm1_sq :
        ‖PhysProof.OSSchwartz.timeReflectConfig 1 p.1 - timeDisp 2‖ ^ 2 < 4 := by
      nlinarith [norm_nonneg (PhysProof.OSSchwartz.timeReflectConfig 1 p.1 - timeDisp 2)]
    have hx0_sq : (-coord0 p.1 - 2) ^ 2 < 4 := by
      nlinarith [sq_nonneg (coord1 p.1), sq_nonneg (coord2 p.1), sq_nonneg (coord3 p.1)]
    have hx1_sq : (coord1 p.1) ^ 2 < 4 := by
      nlinarith [sq_nonneg (-coord0 p.1 - 2), sq_nonneg (coord2 p.1), sq_nonneg (coord3 p.1)]
    have hx0_lo : -4 ≤ coord0 p.1 := by nlinarith
    have hx0_hi : coord0 p.1 ≤ 0 := by nlinarith
    have hx1_lo : -2 ≤ coord1 p.1 := by nlinarith
    have hx1_hi : coord1 p.1 ≤ 2 := by nlinarith
    have hc2 := norm_sq_eq_coords ((p.2 - timeDisp L) - timeDisp 2)
    simp only [map_sub, coord0_timeDisp, coord1_timeDisp, coord2_timeDisp, coord3_timeDisp,
      sub_zero] at hc2
    have hnorm2_sq : ‖(p.2 - timeDisp L) - timeDisp 2‖ ^ 2 < 4 := by
      nlinarith [norm_nonneg ((p.2 - timeDisp L) - timeDisp 2)]
    have hy0_sq : (coord0 p.2 - L - 2) ^ 2 < 4 := by
      nlinarith [sq_nonneg (coord1 p.2), sq_nonneg (coord2 p.2), sq_nonneg (coord3 p.2)]
    have hy1_sq : (coord1 p.2) ^ 2 < 4 := by
      nlinarith [sq_nonneg (coord0 p.2 - L - 2), sq_nonneg (coord2 p.2), sq_nonneg (coord3 p.2)]
    have hy0_lo : L ≤ coord0 p.2 := by nlinarith
    have hy0_hi : coord0 p.2 ≤ L + 4 := by nlinarith
    have hy1_lo : -2 ≤ coord1 p.2 := by nlinarith
    have hy1_hi : coord1 p.2 ≤ 2 := by nlinarith
    have hK_le : massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2) ≤
        Real.exp (-1) * massiveGaussianKernel m p := by
      unfold massiveGaussianKernel spatialSqDist
      simp only [coord0_swapTimeSpace01, coord1_swapTimeSpace01, coord2_swapTimeSpace01,
        coord3_swapTimeSpace01, ← Real.exp_add]
      apply Real.exp_le_exp.mpr
      have habs0 : |coord0 p.1 - coord0 p.2| = coord0 p.2 - coord0 p.1 := by
        rw [abs_of_neg (by dsimp [L] at hy0_lo; linarith)]
        ring
      have habs1_nonneg : 0 ≤ |coord1 p.1 - coord1 p.2| := abs_nonneg _
      have hdiff1_sq : (coord1 p.1 - coord1 p.2) ^ 2 ≤ 16 := by nlinarith
      have hdiff0_sq : (2 * m + 16) ^ 2 ≤ (coord0 p.1 - coord0 p.2) ^ 2 := by
        have hgap : 2 * m + 16 ≤ coord0 p.2 - coord0 p.1 := by dsimp [L] at hy0_lo; linarith
        nlinarith
      rw [habs0]
      dsimp [L] at hy0_hi
      nlinarith
    calc f p.1 * g p.2 * massiveGaussianKernel m (swapTimeSpace01 p.1, swapTimeSpace01 p.2)
        ≤ f p.1 * g p.2 * (Real.exp (-1) * massiveGaussianKernel m p) :=
          mul_le_mul_of_nonneg_left hK_le (mul_nonneg hf_nonneg hg_nonneg)
      _ = Real.exp (-1) * (f p.1 * g p.2 * massiveGaussianKernel m p) := by ring
  have hint_le : (massiveGaussianSchwartzTwoPoint m hm).S₂ (pullbackSwap01 f) (pullbackSwap01 g) ≤
      Real.exp (-1) * (massiveGaussianSchwartzTwoPoint m hm).S₂ f g := by
    simp only [massiveGaussianSchwartzTwoPoint_S₂_apply]
    rw [massiveGaussianPairing_pullbackSwap01 hm.le f g]
    unfold massiveGaussianPairing
    rw [← integral_const_mul]
    exact integral_mono hint_swapped
      ((integrable_massiveGaussianKernel_mul hm.le f g).const_mul (Real.exp (-1))) hpt
  have hexp_lt : Real.exp (-1) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
  calc (massiveGaussianSchwartzTwoPoint m hm).S₂ (pullbackSwap01 f) (pullbackSwap01 g)
      ≤ Real.exp (-1) * (massiveGaussianSchwartzTwoPoint m hm).S₂ f g := hint_le
    _ < 1 * (massiveGaussianSchwartzTwoPoint m hm).S₂ f g :=
        mul_lt_mul_of_pos_right hexp_lt hS₂_pos
    _ = (massiveGaussianSchwartzTwoPoint m hm).S₂ f g := one_mul _

/-- **Smeared Schwartz-Functional Non-$O(4)$ Invariance
(`massiveGaussianSchwartzTwoPoint_not_O4_invariant`)**:
For every mass `m > 0`, there exist Schwartz test functions `f, g : SchwartzSpace4` such that
`massiveGaussianSchwartzTwoPoint m hm` is not invariant under the $O(4)$ coordinate swap
`pullbackSwap01` (`x₀ ↔ x₁`). -/
theorem massiveGaussianSchwartzTwoPoint_not_O4_invariant {m : ℝ} (hm : 0 < m) :
    ∃ f g : SchwartzSpace4,
      (massiveGaussianSchwartzTwoPoint m hm).S₂ (pullbackSwap01 f) (pullbackSwap01 g) ≠
        (massiveGaussianSchwartzTwoPoint m hm).S₂ f g :=
  ⟨timeReflect positiveTimeWitness, timeShift (2 * m + 16) positiveTimeWitness,
    (massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt hm).ne⟩

/-! ## 4. Repaired Schwartz OS Reconstruction Specification and Pure-Kernel Guards -/

/-- **Non-Vacuous Schwartz OS Mass-Gap Hypotheses (`SchwartzOSMassGapHypotheses`)**:
The hypothesis bundle for OS-to-Wightman reconstruction with mass gap `m` over
`SchwartzEuclideanTwoPoint`:
1. `mass_pos`: strict positivity of the mass gap `0 < m`;
2. `connected_variance_pos`: existence of a positive-time Schwartz test function `f` with
   strictly positive connected OS variance `(T.S₁ f) ^ 2 < T.S₂ (timeReflect f) f`
   (ensuring genuine 1-particle states orthogonal to the vacuum);
3. `connected_semigroup_decay`: exponential Euclidean time-shift decay at rate `m` of the
   connected reflection-positive form on positive-time test functions for all `τ ≥ 0`. -/
structure SchwartzOSMassGapHypotheses (T : SchwartzEuclideanTwoPoint) (m : ℝ) : Prop where
  /-- Strict positivity of the mass gap `m > 0`. -/
  mass_pos : 0 < m
  /-- Non-degenerate connected variance on at least one positive-time Schwartz test function. -/
  connected_variance_pos :
    ∃ f : SchwartzSpace4, PositiveTimeSupported f ∧ (T.S₁ f) ^ 2 < T.S₂ (timeReflect f) f
  /-- Exponential Euclidean time-shift decay of the connected 2-point function on positive-time
  Schwartz test functions at rate `m`. -/
  connected_semigroup_decay :
    ∀ f : SchwartzSpace4, PositiveTimeSupported f → ∀ τ : ℝ, 0 ≤ τ →
      T.S₂ (timeReflect f) (timeShift τ f) - T.S₁ (timeReflect f) * T.S₁ (timeShift τ f) ≤
        Real.exp (-m * τ) * (T.S₂ (timeReflect f) f - (T.S₁ f) ^ 2)

/-- **Two-Point and 1-Point Tie (`SchwartzTwoPointTie`)** between a `SchwartzEuclideanTwoPoint`
input `T` and a reconstructed `WightmanTheory FI H`:
1. Vacuum 1-point expectation tie: `⟨Ω, R f⟩ = T.S₁ f` for positive-time `f`;
2. OS Gram 2-point tie: `⟨R f, R g⟩ = T.S₂ (θf) g` for positive-time `f, g`;
3. Hamiltonian heat-semigroup tie: `⟨R f, e^{-τ H} R g⟩ = T.S₂ (θf) (timeShift τ g)` for `τ ≥ 0`;
4. Non-zero vacuum-orthogonal 1-particle excitation: `∃ f` supported in positive time with
   `R f - ⟨Ω, R f⟩ • Ω ≠ 0`. -/
def SchwartzTwoPointTie {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : SchwartzEuclideanTwoPoint) (qft : PhysProof.WightmanTheory FI H) : Prop :=
  ∃ R : SchwartzSpace4 → H,
    (∀ f : SchwartzSpace4, PositiveTimeSupported f →
      @inner ℂ H _ qft.vacuum (R f) = ((T.S₁ f : ℝ) : ℂ)) ∧
    (∀ f g : SchwartzSpace4, PositiveTimeSupported f → PositiveTimeSupported g →
      @inner ℂ H _ (R f) (R g) = ((T.S₂ (timeReflect f) g : ℝ) : ℂ)) ∧
    (∀ (τ : ℝ), 0 ≤ τ →
      ∀ f g : SchwartzSpace4, PositiveTimeSupported f → PositiveTimeSupported g →
        PhysProof.BorelPVM.offDiagIntegralB qft.spectralMeasureH.pvm
          (fun lam => ((Real.exp (-(τ * lam)) : ℝ) : ℂ)) (R f) (R g) =
          ((T.S₂ (timeReflect f) (timeShift τ g) : ℝ) : ℂ)) ∧
    (∃ f : SchwartzSpace4, PositiveTimeSupported f ∧
      R f - (@inner ℂ H _ qft.vacuum (R f)) • qft.vacuum ≠ 0)

/-- **Repaired OS-to-Wightman Mass-Gap Reconstruction Specification
(`SchwartzOSReconstructionWithMassGapSpec`)**:
For every `T : SchwartzEuclideanTwoPoint` and `m : ℝ` satisfying `SchwartzOSMassGapHypotheses T m`
(which explicitly requires `0 < m`, `∃ f, PositiveTimeSupported f ∧ (T.S₁ f) ^ 2 < T.S₂ (θf) f`,
and connected Euclidean time-shift decay at rate `m`), there exists a complete complex Hilbert
space `H` and a non-trivial `qft : WightmanTheory FI H` with spectral mass gap `m` realizing `T`
via `SchwartzTwoPointTie T qft`. -/
def SchwartzOSReconstructionWithMassGapSpec
    (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI] : Prop :=
  ∀ (T : SchwartzEuclideanTwoPoint) (m : ℝ),
    SchwartzOSMassGapHypotheses T m →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
        (_ : CompleteSpace H) (qft : PhysProof.WightmanTheory FI H),
        qft.isNontrivial ∧ qft.hasMassGap m ∧ SchwartzTwoPointTie T qft

/-- **Hilbert-Space Connected-Variance Identity**:
Whenever a unit vector `Ω` (`‖Ω‖ = 1`) and map `R : SchwartzSpace4 → H` satisfy
`⟨Ω, R f⟩ = T.S₁ f` and `⟨R f, R f⟩ = T.S₂ (timeReflect f) f`, the squared norm of the
vacuum-orthogonal component `R f - ⟨Ω, R f⟩ • Ω` equals the connected variance
`T.S₂ (timeReflect f) f - (T.S₁ f) ^ 2`. -/
theorem vacuum_perp_norm_sq_eq_connected_variance
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    {Ω : H} (hΩ : ‖Ω‖ = 1) {R : SchwartzSpace4 → H}
    {T : SchwartzEuclideanTwoPoint} {f : SchwartzSpace4}
    (h1 : @inner ℂ H _ Ω (R f) = ((T.S₁ f : ℝ) : ℂ))
    (h2 : @inner ℂ H _ (R f) (R f) = ((T.S₂ (timeReflect f) f : ℝ) : ℂ)) :
    ‖R f - (@inner ℂ H _ Ω (R f)) • Ω‖ ^ 2 = T.S₂ (timeReflect f) f - (T.S₁ f) ^ 2 := by
  let c : ℝ := T.S₁ f
  have hc : @inner ℂ H _ Ω (R f) = (c : ℂ) := h1
  have hc_symm : @inner ℂ H _ (R f) Ω = (c : ℂ) := by
    rw [← inner_conj_symm, hc, Complex.conj_ofReal]
  have hΩ_inner : @inner ℂ H _ Ω Ω = 1 := by
    rw [inner_self_eq_norm_sq_to_K, hΩ]
    norm_num
  have hinner :
      @inner ℂ H _ (R f - (c : ℂ) • Ω) (R f - (c : ℂ) • Ω) =
        ((T.S₂ (timeReflect f) f - c ^ 2 : ℝ) : ℂ) := by
    rw [inner_sub_left, inner_sub_right, inner_sub_right,
      inner_smul_left, inner_smul_right, inner_smul_left, inner_smul_right,
      h2, hc, hc_symm, hΩ_inner, Complex.conj_ofReal]
    push_cast
    ring
  rw [hc, @norm_sq_eq_re_inner ℂ H, hinner]
  exact Complex.ofReal_re (T.S₂ (timeReflect f) f - (T.S₁ f) ^ 2)

/-- **Satisfiability on the Dynamical Massive Control**:
For every `m > 0`, `massiveGaussianSchwartzTwoPoint m hm` satisfies
`SchwartzOSMassGapHypotheses` in pure kernel. -/
theorem massiveGaussian_satisfies_massGapHypotheses {m : ℝ} (hm : 0 < m) :
    SchwartzOSMassGapHypotheses (massiveGaussianSchwartzTwoPoint m hm) m where
  mass_pos := hm
  connected_variance_pos :=
    ⟨positiveTimeWitness, positiveTimeWitness_supported,
      massiveGaussian_connected_variance_pos hm⟩
  connected_semigroup_decay f hf τ hτ := by
    simp only [massiveGaussianSchwartzTwoPoint_S₁_apply, mul_zero, sq, sub_zero]
    exact le_of_eq (massiveGaussian_semigroup_law hm hf hf hτ)

/-- **Joint Satisfiability Theorem**:
For every `m > 0`, the hypotheses `SchwartzOSMassGapHypotheses · m` of
`SchwartzOSReconstructionWithMassGapSpec` are jointly satisfiable in pure kernel. -/
theorem schwartzOSMassGapHypotheses_satisfiable {m : ℝ} (hm : 0 < m) :
    ∃ T : SchwartzEuclideanTwoPoint, SchwartzOSMassGapHypotheses T m :=
  ⟨massiveGaussianSchwartzTwoPoint m hm, massiveGaussian_satisfies_massGapHypotheses hm⟩

/-- **Exclusion of `zeroSchwartzTwoPoint` from `SchwartzOSMassGapHypotheses`**. -/
theorem not_schwartzOSMassGapHypotheses_zero (m : ℝ) :
    ¬ SchwartzOSMassGapHypotheses zeroSchwartzTwoPoint m := by
  rintro ⟨_, ⟨f, _, hlt⟩, _⟩
  rw [zeroSchwartzTwoPoint_connected_variance_eq] at hlt
  exact lt_irrefl _ hlt

/-- **Exclusion of `integralProductSchwartzTwoPoint` from `SchwartzOSMassGapHypotheses`**. -/
theorem not_schwartzOSMassGapHypotheses_integralProduct (m : ℝ) :
    ¬ SchwartzOSMassGapHypotheses integralProductSchwartzTwoPoint m := by
  rintro ⟨_, ⟨f, _, hlt⟩, _⟩
  rw [integralProductSchwartzTwoPoint_connected_variance_eq] at hlt
  exact lt_irrefl _ hlt

/-- **Exclusion of `zeroSchwartzTwoPoint` from `SchwartzTwoPointTie`**:
No `WightmanTheory` can satisfy `SchwartzTwoPointTie zeroSchwartzTwoPoint qft`. -/
theorem not_schwartzTwoPointTie_zero
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : PhysProof.WightmanTheory FI H) :
    ¬ SchwartzTwoPointTie zeroSchwartzTwoPoint qft := by
  rintro ⟨R, h1, h2, _, ⟨f, hf, hne⟩⟩
  have hsq := vacuum_perp_norm_sq_eq_connected_variance qft.vacuum_norm (h1 f hf) (h2 f f hf hf)
  rw [← zeroSchwartzTwoPoint_connected_variance_eq f, sub_self] at hsq
  exact hne (norm_eq_zero.mp (sq_eq_zero_iff.mp hsq))

/-- **Exclusion of `integralProductSchwartzTwoPoint` from `SchwartzTwoPointTie`**:
No `WightmanTheory` can satisfy `SchwartzTwoPointTie integralProductSchwartzTwoPoint qft`. -/
theorem not_schwartzTwoPointTie_integralProduct
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : PhysProof.WightmanTheory FI H) :
    ¬ SchwartzTwoPointTie integralProductSchwartzTwoPoint qft := by
  rintro ⟨R, h1, h2, _, ⟨f, hf, hne⟩⟩
  have hsq := vacuum_perp_norm_sq_eq_connected_variance qft.vacuum_norm (h1 f hf) (h2 f f hf hf)
  rw [← integralProductSchwartzTwoPoint_connected_variance_eq f, sub_self] at hsq
  exact hne (norm_eq_zero.mp (sq_eq_zero_iff.mp hsq))

/-! ## 5. Inline Verification, Concrete Instantiations, and Pure-Kernel Guards -/

#check @massiveGaussianSchwartzTwoPoint
#check @massiveGaussian_semigroup_law
#check @massiveGaussian_connected_variance_pos
#check @zeroSchwartzTwoPoint_connected_variance_eq
#check @integralProductSchwartzTwoPoint_connected_variance_eq
#check @SchwartzOSMassGapHypotheses
#check @SchwartzTwoPointTie
#check @SchwartzOSReconstructionWithMassGapSpec
#check @vacuum_perp_norm_sq_eq_connected_variance
#check @massiveGaussian_satisfies_massGapHypotheses
#check @schwartzOSMassGapHypotheses_satisfiable
#check @not_schwartzOSMassGapHypotheses_zero
#check @not_schwartzOSMassGapHypotheses_integralProduct
#check @not_schwartzTwoPointTie_zero
#check @not_schwartzTwoPointTie_integralProduct
#check @swapTimeSpace01
#check @pullbackSwap01
#check @massiveGaussianKernel_not_O4_invariant
#check @massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt
#check @massiveGaussianSchwartzTwoPoint_not_O4_invariant

example : SchwartzOSMassGapHypotheses (massiveGaussianSchwartzTwoPoint 1 one_pos) 1 :=
  massiveGaussian_satisfies_massGapHypotheses one_pos

example : ∃ T : SchwartzEuclideanTwoPoint, SchwartzOSMassGapHypotheses T 1 :=
  schwartzOSMassGapHypotheses_satisfiable one_pos

example : ¬ SchwartzOSMassGapHypotheses zeroSchwartzTwoPoint 1 :=
  not_schwartzOSMassGapHypotheses_zero 1

example : ¬ SchwartzOSMassGapHypotheses integralProductSchwartzTwoPoint 1 :=
  not_schwartzOSMassGapHypotheses_integralProduct 1

example :
    massiveGaussianKernel 1 (swapTimeSpace01 (timeDisp 4), swapTimeSpace01 0) ≠
      massiveGaussianKernel 1 (timeDisp 4, 0) := by
  have h := massiveGaussianKernel_not_O4_invariant one_pos
  norm_num at h
  exact h

example :
    ∃ f g : SchwartzSpace4,
      (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂ (pullbackSwap01 f) (pullbackSwap01 g) ≠
        (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂ f g :=
  massiveGaussianSchwartzTwoPoint_not_O4_invariant one_pos

example :
    (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂
      (timeReflect positiveTimeWitness) (timeShift 2 positiveTimeWitness) =
    Real.exp (-1 * 2) *
      (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂
        (timeReflect positiveTimeWitness) positiveTimeWitness :=
  massiveGaussian_semigroup_law one_pos positiveTimeWitness_supported
    positiveTimeWitness_supported (by norm_num)

assert_no_sorry massiveGaussianSchwartzTwoPoint
assert_no_sorry massiveGaussian_semigroup_law
assert_no_sorry massiveGaussian_connected_variance_pos
assert_no_sorry zeroSchwartzTwoPoint_connected_variance_eq
assert_no_sorry integralProductSchwartzTwoPoint_connected_variance_eq
assert_no_sorry massiveGaussianSchwartzTwoPoint_ne_zero
assert_no_sorry massiveGaussianSchwartzTwoPoint_ne_integralProduct
assert_no_sorry SchwartzOSMassGapHypotheses
assert_no_sorry SchwartzTwoPointTie
assert_no_sorry SchwartzOSReconstructionWithMassGapSpec
assert_no_sorry vacuum_perp_norm_sq_eq_connected_variance
assert_no_sorry massiveGaussian_satisfies_massGapHypotheses
assert_no_sorry schwartzOSMassGapHypotheses_satisfiable
assert_no_sorry not_schwartzOSMassGapHypotheses_zero
assert_no_sorry not_schwartzOSMassGapHypotheses_integralProduct
assert_no_sorry not_schwartzTwoPointTie_zero
assert_no_sorry not_schwartzTwoPointTie_integralProduct
assert_no_sorry swapTimeSpace01
assert_no_sorry pullbackSwap01
assert_no_sorry massiveGaussianKernel_not_O4_invariant
assert_no_sorry massiveGaussianPairing_pullbackSwap01
assert_no_sorry massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt
assert_no_sorry massiveGaussianSchwartzTwoPoint_not_O4_invariant

assert_pure_kernel coord0
assert_pure_kernel coord1
assert_pure_kernel coord2
assert_pure_kernel coord3
assert_pure_kernel norm_sq_eq_coords
assert_pure_kernel timeDisp
assert_pure_kernel timeShift
assert_pure_kernel PositiveTimeSupported.timeShift
assert_pure_kernel integral_exp_neg_sq_mul
assert_pure_kernel integral_spatialPacket_mul
assert_pure_kernel massiveGaussianKernel
assert_pure_kernel massiveGaussianForm
assert_pure_kernel massiveGaussianForm_continuous_left
assert_pure_kernel massiveGaussianForm_continuous_right
assert_pure_kernel massiveGaussianForm_symm
assert_pure_kernel massiveGaussianForm_reflection_symm
assert_pure_kernel massiveGaussianForm_reflection_pos
assert_pure_kernel massiveGaussianForm_translation_invariant
assert_pure_kernel massiveGaussianForm_cluster
assert_pure_kernel massiveGaussianSchwartzTwoPoint
assert_pure_kernel massiveGaussian_semigroup_law
assert_pure_kernel positiveTimeWitness
assert_pure_kernel positiveTimeWitness_supported
assert_pure_kernel massiveGaussian_positiveTimeWitness_pos
assert_pure_kernel massiveGaussian_connected_variance_pos
assert_pure_kernel zeroSchwartzTwoPoint_connected_variance_eq
assert_pure_kernel integralProductSchwartzTwoPoint_connected_variance_eq
assert_pure_kernel massiveGaussianSchwartzTwoPoint_ne_zero
assert_pure_kernel massiveGaussianSchwartzTwoPoint_ne_integralProduct
assert_pure_kernel SchwartzOSMassGapHypotheses
assert_pure_kernel SchwartzTwoPointTie
assert_pure_kernel SchwartzOSReconstructionWithMassGapSpec
assert_pure_kernel vacuum_perp_norm_sq_eq_connected_variance
assert_pure_kernel massiveGaussian_satisfies_massGapHypotheses
assert_pure_kernel schwartzOSMassGapHypotheses_satisfiable
assert_pure_kernel not_schwartzOSMassGapHypotheses_zero
assert_pure_kernel not_schwartzOSMassGapHypotheses_integralProduct
assert_pure_kernel not_schwartzTwoPointTie_zero
assert_pure_kernel not_schwartzTwoPointTie_integralProduct
assert_pure_kernel swapTimeSpace01
assert_pure_kernel pullbackSwap01
assert_pure_kernel massiveGaussianKernel_not_O4_invariant
assert_pure_kernel massiveGaussianPairing_pullbackSwap01
assert_pure_kernel massiveGaussianSchwartzTwoPoint_pullbackSwap01_lt
assert_pure_kernel massiveGaussianSchwartzTwoPoint_not_O4_invariant

end PhysProof.Physics.QFT.Axioms
