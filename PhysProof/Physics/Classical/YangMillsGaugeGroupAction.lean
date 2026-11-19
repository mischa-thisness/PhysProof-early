/- @dashboard
id: ym_gauge_group_action
label: Unitary Gauge Transformations: Group Action, u(n), Yang-Mills Equations and Matter
domain: particle_physics
phase: 2
difficulty: medium
blocks:
blockedBy: ym_matrix_gauge_covariance
desc: For the unitary gauge transformation A' = g A g^dagger - (dg) g^dagger of a flat-space GaugeField with analytic g, transforming by g1 and then g2 equals transforming by g2 g1 (only g1 unitary is used), the constant gauge 1 acts as the identity, g^dagger undoes g for unitary-valued g, -g acts like g, anti-Hermitian (u(n)) fields stay anti-Hermitian under unitary-valued g, anti-Hermitian traceless (su(n)) fields stay in su(n) under SU(n)-valued g (more generally under unitary-valued g of constant determinant), a unitary-valued g maps solutions of the in-tree Yang-Mills equation sum_mu D_mu F_{mu nu} = 0 to solutions and back, and a fundamental matter field psi differentiable at x with D_mu psi = d_mu psi + A_mu psi transforms as D_{A'}(g psi) = g D_A psi at x. Kernel-checked controls show that the order of composition matters, that the group, inverse, u(n) and matter laws fail for particular non-unitary g, that U(n)-valuedness alone is not enough for the trace law (a varying determinant breaks it; det g = 1 or any constant determinant suffices), that pure gauges are nonzero solutions, and that the constant su(2) field of the covariance module is not a solution.
relevance: The covariance module proved F' = g F g^dagger but left out the group-action law, preservation of u(n), the Yang-Mills equations and matter fields. This module adds them for the same GaugeField, fieldStrength, covariantDerivative and isYangMillsSolution definitions; before this module a grep of the tree found no theorem about isYangMillsSolution.
diffRationale: One product rule, the identity g g^dagger = 1 and its derivative, the field-strength covariance law from the covariance module, a finite sum conjugated by an invertible g, the product rule for a continuous bilinear map (Matrix.mulVec), and, for su(n), the in-tree Maurer-Cartan trace lemma SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero (Liouville's determinant formula), applied by packaging g as a BaseUnitaryFrame.
ref: C. N. Yang, R. L. Mills, Phys. Rev. 96, 191 (1954); M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory (1995), Sec. 15.1-15.2
links:
  - Yang-Mills theory (Wikipedia) | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wiki
  - Gauge covariant derivative (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_covariant_derivative | wiki
  - Yang & Mills 1954 | https://doi.org/10.1103/PhysRev.96.191 | paper
-/

/- PLAIN
A gauge transformation re-labels the internal directions of a field differently at every point, by a unitary matrix g(x). This file proves four things about those re-labellings. Doing one re-labelling and then another is the same as doing their product once, so the re-labellings form a group acting on fields, and undoing one gives back the field you started with. Fields that live in the Lie algebra u(n) (anti-Hermitian matrices) stay there, and fields in su(n) (also traceless) stay there when the determinant of g is constant, for instance 1. A field that solves the Yang-Mills equations still solves them after any analytic unitary re-labelling, and a re-labelled field solves them only if the original did. Matter fields that carry the defining (vector) representation, like a quark's colour vector, are rotated along with the field and their covariant derivative is rotated the same way. Explicit counterexamples show that the order of re-labellings matters, that the group, inverse, u(n) and matter laws fail for particular non-unitary g, that tracelessness can fail for a unitary g whose determinant varies, and that the test field of the earlier module is not a Yang-Mills solution.
confidence: 80
breaks: The picture hides that g must be analytic (the in-tree GaugeField asks for ContDiff of order omega), that space is flat R^4 in one global frame, and that the in-tree Yang-Mills equation sums the index mu without a Minkowski metric.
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

TEXTBOOK: M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory, CRC Press (2018 reissue of the 1995 Addison-Wesley edition), Sec. 15.1-15.2
  url: https://doi.org/10.1201/9780429503559
  doi: 10.1201/9780429503559
  note: Non-abelian gauge transformations of the connection and of fundamental matter fields, psi -> V psi with D psi -> V D psi; physics conventions with a coupling and factors of i differ from the anti-Hermitian D = d + A convention used here.
-/

import PhysProof.Physics.Classical.YangMillsMatrixGaugeCovariance
import PhysProof.Geometry.FiberBundle.NormedAtlasSpecialUnitary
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
anti-Hermitian, and `su(n)` fields stay in `su(n)` under `SU(n)` gauges (more generally
under unitary-valued gauges of constant determinant); an analytic
unitary-valued `g` maps solutions of the in-tree Yang–Mills equation to solutions and
back; and fundamental matter transforms as `D_{A'}(g ψ) = g (D_A ψ)`.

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
   in both orders, for unitary-valued `g`. `unitaryGaugeTransform_neg`: for every analytic
   `g` (unitary or not), `−g` acts exactly like `g`.
2. **`u(n)` and `su(n)` are preserved.** `unitaryGaugeTransform_skewAdjoint`: if
   `A_μ(x)† = −A_μ(x)` for every `x, μ` and `g` is unitary-valued, the same holds for `A'`
   (matrix form `matrixGaugeTransform_skewAdjoint`).
   `trace_fderiv_mul_star_eq_zero_of_det_const`: for analytic `U(n)`-valued `g` whose
   determinant is constant, `tr((∂_v g) g†) = 0`. This is not a new proof: it is the in-tree
   `UnitaryBundleLift.SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero`
   (`NormedAtlasSpecialUnitary.lean`, Liouville along `τ ↦ g(x + τ v)`) applied to `g`
   packaged as a `BaseUnitaryFrame (Fin 4 → ℝ)`. `trace_fderiv_mul_star_eq_zero` is the
   `SU(n)` case. Hence `matrixGaugeTransform_trace_of_det_const` and its `SU(n)` case
   `matrixGaugeTransform_trace` (`tr A'_μ = tr A_μ`), and `matrixGaugeTransform_mem_su`
   (anti-Hermitian and traceless components stay so under `SU(n)` gauges).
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
  (`isx_isz_orders_agree`). More generally (an elementary remark, not kernel-checked
  here) every `SU(2)` matrix with Gaussian-integer entries is one of
  `±1, ±iσ_x, ±iσ_y, ±iσ_z`, and their conjugation actions commute, hence the rational
  rotation `rz`.
* `mul_fails_without_unitarity`: with the non-unitary `g₁ = 2·1` and the `x`-dependent
  `g₂ = rotFrame`, the group law fails at `A = 0`: entry `(0,0)` of the `μ = 0`
  component at `x = 0` is `−i` for the two-step transform and `−4i` for the one-step one.
* `inverse_fails_without_unitarity`: for `g = 2·1` (with `g† = g`), transforming `su2Field`
  by `g` then `g†` does not return it: entry `(0,0)` of the `A_0` component becomes `16i`
  instead of `i` (`inverse_without_unitarity_value`).
* `skewAdjoint_fails_without_unitarity`: the non-unitary analytic gauge `(1 + x₀)·1` sends
  the zero field to a field whose `μ = 0` component at `x = 0` is `−1`
  (`linScale_transform_value`), which is not anti-Hermitian.
* `trace_ne_zero_for_U2_phase`: the phase frame `e^{ix₀}·1`, which is `U(2)`-valued but
  not `SU(2)`-valued (`phaseFrame_not_mem_specialUnitaryGroup`), sends the zero field to a
  field with `tr A'_0(0) = −2i`
  (`trace_fails_for_U2_phase`). So `U(n)`-valuedness alone is not enough: a varying
  determinant breaks the trace law. This does not show that `det g = 1` is necessary:
  any constant determinant suffices (`matrixGaugeTransform_trace_of_det_const`), and an
  `example` applies it to the constant gauge `i·1`, which has determinant `−1`
  (`iId_mem_unitaryGroup`, `iId_det`).
* `fundamental_not_covariant_without_unitarity`: for `g = 2·1`, `su2Field` and
  `ψ = (1, 0)`, entry `0` of `D_{A'}(g ψ)(0)_0` is `8i` and of `g (D_A ψ)(0)_0` is `2i`
  (`fundamental_fails_without_unitarity`).
* `pureGauge_fieldStrength`, `pureGauge_isYangMillsSolution`: the pure gauge
  `−(∂g) g†` has zero field strength and solves the Yang–Mills equation, for every analytic
  unitary-valued `g`; `pureGauge_rotFrame_ne_zero` shows that at the `x`-dependent
  `rotFrame` it is a nonzero field (`μ = 0` component `−iσ_z` at `x = 0`,
  `pureGauge_rotFrame_value`).
* `su2Field_not_isYangMillsSolution`: the constant `su(2)` field `A_0 = iσ_z`, `A_1 = iσ_x`
  of the covariance module is not a solution (`∑_μ D_μ F_{μ1}(x) = −4 iσ_x`,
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

The `su(n)` part also has in-tree neighbours, in `NormedAtlasSpecialUnitary.lean`:
`UnitaryBundleLift.SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero` proves
`tr(du · u*) = 0` for a `BaseUnitaryFrame` of constant determinant over any real normed
base, and `SpecialUnitaryAtlas.trace_gaugeForm` is the matching trace law for
`OpenBaseConnection`. This module does not re-prove the first: its
`trace_fderiv_mul_star_eq_zero_of_det_const` applies that lemma to `g` packaged as a
`BaseUnitaryFrame (Fin 4 → ℝ) (Matrix (Fin n) (Fin n) ℂ)` (the same scoped L2 operator
norm). What is new here is only the restatement for the `GaugeField` transformation
`matrixGaugeTransform` (`matrixGaugeTransform_trace_of_det_const`,
`matrixGaugeTransform_trace`, `matrixGaugeTransform_mem_su`).

## Where it breaks

* **Analytic gauge functions only.** `GaugeField.smooth` is `ContDiff ℝ ⊤`, which is
  analyticity in current Mathlib, so `g` must be analytic (inherited from the covariance
  module).
* **Flat, local, one frame.** `ℝ⁴`, one global trivialisation, no bundle, no patching.
* **The in-tree Yang–Mills equation** `isYangMillsSolution` sums `∑_μ D_μ F_{μν}` with no
  metric (a Euclidean index sum), as defined in `YangMillsClassical.lean`; this module
  proves its gauge covariance and says nothing about a Minkowski-signature version or about
  existence of solutions beyond the pure gauges.
* **`su(n)` needs a constant determinant.** The trace law is proved for `U(n)`-valued `g`
  of constant determinant (`SU(n)` is the case `det g ≡ 1`); for a `U(n)`-valued `g` whose
  determinant varies it fails (`trace_ne_zero_for_U2_phase`). It is proved for matrices
  only, not for a generic normed star-algebra.
* **No semantic mutant for the Yang–Mills `iff` without unitarity** is included; the
  related inverse-law and group-law mutants are.
* **Matter in one representation at a time.** `repCovariantDerivative_gauge` takes the
  representation as a continuous bilinear map with the multiplicativity hypothesis; the
  fundamental case is `Matrix.mulVec`. No matter action or Dirac operator is defined.
  `ρ` acts by the same map on the group element `g` and on the Lie-algebra element `A_μ`,
  so the law covers `𝔸`-module matter (the fundamental representation, its direct sums,
  left multiplication), not representations whose group and Lie-algebra actions differ,
  such as the adjoint (`Ad` against `ad`) or tensor products. Adjoint-type fields are
  covered by `covariantDerivative_unitaryGauge` in the covariance module.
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

/-- **Covariant derivative of a matter field** for the action given by a continuous
bilinear map `ρ` (`ρ a v` is the action of `a` on `v`):
`(D_A ψ)(x)_μ = ∂_μ ψ(x) + ρ(A_μ(x)) ψ(x)`. The same `ρ` acts on `A_μ(x)` here and on the
gauge element in `repCovariantDerivative_gauge`, so this models `𝔸`-module matter (such as
the fundamental representation), not the adjoint or tensor representations. -/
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

/-- **Gauge covariance of matter.** For an `𝔸`-module action `ρ` (continuous bilinear,
`ρ (a * b) v = ρ a (ρ b v)`, the same map acting on the gauge element and on the field
`A_μ`), analytic unitary-valued `g` and `ψ` differentiable at `x`,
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

/-! ### `su(n)`: tracelessness is preserved by gauges of constant determinant -/

/-- **Maurer–Cartan trace for `U(n)` gauges of constant determinant**: if `g` is analytic,
`U(n)`-valued and `det g(y) = det g(x)` for every `y`, then `tr((∂_v g)(x) g(x)†) = 0` for
every direction `v`. No new proof: this is the in-tree
`UnitaryBundleLift.SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero`
(`NormedAtlasSpecialUnitary.lean`; Liouville's formula along `τ ↦ g(x + τ v)`) applied to
`g` packaged as a `BaseUnitaryFrame (Fin 4 → ℝ) (Matrix (Fin n) (Fin n) ℂ)`. -/
theorem trace_fderiv_mul_star_eq_zero_of_det_const
    {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ) (x : Fin 4 → ℝ)
    (hdet : ∀ y, (g y).det = (g x).det) (v : Fin 4 → ℝ) :
    Matrix.trace (fderiv ℝ g x v * star (g x)) = 0 :=
  UnitaryBundleLift.SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero
    (⟨g, hu, hg⟩ : UnitaryBundleLift.BaseUnitaryFrame (Fin 4 → ℝ) (Matrix (Fin n) (Fin n) ℂ))
    x hdet v

/-- **Jacobi's identity for `SU(n)` gauges**: if `g` is analytic with values in `SU(n)`,
then `tr((∂_v g)(x) g(x)†) = 0` for every direction `v`. The case `det g ≡ 1` of
`trace_fderiv_mul_star_eq_zero_of_det_const`. -/
theorem trace_fderiv_mul_star_eq_zero {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.specialUnitaryGroup (Fin n) ℂ)
    (x v : Fin 4 → ℝ) :
    Matrix.trace (fderiv ℝ g x v * star (g x)) = 0 :=
  trace_fderiv_mul_star_eq_zero_of_det_const hg
    (fun y => (Matrix.mem_specialUnitaryGroup_iff.1 (hu y)).1) x
    (fun y => by
      rw [(Matrix.mem_specialUnitaryGroup_iff.1 (hu y)).2,
        (Matrix.mem_specialUnitaryGroup_iff.1 (hu x)).2]) v

/-- **The trace of each component is gauge invariant under `U(n)` gauges of constant
determinant**: `tr A'_μ(x) = tr A_μ(x)` for analytic `U(n)`-valued `g` with
`det g(y) = det g(z)` for all `y z`. -/
theorem matrixGaugeTransform_trace_of_det_const
    {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ) (hdet : ∀ y z, (g y).det = (g z).det)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) (x : Fin 4 → ℝ) (μ : Fin 4) :
    Matrix.trace ((matrixGaugeTransform g hg A).toFun x μ) = Matrix.trace (A.toFun x μ) := by
  have hsg : (g x)ᴴ * g x = 1 := by
    rw [← Matrix.star_eq_conjTranspose]
    exact Unitary.star_mul_self_of_mem (hu x)
  have hJ := trace_fderiv_mul_star_eq_zero_of_det_const hg hu x (fun y => hdet y x)
    (Pi.single μ 1)
  rw [Matrix.star_eq_conjTranspose] at hJ
  rw [matrixGaugeTransform_toFun, Matrix.trace_sub, hJ, sub_zero, Matrix.trace_mul_comm,
    ← mul_assoc, hsg, one_mul]

/-- **The trace of each component is gauge invariant under `SU(n)` gauges**:
`tr A'_μ(x) = tr A_μ(x)` for analytic `SU(n)`-valued `g` (the case `det g ≡ 1` of
`matrixGaugeTransform_trace_of_det_const`). -/
theorem matrixGaugeTransform_trace {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.specialUnitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) (x : Fin 4 → ℝ) (μ : Fin 4) :
    Matrix.trace ((matrixGaugeTransform g hg A).toFun x μ) = Matrix.trace (A.toFun x μ) :=
  matrixGaugeTransform_trace_of_det_const hg
    (fun y => (Matrix.mem_specialUnitaryGroup_iff.1 (hu y)).1)
    (fun y z => by
      rw [(Matrix.mem_specialUnitaryGroup_iff.1 (hu y)).2,
        (Matrix.mem_specialUnitaryGroup_iff.1 (hu z)).2]) A x μ

/-- **`su(n)` is preserved by `SU(n)` gauges.** If every component of `A` is
anti-Hermitian and traceless and `g` is analytic with values in `SU(n)`, every component
of `A'` is anti-Hermitian and traceless. -/
theorem matrixGaugeTransform_mem_su {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.specialUnitaryGroup (Fin n) ℂ)
    {A : GaugeField (Matrix (Fin n) (Fin n) ℂ)}
    (hA : ∀ x μ, (A.toFun x μ)ᴴ = -A.toFun x μ ∧ Matrix.trace (A.toFun x μ) = 0)
    (x : Fin 4 → ℝ) (μ : Fin 4) :
    ((matrixGaugeTransform g hg A).toFun x μ)ᴴ = -(matrixGaugeTransform g hg A).toFun x μ ∧
      Matrix.trace ((matrixGaugeTransform g hg A).toFun x μ) = 0 :=
  ⟨matrixGaugeTransform_skewAdjoint hg
      (fun y => (Matrix.mem_specialUnitaryGroup_iff.1 (hu y)).1) (fun y ν => (hA y ν).1) x μ,
    (matrixGaugeTransform_trace hg hu A x μ).trans (hA x μ).2⟩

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

/-! ## Constant gauges and pure gauges -/

section ConstantAndPure

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸]

/-- A constant gauge function conjugates every component, whatever smoothness proof is
supplied. -/
theorem unitaryGaugeTransform_const_toFun (g₀ : 𝔸)
    (hg : ContDiff ℝ ⊤ (fun _ : Fin 4 → ℝ => g₀)) (A : GaugeField 𝔸) (x : Fin 4 → ℝ)
    (μ : Fin 4) :
    (unitaryGaugeTransform (fun _ => g₀) hg A).toFun x μ = g₀ * A.toFun x μ * star g₀ := by
  rw [unitaryGaugeTransform_toFun]
  simp

/-- The **pure gauge** `A_μ = −(∂_μ g) g†`, the transform of the zero field. -/
def pureGauge (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g) : GaugeField 𝔸 :=
  unitaryGaugeTransform g hg (constGaugeField 0)

theorem pureGauge_toFun (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g) (x : Fin 4 → ℝ)
    (μ : Fin 4) :
    (pureGauge g hg).toFun x μ = -(fderiv ℝ g x (Pi.single μ 1) * star (g x)) := by
  simp [pureGauge, unitaryGaugeTransform_toFun, constGaugeField]

omit [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The zero field has zero field strength. -/
theorem fieldStrength_zeroField (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fieldStrength ringBracket (constGaugeField (0 : Fin 4 → 𝔸)) x μ ν = 0 := by
  rw [fieldStrength_const]
  simp [ringBracket]

omit [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The zero field solves the Yang–Mills equation. -/
theorem isYangMillsSolution_zeroField :
    isYangMillsSolution ringBracket (constGaugeField (0 : Fin 4 → 𝔸)) := by
  intro x ν
  simp only [covariantDerivative, fieldStrength_zeroField]
  simp [ringBracket]

/-- **Pure gauges are flat**: for analytic unitary-valued `g`, the field strength of
`−(∂g) g†` vanishes everywhere. -/
theorem pureGauge_fieldStrength {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fieldStrength ringBracket (pureGauge g hg) x μ ν = 0 := by
  rw [pureGauge, fieldStrength_unitaryGaugeTransform hg hu, fieldStrength_zeroField,
    mul_zero, zero_mul]

/-- **Pure gauges solve the Yang–Mills equation**, for analytic unitary-valued `g`. -/
theorem pureGauge_isYangMillsSolution {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) :
    isYangMillsSolution ringBracket (pureGauge g hg) :=
  (isYangMillsSolution_unitaryGaugeTransform_iff hg hu _).2 isYangMillsSolution_zeroField

end ConstantAndPure

/-! ## Controls -/

section Controls

open scoped Matrix Matrix.Norms.L2Operator

/-! ### The order of composition -/

/-- `iσ_z iσ_x = −(iσ_x iσ_z)`. -/
theorem isz_mul_isx : isz * isx = -(isx * isz) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [isx, isz, Matrix.mul_apply, Fin.sum_univ_two]

/-- **Premise correction.** For the anticommuting constant gauges `iσ_x`, `iσ_z`, the two
orders agree on every gauge field: transforming by `iσ_x` and then `iσ_z` equals
transforming by `iσ_x iσ_z`, because `iσ_z iσ_x = −(iσ_x iσ_z)` and `−g` acts like `g`.
So this pair cannot witness that the order of composition matters. -/
theorem isx_isz_orders_agree (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) :
    matrixGaugeTransform (fun _ => isz) contDiff_const
        (matrixGaugeTransform (fun _ => isx) contDiff_const A) =
      matrixGaugeTransform (fun _ => isx * isz) contDiff_const A := by
  rw [matrixGaugeTransform_mul contDiff_const contDiff_const (fun _ => isx_mem_unitaryGroup)]
  unfold matrixGaugeTransform
  rw [unitaryGaugeTransform_congr _ (contDiff_const (c := isx * isz)).neg
    (funext fun _ => isz_mul_isx) A]
  exact unitaryGaugeTransform_neg contDiff_const A

/-- The unit complex number `3/5 + 4i/5`. -/
def rzc : ℂ := ⟨3 / 5, 4 / 5⟩

/-- The rational `SU(2)` rotation `rz = diag(3/5 + 4i/5, 3/5 − 4i/5)`. -/
def rz : Matrix (Fin 2) (Fin 2) ℂ := !![rzc, 0; 0, star rzc]

theorem star_rz : star rz = !![star rzc, 0; 0, rzc] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rz, Matrix.star_apply]

theorem star_isx_eq : star isx = !![0, -Complex.I; -Complex.I, 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [isx, Matrix.star_apply]

theorem rz_mem_specialUnitaryGroup : rz ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff, star_rz]
  refine ⟨?_, ?_⟩
  · rw [rz, Matrix.mul_fin_two, Matrix.one_fin_two]
    simp [rzc, Complex.ext_iff]
    norm_num
  · simp [rz, rzc, Matrix.det_fin_two, Complex.ext_iff]
    norm_num

theorem rz_mem_unitaryGroup : rz ∈ Matrix.unitaryGroup (Fin 2) ℂ :=
  (Matrix.mem_specialUnitaryGroup_iff.1 rz_mem_specialUnitaryGroup).1

/-- The values behind `gauge_order_matters`: entry `(0,1)` of the `A_1` component at
`x = 0`, after `iσ_x` then `rz` (left) and after the single gauge `iσ_x rz` (right). -/
theorem gauge_order_values :
    (matrixGaugeTransform (fun _ => rz) contDiff_const
        (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)).toFun 0 1 0 1 =
      -(24 / 25 : ℂ) - (7 / 25 : ℂ) * Complex.I ∧
    (matrixGaugeTransform (fun _ => isx * rz) contDiff_const su2Field).toFun 0 1 0 1 =
      (24 / 25 : ℂ) - (7 / 25 : ℂ) * Complex.I := by
  unfold matrixGaugeTransform
  simp only [unitaryGaugeTransform_const_toFun, star_mul, star_rz, star_isx_eq]
  have h1 : su2Field.toFun 0 1 = isx := rfl
  rw [h1]
  simp only [rz, isx, Matrix.mul_fin_two]
  constructor <;> simp [rzc, Complex.ext_iff] <;> norm_num

/-- **Control: the order of composition matters.** Transforming `su2Field` by `iσ_x` and
then by `rz` is not transforming by `iσ_x rz` (by `matrixGaugeTransform_mul` it is
transforming by `rz iσ_x`). Both gauges are constant and in `SU(2)`. -/
theorem gauge_order_matters :
    matrixGaugeTransform (fun _ => rz) contDiff_const
        (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field) ≠
      matrixGaugeTransform (fun _ => isx * rz) contDiff_const su2Field := by
  intro h
  have h1 : (matrixGaugeTransform (fun _ => rz) contDiff_const
        (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)).toFun 0 1 0 1 =
      (matrixGaugeTransform (fun _ => isx * rz) contDiff_const su2Field).toFun 0 1 0 1 := by
    rw [h]
  rw [gauge_order_values.1, gauge_order_values.2] at h1
  norm_num [Complex.ext_iff] at h1

/-! ### Unitarity is load-bearing -/

/-- The values behind `mul_fails_without_unitarity` (entry `(0,0)` of the `μ = 0`
component at `x = 0`): `−i` for the two-step transform, `−4i` for the one-step one. -/
theorem mul_without_unitarity_values :
    (matrixGaugeTransform rotFrame rotFrame_contDiff
        (matrixGaugeTransform (fun _ => twoId) contDiff_const (constGaugeField 0))).toFun
          0 0 0 0 = -Complex.I ∧
    (matrixGaugeTransform (fun x => rotFrame x * twoId) (rotFrame_contDiff.mul contDiff_const)
        (constGaugeField 0)).toFun 0 0 0 0 = -4 * Complex.I := by
  have hd : DifferentiableAt ℝ rotFrame 0 := rotFrame_contDiff.differentiable (by simp) 0
  constructor
  · rw [matrixGaugeTransform_toFun, matrixGaugeTransform_toFun, rotFrame_zero,
      fderiv_rotFrame_zero]
    simp [constGaugeField, isz]
  · rw [matrixGaugeTransform_toFun,
      fderiv_mul_apply_eq (f := rotFrame) (h := fun _ => twoId) hd (differentiableAt_const _),
      rotFrame_zero, fderiv_rotFrame_zero, ← Matrix.star_eq_conjTranspose, star_mul, star_twoId]
    simp [constGaugeField, isz, twoId]
    ring

/-- **Mutant: drop unitarity of `g₁` in the group law.** With the non-unitary constant
`g₁ = 2·1` and the `x`-dependent `SU(2)` gauge `g₂ = rotFrame`, transforming the zero
field by `g₁` then `g₂` differs from transforming by `g₂ g₁`. -/
theorem mul_fails_without_unitarity :
    matrixGaugeTransform rotFrame rotFrame_contDiff
        (matrixGaugeTransform (fun _ => twoId) contDiff_const (constGaugeField 0)) ≠
      matrixGaugeTransform (fun x => rotFrame x * twoId) (rotFrame_contDiff.mul contDiff_const)
        (constGaugeField 0) := by
  intro h
  have h1 := mul_without_unitarity_values
  rw [h, h1.2] at h1
  have h2 := h1.1
  norm_num [Complex.ext_iff] at h2

/-- The value behind `inverse_fails_without_unitarity`: for `g = 2·1`, entry `(0,0)` of
the `A_0` component of `su2Field` transformed by `g` and then `g†` is `16i` (it is `i`
for `su2Field` itself). -/
theorem inverse_without_unitarity_value :
    (unitaryGaugeTransform (fun x => star ((fun _ : Fin 4 → ℝ => twoId) x))
        (contDiff_star_comp contDiff_const)
        (unitaryGaugeTransform (fun _ => twoId) contDiff_const su2Field)).toFun 0 0 0 0 =
      16 * Complex.I ∧ su2Field.toFun 0 0 0 0 = Complex.I := by
  simp only [unitaryGaugeTransform_const_toFun, star_twoId]
  have h1 : su2Field.toFun 0 0 = isz := rfl
  rw [h1]
  refine ⟨?_, by simp [isz]⟩
  rw [twoId, isz, Matrix.mul_fin_two, Matrix.mul_fin_two, Matrix.mul_fin_two,
    Matrix.mul_fin_two]
  simp
  ring

/-- **Mutant: drop unitarity in the inverse law.** For the non-unitary constant
`g = 2·1`, transforming `su2Field` by `g` and then by `g†` does not return `su2Field`. -/
theorem inverse_fails_without_unitarity :
    unitaryGaugeTransform (fun x => star ((fun _ : Fin 4 → ℝ => twoId) x))
        (contDiff_star_comp contDiff_const)
        (unitaryGaugeTransform (fun _ => twoId) contDiff_const su2Field) ≠ su2Field := by
  intro h
  have h1 := inverse_without_unitarity_value
  rw [h, h1.2] at h1
  have h2 := h1.1
  norm_num [Complex.ext_iff] at h2

/-- The non-unitary analytic gauge `g(x) = (1 + x₀) · 1`. -/
def linScale (x : Fin 4 → ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  (1 + x 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ)

theorem linScale_contDiff : ContDiff ℝ ⊤ linScale :=
  (contDiff_const.add (contDiff_apply ℝ (fun _ : Fin 4 => ℝ) 0)).smul contDiff_const

theorem fderiv_linScale_zero : fderiv ℝ linScale 0 (Pi.single 0 1) = 1 := by
  have h : HasFDerivAt (fun y : Fin 4 → ℝ => (1 + y 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ))
      ((ContinuousLinearMap.proj 0 : (Fin 4 → ℝ) →L[ℝ] ℝ).smulRight
        (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 :=
    ((hasFDerivAt_apply 0 0).const_add 1).smul_const 1
  rw [show linScale = fun y : Fin 4 → ℝ => (1 + y 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ)
    from rfl, h.fderiv]
  simp

/-- The transform of the zero field by `(1 + x₀)·1` has `μ = 0` component `−1` at
`x = 0`. -/
theorem linScale_transform_value :
    (matrixGaugeTransform linScale linScale_contDiff (constGaugeField 0)).toFun 0 0 = -1 := by
  rw [matrixGaugeTransform_toFun, fderiv_linScale_zero]
  simp [linScale, constGaugeField]

/-- **Mutant: drop unitarity in the `u(n)` law.** The zero field is anti-Hermitian, but
its transform by the non-unitary analytic gauge `(1 + x₀)·1` has `μ = 0` component `−1`
at `x = 0` (`linScale_transform_value`), which is not anti-Hermitian. -/
theorem skewAdjoint_fails_without_unitarity :
    star ((matrixGaugeTransform linScale linScale_contDiff (constGaugeField 0)).toFun 0 0) ≠
      -(matrixGaugeTransform linScale linScale_contDiff (constGaugeField 0)).toFun 0 0 := by
  rw [linScale_transform_value]
  intro h
  have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
  simp at h00
  norm_num at h00

/-! ### The Yang–Mills equation is not trivial -/

/-- The Yang–Mills current of `su2Field` at `ν = 1`: `∑_μ D_μ F_{μ1} = [iσ_z, [iσ_z, iσ_x]]
= −4 iσ_x = !![0, -4i; -4i, 0]`. -/
theorem su2Field_yangMillsCurrent (x : Fin 4 → ℝ) :
    (∑ μ : Fin 4, covariantDerivative ringBracket su2Field
        (fun y => fieldStrength ringBracket su2Field y μ 1) x μ) =
      !![0, -4 * Complex.I; -4 * Complex.I, 0] := by
  simp only [su2Field, fieldStrength_const, covariantDerivative]
  simp [Fin.sum_univ_four, constGaugeField, ringBracket]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [isx, isz] <;> ring_nf

/-- **Control: `su2Field` is not a Yang–Mills solution.** -/
theorem su2Field_not_isYangMillsSolution : ¬ isYangMillsSolution ringBracket su2Field := by
  intro h
  have h1 := h 0 1
  rw [su2Field_yangMillsCurrent] at h1
  have h01 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h1
  norm_num [Complex.ext_iff] at h01

/-- The pure gauge of `rotFrame` has `μ = 0` component `−iσ_z` at `x = 0`. -/
theorem pureGauge_rotFrame_value : (pureGauge rotFrame rotFrame_contDiff).toFun 0 0 = -isz := by
  rw [pureGauge_toFun, rotFrame_zero, fderiv_rotFrame_zero]
  simp

/-- **Control: the pure gauge of `rotFrame` is a nonzero field** (its `μ = 0` component at
`x = 0` is `−iσ_z`, `pureGauge_rotFrame_value`), so `pureGauge_isYangMillsSolution` is not
about the zero field only. -/
theorem pureGauge_rotFrame_ne_zero :
    pureGauge rotFrame rotFrame_contDiff ≠ constGaugeField 0 := by
  intro h
  have h1 : (pureGauge rotFrame rotFrame_contDiff).toFun 0 0 =
      (constGaugeField (0 : Fin 4 → Matrix (Fin 2) (Fin 2) ℂ)).toFun 0 0 := by rw [h]
  rw [pureGauge_rotFrame_value] at h1
  have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h1
  simp [constGaugeField, isz] at h00

/-! ### `U(n)` alone does not give `su(n)`: a varying determinant breaks the trace law -/

/-- `i · 1` in `2 × 2` matrices. -/
def iId : Matrix (Fin 2) (Fin 2) ℂ := !![Complex.I, 0; 0, Complex.I]

/-- `i·1 ∈ U(2)`. -/
theorem iId_mem_unitaryGroup : iId ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [iId, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]

/-- `det (i·1) = −1`, so `i·1 ∉ SU(2)`. -/
theorem iId_det : iId.det = -1 := by
  simp [iId, Matrix.det_fin_two]

/-- **Positive control: the trace law does not need `det g = 1`.** The constant gauge
`i·1` is `U(2)`-valued with determinant `−1` (`iId_det`), and
`matrixGaugeTransform_trace_of_det_const` applies to it. -/
example (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) (x : Fin 4 → ℝ) (μ : Fin 4) :
    Matrix.trace ((matrixGaugeTransform (fun _ => iId) contDiff_const A).toFun x μ) =
      Matrix.trace (A.toFun x μ) :=
  matrixGaugeTransform_trace_of_det_const contDiff_const (fun _ => iId_mem_unitaryGroup)
    (fun _ _ => rfl) A x μ

/-- The `U(2)` phase frame `g(x) = cos x₀ · 1 + sin x₀ · (i·1) = e^{ix₀} · 1`. It is
`U(2)`-valued (`phaseFrame_mem_unitaryGroup`) but not `SU(2)`-valued
(`phaseFrame_not_mem_specialUnitaryGroup`: its determinant is `−1` at `x₀ = π/2`). -/
def phaseFrame (x : Fin 4 → ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Real.cos (x 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ) + Real.sin (x 0) • iId

theorem phaseFrame_contDiff : ContDiff ℝ ⊤ phaseFrame :=
  ((Real.contDiff_cos.comp (contDiff_apply ℝ (fun _ : Fin 4 => ℝ) 0)).smul contDiff_const).add
    ((Real.contDiff_sin.comp (contDiff_apply ℝ (fun _ : Fin 4 => ℝ) 0)).smul contDiff_const)

/-- `phaseFrame x ∈ U(2)` for every `x`. -/
theorem phaseFrame_mem_unitaryGroup (x : Fin 4 → ℝ) :
    phaseFrame x ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff]
  have h := Real.cos_sq_add_sin_sq (x 0)
  unfold phaseFrame
  generalize Real.cos (x 0) = c at h ⊢
  generalize Real.sin (x 0) = s at h ⊢
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [iId, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply, Complex.ext_iff]
  all_goals exact ⟨by linear_combination h, by ring⟩

/-- At `x₀ = π/2` the phase frame is `i·1`, with determinant `−1`, so it is not in
`SU(2)`. -/
theorem phaseFrame_not_mem_specialUnitaryGroup :
    phaseFrame (fun _ => Real.pi / 2) ∉ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff]
  rintro ⟨-, hdet⟩
  simp [phaseFrame, iId, Matrix.det_fin_two] at hdet
  norm_num [Complex.ext_iff] at hdet

theorem phaseFrame_zero : phaseFrame 0 = 1 := by
  simp [phaseFrame]

/-- `∂_0 g(0) = i · 1` for the phase frame. -/
theorem fderiv_phaseFrame_zero : fderiv ℝ phaseFrame 0 (Pi.single 0 1) = iId := by
  have hc : HasFDerivAt (fun y : Fin 4 → ℝ => Real.cos (y 0))
      (-(Real.sin ((0 : Fin 4 → ℝ) 0)) •
        (ContinuousLinearMap.proj 0 : (Fin 4 → ℝ) →L[ℝ] ℝ)) 0 :=
    (Real.hasDerivAt_cos _).comp_hasFDerivAt (0 : Fin 4 → ℝ) (hasFDerivAt_apply 0 0)
  have hs : HasFDerivAt (fun y : Fin 4 → ℝ => Real.sin (y 0))
      (Real.cos ((0 : Fin 4 → ℝ) 0) •
        (ContinuousLinearMap.proj 0 : (Fin 4 → ℝ) →L[ℝ] ℝ)) 0 :=
    (Real.hasDerivAt_sin _).comp_hasFDerivAt (0 : Fin 4 → ℝ) (hasFDerivAt_apply 0 0)
  have h := (hc.smul_const (1 : Matrix (Fin 2) (Fin 2) ℂ)).add (hs.smul_const iId)
  rw [show phaseFrame =
    (fun y : Fin 4 → ℝ => Real.cos (y 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) +
      (fun y => Real.sin (y 0) • iId) from rfl, h.fderiv]
  simp

/-- **Mutant: replace `SU(2)` by `U(2)` in the `su(n)` law.** The zero field is traceless,
but its transform by the `U(2)`-valued phase frame has `tr A'_0(0) = −2i`. So
`U(n)`-valuedness alone is not enough for the trace law: the phase frame's determinant
`e^{2ix₀}` varies. `det g = 1` suffices, as does any constant determinant
(`matrixGaugeTransform_trace_of_det_const`); this control does not show that `det g = 1`
is necessary. -/
theorem trace_fails_for_U2_phase :
    Matrix.trace ((matrixGaugeTransform phaseFrame phaseFrame_contDiff
      (constGaugeField 0)).toFun 0 0) = -2 * Complex.I := by
  rw [matrixGaugeTransform_toFun, phaseFrame_zero, fderiv_phaseFrame_zero]
  simp [constGaugeField, iId, Matrix.trace_fin_two]
  ring

theorem trace_ne_zero_for_U2_phase :
    Matrix.trace ((matrixGaugeTransform phaseFrame phaseFrame_contDiff
      (constGaugeField 0)).toFun 0 0) ≠ 0 := by
  rw [trace_fails_for_U2_phase]
  norm_num [Complex.ext_iff]

/-! ### Matter: unitarity is load-bearing -/

/-- The values behind `fundamental_not_covariant_without_unitarity`: for the non-unitary
constant `g = 2·1`, `su2Field` and the constant `ψ = (1, 0)`, entry `0` of
`D_{A'}(g ψ)(0)_0` is `8i` while entry `0` of `g (D_A ψ)(0)_0` is `2i`. -/
theorem fundamental_fails_without_unitarity :
    fundamentalCovariantDerivative (matrixGaugeTransform (fun _ => twoId) contDiff_const su2Field)
        (fun _ => twoId *ᵥ ![1, 0]) 0 0 0 = 8 * Complex.I ∧
      (twoId *ᵥ fundamentalCovariantDerivative su2Field (fun _ => ![1, 0]) 0 0) 0 =
        2 * Complex.I := by
  unfold fundamentalCovariantDerivative matrixGaugeTransform
  simp only [unitaryGaugeTransform_const_toFun, star_twoId]
  have h1 : su2Field.toFun 0 0 = isz := rfl
  rw [h1]
  refine ⟨?_, ?_⟩
  · simp [twoId, isz, dotProduct, Fin.sum_univ_two]
    ring
  · simp [twoId, isz, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

/-- **Mutant: drop unitarity in the matter law.** For `g = 2·1`, `su2Field` and
`ψ = (1, 0)`, `D_{A'}(g ψ)(0)_0 ≠ g (D_A ψ)(0)_0`. -/
theorem fundamental_not_covariant_without_unitarity :
    fundamentalCovariantDerivative (matrixGaugeTransform (fun _ => twoId) contDiff_const su2Field)
        (fun _ => twoId *ᵥ ![1, 0]) 0 0 ≠
      twoId *ᵥ fundamentalCovariantDerivative su2Field (fun _ => ![1, 0]) 0 0 := by
  intro h
  have h0 := congrArg (fun v : Fin 2 → ℂ => v 0) h
  simp only [fundamental_fails_without_unitarity.1, fundamental_fails_without_unitarity.2] at h0
  norm_num [Complex.ext_iff] at h0

end Controls

/-! ## Instantiation checks -/

section Checks

open scoped Matrix Matrix.Norms.L2Operator

/-- The components of `su2Field` lie in `su(2)` (anti-Hermitian and traceless). -/
theorem su2Field_mem_su (x : Fin 4 → ℝ) (μ : Fin 4) :
    (su2Field.toFun x μ)ᴴ = -su2Field.toFun x μ ∧ Matrix.trace (su2Field.toFun x μ) = 0 := by
  obtain ⟨h1, h2, h3, h4⟩ := isx_isz_mem_su2
  rw [← Matrix.star_eq_conjTranspose]
  fin_cases μ <;> simp [su2Field, constGaugeField, h1, h2, h3, h4]

/-- The group law with the `x`-dependent `rotFrame` after the constant gauge `iσ_x`:
`iσ_x` then `rotFrame` is `rotFrame · iσ_x`. -/
example (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) :
    matrixGaugeTransform rotFrame rotFrame_contDiff
        (matrixGaugeTransform (fun _ => isx) contDiff_const A) =
      matrixGaugeTransform (fun x => rotFrame x * isx) (rotFrame_contDiff.mul contDiff_const) A :=
  matrixGaugeTransform_mul contDiff_const rotFrame_contDiff (fun _ => isx_mem_unitaryGroup) A

/-- The two-step transform of `gauge_order_matters` is the one-step transform by
`rz · iσ_x`. -/
example :
    matrixGaugeTransform (fun _ => rz) contDiff_const
        (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field) =
      matrixGaugeTransform (fun _ => rz * isx) (contDiff_const.mul contDiff_const) su2Field :=
  matrixGaugeTransform_mul contDiff_const contDiff_const (fun _ => isx_mem_unitaryGroup) _

/-- The inverse law at the `x`-dependent `rotFrame`, for every field. -/
example (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) :
    unitaryGaugeTransform (fun x => star (rotFrame x)) (contDiff_star_comp rotFrame_contDiff)
        (matrixGaugeTransform rotFrame rotFrame_contDiff A) = A :=
  unitaryGaugeTransform_star_comp rotFrame_contDiff rotFrame_mem_unitaryGroup A

/-- `su(2)` preservation instantiated: the `rotFrame` transform of `su2Field` has
anti-Hermitian, traceless components (its inhomogeneous term `−(∂g) g†` is the nonzero
`pureGauge rotFrame`, `pureGauge_rotFrame_value`). -/
example (x : Fin 4 → ℝ) (μ : Fin 4) :
    ((matrixGaugeTransform rotFrame rotFrame_contDiff su2Field).toFun x μ)ᴴ =
        -(matrixGaugeTransform rotFrame rotFrame_contDiff su2Field).toFun x μ ∧
      Matrix.trace ((matrixGaugeTransform rotFrame rotFrame_contDiff su2Field).toFun x μ) = 0 :=
  matrixGaugeTransform_mem_su rotFrame_contDiff rotFrame_mem_specialUnitaryGroup su2Field_mem_su
    x μ

/-- The `iff` used in the direction "not a solution": the `rotFrame` transform of
`su2Field` is not a Yang–Mills solution. -/
example : ¬ isYangMillsSolution ringBracket
    (matrixGaugeTransform rotFrame rotFrame_contDiff su2Field) := fun h =>
  su2Field_not_isYangMillsSolution
    ((isYangMillsSolution_matrixGaugeTransform_iff rotFrame_contDiff rotFrame_mem_unitaryGroup
      su2Field).1 h)

/-- The pure gauge of the `x`-dependent `rotFrame` solves the Yang–Mills equation (and is
nonzero, `pureGauge_rotFrame_ne_zero`). -/
example : isYangMillsSolution ringBracket (pureGauge rotFrame rotFrame_contDiff) :=
  pureGauge_isYangMillsSolution rotFrame_contDiff rotFrame_mem_unitaryGroup

/-- Fundamental matter at the `x`-dependent `rotFrame`, for the constant `ψ = (1, 0)` (the
rotated field `g ψ = (e^{ix₀}, 0)` varies with `x₀`; that description is not itself
kernel-checked here). -/
example (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) (x : Fin 4 → ℝ) (μ : Fin 4) :
    fundamentalCovariantDerivative (matrixGaugeTransform rotFrame rotFrame_contDiff A)
        (fun y => rotFrame y *ᵥ ![1, 0]) x μ =
      rotFrame x *ᵥ fundamentalCovariantDerivative A (fun _ => ![1, 0]) x μ :=
  fundamentalCovariantDerivative_gauge rotFrame_contDiff rotFrame_mem_unitaryGroup A
    (differentiableAt_const _) μ

/-- The generic matter law instantiated at left multiplication of `𝔸` on itself (for a
matrix algebra `𝔸`, each column of a matrix-valued `ψ` is a fundamental matter field). -/
example {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
    [ContinuousStar 𝔸] {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) {ψ : (Fin 4 → ℝ) → 𝔸}
    {x : Fin 4 → ℝ} (hψ : DifferentiableAt ℝ ψ x) (μ : Fin 4) :
    repCovariantDerivative (ContinuousLinearMap.mul ℝ 𝔸) (unitaryGaugeTransform g hg A)
        (fun y => g y * ψ y) x μ =
      g x * repCovariantDerivative (ContinuousLinearMap.mul ℝ 𝔸) A ψ x μ :=
  repCovariantDerivative_gauge (ContinuousLinearMap.mul ℝ 𝔸) (fun a b v => mul_assoc a b v)
    hg hu A hψ μ

end Checks

#check @unitaryGaugeTransform_mul
#check @unitaryGaugeTransform_one
#check @unitaryGaugeTransform_star_comp
#check @unitaryGaugeTransform_comp_star
#check @unitaryGaugeTransform_neg
#check @unitaryGaugeTransform_skewAdjoint
#check @yangMillsCurrent_unitaryGaugeTransform
#check @isYangMillsSolution_unitaryGaugeTransform_iff
#check @isYangMillsSolution_matrixGaugeTransform_iff
#check @repCovariantDerivative_gauge
#check @fundamentalCovariantDerivative_gauge
#check @trace_fderiv_mul_star_eq_zero
#check @trace_fderiv_mul_star_eq_zero_of_det_const
#check @matrixGaugeTransform_trace_of_det_const
#check @matrixGaugeTransform_mem_su
#check @pureGauge_isYangMillsSolution
#check @gauge_order_matters
#check @isx_isz_orders_agree
#check @mul_fails_without_unitarity
#check @inverse_fails_without_unitarity
#check @skewAdjoint_fails_without_unitarity
#check @trace_ne_zero_for_U2_phase
#check @fundamental_fails_without_unitarity
#check @su2Field_not_isYangMillsSolution
#check @fundamental_not_covariant_without_unitarity

assert_no_sorry gaugeField_ext
assert_no_sorry contDiff_star_comp
assert_no_sorry unitaryGaugeTransform_congr
assert_no_sorry unitaryGaugeTransform_mul
assert_no_sorry unitaryGaugeTransform_one
assert_no_sorry unitaryGaugeTransform_star_comp
assert_no_sorry unitaryGaugeTransform_comp_star
assert_no_sorry unitaryGaugeTransform_neg
assert_no_sorry unitaryGaugeTransform_skewAdjoint
assert_no_sorry unitary_conj_eq_zero_iff
assert_no_sorry contDiff_fieldStrength
assert_no_sorry yangMillsCurrent_unitaryGaugeTransform
assert_no_sorry isYangMillsSolution_unitaryGaugeTransform_iff
assert_no_sorry repCovariantDerivative
assert_no_sorry fderiv_rep_apply
assert_no_sorry repCovariantDerivative_gauge
assert_no_sorry matrixGaugeTransform_mul
assert_no_sorry matrixGaugeTransform_skewAdjoint
assert_no_sorry isYangMillsSolution_matrixGaugeTransform_iff
assert_no_sorry trace_fderiv_mul_star_eq_zero
assert_no_sorry trace_fderiv_mul_star_eq_zero_of_det_const
assert_no_sorry matrixGaugeTransform_trace_of_det_const
assert_no_sorry matrixGaugeTransform_trace
assert_no_sorry matrixGaugeTransform_mem_su
assert_no_sorry mulVecCLM
assert_no_sorry mulVecCLM_apply
assert_no_sorry fundamentalCovariantDerivative
assert_no_sorry fundamentalCovariantDerivative_gauge
assert_no_sorry unitaryGaugeTransform_const_toFun
assert_no_sorry pureGauge
assert_no_sorry pureGauge_toFun
assert_no_sorry fieldStrength_zeroField
assert_no_sorry isYangMillsSolution_zeroField
assert_no_sorry pureGauge_fieldStrength
assert_no_sorry pureGauge_isYangMillsSolution
assert_no_sorry isz_mul_isx
assert_no_sorry isx_isz_orders_agree
assert_no_sorry rzc
assert_no_sorry rz
assert_no_sorry star_rz
assert_no_sorry star_isx_eq
assert_no_sorry rz_mem_specialUnitaryGroup
assert_no_sorry rz_mem_unitaryGroup
assert_no_sorry gauge_order_values
assert_no_sorry gauge_order_matters
assert_no_sorry mul_without_unitarity_values
assert_no_sorry mul_fails_without_unitarity
assert_no_sorry inverse_without_unitarity_value
assert_no_sorry inverse_fails_without_unitarity
assert_no_sorry linScale
assert_no_sorry linScale_contDiff
assert_no_sorry fderiv_linScale_zero
assert_no_sorry linScale_transform_value
assert_no_sorry skewAdjoint_fails_without_unitarity
assert_no_sorry su2Field_yangMillsCurrent
assert_no_sorry su2Field_not_isYangMillsSolution
assert_no_sorry pureGauge_rotFrame_value
assert_no_sorry pureGauge_rotFrame_ne_zero
assert_no_sorry iId
assert_no_sorry iId_mem_unitaryGroup
assert_no_sorry iId_det
assert_no_sorry phaseFrame
assert_no_sorry phaseFrame_contDiff
assert_no_sorry phaseFrame_mem_unitaryGroup
assert_no_sorry phaseFrame_not_mem_specialUnitaryGroup
assert_no_sorry phaseFrame_zero
assert_no_sorry fderiv_phaseFrame_zero
assert_no_sorry trace_fails_for_U2_phase
assert_no_sorry trace_ne_zero_for_U2_phase
assert_no_sorry fundamental_fails_without_unitarity
assert_no_sorry fundamental_not_covariant_without_unitarity
assert_no_sorry su2Field_mem_su

assert_pure_kernel gaugeField_ext
assert_pure_kernel contDiff_star_comp
assert_pure_kernel unitaryGaugeTransform_congr
assert_pure_kernel unitaryGaugeTransform_mul
assert_pure_kernel unitaryGaugeTransform_one
assert_pure_kernel unitaryGaugeTransform_star_comp
assert_pure_kernel unitaryGaugeTransform_comp_star
assert_pure_kernel unitaryGaugeTransform_neg
assert_pure_kernel unitaryGaugeTransform_skewAdjoint
assert_pure_kernel unitary_conj_eq_zero_iff
assert_pure_kernel contDiff_fieldStrength
assert_pure_kernel yangMillsCurrent_unitaryGaugeTransform
assert_pure_kernel isYangMillsSolution_unitaryGaugeTransform_iff
assert_pure_kernel repCovariantDerivative
assert_pure_kernel fderiv_rep_apply
assert_pure_kernel repCovariantDerivative_gauge
assert_pure_kernel matrixGaugeTransform_mul
assert_pure_kernel matrixGaugeTransform_skewAdjoint
assert_pure_kernel isYangMillsSolution_matrixGaugeTransform_iff
assert_pure_kernel trace_fderiv_mul_star_eq_zero
assert_pure_kernel trace_fderiv_mul_star_eq_zero_of_det_const
assert_pure_kernel matrixGaugeTransform_trace_of_det_const
assert_pure_kernel matrixGaugeTransform_trace
assert_pure_kernel matrixGaugeTransform_mem_su
assert_pure_kernel mulVecCLM
assert_pure_kernel mulVecCLM_apply
assert_pure_kernel fundamentalCovariantDerivative
assert_pure_kernel fundamentalCovariantDerivative_gauge
assert_pure_kernel unitaryGaugeTransform_const_toFun
assert_pure_kernel pureGauge
assert_pure_kernel pureGauge_toFun
assert_pure_kernel fieldStrength_zeroField
assert_pure_kernel isYangMillsSolution_zeroField
assert_pure_kernel pureGauge_fieldStrength
assert_pure_kernel pureGauge_isYangMillsSolution
assert_pure_kernel isz_mul_isx
assert_pure_kernel isx_isz_orders_agree
assert_pure_kernel rzc
assert_pure_kernel rz
assert_pure_kernel star_rz
assert_pure_kernel star_isx_eq
assert_pure_kernel rz_mem_specialUnitaryGroup
assert_pure_kernel rz_mem_unitaryGroup
assert_pure_kernel gauge_order_values
assert_pure_kernel gauge_order_matters
assert_pure_kernel mul_without_unitarity_values
assert_pure_kernel mul_fails_without_unitarity
assert_pure_kernel inverse_without_unitarity_value
assert_pure_kernel inverse_fails_without_unitarity
assert_pure_kernel linScale
assert_pure_kernel linScale_contDiff
assert_pure_kernel fderiv_linScale_zero
assert_pure_kernel linScale_transform_value
assert_pure_kernel skewAdjoint_fails_without_unitarity
assert_pure_kernel su2Field_yangMillsCurrent
assert_pure_kernel su2Field_not_isYangMillsSolution
assert_pure_kernel pureGauge_rotFrame_value
assert_pure_kernel pureGauge_rotFrame_ne_zero
assert_pure_kernel iId
assert_pure_kernel iId_mem_unitaryGroup
assert_pure_kernel iId_det
assert_pure_kernel phaseFrame
assert_pure_kernel phaseFrame_contDiff
assert_pure_kernel phaseFrame_mem_unitaryGroup
assert_pure_kernel phaseFrame_not_mem_specialUnitaryGroup
assert_pure_kernel phaseFrame_zero
assert_pure_kernel fderiv_phaseFrame_zero
assert_pure_kernel trace_fails_for_U2_phase
assert_pure_kernel trace_ne_zero_for_U2_phase
assert_pure_kernel fundamental_fails_without_unitarity
assert_pure_kernel fundamental_not_covariant_without_unitarity
assert_pure_kernel su2Field_mem_su

end PhysProof.YangMillsGaugeGroupAction
