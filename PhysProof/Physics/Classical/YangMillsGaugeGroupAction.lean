/- @dashboard
id: ym_gauge_group_action
label: Unitary Gauge Transformations: Group Action, u(n), Yang-Mills Equations and Matter
domain: particle_physics
phase: 2
difficulty: medium
blocks:
blockedBy: ym_matrix_gauge_covariance
desc: For the unitary gauge transformation A' = g A g^dagger - (dg) g^dagger of a flat-space GaugeField, transforming by g1 and then g2 equals transforming by g2 g1 (only g1 unitary is used), the constant gauge 1 acts as the identity, g^dagger undoes g, -g acts like g, anti-Hermitian (u(n)) fields stay anti-Hermitian, an analytic unitary-valued g maps solutions of the in-tree Yang-Mills equation sum_mu D_mu F_{mu nu} = 0 to solutions and back, and a fundamental matter field psi with D_mu psi = d_mu psi + A_mu psi transforms as D_{A'}(g psi) = g D_A psi. Kernel-checked controls show that the order of composition matters, that unitarity of g1 is needed for the group law and of g for the inverse law, that pure gauges are nonzero solutions, and that the constant su(2) field of the covariance module is not a solution.
relevance: The covariance module proved F' = g F g^dagger but left out the group-action law, preservation of u(n), the Yang-Mills equations and matter fields. This module adds them for the same GaugeField, fieldStrength, covariantDerivative and isYangMillsSolution definitions; until now isYangMillsSolution had no theorem in the tree.
diffRationale: One product rule, the identity g g^dagger = 1 and its derivative, the field-strength covariance law from the covariance module, a finite sum conjugated by an invertible g, and the product rule for a continuous bilinear map (Matrix.mulVec).
ref: C. N. Yang, R. L. Mills, Phys. Rev. 96, 191 (1954); M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory (1995), Sec. 15.1-15.2
links:
  - Yang-Mills theory (Wikipedia) | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wiki
  - Gauge covariant derivative (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_covariant_derivative | wiki
  - Yang & Mills 1954 | https://doi.org/10.1103/PhysRev.96.191 | paper
-/

/- PLAIN
A gauge transformation re-labels the internal directions of a field differently at every point, by a unitary matrix g(x). This file proves four things about those re-labellings. Doing one re-labelling and then another is the same as doing their product once, so the re-labellings form a group acting on fields, and undoing one gives back the field you started with. Fields that live in the Lie algebra u(n) (anti-Hermitian matrices) stay there. A field that solves the Yang-Mills equations still solves them after any smooth re-labelling, and only then. Matter fields that carry the defining (vector) representation, like a quark's colour vector, are rotated along with the field and their covariant derivative is rotated the same way. Explicit counterexamples show that the order of re-labellings matters, that the laws fail for non-unitary g, and that the test field of the earlier module is not a Yang-Mills solution.
confidence: 80
breaks: The picture hides that g must be analytic (the in-tree GaugeField asks for ContDiff of order omega), that space is flat R^4 in one global frame, and that the in-tree Yang-Mills equation sums the index mu without a Minkowski metric. Preservation of su(n) (tracelessness) for SU(n)-valued g is not proved here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="30" width="18" height="18" rx="2" stroke="var(--text2)"/>
  <rect x="54" y="30" width="18" height="18" rx="2" stroke="var(--text2)"/>
  <path d="M26 36 Q40 22 54 36" stroke="var(--green)"/>
  <polyline points="50 31.5 54 36 48.5 37" stroke="var(--green)"/>
  <path d="M26 44 Q40 58 54 44" stroke="var(--text2)"/>
  <polyline points="50 48.5 54 44 48.5 43" stroke="var(--text2)"/>
  <text x="40" y="20" font-size="7" text-anchor="middle" fill="currentColor" stroke="none">g₂ ∘ g₁</text>
  <text x="40" y="66" font-size="7" text-anchor="middle" fill="currentColor" stroke="none">g₂ g₁</text>
</svg>
-/

/- REFERENCES
PAPER: C. N. Yang, R. L. Mills, "Conservation of Isotopic Spin and Isotopic Gauge Invariance", Phys. Rev. 96, 191-195 (1954)
  url: https://doi.org/10.1103/PhysRev.96.191
  doi: 10.1103/PhysRev.96.191
  note: The gauge transformation of the isotopic gauge field and the covariant transformation of the field equations; here written with D = d + A, A' = g A g^dagger - (dg) g^dagger.

TEXTBOOK: M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory, Addison-Wesley (1995), Sec. 15.1-15.2
  url: https://doi.org/10.1201/9780429503559
  doi: 10.1201/9780429503559
  note: Non-abelian gauge transformations of the connection and of fundamental matter fields, psi -> V psi with D psi -> V D psi; physics conventions with a coupling and factors of i differ from the anti-Hermitian D = d + A convention used here.
-/

import PhysProof.Physics.Classical.YangMillsMatrixGaugeCovariance
import Mathlib.Analysis.Calculus.FDeriv.Bilinear
import Mathlib.Analysis.Calculus.FDeriv.Star
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.Topology.Algebra.Module.FiniteDimension
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Unitary gauge transformations: group action, `u(n)`, the Yang–Mills equations and matter

One-line answer: for the unitary gauge transformation
`A' = g A g† − (∂g) g†` of `YangMillsMatrixGaugeCovariance.lean`, transforming by `g₁` and
then by `g₂` is transforming by `x ↦ g₂ x * g₁ x`; anti-Hermitian fields stay
anti-Hermitian; an analytic unitary-valued `g` maps solutions of the in-tree Yang–Mills
equation to solutions and back; and fundamental matter transforms as
`D_{A'}(g ψ) = g (D_A ψ)`.

The objects are the in-tree ones: `GaugeField`, `fieldStrength`, `covariantDerivative` and
`isYangMillsSolution` from `YangMillsClassical.lean`, with the commutator bracket
`ringBracket` and the transformation `unitaryGaugeTransform` / `matrixGaugeTransform` from
`YangMillsMatrixGaugeCovariance.lean`. Convention `D = ∂ + A`.

## Main results

All kernel-checked; every declaration is guarded by `assert_pure_kernel` (axioms
`propext`, `Classical.choice`, `Quot.sound` at most).

1. **Group action.** `unitaryGaugeTransform_mul`: for analytic `g₁ g₂` with `g₁(x)` unitary
   for every `x`, transforming by `g₁` then by `g₂` equals transforming by
   `x ↦ g₂ x * g₁ x`. Only `g₁ g₁† = 1` is used; `g₂` may be any analytic function.
   `unitaryGaugeTransform_one`: the constant gauge `1` acts as the identity.
   `unitaryGaugeTransform_star_comp` / `unitaryGaugeTransform_comp_star`: `g†` undoes `g`,
   in both orders, for unitary-valued `g`. `unitaryGaugeTransform_neg`: `−g` acts like `g`
   (no hypothesis on `g`), so the action factors through `g ↦ ±g`.
2. **`u(n)` is preserved.** `unitaryGaugeTransform_skewAdjoint`: if `A_μ(x)† = −A_μ(x)`
   for every `x, μ` and `g` is unitary-valued, the same holds for `A'`. Matrix form:
   `matrixGaugeTransform_skewAdjoint`.
3. **Yang–Mills equations.** `isYangMillsSolution_unitaryGaugeTransform_iff` and
   `isYangMillsSolution_matrixGaugeTransform_iff`: for analytic unitary-valued `g`,
   `A'` solves `∑_μ D_μ F_{μν} = 0` (the in-tree `isYangMillsSolution`) iff `A` does. The
   pointwise identity behind it, `yangMillsCurrent_unitaryGaugeTransform`, is
   `∑_μ D_{A'} F'_{μν}(x) = g(x) (∑_μ D_A F_{μν}(x)) g(x)†`.
4. **Matter.** `repCovariantDerivative_gauge`: for any continuous bilinear
   `ρ : 𝔸 →L[ℝ] V →L[ℝ] V` with `ρ (a * b) v = ρ a (ρ b v)` and `ψ` differentiable at `x`,
   `D_{A'} (ρ(g) ψ)(x)_μ = ρ(g(x)) (D_A ψ)(x)_μ` where `D_A ψ = ∂ψ + ρ(A) ψ`.
   `fundamentalCovariantDerivative_gauge`: the case `ρ = Matrix.mulVec` on `Fin n → ℂ`,
   i.e. `D_{A'} (g ψ) = g (D_A ψ)` for `U(n)` gauges and `ℂⁿ`-valued matter.

## Controls (kernel-checked)

* `gauge_order_matters`: for the constant `SU(2)` gauges `g₁ = iσ_x` and
  `g₂ = rz = diag(3/5 + 4i/5, 3/5 − 4i/5)`, transforming `su2Field` by `g₁` then `g₂`
  differs from transforming by `g₁ g₂` (the `A_1` components differ in entry `(0,1)`:
  `−24/25 − 7i/25` against `24/25 − 7i/25`, `gauge_order_values`).
  **Premise correction.** The assignment proposed the gauges `iσ_x` and `iσ_z` for this
  control. That control cannot work: `iσ_z iσ_x = −(iσ_x iσ_z)`, and `−g` acts like `g`
  (`unitaryGaugeTransform_neg`), so both orders give the same field for every `A`
  (`isx_isz_orders_agree`). Every `SU(2)` matrix with Gaussian-integer entries is one of
  `±1, ±iσ_x, ±iσ_y, ±iσ_z`, whose conjugation actions commute, hence the rational
  rotation `rz`.
* `mul_fails_without_unitarity`: with the non-unitary `g₁ = 2·1` and the `x`-dependent
  `g₂ = rotFrame`, the group law fails at `A = 0`: entry `(0,0)` of the `μ = 0`
  component at `x = 0` is `−i` for the two-step transform and `−4i` for the one-step one.
* `inverse_fails_without_unitarity`: for `g = 2·1` (with `g† = g`), transforming `su2Field`
  by `g` then `g†` multiplies it by `16`, so the inverse law needs unitarity.
* `pureGauge_fieldStrength`, `pureGauge_isYangMillsSolution`: the pure gauge
  `−(∂g) g†` has zero field strength and solves the Yang–Mills equation, for every analytic
  unitary-valued `g`; `pureGauge_rotFrame_ne_zero` shows that at the `x`-dependent
  `rotFrame` it is a nonzero field.
* `su2Field_not_isYangMillsSolution`: the constant `su(2)` field `A_0 = iσ_z`, `A_1 = iσ_x`
  of the covariance module is not a solution (`∑_μ D_μ F_{μ1} = −4 iσ_x`,
  `su2Field_yangMillsCurrent`), so the Yang–Mills equation is not satisfied by every field
  and the `iff` is not between two always-true statements.

## In-tree neighbours

`BaseUnitaryFrame.gauge_comp_form` and `BaseUnitaryFrame.gauge_inv_form`
(`NormedBaseGeometry.lean`) prove the same composition and inverse identities for
`OpenBaseConnection` (continuous-linear-form connections with anti-Hermitian values, both
frames unitary), and `BaseUnitaryFrame.gaugeForm_anti` (`NormedBaseFrame.lean`) the
corresponding anti-Hermitian statement. Those are statements about a different type; this
module states them for the `GaugeField` on which `fieldStrength`, `covariantDerivative`
and `isYangMillsSolution` are defined, with `g₂` not required to be unitary in the group
law. `gaugeAction_comp` (`GaugeTransformation.lean`) is a bundle-level placeholder
composition law (pullback along a bundle map), with no inhomogeneous term.

## Where it breaks

* **Analytic gauge functions only.** `GaugeField.smooth` is `ContDiff ℝ ⊤`, which is
  analyticity in current Mathlib, so `g` must be analytic (inherited from the covariance
  module).
* **Flat, local, one frame.** `ℝ⁴`, one global trivialisation, no bundle, no patching.
* **The in-tree Yang–Mills equation** `isYangMillsSolution` sums `∑_μ D_μ F_{μν}` with no
  metric (a Euclidean index sum), as defined in `YangMillsClassical.lean`; this module
  proves its gauge covariance and says nothing about a Minkowski-signature version or about
  existence of solutions beyond the pure gauges.
* **`su(n)` is not treated.** Preservation of tracelessness for `SU(n)`-valued `g` needs
  `tr((∂g) g†) = 0` (Jacobi's formula for the derivative of `det`), which is not proved
  here.
* **Matter in one representation at a time.** `repCovariantDerivative_gauge` takes the
  representation as a continuous bilinear map with the multiplicativity hypothesis; the
  fundamental case is `Matrix.mulVec`. No matter action or Dirac operator is defined.
* The older `fieldStrength_gauge_covariant` and `AdjointRep` in `YangMillsClassical.lean`
  are untouched.

Provenance: session 1062 worker task
claude-yang-mills-gauge-group-action-equations-2026-11-19.
-/

set_option autoImplicit false

noncomputable section

namespace PhysProof.YangMillsGaugeGroupAction

open PhysProof PhysProof.YangMillsMatrixGauge

/-! ## Extensionality for gauge fields -/

/-- Two gauge fields with the same components are equal (`GaugeField.smooth` is a
proposition). -/
theorem gaugeField_ext {gAlg : Type*} [NormedAddCommGroup gAlg] [NormedSpace ℝ gAlg]
    {A B : GaugeField gAlg} (h : A.toFun = B.toFun) : A = B := by
  cases A
  cases B
  cases h
  rfl

/-! ## Generic normed star-algebras -/

section Generic

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸]

/-- `y ↦ g(y)†` is analytic when `g` is. -/
theorem contDiff_star_comp {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g) :
    ContDiff ℝ ⊤ (fun y => star (g y)) :=
  (starL' ℝ : 𝔸 ≃L[ℝ] 𝔸).contDiff.comp hg

/-- The transform depends only on the function `g`, not on the smoothness proof. -/
theorem unitaryGaugeTransform_congr {g g' : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hg' : ContDiff ℝ ⊤ g') (h : g = g') (A : GaugeField 𝔸) :
    unitaryGaugeTransform g hg A = unitaryGaugeTransform g' hg' A := by
  subst h
  rfl

/-- **Group-action law.** For analytic `g₁ g₂` with `g₁(x)` unitary for every `x`,
transforming by `g₁` and then by `g₂` equals transforming by `x ↦ g₂ x * g₁ x`.
Only `g₁ g₁† = 1` is used; `g₂` need not be unitary. -/
theorem unitaryGaugeTransform_mul {g₁ g₂ : (Fin 4 → ℝ) → 𝔸} (hg₁ : ContDiff ℝ ⊤ g₁)
    (hg₂ : ContDiff ℝ ⊤ g₂) (hu₁ : ∀ x, g₁ x ∈ unitary 𝔸) (A : GaugeField 𝔸) :
    unitaryGaugeTransform g₂ hg₂ (unitaryGaugeTransform g₁ hg₁ A) =
      unitaryGaugeTransform (fun x => g₂ x * g₁ x) (hg₂.mul hg₁) A := by
  apply gaugeField_ext
  funext x μ
  have hd₁ : DifferentiableAt ℝ g₁ x := hg₁.differentiable (by simp) x
  have hd₂ : DifferentiableAt ℝ g₂ x := hg₂.differentiable (by simp) x
  have hc : ∀ X : 𝔸, g₁ x * (star (g₁ x) * X) = X := fun X => by
    rw [← mul_assoc, Unitary.mul_star_self_of_mem (hu₁ x), one_mul]
  simp only [unitaryGaugeTransform_toFun]
  rw [fderiv_mul_apply_eq hd₂ hd₁, star_mul]
  simp only [add_mul, mul_sub, sub_mul, mul_assoc, hc]
  abel

/-- **Identity law.** The constant gauge `1` acts as the identity. -/
theorem unitaryGaugeTransform_one (A : GaugeField 𝔸) :
    unitaryGaugeTransform (fun _ => (1 : 𝔸)) contDiff_const A = A := by
  apply gaugeField_ext
  funext x μ
  simp [unitaryGaugeTransform_toFun]

/-- **Inverse law.** For analytic unitary-valued `g`, transforming by `g` and then by
`g†` returns the original field. -/
theorem unitaryGaugeTransform_star_comp {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) :
    unitaryGaugeTransform (fun x => star (g x)) (contDiff_star_comp hg)
      (unitaryGaugeTransform g hg A) = A := by
  rw [unitaryGaugeTransform_mul hg (contDiff_star_comp hg) hu A,
    unitaryGaugeTransform_congr _ contDiff_const
      (funext fun x => Unitary.star_mul_self_of_mem (hu x)) A]
  exact unitaryGaugeTransform_one A

/-- **Inverse law, other order.** For analytic unitary-valued `g`, transforming by `g†`
and then by `g` returns the original field. -/
theorem unitaryGaugeTransform_comp_star {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) :
    unitaryGaugeTransform g hg
      (unitaryGaugeTransform (fun x => star (g x)) (contDiff_star_comp hg) A) = A := by
  rw [unitaryGaugeTransform_mul (contDiff_star_comp hg) hg
      (fun x => Unitary.star_mem (hu x)) A,
    unitaryGaugeTransform_congr _ contDiff_const
      (funext fun x => Unitary.mul_star_self_of_mem (hu x)) A]
  exact unitaryGaugeTransform_one A

/-- **The sign `−1` acts trivially.** Transforming by `x ↦ −g x` is transforming by `g`,
for every analytic `g` (unitary or not). -/
theorem unitaryGaugeTransform_neg {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (A : GaugeField 𝔸) :
    unitaryGaugeTransform (fun x => -g x) hg.neg A = unitaryGaugeTransform g hg A := by
  apply gaugeField_ext
  funext x μ
  simp only [unitaryGaugeTransform_toFun, star_neg, neg_mul, mul_neg, neg_neg]
  rw [fderiv_fun_neg]
  simp

/-- **`u(n)` is preserved.** If every component of `A` is anti-Hermitian and `g` is
analytic and unitary-valued, every component of `A' = g A g† − (∂g) g†` is
anti-Hermitian. -/
theorem unitaryGaugeTransform_skewAdjoint {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) {A : GaugeField 𝔸}
    (hA : ∀ x μ, star (A.toFun x μ) = -A.toFun x μ) (x : Fin 4 → ℝ) (μ : Fin 4) :
    star ((unitaryGaugeTransform g hg A).toFun x μ) =
      -(unitaryGaugeTransform g hg A).toFun x μ := by
  have hd : star (fderiv ℝ g x (Pi.single μ 1)) =
      -(star (g x) * fderiv ℝ g x (Pi.single μ 1) * star (g x)) := by
    rw [← fderiv_star_of_unitary hg hu x, fderiv_star]
    rfl
  have hc : ∀ X : 𝔸, g x * (star (g x) * X) = X := fun X => by
    rw [← mul_assoc, Unitary.mul_star_self_of_mem (hu x), one_mul]
  simp only [unitaryGaugeTransform_toFun, star_sub, star_mul, star_star, hA x μ, hd]
  simp only [mul_neg, neg_mul, mul_assoc, hc, neg_sub]
  abel

omit [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Conjugation by a unitary is injective at `0`: `u X u† = 0 ↔ X = 0`. -/
theorem unitary_conj_eq_zero_iff {u : 𝔸} (hu : u ∈ unitary 𝔸) (X : 𝔸) :
    u * X * star u = 0 ↔ X = 0 := by
  constructor
  · intro h
    have hsu : star u * u = 1 := Unitary.star_mul_self_of_mem hu
    calc X = star u * u * X * (star u * u) := by rw [hsu, one_mul, mul_one]
      _ = star u * (u * X * star u) * u := by simp only [mul_assoc]
      _ = 0 := by rw [h, mul_zero, zero_mul]
  · rintro rfl
    rw [mul_zero, zero_mul]

omit [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The components of the field strength are analytic in `x` (commutator bracket). -/
theorem contDiff_fieldStrength (A : GaugeField 𝔸) (μ ν : Fin 4) :
    ContDiff ℝ ⊤ (fun y => fieldStrength ringBracket A y μ ν) := by
  have hA : ∀ μ : Fin 4, ContDiff ℝ ⊤ (fun y => A.toFun y μ) := fun μ =>
    (contDiff_apply ℝ (fun _ : Fin 4 => 𝔸) μ).comp A.smooth
  have hdA : ∀ μ ν : Fin 4,
      ContDiff ℝ ⊤ (fun y => fderiv ℝ (fun z => A.toFun z ν) y (Pi.single μ 1)) :=
    fun μ ν => ((hA ν).fderiv_right le_top).clm_apply contDiff_const
  simp only [fieldStrength, ringBracket]
  exact ((hdA μ ν).sub (hdA ν μ)).add (((hA μ).mul (hA ν)).sub ((hA ν).mul (hA μ)))

/-- **The Yang–Mills current is conjugated.** For analytic unitary-valued `g`,
`∑_μ D_{A'} F'_{μν}(x) = g(x) (∑_μ D_A F_{μν}(x)) g(x)†`, with `F' = F[A']`. -/
theorem yangMillsCurrent_unitaryGaugeTransform {g : (Fin 4 → ℝ) → 𝔸}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸)
    (x : Fin 4 → ℝ) (ν : Fin 4) :
    (∑ μ : Fin 4, covariantDerivative ringBracket (unitaryGaugeTransform g hg A)
        (fun y => fieldStrength ringBracket (unitaryGaugeTransform g hg A) y μ ν) x μ) =
      g x * (∑ μ : Fin 4, covariantDerivative ringBracket A
        (fun y => fieldStrength ringBracket A y μ ν) x μ) * star (g x) := by
  rw [Finset.mul_sum, Finset.sum_mul]
  refine Finset.sum_congr rfl fun μ _ => ?_
  have hF : (fun y => fieldStrength ringBracket (unitaryGaugeTransform g hg A) y μ ν) =
      fun y => g y * fieldStrength ringBracket A y μ ν * star (g y) :=
    funext fun y => fieldStrength_unitaryGaugeTransform hg hu A y μ ν
  rw [hF]
  exact covariantDerivative_unitaryGauge hg hu A
    ((contDiff_fieldStrength A μ ν).differentiable (by simp) x) μ

/-- **Gauge covariance of the Yang–Mills equations** (generic). For analytic
unitary-valued `g`, `A' = g A g† − (∂g) g†` solves the in-tree Yang–Mills equation
`∑_μ D_μ F_{μν} = 0` iff `A` does. -/
theorem isYangMillsSolution_unitaryGaugeTransform_iff {g : (Fin 4 → ℝ) → 𝔸}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) :
    isYangMillsSolution ringBracket (unitaryGaugeTransform g hg A) ↔
      isYangMillsSolution ringBracket A := by
  refine forall_congr' fun x => forall_congr' fun ν => ?_
  rw [yangMillsCurrent_unitaryGaugeTransform hg hu A x ν]
  exact unitary_conj_eq_zero_iff (hu x) _

/-! ### Matter in a representation -/

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- **Covariant derivative of a matter field** in the representation given by a
continuous bilinear map `ρ` (`ρ a v` is the action of `a` on `v`):
`(D_A ψ)(x)_μ = ∂_μ ψ(x) + ρ(A_μ(x)) ψ(x)`. -/
def repCovariantDerivative (ρ : 𝔸 →L[ℝ] V →L[ℝ] V) (A : GaugeField 𝔸)
    (ψ : (Fin 4 → ℝ) → V) (x : Fin 4 → ℝ) (μ : Fin 4) : V :=
  fderiv ℝ ψ x (Pi.single μ 1) + ρ (A.toFun x μ) (ψ x)

omit [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Product rule for `y ↦ ρ (g y) (ψ y)`. -/
theorem fderiv_rep_apply (ρ : 𝔸 →L[ℝ] V →L[ℝ] V) {g : (Fin 4 → ℝ) → 𝔸}
    {ψ : (Fin 4 → ℝ) → V} {x : Fin 4 → ℝ} (hg : DifferentiableAt ℝ g x)
    (hψ : DifferentiableAt ℝ ψ x) (v : Fin 4 → ℝ) :
    fderiv ℝ (fun y => ρ (g y) (ψ y)) x v =
      ρ (g x) (fderiv ℝ ψ x v) + ρ (fderiv ℝ g x v) (ψ x) := by
  rw [ρ.fderiv_of_bilinear hg hψ]
  simp

/-- **Gauge covariance of matter.** For a representation `ρ` (continuous bilinear,
`ρ (a * b) v = ρ a (ρ b v)`), analytic unitary-valued `g` and `ψ` differentiable at `x`,
`D_{A'} (ρ(g) ψ)(x)_μ = ρ(g(x)) (D_A ψ)(x)_μ`. -/
theorem repCovariantDerivative_gauge (ρ : 𝔸 →L[ℝ] V →L[ℝ] V)
    (hρ : ∀ a b : 𝔸, ∀ v : V, ρ (a * b) v = ρ a (ρ b v)) {g : (Fin 4 → ℝ) → 𝔸}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸)
    {ψ : (Fin 4 → ℝ) → V} {x : Fin 4 → ℝ} (hψ : DifferentiableAt ℝ ψ x) (μ : Fin 4) :
    repCovariantDerivative ρ (unitaryGaugeTransform g hg A) (fun y => ρ (g y) (ψ y)) x μ =
      ρ (g x) (repCovariantDerivative ρ A ψ x μ) := by
  have hgd : DifferentiableAt ℝ g x := hg.differentiable (by simp) x
  have hsg : star (g x) * g x = 1 := Unitary.star_mul_self_of_mem (hu x)
  have hcore : (g x * A.toFun x μ * star (g x) - fderiv ℝ g x (Pi.single μ 1) * star (g x)) *
      g x = g x * A.toFun x μ - fderiv ℝ g x (Pi.single μ 1) := by
    simp only [sub_mul, mul_assoc, hsg, mul_one]
  simp only [repCovariantDerivative, unitaryGaugeTransform_toFun]
  rw [fderiv_rep_apply ρ hgd hψ, ← hρ, hcore, map_sub, _root_.sub_apply, hρ,
    map_add]
  abel

end Generic

/-! ## `U(n)` matrices -/

section Matrices

open scoped Matrix Matrix.Norms.L2Operator

variable {n : ℕ}

/-- **Group-action law for `U(n)` gauges**: transforming by `g₁` and then `g₂` is
transforming by `g₂ g₁` (only `g₁` unitary-valued). -/
theorem matrixGaugeTransform_mul {g₁ g₂ : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg₁ : ContDiff ℝ ⊤ g₁) (hg₂ : ContDiff ℝ ⊤ g₂)
    (hu₁ : ∀ x, g₁ x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) :
    matrixGaugeTransform g₂ hg₂ (matrixGaugeTransform g₁ hg₁ A) =
      matrixGaugeTransform (fun x => g₂ x * g₁ x) (hg₂.mul hg₁) A :=
  unitaryGaugeTransform_mul hg₁ hg₂ hu₁ A

/-- **`u(n)` is preserved by `U(n)` gauges.** -/
theorem matrixGaugeTransform_skewAdjoint {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    {A : GaugeField (Matrix (Fin n) (Fin n) ℂ)}
    (hA : ∀ x μ, (A.toFun x μ)ᴴ = -A.toFun x μ) (x : Fin 4 → ℝ) (μ : Fin 4) :
    ((matrixGaugeTransform g hg A).toFun x μ)ᴴ = -(matrixGaugeTransform g hg A).toFun x μ :=
  unitaryGaugeTransform_skewAdjoint hg hu hA x μ

/-- **Gauge covariance of the Yang–Mills equations for `U(n)` gauges.** For analytic
`g` with values in `U(n)`, `matrixGaugeTransform g hg A` solves `∑_μ D_μ F_{μν} = 0` iff
`A` does. -/
theorem isYangMillsSolution_matrixGaugeTransform_iff
    {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) :
    isYangMillsSolution ringBracket (matrixGaugeTransform g hg A) ↔
      isYangMillsSolution ringBracket A :=
  isYangMillsSolution_unitaryGaugeTransform_iff hg hu A

/-- `Matrix.mulVec` as a continuous `ℝ`-bilinear map (finite dimensions). -/
def mulVecCLM (n : ℕ) :
    Matrix (Fin n) (Fin n) ℂ →L[ℝ] (Fin n → ℂ) →L[ℝ] (Fin n → ℂ) :=
  LinearMap.toContinuousLinearMap
    ((LinearMap.toContinuousLinearMap :
        ((Fin n → ℂ) →ₗ[ℝ] (Fin n → ℂ)) ≃ₗ[ℝ] ((Fin n → ℂ) →L[ℝ] (Fin n → ℂ))).toLinearMap ∘ₗ
      Matrix.mulVecBilin ℝ ℝ)

theorem mulVecCLM_apply (M : Matrix (Fin n) (Fin n) ℂ) (v : Fin n → ℂ) :
    mulVecCLM n M v = M *ᵥ v := rfl

/-- **Covariant derivative of fundamental matter**: for `ψ : ℝ⁴ → ℂⁿ`,
`(D_A ψ)(x)_μ = ∂_μ ψ(x) + A_μ(x) ψ(x)`. -/
def fundamentalCovariantDerivative (A : GaugeField (Matrix (Fin n) (Fin n) ℂ))
    (ψ : (Fin 4 → ℝ) → (Fin n → ℂ)) (x : Fin 4 → ℝ) (μ : Fin 4) : Fin n → ℂ :=
  fderiv ℝ ψ x (Pi.single μ 1) + A.toFun x μ *ᵥ ψ x

/-- **Gauge covariance of fundamental matter**: for analytic `U(n)`-valued `g` and
`ψ` differentiable at `x`, `D_{A'} (g ψ)(x)_μ = g(x) (D_A ψ)(x)_μ`. -/
theorem fundamentalCovariantDerivative_gauge {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) {ψ : (Fin 4 → ℝ) → (Fin n → ℂ)}
    {x : Fin 4 → ℝ} (hψ : DifferentiableAt ℝ ψ x) (μ : Fin 4) :
    fundamentalCovariantDerivative (matrixGaugeTransform g hg A) (fun y => g y *ᵥ ψ y) x μ =
      g x *ᵥ fundamentalCovariantDerivative A ψ x μ :=
  repCovariantDerivative_gauge (mulVecCLM n)
    (fun a b v => (Matrix.mulVec_mulVec v a b).symm) hg hu A hψ μ

end Matrices

end PhysProof.YangMillsGaugeGroupAction
